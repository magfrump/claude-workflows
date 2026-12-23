# Code Fact-Check Report

**Repository:** claude-workflows (branch fix/health-suite-cost-and-clock)
**Scope:** `git diff main...HEAD -- test docs/working` and `git log main..HEAD`
**Checked:** 2026-12-23
**Total claims checked:** 38
**Summary:** 32 verified, 2 mostly accurate, 0 stale, 0 incorrect, 4 unverifiable
**Commit:** 26824820
**Replication:** k=3

Merged most-severe-wins from the three replicates beside this file. Claim text and evidence are replicate 1's, except claim 26, which is replicate 2's; where another replicate grouped several claims, its verdict is given on each. References to other claims inside a section use that replicate's own numbers, and so do "R", "LOG" and "R1", which its report defines.

---

## Claim 1: "the `--ended` test no longer fails when the clock steps back 2 s. No script changed. Four other tests can fail on such a step, and two more only at midnight"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--ended` result, the empty `scripts/` diff and the 4 + 2 count against section 3's table; does not establish that no unlisted test exists (Claim 27) or the times (Claims 3a, 3b).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 14): "Covers an independent pattern search of `test/`, `scripts/`, `hooks/` and `devcontainer-config/`; does not prove absence for clock use the patterns miss, or for indirect effects through git's commit order." · r3 (its claim 5): "Covers the changed-file list and the table's 4 + 2 row count; completeness of the list is claim 17."

The new test passes under a 2 s step and the old one fails (Claim 9). `git diff main...HEAD --stat` names no file under `scripts/` (paraphrased — no quote available because the claim is about absence from a diff). The table has four "Yes, rarely" rows and two "Only in a step across local midnight" rows.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:59-66`, provenance in Claim 9

---

## Claim 2: "It exits 0 only for the exact options `check_shellcheck` passes and one file that exists. For anything else it exits 2 and prints a line ... the helper fails the test when that line shows. Every other test in the file keeps the real tool"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:12-14`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument count, order and values, the file test and the helper's refusal; does not establish that the real lint finds anything in the two stubbed runs (it is not run there).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 1): "Covers both tests, the stub's accepted argv and that no other test uses the helper; does not establish that shellcheck itself passes the repo." · r3 (its claim 6): "Covers the two tests' bodies and the only two whole-script runs in the file; same argument-boundary residue as claim 2."

The script's call is `if shellcheck -x -e SC1091 -s bash -S warning "$f" 2>/dev/null; then` (`scripts/health-check.sh`, in `check_shellcheck`; excerpt ends inside the loop, enclosing function — read). That is 8 arguments: `-x`, `-e`, `SC1091`, `-s`, `bash`, `-S`, `warning`, the file. The stub tests `[ $# -eq 8 ] && [ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ] && exit 0` (`test/scripts/health-check.bats:166`). `_run_linted_by_stub` sets `PATH` for one `run` only (`:171`), and only two tests call it (`:181`, `:194`).

**Evidence:** `test/scripts/health-check.bats:161-199`, `scripts/health-check.sh:474-530`, execution in Claims 4 and 5

---

## Claim 3: "After | 64.0 s | 2.8, 7.1, 11.0 | 2.2 s and 2.4 s"; before, "45.6 s and 48.4 s"; "Most of what is left is `setup_file`"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:18-23`
**Type:** Performance
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the author's kept logs; does not establish that the figures repeat, since the timing was not rerun (by instruction).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 3): "Covers agreement with the author's logs; does not establish that a rerun at another load gives the same times." · r3 (its claim 7): "Covers the logged figures; not re-timed, by the brief's rule. The unlogged figures are claim 8."

`LOG/quiet.out` holds `exit 0: 64.0 s steady, 64.1 s wall; load before (2.80517578125, 7.134765625, 11.005859375)` and the two tests at `2248ms` and `2417ms`. `LOG/hc-before.log` has them at `45594ms` and `48405ms`. The per-test times in `LOG/hc-after2.log` sum to well under 20 s of the 64 s (paraphrased — no quote available because it is a sum over 40 lines).

**Evidence:** `LOG/quiet.out`, `LOG/hc-before.log`, `LOG/hc-after2.log`, `LOG/steady.py`

---

## Claim 4: "Before | 146.4 s | 1.2, 7.7, 12.4"; "A first run after the change took 137.0 s while other loops pushed the load from 1 to 27"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:19-23`
**Type:** Performance
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two totals and their loads; does not dispute them. The kept per-test log is consistent with about 146 s.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2 (its claim 2): "Covers only the "before" total and load and the discarded 137.0 s run; does not cover the "after" row or the per-test times, which are Claim 3." · r3 (its claim 8): "Covers the two totals and their loads, which no kept file holds; does not cast doubt on the under-90 s result, which claim 7's log carries."

No kept log holds either total or load, and the doc says so: "only the 64.0 s one was kept in a log" (`:23`). In `LOG/hc-before.log` the two tests alone take 94.0 s, which with one further whole-script lint fits 146 s. A repeat run would be needed, which the brief rules out.

**Evidence:** `LOG/hc-before.log`, `LOG/hc-after.log`

---

## Claim 5: "Each still fails when check 1 is broken ... With check 1 off the script ended 'All checks passed' ... With the clone intact both passed."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:25-34`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removal of the `check_skill_frontmatter` call; does not establish detection of a check 1 that runs but misses other faults.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 4): "Covers removing the `main` call, `-S error`, and one extra argument; does not establish that subtler faults inside check 1 are caught." · r3 (its claim 9): "Covers removing the whole `check_skill_frontmatter` call; does not establish that these tests catch a partial fault inside that check other than the two they name."

Repeated in a clone. `setup_file` was replaced with an empty cache there, to skip the real lint that these two tests do not read. Intact: both `ok`. With the call replaced by `:`, both `not ok` at `[ "$status" -ne 0 ]' failed`, and the output held `All checks passed.` The author's `LOG/broken1.log` shows the same.

