Commit: c8f8fc14

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-25-post-hoc-review-slim-global`)
**Scope:** the report and the rubric of `git diff main...HEAD`; the reviewed commits 16608b6f, a4c01bdb, ed887f00 and c9669a5f as evidence
**Checked:** 2026-12-25
**Total claims checked:** 27
**Summary:** 21 verified, 4 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

"Report" is `docs/working/research-2026-12-25-post-hoc-review-slim-global.md`; "rubric" is `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md`. Executed claims ran between 02:23 and 02:27 UTC on 2026-12-26. Their raw output is in the run's scratch directory, `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-post-hoc-review-slim-global/d1/`, because the brief allows only this file in the repository. No claim matches an entry of `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "R1, A1 to A6 and C1 to C7 come from pass 1, whose fact-check report is at a8557a03 under the merged report's name; A7 to A17 come from pass 2"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which pass's claim numbers each part of the rubric cites; does not establish that the ready marker will carry the two units, since no marker commit exists yet.

The sentence is right about the rows it names. It leaves out two other places that cite pass 1's numbers. The Confirmed Good rows say "fact-check claim 9" and "fact-check claim 4" (`:70-71`), and the composition check says "security table, fact-check 9" (`:95`). In the merged report now in the tree, Claim 9 is "The a4c01bdb row, and what ed887f00 and c9669a5f did" and Claim 4 is "C1 to C7: findings, locations and sources". In the report at a8557a03, claim 9 is the /away push sentence and claim 4 is the never line, which is what the rows mean.

Precise version: "R1, A1 to A6, C1 to C7, the Confirmed Good rows and the composition check come from pass 1, whose fact-check report is at a8557a03 under the merged report's name; A7 to A17 come from pass 2."

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:70-71`, `:95`; `git show a8557a03:docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md`; `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:115`

---

## Claim 2: The red and amber rows from pass 1 (R1, A1 to A6)

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:16-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the tiers, sources, line references, status words and agreement with F1 to F4, F7 and F8; does not establish that the cycle will file the two units.

Pass 1's report gives 17a Incorrect, 17c and 17d Stale, and 7, 12, 14b and 18a Mostly accurate, as the rows say (paraphrased — no quote available because the claim is a mapping across seven headings). `Split` is allowed on red and amber and needs "the tracked follow-up (Q-ID, roadmap item or branch)" (`skills/code-review/references/rubric.md:241`). The rubric says at `:8` that the units are not filed yet and that this branch may not file them. a4c01bdb is on main, so `Accepted-immutable` fits A6. The security critic rates finding 1 "Low" and the API critic rates it "Inconsistent", as R1 says.

**Evidence:** `skills/code-review/references/rubric.md:234-247`, `workflows/branch-strategy.md:229-237`, `:327-358`, `:401`, `:440`

---

## Claim 3: The amber rows from pass 2 (A7 to A17), "Fixed in 6c8bff74"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:30-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each row cites the right pass 2 claim and that 6c8bff74 changed the text it names; does not establish that each fix is complete (Claims 14 and 25 cover two that are not quite).

The eleven rows cite 15 claims, which are the 1 Incorrect and 14 Mostly accurate claims of the merged report. The diff of 6c8bff74 holds an edit for each one (paraphrased — no quote available because the check is a one-to-one mapping over a whole commit).

**Evidence:** `git show 6c8bff74`, `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:864-890`

---

## Claim 4: The Consider rows, C1 to C7

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:48-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers lines, sources, severities and status words; does not establish the two things C6 and C7 themselves call unverifiable, nor the "537 of 1192 rows" scan at `:60`, which was not re-run.

C4's correction is right. `workflows/branch-strategy.md:121-122` runs `git branch -d feat/landed-feature` and then `git push origin --delete feat/landed-feature`, and `:436` pairs the same two commands. `workflows/parallel-worktrees.md:62` has only "delete merged item branches (branch deletion needs user approval per Operating Modes)". `Open` needs nothing beside it (`skills/code-review/references/rubric.md:236`).

**Evidence:** `workflows/branch-strategy.md:120-122`, `:436`, `workflows/parallel-worktrees.md:62`, `workflows/pr-prep.md:314`, `:440`

---

## Claim 5: Status, header lines and skipped critics

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:1-6`, `:81-86`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two stamp lines, the pass status under the rubric's own closing rule, and "five files" at the commit pass 2 read; does not establish how the merge gate reads the file.

