Commit: 26824820

# Code Fact-Check Report

**Commit:** 26824820
**Repository:** /workspace/.worktrees/wt-2026-12-23-health-suite-cost-and-clock (branch fix/health-suite-cost-and-clock)
**Scope:** `git diff main...HEAD -- test docs/working` and `git log main..HEAD`; review records in `docs/reviews/` not read as claims
**Checked:** 2026-12-23
**Total claims checked:** 26
**Summary:** 23 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Paths and provenance. `LOGS` is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock`; `R3` is `LOGS/review/r3`. Author logs are `LOGS/*.log`; this check's own runs are `R3/*.log`, each opening with its exact command, working directory and UTC start time and ending with its exit code (09:42 to 09:49 UTC, load average 11 to 16). They ran in scratch clones `R3/c2`, `R3/c3`, `R3/c4` of 26824820, driven by `R3/run1.sh` and `R3/run2.sh`. For the health-check runs a pass-all `shellcheck` was put on the outer `PATH`, only to shorten `setup_file`; the tests under check put their own strict stub ahead of it. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "The two tests below look at gate 1 alone but run the whole script ... the real one lints every shell file each time (about 45 s a test), and the gate 6 tests cover it."

**Location:** `test/scripts/health-check.bats:155-157`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which tests keep the real tool and the per-test cost before the change; does not establish that gate 6's fixture tests run where shellcheck is absent (they `skip`).

The gate 6 repo-wide test reads the `setup_file` output, made by `run bash "$SCRIPT"` (`test/scripts/health-check.bats:29`) with no `PATH` change, and pins `[[ "$sec" == *"✓ scripts/health-check.sh"* ]]` (`:113`) and `[[ "$sec" != *"✗"* ]]` (`:115`). A gate 6 warning fixture also runs the real tool: `[[ "$output" == *"✗ scripts/bad.sh"* ]]` (`:455`). The before log has `detects skill file with no YAML frontmatter in 45594ms` and `... missing description field in 48405ms` (`hc-before.log:13-14`).

**Evidence:** `test/scripts/health-check.bats:27-36`, `test/scripts/health-check.bats:111-116`, `test/scripts/health-check.bats:447-477`, `LOGS/hc-before.log`

---

## Claim 2: "The stub passes only the call check_shellcheck makes, on a file that exists. Anything else exits 2 and says so on stdout (the script drops stderr)"

**Location:** `test/scripts/health-check.bats:157-159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the eight-argument count, the seven fixed values, the file test and the refusal path; does not establish argument boundaries, since the seven are compared as one joined string (a different split of the same words into seven arguments would pass).

The script calls `if shellcheck -x -e SC1091 -s bash -S warning "$f" 2>/dev/null; then` (`scripts/health-check.sh:529`): seven fixed words and one file, eight arguments, stderr dropped by the script and stdout kept. The stub tests `[ $# -eq 8 ] && [ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ] && exit 0` (`test/scripts/health-check.bats:166`). Run intact, both tests pass (exit 0). With `-S error` in the script, both fail at `_run_linted_by_stub "$skills_dir"` and print `shellcheck stub: unexpected call: -x -e SC1091 -s bash -S error ...` (exit 1).

**Evidence:** `scripts/health-check.sh:522-535`, `test/scripts/health-check.bats:161-173`, `R3/hc-intact.log`, `R3/hc-Serror.log`

---

## Claim 3: "which _run_linted_by_stub refuses: a failed lint would otherwise satisfy the tests' non-zero exit."

**Location:** `test/scripts/health-check.bats:159-160`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the non-zero-exit check only, as the comment says; the tests' third check (the message naming the fixture) would still catch a disabled check 1 without the guard.

With check 1 off, the lint call changed and the guard line removed, both tests got past `[ "$status" -ne 0 ]` and failed one line later, at `echo "$output" | grep -q "_test_no_frontmatter: no YAML frontmatter found"` (`test/scripts/health-check.bats:185`) and its twin at `:198`. So the failed lint alone did satisfy the exit check.

**Evidence:** `test/scripts/health-check.bats:172`, `test/scripts/health-check.bats:184-185`, `R3/hc-noguard.log`

---

## Claim 4: "ENDTIME is 30 seconds ago, never now: the wall clock can step back 2 s before the script reads it."

**Location:** `test/scripts/build-loop-dispatch.bats:219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all three assignments and the order LOCKTIME, tip, ENDTIME at each; does not establish anything for a step back over 30 s.

All three read `e="$(u '-30 seconds')"` (`:221`, `:240`, `:244`). LOCKTIME is `o="$(u '-1 hour')"` (`:221`), `l="$(u '-5 minutes')"` (`:237`), and `a="$(u '-2 minutes')"; b="$(u '-1 minute')"` (`:244`), all before ENDTIME; the tip is committed at `$(u '-3 minutes')` (`:238`). The branch diff changes only the comment and these three values, no assertion (paraphrased — no quote available because the claim is absence of other changed lines). A 100 s probe here saw steps of -1.69 s, then +4.42 s about 0.16 s later, three times, 32.7 s apart.

**Evidence:** `test/scripts/build-loop-dispatch.bats:216-266`, `scripts/build-loop.sh:951-954`, `R3/probe.py`, `R3/probe.out`

---

## Claim 5: "No script changed. Four other tests can fail on such a step, and two more only at midnight; section 3 lists them, unchanged."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed-file list and the table's 4 + 2 row count; completeness of the list is claim 17.

`git diff --name-only main...HEAD` lists only two `test/scripts/*.bats` files, the research doc and `docs/reviews/` records, nothing under `scripts/` (paraphrased — no quote available because the claim is absence from a file list). The table has four "Yes, rarely" rows and two "Only in a step across local midnight" rows.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:59-66`

---

## Claim 6: "Their three checks each (run, non-zero exit, the message naming the fixture) are unchanged. Every other test in the file keeps the real tool ... It exits 0 only for the exact options `check_shellcheck` passes and one file that exists."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:12-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two tests' bodies and the only two whole-script runs in the file; same argument-boundary residue as claim 2.

The diff replaces one line per test, `HEALTH_CHECK_SKILLS_DIR="$skills_dir" run bash "$SCRIPT"`, by `_run_linted_by_stub "$skills_dir"` (`test/scripts/health-check.bats:181`, `:194`), leaving `[ "$status" -ne 0 ]` and the greps. The `PATH` change is a prefix to one `run` (`:171`), so it does not reach other tests.

**Evidence:** `test/scripts/health-check.bats:161-199`, `R3/hc-intact.log`

---

## Claim 7: "After | 64.0 s | 2.8, 7.1, 11.0 | 2.2 s and 2.4 s"; before-row test times "45.6 s and 48.4 s"; "Most of what is left is `setup_file`, which runs the real lint once."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:18-23`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the logged figures; not re-timed, by the brief's rule. The unlogged figures are claim 8.

`quiet.out:3` reads `exit 0: 64.0 s steady, 64.1 s wall; load before (2.80517578125, 7.134765625, 11.005859375)`. `hc-after2.log:13-14` gives 2248 ms and 2417 ms. Its 40 test times sum to 12.7 s, so about 51 of the 64 s lie outside the tests, where `setup_file` runs. `steady.py` times with `time.clock_gettime(time.CLOCK_MONOTONIC_RAW)`.

**Evidence:** `LOGS/quiet.out`, `LOGS/hc-before.log`, `LOGS/hc-after2.log`, `LOGS/steady.py`, `test/scripts/health-check.bats:34-36`

---

## Claim 8: "Before | 146.4 s | 1.2, 7.7, 12.4" and "A first run after the change took 137.0 s while other loops pushed the load from 1 to 27"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-23`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two totals and their loads, which no kept file holds; does not cast doubt on the under-90 s result, which claim 7's log carries.

The doc says so itself: `only the 64.0 s one was kept in a log`. The before figure is plausible: that log's 40 tests sum to 98.8 s, and about 48 s more for one `setup_file` run fits. Verifying it would need a re-run of the old file alone on a quiet machine, which the brief rules out. The commit message of d1e275ca repeats `from 146.4 s`.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:23`, `LOGS/hc-before.log`, `LOGS/hc-after.log`

---

## Claim 9: "Each still fails when check 1 is broken ... With check 1 off the script ended "All checks passed" ... With the clone intact both passed." and "With `-S warning` changed to `-S error` ... both tests failed"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:25-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers removing the whole `check_skill_frontmatter` call; does not establish that these tests catch a partial fault inside that check other than the two they name.

Repeated here. Intact: both pass, exit 0. With `check_skill_frontmatter` (`scripts/health-check.sh:1101`) replaced by `:`, both fail at `[ "$status" -ne 0 ]`, exit 1, and the output holds `All checks passed` twice, once per test. The `-S error` case is claim 2's. The author's logs show the same.

**Evidence:** `scripts/health-check.sh:1095-1123`, `R3/hc-intact.log`, `R3/hc-nocheck1.log`, `R3/hc-Serror.log`, `LOGS/broken1.log`, `LOGS/broken2.log`

---

## Claim 10: "The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now. An 80 s probe on this machine saw three steps, each 1.7 s back and then 4.4 s forward 0.1 to 0.2 s later, 33 s apart."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the refusal and the machine's present step pattern; does not establish that the pattern was the cause of the past red health run (the brief calls that inferred).

`[[ "$ENDED_AT" -le "$(date -u +%s)" ]] || usage "--ended's ENDTIME is in the future"` (`scripts/build-loop.sh:953`). A fresh 100 s probe reproduced it: `7.67 s: step -1.69`, `7.82 s: step +4.42`, then the same at 40.4 s and 73.1 s.

**Evidence:** `scripts/build-loop.sh:948-955`, `R3/probe.out`

---

## Claim 11: "the loop's commit is 3 minutes old and the later lock 1 minute old, both before ENDTIME. The future case still passes a time an hour ahead and is still refused, and the LOCKTIME comparison is unchanged."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the values and both kept cases; see claim 12 for what is no longer tried.

`f="$(u '+1 hour')"` feeds `"--steal --ended $o $f::--ended's ENDTIME is in the future"` (`test/scripts/build-loop-dispatch.bats:221`, `:227`), and `--steal --ended $e $o` keeps the before-LOCKTIME case (`:228`). The test passes as written.

**Evidence:** `test/scripts/build-loop-dispatch.bats:221-247`, `R3/ended-new.log`

---

## Claim 12: "An ENDTIME of exactly now is no longer tried, so a script that wrongly refused one would pass. That fault can only refuse too much, and the old test caught it only when both readings fell in the same second."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `-le` to `-lt` fault at `scripts/build-loop.sh:953`; does not cover the ENDTIME-against-tip boundary, which the test still tries at equality.

Under `-lt`, an ENDTIME is wrongly refused only when `$ENDED_AT` equals the script's `date -u +%s`; the old value was a whole-second `now`, so equality needed the same second. The new value is 30 s lower. A refusal takes no lock, so the fault errs one way. The tip boundary is still tested: `for c in "$e" "$(u "$e +1 second")"` (`test/scripts/build-loop-dispatch.bats:257`).

**Evidence:** `scripts/build-loop.sh:953`, `test/scripts/build-loop-dispatch.bats:255-261`

---

## Claim 13: "A stub `date` first on `PATH` returns now 2 s behind and leaves given times alone. In this test only the script reads now without `-d` ... Old test fails: `--ended's ENDTIME is in the future`; New test passes"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:46-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all four cells of the table, one run each; the "old, real clock: passes" cell holds except in the step window the doc describes.

The test's only clock helper is `u() { date -u -d "$1" +%Y-%m-%dT%H:%M:%SZ; }` (`test/scripts/build-loop-dispatch.bats:218`). Re-run with the author's stub: old test exit 1 with `--ended's ENDTIME is in the future`, new test exit 0; both exit 0 on the real clock.

**Evidence:** `LOGS/shim/date`, `R3/ended-old-shim.log`, `R3/ended-new-shim.log`, `R3/ended-old.log`, `R3/ended-new.log`

---

## Claim 14: the `cc-first-open.bats:211` and `:221` rows: "bash's `SECONDS`, which follows the wall clock, across a 2 s sleep, against a 1 s limit ... Yes, rarely"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:61-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism, the line numbers and failure under a hand-made step; does not establish how often a real step hits.

`fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || ...` (`devcontainer-config/cc-first-open.sh:215`; excerpt ends inside the one-line function — read), with `FO_END=$((SECONDS + FO_TIMEOUT))` (`:274`) and the tests' `sleep 2` under `FO_TIMEOUT=1`. Under the stepping library bash printed `0 1 -1 1 2 0 1 3 3 2 2 4` for `$SECONDS`, so it does follow the wall clock (zsh too). With one 2 s step inside each slow read both tests fail. The author's 0.7 s run failed test 12, `reading the matched files past FO_TIMEOUT`.

**Evidence:** `test/cc-first-open.bats:211-236`, `devcontainer-config/cc-first-open.sh:214-215`, `devcontainer-config/cc-first-open.sh:274-317`, `R3/fo.log`, `LOGS/var700.log`

---

## Claim 15a: the T38 and T8 rows: "the epoch each install writes; the oldest is pruned"; "file times: everything in the test's home but the destination must be older than a stamp made just after it"; both "Yes, rarely"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both mechanisms and T8's failure on a 2 s step; T38's failure was read, not reproduced (0 of 6 failed here, because installs ran 2.9 to 4.2 s apart under load, wider than the step).

T8: with the stamp set 2 s back the test fails at `[ -z "$(find "$HOME" -path "$CLAUDE_HOME_DIR" -prune -o -newer "$S/stamp" -print)" ]` (`test/install-host.bats:292`). T38: each install writes `printf 'installed_epoch=%s\n' "$(date -u +%s)"` (`devcontainer-config/install.sh:1234`), and pruning keeps the two highest, `sort ... -k1,1nr -k2,2r | tail -n +3` (`:1249`, elided). When a later install's epoch falls below the first's, the first (symlink) backup survives and `[ -z "$(find ... -type l)" ]` (`test/install-host.bats:791`, elided) fails; that needs a spacing under the step.

**Evidence:** `test/install-host.bats:285-294`, `test/install-host.bats:779-792`, `devcontainer-config/install.sh:1225-1251`, `R3/t8.log`, `R3/t38-1.log`, `R3/spacing.log`

---

## Claim 15b: "Installs are 1.5 to 2 s apart on a quiet machine"; "3 of 8 runs failed with installs 2 to 4 reading 2 s behind the first"; T94's two are "2.8 to 3.1 s apart"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quiet-machine spacings and the 3-of-8 rate; the qualitative conclusions they support stand on claims 15a and 16.

`reps.sh` and `t38.sh` produce these numbers, but their output was not kept, and the machine was not quiet during this check. At a load near 11 this check measured 2.9 to 4.2 s between T38 installs and 6.1 to 8.1 s between T94's two, consistent with smaller gaps on a quiet machine. A quiet-machine re-run would settle it.

**Evidence:** `LOGS/reps.sh`, `LOGS/t38.sh`, `R3/spacing.log`, `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:70`

---

## Claim 16: the two midnight rows: "Only in a step across local midnight ... it then reads -1 days. The ordinary passing of midnight breaks it too"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:65-66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `board.bats:305` with the dates one day apart in one direction and gate 12 in both; the parenthesis "both shown by the fact-check" cites a review record this check did not read, but this check reproduced the result.

Gate 12: with the test's date a day ahead of the script's (a step back) and a day behind (ordinary passing), the test fails at `[[ "$output" == *"✓ new-persona: fresh (0 days since"* ]]`, and the script prints `fresh (-1 days since 2026-12-24)` in the first case. Board: `day="$(date +%Y-%m-%d)"` (`test/scripts/board.bats:309`) is read after the script's `board $(date +%Y-%m-%d)` (`scripts/lib/board-answer.sh:186`), and a one-day difference fails the test.

**Evidence:** `test/scripts/health-check.bats:520-532`, `scripts/health-check.sh:828-880`, `R3/gate12b+1.log`, `R3/gate12b-1.log`, `R3/board305.log`

---

## Claim 17: "Found by searching `test/` and the scripts it runs for every way they read a clock or compare file times, then reading each hit." (the list is complete)

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:57`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a 2 s step back; does not cover the 4.4 s forward step that follows it here, which shortens rather than lengthens the "upper limit" loops (tightest: `deadline = time.time() + 5` at `test/test_cc_sni_proxy.py:166`), a case the section does not claim to treat.

An independent search of `test/`, `scripts/`, `hooks/` and `devcontainer-config/` for `date`, `SECONDS`, `EPOCH*`, Python and JS clock calls, `-newer`, `ls -t`, `%Y`, `--since`, `%ct`, git expiry and commit-order readers found no further test that breaks on a 2 s step back (paraphrased — no quote available because the claim covers absence of matches). Remaining hits use pinned dates (`BOARD_TODAY=`, `DEV_CYCLE_TODAY=`), count-bounded polls, or `touch -d` with a fixed date.

**Evidence:** `test/scripts/board.bats:809-866`, `test/scripts/dev-cycle.bats:345-416`, `test/scripts/health-check-lock.bats:28-44`, `test/test_cc_sni_proxy.py:166-177`

---

## Claim 18: the "Looked at and safe on a 2 s step back" list

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:68-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each named test for a 2 s step back; T94's stated spacing is claim 15b, and a forward step is outside it.

- T94: `newest=$(ls -td "$CLAUDE_HOME_DIR"/.claude-workflows-backup/*/ | head -1)` (`test/install-host.bats:1695`); its two backups come from the first and third of three install runs, and no gap measured here was under 6 s.
- Upper limits: `[ $((SECONDS - t0)) -lt 20 ]` (`test/cc-isolated-functions.bats:2002`, `:2935`), `end=$((SECONDS + 30))` and `end=$((SECONDS + 20))` (`test/install-host.bats:546`, `:579`), and the proxy test's `time.time() + 5`.
- Lock tests: `[[ $(( $(date -u +%s) - l )) -gt "$STEAL_AGE" ]]` with `STEAL_AGE=7200` (`scripts/build-loop.sh:2233`).
- `run-tests.bats`: `mv "$f" "$LOG_DIR/2000-01-01 00:00:$(printf '%02d' "$AGED") UTC.log"` (`:126`), called between runs.
- `board.bats` retries by `|| continue` when a date moved (`:860`). `dev-cycle.bats` passes `--since="$(date +%F)"` read after its commits (`:137`, `:394`), or dates a record `yesterday` (`:120`), so an earlier date widens the window.
- `guides-paste-check.py` uses `time.monotonic()` (`:172`, `:174`). With `guides-paste-check.bats:89`'s wait at 2.4 s all 13 tests passed, exit 0.
- `live-verify-trailer-scan.bats:46` sorts both lists when `ANY_ORDER` is set, used at `:253`; the suite passed under the stepping clock at 0.7 s and 2.3 s, exit 0.

**Evidence:** `R3/paste.log`, `R3/trail-700.log`, `R3/trail-2300.log`, `test/scripts/run-tests.bats:118-128`, `test/scripts/live-verify-trailer-scan.bats:39-48`

---

## Claim 19: "All 2925 tests, new versions | every 1 s | all passed"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:82`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count and result in the kept log; the full run was not repeated, by the brief's rule.

