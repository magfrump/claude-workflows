# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-clock-step-tests (branch fix/clock-step-tests)
**Scope:** main...HEAD at 8f6ee5f5: comments in the changed test files, the research doc, the commit messages, the rubric's Fixed and Won't-Fix rows
**Checked:** 2026-12-23
**Commit:** 8f6ee5f5
**Replication:** k=3
**Total claims checked:** 30
**Summary:** 23 verified, 6 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Merged from the three replicate reports beside this file, the most severe verdict winning. Claim numbers and text are r1's, and `P` is its scratch directory. The clock check that claims 1, 12, 20 and 28 fault was replaced in 078a0b9a, after these runs.

---

## Claim 1: Rubric rows A1, A2, C1, C2, C4: "✅ Fixed in b1ded518"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (Must Address and Consider tables)
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each fix being in b1ded518 and present at HEAD, and C1's "both frozen-clock mutants now fail"; does not establish that every frozen clock fails (Claim 20).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 1): "Covers both doc sentences at HEAD and the code A1 cites; does not establish anything about other sentences." · r2 (its claim 2): "Covers the two mutants the row means (`local SECONDS=0` and `unset SECONDS; SECONDS=0`); does not establish that every stopped clock fails (claim 21)." · r2 (its claim 3): "Covers the presence of both statements; the behaviour C2 describes is claim 26." · r3 (its claim 23): "Covers whether HEAD holds each fix; the cited `build-loop-fixtures.bash:32` is the line at d73da547 and is `:34` at HEAD." · r3 (its claim 24): "Covers the two mutants named; does not establish that C1's finding ("pass when the script's own `SECONDS` stands still, which the old ones caught") is closed for every form."

- A1: the doc now says "the two edits to gate code change the file's size" (`docs/working/research-2026-12-23-clock-step-tests.md:17`). The `docs/d.md` edit is still at `test/scripts/build-loop-orchestrator.bats:717`: "echo e > docs/d.md; commit_all land".
- A2: "The single tests are bats' own figures, by the wall clock" (research doc `:90`).
- C1: `local SECONDS=0` and `unset SECONDS; SECONDS=0` both give `not ok 1` in the new file.
- C2: "It also runs clean filters on unchanged files and stages edits hidden by" (`test/lib/build-loop-fixtures.bash:32`).
- C4: "read off the screen, between about 5 and 15, and not logged" (research doc `:86`).
- The rubric's `:32` for `commit_all` is right at its stated commit, d73da547. At HEAD the function is on `:34`.

**Evidence:** `P/fc2-r1/mut.log`, `test/lib/build-loop-fixtures.bash:27-34`, `test/cc-first-open.bats:218-219`

The verdict is r3's, on row C1: Both named mutants fail the first test. The third form in claim 2, `local -i SECONDS=0`, still passes both, so C1 is narrowed, not fully closed.

---

## Claim 2: Rubric rows C3 and C5: Won't-Fix, with their stated facts

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (Consider table)
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium (C3's figures were compared with their source, not re-measured)
**Verification mode:** static
**Scope:** Covers agreement with the performance report and with the research doc; does not establish the timings independently, or the policy that the branch "may only add commits".
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 4): "Covers the extra process, agreement with the performance report, and C5's reading of the messages; I did not re-measure the milliseconds." · r3 (its claim 25): "Covers the rows against the performance review and the commits; I did not re-measure the cost."

- C3: the performance report says "about 1 ms per `commit_all` call" and "an estimated 1.0 to 1.3 s in total over the eight suites".
- C5: the research doc does state both facts exactly. Its `:3` says the second test needs "a step of 3 s to fail, not 2". Its `:62` says the edit to `docs/d.md` "is still equal in size and relies on `commit_all`".

**Evidence:** `docs/reviews/performance-review-2026-12-23-clock-step-tests.md`, `docs/working/research-2026-12-23-clock-step-tests.md:3`, `:62`

---

## Claim 3: "All five now pass when the clock steps back 2 s, and so do nine more tests ... Outside `docs/`, only files under `test/` changed."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five tests under the steps in the doc's section 2 and the ten same-size-edit tests; does not establish safety under steps over 2 s or at every possible instant.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 5): "Covers the steps described in the doc's section 2 and the held git state in section 3; does not establish behaviour under steps of other sizes or places." · r3 (its claim 7): "Covers the five named tests and the nine others under the steps the doc describes; does not establish every possible moment for a step."

- Ten tests failed under the held git state on the old tree. I re-ran those ten: all fail on old, all pass at HEAD. Ten less the fifth test is nine.
- The other four of the five pass in the author's `ih20.out` and `sweep.out`.
- `git diff --stat main...HEAD` lists only `docs/` and `test/` paths (paraphrased — no quote available because the claim covers absence of other paths).

**Evidence:** `P/fc2-r1/step.log`, `P/ih20.out`, `P/sweep.out`

---

## Claim 4: Section 1 table, and "T38 also gained a check that each backup's stamp holds the stub's time"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:14-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each edit does; the T38 check shows, each round, that some backup holds that round's epoch, and does not re-check older stamps.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 6): "Covers what the changed tests do; does not establish that a write which keeps an old file time is seen by T8 (claim 23)." · r3 (its claim 7): "Covers the five named tests and the nine others under the steps the doc describes; does not establish every possible moment for a step."

