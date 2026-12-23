Commit: 3a725bde

# Security Review — feat/override-log-prefilter (final confirming pass)

**Scope:** branch diff `ec055635...3a725bde` (`scripts/override-log-prefilter.py`, `test/scripts/override-log-prefilter.bats`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, research doc, rubric files); files read via `git show 3a725bde:<path>`
**Date:** 2026-12-14
**Based on:** final-pass code-fact-check findings named in the brief (binary/`-diff` attributes, `-- `/`++ ` header misparse, `xfuncname`, doc counts; not re-reported); pass-2 security review (`docs/reviews/security-review-2026-12-14-override-log-prefilter-pass2.md`); threat model S1/H1/H2 as pasted in the brief from `main:docs/constraints.md`

## Trust Boundary Map

```
B1: [caller argv: --range / --log / --branch]          → [argparse + startswith("-") / ".." check] → [git argv lists, open(), string compare]
B2: [checkout git config + .gitattributes]             → [git diff/rev-list/branch subprocesses]    → [paths, mentions, idents, commits]
B3: [docs/reviews/override-log.md (agent-written)]     → [read_rows() parse]                         → [row set the reviewer is shown, "N of M" count]
B4: [installed copy ~/.claude/scripts → /opt (moved)]  → [SKILL.md Step 3.5 invocation]              → [code-review's override-row candidates]
B5: [script exit status / first stdout line]           → [model reading Step 3.5]                    → [pre-filter vs full-read fallback]
```

Input-source classification:

```
S1: --range value                    — request-time (caller/model)            — UNTRUSTED for git argv (option injection); trusted for availability
S2: --log path, --branch name        — request-time                           — UNTRUSTED for open()/compare; no exec sink
S3: checkout git config/attributes   — runtime-mutable (any same-uid session) — UNTRUSTED as logic (H1); acceptable as diff input
S4: override-log.md content          — runtime-mutable (appended every review) — UNTRUSTED for parse completeness (H2); rows are data only
S5: /opt/claude-workflows/scripts/override-log-prefilter.py — deploy-time, root-owned (dr-xr-xr-x root) — trusted as reviewer logic
S6: git stdout (diff, rev-list)      — derived from S1+S3                      — UNTRUSTED for completeness claims
```

What enters: caller argv, the reviewed checkout's git state and config, and the log. Since pass 2, B4 moved: Step 3.5 now runs the installed copy (S5), which the branch under review cannot edit, and B5 now keys on the summary line as well as the exit status. The one remaining in-scope gap is on B3: the above-header guard is narrower than the below-header guard.

## Findings

#### 1. The above-header guard catches only a well-formed dated row; a malformed row placed there is still dropped silently with exit 0

**Severity:** Medium
**Location:** `scripts/override-log-prefilter.py:134-145`
**Boundary:** B3
**Move:** 11 (bypass of the guard added for pass-2 Finding 2) / 3 (error path)
**Confidence:** Medium (mechanism executed; needs a two-part slip: misplaced and malformed)
**Legibility-target:** for-author

**Evidence:**
> ```
>     for i in range(lines.index("## Entries") + 1, len(lines)):
>         line = lines[i]
>         if header is None:
>             if line.startswith("| Date |"):
>                 header = (line, lines[i + 1] if i + 1 < len(lines) else "")
>             elif ROW_RE.match(line):
>                 raise PrefilterError(f"{log_path}:{i + 1} is a row above the table header")
>         elif line.strip() and not line.startswith("|---"):
>             if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
>                 raise PrefilterError(
>                     f"{log_path}:{i + 1} is not a dated table row; read the log in full")
> ```

