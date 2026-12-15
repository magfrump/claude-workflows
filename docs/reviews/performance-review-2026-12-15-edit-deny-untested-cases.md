Commit: 47f4152d

# Performance Review: research/edit-deny-untested-cases (pass 3 of 3, final confirming pass)

**Scope:** `git diff main...HEAD` on `research/edit-deny-untested-cases` (HEAD 47f4152d), self-read. Under review: the research doc, `runs/edit-deny-probe-2026-12-15/harness/*.txt` and `results/*.txt`. The `docs/reviews/` files are this loop's own records, read as evidence only.
**Date:** 2026-12-15
**Based on:** this pass's merged Stage-1 fact-check, k=3 (`docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md`, from `-r1`, `-r2`, `-r3`, all at 47f4152d), and the rubric (`docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md`, rows C5, C13, C16-C18 and C22).

## Data Flow and Hot Paths

What changed since pass 2 (f19a5334): only the research doc (368b6af2) and the review records (47f4152d). `git diff --stat bcc931ae HEAD -- runs/` prints nothing, so the harness and `results/` are byte-identical to what passes 1 and 2 reviewed.

- `run-all.sh` runs 30 sessions one after another, each wrapped in `timeout 250 ./run-probe.sh` (`run-all.sh.txt:18`).
- Each session runs fixtures and a snapshot. Then `fakeapi.py` and `driver.py` start `claude -p` under `timeout ${QPP_TIMEOUT:-120}` (`run-probe.sh.txt:95`). A second snapshot and a copy follow, then the EXIT trap removes `T` (`:33`).
- The inputs are fixed by the command files: at most 37 calls per session.

**Path temperature: cold for everything.** A person runs the harness by hand, and nothing calls it. Every severity below is capped at Low.

**Baseline:** none measured. The doc's "under a minute here (wall clock, not recorded)" (`:61`) is Unverifiable in the fact-check (merged Claim 10), so every timing statement below is speculative.

**Rubric rows checked against the doc at 47f4152d:**

| Rubric row | What the row says | Doc text | Verdict |
|---|---|---|---|
| C5 | A timed-out session exits 0, the run goes on, and a stall costs about 60 min | `:68` "A session that hits its `timeout` (up to `QPP_TIMEOUT`, 120 s, each; about an hour if all 30 stall) still lets `run-all.sh` go on" | **Accurate.** `run-probe.sh.txt:100` records the 124 and `:106` `echo "done: $OUT"` returns 0, so `run-all.sh.txt:18`'s `\|\| { … exit 1; }` does not fire. 30 × 120 s = 3600 s. A stalled P0 aborts at the canary check (`run-all.sh.txt:23-24`), which caps the practical worst case at 29 × 120 s plus P0. That is still "about an hour". Fact-check r1 Claim 14, r2 Claim 15 and r3 Claim 17 are all Verified |
| C13 | If the outer `timeout 250` fires first, the inner `timeout` and the session survive for up to 120 s after `T` is removed | `:68` "If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s); stop them by PID" | **Accurate.** All three replicates executed it with stand-ins (r1 Claim 15, r2 Claim 16, r3 Claim 18: Verified) |
| C16 | Second orphan path: `p.wait(timeout=60)` raises without killing `claude` | `:68` "if `claude` keeps running more than 60 s after its result, `driver.py`'s `p.wait(timeout=60)` raises, `driver.py` exits without killing it, and `claude` is left re-parented with no time limit while the trap removes `T` (modelled with `sleep`, not seen with 2.1.347)" | **Accurate.** All three replicates verified it (r1 Claim 16, r2 Claim 16, r3 Claim 19). One precondition is unstated: the result must come in the session's first 60 s. Otherwise the inner `timeout` fires first, and its process-group signal stops `claude` (probe C below). Observed sessions return in seconds, so the sentence holds as written. No finding |
| C17 | C5's cost is not stated; "about a minute" is untimed | `:68` "(up to `QPP_TIMEOUT`, 120 s, each; about an hour if all 30 stall)"; `:185` "in about a minute (untimed)"; `:61` "(wall clock, not recorded)" | **Accurate.** Both pass-2 recommendations are in the doc word for word |
| C18 | The suggested asserting check would inherit the timeout and orphan paths, needs a call site (S6), and as a gate needs a deny list the change cannot edit (H1) | `:197` "(expected verdict per row, a timeout that fails the run, the child killed on a driver timeout) … It would need a call site … (constraint S6) … not the checkout's `hooks/wiring.json` (constraint H1)" | **Mostly accurate.** S6, H1, the timeout and the second orphan path are named. The outer-timeout orphan path (C13) and a timed baseline for `QPP_TIMEOUT` are not. See finding 1 |
| C22 | Submitted claim: `timeout` kills the whole process group when it expires | (rubric only) | Now executed with a stand-in (probe C). It holds for a child that stays in the group. See Endorsements |

**Probes** (scratch `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-p3/perf/probe.*`, inside a `mktemp -d` created and entered in the same command; no `claude` was run; the one survivor was stopped by PID; a final check found no `sleep 37.413` left). The stand-in for `driver.py`, `drvlike.py`, is `Popen(["sleep","37.413"])`, then `p.wait(timeout=N)`:
- C, inner timeout first: `timeout 2 python3 -I drvlike.py pidC 60` printed `timeout rc=124` and `child 1255496 gone (group signalled)`.
- D, driver wait first: `timeout 5 python3 -I drvlike.py pidD 1` printed `timeout rc=1`, `subprocess.TimeoutExpired: Command '['sleep', '37.413']' timed out after 1 seconds` and `child 1255607 ALIVE`, then `1255607       1 1255605 sleep 37.413` (PPID 1), then `stopped by PID`.

