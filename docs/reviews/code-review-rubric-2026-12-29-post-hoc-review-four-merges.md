Commit: c1cc01a3
Fact-check runs: 1

# Code Review Rubric

**Scope:** the commits no pass had read in merges ecd983c8, 998be9ed, 0995b24a and e14b31f8 (8cdfeb62, 8156dc78, f51b6ddb, 782f0685, d8219e35, one line of e190166b, 44a9233c, 56f8fd72), as main stands at c1cc01a3 (pass 1: code already on main; its rows say what to change, and nothing is fixed on this branch) | **Reviewed:** 2026-12-29 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

F-numbers are the findings in `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`. A `Split` row names follow-up unit 1, 2 or 3 in that report's "For the dev cycle" section. The ready marker carries the units for the cycle to file on the roadmap, which this branch may not edit; until then they are tracked only there.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | F1: a ready self-merge branch merges before the owner's [2] is read, and still merges when two answers disagree | Behaviour | Incorrect (high), executed; security rates it Medium, API consistency Inconsistent | Fact-check 17. Convergence: security 1 + API consistency 1 | `skills/dev-cycle/SKILL.md:932`, `:1191` | for-author | — | Split: follow-up unit 1 of the report (on main already) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | F2: after a first run, step 10 starts the next one without rereading the owner's answer (`skills/dev-cycle/SKILL.md:1624`) | Behaviour | Medium | security 2 | for-author | — | Split: follow-up unit 1 | — |
| A2 | F2: a changed answer in a file reads as `skip`, and the text does not say so (`skills/dev-cycle/SKILL.md:1194`, `:1307`) | Owner interface | Inconsistent | API consistency 3 | for-author | — | Split: follow-up unit 1 | — |
| A3 | F3: a raw log under `docs/reviews/` makes a text-only branch `full` (`skills/code-review/SKILL.md:163`) | Review rules | Mostly accurate | Fact-check 12 | for-author | — | Split: follow-up unit 3 | — |
| A4 | F4: `STEM spent:` is per run, and the size line reads it per build (`skills/dev-cycle/SKILL.md:886`, `:1301`) | Record format | Inconsistent | API consistency 2 | for-author | — | Split: follow-up unit 2 | — |
| A5 | F4: step 8 is missing from the steps that may read old records (`skills/dev-cycle/SKILL.md:1485`) | Docs | Stale | Fact-check 19 + tech debt 2 | for-author | — | Split: follow-up unit 2 | — |
| A6 | F5: when an in-session [3] takes effect is not said (`skills/dev-cycle/SKILL.md:1188`) | Docs | Mostly accurate; Minor | Fact-check 20 + API consistency 8 | for-author | — | Split: follow-up unit 1 | — |
| A7 | F6: a leftover `Loop closed at` line restarts the text-only count (`workflows/review-fix-loop.md:87`) | Review rules | Mostly accurate; Inconsistent | Fact-check 14 + API consistency 4 | for-author | — | Split: follow-up unit 3 | — |
| A8 | F7: the script's docstring says an unknown count always ends in `?`; one inside a known field does not (`scripts/loop-spend.py:27`) | Docs | Incorrect (high), on a docstring; no figure printed today is wrong | Fact-check 7b | for-author | — | Split: follow-up unit 2 | — |
| A9 | F7: a marked compaction and an unmarked one cancel out with no `+` (`scripts/loop-spend.py:230`) | Docs | Mostly accurate | Fact-check 6 | for-author | — | Split: follow-up unit 2 | — |
| A10 | F7: a comment names `user` rows for `attachment` rows (`scripts/loop-spend.py:45`) | Docs | Mostly accurate | Fact-check 9 | for-author | — | Split: follow-up unit 2 | — |
| A11 | F9: a [2] or [3] in a file on an older entry is never read (`skills/dev-cycle/SKILL.md:1196`) | Docs | Mostly accurate | Fact-check 18 | for-author | — | Split: follow-up unit 1 | — |
| A12 | F10: no changed test covers "its branch does not merge" or "no later run starts" | Tests | Mostly accurate | Fact-check 21 | for-author | — | Split: follow-up unit 1 | — |
| A13 | F10: d8219e35's message says four loops were 1.4% to 2.0% low; five were, 0.5% to 2.0% | Docs | Incorrect (high), commit message | Fact-check 24 | for-author | — | Accepted-immutable | [auto: code-review] a merged commit message cannot be edited |
| A14 | F9: the clause keeping two critics when only condition 2 fails is not in Stage 1.5 (`skills/code-review/SKILL.md:164`) | Review rules | Medium; Minor | tech debt 1 + API consistency 7 | for-author | — | Split: follow-up unit 3 | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | F8: `Spent today` is plain when a run was never logged (`skills/dev-cycle/SKILL.md:886`) | API consistency 5 | Minor | for-author | — | 🟢 Open: in follow-up unit 2 |
| C2 | F9: `reapprove-N` can repeat and suppress a question (`skills/dev-cycle/SKILL.md:1314`) | API consistency 6 | Minor | for-author | — | 🟢 Open: in follow-up unit 1 |
| C3 | F9: "small" needs a pass count code changes cannot have (`skills/dev-cycle/SKILL.md:1300`) | API consistency 9 | Minor | for-author | — | 🟢 Open: in follow-up unit 2 |
| C4 | F9: the settings page omits the second ask (`docs/dev-cycle.md:41`) | API consistency 10 | Informational | for-author | — | 🟢 Open: in follow-up unit 3 |
| C5 | F4: the size line's search of old records has no command or bound (`skills/dev-cycle/SKILL.md:1302`) | performance 1 | Low | for-author | — | 🟢 Open: in follow-up unit 2 |
| C6 | F10: the loop's text-only claim is repeated, not checked (`skills/dev-cycle/SKILL.md:1043`) | security 3 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C7 | F7: one agent logged in two sessions prints `?` (`scripts/loop-spend.py:186`) | Orchestrator | Low | for-author | feat/loop-spend-count C11, whose revisit trigger is met | 🟢 Open: in follow-up unit 2 |
| C8 | F10: one test pins 43 phrases of the go rule; the text-only rules are repeated in several files; the skill grows faster than its split plan assumed | tech debt 3, 4, 5 | Low, Low, Medium (contextual critic) | for-author | — | 🟢 Open: no unit proposed |

---

## ↩️ Considered Overrides

Scan: pre-filter, 492 of 1205 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| feat/loop-spend-approval / 2026-12-28 | `scripts/build-loop.sh --start` does not check the go | 🟡 → Won't-Fix | instruction text, S1 | Inherited: R1 and A1 ask for instruction text only |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The spend count is right on every real build | ✅ Confirmed | `scripts/loop-spend.py:2` — "add up the tokens one agent, and every agent below it"; fact-check claims 5, 10, 11 and the report's second count | Fact-check | for-orchestrator-synthesis |
| The text-only command sorts real and made-up changes as its text says | ✅ Confirmed | `skills/code-review/SKILL.md:167`; fact-check claim 13 | Fact-check | for-orchestrator-synthesis |
| The text-only rules agree across their files | ✅ Confirmed | `workflows/review-fix-loop.md:87` — "The cap is two passes, or three once a third is due."; fact-check claim 22 | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md:1182-1204` | R1, A1, A2, A6, A11 | one cause, a stored go that outlives a later answer; fixed together as follow-up unit 1 |
| 2 | `skills/dev-cycle/SKILL.md:1299-1303` | A4, A5, C3, C5 | distinct defects, each with its own full fix, all in unit 2 |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
