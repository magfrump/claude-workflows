Commit: 88904037

# Security Review: feat/dispatch-before-health-ends

**Scope:** `git diff main...HEAD` (commit 88904037), with steps 0.1, 0.3, 0.5, 1, 9 and 10 of `skills/dev-cycle/SKILL.md`, `record_kept` in `scripts/build-loop.sh` and `take_lock`/`main` in `scripts/health-check.sh` read whole
**Date:** 2026-12-23
**Based on:** this pass's code fact-check results (21 verified, 6 mostly accurate, 0 incorrect), as pasted in `shared.md`

## Trust Boundary Map

```
B1: [check exit code + log in HC]             → [step 10 triage and wording]           → [`10.` line of the record]          (moved: was step 1, `1.` line)
B2: [iteration branch: result, fix brief]     → [--cycle-diff / --land-cycle]          → [record on the default branch]      (new: a third land)
B3: [last block on the default branch]        → [step 1 skip rule]                     → [no check this iteration]           (moved: two lines read, not one)
B4: [merged code, check not finished]         → [step 7 merge, step 10 dispatch]       → [main, build loops]                 (moved: before the result)
B5: [main at M, check of W pending or failed] → [release entry prose, owner's paste]   → [host install.sh, next image]       (moved)
```

```
S1: check exit code / log       — run-time        — trusted for pass/fail (H1's named interim exception); log text is data
S2: `1.` and `10.` record lines — runtime-mutable — UNTRUSTED as proof of a pass: the gate checks where they changed, not what they say
S3: --main-log class lines      — runtime-mutable — trusted against honest slips only (S1 in constraints)
S4: release entry text          — runtime-mutable — trusted by the owner for a host install decision
S5: PGID / SID of the check     — run-time        — UNTRUSTED for kill until tied to the check
```

The skip decision now joins a commit in one landed line to a verdict in another. The verdict reaches main in a separate, later land. In between, main carries `running at`, and other sessions and the owner can act on that state.

## Findings

#### 1. A known red is replaced in the release entry by "the check had not ended"

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:325`, `:1492-1493`, `:310`, `:1520-1521`
**Boundary:** B5
**Move:** 3 (error path), 4 (time of check to time of use)
**Confidence:** High on the text, Medium on the owner acting in the window
**Legibility-target:** for-author

**Evidence:**
- `:325`: "when the `1.` line reads `running at W`, a line saying that check of W had not ended when this was written and the day's record gives its result (step 10 corrects it after a failure)" [the unit goes on with the asks and the paste]
- `:1492`: "After a failure, a release entry this iteration wrote (step 0.1) is corrected to say so."
- `:310`: "whole each iteration from C, M and THE LOG … never from the old entry's text"

Iteration N's check fails and it corrects the entry. A red with a free slot starts iteration N+1 "at once". N+1 rewrites the entry whole, and its own line is `running at W2`. So the entry says only that a check has not ended, and the known failure disappears until N+1's check ends. This repeats for as long as main stays red. The entry is what the owner reads before running the host installer, and the paste itself checks no health result.

Two smaller gaps have the same root:
- **`not run`:** the entry is corrected only "after a failure". After exit 75 it still reads as if a result is coming.
- **Step 7's rewrite:** step 7 re-runs step 0.1's image check with the new M after a merge (`:1068`). The entry then offers M's gate code beside a check of W, which does not contain that merge. A later `passed at W` says nothing about the merged code, and the entry does not say so.

This is not the accepted price. That covers a red not known yet; here it is known and then dropped.

**Recommendation:** Extend the line at `:325`:
- Name the last recorded result when it is not a pass (`failed at P` with its fix brief, or `not run`).
- When M is not W, say that the check does not cover what was merged after W.
- Correct the entry "unless it passed", not only "after a failure".

This also fits the fix for fact-check claim 20 (the `1.` line is read before it is written).

#### 2. A refused result land does not always cause a run: another session's pass can hide this session's red

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1494-1495`, `:499-503`, `:423`; `docs/working/research-2026-12-23-dispatch-before-health-ends.md:33`
**Boundary:** B2, B3
**Move:** 4 (time of check to time of use), 11 (bypasses)
**Confidence:** High on the mechanism (executed), Low on frequency (needs two orchestrator sessions at once)
**Legibility-target:** for-author

