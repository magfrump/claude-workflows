Commit: 27a59ed6

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-killed-resume-test-race
**Scope:** one submitted claim (27) only
**Checked:** 2026-12-23 (UTC clock of the run)
**Total claims checked:** 1
**Summary:** 1 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Commit note: the branch moved from 27a59ed6 to 7be2a6c4 while I worked. My script copied its files from HEAD, which was probably already 7be2a6c4. `git diff 27a59ed6 HEAD -- scripts test` shows only comment wording changed, in `scripts/test-run-report.sh` and `test/scripts/run-tests.bats`. The `PARK=` line, the runner and its libraries are the same in both commits, so the result holds for both.

---

## Submitted Claims

## Claim 27: "A parked fixture test whose sleep expires makes its bats run exit non-zero."

**Submitted by:** security-reviewer
**Location:** `test/scripts/run-tests.bats:107`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a parked test that expires with no kill, under direct `bats`, `scripts/run-tests.sh` and `scripts/run-tests.sh --jobs 2` (whole files in parallel), with bats 1.8.2 and output to a file. Does not establish that the expired test itself is reported: it gets no `ok`/`not ok` line and no run-log line. It also does not establish what the outer tests in `run-tests.bats` do on an expiry, the terminal (pretty) formatter, bats' within-file parallelism, or other bats versions.

**Mechanism.** The parked test replaces its own process, so it ends as a `sleep` that exits 0:

```bash
# test/scripts/run-tests.bats:107
PARK='exec bash -c '\''echo $$ > "$1"; exec sleep 20'\'' _ "$BATS_TEST_DIRNAME/../sleep.pid"'
```

`bats-exec-file` treats that exit 0 as success and goes on to the next test:

```bash
# /usr/libexec/bats-core/bats-exec-file:218-219
    if "$BATS_LIBEXEC/bats-exec-test" "$@" "$try_number"; then
      should_try_again=0
```
(excerpt ends :219; enclosing `bats_run_test_with_retries()` continues to :232 — read)

The non-zero exit comes only from the test-count check, because no result line was printed:

```bash
# /usr/lib/bats-core/validator.bash:29-32
    if [[ "${actual_number_of_tests}" != "${expected_number_of_tests}" ]]; then
      printf '# bats warning: Executed %s instead of expected %s tests\n' "$actual_number_of_tests" "$expected_number_of_tests"
      return 1
    fi
```
(excerpt ends :32; enclosing `bats_test_count_validator()` continues to :37 — read)

That status reaches the caller in two steps:
- bats sets `set -o pipefail execfail` (`/usr/libexec/bats-core/bats:456`) before the pipeline that contains the validator (`:464-466`).
- The runner ends in `exec bats "${bats_args[@]}" "${files[@]}"` (`scripts/run-tests.sh:538`), so bats' status is the runner's status.

**Confound removed.** The committed fixture's third test is `@test "s3" { false; }` (`test/scripts/run-tests.bats:115`), which alone makes a run exit 1. An exit 1 from the unmodified fixture therefore proves nothing about the expiry. I repeated each run with a passing third test and with no third test.

**Results.** The sleep was shortened to 1 s except where noted. Each cell gives the exit code, then the "Executed N instead of expected M" counts.

| Third test | direct `bats` | runner | runner `--jobs 2`, parked file first | runner `--jobs 2`, parked file last |
|---|---|---|---|---|
| passes | 1 (2 of 3) | 1 (2 of 3) | 1 (3 of 4) | 1 (3 of 4) |
| none (parked test is last) | 1 (1 of 2) | 1 (1 of 2) | 1 (2 of 3) | 1 (2 of 3) |
| `false`, as committed | 1 (2 of 3) | 1 (2 of 3) | 1 (3 of 4) | 1 (3 of 4) |

- **Real 20 s sleep:** runner, passing third test: exit 1 (2 of 3).
- **Controls:** with the parked test's body replaced by `true`, the runner and `--jobs 2` both exit 0. The non-zero exit is therefore due to the expiry.
- **`--jobs 2`:** two files were passed and the runner printed no "running serially" warning, so GNU parallel was used.
- **Run log:** in every expiry run through the runner, the log has no line for `s2`.

**Provenance.**
- Command: `timeout 110 bash /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/sub/expiry.sh /workspace/.worktrees/wt-2026-12-22-killed-resume-test-race`
- Working directory: started in the checkout. The nested runs used a temporary copied layout, `sub/exp.YPNpSn`, removed at exit.
- Exit code: 0 for the script. Each nested run's exit code, command and start time is in the log.
- Time: 2026-12-23T04:15:15Z to 04:15:56Z.

**Evidence:** `test/scripts/run-tests.bats:107`, `test/scripts/run-tests.bats:111-116`, `scripts/run-tests.sh:499-538`, `/usr/libexec/bats-core/bats:456-467`, `/usr/libexec/bats-core/bats-exec-file:214-232`, `/usr/libexec/bats-core/bats-exec-suite:415-434`, `/usr/lib/bats-core/validator.bash:3-37`; captured output: `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/sub/expiry.log`

---

## Claims Requiring Attention

None.
