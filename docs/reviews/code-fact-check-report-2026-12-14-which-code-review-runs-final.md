Commit: acf02de3

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD` on research/which-code-review-runs (final confirming pass)
**Checked:** 2026-12-14
**Total claims checked:** 5 clusters needing attention shown in full below; all other clusters Verified by every reporting replicate (31-34 claims per replicate)
**Summary:** 0 Incorrect, 0 Stale, 2 Mostly accurate, 3 Unverifiable; the rest Verified
**Commit:** acf02de3
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-2026-12-14-which-code-review-runs-final-r1.md`, `-r2.md` and `-r3.md` (all `Commit: acf02de3`). Clusters every replicate verdicted Verified are not restated here; the replicate reports carry them, including the per-run numbers, quoted strings, menu capture, binary strings, repo references, rubric header and commit-message counts.

---

## Claim 1: "The script is quoted as it ran."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60` (script at `:30-56`; also commit f37de4b8 Notes)
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** High
**Evidence:** The quoted usage comment lists `| baseline`; the saved `probes/probe.sh:2` does not. Every executable line is identical. `probe.sh` was modified at 17:28:44, after the typed, safemode-typed and skilltool runs and before the baseline run, so the first three runs used a version without the `baseline` case.
**Verification mode:** static
**Scope:** covers the text of the quoted script against the saved file; does not establish the exact earlier script text.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "the first three runs may have used an earlier version of the script, probably one without the `baseline` case"
**Legibility-target:** for-author

## Claim 2: "108,918 JSON characters" for the skilltool message

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:72`
**Type:** Quantitative
**Verdict:** Mostly accurate
**Confidence:** Medium
**Evidence:** The count depends on serialization: 108,917 (compact), 108,920 (`json.dumps` defaults), 108,949 (whole message); r1 reproduced 108,918 with `json.dumps` of the text block. "About 108.9k" is accurate under all of them.
**Verification mode:** executed
**Scope:** covers the size of the loaded skill message; the verdict does not depend on the exact figure.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none
**Legibility-target:** for-author

## Claim 3: "Each review pass ... loaded ... `Base directory for this skill: ...`" (also `:20`)

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`
**Type:** Factual
**Verdict:** Unverifiable
**Confidence:** Medium
**Evidence:** No committed artifact records a pass's Skill tool result; the pass-1 artifacts are in the harness skill's format, which is consistent with the claim.
**Verification mode:** static
**Scope:** does not establish what any pass loaded; needs the orchestrating session's tool results.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "the sentence also covers passes that had not yet run when it was committed" · r3: "f37de4b8 answers C1 by restating the claim, not by adding evidence"
**Legibility-target:** for-orchestrator-synthesis

## Claim 4: "Nothing was written into `~/.claude/` by hand."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Factual
**Verdict:** Unverifiable
**Confidence:** Medium
**Evidence:** The saved scripts write only to the output directory; confirming the claim needs a session transcript.
**Verification mode:** static
**Scope:** covers the saved scripts only.
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=— · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

## Claim 5: Commit f37de4b8 "address loop pass 1 findings ... C1"

**Location:** commit f37de4b8 subject
**Type:** Factual
**Verdict:** Unverifiable
**Confidence:** Medium
**Evidence:** C1 asked for confirmation from each pass's Skill tool result; the doc was reworded, with no new evidence committed.
**Verification mode:** static
**Scope:** same blocker as Claim 3.
**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=—
**Replicate annotations:** r2: "f37de4b8 makes an edit for every rubric row, though C1 was answered by rewording the assertion"
**Legibility-target:** for-orchestrator-synthesis

## Escalations

None. No replicate routed an escalation to a critic.

## Verdict stability

Attention clusters: 5. All reporting replicates agreed on 2 (Claims 1 and 3). Disagreements: Claim 2 (r1=Verified, r2/r3=Mostly accurate), Claim 5 (r1=Unverifiable, r2=Verified), Claim 4 (single-replicate detection). The remaining clusters were Verified by every replicate that surfaced them. Agreement on attention clusters: 2/5. Across all clusters it is roughly 29/32 (the replicates' claim splits differ slightly, so this figure is approximate).