**Evidence:**
- `:1494`: "Refused, the result counts as not recorded and the next iteration runs the check."
- Research doc `:33`: "If another session's block lands in between, our edit is to an earlier block and is refused. The result is then not recorded, and the check runs again."

The skip rule reads only the last block, and in this case the last block is the other session's. Sequence:
1. Sessions A and B both start at P, before either lands.
2. A lands `running at P`, then B appends its own block.
3. B's check passes and A's fails (a flake, or a failure under load).
4. A's result land is refused. The last block on main reads `passed at P`, so the next iteration skips.

A's red is then nowhere on main, which is a red read as a pass (H2). I ran the extracted `record_kept` on this shape. A's land gave "the base's text before its last ## Iteration block changed … rc=1", and the last `10.` line on main was `health check passed at P`.

There is a second effect. If A's session goes on, step 0.3 (`:423`) merges the stopped commit into the next WT. The merge is clean, but the edit to the earlier block remains. With a new block appended, `record_kept` refused again. So each later land of that session would refuse until someone reverts the line by hand. The step 10 land already had this shape, but the window grows from about a minute to the length of the check.

**Recommendation:** For the refusal that names an earlier block, tell the session to restore that block from main and write the result into its next block or a new one. The fix brief and entry correction then still land. Also correct the two sentences quoted above. A cheaper alternative is to state this as a known residual, but the "always runs" claim should not stand.

#### 3. The stop's kill relies on the check leading its own session, which the skill never says to confirm

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:516-518`
**Boundary:** B4 (S5)
**Move:** 5 (invert the access control)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "stops the check, its whole process group (`kill -- -PGID`) and then any process `ps -s SID` still lists in its session"

A Bash call does lead its own session and group in this sandbox: in my shell PID, PGID and SID were equal. The research doc observed the same for a background call. The skill also ships to other repos and harness versions. Where a call does not lead its session, `ps -s SID` would list the orchestrator and its other calls, against the step's own rule that only processes it started are stopped. I found no environment where that happens, so this is hardening only.

**Recommendation:** Add "only when SID is the check's own PID, else only the group".

#### 4. "Exit 0 alone is a pass" also covers a run that skipped its suites

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1480`; `scripts/health-check.sh:411-414`
**Boundary:** B1
**Move:** 3 (error path)
**Confidence:** High on the code; not reachable in the current image, which has bats
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `warn "bats not installed, skipping"` followed by `return` [the rest of `check_bats` runs the suites]

With `bats` or `shellcheck` missing, the script warns and can still exit 0, which is recorded as `passed at`. This existed before the branch, and changing the script is out of scope here.

**Recommendation:** File it as separate work. No change is needed on this branch.

### Already escalated by the fact-check, with a security bearing
- **Claim 13** (unbounded wait on the slow set): it fails closed. Main holds `running at` with no result, so the next iteration runs the check. The cost is that a red stays unreported while it waits.
- **Claim 12b** (`setsid` children survive a stop): they can outlive HC. `flock -o` closes the lock descriptor for the child, so they do not hold the health lock.

## What now lands or is dispatched before the result

- Before the result: step 7's merges, the first land, all step 10 dispatches and their land, and the release entry. Apart from the release entry (finding 1), I found nothing beyond the accepted price.
- Code merged in step 7 during the check is a `gate` line at the next step 0.2, because SINCE is the iteration's starting `Main at:`. It therefore forces a run.

## Bypass candidates for the skip rule (B3)