- T8: "touch -h -d 2001-01-01" and "touch -d 2002-01-01" (`test/install-host.bats:301-302`).
- T38: "stub_date $((1700000000 + i * 100))" and `grep -qx "installed_epoch=..."` (`:798`, `:802`).
- Deadline tests: "slow() { SECONDS=$((SECONDS + 2)); }" (`test/cc-first-open.bats:55`).
- Release paste: "echo bb >" at `test/scripts/build-loop-orchestrator.bats:724` and `:769`.

**Evidence:** `test/install-host.bats:296-309`, `:794-809`, `test/cc-first-open.bats:54-55`, `test/scripts/build-loop-orchestrator.bats:723-726`, `:769`

---

## Claim 5: Section 2 table (old and new under the same step), and T38's old version failing "only by chance"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:27-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row against the logs, with the release-paste pass/fail re-run by me; does not re-measure T38's 5-in-20 rate, which depends on machine speed.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 7): "Covers the author's log and the script that made it; the 5 of 20 is one sample and I did not repeat it." · r2 (its claim 8): "Covers one step at checks 1 to 5, momentary or lasting; does not establish anything about several steps in one run." · r2 (its claim 9): "I ran the new version under the held state; the old version's two failures are from the author's log." · r3 (its claim 8): "Covers each row's result; the 3 s row, the "5 of 20" count and the old release-paste failures rest on the author's logs, not my runs."

- `ih20.out`: old T8 fails and new passes. Old T38 has 5 `not ok` in 20 runs; new has 20 `ok`.
- `sweep.out`: "old, check 2, 2 s back, once: not ok 1". The second test passes at checks 1 to 5 in both modes at 2 s. At 3 s, "old, check 1, 3 s back, stay: ... not ok 2". All new lines are `ok`.
- `orch.out`: old fails at "line 725"; with the loop dropped, "gate code after M: installed when folded at 232 columns and typed".
- The author's saved old files match 94fa711e, the merge base, byte for byte (`cmp`).

**Evidence:** `P/ih20.out`, `P/sweep.out`, `P/orch.out`, `P/fc2-r1/step.log`

---

## Claim 6: "The second `cc-first-open` test cannot fail on one 2 s step ... 4 less 2 is still over the 1 s limit"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old test, one step of 2 s or less, and the quote from earlier research; does not cover repeated steps.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 8): "Covers one step at checks 1 to 5, momentary or lasting; does not establish anything about several steps in one run." · r3 (its claim 9): "Covers one 2 s step at checks 1 to 5 of each launch; does not establish repeated or larger steps beyond the 3 s case in the author's sweep."

- The final check runs after all loops: "fo_due || true  # an overrun in the last file, record or script is reported too" (`devcontainer-config/cc-first-open.sh:317`).
- Both halves of the test make a second slow call if the first overrun is missed: two hook records, then two named entries for `a.sh`.
- The earlier doc does say "Fails when the step is put in by hand" (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:62`).

**Evidence:** `devcontainer-config/cc-first-open.sh:159-160`, `:312-317`, `P/sweep.out`

---

## Claim 7: "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds ..." with the shown output

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:40-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 here; does not establish that this caused the health-run failure, which the doc itself calls an inference.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 10): "Covers git 2.39.5 as installed here; does not establish that this caused the red health run, which the doc itself calls an inference (`:48`)." · r3 (its claim 10): "Covers the installed git 2.39.5; does not establish that this caused the original health-run failure, which the doc itself calls an inference."

Re-running `real.sh` gave the doc's lines: "a -> b: git add -A staged: nothing", "then --renormalize staged: x", "a -> bb: git add -A staged: x".

**Evidence:** `P/fc2-r1/ca.log`

---

## Claim 8: The sweep: how it held the state, 279 tests, ten old failures, none new, the suite table, and the dispatch 12 and check 10 notes

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:50-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and all ten named tests, old and new; does not establish a full new-version sweep under the final library, since four suites' new results come from an earlier build of it.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 11): "Covers the counts, the test numbers and four of the formerly failing tests re-run by me; does not establish a whole-suite pass of four suites under the final version of the library." · r3 (its claim 11): "Covers the ten listed tests at HEAD plus the whole dispatch and health-prep suites under the stepped git; the other suites' clean results rest on the author's c2 and c3 logs."

- `bats --count` over the eight suites sums to 279.
- The `old-*.tap` failures are check 10, 44, 45, 69; merge 16, 17, 23; orchestrator 33; read 6; trailer-scan 9.
- My re-run at HEAD with a rebuilt `coarse.c`: all ten pass. Dispatch 12 passes on both old and new.
- The library does what is described: `if(s->st_mtim.tv_sec<1262304000L)` is the before-2010 exception, and the index gets `t=C+10`.
- The author's final `c3` run covers four suites. The other four (orchestrator, read, trailer-scan, health-prep) passed in `c2`, before `coarse.c` was last changed at 08:05.

**Evidence:** `P/fc2-r1/step.log`, `P/old-*.tap`, `P/c2-*.tap`, `P/c3-*.tap`, `P/coarse.c`, `P/miss-old.log`

---

## Claim 9: "The fifth test's two edits to gate code have both ... Its edit to `docs/d.md` is still equal in size ... the test passed when git missed it"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the edits and the author's logged run; does not cover the claim that two options were the only viable ones.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 12): "Covers this test's edits; does not judge the choice between the two fixes." · r3 (its claim 11): "Covers the ten listed tests at HEAD plus the whole dispatch and health-prep suites under the stepped git; the other suites' clean results rest on the author's c2 and c3 logs."

`orch.out`: "old fixture with only the new sizes, stepped: ok 1". That run has the old `commit_all`, so the `docs/d.md` edit was missed and the test still passed.

**Evidence:** `P/orch.out`, `test/scripts/build-loop-orchestrator.bats:706`, `:717`, `:724`, `:769`

---

## Claim 10: Section 4 table, "Each new version still fails when the behaviour is broken"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:70-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed mutants only; the release-paste mutant fails in the first gate-code loop, so it does not show that the later edit at `:769` catches a fault by itself.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "I ran the limit-60 row, the two stopped-clock mutants and the `build-loop-check.bats` 10 row; the others are from the author's logs. Does not establish that other mutants are caught." · r3 (its claim 12): "Covers the faults the table names; does not establish other faults (see claim 2 for one the new tests miss)."

- T8 and T38 rows match `mut2.out`: every mutant is `not ok` in both versions. The deadline rows match `mut3.out`.
- I re-ran the 60 s limit and both frozen-clock mutants. All match.
- Check 10's row had no log I could find, so I ran it. With `MAIN_SHA` and `MAIN_BY_NAME` taken out of the cache key, old and new both fail with "c: -".
- With the loop dropped, the author's mutant stopped at "line 728", before the later edit.

**Evidence:** `P/mut2.out`, `P/mut3.out`, `P/orch.out`, `P/fc2-r1/mut.log`, `P/fc2-r1/step.log`

---

## Claim 11: "A first draft ... moved the clock 100 s instead of 2. It passed with the limit fixed at 60 s, which the old test caught"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour of a 100 s draft; the draft itself was not kept, so its history rests on `mut.out`, which agrees.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "I ran the limit-60 row, the two stopped-clock mutants and the `build-loop-check.bats` 10 row; the others are from the author's logs. Does not establish that other mutants are caught." · r3 (its claim 12): "Covers the faults the table names; does not establish other faults (see claim 2 for one the new tests miss)."

With `slow` set to add 100 and the limit fixed at 60, both new tests pass and both old ones fail.

**Evidence:** `P/fc2-r1/mut.log`, `P/mut.out:31-32`

---

## Claim 12: "The first test now also checks ... that the script reads bash's own `SECONDS`. The second old test caught that fault too; the second new one does not, and the first covers it."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:80`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which old and new tests catch three ways of freezing the clock; does not cover other clock sources.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 14): "Covers three ways of stopping the script's clock; does not establish how likely the third is in practice." · r3 (its claim 13): "Covers the two frozen-clock forms the author tried; does not establish "the first covers it" for every frozen clock."

