Commit: bbd41a48

# Security Review: feat/dispatch-before-health-ends (final confirming pass)

**Scope:** `git diff main...HEAD`, full branch, HEAD bbd41a48092d706e78e1ab812c3d230fa2e0aa20
**Date:** 2026-12-23
**Based on:** shared2.md (intent, threat model S1/H1/H2, fact-check results of three runs at 3b78ec0e)
**User goal:** a code review of the current branch before it lands (final confirming pass).

**Verdict:** I found no path by which a red, missing or unrecorded check result lets the next iteration skip its check. There is one Low finding. When no check starts, the owner-facing release entry says nothing about code the check has not covered, so silence can read as a pass.

I read steps 0.1, 0.2, 0.3, 0.5, 1, 7, 9 (from "Write the record" to its end) and 10 through the final wait rule. I also read `record_kept`/`RECORD_AWK`, `take_lock`, `check_bats` and `main` of `health-check.sh`, and ran the branch's five new tests.

## Trust Boundary Map

```
B1 (moved): [check exit code + log]          → [step 10 triage, "Exit 0 alone is a pass"] → [`10.` line on WT's branch]
B2 (new):   [`10.` line on WT's branch]      → [--cycle-diff / --land-cycle record_kept]  → [record on main]
B3 (moved): [last block of the record, main] → [step 1 skip rule + step 0.2 classes]      → [check skipped or run]
B4 (new):   [check state / last result]      → [step 0.1 release-entry wording]           → [owner's decision to install]
B5 (new):   [failed check's fix brief path]  → [step 10 slot rule, `--start`]             → [build loop dispatched]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: health check exit code, from HC at W | request-time | Trusted for pass/fail. Reports 0 with bats missing (pre-existing, out of scope) |
| S2: `1.`/`10.` lines on main | runtime-mutable, written by the orchestrator | Trusted for the skip decision under S1 (honest slips only). The gate does not judge the result text |
| S3: `--main-log` classes | request-time | Trusted for "code moved or not". Disguised commits are out of scope (F19, S1) |
| S4: the skill's fixed slow-set command | code-constant | Trusted for exec |
| S5: fix brief path on the `10.` line | runtime-mutable | Used as an argument to `--start`, not placed in a shell string by this diff |

The diff moves the point where the result is recorded from before the iteration's first land to its last one. That creates a window in which main holds `running at W` and no verdict. The main assumption is that the reader treats every such state as "run it".

## Findings

#### 1. The release entry is silent about unchecked code when this iteration started no check

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:325` (with 498-505, 513-514, 527-528, 1068-1073)
**Boundary:** B4
**Move:** 3 (error path), 5 (enumerate the cases a rule does not cover)
**Confidence:** High on the text, Medium on how often it misleads the owner
**Legibility-target:** for-author

**Evidence:** `once step 1 has started a check of W (so added before step 9's land, and in step 7's rerun), a line saying that this check had not ended when the entry was written, that it does not cover what merged after W, and that the day's record gives its result; check started or not, the last recorded result when that was not a pass (`failed at P` and its fix brief, or `not run`)`

The coverage line depends on a check having started. Two ordinary states fall outside it:

- **Skipped check, then a merge.** The `1.` line reads `unchanged since P`, and step 7 then merges a gate-code branch. Step 7 rewrites the entry for the new M ("run step 0.1's image check again, with main's commit then in M's place"). No check started and the last result was a pass, so the entry says nothing, although M holds merged code this check never ran on.
- **Check could not start.** The `1.` line reads `skipped: HC not made` or `skipped: HC not prepared`. The entry's list of non-passes names only `failed at` and `not run`, so an older pass leaves the entry silent.

Before this branch the entry never mentioned the check, so this is not worse than main. But the entry now carries warnings, so having none reads as "covered".

No gate is bypassed. The next iteration still runs the check in both states: in the first because a `gate` commit is listed, in the second because `skipped:` is not a pass form. The merged branch also passed its own loop's gate. I rate it Low, not Medium, because this is advisory text and no enforced property is violated.

**Recommendation:** Key the line on coverage, not on a check having started. For example: "unless a recorded pass covers M (the same commit, or only `chore` commits since), a line saying which commit was last checked, with what result, and that what merged after it is not covered". Add `skipped:` to the listed non-passes. This need not block the land. It can go in as a small text fix here or as a follow-up item.

## Fail-open cases tried (B1 to B3)

| Candidate | Outcome |
|---|---|
| Session dies after `running at W`, before a result | Runs: neither pass form matches (504-507). Traced |
| Result written or committed but not landed, then merged into the next WT | Runs: the block is read from the default branch "and never from WT" (500-502). Traced |
| Result land refused because another session's block is last | Decided by that block. Recovery test passes. Executed |
| Red fast set, then a green slow set run apart | Stays `failed at`; the slow result is only detail after it (1483-1496). Traced |
| Flaky failure that passes alone | Stays `failed at` (1483-1484). Traced |
| Lock timeout (exit 75), or a killed run | `not run`, so the next iteration runs. Lock timeout of the slow-set line executed; the rest traced |
| `cd HC` fails in the slow-set line | Non-zero through `&&`, so not a pass. Executed on the same shell shape |
| `passed at` inside a failure's text on the `10.` line | Runs: the pass must open right after the label (503-507). Traced |
| Pass at P while the `1.` line names another SHA | Runs: "the same P" (504). Traced |
| Step 7 merges code while the check of W runs | The next `--main-log` lists a `gate` line, so it runs. Traced |
| `10.` line of a stopped iteration carried into a later block | Skips only if the later `1.` line names the same P, which is then a real pass of P. Traced |
| Result put on the `1.` line, or on a line of its own | The gate refuses. Executed |
| Result land adds paths under `### Paths landed` while another block is appended | The merge is clean when `### Roadmap diff` separates them. Executed in a scratch repo. A conflict would be a stop, not a pass |
| Slow set run apart recurses through `health-check.bats` without the outer guard variable | No: the suite exports `HEALTH_CHECK_SKIP_BATS=1` itself (`test/scripts/health-check.bats:19`). Traced |

