# Security Review — feat/override-log-prefilter (final confirming pass, iteration 5 of 5)

**Scope:** `git diff refs/heads/main...HEAD` in `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` (8 files, prior review reports under `docs/reviews/` excluded) and the branch's commit messages
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report-2026-12-15-override-log-prefilter-final.md` (k=3 merged; Claim 1 escalated to this review)
**Threat model:** `docs/constraints.md` on main: S1, H1, H2 (lines pasted in the review brief and re-read with `git show refs/heads/main:docs/constraints.md`; the diff does not touch them)

Commit: aa3530c3

## Trust Boundary Map

```
B1: [orchestrator argv: --range / --branch / --log]           → [argparse + range shape check :177-186]           → [git argv list :65, log open :125]
B2: [reviewed checkout: git objects + agent-writable config]   → [git with fixed flags :192-199, bytes, split "\n" :80] → [paths, mentions, idents, commits]
B3: [docs/reviews/override-log.md (same-uid appends, quotes outside text)] → [read_rows parse / refuse :123-146] → [rows tagged and printed :209-219]
B4 (new): [script exit code, stdout summary line, stderr]      → [SKILL.md Step 3.5 fallback rule (non-zero or no summary → full read)] → [rubric `Scan:` line + Considered Overrides]
B5 (new): [~/.claude/scripts symlink → /opt/claude-workflows/scripts] → [`python3 ~/.claude/scripts/...` in Step 3.5]   → [the filter code that runs (H1)]
```

| Label | Source | Mutability | Trust, per sink class |
|---|---|---|---|
| S1 | `--range`, `--branch`, `--log` values | request-time (orchestrator composes them from Step 1's scope) | UNTRUSTED toward process exec (reaches git only as argv elements); trusted for availability (a wrong value is an honest slip the summary line records) |
| S2 | git output: changed paths, changed lines, hunk headers, commit SHAs | request-time (branch content; changed lines can quote outside text) | UNTRUSTED toward the parser's completeness (H2); never reaches exec, eval or a path sink |
| S3 | the reviewed checkout's git config and attributes | runtime-mutable (agent-writable) | UNTRUSTED toward diff shaping (H1); neutralized by `--no-ext-diff --no-textconv --text --src/--dst-prefix --no-color`, except funcname (C12, decided) |
| S4 | override-log content | runtime-mutable (loops append; cells quote findings and outside text) | UNTRUSTED toward parse completeness (H2) and toward the orchestrator's prompt (injection); the filter prints a subset of what the full read already showed |
| S5 | installed script path, `python3` on PATH, Python env (`PYTHONIOENCODING`, user site) | deploy-time payload, reached through same-uid-writable launch path | trusted under S1 (only a deliberately hostile same-uid session changes them) |
| S6 | regexes, `RECORD_DIRS`, `COMMON_IDENTS` | code-constant | trusted |

The new trust transition is B3→B4: Step 3.5 now trusts an exit-0 run's row subset instead of reading the log. Everything therefore rests on H2: every input the filter could not fully read must end in a non-zero exit. The diff side (B2) holds that after R6's fix. On the log side (B3), the same line-splitting bug that R6 fixed is still present, and separator-shaped lines are skipped.

## Findings

#### 1. Log-side parse can drop read input with exit 0: `splitlines()` on the log and an unconditional `|---` skip (the R6 class, unfixed sibling)

**Severity:** Medium
**Location:** `scripts/override-log-prefilter.py:125-126`, `:139` (docstring claim at `:27-28`)
**Boundary:** B3 (feeding B4)
**Move:** 12 (sweep of the line-split primitive R6 fixed), 11 (bypass of the "undated table line" refusal), 3 (error path)
**Confidence:** Low (the mechanism is executed and certain; Low reflects reach: it needs an honest slip or pasted text that puts a `|---`-prefixed line, or a line-break character other than `\n`, into the entries table, and today's log has neither)
**Legibility-target:** for-author

**Evidence:**
> ```
> def read_rows(log_path):
>     try:
>         with open(log_path, encoding="utf-8") as fh:
>             lines = fh.read().splitlines()
>     except (OSError, UnicodeDecodeError) as exc:
>         raise PrefilterError(f"cannot read the log {log_path}: {exc}") from exc
>     if "## Entries" not in lines:
>         raise PrefilterError(f"no '## Entries' heading in {log_path}")
>     rows, header = [], None
>     for i in range(lines.index("## Entries") + 1, len(lines)):
>         line = lines[i]
>         if header is None:
>             if line.startswith("| Date |"):
>                 header = (line, lines[i + 1] if i + 1 < len(lines) else "")
>             elif line.lstrip().startswith("|"):  # any table line, dated or not
>                 raise PrefilterError(f"{log_path}:{i + 1} is a row above the table header")
>         elif line.strip() and not line.startswith("|---"):
>             if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
>                 raise PrefilterError(
>                     f"{log_path}:{i + 1} is not a dated table row; read the log in full")
>             rows.append((i + 1, line))
>     if header is None:
>         raise PrefilterError(f"no entries table header ('| Date |') in {log_path}")
>     return header, rows
> ```
> and the docstring, `:27-28`:
> ```
> undated table line): a stderr line names the gap; the caller reads the log in
> full, as on exit 1 (a crash). Unread input is never "no rows" (FP-070, FP-120).
> ```

Below the header, any line starting `|---` is treated as a separator, whatever follows. Separately, `str.splitlines()` also breaks lines at `\r`, `\v`, `\f`, `\x1c`-`\x1e`, U+0085 and U+2028/9. R6 (36a87982) replaced that call on the diff side for exactly this reason but left the log side unchanged. Taken together: (a) a plain ASCII line such as ``|--- stray `scripts/t.sh:4` |`` after a row, and (b) a row whose cell holds U+2028 or `\x1c` directly followed by `|---`, each give `# override-log-prefilter: 0 of 1 rows ...` and `# no row reaches this diff by any rule` with exit 0, although the dropped text names the changed file. I executed both (fixture below), and they reproduce fact-check r2's E7. Step 3.5 then trusts the exit-0 subset, renders the "no prior overrides matched" sentinel and writes `Scan: pre-filter, 0 of 1 rows`. That breaks H2 ("a cost-saving pre-step falls through to the full step") on input the script read and skipped, and it contradicts the docstring's unqualified "Unread input is never 'no rows'". Two side effects of the same `splitlines()` call do not lose rows: (c) when one of these characters falls mid-row and is followed by ordinary text, the run exits 2 (`ff.md:6 is not a dated table row`). That is fail-closed, but the saving is lost. (d) When the character ends a row, every later `L<n>` is one higher than the line `grep -n` shows (the `\f`-at-end probe printed `L7` for physical line 6), so rubric citations of log lines are off by one. Step 3.5's match rules do not use `L<n>`, so the effect is mis-citation, not loss. Today's log has no such character, and its only `|---` lines are 27 (above `## Entries`) and 79 (the separator). That is why Confidence is Low, not why Severity is: the floor rule puts the unlikelihood in Confidence.

