Commit: 2e082865

# Security Review — fix/killed-resume-test-race

**Scope:** `git diff main...HEAD` at 2e082865 (4 files: 1 research doc, 1 report script's text, 2 bats files)
**Date:** 2026-12-22
**Based on:** fcsum1.md (code fact-check summary, pass 1)

### Trust Boundary Map

```
B1: [test temp path, BATS_TEST_DIRNAME]     → [argv element "$1" of a static bash -c body] → [write of sleep.pid]
B2: [pid read from $T/sleep.pid]            → [no validation, `|| true`]                   → [kill in teardown()]
B3: [settings files + command text]         → [auto-approve hook, unchanged]               → [allow decision]
```

```
S1: BATS_TEST_DIRNAME      — run-time, set by bats — trusted for the path write; passed as argv, so not parsed by a shell
S2: $T/sleep.pid contents  — run-time, written by the fixture itself in its own temp dir — trusted for kill
S3: PARK body              — code-constant — trusted (all sinks)
S4: settings files in the hook test — written by the test under its own HOME/PROJECT — trusted here (test data)
```

No outside party's text enters through this diff. The change to `scripts/test-run-report.sh` is two header comment lines and one constant sentence, with no new interpolation. The hook is unchanged; only the name of one of its tests changed.

### Findings

No findings.

Considered and cleared:
- **B1, quoting.** `PARK` is spliced into generated bats source, but as a constant. The only variable part reaches the inner shell as `"$1"`, which follows the repo's argv rule.
- **B2, kill target.** `sleep.pid` now holds the test process's own pid instead of a background child's. After the exec, that process is the `sleep`, so `teardown()` still kills the right process. Some tests leave the file behind after the TERM, so teardown can send a signal to an already dead pid. `main` does the same, and this diff does not widen it.
- **Direction of error.** The report's new text describes a false *failure*, never a false pass. It points to `--failed`, which re-runs the test. No gate becomes easier to pass, and the "1 or 2 of 3" assertion is tightened to exactly 1.
- **B3, test rename.** "Bash deny rules" is more accurate than "deny rules". The hook's header says it does read one kind of deny rule, `Edit`, "and only to approve less". The old name could have suggested that Edit denies are ignored too.
- **H1/S1.** No gate, reviewer or enforcement logic changes, and nothing is newly sourced from agent-writable config.

### Endorsement Claims

- **Claim:** A fixture path containing shell metacharacters is not executed by `PARK`.
  **Location:** `test/scripts/run-tests.bats:107`
  **Evidence:** executed
  **Verified:** I ran the committed `PARK` line with a directory named `a $(touch pwn) ; b'q`. The pid file was written there and no `pwn` file appeared.
  **Not verified:** the same path through `fixture()` and a real nested bats run.
- **Claim:** After `PARK` runs, the pid in `sleep.pid` is the `sleep 20` process, and a TERM to it ends it without running the parent shell's EXIT trap.
  **Location:** `test/scripts/run-tests.bats:107`
  **Evidence:** executed
  **Verified:** in the same probe, `ps` showed `sleep 20` at the recorded pid, the exit code was 143, a stand-in EXIT trap wrote nothing, and the process was gone afterwards.
  **Not verified:** bats' own `bats_exit_trap` in my probe. The fact-check ran that case, `--jobs 2` included.
  **route: code-fact-check** (already verified in fcsum1.md)
- **Claim:** The renamed test's body is unchanged, and it still asserts approval with Bash deny rules present.
  **Location:** `test/auto-approve-allowed-commands.bats:188-199`
  **Evidence:** read-static
  **Verified:** the diff hunk changes the title line and no other line of the test.
  **Not verified:** I did not run this test. The fact-check verified by running that Bash deny rules do not change the hook's decision.

### Primitive sweep

Primitive: process exec / `kill` on lines the diff changes, plus the consumer of the changed pid file

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/scripts/run-tests.bats:107` (`exec bash -c`, `exec sleep`) | S3 body, S1 argument | static body, value as `"$1"` | cleared: probed with metacharacters |
| `test/scripts/run-tests.bats:114` (`sleeper_fixture` splices `$PARK`) | S3 | constant | cleared |
| `test/scripts/run-tests.bats:529` (`hang_fixture` splices `$PARK`) | S3 | constant; other `$` escaped | cleared |
| `test/scripts/run-tests.bats:42` (`kill "$(cat …)"`, unchanged) | S2 | file exists, `\|\| true` | cleared: self-written pid, same exposure as `main` |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| – | No findings | – | – | – | – |

### Overall Assessment

The change alters test fixtures, explanatory text and a test name. It adds no trust boundary, privilege, network access, secret handling or enforcement logic. I found no findings within the code paths read. The one static claim (the test rename) names its unexecuted hop, and the others were executed. From the security side, nothing blocks the merge.

My probe ended by PID and the checkout is unmodified. The probe left one small directory in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/sec1`.

## Goal-Alignment Note

- **Success criterion:** "a security review per the skill, returned as your final message."
- **Answered:** Yes. All four changed files were reviewed for security, with no findings, so there are no Severity, Location, Evidence, Confidence or Legibility-target entries to give.
- **Out of scope:** whether the race fix is complete, the research doc's counts, and the four wording points in fcsum1.md. None of them has a security effect.
- **Escalate:** nothing.
