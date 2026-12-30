Commit: efb36bd4
Fact-check runs: 1, 1, 1

# Code Review Rubric

**Scope:** `main...fix/later-no-stops-build`, full branch, text-only at e07051ef | **Reviewed:** 2026-12-29 | **Status:** 🟡 no red open; ships with two documented ambers, A2 and A18

Pass 1 read bd967e03 and raised R1, A1-A7 and C1-C4; its fixes are 79393d39. Pass 2 read 28a5b286, found those fixes in place, raised no red, and raised A8-A12, A13 and C5-C9; its fixes are 93f6ef30. Five of its ambers are in the delivered text, so a third pass was due. Pass 3 read efb36bd4, found those fixes in place, raised no red, and raised A14-A18 and C10-C11; its fixes are e07051ef. The fix-commit drift check found one unclear pointer after pass 1 (fixed), nothing after pass 2, and one unclear count in the research doc after pass 3 (fixed with this rubric).

Outcome: the loop ended on its last pass, the third, with documented known issues (exit condition 2). No pass read the fixes to A14, A15, A16 and A17; the pinned tests passed after them, and each new phrase fails the tests when it is taken out.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | A "no" held in the go question's own entry is missed: a [2] beside a malformed answers file prints a `skip` that names no `drop`, and words that say stop print `keep` or `unrecognized`, so the merge goes ahead | Correctness | Incorrect (high), behavioral on a text-only scope; Medium (security) | fact-check 3, security 1, api-consistency 2 | `skills/dev-cycle/SKILL.md:929` | for-author | — | Fixed: 79393d39 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A no in words given in session stops the run and not the merge | Correctness | Medium | security 2 | for-author | — | Fixed: 79393d39 | Pass 1 left such words unwritten; A8 closes that |
| A2 | No script enforces the go check: `--merge` and `--prompt` accept an open brief whose go was taken back | Enforcement | Medium | security 5, fact-check 7 | for-orchestrator-synthesis | — | Acknowledged | Out of the brief's scope. Follow-up for the cycle to file: the research doc's "For the dev cycle", item 3, and the ready marker. Revisit when a cycle record shows a merge or a run after a no |
| A3 | The check's timing leaves out the filing of a merge entry, and the bullet that files one has no pointer to it | Order | Mostly accurate; Inconsistent; Low | fact-check 5, api-consistency 3, security 4 | for-author | — | Fixed: 79393d39 | — |
| A4 | A `skip` that names a `drop` fits both `held:` and `answer not read:` on the `10.` line | Labels | Mostly accurate; Inconsistent | fact-check 17, api-consistency 1 | for-author | — | Fixed: 79393d39 | — |
| A5 | Two rows of the research doc's case table say more than the skill does | Accuracy, own record | Mostly accurate | fact-check 9 | for-author | — | Fixed: 79393d39 | Fixed in the skill, which now says both |
| A6 | The research doc says a `skip` always names both answers | Accuracy, own record | Mostly accurate | fact-check 2 | for-author | — | Fixed: 79393d39 | — |
| A7 | "Only the newest" stands beside "older ones too", and nothing says which ID an older entry's no carries | Wording | Mostly accurate; Minor | fact-check 14, api-consistency 4 | for-author | — | Fixed: 79393d39 | — |
| A8 | A no given in words in session is not written down, so the next session merges past it | Correctness | Medium | security 1 of pass 2 | for-author | — | Fixed: 93f6ef30 | — |
| A9 | An approved merge does not read its own entry's words for a no, such as "wait" beside a recorded [1]; older than this branch | Correctness | Medium | security 2 of pass 2 | for-orchestrator-synthesis | — | Fixed: 93f6ef30 | — |
| A10 | A `drop` older than an approved merge entry has two actions: close the brief, or merge | Correctness | Mostly accurate; Inconsistent; Low | fact-check 5, api-consistency 2, security 3 of pass 2 | for-author | — | Fixed: 93f6ef30 | The merge entry's [1] wins |
| A11 | The go check reads answers-file lines older than the question, which the answer check passes over | Correctness | Mostly accurate; Minor; Low | fact-check 6, api-consistency 3, security 4 of pass 2 | for-author | — | Fixed: 93f6ef30 | — |
| A12 | Nothing on main shows when a no in session came, so a later [1] may never clear it | Correctness | Inconsistent | api-consistency 1 of pass 2 | for-author | — | Fixed: 93f6ef30 | — |
| A13 | Three loose sentences in the branch's own records: when words print `keep`, which questions a malformed file reaches, and "filed" for a follow-up not filed yet | Accuracy, own record | Mostly accurate | fact-check 2, 7, 15 of pass 2 | for-author | — | Fixed: 93f6ef30 | — |
| A14 | The go check reads every line under an entry's answer, which takes in the cycle's own text; read literally, every go is a no and nothing self-merges | Correctness | Mostly accurate; Inconsistent; Medium | fact-check 11, api-consistency 2, security 2 of pass 3 | for-author | — | Fixed: e07051ef | Only the owner's words count |
| A15 | "Don't merge" said in session about a merge entry already answered [1] is not written down, so the next session merges | Correctness | Medium | security 1 of pass 3 | for-author | — | Fixed: e07051ef | — |
| A16 | Quoted stop words are lifted by one answer on one entry only; what a [3] or a merge entry's answer does to them is not said | Correctness | Mostly accurate; Inconsistent; Low | fact-check 14, api-consistency 1, security 3 of pass 3 | for-author | — | Fixed: e07051ef | The critics disagreed on a [3]: security kept the branch held, API consistency released it. Held was chosen, since a hold is not leave to merge |
| A17 | The research doc says the answer check passes over an old line; it does so only when the whole file is older | Accuracy, own record | Mostly accurate | fact-check 3 of pass 3 | for-author | — | Fixed: e07051ef | — |
| A18 | The message of 93f6ef30 says "five of these findings" for five ambers, and leaves out A13 | Accuracy, own record | Mostly accurate | fact-check 18 of pass 3 | for-author | — | Won't-Fix: override-log row | The branch may only add commits, so the message stays; this rubric has it right |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The final message asks for the answer in session, which does not clear a hold that rests on a file line | security 3 | Low | for-author | — | Fixed: 79393d39 |
| C2 | "Held" covers both a [3] and a no, and the final message's list of held briefs could take in both | api-consistency 5 | Minor | for-author | — | Fixed: 79393d39 |
| C3 | "A later [1] is the go" lacks "in session" | api-consistency 6 | Informational | for-author | — | Fixed: 79393d39 |
| C4 | A go line deleted from its answers file stops runs and not the merge | security 6 | Informational | for-orchestrator-synthesis | — | Won't-Fix: override-log row |
| C5 | "Names that no" gives no place in the merge entry | api-consistency 4 of pass 2 | Minor | for-author | — | Fixed: 93f6ef30 |
| C6 | A no is quoted in the final message and not in the record | api-consistency 5 of pass 2 | Minor | for-author | — | Fixed: 93f6ef30 |
| C7 | Five sentences the fixes rely on have no test | api-consistency 6 of pass 2 | Informational | for-author | — | Fixed: 93f6ef30 |
| C8 | No rule for a running loop when the owner says stop in words in session | security 5 of pass 2 | Low | for-author | — | Fixed: 93f6ef30 |
| C9 | "Wherever it is written" means committed on main | security 6 of pass 2 | Informational | for-author | — | Fixed: 93f6ef30 |
| C10 | A no given between a merge entry's filing and its [1] still stops that merge | security 4 of pass 3 | Low | for-orchestrator-synthesis | — | Won't-Fix: override-log row |
| C11 | The quoted line has no rule for a comment opener in the owner's words | api-consistency 3 of pass 3 | Informational | for-author | — | Won't-Fix: override-log row |

