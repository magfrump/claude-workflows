Commit: 37cbd1b7

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-25-post-hoc-review-slim-global, branch review/post-hoc-slim-global)
**Scope:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` ("the report") and `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md` ("the rubric")
**Checked:** 2026-12-25
**Total claims checked:** 29
**Summary:** 18 verified, 11 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Captured output is in `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-post-hoc-review-slim-global/c2/`, written `C2/` below. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: The rubric's rows map to the findings, line references and first-pass verdicts they cite; "Scan: pre-filter, 537 of 1192 rows"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:16-60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's finding number, file lines, cited fact-check claim numbers and verdicts, the two quoted lines under Confirmed Good, and the scan count; does not establish that none of the 537 pre-filtered rows matches a finding.
**Legibility-target:** for-orchestrator-synthesis

The cited verdicts match the first pass: 17a Incorrect, 17c and 17d Stale, 7, 12, 14b and 18a Mostly accurate, 6 and 19b Unverifiable (paraphrased — no quote available because the match spans 25 claim headings in the first-pass report). The pre-filter prints "537 of 1192 rows".

Command: `scripts/override-log-prefilter.py --range 80541c27..c9669a5f`; cwd: the worktree; exit 0 when read whole (the capture kept only the first line); 2026-12-26T02:11:37Z.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:11-454`, `global-instructions/CLAUDE.md:103`, `docs/dev-cycle.md:11`, `C2/prefilter.txt`

---

## Claim 2: "Status: ✅ PASSES REVIEW", with R1 and A1 to A5 `Split` and C1 to C3 `Deferred`

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:6-39`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the status words and the status line fit the review skill's rubric rules; does not establish how the merge gate reads the file.
**Legibility-target:** for-author

The tier and status line follow the rules: "A 🔴 closed by anything but `Fixed`, `Split` or `Carried` needs the owner's `Q-NNN`" (`skills/code-review/references/rubric.md:245`). But a `Split` cell "must carry" "the tracked follow-up (Q-ID, roadmap item or branch)" (`:241`). The rubric names a section of the report instead, and says that it is "for the cycle to file" (`:8`). So the pass depends on a follow-up that nothing tracks yet. `Deferred` rows should carry an override-log row, or a reason where the log can't be edited (`:239`); C1 to C3 have neither.

Precise version, added at the end of rubric line 8: "Until the cycle files that unit, the `Split` rows have no tracked follow-up. The brief doesn't let this branch edit the roadmap or the questions files."

**Evidence:** `skills/code-review/references/rubric.md:229-248`, `skills/code-review/references/rubric.md:651-655`, `docs/working/briefs/2026-12-25-post-hoc-review-slim-global.md:39-44`

---

## Claim 3: C4, "Three lines ask for approval to delete merged branches, which Operating Modes exempts ... errs on the safe side"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:40`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three cited lines against the exemption; does not establish what other lines say about deleting branches.
**Legibility-target:** for-author

The exemption is for the local command only: "deleting branches (except `git branch -d` of an already merged branch" (`global-instructions/CLAUDE.md:87`). Two of the three lines also delete the branch on the remote. `workflows/branch-strategy.md:120-122`:

```bash
# Delete merged feature branches (needs user approval per Operating Modes)
git branch -d feat/landed-feature
git push origin --delete feat/landed-feature
```

`:436` pairs the same two commands. There the approval is required, not merely cautious. The first pass said so: "In `branch-strategy.md` the remote delete beside it does need approval." Only `workflows/parallel-worktrees.md:62` asks for more than the global file does.

Precise version: "One line asks for approval to delete merged local branches, which Operating Modes exempts (`workflows/parallel-worktrees.md:62`; older text). `workflows/branch-strategy.md:120` and `:436` also delete the remote branch, so their approval is needed".

**Evidence:** `global-instructions/CLAUDE.md:87`, `workflows/branch-strategy.md:120-122`, `workflows/branch-strategy.md:436`, `workflows/parallel-worktrees.md:62`, `docs/reviews/api-consistency-review-2026-12-25-post-hoc-review-slim-global.md:141-155`