Command: `timeout 110 bats -f '^detects skill file' test/scripts/health-check.bats`, cwd `R1/probe`; exit 0 intact, exit 1 with check 1 off; 2026-12-23T09:42:08Z to 09:43:09Z.

**Evidence:** `R1/intact.log`, `R1/check1-off.log`, `LOG/broken1.log`

---

## Claim 6: "With `-S warning` changed to `-S error` in the clone's script, both tests failed with `shellcheck stub: unexpected call: -x -e SC1091 -s bash -S error ...`"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one changed option value; other changes are covered by reading the stub's test only.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 4): "Covers removing the `main` call, `-S error`, and one extra argument; does not establish that subtler faults inside check 1 are caught." · r3 (its claim 9): "Covers removing the whole `check_skill_frontmatter` call; does not establish that these tests catch a partial fault inside that check other than the two they name."

Test 1 failed at `_run_linted_by_stub "$skills_dir"' failed` with that line; the author's `LOG/broken2.log` shows both tests failing the same way at `:181` and `:194`.

Command: `timeout 110 bats -f '^detects skill file' test/scripts/health-check.bats`, cwd `R1/probe`; exit 1; 2026-12-23T09:43:10Z.

**Evidence:** `R1/s-error.log`, `LOG/broken2.log`

---

## Claim 7: "`build-loop.sh` ... refuses an ENDTIME later than its own now. An 80 s probe on this machine saw three steps, each 1.7 s back and then 4.4 s forward 0.1 to 0.2 s later, 33 s apart."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal and the step pattern on this machine now; does not establish that such a step caused the earlier red health run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 5): "Covers the refusal and the step pattern as of this check; does not establish that the pattern holds at other times, or that a step caused the original red run (the doc does not claim it was seen)." · r3 (its claim 10): "Covers the refusal and the machine's present step pattern; does not establish that the pattern was the cause of the past red health run (the brief calls that inferred)."

`[[ "$ENDED_AT" -le "$(date -u +%s)" ]] || usage "--ended's ENDTIME is in the future"` (`scripts/build-loop.sh:953`; excerpt is one line of the option parser — read). An independent 100 s probe printed `34.04s step -1.69`, `34.20s step +4.42`, `66.78s step -1.69`, `66.92s step +4.42`, and the same pair at 1.3 s and 99.5 s.

Command: `timeout 120 python3 probe.py`, cwd `R1`; ran to its end line (the exit code was not captured: it ran in the background); 2026-12-23T09:40:40Z.

**Evidence:** `R1/probe.log`, `scripts/build-loop.sh:948-955`

---

## Claim 8: "The three places that used now use 30 seconds ago ... the loop's commit is 3 minutes old and the later lock 1 minute old, both before ENDTIME. The future case still passes a time an hour ahead and is still refused, and the LOCKTIME comparison is unchanged."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:42`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three assignments and the order at each; does not cover a test stalled so long that the 2-hour rule changes.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 6): "Covers all three sites and every assertion in the test; does not establish behavior for steps back of 30 s or more." · r3 (its claim 11): "Covers the values and both kept cases; see claim 12 for what is no longer tried."

The three are `e="$(u '-30 seconds')"` at `:221`, `:240` and `:244`. Site 1's LOCKTIME is `o="$(u '-1 hour')"`; site 2's is `l="$(u '-5 minutes')"` with the commit at `-3 minutes` (`:237-238`); site 3's are `-2 minutes` and `-1 minute` (`:244`). The future case keeps `f="$(u '+1 hour')"` (`:221`, used at `:227`). The diff changes only these assignments and adds one comment. It changes no assertion.

**Evidence:** `test/scripts/build-loop-dispatch.bats:216-266`, `scripts/build-loop.sh:948-955`, `scripts/build-loop.sh:2214-2234`, execution in Claim 9

---

## Claim 9: "An ENDTIME of exactly now is no longer tried, so a script that wrongly refused one would pass. That fault can only refuse too much, and the old test caught it only when both readings fell in the same second."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-le` to `-lt` fault; the residue is real: that boundary now has no test.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 7): "Covers a `-le` to `-lt` fault at the future check; does not cover faults that shift the script's now by up to 30 s, which the new test also no longer sees." · r3 (its claim 12): "Covers the `-le` to `-lt` fault at `scripts/build-loop.sh:953`; does not cover the ENDTIME-against-tip boundary, which the test still tries at equality."

With line 953's `-le` changed to `-lt`, the new test passed (1 of 1) and the old test failed 3 of 3 with "ENDTIME is in the future". The old test has several chances per run for both readings to share a second, so it caught this fault every time tried here.

Command: `timeout 60 bats -f 'steal --ended takes' test/scripts/build-loop-dispatch.bats`, cwd `R1/p2`; the captured results are `ok` for the new test and three `not ok` for the old (exit codes masked by a pipe to `tee`); 2026-12-23T09:50:03Z.

**Evidence:** `R1/lt-new.log`, `R1/lt-old.log`

---

## Claim 10: "A stub `date` first on `PATH` returns now 2 s behind ... only the script reads now without `-d`" and the four-cell table

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:46-51`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four cells with an independently written stub; does not move git's own clock.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 8): "Covers all four cells with the author's `date` stub, whose text was read; does not cover clock readings made by programs other than `date`." · r3 (its claim 13): "Covers all four cells of the table, one run each; the "old, real clock: passes" cell holds except in the step window the doc describes."

New test: passes stepped and real. Old test (from the merge base): stepped fails with `--ended's ENDTIME is in the future`, real passes. The test's readings go through `u() { date -u -d "$1" ...; }` (`test/scripts/build-loop-dispatch.bats:218`); the script's bare ones are at `scripts/build-loop.sh:953`, `:2233` and `:2261`.

