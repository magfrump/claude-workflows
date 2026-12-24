Commit: b0306366
Fact-check runs: 1

# Code Review Rubric

**Scope:** fix/loop-prompt-installed-rubric, 4e7d61e5..b0306366 (the whole branch) | **Reviewed:** 2026-12-24 | **Status: 🟡 CONDITIONAL PASS** — 0 red; three ambers fixed, one acknowledged. Loop pass 1 of 3; a confirming pass follows

Every review agent was given its installed skill file under `/home/node/.claude/skills/`. The severity and closing rules used here are the installed `rubric.md`'s.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The transcript count takes review agents that printed the prompt's text for build loops (research doc, "How often it happened") | Accuracy | Mostly Accurate | Fact-check 2b | for-author | — | Fixed | 557a84a8: the script counts only transcripts whose first message starts a loop; numbers redone |
| A2 | The prompt test claims to refuse every relative skill path but `./skills/…` and `$DIR/skills/…` pass (`test/scripts/build-loop-dispatch.bats:115`; research doc, "Plan") | Accuracy | Mostly Accurate | Fact-check 9 and 16, security-reviewer 2 | for-author | — | Fixed | 557a84a8: every skill path must be under `~/.claude/`; both spellings now fail the test |
| A3 | The drift-check line is missing from the rubric's format file, with no order against `Skill file:` (`workflows/review-fix-loop.md:180`) | API consistency | Inconsistent | api-consistency-reviewer 1 | for-author | — | Fixed | 557a84a8, reworded after the drift check |
| A4 | The loop's exit conditions, and the rubric links beside them, still come from the branch's `workflows/review-fix-loop.md` (`scripts/build-loop.sh:2489`, `skills/pr-prep/SKILL.md:20`) | Security | Medium | security-reviewer 1, api-consistency-reviewer 5 | for-author | L1242 | Acknowledged | Older than this branch, and the brief's criterion 5 leaves it alone. The research doc gives the cost of each answer, and the ready marker asks the cycle to file it. Revisit when a build loop's brief next changes `workflows/pr-prep.md` or `workflows/review-fix-loop.md` |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The chat place for `Skill file:` is under the scope summary; draft-review has it under Coverage and Escalations | api-consistency-reviewer 2 | Minor | for-author | — | Acknowledged: it mirrors the rubric's place, and keeps the empty-scan sentence correct |
| C2 | The prompt's "if it does not exist" is about one file, the rule it names about a whole skill | api-consistency-reviewer 3 | Minor | for-author | — | Fixed (557a84a8) |
| C3 | "Drift check" also names a dev-cycle check | api-consistency-reviewer 4 | Informational | for-author | — | Fixed (557a84a8): "Fix-commit drift check" |
| C4 | `lite-review.py` reads its diff through the branch's git attributes | security-reviewer 3 | Informational | for-author | — | Acknowledged: outside the brief; listed in the research doc, "For the dev cycle". Nothing is hidden today |
| C5 | No rubric line for a drift check that ran and failed | security-reviewer 4 | Informational | for-author | — | Fixed (557a84a8) |
| C6 | The skill's "No installed copy" rule is not in the installed release yet | security-reviewer 5, Fact-check 14 | Informational | for-orchestrator-synthesis | — | Acknowledged: the prompt holds the essential rule itself; the next release carries the section |
| C7 | The eight single changes tried were not listed | Fact-check 10b | Low | for-author | — | Fixed (557a84a8) |

---

## ↩️ Considered Overrides

Scan: pre-filter, 319 of 1165 rows

| Log row | Prior decision | Bears on |
|---|---|---|
| L1242 (2026-12-23, `fix/review-loop-exit-texts`) | Deferred: the ready line names the exit conditions but not the cap gate's decision | A4: the same line, a different gap |
| L1077 (2026-11-26, `feat/code-review-every-pass`) | The runs line's grammar is stated in about six places | A3: the drift-check line is described in one place and pointed to from the format |

---

## ✅ Confirmed Good

None on a loop pass; the confirming pass fills this.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | No fact-check claims or diff content in its domain | The diff is prompt text, Markdown and tests; no loop, query or hot path changes |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/scripts/build-loop-dispatch.bats:115-117` | A2 (fact-check, security) | distinct defects: one defect, already stated whole |
| 2 | `scripts/build-loop.sh:2479-2489` | A4, C2, C6 | distinct defects: each names its own text and fix |
| 3 | `workflows/review-fix-loop.md:177-182` | A3, C3, C5 | distinct defects: place, name and coverage of one line |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
