Commit: 6b7e35aa
Fact-check runs: 1
# Code Review Rubric

**Scope:** docs/multi-author-setups-research, 6a62a204..6b7e35aa (pass 1, `--loop-pass`, full branch) | **Reviewed:** 2026-12-03 | **Status: 🔴 DOES NOT PASS** — 1 red item(s) unresolved at the reviewed commit (fixed in the following commit; the final confirming pass re-checks)

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | R15 (and R13/R14) called local-only and "out of scope in every setup"; tracked `.claude` project settings, the health check and steered sessions bridge other authors' content to the owner's sessions | Security | High | security-reviewer F1 | `docs/working/research-2026-12-03-multi-author-setups-research.md:40` | for-author | — | Fixed (pending re-review) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Setup E "fits as is" rests on a review E does not do; the health check runs merged code (H1's interim exception), unmapped | Security | Medium | security-reviewer F2 | for-author | — | Fixed (pending re-review) | — |
| A2 | Answer lines approve merges past the floor; unmapped for B, C and E; "floor keys on paths, not who wrote main" understates main's role | Security | Medium | security-reviewer F3 | for-author | — | Fixed (pending re-review) | — |
| A3 | Residual R2 (doc-steered loop) not mapped | Security | Medium | security-reviewer F4 | for-author | — | Fixed (pending re-review) | — |
| A4 | "Next 7" is now the roadmap's Next item 4 | Docs | Stale | Fact-check claim 26 | for-author | — | Fixed (pending re-review) | — |
| A5 | "The gate reads ... from main" cited to a paragraph that covers only the settings lines | Docs | Mostly accurate | Fact-check claim 6 | for-author | — | Fixed (pending re-review) | — |
| A6 | `origin/HEAD` is seeded from the remote's default branch, not purely local | Docs | Mostly accurate | Fact-check claim 7 | for-author | — | Fixed (pending re-review) | — |
| A7 | Hardening item 3's `refs/replace/` half is local; only its ignore-file half travels | Docs | Mostly accurate | Fact-check claim 10 | for-author | — | Fixed (pending re-review) | — |
| A8 | A teammate's answer-only commit is `answers`, not `other` | Docs | Mostly accurate | Fact-check claim 14 | for-author | — | Fixed (pending re-review) | — |
| A9 | R1 quote drops "and that is not an answers or records commit" | Docs | Mostly accurate | Fact-check claim 15 | for-author | — | Fixed (pending re-review) | — |
| A10 | R10 gloss paraphrases check C10's gap, not R10's row | Docs | Mostly accurate | Fact-check claim 17 | for-author | — | Fixed (pending re-review) | — |
| A11 | Row 69's refusal list was narrowed by row 81 | Docs | Mostly accurate | Fact-check claim 19 | for-author | — | Fixed (pending re-review) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | In A2 a teammate's gate and chore merges read as `gate`/`chore`, not `other` | security-reviewer F5 | Low | for-author | — | Fixed |
| C2 | Unit 3's author check misattributes honest merge-resolution, squash and rebase lines | security-reviewer F6 | Low | for-author | — | Fixed |
| C3 | Unit 3 omits `scripts/dev-cycle.sh`; unit 4's hardening doc is on the floor as a working doc, not an instruction file | Fact-check claim 25 scope | Low | for-author | — | Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Default clone and fetch carry no `.git/config`, hooks or replace refs; `.gitattributes` travels | ✅ Confirmed | executed probe, git 2.39.5: "config blame: unset", "hook: absent", "replace refs after clone: 0", "replace refs after fetch: 0" | Fact-check claim 23 (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only with no logic changes | `git diff --stat` shows one added `docs/working/*.md` file |
| api-consistency-reviewer | No public API surface touched | no exported symbol, schema, flag or config key changed |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc :40-42 | FC-7, FC-10, security F1 | distinct defects: FC-7 and FC-10 are wording facts; F1 is the missing bridge test, each complete |
| 2 | research doc :74-75 | FC-14, FC-15, FC-17, security F3, F5 | distinct defects: each states its own mechanism and fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
