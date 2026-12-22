Commit: 437f11fe

# Security Review — feat/override-log-prefilter (pass 2)

**Scope:** branch diff ec055635..437f11fe (`scripts/override-log-prefilter.py`, `test/scripts/override-log-prefilter.bats`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, research doc)
**Date:** 2026-12-14
**Based on:** pass-2 code-fact-check summary (noprefix `+++` parsing, single-revision `--range`, ident wording; not re-reported here); threat model S1/H1/H2 from `git show main:docs/constraints.md`

## Trust Boundary Map

```
B1: [caller argv: --range / --log / --branch]       → [argparse + startswith("-") check] → [git argv lists, open(), string compare]
B2: [checkout git config + .gitattributes]          → [git diff/rev-list/branch subprocesses] → [paths, mentions, idents, commits]
B3: [docs/reviews/override-log.md (agent-written)]  → [read_rows() parse]                     → [row set the reviewer is shown]
B4: [script file chosen by cwd-relative path]  (new) → [SKILL.md Step 3.5 invocation]         → [code-review's override-row candidates]
B5: [script exit status / stdout]              (new) → [model reading Step 3.5]               → [prefilter vs full-read fallback]
```

Input-source classification:

```
S1: --range value                 — request-time (caller/model) — UNTRUSTED for git argv (option injection); trusted for availability
S2: --log path, --branch name     — request-time                 — UNTRUSTED for open()/compare; no exec sink
S3: checkout git config/attributes — runtime-mutable (any same-uid session) — UNTRUSTED as logic (H1); acceptable as diff *input*
S4: override-log.md content       — runtime-mutable (appended by every review) — UNTRUSTED for parsing completeness; rows are data only
S5: scripts/override-log-prefilter.py in the reviewed checkout — runtime-mutable (the branch under review can edit it) — UNTRUSTED as reviewer logic (H1)
S6: git stdout (diff, rev-list)   — derived from S1+S3 — UNTRUSTED for completeness claims
```

What enters: caller argv, the reviewed checkout's git state/config, and the log. The script passes S1 to git as one argv element before `--`, so shell re-parsing and option injection are closed; the two in-scope weaknesses are where the script's *own code* comes from (B4, S5) and a log shape it skips silently while still exiting 0 (B3).

## Findings

#### 1. Step 3.5 runs the reviewed checkout's own copy of the pre-filter (H1 breach)

**Severity:** Medium
**Location:** `skills/code-review/SKILL.md:173`
**Evidence:**
> so get the candidates from `python3 scripts/override-log-prefilter.py --range <scope>`, with Step 1's scope as a git range
**Boundary:** B4
**Move:** 1 (trust boundaries; runtime-mutable ⇒ untrusted as logic)
**Confidence:** High
**Legibility-target:** for-author

The path is relative to the cwd, i.e. the checkout under review. In claude-workflows, a branch that changes `scripts/override-log-prefilter.py` is therefore reviewed with its own edited filter deciding which prior overrides its reviewer sees. That is reviewer logic sourced from a copy the change can edit, which H1 forbids whatever the attacker; the H1 interim exception (Q-149 [2]) covers only the health check running the change's `scripts/`/`test/`. The honest-slip version needs no hostility: a later fix that breaks a rule (e.g. the planned `--src-prefix` change done wrong) narrows the rows shown for its own review and exits 0. The installed payload is root-owned (`~/.claude/scripts -> /opt/claude-workflows/scripts`, `dr-xr-xr-x root`), and sibling skills already call it (`~/.claude/scripts/questions.sh`; dev-cycle uses `/opt/claude-workflows/scripts/d6.sh` and says "Never ... a working-tree copy"). Side effect: in every other repo the cwd path does not exist, `python3` exits 2, and Step 3.5 always falls back to a full read, so the cost saving only ever applies to this repo, and only through the copy H1 rules out.

**Recommendation:** Invoke the image copy (`python3 /opt/claude-workflows/scripts/override-log-prefilter.py`, or `~/.claude/scripts/...`). Until a release ships it, its absence there gives a non-zero exit, so the fallback to a full read covers the lag. Say in Step 3.5 that the working-tree copy is never used.

#### 2. A dated row above the table header is dropped silently, exit 0, and left out of the "N of M" count

