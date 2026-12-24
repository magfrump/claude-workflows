Commit: 26824820

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-23-health-suite-cost-and-clock`, branch `fix/health-suite-cost-and-clock`)
**Commit:** 26824820
**Scope:** `git diff main...HEAD -- test docs/working` and `git log main..HEAD`; review records under `docs/reviews/` excluded
**Checked:** 2026-12-23
**Total claims checked:** 25
**Summary:** 20 verified, 2 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

Execution provenance, shared by every `executed` claim. Scripts and captured output are in
`/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock/review/r2/` (below: `R/`). "Author's logs" are in its grandparent directory (below: `S/`). Clones were made from the worktree at 26824820.

| Run | Command | Working directory | Started (UTC) | Exit | Output |
|---|---|---|---|---|---|
| P0 | `timeout 100 python3 R/clockprobe.py` | the worktree | 2026-12-23T09:38Z | ended with `end` | `R/clock.log` |
| P1 | `timeout 580 bash R/probe1.sh` | `R/clone` | 2026-12-23T09:38:55Z | 0; each case's own exit is in the log | `R/probe1.log` |
| P2 | `timeout 560 bash R/probe2.sh` | `R/clone2` | 2026-12-23T09:43:16Z | 0 | `R/probe2.log` |
| P3 | `timeout 400 bash R/probe3.sh` | `R/clone2` | 2026-12-23T09:46:03Z | reached `done` | `R/probe3.log` |
| P4 | `timeout 110 bash R/probe4.sh` | `R/clone2` | 2026-12-23T09:48:05Z | reached `done` | `R/probe4.log` |
| P5 | `git prune --expire=now` on an object dated 1 hour ahead | `R/g` | 2026-12-23T09:48Z | 0 | `R/prune.log` |

The hallucination pattern log was read; no claim here matches an entry.

---

## Claim 1: "Both tests now run the whole script through `_run_linted_by_stub` ... Their three checks each ... are unchanged. Every other test in the file keeps the real tool"; "The stub is strict. It exits 0 only for the exact options `check_shellcheck` passes and one file that exists."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:12-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both tests, the stub's accepted argv and that no other test uses the helper; does not establish that shellcheck itself passes the repo.

The stub's test is `[ $# -eq 8 ] && [ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ] && exit 0` (`test/scripts/health-check.bats:166`). The script's call is `shellcheck -x -e SC1091 -s bash -S warning "$f" 2>/dev/null` (`scripts/health-check.sh:529`): seven option words and one file, eight in all. Joining cannot hide a different split, since the wanted string has six spaces and the join adds six. Both tests passed intact (P1 `intact`).

**Evidence:** `test/scripts/health-check.bats:161-199`, `scripts/health-check.sh:474-536`, `R/probe1.log`

---

## Claim 2: "146.4 s | 1.2, 7.7, 12.4"; "A first run after the change took 137.0 s while other loops pushed the load from 1 to 27"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-23`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only the "before" total and load and the discarded 137.0 s run; does not cover the "after" row or the per-test times, which are Claim 3.

No kept log holds these three figures, and the doc says so: "only the 64.0 s one was kept in a log" (`:23`). The brief said not to repeat timings. The total is plausible: the 40 per-test times in `S/hc-before.log` sum to 98.8 s, and the file's `setup_file` accounts for about 51 s in the after run, which together give about 150 s (paraphrased — no quote available because the sums were computed from the logs).

To verify: the timer's printed line for those two runs.

**Evidence:** `S/hc-before.log`, `S/hc-after2.log`, `R/probe3.log`

---

## Claim 3: "After | 64.0 s | 2.8, 7.1, 11.0 | 2.2 s and 2.4 s", "45.6 s and 48.4 s", and "Most of what is left is `setup_file`, which runs the real lint once."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-23`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the author's logs; does not establish that a rerun at another load gives the same times.

`S/quiet.out` reads `exit 0: 64.0 s steady, 64.1 s wall; load before (2.805..., 7.134..., 11.005...)`, with the two tests at `2248ms` and `2417ms`. `S/hc-before.log` has `45594ms` and `48405ms`. The 40 tests after the change sum to 12.7 s, leaving about 51 of the 64 s outside them; `setup_file` is `_run_and_cache` (`test/scripts/health-check.bats:34-36`), which runs the script with the real tool.

**Evidence:** `S/quiet.out`, `S/hc-before.log`, `S/hc-after2.log`, `test/scripts/health-check.bats:27-36`

---

## Claim 4: "Each still fails when check 1 is broken ... With check 1 off the script ended 'All checks passed'"; "The stub refuses a changed call."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:25-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers removing the `main` call, `-S error`, and one extra argument; does not establish that subtler faults inside check 1 are caught.

P1 `check1-off`: both tests `not ok` at `[ "$status" -ne 0 ]`, both runs ending "All checks passed." P1 `S-error` and `extra-arg`: both tests `not ok` at `_run_linted_by_stub "$skills_dir"`, with `shellcheck stub: unexpected call: -x -e SC1091 -s bash -S error ...`. The author's `broken1.log` and `broken2.log` show the same.

**Evidence:** `R/probe1.log`, `S/broken1.log`, `S/broken2.log`, `scripts/health-check.sh:1096-1123`

---

## Claim 5: "refuses an ENDTIME later than its own now. An 80 s probe on this machine saw three steps, each 1.7 s back and then 4.4 s forward 0.1 to 0.2 s later, 33 s apart."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the refusal and the step pattern as of this check; does not establish that the pattern holds at other times, or that a step caused the original red run (the doc does not claim it was seen).

The refusal is `[[ "$ENDED_AT" -le "$(date -u +%s)" ]] || usage "--ended's ENDTIME is in the future"` (`scripts/build-loop.sh:953`). P0, an independent 80 s probe, saw -1.73, -1.69 and -1.74 s at 5.94, 38.68 and 71.42 s, each followed 0.14 to 0.16 s later by +4.40 or +4.41 s.

**Evidence:** `scripts/build-loop.sh:948-955`, `R/clock.log`

---

## Claim 6: "The three places that used now use 30 seconds ago. The order the test needs still holds ... the loop's commit is 3 minutes old and the later lock 1 minute old, both before ENDTIME. The future case still ... is still refused, and the LOCKTIME comparison is unchanged."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:42`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all three sites and every assertion in the test; does not establish behavior for steps back of 30 s or more.

- Site 1 (`test/scripts/build-loop-dispatch.bats:221`): `e="$(u '-30 seconds')"; f="$(u '+1 hour')"; o="$(u '-1 hour')"`. LOCKTIME `o` is an hour old.
- Site 2 (`:237-240`): lock `-5 minutes`, commit `-3 minutes`, ENDTIME `-30 seconds`.
- Site 3 (`:244`): `a="$(u '-2 minutes')"; b="$(u '-1 minute')"; e="$(u '-30 seconds')"`.

The branch changes four lines of this file: a new comment and these three assignments (P4). No assertion changed.

**Evidence:** `test/scripts/build-loop-dispatch.bats:216-266`, `R/probe4.log`

---

## Claim 7: "An ENDTIME of exactly now is no longer tried, so a script that wrongly refused one would pass. That fault can only refuse too much, and the old test caught it only when both readings fell in the same second."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a `-le` to `-lt` fault at the future check; does not cover faults that shift the script's now by up to 30 s, which the new test also no longer sees.

The comparison is in whole seconds, `-le "$(date -u +%s)"` (`scripts/build-loop.sh:953`). A strict version differs only when ENDTIME equals the script's now, and then refuses.

**Evidence:** `scripts/build-loop.sh:948-955`, `test/scripts/build-loop-dispatch.bats:221-247`

---

## Claim 8: The proof table (old test fails 2 s behind and passes on the real clock; new test passes both), and "In this test only the script reads now without `-d`"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:46-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all four cells with the author's `date` stub, whose text was read; does not cover clock readings made by programs other than `date`.

P1: `ended-new-real` exit 0, `ended-new-behind` exit 0, `ended-old-real` exit 0, `ended-old-behind` exit 1 with `--ended's ENDTIME is in the future`. The test reads times only through `u() { date -u -d "$1" ...; }` (`test/scripts/build-loop-dispatch.bats:218`).

**Evidence:** `R/probe1.log`, `test/scripts/build-loop-dispatch.bats:216-266`

---

## Claim 9: Section 3 rows 1 and 2: `cc-first-open.bats:211` and `:221` measure a 2 s sleep with bash's `SECONDS`, which follows the wall clock, against a 1 s limit

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:61-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mechanism, line numbers and failure under a hand-made step in the first check of each test; does not establish how often it fails here.

`fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || ...` (`devcontainer-config/cc-first-open.sh:215`) with `FO_END=$((SECONDS + FO_TIMEOUT))` (`:274`). Under the stepping library, `SECONDS` in bash 5.2 read `1 0 1 3 4` (P2). With `SECONDS` set 2 s back in the slow stubs, both tests failed (P2). `S/var700.log` shows `:211` failing at its line 218 under the stepping clock.

**Evidence:** `test/cc-first-open.bats:211-235`, `devcontainer-config/cc-first-open.sh:215`, `devcontainer-config/cc-first-open.sh:274`, `R/probe2.log`, `S/var700.log`

---

## Claim 10a: Section 3 row 3, mechanism: T38 compares "the epoch each install writes; the oldest is pruned", so a step back between installs can break it

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism; does not establish failure at exactly 2 s, which needs installs under 2 s apart.

The install writes `printf 'installed_epoch=%s\n' "$(date -u +%s)" > "$backup/.install-stamp"` (`devcontainer-config/install.sh:1234`), and the prune list is `sort ... -k1,1nr -k2,2r | tail -n +3` (`:1249`). With installs 2 to 4 reading 8 s behind, T38 failed at `[ -z "$(find ... -type l)" ]` (P4). At 2 s behind, 6 of 6 valid runs passed (P3): the machine was loaded (1-minute load 12) and the printed epochs were further apart. (Four earlier passes in P2 are void: my edit put the stub inside a comment.)

**Evidence:** `test/install-host.bats:779-792`, `devcontainer-config/install.sh:1222-1250`, `R/probe3.log`, `R/probe4.log`

---

## Claim 10b: "Installs are 1.5 to 2 s apart on a quiet machine"; "3 of 8 runs failed"; T94's two backups "are 2.8 to 3.1 s apart"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these measured figures (the T94 one is at `:70`); does not weaken the mechanism in Claim 10a.

The author's scripts for these (`S/t38.sh`, `S/reps.sh`) match what the doc describes, but no output was kept. My runs were on a loaded machine, so 0 of 6 failures neither confirms nor refutes 3 of 8. To verify: rerun `S/t38.sh` and the last part of `S/reps.sh` on a quiet machine.

**Evidence:** `R/probe3.log`, `S/t38.sh`, `S/reps.sh`

---

## Claim 11: Section 3 row 4: T8 needs everything in the test's home but the destination to be older than a stamp made just after it; "Fails with the stamp set 2 s back"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism and the forced failure; does not establish a natural rate.

`touch "$S/stamp"; sleep 1` follows the setup (`test/install-host.bats:287`), and the check is `[ -z "$(find "$HOME" -path "$CLAUDE_HOME_DIR" -prune -o -newer "$S/stamp" -print)" ]` (`:292`). With the stamp 2 s back it failed at line 292 (P2).

**Evidence:** `test/install-host.bats:285-294`, `R/probe2.log`

---

## Claim 12: Section 3 rows 5 and 6: `board.bats:305` and `health-check.bats:520` fail only in a step across local midnight (gate 12 "then reads -1 days"), and the ordinary passing of midnight breaks them too

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:65-66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both mechanisms, and the -1 reading by execution; the ordinary-midnight case and the board row were read, not run.

Board: the script writes `(owner, board $(date +%Y-%m-%d))` (`scripts/lib/board-answer.sh:186`), and the test reads `day="$(date +%Y-%m-%d)"` afterwards (`test/scripts/board.bats:309`) and compares them. Gate 12: the test writes `$(date +%F)` and wants `fresh (0 days since` (`test/scripts/health-check.bats:525-529`). With the script's date one day behind, it printed `fresh (-1 days since 2026-12-23)` (P2).

**Evidence:** `test/scripts/board.bats:305-315`, `scripts/lib/board-answer.sh:186`, `test/scripts/health-check.bats:520-531`, `scripts/health-check.sh:828-880`, `R/probe2.log`

---

## Claim 13: The "Looked at and safe on a 2 s step back" list

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:68-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each item's reasoning and line numbers; T94's safety rests on the unlogged 2.8 to 3.1 s spacing (Claim 10b), and nothing here covers forward steps.

- T94 picks `ls -td ... | head -1` (`test/install-host.bats:1695`), an order by directory time.
- Upper limits only: `[ $((SECONDS - t0)) -lt 20 ]` (`test/cc-isolated-functions.bats:2002`, `:2935`), `while time.time() < deadline` (`test/test_cc_sni_proxy.py:167`), `[ "$SECONDS" -lt "$end" ]` (`test/install-host.bats:547`, `:580`).
- The other `build-loop-dispatch.bats` lock tests: `STEAL_AGE=7200` (`scripts/build-loop.sh:2206`).
- `run-tests.bats`: `age_logs` renames each log to `2000-01-01 00:00:NN UTC.log` (`test/scripts/run-tests.bats:121-128`), and the tests that record more than one run call it between them.
- `board.bats`: `[ "$(date -u +%F)" = "$u" ] && [ "$(TZ=$z date +%F)" = "$l" ] || continue` (`:860`). `dev-cycle.bats` passes today's date as `--since` (`:137`, `:394`); an earlier date admits more commits.
- `guides-paste-check.py` uses `time.monotonic()` (`:172-174`); the suite's limit is `--timeout 3` (`test/guides-paste-check.bats:145`). With line 89's wait set to 2.4 s, all 13 tests passed, and zsh 5.9's `SECONDS` went backwards under the stepping library (P2).
- `live-verify-trailer-scan.bats` sorts both sides when `ANY_ORDER` is set (`:46`).

**Evidence:** the lines above, `R/probe2.log`

---

## Claim 14: Completeness: section 3 lists the tests under `test/` that a 2 s step back can break ("Found by searching `test/` and the scripts it runs for every way they read a clock or compare file times")

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:57`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers an independent pattern search of `test/`, `scripts/`, `hooks/` and `devcontainer-config/`; does not prove absence for clock use the patterns miss, or for indirect effects through git's commit order.

I searched for `SECONDS`, `EPOCH*`, `date` calls, Python and JavaScript clocks, file-time tests and listings, and git expiry and date options (`R/sweep.sh`, P4), and read each hit that compares two times. I found no unlisted test that breaks. Three hits not named in the doc are safe:

- `scripts/canon-instance.py:202-203` runs `reflog expire --expire=now` and `gc --prune=now`. An object dated 1 hour ahead was still pruned by `--expire=now` (P5), so a step back does not leave objects behind.
- `scripts/dev-cycle.sh:822` prints `took $((SECONDS - ges_t)) s`, which could be negative, but its test accepts any text there: `"Section 7c took "*" s."` (`test/scripts/git-exec-state.bats:66`).
- `devcontainer-config/install.sh:1161` handles a repeated second-named backup with `backup="$backup.$$"`.

**Evidence:** `R/sweep.sh`, `R/probe4.log`, `R/prune.log`, `scripts/canon-instance.py:202-203`, `scripts/dev-cycle.sh:820-822`, `devcontainer-config/install.sh:1155-1161`

---

## Claim 15: "All 2925 tests, new versions | every 1 s | all passed"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:82`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the counts in the kept log; does not establish that the run used exactly the committed test text.

`S/shim-all.log` has `1..2925`, 2925 `ok` lines and no `not ok`, but 10 of the `ok` lines are skips, for example `ok 1127 ... # skip settings file has no permissions.allow array`. Precise version: none failed; 2915 passed and 10 were skipped. None of the skipped tests is about a clock.

**Evidence:** `S/shim-all.log`, `R/probe4.log`

---

## Claim 16: The other three cross-check rows (845 tests, one failure each), and "a 2 s wait sees no change at a 1 s rhythm", "It does not move file times, and a program started with a cleared environment escapes it"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:78-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the logs and the appendix code; the runs were not repeated.

Each log has `1..845`, 844 `ok`, none skipped, and one `not ok`: `var700.log` test 12 (`cc-first-open.bats` line 218), `var1500.log` test 346 (T93), `var2300.log` test 457 in `old-dispatch.bats` with "ENDTIME is in the future". `S/variants.sh` names 14 suites and `old-dispatch.bats`. The library's offset is `(... / HALF & 1) ? -2 : 0` (appendix, `:148`), so at 1 s its period is 2 s and a 2 s wait lands on the same phase. It wraps only clock calls.

**Evidence:** `S/var700.log`, `S/var1500.log`, `S/var2300.log`, `S/variants.sh`, `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:142-153`

---

## Claim 17a: "T93 failed once at the 1.5 s rhythm, on its first check of the installer's output ... It compares no times in its own text"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers where it failed and the test's own text; does not explain the failure, so an unlisted clock dependence reached through `install.sh` is not excluded.

`S/var1500.log` gives `test/install-host.bats, line 1653`, the first `[[ "$output" == *'settings.json: the hooks/wiring.json merge ...` after the first install. The test (`:1648-1675`) holds no date, `SECONDS` or file-time comparison (paraphrased — no quote available because the claim is about absence).

**Evidence:** `S/var1500.log`, `test/install-host.bats:1648-1675`

---

## Claim 17b: "It then passed 24 of 24 alone (8 each at the true clock, 1.5 s and 0.7 s)", "at a load near 15"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:89`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the repeat count and the load figure only.

`S/reps.sh` runs T93 8 times for each of `none 1500 700` and copies a failing log to `t93-bad-$lib.log`. No such file exists and the last log is a pass, which fits 24 of 24, but the printed counts and the load were not kept. To verify: the output of `S/reps.sh`.

**Evidence:** `S/reps.sh`, `S/t93.log`

---

## Claim 18: "`check_shellcheck` in `scripts/health-check.sh` lints every `.sh`, `.bash` and `.bats` file one at a time and drops the tool's stderr."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the file selection, the loop and the stderr redirect; does not affect the branch's conclusions.

One at a time and stderr dropped are right (`scripts/health-check.sh:523-529`). "Every" misses a qualifier: both searches leave out `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/` at the repo root, e.g. `-not -path "$REPO_ROOT/external/*" -not -path "$REPO_ROOT/archive/*"` (`:506`, `:513`).

**Evidence:** `scripts/health-check.sh:501-535`

---

## Claim 19: The rest of "What exists", with "Invariants", "Prior art" and "Gotchas"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93-120`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each named function, count and reference; does not cover the first sentence of `:93` (Claim 18).

- `main` ends `exit "$FAIL"` (`scripts/health-check.sh:1122`) and `fail()` sets `FAIL=1` (`:86`).
- The file has 40 tests; the first 11 (`test/scripts/health-check.bats:55-132`) read the cached output (paraphrased — no quote available because this is a count).
- The gate 6 test reads `_section "shellcheck"` of the `setup_file` run (`:111-116`).
- `git diff --stat main...HEAD -- scripts` is empty.
- `_run_check_bats` puts a stub `nproc` first on `PATH` for one run (`:295-300`).
- `test/scripts/board.bats:447-452` gives the clock stepping back as its reason for epoch listings.
- The quoted grep of `docs/failure-patterns.md` returns exactly FP-155, FP-174 and FP-175 (`:297`, `:316`, `:317`), and their text matches what the doc says of them.

**Evidence:** the lines above

---

## Claim 20: "For the dev cycle" items 1 to 4

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:157-160`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stated causes, the default of 60 and the cited research; the proposed remedies were reasoned through, not run.

A 4 s sleep less a 2 s step leaves 2 s, still over the 1 s limit. The default is `FO_TIMEOUT="${FO_TIMEOUT:-60}"` (`devcontainer-config/cc-first-open.sh:18`). The dispatch prompt test pins "(docs/failure-patterns.md is on the floor)" (`test/scripts/build-loop-dispatch.bats:36`). The 2026-12-22 research says of this change: "Only 6% of suite time, within error, because `install-host.bats` then bounds the slow set" (`docs/working/research-2026-12-22-health-run-cost.md`, option E).

**Evidence:** `devcontainer-config/cc-first-open.sh:18`, `devcontainer-config/cc-first-open.sh:215`, `test/scripts/build-loop-dispatch.bats:36`, `docs/working/research-2026-12-22-health-run-cost.md`

---

## Claim 21: "ENDTIME is 30 seconds ago, never now: the wall clock can step back 2 s before the script reads it."

**Location:** `test/scripts/build-loop-dispatch.bats:219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three `e=` assignments and the observed step size; the usage-error cases deliberately pass other ENDTIMEs (`$f` an hour ahead, `$o` an hour ago).

All three read `e="$(u '-30 seconds')"` (`:221`, `:240`, `:244`). The steps seen were 1.69 to 1.74 s (P0), and the test passes with the script 2 s behind (P1).

**Evidence:** `test/scripts/build-loop-dispatch.bats:219-244`, `R/clock.log`, `R/probe1.log`

---

## Claim 22: The comment above `_run_linted_by_stub`: the real tool lints every shell file each time (about 45 s a test), the gate 6 tests cover it, anything else "exits 2 and says so on stdout (the script drops stderr), which _run_linted_by_stub refuses: a failed lint would otherwise satisfy the tests' non-zero exit"

**Location:** `test/scripts/health-check.bats:155-160`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stub, the stderr claim, the refusal and gate 6's use of the real tool; "every shell file" carries the exclusions in Claim 18, and three of the four gate 6 tests skip when shellcheck is not installed.

The script drops stderr with `2>/dev/null` (`scripts/health-check.sh:529`), and its failure branch calls `fail`, which sets `FAIL=1` (`:86`, `:532`). The helper refuses with `[[ "$output" != *"shellcheck stub: unexpected call"* ]] || { echo "$output"; return 1; }` (`test/scripts/health-check.bats:172`). In P1 `S-error` the script ended "Some checks failed", so the exit check alone would have been satisfied, and the helper is what failed both tests. Gate 6 is covered with the real tool at `:111-116`, `:447-457`, `:459-469` and `:471-477`. The times were 45.6 and 48.4 s.

**Evidence:** `test/scripts/health-check.bats:155-173`, `test/scripts/health-check.bats:447-477`, `scripts/health-check.sh:522-535`, `R/probe1.log`, `S/hc-before.log`

---

## Claim 23: The branch's commit messages

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the messages say of the diff; the review labels (A1-A3, C1-C4) and the C2 reason were not checked, because this pass may not read the earlier review records, and "146.4 s" shares Claim 2's limit.

- d1e275ca: the stub, the 30 s ENDTIME, the proofs and the list are in the diff; 64.0 s matches `S/quiet.out`.
- dee2225a: its diff changes the count of listed tests and `board.bats:303` to `:305`, as the subject says.
- 26824820: `git diff d1e275ca HEAD -- test` is empty ("no test changed"). The added files are four review records. "31 code lines" is 4+3 and 22+2 from `--numstat`.

**Evidence:** `git log main..HEAD`, `R/probe3.log`

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- none

### Mostly Accurate
- **Claim 15** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:82`): "all passed" should say none failed; 10 of the 2925 were skipped.
- **Claim 18** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93`): "every" file leaves out `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/`.

### Unverifiable
- **Claim 2** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-23`): the 146.4 s total, its load and the 137.0 s run have no kept log; the doc says so.
- **Claim 10b** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63`, `:70`): "3 of 8", "1.5 to 2 s apart" and "2.8 to 3.1 s apart" need a rerun on a quiet machine.
- **Claim 17b** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:89`): "24 of 24" and "a load near 15" need the output of `S/reps.sh`, which was not kept.

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report saved to the path below, structured per the code-fact-check skill, with every checkable claim in the diff verdicted.
- Answered: yes, with closely related claims grouped where they share a verdict
- Out of scope: the review records in `docs/reviews/` and the review labels the last commit message cites; the timings and full-suite runs were not repeated
- Escalate: nothing
