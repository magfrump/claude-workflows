# Code Fact-Check Report

Commit: 57528709

**Repository:** /workspace (branch `feat/merge-entry-open-points`)
**Scope:** three critic-submitted claims only, read at 57528709; no other claims harvested
**Checked:** 2026-12-23 (probe logs are stamped 2026-12-24T01:14Z to 01:15Z)
**Total claims checked:** 3
**Summary:** 1 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Below, SUB is `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-22-merge-entry-open-points/sub`. `SUB/tree` is `git archive 57528709`. Nothing in the worktree was changed. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Submitted Claims

## Claim 29: "with a STAMP that names no commit, the skill's git command exits non-zero and writes an error to stderr, which the paragraph maps to 'not checked'"

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:992`, `skills/dev-cycle/SKILL.md:1008-1009`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill's `git log` command on git 2.39.5 with ten STAMP values, and the paragraph's text for a failed call. Does not establish that git rejects a STAMP naming a real commit that is not an ancestor of TIP, nor that an agent will notice the error or do the "hex only and an ancestor" check.

True when STAMP resolves to no object. Not true for every STAMP that "names no commit": an existing blob or tree id, or an empty STAMP, exits 0 with nothing on stderr.

| STAMP | Exit | Stderr | Commits listed |
|---|---|---|---|
| valid ancestor (control) | 0 | empty | 2 |
| `deadbeef` (absent) | 128 | `fatal: bad revision 'deadbeef..<TIP>'` | 0 |
| absent 40-hex id; 40 zeros | 128 | `fatal: Invalid revision range ...` | 0 |
| `abc`; `unknown` | 128 | `fatal: bad revision ...` | 0 |
| existing **blob** id | **0** | **empty** | 2 |
| existing **tree** id | **0** | **empty** | 2 |
| **empty** | **0** | **empty** | **0** |
| STAMP = TIP | 0 | empty | 0 |

- **Blob or tree id:** listed the same two commits as the control. In this fixture that hides nothing.
- **Empty STAMP:** the range becomes `..TIP`, which starts at the current HEAD. TIP was checked out here, so the output was empty and looks like "no unreviewed commits".

The mapping half is right, and a separate clause covers the exit-0 cases (`skills/dev-cycle/SKILL.md:1008-1009`):

> A point whose source could not be read (no usable STAMP beside a rubric, a git call that failed or warned, [...]) reads "not checked: WHY".

"Usable" is set by `skills/dev-cycle/SKILL.md:995-996`: "STAMP is the `Commit:` line of the newest rubric a `rubric` line names, hex only and an ancestor of TIP." For blob, tree and empty values the protection is that instruction, not git's exit status.

Precise version: "with a STAMP that resolves to no object, git exits 128 with a `fatal:` line; an empty, blob or tree STAMP exits 0 silently and is caught only by the 'no usable STAMP' rule."

Provenance:
- Command: `git -C SUB/r29 -c log.showSignature=false log --no-color --full-history --sparse --remerge-diff --shortstat -p --format=%h "$STAMP..$TIP" --not refs/heads/main -- ':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`
- cwd `SUB/r29`; exit codes in the table; 2026-12-24T01:14:23Z.

**Evidence:** `skills/dev-cycle/SKILL.md:991-998`, `skills/dev-cycle/SKILL.md:1008-1009`, `SUB/claim29.log`

---

