Commit: 32f8b8e9
Fact-check runs: 1

# Code Review Rubric

**Scope:** research/fix-drift-replay, `76d4b930..32f8b8e9` (full branch, explicit range) | **Reviewed:** 2026-12-15 | **Status: 🟡 PASSES WITH CONDITIONS** — pass 1 (loop pass); 7 amber rows, all fixed in the commit that adds this file, to be re-read by the next pass

Pass 1: `/code-review --loop-pass`. Fact-check k=1 (opus), report `docs/reviews/code-fact-check-report-2026-12-15-fix-drift-replay-p1.md`. Critics: security-reviewer (opus), tech-debt-triage (opus, contextual: more than 10 files). Stage 2.5 skipped (loop pass). Delivery mode: diff file read by each agent (6.4k tokens), runs/ JSON self-read.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Stray edit token "161,572SIDE" ends the "Findings outside the key" paragraph; the Haiku 4.5 sentence it replaced was lost | Docs | Incorrect (high), doc only | Fact-check claim 13; tech-debt-triage item 1 | for-author | — | ✅ Fixed (the commit adding this rubric) | Token removed, sentence restored |
| A2 | By the doc's own partial rule, R1 (one of five leaks named) and A43 (one of two sentences) are partial like R3: Sonnet 5.5 is 4 + 4, Haiku 5.5 1 + 1, not 6 + 2 and 2 + 0 | Docs (measurement) | Mostly accurate | Fact-check claim 10 | for-author | — | ✅ Fixed | Cells, totals and short-answer table changed; a note says commit f1adf7e6's message carries the old split. Recall unchanged |
| A3 | The R3 cell said Sonnet named `not (code\|parseable)` only; it also named `not (prose\|text)` | Docs | Mostly accurate | Fact-check claim 11 | for-author | — | ✅ Fixed | — |
| A4 | The "first 14 lines" near-miss also applies to Sonnet 5.5 run 3 | Docs | Mostly accurate | Fact-check claim 12 | for-author | — | ✅ Fixed | Now "All three models" |
| A5 | The "one more sample" caveat is the 2026-12-02 research's (:176), not row 92's | Docs | Mostly accurate | Fact-check claim 18 | for-author | — | ✅ Fixed | — |
| A6 | Owner question said S7 gates any model change; S7 gates cost cuts, so option [2] (a cost increase) is outside it | Docs (owner question) | Mostly accurate | Fact-check claim 19 | for-author | — | ✅ Fixed | — |
| A7 | SKILL.md label "2026-07-29 to 2026-07-30": Results 7-9 were committed on 2026-07-29 local time; the end date holds only in UTC | Docs | Mostly accurate | Fact-check claim 23 | for-author | — | ✅ Fixed | Now "on 2026-07-29" |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The $0.02 probe has no committed envelope | Fact-check claim 2 | Unverifiable | for-author | — | Fixed (the doc says so) |
| C2 | `claude --version`, the skill table's cache date and the tokenizer claim have no committed artifact | Fact-check claim 20 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix (recorded at run time; a re-run would not reproduce the version) |
| C3 | `anthropic/claude-opus-5.5` is not checked against OpenRouter's list (no egress) | Fact-check claim 22; tech-debt-triage item 5 | Unverifiable | for-author | — | Won't-Fix (the doc says so; a wrong slug fails loudly at the call) |
| C4 | `scripts/lite-review.py` (unchanged) lacks `--strict-mcp-config`; a pin move should add it | security-reviewer F1 | Informational | for-author | — | Deferred: "For the dev cycle" names it for the unit that changes the pin |
| C5 | `run.sh.txt` builds a path from an unchecked `$1`, and was committed as 100755 | security-reviewer F2 | Informational | for-author | — | Fixed (mode 100644); path check deferred with C6 |
| C6 | The committed driver hard-codes worktree and scratch paths, and the field removal is outside it | tech-debt-triage item 2 | Low | for-author | — | Deferred: "For the dev cycle" names it for the second-replicate unit |
| C7 | 420 KB of run data committed | tech-debt-triage item 3 | Low | for-orchestrator-synthesis | — | Won't-Fix (follows the `runs/` convention; it is what makes the scoring checkable) |
| C8 | SKILL.md's "a newer model in a tier has not been re-measured here" goes stale when a re-measure lands | tech-debt-triage item 4 | Low | for-author | — | Deferred: revisit trigger is the next critic-tier measurement |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ⏭️ Skipped Core Critics

- performance-reviewer: no fact-check claims or diff content in domain; the diff is docs, two text edits and recorded JSON (`git diff --stat`: research doc +189, `scripts/cross-model-review.py` 1 docstring line, `skills/code-review/SKILL.md` 6 lines).
- api-consistency-reviewer: no public surface touched; the only code-file change is a usage example inside a module docstring.

---

## 🧩 Composition check

- `docs/working/research-2026-12-15-fix-drift-replay.md:96`: fact-check claim 13 and tech-debt-triage item 1, same token: distinct defects? No: the same defect from two sources, recorded once as A1.
- `runs/fix-drift-replay-2026-12-15/run.sh.txt`: security F2 and tech-debt-triage item 2: distinct defects (input checking vs reproducibility).

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| All 30 envelopes `is_error: false`, `subtype: success`, one model each, the three fields removed | ✅ Confirmed | executed key walk over `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`: 0 bad of 30 | Fact-check claim 6 (executed) | for-orchestrator-synthesis |
| Costs, tokens and times in both tables | ✅ Confirmed | recomputed: $1.3526 / $0.1244 / $1.9512, total $3.4283 | Fact-check claims 1, 3 (executed) | for-orchestrator-synthesis |
