Commit: 421bc4b7

# Security Review — fix/scrub-test-load-flake (final pass)

**Scope:** `git diff main...HEAD`, without `docs/reviews/` (`test/scripts/dev-cycle.bats`, `docs/working/research-2026-12-22-scrub-test-load-flake.md`)
**Date:** 2026-12-22
**Based on:** `docs/reviews/code-fact-check-report-2026-12-22-scrub-test-load-flake.md` (final pass, k=3)

## Trust Boundary Map

```
B1: [repo text: decision records, log rows] → [scrub() in scripts/lib/dev-cycle-read.sh] → [owner's terminal / agent context]
B2: [a change to scrub()]                   → [the scrub test, its limits changed here]  → [main]
B3: [$DC, the script path] (new)            → [bounded(): bash -c, passed as "$1"]       → [child bash]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Digest input text (in the test, perl-built fixtures) | request-time in use; code-constant in the test | UNTRUSTED toward the terminal, the reason the scrub exists; the fixtures are literals, trusted toward exec |
| S2 | `$DC`, from `$BATS_TEST_DIRNAME` | deploy-time (checkout path) | trusted as the program to run; not trusted to be re-parsed as shell text |
| S3 | `12` and `300`, the limits | code-constant | trusted (all sinks) |

Outside text reaches the terminal only at B1, which the diff does not touch (no change under `scripts/`). The diff changes the guard at B2, so the question is whether a worse scrub could now reach main unnoticed. The test runs the change's own `scripts/`, which is H1's stated interim exception; the diff neither widens nor narrows it.

### Does the changed test guard the scrub any less than main's?

Main's test and the new one were run against scratch copies of `scripts/`, each with one change (load average 11 to 32; one run each).

| Scratch change | main's test | New test |
|---|---|---|
| none | pass | pass |
| C1 range removed from the pattern | fails, line 165 | fails, line 165 |
| bidi range (`\xE2\x80[…]`) removed | fails, line 165 | fails, line 165 |
| stderr not scrubbed | fails, line 186 | fails, line 193 |
| gives up after 1201 deletions in a line | **passes** | **passes** (Finding 2) |
| sleeps 20 ms a line | fails, status 124 | **passes**, 72 s (Finding 1) |
| restarts each line per layer (the old algorithm) | not run here | fails, status 137 (fact-check Claim 13a) |

For what the scrub removes, no difference was seen: the fixtures and character assertions are unchanged, and each change that main's test caught by content the new one caught too. The one loss is slowness that uses no CPU.

## Findings

#### 1. A scrub that is slow without using CPU now passes

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:171-173`
**Boundary:** B2
**Move:** 11 (enumerate bypasses for every guardrail)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    # kills any one process, such as the scrub, at 12 s of CPU; work split over many
    # processes, or slow without using CPU, meets only the 300 s that ends a hang.
    bounded() { timeout 300 bash -c 'ulimit -t 12 || exit 99; exec bash "$1"' _ "$DC"; }
```

With a 20 ms sleep per line in the scrub, main's test fails with status 124 and the new one passes after 72 s. The effect is a slow digest, not unscrubbed text, so B1 stays closed. The scrub is one perl process that waits only for its input, so an honest edit is unlikely to do this. The comment and the research doc both state the trade.

**Recommendation:** None needed. The trade is proportionate under S1 (constraints).

#### 2. Existing gap: the 1200-line run checks only the status, so a scrub that gives up on deep nesting passes

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:182-184`
**Boundary:** B2
**Move:** 11 (enumerate bypasses for every guardrail)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    perl -e 'print "# 004\n\n## Revisit triggers\n"; print "if ", "\xC2" x 1300, "\x9B" x 1300, ".\n" for 1 .. 1200' > docs/decisions/004-many.md
    run --separate-stderr bounded
    [ "$status" -eq 0 ] || { echo "status $status ($why)"; return 1; }