True for the two ways the doc tested, and the statements about the second tests hold. "The first covers it" is too broad:

| Script's clock frozen by | Old tests 1, 2 | New test 1 | New test 2 |
|---|---|---|---|
| `local SECONDS=0` | fail, fail | fail | pass |
| `unset SECONDS; SECONDS=0` | fail, fail | fail | pass |
| `local -i SECONDS=0` | fail, fail | **pass** | pass |

**Precise version:** the first test checks that `SECONDS` has the integer attribute, which catches a frozen plain variable but not a frozen integer one.

**Evidence:** `P/fc2-r1/mut.log`, `P/mut3.out`, `test/cc-first-open.bats:218-219`

---

## Claim 13: "Neither version catches the removal of one of the three deadline checks inside the loops ... That gap was there before."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers removing one check at a time; does not cover removing two or more.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 15): "Covers removing one check at a time against these two tests; I did not run the rest of `cc-first-open.bats` with each removed." · r3 (its claim 14): "Covers removing any one of the three; does not establish removing several at once."

`mut3.out` shows `ok 1 ... ok 2` for old and new under "fo file loop", "fo record loop" and "fo named loop". The reason given matches `fo_due || true` at `devcontainer-config/cc-first-open.sh:317`.

**Evidence:** `P/mut3.out`, `devcontainer-config/cc-first-open.sh:160`, `:277`, `:312`, `:317`

---

## Claim 14a: "T93 did not fail in 20 runs with the clock alternating 2 s back every 1.5 s, with its output kept"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 20 kept outputs; does not explain the original failure.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 16): "Covers the 20 kept runs and the sum; the load is unlogged, as the doc says, and the other 24 runs rest on the earlier research doc." · r3 (its claim 15a): "Covers the 20 kept logs and the earlier doc's count; does not explain the one failure."

`P/t93/run1.tap` to `run20.tap` each hold one `ok 1 T93` line. `t93.sh` preloads `step1500.so`, whose source alternates `-2` and `0`.

**Evidence:** `P/t93/`, `P/t93.sh`, `P/step.c`

---

## Claim 14b: "The load was read off the screen, between about 5 and 15, and not logged"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:86`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the load figure; the doc already discloses that it was not logged.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Unverifiable · r2=Verified (compound) · r3=Unverifiable
**Replicate annotations:** r2 (its claim 16): "Covers the 20 kept runs and the sum; the load is unlogged, as the doc says, and the other 24 runs rest on the earlier research doc." · r3 (its claim 15b): "Covers only the load figure; the doc already says it was not logged."

No kept file records it (paraphrased — no quote available because the claim covers absence of a log). A load log from that run would be needed. No action required.

**Evidence:** `P/t93.sh`

