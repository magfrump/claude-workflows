Commit: 10ad1c6d
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...HEAD` (research/fix-discipline-passes) | **Reviewed:** 2026-12-22 | **Status: 🟡 PASSES WITH NOTES** — 0 red; every amber fixed. Pass 3 was the cap and was not clean, so its fixes have had no review pass of their own and there is no `Loop closed` line. Single-sample review; absence of findings is not an attestation

Pass 1 (80416c5d, a loop pass over the whole branch) ran one fact-check, the security, performance and tech-debt critics. The agents returned their reports as messages, so this rubric is the record.

Pass 2 (3b7482f2, the whole branch, no `--loop-pass`) ran three fact-checks (23 to 33 claims each; the table and printed output reproduced byte for byte in all three) and the same three critics. It raised A12 to A22. Its main result: the lever picked after pass 1 rested on passes where no critic had run. The lever section was rewritten around another candidate, so a third pass reads it.

Pass 3 (10ad1c6d, the whole branch, no `--loop-pass`, the last the cap allows) ran three fact-checks (31 to 42 claims each, none Incorrect or Stale) and the same three critics. It raised A23 to A29. All four loops behind the new lever were confirmed in the rubrics, and no fifth was found. The loop exits on condition 1 of `workflows/review-fix-loop.md`: no red, every amber fixed.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None in any pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The script dropped every row whose ID letter is not R, A, C or D, without a word: 13 new-side and 18 old-side rows in bf101977, 999a9f3e and c62c12bc | Accuracy | Incorrect (high), doc only | Fact-check claim 11; tech-debt D2 | for-author | — | ✅ Fixed | Any letter is read; rows whose ID is not understood are listed (none) |
| A2 | 94b16ee1 did commit all three passes; the script did not follow the rubric's rename | Accuracy | Incorrect (high), doc only | Fact-check claims 12, 18 | for-author | — | ✅ Fixed | Earlier names are read too |
| A3 | Candidate 3 as worded reaches 8 loops and 9 passes, not 7 and 7 | Accuracy | Incorrect (high), doc only | Fact-check claim 23 | for-author | — | ✅ Fixed | All candidates are replayed over all 50 loops. This showed that 3b and 5 each lose a red |
| A4 | "At cap, so no pass read the last fixes" is false for f6571bd0 | Accuracy | Incorrect (high), doc only | Fact-check claim 8 | for-author | — | ✅ Fixed | The last pass must have raised rows |
| A5 | Figures that shift with A1 and A2; the record tier's exception left out; the board loop's five-number line; the 12-01 window; "fixed them"; "near 760" | Accuracy | Mostly accurate | Fact-check claims 3, 6, 9, 16, 21, 25, 29 | for-author | — | ✅ Fixed | Reworded or recounted |
| A6 | The lever ends a loop after fixes no critic reads; in 6dbe468b those fixes changed the merge gate | Security | Medium | Security 1 | for-author | — | ✅ Fixed | Guarded files are excluded, and fixes that change an executable line |
| A7 | Both critic rows the lever would lose are security ones, and the bar tolerated more | Security | Medium | Security 2 | for-author | — | ✅ Fixed | Said in the table and the stress test; the bar is tighter and the unseen rows are read by hand |
| A8 | The watch's filter took an empty or unknown Source for the fact-check | Security | Medium | Security 3; tech-debt D1 | for-author | — | ✅ Fixed | A row must name the fact-check and nothing else; unclear Sources are counted (14, none in the five loops) |
| A9 | The rule cannot tell silent critics from absent ones | Security | Medium | Security 4 | for-author | — | ✅ Fixed | Each core critic needs a report or a recorded skip |
| A10 | "The data arrives free" hid a wait of weeks, and the watch had no end | Performance | Medium | Performance 1; tech-debt D4 | for-author | — | ✅ Fixed | Wait stated, five loops, ends after 100 |
| A11 | 7c60c192's pass 7 found a gap in the checkout guard, tiered as wording, which the lever would have missed | Accuracy | Medium | Orchestrator, on reading the unseen rows | for-author | — | ✅ Fixed | The reason for the guarded-file condition |
| A12 | Candidate 3's "5 loops, 5 passes" counts three loops whose critics were put off, not silent; the drafted rule reaches 2 loops. The lesson drawn from 74b6698c was wrong for the same reason | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1, r2, r3) | for-author | — | ✅ Fixed | Candidate 3 is pruned; putting critics off became candidate 6, now the pick |
| A13 | Candidate 5 as worded saves 3 passes and loses no red; the replay counted critics' "Minor" rows as wording | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1, r2, r3) | for-author | — | ✅ Fixed | Replayed as worded; still pruned, for its small saving. A3's note about 5 no longer holds |
| A14 | 29eb7c4b made three passes, not four: its runs line counts a Stage 2.5 check | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r3) | for-author | — | ✅ Fixed | Corrected by hand in the script; 146 passes, mean 2.92 |
| A15 | The drafted watch counted loops the drafted exit rule would not stop | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r1; r2 Mostly accurate) | for-author | — | ✅ Fixed | Both drafts removed |
| A16 | "Review pass 9" is in a commit body, not a subject | Accuracy | Incorrect (high), doc only | Fact-check pass 2 (r3) | for-author | — | ✅ Fixed | "In a commit message" |
| A17 | A Medium in a cell opening with "Incorrect" was hidden, which moves 3b and 4; the blame exception, rows that name no file, two other parts of merge 9a268937, and a missing output line were unsaid | Accuracy | Mostly accurate | Fact-check pass 2 (r1, r2, r3) | for-author | — | ✅ Fixed | Recounted and reworded. Supersedes C7's note |
| A18 | The guarded-file list left out `hooks/` and the reviewers' own files | Security | Medium | Security pass 2 #1; tech-debt pass 2 T3 | for-author | — | ✅ Fixed | `hooks/` added to the replay; the exit rule is removed, and the doc says what any later draft must cover |
| A19 | "A recorded skip" would let a put-off critic satisfy the exit rule | Security | Medium | Security pass 2 #2 | for-author | — | ✅ Fixed | Rule removed; the doc says put-off is not a skip |
| A20 | "No executable line" left out configuration and instruction files | Security | Medium | Security pass 2 #3 | for-author | — | ✅ Fixed | Rule removed |
| A21 | The script could drop a red or security row under an unknown heading and then count the pass as a stop | Security | Medium | Security pass 2 #4 | for-author | — | ✅ Fixed | "Must" headings win, marked rows elsewhere whose ID does not parse are listed, and a pass with no rows is never a stop; no figure moved |
| A22 | The watch would more likely expire than reach five loops: none of the last 28 qualified | Tech debt | Medium | Tech-debt pass 2 T1; performance pass 2 #1 (Low) | for-author | — | ✅ Fixed | Watch removed |
| A23 | "The workflow does not ask for" a clean last pass: exit condition 1 does not, but a checklist line in `workflows/pr-prep.md` does | Accuracy | Mostly accurate; tech debt Medium | Fact-check pass 3 (r2); tech-debt pass 3 D2 | for-author | — | ✅ Fixed | Said in the lever section, and routed as its own item with the cost of each direction |
| A24 | "Recall-neutral by construction" and "removes no review step" hold for the rule, not for a pass it saves | Accuracy | Mostly accurate | Fact-check pass 3 (r1, r2, r3); security pass 3 #3 | for-author | — | ✅ Fixed | The 12 rows and their sources are stated in the short answer and the S7 bullet |
| A25 | The drafted sentence repeated a rule the skill owns (constraint S3: one source per rule) and had no exceptions | Accuracy | Mostly accurate | Fact-check pass 3 (r1, r2, r3) | for-author | — | ✅ Fixed | It now covers runs with no user and points to the skill's gate |
| A26 | "Why 3 fell": no critic ran in any of the five loops, not in three; and nine old loops give a count, not eight | Accuracy | Mostly accurate | Fact-check pass 3 (r1, r3) | for-author | — | ✅ Fixed | Reworded |
| A27 | The script dropped two red or amber rows of ba636a44, whose rubric restarted its IDs in the same file; the doc said it did not | Accuracy | Medium | Security pass 3 #1 | for-author | — | ✅ Fixed | Rerun: docs loops 229 rows, all 466; no code figure, candidate or conclusion moved |
| A28 | The lever's text had no carrier: nothing scans research docs for it | Tech debt | Medium | Tech-debt pass 3 D1 | for-author | — | ✅ Fixed | Worded as a roadmap Idea that rides with the next `pr-prep.md` unit |
| A29 | The saving was shown only at its ceiling: of 31 comparable loops, 11 stopped and 20 went on | Performance | Low | Performance pass 3 #1, #2 | for-author | — | ✅ Fixed | Both counts and the fact-check runs are stated; the loop recounted 31, 11 and 20 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Git failures were ignored and counts still printed | Security 5; tech-debt D2 | Low | for-author | — | 🟢 Fixed |
| C2 | The saving counted passes, not fact-check runs | Performance 2 | Low | for-author | — | 🟢 Fixed |
| C3 | "About 25 seconds" is the best case | Performance 3 | Informational | for-author | — | 🟢 Fixed |
| C4 | Most blame calls come from rows that name no file | Performance 4 | Informational | for-author | — | 🟢 Won't-Fix: within the brief's minute |
| C5 | Two output lines changed order between runs | Performance 5 | Informational | for-author | — | 🟢 Fixed |
| C6 | A second rubric parser beside `scripts/lib/rubric-check.sh` | Tech-debt D3 | Low | for-orchestrator-synthesis | — | 🟢 Won't-Fix: a one-off that needs cells the shared parser does not give |
| C7 | A Severity cell opening with "Incorrect" hides a critic's Medium | Tech-debt D5 | Low | for-author | — | 🟢 Fixed in pass 2 (A17) |
| C8 | Git reads honour the checkout's config | Security 6 | Informational | for-orchestrator-synthesis | — | 🟢 Out of scope (constraint S1: gates defend against honest slips) |
| C9 | A row that changes tier under the same ID kept its first tier | Security pass 2 #5 | Low | for-author | — | 🟢 Fixed: such rows are listed (none) |
| C10 | The `install.sh` pattern matched no file | Security pass 2 #6 | Informational | for-author | — | 🟢 Fixed: removed |
| C11 | `git blame` walks each file's whole history | Performance pass 2 #2, #3 | Informational | for-author | — | 🟢 Won't-Fix: within the brief's minute, and a rerun took 57 s |
| C12 | The parser lives in a doc, untested | Tech-debt pass 2 T4 | Informational | for-orchestrator-synthesis | — | 🟢 Won't-Fix: the brief asks for it, and nothing calls it; the appendix now says what a rerun does not update |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The appendix script prints the doc's table and summary | ✅ Confirmed | Executed in all three fact-check runs of passes 2 and 3; rerun by the loop after the last edit, same output | Fact-check | for-orchestrator-synthesis |
| The four loops that put their critics off, and no other | ✅ Confirmed | Rubrics read at their merges by all three runs of pass 3 | Fact-check | for-orchestrator-synthesis |

The critics' own endorsement claims were not sent for a separate check: pass 3 was not clean, and its fixes change the text they describe.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface: one research document; no exported name, schema, flag or config key changes | `git diff --stat main...HEAD` shows the research document and this rubric |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the research doc, the drafted exit rule | A6, A7, A8, A9, A11 | distinct defects: each names its own missing condition; one rewrite of the draft carries all |
| 2 | the research doc, the lever section (pass 2) | A12, A15, A18, A19, A20, A22 | composed root: the lever read missing critics as silent ones; replacing the lever removes all six |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