Command: `PATH="$D/shim:$PATH" timeout 60 bats -f 'steal --ended takes' test/scripts/build-loop-dispatch.bats` (and without the shim), cwd `R1/p2`; exits 0, 0 (new), 1, 0 (old); 2026-12-23T09:44:00Z to 09:44:23Z.

**Evidence:** `R1/ended-new-stepped.log`, `R1/ended-new-real.log`, `R1/ended-old-stepped.log`, `R1/ended-old-real.log`

---

## Claim 11: the two `cc-first-open.bats` rows (`:211`, `:221`): "bash's `SECONDS`, which follows the wall clock, across a 2 s sleep, against a 1 s limit"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:61-62`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both tests failing on a 2 s step placed in the sleep; does not measure how often it happens.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 9): "Covers mechanism, line numbers and failure under a hand-made step in the first check of each test; does not establish how often it fails here." · r3 (its claim 14): "Covers the mechanism, the line numbers and failure under a hand-made step; does not establish how often a real step hits."

`fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || ...` (`devcontainer-config/cc-first-open.sh:215`) against `FO_END=$((SECONDS + FO_TIMEOUT))` (`:274`). With `SECONDS` set back 2 after each sleep, both tests failed on their `took longer than FO_TIMEOUT (1s)` check. Under a stepping clock bash printed `0 -1 -1 1 2 0 0` for `$SECONDS`. `LOG/var700.log` shows the `:211` test failing.

Command: `timeout 60 bats -f 'FO_TIMEOUT keeps|the deadline holds' test/cc-first-open.bats`, cwd `R1/p2`; both `not ok` (exit code masked by a pipe to `tee`); 2026-12-23T09:44:36Z.

**Evidence:** `R1/fo.log`, `R1/seconds.log`, `LOG/var700.log`, `test/cc-first-open.bats:211-236`

---

## Claim 12: T38 "the epoch each install writes; the oldest is pruned. Installs are 1.5 to 2 s apart on a quiet machine | Yes, rarely"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism and that a 2 s step can break it; the spacing was seen at a load of 13, not on a quiet machine.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 10a): "Covers the mechanism; does not establish failure at exactly 2 s, which needs installs under 2 s apart." · r3 (its claim 15a): "Covers both mechanisms and T8's failure on a 2 s step; T38's failure was read, not reproduced (0 of 6 failed here, because installs ran 2.9 to 4.2 s apart under load, wider than the step)."

`printf 'installed_epoch=%s\n' "$(date -u +%s)"` (`devcontainer-config/install.sh:1234`), then sorted by epoch and `tail -n +3` removed (`:1249`). With installs 2 to 4 reading 2 s behind, 1 of 11 runs failed: 0 of 6 at a load of 17 (installs mostly 2.3 s or more apart), 1 of 5 at a load of 13 (mostly 1.6 to 1.8 s apart). With 4 s behind, the one run failed.

Command: `timeout 60 bats -f '^T38 ' test/install-host.bats`, cwd `R1/p2`; results as captured (exit codes masked by a pipe); 2026-12-23T09:45Z to 09:49:36Z.

**Evidence:** `R1/t38.log`, `R1/t38b.log`, `R1/t38-4s.log`, `test/install-host.bats:779-794`

---

## Claim 13: "3 of 8 runs failed with installs 2 to 4 reading 2 s behind the first"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63`
**Type:** Performance
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the exact count; the mechanism is Claim 11a.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2 (its claim 10b): "Covers these measured figures (the T94 one is at `:70`); does not weaken the mechanism in Claim 10a." · r3 (its claim 15b): "Covers the quiet-machine spacings and the 3-of-8 rate; the qualitative conclusions they support stand on claims 15a and 16."

`LOG/t38.sh` runs the test eight times this way, but its output was not kept (paraphrased — no quote available because no log exists). The author's run log would settle it. The rate depends on load.

**Evidence:** `LOG/t38.sh`

---

## Claim 14: T8 "everything in the test's home but the destination must be older than a stamp made just after it ... Fails with the stamp set 2 s back"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:64`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison and the stamp set 2 s back; does not reproduce a real kernel clock step.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 11): "Covers the mechanism and the forced failure; does not establish a natural rate." · r3 (its claim 15a): "Covers both mechanisms and T8's failure on a 2 s step; T38's failure was read, not reproduced (0 of 6 failed here, because installs ran 2.9 to 4.2 s apart under load, wider than the step)."

`touch "$S/stamp"; sleep 1` (`test/install-host.bats:287`) and `find "$HOME" -path "$CLAUDE_HOME_DIR" -prune -o -newer "$S/stamp" -print` (`:292`). With the stamp 2 s back the test failed on that `find` line.

Command: `timeout 60 bats -f '^T8 ' test/install-host.bats`, cwd `R1/p2`; `not ok` (exit code masked by a pipe); 2026-12-23T09:44:41Z.

**Evidence:** `R1/t8.log`, `test/install-host.bats:285-294`

---

## Claim 15: the two midnight rows (`board.bats:305`, `health-check.bats:520`), "it then reads -1 days"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:65-66`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Executed for gate 12 with the script's day one behind the test's; the board row, and midnight passing the ordinary way, rest on reading.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 12): "Covers both mechanisms, and the -1 reading by execution; the ordinary-midnight case and the board row were read, not run." · r3 (its claim 16): "Covers `board.bats:305` with the dates one day apart in one direction and gate 12 in both; the parenthesis "both shown by the fact-check" cites a review record this check did not read, but this check reproduced the result."

Gate 12 printed `✓ new-persona: fresh (-1 days since 2026-12-23)` and the test failed on its `0 days` check. For the board, the script writes `(owner, board $(date +%Y-%m-%d))` (`scripts/lib/board-answer.sh:186`) and the test then takes `day="$(date +%Y-%m-%d)"` (`test/scripts/board.bats:309`), so the two differ if the day changes between them in either direction.

Command: `timeout 60 bats -f 'gate 12: a persona last' test/scripts/health-check.bats`, cwd `R1/p2`; `not ok` (exit code masked by a pipe); 2026-12-23T09:48:37Z.