---

## Claim 15: Section 6, the times table and the two paragraphs around it

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:90-99`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the author's logs; the "After" column was measured before b1ded518 added one more `launch` to the first deadline test.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 17): "Covers the figures against the kept logs; the "After" column was measured before b1ded518 added one launch to the first deadline test and was not re-measured." · r3 (its claim 16): "Covers the figures against the author's logs; `cc-first-open.bats` was timed before b1ded518 added one more launch to a test, so 16.6 s is not a timing of HEAD."

- Whole files: 25.6, 25.1 and 16.6 s; 186.7, 142.2 and 142.4 s. The loads at the start of each file round to 9, 2 and 3.
- T8: 2020, 1592 and 839 ms. T38: 7563, 6520 and 2386 ms. Together, against the second "before": 4.9 s less.
- "Other tests in it varied by as much": the other 103 tests total 4.7 s more in the "after" run.
- `steady.py` uses `time.CLOCK_MONOTONIC_RAW`.

**Evidence:** `P/times-before.txt`, `P/times-before2.txt`, `P/times-after.txt`, `P/ih-before2.tap`, `P/ih-after.tap`, `P/steady.py`

---

## Claim 16: "What exists", "Invariants" and "Prior art"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:103-116`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed statement at HEAD with bats 1.8.2; does not cover other bats versions.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 18): "Covers each statement in those sections; "all eight suites pass" rests on the author's full health run (rc 0, no `not ok`), not on a run of mine." · r3 (its claim 17): "Covers each statement against the code; "all eight suites pass" rests on the author's health run, and I ran no whole-repo check."

- `date` is called at `devcontainer-config/install.sh:1155` (`stamp=`) and `:1234` (`installed_epoch=`), and nowhere else.
- Its own backup is never pruned: `if [ "$d" = "$backup" ] ... then continue` (`:1244`).
- bats times tests with `ms_since_epoch=$(date +%s%N)` (`/usr/libexec/bats-core/bats-exec-test:284`).
- Rewriting a file as it was gave a new commit with no files.
- T41 writes fixed stamps: "installed_epoch=4102444900" (`test/install-host.bats:829`).

**Evidence:** `P/fc2-r1/ca.log`, `devcontainer-config/install.sh:1155`, `:1234-1249`, `test/install-host.bats:822-840`

---

## Claim 17: "Plan" and "Gotchas"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:120-127`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's refusals, the grep's hits, the `SECONDS` note and the suites passing; the full-suite result is the author's log, not my run.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 18): "Covers each statement in those sections; "all eight suites pass" rests on the author's full health run (rc 0, no `not ok`), not on a run of mine." · r3 (its claim 17): "Covers each statement against the code; "all eight suites pass" rests on the author's health run, and I ran no whole-repo check."

- The documented grep returns exactly FP-174 and FP-175, and both entries name load.
- After `unset SECONDS; SECONDS=0`, the variable read 0 after a 1.1 s sleep.
- `health1.txt` ends "All checks passed." with 2925 `ok` lines, and `health1.time` records rc 0.
- `scripts/hermeticity-lint --root .` reports "no unstubbed network spawns" (my run, output not saved).

**Evidence:** `P/fc2-r1/sec.log`, `P/fc2-r1/step.log`, `P/health1.txt`, `P/health1.time`, `docs/failure-patterns.md:316-317`

---

## Claim 18: "For the dev cycle", items 1 to 4

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:146-149`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium (item 3's remedy was read, not run)
**Verification mode:** static
**Scope:** Covers the factual parts; does not decide whether the roadmap item should close.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 19): "Covers the facts behind both items; whether to close the roadmap item is the cycle's call." · r3 (its claim 18): "Covers the roadmap item's existence, the symptom and fix, and the untested-checks gap; does not judge whether the items should be done."

- Item 1: the roadmap has "steady the four tests that fail when the clock steps". The two midnight tests' files are not in the diff.
- Item 2: matches Claim 7.
- Item 3: each loop's check stops the next slow call, so removing it changes the call count from one to two.
- Item 4: 24 earlier clean runs plus 20 here is 44.

**Evidence:** `docs/roadmap.md:57`, `devcontainer-config/cc-first-open.sh:160`, `:277`, `:312`, `docs/working/research-2026-12-23-health-suite-cost-and-clock.md`

---

## Claim 19: "SECONDS as a plain variable that moves only when slow adds the 2 s ... The real one follows the wall clock, so 2 s of sleep reads as none when that clock steps back 2 s."

**Location:** `test/cc-first-open.bats:52-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 and callers in the same shell, which `launch` is; does not cover other bash versions.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 20): "Covers bash 5.2.15 here; does not establish other bash versions." · r3 (its claim 1): "Covers bash 5.2.15 and the two helpers; does not establish other bash versions."

The probe printed "real SECONDS moved 0 after 2 s sleep and a 2 s step back" and, after unset and set, "stands: 0".

**Evidence:** `P/fc2-r1/sec.log`, `test/cc-first-open.bats:49-55`

---

## Claim 20: "First, the clock the check reads is bash's own running one (integer attribute), not one that stands still."

**Location:** `test/cc-first-open.bats:218`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the assertion at `:219` can tell apart; the script at HEAD does read the running clock, so nothing is wrong today.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 21): "Covers what line 219 tells apart; a clock stopped inside `fo_due` alone was tried once and also fails both new tests, at lines 222 and 234 (output not kept)." · r3 (its claim 2): "Covers the loss of bash's special `SECONDS` through a plain `local` or `unset`; does not establish that the clock runs, because a frozen variable declared integer passes."

