Commit: 2ba463f6
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** fix/review-briefs-installed-skills, main...HEAD | **Reviewed:** 2026-12-24 | **Status: 🟡 PASSES WITH NOTES** — 0 red; every amber fixed. Pass 3 (2ba463f6, full branch, three fact-check runs, submitted claims checked) was the last one allowed and raised four ambers, all in the research doc. No review pass has read their fixes, so there is no `Loop closed` line; a drift check over the fix commit did, and its three findings are settled. Single-sample review; absence of findings is not an attestation

Reviewer skill files: every review agent was given its installed file under `/home/node/.claude/skills/`, none from this branch.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The fallback let any reviewed repo's own `skills/<name>/SKILL.md` become a reviewer's instructions, where main skipped the critic (`skills/code-review/SKILL.md:48`) | Security | Medium | security-reviewer 1 | for-author | — | Fixed | 8235ea29: checkout only in claude-workflows, else skip and name the gap |
| A2 | Files a skill names by bare path (`guides/skill-recovery.md`) were not covered, and no dispatch step passed the linked-files rule on (`skills/code-review/SKILL.md:45`) | Security | Medium | security-reviewer 2 | for-author | — | Fixed | 8235ea29: "links to or names", and a clause in all four dispatch steps |
| A3 | The fallback line had no fixed form and neither rubric format mentioned it (`skills/code-review/SKILL.md:50`) | API consistency | Inconsistent | api-consistency-reviewer 1 | for-author | — | Fixed | 8235ea29: `Skill file:` line, named beside both templates |
| A4 | "132 of those 141" counted one loop that named only a relative path (research doc :21) | Accuracy | Mostly Accurate | Fact-check 5 | for-author | — | Fixed | 8235ea29 |
| A5 | The loop prompt names no `SKILL.md` but does name `references/rubric.md` by a relative path (research doc :27) | Accuracy | Mostly Accurate | Fact-check 7b, security-reviewer 5 | for-author | — | Fixed | 8235ea29: said, and listed for the dev cycle |
| A6 | A quotation dropped a word (research doc :49) | Accuracy | Mostly Accurate | Fact-check 13 | for-author | — | Fixed | 8235ea29 |
| A7 | H2 was given as "named" only, though it also says "refuses" (research doc :53) | Accuracy | Mostly Accurate | Fact-check 14 | for-author | — | Fixed | 8235ea29 |
| A8 | The count recipe printed neither the paths nor the start times its reading steps need (research doc :146) | Accuracy | Mostly Accurate | Fact-check 20b, performance-reviewer 1 | for-author | — | Fixed | 8235ea29 |
| A9 | The dispatch clause covered every file a skill names, so project files such as `docs/reviews/hallucination-patterns.md` were sent to an installed copy that lacks them (`skills/code-review/SKILL.md:491` and three more steps) | API consistency | Inconsistent | api-consistency-reviewer 1, security-reviewer 2, performance-reviewer 1, Fact-check 18 | for-author | — | Fixed | 9b3ee059: the clause lists the own folders and leaves `docs/` to the project |
| A10 | With no installed copy, a skill's own files still "come from the installed copy", so a checkout's could be used unnamed (`skills/code-review/SKILL.md:45`) | Security | Medium | security-reviewer 1, api-consistency-reviewer 2 | for-author | — | Fixed | 9b3ee059: they come from the same copy, and its line covers them |
| A11 | A quotation was not the old text (research doc :20, :26) | Accuracy | Mostly Accurate | Fact-check 4 | for-author | — | Fixed | 9b3ee059: quote cut to "this session loaded" |
| A12 | "it is Gate 1h's old behaviour" (research doc :61) | Accuracy | Mostly Accurate | Fact-check 9 | for-author | — | Fixed | 9b3ee059: "has the shape of", with the differences |
| A13 | The residual risk named only a newly added critic (research doc :61) | Accuracy | Mostly Accurate | Fact-check 10, security-reviewer 3 | for-author | — | Fixed | 9b3ee059: no installed skills, and a skill loaded from the reviewed repo, are named too |
| A14 | "every dispatch step links it" is four of five (research doc :64) | Accuracy | Mostly Accurate | Fact-check 11, api-consistency-reviewer 5 | for-author | — | Fixed | 9b3ee059: says four, and how the fifth gets the rule |
| A15 | The loop prompt "does name" `rubric.md`, but only 3 of the 13 loops' prompts did (research doc :27) | Accuracy | Mostly Accurate | Fact-check 5 | for-author | — | Fixed | 6b18ca92: says 3 of 13; recounted for the drift check |
| A16 | Three agents, not four, opened a file under a checkout's `references/` (research doc :33) | Accuracy | Mostly Accurate | Fact-check 8 | for-author | — | Fixed | 6b18ca92: 3 agents, 4 opens |
| A17 | A critic the branch adds does not run by default, so the residual risk was overstated (research doc :61) | Accuracy | Mostly Accurate | Fact-check 13 | for-author | — | Fixed | 6b18ca92: "if the user includes it" |
| A18 | Four of the nine loops that read `code-review` as a file had a prompt without `/code-review` (research doc :86) | Accuracy | Mostly Accurate | Fact-check 18 | for-author | — | Fixed | 6b18ca92: says so; recounted for the drift check |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | No place in the order for a critic the user names from elsewhere | api-consistency-reviewer 2 | Minor | for-author | — | Fixed (8235ea29) |
| C2 | "Exists in neither copy" against three places | api-consistency-reviewer 3 | Minor | for-author | — | Fixed (8235ea29) |
| C3 | Plan-summary steps did not list the disclosure | api-consistency-reviewer 4 | Minor | for-author | — | Fixed (8235ea29) |
| C4 | Pins missed the linked-files sentence and the fallback order | security-reviewer 3, Fact-check 19 | Low | for-author | — | Fixed (8235ea29) |
| C5 | H1 missing from the design choice's constraints | security-reviewer 4 | Informational | for-orchestrator-synthesis | — | Fixed (8235ea29) |
| C6 | Router skills still offer this repo's own workflow files | api-consistency-reviewer 5 | Informational | for-orchestrator-synthesis | — | Acknowledged: outside the brief; research doc, search item 1 |
| C7 | `~/.claude/skills` link is writable by the session user, out of scope (constraints S1) | security-reviewer 6 | Informational | for-orchestrator-synthesis | — | Acknowledged: needs a hostile loop |
| C8 | About 1 KB more text per skill load; 0.45 s more test time | performance-reviewer 2, 3 | Informational | for-orchestrator-synthesis | — | Acknowledged: no action asked |
| C9 | The folder list omitted `workflows/` | api-consistency-reviewer 3, Fact-check 18 | Minor | for-author | — | Fixed (9b3ee059) |
| C10 | Neither chat format has a place for the `Skill file:` line | api-consistency-reviewer 4 | Minor | for-orchestrator-synthesis | — | Fixed in draft-review (9b3ee059); `chat-synthesis.md` is outside the brief and listed in the research doc, search item 4 |
| C11 | The last fallback meets H1 (reviewer rules come from a copy the change cannot edit) by disclosure only; the target branch's copy is stronger | security-reviewer 3 | Low | for-orchestrator-synthesis | — | Acknowledged: the research doc gives the reason; revisit if a container without installed skills reviews this repo |
| C12 | A hostile loop could repoint `~/.claude/skills` or name its own path, out of scope (constraints S1) | security-reviewer 4 | Informational | for-orchestrator-synthesis | L793 | Acknowledged: needs a hostile loop |
| C13 | 1.5% and 4.2% more text in the two skills | performance-reviewer 2 | Informational | for-orchestrator-synthesis | — | Acknowledged: no action asked |
| C14 | draft-review's empty-scan line could drop the `Skill file:` line | api-consistency-reviewer 1 | Minor | for-author | — | Fixed (6b18ca92), pinned |
| C15 | A path the user names counts only when there is no installed copy | api-consistency-reviewer 2 | Minor | for-author | — | Acknowledged: a small open question, listed in the research doc under "For the dev cycle"; revisit when either skill's rule section is next edited |
| C16 | "Skip that skill" also covers the required fact-checker | api-consistency-reviewer 3 | Minor | for-author | — | Acknowledged: a small open question, listed in the research doc under "For the dev cycle"; revisit when either skill's rule section is next edited |
| C17 | `chat-synthesis.md` has no place for the line | api-consistency-reviewer 4 | Informational | for-orchestrator-synthesis | — | Acknowledged: outside the brief; research doc, search item 4 |
| C18 | The `docs/` clause names no revision; `docs/UI_LAYOUT_GUIDELINES.md` sets review rules | security-reviewer 1 | Low | for-author | — | Acknowledged: a small open question, listed in the research doc under "For the dev cycle"; revisit when either skill's rule section is next edited |
| C19 | An old install whose `~/.claude/skills` links into the checkout counts as installed | security-reviewer 2 | Low | for-author | — | Acknowledged: a small open question, listed in the research doc under "For the dev cycle"; revisit when either skill's rule section is next edited |
| C20 | The "no other copy is offered" case catches only the old wording | security-reviewer 3 | Informational | for-author | — | Acknowledged: the brief asks that the old wording fail; do not cite the case as more |
| C21 | A hostile loop could repoint the link, out of scope (constraints S1) | security-reviewer 4 | Informational | for-orchestrator-synthesis | L793 | Acknowledged: as C12 |
| C22 | The own-files rule is written three times per skill, under 100 tokens | performance-reviewer 1 | Informational | for-orchestrator-synthesis | — | Acknowledged: no action asked |

