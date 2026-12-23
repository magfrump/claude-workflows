# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-23-clock-step-tests`
**Scope:** full branch `main...HEAD` at 8f6ee5f5: test comments, research doc, six commit messages, Fixed and Won't-Fix rubric rows
**Checked:** 2026-12-23
**Commit:** 8f6ee5f5
**Replication:** replicate r3 of 3
**Total claims checked:** 26
**Summary:** 19 verified, 6 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

**Main point.** The new first step in `cc-first-open.bats` checks that `SECONDS` has bash's integer attribute. That does not prove the clock is running. With `local -i SECONDS=0` put in the script, the clock stands still and both new deadline tests pass, while both old ones fail. Claims 2, 13, 21 and 24 all trace to this. Claims 19 and 20 are the two loose commit messages the rubric already lists as C5.

**Provenance for `executed` claims.** `S` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests`. Each script `cd`s into its own directory below `S/fc2-r3`. All exited 0.

| Script | Command | Started (UTC) | Output |
|---|---|---|---|
| p1, git behaviour | `bash p1.sh` | 16:53:19 | `S/fc2-r3/p1.out` |
| p2, `SECONDS` under a step | `STEP_FILE=... LD_PRELOAD=S/stepf.so bash p2.sh` | 16:53:23 | `S/fc2-r3/p2.out` |
| p3, clock mutants and stepped-git tests | `bash p3.sh` | 16:53:50 | `S/fc2-r3/p3.out` |
| p4, tests at d73da547, stub, T8 and T38 | `bash p4.sh` | 16:56:29 | `S/fc2-r3/p4.out` |
| p5, walk-cache mutant | `bash p5.sh` | 16:59:42 | `S/fc2-r3/p5.out` |
| p6, deadline sweep at HEAD | `bash S/sweep.sh $PWD 2`, then 3 runs under `step1500.so` | 17:00:46 | `S/fc2-r3/p6.out` |

"Author's log" marks evidence I read but did not reproduce. I read the pass 1 fact-check report only after my probes, when checking the rubric rows. No claim matches a logged hallucination pattern.

---

## Claim 1: "SECONDS as a plain variable that moves only when slow adds the 2 s a slow read would take. The real one follows the wall clock, so 2 s of sleep reads as none when that clock steps back 2 s."

**Location:** `test/cc-first-open.bats:52-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 and the two helpers; does not establish other bash versions.
**Legibility-target:** for-author

Code: `hold_clock() { unset SECONDS; SECONDS=0; }` and `slow() { SECONDS=$((SECONDS + 2)); }` (`test/cc-first-open.bats:54-55`). p2 printed `slept 2, stepped: 0`. After the unset, `SECONDS` had no attribute and stayed 0 across a 1.1 s sleep.

**Evidence:** `test/cc-first-open.bats:54-55`, `S/fc2-r3/p2.out`

---

## Claim 2: "First, the clock the check reads is bash's own running one (integer attribute), not one that stands still."

**Location:** `test/cc-first-open.bats:218`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the loss of bash's special `SECONDS` through a plain `local` or `unset`; does not establish that the clock runs, because a frozen variable declared integer passes.
**Legibility-target:** for-author

The step tests only the attribute: `fo_jq() { printf '%s\n' "${SECONDS@a}" > "$TEST_TMPDIR/clock"; }; launch; grep -q i "$TEST_TMPDIR/clock"` (`test/cc-first-open.bats:219`; the test continues to :225, read). I put each fault just before `FO_END=$((SECONDS + FO_TIMEOUT))` (`devcontainer-config/cc-first-open.sh:274`), except the last, which is in `fo_due` (`:215`):

| Fault in the script | Old tests | New first test | New second test |
|---|---|---|---|
| `local SECONDS=0` | both fail | fails | passes |
| `unset SECONDS; SECONDS=0` | both fail | fails | passes |
| **`local -i SECONDS=0`** | **both fail** | **passes** | **passes** |
| `fo_due` reads a time cached once | both fail | fails | fails |

