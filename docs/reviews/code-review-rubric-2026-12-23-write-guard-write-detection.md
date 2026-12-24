Commit: 39a3d46a
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** docs/write-guard-write-detection (`main...HEAD`, one document) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (`--loop-pass`, at `bc0b1a20`) raised A1 to A11 and C1 to C6; pass 2 (full panel, at `aee9f856`) raised A12 to A18 and C7 to C10. Line numbers are the document's at the commit its pass read. "The document" is `docs/working/research-2026-12-23-write-guard-write-detection.md`. Pass 3, the last allowed (full panel, at `39a3d46a`), raised A19 to A21, C11 and C12. Pass 1's fixes are in `aee9f856`, pass 2's in `52d2bb91` and `39a3d46a`, and pass 3's in the commit that adds these rows.

**Outcome:** review ended on its last allowed pass, iteration 3 of 3, by the exit "last pass's findings fixed". No review pass read pass 3's fixes; the drift check did, and the changed commands were run on both guards.

---

## 🔴 Must Fix

None. The two high-confidence Incorrect verdicts on the search (A1) concern a design in a document, not code that runs, so they map to 🟡.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The line-by-line search loses a flag at the start of a backslash-continued line, once from the hard rules; C1 is not met (`:14`, `:97`) | Correctness | High | Fact-check 5b, 16a | for-author | L121 (A8, unseen writes): a new loss, not a settled one | ✅ Fixed | New search shape that does not cut the text: equal to today's on 57,467 recorded commands and 300,000 random strings, 138 suite cases pass; the case is now a criterion |
| A2 | "Stopped" is written where "matches a rule" is meant: 55 (32 stop) and 1,094 (194 stop) (`:10`, `:13`) | Accuracy | Medium | Fact-check 1a, 4 | for-author | — | ✅ Fixed | |
| A3 | `>=x` can reach a protected name through zsh's `=name` or a folder named `=` (`:123`, `:168`) | Correctness | Low | Fact-check 21b | for-author | L1225 (A18, no-space redirect): other form | ✅ Fixed | The pick now needs a space or digit after `>=`; counts redone (98 freed, 53 firing) |
| A4 | The narrowing frees writes of unseen kinds that a misread word stops today, hard refusals included; C1 and "gives nothing up" deny it (`:16`, `:122`, `:230`) | Security | Medium | security-reviewer 1 | for-author | L121 | ✅ Fixed | C1 reworded, the loss stated in the Summary and first in the bypass table, a replay check added to criterion 4 |
| A5 | "Steers nobody until it is merged and released" is false for the eval runner and linked projects; candidate 4's exception misses a project's own link (`:192`, `:198`, `:271`) | Security | Medium | security-reviewer 2 | for-author | — | ✅ Fixed | |
| A6 | Criterion 2 can pass on the unfixed guard, because the suite's helper cannot pass 128 KiB (`:218`) | Test validity | Medium | performance-reviewer 1 | for-author | — | ✅ Fixed | 120 KiB plus a line that must be stopped; run on both guards: 0.1 s and refused on the new one, over 5 s on the old one |
| A7 | `head -c 100 PATH` already gets no opinion, so that case would pin nothing (`:219`) | Test validity | Medium | Fact-check 25 | for-author | — | ✅ Fixed | |
| A8 | The bypass table lacks the continued-line family (`:228`) | Completeness | Medium | Fact-check 26 | for-author | — | ✅ Fixed | |
| A9 | "A self-merged build cannot change one" holds for `SKILL.md` only (`:198`) | Accuracy | Medium | Fact-check 23b | for-author | — | ✅ Fixed | |
| A10 | "Really fire" is a replay; 442 of 446 hard matches are refusals on record (`:55`) | Accuracy | Low | Fact-check 3b | for-author | — | ✅ Fixed | |
| A11 | The hold on skill builds dates from 2026-12-23, after most marked sessions (`:77`) | Accuracy | Low | Fact-check 14b | for-author | — | ✅ Fixed | |
| A12 | "One reader does": review agents are also told to follow a worktree's own skill files (`:204`) | Accuracy | Medium | Fact-check 19 | for-author | — | ✅ Fixed | All readers listed |
| A13 | Candidate 4's "unless" does not cover the links the README describes (`:199`, `:205`, `:283`) | Accuracy | Medium | Fact-check 21 | for-author | — | ✅ Fixed | Condition replaced, see A14 |
| A14 | Candidate 4's condition cannot be checked by the guard, which cannot list the links to a path | Security | Medium | security-reviewer 1 | for-author | — | ✅ Fixed | Now a place the guard can check: a linked worktree under `.worktrees/` |
| A15 | The owner would be offered candidate 4 without its cost: a steered edit reaches the branch's own reviewers | Security | Medium | security-reviewer 2 | for-author | — | ✅ Fixed | Costs stated, and an item to fix review briefs first |
| A16 | Two natural misreadings of the search lose a hard refusal and pass every criterion (`:182`, `:224`) | Correctness | Medium | performance-reviewer 1 | for-author | — | ✅ Fixed | The loop is in the document, run as written against the tested copy; three cases added |
| A17 | `>=2/NAME` writes into a folder named `=2` in bash, so "never" is too strong (`:12`, `:125`, `:171`) | Accuracy | Low | Fact-check 3 | for-author | — | ✅ Fixed | Reworded, and a row in the bypass table |
| A18 | `>>=` still counts as a write; other interpreters by path and programs such as `install-sh` are freed (`:223`, `:237`, `:239`) | Completeness | Low | Fact-check 23, 27, 29 | for-author | — | ✅ Fixed | Criterion 1 reworded, a row in the bypass table |
| A19 | Pass 2's rewording of candidate 4 dropped the exclusion of `.claude/`, whose skills a session in that worktree loads (`:208`, `:299`) | Security | Medium | security-reviewer 1 (pass 3) | for-author | — | ✅ Fixed | The pass covers only a worktree's top-level folders; what stays asked is listed |
| A20 | The reasons against candidates B and C of decision 2 are wrong: today's pattern does not see `perl -0777 -ne` either (`:163`) | Accuracy | Low | Fact-check 22 (pass 3) | for-author | — | ✅ Fixed | Reasons rewritten; the pick is unaffected |
| A21 | One recorded command does show the combined pass; the guard cannot tell whose worktree it is; 21 ms is an upper figure (`:240`, `:219`, `:14`) | Accuracy | Low | Fact-check 6, 28, 33 (pass 3) | for-author | — | ✅ Fixed | Reworded |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Nothing performs the watch that would reopen decision 1 | security-reviewer 3 | Low | for-author | — | Fixed: a single dated look back, with its method |
| C2 | The must-stay-stopped cases tested only the soft rule | security-reviewer 4 | Low | for-author | — | Fixed: six hard-rule cases |
| C3 | The interpreter lookahead is slow on `python3.3.3.../` | performance-reviewer 2 | Low | for-author | — | Fixed: the lookahead stands before the digits |
| C4 | `SETTINGS_OR_HOOKS` has the same growth and was not named | performance-reviewer 3 | Low | for-author | — | Fixed: one line |
| C5 | Timings are single wall-clock runs; one second is a tight limit | performance-reviewer 4 | Informational | for-orchestrator-synthesis | — | Fixed: said so; limit is 5 s |
| C6 | The hand reading of the 55 and the random 60 left no record | Fact-check 9 (pass 1), 30 (pass 2) | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: a record would hold private transcript text |
| C7 | The bypass table leaves out downloads and links beside a misread word | security-reviewer 3 (pass 2) | Low | for-author | — | Fixed |
| C8 | Criterion 4's safety check needs a tool that is not kept | security-reviewer 4 (pass 2) | Low | for-author | — | Fixed: the freed commands are read by hand |
| C9 | One slow misreading passes the timed lines | performance-reviewer 2 (pass 2) | Low | for-author | — | Fixed: a `python;` line |
| C10 | Review agents that follow a worktree's own skill files let a branch shape its own review (repo H1) | security-reviewer, escalated (pass 2) | — | for-orchestrator-synthesis | — | Open: outside this unit; item 3 of the document's notes for the dev cycle |
| C11 | A search that looks for `dd` or an interpreter only once passes every criterion and loses two hard refusals | security-reviewer 2 (pass 3) | Low | for-author | — | Fixed: both cases added, and run on both guards |
| C12 | The timed cases test the `dd` and interpreter passes only while `sed` is last | Submitted-claims fact-check (pass 3) | Low | for-author | — | Fixed: criterion 2 says so |

