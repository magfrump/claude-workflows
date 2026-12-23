# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-23-health-suite-cost-and-clock`)
**Scope:** `git diff main...HEAD` on `fix/health-suite-cost-and-clock`: `test/scripts/health-check.bats`, `test/scripts/build-loop-dispatch.bats`, `docs/working/research-2026-12-23-health-suite-cost-and-clock.md`, and both commit messages
**Checked:** 2026-12-23
**Total claims checked:** 36
**Summary:** 31 verified, 2 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable
**Commit:** dee2225a
**Replication:** k=1 (loop pass, decision 031)

Short names used below. DOC is `docs/working/research-2026-12-23-health-suite-cost-and-clock.md`. FC is this check's scratch directory, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-23-health-suite-cost-and-clock/review/fc`; its captured outputs are in `FC/logs/`. AUTHOR is the parent of `review/`, holding the author's logs. Executed claims ran in `FC/clone`, a `git clone --no-hardlinks` of the worktree at dee2225a. Scratch files are not committed, so those logs last only as long as the scratchpad.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "No script changed. Four other tests can fail on such a step, and two more only at midnight; section 3 lists them, unchanged."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts against section 3's table and the diff's file list; does not establish that the list is complete (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

The table has six rows: four marked "**Yes, rarely**" and two marked "**Only in a step across local midnight**" (DOC `:57-64`). `git diff --stat main...HEAD` names three files, none under `scripts/` (paraphrased — no quote available because the claim covers absence of a change).

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:57-64`

---

## Claim 2: "Their three checks each (run, non-zero exit, the message naming the fixture) are unchanged. Every other test in the file keeps the real tool, the gate 6 ones included."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two tests' bodies and all callers of `_run_linted_by_stub`; does not establish what gate 6 finds in the repo.
**Legibility-target:** for-orchestrator-synthesis

Both tests still end with `[ "$status" -ne 0 ]` and a grep for their fixture's message, for example `echo "$output" | grep -q "_test_no_frontmatter: no YAML frontmatter found"` (`test/scripts/health-check.bats:183-185`). The helper has two callers, `:181` and `:194`. The stub's `PATH` is a prefix on one command, `PATH="$bin:$PATH" HEALTH_CHECK_SKILLS_DIR="$1" run bash "$SCRIPT"` (`:171`), so it does not reach another test.

**Evidence:** `test/scripts/health-check.bats:161-199`, `test/scripts/health-check.bats:447-477`

---

## Claim 3: "It exits 0 only for the exact options `check_shellcheck` passes and one file that exists. For anything else it exits 2 and prints a line. A failed lint makes the script exit non-zero ... so the helper fails the test when that line shows."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's accepted argv and the refusal path; does not establish that the stub reports real lint findings (it never does).
**Legibility-target:** for-orchestrator-synthesis

The script calls `shellcheck -x -e SC1091 -s bash -S warning "$f" 2>/dev/null` (`scripts/health-check.sh:529`): seven option words and one file, so `$# -eq 8` is right. The stub tests `[ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ]` (`test/scripts/health-check.bats:166`). Joining is unambiguous here: seven arguments give six separators and the target holds exactly six spaces, so no argument can itself hold a space. The failure path is `fail "$relpath"` (`scripts/health-check.sh:532`), then `exit "$FAIL"` (`:1122`). With `-S error` in the script, both tests failed at `_run_linted_by_stub "$skills_dir"`.

Command: `bats -f 'detects skill file' test/scripts/health-check.bats` after changing `-S warning` to `-S error`; cwd `FC/clone`; exit 1; 2026-12-23T09:20:19Z.

**Evidence:** `scripts/health-check.sh:474-536`, `scripts/health-check.sh:1096-1123`, `test/scripts/health-check.bats:161-173`, `FC/logs/gate1-severr.log`

---

## Claim 4a: "After | 64.0 s | 2.8, 7.1, 11.0 | 2.2 s and 2.4 s" and the Before row's "45.6 s and 48.4 s"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-21`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the author's retained logs; does not establish that a rerun gives the same times.
**Legibility-target:** for-orchestrator-synthesis

`AUTHOR/quiet.out` reads "exit 0: 64.0 s steady, 64.1 s wall; load before (2.80517578125, 7.134765625, 11.005859375)" and gives 2248 ms and 2417 ms. `AUTHOR/hc-before.log` gives 45594 ms and 48405 ms. The timer reads `time.CLOCK_MONOTONIC_RAW` (`AUTHOR/steady.py`).

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:16-21`, `AUTHOR/quiet.out`, `AUTHOR/hc-before.log`, `AUTHOR/steady.py`

---

## Claim 4b: "Before | 146.4 s | 1.2, 7.7, 12.4" and "A first run after the change took 137.0 s while other loops pushed the load from 1 to 27"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-23`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only whether the retained logs hold these figures; does not suggest they are wrong, and repeating the timing was out of scope.
**Legibility-target:** for-orchestrator-synthesis

The timer prints totals and loads to its standard output, and only the final run's was kept (`quiet.out`). `hc-before.log` and `hc-after.log` hold per-test times alone. They are consistent: 98.8 s of tests before leaves about 48 s for `setup_file`, close to one 45 s lint; 35.6 s of tests in the first after-run fits a heavily loaded machine. Needed: the printed line of those two runs, or a rerun.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-23`, `AUTHOR/hc-before.log`, `AUTHOR/hc-after.log`

---

## Claim 5: "Most of what is left is `setup_file`, which runs the real lint once."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:23`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the split of the 64.0 s run; does not establish how `setup_file`'s time divides between the lint and other checks.
**Legibility-target:** for-orchestrator-synthesis

The 40 tests in `AUTHOR/hc-after2.log` sum to 12.7 s of 64.0 s. `setup_file` calls `_run_and_cache`, which does `run bash "$SCRIPT"` with no stub (`test/scripts/health-check.bats:27-36`).

**Evidence:** `test/scripts/health-check.bats:27-36`, `AUTHOR/hc-after2.log`

---

## Claim 6: "In a scratch clone the call `check_skill_frontmatter` in `main` was replaced with `:`" ... both fail at `[ "$status" -ne 0 ]`; "With check 1 off the script ended "All checks passed" ... With the clone intact both passed."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:25-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removal of the whole check; does not establish that each test catches a narrower break inside check 1.
**Legibility-target:** for-orchestrator-synthesis

Reproduced: with the call replaced, both tests failed at `[ "$status" -ne 0 ]` and each printed "All checks passed."; with the clone intact both passed.

Command: `bats -f 'detects skill file' test/scripts/health-check.bats`; cwd `FC/clone`; intact exit 0 at 2026-12-23T09:18:13Z, broken exit 1 at 09:19:23Z.

**Evidence:** `scripts/health-check.sh:1101`, `FC/logs/gate1-intact.log`, `FC/logs/gate1-broken.log`, `AUTHOR/broken1.log`

---

## Claim 7: "With `-S warning` changed to `-S error` in the clone's script, both tests failed with `shellcheck stub: unexpected call: -x -e SC1091 -s bash -S error ...`."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one changed option; does not establish behaviour for a call with a different argument count, which was read and not run.
**Legibility-target:** for-orchestrator-synthesis

Reproduced with the quoted text; command, cwd, exit code and time as in Claim 3.

**Evidence:** `FC/logs/gate1-severr.log`, `AUTHOR/broken2.log`

---

## Claim 8: "The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now. An 80 s probe on this machine saw three steps, each 1.7 s back and then 4.4 s forward 0.1 to 0.2 s later, 33 s apart."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal and the step's size, length and spacing; the count of three belongs to the author's own probe, which was not kept.
**Legibility-target:** for-orchestrator-synthesis

The refusal is `[[ "$ENDED_AT" -le "$(date -u +%s)" ]] || usage "--ended's ENDTIME is in the future"` (`scripts/build-loop.sh:953`). A fresh 75 s probe comparing the wall clock with `CLOCK_MONOTONIC_RAW` printed four changes: `17.13 -1.68`, `17.28 4.41`, `49.87 -1.68`, `50.0 4.41`. That is 0.13 to 0.15 s long and 32.7 s apart.

Command: an inline `timeout 80 python3 -c` loop; cwd the worktree; exit 0; 2026-12-23T09:10:20Z. Its whole output is the four lines quoted here; it was not written to a file.

**Evidence:** `scripts/build-loop.sh:948-955`

---

## Claim 9: "The three places that used now use 30 seconds ago. The order the test needs still holds with room to spare: the loop's commit is 3 minutes old and the later lock 1 minute old, both before ENDTIME. The future case still passes a time an hour ahead and is still refused, and the LOCKTIME comparison is unchanged."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:42`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three sites and every later use of `e` in the test; does not establish behaviour when the clock steps by 30 s or more.
**Legibility-target:** for-orchestrator-synthesis

- Site 1 (`test/scripts/build-loop-dispatch.bats:221`): `e` is 30 s ago against LOCKTIME `o="$(u '-1 hour')"`. The future case uses `f="$(u '+1 hour')"`, and the before-LOCKTIME case passes `$e $o`.
- Site 2 (`:240`): the lock is 5 minutes old (`:237`) and the tip 3 minutes old (`:238`). The script takes the lock only if the tip is before ENDTIME; the refusing branch is `elif [[ "$t" -ge "$ENDED_AT" ]]` (`scripts/build-loop.sh:2224`).
- Site 3 (`:244`): LOCKTIMEs are 2 minutes and 1 minute old. The late commits at `:257` are dated from `e` itself (`"$e"` and one second later), so they stay at or after ENDTIME.

The diff changes only the three `u` arguments and adds a comment; no assertion line differs (paraphrased — no quote available because the claim covers absence of a change).

Command: `bats -f 'steal --ended' test/scripts/build-loop-dispatch.bats`; cwd `FC/clone`; exit 0; 2026-12-23T09:11:57Z (start of the four-run batch).

**Evidence:** `test/scripts/build-loop-dispatch.bats:216-266`, `scripts/build-loop.sh:948-958`, `scripts/build-loop.sh:2224`, `FC/logs/ended.log`

---

## Claim 10: "In this test only the script reads now without `-d`, so every reading the script takes is 2 s behind the test's" and the table (old test fails stepped and passes real; new test passes both)

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:44-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a constant 2 s offset between test and script; does not establish behaviour when the step lands between two of the script's own readings.
**Legibility-target:** for-orchestrator-synthesis

All four cells reproduced with an independently written stub `date`: old stepped exit 1 with "--ended's ENDTIME is in the future"; old real exit 0; new stepped exit 0; new real exit 0. The test reads time only through `u() { date -u -d "$1" +%Y-%m-%dT%H:%M:%SZ; }` (`test/scripts/build-loop-dispatch.bats:218`), and its fixture library runs no `date`.

Command: `PATH="FC/shim:$PATH" bats -f 'steal --ended' test/scripts/{old-dispatch,build-loop-dispatch}.bats`, and the same without the stub, where `old-dispatch.bats` is main's copy; cwd `FC/clone`; exit codes above; batch started 2026-12-23T09:11:57Z.

**Evidence:** `test/scripts/build-loop-dispatch.bats:218`, `FC/logs/ended.log`

---

## Claim 11: `cc-first-open.bats:211` and `:221` compare "bash's `SECONDS`, which follows the wall clock, across a 2 s sleep, against a 1 s limit"; "Seen failing under a stepping clock"; "Fails when the step is put in by hand"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:59-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU bash 5.2.15 as installed here and both tests; does not establish how often the real step hits them.
**Legibility-target:** for-orchestrator-synthesis

The limit is `[ "$SECONDS" -le "${FO_END:-$SECONDS}" ]` (`devcontainer-config/cc-first-open.sh:215`) with `FO_END=$((SECONDS + FO_TIMEOUT))` (`:274`); the tests set `FO_TIMEOUT=1` and sleep 2. With the author's stepping library preloaded, `SECONDS` read every half second printed `2 3 1 4 4 3 3 6 ...`, so it does follow the wall clock. Both tests failed when 2 was subtracted from `SECONDS` after each sleep. `AUTHOR/var700.log` shows `:211` failing at line 218.

Command: `bats -f 'FO_TIMEOUT keeps|the deadline holds' test/fo-step.bats` (a copy with that one edit); cwd `FC/clone`; exit 1; log written 2026-12-23T09:14:35Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:215`, `devcontainer-config/cc-first-open.sh:274`, `test/cc-first-open.bats:211-235`, `FC/logs/fo.log`, `FC/logs/seconds.log`, `AUTHOR/var700.log`

---

## Claim 12: T38 (`install-host.bats:779`) "the epoch each install writes; the oldest is pruned. Installs are 1.5 to 2 s apart on a quiet machine ... 3 of 8 runs failed with installs 2 to 4 reading 2 s behind the first"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism, the spacing and that the failure happens at a similar rate; the author's exact 3 of 8 was not kept.
**Legibility-target:** for-orchestrator-synthesis

The installer writes `printf 'installed_epoch=%s\n' "$(date -u +%s)"` and sorts earlier backups with `sort ... -k1,1nr -k2,2r | tail -n +3` (`devcontainer-config/install.sh:1234-1251`; excerpt inside the install function, which continues past it — read). Under the same offset the test failed 0 of 8 and then 5 of 16, each at the "oldest is the one pruned" assertion. Consecutive installs were about 1.6 to 1.9 s apart.

Command: `bats -f '^T38 ' test/ih-t38.bats` (a copy that puts the stub `date` on `PATH` after install 1), 24 times; cwd `FC/clone`; exit 1 in 5 runs; logs ended 2026-12-23T09:14:08Z and 09:24:11Z.

**Evidence:** `devcontainer-config/install.sh:1234-1251`, `test/install-host.bats:779-792`, `FC/logs/t38.log`, `FC/logs/t38b.log`

---

## Claim 13: T8 (`install-host.bats:285`) "everything in the test's home but the destination must be older than a stamp made just after it ... Fails with the stamp set 2 s back"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a stamp 2 s behind the home directory; does not establish the chance of the step falling between the two.
**Legibility-target:** for-orchestrator-synthesis

The assertion is `[ -z "$(find "$HOME" -path "$CLAUDE_HOME_DIR" -prune -o -newer "$S/stamp" -print)" ]` (`test/install-host.bats:292`). It failed there with `touch -d "-2 seconds"` and passed unmodified.

Command: `bats -f '^T8 ' test/ih-t8.bats`, then the same on the real file; cwd `FC/clone`; exit 1 and 0; log written 2026-12-23T09:14:13Z.

**Evidence:** `test/install-host.bats:285-294`, `FC/logs/t8.log`

---

## Claim 14a: `board.bats:305` compares "the date the board wrote against the date read after it ... Only in a step across local midnight (inferred). The ordinary passing of midnight breaks it too"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a test-side date one day behind the board's; the ordinary-midnight direction was read, not run.
**Legibility-target:** for-orchestrator-synthesis

The board writes `(owner, board $(date +%Y-%m-%d))` (`scripts/lib/board-answer.sh:186`); the test then reads `day="$(date +%Y-%m-%d)"` (`test/scripts/board.bats:309`) and compares for equality, so a difference in either direction fails. The test failed with its own reading set a day behind.

Command: `PATH="FC/mid2:$PATH" bats -f 'answer writes one' test/scripts/board.bats`; cwd `FC/clone`; exit 1; log written 2026-12-23T09:16:41Z.

**Evidence:** `scripts/lib/board-answer.sh:186`, `test/scripts/board.bats:305-315`, `FC/logs/midnight.log`

---

## Claim 14b: `health-check.bats` gate 12 can fail "Only in a step across local midnight (inferred): it would read -1 days"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:64`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both directions of a date change between the test's reading and the script's; does not establish how likely either is.
**Legibility-target:** for-author

The "-1 days" result is right: the run printed `✓ new-persona: fresh (-1 days since 2026-12-23)`. The missing qualifier is that the ordinary passing of midnight breaks this test too, which the row above says of `board.bats` and this row does not. With the script's date a day ahead of the test's, it printed `fresh (1 days since 2026-12-22)` and failed the assertion for "fresh (0 days since" (`test/scripts/health-check.bats:529`). The row also gives no line number, unlike the others; the test starts at `:520`.

Command: `PATH="FC/mid1:$PATH" bats -f 'long ago' test/scripts/health-check.bats` (step back; exit 1; 2026-12-23T09:21:17Z) and the same with `FC/mid2` (midnight passing; exit 1; log written 09:16:41Z); cwd `FC/clone`. An earlier step-back run hit this check's own 60 s limit (exit 124, in `midnight.log`) and was repeated with a longer one.

**Evidence:** `test/scripts/health-check.bats:520-532`, `scripts/health-check.sh:839`, `FC/logs/gate12-back.log`, `FC/logs/midnight.log`

---

## Claim 15: "`test/install-host.bats:1677` T94 picks the newest backup by file time. The two are 2.8 to 3.1 s apart, so 2 s does not reorder them, but 3 s would."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the spacing on this machine at a moderate load; does not establish it on a faster one.
**Legibility-target:** for-orchestrator-synthesis

The test uses `newest=$(ls -td "$CLAUDE_HOME_DIR"/.claude-workflows-backup/*/ | head -1)` (`test/install-host.bats:1695`). Two instrumented runs gave 3.04 s and 2.91 s between the two directories.

Command: `bats -f '^T94 ' test/ih-t94.bats` (a copy printing both times), twice; cwd `FC/clone`; exit 0; log written 2026-12-23T09:14:23Z.

**Evidence:** `test/install-host.bats:1677-1697`, `FC/logs/t94.log`

---

## Claim 16: "`test/cc-isolated-functions.bats` (two size-cap tests), `test/test_cc_sni_proxy.py` and the `SECONDS` loops in `test/install-host.bats` only set upper limits, which a step back lengthens."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a step back; does not cover the 4.4 s forward step, which shortens the same limits.
**Legibility-target:** for-orchestrator-synthesis

The uses are `[ $((SECONDS - t0)) -lt 20 ]` (`test/cc-isolated-functions.bats:2002` and `:2935`), `while time.time() < deadline:` with `deadline = time.time() + 5` (`test/test_cc_sni_proxy.py:166-167`), and `end=$((SECONDS + 30))` and `end=$((SECONDS + 20))` with `[ "$SECONDS" -lt "$end" ]` (`test/install-host.bats:546-547` and `:579-580`).

**Evidence:** `test/cc-isolated-functions.bats:1993-2006`, `test/cc-isolated-functions.bats:2928-2939`, `test/test_cc_sni_proxy.py:166-167`, `test/install-host.bats:546-580`

---

## Claim 17: "`test/scripts/build-loop-dispatch.bats`'s other lock tests compare against a 2-hour limit."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers locks dated now (`:184`), an hour ago (`:188`) and 2020 (`:208`); does not cover locks near the 2-hour edge, since no test has one.
**Legibility-target:** for-orchestrator-synthesis

The comparison is `[[ $(( $(date -u +%s) - l )) -gt "$STEAL_AGE" ]]` (`scripts/build-loop.sh:2233`), whose refusal says "under $(( STEAL_AGE / 3600 )) hours old"; the tests expect "under 2 hours old".

**Evidence:** `scripts/build-loop.sh:2233`, `test/scripts/build-loop-dispatch.bats:184-208`

---

## Claim 18: "`test/scripts/run-tests.bats` reads logs named by the second, but renames each one to a fixed old time between runs."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers tests where a later run must be told apart from an earlier recorded one; tests whose second call is a refusal record no second log and so do not rename.
**Legibility-target:** for-orchestrator-synthesis

`age_logs` does `mv "$f" "$LOG_DIR/2000-01-01 00:00:$(printf '%02d' "$AGED") UTC.log"` (`test/scripts/run-tests.bats:126`). The runner picks the newest log by name, `sort -r | sed -n 1p` in `run_log_newest`, so a real-time name always sorts after an aged one.

**Evidence:** `test/scripts/run-tests.bats:117-128`, `scripts/run-tests.sh:266-267`, `scripts/lib/run-log.sh`

---

## Claim 19: "`test/scripts/board.bats`'s "today is the local date" test retries when the date moves. `test/scripts/dev-cycle.bats`'s uses of today's date only ever widen the window when the clock goes back." and "`test/guides-paste-check.py` uses the monotonic clock."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:72-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named tests and the Python helper; does not cover the zsh `SECONDS` loop in `test/guides-paste-check.bats` (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

- `board.bats` repeats up to three times: `[ "$(date -u +%F)" = "$u" ] && [ "$(TZ=$z date +%F)" = "$l" ] || continue` (`:860`).
- `dev-cycle.bats:137` and `:394` pass `--since="$(date +%F)"` after making their commits. The script keeps dates with `$1 >= s` (`scripts/dev-cycle.sh:307-310`), so an earlier date can only add commits. The "yesterday" record at `:120` feeds only assertions about triggers, which are printed in full whatever the window.
- The helper's limit is `time.monotonic() + timeout` (`test/guides-paste-check.py:172`).

**Evidence:** `test/scripts/board.bats:845-870`, `test/scripts/dev-cycle.bats:113-142`, `test/scripts/dev-cycle.bats:390-396`, `scripts/dev-cycle.sh:304-310`, `test/guides-paste-check.py:172-174`

---

## Claim 20: "Found by searching `test/` and the scripts it runs for every way they read a clock or compare file times, then reading each hit."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:55`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers an independent search of `test/`, `scripts/`, `hooks/` and `devcontainer-config/`; does not prove by execution that no other test fails under a step, since a full stepped run was out of scope.
**Legibility-target:** for-author

The table of tests that can fail is complete as far as this search can tell: no further test was found that a 2 s step back breaks. The list of hits looked at and found safe is not complete. Two hits it does not mention:

- `test/guides-paste-check.bats:89`: `( typeset -F SECONDS; while (( SECONDS < 0.4 )); do :; done; phi late ) &`, run under `--timeout 3` (`:145`) and expected to pass (`:253`). zsh 5.9's `SECONDS` also follows the wall clock: under the stepping library it ran backwards. A lasting 2 s step back makes the loop take 2.4 s of the 3 s allowed. It is safe, by about 0.6 s less startup: the suite passed 13 of 13 with the loop set to 2.4 s. The step seen here lasts 0.2 s, so in practice it costs far less.
- Git's commit order across branches depends on commit times. `test/scripts/live-verify-trailer-scan.bats:41-46` already handles this with `ANY_ORDER`, so it is safe.

Command: `bats test/gpc-step.bats` (a copy with `0.4` changed to `2.4`); cwd `FC/clone`; exit 0; log written 2026-12-23T09:18:43Z.

**Evidence:** `test/guides-paste-check.bats:89`, `test/guides-paste-check.bats:145`, `test/guides-paste-check.bats:253`, `test/scripts/live-verify-trailer-scan.bats:41-46`, `FC/logs/gpc.log`

---

## Claim 21: The cross-check table: 2925 tests all passed every 1 s; "14 clock-related suites and the old `--ended` file, 845 tests" with one failure each at 0.7 s, 1.5 s and 2.3 s

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:75-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the author's logs; the runs were not repeated.
**Legibility-target:** for-orchestrator-synthesis

`shim-all.log` has `1..2925`, 2925 `ok` and no `not ok`, and `shim.done` reads "exit 0". Each variant log has `1..845`, 844 `ok` and one `not ok`: `cc-first-open.bats` line 218 at 700 ms, T93 at 1500 ms, and `old-dispatch.bats` with "ENDTIME is in the future" at 2300 ms. `variants.sh` names 15 files, one of them `old-dispatch.bats`.

**Evidence:** `AUTHOR/shim-all.log`, `AUTHOR/var700.log`, `AUTHOR/var1500.log`, `AUTHOR/var2300.log`, `AUTHOR/variants.sh`

---

## Claim 22: "a 2 s wait sees no change at a 1 s rhythm ... It does not move file times, and a program started with a cleared environment escapes it."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the library's own logic; does not list which suites clear the environment (`test/scripts/run-tests.bats` is one, through `env -i`).
**Legibility-target:** for-orchestrator-synthesis

The offset is `((m.tv_sec*1000L + m.tv_nsec/1000000L) / HALF & 1) ? -2 : 0` (DOC `:145`), whose full period is twice `HALF`, so readings 2 s apart at `HALF=1000` get the same offset. File times are set by the kernel, which a preloaded library does not touch, and `LD_PRELOAD` is an environment variable.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:135-150`, `test/scripts/run-tests.bats:58-72`

---

## Claim 23: "`test/install-host.bats` T93 failed once at the 1.5 s rhythm because the installer's "Aborted" text was missing from the terminal output, at a load near 15. It then passed 24 of 24 alone"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:86`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the retained log can show; the failure itself, at the 1.5 s rhythm, is confirmed, and so is that T93's own text compares no times.
**Legibility-target:** for-orchestrator-synthesis

The log cannot say which text was missing. The failed line is one pattern holding two texts in order: `*'settings.json: the hooks/wiring.json merge this install applies'*'Aborted. Nothing was changed. (host ~/.claude)'*` (`test/install-host.bats:1653`). It comes before the test's first `echo "$output"`, so `var1500.log` holds the failed assertion and none of the installer's output. Either text could have been absent. The load figure and the 24 passes are not in a kept log either; `reps.sh` saves a `t93-bad-*.log` for each failure and none exists, which fits 24 of 24. Needed: the installer's output from the failing run. The precise supported version is "failed its first check of the installer's output; which text was missing was not recorded".

**Evidence:** `test/install-host.bats:1648-1656`, `AUTHOR/var1500.log:347-349`, `AUTHOR/reps.sh`

---

## Claim 24a: "`check_shellcheck` ... lints every `.sh`, `.bash` and `.bats` file one at a time and drops the tool's stderr. `check_skill_frontmatter` is check 1. `main` runs all checks and exits non-zero if any failed." and "ENDTIME later than now, or before LOCKTIME, is a usage error."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:90-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the loop, the stderr redirect, the exit and the two refusals; "every" means outside `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/`, which `find` leaves out.
**Legibility-target:** for-orchestrator-synthesis

The loop is `for f in "${shell_files[@]}"` around the call with `2>/dev/null` (`scripts/health-check.sh:523-535`); `main` ends with `exit "$FAIL"` (`:1122`). The refusals are at `scripts/build-loop.sh:953-954`.

**Evidence:** `scripts/health-check.sh:474-536`, `scripts/health-check.sh:1096-1123`, `scripts/build-loop.sh:948-958`

---

## Claim 24b: "`test/scripts/health-check.bats` runs the script once in `setup_file` and reads that output in most tests."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:91`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers how many tests assert on the cached output; does not affect the change, its proofs or its timings.
**Legibility-target:** for-author

11 of the file's 40 tests assert on it: those from `:55` to `:132`, through `$HC_OUTPUT`, `$HC_STATUS` or `_section`. The other 29 run the whole script again (the two check-1 tests) or one check against a fixture, as in `_run_gate "$root" check_shellcheck` (`:453`). `setup()` does load the cached text into variables before every test (`:42-51`), but 29 tests never use them. Accurate version: "in the first 11 of its 40 tests".

**Evidence:** `test/scripts/health-check.bats:42-132`, `test/scripts/health-check.bats:175-640`

---

## Claim 25: The three invariants: gate 6 reads the `setup_file` run with the real tool; both ENDTIME refusals keep their cases; no file under `scripts/` changes

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:96-98`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this branch's diff; does not establish that `setup_file` uses a real tool on a machine without shellcheck.
**Legibility-target:** for-orchestrator-synthesis

Gate 6's test starts `sec="$(_section "shellcheck")"` (`test/scripts/health-check.bats:112`), and `_section` reads `$HC_OUTPUT` (`:64`). The two refusals' cases are at `test/scripts/build-loop-dispatch.bats:227-228`.

**Evidence:** `test/scripts/health-check.bats:63-68`, `test/scripts/health-check.bats:111-116`, `test/scripts/build-loop-dispatch.bats:227-228`

---

## Claim 26: "`_run_check_bats` in the same file puts a stub `nproc` first on `PATH` for one run" and "`test/scripts/board.bats` compares file times as epoch values for the same reason: a clock that steps back changed how `ls` printed them."

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:102-103`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both references; does not cover the plan's line counts beyond noting they match the diff.
**Legibility-target:** for-orchestrator-synthesis

`path="$BATS_TEST_TMPDIR/nproc-bin:$PATH"` is passed to one `run env` (`test/scripts/health-check.bats:298-300`). The comment in `board.bats` reads "so a clock that steps back (seen under WSL2) turned an unchanged entry's "13:17" into "2026"" (`:447-450`).

**Evidence:** `test/scripts/health-check.bats:286-301`, `test/scripts/board.bats:447-452`

---

## Claim 27: The failure-pattern grep returns FP-155, FP-174 and FP-175; FP-174 and FP-175 were fixed in the code; FP-155 matched only on "stub"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:111-117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted grep at dee2225a; does not judge whether another entry is relevant.
**Legibility-target:** for-orchestrator-synthesis

The quoted command, run in the worktree, printed exactly those three entries (exit 0, about 2026-12-23T09:11Z). FP-155's symptom is `four-document-link-cycle-between-stub-and-spec` (`docs/failure-patterns.md:297`). FP-174 ends `fix:narrow-the-guard` (`:316`) and FP-175 `fix:remove-the-path` (`:317`). The output was read from the terminal and not saved; the three lines can be read at the lines cited.

**Evidence:** `docs/failure-patterns.md:297`, `docs/failure-patterns.md:316-317`

---

## Claim 28: The appendix's code is the library that was used, and "`HALF` is the rhythm in milliseconds"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:137-150`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source text; does not establish that the compile line works, since it was not rerun.
**Legibility-target:** for-orchestrator-synthesis

A `diff` of the appendix block against `AUTHOR/pre/step.c` shows one difference, a header comment the doc leaves out. `HALF` divides a millisecond count (quoted in Claim 22).

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:139-150`, `AUTHOR/pre/step.c`

---

## Claim 29: "For the dev cycle": the margins for T38 (more than 3 s) and the `cc-first-open` tests (4 s or more), the default of 60, `docs/failure-patterns.md` sending a self-merge branch to review, and `install-host.bats` bounding the slow set "as the 2026-12-22 research expected"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:154-157`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the arithmetic, the settings and the earlier doc's prediction; that `install-host.bats` bounds the slow set now is supported by times measured alone, not by a new full run.
**Legibility-target:** for-orchestrator-synthesis

- A 4 s sleep less a 2 s step leaves 2, over the 1 s limit; a 3 s sleep can leave 1, which `-le` accepts.
- `FO_TIMEOUT="${FO_TIMEOUT:-60}"` (`devcontainer-config/cc-first-open.sh:18`).
- `"$1" == docs/failure-patterns.md` sets `TRUTH_WHY="record"` (`scripts/lib/dev-cycle-read.sh:1017`), and the gate refuses what that rule reads as truth (`scripts/build-loop.sh:304-309`).
- The earlier doc says of this change "because `install-host.bats` then bounds the slow set" (`docs/working/research-2026-12-22-health-run-cost.md:95`) and measured that suite at 188 s alone (`:38`), against 64 s here.

**Evidence:** `devcontainer-config/cc-first-open.sh:18`, `scripts/lib/dev-cycle-read.sh:1017`, `scripts/build-loop.sh:302-309`, `docs/working/research-2026-12-22-health-run-cost.md:38`, `docs/working/research-2026-12-22-health-run-cost.md:95`

---

## Claim 30: "ENDTIME is 30 seconds ago, never now: the wall clock can step back 2 s before the script reads it."

**Location:** `test/scripts/build-loop-dispatch.bats:219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three assignments of `e` in this test; "2 s" rounds up the 1.7 s seen.
**Legibility-target:** for-orchestrator-synthesis

All three read `e="$(u '-30 seconds')"` (`:221`, `:240`, `:244`), and no `u now` is left in the test. The step was observed (Claim 8) and the effect reproduced (Claim 10; command, cwd, exit codes and time there).

**Evidence:** `test/scripts/build-loop-dispatch.bats:216-266`, `FC/logs/ended.log`

---

## Claim 31: "the real one lints every shell file each time (about 45 s a test), and the gate 6 tests cover it. The stub passes only the call check_shellcheck makes, on a file that exists. Anything else exits 2 and says so on stdout (the script drops stderr), which _run_linted_by_stub refuses: a failed lint would otherwise satisfy the tests' non-zero exit."

**Location:** `test/scripts/health-check.bats:155-160`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers who drops stderr, the accepted call, the gate 6 coverage and the refusal; "every" carries the exclusions named in Claim 24a, and three of the four gate 6 tests skip when shellcheck is not installed.
**Legibility-target:** for-orchestrator-synthesis

- The script, not the stub or bats, drops stderr: `2>/dev/null` on the call (`scripts/health-check.sh:529`). The call's stdout is not redirected, so the stub's line reaches the script's output, which `run` captures.
- Four gate 6 tests cover the lint: the whole repo with the real tool (`:111`), a warning that fails the gate (`:447`), a skipped worktree (`:459`), and no files found (`:471`).
- About 45 s: the two tests took 45.6 s and 48.4 s before and 2.2 s and 2.4 s after, a difference of 43 and 46 s.
- The reader of the refusal is `[[ "$output" != *"shellcheck stub: unexpected call"* ]] || { echo "$output"; return 1; }` (`:172`), and bats fails the test on that return.

Executed as in Claim 3.

**Evidence:** `scripts/health-check.sh:523-535`, `test/scripts/health-check.bats:111-116`, `test/scripts/health-check.bats:155-173`, `test/scripts/health-check.bats:447-477`, `FC/logs/gate1-severr.log`

---

## Claim 32: Commit d1e275ca: "lint once in health-check.bats"; "The two check-1 tests that run the whole script now use a strict stub shellcheck: the file alone takes 64.0 s, from 146.4 s. The --ended test's ENDTIME is 30 s ago, not now ..."

**Location:** `test/scripts/health-check.bats:161-199` (commit d1e275ca)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the change described; the 146.4 s figure carries Claim 4b's limit, and "lint once" means the whole repo, since gate 6's fixture tests also run the real tool on small fixture files.
**Legibility-target:** for-orchestrator-synthesis

`bash "$SCRIPT"` appears twice in the file outside comments: in `_run_and_cache` (`:29`) with the real tool and in the helper (`:171`) with the stub. The other statements are Claims 3, 4a, 9 and 10.

**Evidence:** `test/scripts/health-check.bats:29`, `test/scripts/health-check.bats:171`

---

## Claim 33: Commit dee2225a: "correct the count of listed tests and a line number"

**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:3` (commit dee2225a)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's whole diff, two lines.
**Legibility-target:** for-orchestrator-synthesis

It changes "Five other tests can fail on a clock step here" to "Four other tests can fail on such a step, and two more only at midnight", and `board.bats:303` to `board.bats:305`. The test does start at 305.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:3`, `test/scripts/board.bats:305`

---

## Claims Requiring Attention

### Incorrect
- **Claim 24b** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:91`): the cached `setup_file` output is asserted on in 11 of 40 tests, not "most". Say "in the first 11 of its 40 tests".