`git diff --name-only main...37cbd1b7` lists 5 files. The same command at c8f8fc14 lists 8, because the replicate files were added later, so the "five files" cell is right only for pass 2, which its row names. "Fact-check runs: 1, 3" matches one loop pass and one three-run pass.

**Evidence:** `skills/code-review/references/rubric.md:34-50`, `git diff --name-only main...37cbd1b7`

---

## Claim 6: "Nothing has to be fixed before the next image install. One command in `workflows/branch-strategy.md` fails as written"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every finding F1 to F8 and the full diffs of 16608b6f and a4c01bdb outside review records, the roadmap and the reading aid; does not establish how live sessions behave with the new file, which is not installed.

No finding breaks an install or drops an approval, stop or secrets rule. The one command that fails does so loudly, in a workflow that needs GitHub pull requests (Claim 9). Nothing else in the two commits contradicts the line (paraphrased — no quote available because the claim covers an absence across two diffs).

Command: `gh pr create --draft --base main --head dev-refresh-2026-12-25 </dev/null` under `timeout 20`, in `d1/gh/w`, exit 1, 2026-12-26T02:24:09Z.

**Evidence:** `git show 16608b6f`, `git show a4c01bdb`, `d1/gh/out1.txt`

---

## Claim 7: What each commit and merge changed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14-16`, `:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file lists, the merges' own edits and row 98's three answers; does not establish that ed887f00's roadmap edit is itself right.

16608b6f changes 17 files, and the row now accounts for all of them: four hunks in `global-instructions/CLAUDE.md`, three guides, the test comment, the owner profile, the log, the roadmap, the reading aid and the review records. `git show --remerge-diff ed887f00` shows hand edits only in `docs/decisions/log.md` and `docs/roadmap.md`; for c9669a5f it is empty. `guides/sub-agent-briefing.md` does not differ between befa95ff and c9669a5f. Row 98 says "in /away mode a session pushes without asking only for a draft pull request (Q-544 [1]), and a build loop needs review to change `guides/owner-questions.md` (Q-545 [1]". (paraphrased otherwise — no quote available because the evidence is file lists and empty diffs)

**Evidence:** `git show --stat 16608b6f`, `git show --remerge-diff ed887f00`, `git show --remerge-diff c9669a5f`, `docs/decisions/log.md:121`

---

## Claim 8a: "The records are in `docs/reviews/`, under names ending in this brief's name"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where the k=1 pass's three records are now; does not dispute the two critic reports or the rubric, which are where it says.

The sentence is about the one pass with "one fact-check run (k=1)". That pass's fact-check report was in the tree at a8557a03. The file with that name now is headed "Commit: 37cbd1b7" and "**Replication:** k=3", and checks this report instead. A reader who follows the sentence to see why F1 is a finding opens the wrong record: its Claim 17 is "F3's replacement texts fit the lines around them". The rubric already says where the old one is (`:8`).