The pass-2 fix holds for a well-formed row: a `| 2026-01-01 | ...` line above the header now exits 2 (probe, below). But above the header the guard refuses only lines `ROW_RE` matches, while below it every non-blank, non-separator line that `ROW_RE` does not match is refused. So a row that would be refused below the header is ignored above it. Probe (scratch repo, the 3a725bde copy, a log whose only extra line sits between `## Entries` and the header and names the changed `scripts/tool.sh`): ` | 2026-01-01 | ...` (leading space), `|2026-1-1| ...` (unpadded date) and `- 2026-01-01 \`scripts/tool.sh:1\` Won't-Fix` (bullet) each gave `# override-log-prefilter: 0 of 1 rows ...`, `# no row reaches this diff by any rule`, exit 0. The same leading-space line below the header gave exit 2 (`is not a dated table row`). The log's own guidance points writers to that region ("Add new entries at the top", directly above the header at line 78), so a hand-typed row is most likely to land there. When it does, the reviewer sees "no rows" and M does not count it, which is the H2 failure ("unread input is never 'no rows'") on input the script skipped.

**Recommendation:** Between `## Entries` and the header, refuse (exit 2) any line that starts with `|` after `lstrip()` or that contains a `YYYY-M-D`-shaped date, or, stricter, any non-blank line outside an HTML comment. That matches the pass-2 recommendation. Add the leading-space and unpadded-date cases to the bats `refuses` test.

## Untested bypass candidates

- An HTML comment above the header that holds an example row line (`| 2026-...`) on its own line: by reading, `ROW_RE` matches it and the script exits 2. That is fail-safe but stops the pre-filter. Not executed; the current log's comment (lines 71-76) holds no such line.
- A concurrent append by another session, read mid-write, that leaves a truncated final line keeping its date prefix: it is parsed from partial text and may be dropped. Not executed (needs a timing harness; carried from pass 2).
- `diff.ignoreSubmodules=all` hiding a submodule pointer change from `--name-only`: this needs planted config, so it is out of scope (constraints S1). Not executed.

## Endorsement Claims

- **Claim:** Step 3.5 invokes the installed copy at `~/.claude/scripts/override-log-prefilter.py` and says never to use the reviewed branch's `scripts/` copy. On this host that path resolves to a root-owned, read-only directory, so the branch under review cannot edit the filter that selects its rows (pass-2 Finding 1, H1).
  **Location:** `skills/code-review/SKILL.md:173`
  **Evidence:** executed
  **Verified:** read line 173 at 3a725bde. `ls -ld /opt/claude-workflows/scripts` gives `dr-xr-xr-x root root`. `~/.claude/scripts` is a symlink to it. `override-log-prefilter.py` is not there yet, so on this host every run currently falls back to a full read.
  **Not verified:** the release that installs the script, and the `~/.claude/scripts` symlink itself, which is node-owned (repointing it needs planted config, out of scope under S1).
  **route: code-fact-check**
- **Claim:** the patch diff passes `--no-textconv` and `--no-ext-diff`, and a `diff.<driver>.textconv` set through `.gitattributes` plus repo config did not run during the pre-filter (pass-2 Finding 3).
  **Location:** `scripts/override-log-prefilter.py:197-198`
  **Evidence:** executed (scratch repo, `*.sh diff=tc`, `diff.tc.textconv` = a `touch marker` command; no marker file appeared)
  **Verified:** the argv at line 197 and the probe result.
  **Not verified:** `diff.<driver>.binary` and `xfuncname`, which the fact-check already reports.
  **route: code-fact-check**
- **Claim:** a well-formed dated row above the table header exits 2 with a stderr line and no stdout (pass-2 Finding 2, narrow form).
  **Location:** `scripts/override-log-prefilter.py:139-140`
  **Evidence:** executed (probe output: `log.md:5 is a row above the table header`, exit 2)
  **Verified:** that one shape. Malformed shapes are Finding 1.
  **Not verified:** a row inside a multi-line HTML comment above the header.