- The step does fail for a plain frozen `SECONDS`: the attribute is empty after `local SECONDS=0` or `unset SECONDS; SECONDS=0`.
- The attribute does not prove the clock runs. In the probe, `local -i SECONDS=0` showed `[i]` and "moved: 0". The matching script mutant passes both new tests and fails both old ones.
- **Precise version:** the check shows `SECONDS` still has the integer attribute, which a plain variable standing in for it would lack.

**Evidence:** `P/fc2-r1/sec.log`, `P/fc2-r1/mut.log`, `test/cc-first-open.bats:215-225`

---

## Claim 21: stub_date's comment: "answers the two calls install.sh makes and refuses any other ... bats times each test with `date` too"

**Location:** `test/install-host.bats:56-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two argument strings and three refused ones; does not show that a refused call would fail the calling test.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 22): "Covers the calls T38's four installs make; a refusal prints and exits 2, and I did not check that every refusal would fail the test." · r3 (its claim 3): "Covers the installer's own `date` calls and the stub's refusals; does not establish `date` calls by other programs an install path might start."

- `-u +%s` gives 1700000100 and `-u +%Y%m%dT%H%M%SZ` gives 20231114T221500Z, both rc 0.
- `+%s`, `-u` and no arguments each give "date stub: unexpected call" with rc 2.
- `$S/clock` is on the installer's `PATH` only: `env 'PATH="$HOME/../clock:$PATH"' bash "$INSTALL"` (`:799`).

**Evidence:** `P/fc2-r1/step.log`, `test/install-host.bats:60-65`, `devcontainer-config/install.sh:1155`, `:1234`

---

## Claim 22: T8: "All that exists outside the destination is older than the stamp, and anything the install writes there is newer."

**Location:** `test/install-host.bats:298-300`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers everything under `$HOME` but the destination, which is all the assertion reads; does not cover paths outside `$HOME`, or a write that deliberately sets a time before 2002.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 23): "Covers everything under `$HOME` but the destination, which is all the test's `find` reads; does not cover an existing file overwritten with its old time kept (`cp -p`), which the old test would miss too." · r3 (its claim 4): "Covers paths under `$HOME` outside `$CLAUDE_HOME_DIR`, which is what the test's `find` reads; does not establish anything about writes outside `$HOME`."

- The `find` at `:301` starts at `$HOME` and prunes only `$CLAUDE_HOME_DIR`, as does the assertion at `:307`.
- T8 passes at HEAD. Both leak mutants fail in the author's `mut2.out`.

**Evidence:** `P/fc2-r1/mut.log`, `P/mut2.out`, `test/install-host.bats:296-309`

---

## Claim 23: T38: "each install 100 s after the last" and "The installer took its time from the stub: the prune orders by it."

**Location:** `test/install-host.bats:798`, `:801`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stamp and the prune order; does not assert the backup directory's name, which also comes from the stub.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 24): "Covers T38 only." · r3 (its claim 5): "Covers T38's four installs and the epoch in the backup stamp; does not establish ordering between equal epochs."

The prune reads `installed_epoch` back and sorts with `-k1,1nr` (`devcontainer-config/install.sh:1246-1249`). T38 passes at HEAD, and the "no stamp" and "runs backwards" mutants fail on the new `grep`.

**Evidence:** `P/fc2-r1/mut.log`, `P/mut2.out`, `devcontainer-config/install.sh:1234-1249`

---

## Claim 24: commit_all: "an empty commit when nothing changed", "--renormalize reads every tracked file again: add -A alone trusts the size and the time, in whole seconds ..."

**Location:** `test/lib/build-loop-fixtures.bash:27-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ordinary tracked files on git 2.39.5; an edit to a file marked `--skip-worktree` is still not committed, and submodules were not tried.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 25): "Covers a tracked file rewritten with the same bytes; also the doc's invariant at `:110`." · r2 (its claim 26): "Covers ordinary tracked files on git 2.39.5; does not cover submodule entries or skip-worktree files, and add -A also compares the inode, which the comment leaves out." · r3 (its claim 6): "Covers git 2.39.5 with default settings and ordinary tracked files; does not establish skip-worktree files, which `commit_all` leaves alone (my probe's edit was not staged), nor submodules."

- Rewriting a file as it was: rc 0, a new commit, no files in it.
- The missed same-size edit, and its recovery by `--renormalize`, are shown in Claim 7.
- No suite that loads this fixture uses `skip-worktree` as far as my grep of `test/scripts/*.bats` showed; the one hit is `board.bats:586`.

**Evidence:** `P/fc2-r1/ca.log`, `P/fc2-r1/step.log`

---

## Claim 25: commit_all: "It also runs clean filters on unchanged files and stages edits hidden by --assume-unchanged"

