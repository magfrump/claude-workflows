Commit: 70bc3ec8

# API Consistency Review: fix/memory-review-large-diff (pass 3)

**Scope:** `git diff main...HEAD`: `devcontainer-config/cc-isolated.sh`, `test/cc-memory.bats`
**Date:** 2026-12-29
**Based on:** fact-check r1 and r2 of this pass, as summarized in shared-p3c.txt. r3 was not in that file.

**Verdict:** nothing in the branch as committed blocks the merge. One of the orchestrator's planned edits, `-C "$r"` in `mgit`, should not land as written: it opens a new way for the review to hang (finding 1). `-C "$r/git"` avoids it.

## Baseline Conventions

- **Prefixes.** A refusal or failure that `main` reports starts `ERROR:`. A continued run with a problem starts `WARNING:`. Probe results start `PROBE FAIL (...)`. The memory review's own progress and failure lines start `memory:`, on main too.
- **Streams.** Errors and warnings go to stderr. The review's display and outcomes ("kept", "changes discarded", "no terminal") go to stdout.
- **Refusal layout.** Continuation lines are indented 2 spaces and copyable commands 4, one `echo` per line (`cc-isolated.sh:357-368`, `:597`, `:1150-1153`). Paths inside copyable commands use `%q`.
- **Status.** Functions return 0 or non-zero and `main` decides. Exit codes are 1 error, 2 usage, 3 scan finding, 4 scan incomplete (header, "EXIT STATUS").
- **Functions.** snake_case, `memory_*` for the store, `mgit ROOT args...`, and a comment naming the arguments.
- **Tests.** Short helpers per file, a `TEST_TMPDIR` guard, a `skip` only for root or host facts, and a printed diagnostic before a failing assertion.

## Name-Pattern Audit

The branch adds no command, flag, environment variable, config key or launcher function. The new names are test helpers and message text.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `LAUNCHER` | test variable | `CONFIG_SRC`, `SCRIPT` | `test/cc-isolated-functions.bats:20-35`, `test/cross-model-review-stage1.bats:19` | Consistent: upper-case path variable set in `setup` |
| `review` | test helper | `verify`, `commits` | `test/cc-verify.bats:91`, `test/cc-memory.bats:22` | Consistent: one-word wrapper around `run` |
| `launch` | test helper | `launch`, `session_stub` | `test/cc-first-open.bats:49`, `test/cc-isolated-functions.bats:2829` | Usable, but the same name does something narrower in a sibling (finding 5) |
| `long_change` | test helper | `plant_hook`, `with_hook` | `test/cc-isolated-functions.bats:1754`, `test/cc-first-open.bats:42` | Consistent |
| `went_on` | test assertion | `narrowed`, `stopped`, `no_net` | `test/cc-first-open.bats:50-59`, `test/cc-isolated-functions.bats:2291` | Consistent: past-tense check that prints why it failed |
| `real_mgit`, `real_memory_discard` | test wrapper | none | none; searched `declare -f` and `eval "real_` in `test/*.bats` | New idiom, clear and local |
| "memory: the discard did not finish", "memory: the review did not finish" | message | "memory: commit failed; ...", "memory: could not stage the tree; ..." | `cc-isolated.sh:906`, `:929` | Consistent prefix and stream |

## Findings

#### 1. The planned `-C "$r"` in `mgit` opens a new hang; use `-C "$r/git"`

