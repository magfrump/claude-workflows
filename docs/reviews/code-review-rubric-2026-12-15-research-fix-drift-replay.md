Commit: 679c64bd
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** research/fix-drift-replay, `76d4b930..679c64bd` (full branch, pass 3; pass 2 was `76d4b930..20af4b11`, pass 1 `76d4b930..32f8b8e9`) | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — pass 3 (confirming, k=3, iteration 3 of 3) found 6 amber rows (A16-A21), all doc or record wording, no red; all fixed in the commit that records them and checked by the fix-drift check only. Loop exit: iteration 3 of 3, exit condition 2 (ship with documented known issues): no Must Fix; the 🟡 rows below are fixed but not re-read by a full pass, and each carries an author note. Merge policy is review, so the owner reads them before merge.

Pass 3: `/code-review` without `--loop-pass` at 679c64bd, full branch (iteration 3 of 3). Fact-check k=3 (opus), record `docs/reviews/code-fact-check-report-2026-12-15-fix-drift-replay-p3.md`. Critics: security-reviewer (opus, no findings), tech-debt-triage (opus, advisory: the parser's silent drops are Medium debt exposed in unchanged code; five items, none blocking). Performance and api-consistency skipped (no code path or public surface changes). No prior overrides matched this diff.

Pass 2: `/code-review` without `--loop-pass` at 20af4b11, full branch. Fact-check k=3 (opus), merged most-severe-wins, record `docs/reviews/code-fact-check-report-2026-12-15-fix-drift-replay-p2.md`. Its fact-check found ambers, so the critic panel was run on the next pass instead of this one (the fixes change the reviewed text).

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
| A8 | Sonnet 5.5's R4 cell was "partial", but its finding faults the usage text's "name each entry left outside `## Open`" clause, not the refusal clause R4 faults: a near-miss, so Sonnet 5.5 is 7/25 (4 + 3), not 8 (4 + 4) | Docs (measurement) | Incorrect (medium), doc | Fact-check pass 2, r1 (claims 10, 11b) | for-author | — | ✅ Fixed | Cell, totals, short answer, owner question and near-miss list changed |
| A9 | `lite-review.py`'s parser dropped 14 of 98 model rows without notice (one run printed NONE over four findings); one dropped Sonnet 5.5 row matches A27 in part. The doc did not say what it scored | Docs (measurement) | Incorrect (medium), doc | Fact-check pass 2, r2 (claims 4, 6, 7) | for-author | — | ✅ Fixed | The scoring section says findings are parsed rows; a new "Rows the parser drops" section counts them and gives the 8/25 reading; a cycle item names the parser fix |
| A10 | Pass 1's record (claim 9) verdicted the R4 partial and every "-" cell as holding; both are wrong per A8 and A9 | Review record | Incorrect (medium) | Fact-check pass 2, r1 and r2 (claim 1) | for-orchestrator-synthesis | — | ✅ Fixed | Recorded here; the pass-1 record stays as written for audit |
| A11 | "the docstring's model note" does not exist; `lite-review.py`'s docstring names no model | Docs | Incorrect (high), doc | Fact-check pass 2, r1 (claim 21) | for-author | — | ✅ Fixed | Now names `DEFAULT_MODEL`, line 70 |
| A12 | "one or two rows" was the doc's own figure; the 2026-12-02 caveat covers any gain under 5 rows | Docs | Mostly accurate | Fact-check pass 2, r1 r2 r3 | for-author | — | ✅ Fixed | — |
| A13 | "(scored for fixtures 2)" reads opposite to the method; the rows are classed under run 2 and scored on run 1 | Docs | Mostly accurate | Fact-check pass 2, r3 | for-author | — | ✅ Fixed | — |
| A14 | Haiku 4.5's extras: 8 of 10 are Low unverified, only about half on line numbers in other files; "its one High" is true of parsed rows only | Docs | Mostly accurate | Fact-check pass 2, r1 r2 r3 | for-author | — | ✅ Fixed | — |
| A15 | The OpenRouter id form: the script's own judge default has no minor version; and the `code-review-*.bats` glob matches seven files, not six | Docs | Mostly accurate | Fact-check pass 2, r1 r2 r3 | for-author | — | ✅ Fixed | — |
| A16 | The R4 rescore missed three sentences: the partial-rule list still named R4, Prior failures said "Sonnet 5.5 found it in part", and a cycle item compared "8 vs 2" | Docs (measurement) | Incorrect (high), doc | Fact-check pass 3, r1 r2 r3 | for-author | Fixed after pass 3; only the fix-drift check read the fix | ✅ Fixed | A8 was fixed only in part; these finish it |
| A17 | The p2 record's summary said 4 incorrect and 3 unverifiable; its table has 5 Incorrect clusters and one Unverifiable cluster of four items | Review record | Incorrect (medium) | Fact-check pass 3, r1 r2 r3 | for-orchestrator-synthesis | Record-only | ✅ Fixed | The summary line now says so |
| A18 | "Most" dropped rows join two locations or add a note: about half do; four give a row label, two leave out the title field | Docs | Mostly accurate | Fact-check pass 3, r1 r2 r3 | for-author | — | ✅ Fixed | — |
| A19 | The H2 paraphrase left out H2's pre-step carve-out, and the parser cycle item did not cite Q-022's reason for skipping unparsed rows | Docs | Mostly accurate | Fact-check pass 3 r3; tech-debt-triage | for-author | — | ✅ Fixed | The item now gives both and a fix that fits both |
| A20 | "the docstring names no model": it names no model id, but mentions "a Sonnet pass" | Docs | Mostly accurate | Fact-check pass 3, r2 | for-author | — | ✅ Fixed | — |
| A21 | Rubric C7's "420 KB" is disk usage; the files total about 297 KB. "Checked by the final review pass's fact-check" had no record | Review record | Mostly accurate | Fact-check pass 3, r1 r2 | for-orchestrator-synthesis | — | ✅ Fixed | Attribution now names pass 3's replicates, which each checked it |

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
| C7 | About 300 KB of run data committed (420 KB on disk) | tech-debt-triage item 3 | Low | for-orchestrator-synthesis | — | Won't-Fix (follows the `runs/` convention; it is what makes the scoring checkable) |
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
