Commit: 047b7c28

# Security Review — fix/scrub-test-load-flake

**Scope:** `git diff main...HEAD` (`test/scripts/dev-cycle.bats`, `docs/working/research-2026-12-22-scrub-test-load-flake.md`)
**Date:** 2026-12-22
**Based on:** `docs/reviews/code-fact-check-report-2026-12-22-scrub-test-load-flake.md` (pass 1, k=1)

## Trust Boundary Map

```
B1: [repo text: decision records, log rows] → [scrub() in scripts/lib/dev-cycle-read.sh] → [owner's terminal / agent context]
B2: [a change to scrub()]                   → [the scrub test, its limit changed here]  → [main]
B3: [$DC, the script path]                  → [bounded(): bash -c, passed as "$1"] (new) → [child bash]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Digest input text (here, perl-built fixtures) | request-time in use; code-constant in the test | UNTRUSTED toward the terminal, which is why the scrub exists; trusted toward exec, because the fixtures are literals |
| S2 | `$DC`, from `$BATS_TEST_DIRNAME` | deploy-time (checkout path) | Trusted as a program to run; must not be re-parsed as shell text |
| S3 | `12` and `300`, the limits | code-constant | trusted (all sinks) |

The diff does not touch B1: `git diff main...HEAD -- scripts` is empty. It changes the guard at B2, so the main question is whether a worse scrub could now reach main unnoticed. B3 is a new shell hop inside the test. The test runs the change's own `scripts/`, which H1 already names as an interim exception; the diff neither widens nor narrows it.

### Does the changed test guard the scrub any less?

I ran the old test (from `main`) and the new one against scratch copies of `scripts/`, each with one change to `scrub` or `scrub_reexec`. Load average was about 17.

| Scratch change | Old test | New test |
|---|---|---|
| none | pass | pass |
| C1 range (`\xC2[\x80-\x9F]`) removed | fails, line 165 | fails, line 165 |
| no 3-byte step back after a deletion | fails, line 165 | fails, line 165 |
| stdout not scrubbed | fails, line 165 | fails, line 165 |
| stderr not scrubbed | fails, line 186 | fails, line 196 |
| gives up after 500 deletions a line | fails, line 172 | fails, line 182 |
| scrub exits after 60 lines | fails, status 141 | fails, status 141 |
| restarts each line per layer (the old algorithm) | fails, status 124 | fails, status 137 |
| sleeps 20 ms a line (slow without using CPU) | fails, status 124 | **passes** |

Every change that lets a control sequence through, and the slow algorithm the limit was written for, is still caught. The one loss is Finding 1.

## Findings

#### 1. A scrub that is slow without using CPU in one process now passes

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:173`
**Boundary:** B2
**Move:** #11 (enumerate bypasses for a guardrail)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    bounded() { timeout 300 bash -c 'ulimit -t 12 || exit 99; exec bash "$1"' _ "$DC"; }
```

The kernel counts CPU per process, so two kinds of slowness no longer fail the test unless they reach 300 s: waiting (the 20 ms sleep above), and work split over many short processes (five children using 1 s each all finished under `ulimit -t 2`). The old 10 s wall limit caught the first. No control sequence reaches the terminal either way; the most that could slip in is a slower digest. The present scrub is one perl process that does not wait on anything but its input, so this needs a redesign of `scrub`, not a slip in its loop. It is the direct price of a verdict that load cannot change, which is the branch's goal.

**Recommendation:** None needed to merge. If `scrub` ever starts helper processes, revisit the limit in the same change.

#### 2. The test's comment describes a killed scrub as able to report success; it does not

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:174`
**Boundary:** B1, B2
**Move:** #3 (check the error path)
**Confidence:** High (rests on fact-check Claims 2, 5 and 19; I did not repeat those runs)
**Legibility-target:** for-author

**Evidence:**
```
    # A scrub killed late can leave status 0, so the digest's last section must be there too.
```

The fact-check found that a scrub killed after the body ended returns 137 (3 of 3), because the caller sets `pipefail` with `set -e`. The comment therefore records a fail-open path in a terminal-injection defence that does not exist, and a later reader could add a workaround for it or treat a real one as known. The check it explains is harmless and slightly stronger than the old one: it also requires the end of the digest.

**Recommendation:** Reword the comment to say what the check does, for example "The digest must also be complete: its last section is there." Correct the same statement in the research doc's Gotchas.

### Endorsement Claims

- **Claim:** For the seven scratch changes above that remove, bypass or cut short the scrub or restore the old algorithm, the new test fails wherever the old test fails.
  **Location:** `test/scripts/dev-cycle.bats:157-197`
  **Evidence:** executed
  **Verified:** Both versions of the test run with `bats -f 'the scrub strips C0'` against each scratch copy; results in the table.
  **Not verified:** Removal of the bidi, tag-character or U+2028/U+2029 ranges one at a time. The assertions for them are unchanged by the diff.
  **route: code-fact-check**
- **Claim:** The script path reaches the inner shell as its own argument, not as text the shell parses.
  **Location:** `test/scripts/dev-cycle.bats:173`
  **Evidence:** read-static
  **Verified:** The `bash -c` body is single-quoted and static; `$DC` is passed after `_` and used as `"$1"`. This follows the repo's rule for shell bodies.
  **Not verified:** A checkout path with spaces or shell characters was not run.
- **Claim:** If the CPU limit is not set, `bounded` exits 99 and does not run the digest.
  **Location:** `test/scripts/dev-cycle.bats:173`
  **Evidence:** read-static
  **Verified:** `ulimit -t 12 || exit 99` comes before `exec`; `finished` requires status 0. Separately, raising a lower hard limit was seen to fail with a non-zero status.
  **Not verified:** `bounded` itself under an inherited hard limit below 12 s.

### Primitive sweep

Primitive: a shell given a command string (`bash -c`), in the lines this diff adds

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/scripts/dev-cycle.bats:173` | S2 `$DC` | static single-quoted body, path passed as `"$1"` | cleared: no value is placed in the parsed string |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A scrub slow without using CPU in one process now passes | Informational | B2 | `test/scripts/dev-cycle.bats:173` | High |
| 2 | Comment says a killed scrub can report success; it does not | Informational | B1, B2 | `test/scripts/dev-cycle.bats:174` | High |

### Overall Assessment

No finding blocks the merge. The scrub itself is unchanged, and the test guards what it removes as well as before: every tried change that let a sequence through failed both versions. It is weaker in one respect, slowness that does not show up as one process's CPU time, which affects how long a digest takes and not what reaches the terminal. Both findings can be handled in place; the more useful edit is the comment in Finding 2. Beyond the paths and scratch changes listed here, there are no findings within the code read; endorsement claims marked for routing are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** a markdown report saved to docs/reviews/security-review-2026-12-22-scrub-test-load-flake.md in the worktree, structured per the security-reviewer skill.
- **Answered:** whether the diff adds a security flaw (none found), and whether the changed test guards the scrub less than before (not for what it strips or for the old algorithm; yes for slowness outside one process's CPU time).
- **Out of scope:** the scrub's own design and coverage, since `scripts/` is unchanged; the accuracy of the research doc's timing figures, which the fact-check covers.
- **Escalate:** nothing.
