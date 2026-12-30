Commit: 27b8024c
Fact-check runs: 1, 1

# Code Review Rubric

**Scope:** research/fact-check-replicates-yield (`main...HEAD`), text-only at 27b8024c | **Reviewed:** 2026-12-29 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Two passes made. A third is due, since pass 2 raised five Must Address items in the text this branch delivers. Rows A1 to A7 and C1 to C9 are from pass 1, with line numbers at bfcc9d97; the rest are from pass 2, at 27b8024c. The reports beside this file are those of the last pass; pass 1's are in git at 27b8024c.

Fix-commit drift check: `bfcc9d97..f540145e`, 0 findings, one note on the September date, which is right (Q-087, the question on how many fact-checks the last pass makes, was answered 2026-09-28).

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The doc says the rubrics record 228 passes of three runs and that 78 have no report. The script adds up the `Fact-check runs:` line of every rubric, and a later day's file repeats that line, so some passes count twice (`:33`) | Fact-check | Incorrect (high), text only | Fact-check claim 9 | for-author | — | ✅ Fixed: f540145e | The script now drops a repeated list: 217 passes, about 70 without a report. |
| A2 | "About 109M tokens, or 30M to 48M for each red" rests on 228 (`:133`) | Fact-check | Incorrect (high), text only | Fact-check claim 18 | for-author | — | ✅ Fixed: f540145e | About 104M, 28M to 45M, from 217. |
| A3 | Setting aside only the 4 single-run reds that others named gives 6, not 5 (`:10`) | Fact-check | Mostly accurate | Fact-check claim 3 | for-author | — | ✅ Fixed: f540145e | The sentence now names the two two-run reds as well. |
| A4 | "True loss" bounds only what the reviewed pass would have missed (`:79`) | Fact-check | Mostly accurate | Fact-check claim 12 | for-author | — | ✅ Fixed: f540145e | Reworded; a later pass may still catch some. |
| A5 | The owner question says 29 reds came from such passes, without the limit "whose runs are known" (`:477`) | Fact-check + API consistency | Mostly accurate | Fact-check claim 27; api-consistency 4 | for-author | — | ✅ Fixed: f540145e | The limit is in the question. |
| A6 | The owner question says every confirming pass makes three runs, though a text-only change makes one, and does not say whether an answer covers middle passes (`:477`, `:3`) | API consistency | Inconsistent | api-consistency 1 | for-author | — | ✅ Fixed: f540145e | Both are stated in the question; line 3 names the text-only case. |
| A7 | The options table lacks "Cost to you" and "If it's wrong", and has no interim line (`:479-483`) | API consistency | Inconsistent | api-consistency 2 | for-author | — | ✅ Fixed: f540145e | Four columns and an interim line. |
| A8 | The script misses three merged reports of three-run passes: 153 passes in 99 builds, not 150 in 96 (`:25-30`) | Fact-check | Incorrect (high), text only | Fact-check claim 6 | for-author | — | ✅ Fixed: e3012718 | File filter and header test corrected, output reprinted. No red or full-report figure moved. |
| A9 | Four ambers count "Incorrect in 1 of 3 runs" as the number of runs that reported (`:11`, `:75-77`) | Fact-check | Mostly accurate | Fact-check claim 4 | for-author | — | ✅ Fixed: e3012718 | The script skips a count of one severity; 32%, not 33%. |
| A10 | 219 recorded passes of three runs, not 217: one rubric writes the sum, 7 (`:33`) | Fact-check | Mostly accurate | Fact-check claim 8 | for-author | — | ✅ Fixed: e3012718 | Corrected with the tokens that rest on it. |
| A11 | 72 of 75 reports match their own stated agreement, not 71 (`:146`) | Fact-check | Mostly accurate | Fact-check claim 21 | for-author | — | ✅ Fixed: e3012718 | Corrected. |
| A12 | The owner question covers last and middle passes together and does not name the mixed choice (`:484`) | API consistency | Inconsistent | api-consistency 1 | for-author | — | ✅ Fixed: e3012718 | The question names it and says why it is not offered: its loss was not measured. |
| A13 | Commit f540145e's message says 217 passes; it is 219 | Fact-check | Mostly accurate | Fact-check claim 26 | for-author | — | Accepted-immutable | [auto: code-review] Commit message; history is not rewritten. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The question leaves out that both cuts fail the rule for review cuts (S7, `docs/constraints.md`) and that most single-run reds were checks that passed wrongly | security-reviewer 1 | Informational | for-author | — | ✅ Fixed: f540145e |
| C2 | Red, weighted tokens and the September decision (Q-087) are not explained inside the question | api-consistency 3 | Minor | for-author | — | ✅ Fixed: f540145e |
| C3 | The ranges and the limit of the count are not explained inside the question | api-consistency 4 | Minor | for-author | — | ✅ Fixed: f540145e |
| C4 | "Critic" and "other reviewer" name one thing | api-consistency 5 | Minor | for-author | — | ✅ Fixed: f540145e |
| C5 | The printed output says "rows" where it counts claims | api-consistency 6 | Minor | for-author | — | ✅ Fixed: f540145e |
| C6 | No four-line header and no `Files read` section | api-consistency 7 | Informational | for-author | — | Won't-Fix: the brief sets the opening and the ending, and the critic asks for no change |
| C7 | The brief's status line is still open | api-consistency 8 | Informational | for-author | — | 🟢 Open: changes in the closing commit |
| C8 | The ten reports compared with their own stated agreement are not named | Fact-check claim 21 | Unverifiable | for-author | — | ✅ Fixed: f540145e; all 75 full reports compared, 71 match |
| C9 | What the build agent read by hand is not recorded | Fact-check claim 23 | Unverifiable | for-author | — | ✅ Fixed: f540145e; the doc says when the output names a hand reading. The fact-check's own samples agree |
| C10 | The rate as the code-review skill defines it is not among those given | api-consistency 2 | Minor | for-author | — | ✅ Fixed: e3012718 |
| C11 | The September price and today's price are on scales that may differ | api-consistency 3 | Minor | for-author | — | ✅ Fixed: e3012718 |
| C12 | The question has no `Read:` and no `If the answer differs:` line | api-consistency 4 | Minor | for-author | — | ✅ Fixed: e3012718 |
| C13 | The question leaves out faults that would be seen but rated lower | security-reviewer 1 | Informational | for-author | — | ✅ Fixed: e3012718 |
| C14 | `git blame` in the script runs a configured textconv command (out of scope by S1, `docs/constraints.md`) | security-reviewer 2 | Informational | for-author | — | ✅ Fixed: e3012718 |
| C15 | The 24 sampled rows are not named | Fact-check claim 23 | Unverifiable | for-author | — | ✅ Fixed: e3012718 |
| C16 | No `Files read` section | api-consistency 5 | Informational | for-author | — | Won't-Fix: as C6 |