Probe (scratch dir `/tmp/claude-1000/s/019119643728/scratchpad/secrev-final-0TQ4/`; a git fixture changing `scripts/t.sh`; each log = `## Entries`, header, separator, then the case):

| Case | Exit | Output |
|---|---|---|
| ``\|--- stray `scripts/t.sh:4` \|`` line after a row | 0 | `0 of 1 rows`, `# no row reaches this diff by any rule` |
| row with U+2028 then ``\|--- tail `scripts/t.sh:4` `` | 0 | `0 of 1 rows`, `# no row reaches ...` |
| row with `\x1c` then ``\|--- `scripts/t.sh:4` `` | 0 | `0 of 1 rows`, `# no row reaches ...` |
| row with `\f` mid-cell, text tail | 2 | `ff_mid.md:6 is not a dated table row` |
| row with lone `\r` mid-cell, text tail | 2 | `cr_mid.md:6 is not a dated table row` |
| row ending `\f`, next row names `scripts/t.sh` | 0 | next row printed as `L7` (physical line 6) |
| a second pure separator line between rows | 0 | skipped, no content lost |
| CRLF line endings | 0 | rows read, numbering right |

**Recommendation:** Do what R6 did on the diff side: open the log with `open(log_path, encoding="utf-8", newline="")` (the default universal-newline mode would still split a lone `\r`), `split("\n")`, and strip one trailing `\r` per line. Below the header, skip only lines that are pure separators (for example `re.fullmatch(r"\|(\s*:?-+:?\s*\|)+\s*", line)`); any other `|---` line exits 2. Add the stray-separator and U+2028+`|---` cases to the bats `refuses` test. It is about four code lines. If the unit's line cap rules that out now, qualify the docstring's "never" and record the gap as an override-log row, so the H2 gap is documented rather than silently claimed closed.