The log has the plan `1..2925`, 2925 `ok` lines and no `not ok`. But 10 of those are `# skip` lines (for example `ok 2013 skip note: has a Reason field # skip report is a full critique, not a skip note`), and the runner printed `NOT RUN: 2 report-dependent suite(s)`. Precise version: 2925 tests, none failed, 10 skipped, 2 report-dependent suites not run. None of the 10 skipped tests reads a clock, so the conclusion is unaffected.

**Evidence:** `LOGS/shim-all.log`, `LOGS/shimrun.sh`

---

## Claim 20: the other cross-check rows (845 tests; one failure each at 0.7, 1.5 and 2.3 s) and "a 2 s wait sees no change at a 1 s rhythm ... It does not move file times, and a program started with a cleared environment escapes it."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:83-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers suite list, count and named failures from the kept logs; the runs were not repeated.

`variants.sh` lists 14 suites plus `old-dispatch.bats`, and `bats --count` over them gives 845 (run in `R3/clone`, 09:38 UTC, exit 0, printed `845`). Each log has 844 `ok` and one `not ok`: test 12 (`cc-first-open.bats`, line 218), 346 (T93) and 457 (the old `--ended` test, with `ENDTIME is in the future` present once). The library alternates by `(...)/ HALF & 1) ? -2 : 0`, a period of twice `HALF`, so readings 2 s apart at `HALF=1000` share a phase. `run-tests.bats` starts its runner by `run env -i ...` (`test/scripts/run-tests.bats:67`), which drops `LD_PRELOAD`.

