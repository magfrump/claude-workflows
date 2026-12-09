Commit: 824f2d66
Loop closed at 824f2d66
Loop-pass short-circuit: used at fea67298
Fact-check runs: 3, 3, 3, 3, 3

# Code Review Rubric

**Scope:** `feat/test-run-resume`, `main...HEAD` (6 files, +474/−23) | **Reviewed:** 2026-12-08 | **Status: 🟡 PASSES WITH CONCERNS** — final confirming pass at 824f2d66 (k=3, all four critics): 0 red, 2 amber (A23, A24, comment wording, fixed after the close in comment-only 1fcc33b3)

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The advice for stopping a stuck run, "`kill -TERM` on its bats process", does not stop it. The top `bats` traps only INT and runs `bats-exec-suite` as a child, so a TERM to that one PID ends it while the suite, the hung test and the `.bats/lock` flock all live on. The report then still says "(in progress)", and the `--resume` it recommends exits 1. The new tests pass only because `timeout` signals the whole process group. Executed by r2 and r3. | Correctness / operator guidance | Incorrect (high), behavioral: the report prints this advice at run time | Fact-check (Claim 1); api-consistency F1 repeats it | `scripts/test-run-report.sh:137`, `scripts/run-tests.sh:49`, `docs/working/questions.md:166` | for-author | — | ✅ Fixed (f4f3fe78) |
| R2 | `run_log_decode` garbles failed-test names. A wide code point loses its first two hex digits to an ASCII lookup (an em dash, `-2014`, prints as " 14", and `…` as " 26"), and bats' double-encoded `_` (`-2d5f`) prints as `-5f`. 198 test names in the suite contain non-ASCII characters, and 67 contain `_`. The comment claims these are left as bats wrote them. Executed by all three replicates. | Correctness | Incorrect (high), behavioral | Fact-check (Claims 2, 3) | `scripts/lib/run-log.sh:59` | for-author | — | ✅ Fixed (f4f3fe78) |
| R3 | `run_log_folded` told its inputs apart with `NR == FNR`. With an empty prev-log, which bats leaves when a `--failed` run is killed before its first test ends, every line of the newest log was consumed as prev and nothing printed. So after the `--resume` that finishes such a run, the report says "Recorded 0 of N" and `--failed` refuses. Introduced by the fix round (`run_log_results` folds over prev-log for every count). Executed end to end. | Correctness | Incorrect (high), behavioral | Fact-check pass 2 (Claim 1, r3) | `scripts/lib/run-log.sh:41` | for-author | — | ✅ Fixed (d4f0ae69) |
| R4 | The report and the runner each decided on their own whether a log is finished. For a log whose count is complete but which holds unresolved `status-filtered missed` lines (an earlier log of the chain removed), the report said "Every test passed." or advised `--failed`, and `--resume` said "nothing to resume … --failed re-runs its failures". `--failed` refuses that log. This is pass-1 A2 drift again: the count was shared, the decision was not. Executed. | Correctness / API | Incorrect (high), behavioral; Coupling | Fact-check pass 3 (Claim 1, r2); architecture F1; API-consistency F1, F2; security F1 (info) | `scripts/test-run-report.sh:150-156`, `scripts/run-tests.sh:341-350` | for-author | — | ✅ Fixed (fe6e2ec7) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `--resume` hands bats every file in `.bats/last-run` after only a `-f` check, while FILE arguments must resolve under `test/` (`run-tests.sh:240-246`). Honest-slip trigger: a checkout copied together with its `.bats/` resumes the original checkout's suites as its own (executed). | Security | Medium | security-reviewer F1 | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A2 | Run-record rules are coded twice: the runner and the report each parse `last-run`, count recorded tests (`sort -u` in one, a last-wins map in the other) and decide "complete". The report's Next advice can drift from what the runner accepts. | Architecture | Coupling | architecture-review F1 | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A3 | "One fold level is enough" assumes run logs are never pruned (override C7) and that only the runner writes filtered logs. If the chain breaks, `--failed` silently skips a file whose earlier failure survives only as an unresolved `status-filtered missed` line. | Architecture | Coupling | architecture-review F2 | for-author | C7 (2026-09-28, logs never pruned, Won't-Fix): this fold now depends on it | ✅ Fixed (f4f3fe78) | — |
| A4 | "Folding changes no outcome for --failed" holds only for a log written by `--failed`. For a resumed log, folding does change what `--failed` picks, which is its purpose. | Docs | Mostly accurate | Fact-check (Claim 4) | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A5 | "A chain of resumes ends in a log that holds every test's result" holds once that log is folded. Tests bats writes no line for (a failed `setup_file`, an unparsable file) never get a result. | Docs | Mostly accurate | Fact-check (Claim 5) | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A6 | `run_log_newest` says it picks "as bats picks it", but it lists only `*.log` files, while bats takes the first entry of `ls -1r` whatever its name. | Docs | Mostly accurate | Fact-check (Claim 6) | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A7 | The log-line comment omits bats' carry-over of earlier `status-filtered` lines, and `run_log_folded`'s "printed once" holds only for resolved tests (Stage 2.5 note). | Docs | Mostly accurate | Fact-check (Claim 7, submitted Claim 19 note) | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A8 | "About 5 s" for the report's per-file `bats --count` is 11–17 s measured on the real suite. Starting one bats per file is the cost. Convergence: fact-check + performance F1 (Low). | Docs / Performance | Mostly accurate; perf Low | Fact-check (Claim 8) + performance-reviewer F1 | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A9 | The report's exit-status line omits exit 2 for a bad argument. | Docs | Mostly accurate | Fact-check (Claim 9); api-consistency F4 | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A10 | The `kill_hung_run` comment says "alpha + hang", but the helper runs whatever files the caller passes. | Docs | Mostly accurate | Fact-check (Claim 10) | for-author | — | ✅ Fixed (f4f3fe78) | — |
| A11 | The new leaf-kill advice says "bats records it failed and goes on". bats records whatever the test then returns: a test that waits on a background job (the branch's own `hang_fixture`), or runs the command under `run` or `\|\| true`, is recorded as **passed**, and `--failed` then never re-runs it. Executed. | Operator guidance | Incorrect (medium) on help/advice text | Fact-check pass 2 (Claim 2; r1 I, r2 MA, r3 V) | for-author | — | ✅ Fixed (d4f0ae69) | — |
| A12 | f4f3fe78's body says "the fast suite (2481 ok, --jobs 8)", but the fast suite holds 2435. 2481 was the gate file's whole `^ok` count, run-tests.bats and eval-helpers-gating.bats included. It misstates a gate result. | Records | Incorrect (high) | Fact-check pass 2 (Claim 3) | for-author | — | ✅ Fixed (d4f0ae69) | — |
| A13 | `run_log_count`/`run_log_names` miss bats' `fn() { # @test` form, and the count ERE drops the `(.*)$` tail (it counts a line with an invalid UTF-8 byte that bats does not). No repo file uses either today. | Correctness | Mostly accurate | Fact-check pass 2 (Claim 4) | for-author | — | ✅ Fixed (d4f0ae69) | — |
| A14 | f4f3fe78 calls `run_log_results` "the one reader", but the runner's `--failed` file pick still reads `failed` lines straight from the log. | Architecture / docs | Mostly accurate | Fact-check pass 2 (Claim 5) | for-author | — | ✅ Fixed (d4f0ae69) | — |
| A15 | `.bats/last-run`'s layout was parsed at six sites in three files. | Architecture | Minor | architecture F2 | for-author | — | ✅ Fixed (fe6e2ec7) | — |
| A16 | Stale text: guide line 144 ("`--help` says how", "prints little until it ends"); the run-tests.sh:485 comment; the encoder example (C14 not actually fixed); the empty-log wording; the report's exit-0 header. | Docs | Stale / Incorrect / Mostly accurate | Fact-check pass 3 (Claims 2-6); API-consistency F3, F8 | for-author | — | ✅ Fixed (fe6e2ec7) | — |
| A17 | The report's mid-run Next line ends with a bare `--resume`, not "under the same wrapper". After a confined run, the rest would run unconfined. | API | Minor | API-consistency F4 | for-author | — | ✅ Fixed (fe6e2ec7) | — |
| A18 | `run_log_verdict` tested the count before the unresolved line. A log both short and unresolved was "partial": the report and `--failed` advised `--resume`, which ran to the end before everything refused, and bats carries such a line into every later resume. | API / Correctness | Inconsistent (high); Minor | API F1; architecture F1; fact-check Claim 2 (r3) | for-author | — | ✅ Fixed (8d2abc86) | — |
| A19 | A failed setup_file leaves its tests without a result that no resume fills in. The verdict stays "partial", and the report kept advising `--resume` with "(stopped before its end)" and "0 failed". | API | Inconsistent (high); Minor | API F2; architecture F2; fact-check Claim 2 (r1) | for-author | — | ✅ Fixed (8d2abc86) | — |
| A20 | The `^[0-9]+$` count guard let `expected=08`/`09` (invalid octal) or a 20-digit value through, making the verdict "complete" whatever the count. Only a hand edit reaches it. | Security | Informational (executed) | security F1 | for-author | — | ✅ Fixed (8d2abc86) | — |
| A21 | The guide's "pipe into tail or grep" is wrong for grep. The `--resume` help's exit-1 list is inexact. The empty-log, encoder-locale and report-header wording, the report's no-log message, the runner's "no longer in <prev>", the test title, and the report's unresolved display count (it counted `status-filtered failed`) all needed fixes. | Docs / API | Incorrect + Mostly accurate | fact-check Claims 1, 3, 4; API F3, F4; architecture (out-of-scope notes) | for-author | — | ✅ Fixed (8d2abc86) | — |
| A22 | `run_log_field` puts its key in a sed script; every caller passes a literal. | Security | Informational (latent) | security F2 | for-author | — | ✅ Fixed (8d2abc86) | — |
| A23 | `scripts/run-tests.sh` says only `--failed` exits 1 when `.bats/` cannot be written (header line 95) and only `--failed` will not see an unrecorded run (warning, line 283). `--resume` (and the report) behave the same, and the --resume help's exit-1 list omitted the case. | Docs / API | Minor; Mostly accurate | API F1 at 824f2d66; fact-check Claim 2 | for-author | — | ✅ Fixed (1fcc33b3, comment-only, after the close) | — |
| A24 | "Resumed logs": "A line it cannot resolve may hide a failure … refuse that log". Only an unresolved `status-filtered missed` line is refused; an unresolved `failed` one was a pass. | Docs | Minor; Mostly accurate | API F2 at 824f2d66; fact-check Claim 1 | for-author | — | ✅ Fixed (1fcc33b3, comment-only, after the close) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `--failed`'s refusal now says "run --resume to finish it" even when the cause is a failed `setup_file` or an unparsable file, which `--resume` will hit again. | api-consistency F2 | Minor | for-author | — | Fixed |
| C2 | "--resume: <file> no longer exists; left out" goes to stdout with no `WARNING:`; the runner's other warnings use stderr. | api-consistency F3 | Minor | for-author | — | Fixed |
| C3 | `scripts/lib/run-log.sh` has no shebang; the other 12 lib files have one. | api-consistency F5 | Minor | for-author | — | Fixed |
| C4 | `run-log.sh` is easy to confuse with `runtime-log.sh` in the same directory. | api-consistency F8 | Informational | for-author | — | Fixed |
| C5 | `guides/test-hermeticity.md:139` still shows the bare confined `--all` run, and mentions neither the report nor `--resume`. | api-consistency F9 | Informational | for-author | — | Fixed |
| C6 | Q-429's "rerun the same line with --resume" overwrites `.bats/q429-run.out` (`>`). | api-consistency F10; fact-check r1 annotation | Informational | for-author | — | Fixed |
| C7 | The fold's temp file is left behind on a write failure (no trap), and a folded log becomes mode 0600 from `mktemp`. The original log is safe (executed). | security-reviewer F2 | Informational | for-author | — | Fixed |
| C8 | The report reads `last-run` and the log without the lock, so it can mix two runs (display only). Its lock probe can make a starting run exit 1 (documented, fails closed). | security-reviewer F3, F4 | Informational | for-author | — | Won't-Fix (override-log row 2026-12-08) |
| C9 | `awk -v f="$f"` processes backslash escapes, so a path with a backslash miscounts (display only). | security-reviewer F5 | Informational | for-author | — | Fixed |
| C10 | The per-file awk rescans every result line for every file (0.25 s measured). | performance-reviewer F2 | Informational | for-author | — | Fixed |
| C11 | `last-run` stores only the total count, so the report's per-file totals come from the files as they are now and can disagree after a suite edit. | architecture-review F3 | Minor | for-author | — | Won't-Fix (override-log row 2026-12-08) |
| C12 | The three exclusive modes are two booleans checked in eight places; one `mode` variable would be simpler. | architecture-review F4 | Minor | for-author | — | Won't-Fix (override-log row 2026-12-08) |
| C13 | The commit body's "after a resume, --failed would re-run every earlier pass" is imprecise. Without the fold, earlier failures are dropped and earlier passes re-run only in files with new failures. (Loop's own record.) | Fact-check (Claim 15, r3 sub-claim) | Mostly accurate | for-author | — | Won't-Fix (override-log row 2026-12-08) |
| C14 | The encoder comment's ambiguity example "-20 followed by 14" cannot occur (a space encodes as `_`). | Fact-check pass 2 (Claim 6) | Mostly accurate | for-author | — | Fixed (fe6e2ec7; the d4f0ae69 example was not real) |
| C15 | f4f3fe78's "all 2847 tests" is 2850 at that commit (it adds 3); 0 differences holds. 5f42828d's "shows encoded" note was already corrected in f4f3fe78. (Loop's own records.) | Fact-check pass 2 (Claim 7) | Mostly accurate | for-author | — | Won't-Fix (loop's own record; corrected in d4f0ae69's body) |
| C16 | Whether a host TERM to the run's process group ends a run under `scripts/confine-tests.sh` (bwrap `--unshare-pid` runs an init inside the namespace) and frees the lock cannot be checked in the sandbox. | Fact-check pass 2 (Claim 9) | Unverifiable | for-author | — | Deferred (host check during the Q-429 run) |
| C17 | `run_log_count` is now a bash read loop, about 10x slower than `grep -c`. The report takes about 2.4 s. That is the price of matching bats exactly. | performance F1 | Informational | for-author | — | Won't-Fix (exactness over 1.7 s for a by-hand report; also covers performance F1 at 4ad9bf7c, the per-failing-file name lookup) |
| C18 | Advising a TERM to the process group would also hit the caller's group when the run was started from a non-interactive shell. | security F2 | Informational | for-author | — | Won't-Fix (Q-429 runs from an interactive terminal) |
| C19 | Smaller report/runner gaps: (a) the report suggests `--resume` where it exits 1 (all files gone, or one outside test/); (b) `expected=?` reads "stopped before its end"; (c) "1 failed tests" against the runner's `test(s)`. | API-consistency F5-F7 | Informational | for-author | — | Won't-Fix (each is followed by the runner's own clear message; no wrong action) |
| C20 | d4f0ae69 says "run-tests.bats re-run after it, 1..47", but 1..47 is the plan line of run-tests.bats and eval-helpers-gating run together. (Loop's own record.) | Fact-check pass 3 (Claim 7) | Mostly accurate | for-author | — | Won't-Fix (corrected in the next fix commit's body) |
| C21 | The report's label repeats the verdict's count check, deliberately and with a comment; they agree in every probed case. Move it into the library (with the last-run writer, architecture F3 at 4ad9bf7c) when the partial rule or the last-run format next changes. | architecture F1 at 824f2d66 | Informational | for-author | — | Deferred (next change to the partial rule or last-run format) |
| C22 | `--resume`'s banner lists every file of the run, `--failed`'s only those it runs; a read-only `.bats/` gives a raw `mktemp` error, with the right exit code. | API F3, F4 at 824f2d66 | Informational | for-author | — | Won't-Fix (cosmetic; needs a deliberate chmod) |
| C23 | The verdict's "partial" causes omit a missing or invalid count and a suite edited after the run; for `expected=?` the label does not name "a file did not parse" (the Next line and `--failed` do); after a TERM to bats alone, bats exits but the lock and the rest stay. | fact-check Claim 2; architecture (out of scope) | Mostly accurate | for-author | — | Fixed (1fcc33b3, comment-only, after the close) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/u1-run-tests` / 2026-09-28 (C5) | No `locale` binary → runner pins `C` | 🟢 → Won't-Fix | `locale` always in image | Not applicable; not re-flagged. |
| `feat/u1-run-tests` / 2026-09-28 (C7) | Run logs never pruned | 🟢 → Won't-Fix | logs small, gitignored | Inherited, but A3 records that the fold now depends on it; the revisit trigger ("log count breaks or slows --failed") should add "or pruning is added". |
| `feat/u1-run-tests` / 2026-09-28 (C9) | GNU `find -printf`, bash ≥ 4.4 | 🟢 → Won't-Fix | GNU/bash 5 only | Inherited (`run_log_newest` keeps `find -printf`). |
| `feat/u1-run-tests` / 2026-09-28 (F1 remainder) | Failing `teardown_file` hides failures from `--failed` | 🟡 → Acknowledged | documented limit | Inherited; it applies to resumed logs too. |
| `feat/u1-run-tests` / 2026-09-28 (K6) | Leftover process keeps `.bats/lock` | 🟢 → Won't-Fix | intended | Inherited. R1 is the same mechanism hit by the TERM advice; it is filed because the advice is wrong, not the lock. |
| `feat/u1-run-tests` / 2026-09-28 (K7) | Read-only lock warning names the log dir | 🟢 → Won't-Fix | wording only | Not applicable. |
| `feat/u1-run-tests` / 2026-09-28 (K8) | Anchor makes bats look for `setup_suite.bash` in `.bats/` | 🟢 → Defer | none exists | Inherited. |
| `feat/u1-run-tests` / 2026-09-28 (K9) | Report-gated suite left out of `--failed` | 🟢 → Won't-Fix | NOT RUN lists it | Inherited (`--resume` runs the same gating). |
| `feat/run-tests-jobs` / 2026-09-30 | install.sh `/proc` scan under `--jobs` | 🟡 → Acknowledged | measured | Not applicable. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The fold runs only while the run lock is held | ✅ Confirmed | FC submitted Claim 18 (executed): with the lock held, `--resume` exits 1 and the log's sha256 is unchanged | security-reviewer, verified | for-orchestrator-synthesis |
| The fold never turns an unresolved line into `passed` | ✅ Confirmed | FC submitted Claim 19 (executed); `scripts/lib/run-log.sh` "if (t in r) { if (!(t in shown)) print r[t]" | security-reviewer, verified | for-orchestrator-synthesis |
| One fold level suffices for runner-started chains; the mutation fails both fold tests | ✅ Confirmed | FC Claim 11 (executed, k=3 unanimous) | Fact-check | for-orchestrator-synthesis |
| `bats --count` runs no suite code (the report runs outside confinement) | ✅ Confirmed | FC submitted Claim 17 (executed: seven run-markers, none created by `--count`) | security-reviewer, verified | for-orchestrator-synthesis |
| Finished files must still go to bats under `--resume`, and they run no `setup_file` or tests | ✅ Confirmed | FC submitted Claim 20 (executed) | performance-reviewer, verified | for-orchestrator-synthesis |
| `--resume` exit codes 1/0/2, `--jobs`, Ctrl-C log deletion | ✅ Confirmed | FC Claim 13 (executed); `/usr/libexec/bats-core/bats-exec-suite:355-358` `rm "$BATS_RUNLOG_FILE"` | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran at d6fb1187 (`*-review-2026-12-08-test-run-resume-final.md`) at 4ad9bf7c (`*-review-2026-12-08-test-run-resume-4ad9bf7c.md`) and at 824f2d66 (`*-824f2d66.md`). The fea67298 pass skipped them through the loop-pass short-circuit.

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/test-run-report.sh:134-140` | FC Claim 1, api-consistency F1, performance (out-of-scope note) | distinct defects: FC Claim 1 already states the mechanism and the fix; the others repeat it |
| 2 | `scripts/test-run-report.sh:21-22, 99-114` | FC Claim 8, performance F1/F2, architecture F3 | distinct defects: performance F1 states the mechanism (one bats per file) and a fix; F3 is a separate staleness question |
| 3 | `scripts/run-tests.sh:300-320` | FC Claims 4/5, architecture F2, api-consistency F2 | distinct defects: wording (4/5), retention dependency (F2) and message routing (api F2) are independent |

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.

Correction 2026-12-09 (post-hoc review, branch `review/post-hoc-test-run-resume`): row A11's `|| true` escaped as `\|\| true`, so the row has the 9 cells of its header (the gate read 11). No verdict or claim changed.
