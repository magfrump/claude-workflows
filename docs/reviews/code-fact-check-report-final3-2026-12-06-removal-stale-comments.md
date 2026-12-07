Commit: 54e02917

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f...54e02917` plus its commit messages (review pass 3, final confirming pass)
**Checked:** 2026-12-06
**Commit:** 54e02917
**Replication:** k=3
**Total claims checked:** 10
**Summary:** 4 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Merged most-severe-wins from `code-fact-check-report-final3-r1-2026-12-06-removal-stale-comments.md`, `final3-r2-` and `final3-r3-` (same directory), each stamped `Commit: 54e02917`. Clusters where all three replicates returned Verified are summarized in Claim 10; the replicate reports hold their quotes.

---

## Claim 1: Gap #5 note: "`duration_ms`/`total_tokens` on the completion events now feed METRIC rows that `scripts/lib/si-morning-summary.sh` aggregated"

**Location:** `docs/spikes/invocation-logger-hook-point.md:57`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the removed library's METRIC filter and the hooks' event names; the line predates the branch (9c392ac1) but sits in its Paths and contradicts its corrected line 29.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: METRIC `select` matched only `skill`/`workflow` (`9c392ac1^:scripts/lib/si-morning-summary.sh:1253-1258`); completion events are `skill_completed`/`agent_completed` (`hooks/log-usage-post.sh:52,66`); line 20 rests on the same premise.

**Evidence:** `9c392ac1^:scripts/lib/si-morning-summary.sh:1253-1258`, `hooks/log-usage-post.sh:52,66`

---

## Claim 2: Research doc out-of-path item 1's reason: "Gate's own code, so not editable on a self-merge brief"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `GATE_CODE` in `scripts/lib/dev-cycle-read.sh:1063`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Verified · r3=Verified
**Replicate annotations:** r1: `scripts/hermeticity-lint` is not in `GATE_CODE`; it is off-limits only because it is outside the brief's Paths.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 3: Status note coherence: "Gaps #1, #2 and #5 ... are now implemented" beside "never read the completed events' fields"

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Coherence of the amended note.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: #5 was emitted but never wired end to end; the note should connect the two.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:29,57`

---

## Claim 4: "the METRIC rows below no longer have a reader"

**Location:** `docs/spikes/invocation-logger-hook-point.md:19-20`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Pre-existing line; covers its premise.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— 
**Replicate annotations:** r1: implies the rows once carried completion-event data; they never did. r2+r3 (in Claim 1's annotations): line 20 rests on the same premise.

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:19-20`

---

## Claim 5: Research doc item 3 quote "(lite-review.py does not pass it yet)"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:40`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `CLAUDE.md:10`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: CLAUDE.md reads "(`scripts/lite-review.py` does not pass it yet)"; the quote drops `scripts/` and backticks.

**Evidence:** `CLAUDE.md:10`

---

## Claim 6: Commit 7542bc8f: "only their duration_ms, total_tokens and via fields lost their reader"

**Location:** `git log -1 --format=%B 7542bc8f`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** History; already rubric row A8.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: only `via` lost a reader.

**Evidence:** as Claim 1

---

## Claim 7: Commit 54e02917: "bash.json names both suites 4d39475 fixed"

**Location:** `git log -1 --format=%B 54e02917`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** History.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2: bash.json says "its two suites"; it counts them but names neither.

**Evidence:** `scripts/hermeticity/adapters/bash.json:24`

---

## Claim 8: Rewritten spike sentence (line 29): the removed library read `via` to count invocations, looked for the metric fields only on `skill`/`workflow` events, retired at dc54a442; no script reads the fields now; `skill-usage-report.sh` counts the events by name

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Whole old functions at `9c392ac1^`, both hooks, every reader of the usage log in the repo.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: `hooks/log-usage-post.sh:13` still says consumers match by (name, project, branch); outside Paths.

**Evidence:** replicate reports

---

## Claim 9: `search_dirs` additive and the only variable-path lookup; one live `claude -p`; 4d39475 two suites via a sourced library; FP-168

**Location:** `scripts/hermeticity/adapters/README.md`, `scripts/hermeticity/adapters/bash.json:24`, `test/hermeticity-lint.bats:897`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Probes of `_resolve_basename_in_dirs` by all three replicates; `git grep` at 4d39475.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/hermeticity-lint:561-602`, `test/skills/generate-reports.bash:286`, `docs/failure-patterns.md:310`

---

## Claim 10: Remaining clusters

**Location:** research doc, rubric, merged pass-2 report, commits d2f4decc and dce0aea3
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** bats 52/52, lint exit 0, JSON parses (all three replicates at 54e02917); line references and counts (10,764 / 11,010; 36f4deee; 9c392ac1; dc54a442); rubric consistent with git; pass-2 merged report matches its replicates.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: the pass-2 merged report lacks a bare `Commit:` first line (it has the bold header field).

**Evidence:** replicate reports

---

## Escalations

None.

## Verdict stability

10 clusters. All three agreed on 5 (Claims 1, 6, 8, 9, 10). Disagreed on 5: Claim 2 (r1 only), Claim 3 (r3 only), Claim 4 (r1 only), Claim 5 (r1 only), Claim 7 (r1+r2). Agreement 5/10 (50%); each disagreement is a replicate finding a detail the others did not raise.