**Evidence:** `LOGS/variants.sh`, `LOGS/var700.log`, `LOGS/var1500.log`, `LOGS/var2300.log`, `LOGS/pre/step.c`

---

## Claim 21: "T93 failed once at the 1.5 s rhythm, on its first check of the installer's output ... That output was not kept ... It then passed 24 of 24 alone ... It compares no times in its own text"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the failing line, the missing output and the test's text; the 24-of-24 count rests on indirect evidence, and the cause stays open, as the doc says.

`var1500.log` names `test/install-host.bats, line 1653`, the first `[[ "$output" == ...` after the first install, and prints no output. `reps.sh` runs 3 × 8 repeats and copies any failure to `t93-bad-$lib.log`; no such file exists, and the last `t93.log` is `ok 1 T93`. The T93 body holds no clock read or time comparison (paraphrased — no quote available because the claim is absence in a 27-line test).

**Evidence:** `test/install-host.bats:1648-1675`, `LOGS/var1500.log`, `LOGS/reps.sh`, `LOGS/t93.log`

---

## Claim 22: "What exists" and "Invariants": one file at a time, stderr dropped; "its first 11 tests of 40 read that output"; `--ended` usage errors; gate 6 keeps the real tool

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:91-101`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the listed behaviors; "every `.sh`, `.bash` and `.bats` file" holds outside the pruned `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/` directories, which the doc does not mention.

`for f in "${shell_files[@]}"; do` (`scripts/health-check.sh:523`) lints each with `2>/dev/null` (`:529`). `main` ends `exit "$FAIL"` (`:1122`). `bats --count` gives 40; the 11 tests at `test/scripts/health-check.bats:55-132` are the ones using `$HC_OUTPUT` or `_section`. Both `--ended` refusals are at `scripts/build-loop.sh:953-954`.

**Evidence:** `scripts/health-check.sh:501-536`, `scripts/health-check.sh:1095-1123`, `test/scripts/health-check.bats:42-132`, `scripts/build-loop.sh:948-958`

---

## Claim 23: "Prior art", "Plan" and "Gotchas": `_run_check_bats` stubs `nproc`; `board.bats` compares epoch file times because a step back changed how `ls` printed them; FP-155, FP-174, FP-175

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:103-121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the references, their stated content and the size estimates; not whether other failure patterns are relevant.

`path="$BATS_TEST_TMPDIR/nproc-bin:$PATH"` (`test/scripts/health-check.bats:298`). `ls -lR --time-style=+%s.%N` (`test/scripts/board.bats:452`, `:596`, `:621`); its commit d60148b13 says `The clock here steps back`. The doc's grep returns exactly three entries: FP-155 (`document-link-cycle-between-stub-and-spec`), FP-174 (`deletes-an-entry-mid-listing`) and FP-175 (`echo-pipe-grep-q-sigpipe-141-under-pipefail`).

**Evidence:** `test/scripts/health-check.bats:288-301`, `test/scripts/board.bats:452-454`, `docs/failure-patterns.md:297`, `docs/failure-patterns.md:316-317`

---

## Claim 24: "For the dev cycle" and the appendix: default of 60; `docs/failure-patterns.md` sends a self-merge branch to the owner; "about 6% of suite time, within its error"; the slow set now bounded by `install-host.bats`; the library's code

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:139-160`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the constants, the floor rule and the quoted prior figures; the slow-set bound is the earlier research's replay, not a measurement after this change, as the doc states.