| Candidate | How checked | Outcome |
|---|---|---|
| `running at P`, no result (session died) | read | runs |
| `running at P` with `failed at P` or `not run` first on the `10.` line | read | runs |
| `passed at` later in the line, or for another SHA | read; the wording is pinned by a passing test | runs |
| Result committed but not landed, merged into WT by step 0.3 | read | runs: the block is read from the default branch |
| Previous block `skipped: HC not made` or `HC not prepared` | read | runs: neither form is a pass |
| Another session's passing block lands last | executed on `record_kept`; skip rule read | **skips: finding 2** |
| A wrong or removed result on the `10.` line | executed: removing `failed at P` gave rc=0 | lands; an honest slip here is caught by no gate (fact-check claim 7) |

## Untested bypass candidates

- An agent misreading a long `10.` line. The rule is prose, so no execution here can test it.
- `--main-log` classing a code-carrying commit as `chore`. I did not re-read its classifier. A disguised commit is out of scope (constraints S1).

## Endorsement Claims

- **Claim:** A session that dies between the check's start and the result's land, with no other session landing a block, leaves main in a state for which step 1's text says to run the check.
  **Location:** `skills/dev-cycle/SKILL.md:498-507`
  **Evidence:** read-static
  **Verified:** each death point in the research doc's table, compared with the skip rule's two accepted forms.
  **Not verified:** the interleaved case, which is finding 2, and whether an agent follows the text.
  **route: code-fact-check**
- **Claim:** The gate accepts a result added at the head of the last block's `10.` line, refuses one on the `1.` line or on a line of its own, and the iteration's three lands read as `chore`.
  **Location:** `test/scripts/build-loop-orchestrator.bats:1109`
  **Evidence:** executed
  **Verified:** the branch's three new tests, run with a filter; all passed.
  **Not verified:** the rest of that suite and the full health check, which the brief told me not to run.
  **route: code-fact-check**

## Primitive sweep

```
Primitive: process kill / subshell exec named in the changed skill text
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| SKILL.md:517 `kill -- -PGID`, `ps -s SID` | S5 | "only a process this session started" (prose) | Finding 3 |
| SKILL.md:1484 `( cd HC && scripts/run-tests.sh --slow --jobs 8 )` | HC path from WTB and a UTC time | `&&` stops on a failed cd | cleared: no outside text; runs W's tree as the check does |
```
No untrusted text reaches a shell string in the diff. The `migrations.sh` line is a constant `none:` entry.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Known red replaced by "not ended" in the release entry | Medium | B5 | `skills/dev-cycle/SKILL.md:325`, `:1492` | High / Medium |
| 2 | Refused result land plus another session's pass causes a skip | Medium | B2, B3 | `skills/dev-cycle/SKILL.md:1494` | High / Low |
| 3 | Stop's kill assumes the check leads its session | Informational | B4 | `skills/dev-cycle/SKILL.md:517` | Medium |
| 4 | Exit 0 can include skipped suites (existed before) | Informational | B1 | `skills/dev-cycle/SKILL.md:1480` | High |

## Overall Assessment

The skip rule fails closed for a single session: every missing, red or mismatched result I traced leads to a run. Both Medium findings are at its edges and can be fixed in the skill's text, with no gate or design change. Finding 1 matters most: it needs only one session, and it affects the text the owner reads before a host install. Apart from these findings, there are no others within the code paths read; the endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a security review report of the branch diff, structured per the security-reviewer skill."
- **Answered:** Can a red or missing result be read as a pass? Not with one session; yes with two interleaved sessions (finding 2). What lands or is dispatched before the result is listed above; the release entry is the one place that goes beyond the accepted price (finding 1).
- **Out of scope:** the accepted price itself, what the check runs (finding 4), and hostile authors (constraints S1).
- **Escalate:** nothing meets the HALT bar. The orchestrator should decide whether finding 2 is fixed or recorded as a residual, and fix finding 1 together with fact-check claim 20.

Probe files are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-dispatch-before-health-ends/sec`. No probe process is left running, and I edited nothing in the checkout.
