Commit: 5fcfed94
Fact-check runs: 1

# Code Review Rubric

**Scope:** docs/sub-agent-push-back, main...5fcfed94 (the whole branch) | **Reviewed:** 2026-12-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 of at most 3 (`--loop-pass`). Its amber findings are fixed in the commit that adds this file, so another pass follows. Every agent followed its installed skill file. The shared review text went to each agent as one file to read, not pasted into each prompt.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The list of files that hold a prompt template leaves out `guides/parallel-sessions.md`, so its count of 15 is one short (research doc, "Which prompt templates would need the line"; commit 5fcfed94's message repeats it) | Accuracy | Incorrect (medium) | Fact-check 9a, 15b | for-author | — | Fixed | In the commit that adds this file; its message gives the right count, 16 |
| A2 | The research doc says most of the other template files cite `patterns/orchestrated-review.md`; six of them do | Accuracy | Incorrect (high), doc only | Fact-check 9c | for-author | — | Fixed | Same commit; the six are named |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The research doc's 118 briefs are those dated December, not those closed in December | Fact-check 4 | Mostly Accurate | for-author | — | Fixed |
| C2 | FP-226 fits none of the topics the research doc gives for the other grep hits | Fact-check 7b | Mostly Accurate | for-author | — | Fixed |
| C3 | The research doc's quotation of the draft drops "with your evidence" | Fact-check 8 | Mostly Accurate | for-author | — | Fixed |
| C4 | If the line is later added to `patterns/orchestrated-review.md`, "in place of the answer" could be read as replacing the Goal-Alignment Note too | api-consistency-reviewer, closing note | Informational | for-author | — | Fixed: noted in the research doc, "For the dev cycle" |

C1 to C3 concern only the loop's own research doc and change nothing a reader would do, so they are green whatever their mapped tier.

---

## ↩️ Considered Overrides

Scan: pre-filter, 207 of 1189 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The heading, list, checklist, closing sentence and index line agree on six elements | ✅ Confirmed | `guides/sub-agent-briefing.md:109` — "If any of the first six are missing"; fact-check 12, 13 | Fact-check | for-orchestrator-synthesis |
| The paste line and the worked example's paragraph say the same five things | ✅ Confirmed | `guides/sub-agent-briefing.md:18` — "do the sound part and name the rest"; fact-check 14 | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | Prose guidance only; no fact-check claims or diff content in its domain | The diff outside `docs/` is `guides/README.md` and `guides/sub-agent-briefing.md` |
| performance-reviewer | Prose guidance only; no fact-check claims or diff content in its domain | Same |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