Precise version: "the clock the check reads still has bash's integer attribute, which a plain `local` or `unset` copy loses". To catch every frozen clock, the step would have to see the value move.

**Evidence:** `test/cc-first-open.bats:218-225`, `devcontainer-config/cc-first-open.sh:215`, `:274`, `S/fc2-r3/p3.out`

---

## Claim 3: the `stub_date` comment ("answers the two calls install.sh makes and refuses any other... bats times each test with `date` too")

**Location:** `test/install-host.bats:56-59`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installer's own `date` calls and the stub's refusals; does not establish `date` calls by other programs an install path might start.
**Legibility-target:** for-author

- The installer's only two calls are `stamp="$(date -u +%Y%m%dT%H%M%SZ)"` (`devcontainer-config/install.sh:1155`) and `"$(date -u +%s)"` (`:1234`).
- The stub answered both and exited 2 for `+%s`, `-u` and `-u +%s x`.
- bats 1.8.2 runs `ms_since_epoch=$(date +%s%N)` (`/usr/libexec/bats-core/bats-exec-test:284`).

**Evidence:** `test/install-host.bats:60-65`, `devcontainer-config/install.sh:1155`, `:1234`, `S/fc2-r3/p4.out`

---

## Claim 4: "All that exists outside the destination is older than the stamp, and anything the install writes there is newer."

**Location:** `test/install-host.bats:298-300`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers paths under `$HOME` outside `$CLAUDE_HOME_DIR`, which is what the test's `find` reads; does not establish anything about writes outside `$HOME`.
**Legibility-target:** for-author

`find "$HOME" -path "$CLAUDE_HOME_DIR" -prune -o -exec touch -h -d 2001-01-01 {} +`, then `touch -d 2002-01-01 "$S/stamp"` (`:301-302`). With the stamp moved back 2 s, the old T8 failed and the new one passed. In the author's `mut2.out`, a stray file and a stray directory each fail the new test.

**Evidence:** `test/install-host.bats:296-309`, `S/fc2-r3/p4.out`, `S/mut2.out`

---

## Claim 5: "each install 100 s after the last"; "The installer took its time from the stub: the prune orders by it."

**Location:** `test/install-host.bats:798`, `:801`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T38's four installs and the epoch in the backup stamp; does not establish ordering between equal epochs.
**Legibility-target:** for-author

The time is `1700000000 + i * 100`. The installer writes `installed_epoch=%s` from `date -u +%s` (`devcontainer-config/install.sh:1234`) and sorts with `-k1,1nr` on that value (`:1249`). The new T38 passed 6 of 6 with installs 2 to 4 reading 2 s behind.

**Evidence:** `devcontainer-config/install.sh:1234-1249`, `S/fc2-r3/p4.out`

---

## Claim 6: the `commit_all` comment (empty commit when nothing changed; `--renormalize` rereads every tracked file; what `add -A` trusts; clean filters; `--assume-unchanged`)

