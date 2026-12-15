Commit: 885297cd

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD` on research/which-code-review-runs (final confirming pass, iteration 3)
**Checked:** 2026-12-14
**Total claims checked:** 8 clusters needing attention shown in full below; all other clusters Verified by every reporting replicate (35-36 claims per replicate)
**Summary:** 0 Incorrect, 0 Stale, 4 Mostly accurate, 4 Unverifiable; the rest Verified
**Commit:** 885297cd
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-2026-12-14-which-code-review-runs-final2-r1.md`, `-r2.md` and `-r3.md` (all `Commit: 885297cd`). Clusters every replicate verdicted Verified are not restated here.

---

## Claim 1: "The script is quoted as it ran, except that the `baseline` mode and its mention in the usage comment were added after the typed, safemode-typed and skilltool runs"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:60` (quoted comment at `:32`)
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** High
**Evidence:** The saved `probes/probe.sh` (modified 17:28:44.98, just before the baseline run at 17:28:45.03) has the `baseline` case, but its usage comment reads `(MODE: typed | skilltool | safemode-typed)`. The `| baseline` in the quoted comment exists only in the doc. The timing of the `baseline` case is supported.
**Verification mode:** executed
**Scope:** covers the quoted script against the saved file and file times; cannot establish the overwritten earlier version's other lines.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Whether those three runs' other lines were identical can't be checked, because that version of the script was overwritten."
**Legibility-target:** for-author

## Claim 2: "about 108.9k JSON characters"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:72`
**Type:** Quantitative
**Verdict:** Mostly accurate
**Confidence:** Medium
**Evidence:** 108,920 (`json.dumps` defaults, non-ASCII escaped) and 108,949 (whole message) support it; the saved line holds 106,717 raw characters, the message about 106.5k.
**Verification mode:** executed
**Scope:** size of the loaded skill message; the verdict does not depend on it.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "only true when non-ASCII characters are escaped on re-encoding"
**Legibility-target:** for-author

## Claim 3: "This repo has no `.claude/skills/` or `.claude/commands/` today"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:13`
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** Medium
**Evidence:** True of tracked files and the worktree; `/workspace` (parent of every worktree) has an empty, gitignored `.claude/commands/`. Empty, so the conclusion holds.
**Verification mode:** executed
**Scope:** directory contents at review time.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

## Claim 4: Commits f37de4b8 and 885297cd say they address C1 and A8

**Location:** commits f37de4b8, 885297cd
**Type:** Factual
**Verdict:** Mostly accurate
**Confidence:** Medium
**Evidence:** f37de4b8 reworded the C1 passage (the rubric carries C1 forward as C8); 885297cd leaves the Claim 1 residue of A8. Rubric rows A8, A9, C7, C8 still read Open at HEAD, and C2/C3 read Fixed though the script was annotated, not changed.
**Verification mode:** static
**Scope:** commit messages and rubric status cells.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: rubric C2/C3 "Fixed" though only annotated
**Legibility-target:** for-author

## Claim 5: Each review pass loaded the harness skill

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:109`, `:20`
**Type:** Factual
**Verdict:** Unverifiable
**Confidence:** Medium
**Evidence:** Rests on the orchestrating session's Skill tool results, which no file records; the doc now says so.
**Verification mode:** static
**Scope:** no artifact records the loaded text.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

## Claim 6: "Nothing was written into `~/.claude/` by hand."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:28`
**Type:** Factual
**Verdict:** Unverifiable
**Confidence:** Medium
**Evidence:** Only a session transcript could show it.
**Verification mode:** static
**Scope:** saved scripts only.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

## Claim 7: "An agent cannot type a slash command. It invokes the Skill tool, which is path (a)."

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md:20`
**Type:** Factual
**Verdict:** Unverifiable
**Confidence:** Low
**Evidence:** Only a live session could show it; the row's conclusion holds either way, since paths (a) and (b) both reach the harness skill.
**Verification mode:** static
**Scope:** none.
**Replicate verdicts:** r1=— · r2=— · r3=Unverifiable · single-replicate detection
**Replicate annotations:** r3: "pr-prep.md :265-267 is a third `/code-review` mention the doc doesn't cite"; "one of the typed run's fake tool calls is a Read, not Bash"
**Legibility-target:** for-orchestrator-synthesis

## Claim 8: Typed run "wrote fake Bash calls as text"

**Location:** `docs/working/research-2026-12-15-which-code-review-runs.md` (side observations paragraph)
**Type:** Factual
**Verdict:** Verified
**Confidence:** High
**Evidence:** Three fake Bash calls and one fake Read call; "fake Bash calls" is incomplete, not wrong.
**Verification mode:** executed
**Scope:** typed.jsonl assistant text.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "one of the fake tool calls is a Read"
**Legibility-target:** for-orchestrator-synthesis

## Escalations

None. No replicate routed an escalation to a critic.

## Verdict stability

Attention clusters: 8. All reporting replicates agreed on 4 (Claims 1, 5, 6, 8). Disagreements: Claim 2 (r1=Mostly accurate, r2/r3=Verified), Claim 3 (r2=Mostly accurate, r1/r3=Verified), Claim 4 (r1=Verified, r2/r3=Mostly accurate), Claim 7 (single-replicate detection). Across all clusters agreement is roughly 32/35 (approximate, since the replicates split claims slightly differently).