## Untested bypass candidates

- **An orchestrator that misreads the rules**, such as writing `passed at` after a red run. `record_kept` leaves the `10.` line's content unjudged, so no code catches it. The same trust applied to the `1.` line on main before this branch, so it is not a new class. Not testable hermetically.
- **The harness's exit notification reporting a wrong exit code.** This is harness behaviour, not repo code.

Because of these two, I make no endorsement of the skip rule as a whole.

## Endorsed claims for verification

- **Claim:** `--cycle-diff` refuses a check result written on the landed block's `1.` line or on a new line of its own, and accepts it at the head of the `10.` line, for passed, failed and not-run forms.
  **Location:** `scripts/build-loop.sh:2791-2826`; `test/scripts/build-loop-orchestrator.bats` (test "a cycle record's landed 10. line takes…")
  **Evidence:** executed
  **Verified:** the test passed (`bats -f 2026-12-23-dispatch-before-health-ends`, 5 of 5, rc 0), and I read the awk.
  **Not verified:** whether the text on the `10.` line is true; the gate does not check it.
  **route: code-fact-check**
- **Claim:** After a result land is refused because another session's block landed, putting main's copy of the record back lets the commit merge into the next iteration and land with its other files.
  **Location:** `skills/dev-cycle/SKILL.md:1501-1507`
  **Evidence:** executed
  **Verified:** the second new gate test passed.
  **Not verified:** a next iteration whose own edits touch the same questions entry as the carried commit.
  **route: code-fact-check**
- **Claim:** The slow-set command exits 75 without running the suites while another process holds the lock, and otherwise passes `--slow --jobs 8` with `HEALTH_CHECK_LOCK_HELD=1`.
  **Location:** `skills/dev-cycle/SKILL.md:1488`
  **Evidence:** executed
  **Verified:** the test ran the line with a stub runner and a one-second wait.
  **Not verified:** the real `run-tests.sh --slow` under this line.
  **route: code-fact-check**
- **Claim:** The slow-set command names the same lock file as `take_lock`: `health-check.lock` in the absolute git common directory.
  **Location:** `scripts/health-check.sh:1075-1076`; `skills/dev-cycle/SKILL.md:1488`
  **Evidence:** read-static
  **Verified:** both use `rev-parse --path-format=absolute --git-common-dir`.
  **Not verified:** the command does not repeat `take_lock`'s plain-file check on the lock path.
  **route: code-fact-check**
- **Claim:** The skill text requires the previous block to be read from the default branch, and lists a missing result, `failed at`, `not run` and a different SHA as cases that run the check.
  **Location:** `skills/dev-cycle/SKILL.md:498-507`
  **Evidence:** read-static
  **Verified:** I read the whole of step 1; the pinning test passed.
  **Not verified:** that an orchestrating session follows the text.
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec and kill, in text the diff adds

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/dev-cycle/SKILL.md:1488` (`flock … env … run-tests.sh`) | S4 | fixed line, nothing from repo text | cleared |
| `skills/dev-cycle/SKILL.md:517-518` (`kill -- -PGID`, `ps -s SID`) | the check's own IDs | "never the orchestrator's" | cleared; a setsid child outliving a stop is already accepted |
| `skills/dev-cycle/SKILL.md:1504` (`git -C WT checkout refs/heads/main -- RECORD`) | the cycle's own record path | `--` before the path | cleared |
| `skills/dev-cycle/SKILL.md:1440-1444` (`--start BRIEF` from the `10.` line) | S5 | the existing `--start` gate | cleared for the diff's text; I did not re-read `--start`'s validation |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Release entry silent about unchecked code when no check started | Low | B4 | `skills/dev-cycle/SKILL.md:325` | High on the text, Medium on impact |

## Overall Assessment

No fail-open path was found within the code paths read; endorsement claims marked read-static are pending execution verification. The skip rule accepts only listed pass forms and sends everything else to a full run, which is the direction H2 asks for. The diff does not change where gate code runs from (H1). The one gap is in advisory text to the owner. It can be fixed in place with one sentence and does not need to block the land. I found no reason to reopen the items already accepted from the earlier critic pass.

## Goal-Alignment Note

- **Success criterion:** "every design-level security or fail-open flaw the diff introduces, with severity, or a clear statement that there is none."
- **Answered:** yes. No High or Medium flaw, and one Low (finding 1). No red, missing or unrecorded result was found to read as a pass in the skip decision.
- **Out of scope:** what `health-check.sh` runs, including its exit 0 with bats missing; a deliberately hostile loop (constraints S1); the accepted items in shared2.md.
- **Escalate:** nothing. Finding 1 is the author's choice: fix now or file.
