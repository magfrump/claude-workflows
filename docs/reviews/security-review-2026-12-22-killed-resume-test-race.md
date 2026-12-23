Commit: 27a59ed6

# Security Review: fix/killed-resume-test-race

**Scope:** `git diff main...HEAD`: the test, script and research-doc changes and the commit messages. The first pass's reports under `docs/reviews/` were not opened.
**Date:** 2026-12-22
**Based on:** fact-check summary, pass 2 (`fcsum2.md`, k=3, at 27a59ed6)

### Trust Boundary Map

```
B1: [$BATS_TEST_DIRNAME, a temp path with a space] → [PARK: quoted "$1" of a static bash -c body] → [redirect target sleep.pid]
B2: [sleep.pid contents]                           → [teardown: kill "$(cat …)"]                 → [signal to a same-uid process]
B3: [run log and last-run]                         → [run_log_results / run_log_verdict]         → [report text read by a person or agent]
```

```
S1: $BATS_TEST_DIRNAME    run-time, set by bats from the suite's own temp dir. Trusted as a redirect path; passed as an argv element, never re-parsed.
S2: $T/sleep.pid          run-time, written by the fixture itself. Trusted for kill (private per-test temp dir, same uid).
S3: PARK constant         code-constant. Trusted as shell source.
S4: run log, last-run     run-time, written by bats and the runner. Trusted for display; this diff does not change how it is parsed.
```

No outside party's text enters the changed code. The diff adds no boundary and moves none. The new report text is a constant string with no interpolation.

### Findings

No findings.

Three candidates were examined and dropped:
- **Could a parked test become a false pass?** `exec` removes bats' EXIT trap, so if nothing kills the sleep, the test ends with status 0 and no result. I ran the same `PARK` form with a 1 s sleep. bats printed `Executed 2 instead of expected 3 tests` and exited 1, so this fails closed.
- **Does the new "Next:" sentence invite someone to dismiss a real failure?** It says to re-run the test with `--failed`, not to ignore it. The runner's `--failed` completeness rule is not in the diff.
- **Does the test rename overstate the permission model?** Adding "Bash" narrows the title to what the test's deny rules cover. The test body and the hook are unchanged.

### Endorsement Claims

- **Claim:** A parked fixture test whose sleep expires makes its bats run exit non-zero.
  **Location:** `test/scripts/run-tests.bats:107`
  **Evidence:** executed
  **Verified:** A three-test suite was generated with the `PARK` text (sleep shortened to 1 s) in a directory with a space in its name. The result was rc=1 with the missing-test warning, and the recorded pid was gone afterwards.
  **Not verified:** The same expiry through `scripts/run-tests.sh`, or under `--jobs 2`.
  **route: code-fact-check**

- **Claim:** The pid-file path reaches the inner shell as an argv element and is expanded inside quotes.
  **Location:** `test/scripts/run-tests.bats:107`
  **Evidence:** executed
  **Verified:** The generated line was `exec bash -c 'echo $$ > "$1"; exec sleep 1' _ "$BATS_TEST_DIRNAME/../sleep.pid"`, and the file landed at the intended path despite the space. This matches the repo's rule for `sh -c` bodies.
  **Not verified:** Temp paths with characters other than a space.

- **Claim:** The change to `test-run-report.sh` adds two comment lines and one constant sentence, with no new input, command or write.
  **Location:** `scripts/test-run-report.sh:17-18,142`
  **Evidence:** read-static
  **Verified:** Read the whole script and the diff.
  **Not verified:** `run_log_names` in `scripts/lib/run-log.sh`, whose output the script prints. The diff does not touch it.

### Primitive sweep

Primitive: shell exec (`bash -c`, `exec`) in changed lines

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/scripts/run-tests.bats:107` (`PARK`) | S3 body, S1 argument | static body, quoted `"$1"` | cleared: executed with a space in the path |
| `test/scripts/run-tests.bats:114` (`sleeper_fixture`) | S3 | code constant put into fixture source | cleared: no outside value |
| `test/scripts/run-tests.bats:529` (`hang_fixture`) | S3 | same | cleared: same |

Primitive: `kill` on a pid read from a file

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/scripts/run-tests.bats:42` (`teardown`, unchanged) | S2 | file exists, errors ignored | cleared: the pid still names the sleep, because both execs keep it. After a TERM the file can name a dead pid, as it could before this diff |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| n/a | No findings | n/a | n/a | n/a | n/a |

### Overall Assessment

No findings within the code paths read; endorsement claims pending execution verification. This is a test-fixture fix plus help text. It touches no gate, reviewer or enforcement logic, so H1 is not engaged. It also adds no secrets, network use or dependencies. The fact-check's "mostly accurate" points, such as the serial-only wording about the output reader, are documentation precision and have no security consequence. Nothing needs addressing for security before the merge.

## Goal-Alignment Note

- **Success criterion:** "a security review per the skill, returned as your final message."
- **Answered:** Yes. The full diff in scope was reviewed, with no security findings. One probe was run in my scratch directory and has exited; nothing in the checkout was changed.
- **Out of scope:** Accuracy of the race explanation and the repeat counts (code-fact-check); start-up timeouts under extreme load (the fact-check's `wait_for` note); a deliberately hostile author (constraints S1).
- **Escalate:** Nothing.
