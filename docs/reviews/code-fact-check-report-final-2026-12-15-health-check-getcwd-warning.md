Commit: 40aa0f2c
# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-health-check-getcwd-warning`)
**Scope:** full branch `09be70c8..40aa0f2c` (test/ and docs/working/; the pass-1 files in docs/reviews/ were context only) plus the five commit messages
**Checked:** 2026-12-15
**Commit:** 40aa0f2c
**Replication:** k=3
**Total claims checked:** 31 clusters (r1 28 claims, r2 29, r3 30, clustered on file, line range and substance)
**Summary:** 29 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable (merged most-severe-wins)

Merged by the orchestrator from `code-fact-check-report-final-r{1,2,3}-2026-12-15-health-check-getcwd-warning.md`. The two clusters needing attention have full claim sections below. The 29 Verified clusters are listed in the Verdict stability table with their per-replicate verdicts; each one's evidence and Scope line are in the replicate reports, and none carries a caveat naming a risk beyond the annotations quoted here.

---

## Claim 1: "No test added or changed a stub; the changed lines are a `cd /` and comments, and cc-verify.bats's one-line teardown is split across lines with the same commands in the same order."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of changed line kinds against `git diff 09be70c8..40aa0f2c -- test`; does not establish any change in the lint result (the lint at 40aa0f2c still exits 0, 140 files).
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1+r2+r3: "true when 0a6fc9a9 wrote it; 9756087e later added the non-comment line `TEST_TMPDIR=` at `test/cc-isolated-functions.bats:24`, which the list omits; the Fix section names it." · r2: "Low severity: name the line in the list or limit the sentence to the teardown changes."

The sentence predates 9756087e, which added `TEST_TMPDIR=` as the first line of cc-isolated-functions' `setup()`.

**Evidence:** `test/cc-isolated-functions.bats:21-24` at 40aa0f2c; `git show 9756087e`

**Legibility-target:** for-author

---

## Claim 2: Proposed guide line: "... in a Claude Code shell `rm` is a `/bin/sh` script that prints `sh: 0: getcwd() failed` from a deleted cwd, once per test, in every health-check log."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:92`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism (executed probe with and without the rm guard); does not establish that every health-check run prints it (only runs from a Claude Code shell do).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "'in every health-check log' holds only for runs from a Claude Code shell (the doc's own :15); say 'once per test that ends in that dir, in every health-check log run from a Claude Code shell'."

**Evidence:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:15`; probe logs in fc-final-r3/

**Legibility-target:** for-author

---

## Escalations

None. No replicate's Goal-Alignment Escalate item named a critic. r3 noted the brief's Status line is still open (orchestrator: set in the final change). r1 noted a relative TMPDIR as not established (already pass-1 security F2, rubric C1).

## Verdict stability

31 clusters. 30 agreed across every replicate that reported them; 1 disagreed (Claim 2: r1=Verified, r2=Verified, r3=Mostly accurate). Agreement rate 30/31 = 96.8%.

| Cluster (substance) | r1 | r2 | r3 |
|---|---|---|---|
| Problem framing (bats exit trap, not a background call) | — | Verified | Verified |
| Project state (110 at cd05da1f; 09be70c8 no test change) | Verified | Verified | Verified |
| Failure-pattern grep and skip lines | Verified | Verified | Verified |
| Warning only in a Claude Code shell; /bin/rm is ELF | Verified | Verified | Verified |
| Reproduction command (2 before, 0 after) | Verified | Verified | Verified |
| 126 fast suites run one at a time; basename collisions 0 | Verified | Verified | Verified |
| Per-file counts 49/37/10/5/5/2/2 = 110 | Verified | Verified | Verified |
| stderr vs TAP interleave; test numbers approximate | Verified | Verified | Verified |
| setup cd lines 19, 19, 28 | Verified | Verified | Verified |
| Test and line numbers (cc-isolated 118, cc-verify 157/265, gtw 1014) | Verified | Verified | Verified |
| Four-line probe output with and without the guard | Verified | Verified | Verified |
| bats_exit_trap `rm -f "$BATS_OUT"`; rm guard `#!/bin/sh`; sh shim never fired | Verified | Verified | Verified |
| Trigger in tests, printer rm guard, caller bats | — | Verified | Verified |
| Fix: `cd /` in each teardown; assertions kept; test 90 covered | Verified | Verified | Verified |
| cc-isolated setup hardening (9756087e) and its rationale | Verified | Verified | Verified |
| Design notes | Verified | Verified | Verified |
| Seven suites alone: 0 getcwd; 37/213/48/15/5/49/118 ok | Verified | Verified | Verified |
| hermeticity-lint exit 0, 140 files | Verified | Verified | Verified |
| Changed-lines list (Claim 1 above) | Stale | Stale | Stale |
| confine-tests --probe exit 3, quoted line | Verified | Verified | Verified |
| Health check: exit 0, 2870 ok, 0 not ok, 0 getcwd | Verified | Verified | Verified |
| Proposed guide line (Claim 2 above) | Verified | Verified | Mostly accurate |
| Standing ⚠ advisories list | — | — | Verified |
| Teardown comment (seven copies) | Verified | Verified | Verified |
| Setup comment `TEST_TMPDIR=` (`chmod -R ""` fails, swallowed; `rm -rf ""` no-op; canary kept) | Verified | Verified | Verified |
| cc-verify split teardown keeps commands and status | Verified | Verified | — (in Fix cluster) |
| Commit 49977f32 message | Verified | Verified | Verified |
| Commit 774f3759 message | Verified | Verified | Verified |
| Commit 0a6fc9a9 message | Verified | Verified | Verified |
| Commit 9756087e message | Verified | Verified | Verified |
| Commit 40aa0f2c message | Verified | Verified | Verified |

Replicate annotations on Verified clusters, by union: r1+r2+r3: "the health log names no commit; its timestamp falls between 49977f32 and 774f3759" (health-check cluster). r3: "`rm -rf \"\"` could not be run (Claude Code's rm safety check refused it); the verdict rests on an empty path naming no file" (setup-comment cluster; r1 and r2 ran it: exit 0, nothing removed). r1: "four of the seven suites were not run without the rm guard". r1+r2+r3: "the other ~119 fast suites were not re-run; the seven-suite sum of 110 bears on that row".