**Evidence:** `R1/g12.log`, `test/scripts/health-check.bats:520-532`, `scripts/health-check.sh:826-893`, `test/scripts/board.bats:305-313`

---

## Claim 16: "`test/install-host.bats:1677` T94 picks the newest backup by file time"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:70`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison only; whether it is safe depends on the spacing in Claim 14b.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers each item's reasoning and line numbers; T94's safety rests on the unlogged 2.8 to 3.1 s spacing (Claim 10b), and nothing here covers forward steps." · r3 (its claim 18): "Covers each named test for a 2 s step back; T94's stated spacing is claim 15b, and a forward step is outside it."

`newest=$(ls -td "$CLAUDE_HOME_DIR"/.claude-workflows-backup/*/ | head -1)` (`test/install-host.bats:1695`).

**Evidence:** `test/install-host.bats:1677-1697`

---

## Claim 17: "The two are 2.8 to 3.1 s apart, so 2 s does not reorder them, but 3 s would."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:70`
**Type:** Performance
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the quoted range; "2 s does not reorder them" holds in the one run made here.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2 (its claim 10b): "Covers these measured figures (the T94 one is at `:70`); does not weaken the mechanism in Claim 10a." · r3 (its claim 15b): "Covers the quiet-machine spacings and the 3-of-8 rate; the qualitative conclusions they support stand on claims 15a and 16."

One run here had the two backups 4.5 s apart, at a load near 17. That is consistent with a shorter gap on a quiet machine but does not confirm the range, and the author's output was not kept. A quiet machine or that output would settle it.

Command: `timeout 60 bats -f '^T94 ' test/install-host.bats` with a `stat` line added, cwd `R1/p2`; `ok` (exit code masked by a pipe); 2026-12-23T09:46:31Z.

**Evidence:** `R1/t94.log`, `LOG/reps.sh`

---

## Claim 18: the other safe-list lines: upper limits only; the 2-hour lock tests; `run-tests.bats` renames logs; board's "today" retries; `dev-cycle.bats` only widens the window

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:71-74`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a step back; does not cover the 4.4 s forward step, which shortens the upper limits.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers each item's reasoning and line numbers; T94's safety rests on the unlogged 2.8 to 3.1 s spacing (Claim 10b), and nothing here covers forward steps." · r3 (its claim 18): "Covers each named test for a 2 s step back; T94's stated spacing is claim 15b, and a forward step is outside it."

- `[ $((SECONDS - t0)) -lt 20 ]` (`test/cc-isolated-functions.bats:2002`, `:2935`); `while time.time() < deadline` (`test/test_cc_sni_proxy.py:167`); `end=$((SECONDS + 30))` and `+ 20` (`test/install-host.bats:546`, `:579`).
- `DISPATCH_CAP=4; STEAL_AGE=7200` (`scripts/build-loop.sh`, just above `steal`). The dispatch suite's other locks are dated now, an hour ago or 2020 (`test/scripts/build-loop-dispatch.bats:180-190`).
- `mv "$f" "$LOG_DIR/2000-01-01 00:00:$(printf '%02d' "$AGED") UTC.log"` (`test/scripts/run-tests.bats:126`).
- `[ "$(date -u +%F)" = "$u" ] && [ "$(TZ=$z date +%F)" = "$l" ] || continue` (`test/scripts/board.bats:860`).
- `--since="$(date +%F)"` (`test/scripts/dev-cycle.bats:137`, `:394`): an earlier day only includes more. The record named for yesterday (`:120`) is never in the future after a step back.

**Evidence:** `test/cc-isolated-functions.bats:1994-2004`, `test/cc-isolated-functions.bats:2928-2937`, `test/test_cc_sni_proxy.py:166-172`, `test/scripts/run-tests.bats:118-128`, `test/scripts/board.bats:845-864`, `test/scripts/dev-cycle.bats:114-141`, `test/scripts/dev-cycle.bats:390-396`

---

## Claim 19: "`test/guides-paste-check.py` uses the monotonic clock. `test/guides-paste-check.bats:89` waits 0.4 s on zsh's `SECONDS` ... under a 3 s limit; the suite still passes with that wait set to 2.4 s."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Executed for the test that judges the line-89 block; the rest of the suite was not rerun with the longer wait.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers each item's reasoning and line numbers; T94's safety rests on the unlogged 2.8 to 3.1 s spacing (Claim 10b), and nothing here covers forward steps." · r3 (its claim 18): "Covers each named test for a 2 s step back; T94's stated spacing is claim 15b, and a forward step is outside it."

`time.monotonic() + timeout` (`test/guides-paste-check.py:172`), `SECONDS < 0.4` (`test/guides-paste-check.bats:89`), `--timeout 3` (`:145`). With 2.4 in place, "these pass beside the failing ones: ... a background job that logs late" passed at a load of 17.

Command: `timeout 110 bats -f 'these pass beside' test/guides-paste-check.bats`, cwd `R1/p2`; `ok` (exit code masked by a pipe); 2026-12-23T09:45:13Z.

**Evidence:** `R1/gp.log`

---

## Claim 20: "Git lists commits on different branches by commit time. `test/scripts/live-verify-trailer-scan.bats` already allows either order."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the one case that merges two branches with gated commits (`:253`) and a run of the suite with git's clock moved per process; does not establish that every other suite is free of order dependence.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers each item's reasoning and line numbers; T94's safety rests on the unlogged 2.8 to 3.1 s spacing (Claim 10b), and nothing here covers forward steps." · r3 (its claim 18): "Covers each named test for a 2 s step back; T94's stated spacing is claim 15b, and a forward step is outside it."

`[ -z "${ANY_ORDER-}" ] || { got="$(sort <<< "$got")"; ...` (`test/scripts/live-verify-trailer-scan.bats:46`), used at `:253`. The suite passed in the Claim 27 run.

**Evidence:** `test/scripts/live-verify-trailer-scan.bats:39-48`, `test/scripts/live-verify-trailer-scan.bats:253`, `R1/pid.log` (command, exit code and time in Claim 27)

---

## Claim 21: the 0.7 s, 1.5 s and 2.3 s cross-check rows ("14 clock-related suites and the old `--ended` file, 845 tests", 1 failed each)

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:83-85`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the kept logs; the runs were not repeated.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 16): "Covers agreement with the logs and the appendix code; the runs were not repeated." · r3 (its claim 20): "Covers suite list, count and named failures from the kept logs; the runs were not repeated."