**Severity:** Medium
**Location:** `scripts/override-log-prefilter.py:136-149`
**Evidence:**
> ```
>     for i in range(lines.index("## Entries") + 1, len(lines)):
>         line = lines[i]
>         if header is None:
>             if line.startswith("| Date |"):
>                 header = (line, lines[i + 1] if i + 1 < len(lines) else "")
>         elif line.strip() and not line.startswith("|---"):
> ```
**Boundary:** B3
**Move:** 3 (error path) / 11 (bypass of the "undated row" guard)
**Confidence:** High (executed)
**Legibility-target:** for-author

Before the header is found, every line is ignored, including dated rows, so the "undated table line → exit 2" guard does not apply there. The real log's guidance sits directly above the header ("Add new entries at the top so the most recent decisions are easiest to scan", lines 71-76, then the `| Date |` line at 78), so putting a new row under the comment and above the header is a plausible honest slip. Probe (scratch repo, log with one dated row between `<!-- Add new entries at the top. -->` and the header): output `# override-log-prefilter: 1 of 1 rows ...`, exit 0. The slipped row, which names the changed `scripts/tool.sh`, is missing, and M counts it as nonexistent, so the rubric's `Scan: pre-filter, N of M rows` line also misstates coverage. This is the H2 failure the brief names: unread input reported as no matches.

**Recommendation:** Between `## Entries` and the header, refuse (exit 2) on any line that matches `ROW_RE` or starts with `|`. Better still, refuse on any non-blank line outside an HTML comment. Add the case to the bats refusals.

#### 3. git diff runs textconv drivers from the checkout's config and attributes

**Severity:** Informational — out of scope (constraints S1)
**Location:** `scripts/override-log-prefilter.py:197`
**Evidence:**
> `        diff = git(["diff", "--no-color", "--no-ext-diff", "--no-renames", args.rng, "--"], top)`
**Boundary:** B2
**Move:** 1 / 12
**Confidence:** High (executed)
**Legibility-target:** for-author

`--no-ext-diff` blocks `diff.external`, but porcelain `git diff` still applies `diff.<driver>.textconv` chosen by `.gitattributes`. The probe set `*.sh diff=tc` plus `diff.tc.textconv` and the command ran (a marker file appeared) during the pre-filter, with exit 0. Reaching it needs planted git config, so it is out of scope under S1. It is noted because the fix is free: textconv output also becomes the text the ident/mention rules match (input, so H1-compatible, but not the bytes the diff changed).

**Recommendation:** Add `--no-textconv` to the patch diff call. With `--no-ext-diff` already present, that closes the last command-running path in these git calls.

#### 4. The fallback hinges on the model seeing a non-zero exit, which a pipe hides

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:173`
**Evidence:**
> Read `docs/reviews/override-log.md` in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero: its stderr names what it could not read.
**Boundary:** B5
**Move:** 3
**Confidence:** Medium
**Legibility-target:** for-author

If the run is wrapped (`... | head`, `2>/dev/null`), the exit status and stderr line are lost. On every refusal path stdout is empty (the bats `refuses` helper pins this), so the signal survives in one place only: no `# override-log-prefilter:` summary line. The rule does not name that signal, so a wrapped call could be read as "no rows". This is defence in depth: the script itself fails safe.

**Recommendation:** Add to Step 3.5: "the pre-filter counts as having run only if its first stdout line is the `# override-log-prefilter: N of M rows` summary; otherwise read in full", and tell the reader not to pipe the call.

## Untested bypass candidates

- An override row that wraps across lines (a literal newline inside a cell) would read as an undated line, so exit 2 (fail-safe by reading of `read_rows`). Not executed.
- A concurrent append by another session read mid-write: a truncated final line without a date gives exit 2. A truncated line that keeps its date prefix is parsed from partial text and may be dropped. Not executed (needs a timing harness).
- Changed paths containing a newline: `--name-only -z` handles them, but the patch parser's `---`/`+++` split does not. Only ident/mention (not path) is affected. Not executed.

## Endorsement Claims

- **Claim:** `--range` reaches git only as one argv element before `--`, and a value starting with `-` is refused before any git call.
  **Location:** `scripts/override-log-prefilter.py:188-200`
  **Evidence:** read-static
  **Verified:** read `main()` and `git()`: list argv, no shell. The bats test `--range=--output=x` refuses with exit 2 and writes no `x`.
  **Not verified:** git's own parsing of revision syntax such as `:/text` or `@{...}` forms, which go through rev-parse unchanged.
  **route: code-fact-check**