- **Claim:** Step 3.5 now treats a missing first-line `# override-log-prefilter:` summary as a fallback trigger and says not to pipe the call or drop its stderr (pass-2 Finding 4).
  **Location:** `skills/code-review/SKILL.md:173`
  **Evidence:** read-static
  **Verified:** the sentence "or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary (do not pipe it or drop its stderr ...)".
  **Not verified:** whether a model running Step 3.5 follows it. On every refusal path the script prints nothing to stdout (bats `refuses`), so the signal exists.
- **Claim:** `--range` reaches git only as one argv element before `--`; a value starting with `-` or lacking `..` is refused before any git call; `--log` and `--branch` reach only `open()` and a string compare.
  **Location:** `scripts/override-log-prefilter.py:64-73,186-207`
  **Evidence:** read-static (plus bats `--range=--output=x` refusal with no `x` written)
  **Verified:** read `git()` and `main()` in full: list argv, no shell.
  **Not verified:** git's own revision parsing of forms such as `:/text` inside the range.
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec (`subprocess.run`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/override-log-prefilter.py:66` (`git()` helper, all calls below) | S1, S3 | argv list, no shell | cleared: argv only |
| `:189` `rev-parse --show-toplevel` | none (cwd) | — | cleared |
| `:192` `branch --show-current` | S3 | — | cleared (pass-2 colour probe) |
| `:194` `diff --name-only -z --no-renames` | S1, S3 | `-`/`..` check, `--` | cleared |
| `:197` `diff --no-color --no-ext-diff --no-textconv -M --src/dst-prefix` | S1, S3 | same plus fixed prefixes | cleared for exec (textconv probe clean); binary/xfuncname with the fact-check |
| `:201` `rev-list [--right-only]` | S1 | same | cleared |
| `skills/code-review/SKILL.md:173` `python3 ~/.claude/scripts/...` | S5 | root-owned install | cleared: H1 holds (endorsement 1) |

Primitive: file open / path
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/override-log-prefilter.py:127` `open(log_path)` | S2 / S4 | read-only; errors exit 2 | cleared for writes; parse gap is Finding 1 |
| `:216` `os.path.getsize(log)` | S2 | evaluated before the summary prints; raises exit 1 with empty stdout | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Above-header guard matches only well-formed rows; a malformed row there is dropped, exit 0, uncounted | Medium | B3 | `scripts/override-log-prefilter.py:134-145` | Medium |

## Overall Assessment

Three of the four pass-2 fixes hold under execution or reading. The filter now runs from the root-owned install (H1), textconv no longer runs, and the fallback keys on the summary line. The fourth, the above-header refusal, holds only for a well-formed row. Finding 1 is a few lines in `read_rows` plus two bats cases, fixable in place. It is the single thing to address before merge because it is the H2 promise the script's docstring makes. Argv handling is unchanged and sound. One functional note, not a finding: the script is not yet in `/opt/claude-workflows/scripts`, so until a release installs it, every Step 3.5 run on this host falls back to a full read. That is safe, but the saving is deferred. No other findings within the code paths read. The endorsement claims marked `route: code-fact-check` are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): A report saved at /workspace/.worktrees/wt-2026-12-14-override-log-prefilter/docs/reviews/security-review-2026-12-14-override-log-prefilter-final.md (first line `Commit: 3a725bde`), structured per the skill.
- Answered: yes. Reviewed commit 3a725bde (not the working tree), re-checked each pass-2 fix and probed the guard with three bypass shapes and textconv in a scratch repo.
- Out of scope: hostile-author paths (planted config, the node-owned `~/.claude/scripts` symlink, `diff.ignoreSubmodules`) per S1. The four fact-check items in the brief are not re-reported.
- Escalate: none. No HALT pattern matched.
- Decisions I made: rated Finding 1 Medium under the floor rule (a concrete, executed mechanism that breaks H2 through an honest slip), with the two-part-slip likelihood carried in Confidence. Put `Commit:` first, as the brief asked, ahead of the skill's title-first rule (same choice as pass 2).