Precise version: "The critics' reports and the rubric are in `docs/reviews/`, under names ending in this brief's name. That pass's fact-check report is at a8557a03 under the same kind of name; the file there now is a later check of this report."

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:1-12`, `git show --stat a8557a03`

---

## Claim 8b: "Of the files these commits changed, only `docs/roadmap.md` has changed on main since the merge"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers c9669a5f to main at 091167bb; does not establish anything about later commits.

For 16608b6f, a4c01bdb and the files the merges combined or hand-edited, it is true: `git diff --name-only c9669a5f main` over those paths prints only `docs/roadmap.md`. But the table just above lists the merges among the parts, and they also brought in `skills/dev-cycle/SKILL.md`, which 0cba36d7 changed after c9669a5f. That is one of the six files the report's own pointer table checks. The check itself is not affected, because it ran at d1f35fb1, which holds the later version. (paraphrased — no quote available because the evidence is `git diff --name-only` output)

Precise version: "Of the files that 16608b6f and a4c01bdb changed or the merges combined, only `docs/roadmap.md` has changed on main since the merge. `skills/dev-cycle/SKILL.md`, which the merge also brought in, changed in 0cba36d7; the pointer check below read the later version [observed]."

**Evidence:** `git diff --name-only c9669a5f main`, `git diff --name-only c9669a5f^1 c9669a5f`

---

## Claim 9: F1: the command exits 1 after the push, and its replacement

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:26-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the failure with no terminal, the quoted message, the origin (a4c01bdb), and that the new command gets past the title and body check; does not establish that a draft is created, which needs a login.

As written, `gh` 2.23.0 prints "must provide `--title` and `--body` (or `--fill`) when not running interactively" and exits 1. With F1's `--title` and `--body` it gets to the server: "HTTP 401: Bad credentials (https://api.github.com/graphql)". `git blame` gives `workflows/branch-strategy.md:334` to a4c01bdb. The added sentence is true and fits after the block.

Commands: `timeout 20 gh pr create --draft --base main --head dev-refresh-2026-12-25 </dev/null`, then the same with F1's two flags; cwd `d1/gh/w`; both exit 1; 2026-12-26T02:24:09Z.

**Evidence:** `workflows/branch-strategy.md:327-341`, `d1/gh/out1.txt`, `d1/gh/out2.txt`

---

## Claim 10: F2: the next refresh picks up the last one

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:35-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism, the quoted words and the pr-prep lines; does not establish that `gh pr list` returns drafts on a live repo, which the report itself marks as inferred.

Step 1 says "Record the list. This is the set you are integrating." (`workflows/branch-strategy.md:237`) and its command has no draft filter. `gh pr list --help` lists `-d, --draft` as "Filter by draft state", with state "open" by default. Merging an old refresh branch into a new one brought back a file from a branch no longer on the list, with no conflict. `workflows/pr-prep.md:105` and `:500` both link to the refresh.

Command: throwaway-repo script, `git merge --no-ff --no-edit dev-refresh-2026-12-01`; cwd `d1/gh/w`; exit 0; 2026-12-26T02:24Z. The result is the repo left in `d1/gh/w`, which holds `closed.txt`.

**Evidence:** `workflows/branch-strategy.md:229-237`, `:264`, `workflows/pr-prep.md:105`, `:500`, `d1/gh/w`

---

## Claim 11: F2's three replacement texts

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each text is true and fits its line; does not establish that no other line reads too wide: step 3's heading "Merge each open PR's head branch in" (`workflows/branch-strategy.md:252`) still does, though `:237` defines the set.

Line 397 begins "Each open PR head was merged in; conflicts were resolved by" (excerpt ends inside the item — read). "Each PR head on the recorded list was merged in" replaces those words cleanly and agrees with the new `:237`. `:395`, "All open PRs were enumerated", stays true. The sentence for step 7 agrees with `:337-341`.

**Evidence:** `workflows/branch-strategy.md:237`, `:252-262`, `:394-402`

---

## Claim 12: F3: the other lines, and their replacement texts

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:45-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `:356-358`, `:366`, `:401` and `:440` with the edits applied; does not establish the prompt's wording for a refresh the user let through with no draft PR.

With the edits applied, `:356-357` reads "nothing is force-pushed; `dev-refresh-<YYYY-MM-DD>` and its draft PR stay up for review and the team's `dev` is left untouched", which keeps the words around it. `:358` reads "tell me what to change; nothing more is pushed, and the draft PR stays open until you say". `:366` quotes "→ I run… / nothing is pushed", and the new "nothing more is pushed" matches the new prompt. `:440` ends in "push as new ref", so the added words fit.

**Evidence:** `workflows/branch-strategy.md:349-370`, `:401`, `:440`

---

## Claim 13: F4: the direct-answer rule leaves out row 12

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:54-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted text, its origin and the replacement; does not establish how often a session would be misled.

`global-instructions/CLAUDE.md:7`: "Answer a question directly, unless it is the kind row 3, 4 or 8 describes". Row 12 (`:26`) gives "what should we work on next". Before 16608b6f the line was "unless a row matches it", which covered row 12. "row 3, 4, 8 or 12" fits the sentence.

**Evidence:** `global-instructions/CLAUDE.md:7`, `:26`, `git show 16608b6f`

---

## Claim 14: F5: "`:94-99`, and the quick-reference row at `:434`: "push the feature branch and open a PR targeting main""

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:60-64`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two locations, the quotation and where the added words can go; the added sentence itself is right against Q-544 [1] and `global-instructions/CLAUDE.md:93` and `:103`.