Each log has `1..845`, 844 `ok` and one `not ok`: `reading the matched files past FO_TIMEOUT...` (`var700.log`), `T93 the merge is reviewed...` (`var1500.log`), and `--prompt --steal --ended...` from `test/scripts/old-dispatch.bats` with `--ended's ENDTIME is in the future` (`var2300.log`). `LOG/variants.sh` lists 15 files, one of them `old-dispatch.bats`.

**Evidence:** `LOG/var700.log`, `LOG/var1500.log`, `LOG/var2300.log`, `LOG/variants.sh`

---

## Claim 22: "All 2925 tests, new versions | every 1 s | all passed"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:82`
**Type:** Reference
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of passes in the kept log; none of the ten skipped tests reads a clock.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 15): "Covers the counts in the kept log; does not establish that the run used exactly the committed test text." · r3 (its claim 19): "Covers the count and result in the kept log; the full run was not repeated, by the brief's rule."

`LOG/shim-all.log` has `1..2925`, 2925 `ok` lines and no `not ok`, but 10 of the `ok` lines are skips, for example `ok 1127 ... # skip settings file has no permissions.allow array`. Precise version: none failed; 2915 passed and 10 were skipped.

**Evidence:** `LOG/shim-all.log`

---

## Claim 23: "a 2 s wait sees no change at a 1 s rhythm ... It does not move file times, and a program started with a cleared environment escapes it."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:87`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the library's design; does not measure how many failures it misses.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 16): "Covers agreement with the logs and the appendix code; the runs were not repeated." · r3 (its claim 20): "Covers suite list, count and named failures from the kept logs; the runs were not repeated."

The offset is `(... / HALF & 1) ? -2 : 0` (`R:148`), so with HALF = 1000 two readings 2 s apart get the same offset. It replaces only library time calls, while the kernel stamps files. `LD_PRELOAD` is an environment variable.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:138-153`

---

## Claim 24: "T93 failed once at the 1.5 s rhythm, on its first check of the installer's output ... It compares no times in its own text"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:89`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where it failed and the absence of a time comparison in the test; does not establish the cause.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 17a): "Covers where it failed and the test's own text; does not explain the failure, so an unlisted clock dependence reached through `install.sh` is not excluded." · r3 (its claim 21): "Covers the failing line, the missing output and the test's text; the 24-of-24 count rests on indirect evidence, and the cause stays open, as the doc says."

The log reads `in test file test/install-host.bats, line 1653` and names the check for both `settings.json: the hooks/wiring.json merge this install applies` and `Aborted. Nothing was changed.`, so it does not say which text was missing, as the doc states.

**Evidence:** `LOG/var1500.log`, `test/install-host.bats:1653`

---

## Claim 25: "at a load near 15 ... It then passed 24 of 24 alone (8 each at the true clock, 1.5 s and 0.7 s)"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:89`
**Type:** Performance
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the load and the repeat count only.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Verified
**Replicate annotations:** r2 (its claim 17b): "Covers the repeat count and the load figure only." · r3 (its claim 21): "Covers the failing line, the missing output and the test's text; the 24-of-24 count rests on indirect evidence, and the cause stays open, as the doc says."

`LOG/reps.sh` runs 8 at each of the three settings and overwrites `t93.log` each time; the one kept log is a pass. The script copies a failing run to `t93-bad-*.log`, and none exists, which supports the claim but does not show 24 runs finished. No load was recorded.

**Evidence:** `LOG/reps.sh`, `LOG/t93.log`

---

## Claim 26: "`check_shellcheck` in `scripts/health-check.sh` lints every `.sh`, `.bash` and `.bats` file one at a time and drops the tool's stderr."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the file selection, the loop and the stderr redirect; does not affect the branch's conclusions.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1 (its claim 21): "Covers the stated roles and "first 11 tests of 40"; "every" file means every one outside the paths the check skips (`.git`, `.claude`, `.worktrees`, `external`, `archive`)." · r3 (its claim 22): "Covers the listed behaviors; "every `.sh`, `.bash` and `.bats` file" holds outside the pruned `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/` directories, which the doc does not mention."

One at a time and stderr dropped are right (`scripts/health-check.sh:523-529`). "Every" misses a qualifier: both searches leave out `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/` at the repo root, e.g. `-not -path "$REPO_ROOT/external/*" -not -path "$REPO_ROOT/archive/*"` (`:506`, `:513`).

**Evidence:** `scripts/health-check.sh:501-535`

---

## Claim 27: "What exists": all three bullets

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93-95`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated roles and "first 11 tests of 40"; "every" file means every one outside the paths the check skips (`.git`, `.claude`, `.worktrees`, `external`, `archive`).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 19): "Covers each named function, count and reference; does not cover the first sentence of `:93` (Claim 18)." · r3 (its claim 22): "Covers the listed behaviors; "every `.sh`, `.bash` and `.bats` file" holds outside the pruned `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/` directories, which the doc does not mention."

`for f in "${shell_files[@]}"; do` with `2>/dev/null` (`scripts/health-check.sh`, `check_shellcheck` — read); `exit "$FAIL"` in `main`. The suite has 40 `@test` lines and tests 1 to 11 (`:55-132`) are the ones that read `HC_OUTPUT` or `HC_STATUS`. ENDTIME before LOCKTIME: `[[ "$ENDED_AT" -ge "$ENDED_LOCK_AT" ]] || usage ...` (`scripts/build-loop.sh:954`).

**Evidence:** `scripts/health-check.sh:474-530`, `scripts/health-check.sh:1096-1125`, `test/scripts/health-check.bats:34-132`, `scripts/build-loop.sh:948-955`

---

## Claim 28: "Invariants": gate 6 reads the `setup_file` run; the two refusals keep their cases; no file under `scripts/` changes

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:99-101`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this diff; the refusal cases also ran green in Claim 9.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 19): "Covers each named function, count and reference; does not cover the first sentence of `:93` (Claim 18)." · r3 (its claim 22): "Covers the listed behaviors; "every `.sh`, `.bash` and `.bats` file" holds outside the pruned `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/` directories, which the doc does not mention."