**Location:** `test/lib/build-loop-fixtures.bash:27-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 with default settings and ordinary tracked files; does not establish skip-worktree files, which `commit_all` leaves alone (my probe's edit was not staged), nor submodules.
**Legibility-target:** for-author

Against `git add -A && git add --renormalize :/ && git commit -q --allow-empty` (`:34`), p1 showed:
- Same-size edit in the recorded second, index 2 s ahead: the old body committed `n=a`, the new one `n=b`.
- `--assume-unchanged` edit: old `hid`, new `changed`.
- Clean filter on an unchanged file: 0 runs with the old body, 1 with the new.
- A file rewritten as it was gave an empty commit, rc 0. An empty tree and a call from a subdirectory also worked.

**Evidence:** `test/lib/build-loop-fixtures.bash:27-34`, `S/fc2-r3/p1.out`

---

## Claim 7: the headline and "What changed" table

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:3`, `:12-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five named tests and the nine others under the steps the doc describes; does not establish every possible moment for a step.
**Legibility-target:** for-author

At HEAD, all of these passed:
- T8 and T38 under the step (p4).
- Both deadline tests at checks 1 to 5, "once" and "stay" (p6).
- The release paste and the nine others with git shown the stepped state (p3).

The diff touches only `test/` and `docs/` (paraphrased — no quote available because this is a file list from `git diff --name-only`).

**Evidence:** `S/fc2-r3/p3.out`, `S/fc2-r3/p4.out`, `S/fc2-r3/p6.out`

---

## Claim 8: the "Old and new under the same step" table

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:25-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's result; the 3 s row, the "5 of 20" count and the old release-paste failures rest on the author's logs, not my runs.
**Legibility-target:** for-author

- I reproduced the T8 row and the 2 s rows for both deadline tests.
- My old T38 passed 6 of 6, which does not contradict a chance failure of 5 in 20. `ih20.out` holds exactly 5 `not ok` in 20 old runs and 20 `ok` in 20 new ones.
- `orch.out` holds "line 725" and "gate code after M: installed when folded at 232 columns and typed".

**Evidence:** `S/fc2-r3/p4.out`, `S/fc2-r3/p6.out`, `S/ih20.out`, `S/sweep.out`, `S/orch.out`

---

## Claim 9: why T38 fails only by chance, and why the second deadline test needs 3 s

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:34-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one 2 s step at checks 1 to 5 of each launch; does not establish repeated or larger steps beyond the 3 s case in the author's sweep.
**Legibility-target:** for-author

Every launch in that test has at least two slow calls. The first half has two hook records. In the second, each record appends the script through `FO_NAMED+=("$FO_T")` (`devcontainer-config/cc-first-open.sh:77`). So 4 s less 2 s still exceeds the 1 s limit. The old second test passed all ten 2 s cases in p6. The quotation from the earlier research is exact in substance.

**Evidence:** `devcontainer-config/cc-first-open.sh:77`, `:160`, `:312`, `:317`, `S/fc2-r3/p6.out`, `S/sweep.out`

---

## Claim 10: "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds...", with the printed proof

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:40-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed git 2.39.5; does not establish that this caused the original health-run failure, which the doc itself calls an inference.
**Legibility-target:** for-author

The index held `mtime: 1798044800:14432504` and the file `1798044800.222432146`: same second, different nanoseconds, and the edit was missed. With no step (index in the same second) the edit was committed. Re-running the author's `real.sh` gave the doc's three lines.

**Evidence:** `S/fc2-r3/p1.out`, `S/fc2-r3/p4.out`, `S/real.sh`

---

## Claim 11: the sweep: method, 279 tests, ten old failures, no new ones, the table, `build-loop-dispatch.bats` 12, and the choice made

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:50-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten listed tests at HEAD plus the whole dispatch and health-prep suites under the stepped git; the other suites' clean results rest on the author's c2 and c3 logs.
**Legibility-target:** for-author

- The suite plans add to 279 (100+15+19+9+24+70+21+21).
- The `old-*.tap` files hold ten `not ok` lines, matching the table's suites and numbers.
- The c2 run had five failures, all in filter-driver tests. c3 re-ran the four suites holding them after `coarse.c` was changed, with none.
- Dispatch 12 does `echo t > ...; git ... add -f .worktrees/t; echo u > ...`, is in the miss log, and passes.
- `orch.out` shows the old fixture with only the new sizes passing, which supports the `docs/d.md` sentence.

**Evidence:** `S/fc2-r3/p3.out`, `S/old-build-loop-check.bats.tap`, `S/miss-old.log`, `S/coarse.c`, `S/orch.out`

---

## Claim 12: the "still fails when the behaviour is broken" table, and the dropped 100 s draft

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:68-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the faults the table names; does not establish other faults (see claim 2 for one the new tests miss).
**Legibility-target:** for-author

- I reproduced the final-check, two frozen-clock and walk-cache rows.
- For the walk cache I removed `$MAIN_SHA` from `local key="$MAIN_SHA $MAIN_BY_NAME ..."` (`scripts/lib/dev-cycle-read.sh:962`). Both the old and the new test failed.
- The other rows match the author's `mut2.out`, `mut3.out` and `orch.out`.
- `mut.out` shows the draft passing with the 60 s limit while the old tests failed.

**Evidence:** `scripts/lib/dev-cycle-read.sh:961-969`, `S/fc2-r3/p3.out`, `S/fc2-r3/p5.out`, `S/mut.out`, `S/mut2.out`, `S/mut3.out`

---

## Claim 13: "The first test now also checks... that the script reads bash's own `SECONDS`. The second old test caught that fault too; the second new one does not, and the first covers it."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:80`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two frozen-clock forms the author tried; does not establish "the first covers it" for every frozen clock.
**Legibility-target:** for-author