The finding is real and older (`git blame`: 9eaa04d9, 394666e8). The quoted words are only at `:94`. The row at `:434`, which 6c8bff74 added to the finding, reads "| Open PR | Push feature branch, PR targets main |". The two-sentence addition doesn't fit a table cell, and the report gives no words for that row, so a brief written from F5 would have to invent them.

Precise version of the location line: "`workflows/branch-strategy.md:94-99`: "push the feature branch and open a PR targeting main"; the quick-reference row at `:434` says the same in fewer words." Label the existing words "**Add after the first sentence of `:94`:**", and add a bullet: "**Change `:434` to:** "Push feature branch, PR targets main (in /away mode, a draft)"".

**Evidence:** `workflows/branch-strategy.md:93-106`, `:434`

---

## Claim 15: F6: pr-prep's push after a rebase

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:66-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both lines, their age and both replacements; does not establish that a session has force-pushed because of them.

Step 2 says "Push the branch and open a draft PR" (`workflows/pr-prep.md:141`), step 4 runs `git rebase -i origin/main`, and `:314` says "push the rebased branch to trigger CI remotely". Both lines date from April 2026. The replacements agree with "a force-push still needs approval, even after a rebase" (`global-instructions/CLAUDE.md:103`).

**Evidence:** `workflows/pr-prep.md:137-150`, `:278-314`, `guides/pr-prep-quick-ref.md:65`

---

## Claim 16: F7: the setup guide's script path

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:73-77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text, its origin, line 44 and the replacement; does not establish that every target project has the installed script.

`guides/cross-project-setup.md:7`: "unless the project also has `scripts/questions.sh`", from 16608b6f. The copied text says "Run `~/.claude/scripts/questions.sh check`" (`global-instructions/CLAUDE.md:117`). `:42-44` says `scripts/` should not be copied. `devcontainer-config/install.sh:139` names the installed script. The replacement completes the sentence.

**Evidence:** `guides/cross-project-setup.md:7`, `:40-44`, `global-instructions/CLAUDE.md:117`, `devcontainer-config/install.sh:139`

---

## Claim 17: F8: the two loose descriptions, and their replacements

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:79-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count of 25 of 37, both quotations, the guide's own check and both replacements; does not establish exact words for the reworded check, which the report leaves to the brief.

The guide's own first loop finds 25 of the 37 skills. Eight of the missing 12 are workflow routers, and all eight are in `guides/workflow-selection.md`. `:189` says "Every skill in skills/ must appear in this guide" and `:207` says "Both commands should produce no output", so both do need rewording; the second command prints nothing now. The agent file says "clarity, consistency, and maintainability". 16608b6f rewrote `:126` around "reuse, quality and efficiency", as the report now says.

Command: the loop of `guides/skill-trigger-guide.md:190-195`, counting; cwd the worktree; exit 0; 2026-12-26T02:24Z (output read in the terminal, 25 "in" and 12 "out"; it can be run again in a second).

**Evidence:** `guides/skill-trigger-guide.md:5`, `:126`, `:184-207`, `guides/workflow-selection.md`

---

## Claim 18: "Noted, no change proposed"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:84-88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three notes; does not establish what the owner would want for marking a draft ready.