---

## ↩️ Considered Overrides

Scan: pre-filter, 121 of 1150 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| L121 / 2026-09-21 (A8) | The guard's list of write primitives misses several forms | Deferred until the next change to `WRITE_PRIMITIVE` or a live bypass | Listed in `TODO(A8)` | Inherited: the document measures those forms and gives the answer to cite |
| L116, L928 (N2) | Pins on the guard's write forms | Deferred, later corrected | Same trigger | Inherited, not re-flagged |
| L1225 / 2026-12-23 (A18) | A redirect with no space before the name | Moved to its own unit | Built on `fix/guard-redirect-no-space` | Inherited: the document counts on that branch |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The counts in the tables | ✅ Confirmed | Every table recomputed from the scratch records, by one run in pass 1 and three each in passes 2 and 3 | Fact-check | for-orchestrator-synthesis |
| The code block, run as written, gives today's answer apart from the three misreadings | ✅ Confirmed | 0 differences on 57,467 recorded commands and at least 400,000 random strings in each of three runs | Fact-check (pass 3) | for-orchestrator-synthesis |
| The document holds no text from a recorded command | ✅ Confirmed | Every 40-character window compared with all 57,467 commands: only repository paths, padding and document-template fragments match | Submitted-claims fact-check (pass 3) | for-orchestrator-synthesis |
| None of the 31 newly refused commands writes what the hard rules protect | ✅ Confirmed | Own query over the 55 newly matched commands | Fact-check 1b | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface: one research document | `git diff --stat main...HEAD` shows one file under `docs/working/` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the document, `:97`, `:122`, `:230` | Fact-check 16a, security 1 | Two separate losses against the same constraint; both fixed (A1, A4) |
| 2 | the document at `aee9f856`, `:199-205`, `:283` | Fact-check 19 and 21, security 1 and 2 | One cause: candidate 4's safety rested on an incomplete list of readers; fixed together (A12 to A15) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