`local sec; sec="$(_section "shellcheck")"` reads the cached output (`test/scripts/health-check.bats:112`), and `setup_file` runs `bash "$SCRIPT"` with no stub (`:27-36`). The refusal cases are at `test/scripts/build-loop-dispatch.bats:227-228`.

**Evidence:** `test/scripts/health-check.bats:27-36`, `test/scripts/health-check.bats:111-116`, `test/scripts/build-loop-dispatch.bats:227-228`

---

## Claim 29: "Prior art": `_run_check_bats` puts a stub `nproc` first on `PATH`; `board.bats` compares file times as epoch values because a step back changed how `ls` printed them

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:105-106`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both exist and give the stated reason.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 19): "Covers each named function, count and reference; does not cover the first sentence of `:93` (Claim 18)." · r3 (its claim 23): "Covers the references, their stated content and the size estimates; not whether other failure patterns are relevant."

`path="$BATS_TEST_TMPDIR/nproc-bin:$PATH"` (`test/scripts/health-check.bats:298`). `# Epoch times, not ls's default ... so a clock that steps back (seen under WSL2) turned an unchanged entry's "13:17" into "2026"` (`test/scripts/board.bats:447-450`).

**Evidence:** `test/scripts/health-check.bats:288-301`, `test/scripts/board.bats:447-453`

---

## Claim 30: Plan, Gotchas and Prior failures (sizes, FP-155, FP-174, FP-175, the grep)

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:108-120`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grep's three hits, what each entry says and the sizes; does not check the fixes those entries refer to.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 19): "Covers each named function, count and reference; does not cover the first sentence of `:93` (Claim 18)." · r3 (its claim 23): "Covers the references, their stated content and the size estimates; not whether other failure patterns are relevant."

The quoted grep returns exactly lines 297, 316 and 317: FP-155 (`four-document-link-cycle-between-stub-and-spec`, matching only on "stub"), FP-174 (`another-process-deletes-an-entry-mid-listing`, `fix:narrow-the-guard`) and FP-175 (`echo-pipe-grep-q-sigpipe-141`, `fix:remove-the-path`). `git diff --numstat` gives 22 and 4 added lines for the two test files.

**Evidence:** `docs/failure-patterns.md:297`, `docs/failure-patterns.md:316-317`

---

## Claim 31: "Appendix: the stepping clock": the build command, the code and "`HALF` is the rhythm in milliseconds"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:138-153`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the printed code builds and moves bash's clock.
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3 (its claim 24): "Covers the constants, the floor rule and the quoted prior figures; the slow-set bound is the earlier research's replay, not a measurement after this change, as the doc states."

Extracted from the doc and built with `gcc -Wall -shared -fPIC -O2 -DHALF=700` (exit 0; one `-Wall` warning, a flag the doc does not use). Preloaded, bash printed `0 -1 -1 1 2 0 0` for `$SECONDS` at 0.35 s intervals.

Command: `LD_PRELOAD=$D/step700.so bash -c 'for i in 1 2 3 4 5 6 7; do echo -n "$SECONDS "; sleep 0.35; done; echo'`, cwd `R1/p2`; output captured (exit code masked by a pipe); 2026-12-23T09:50:01Z.

**Evidence:** `R1/seconds.log`, `R1/appendix.c`

---

## Claim 32: "For the dev cycle": all four items

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:155-160`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited facts (default of 60, the failure-pattern file being on the review floor, the 6% figure); the proposed fixes are suggestions and were not tried, and `install-host.bats` bounding the slow set is an inference from single-file times.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 20): "Covers the stated causes, the default of 60 and the cited research; the proposed remedies were reasoned through, not run." · r3 (its claim 24): "Covers the constants, the floor rule and the quoted prior figures; the slow-set bound is the earlier research's replay, not a measurement after this change, as the doc states."

`FO_TIMEOUT="${FO_TIMEOUT:-60}"` (`devcontainer-config/cc-first-open.sh:18`). `test/scripts/build-loop-dispatch.bats:36` holds the loop prompt's `(docs/failure-patterns.md is on the floor)`. The 2026-12-22 research says `Only 6% of suite time, within error, because install-host.bats then bounds the slow set` (`:95`) and gives that file 188 s alone (`:38`), against 64 s here.

**Evidence:** `devcontainer-config/cc-first-open.sh:18`, `docs/working/research-2026-12-22-health-run-cost.md:38`, `docs/working/research-2026-12-22-health-run-cost.md:95`

---

## Claim 33: "Found by searching `test/` and the scripts it runs for every way they read a clock or compare file times, then reading each hit." (completeness of section 3)

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:57`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that an independent search and a differently built moving clock found no unlisted test; does not prove none exists, chiefly for order that depends on commit times in suites not run here.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 14): "Covers an independent pattern search of `test/`, `scripts/`, `hooks/` and `devcontainer-config/`; does not prove absence for clock use the patterns miss, or for indirect effects through git's commit order." · r3 (its claim 17): "Covers a 2 s step back; does not cover the 4.4 s forward step that follows it here, which shortens rather than lengthens the "upper limit" loops (tightest: `deadline = time.time() + 5` at `test/test_cc_sni_proxy.py:166`), a case the section does not claim to treat."

