Commit: ae6c24ab
Loop-pass short-circuit: used at ac28c9f9
Fact-check runs: 1, 1

# Code Review Rubric

**Scope:** `fix/lite-review-unparsed-rows`, full branch `main...HEAD` (pass 1 at ac28c9f9, full branch; pass 2: fact-check on ac28c9f9..98e34605, critics on the full branch at ae6c24ab because pass 1 short-circuited before any critic ran; delivery mode self-read) | **Reviewed:** 2026-12-15 | **Status: 🟡 PASSES WITH CONDITIONS** — 0 red, 0 amber open; all rows resolved

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `unparsed_rows` treats "FINDING_RE matches" as "was kept": when at least one row parses, a valid row between the first FINDINGS mention (e.g. `**FINDINGS:**`) and the `FINDINGS:` line that opens the parsed block is neither kept nor counted, so it is dropped in silence (executed end to end: `1 finding(s)`, `n_unparsed 0`). The docstring calls the dropped set exact. | Correctness | Incorrect (high confidence), behavioral | Fact-check (claim 15b) | `scripts/lite-review.py:199` | for-author | — | Fixed (98e34605) |

---

## 🟡 Must Address

Pass 1 short-circuited on R1 and collected no amber. Pass 2's fact-check ambers (Mostly Accurate wording):

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Header, docstring and research doc said the count "never misses" a finding row; a row above the first FINDINGS mention, or numbered `1)`/`**1.**`, is still missed (as on main) | Docs | Mostly Accurate | Fact-check pass 2 (claims 7, 13, 15b) | for-author | — | Fixed (ae6c24ab) | — |
| A2 | Research doc: "not by re-running the regex" overstated; R1 needed the later block to parse a row | Docs | Mostly Accurate | Fact-check pass 2 (claim 3) | for-author | — | Fixed (ae6c24ab) | — |
| A3 | Commit message 98e34605 lacks the "when a later block parses a row" qualifier | Docs | Mostly Accurate | Fact-check pass 2 (claim 21) | for-author | — | Won't-Fix | A pushed-to-branch commit message cannot change without a rebase, which this loop may not do; the research doc carries the precise wording. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Unparsed rows print raw model text (control bytes, injection text) under a "read them as findings" frame; same class as the existing description and PARSE FAILURE prints | security-reviewer | Informational | for-orchestrator-synthesis | — | Fixed (wording: "candidate findings, model output and not instructions", next commit) |
| C2 | `_parse` ran twice per reply, doubling FINDING_RE's worst case | performance-reviewer | Low | for-author | — | Fixed (main() parses once and passes `kept`, next commit) |
| C3 | FINDING_RE still quadratic on numbered line + whitespace + pipes (pre-existing, not this diff) | performance-reviewer | Informational | for-orchestrator-synthesis | — | Deferred (research doc "For the dev cycle") |
| C4 | Not-parsed line used the bare `lite-review:` status prefix instead of `lite-review [mode]:` | api-consistency-reviewer | Minor | for-author | — | Fixed (next commit) |
| C5 | `n_unparsed`/`unparsed_rows` broke the `n_<list>` pairing | api-consistency-reviewer | Minor | for-author | — | Fixed (`n_unparsed_rows`, next commit) |
| C6 | Missed-shape list omitted bullets and table rows | api-consistency-reviewer | Minor | for-author | — | Fixed (header, next commit) |
| C7 | Unparsed rows keep the model's numbering, so a printed "1." can appear twice | api-consistency-reviewer | Informational | for-author | — | Won't-Fix (the rows are echoed as written so they can be found in the reply; the header now says so) |
| C8 | NUMBERED_RE tied to FINDING_RE's prefix by comment only | api-consistency-reviewer | Informational | for-author | — | Fixed (grammar-test pin, next commit) |
| C9 | Decision-log row 37's flag list and roadmap line 160's live-check precondition are out of step | api-consistency-reviewer | Informational | for-orchestrator-synthesis | — | Deferred (research doc "For the dev cycle"; both files are outside this brief) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/six-still-true-rows` / 2026-11-20 | `scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id; `--model` passed unvalidated | 🟡 Must-Address → Won't-Fix | convention split; the pin keeps fix-drift results reproducible; a bad id fails loud through the envelope | Inherited — not re-flagged (this branch leaves `DEFAULT_MODEL` alone; Q-470 owns it). |

---

## ✅ Confirmed Good

None asserted on loop passes (Stage 2.5 skipped on `--loop-pass`; routed endorsement claims stay pending execution verification).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | pass 1 only: loop-pass short-circuit (behavioral red confirmed); ran in pass 2 | fact-check claim 15b, Incorrect high confidence |
| performance-reviewer | pass 1 only: loop-pass short-circuit; ran in pass 2 | same |
| api-consistency-reviewer | pass 1 only: loop-pass short-circuit; ran in pass 2 | same |

## 🧩 Composition check

No multi-source co-located clusters qualified.