**Location:** `test/lib/build-loop-fixtures.bash:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both effects against the old form; the advice to set such state up afterwards is guidance, not checked as a rule across the suites.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 26): "Covers ordinary tracked files on git 2.39.5; does not cover submodule entries or skip-worktree files, and add -A also compares the inode, which the comment leaves out." · r3 (its claim 6): "Covers git 2.39.5 with default settings and ordinary tracked files; does not establish skip-worktree files, which `commit_all` leaves alone (my probe's edit was not staged), nor submodules."

- Assume-unchanged edit: the old form committed nothing, the new form committed `u`.
- Clean filter on an unchanged file: 0 runs with the old form, 1 with the new.

**Evidence:** `P/fc2-r1/ca.log`

---

## Claim 26: df81cc6a: "hold the clock in four tests a 2 s step back can fail"

**Location:** commit df81cc6a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the subject and body; the rest of the message is accurate.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 27): "Covers the subject line; the body and its note are right (claims 6 and 8)." · r3 (its claim 19): "Covers the subject line; the body and note are right."

A 2 s step can fail three of the four. The message's own note says so: "the second cc-first-open test cannot fail on a 2 s step, only on 3 s". Already rubric C5, Won't-Fix.

**Evidence:** `P/sweep.out`

---

## Claim 27: ceb1a6df: "the release-paste test's edits, and one direct git add, change the size"

**Location:** commit ceb1a6df
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole message; ten tests, eight suites and two suites outside the brief's Paths are all right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 28): "The size statement carries the verdict; the eight suites, the ten tests and the two outside Paths are right (claim 11)." · r3 (its claim 20): "Covers that phrase; the rest of the message (eight suites, ten tests, two outside Paths) matches claims 10 and 11."

Two of the three overwriting edits change size. The third, "echo e > docs/d.md" (`test/scripts/build-loop-orchestrator.bats:717`), does not. Already rubric C5, Won't-Fix.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:706`, `:717`, `:724`, `:769`, `P/fc2-r1/step.log`

---

## Claim 28: b1ded518: "The first one now checks the script reads bash's SECONDS ... corrects two statements in the research doc"; "Size: 44 code lines"

**Location:** commit b1ded518
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against its own diff.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 29): "Same limit as claim 21; the first sentence is right as written." · r2 (its claim 30): "Covers the count as lines added plus removed under `test/`, and what the second commit changes." · r3 (its claim 21): "Covers the message against its diff; carried by the first two parts, since the line count is exact."

- 44 is right: added plus removed lines under `test/` at d73da547, comments included.
- "Two statements" matches findings A1 and A2, but the diff also corrects the headline ("Outside `docs/`, only files under `test/` changed") and the T93 load sentence.
- "Checks the script reads bash's SECONDS" has the limit in Claim 20.

**Evidence:** `git diff d73da547 b1ded518`, `git diff --numstat main...d73da547 -- test`

---

## Claim 29: d73da547, 501c089e and 8f6ee5f5: their subjects

**Location:** commits d73da547, 501c089e, 8f6ee5f5
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 501c089e and 8f6ee5f5 against their diffs, and d73da547 by its result; the bodies make no other claim.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 30): "Covers the count as lines added plus removed under `test/`, and what the second commit changes." · r3 (its claim 22): "Covers the subjects against what each commit changes; their bodies make no other claim."

501c089e adds four files under `docs/reviews/`. 8f6ee5f5 changes one line, to "No file outside `test/` and `docs/` changes."

**Evidence:** `git show 8f6ee5f5`, `git diff b1ded518 501c089e --stat`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claims 1, 12, 20, 28**: the first deadline test's check of the integer attribute passed a clock stopped with `local -i SECONDS=0`, which the old tests caught.
- **Claims 26, 27** (commits df81cc6a, ceb1a6df): already rubric row C5.

### Unverifiable
- **Claim 14b**: the T93 load was not logged, as the doc says.

## Escalations

- `test/cc-first-open.bats:218` (raised by r1, r2 and r3; to the orchestrator): strengthen the clock check or narrow its wording. Actioned in 078a0b9a: the check now sees the clock move.

## Verdict stability

30 clusters, 28 in full agreement (93%). Disagreements: claim 1: r1=Verified, r2=Verified, r3=Mostly accurate; claim 14b: r1=Unverifiable, r2=Verified, r3=Unverifiable.

---

## Submitted Claims

**Checked at:** /workspace/.worktrees/wt-2026-12-23-clock-step-tests at 8f3bd826
**Covers:** claims 31 to 38 of submitted.txt; no others checked
**Checked:** 2026-12-23
**Submitted claims checked:** 10 (36 and 38 are each split in two)
**Submitted summary:** 8 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable
**Main finding:** the research doc's "fail in most runs" for the old second test (claim 38b) did not reproduce: it failed 16 of 63 repeat runs.

