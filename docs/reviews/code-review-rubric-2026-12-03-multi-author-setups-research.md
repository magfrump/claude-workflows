Commit: 45864e60
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** docs/multi-author-setups-research, 6a62a204..45864e60 (pass 3, terminal confirming pass, full branch; pass 1 was 6a62a204..6b7e35aa with `--loop-pass`, pass 2 was 6a62a204..6b2ea031) | **Reviewed:** 2026-12-03 | **Status: 🟡 PASSES WITH OPEN AMBER ITEMS AT THE REVIEWED COMMIT** — no red open; pass 3's amber items fixed in the following prose commit, not re-reviewed (three passes is the loop's cap), so no `Loop closed` line

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | R15 (and R13/R14) called local-only and "out of scope in every setup"; tracked `.claude` project settings, the health check and steered sessions bridge other authors' content to the owner's sessions | Security | High | security-reviewer F1 | `docs/working/research-2026-12-03-multi-author-setups-research.md:40` | for-author | — | Partly fixed in 6b2ea031; the A1 sentence left over is A12, fixed after pass 2 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Setup E "fits as is" rests on a review E does not do; the health check runs merged code (H1's interim exception), unmapped | Security | Medium | security-reviewer F2 | for-author | — | Fixed (confirmed by pass 2) | — |
| A2 | Answer lines approve merges past the floor; unmapped for B, C and E; "floor keys on paths, not who wrote main" understates main's role | Security | Medium | security-reviewer F3 | for-author | — | Fixed (confirmed by pass 2) | — |
| A3 | Residual R2 (doc-steered loop) not mapped | Security | Medium | security-reviewer F4 | for-author | — | Fixed (confirmed by pass 2) | — |
| A4 | "Next 7" is now the roadmap's Next item 4 | Docs | Stale | Fact-check claim 26 | for-author | — | Fixed (confirmed by pass 2) | — |
| A5 | "The gate reads ... from main" cited to a paragraph that covers only the settings lines | Docs | Mostly accurate | Fact-check claim 6 | for-author | — | Fixed (confirmed by pass 2) | — |
| A6 | `origin/HEAD` is seeded from the remote's default branch, not purely local | Docs | Mostly accurate | Fact-check claim 7 | for-author | — | Fixed (confirmed by pass 2) | — |
| A7 | Hardening item 3's `refs/replace/` half is local; only its ignore-file half travels | Docs | Mostly accurate | Fact-check claim 10 | for-author | — | Fixed (confirmed by pass 2) | — |
| A8 | A teammate's answer-only commit is `answers`, not `other` | Docs | Mostly accurate | Fact-check claim 14 | for-author | — | Fixed (confirmed by pass 2) | — |
| A9 | R1 quote drops "and that is not an answers or records commit" | Docs | Mostly accurate | Fact-check claim 15 | for-author | — | Fixed (confirmed by pass 2) | — |
| A10 | R10 gloss paraphrases check C10's gap, not R10's row | Docs | Mostly accurate | Fact-check claim 17 | for-author | — | Fixed (confirmed by pass 2) | — |
| A11 | Row 69's refusal list was narrowed by row 81 | Docs | Mostly accurate | Fact-check claim 19 | for-author | — | Fixed (confirmed by pass 2) | — |
| A12 | Setup A1 still says R13 to R15 stay out of scope, contradicting §3 | Security / Docs | Medium; Stale | pass 2: security F1, fact-check r2 claim 14 | for-author | — | Fixed (confirmed by pass 3) | — |
| A13 | §5 still calls a shared dev box the one route to R13 to R15 | Docs | Stale | pass 2: fact-check r2 claim 29 | for-author | — | Fixed (confirmed by pass 3) | — |
| A14 | Tracked `.gitattributes` can hide diffs from the review skills (plain `git diff`) and the forge view; unmapped | Security | Medium | pass 2: security F2 | for-author | — | Fixed (confirmed by pass 3) | — |
| A15 | Setup D and question 1 option [4] say nothing to build while a foreign repo's settings run with the owner's credentials | Security | Medium | pass 2: security F3 | for-author | — | Fixed (confirmed by pass 3) | — |
| A17 | Review tooling (code-fact-check execution, review-fix and build-loop test runs) runs outside code before anyone reads it in B, D and E | Security | Medium | pass 3: security F1 | for-author | — | Fixed after pass 3 (not re-reviewed: iteration cap) | — |
| A18 | Question 1's options never build unit 5, or unit 2 for E | Security | Medium | pass 3: security F2 | for-author | — | Fixed after pass 3 (not re-reviewed: iteration cap) | — |
| A19 | Skip signal named one added file; the range adds two | Docs | Stale | pass 3: fact-check r1, r2, r3 | for-author | — | Fixed after pass 3 | — |
| A20 | Four wordings: A1 omits the `origin/HEAD` route; B's gate-input list omits the rest of the floor; pass 2 found two more Medium gaps, not three; the health check is skipped when only chores moved main | Docs | Mostly accurate | pass 3: fact-check r1, r2 | for-author | — | Fixed after pass 3 | — |
| A16 | Six wordings: Q-350 hyphen; H1 exception has no author condition; forge default change reaches later clones only; FENCE_AWK list at 264-275; gate merge by parents, tree and message; import walk adds checkout files | Docs | Mostly accurate | pass 2: fact-check r1, r2, r3 | for-author | — | Fixed (confirmed by pass 3) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | In A2 a teammate's gate and chore merges read as `gate`/`chore`, not `other` | security-reviewer F5 | Low | for-author | — | Fixed |
| C2 | Unit 3's author check misattributes honest merge-resolution, squash and rebase lines | security-reviewer F6 | Low | for-author | — | Fixed |
| C3 | Unit 3 omits `scripts/dev-cycle.sh`; unit 4's hardening doc is on the floor as a working doc, not an instruction file | Fact-check claim 25 scope | Low | for-author | — | Fixed |
| C4 | The owner's review of outside text must read the source diff; bidi, zero-width and collapsed files unlisted | pass 2: security F4 | Low | for-author | — | Fixed |
| C5 | Pass 1's totals (26 claims, 18 verified) cannot be checked: its report was not kept | pass 2: fact-check r1, r2, r3 (Unverifiable) | Low | for-author | — | Won't-Fix (the doc now says the counts come from the in-session report) |
| C6 | Claude Code loading a cloned repo's project settings is product behaviour, not checkable here | pass 2: fact-check r1 (Unverifiable) | Low | for-author | — | Fixed (worded "once Claude Code trusts the folder"; after pass 3 also hedged in setup D) |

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
| performance-reviewer | Diff is copy-only with no logic changes | `git diff --stat` shows two added prose files, one `docs/working/*.md` research doc and this `docs/reviews/` rubric |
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
