Commit: 54e02917
Loop closed at 54e02917
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** docs/removal-stale-comments (full branch, 0853c71f...54e02917) | **Reviewed:** 2026-12-06 | **Status: 🟡 CONDITIONAL PASS** — 0 red; every amber fixed or acknowledged. Pass 1 (loop, k=1): A1-A2. Pass 2 (confirming, k=3): A3-A8. Pass 3 (confirming, k=3, the loop's cap): A9-A14, fixed at 0e7ffd5c after the pass, doc-only and not re-reviewed. Single-sample review; absence of findings is not an attestation.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or author note.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Spike doc's new sentence "the events now have no reader" is wrong: `scripts/skill-usage-report.sh:114-115` still counts every event by `.event`/`.name`; only the `duration_ms`/`total_tokens`/`via` fields lost their reader | Docs | Incorrect (high) | code-fact-check Claim 1b | for-author | — | ✅ Fixed at 7542bc8f | Narrowed to the fields; names the remaining reader. |
| A2 | Research doc's "the branch deleted 10,764" counts deleted files only; the removal commit 9c392ac1 deleted 11,010 lines | Docs | Mostly accurate | code-fact-check Claim 8 | for-author | — | ✅ Fixed at 7542bc8f | Both figures stated with their measures. |
| A3 | Spike doc: `si-morning-summary.sh` "consumed both as METRIC rows" is wrong: its METRIC filter matched only `skill`/`workflow` events, and `duration_ms`/`total_tokens` are written only on `skill_completed`/`agent_completed`; `via` was read as an invocation filter (pre-existing mechanism, sentence rewritten by this branch) | Docs | Incorrect (high) | code-fact-check final r2 (Claim 1 merged) | for-author | — | ✅ Fixed at 54e02917 | Reworded to what the removed code did. |
| A4 | bash.json `_comment`: "the suite ... self-improvement.sh, which held the live `claude -p`": 4d39475 fixed two suites, and the call was in the library the script sourced | Docs | Mostly accurate | code-fact-check final r3, r1 (Claim 4 merged) | for-author | — | ✅ Fixed at 54e02917 | "its two suites ... reached the live `claude -p` through a library it sourced". |
| A5 | Research doc: bash.json "in the present tense" is wrong (it said "sourced"); stale part was naming a deleted file | Docs | Mostly accurate | code-fact-check final r1 (Claim 3 merged) | for-author | — | ✅ Fixed at 54e02917 | Reworded. |
| A6 | Research doc out-of-path item 3: pass 2 "reworded" the CLAUDE.md clauses; commit 36f4deee added two clauses | Docs | Mostly accurate | code-fact-check final r1 (Claim 5 merged) | for-author | — | ✅ Fixed at 54e02917 | Reworded. |
| A7 | p1 fact-check report header says 13 claims, 11 verified; body has 15 sections, 13 Verified | Docs (review record) | Mostly accurate | code-fact-check final r2 (Claim 6 merged) | for-author | — | Acknowledged | The p1 report is a subagent's record of pass 1; left as written so it stays the record, and corrected here. It feeds no gate. Revisit trigger: if any script or tally starts reading a fact-check report's header counts. |
| A8 | Commit 7542bc8f says the three fields "lost their reader"; only `via` did (see A3) | Docs (commit message) | Mostly accurate | code-fact-check final r2 (Claim 7 merged) | for-author | — | Acknowledged | A commit message is history and is not rewritten (no history rewrite on this branch); the spike doc now carries the corrected statement. Revisit trigger: if this branch's history is ever rewritten, reword the message. |
| A9 | Spike doc gap #5 note (line 57) still says completion-event `duration_ms`/`total_tokens` "feed METRIC rows" the removed library aggregated; contradicts the corrected line 29 (pre-existing line, in Paths) | Docs | Incorrect (high) | code-fact-check pass 3, r1+r2+r3 (Claim 1) | for-author | — | ✅ Fixed at 0e7ffd5c | Post-cap fix with the replicates' wording; doc-only, not re-reviewed. |
| A10 | Spike doc status note says gaps #1, #2, #5 "implemented" beside "never read" without connecting them | Docs | Mostly accurate | code-fact-check pass 3, r3 (Claim 3) | for-author | — | ✅ Fixed at 0e7ffd5c | "implemented on the emitting side"; post-cap, not re-reviewed. |
| A11 | Spike doc line 20: "the METRIC rows below no longer have a reader" implies they once carried completion data | Docs | Mostly accurate | code-fact-check pass 3, r1 (Claim 4) | for-author | — | ✅ Fixed at 0e7ffd5c | Post-cap, not re-reviewed. |
| A12 | Research doc out-of-path item 1 calls `scripts/hermeticity-lint` gate code; it is not in `GATE_CODE`, only outside Paths | Docs | Incorrect (medium) | code-fact-check pass 3, r1 (Claim 2) | for-author | — | ✅ Fixed at 0e7ffd5c | Post-cap, not re-reviewed. |
| A13 | Research doc item 3 quote drops `scripts/` from CLAUDE.md's clause | Docs | Mostly accurate | code-fact-check pass 3, r1 (Claim 5) | for-author | — | ✅ Fixed at 0e7ffd5c | Post-cap, not re-reviewed. |
| A14 | Commit 54e02917 says bash.json "names" both suites; it counts them | Docs (commit message) | Mostly accurate | code-fact-check pass 3, r1+r2 (Claim 7) | for-author | — | Acknowledged | Revisit trigger: if this branch's history is ever rewritten, reword the message; it is not rewritten here, and bash.json's own text is accurate. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|

None.

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| `search_dirs` basename search is additive, run for every reference after the relative lookup | ✅ Confirmed | `scripts/hermeticity-lint` `_resolve_basename_in_dirs`: "# (2) basename, in the search dirs" runs outside the `if re.fullmatch` of step (1) | code-fact-check Claims 2, 10, 12b (p1); Claim 8 (final, executed probe) | for-orchestrator-synthesis |
| FP-168 is the bare `! grep` pattern | ✅ Confirmed | `docs/failure-patterns.md:310` "symptom:bare-bang-grep-cannot-fail-a-bats-test" | code-fact-check Claims 3, 13 | for-orchestrator-synthesis |
| Behaviour unchanged: `bats test/hermeticity-lint.bats` 52/52, `scripts/hermeticity-lint --root .` exit 0, `bash.json` parses | ✅ Confirmed | executed by all three final replicates at dce0aea3 | code-fact-check final Claims 11-21 | for-orchestrator-synthesis |

---

## ⏭️ Skipped Core Critics

Core critics downgraded by the Stage 1.5 critic gate (diff-shape skip and/or absence of
corroborating fact-check evidence). This section makes coverage limits auditable across runs.

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | Diff is copy-only; no string in an HTML, SQL, shell, regex, auth, error-message or URL context changed | `git diff --stat`: Markdown, one bats comment line, one JSON `_comment` value |
| performance-reviewer | Diff is copy-only with no logic changes | same |
| api-consistency-reviewer | No public surface touched: `bash.json` keys unchanged, only its `_comment` string | `git diff -- scripts/hermeticity/adapters/bash.json` changes one `_comment` line |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry an author note. 🟢 items are optional.