## Claim 30: "the `Open points` line changes no verdict and removes no option, and no script reads the `Why it's yours` line it replaces"

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1025-1026`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `questions.sh` (`check`, `index`, `open`, `archive`, `counts`), `--check-answer`, and a static read of the merge gate's approval function. Does not establish that the line's content will be correct, that it will not sway the owner, or how a line hard-wrapped so that a continuation starts with the entry's own `Q-NNN:` would be read (the skill asks for one line).

**Requested `questions.sh check` run.** A merge entry with an `Open points` line and no `Why it's yours` line passed: `✓ questions: structure valid, indexes current`, exit 0. Two controls (only `Why it's yours`; neither line) gave the same output, exit code and index row.

**No verdict changes.**
- On the `Open points` entry, `--check-answer Q-001` printed `open Q-001` before an answer. It printed `keep Q-001` once `[1]` was recorded and archived. `counts` recorded it as a merge answered with the first option.
- The gate's approval reads the answer word and the heading only: `case "$r" in "keep $1") ;;` (`scripts/build-loop.sh:1999-2000`) and `[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (`scripts/build-loop.sh:2007`) (excerpts; enclosing `approval()` spans :1990-2009, read).
- The answer reader takes only a line starting with the entry's ID, `if (index(line, id ":") == 1)` (`scripts/lib/dev-cycle-read.sh:1209`), or an answer label, `/^\*\*answer(:|ed| \()/` (`scripts/lib/dev-cycle-read.sh:1211`) (excerpts; the program ends at :1228, read). `**Open points:**` matches neither.

**No option is removed.** The paragraph says so ("it changes no verdict and removes no option", `skills/dev-cycle/SKILL.md:1025-1026`). Its other option text only describes them: "The [3] row says what a bare [3] asks for" (:1015) and "the line says that [3] and [4] start no new loop run" (:1016-1017).

**No script reads `Why it's yours`.** paraphrased — no quote available because the claim covers absence of code: a case-insensitive, no-ignore search of `scripts/`, `hooks/`, `devcontainer-config/` and non-Markdown files in `skills/` found no match for the label.

The branch's own test for this paragraph also passes (`ok 1`, exit 0). It checks that three specimen `Open points` lines still answer `keep`.

Provenance (each under `timeout 60`):
- `bash SUB/tree/scripts/questions.sh check` and the other subcommands, plus `bash SUB/tree/scripts/dev-cycle.sh --check-answer Q-001`; cwd `SUB/r30`; all exit 0; 2026-12-24T01:14:45Z.
- `bats -f 'Open points line on every merge entry' test/scripts/build-loop-orchestrator.bats`; cwd `SUB/tree`; exit 0; about 2026-12-24T01:14:57Z.

**Evidence:** `skills/dev-cycle/SKILL.md:982-1026`, `scripts/questions.sh:223-278`, `scripts/questions.sh:381-522`, `scripts/build-loop.sh:1990-2009`, `scripts/lib/dev-cycle-read.sh:1168-1228`, `SUB/claim30.log`, `SUB/claim30-bats.log`, `SUB/claim31.log`

---

## Claim 31: "no script consumer of merge entries breaks when an entry has no `Why it's yours` line; only instruction text and test pins name `Why it's yours` or `If you say no`"

**Submitted by:** api-consistency-reviewer
**Location:** `global-instructions/CLAUDE.md:247`
**Type:** Architectural / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the entry readers in this repo at 57528709: six run on such an entry, `build-loop.sh`'s approval and `--cycle-diff` awk programs read statically. Does not establish behavior of consumers outside the repo, or of a full `--merge`, `--cycle-diff` or `board.sh html` run.

The second half carries the verdict. The first half holds.

**No consumer breaks.** On a merge entry with `Open points` and no `Why it's yours`, these all exited 0:
- `questions.sh` (Claim 30)
- `board.sh`, which listed the entry
- `board.sh answer`, which wrote `[1]`: "The cycle's reader reads it as keep"
- `dev-cycle.sh --check-answer`, which printed `keep Q-001`
- `approval-reask-scan.sh`, which ran with all counts 0 (a single entry has no re-ask to classify)

Read statically, `--cycle-diff`'s key reader emits only headings, `**Needs:**` lines, answer lines and lines already in its `mark` list (`scripts/build-loop.sh:2632-2637`), for example `/^\*\*Needs:\*\*/ { print id "\t" f "\tn\t" $0; next }` (:2636).

The grammar also marks the line optional: `- **Why it's yours:** <what only the user can decide — omit if obvious>` (`global-instructions/CLAUDE.md:247`).

**"Only instruction text and test pins" is too narrow.** Among code files, only `test/scripts/build-loop-orchestrator.bats` names either label (:474, :1768, :1796). Outside code, they also appear in:
- the owner's audience profile, which is reader-testing input. Its success test uses one: "From the question line, `If you say no`, a merge entry's `Open points` line and the table" (`docs/audiences/owner.md:138`; also :55-56, :122, :344). This branch's profile already describes the replacement.
- `docs/roadmap.md:821`
- an owner answers file, as quoted prose (`docs/human-author/answers-10-12-26.txt:20`)
- records under `docs/reviews/` and `docs/working/` (paraphrased — no quote available because the matches span dozens of files)

None of these is a script, so the no-breakage conclusion stands.

Precise version: "no script names either label; they appear in instruction text, one test file, the owner audience profile, and docs or records."

Provenance (each under `timeout 60`):
- `board.sh`, `board.sh answer r31 Q-001 "[1]"`, `dev-cycle.sh --check-answer Q-001`, `approval-reask-scan.sh SUB/r31`, all from `SUB/tree/scripts/`, the board calls with a scratch `HOME` and `BOARD_REGISTRY`; cwd `SUB/r31`; all exit 0; 2026-12-24T01:15:20Z.
- Search: `rg -uuu -n -i "s yours|say no\b|open.points" scripts hooks devcontainer-config skills -g '!*.md'`; cwd `SUB/tree`; exit 1 (no match); 2026-12-24T01:14:57Z.

**Evidence:** `global-instructions/CLAUDE.md:241-258`, `scripts/build-loop.sh:2628-2638`, `scripts/approval-reask-scan.sh:185-192`, `scripts/lib/board-collect.sh:102-108`, `scripts/lib/board-answer.sh:155-170`, `docs/audiences/owner.md:55-56`, `docs/audiences/owner.md:138`, `SUB/claim31-run.log`, `SUB/claim31.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 29** (`skills/dev-cycle/SKILL.md:992`): git fails loudly only when STAMP resolves to no object. An empty, blob or tree STAMP exits 0 silently, so there the "no usable STAMP" rule is the only guard.
- **Claim 31** (`global-instructions/CLAUDE.md:247`): no script breaks, but the labels are also named in `docs/audiences/owner.md`, the roadmap, an owner answers file and records.

### Unverifiable
None.