---

## Claim 4: "Nothing has to be fixed before the next image install. One command in `workflows/branch-strategy.md` fails as written"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 16608b6f, a4c01bdb, the merge combinations and F1 to F8; does not establish anything about the parts of the 26 KB cut that this check did not read, or about how live sessions behave with the new file.
**Legibility-target:** for-orchestrator-synthesis

No finding, and nothing else seen in the two commits, loosens an approval, stop or secrets rule or breaks a session at start. The one failing command is in a procedure that runs only on request, and it fails with an error (Claim 8). The always-loaded text states the push rule correctly: "a force-push still needs approval, even after a rebase; ask before any other push" (`global-instructions/CLAUDE.md:103`).

**Evidence:** `global-instructions/CLAUDE.md:1-144`, `workflows/branch-strategy.md:227-402`, `docs/dev-cycle.md:11-61`

---

## Claim 5: 16608b6f changed "Four sentences of `global-instructions/CLAUDE.md`; wording in three guides, a test comment, the owner profile and decision-log row 98"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of files in the commit; does not establish that the omitted files hold nothing worth a finding.
**Legibility-target:** for-author

Every item listed is right. The commit also changed `docs/roadmap.md` (6 lines), `docs/working/rule-map-2026-12-25-slim-global-instructions.md` (21 lines, the reading aid the owner used) and eight review records (paraphrased — no quote available because this is the commit's file list, 17 files). The table doesn't say that these were left out.

Precise version: add to the cell "; also `docs/roadmap.md`, the rule map and the branch's own review records, which were not reviewed here". If they were reviewed, say that instead.

**Evidence:** `git show --stat 16608b6f`

---

## Claim 6: The a4c01bdb and merge rows, and "ed887f00 also hand-edited `docs/decisions/log.md` and `docs/roadmap.md` ... Row 98 states Q-543, Q-544 and Q-545 correctly ... c9669a5f added nothing of its own"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:15-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what a4c01bdb and the two merges changed and row 98 against the three answers; does not establish that the roadmap text ed887f00 wrote is right.
**Legibility-target:** for-orchestrator-synthesis

`git show --remerge-diff` of ed887f00 shows changes in those two files only, and the same command on c9669a5f prints nothing. `guides/sub-agent-briefing.md` is identical at befa95ff and c9669a5f, and `guides/README.md` differs from 16608b6f only by befa95ff's line. (Paraphrased — no quote available because the claim covers the absence of differences.) Row 98 reads "in /away mode a session pushes without asking only for a draft pull request (Q-544 [1]), and a build loop needs review to change `guides/owner-questions.md` (Q-545 [1]", which matches options [1] in the archive.

**Evidence:** `docs/decisions/log.md:121`, `docs/working/questions-archive.md:19518-19583`

---

## Claim 7: "None of the reviewed files has changed on main since the merge [observed]"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git diff --stat c9669a5f main` at 091167bb; does not establish anything about later commits.
**Legibility-target:** for-author

It holds for every file the table names. But main has since changed `docs/roadmap.md`, which 16608b6f and ed887f00 both edited, and `skills/dev-cycle/SKILL.md` (71 lines) and `scripts/build-loop.sh` (14 lines), which the pointer check covers. (Paraphrased — no quote available because this is a file list.) The pointer check is still good: it ran at d1f35fb1, and nothing under the six searched directories differs between d1f35fb1 and HEAD.

Precise version: "None of the files named in the table has changed on main since the merge [observed]. `docs/roadmap.md`, `skills/dev-cycle/SKILL.md` and `scripts/build-loop.sh` have; the pointer check below read the last two as they are at d1f35fb1."

**Evidence:** `git diff --stat c9669a5f main`, `git diff --stat d1f35fb1 HEAD`

---

## Claim 8: F1, the `gh pr create` line exits 1 with no terminal, after the push has gone out

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:26-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers gh 2.23.0 with standard input closed, and that a4c01bdb added the line; does not establish the behavior of other gh versions.
**Legibility-target:** for-orchestrator-synthesis

The output begins "must provide `--title` and `--body` (or `--fill`) when not running interactively". `git push -u origin dev-refresh-<YYYY-MM-DD>` is on the line above (`workflows/branch-strategy.md:333`). `git blame` gives line 334 to a4c01bdb.

Command: `timeout 20 gh pr create --draft --base main --head dev-refresh-2026-01-01 </dev/null`; cwd: `C2/gh3/r`; exit 1; 2026-12-26T02:11:03Z.

**Evidence:** `workflows/branch-strategy.md:327-335`, `C2/gh-a.txt`

---

## Claim 9: F1's replacement for line 334 and the sentence to add after the block

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the command is accepted and gets past the title and body check; does not establish that a pull request is created, which needs a real repository and credentials.
**Legibility-target:** for-orchestrator-synthesis

With the two flags, `gh` goes on to the API and stops at "HTTP 401: Bad credentials", which the fake token explains. The `<...>` placeholders in the title and body are inside double quotes, so a shell doesn't read them as redirects.

Command: `timeout 20 gh pr create --draft --base main --head dev-refresh-2026-01-01 --title "Integration refresh 2026-01-01: do not merge" --body "#1, #2" </dev/null`; cwd: `C2/gh3/r`; exit 1 (the 401); 2026-12-26T02:11:35Z.

**Evidence:** `C2/gh-b.txt`

---

## Claim 10a: F2, the next refresh takes the last refresh's draft pull request as work to integrate and merges the old branch whole

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:35-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the procedure's text, the help text's draft filter and a local merge of an old refresh branch; does not establish the listing itself against a live repository, or that every such merge is free of conflicts.
**Legibility-target:** for-orchestrator-synthesis

Step 1 says "Record the list. This is the set you are integrating." (`workflows/branch-strategy.md:237`) and step 3 "Merge each open PR's head branch in" (`:252`). `gh pr list --help` has "-d, --draft  Filter by draft state", so drafts are listed unless filtered. In the local run, merging the old refresh branch fast-forwarded and brought back `closed.txt`, the closed pull request's file. The quote "reference *only*" is at `:264`, and `workflows/pr-prep.md:105` does send sessions here. `workflows/pr-prep.md:500` does too, a second place that the report doesn't name.

Command: the merge sequence recorded in `C2/f2.txt`, ending `git merge --no-edit dev-refresh-1`; cwd: `C2/q2`; exit 0; 2026-12-26T02:11:35Z.

**Evidence:** `workflows/branch-strategy.md:229-264`, `workflows/pr-prep.md:105`, `workflows/pr-prep.md:500`, `C2/f2.txt`

---

## Claim 10b: "[inferred from its help text; no network here]"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:39`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one reply seen from this shell; does not establish what other hosts are reachable, or that the reply came from GitHub and not from a proxy.
**Legibility-target:** for-author

The inference tag is right, but the reason isn't quite. A `gh` call from this machine got "HTTP 401: Bad credentials (https://api.github.com/graphql)", so what stops a live test is the missing credentials and repository.

Precise version: "[inferred from its help text; not run against a real repository]"

Command, cwd, exit code and time: as in Claim 9.

**Evidence:** `C2/gh-b.txt`

---

## Claim 11: F2's and F3's replacement texts, and F3's list of lines that "still describe a push alone"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-51`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether each replacement fits the lines around it and whether the list is complete within the refresh section; does not establish wording in other workflows.
**Legibility-target:** for-author

The five lines named are right and each replacement is a true sentence. Two lines of the same section would become wrong once the edits are made:

- `workflows/branch-strategy.md:366` quotes the text that F3 changes at `:358`: "each option's "→ I run… / nothing is pushed" clause is the **conceptual model**".
- `workflows/branch-strategy.md:397`, a Done-when item: "Each open PR head was merged in". F2 tells the session to leave out `dev-refresh-*` PRs, so the item can't be ticked truthfully.

Add to F3:

- "**`:366`:** each option's "→ I run… / nothing more is pushed" clause"
- "**`:397`:** Each open PR head in the recorded list was merged in" (the rest of the item stays)

**Evidence:** `workflows/branch-strategy.md:229-237`, `workflows/branch-strategy.md:349-370`, `workflows/branch-strategy.md:394-402`, `workflows/branch-strategy.md:440`

---

## Claim 12: F4, the direct-answer rule leaves out row 12; 16608b6f introduced it

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:53-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text, its origin and the fit of "row 3, 4, 8 or 12"; does not establish how often a session would act on the literal reading.
**Legibility-target:** for-orchestrator-synthesis

At 80541c27 the line read "Answer a question directly unless a row matches it", which covered row 12. 16608b6f made it "unless it is the kind row 3, 4 or 8 describes". Row 12's example is "what should we work on next" (`global-instructions/CLAUDE.md:26`), and the dev-cycle skill's description has the same phrase.

**Evidence:** `global-instructions/CLAUDE.md:7`, `global-instructions/CLAUDE.md:26`, `skills/dev-cycle/SKILL.md:1-15`

---

## Claim 13a: F5, "Opening a PR" doesn't say that only a draft goes without asking (older)

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:59-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section's text and age; does not establish that a session would read the silence as permission.
**Legibility-target:** for-orchestrator-synthesis

`workflows/branch-strategy.md:94` reads "When ready for review, push the feature branch and open a PR targeting main:", with nothing about approval through `:106`. The text is the same at ced3a885, before the merge.

**Evidence:** `workflows/branch-strategy.md:93-106`

---

## Claim 13b: F5's added words, "In /away mode, open it as a draft; any other PR or push needs asking first (Operating Modes)"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:63`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the proposed sentence against the global rule; does not establish where in the section it reads best.
**Legibility-target:** for-author

The global rule also allows "later ordinary pushes to it while the PR is a draft" (`global-instructions/CLAUDE.md:103`), which is part of Q-544 [1]. Read literally, "any other PR or push needs asking first" takes that away.

Replace with: "In /away mode, open it as a draft; you may then make ordinary pushes to that branch while the PR is a draft. Any other PR or push needs asking first (Operating Modes). In /active mode, ask before either."

**Evidence:** `global-instructions/CLAUDE.md:103`, `docs/working/questions-archive.md:19555-19559`

---

## Claim 14: F6, pr-prep tells a session to push a rebased branch without saying it is a force-push (older)

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:65-70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines, their age, steps 2 and 4, and the fit of both replacements; does not establish how a live session behaves at that step.
**Legibility-target:** for-orchestrator-synthesis

Step 2 says "Push the branch and open a draft PR" (`workflows/pr-prep.md:141`), step 4 runs `git rebase -i origin/main`, and `:314` says "push the rebased branch to trigger CI remotely." Neither commit under review touched these lines (`git blame`: 24013120 and 2b51c2f9). "The local checks above" in the replacement exist: step 5a opens with them (`:300-312`).

**Evidence:** `workflows/pr-prep.md:137-152`, `workflows/pr-prep.md:278-314`, `guides/pr-prep-quick-ref.md:65`

---

## Claim 15: F7, the setup guide names the wrong script path; 16608b6f introduced it

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:72-76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the condition, the path the copied text runs, line 44, the installer's file list and the replacement; does not establish that an installed copy works in every project.
**Legibility-target:** for-orchestrator-synthesis

The copied section says "Run `~/.claude/scripts/questions.sh check`" (`global-instructions/CLAUDE.md:117`). The installer's list includes scripts: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`). Line 44 lists "**`scripts/`**" under what should not be copied.

**Evidence:** `guides/cross-project-setup.md:7`, `guides/cross-project-setup.md:40-47`, `devcontainer-config/install.sh:146`

---

## Claim 16a: F8, the trigger guide "says it covers "all skills"; it names 25 of 37", and its replacement sentence

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:80`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, the replacement sentence and the rest of the guide; does not establish which skills the guide ought to cover.
**Legibility-target:** for-author

The count is right, and `guides/workflow-selection.md` does cover the eight workflow routers among the twelve that are missing. The edit is incomplete, though. The guide's own check still demands all of them: "# Every skill in skills/ must appear in this guide" (`guides/skill-trigger-guide.md:189`), and "Both commands should produce no output when the guide is in sync." (`:207`). After the change the guide would say "most" at the top and "every" at the bottom.

Add to F8: "`:189`: change the comment to `# Skills in skills/ that this guide doesn't name (workflow routers are expected here)`. `:207`: change to "The first command should list only the workflow routers and skills left out on purpose; the second should produce no output.""

(Run on this tree, the second command prints nothing, so it needs no change.)

**Evidence:** `guides/skill-trigger-guide.md:5`, `guides/skill-trigger-guide.md:184-207`, `guides/workflow-selection.md:13-59`

---

## Claim 16b: F8's `code-simplifier` point, headed "(older)"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:78-81`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted words, the agent file's own words and where the line came from; does not establish what the agent does when run.
**Legibility-target:** for-author

The mismatch and the replacement words are right: the agent file says "Simplifies and refines code for clarity, consistency, and maintainability". "Older" is true of the wording only. The old global file had it at `:85`, but `guides/skill-trigger-guide.md` had no `code-simplifier` line before this merge (at ced3a885), and `git blame` gives line 126 to 16608b6f.

Precise version: add to the bullet "The words are older; this merge moved them here from the global file."

**Evidence:** `guides/skill-trigger-guide.md:126`, `git show b0c72baf:global-instructions/CLAUDE.md` line 85, `git show ced3a885:guides/skill-trigger-guide.md`

---

## Claim 17: "Three lines ask for approval to delete merged branches ... though the global file lets `git branch -d` of a merged branch go without asking. Older, and it errs on the safe side."

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:85`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three lines against the exemption; does not establish other branch-deletion text.
**Legibility-target:** for-author

Same evidence as Claim 3: `workflows/branch-strategy.md:120-122` and `:436` also run "git push origin --delete", which the exemption doesn't cover. A reader who took the note as leave to relax those two lines would drop a required approval.

Replace with: "`workflows/parallel-worktrees.md:62` asks for approval to delete merged branches, though the global file lets `git branch -d` of a merged branch go without asking. Older, and it errs on the safe side. `workflows/branch-strategy.md:120` and `:436` ask too, and rightly: they also delete the branch on the remote."

**Evidence:** `global-instructions/CLAUDE.md:87`, `workflows/branch-strategy.md:120-122`, `workflows/branch-strategy.md:436`, `workflows/parallel-worktrees.md:62`

---

## Claim 18: The other two notes: no text on marking a draft ready; the owner profile names "Returning to /active" as evidence read

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:86-87`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old and new global files and `docs/audiences/owner.md:10-18`; does not establish that no document outside the harness says it.
**Legibility-target:** for-orchestrator-synthesis

`docs/audiences/owner.md:17-18` reads "the global CLAUDE.md's "Running questions document" and "Returning to /active"", inside the "**Evidence read:**" list. Neither Operating Modes text mentions taking a pull request out of draft (paraphrased — no quote available because the claim covers absence of text).

**Evidence:** `docs/audiences/owner.md:10-18`, `global-instructions/CLAUDE.md:81-111`

---

## Claim 19a: "What does not resolve: none", with both tables

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:91-127`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the report's own searches, repeated here, and each table row's target; does not establish a file that restates an old rule in different words without naming it, which the report also says.
**Legibility-target:** for-orchestrator-synthesis

Each named heading exists, and the seven dropped headings are named by no pointer. (Paraphrased — no quote available because the claim covers about 40 pointers in 25 files.) "Seven places" for "Operating Modes" in the branch-strategy workflow is right: `:120`, `:187`, `:329`, `:338-339`, `:369`, `:379`, `:419`. One pointer names a label that is gone: "per the global `Fresh session for implementation` rule" (`workflows/research-plan-implement.md:404`). The table says so, and the content is still there: "a fresh session for implementation that starts from the plan artifact" (`global-instructions/CLAUDE.md:67`).

**Evidence:** `global-instructions/CLAUDE.md:5-136`, `guides/owner-questions.md:47-57`, `guides/workflow-selection.md:105-119`, `scripts/health-check.sh:1199-1203`, `workflows/research-plan-implement.md:404`

---

## Claim 19b: "The remaining hits name the file as a path to guard, scan, copy or leave unloaded ... or only use a word such as "shared thoughts". None depends on a section."

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:129`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers hits of the report's first search that are in neither table; does not establish hits outside the six directories.
**Legibility-target:** for-author

A few remaining hits point at a rule or a mode, and all of them resolve:

- `guides/README.md:31`: "Three worked examples grounding the debugging defaults"
- `guides/pr-prep-quick-ref.md:52`: "split the unit (in /away mode without asking)"
- `patterns/requesting-user-input.md:111`: "implementation in /away mode"

Precise version: add before "None depends on a section": "Three more use a mode or the debugging defaults and resolve: `guides/README.md:31`, `guides/pr-prep-quick-ref.md:52` and `patterns/requesting-user-input.md:111`." Then change the next sentence to "None of the others depends on a section."

The last sentence, that every guide and workflow the global file names exists, is right (7 guides and 10 workflows, all present).

**Evidence:** `guides/README.md:31`, `guides/pr-prep-quick-ref.md:52`, `patterns/requesting-user-input.md:111`

---

## Claim 20: The "Operating Modes" table: no approval, stop or secrets rule lost or looser, one stricter

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:131-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 16 rows against both files and the text of Q-544 [1]; does not establish that non-approval text is all kept (the old note on `/away` being intercepted as a command is gone) or how sessions behave.
**Legibility-target:** for-orchestrator-synthesis

The old list "**Still require user approval (regardless of mode):**" and the new "**In either mode, get approval first:**" (`:87`) hold the same items. The old sample was "I will commit and push autonomously after each completed step." Q-544 [1] reads "It may push the feature branch it made for a draft pull request, and ordinary updates while that stays a draft", with "You are asked before any other push", and the new `:103` says the same. "No secrets in entries: the file leaves the project." is identical in both files.

**Evidence:** `global-instructions/CLAUDE.md:77-119`, `git show b0c72baf:global-instructions/CLAUDE.md` lines 169-304, `docs/working/questions-archive.md:19543-19562`

---

## Claim 21: "The command added to the branch-strategy workflow": order, branch name and the sentence about modes are right

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:154-159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers gh's help text and steps 2 and 7; does not establish a run against a live remote.
**Legibility-target:** for-orchestrator-synthesis

`gh pr create --help` says "Use `--head` to explicitly skip any forking or pushing behavior." Step 2 creates the branch with `git checkout -b dev-refresh-<YYYY-MM-DD> main` (`workflows/branch-strategy.md:246`).

**Evidence:** `workflows/branch-strategy.md:239-250`, `workflows/branch-strategy.md:327-335`

---

## Claim 22: "`scripts/build-loop.sh --settings` prints it as set, and the gate's own pattern matches `guides/owner-questions.md` and no other guide"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:164`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the settings output and `never_res` run over every `guides/*.md`; does not establish a full refused merge, as the report says.
**Legibility-target:** for-orchestrator-synthesis

The output is "never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch". The second pattern is `^guides/owner-questions\.md(/|$)`, and it is the only guide matched.

Commands: `scripts/build-loop.sh --settings`, exit 0, 2026-12-26T02:08:45Z; `bash C2/ro2.sh`, which loads the script's `never_res`, 2026-12-26T02:11:37Z (its last test is a non-match, so the script's own exit code is 1); cwd: the worktree.