**Severity:** Inconsistent (would break `memory_review`'s contract that it always returns)
**Location:** `devcontainer-config/cc-isolated.sh:862` (planned edit, not yet in the branch)
**Move:** Trace the consumer contract
**Confidence:** High on the mechanism, which I ran; low on it arising by accident
**Legibility-target:** for-orchestrator-synthesis
**Blocks the merge:** the edit as worded should not land. The committed branch is not affected.
**Introduced by:** the planned edit

`git diff --cached` looks up `.gitattributes` relative to its current folder. `$r` holds `tree/` and `discarded/`, and both contain files the session wrote.

- I put a FIFO at `$r/discarded/old/.gitattributes`, then a memory file at `discarded/old/a.md` in the tree. With `-C "$r"` the review printed its heading and then hung until my 20 s timeout (status 124).
- The shape check cannot catch this, because it searches only `$r/tree`. The discard deliberately keeps FIFOs in `discarded/`.
- A session would have to match the discarded copy's `<timestamp>.<pid>` name, so this is unlikely. A memory folder named `tree/` would likewise point the lookup at the live `$r/tree/.gitattributes`; I inferred that case and did not run it.

`$r/git` is outside every mount, so nothing in it is session-written.

**Recommendation:** use `git -C "$r/git" --git-dir="$r/git" ...`. `memory_prepare` calls `mgit init` before that folder exists, so line 877 must become `mkdir -p "$r/tree" "$r/git" || return 1`. I ran this in a scratch copy together with the other three planned edits (`head ... &&`, `--work-tree="$dest.new"`, `mv -f`). All 22 tests in `cc-memory.bats` passed and the FIFO case finished.

- **Side effect of either `-C` form:** a relative `CC_MEMORY_ROOT` stops working. With `-C "$r"` it failed with git's "Invalid path" and exit 1. The mount needs an absolute path anyway, so I would accept that.
- **Residual risk:** if `git init` itself fails, an empty `$r/git` is left behind and the next launch skips `init`. An `rmdir` on that failure closes it.

#### 2. `mgit`'s comment will be wrong after the planned refill edit

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:853-855`
**Move:** Trace the consumer contract (documentation drift)
**Confidence:** High
**Legibility-target:** for-author
**Blocks the merge:** no. **Introduced by:** the planned edit

The comment says "Git on ROOT/git with ROOT/tree as the work tree". `mgit "$r" --work-tree="$dest.new" checkout-index -a` would be the first call to override that, by relying on git taking the last `--work-tree`. It works (run in the scratch copy), but a reader of `mgit` would not expect it.

**Recommendation:** add "unless the caller passes a later --work-tree" to the comment, and say why git runs from `ROOT/git`.

#### 3. The start refusal does not follow the launcher's refusal layout

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:1165`
**Move:** Verify error consistency
**Confidence:** High
**Legibility-target:** for-author
**Blocks the merge:** no. **Introduced by:** this branch

The prefix, stream, exit code and quoting all match. The layout does not:

- Continuation is indented 7 spaces and the command 9, where siblings use 2 and 4.
- The first output line runs on through the remedy, where siblings end it at the refusal.
- The source line is 357 characters. The longest on main is 231.

Not calling `rebuild_hint` is right: its by-hand variant would mount a memory folder the user has just moved away, while `--probe-only` recreates it through `memory_prepare`.

**Recommendation:** optional, and it costs no lines. Put `\n  ` after "not starting Claude Code." and use 2 and 4 spaces.

#### 4. The two "discarding without a review" messages use different streams

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:905-906`
**Move:** Look for the asymmetry
**Confidence:** High
**Legibility-target:** for-author
**Blocks the merge:** no. **Introduced by:** main already has it; the branch puts the two lines side by side

"the tree holds a symlink, special file ..." goes to stdout. "could not stage the tree; discarding it." goes to stderr. Both report the same outcome: keep was not possible, so the tree was discarded.

**Recommendation:** leave it, or add `>&2` to line 905. The tests read merged output through `run`, so they would still pass.

#### 5. `launch` means two things in sibling test files

**Severity:** Informational
**Location:** `test/cc-memory.bats:238`
**Move:** Check naming against the grain
**Confidence:** Medium
**Legibility-target:** for-author
**Blocks the merge:** no. **Introduced by:** this branch

Precedent: `launch` used in `test/cc-first-open.bats:49` for one call to `fo_launch`

Here `launch` runs the whole of `main` with functions stubbed. `session_stub` (`test/cc-isolated-functions.bats:2829`) already runs the whole launcher through a stub on PATH. The new helper needs to break single steps inside the process, which `session_stub` cannot do, so a separate one is justified. Its comment explains its arguments well.

**Recommendation:** no change needed. `launch_main` would be clearer if the file is edited again.

#### 6. The exit-side failure line carries no severity word

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:1171`
**Move:** Verify error consistency
**Confidence:** Medium
**Legibility-target:** for-author
**Blocks the merge:** no. **Introduced by:** this branch

The scan's nearest equivalent, `scan_interrupted`, says `WARNING: the exit scan was interrupted` (`cc-exit-scan.sh:1419`). This line says `memory: the review did not finish`. It matches the other `memory:` failures, so it is consistent within its own group. The launcher's status stays that of claude or the scan, which matches the documented exit codes: none is reserved for the review.

**Recommendation:** none required.

## Rubric rows still open

- **C1** (the message names the whole tree when a folder cannot be listed): still true at line 904, and acknowledged. No objection.
- **C4** (the usage guide does not describe the review): still true. My search of `guides/` for the memory review found only a line on where memory persists. Deferring is reasonable. The new "did not finish" refusal makes the gap slightly more visible.
- **A9 to A11, C5 to C7, C11:** outside this review's concern; not assessed.

## What Looks Good

Each endorsement is marked with its basis.

- **Return contract** (read in full): every failing step in `memory_review` before the question returns non-zero, except the failing `head` the orchestrator is already fixing. The comment states what non-zero means and why `||` matters. `main` is the only caller in the launcher, so no other consumer sees the changed status.
- **Exit codes** (read): a refused launch exits 1, as the header documents. No new code is introduced.
- **Unchanged question** (read): prompt text, default, accepted answers and `CC_MEMORY_ANSWER` are as on main.
- **`head ... && cat`** (run): with a failing `head`, the review ended non-zero and did not print "kept".
- **Over-limit notice** (read): stdout, next to the diff it describes, before the question, with a `memory:` prefix.
- **Test conventions** (read, and run in a scratch copy with the edits applied): the root `skip` matches `test/cc-push.bats:421`, and `teardown` guards an empty `TEST_TMPDIR`.

## Summary Table

| # | Finding | Severity | Location | Confidence | Blocks | Origin |
|---|---|---|---|---|---|---|
| 1 | `-C "$r"` opens a hang; use `-C "$r/git"` | Inconsistent | `cc-isolated.sh:862` | High | The planned edit only | Planned edit |
| 2 | `mgit` comment and the `--work-tree` override | Minor | `cc-isolated.sh:853-855` | High | No | Planned edit |
| 3 | Refusal layout | Minor | `cc-isolated.sh:1165` | High | No | Branch |
| 4 | Two discard messages on different streams | Informational | `cc-isolated.sh:905-906` | High | No | Main |
| 5 | `launch` has two meanings in the tests | Informational | `test/cc-memory.bats:238` | Medium | No | Branch |
| 6 | No severity word on the exit-side line | Informational | `cc-isolated.sh:1171` | Medium | No | Branch |

## Overall Assessment

The branch fits the launcher's conventions for prefixes, streams, exit codes and function shape, and it breaks no consumer. The findings on committed code are layout and wording, and all are optional. The one that matters concerns a planned edit: run git from `$r/git`, not `$r`, and create that folder before `init`. The other three planned edits are sound in the scratch run.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the api-consistency-reviewer skill, with "Commit: <HEAD short sha>" as the first line."
- **Answered:** messages, return values and exit codes, function conventions, test helpers, and the soundness of the planned edits.
- **Out of scope:** security and performance of the discard, and the accuracy of the working docs (fact-check covers these). No real container was used.
- **Escalate:** finding 1, before the orchestrator applies the `mgit` edit.

Probe script: `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/api-p3/probe.sh`. The scratch copy with the edits applied is in the `run2.*` folder beside it. Every probe ran under `timeout`. I checked for leftover processes after the first script and found none; I did not repeat that check after the second run.