#### 2. A non-UTF-8 stdout crashes after the summary line is printed (exit 1)

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:209-220`
**Boundary:** B4
**Move:** 3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
> ```
>     facts = (paths, mentions, dirs, idents)
>     tagged = ((n, row, row_tags(row, facts, branch, commits)) for n, row in rows)
>     out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]
>     body = "\n".join([header[0], header[1], *out]) + "\n"
>     print(f"# override-log-prefilter: {len(out)} of {len(rows)} rows "
>           f"(log {os.path.getsize(log)} bytes, rows below {len(body.encode())} bytes); "
>           f"range {args.rng}, {len(paths)} changed paths, {len(commits)} commits, "
>           f"branch {branch or '(none)'}")
>     if not out:
>         print("# no row reaches this diff by any rule")
>     sys.stdout.write(body)
>     return 0
> ```
> (excerpt: lines 209-220 of `main`, which starts at `:171`; the elided head is argument parsing and the `PrefilterError` block quoted in the fact-check report)

This resolves the fact-check's second escalation. Under `PYTHONIOENCODING=ascii`, a matched row that holds an emoji verdict (🟡) makes `sys.stdout.write(body)` raise `UnicodeEncodeError`. Stdout then holds the full `# override-log-prefilter: 1 of 1 rows ...` summary line, no rows follow, and the exit code is 1 (executed). Step 3.5 reads in full on "exits non-zero **or** its first output line is not its summary", so this fails closed under the rule as written. Only a caller that checks just the first line would trust it, and the skill tells callers not to. With `LANG=C LC_ALL=C` and no `PYTHONIOENCODING`, Python's C-locale coercion keeps stdout UTF-8 and the run exits 0 (executed), so an ordinary environment does not reach this.

**Recommendation:** Optional hardening: write everything at once as UTF-8 bytes (`sys.stdout.buffer.write((summary + body).encode())`). The summary line then cannot appear without the rows, and the encoding crash goes away. No action is needed for merge.

