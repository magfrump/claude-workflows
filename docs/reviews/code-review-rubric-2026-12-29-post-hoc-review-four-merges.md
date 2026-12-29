Commit: 159378f9
Fact-check runs: 1, 1, 1

# Code Review Rubric

**Scope:** the commits no pass had read in merges ecd983c8, 998be9ed, 0995b24a and e14b31f8 (8cdfeb62, 8156dc78, f51b6ddb, 782f0685, d8219e35, one line of e190166b, 44a9233c, 56f8fd72), as main stands at c1cc01a3 (pass 1: code already on main; its rows say what to change, and nothing is fixed on this branch), then this branch's report and records (passes 2 and 3, `git diff main...HEAD`), text-only at 5f740b13 | **Reviewed:** 2026-12-29 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

The loop ended on exit 3 of the review-fix loop: the last pass's findings are fixed in 5f740b13, and no pass read those fixes. The lite drift check read them at 8c81b5b5, and its one finding is fixed in 5f740b13. Rows R1, A1 to A13, C1 to C9, the Confirmed Good rows and the composition check come from pass 1, whose reports are at 3b713f7e under the same names; R2 to R5 and A15 to A25 come from pass 2, whose reports are in the commit before this file's last change; A26 to A32 come from pass 3.

F-numbers are the findings in `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`. A `Split` row names follow-up unit 1, 2 or 3 in that report's "For the dev cycle" section. The ready marker carries the units for the cycle to file on the roadmap, which this branch may not edit; until then they are tracked only there.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | F1: a ready self-merge branch merges before the owner's [2] is read, and still merges when two answers disagree | Behaviour | Incorrect (high), executed; security rates it Medium, API consistency Inconsistent | Fact-check 17. Convergence: security 1 + API consistency 1 | `skills/dev-cycle/SKILL.md:932`, `:1191` | for-author | — | Split: follow-up unit 1 of the report (on main already) |
| R2 | Report: the first line's workaround did not stop the merge F1 describes | Docs an agent or the owner acts on | Incorrect (high), executed; security Medium | Pass 2 fact-check 3 + security 1 | `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`, first line | for-author | — | ✅ Fixed in 159378f9 |
| R3 | Report: units 1 and 3 listed `docs/dev-cycle.md`, which the merge gate refuses from every build loop | Docs an agent or the owner acts on | Incorrect (high), executed; Breaking | Pass 2 fact-check 20 + API consistency 1 | `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`, For the dev cycle | for-author | — | ✅ Fixed in 159378f9 |
| R4 | Report: F8's words would have logged every past build into one day's total | Docs an agent or the owner acts on | Incorrect (high); Inconsistent | Pass 2 fact-check 13b + API consistency 4 | `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`, F8 | for-author | — | ✅ Fixed in 159378f9 |
| R5 | Report: unit 2 left out a test file its edits break | Docs an agent or the owner acts on | Breaking | Pass 2 API consistency 2 | `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`, For the dev cycle | for-author | — | ✅ Fixed in 159378f9 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | F2: after a first run, step 10 starts the next one without rereading the owner's answer (`skills/dev-cycle/SKILL.md:1624`) | Behaviour | Medium | security 2 | for-author | — | Split: follow-up unit 1 | — |
| A2 | F2: a changed answer in a file reads as `skip`, and the text does not say what follows for a running loop or that the owner must answer in session (`skills/dev-cycle/SKILL.md:1194`, `:1307`) | Owner interface | Inconsistent | API consistency 3 | for-author | — | Split: follow-up unit 1 | — |
| A3 | F3: a raw log under `docs/reviews/` makes a text-only branch `full` (`skills/code-review/SKILL.md:163`) | Review rules | Mostly accurate | Fact-check 12 | for-author | — | Split: follow-up unit 3 | — |
| A4 | F4: `STEM spent:` is per run, and the size line reads it per build (`skills/dev-cycle/SKILL.md:886`, `:1301`) | Record format | Inconsistent | API consistency 2 | for-author | — | Split: follow-up unit 2 | — |
| A5 | F4: step 8 is missing from the steps that may read old records (`skills/dev-cycle/SKILL.md:1485`) | Docs | Stale | Fact-check 19 + tech debt 2 | for-author | — | Split: follow-up unit 2 | — |
| A6 | F5: when an in-session [3] takes effect is not said (`skills/dev-cycle/SKILL.md:1188`) | Docs | Mostly accurate; Minor | Fact-check 20 + API consistency 8 | for-author | — | Split: follow-up unit 1 | — |
| A7 | F6: a leftover `Loop closed at` line restarts a count on a text-only branch (`workflows/review-fix-loop.md:87`): only the `Fact-check runs:` line, not the pass count | Review rules | Mostly accurate; Inconsistent | Fact-check 14 + API consistency 4 | for-author | — | Split: follow-up unit 3 | — |
| A8 | F7: the script's docstring says an unknown count always ends in `?`; one inside a known field does not (`scripts/loop-spend.py:27`) | Docs | Incorrect (high), on a docstring; no figure printed today is wrong | Fact-check 7b | for-author | — | Split: follow-up unit 2 | — |
| A9 | F7: a marked compaction and an unmarked one cancel out with no `+` (`scripts/loop-spend.py:230`) | Docs | Mostly accurate | Fact-check 6 | for-author | — | Split: follow-up unit 2 | — |
| A10 | F7: a comment names `user` rows for `attachment` rows (`scripts/loop-spend.py:45`) | Docs | Mostly accurate | Fact-check 9 | for-author | — | Split: follow-up unit 2 | — |
| A11 | F9: a [2] or [3] in a file on an older entry is never read (`skills/dev-cycle/SKILL.md:1196`) | Docs | Mostly accurate | Fact-check 18 | for-author | — | Split: follow-up unit 1 | — |
| A12 | F10: no changed test covers "its branch does not merge" or "no later run starts" | Tests | Mostly accurate | Fact-check 21 | for-author | — | Split: follow-up unit 1 | — |
| A13 | F10: d8219e35's message says four loops were 1.4% to 2.0% low; five were, 0.5% to 2.0% | Docs | Incorrect (high), commit message | Fact-check 24 | for-author | — | Accepted-immutable | [auto: code-review] a merged commit message cannot be edited |
| A15 | Report: F1's words held a merge on any `skip`, so one bad answers file could hold them all | Docs | Medium; Mostly accurate | Pass 2 security 2 + fact-check 6b | for-author | — | ✅ Fixed in 159378f9 | — |
| A16 | Report: a "no" in words reads as `keep`, and F1 and F2 missed it | Docs | Medium | Pass 2 security 3 | for-author | — | ✅ Fixed in 159378f9 | — |
| A17 | Report: F9's `reapprove-` numbering allowed the same question again each iteration | Docs | Medium | Pass 2 security 4 | for-author | — | ✅ Fixed in 159378f9 | — |
| A18 | Report: F6 said the pass count restarts; only the `Fact-check runs:` line does | Docs | Incorrect (high), a description; its words were also too wide for a send-back | Pass 2 fact-check 11a, 11c + security 6 | for-author | — | ✅ Fixed in 159378f9 | — |
| A19 | Report: F4 cited the wrong lines, used N twice and lost the `?` rule | Docs | Mostly accurate; Inconsistent | Pass 2 fact-check 9b + API consistency 5 | for-author | — | ✅ Fixed in 159378f9 | — |
| A20 | Report: it said the owner's approval is needed for unit 3 alone; all three need it | Docs | Mostly accurate; Inconsistent | Pass 2 fact-check 21 + API consistency 3 | for-author | — | ✅ Fixed in 159378f9 | — |
| A21 | Report: F3's words conflicted with the rule that a reader can open saved output; F3 is Low | Docs | Mostly accurate; Low | Pass 2 fact-check 8b + security 7 | for-author | — | ✅ Fixed in 159378f9 | — |
| A22 | Report: F5's words said a hold starts a brief | Docs | Mostly accurate | Pass 2 fact-check 10 | for-author | — | ✅ Fixed in 159378f9 | — |
| A23 | Report: the interim rule left out `drop` | Docs | Mostly accurate | Pass 2 fact-check 22 | for-author | — | ✅ Fixed in 159378f9 | — |
| A24 | Report: the first line claimed more for the count than was checked, and F2 left out a rule that asks for both answers | Docs | Mostly accurate | Pass 2 fact-check 2, 7a | for-author | — | ✅ Fixed in 159378f9 | — |
| A25 | Report: unit 1 did not name the two untested phrases of A12 | Docs | Mostly accurate | Pass 2 fact-check 23c | for-author | — | ✅ Fixed in 159378f9 | — |
| A26 | Report: F9's words for an older question could hold a brief for good after a newer [1] | Docs | Incorrect (medium) | Pass 3 fact-check 11a + security 4 | for-author | — | ✅ Fixed in 5f740b13 (not read by a further pass) | — |
| A27 | Report: a recorded [2] still merged when an answers file can't be read | Docs | Medium | Pass 3 security 1 | for-author | — | ✅ Fixed in 5f740b13 (not read by a further pass) | — |
| A28 | Report: the first line left out the [3], the next run and the commit of the file change | Docs | Medium; Mostly accurate | Pass 3 security 2 + fact-check 2b | for-author | — | ✅ Fixed in 5f740b13 (not read by a further pass) | — |
| A29 | Report: "still reads as `keep`" had an exception, in F1 and in the case table | Docs | Mostly accurate | Pass 3 fact-check 3b, 12 | for-author | — | ✅ Fixed in 5f740b13 (not read by a further pass) | — |
| A30 | Report: F7's rule for "finished" did not decide between two copies ending on the same message | Docs | Mostly accurate | Pass 3 fact-check 9b | for-author | — | ✅ Fixed in 5f740b13 (not read by a further pass) | — |
| A31 | Report: unit 2 listed a test quote that does not change | Docs | Mostly accurate | Pass 3 fact-check 13b | for-author | — | ✅ Fixed in 5f740b13 (not read by a further pass) | — |
| A32 | Report: an older "do not merge" could block a newer merge approval; a label and a final-message line did not fit F2's words | Docs | Low, Minor | Pass 3 security 3 + API consistency 1, 2 | for-author | — | ✅ Fixed in 5f740b13 (not read by a further pass) | — |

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
| C9 | F9: the clause keeping two critics when only condition 2 fails is not in Stage 1.5 (`skills/code-review/SKILL.md:164`); first filed as A14, which its sources do not support | tech debt 1 + API consistency 7 | Medium (contextual critic), Minor | for-author | — | 🟢 Open: in follow-up unit 3 |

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

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer (passes 2 and 3; it ran in pass 1) | text-only scope | the skill's command prints `text-only` on `main...HEAD` |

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
