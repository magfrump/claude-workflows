Commit: dce0aea3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f...dce0aea3` plus its commit messages
**Checked:** 2026-12-06
**Commit:** dce0aea3
**Replication:** k=3
**Total claims checked:** 21
**Summary:** 15 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Merged most-severe-wins from the replicates `code-fact-check-report-final-r1-2026-12-06-removal-stale-comments.md`, `-final-r2-`, `-final-r3-` (same directory), each stamped `Commit: dce0aea3`. Evidence for each claim is the winning replicate's; the replicate reports carry the full quotes.

---

## Claim 1: "`scripts/lib/si-morning-summary.sh` consumed both as METRIC rows for script-evaluator precondition gating (decision 012)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_preaggregate_usage_log` and `_check_metric_logged` at `9c392ac1^` and the event names the hooks write; does not establish behaviour at commits between 2026-05-14 and 2026-12-06 beyond `git log -S`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Incorrect · r3=Verified
**Replicate annotations:** r2: "the removed consumer emitted METRIC rows only for events named `skill` or `workflow` ... so no METRIC row was ever produced from a completed event"; `via` was read as an INVOKE filter, not a METRIC row; `git log -S'skill_completed' -- scripts` returns no commit.

The removed library's jq block (`git show 9c392ac1^:scripts/lib/si-morning-summary.sh`, about line 1253) reads `(select((.event == "skill" or .event == "workflow") and (.duration_ms? // null) != null)`, while `hooks/log-usage-post.sh` writes those fields only on `skill_completed`/`agent_completed`. Pre-existing sentence (2026-06-24) that the branch rewrote and kept.

**Evidence:** `git show 9c392ac1^:scripts/lib/si-morning-summary.sh` lines 1244-1259, `hooks/log-usage-post.sh:52,66`

---

## Claim 2: "their `duration_ms`, `total_tokens` and `via` fields now have no reader, and `scripts/skill-usage-report.sh` still counts the events by name"; "retired at dc54a442 (2026-12-06)"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers readers in the repo outside `docs/` and `test/`; does not establish readers outside the repo.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

`scripts/skill-usage-report.sh:114-115` selects `.event`, `.name`, `.ts`, `.project` only; no other reader of the three fields.

**Evidence:** `scripts/skill-usage-report.sh:114-135`

---

## Claim 3: Research doc: "`bash.json` also said, in the present tense, that the 4d39475 suite 'sourced self-improvement.sh'"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:19`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old `_comment` text; does not establish anything about behaviour.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: the old text already said "sourced" (past tense); what was stale is that it named a deleted file without saying so.

**Evidence:** `git show 0853c71f:scripts/hermeticity/adapters/bash.json` line 24

---

## Claim 4: bash.json: "the suite sourced self-improvement.sh ..., which held the live `claude -p`" (pre-existing clause)

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the call 4d39475 diagnosed lived; does not establish anything the branch introduced.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: the call (`_compute_contrastive_pair`) was in `scripts/lib/si-morning-summary.sh`, which `self-improvement.sh` sourced; r1+p1: 4d39475 touched two suites, both sourced it ("the suite" is singular).

**Evidence:** `git grep -n '_compute_contrastive_pair()' 4d39475 -- scripts`, `git show --stat 4d39475`

---

## Claim 5: Research doc out-of-path item 3: pass 2 "reworded" pass 1's three CLAUDE.md additions

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:40`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit 36f4deee and `CLAUDE.md:10`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: commit 36f4deee added two clauses; pass 1's three are still in `CLAUDE.md:10`.

**Evidence:** `git show 36f4deee -- CLAUDE.md`, `CLAUDE.md:10`

---

## Claim 6: p1 fact-check report header "Total claims checked: 13" / "11 verified"

**Location:** `docs/reviews/code-fact-check-report-p1-2026-12-06-removal-stale-comments.md:8-9`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the report's section count.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: 15 claim sections, 13 Verified; header says 13 and 11.

**Evidence:** the p1 report's `## Claim` headings

---

## Claim 7: Commit 7542bc8f: "only their duration_ms, total_tokens and via fields lost their reader"

**Location:** `git log -1 --format=%B 7542bc8f`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the present state and the removed consumer; a commit message is history.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2: only `via` lost a reader; `duration_ms`/`total_tokens` on completed events were never read (see Claim 1).

**Evidence:** as Claim 1

---

## Claim 8: `search_dirs` lookup is additive and the only lookup resolving a variable-built path (README closure bullet, bash.json `_comment`, research doc A14, out-of-path item 1)

**Location:** `scripts/hermeticity/adapters/README.md:50-54`, `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `_resolve_basename_in_dirs` and `_shell_refs` in full, plus r1's probe with the real adapter config; does not establish the empty-basename skip (a token ending in `/`).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: probe resolved literal `source x.sh` to both `test/x.sh` and `scripts/x.sh`, and `$BATS_TEST_DIRNAME/../scripts/y.sh` only through step 2.

**Evidence:** `scripts/hermeticity-lint:561-602`

---

## Claim 9: One live `claude -p` in `test/skills/generate-reports.bash` (README, research doc A16)

**Location:** `scripts/hermeticity/adapters/README.md:69`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the generator only.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `test/skills/generate-reports.bash:227,286`

---

## Claim 10: FP-168 is the bare `! grep` pattern, FP-023 is `run !` without a version floor (bats comment, research doc A15, out-of-path item 2)

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/failure-patterns.md:165,310`

---

## Claims 11-21: remaining clusters

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md` and commit messages
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Verification section re-run (bats 52/52, lint exit 0, JSON parses) by all three replicates; line references (:569, :135, :139, :20-21, :117-124, log row 93, 10,764 / 11,010 counts) reproduced; "no behaviour change"; README "~line 69" reference; commit messages d2f4decc and dce0aea3; pass-1 rubric consistency with git.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** replicate reports, claim-by-claim

---

## Escalations

None. No replicate raised an escalation to a critic.

## Verdict stability

21 clusters. All three replicates agreed on 15. Disagreed on 6: Claim 1 (r1=Verified, r2=Incorrect, r3=Verified), Claim 3 (r1=Mostly accurate, r2/r3=Verified), Claim 4 (r3=Mostly accurate, r1/r2=Verified), Claim 5 (r1=Mostly accurate, r2/r3=Verified), Claim 6 (r2=Mostly accurate, r1/r3=Verified), Claim 7 (r2=Mostly accurate, r1/r3=Verified). Agreement rate 15/21 (71%). Every disagreement is a single replicate finding something the other two missed.
