# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-clock-step-tests (branch fix/clock-step-tests)
**Scope:** main...HEAD at 8f6ee5f5: comments in the five changed test files, the research doc, the commit messages, and the rubric's Fixed and Won't-Fix rows
**Checked:** 2026-12-23
**Commit:** 8f6ee5f5
**Replication:** replicate r2 of 3
**Total claims checked:** 30
**Summary:** 25 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**Nothing blocks.** There is one new point: the first deadline test's clock check looks only at the integer attribute. A stopped clock declared with `local -i` passes it, and the old test caught that (claims 14, 21, 29). The other two Mostly accurate verdicts are the commit-message points the rubric already declined as C5.

**Provenance.** `$B` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests`, `$D` = `$B/fc2-r2`, `$W` = the worktree.
- My executed probes were run by `timeout 580 bash $D/run.sh $B $W` on 2026-12-23, 08:57:56 to 08:59:51 -0800.
- Each `$D/*.log` named below opens with its working directory, exact command and start time, and ends with its exit code. I repeat the exit codes here.
- "Author's log" means I read the author's output and did not re-run it.
- I compared every claim with `docs/reviews/hallucination-patterns.md`; none matches. I formed verdicts before opening the pass 1 fact-check report.

---

## Claim 1: Rubric A1 and A2, "✅ Fixed | In b1ded518"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (Must Address table)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both doc sentences at HEAD and the code A1 cites; does not establish anything about other sentences.
**Legibility-target:** for-orchestrator-synthesis

- A1: the doc now says "the two edits to gate code change the file's size" (research doc `:17`). The third edit is still equal in size: `echo e > docs/d.md; commit_all land` (`test/scripts/build-loop-orchestrator.bats:717`).
- A2: the doc now says "The single tests are bats' own figures, by the wall clock" (`:90`).

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:17`, `:62`, `:90`; `test/scripts/build-loop-orchestrator.bats:717`

---

## Claim 2: Rubric C1, "the first test checks the script reads bash's running `SECONDS`; both frozen-clock mutants now fail"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (Consider table)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two mutants the row means (`local SECONDS=0` and `unset SECONDS; SECONDS=0`); does not establish that every stopped clock fails (claim 21).
**Legibility-target:** for-orchestrator-synthesis

With either mutant, the first new test fails at `test/new.bats` line 219, the new check. The version before b1ded518 passes both.

**Evidence:** `test/cc-first-open.bats:219`; `$D/fo-local-new.log` (exit 1), `$D/fo-unset-new.log` (exit 1), `$D/fo-local-pre.log` (exit 0), `$D/fo-unset-pre.log` (exit 0)

---

## Claim 3: Rubric C2 "the comment says so" and C4 "the doc says so"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (Consider table)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of both statements; the behaviour C2 describes is claim 26.
**Legibility-target:** for-orchestrator-synthesis

- C2: "It also runs clean filters on unchanged files and stages edits hidden by" (`test/lib/build-loop-fixtures.bash:32`; the sentence ends on `:33`).
- C4: "The load was read off the screen, between about 5 and 15, and not logged." (research doc `:86`).

**Evidence:** `test/lib/build-loop-fixtures.bash:32-33`; `docs/working/research-2026-12-23-clock-step-tests.md:86`

---

## Claim 4: Rubric Won't-Fix rows C3 (one more git process, about 1 ms a call, 1.0 to 1.3 s over eight suites) and C5 (two loose commit messages)

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (Consider table)
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the extra process, agreement with the performance report, and C5's reading of the messages; I did not re-measure the milliseconds.
**Legibility-target:** for-orchestrator-synthesis

- C3: `git add -A && git add --renormalize :/ && git commit` (`test/lib/build-loop-fixtures.bash:34`) is one process more than before. The performance report gives "about 1 ms per `commit_all` call" and "1.0 to 1.3 s", as an estimate from 40 sampled tests.
- C3 cites `:32`. That was right at d73da547, the commit the rubric reviewed; the line is `:34` at HEAD.
- C5 describes both messages correctly (claims 27 and 28).

**Evidence:** `test/lib/build-loop-fixtures.bash:34`; `docs/reviews/performance-review-2026-12-23-clock-step-tests.md`

---

## Claim 5: "All five now pass when the clock steps back 2 s, and so do nine more tests ... Outside `docs/`, only files under `test/` changed. One of the five ... need a step of 3 s to fail, not 2."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the steps described in the doc's section 2 and the held git state in section 3; does not establish behaviour under steps of other sizes or places.
**Legibility-target:** for-orchestrator-synthesis

- The parts are claims 7 to 11. Ten sweep failures less the fifth test gives nine.
- `git diff --name-only main...HEAD` lists nothing outside `test/` and `docs/` (paraphrased — no quote available because the claim is about an absence).

**Evidence:** `$D/st-orch.log`, `$D/st-read.log`, `$D/st-live.log`, `$D/st-check.log` (all exit 0); author's logs `$B/ih20.out`, `$B/sweep.out`

---

## Claim 6: Section 1's "What moved under it / Now" table, and "T38 also gained a check that each backup's stamp holds the stub's time"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:14-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the changed tests do; does not establish that a write which keeps an old file time is seen by T8 (claim 23).
**Legibility-target:** for-orchestrator-synthesis

- T8: `touch -h -d 2001-01-01` and `touch -d 2002-01-01 "$S/stamp"` (`test/install-host.bats:301-302`).
- T38: `env 'PATH="$HOME/../clock:$PATH"' bash "$INSTALL"` (`:799`) limits the stub to the installer, and `grep -qx "installed_epoch=$((1700000000 + i * 100))"` (`:802`) is the new check.
- Deadline tests: `slow() { SECONDS=$((SECONDS + 2)); }` (`test/cc-first-open.bats:55`).
- Release paste: `echo bb > "${p}x"` (`test/scripts/build-loop-orchestrator.bats:724`) and `echo bb > scripts/lib/x` (`:769`).

**Evidence:** the lines quoted above

---

## Claim 7: T8 and T38 rows: old T8 fails and new passes; old T38 "fails 5 of 20", new "passes 20 of 20"; the old one fails only when installs are closer than 2 s

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:27-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the author's log and the script that made it; the 5 of 20 is one sample and I did not repeat it.
**Legibility-target:** for-orchestrator-synthesis

- The log holds five `not ok` lines in "old T38 x20" and none in "new T38 x20". The failing assertion is the one the doc quotes.
- The prune sorts by epoch, `sort -t "$(printf '\t')" -k1,1nr -k2,2r | tail -n +3` (`devcontainer-config/install.sh:1249`), so a 2 s step reorders two installs only when they are about 2 s apart or less.

**Evidence:** author's logs `$B/ih20.sh`, `$B/ih20.out`; `devcontainer-config/install.sh:1234-1249`

---

## Claim 8: The `cc-first-open` rows, and "cannot fail on one 2 s step ... 4 s have passed by the last check, and 4 less 2 is still over the 1 s limit ... a 3 s step does that"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:29-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one step at checks 1 to 5, momentary or lasting; does not establish anything about several steps in one run.
**Legibility-target:** for-orchestrator-synthesis

- The author's sweep has every row as stated for 2 s.
- I re-ran the 3 s half: the old second test fails from check 1 on, at the `grep` the doc names, and no new version fails.
- The comparison is `[ "$SECONDS" -le "${FO_END:-$SECONDS}" ]` (`devcontainer-config/cc-first-open.sh:215`), so 4 - 3 = 1 is not over the limit and 4 - 2 = 2 is.
- The earlier research does say "Fails when the step is put in by hand".

Command: `timeout 300 zsh -c "bash $D/sw/sweep.sh $D/sw 3"`, cwd `$D`, about 08:55 -0800. Its exit code was not recorded; the verdict rests on the per-test lines in the output.

**Evidence:** `$D/sw/out3.txt`; author's log `$B/sweep.out`; `devcontainer-config/cc-first-open.sh:215`, `:274`, `:317`

---

## Claim 9: Release-paste row: the old one "fails at line 725; with that loop taken out, fails at the later edit: `gate code after M: installed when folded at 232 columns and typed`"; the new one passes

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** I ran the new version under the held state; the old version's two failures are from the author's log.
**Legibility-target:** for-orchestrator-synthesis

The author's log holds "line 725" and the quoted message word for word. The new test passed in my run with git shown the stepped state.

**Evidence:** `$D/st-orch.log` (exit 0); author's log `$B/orch.out`

---

## Claim 10: "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds. It re-reads a file only when the file's time is not older than the index's own.", with the output block

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:40-45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 as installed here; does not establish that this caused the red health run, which the doc itself calls an inference (`:48`).
**Legibility-target:** for-orchestrator-synthesis

- Re-running the author's script gave the doc's output: `a -> b` staged nothing, `--renormalize` then staged `x`, and `a -> bb` was staged.
- In my probe, file times of .1 s and .9 s in the same second were still missed, so the comparison is in whole seconds.
- With the index's time equal to the file's, the old form did commit the edit.

**Evidence:** `$D/real.log` (exit 0), `$D/git.log` (exit 0)

---

## Claim 11: The sweep: "eight suites that use the fixture (279 tests), ten of the old versions failed; of the new ones, none did", its table, and the paragraph after it

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:50-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the test numbers and four of the formerly failing tests re-run by me; does not establish a whole-suite pass of four suites under the final version of the library.
**Legibility-target:** for-orchestrator-synthesis

- The plan lines sum to 279 (100+70+24+21+21+19+15+9). The old runs' `not ok` lines are check 10, 44, 45, 69; merge 16, 17, 23; orchestrator 33; read 6; live-verify 9.
- No new run failed in the last log of each suite. For check, merge, free and dispatch that is the c3 run. For orchestrator, read, health-prep and live-verify it is the c2 run, made before the library's last change at 08:05. I re-ran the tests that used to fail in three of those four suites (health-prep never had one), and check 10, under the final library. All passed.
- `build-loop-dispatch.bats` 12 holds `echo t > ...; git ... add -f .worktrees/t; echo u > ...`, and its old run passed.
- Check 10 stages with `git add CLAUDE.md`, and its text is longer (`test/scripts/build-loop-check.bats:254`).

**Evidence:** `$D/st-read.log`, `$D/st-live.log`, `$D/st-check.log`, `$D/st-orch.log` (all exit 0); author's logs `$B/old-*.tap`, `$B/c2-*.tap`, `$B/c3-*.tap`

---

## Claim 12: "The fifth test's two edits to gate code have both ... Its edit to `docs/d.md` is still equal in size and relies on `commit_all`; the test passed when git missed it."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this test's edits; does not judge the choice between the two fixes.
**Legibility-target:** for-orchestrator-synthesis

`echo d > docs/d.md` (`:706`) is followed by `echo e > docs/d.md` (`:717`). The author's log has "old fixture with only the new sizes, stepped: ok 1", the case where git misses that edit.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:706`, `:717`; author's log `$B/orch.out`

---

## Claim 13: The mutation table, and "A first draft ... moved the clock 100 s instead of 2. It passed with the limit fixed at 60 s"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:68-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** I ran the limit-60 row, the two stopped-clock mutants and the `build-loop-check.bats` 10 row; the others are from the author's logs. Does not establish that other mutants are caught.
**Legibility-target:** for-orchestrator-synthesis

- Every row matches a log line. I found no kept log for the `build-loop-check.bats` 10 row, so I made that mutant: the main walk's cache test became `-n "$IMPORTED_MAIN_DONE"`. Old and new both fail at line 256.
- The 100 s draft's pass is in the author's first mutation log ("fo limit ignored | ncfo | ok 1 ... ok 2").

**Evidence:** `$D/c10-old.log`, `$D/c10-new.log`, `$D/fo-limit60-old.log`, `$D/fo-limit60-new.log`, `$D/fo-local-old.log`, `$D/fo-unset-old.log` (all exit 1); author's logs `$B/mut.out`, `$B/mut2.out`, `$B/mut3.out`, `$B/orch.out`

---

## Claim 14: "a script whose own `SECONDS` stands still passed both new deadline tests ... The first test now also checks ... that the script reads bash's own `SECONDS`. The second old test caught that fault too; the second new one does not, and the first covers it."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:80`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three ways of stopping the script's clock; does not establish how likely the third is in practice.
**Legibility-target:** for-author

Everything holds for the two mutants the doc's table counts. "The first covers it" is too wide, because the check reads only the variable's integer attribute.

| Script's clock | Old tests | Before b1ded518 | New tests |
|---|---|---|---|
| `local SECONDS=0` | both fail | both pass | first fails, second passes |
| `unset SECONDS; SECONDS=0` | both fail | both pass | first fails, second passes |
| `local -i SECONDS=0` | both fail | both pass | **both pass** |

Precise version: the first test checks that `SECONDS` still has the integer attribute bash gives its own, which a plain replacement lacks and one declared with `-i` does not.

**Evidence:** `test/cc-first-open.bats:219`; `$D/fo-local-i-new.log` (exit 0), `$D/fo-local-i-pre.log` (exit 0), `$D/fo-local-i-old.log` (exit 1), and the `fo-local-*` and `fo-unset-*` logs

---

## Claim 15: "Neither version catches the removal of one of the three deadline checks inside the loops, because the final check reports the overrun anyway"; also "have no test that fails when one is removed"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:82`, `:148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers removing one check at a time against these two tests; I did not run the rest of `cc-first-open.bats` with each removed.
**Legibility-target:** for-orchestrator-synthesis

The author's log shows all three removals passing, old and new. The final check is `fo_due || true  # an overrun in the last file, record or script is reported too` (`devcontainer-config/cc-first-open.sh:317`).

**Evidence:** author's log `$B/mut3.out`; `devcontainer-config/cc-first-open.sh:160`, `:277`, `:312`, `:317`

---

## Claim 16: "T93 did not fail in 20 runs with the clock alternating 2 s back every 1.5 s, with its output kept"; "one unexplained failure, then 44 clean runs across the two loops"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:86`, `:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 20 kept runs and the sum; the load is unlogged, as the doc says, and the other 24 runs rest on the earlier research doc.
**Legibility-target:** for-orchestrator-synthesis

`$B/t93/run1.tap` to `run20.tap` hold 20 `ok 1 T93` lines and no failure. The earlier doc says "It then passed 24 of 24 alone", and 20 + 24 = 44.

**Evidence:** author's logs `$B/t93.sh`, `$B/t93/run*.tap`; `docs/working/research-2026-12-23-health-suite-cost-and-clock.md` section 3

---

## Claim 17: The times table, "about 5 s faster together", "other tests in it varied by as much between the two runs", "No test got a sleep"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:90-99`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figures against the kept logs; the "After" column was measured before b1ded518 added one launch to the first deadline test and was not re-measured.
**Legibility-target:** for-orchestrator-synthesis

- All twelve figures and the three loads match the logs after rounding.
- T8 and T38 went from 8112 ms to 3225 ms (4.9 s less), while the other tests together took 4.7 s more.
- At HEAD the two deadline tests took 426 and 384 ms in one run of mine, so the added launch cannot move 16.6 s by much.

**Evidence:** author's logs `$B/times-before.txt`, `$B/times-before2.txt`, `$B/times-after.txt`, `$B/ih-before2.tap`, `$B/ih-after.tap`

---

## Claim 18: "What exists", "Invariants", "Prior art", "Plan" and "Gotchas"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:103-127`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement in those sections; "all eight suites pass" rests on the author's full health run (rc 0, no `not ok`), not on a run of mine.
**Legibility-target:** for-orchestrator-synthesis

- `date` is called at `devcontainer-config/install.sh:1155` and `:1234` only. The prune skips its own backup: `if [ "$d" = "$backup" ]` (`:1244`).
- bats takes `ms_since_epoch=$(date +%s%N)` from `PATH` (`/usr/libexec/bats-core/bats-exec-test:284`).
- T41 writes `installed_epoch=4102444900` and two more fixed stamps (`test/install-host.bats:829-831`).
- The doc's `grep` over `docs/failure-patterns.md` returns FP-174 and FP-175 only, both about load.
- After `unset SECONDS; SECONDS=0`, the variable stayed at 0 for 1.1 s.

**Evidence:** `$D/sec.log` (exit 0), `$D/git.log` (exit 0); author's logs `$B/health1.txt`, `$B/health1.time`

---

## Claim 19: For the dev cycle, items 1 and 2: the item can close, the two midnight tests are untouched; "Symptom: a commit is empty and the test then sees the old content. Fix: change the size, or `git add --renormalize`."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:146-147`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the facts behind both items; whether to close the roadmap item is the cycle's call.
**Legibility-target:** for-orchestrator-synthesis

- With the old `commit_all`, `HEAD:x` stayed `a` after an `a` to `b` overwrite. Either fix put the edit in the commit.
- `board.bats` and `health-check.bats`, which hold the midnight tests, are not in the diff (paraphrased — no quote available because the claim is about an absence).

**Evidence:** `$D/git.log` (exit 0)

---

## Claim 20: "SECONDS as a plain variable that moves only when slow adds the 2 s a slow read would take. The real one follows the wall clock, so 2 s of sleep reads as none when that clock steps back 2 s."

**Location:** `test/cc-first-open.bats:52-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 here; does not establish other bash versions.
**Legibility-target:** for-orchestrator-synthesis

With the clock put 2 s behind after a 2 s sleep, the real `SECONDS` read 0, and it read 2 once the step was removed. `fo_launch` runs in the test's own shell (`launch() { fo_launch "$WS" pid123 > "$OUT"; }`, `:49`), so the script sees the held variable.

**Evidence:** `$D/sec.log` (exit 0)

---

## Claim 21: "First, the clock the check reads is bash's own running one (integer attribute), not one that stands still."

**Location:** `test/cc-first-open.bats:218`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what line 219 tells apart; a clock stopped inside `fo_due` alone was tried once and also fails both new tests, at lines 222 and 234 (output not kept).
**Legibility-target:** for-author

The line is `fo_jq() { printf '%s\n' "${SECONDS@a}" > "$TEST_TMPDIR/clock"; }; launch; grep -q i "$TEST_TMPDIR/clock"`. It reads the attribute, not movement. Bash's own `SECONDS` shows `i` and a plain replacement shows nothing, so the comment is right for those two. With `local -i SECONDS=0` in the script, the clock stands still and the check passes.

Precise version: "has bash's integer attribute, which a plain variable put in its place lacks".

**Evidence:** `test/cc-first-open.bats:219`; `$D/fo-local-i-new.log` (exit 0), `$D/fo-local-new.log` (exit 1), `$D/fo-unset-new.log` (exit 1), `$D/sec.log` (exit 0)

---

## Claim 22: The `stub_date` comment: "answers the two calls install.sh makes and refuses any other ... bats times each test with `date` too"

**Location:** `test/install-host.bats:56-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the calls T38's four installs make; a refusal prints and exits 2, and I did not check that every refusal would fail the test.
**Legibility-target:** for-orchestrator-synthesis

With a logging copy of the stub, T38 made exactly 4 calls of `-u +%Y%m%dT%H%M%SZ` and 4 of `-u +%s`, and nothing else. Those are the two patterns the stub's `case` accepts.

**Evidence:** `$D/ih.log` (exit 0), `$D/date.log`; `devcontainer-config/install.sh:1155`, `:1234`

---

## Claim 23: "All that exists outside the destination is older than the stamp, and anything the install writes there is newer."

**Location:** `test/install-host.bats:298-300`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers everything under `$HOME` but the destination, which is all the test's `find` reads; does not cover an existing file overwritten with its old time kept (`cp -p`), which the old test would miss too.
**Legibility-target:** for-orchestrator-synthesis

- Line 301 sets all of `$HOME` but `$CLAUDE_HOME_DIR` to 2001, and the stamp is 2002.
- A new entry also updates its parent directory's time, so a new file copied with an old time still shows.
- The author's log has both leak mutants failing at that `find`.

**Evidence:** `test/install-host.bats:301-307`; author's log `$B/mut2.out`

---

## Claim 24: T38's comments: "each install 100 s after the last"; "The installer took its time from the stub: the prune orders by it."

**Location:** `test/install-host.bats:798`, `:801`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T38 only.
**Legibility-target:** for-orchestrator-synthesis

`stub_date $((1700000000 + i * 100))` gives the 100 s. The installer writes `printf 'installed_epoch=%s\n' "$(date -u +%s)"` (`devcontainer-config/install.sh:1234`) and sorts on that number (`:1249`).

**Evidence:** `$D/ih.log` (exit 0); `devcontainer-config/install.sh:1234-1249`

---

## Claim 25: "an empty commit when nothing changed, so rewriting a file as it was still works"

**Location:** `test/lib/build-loop-fixtures.bash:27-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a tracked file rewritten with the same bytes; also the doc's invariant at `:110`.
**Legibility-target:** for-orchestrator-synthesis

The new `commit_all` added one commit with no changed path and returned 0.

**Evidence:** `$D/git.log` (exit 0)

---

## Claim 26: "--renormalize reads every tracked file again: add -A alone trusts the size and the time, in whole seconds ... It also runs clean filters on unchanged files and stages edits hidden by --assume-unchanged"

**Location:** `test/lib/build-loop-fixtures.bash:29-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ordinary tracked files on git 2.39.5; does not cover submodule entries or skip-worktree files, and add -A also compares the inode, which the comment leaves out.
**Legibility-target:** for-orchestrator-synthesis

| Probe | `git add -A` form | New `commit_all` |
|---|---|---|
| Same size, same second, index newer | edit missed | edit committed |
| Clean filter on an unchanged file | 0 runs | 1 run |
| Edit under `--assume-unchanged` | left out | committed |

**Evidence:** `$D/git.log` (exit 0)

---

## Claim 27: "hold the clock in four tests a 2 s step back can fail"

**Location:** commit df81cc6a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the subject line; the body and its note are right (claims 6 and 8).
**Legibility-target:** for-orchestrator-synthesis

Three of the four can fail on 2 s. The commit's own note says "the second cc-first-open test cannot fail on a 2 s step, only on 3 s". Already declined as rubric C5.

**Evidence:** author's log `$B/sweep.out`; commit df81cc6a

---

## Claim 28: "the release-paste test's edits, and one direct git add, change the size"; "covers all eight suites"; "ten tests could fail this way ... two are in suites outside the brief's Paths"

**Location:** commit ceb1a6df
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The size statement carries the verdict; the eight suites, the ten tests and the two outside Paths are right (claim 11).
**Legibility-target:** for-orchestrator-synthesis

Two of the three overwrites change size; `echo e > docs/d.md` (`test/scripts/build-loop-orchestrator.bats:717`) does not. Already declined as rubric C5.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:717`, `:724`, `:769`

---

## Claim 29: "a script whose own SECONDS stood still passed. The first one now checks the script reads bash's SECONDS."

**Location:** commit b1ded518
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same limit as claim 21; the first sentence is right as written.
**Legibility-target:** for-author

The check reads the integer attribute, so a stopped `local -i SECONDS` still passes. The rest of the message holds: the `commit_all` comment and two doc statements did change.

**Evidence:** `$D/fo-local-i-new.log` (exit 0), `$D/fo-local-pre.log` (exit 0)

---

## Claim 30: "Size: 44 code lines against main before this commit" (b1ded518) and "say which paths change after pass 1" (8f6ee5f5)

**Location:** commits b1ded518, 8f6ee5f5
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count as lines added plus removed under `test/`, and what the second commit changes.
**Legibility-target:** for-orchestrator-synthesis

- `git diff --numstat main...d73da547 -- test` gives 34 added and 10 removed, 44 in all.
- 8f6ee5f5 changes one line, to "No file outside `test/` and `docs/` changes" (research doc `:109`), which is true now that review records are on the branch.

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:109`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 21** (`test/cc-first-open.bats:218`): say the check looks for bash's integer attribute; "not one that stands still" is not true of a `local -i` clock.
- **Claim 14** (`docs/working/research-2026-12-23-clock-step-tests.md:80`): the same limit on "the first covers it".
- **Claim 29** (commit b1ded518): the same limit; it would need a history rewrite to change.
- **Claim 27** (commit df81cc6a): one of the four tests needs 3 s. Already rubric C5, Won't-Fix.
- **Claim 28** (commit ceb1a6df): two of the three edits change size. Already rubric C5, Won't-Fix.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message."
- **Answered:** all six items of the brief.
  1. `commit_all`: claims 25, 26.
  2. `cc-first-open.bats`: claims 20, 21.
  3. `install-host.bats`: claims 22 to 24.
  4. Research doc: claims 5 to 19.
  5. Commit messages: claims 27 to 30.
  6. Rubric rows: claims 1 to 4.
- **Out of scope:** code quality, and whether the fixes are the right ones. I ran no whole suite, as instructed. `scripts/hermeticity-lint --root .` reported no unstubbed network spawns.
- **Escalate:** nothing blocks. Claims 14 and 21 can be settled by rewording two sentences. Closing the gap itself would mean checking that the clock moves, which is the author's call.
- **Cleanup:** no process of mine is running, the worktree is unchanged, and my files are all under `$D`.