**Evidence:** `docs/dev-cycle.md:11`, `scripts/build-loop.sh:1682-1697`, `C2/settings.txt`, `C2/never.txt`

---

## Claim 23: Prior failures: the search and FP-008, FP-147 and FP-167

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:170-175`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the search's hits and what the three entries say; does not establish that no other entry applies under other words.
**Legibility-target:** for-orchestrator-synthesis

The search returns exactly these three. FP-008 is "symptom:dangling-reference-test-failure-after-removal", FP-147 "exit-status-read-through-process-substitution-is-lost" and FP-167 "tracked-symlink-to-absolute-host-path-is-dangling".

**Evidence:** `docs/failure-patterns.md:151`, `docs/failure-patterns.md:290`, `docs/failure-patterns.md:310`

---

## Claim 24: The probe exits 3 with the quoted first line; "94 tests, all pass"; the hermeticity lint passes

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe, the lint, the count and a pass of 27 of the 94 tests; does not establish that the 67 tests of `test/scripts/health-check.bats` pass, which the brief said not to re-run.
**Legibility-target:** for-orchestrator-synthesis

The first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." The counts are 6, 21 and 67, which make 94.

Commands, cwd the worktree: `scripts/confine-tests.sh --probe`, exit 3; `scripts/hermeticity-lint --root .`, exit 0; `bats test/agents-gemini-sync.bats test/scripts/build-loop-read.bats`, exit 0, 27 ok (all begun 2026-12-26T02:08:45Z); `bats --count` per file, 2026-12-26T02:11:37Z.

**Evidence:** `C2/probe.txt`, `C2/lint.txt`, `C2/bats.txt`, `C2/count.txt`

---

## Claim 25: "For the dev cycle": both units need the owner's approval; F7 and F8 could go alone in a brief that merges itself

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:213-220`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named file against the never line and the self-merge floor; does not establish that the unit's list of edits is complete (Claims 11, 13b and 16a add to it).
**Legibility-target:** for-orchestrator-synthesis