```

Main has the same gap; this diff does not add to it. A scratch scrub that stops after 1201 deletions leaves 99 layers of a 1300-layer line, including one intact `C2 9B` (C1 CSI), and passes both tests. Content is asserted only at 1000 layers (fixture 003). A plausible honest slip is capping the loop to make it faster, with a cap above 1000. The current scrub leaves nothing on that line, so nothing is exploitable today.

**Recommendation:** A follow-up, not this branch (the brief keeps the assertions as they are): after line 184, also assert that `$output` holds no `$'\xc2\x9b'`.

## Untested bypass candidates

- **A scrub that hangs for good:** meant to end at `timeout 300` with status 124. Not run to its end, because it takes 5 minutes; the fact-check saw 124 only with a shorter outer limit.
- **Work split over many processes, each under 12 s:** listed in the comment as not caught. Not run; it needs a redesigned scrub.
- **A moderate slowdown, below 12 s of scrub CPU:** not run. Main's limit was 10 s of wall time for the whole digest, so on a quiet machine a scrub using roughly 9 to 12 s of CPU would now pass where it failed before. The old algorithm is far beyond that range (50 s).

## Endorsement Claims

- **Claim:** `bounded` passes the script path as its own argument, and a path holding `$(…)`, `;` and spaces is not re-parsed by the shell.
  **Location:** `test/scripts/dev-cycle.bats:173`
  **Evidence:** executed
  **Verified:** the same command line run on a script under a directory named `d $(touch PWNED) ;x`: the script ran, and no `PWNED` file appeared.
  **Not verified:** how `dev-cycle.sh` itself handles such a path (`scrub_reexec` was read, and quotes `"$self"`).
  **route: code-fact-check**
- **Claim:** if the CPU limit cannot be set, the run fails and does not go on unlimited.
  **Location:** `test/scripts/dev-cycle.bats:173`
  **Evidence:** executed
  **Verified:** under an inherited hard limit of 5 s, `ulimit -t 12 || exit 99` gave status 99, which the check at lines 177 and 184 rejects.
  **Not verified:** the whole test under such an inherited limit.
  **route: code-fact-check**
- **Claim:** the CPU limit does not outlast `bounded`; the later runs in the test have the shell's own limit.
  **Location:** `test/scripts/dev-cycle.bats:173`
  **Evidence:** executed
  **Verified:** the child reported a hard limit of 12, and the calling shell still reported `unlimited` afterwards.
  **Not verified:** the same reading inside bats' `run`.

### Primitive sweep

Primitive: process exec through a shell body (`bash -c`), added lines only

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/scripts/dev-cycle.bats:173`, `bash -c '…'` | S3 limits, literal in a static body | single-quoted, constant | cleared: no value is interpolated |
| `test/scripts/dev-cycle.bats:173`, `exec bash "$1"` | S2 `$DC` | own argument, quoted, absolute path | cleared: run with a hostile-looking path |

The other `bash -c` calls in the file are unchanged and were not reviewed. The research doc adds no executable content.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A scrub that is slow without using CPU now passes | Informational | B2 | `test/scripts/dev-cycle.bats:171-173` | High |
| 2 | Existing gap: the 1200-line run checks only the status | Informational | B2 | `test/scripts/dev-cycle.bats:182-184` | High |

### Overall Assessment

No finding blocks the merge. The scrub is unchanged, and the test still caught each content regression that main's caught. It still fails on the old quadratic algorithm (fact-check). It gives up only slowness that uses little CPU, which makes the digest late and lets nothing unscrubbed through. The new shell hop follows the repo's rule for passing values, and it fails if the limit cannot be set. The most useful follow-up is Finding 2, a gap main already has. This covers the code paths read and run here; the hops not covered are named under each claim.

## Goal-Alignment Note

- **Success criterion:** a markdown report saved to docs/reviews/security-review-2026-12-22-scrub-test-load-flake.md in the worktree (it replaces pass 1's report of that name), structured per the security-reviewer skill.
- **Answered:** whether the changed test guards the scrub less than main's (only for slowness without CPU), and whether the new helper opens a shell or fail-open problem (none found).
- **Out of scope:** the accuracy of the research doc's figures and tables (the fact-check covers them), and performance.
- **Escalate:** nothing.
- **Decisions:** the slow-algorithm scratch copy was not rerun, to spare the shared machine; the fact-check's run is cited instead.