An independent grep of `test/`, `scripts/`, `hooks/` and `devcontainer-config/` for clock reads, `SECONDS`, file-time comparisons and `--since` gave no candidate missing from the table or the safe list (paraphrased — no quote available because it is an absence over some 200 hits). A library that puts each process with an odd process number 2 s behind was then run over 13 suites, most of which the author's variant runs did not cover. Of 336 tests, 335 were ok; the one failure is not about the clock: `convention-migrations.bats:47`, `Not a valid object name refs/heads/main`, because the scratch clone has no `main` branch.

Command: `LD_PRELOAD="$1/pid.so" timeout 400 bats --jobs 6 ...` (13 files, in `R1/run.sh`), cwd `R1/clone`; exit 1 (the clone's missing branch); 2026-12-23T09:48:28Z.

**Evidence:** `R1/pid.log`, `R1/run.sh`, `R1/pid.c`

---

## Claim 34: "ENDTIME is 30 seconds ago, never now: the wall clock can step back 2 s before the script reads it."

**Location:** `test/scripts/build-loop-dispatch.bats:219`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every valid past ENDTIME in the test; the deliberate bad values (future, before LOCKTIME, malformed) are by design not 30 s ago. The step seen is 1.69 s, which "2 s" rounds up.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 21): "Covers the three `e=` assignments and the observed step size; the usage-error cases deliberately pass other ENDTIMEs (`$f` an hour ahead, `$o` an hour ago)." · r3 (its claim 4): "Covers all three assignments and the order LOCKTIME, tip, ENDTIME at each; does not establish anything for a step back over 30 s."

All three assignments read `'-30 seconds'` (`:221`, `:240`, `:244`). Steps of -1.69 s were seen (Claim 6), and the test passes with the script 2 s behind (Claim 9).

**Evidence:** `test/scripts/build-loop-dispatch.bats:216-266`, `R1/probe.log`, `R1/ended-new-stepped.log` (commands, exit codes and times in Claims 6 and 9)

---

## Claim 35: "the real one lints every shell file each time (about 45 s a test), and the gate 6 tests cover it. The stub passes only the call check_shellcheck makes, on a file that exists. Anything else exits 2 and says so on stdout (the script drops stderr), which _run_linted_by_stub refuses: a failed lint would otherwise satisfy the tests' non-zero exit."

**Location:** `test/scripts/health-check.bats:155-160`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each clause; "gate 6 tests cover it" means the cached whole-repo run plus three fixture tests, and those three skip when shellcheck is not installed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 22): "Covers the stub, the stderr claim, the refusal and gate 6's use of the real tool; "every shell file" carries the exclusions in Claim 18, and three of the four gate 6 tests skip when shellcheck is not installed." · r3 (its claim 1): "Covers which tests keep the real tool and the per-test cost before the change; does not establish that gate 6's fixture tests run where shellcheck is absent (they `skip`)."

- Who drops stderr: `check_shellcheck`, by `2>/dev/null` on the call. Stdout is not redirected, so the stub's `echo` reaches `$output`.
- Failed lint and exit code: `check_shellcheck` calls `fail` on a non-zero exit and `main` ends with `exit "$FAIL"`, so a refused call would satisfy `[ "$status" -ne 0 ]` (`:184`, `:197`).
- Gate 6: `:111` asserts `✓ scripts/health-check.sh` and no `✗` in the real run; `:447` proves a real warning fails the gate; `:459` and `:471` cover the skipped worktrees and the empty scan.
- Time: 45.6 s and 48.4 s in `LOG/hc-before.log`.

**Evidence:** `test/scripts/health-check.bats:111-116`, `test/scripts/health-check.bats:161-199`, `test/scripts/health-check.bats:447-477`, `scripts/health-check.sh:474-530`, `R1/s-error.log`, `R1/check1-off.log` (commands, exit codes and times in Claims 4 and 5)

---

## Claim 36: commit d1e275ca: "The two check-1 tests that run the whole script now use a strict stub shellcheck: the file alone takes 64.0 s, from 146.4 s. The --ended test's ENDTIME is 30 s ago, not now ..."

**Location:** `test/scripts/health-check.bats:155-199` (commit message d1e275ca)
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the described changes and the 64.0 s figure; the 146.4 s total has no kept log (Claim 3b).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 23): "Covers what the messages say of the diff; the review labels (A1-A3, C1-C4) and the C2 reason were not checked, because this pass may not read the earlier review records, and "146.4 s" shares Claim 2's limit." · r3 (its claim 25): "Covers what each says changed and the size line; the `146.4 s` in d1e275ca is claim 8, and the rubric's reasons were not judged."

The diff matches the message, and behavior was run in Claims 4, 5 and 9. "Lint once" in the title refers to the whole-repo lint; the gate 6 fixture tests still lint a few small files of their own.

**Evidence:** `test/scripts/health-check.bats:155-199`, `test/scripts/build-loop-dispatch.bats:219-244`, `LOG/quiet.out`

---

## Claim 37: commit dee2225a: "correct the count of listed tests and a line number"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:3` (commit message dee2225a)
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that commit's diff.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 23): "Covers what the messages say of the diff; the review labels (A1-A3, C1-C4) and the C2 reason were not checked, because this pass may not read the earlier review records, and "146.4 s" shares Claim 2's limit." · r3 (its claim 25): "Covers what each says changed and the size line; the `146.4 s` in d1e275ca is claim 8, and the rubric's reasons were not judged."