**Provenance for every executed claim.**
- Working directory: `$SUB` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests/sub`. Everything ran in copies of 8f3bd826 there.
- Each script takes `$SUB` as its argument, and its log is under `$SUB/log/`. Per-run bats output is in the `.tap` files beside the logs.
- Exit codes are the scripts' own. They ran `bats -f` and logged each test's ok / not ok; they did not log bats' own exit code, except in `pin.out`.
- "Old" means the test file on main. "New" means the one at 8f3bd826. "T1" and "T2" are the first and second deadline tests.
- No matches with `docs/reviews/hallucination-patterns.md`.

---

## Claim 31: "The movement check in the first deadline test fails when the script's clock is stopped at source time, in fo_launch, or for the whole process."

**Submitted by:** security-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/cc-first-open.bats:220-226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `unset SECONDS; SECONDS=0` at the top of the sourced file and in `fo_launch`, `local SECONDS=0` in `fo_launch`, and a preload that freezes the wall clock for the whole bats process; does not establish detection of a clock stopped inside a function the test replaces (see 36b).

All four cases fail at `launch; [ -e "$TEST_TMPDIR/moved" ]` (`test/cc-first-open.bats:226`). The three script mutants took about 4.2 s each. T2 passes in all four, so T1 is the only cover.

**Evidence:** `test/cc-first-open.bats:215-232`; `bash cfo.sh $SUB`, exit 0, 17:27:30Z to 17:29:01Z, `log/cfo.out`; `bash steps.sh $SUB`, exit 0, 17:29:59Z to 17:30:39Z, `log/freeze.tap`

---

## Claim 32: "A single step back of 1 to 3 s does not fail the first deadline test, and a 2 s step back during the wait ends the wait at the next poll."

**Submitted by:** security-reviewer, performance-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/cc-first-open.bats:220-226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one step of 1, 2 or 3 s at 12 offsets from 0 to 1.3 s after the first launch, three runs each; does not establish repeated or forward steps, nor "at the next poll" for a 1 s step.

- 108 of 108 runs passed.
- Every 2 s step that landed after the wait had read its start value ended the wait at the next poll.
- A 1 s step that coincides with a tick can leave `SECONDS` unchanged, so the wait runs about 1 s longer and still passes. One run (`log/steps/1-.8-2.log`) needed 11 more polls. The test comment's "or at once on a step" (`test/cc-first-open.bats:219`) is therefore not exact for 1 s.

**Evidence:** `test/cc-first-open.bats:219-226`; `bash steps.sh $SUB`, exit 0, 17:29:59Z, `log/steps.out`, `log/steps/`; poll analysis: `bash seq.sh $SUB`, exit 0, 17:37:11Z, `log/seq.out`, and `bash last.sh $SUB`, exit 0, 17:40:19Z, `log/last.out`

---

## Claim 33: "The commit_all change does not hide the loss of the merge gate's filter-driver pin (fgit): with the pin removed, the filter tests fail under the new fixture."

**Submitted by:** security-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/lib/build-loop-fixtures.bash:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removing the whole pin, over the tests matching "filter" in the check, dispatch, free and merge suites; does not establish that dropping one pinned key alone (say `process`) is caught.

The mutant replaced `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (last line of `fgit`, `scripts/build-loop.sh`) with `git "$@"`.

| | check | dispatch | free | merge |
|---|---|---|---|---|
| Pin intact, new fixture | 4 ok | 2 ok | 1 ok | 4 ok |
| Pin removed, new fixture | 3 fail | 1 fails | 1 fails | 1 fails |
| Pin removed, old fixture | same 3 | same 1 | same 1 | same 1 |

The tests that still pass without the pin are the same number under both fixtures.

**Evidence:** `scripts/build-loop.sh:1082-1112`, `test/lib/build-loop-fixtures.bash:27-34`; `bash pin.sh $SUB`, exit 0, 17:27:30Z to 17:27:45Z, `log/pin.out`

---

## Claim 34: "T8 still detects a write outside the destination."

**Submitted by:** security-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/install-host.bats:296-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers new files and directories under `$HOME` outside `$CLAUDE_HOME_DIR`, including one given an old file time; does not establish detection of writes outside `$HOME`, or of an in-place overwrite that restores an old file time.