- The review finding is right: with `local SECONDS=0`, both tests as of d73da547 passed (p4).
- Which old and new tests catch the two tried forms is also right (p3).
- "The first covers it" is too wide: `local -i SECONDS=0` passes both new tests and fails both old ones.

Precise version: the first covers a frozen `SECONDS` that has lost the integer attribute.

**Evidence:** `test/cc-first-open.bats:219`, `S/fc2-r3/p3.out`, `S/fc2-r3/p4.out`

---

## Claim 14: "Neither version catches the removal of one of the three deadline checks inside the loops, because the final check reports the overrun anyway."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers removing any one of the three; does not establish removing several at once.
**Legibility-target:** for-author

The final check is `fo_due || true  # an overrun in the last file, record or script is reported too` (`devcontainer-config/cc-first-open.sh:317`). `mut3.out` shows both versions passing for each of the three removals.

**Evidence:** `devcontainer-config/cc-first-open.sh:160`, `:277`, `:312`, `:317`, `S/mut3.out`

---

## Claim 15a: "T93 did not fail in 20 runs with the clock alternating 2 s back every 1.5 s, with its output kept"; "44 clean runs across the two loops"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:86`, `:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 20 kept logs and the earlier doc's count; does not explain the one failure.
**Legibility-target:** for-author

`t93/run1.tap` to `run20.tap` each hold one `ok`, and `t93.sh` preloads `step1500.so`. The earlier research says T93 "then passed 24 of 24 alone". 20 + 24 = 44.

**Evidence:** `S/t93/run1.tap`, `S/t93.sh`, `docs/working/research-2026-12-23-health-suite-cost-and-clock.md`

---

## Claim 15b: "The load was read off the screen, between about 5 and 15, and not logged."

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:86`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the load figure; the doc already says it was not logged.
**Legibility-target:** for-orchestrator-synthesis

No log of it exists (paraphrased — no quote available because the claim is about missing output). Nothing needs to change.

**Evidence:** `S/t93.sh`

---

## Claim 16: the times table and its notes

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:90-99`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figures against the author's logs; `cc-first-open.bats` was timed before b1ded518 added one more launch to a test, so 16.6 s is not a timing of HEAD.
**Legibility-target:** for-author

- Every whole-file time and load matches `times-before.txt`, `times-before2.txt` and `times-after.txt`.
- T8 took 2020, 1592 and 839 ms; T38 took 7563, 6520 and 2386 ms. The saving from the second "before" run is 4.9 s.
- The other tests in `install-host.bats` were slower by a net 4.7 s between those two runs.

**Evidence:** `S/times-before.txt`, `S/times-before2.txt`, `S/times-after.txt`, `S/ih-before2.tap`, `S/ih-after.tap`

---