The deletion note matches Claim 4. The /away list allows opening a draft and pushing to it "while the PR is a draft" and says nothing on marking it ready; the old list said only "Opening draft PRs". `docs/audiences/owner.md:17-18` names "Returning to /active" inside its "**Evidence read:**" list.

**Evidence:** `global-instructions/CLAUDE.md:87`, `:103`, `docs/audiences/owner.md:10-18`

---

## Claim 19: "What does not resolve: none", and the two pointer tables

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:90-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the report's searches re-run, plus a search for every bold phrase and heading of the old file that the new one lacks; does not establish that the "What it points at" cells are complete, nor find a rule restated in quite different words.

Every pointer found resolves, and no file is missing from the tables that depends on a section. Two pointers are not in their file's cell, and both resolve: `workflows/research-plan-implement.md:452` names "the autonomous commit format (see CLAUDE.md `/away` mode)", and `guides/skill-creation.md:137` names "the Operating Modes approvals". "Operating Modes" is in seven places in `workflows/branch-strategy.md` (`:120`, `:187`, `:329`, `:338-339`, `:369`, `:379`, `:419`). The dropped headings are still used by other files only where the text moved to a guide or stayed under "/away". Every guide and workflow the global file names exists (paraphrased — no quote available because the result covers some 360 search hits).

Command: `bash d1/dropped.sh` and the report's `rg` commands; cwd the worktree; exit 0; 2026-12-26T02:26Z.

**Evidence:** `d1/hits1.txt`, `d1/hits2.txt`, `d1/dropped.sh`, `workflows/research-plan-implement.md:404`, `:452`

---

## Claim 20: The "Operating Modes" table: no rule lost, none looser

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:133-154`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 16 rows against both sections read whole and Q-544 [1]; does not establish how sessions behave under the new text.

The old /away list had "Opening draft PRs" and no push rule. The new line has "this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push". Q-544 [1] is "It may push the feature branch it made for a draft pull request, and ordinary updates while that stays a draft". The old sample confirmation was "I will commit and push autonomously after each completed step." The secrets sentence is word for word the same, outside this section in both.

**Evidence:** `git show b0c72baf:global-instructions/CLAUDE.md`, `global-instructions/CLAUDE.md:79-119`, `docs/working/questions-archive.md:19543-19562`

---

## Claim 21: The added command's order and branch name, and the never line

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:156-166`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `--head`'s effect, the branch and base, and the never line as read and as turned into a pattern; does not establish a full refused merge, which the report also says was not run.

`gh pr create --help`: "Use `--head` to explicitly skip any forking or pushing behavior." Step 2 creates `dev-refresh-<YYYY-MM-DD>` from `main` (`workflows/branch-strategy.md:246`). `--settings` prints "never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch". `never_res` builds `^guides/owner-questions\.md(/|$)`, which no other guide's path matches (paraphrased — no quote available because the pattern is computed from `scripts/build-loop.sh:1686-1697`).

Command: `timeout 60 scripts/build-loop.sh --settings`; cwd the worktree; exit 0; 2026-12-26T02:23Z.

**Evidence:** `d1/settings.txt`, `scripts/build-loop.sh:1686-1697`, `docs/dev-cycle.md:11`

---