## Findings

#### 1. The asserting-check precondition names one orphan path, not both, and no timed baseline

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:197` (against `:68`)
**Move:** Trace the resource lifecycle; find the work that moved to the wrong place (manual → unattended)
**Classification:** Macro (process lifetime, at most one stray process per session) / Cold path today, a scheduled path if the check is built
**Confidence:** High (read; both paths were executed by the fact-check and by probes C and D)
**Legibility-target:** for-author
**Baseline:** no baseline available — flagged as speculative

**Evidence** (`:197`): "turning `run-all.sh` into a check that fails (expected verdict per row, a timeout that fails the run, the child killed on a driver timeout) would give their residual risk the detector it now lacks."

**Evidence** (`:68`): "If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s)"

**Evidence** (`run-all.sh.txt:18`): `timeout 250 ./run-probe.sh "$@" >/dev/null || { echo "ABORT: probe $1 failed" >&2; exit 1; }`

"The child killed on a driver timeout" closes path 2 (C16, probe D). It does not close path 1 (C13). There, the inner `timeout` has its own process group, so the outer `timeout`'s group signal never reaches it. It and the session outlive `run-probe.sh` by up to 120 s. Pass 2's finding 3 asked for "no process outlives the run", which covers both paths; the doc's narrower wording drops one. It also drops the timed pass that would size `QPP_TIMEOUT` against a recorded number. Today every timing figure in the doc is untimed (`:61`, `:185`).

Run by hand, neither gap matters: Limits already tells the person to stop survivors by PID. In an unattended check, path 1 would leave a stray `claude` for up to 120 s with no one watching, whenever a step outside the inner timeout hangs. This is a suggestion line for a future item with no brief yet, so nothing on this branch depends on it.

**Recommendation:** Optional. In `:197`, replace "the child killed on a driver timeout" with "no process outliving the run (the child killed on a driver timeout, and the session stopped when the outer timeout fires)". Add "one timed pass to set `QPP_TIMEOUT`". Alternatively, leave it for the brief of the dev cycle's item.

## Endorsements

- When the inner `timeout` itself fires, it signals its process group, so a `claude` that `driver.py` started in that group stops with the driver. This bounds path 2 to sessions whose result came in the first 60 s. Probe C, a Python parent with a `sleep` child under `timeout 2`, found the child gone. Not shown: whether `claude` 2.1.347 ever leaves the group (setsid) or ignores SIGTERM. [unverified — submitted as claim]
- The Limits statements of C5's cost, C13's orphan path and C16's orphan path match executed stand-ins in all three replicates. [fact-check: r1 Claims 14-16 — Verified; r2 Claims 15-16 — Verified; r3 Claims 17-19 — Verified]
- The harness and `results/` are byte-unchanged since pass 1, so the earlier Won't-Fix reasons still rest on current files: C6, bounded inputs; C7, the 111 KB `run-all.txt`; C9, `driver.py` identical to Appendix A. [read: `git diff --stat bcc931ae HEAD -- runs/` (empty output)]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The asserting-check precondition names path 2 but not the outer-timeout orphan path (C13) or a timed `QPP_TIMEOUT` baseline | Informational | doc `:197` | High |

## Overall Assessment

This is a cold, hand-run research harness, unchanged since pass 1. Its inputs are bounded and it has no hot path. Nothing performance-related blocks the merge.

Of the rubric rows this pass was asked to check:
- C5, C13, C16 and C17 are stated accurately in the doc. All three fact-check replicates verified them by execution.
- C16 omits one precondition (the result must come in the first 60 s), which never binds in practice.
- C18 is mostly accurate. Its precondition names one of the two orphan paths and no timed baseline (finding 1, optional).
- C22's submitted claim now has a stand-in execution behind it (probe C), still routed as a submitted claim.

No profiling is needed. The only missing number is the wall-clock time of one `run-all.sh` pass, and the doc already labels its figure untimed.

## Goal-Alignment Note
- Success criterion (verbatim): a markdown report saved to docs/reviews/performance-review-2026-12-15-edit-deny-untested-cases.md (overwrite), structured per the performance-reviewer skill.
- Answered: yes. I checked rubric C5, C13 and C16-C18 against the doc at 47f4152d (C22 too). I confirmed the harness is unchanged since bcc931ae, and probed the two timeout orderings with stand-ins.
- Out of scope:
  - The Stage-1 Incorrect on `:68`'s taint-read ordering (the guard stats the taint marker at `hooks/guard-trusted-writes.py:528` on every call). It is an accuracy and security matter in a file this branch does not change, and the security critic owns it this pass.
  - Verdict correctness and harness security.
  - Running `claude`, which the brief forbids.
- Escalate: nothing. Finding 1 is optional.
- Decisions I made:
  - I treated every path as cold, which caps severity at Low.
  - I listed C16's unstated precondition in the table instead of filing it, because it never binds at observed session times.
  - I modelled `claude` with `sleep`, so its own signal handling is not shown.
  - I did not commit, per the brief.
