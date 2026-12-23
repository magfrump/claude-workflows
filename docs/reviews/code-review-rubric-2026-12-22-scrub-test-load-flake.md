Commit: 421bc4b7
Loop closed at 421bc4b7
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `main...HEAD`: pass 1 at 047b7c28 (`--loop-pass`, k=1), pass 2, the final confirming one, at 421bc4b7 (k=3), each over the full branch | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

The final pass found no red. Its ambers (A8 to A13) are wording in the research doc and one test comment, fixed after the pass and checked by hand and by the drift check, not by a third pass. No executable line has changed since 421bc4b7; the test's comment has (A11). In this file, "claim N" in rows A8 on is the merged fact-check report's number.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A comment said a scrub killed late can leave status 0. The script's `pipefail` and `-e` return the scrub's own 137 | Correctness of comment | Incorrect (doc only) | Fact-check claim 19, security finding 2 | for-author | — | ✅ Fixed | Comment and the extra check it explained removed |
| A2 | The research doc said the same in two places | Doc | Incorrect (doc only) | Fact-check claims 2, 5 | for-author | — | ✅ Fixed | Both rewritten |
| A3 | The research doc said no quiet moment was found; the watcher had found one at 21:17 | Doc | Incorrect (doc only) | Fact-check claim 6 | for-author | — | ✅ Fixed | Quiet figures added. Commit 047b7c28's message still says it; the fixing commit's message corrects it |
| A4 | The survey gave `mode1-equiv.py` a 5 s limit it strips before running | Doc | Incorrect (doc only) | Fact-check claim 14 | for-author | — | ✅ Fixed | Row corrected |
| A5 | The survey's `health-check-lock.bats` row was imprecise | Doc | Mostly accurate | Fact-check claim 15 | for-author | — | ✅ Fixed | Reworded |
| A6 | The survey missed `CC_FIREWALL_LOCK_WAIT=1`, two 20 s sleeps and the fixed waits in `install-host.bats` | Doc | Mostly accurate | Fact-check claim 16 | for-author | — | ✅ Fixed | Added |
| A7 | The comment's CPU figures held only on a busy machine | Correctness of comment | Mostly accurate | Fact-check claim 21, performance finding 3 | for-author | — | ✅ Fixed | Quiet and busy figures both given |
| A8 | The survey said load cannot fail the two `FO_TIMEOUT=1` cases in `test/cc-first-open.bats`; each `find` walk must also end within 1 s | Doc | Incorrect (doc only) | Fact-check claim 22a, pass 2 (r1, r2; r3 Verified) | for-author | — | ✅ Fixed | Moved to the table of command limits and to the watch list |
| A9 | The survey said load could fail the `tmpdir_writer` cases in `test/install-host.bats`; they would pass without testing | Doc | Incorrect (doc only) | Fact-check claim 21b, pass 2 (r2; r1, r3 Verified) | for-author | — | ✅ Fixed | — |
| A10 | Two commit messages are wrong: 047b7c28 "No idle machine was available", a3b038c1 "Size: 21 code lines" (it is 19) | Commit message | Incorrect (commit message) | Fact-check claims 29, 31, pass 2 (r2) | for-author | — | ✅ Fixed: corrected in the messages of a3b038c1 and 421bc4b7 | History is not rewritten |
| A11 | The comment gave 1.2 s of CPU on a quiet machine; the readings are 1.24 to 1.38 s | Correctness of comment | Mostly accurate | Fact-check claim 27, pass 2 (r1, r2; r3 Verified) | for-author | — | ✅ Fixed | Now "1.2 to 1.4 s" |
| A12 | Run counts (17 and 7, should be 19 and 6), "busy throughout", and what round 4 ran | Doc | Mostly accurate | Fact-check claims 8, 10a, 33, pass 2 | for-author | — | ✅ Fixed | — |
| A13 | Two superlatives in the survey, and the drafted failure-pattern entry lacked its marker and date | Doc | Mostly accurate | Fact-check claims 24, 34, pass 2 | for-author | — | ✅ Fixed | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Slow work spread over many processes, or slow without CPU, passes unless it reaches 300 s: `ulimit -t` counts CPU per process | performance 1, security 1 | Low | for-author | — | ✅ Fixed (stated in the comment and the research doc) |
| C2 | A blocking hang holds a test slot for 300 s; 120 would do | performance 2 | Low | for-author | — | Won't-Fix: the slowest good run took 28.5 s at load 64, and 300 keeps the wall limit out of reach of load. Revisit if a hang here ever costs a health-check run |
| C3 | The limit on the 80 KB run cannot tell a fast scrub from a slow one; nor could `timeout 20` | performance 4 | Informational | for-orchestrator-synthesis | — | Won't-Fix: its output check is the point; the limit only ends a hang. Revisit if that fixture changes |
| C4 | A scrub up to about 9 times slower passes on a quiet machine | performance 5 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the same as before in kind; the test targets the old algorithm. Revisit if a smaller slowdown ever matters |
| C5 | Five earlier runs in the same test have no time limit | performance 6 | Informational | for-orchestrator-synthesis | — | Won't-Fix: not changed by this branch, no hang seen. Revisit if one hangs |
| C6 | The timing tables' raw output was not kept | Fact-check claim 7 | Unverifiable | for-author | — | Won't-Fix: the fact-check reproduced the pattern. Revisit if the 12 s limit is retuned |
| C7 | Load on the Windows side of WSL2 may count as the scrub's CPU time; not measured | performance 1, pass 2 | Low | for-author | — | ✅ Fixed (stated in the research doc) |
| C8 | A helper killed at the CPU limit inside a `\|\| true` leaves status 0 | performance 2, pass 2 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the scrub is not in such a construct. Revisit if the digest gains a costly helper that is |
| C9 | The 1200-line run checks only the status, so a scrub that gives up on deep nesting passes; `main` has the same gap | security 2, pass 2 | Informational | for-orchestrator-synthesis | — | Won't-Fix here: the brief keeps the assertions as they are. The follow-up is in the research doc's "For the dev cycle" |
| C10 | Some figures of claims 9b, 10c, 12b and 13b are in no saved output | Fact-check, pass 2 (r1, r2; r3 found them in the session transcript) | Unverifiable | for-author | — | Won't-Fix: as C6 |

