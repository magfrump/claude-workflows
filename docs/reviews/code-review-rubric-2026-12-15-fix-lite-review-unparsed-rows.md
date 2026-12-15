Commit: 98e34605
Loop-pass short-circuit: used at ac28c9f9
Fact-check runs: 1, 1

# Code Review Rubric

**Scope:** `fix/lite-review-unparsed-rows`, full branch `main...HEAD` (no prior rubric for this branch; delivery mode self-read) | **Reviewed:** 2026-12-15 | **Status: 🔴 DOES NOT PASS** — 1 red item(s) unresolved

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `unparsed_rows` treats "FINDING_RE matches" as "was kept": when at least one row parses, a valid row between the first FINDINGS mention (e.g. `**FINDINGS:**`) and the `FINDINGS:` line that opens the parsed block is neither kept nor counted, so it is dropped in silence (executed end to end: `1 finding(s)`, `n_unparsed 0`). The docstring calls the dropped set exact. | Correctness | Incorrect (high confidence), behavioral | Fact-check (claim 15b) | `scripts/lite-review.py:199` | for-author | — | Fixed (98e34605) |

---

## 🟡 Must Address

Not collected: this loop pass short-circuited on R1 (amber is gathered on the final pass).

---

## 🟢 Consider

Not collected on a short-circuited pass.

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/six-still-true-rows` / 2026-11-20 | `scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id; `--model` passed unvalidated | 🟡 Must-Address → Won't-Fix | convention split; the pin keeps fix-drift results reproducible; a bad id fails loud through the envelope | Inherited — not re-flagged (this branch leaves `DEFAULT_MODEL` alone; Q-470 owns it). |

---

## ✅ Confirmed Good

Not collected on a short-circuited pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | loop-pass short-circuit (behavioral red confirmed) | fact-check claim 15b, Incorrect high confidence |
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) | fact-check claim 15b, Incorrect high confidence |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) | fact-check claim 15b, Incorrect high confidence |

## 🧩 Composition check

No multi-source co-located clusters qualified.