---

## ↩️ Considered Overrides

Scan: pre-filter, 91 of 1222 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The printed script reproduces the printed output, less the list of reds, at the commit the doc names | ✅ Confirmed | `docs/working/research-2026-12-29-fact-check-replicates-yield.md:172`: "Save the block as `count.py` and run"; FC claim 20 (executed) | Fact-check | for-orchestrator-synthesis |
| 11 of 29 reds were reported by one run, 4 by two, 14 by three | ✅ Confirmed | `docs/working/research-2026-12-29-fact-check-replicates-yield.md:9`: "11 of the 29 were found by one run only"; FC claims 2 and 14 (executed) | Fact-check | for-orchestrator-synthesis |
| Agreement on untouched code in the last pass is 86% of 154 claims | ✅ Confirmed | `docs/working/research-2026-12-29-fact-check-replicates-yield.md:58`: "86% over 154 claims in 33 builds"; FC claim 5 (executed) | Fact-check | for-orchestrator-synthesis |
| The 24 replicate agents of the seven builds used 11.52M weighted tokens of 43.78M | ✅ Confirmed | `docs/working/research-2026-12-29-fact-check-replicates-yield.md:125`: "11.52M weighted tokens"; FC claim 17 (executed) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | text-only scope | The text-only command printed `text-only`; the diff is one new `.md` file |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `docs/working/research-2026-12-29-fact-check-replicates-yield.md:477-483` | A5, A6, A7, C1, C2, C3 | one cause, the question was not written to stand alone; fixed in one edit, no further defect |
| 2 | `docs/working/research-2026-12-29-fact-check-replicates-yield.md:480-496` | A12, C11, C12, C13 | separate gaps in one text, fixed together; no combined defect |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
