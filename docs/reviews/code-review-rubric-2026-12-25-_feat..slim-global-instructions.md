Commit: 6fd504cc
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `feat/slim-global-instructions`, full branch against main | **Reviewed:** 2026-12-25 | **Status: 🟡 CONDITIONAL** — A2 waits for the owner's choice

Pass 1 (`--loop-pass`, full branch at 4c6fcff7, 1 fact-check run, security, API consistency, tech-debt triage): 0 red, 6 amber, 10 green. No approval, stop or secrets rule was lost. The main fault was in the reading aid the owner reviews from: it left out 12 smaller changes and said that nothing outside its list changed meaning.

Pass 2 (confirming, full branch at 6fd504cc, 3 fact-check runs, security, API consistency, tech-debt triage, nine submitted claims checked): 0 red, 5 new amber (A7 to A11), 7 new green (C11 to C17). Eight of the nine submitted claims were verified, and the ninth is right apart from its wording. The full health check passed on 6fd504cc (3,032 ok, 0 not ok). Its fixes are read by pass 3, the last.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The rule map said "The rest is shortening or moving", but 12 changes of meaning (U1-U12) were not listed | Documentation | Incorrect | Fact-check 5, 8, 10-14, 16a, 17 | for-author | — | ✅ Fixed | Four were restored in the global file (the full-review check, the tooling gate's scope, "the user asks for" in row 12, a line on pushing); the plugin rule went to the guide. The rest are listed in the map. |
| A2 | The question-entry rules moved from a file a build loop can never merge by itself to one it can, and the map did not say so | Security | Medium | security-reviewer 1 | for-author | — | 🟡 Open | The map now says so and puts it to the owner as choice 2. The setting is in the owner's `docs/dev-cycle.md`, so this branch does not change it. |
| A3 | "Never close an entry by inference" was no longer in view when an entry is closed | Security | Medium | security-reviewer 2 | for-author | — | ✅ Fixed | One sentence is back in the global file. |
| A4 | "Follow the session's own tool instructions" could override the sandbox rule for a failure that does not look like a denial | Security | Medium | security-reviewer 3 | for-author | — | ✅ Fixed | The rule now names "a sandbox or permission failure" and holds whatever the session's instructions say. |
| A5 | Pointers to the question-entry rules named their old home. Convergence: fact-check + API consistency + tech debt | API consistency | Stale; Inconsistent | Fact-check 29, 30; api-consistency-reviewer 1; tech-debt-triage D3 | for-author | `feat/dev-cycle-owner-facing-fixes` (rubric C31): the `main-checkout-files` exception, inherited | ✅ Fixed | `skills/dev-cycle/SKILL.md` (gate code), `chat-synthesis.md` and `docs/audiences/owner.md`. |
| A6 | Loose statements: which headings stay, what the baseline run covered, how the guide's text was edited, which workflows have a pivot section, and which install a change needs | Documentation | Mostly Accurate | Fact-check 2, 3, 23, 26, 27 | for-author | — | ✅ Fixed | — |
| A7 | "Answer a question directly" had no exception, so it conflicted with the rows for questions (3, 4 and 8), and the map said the old file implied it. Narrowing it alone would then conflict with the default row. Convergence: fact-check + API consistency | Documentation | Incorrect; Inconsistent | Fact-check 1b; api-consistency-reviewer 1 | for-author | — | ✅ Fixed | The sentence and the default row changed together, in the global file and `guides/workflow-selection.md`; the map names the risk. |
| A8 | The interim push permission covered repos that never push and shared branches, and reached sessions that don't know their mode | Security | Medium | security-reviewer 1, 2 | for-author | — | ✅ Fixed | Narrowed to what the old file implied: pushing the feature branch made for a draft PR. The map gives the owner three options and says that away is a subagent's default. |
| A9 | `guides/skill-creation.md` still told authors to add every skill to the routing table | API consistency | Inconsistent | api-consistency-reviewer 2 | for-author | — | ✅ Fixed | — |
| A10 | The map left out the dropped preference for WebFetch, the wider Review Artifacts scope and row 2's dropped cues, and miscounted what moved or stayed | Documentation | Mostly Accurate | Fact-check 2, 3, 11, 12 | for-author | — | ✅ Fixed | The web-fetch preference is back in the global file; the rest are listed. |
| A11 | Small slips: a guide's sync command printed a plugin name, an old line reference in the owner profile, the roadmap's status, "under 13 KB", and three loose phrases | Documentation | Stale; Mostly Accurate | Fact-check 4-10 | for-author | — | ✅ Fixed | 8b is a commit message, true as the map now words it; nothing to edit. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | /away did not say whether it may push. Convergence: fact-check + security + API consistency | Fact-check U4; security-reviewer 4; api-consistency-reviewer 5 | Informational; Minor | for-author | — | Fixed, with an interim rule; the owner's choice 1 in the map |
| C2 | "For a question or a small edit, just do it" could be read as acting on a question | security-reviewer 5 | Informational | for-author | — | Fixed |
| C3 | Row 9's wider trigger was not carried to the guide, AGENTS.md and GEMINI.md | api-consistency-reviewer 2 | Minor | for-author | — | Fixed |
| C4 | The health check would warn on every run about skills left out on purpose | api-consistency-reviewer 3; tech-debt-triage D2 | Minor | for-author | — | Fixed, with a test that fails on the old code |
| C5 | The interview profile quoted the old size | api-consistency-reviewer 4 | Minor | for-author | — | Fixed |
| C6 | The plugin list's punctuation differed from its neighbours' | api-consistency-reviewer 6 | Informational | for-author | — | Fixed |
| C7 | Nothing stopped the file growing back | tech-debt-triage D1 | Low | for-author | — | Fixed: a test fails above 15,000 bytes |
| C8 | Nothing records whether a session opened the question guide | tech-debt-triage D4 | Medium (advisory) | for-orchestrator-synthesis | — | Deferred: a roadmap Idea |
| C9 | AGENTS.md and GEMINI.md keep the longer wording | tech-debt-triage D5 | Low | for-author | — | Won't-Fix: on purpose, now said in decision-log row 98 |
| C11 | The workflow guide's tree had no question for row 12. Convergence: API consistency + tech debt | api-consistency-reviewer 3; tech-debt-triage D2 | Minor | for-author | — | Fixed |
| C12 | The section other projects copy refers to approval rules outside it | api-consistency-reviewer 4 | Minor | for-author | — | Fixed |
| C13 | The closing rule was worded more strictly in the global file than in the guide | api-consistency-reviewer 5 | Informational | for-author | — | Fixed; the `docs/thoughts/` difference is on purpose |
| C14 | The setting in choice 2 covers one of the three guides that received rules | security-reviewer 3 | Informational | for-author | — | Fixed: the map says so |
| C15 | The owner's answers to the two choices were to be recorded nowhere lasting | tech-debt-triage D1 | Low | for-author | — | Fixed: in the roadmap item's merge steps |
| C16 | The size limit's headroom, the rules stated twice, the map's lifespan | tech-debt-triage D3, D4, D5 | Low | for-orchestrator-synthesis | — | Won't-Fix: the critic recommends carrying them |
| C17 | Unverifiable from here: what other agents load, pass 1's count of 12, the live allowlist | Fact-check 26, 27, 28 | Unverifiable | for-orchestrator-synthesis | — | Fixed for the first (reworded); the others stand. The new gate 13 test (24) passed in the full health check |
| C10 | The first draft's size could not be checked from history | Fact-check 4b | Unverifiable | for-author | — | Fixed: the sentence is gone |

---

## ↩️ Considered Overrides

Scan: pre-filter, 184 of 1189 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/dev-cycle-owner-facing-fixes` / 2026-11-25 | The `main-checkout-files` entry keeps its paste apart, against the rule that terminal entries share one paste | 🟢 Consider → Defer | The skill states its reason | Inherited: the rule moved to a guide unchanged; not re-flagged. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Every item that needs approval in either mode is kept | ✅ Confirmed | `global-instructions/CLAUDE.md` — "force-push, `git reset --hard`, dropping database tables, deleting branches", compared item by item with old lines 223-225 | Submitted claims S1, S2 | for-orchestrator-synthesis |
| "Gloss every reference" is unchanged | ✅ Confirmed | A script compared the two texts: "gloss same True" | Fact-check 19 | for-orchestrator-synthesis |
| Decision-tree rows keep their numbers and order | ✅ Confirmed | All 12 rows compared; `workflows/parallel-worktrees.md`, the batch hook and README.md name rows 2, 6, 7 and 11 | Fact-check 19; api-consistency-reviewer | for-orchestrator-synthesis |
| No pointer to a removed heading is broken | ✅ Confirmed | A search for the seven removed headings gave 6 hits: 2 are their new homes, 1 is an evidence list, 3 are prose that still holds | Submitted claim S6 | for-orchestrator-synthesis |
| No workflow or skill tells a session to push the default branch | ✅ Confirmed | `git grep` for "push" over `workflows/` and `skills/`: 50 lines, all read | Submitted claim S7 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence was located at the cited lines.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | No content in its domain, both passes | `git diff --stat`: Markdown, two test files, and one comparison removed from `scripts/health-check.sh` |