---

## ↩️ Considered Overrides

Scan: pre-filter, 303 of 1222 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| When an entry and an answers file read as two different options, the check prints a `skip` that names both | ✅ Confirmed | `scripts/lib/dev-cycle-read.sh` row 19, "its entry in $where reads $hit but $src reads $fr"; five pairs run | fact-check 13 (executed) | for-orchestrator-synthesis |
| The self-merge bullet puts the go check before the `--merge` command | ✅ Confirmed | `skills/dev-cycle/SKILL.md` step 7: "make the go check first (above), which a no fails, then `--merge BRIEF --expect TIP`" | fact-check 17 (static, the order in the text) | for-orchestrator-synthesis |
| One malformed answers file with no readable no prints a `skip` that, by the text, stops no merge | ✅ Confirmed | `skills/dev-cycle/SKILL.md` step 7: "one malformed file must not stop every merge" | fact-check 19 (executed) | for-orchestrator-synthesis |
| No script in `scripts/`, `hooks/` or `devcontainer-config/` parses the `Applied:` words or the `10.` labels | ✅ Confirmed | a search for `Applied:`, `redispatch`, `awaiting go` and `answer not read` there finds no parser | fact-check 22 (static, those three folders) | for-orchestrator-synthesis |
| A quoted line under an answered go entry passes the cycle's edit check, and the entry still reads `keep` | ✅ Confirmed | `scripts/build-loop.sh`: the check compares only headings, `**Needs:**` lines and answer lines | fact-check 21 of pass 3 (executed, both questions files) | for-orchestrator-synthesis |
| The same holds under an answered merge entry | ✅ Confirmed | `scripts/build-loop.sh:2751`, "if (o[id] == nw[id]) continue" | fact-check 25 of pass 3 (executed, `questions.md` only) | for-orchestrator-synthesis |
| A quote that opens an HTML comment and does not close it on its line is refused before it lands | ✅ Confirmed | `scripts/build-loop.sh:3101`, "--check-answer refuses its $k copy whole" | fact-check 24 of pass 3 (executed, `--cycle-diff` only) | for-orchestrator-synthesis |

Pass 1's seven routed claims were checked in pass 2's fact-check, all Verified. Pass 2's two were checked in pass 3's fact-check and pass 3's three in a separate check after it (Stage 2.5, not counted above): all Verified. The rows from fact-check 13, 17, 19 and 22 cite pass 2's report, at efb36bd4.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | text-only scope | the scope command prints `text-only` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md:926-938` | R1, A1, A3, C1 | distinct defects: each states its own gap and fix |
| 3 | `skills/dev-cycle/SKILL.md:925-939` at 28a5b286 | A8, A10, A11, A12, C5, C6, C9 | distinct defects: each names its own clause and wording |
| 4 | `skills/dev-cycle/SKILL.md:1224-1234` at efb36bd4 | A15, A16, C11 | distinct defects: a missing home for words on a merge entry, what lifts quoted words, and an escape |
| 2 | `skills/dev-cycle/SKILL.md:1650-1655` | A4, C2 | distinct defects: one state with two labels, and one word with two meanings |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see "Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
