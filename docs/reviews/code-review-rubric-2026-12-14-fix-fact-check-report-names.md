Commit: 8f66744b
Loop closed at 8f66744b
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** fix/fact-check-report-names, full branch `main...8f66744b` (pass 1: `--loop-pass`, k=1, at cdecb6a6; pass 2: final confirming pass, k=3, at 8f66744b) | **Reviewed:** 2026-12-14 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Reports: [fact-check, merged](code-fact-check-report-2026-12-14-fix-fact-check-report-names.md) ([r1](code-fact-check-report-2026-12-14-fix-fact-check-report-names-r1.md), [r2](code-fact-check-report-2026-12-14-fix-fact-check-report-names-r2.md), [r3](code-fact-check-report-2026-12-14-fix-fact-check-report-names-r3.md)) · [security](security-review-2026-12-14-fix-fact-check-report-names.md) · [api-consistency](api-consistency-review-2026-12-14-fix-fact-check-report-names.md)

---

## 🔴 Must Fix

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The stale-replicate guard deleted `code-fact-check-report-<date>-<branch-slug>-r*.md` files with a foreign `Commit:`; the open `-r*` glob also matched another branch whose slug extends this one's with `-r…` (`fix-foo-retry` for `fix-foo`). Same glob in rubric.md rule 4. `skills/code-review/SKILL.md:501`, `references/rubric.md:320` | Security / API | Medium (security), Minor (api) | pass 1: security-reviewer + api-consistency-reviewer | for-author | — | ✅ Fixed (2e0e581a) | Guard and rule 4 name `-r1.md`, `-r2.md`, `-r3.md` exactly; the bats test fails on any `<branch-slug>-r*` in skills/code-review/. |
| A2 | "This section is the one statement of those names" was false; commit cdecb6a6 says the same. `skills/code-review/SKILL.md:1289` | Docs | Incorrect (doc) | pass 1: fact-check (claims 17, 26) + api-consistency | for-author | — | ✅ Fixed (2e0e581a) | Commit message part: Accepted-immutable, override-log row 2026-12-14. |
| A3 | Research doc and commit cdecb6a6 said 25 recorded eval reports; there are 20. | Docs | Incorrect (doc) | pass 1: fact-check (claims 7a, 29a) | for-author | — | ✅ Fixed (2e0e581a) | Commit message part: Accepted-immutable, override-log row 2026-12-14. |
| A4 | Research doc said the `<date>`/`<branch-slug>` definitions are not restated. | Docs | Incorrect (doc) | pass 1: fact-check (claim 10) | for-author | — | ✅ Fixed (2e0e581a) | — |
| A5 | "Replicates with another date or branch slug belong to other reviews" contradicted rubric.md's mid-loop continuation rule. `skills/code-review/SKILL.md:508` | API / Docs | Minor | pass 1: api-consistency + fact-check (claim 15) | for-author | — | ✅ Fixed (2e0e581a) | — |
| A6 | Commit cdecb6a6 says the guard and rule 4 are narrowed "so no review deletes or reads another's"; at that commit both used the open glob of A1. | Docs | Incorrect (commit message) | pass 2: fact-check claim 1 (3/3) | for-author | — | Accepted-immutable | Override-log row 2026-12-14 (`fix/fact-check-report-names`, rubric A6); 2e0e581a fixed the guard itself. |
| A7 | Commit 2e0e581a's Notes say C2-C4 are deferred in the research doc; C3 was not there. | Docs | Incorrect (commit message) | pass 2: fact-check claim 2 (r1) | for-author | — | Accepted-immutable | Override-log row 2026-12-14 (rubric A7); the research doc now lists C3. |
| A8 | Exact names can still collide: on one date, branch `fix/foo-r1`'s merged report and `fix/foo`'s r1 replicate are both `code-fact-check-report-<date>-fix-foo-r1.md`, so fix/foo's guard deletes or overwrites it, and "a review never … deletes another review's reports" overstates. `skills/code-review/SKILL.md:501`, `skills/code-review/SKILL.md:1292` | Security / API / Docs | Low (security), Minor (api), Mostly accurate (fact-check) | pass 2: fact-check claim 4 (3/3) + security-reviewer 1 + api-consistency-reviewer 1 | for-author | — | Acknowledged | Revisit trigger: reopen if two branches whose slugs differ only by a trailing `-r1`/`-r2`/`-r3` (or by `/` against `-`, C3) are reviewed on the same date, or once any reader or gate starts consuming these files. Same family as C3; filed for the dev cycle in the research doc ("For the dev cycle": a separator no slug can produce). Rare (needs that pair on one date); the deleted file stays in git history. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The regression test scanned only SKILL.md and rubric.md. | pass 1: api-consistency (7), fact-check (claim 30) | Informational | for-author | — | ✅ Fixed (2e0e581a) |
| C2 | Critic reports keep date-only names (`security-review-<date>.md`); same-day parallel reviews can still overwrite them. | api-consistency (pass 1: 5; pass 2: 2) | Informational | for-orchestrator-synthesis | — | Deferred (research doc, For the dev cycle) |
| C3 | Branch slugs are not unique (`feat/x` and `feat-x`); inherited from the rubric's naming. | security-reviewer (pass 1: 2; pass 2: 1) | Informational | for-author | — | Deferred (research doc, For the dev cycle) |
| C4 | Standalone code-fact-check keeps the fixed `docs/reviews/code-fact-check-report.md` (brief criterion 2 deferred as a tentative pick); decision 001 also names it. | api-consistency (pass 1: 4; pass 2: 3) | Informational | for-orchestrator-synthesis | — | Deferred (research doc question) |
| C5 | Research doc nuances (ownfile, old guard glob, format.bats :18). | pass 1: fact-check (claims 2, 5, 11) | Mostly accurate | for-author | — | ✅ Fixed (2e0e581a) |
| C6 | A branch name reaches agent-composed shell commands unquoted; valid names may hold `$(…)` or `{a,b}`. Needs a crafted name, out of scope under constraint S1 (no hostile author); exact names removed the glob widening. | security-reviewer (pass 1: 3; pass 2: 2) | Informational | for-orchestrator-synthesis | — | Won't-Fix (S1) |
| C7 | Research doc: prior-art name form was not always dated nor the only form; Q-468's branch already names its replicates. | pass 2: fact-check claims 5, 6 | Mostly accurate | for-author | — | ✅ Fixed (records commit after 8f66744b) |
| C8 | Rationale wording still speaks of globs: rubric.md rule 4 ("unfiltered globs read earlier runs' replicates") and SKILL.md's guard ("downstream steps that glob `r*.md`"); the selection itself is right. | pass 2: fact-check claim 7 (r1), security-reviewer (wording note) | Informational | for-author | — | Deferred (wording only; next edit of the guard) |
| C9 | The new test does not catch every possible fixed or glob spelling (`code-fact-check-report-final.md`, `-r[0-9].md`, `-r?.md`). | pass 2: fact-check claim 11 (r1, r3) | Informational | for-author | — | 🟢 Open |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Gate code reads none of the fact-check report names | ✅ Confirmed | `rg -n 'code-fact-check\|fact-check-report\|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh` → 0 matches (exit 1), executed by all three replicates | Fact-check claim 12 (executed, 3/3) | for-orchestrator-synthesis |
| Every write and read site in skills/code-review/ uses the per-review names | ✅ Confirmed | `rg -n 'code-fact-check-' skills/code-review` → `SKILL.md:451`, `:495`, `:502`, `:553`, `:1055`, `:1060`, tree, `references/rubric.md:320`, all per-review form (executed) | Fact-check claim 9 (executed, 3/3) | for-orchestrator-synthesis |
| The regression test passes at HEAD and fails on the base and on cdecb6a6's open glob | ✅ Confirmed | `test/skills/code-review-factcheck-replication.bats:63` — 19/19 at 8f66744b; tests 3 and 4 fail on 7e6cf372's skill files; fails on cdecb6a6's (archive copies, executed) | Fact-check claim 11 (executed, 3/3) | for-orchestrator-synthesis |

Critics' endorsement claims were not routed through Stage 2.5 in this run; nothing above rests on them.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is skill prose, working docs, review records and bats grep assertions; no loops, queries or hot paths; no fact-check claim in the performance domain (both passes) | `git diff --stat main...HEAD`: 2 skill .md files, 2 .bats files (grep assertions), docs/ only otherwise |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/code-review/SKILL.md:501-510` | A1, A5, A8 (fact-check 4, security 1, api 1) | distinct defects: A1 the glob's reach (fixed), A5 the date wording (fixed), A8 the exact-name collision; each states its own mechanism |
| 2 | `skills/code-review/SKILL.md:1285-1293` | A2, A8, C3 | distinct defects: a false prose claim (fixed) vs a slug collision family (A8, C3) whose common root — slugs and suffixes share one separator — is stated in A8's note and the research doc |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