### Stale
None.

### Mostly Accurate
- **Claim 14b** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:64`): the ordinary passing of midnight breaks the gate 12 test too (shown: "1 days since"); the row says so only for `board.bats`. It also lacks its line number, 520.
- **Claim 20** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:55`): the table of tests that can fail is complete as far as found, but the "looked at and safe" list omits `test/guides-paste-check.bats:89`, a zsh `SECONDS` loop that passes with a 2 s step by about 0.6 s, and the commit-order case `test/scripts/live-verify-trailer-scan.bats` already handles.

### Unverifiable
- **Claim 4b** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:20-23`): the 146.4 s and 137.0 s totals and their loads are in no kept log; the timer's printed lines, or a rerun, would settle them.
- **Claim 23** (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:86`): the log shows T93's two-text pattern failed, not that "Aborted" was the missing text; the installer's output from that run would be needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-23-health-suite-cost-and-clock/docs/reviews/code-fact-check-report-2026-12-23-health-suite-cost-and-clock.md, structured per the code-fact-check skill, with every checkable claim in the diff verdicted.
- Answered: yes, every checkable claim is verdicted, two as unverifiable from the kept logs
- Out of scope: repeating the author's timings and full-suite runs; a stepped-clock run of the full suite to prove the section 3 list complete
- Escalate: nothing
