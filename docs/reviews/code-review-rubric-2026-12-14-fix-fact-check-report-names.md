Commit: cdecb6a6
Fact-check runs: 1
# Code Review Rubric

**Scope:** fix/fact-check-report-names, full branch `main...cdecb6a6` (loop pass 1, `--loop-pass`, k=1) | **Reviewed:** 2026-12-14 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Reports: [fact-check](code-fact-check-report-2026-12-14-fix-fact-check-report-names.md) · [security](security-review-2026-12-14-fix-fact-check-report-names.md) · [api-consistency](api-consistency-review-2026-12-14-fix-fact-check-report-names.md)

---

## 🔴 Must Fix

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The stale-replicate guard deletes `code-fact-check-report-<date>-<branch-slug>-r*.md` files with a foreign `Commit:`; the open `-r*` glob also matches another branch whose slug extends this one's with `-r…` (`fix-foo-retry` for `fix-foo`), so a parallel review's reports could be deleted. Same glob in rubric.md rule 4 (read side, Commit-filtered). `skills/code-review/SKILL.md:501-510`, `references/rubric.md:320` | Security / API | Medium (security), Minor (api) | security-reviewer + api-consistency-reviewer | for-author | — | Fixed | Guard and rule 4 now name `-r1.md`, `-r2.md`, `-r3.md` exactly; the bats test fails on any `<branch-slug>-r*` left in skills/code-review/. |
| A2 | "This section is the one statement of those names" is false: the stage steps restate the full names (SKILL.md:451, 495, 502, 551, 1053, 1058; rubric.md:320). Same claim in commit cdecb6a6's message. `skills/code-review/SKILL.md:1287` | Docs | Incorrect (doc) | Fact-check (claims 17, 26) + api-consistency | for-author | — | Fixed | Sentence reworded to say the stage steps use the same names. The commit message part is Accepted-immutable (override-log row 2026-12-14). |
| A3 | Research doc and commit cdecb6a6 say 25 recorded code-fact-check eval reports; there are 20. | Docs | Incorrect (doc) | Fact-check (claims 7a, 29a) | for-author | — | Fixed | Research doc corrected to 20; the commit message part is Accepted-immutable (override-log row 2026-12-14). |
| A4 | Research doc says the `<date>`/`<branch-slug>` definitions are not restated; Output Locations glosses the slug rule. | Docs | Incorrect (doc) | Fact-check (claim 10) | for-author | — | Fixed | Research doc reworded. |
| A5 | "Replicates with another date or branch slug belong to other reviews" contradicts rubric.md:16 (a new date mid-loop continues the same review). `skills/code-review/SKILL.md:506-507` | API / Docs | Minor | api-consistency-reviewer + fact-check (claim 15, Mostly accurate) | for-author | — | Fixed | Reworded: replicate files under any other name are not this pass's. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The regression test scanned only SKILL.md and rubric.md; a fixed name added to workflows/ or patterns/ would pass. | api-consistency-reviewer (7), fact-check (claim 30) | Informational | for-author | — | Fixed |
| C2 | Critic reports in the Output Locations tree keep date-only names (`security-review-<date>.md`), so same-day parallel reviews can still overwrite them; most loops already add a slug by hand. | api-consistency-reviewer (5) | Informational | for-orchestrator-synthesis | — | Deferred |
| C3 | Branch slugs are not unique (`feat/x` and `feat-x` map to the same names); inherited from the rubric's naming. | security-reviewer (2) | Informational | for-author | — | Deferred |
| C4 | Standalone code-fact-check keeps the fixed `docs/reviews/code-fact-check-report.md` (brief criterion 2 deferred: editing that SKILL.md stales the 20 recorded eval reports); decision 001 also names it. | api-consistency-reviewer (4) | Informational | for-orchestrator-synthesis | — | Deferred |
| C5 | Research doc nuances: `ownfile` also takes the new names when `<date>-<branch-slug>` ends in the brief stem; the old guard's literal glob matches none of the new names (only its rule carried over would); format.bats :18 also names the old path. | Fact-check (claims 2, 5, 11) | Mostly accurate | for-author | — | Fixed |
| C6 | Branch name pasted unquoted into a deletion glob could widen it for a crafted name. Out of scope under constraint S1 (no hostile author); the guard now names three exact files. | security-reviewer (3) | Informational | for-orchestrator-synthesis | — | Won't-Fix |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Gate code reads none of the fact-check report names | ✅ Confirmed | `rg -n 'code-fact-check\|fact-check-report\|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh` → 0 matches (exit 1), executed | Fact-check (executed) | for-orchestrator-synthesis |
| The new regression test fails on the base commit's skill files | ✅ Confirmed | executed on a `git archive` copy of 7e6cf372: tests 3 and 4 fail, 19/19 pass at cdecb6a6 | Fact-check (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is skill prose, a research doc and bats assertions; no loops, queries or hot paths, and no fact-check claim in the performance domain | `git diff --stat main...HEAD`: 2 skill .md files, 1 working doc, 2 .bats files (grep assertions only) |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/code-review/SKILL.md:501-510` | A1 (security 1, api 1), A5 (api 2, fact-check 15) | distinct defects: A1 is the glob's reach, A5 the date wording; each states its own mechanism and fix |
| 2 | `skills/code-review/SKILL.md:1283-1291` | A2 (fact-check 17, api 3), C3 (security 2) | distinct defects: a false prose claim vs an inherited slug collision |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