#### 3. The installed-copy launch path runs through same-uid-writable links and environment: out of scope (constraints S1)

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:173`
**Boundary:** B5
**Move:** 1 (trust boundaries)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
> ```
> get the candidates from the installed copy, `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope> --branch <branch under review>` (run from the repository root; never the reviewed branch's own `scripts/` copy, which that branch could change)
> ```
> (excerpt of the single-line paragraph at `:173`; it continues with the scope forms, output description and fall-back conditions)

The `~/.claude/scripts` symlink (observed: `/home/node/.claude/scripts -> /opt/claude-workflows/scripts`, owned `node`), `python3` resolved from PATH, and Python's user site-packages `.pth` files and `PYTHON*` variables can all be changed by a same-uid session. Changing them to alter the filter's logic needs a deliberately hostile session: out of scope (constraints S1). H1 as written holds: the branch's diff cannot edit any of them, and Step 3.5 explicitly rules out the branch's own `scripts/` copy. If the call line is edited anyway, `python3 -I` is a free narrowing (it drops `PYTHONPATH`, the user site and the script directory from `sys.path`).

**Recommendation:** None for this unit.

## Untested bypass candidates

Guardrails under move 11 are the `read_rows` refusals (`:129-145`), the range check (`:185-186`) and Step 3.5's fall-back rule. Tested candidates are in Finding 1's table and the Endorsement Claims. Listed, not executed:

- **A bullet line holding a dated row placed between `## Entries` and the header** (e.g. ``- 2026-01-01 `scripts/tool.sh:1` Won't-Fix``). Traced statically: `:137` refuses only lines that start with `|` after `lstrip()`, so this line is skipped with exit 0. The prior pass's probe of the same shape was folded into rubric A13 as Fixed. That fix covers `|`-prefixed lines only. A bullet is not a row of the entry table, which is all Step 3.5's rules range over, so this is listed, not filed. Not executed because it repeats the 2026-12-14 probe.
- **A concurrent append by another session read mid-write**, leaving a truncated final row that keeps its date prefix. It would be parsed from partial text. Not executed: it needs a timing harness (carried from pass 2).
- **A line exactly `## Entries` inside the prose above the real heading.** Traced: `lines.index` takes the first one, and every `|`-line between the two headings then exits 2 (`:137`). That fails closed. Not executed.

## Endorsement Claims

- **Claim:** On the diff side, a changed line holding U+2028, `\x1c`, U+0085 or `\v` stays one line, and the path after each character is collected as a `mention`.
  **Location:** `scripts/override-log-prefilter.py:62-71`, `:80`
  **Evidence:** executed
  **Verified:** A fixture whose one changed line in `docs/working/n.md` interleaves those four characters with `hooks/a.py`..`hooks/d.py`, including `-- ` and `+++ b/` text after the characters. All four rows were printed with tag `mention`, exit 0. Fact-check cluster V-diff covers `\f`, lone `\r`, CRLF, NUL and invalid UTF-8.
  **Not verified:** a `\r` inside a hunk-header line (`@@ ... @@ text\r...`) on a code file, the `ident` path from `:90-92`.
  **route: code-fact-check**

- **Claim:** Values from `--range` reach git only as single argv elements, with no shell, a leading-`-` refusal and `--` after the revision.
  **Location:** `scripts/override-log-prefilter.py:65`, `:185-186`, `:192-199`
  **Evidence:** executed
  **Verified:** read `git()` and its five callers. The bats case `--range=--output=x` exits 2 and writes no `x` (fact-check V-tests, suite 6/6).
  **Not verified:** a range value of the form `A..B` whose right side git reads as an option-like revision (e.g. `HEAD..--output=x`), which by reading reaches `git rev-parse`-style revision parsing, not option parsing.
  **route: code-fact-check**

- **Claim:** When the installed copy is absent (today's state), the launch exits non-zero, and Step 3.5's text then directs a full read recorded as `Scan: full read (...)`.
  **Location:** `skills/code-review/SKILL.md:173`
  **Evidence:** executed (`ls ~/.claude/scripts/override-log-prefilter.py`: no such file, symlink to `/opt/claude-workflows/scripts`) plus read-static (Step 3.5 text)
  **Verified:** the link target and the file's absence. Step 3.5's fall-back conditions (non-zero exit, or a first line other than the summary) and the two `Scan:` forms in `references/rubric.md:131-132`.
  **Not verified:** a live code-review run following Step 3.5 when the copy is missing.
  **route: code-fact-check**

- **Claim:** The script opens the log in read mode and does not write it. The golden bats case checks that the log's blob hash is unchanged.
  **Location:** `scripts/override-log-prefilter.py:125`; `test/scripts/override-log-prefilter.bats` (golden case)
  **Evidence:** read-static (open mode) plus executed by the fact-check (V-tests)
  **Verified:** the one `open()` call, which has no mode argument, so `"r"`. No other file-write call in the script.
  **Not verified:** the `--log` path pointing through a FIFO or special file (a read would block until the Bash tool's timeout, then no summary line, so a full read).
  **route: code-fact-check**

Not endorsed: the `read_rows` refusals ("an undated table line exits 2"). Finding 1 has executed bypasses against them.

## Primitive sweep

Primitive: process exec (`subprocess.run`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/override-log-prefilter.py:65` (`git()`; callers `:187` rev-parse, `:190` branch, `:192` diff --name-only, `:195` diff, `:199` rev-list) | S1 range, S3 checkout config | argv list, no shell; `:185` refuses a leading `-` and a range without `..`; `--` after the range; fixed diff flags | cleared: record 018 pattern; config shaping neutralized except funcname (C12, decided) |

Primitive: file open / stat

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:125` `open(log_path, encoding="utf-8")` | S1 `--log`, or S2 toplevel + constant | read mode; `OSError` / `UnicodeDecodeError` → exit 2 | cleared |
| `:214` `os.path.getsize(log)` | same | after the read | cleared: a concurrent append changes only the reported byte count |

Primitive: line splitting of read input (the class R6 fixed)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:69` `stderr ... .splitlines()` | S2 git stderr | message text only | cleared |
| `:80` `diff_text.split("\n")` | S2 diff | bytes read, `\n` only | cleared (Endorsement 1) |
| `:126` `fh.read().splitlines()` | S4 log | none | Finding 1 |
| `:193` `names.split("\0")` | S2 `--name-only -z` | NUL-delimited | cleared |
| `:199` `.split()` on rev-list | S2 | output is hex SHAs | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Log-side `splitlines()` and unconditional `\|---` skip drop read input with exit 0 (R6's unfixed sibling); also off-by-one `L<n>` after a row-final break | Medium | B3 | `scripts/override-log-prefilter.py:125-126`, `:139` | Low (reach; mechanism executed) |
| 2 | Non-UTF-8 stdout crashes after the summary line (exit 1; Step 3.5's non-zero rule catches it) | Informational | B4 | `scripts/override-log-prefilter.py:209-220` | High |
| 3 | Same-uid-writable launch path for the installed copy: out of scope (constraints S1) | Informational | B5 | `skills/code-review/SKILL.md:173` | High |

## Overall Assessment

The change does not widen any trust boundary. It only narrows what the orchestrator reads from a log it already read in full, and every exec takes its values as argv elements. Its security weight is H2: Step 3.5 now trusts an exit-0 subset. R6's diff-side fix holds against every split character probed (this pass plus the fact-check's V-diff cluster). The H1 instruction to run the installed copy, never the branch's, is in place. A missing copy fails closed. The one open gap is Finding 1: the log side still uses the `splitlines()` call that R6 removed from the diff side, and it skips any `|---`-prefixed line. A malformed or pasted entry can therefore be read and dropped while the run reports `0 of N rows` with exit 0, contrary to the script's own "never" sentence. It is fixable in place in about four lines plus a bats case, it is unlikely in practice (today's log has no such line), and it needs no architectural change. That fix, or at minimum qualifying the docstring and recording the gap as an override-log row, is the most important thing to address before merge. Findings 2 and 3 need no action. No findings within the other code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-2026-12-15-override-log-prefilter-final.md, structured per the security-reviewer skill, with a `Commit: aa3530c3` line at the top and a Goal-Alignment Note at the end.
- Answered: yes. The H2/H1 review of the whole branch diff is done, the escalated fact-check Claim 1 is assessed (Finding 1: confirmed, Medium, Low confidence), and the crash-path escalation is resolved (Finding 2).
- Out of scope: hostile same-uid launch-path tampering (S1, Finding 3); already-decided overrides A5/A16, A11/C8, C4, C6/C16, C9, C12, C13, C14/C15 are not re-raised, since no facts changed.
- Escalate: Finding 1 is a fix-or-record decision for the final pass: fix in place (about 4 lines plus a bats case) or qualify the docstring's "never" and add an override-log row.
- Decisions I made: rated Finding 1 Medium under the floor rule with Low confidence for reach, not Low/Informational for rarity. Folded the `L<n>` off-by-one into Finding 1 (same root cause and fix) instead of filing it separately. Listed, not filed, the above-header bullet residual of rubric A13, since a bullet is not a table row.