## Claim 17: "What exists", "Invariants", "Prior art", "Plan" and "Gotchas"

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:101-127`
**Type:** Architectural / Invariant / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement against the code; "all eight suites pass" rests on the author's health run, and I ran no whole-repo check.
**Legibility-target:** for-author

- The installer skips its own backup: `if [ "$d" = "$backup" ] || ...; then continue; fi` (`devcontainer-config/install.sh:1244`).
- `fo_due` is called at `:160`, `:277`, `:312` and `:317` of `cc-first-open.sh`.
- T41 writes fixed stamps, for example `installed_epoch=4102444900` (`test/install-host.bats:829`).
- The stated grep returns only FP-174 and FP-175.
- `health1.txt` ends "All checks passed", rc 0.

**Evidence:** `devcontainer-config/install.sh:1239-1249`, `test/install-host.bats:829-831`, `docs/failure-patterns.md:316-317`, `S/fc2-r3/p1.out`, `S/health1.txt`, `S/health1.time`

---

## Claim 18: "For the dev cycle", items 1 to 4

**Location:** `docs/working/research-2026-12-23-clock-step-tests.md:144-149`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap item's existence, the symptom and fix, and the untested-checks gap; does not judge whether the items should be done.
**Legibility-target:** for-orchestrator-synthesis

- The roadmap holds "Agent: steady the four tests that fail when the clock steps" (`docs/roadmap.md:57`).
- The symptom and both fixes match claim 10, item 3 matches claim 14, and item 4 matches claim 15a.
- The two midnight tests are not in the diff.

**Evidence:** `docs/roadmap.md:57`, `S/fc2-r3/p1.out`, `S/mut3.out`

---

## Claim 19: commit df81cc6a, "hold the clock in four tests a 2 s step back can fail"

**Location:** commit df81cc6a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the subject line; the body and note are right.
**Legibility-target:** for-author

A 2 s step can fail three of the four. The commit's own note says so: "the second cc-first-open test cannot fail on a 2 s step, only on 3 s". Already recorded as rubric C5.

**Evidence:** `S/fc2-r3/p6.out`, `S/sweep.out`

---

## Claim 20: commit ceb1a6df, "the release-paste test's edits, and one direct git add, change the size"

**Location:** commit ceb1a6df
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that phrase; the rest of the message (eight suites, ten tests, two outside Paths) matches claims 10 and 11.
**Legibility-target:** for-author

Two of the three same-size edits changed. `echo e > docs/d.md; commit_all land` still replaces `d` with equal-size text (`test/scripts/build-loop-orchestrator.bats:717`). Already recorded as rubric C5.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:706`, `:717`, `:724`, `:769`

---

## Claim 21: commit b1ded518, "The first one now checks the script reads bash's SECONDS... corrects two statements in the research doc... 44 code lines"

**Location:** commit b1ded518
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against its diff; carried by the first two parts, since the line count is exact.
**Legibility-target:** for-author

- The check is of the attribute only (claim 2).
- The diff corrects more than two statements. Besides A1 and A2 it changes the headline ("Outside `docs/`, only files under `test/` changed") and marks the T93 load as not logged.
- 44 is right: 34 added and 10 removed lines under `test/` at d73da547.
- "A script whose own SECONDS stood still passed" is right (p4).

**Evidence:** `S/fc2-r3/p3.out`, `S/fc2-r3/p4.out`

---

## Claim 22: commits d73da547, 501c089e and 8f6ee5f5

**Location:** commits d73da547, 501c089e, 8f6ee5f5
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the subjects against what each commit changes; their bodies make no other claim.
**Legibility-target:** for-author