## Claim 22: Prior art, prior failures and the choices made

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:168-187`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the search's three results, row A2 and the brief's scope; does not establish that no other failure pattern applies.

The search returns FP-008, FP-147 and FP-167 and nothing else. Row A2 of the earlier rubric is the question-entry rules moving to a file a build loop can merge, which is Q-545. The brief's Out of scope section bars "Changing any file but the report, the brief's status line and your own review records", which is what the corrected sentence says.

**Evidence:** `docs/failure-patterns.md:151`, `:290`, `:310`, `git show main:docs/working/briefs/2026-12-25-post-hoc-review-slim-global.md`

---

## Claim 23: The probe, the lint and the count of 94 tests

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the exit code and quoted line, the lint, the count, and a pass of the 27 tests in two of the suites; does not establish the pass of the 67 health-check tests (Claim 24).

The probe exits 3 and its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." The three files hold 6, 21 and 67 tests, which make 94. The first two suites print `1..27`, all ok. The lint exits 0.

Commands, cwd the worktree: `timeout 60 scripts/confine-tests.sh --probe`, exit 3; `timeout 60 scripts/hermeticity-lint --root .`, exit 0; `timeout 300 scripts/run-tests.sh --all test/agents-gemini-sync.bats test/scripts/build-loop-read.bats`, exit 0; 2026-12-26T02:23Z to 02:26Z.

**Evidence:** `d1/probe.txt`, `d1/lint.txt`, `d1/fast2.txt`

---

## Claim 24: "exit 0, 94 of 94 pass", for the 67 health-check tests

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that no captured output of that run is in the branch; does not suggest that it failed.

Execution required: the brief for this check says not to re-run this suite. No test, script or instruction file differs between d1f35fb1 and HEAD (`git diff --stat` prints nothing), so a pass at d1f35fb1 would still hold (paraphrased — no quote available because the evidence is an empty diff). It takes the run's output file, or a new run of `test/scripts/health-check.bats`, to verify it.

**Evidence:** `test/scripts/health-check.bats`, `git diff --stat d1f35fb1 HEAD -- test scripts global-instructions docs/dev-cycle.md`

---

## Claim 25: "F7 and F8 ... are three wording fixes"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:219`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count against F7 and F8 as they now stand; the rest of the sentence, that they can merge themselves, is right (Claim 26).

Before 6c8bff74 it was three: one in F7 and two in F8. That commit added a fourth to F8: "The guide's own check (`:189` and `:207`) still expects every skill to be named, so reword it to match." The count here was not changed. A brief that takes "three" from this section could leave the check contradicting the guide's new opening.

Precise version: "are small wording fixes, the guide's own check at `:189` and `:207` included, that can ride along, or go alone in a brief that merges itself."

**Evidence:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:77`, `:81-82`, `git show 6c8bff74`

---

## Claim 26: Which units need the owner's approval, and what the install delivers

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:215-222`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the never line and the self-merge floor for the six files named, the installed copy in this container, and the closing pattern; does not establish what is installed on the owner's host.

`Self-merge never: workflows/ guides/owner-questions.md` (`docs/dev-cycle.md:11`) covers the two workflow files, so unit 1 needs review. `INSTRUCTION_FILE` matches any `claude.md` (`scripts/lib/dev-cycle-read.sh:681`), so unit 2 does too. The three guides match neither the never line, nor `GATE_CODE` (`:1065`), nor any rule of `truthrule`, so a brief for the two F7 and F8 guides can merge itself. A search of the installed `workflows/branch-strategy.md` finds no `gh pr create`. a4c01bdb left `:356-358`, `:401` and `:440` as they were. (paraphrased in part — no quote available because three of these are absences)

**Evidence:** `docs/dev-cycle.md:11`, `scripts/lib/dev-cycle-read.sh:681-689`, `:1009-1020`, `:1065`, `:1092-1110`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 8a** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): pass 1's fact-check report is no longer in `docs/reviews/`; say it is at a8557a03

### Mostly Accurate
- **Claim 1** (`docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`): the Confirmed Good rows and the composition check also cite pass 1's claim numbers; add them to the sentence
- **Claim 8b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): `skills/dev-cycle/SKILL.md`, which the merge brought in, has changed on main too
- **Claim 14** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:62`): the quotation is not at `:434`, and that row has no replacement words
- **Claim 25** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:219`): F7 and F8 are four edits now, not three

### Unverifiable
- **Claim 24** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`): needs the output of the health-check run

## Goal-Alignment Note

- Success criterion: a report in the skill's format at the output path given to you, with a verdict, evidence and Scope line per claim.
- Answered: yes. Nothing found contradicts "nothing has to be fixed before the next image install", and no proposed replacement text is wrong.
- Out of scope: the three first-pass records as text to review, the health-check suite's run, the override scan's count, and a malicious author.
- Escalate: none.
- Decisions I made: raw outputs stay in the scratch directory, because only this file may be written in the repository.
