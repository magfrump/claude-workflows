Commit: 95340282
Fact-check runs: 1, 3, 1
# Code Review Rubric

**Scope:** `feat/dev-cycle-fact-check-runs-and-shell-parking`; pass 1 full branch `main...894e2717` (`--loop-pass`, no earlier rubric for this branch); pass 2, the final confirming pass, full branch `main...04d02dbc` (no `--loop-pass`, fact-check k=3, full panel); pass 3 a `--loop-pass` fact-check (k=1) of the final pass's fixes only, `04d02dbc..95340282`; delivery mode inline (the diff of `skills/` and `test/`, about 15 KB, handed to each agent as one file) | **Reviewed:** 2026-12-02 | **Status: 🟡 CONDITIONAL PASS** — 12 amber item(s), each fixed or acknowledged below (pass 3's fixes are in the commit that records them here, which no pass has read); single-sample review; absence of findings is not an attestation

Pass 1: fact-check k=1 (18 claims: 15 Verified, 2 Mostly accurate, 1 Stale, 0 Incorrect), security-reviewer, api-consistency-reviewer. Pass 2 (final): fact-check k=3 (r1 35 claims, r2 22, r3 30; merged most-severe-wins: 1 Incorrect, doc-only (A5), 3 Stale, 7 Mostly accurate, 0 Incorrect on skill or test text), security-reviewer, api-consistency-reviewer. Stage 2.5 was not run: the security critic routed two read-static endorsements (only parser digits or fixed strings reach the clause; the d6 subshell keeps the image path), which the merged fact-check had already verified statically; they back no Confirmed Good row and stay pending execution verification. Pass 3 (delta): fact-check k=1, 21 claims: 15 Verified, 4 Mostly accurate, 1 Incorrect (doc-only, A11), 1 Unverifiable (pass 2's replicate counts, which only the loop's transcript holds). Reports were returned to the loop as messages, not committed; their findings are recorded in full below.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Parking the shell in WTB (`.worktrees`, inside MAIN_WT) for the whole iteration means a loop or subagent Bash call that slips its `cd DIR &&` runs git against MAIN_WT on `main`, not on the cycle's chore branch; the exposure existed after each removal and is now constant (`skills/dev-cycle/SKILL.md`, the D13 bullet) | Security | Medium | security-reviewer F1 | for-author | — | Acknowledged | No park spot avoids it: every directory inside the Bash tool's working directories is under MAIN_WT. Recorded as a residual in the research doc's "Shell parking" choice and its "For the dev cycle". Its reasoning here was corrected in pass 2 (A5): the research doc's decision block weighs a session-lived detached park worktree, which this note first said did not exist. Detected, not prevented: step 0.2's main-log anchor and step 4's out-of-loop landings. Revisit trigger: a main-log `other` line or an out-of-loop landing traced to a loop's slipped command; then option 2 of `docs/working/research-2026-11-20-loop-start-dir-research.md` replaces parking. |
| A2 | `scripts/d6.sh`'s header still quotes the skill's call as the unwrapped `cd CHECKOUT && bash /opt/claude-workflows/scripts/d6.sh SCRIPT ARG...`, which the new D13 rule forbids | Docs | Stale | Fact-check claim 4; api-consistency F2 | for-author | — | Acknowledged | Nothing parses the comment. The brief puts any change to `scripts/` out of scope, and `d6.sh` is gate code. Rider in the research doc's "For the dev cycle" and the ready marker. Revisit trigger: the next unit that changes `scripts/d6.sh` fixes the line. |
| A3 | Step 9's pointer "(the full list: `--land-cycle` in `scripts/build-loop.sh`'s header)" lands one hop short: the tracked-edit refusal list is in `--merge`'s header entry, which `--land-cycle`'s refers to | Docs | Mostly accurate | Fact-check claim 16b; api-consistency F4 | for-author | — | ✅ Fixed | The pointer now reads "`--merge`'s refusals in `scripts/build-loop.sh`'s header, which `--land-cycle` applies"; the step 9 pin follows. Fixed in the commit that records pass 1's fixes here. |
| A4 | The orchestrator test's comment "No command outside a subshell cds into WT" claims more than its grep, which caught only a code span opening with `cd WT &&` | Tests | Mostly accurate | Fact-check claim 17; api-consistency F6 | for-author | — | ✅ Fixed | The grep now refuses a code span opening with `cd` into WT, HC, GT, MAIN_WT or WTB followed by `&&`, and the comment says exactly that. Fixed in the commit that records pass 1's fixes here. |
| A5 | The parking residual's premise "no park spot avoids it: every directory inside the Bash tool's working directories is under MAIN_WT" is false: from inside a linked worktree under WTB git resolves that worktree's own HEAD (executed); its detection claim was also too broad (step 4 files only code-path commits; non-commit effects go undetected). A1's note above repeats it | Docs / Security | Incorrect (doc-only) | Fact-check r2 (Incorrect), r1+r3 (Mostly accurate, Unverifiable); security-reviewer final F1 | for-author | — | ✅ Fixed | The research doc's residual is rewritten with the narrower detection, and a decision block weighs the park spots (WTB, a session-lived detached park worktree, deferred removals) and keeps WTB (Path A), with its reasons. A1's note stands only as corrected here. Fixed in the commit that records pass 2's fixes here. |
| A6 | Two research-doc design-choice lines still quoted the pre-fix clause (no PATH) and the one-hop-short pointer | Docs | Stale | Fact-check r1, r2, r3; api-consistency final F3 | for-author | — | ✅ Fixed | Both lines now give the shipped wording and name the pass-1 rows that changed it. Fixed in the commit that records pass 2's fixes here. |
| A7 | Step 9's "what `questions.sh archive` writes from HEAD" used HEAD for main's commit (the code archives MAIN_SHA, MAIN_WT's HEAD) two lines after HEAD meant WT's chore commit | Docs | Mostly accurate / Minor | Fact-check r1; api-consistency final F1 | for-author | — | ✅ Fixed | Now "from M", the step's own name for the default branch's commit; pin updated. Fixed in the commit that records pass 2's fixes here. |
| A8 | The no-bare-cd pin's comment left out the `&&` its grep requires and called WTB a checkout | Tests | Mostly accurate | Fact-check r1, r2, r3 | for-author | — | ✅ Fixed | The comment now lists the five `cd X &&` forms the grep refuses. Fixed in the commit that records pass 2's fixes here. |
| A9 | Step 9's "carrying MAIN_WT's tracked edits at paths the merge leaves alone" omits two refusals at such paths: a rename or copy whose source the merge changes, and an edited questions.md while the archive rule restores questions-archive.md | Docs | Mostly accurate | Fact-check r2, r3 | for-author | — | Acknowledged | The sentence's own pointer names the full list (`--merge`'s refusals), which holds both; spelling them out would restate the header (S3). Revisit trigger: a final message that predicts a carry the land then refused for one of these. |
| A10 | Commit messages 04d02dbc ("the no-bare-cd pin covers every checkout and its comment says what it checks") and its "riders for d6.sh's header and step 7" (the step 7 rider predates it) overstate | Docs | Mostly accurate | Fact-check r1, r2, r3 | for-author | — | Accepted-immutable | Commit messages on this branch cannot be edited without moving the branch, which this loop may not do; the comment and the pin are corrected in A8. The override log is not this loop's file, so this row is the record. |
| A11 | The research doc's park-spot decision said a slipped `git checkout` or `reset` in a detached park worktree "still touches the shared refs"; executed, a plain reset moves only that worktree's HEAD and a checkout of a branch held elsewhere is refused | Docs | Incorrect (doc-only) | Fact-check pass 3 | for-author | — | ✅ Fixed | The reason now names only ref-writing commands; with [2] stronger, the decision is a tentative pick [1] (Path C) and its question goes to the owner in the ready marker. Fixed in the commit that records pass 3's fixes here. |
| A12 | The residual (and A1's note) called the main-log "step 2" (it is step 0.2) and gave only half of the `answers` class | Docs | Mostly accurate | Fact-check pass 3 | for-author | — | ✅ Fixed | Research doc and A1 now say step 0.2, and `answers` covers answer lines in the questions files too. Fixed in the commit that records pass 3's fixes here. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The new `fact-check-runs` clause in "How it was reviewed" named no rubric, though every sibling clause names its PATH and a branch with two rubric slugs prints two such lines | api-consistency F1 | Minor | for-author | — | Fixed: now "fact-check runs per pass in PATH: WORDS", pin updated (the commit that records pass 1's fixes here) |
| C2 | "every command that needs a checkout names it in a subshell" literally covered the skill's own `git -C WT` commands, which never move the shell | api-consistency F3 | Minor | for-author | — | Fixed: "every command that `cd`s into a checkout does it in a subshell … (`git -C` needs none)", pin updated (the commit that records pass 1's fixes here) |
| C4 | Step 9 named the `restored PATH` lines only on the landing path; the gate also prints them after `refuse HEAD` when it had restored files before refusing | api-consistency final F2 | Informational | for-author | — | Fixed: "(a `restored PATH` line, after `landed` or `refuse HEAD`, which the final message quotes)" (the commit that records pass 2's fixes here) |
| C3 | Step 7's `--merge` prints the same `restored PATH` lines as the land, and the skill does not say to quote them; the new step 9 sentence makes the asymmetry visible | api-consistency F5 | Informational | for-author | — | Deferred: the brief limits item 3 to step 9; rider in the research doc's "For the dev cycle" for the next unit that changes step 7 |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The new pins are not vacuous: the `SKILL.md` filter of `test/scripts/build-loop-orchestrator.bats` fails on the skill at 2493f38d (tests 1, 16, 17, 18) and passes at HEAD | ✅ Confirmed | executed: bats filter at HEAD exit 0; on an archive with 2493f38d's skill, `not ok 1`, `not ok 16`, `not ok 17`, `not ok 18`, exit 1 | Fact-check claim 6 | for-orchestrator-synthesis |
| The `fact-check-runs` clause covers every form `rubric_lines` prints for the kind (count, missing, malformed, repeated, the unread arm), and none is printed for a rubric with no red or amber table | ✅ Confirmed | `scripts/lib/rubric-check.sh` `rubric_lines`: `[[ -n "$notab" ]] \|\| echo "rubric $a: fact-check-runs $p: $fcr"` and the `ok`, `malformed`, `repeated` and default arms | Fact-check claims 1, 15 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer (both passes) | Diff is copy-only: skill prose, a research doc and test pin strings, with no loop, query or data-structure change | `git diff --stat`: 3 files at pass 1 (`skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, the research doc), 4 at pass 2 (this rubric added); no fact-check claim in the domain |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md`, step 9 land pointer | FC 16b, api F4 | distinct defects: one finding stated twice, each in full |
| 2 | `test/scripts/build-loop-orchestrator.bats`, the no-bare-cd pin | FC 17, api F6 | distinct defects: one finding stated twice, each in full |
| 3 | `skills/dev-cycle/SKILL.md`, the D13 bullet | security F1, api F3 | distinct defects: where slipped calls land, and which commands the rule covers |
| 4 (pass 2) | research doc "Shell parking"; rubric A1 | fact-check r1/r2/r3 park-spot claims, security final F1 | distinct defects stated in full by each: one premise (A5) |
| 5 (pass 2) | `skills/dev-cycle/SKILL.md`, step 9 land sentence | fact-check "from HEAD" and carry claims, api final F1, F2 | distinct defects: A7, A9, C4 |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
