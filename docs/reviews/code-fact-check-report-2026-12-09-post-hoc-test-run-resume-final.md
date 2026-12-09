Commit: f70d17e1

# Code Fact-Check Report

**Repository:** claude-workflows (branch review/post-hoc-test-run-resume)
**Scope:** `git diff main...HEAD` (docs only): the research doc, the A11 change in the 2026-12-08 rubric, the 2026-12-09 rubric, and the bodies of 8289e352 and f70d17e1. The `*-p1.md` reports are sources, not verdicted.
**Checked:** 2026-12-09
**Total claims checked:** 3 clusters needing attention, plus the Verified clusters summarised below (replicates checked 57, 34 and 52 claims)
**Summary:** merged most-severe-wins: 3 Mostly accurate, 0 Incorrect, 0 Stale, 0 Unverifiable; every other cluster Verified by all replicates that raised it
**Commit:** f70d17e1
**Replication:** k=3

Replicate reports: `code-fact-check-report-2026-12-09-post-hoc-test-run-resume-final-r1.md`, `-r2.md`, `-r3.md` (all `Commit: f70d17e1`). This merged report carries the clusters whose verdict is not Verified in full; the Verified clusters are listed in one section, with their replicate claim numbers, for audit.

## Claim 1: "Fact-check k=1 (33 claims: 30 Verified, ...; 1 Mostly accurate; 2 Unverifiable, both host results)" (research doc) and "k=1 fact-check (33 claims, 0 Incorrect)" (f70d17e1 body)

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:56`; commit f70d17e1 body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "the pass-1 report's body holds 35 verdict sections (13a-c, 27a-b split): 32 Verified, 1 Mostly accurate, 2 Unverifiable; 33/30 copies its header" · r2: "resembles the count-copy entries in hallucination-patterns.md"
**Scope:** Covers the counts against the pass-1 report's sections; "0 Incorrect", the one Mostly accurate (13a) and the two host-result Unverifiables hold.

The pass-1 report's header reads "Total claims checked: 33" and "30 verified" (`code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:8-9`) while its sections number 35. Record and doc only.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md:8-9`, its `## Claim` sections

## Claim 2: "[escaping] ... renders the same in GitHub Markdown"

**Location:** `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:52`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "GFM turns `\|` into `|` even inside a code span, so the cell shows `|| true`; but the unescaped row split there, so it does not render the same as before; say 'renders as `|| true`'" · r1+r3: "rests on the GFM table spec; no renderer run (no network, none installed)"
**Scope:** GFM spec reading only.

Doc only.

**Evidence:** GFM spec, tables extension (escaped pipes in cells)

## Claim 3: "`log-format.sh`, `md-utils.sh` and `skill-paths.sh` already have the same mismatch" (rubric A2) / "Three other libraries already share the mismatch" (research doc)

**Location:** `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md:23`; `docs/working/research-2026-12-09-post-hoc-review-test-run-resume.md:61`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r3: "`scripts/lib/preflight.sh` has the same mismatch (only `scripts/skill-usage-report.sh:17` sources it), so at least four; the four `board-*` libraries are reached only from `scripts/board.sh`, which GATE_CODE's script list does not name: eight if board.sh is not gate code" · r1: "the three named are referenced by no gate script"
**Scope:** Covers who sources each `scripts/lib/` file; does not decide whether `board.sh` is gate code.

The three named hold; the count is a lower bound. Doc only.

**Evidence:** `scripts/skill-usage-report.sh:17` `source "$SCRIPT_DIR/lib/preflight.sh"`

## Verified clusters

All replicates that raised them verdicted Verified: every file:line of the research doc's rubric-row table (R1-R4, A1-A24; r1 Claims 1-28, r2 Claims 6-24, r3 Claims 1-30); the merged files unchanged since the merge (executed by all three); the A11 fix (`rubric_parse` executed on main's and HEAD's copies by all three: 11 to 9 cells, only the escape and the correction line changed); the test claim (re-run by all three: exit 0, 1..48, 0 not ok); the new rubric's locations and descriptions (GATE_CODE `:1063`, `FLOOR_WHY=gate` `:1095`, `cycle-2026-12-09.md:9`, 453 to 538 lines, banners, `test-run-report.sh:31`, `bats-exec-suite:250`, Confirmed Good evidence, endorsement counts); FP-102 unrelated; 8289e352's body; the rest of f70d17e1's body.

**Replicate annotations (union, on Verified claims):** r1+r2+r3: "`rg 'About 5'` is case-sensitive; `scripts/run-tests.sh:69` still says the runner's own `bats --count` 'adds about 5 s to a full run'; it predates the merge and is not what A8 named, so A8's row holds."

## Escalations

None. No replicate escalated; the three attention items are record and doc wording.

## Verdict stability

Clusters needing attention: 3. All three replicates agreed on Claim 1 (Mostly accurate); Claim 2 split r1=Verified, r2=Mostly accurate, r3=Verified; Claim 3 split r1=Verified, r2=Verified, r3=Mostly accurate. Verified clusters: unanimous where raised. Agreement on attention clusters: 1/3; across all clusters, the two splits are the only disagreements.