The two workflow files match the never line. The floor refuses `global-instructions/CLAUDE.md` with the word `instr` ("an instruction or prompt file, which sessions load from the checkout"). It passes the three guides, and the never line doesn't match them, so a self-merge brief may change them.

Command: `bash C2/ro3.sh`, which calls the library's `floor` on each path; cwd: the worktree; 2026-12-26T02:11:35Z; exit 0 for the first run (the captured run was cut to 8 lines).

**Evidence:** `docs/dev-cycle.md:44-61`, `scripts/lib/dev-cycle-read.sh:1066-1129`, `C2/floor.txt`, `C2/never.txt`

---

## Claims Requiring Attention

### Incorrect

None.

### Stale

None.

### Mostly Accurate

- **Claim 2** (`docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`): the `Split` rows have no tracked follow-up until the cycle files one; say so.
- **Claim 3** (`docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:40`): two of the three lines also delete the remote branch, so their approval is needed.
- **Claim 5** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14`): 16608b6f also changed the roadmap, the rule map and review records.
- **Claim 7** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): true of the table's files; the roadmap, the dev-cycle skill and `scripts/build-loop.sh` have changed.
- **Claim 10b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:39`): a call from here got a 401 from api.github.com, so "no network here" is not the reason.
- **Claim 11** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-51`): add `workflows/branch-strategy.md:366` and `:397`, which the proposed edits would make wrong.
- **Claim 13b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:63`): the added words forbid the ordinary follow-up pushes that Q-544 [1] allows.
- **Claim 16a** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:80`): the guide's own check at `:189` and `:207` still demands every skill.
- **Claim 16b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:81`): the wording is older; the line in this guide came with the merge.
- **Claim 17** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:85`): same as Claim 3.
- **Claim 19b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:129`): three remaining hits do name a mode or the debugging defaults; all resolve.

### Unverifiable

None.

## Goal-Alignment Note

- Success criterion: a report in the skill's format at the output path given to you, with a verdict, evidence and Scope line per claim.
- Answered: all seven groups of claims. Nothing contradicts "nothing has to be fixed before the next image install".
- Out of scope: the 26 KB cut itself, and the owner's choices in Q-543 to Q-545. `test/scripts/health-check.bats` was counted, not run.
- Escalate: Claims 11, 13b and 16a change words that a later brief would copy, so correct them before the report is used. Claim 17 matters if anyone relaxes the branch-deletion lines.
- Decisions I made: captured output stays in the scratch directory, since the brief allows one file in the repository. `docs/reviews/hallucination-patterns.md` was not touched; no claim was fabricated.
