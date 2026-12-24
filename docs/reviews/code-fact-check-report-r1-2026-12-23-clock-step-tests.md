# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-clock-step-tests (fix/clock-step-tests)
**Scope:** main...HEAD at 8f6ee5f5: comments in five test files, the research doc, six commit messages, the rubric's Fixed and Won't-Fix rows
**Checked:** 2026-12-23
**Commit:** 8f6ee5f5
**Replication:** replicate r1 of 3
**Total claims checked:** 30 (29 numbers, one split a/b)
**Summary:** 24 verified, 5 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**Headline.** Nothing is Incorrect. One new, small gap: the new clock check in `test/cc-first-open.bats:218-219` tests for the integer attribute. A script whose clock is frozen with `local -i SECONDS=0` still has that attribute, so it passes both new deadline tests, and both old ones fail it. Three commit messages are slightly loose; two of those are already Won't-Fix row C5.

**Provenance.** `P` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests`. My own runs, all from `P/fc2-r1`:

| Log | Command | cwd | Exit | Time (-08:00) |
|---|---|---|---|---|
| `P/fc2-r1/ca.log` | inline script: `bash P/real.sh`, then `commit_all` sourced from HEAD in a new repo | `P/fc2-r1` | 0 | 08:53:41 |
| `P/fc2-r1/sec.log` | `STEP_FILE=$PWD/step LD_PRELOAD=P/stepf.so timeout 20 bash sec.sh` | `P/fc2-r1` | not captured (piped to tee) | about 08:53 |
| `P/fc2-r1/mut.log` | inline script: `bats -f 'FO_TIMEOUT keeps\|the deadline holds'` on old and new files per mutant, then T8 and T38 | `P/fc2-r1/mt` (clone of HEAD) | 0 | 08:54:16 to 08:55:21 |
| `P/fc2-r1/step.log` | `bash step.sh` | clones `old` (94fa711e) and `new` (8f6ee5f5) | 0 | 08:55:46 to 08:56:25 |

- "Author's log" below means I read the log and did not re-run it.
- The `stub_date` lines in `mut.log` are a faulty probe of mine (zsh word splitting). Use the ones in `step.log`.
- `docs/reviews/hallucination-patterns.md` was read; no claim matches a logged pattern.
- I did not read the pass 1 fact-check report. I did read the rubric, which cites its claims, before settling my verdicts.

---

## Claim 1: Rubric rows A1, A2, C1, C2, C4: "✅ Fixed in b1ded518"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (Must Address and Consider tables)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each fix being in b1ded518 and present at HEAD, and C1's "both frozen-clock mutants now fail"; does not establish that every frozen clock fails (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

- A1: the doc now says "the two edits to gate code change the file's size" (`docs/working/research-2026-12-23-clock-step-tests.md:17`). The `docs/d.md` edit is still at `test/scripts/build-loop-orchestrator.bats:717`: "echo e > docs/d.md; commit_all land".
- A2: "The single tests are bats' own figures, by the wall clock" (research doc `:90`).
- C1: `local SECONDS=0` and `unset SECONDS; SECONDS=0` both give `not ok 1` in the new file.
- C2: "It also runs clean filters on unchanged files and stages edits hidden by" (`test/lib/build-loop-fixtures.bash:32`).
- C4: "read off the screen, between about 5 and 15, and not logged" (research doc `:86`).
- The rubric's `:32` for `commit_all` is right at its stated commit, d73da547. At HEAD the function is on `:34`.

**Evidence:** `P/fc2-r1/mut.log`, `test/lib/build-loop-fixtures.bash:27-34`, `test/cc-first-open.bats:218-219`

---

## Claim 2: Rubric rows C3 and C5: Won't-Fix, with their stated facts

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (Consider table)
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium (C3's figures were compared with their source, not re-measured)
**Verification mode:** static
**Scope:** Covers agreement with the performance report and with the research doc; does not establish the timings independently, or the policy that the branch "may only add commits".
**Legibility-target:** for-orchestrator-synthesis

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

501c089e adds four files under `docs/reviews/`. 8f6ee5f5 changes one line, to "No file outside `test/` and `docs/` changes."

**Evidence:** `git show 8f6ee5f5`, `git diff b1ded518 501c089e --stat`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-23-clock-step-tests.md:80`): "the first covers it" is not true of a clock frozen as an integer variable.
- **Claim 20** (`test/cc-first-open.bats:218`): the integer attribute does not prove the clock runs; `local -i SECONDS=0` passes. Either narrow the comment or make the step watch the value move.
- **Claim 26** (commit df81cc6a): three of the four tests fail at 2 s, not four. Already C5.
- **Claim 27** (commit ceb1a6df): two of three edits change size. Already C5.
- **Claim 28** (commit b1ded518): more than two doc statements were corrected.

### Unverifiable
- **Claim 14b** (`docs/working/research-2026-12-23-clock-step-tests.md:86`): the T93 load needs a log that was not kept; the doc says so.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message."
- **Answered:** all six groups in the brief: the `commit_all`, `hold_clock`/`slow`, `stub_date`, T8 and T38 comments, the research doc, the six commit messages, and the rubric's Fixed and Won't-Fix rows.
- **Out of scope:** code quality, whether the roadmap item should close, and re-timing the suites. I ran no whole suite; full-suite results are from the author's logs.
- **Escalate:** nothing blocking. Claims 12 and 20 are one small gap: whether to narrow the wording or strengthen the check is the author's call. My clones and logs are in `P/fc2-r1`; the worktree was not changed.
