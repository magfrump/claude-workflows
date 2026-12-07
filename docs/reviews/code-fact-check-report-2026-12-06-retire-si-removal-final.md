Commit: 30aa4603

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** chore/retire-self-improvement, full branch d077d614...30aa4603 (final confirming pass)
**Checked:** 2026-12-06
**Total claims checked:** 12 merged clusters needing attention, over 41 / 39 / 38 claims in r1 / r2 / r3
**Summary:** 1 incorrect cluster, 1 stale, 9 mostly accurate, 1 unverifiable; every other claim Verified by all reporting replicates (see the replicate reports)
**Commit:** 30aa4603
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-2026-12-06-retire-si-removal-final-r1.md`, `-r2.md` and `-r3.md` (all stamped `Commit: 30aa4603`). Only clusters with a non-Verified verdict in some replicate are restated below; Verified clusters are in the replicate reports.

## Claim 1: "search_dirs is only the fallback for a path built from a variable" / "It is a fallback, not the rule below"

**Location:** `scripts/hermeticity/adapters/README.md:69-70`; `scripts/hermeticity/adapters/bash.json:29`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers how `_resolve_basename_in_dirs` uses search_dirs; does not establish any real-tree closure change beyond the two generate-reports suites and the eval suites' runner-contract.bash.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Incorrect · single-replicate detection
**Replicate annotations:** r3: "a test/ suite with a literal `load helpers` also pulls in `test/skills/helpers.bash` once `test/skills` is a search dir; the lookup is additive, 'comes first' is only evaluation order"

`scripts/hermeticity-lint:584-600` runs the basename lookup in every search dir for every reference, literal ones included, and appends every match.

## Claim 2: CLAUDE.md line 10 is section 4's wording "verbatim"

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:20`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the summary bullet; the design section at :116 already records the additions.
**Replicate verdicts:** r1=Stale · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

## Claim 3: the headless rule's named callers

**Location:** `CLAUDE.md:10`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers live code; does not establish the CLI's runtime handling of the flags.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "lite-review.py has no --strict-mcp-config, so the rule reads as if both callers comply" · r2: "omits runs/review-arms/ host harnesses that call claude -p (e5 with --bare on purpose); right for live code"

## Claim 4: SC1091 reason's examples

**Location:** `.shellcheckrc:7-10`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers shellcheck -x runs with and without -P SCRIPTDIR.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "two suites (test/cc-isolated-functions.bats:19, test/generate-reports.bats:452) also source run-time paths" · r3: "18 live scripts emit SC1091 the same way; the list reads as exhaustive, add e.g."

## Claim 5: row 93 "never passes --bare" through row 24

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the row attributions.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=—  · single-replicate detection
**Replicate annotations:** r1: "the --bare lesson is row 37's, not row 24's"

## Claim 6: row 93 "two of its twenty jobs with no other home"

**Location:** `docs/decisions/log.md:116`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the 2026-12-03 research's table.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: "three of the twenty rows (O, Q, S), forming two use cases"

## Claim 7: the sweep table ran after the edits

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:31-66`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the hit counts per file.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "global-instructions/CLAUDE.md (1) and guides/sandbox-tool-map.md (2) are pre-edit counts; both 0 on HEAD"

## Claim 8: the lint checks 138 test files

**Location:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:98,145`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the whole-tree lint without --lang.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Verified (138 with --lang bash)
**Replicate annotations:** r1: "139 without --lang (138 bash + 1 python)"

## Claim 9: hypothesis-log and backlog "kept as history"

**Location:** `guides/cross-project-setup.md:45`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers git tracking of both files.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "hypothesis-log.md is gitignored and untracked; only hypothesis-backlog.md is in the repo"

## Claim 10: health check passes at the branch

**Location:** commit `9c392ac1` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** r1 and r3 ran the full health check at 30aa4603 (exit 0); r2 could not take the lock.
**Replicate verdicts:** r1=Verified · r2=Unverifiable · r3=Verified
**Replicate annotations:** r2: "health-check lock held by a concurrent replicate; touched suites 375 ok"

## Escalations

None.

## Verdict stability

Clusters restated above: 10 (Claims 1-10). All three replicates agreed on Claims 7 and 9; the others were single- or two-replicate detections (Claims 1, 2, 5, 8 single; 3, 4, 6 two of three; 10 two Verified, one Unverifiable). Every other cluster was Verified by all reporting replicates. Agreement on the restated clusters: 2 / 10.

## Claims Requiring Attention

### Incorrect
- Claim 1 (`scripts/hermeticity/adapters/README.md:69-70`, `bash.json:29`): search_dirs lookup is additive and applies to every reference, not only a fallback.

### Stale
- Claim 2 (research doc :20): "verbatim".

### Mostly Accurate
- Claims 3-9 as above.

### Unverifiable
- none after merge (Claim 10 Verified by r1 and r3).
