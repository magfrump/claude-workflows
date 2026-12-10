Commit: 1375ffa9

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff f54fe7db..1375ffa9` (branch `test/q429-flake-git-config-gaps`, full branch), its commit messages and the research doc's claims about the code
**Checked:** 2026-12-10
**Total claims checked:** 31 clusters (replicates checked 29, 28 and 29 claims)
**Summary:** 23 verified, 5 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable
**Commit:** 1375ffa9
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-final-r1-…`, `-r2-…` and `-r3-…` (same stem). Verified clusters are listed in the replicate reports; this merge carries every non-Verified cluster in full and the Verified clusters by reference.

## Claim 1: "The existing hostile-caller cases used a refusing hook, which shows only as a failed inner case"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:76`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Evidence:** The refusing hook also logs (`test/hooks/hermetic-git.bats:51`), and `caller_untouched` checks the log (`:89`). The doc's conclusion (a hook that exits 0 needs a marker) still holds.
**Replicate verdicts:** r1=Incorrect · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r1: "does not affect the new case, whose own comment states it correctly with 'also'"
**Scope:** Covers how the hostile-caller cases observe the hook; doc-only.
**Legibility-target:** for-author

## Claim 2: `test/hooks/hermetic-git.bash:40` holds `GIT_CONFIG_NOSYSTEM=1`

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:83`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Evidence:** The export is at `:42`; `:40` is a shellcheck directive.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none
**Scope:** Line reference only.
**Legibility-target:** for-author

## Claim 3: the 2026-12-06 and 2026-12-09 health-check failures were in "the in-place docs/ case and the in-place W case"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:57`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Evidence:** Both records (`index`, `gitfile`) are kinds of the in-place W case (`test/scripts/board.bats:606-623`); nothing records the docs/ case failing.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** r2: "does not establish that the recorded failures had the clock-step cause"
**Scope:** Which case the cycle records name.
**Legibility-target:** for-author

## Claim 4: "the three board.bats lines were the only `ls -lR` comparisons under `test/`"

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:66`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Evidence:** Six lines in three pairs; `test/scripts/live-verify-trailer-scan.bats:283-285` compares `ls -lAR --time-style=full-iso` listings, already clock-safe.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r3: "literally true; live-verify-trailer-scan.bats:283 uses a full time style"
**Scope:** The literal pattern across test/.
**Legibility-target:** for-author

## Claim 5: commit d60148b1's ls rule ("HH:MM only for an mtime not in the future")

**Location:** commit d60148b1 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Evidence:** GNU ls 9.1 also prints the year for an mtime older than six months. The test comment and research doc state both since 1375ffa9.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none
**Scope:** An immutable commit message.
**Legibility-target:** for-author

## Claim 6: commit c1bedf38's "runs on an unpinned commit (control)"

**Location:** commit c1bedf38 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Evidence:** The control replaces only the pin's global config (`test/hooks/hermetic-git.bats:150-155`); the test comment says so since 1375ffa9.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Scope:** An immutable commit message.
**Legibility-target:** for-author

## Claim 7: the run tallies (3 of 150 alone, 0 of 60 under load, 0 after the fix) and the captured clock step

**Location:** `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:20-63`; commit d60148b1
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Evidence:** Past runs; the mechanism reproduced in all three replicates (a clock step of 0.54 s in a 15 s sample; a future mtime lists with the year).
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "the numbers in the doc agree with each other"
**Scope:** Run records.
**Legibility-target:** for-orchestrator-synthesis

## Claim 8: the board.bats comment's "13:17" example

**Location:** `test/scripts/board.bats:449-450`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Evidence:** The research doc quotes a 13:22 failure; the 13:17 one (an earlier probe run) is not quoted. Illustration only.
**Replicate verdicts:** r1=Verified (compound) · r2=Unverifiable · r3=Verified (compound)
**Replicate annotations:** none
**Scope:** An example in a comment.
**Legibility-target:** for-orchestrator-synthesis

## Escalations

- `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md:97`: `PLACEHOLDER_CHECKS` unfilled (r1, r2; addressee orchestrator).

## Verdict stability

31 clusters; 25 agreed across reporting replicates. Disagreed: Claim 1 (r1=Incorrect, r2/r3=Verified compound), Claim 4 (r2=Mostly accurate, r3=Verified), Claim 8 (r2=Unverifiable, r1/r3=Verified), plus three single-replicate detections (Claims 3, 6 and one Verified cluster). Agreement rate 25/31 = 81%.