---

## ↩️ Considered Overrides

Scan: pre-filter, 191 of 1099 rows

No prior overrides matched this diff.

The installed pre-filter was missing (`~/.claude/scripts/override-log-prefilter.py`), so `main`'s copy ran.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A scrub over the CPU limit fails the run with 137, also when it is killed after the digest's body ended | ✅ Confirmed | claim 7, executed by all three replicates | Fact-check | for-orchestrator-synthesis |
| The old algorithm fails the test on a quiet and on a busy machine | ✅ Confirmed | `test/scripts/dev-cycle.bats:184`: claims 13a and 39, executed | Fact-check; performance, submitted claim | for-orchestrator-synthesis |
| A limit that cannot be set fails the test (99), and it does not outlast `bounded` | ✅ Confirmed | `test/scripts/dev-cycle.bats:173`: claims 37 and 38, executed | Security, submitted claims | for-orchestrator-synthesis |
| The script path is not re-parsed by the shell | ✅ Confirmed | `test/scripts/dev-cycle.bats:173`: claim 36, executed | Security, submitted claim | for-orchestrator-synthesis |

Claims 36 to 39 are in `docs/reviews/code-fact-check-submitted-claims-2026-12-22-scrub-test-load-flake.md`.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | the diff is one test body and a working doc |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/scripts/dev-cycle.bats:169-187` | A1, A7, C1 | distinct defects: each names its own wrong or missing statement and its fix |
| 2 | `test/scripts/dev-cycle.bats:169-184` (pass 2) | A11, C7, C8, C9 | distinct defects: a figure, an unmeasured source of load, a helper's exit status, an unchecked output |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note. 🟢 items are optional.