Old and new both fail on a file in `$HOME`, a directory under `.config`, a file under `.local/share`, and a new file back-dated to 2000 (its directory's time gives it away). Both pass on a file left in `$TMPDIR`, which sits outside `$HOME`; that limit is not new.

**Evidence:** `test/install-host.bats:296-309`; `bash ih.sh $SUB`, exit 0, 17:31:56Z to 17:34:45Z, `log/ih.out`

---

## Claim 35: "T38 is stricter about the installer's stamp than before: a constant stamp passes the old test and fails the new one."

**Submitted by:** security-reviewer
**Legibility-target:** for-orchestrator-synthesis
**Location:** `test/install-host.bats:794-809`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two constant stamps (1700000000 and 12345), one run each; does not establish that every wrong stamp is caught.

Both constants pass the old test. Both fail the new one at `grep -qx "installed_epoch=$((1700000000 + i * 100))"` (`test/install-host.bats:802`).

**Evidence:** `test/install-host.bats:794-809`, `devcontainer-config/install.sh:1234-1249`; `bash ih.sh $SUB`, exit 0, 17:31:56Z, `log/ih.out`

---

## Claim 36a: "It starts at 100, so that a script that sets it back to 0 misses the overrun and fails the test." (reset in fo_jq or fo_cmd)

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `test/cc-first-open.bats:54-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `unset SECONDS; SECONDS=0` and `SECONDS=0` at the top of the real `fo_jq` and of the real `fo_cmd`; does not establish resets elsewhere (36b).

All four mutants fail T2 and pass T1. The two plain resets failed T2 in 5 of 5 repeat runs each. With the 078a0b9a test file, which started the clock at 0, the `fo_jq` reset passes both tests, so starting at 100 is what catches it.

**Evidence:** `test/cc-first-open.bats:52-56`, `test/cc-first-open.bats:234-248`; `bash cfo.sh $SUB`, exit 0, 17:27:30Z, `log/cfo.out`; `bash rep.sh $SUB`, exit 0, 17:30:39Z, `log/rep.out`; `bash last.sh $SUB`, exit 0, 17:40:19Z, `log/last.out`

---

## Claim 36b: the same comment, read for any script that resets the clock (fo_tree included)

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `test/cc-first-open.bats:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers resets in `fo_tree`, in `fo_rec` and at the end of the file loop, and a clock frozen at its current value in `fo_jq`; does not establish other places or forms.

The comment needs a qualifier: the reset must sit in code these two tests run, after the deadline is set.

- **`fo_tree`: not caught.** Both reset forms pass both new tests. A trace shows neither deadline test calls `fo_tree` (0 calls; a control test made 6). The old tests pass too, so nothing was lost.
- **`fo_rec` and end of the file loop: caught** by at least one of the two tests.
- **A nearby form the old test caught and the new ones do not:** `local z=$SECONDS; unset SECONDS; SECONDS=$z` in `fo_jq`, which stops the clock without setting it to 0. It failed old T2 and passes both new tests (one run each). The comment does not claim to cover it.

**Evidence:** `test/cc-first-open.bats:52-56`, `test/cc-first-open.bats:215-248`; `bash cfo.sh $SUB`, exit 0, 17:27:30Z, `log/cfo.out`; inline trace of `fo_tree` (`bats -f 'FO_TIMEOUT|deadline' tr/test/n.bats`, all tests ok), 17:40:29Z, `log/tree.out`

---

## Claim 37: "seen in the first file: no second wait", and the early return cannot let a stopped clock pass

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `test/cc-first-open.bats:221`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers clocks already stopped when the first file is read; does not establish detection of a clock that runs for the first file and stops later.

The return needs the marker: `[ ! -e "$TEST_TMPDIR/moved" ] || return 0` (`:221`). Only `: > "$TEST_TMPDIR/moved"` (`:224`) makes it, after the loop has seen `SECONDS` change, and `TEST_TMPDIR` is new for each test (`TEST_TMPDIR=$(mktemp -d)`, `:13`). With a stopped clock the first file's read returns 1 after 40 polls and no marker exists. All seven stopped clocks tried (claims 31 and 38a) fail with the early return in place.

**Evidence:** `test/cc-first-open.bats:13`, `test/cc-first-open.bats:215-232`; `bash cfo.sh $SUB`, exit 0, 17:27:30Z, `log/cfo.out`; `log/freeze.tap`

---

## Claim 38a: the research doc's section 4 table, its two paragraphs on the review's findings, and the last paragraph of section 6, except the phrase in 38b

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:64-83`, `docs/working/research-2026-12-23-clock-step-tests.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every table row, re-run old against new, and the times as the author's logs record them; does not establish the times by a new measurement, and the table results rest on one run each.

- **Table:** every other cell reproduced, including the release paste and the `build-loop-check.bats` 10 cache mutant.
- **Dropped draft:** moving the clock 100 s passes with the limit fixed at 60 s, as the doc says.
- **Review paragraphs:** the first new tests (df81cc6a) pass with a still clock. At HEAD, T1 catches it in all three ways after about 4.2 s, old T2 caught it, and new T2 does not.
- **"Neither version catches"** the removal of one loop check: confirmed for all three.
- **Section 6:** `times-after4.txt` records "16.8s load before (3.02490234375". T8 and T38 together went from 8.1 s to 3.2 s at like load, which is "about 5 s". Intact T1 took 0.5 to 1.3 s in full, which fits a wait of up to about 1 s.
- **"A step back counts as a move"** has the 1 s exception in claim 32; "a step cannot fail it" held in all 108 runs.

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:64-100`; `log/cfo.out`, `log/ih.out`, `log/rep.out`, `log/last.out` (commands above); `bash orch2.sh $SUB`, exit 0, 17:31:56Z, `log/orch2.out`; `bash c10.sh $SUB`, 17:39:56Z, exit code not recorded, `log/c10.out`; author's `times-after4.txt` and `mut3.out` in the scratch parent

---

## Claim 38b: "the clock unset, or set back to 0, inside the function that reads a settings file | fail; fail in most runs" (the old test's "in most runs")

**Submitted by:** branch author
**Legibility-target:** for-author
**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:75`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how often old T2 fails with `SECONDS=0` at the top of `fo_jq`, on this machine at loads from about 2 to 28; does not affect the row's other cells, which reproduced (old fails when unset; new fails both).

Old T2 failed in a minority of runs:

| Batch | Failed | Load |
|---|---|---|
| Five at a time | 5 of 24 | not logged |
| One at a time | 3 of 15 | 7 to 25 |
| One at a time | 8 of 24 | 2 to 7 |
| **Total** | **16 of 63** | |

- A 16th run in the second batch printed no result and is not counted.
- The author's `mut3.out` holds one run of this case, a failure. I found no log of repeated runs.
- The outcome depends on where the test starts within a clock second, so another machine may give another rate.
- Supported wording: "fail; fail in some runs (about 1 in 4)".
- The end of line 81, "the second test fails, as the old one did", has the same problem for a plain reset: the old one did so only sometimes. The new test failed every time, so the branch's result is stronger than the doc says.

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:75`, `docs/working/research-2026-12-23-clock-step-tests.md:81`; `bash rep.sh $SUB`, exit 0, 17:30:39Z, `log/rep.out`; inline loop of the same test, `log/rep-seq.res` (no timestamp or exit code recorded); `bash seq.sh $SUB`, exit 0, 17:37:11Z to 17:39:56Z, `log/seq.out`

Both faulted claims (36b, 38b) were corrected after this run.