- **Claim:** `--log` and `--branch` feed only `open()` and a string compare respectively; neither reaches git argv.
  **Location:** `scripts/override-log-prefilter.py:128-133,165,191-193`
  **Evidence:** read-static
  **Verified:** read every use of `args.log`, `args.branch`, `log`, `branch`.
  **Not verified:** the caller (SKILL.md) never passes `--log`, so a caller-supplied path's provenance is untested.
- **Claim:** `color.ui=always`/`color.diff=always`, `diff.relative=true` and `diff.mnemonicPrefix=true` did not change the changed-path list, the branch name or the `a/`/`b/` prefixes for a commit range.
  **Location:** `scripts/override-log-prefilter.py:193-197`
  **Evidence:** executed (git 2.39.5, scratch repo)
  **Verified:** `od -c` of the `--name-only -z` and `branch --show-current` output under those settings; the `+++` lines under mnemonicPrefix.
  **Not verified:** `diff.srcPrefix`/`diff.dstPrefix` (git ≥ 2.45, absent here). The planned `--src-prefix=a/ --dst-prefix=b/` fix would cover them along with noprefix.
- **Claim:** every in-scope failure in `main()` (git error, empty diff, unreadable/unheaded/undated log) exits 2 with empty stdout; an unexpected exception exits 1 before the summary line prints.
  **Location:** `scripts/override-log-prefilter.py:187-224`
  **Evidence:** read-static (refusals also pinned by bats `refuses`)
  **Verified:** output is built and printed only after the `try` block; `os.path.getsize` runs inside the summary f-string, so it raises before printing.
  **Not verified:** a partial stdout write (BrokenPipe) after the summary has printed.

## Primitive sweep

Primitive: process exec (`subprocess.run`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/override-log-prefilter.py:69` (`git()` helper, all calls below) | S1, S3 | argv list, no shell | cleared: argv only |
| `:190` `rev-parse --show-toplevel` | none (cwd) | — | cleared |
| `:193` `branch --show-current` | S3 | — | cleared: color probe clean |
| `:195` `diff --name-only -z` | S1, S3 | `-` prefix check, `--` | cleared |
| `:197` `diff --no-color --no-ext-diff` | S1, S3 | same + `--no-ext-diff` | Finding 3 (textconv) |
| `:200` `rev-list [--right-only]` | S1 | same | cleared |
| `skills/code-review/SKILL.md:173` `python3 scripts/...` | S5 | none | Finding 1 |

Primitive: file open / path
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/override-log-prefilter.py:130` `open(log_path)` | S2 / S4 | read-only, errors → exit 2 | cleared: read-only, no write anywhere |
| `:217` `os.path.getsize(log)` | S2 | inside print; raises → exit 1 | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Step 3.5 runs the reviewed checkout's copy of the pre-filter (H1) | Medium | B4 | `skills/code-review/SKILL.md:173` | High |
| 2 | Dated row above the table header dropped silently, exit 0, uncounted | Medium | B3 | `scripts/override-log-prefilter.py:136-149` | High |
| 3 | textconv drivers run during the patch diff (out of scope, constraints S1) | Informational | B2 | `scripts/override-log-prefilter.py:197` | High |
| 4 | Fallback rule keys on exit status only; pipes hide it | Informational | B5 | `skills/code-review/SKILL.md:173` | Medium |

## Overall Assessment

Argv handling is sound: no shell, `--range` sits before `--` and is refused when option-shaped, and `--log`/`--branch` never reach git. Colour, relative-path and mnemonic-prefix config did not affect the outputs the script relies on. Both Medium issues can be fixed in place. Finding 1 is a one-path change in SKILL.md and is the most important: as written, the reviewer's row selection comes from a file the change under review can edit, which breaks H1, and outside this repo the pre-filter never runs at all. Finding 2 is a parse gap of a few lines that breaks the H2 promise ("unread input is never 'no rows'") under a plausible honest slip. No findings within the other code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/security-review-2026-12-14-override-log-prefilter-pass2.md in that worktree (first line `Commit: 437f11fe`), structured per the security-reviewer skill.
- Answered: yes. Covered argv injection, git config/attributes (textconv, color, relative, mnemonicPrefix probed), exit-0-with-less-read paths, and fallback bypass.
- Out of scope: hostile-author paths (planted config/filters) are reported only as Informational per S1; the three fact-check items are not re-reported.
- Escalate: Finding 1 also has a functional side: outside claude-workflows the pre-filter never runs, so the research doc's savings apply here only.
- Decisions I made: rated Finding 1 Medium (hard-constraint breach, reachable through an honest slip) instead of Informational; put the report's `Commit:` line first, as the brief asked, ahead of the skill's title-first rule.