It changes "Five other tests" to "Four other tests ... and two more only at midnight", and `board.bats:303` to `:305`, which is where the test starts.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:65`, `test/scripts/board.bats:305`

---

## Claim 38: commit 26824820: "Doc wording only; no test changed since d1e275ca. Adds the pass's reports and rubric. Size: 31 code lines against main"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:23` (commit message 26824820)
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test diff, the files added and the size; does not check that rows A1-A3, C1, C3 and C4 were addressed or C2's reason, since those files were off limits.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 23): "Covers what the messages say of the diff; the review labels (A1-A3, C1-C4) and the C2 reason were not checked, because this pass may not read the earlier review records, and "146.4 s" shares Claim 2's limit." · r3 (its claim 25): "Covers what each says changed and the size line; the `146.4 s` in d1e275ca is claim 8, and the rubric's reasons were not judged."

`git diff d1e275ca..HEAD --stat -- test` is empty (paraphrased — no quote available because the output is empty). `git diff main...HEAD --numstat -- test` gives `4 3` and `22 2`, 31 in all. The commit adds four files under `docs/reviews/`.

**Evidence:** `test/scripts/build-loop-dispatch.bats:219-244`, `test/scripts/health-check.bats:155-194`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- "All 2925 tests ... all passed" in the research doc's cross-check table: none failed, 2915 passed, 10 skipped (all three replicates).
- "lints every `.sh`, `.bash` and `.bats` file": it leaves out `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/` (replicate 2).

### Unverifiable
- The 146.4 s and 137.0 s totals and loads, T38's "3 of 8" and spacing, T94's spacing, and T93's "24 of 24" and load have no kept log.

## Escalations

None. All three replicates wrote "nothing".

## Verdict stability

38 clusters, 36 in agreement (94.7%). Disagreements:

- Claim 25: r1=Unverifiable, r2=Unverifiable, r3=Verified
- Claim 26: r1=Verified, r2=Mostly accurate, r3=Verified

## Submitted Claims

### Submitted claim 1: "Seven changed copies of `build-loop.sh`, each weakening or shifting one takeover refusal, all fail the new `--ended` test, and the unchanged script passes it." (each at the assertion for the refusal it broke)

**Submitted by:** security-reviewer
**Location:** `test/scripts/build-loop-dispatch.bats:216-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these seven edits, one at a time, and the intact script before and after them; does not establish that other changes are caught (the lock-reason match `LOCK_RE`, `STEAL_AGE`, a tip check that is lax by a different amount, two edits at once), nor that the test catches a script that refuses too much.

The edits were made afresh from the claim's descriptions. They touch four checks, and each target text occurs exactly once in the script:

```bash
# scripts/build-loop.sh, steal()
elif [[ "${BASH_REMATCH[3]}" != "$ENDED_LOCK" ]]; then ...
elif [[ "$t" -ge "$ENDED_AT" ]]; then ...
# scripts/build-loop.sh, --ended parsing
[[ "$ENDED_AT" -le "$(date -u +%s)" ]] || usage "--ended's ENDTIME is in the future"
[[ "$ENDED_AT" -ge "$ENDED_LOCK_AT" ]] || usage "--ended's ENDTIME is before its LOCKTIME: a loop cannot end before its dispatch"
```

(messages cut at `...`; both enclosing units read whole)

Each copy was run with `timeout 300 bats -f "steal --ended takes" test/scripts/build-loop-dispatch.bats` in the clone's root:

| Copy | Change | Exit | Failing line | The refusal the test wanted |
|---|---|---|---|---|
| intact, before | none | 0 | none | none |
| m1 | tip check `-ge` to `-gt` | 1 | 260 | tip not before ENDTIME |
| m2 | tip compared with now, not ENDTIME | 1 | 260 | tip not before ENDTIME |
| m3 | tip check 20 s too lax (`ENDED_AT + 20`) | 1 | 260 | tip not before ENDTIME |
| m4 | tip check off | 1 | 260 | tip not before ENDTIME |
| m5 | LOCKTIME comparison off | 1 | 247 | lock is from another time than LOCKTIME |
| m6 | future check off | 1 | 232 | "--ended's ENDTIME is in the future" |
| m7 | ENDTIME-before-LOCKTIME check off | 1 | 232 | "--ended's ENDTIME is before its LOCKTIME" |
| intact, after | none | 0 | none | none |

Line 232 is the shared assertion of the usage-error loop, so m6 and m7 are told apart by the wanted message the test printed. In m1 to m5 the changed script took the worktree (status 0) where the test wanted a refusal. In m6 and m7 it got past the usage check and exited 2 where the test wanted 1.

**Evidence:** `test/scripts/build-loop-dispatch.bats:216-268`, `scripts/build-loop.sh:948-955`, `scripts/build-loop.sh:2214-2234`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock/review/sub/probe.log`

---

### Submitted claim 2: "the stub in `_run_linted_by_stub` accepts no other split of the same seven option words into seven arguments"

**Submitted by:** security-reviewer (its "Correction to a fact-check residue"), sent on by the orchestrator because fact-check replicate r3 said the opposite
**Location:** `test/scripts/health-check.bats:166`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how the seven option arguments may be split, with an existing file as the eighth; does not establish anything about the file argument beyond `-f` (such as whether it can be read), or that the real shellcheck would accept the same calls.

The stub's whole test is one line:

```sh
[ $# -eq 8 ] && [ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ] && exit 0
```

The wanted string holds exactly six spaces. Joining seven arguments puts in six spaces of its own, so on a match no argument can contain a space, and each argument must be exactly one word in order. An argument holding two words would need an empty argument elsewhere to keep the count at seven, and that leaves a seventh space in the joined string.

The run agrees. The stub body, taken from the reviewed file, was called with all 1716 ways to share the seven words, in order, among seven arguments (empty ones allowed). It accepted one: `-x`, `-e`, `SC1091`, `-s`, `bash`, `-S`, `warning`.

The statement in `docs/reviews/code-fact-check-report-r3-2026-12-23-health-suite-cost-and-clock.md:40`, "a different split of the same words into seven arguments would pass", is therefore wrong. Replicate r2 (line 38 of its report) had it right.

**Evidence:** `test/scripts/health-check.bats:161-173`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock/review/sub/probe.log`