---

## ↩️ Considered Overrides

Scan: pre-filter, 190 of 1150 rows

| Log row | Prior decision | Bears on |
|---|---|---|
| L793 (2026-10-13, `feat/build-loop-u4b1`) | Deferred: a loop could repoint the uid-owned `~/.claude/scripts` link; "no new capability" | C7, C12, C21: the same mechanism for `~/.claude/skills` |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The installed skill, pattern, guide and workflow folders are root-owned and not writable by the session user in this container (the links to them are the session user's) | ✅ Confirmed | `find -L` over the four: 0 entries not owned by root, 0 writable (`code-fact-check-submitted-claims` report, claim 28) | Fact-check 28, security-reviewer | for-orchestrator-synthesis |
| At 2ba463f6 the changed test file passes, and its five new cases fail with main's skill text | ✅ Confirmed | `bats test/skills/subagent-context-delivery.bats`: 9 of 9; with `skills/` from main, cases 5 to 9 fail | Fact-check 20, 29 | for-orchestrator-synthesis |
| All four main dispatch steps link the copy rule | ✅ Confirmed | `skills/code-review/SKILL.md:489`, `:919`, `skills/draft-review/SKILL.md:194`, `:261` — "[Which copy an agent follows](#which-copy-an-agent-follows)" | Fact-check 15 | for-orchestrator-synthesis |
| A `Skill file:` line under Scope leaves the merge gate's rubric reading unchanged | ✅ Confirmed | `rubric_parse` output is byte-identical with and without the line | Fact-check 23, 24 | for-orchestrator-synthesis |

Pass 2's two routed endorsement claims had Stage 1 verdicts already, so the submitted-claims stage was not run for them.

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
| 1 | `skills/code-review/SKILL.md:41-52` | A1, A2, A3, C1 | distinct defects: each states its own mechanism and fix |
| 2 | `skills/code-review/SKILL.md:45-55`, `:491` | A9, A10, C9 | distinct defects in one sentence and its copies; A9 and A10 came in with A2's fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
