Commit: d2f4decc
Fact-check runs: 1

# Code Review Rubric

**Scope:** docs/removal-stale-comments (full branch, 0853c71f...d2f4decc, 5 files) | **Reviewed:** 2026-12-06 | **Status: 🟡 PASSES WITH NOTES** — 0 red, 2 amber fixed at 7542bc8f; loop pass 1 of the review-fix loop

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
| `search_dirs` basename search is additive, run for every reference after the relative lookup | ✅ Confirmed | `scripts/hermeticity-lint` `_resolve_basename_in_dirs`: "# (2) basename, in the search dirs" runs outside the `if re.fullmatch` of step (1) | code-fact-check Claims 2, 10, 12b | for-orchestrator-synthesis |
| FP-168 is the bare `! grep` pattern | ✅ Confirmed | `docs/failure-patterns.md:310` "symptom:bare-bang-grep-cannot-fail-a-bats-test" | code-fact-check Claims 3, 13 | for-orchestrator-synthesis |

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
