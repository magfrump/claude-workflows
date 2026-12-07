Commit: 36f4deee

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** chore/retire-self-improvement, full branch d077d614...36f4deee (pass 3, the final confirming pass, iteration 3 of 3)
**Checked:** 2026-12-06
**Total claims checked:** 7 merged clusters needing attention, over 34 / 34 / 33 claims in r1 / r2 / r3
**Summary:** 2 incorrect clusters, 2 stale, 2 mostly accurate, 1 resolved by the orchestrator; every other claim Verified by all reporting replicates
**Commit:** 36f4deee
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-2026-12-06-retire-si-removal-p3-r1.md`, `-p3-r2.md` and `-p3-r3.md` (all stamped `Commit: 36f4deee`). Only clusters with a non-Verified verdict in some replicate are restated; the rest are in the replicate reports.

## Claim 1: search_dirs is "the fallback" (pre-existing lines, now contradicting the branch's own lines)

**Location:** `scripts/hermeticity/adapters/README.md:50-53`; `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:584-600`); the lint's own docstring at :569 has the same word and is outside the diff.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "lines outside the diff, but the branch's new sentences at README:69-71 and bash.json:29 now say 'additive, not a fallback', so each file contradicts itself"

## Claim 2: FP-023 is the bare `! grep` pattern

**Location:** `test/hermeticity-lint.bats:897`; `docs/working/research-2026-12-06-retire-self-improvement-removal.md:135,139`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `docs/failure-patterns.md:165` (FP-023, `run !` without a version floor) and :310 (FP-168, bare `! grep`). The check itself is correct.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Incorrect · single-replicate detection
**Replicate annotations:** r3: "cite FP-168"

## Claim 3: the generator "holds two live `claude -p`"

**Location:** `scripts/hermeticity/adapters/README.md:68`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Pre-existing sentence re-wrapped by the branch; `test/skills/generate-reports.bash:286` is the one call site now.
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale

## Claim 4: `si-morning-summary.sh` "consumes" the METRIC rows

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Line unchanged by the branch; the branch's own lines 19-20 and 57 say the file was removed.
**Replicate verdicts:** r1=Stale · r2=— · r3=— · single-replicate detection

## Claim 5: research doc lists pass 1's three CLAUDE.md additions only

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21,117-124`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=—
**Replicate annotations:** r1: "omits pass 2's 'live ones:' and '(lite-review.py does not pass it yet)'"

## Claim 6: row 93 "~10,600-line deletion"

**Location:** `docs/decisions/log.md:116`
**Type:** Numeric
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "the 2026-12-03 estimate; the branch deletes 10,764"

## Claim 7: "Health check passes on the branch" (commit 9c392ac1)

**Location:** commit `9c392ac1` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The replicates were told not to run it (lock contention); the orchestrator ran `scripts/health-check.sh` at 36f4deee: exit 0, "All checks passed."
**Replicate verdicts:** r1=— · r2=— · r3=Unverifiable

## Escalations

None.

## Verdict stability

Clusters restated: 7. All three replicates agreed on Claims 1 and 3; Claims 2, 4, 5 and 6 were single-replicate detections; Claim 7 was resolved by the orchestrator's run. Every other cluster was Verified by all three. Agreement on the restated clusters: 2 / 7.

## Claims Requiring Attention

### Incorrect
- Claim 1 (README:50-53, bash.json:24): "fallback".
- Claim 2 (hermeticity-lint.bats:897, research doc :135,:139): FP-023 should be FP-168.

### Stale
- Claim 3 (README:68), Claim 4 (spike doc :29).

### Mostly Accurate
- Claims 5, 6.
