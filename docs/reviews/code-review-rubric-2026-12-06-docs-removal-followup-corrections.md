Commit: 3d202192
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** `docs/removal-followup-corrections`, full branch `680e0daa..3d202192` (pass 3, the loop's cap: full confirming pass without `--loop-pass`, k=3; pass 2 `..11645436` k=3; pass 1 `..7c02808e`, `--loop-pass`, k=1) | **Reviewed:** 2026-12-06 | **Status: 🟡 PASSES WITH ITEMS** — 0 red, 7 amber, all wording in docs or a docstring, each fixed after the pass that found it; A6 and A7 were fixed after pass 3 and not re-reviewed (cap reached). Single-sample review; absence of findings is not an attestation.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Research doc said the hook-comment edit passes `hooks/live-verify-gate.sh` by its comment-only narrowing; the gate only matches `devcontainer-config/` paths (`hooks/live-verify-gate.sh:116`, `:124`, exit at `:128`), so the narrowing is never reached for this hook | Docs | Incorrect (high) on a doc only | Fact-check claim 7 | for-author | — | Fixed | Reason rewritten in `docs/working/research-2026-12-06-removal-followup-corrections.md` Design choices |
| A2 | Research doc's `git grep skill_completed` result omitted 29 `docs/reviews/` hits (reports, no code) | Docs | Mostly Accurate | Fact-check claim 6 | for-author | — | Fixed | Exclusion of `docs/reviews/` stated |
| A3 | Research doc said the lint docstring used the source list's exact wording; the continuation line was also reworded | Docs | Mostly Accurate | Fact-check claim 8 | for-author | — | Fixed | Note now names the extra reword |
| A4 | Pass 2: research doc said "no `continue` between" lookups (1) and (2); `scripts/hermeticity-lint:596-597` skips (2) for an empty basename | Docs | Mostly Accurate | Fact-check pass 2, claim 1 (r1, r2) | for-author | — | Fixed | Reworded to "every token with a non-empty basename" |
| A5 | Pass 2: research doc said the merge carries "the unit's four docs commits"; it carries eight commits after 9c392ac1 | Docs | Mostly Accurate | Fact-check pass 2, claim 2 (r2) | for-author | — | Fixed | Reworded to name the eight commits, three of which delete lines |
| A6 | Pass 3: research doc said three of the eight commits delete lines; four do (22134b18's four deletions are in a rubric the branch itself added) | Docs | Incorrect (high) on a doc only | Fact-check pass 3, claim 1 (r2; r1, r3 Mostly Accurate) | for-author | — | Fixed | Now "three of which delete lines that were on main (a fourth, 22134b18, deletes only lines the branch itself added)"; fixed after pass 3, not re-reviewed (cap) |
| A7 | Pass 3: lint docstring said (2) runs "for every reference"; `scripts/hermeticity-lint:596-597` skips an empty basename | Docs | Mostly Accurate | Fact-check pass 3, claim 2 (r3) | for-author | — | Fixed | Docstring now "for every reference with a non-empty basename"; fixed after pass 3, not re-reviewed (cap); docstring only, bats and lint re-run green |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Correction notes in the removal research doc called 36f4deee "review pass 2"; it is the commit that addressed pass 2 (the review itself is dd782693) | Fact-check claim 4 annotation | Low | for-author | — | Fixed |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `review/q085` / 2026-09-28 | Decision log row 61 not pointing at row 62 (`docs/decisions/log.md:84`) | 🟢 Consider → Won't-Fix | "Log rows record the state when they were written … Rewriting a settled row would blur what was decided when." | Departed from on purpose: the brief (acceptance item 4) asks for row 93's estimate to be replaced, and the edit says inline that the row was corrected and when, so what was decided when stays readable. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Row 93's counts | ✅ Confirmed | `git diff --shortstat 9c392ac1^ 9c392ac1` → 11010 deletions; `git show --numstat --format= --diff-filter=D 9c392ac1` summed → 10764 over 33 files (executed) | Fact-check claim 3 | for-orchestrator-synthesis |
| FP-168 / FP-023 labels | ✅ Confirmed | `docs/failure-patterns.md:310` "FP-168 … bare-bang-grep-cannot-fail-a-bats-test"; `:165` "FP-023 … run-bang-assertion-ambiguous-without-version-floor" | Fact-check claim 4 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | Copy-only diff: comments, a docstring and markdown; no string literal in a shell/regex/path context changed | `git diff --stat`: 5 files, comment/docstring/markdown lines only; no fact-check claim in the domain |
| performance-reviewer | Copy-only diff, no logic | same |
| api-consistency-reviewer | No public surface touched | same |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