`FO_TIMEOUT="${FO_TIMEOUT:-60}"` (`devcontainer-config/cc-first-open.sh:18`). `floor` returns a reason for any path `truthrule` accepts, and that matches `"$1" == docs/failure-patterns.md` (`scripts/lib/dev-cycle-read.sh:1017`). The earlier doc says `Only 6% of suite time, within error, because install-host.bats then bounds the slow set` (`docs/working/research-2026-12-22-health-run-cost.md:95`, inner backticks dropped). The appendix code equals `LOGS/pre/step.c` apart from that file's opening comment (diff run here).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1091-1110`, `docs/working/research-2026-12-22-health-run-cost.md:87-95`, `LOGS/pre/step.c`

---

## Claim 25: commit messages of d1e275ca, dee2225a and 26824820

**Location:** `git log main..HEAD`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what each says changed and the size line; the `146.4 s` in d1e275ca is claim 8, and the rubric's reasons were not judged.

"no test changed since d1e275ca": `git diff --stat d1e275ca HEAD -- test scripts` is empty. "Size: 31 code lines against main": 7 changed lines in one suite plus 24 in the other. dee2225a changes a count ("Five" to "Four ... two more") and a line number (`board.bats:303` to `:305`), as its subject says. "a self-merge branch cannot edit the override log": `floor` returns `review` for a `docs/reviews/*` path that is not the brief's own (`scripts/lib/dev-cycle-read.sh`, `FLOOR_WHY=review`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1091-1110`, `test/scripts/health-check.bats:155-199`, `test/scripts/build-loop-dispatch.bats:219-244`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 19** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:82`): "all passed" should read "none failed, 10 skipped; 2 report-dependent suites not run".

### Unverifiable
- **Claim 8** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-23`): the 146.4 s and 137.0 s totals and their loads were not logged; needs a quiet re-run of the old file.
- **Claim 15b** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63`, `:70`): the quiet-machine install spacings and "3 of 8 runs failed" were not logged; needs a quiet re-run of `reps.sh` and `t38.sh`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report saved to the path below, structured per the code-fact-check skill, with every checkable claim in the diff verdicted.
- Answered: yes, all 26 verdicted, two of them Unverifiable for want of a kept log
- Out of scope: re-timing the suite and full-suite runs (barred by the brief); the review records in `docs/reviews/`; tests the 4.4 s forward step could break
- Escalate: nothing