8f6ee5f5 changes one line, to "No file outside `test/` and `docs/` changes." The other two add the research doc and the pass 1 records (paraphrased — no quote available because these are whole-file additions).

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:109`

---

## Claim 23: rubric rows A1, A2, C2 and C4, "Fixed in b1ded518"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (rows A1, A2, C2, C4)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether HEAD holds each fix; the cited `build-loop-fixtures.bash:32` is the line at d73da547 and is `:34` at HEAD.
**Legibility-target:** for-orchestrator-synthesis

- A1: "the two edits to gate code change the file's size".
- A2: "The single tests are bats' own figures, by the wall clock."
- C2: "It also runs clean filters on unchanged files and stages edits hidden by" (`test/lib/build-loop-fixtures.bash:32`; the sentence ends on :33, read).
- C4: "read off the screen, between about 5 and 15, and not logged".

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:17`, `:62`, `:86`, `:90`, `test/lib/build-loop-fixtures.bash:32-34`

---

## Claim 24: rubric row C1, "the first test checks the script reads bash's running `SECONDS`; both frozen-clock mutants now fail"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (row C1)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two mutants named; does not establish that C1's finding ("pass when the script's own `SECONDS` stands still, which the old ones caught") is closed for every form.
**Legibility-target:** for-orchestrator-synthesis

Both named mutants fail the first test. The third form in claim 2, `local -i SECONDS=0`, still passes both, so C1 is narrowed, not fully closed.

**Evidence:** `test/cc-first-open.bats:219`, `S/fc2-r3/p3.out`

---

## Claim 25: rubric rows C3 and C5, Won't-Fix

**Location:** `docs/reviews/code-review-rubric-2026-12-23-clock-step-tests.md` (rows C3, C5)
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the rows against the performance review and the commits; I did not re-measure the cost.
**Legibility-target:** for-orchestrator-synthesis

- C3's figures and its "asks for no change" match the performance review ("Keep it"; "1.0 to 1.3 s"). The suite total there is an estimate from 40 sampled tests.
- C5 describes both messages correctly (claims 19 and 20), and the research doc does state both points exactly (`:3`, `:17`).

**Evidence:** `docs/reviews/performance-review-2026-12-23-clock-step-tests.md`, `docs/working/research-2026-12-23-clock-step-tests.md:3`, `:17`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 2** (`test/cc-first-open.bats:218`): the integer attribute does not prove the clock runs; `local -i SECONDS=0` passes both new tests and fails both old ones. Narrow the comment, or make the step see the value move.
- **Claim 13** (`docs/working/research-2026-12-23-clock-step-tests.md:80`): "the first covers it" holds only for a frozen `SECONDS` without the integer attribute.
- **Claim 19** (commit df81cc6a): a 2 s step can fail three of the four tests. Already rubric C5.
- **Claim 20** (commit ceb1a6df): two of the three release-paste edits change size. Already rubric C5.
- **Claim 21** (commit b1ded518): same gap as claim 2, and the doc diff corrects more than two statements.
- **Claim 24** (rubric row C1): both named mutants fail, but the finding is not closed for the integer form.

### Unverifiable
- **Claim 15b** (`docs/working/research-2026-12-23-clock-step-tests.md:86`): the T93 load has no log, as the doc says. No action.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message."
- **Answered:** all six items in the brief. (1) claim 6. (2) claims 1, 2. (3) claims 3 to 5. (4) claims 7 to 18. (5) claims 19 to 22. (6) claims 23 to 25.
- **Out of scope:** code quality and whether the fixes are the right ones. I ran no full health check and did not run hermeticity-lint myself. I did run two small suites whole under the stepped git, dispatch (15 tests) and health-prep (9). The rubric's process notes, such as the pre-filter being missing from the install, are outside the rows I was asked to check.
- **Escalate:** one decision for the orchestrator. The `local -i` case is a fault the old tests caught and the new ones miss, which bears on the brief's criterion 2 (no assertion loosened so far that its fault would pass). It is a contrived way to break the script, so either a stronger check or narrower wording in claims 2, 13 and 24 would settle it.
- **Cleanup:** none of my processes is running, and the worktree is unchanged.
