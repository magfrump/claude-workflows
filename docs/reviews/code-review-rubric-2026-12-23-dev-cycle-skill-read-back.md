Commit: 0bd28392
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...HEAD` (feat/dev-cycle-skill-read-back) | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS**: no red or amber open; pass 3's fixes, to the research doc only, are not reviewed (three passes is the cap)

Pass 1 (26e12c37, a loop pass, full branch): one fact-check run (32 claims), the security critic and the API-consistency critic.
Pass 2 (91bab84c, a confirming pass, full branch): three fact-check runs (27 merged claims, 85% agreement) and the same two critics. It raised A6 to A10 and C4 to C7.
Pass 3 (0bd28392, full branch after a merge of main, the last confirming pass): three fact-check runs (29 merged claims, none Incorrect, 90% agreement) and the same two critics, with no red and no blocking finding. It raised A11 to A13 and C8 to C11. The loop ends by exit 3: the last pass's amber findings are fixed, with no pass after them. Those fixes change the research doc alone, not the skill or the tests.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A read-back with a hole in the middle passes the rule's check: only the last sentence is looked for, so a middle range that came back short, or an earlier Read of the tail alone, reads as whole (`skills/dev-cycle/SKILL.md:24`) | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | Whole now means no gap from the copy to the last sentence; a short range is read again, and a gap that stays is a stop. Pinned by the test |
| A2 | The research doc says the commits since ecc696df changed only step 7 | Accuracy | Incorrect (doc only) | Fact-check 6 | for-author | — | 🟡 Fixed | Step 10's bullet and the final message named |
| A3 | "cannot tell" is said to mean a broken script, but a DAY with no record yet prints it too, so the watch could file a false repair item | Accuracy | Mostly accurate | Fact-check 20 | for-author | — | 🟡 Fixed | Both places say which one means "run it again later" |
| A4 | The second test's title says the prompt does not load the skill again, which was seen only up to Claude Code 2.1.337 | Accuracy | Mostly accurate | Fact-check 30, API 3 | for-author | — | 🟡 Fixed | The title names the prompt only |
| A5 | Loose facts in the research doc: a word count, a kept wording listed as a change, "the only place that describes", what the script prints | Accuracy | Mostly accurate | Fact-check 9, 10, 13b, 19 | for-author | — | 🟡 Fixed | Each reworded or removed |
| A6 | The research doc says any other "cannot tell" means a broken script, but one of them also comes when only sessions without a dev cycle were summarized, so the watch could file a needless repair item (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:96`, `:119`) | Accuracy | Incorrect (doc only) | Fact-check pass 2, claim 20 (r1 Incorrect, r2 Mostly accurate, r3 Verified) | for-author | — | 🟡 Fixed | Each message now has its own meaning and action |
| A7 | The watch compares the ranges the script prints, which are what was asked for, not what came back; a `+page` range has no end | Accuracy | Mostly accurate | Fact-check pass 2, claim 21 | for-author | — | 🟡 Fixed | Step 4 says what to look up |
| A8 | "the installer's own test" checks that the image holds the file: no test does | Accuracy | Mostly accurate | Fact-check pass 2, claim 19 | for-author | — | 🟡 Fixed | Says what the tests cover and what they do not |
| A9 | The test comment says that what the rule names is where it says, but step 9's land was not checked | Accuracy | Mostly accurate | Fact-check pass 2, claim 8 | for-author | — | 🟡 Fixed | Asserted; red when reworded |
| A10 | "under 3%" is the design's saving, not the skill's cost | Accuracy | Mostly accurate | Fact-check pass 2, claim 24 | for-author | — | 🟡 Fixed | Reworded |
| A11 | "nothing tells it to look" (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:4`): Claude Code's truncation note does | Accuracy | Mostly accurate | Fact-check pass 3, claim 29 | for-author | — | 🟡 Fixed | Fixed after the last pass, unread |
| A12 | "adds the whole skill again (29 of 29)": 16 of the 29 were a session's first load (`:45`) | Accuracy | Mostly accurate | Fact-check pass 3, claim 15 | for-author | — | 🟡 Fixed | Fixed after the last pass, unread. The skill's own sentence is about wakeups and holds |
| A13 | "about 40 lines" is 46 (`:70`) | Accuracy | Mostly accurate | Fact-check pass 3, claim 22 | for-author | — | 🟡 Fixed | Fixed after the last pass, unread |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The test does not pin the check that triggers the second stop, nor the "summary's own mention" clause | API 1 | Minor | for-author | — | 🟢 Fixed: both pinned, each red when removed |
| C2 | The new Wait sentence stands between "with a loop running" and "With none running" | API 2 | Informational | for-author | — | 🟢 Fixed: moved after the paragraph's second wakeup |
| C3 | The test titles do not open with `SKILL.md` as their neighbours do | API 3 | Informational | for-author | — | 🟢 Fixed |
| C4 | The wakeup sentence separates "Otherwise every thread waits" from the case it negates | API pass 2, 1 | Minor | for-author | — | 🟢 Fixed: moved to the first mention of a wakeup |
| C5 | The new tests flatten text without the neighbours' `tr -s ' '` | API pass 2, 2 | Informational | for-author | — | 🟢 Fixed |
| C6 | A Read whose output has left the conversation still counts as "Read" | Security pass 2, 1 | Informational | for-author | — | 🟢 Fixed: "and can still see", pinned |
| C7 | After a failed read-back the rules for the next wakeup are in the missing text | API pass 2, 3 | Informational | for-orchestrator-synthesis | — | 🟢 Accepted: needs the image's own file unreadable; the final message still tells the owner, and the critic recommends no change |
| C8 | A stop after step 10's wait leaves the health check's result unlanded, though step 10 says that land is "never skipped" | Fact-check pass 3 escalation, Security pass 3, 1 | Informational | for-orchestrator-synthesis | — | 🟢 Accepted: the stop wins and fails closed (no recorded result makes the next iteration run the check again); the critic recommends no change |
| C9 | The Rules' stop text speaks of "the line and stderr", which a gap in the text does not have | API pass 3, 1 | Minor | for-author | — | 🟢 Accepted: a rare path with a plain reading; can ride with a later edit |
| C10 | ", all in one message" and the wakeup sentence's reason are not pinned by a test | API pass 3, 2 | Informational | for-orchestrator-synthesis | — | 🟢 Accepted: neighbouring tests pin the operative clause only |
| C11 | No count is given for how often a failing range is read again | Security pass 3 (text) | Informational | for-orchestrator-synthesis | — | 🟢 Accepted: a gap that stays is a stop |

---

## ↩️ Considered Overrides

Scan: pre-filter, 172 of 1150 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/dev-cycle-owner-facing-fixes` / 2026-11-26 | The skill's text grows, read once per iteration | 🟢 Consider → Won't-Fix | the critic recommended accepting it | Inherited: this branch adds about 1,100 characters; not re-flagged |

---

## ✅ Confirmed Good

| Claim | Evidence |
|---|---|
| The rule is whole inside the skill's first 20,000 bytes, and the last sentence occurs once, at the end of the file | Fact-check pass 3, claims 2 and 7, executed; also routed by the security critic in passes 2 and 3 |
| Each clause and place the two tests name turns the named test red when it is removed | Fact-check pass 3, claims 8, 9 and 24, executed in all three runs on copies of the repo |
| Every place the rule names exists, in the order given | Fact-check pass 3, claim 3, static; its scope covers existence and order, not whether a session checks there |

---

## ⚠️ Unverified Findings

- That one default Read returns the missing part in full (fact-check pass 3, claim 16): two runs got it, one was refused for size. The research doc now says so; the rule asks for ranges and treats a refused one as a gap.
- Whether a session follows the rule: no test can show it. The research doc's watch measures it.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose and two small tests that read one file; no logic, query or dependency change | `git diff --stat main...HEAD`: SKILL.md, one `.bats` file, one research doc |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:94-119` | A3, A6, A7 | distinct defects: which message means what, and what a printed range shows |
| 2 | `test/scripts/build-loop-orchestrator.bats:1831-1853` | A4, A9, C1, C3, C5 | distinct defects: a title's claim, unpinned text, naming and flattening form |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
