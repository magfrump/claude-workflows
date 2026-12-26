Commit: 37cbd1b7

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-25-post-hoc-review-slim-global)
**Scope:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` ("the report") and `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md` ("the rubric")
**Checked:** 2026-12-25
**Total claims checked:** 26
**Summary:** 19 verified, 5 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

`docs/reviews/hallucination-patterns.md` was read (its first entries in full); no claim matches a logged pattern. Raw output of executed checks is in `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-post-hoc-review-slim-global/c3/` (called C3 below), because this run may write only this file to the repository. The deciding lines are quoted here. A search over `docs/reviews/*<key>.md` showed me three single lines of the r1 and r2 reports; I had already seen the 401 behind Claim 8b in my own run.

---

## Claim 1: The rubric's tiers, statuses and pass result

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:6-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the status words, their use per tier and the source verdicts of R1 and A1 to A6; does not establish that the cycle will file the follow-up units, or the "537" in the override scan.

The format allows `Split` on 🔴 and 🟡 rows: "moved to another unit | the tracked follow-up (Q-ID, roadmap item or branch)", and "A 🔴 closed by anything but `Fixed`, `Split` or `Carried` needs the owner's `Q-NNN`" (`skills/code-review/references/rubric.md:241`, `:245`). So a split R1 does not block the pass. The first pass's verdicts match the rows: 17a Incorrect, 17c and 17d Stale, 7, 12, 14b and 18a Mostly accurate, 6 and 19b Unverifiable (paraphrased — no quote available because it is a comparison of nine verdict lines). The override log holds 1192 dated rows, as the scan line says.

**Evidence:** `skills/code-review/references/rubric.md:232-247`, `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:112-454`

---

## Claim 2: The rubric's line references and its agreement with the report

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:16-42`, `:59-60`, `:82-83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every file and line the rows name and the F-number and follow-up unit each gives; does not establish the wording points of Claims 9b and 15, which the rubric's A2 and C4 share by reference.

Each cited line holds the text described, for example `workflows/branch-strategy.md:334` "gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>" and `global-instructions/CLAUDE.md:103` "ask before any other push". F1 to F8 each have a row, and the units named match the report's last section, where F7 and F8 "can ride along" with unit 1 (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:217`).

**Evidence:** `workflows/branch-strategy.md:229-237`, `:327-358`, `:401`, `:440`, `workflows/pr-prep.md:314`, `:440`, `guides/skill-trigger-guide.md:5`, `:126`

---

## Claim 3: "Nothing has to be fixed before the next image install. One command in `workflows/branch-strategy.md` fails as written"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the texts 16608b6f and a4c01bdb changed, the merges and F1 to F8; does not establish the 26 KB cut itself or how a live session behaves with the new file, and "fails" holds only without a terminal (the report says so at :30).

No approval, stop or secrets rule is lost (Claim 17), no pointer dangles (Claim 16), and the push rule reads as the owner chose. The failing command stops with an error, creates nothing, and is used only in a refresh of open GitHub PRs. The refresh itself keeps the gate on the shared branch: "Do **not** force-push over the shared `dev` to swap it in." (`workflows/branch-strategy.md:337`).

Command, directory, exit code and time: see Claim 7.

**Evidence:** `workflows/branch-strategy.md:327-341`, `global-instructions/CLAUDE.md:81-119`, C3 `gh/log.txt`

---

## Claim 4: 16608b6f changed "Four sentences of `global-instructions/CLAUDE.md`; wording in three guides, a test comment, the owner profile and decision-log row 98"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the file list of 16608b6f; does not establish anything about the content of the omitted files.

All the items listed are right. The commit also changed `docs/roadmap.md` (6 lines), `docs/working/rule-map-2026-12-25-slim-global-instructions.md` (21 lines) and nine review records, by `git show --stat 16608b6f`. The list reads as complete.

**Precise version:** end the cell with "decision-log row 98; also the roadmap item, the rule map and that branch's review records, which were not reviewed".

**Evidence:** commit 16608b6f (`git show --stat`)

---

## Claim 5: What the merges ed887f00 and c9669a5f did, and row 98

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:16`, `:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what each merge changed beyond a mechanical merge and row 98's text; does not establish the quality of the roadmap edit.

`git show --remerge-diff --name-only ed887f00` lists only `docs/decisions/log.md` and `docs/roadmap.md`. `git diff c9669a5f^2 c9669a5f` is empty, so c9669a5f added nothing. `guides/sub-agent-briefing.md` has the same blob (cea78514) at befa95ff and c9669a5f, and befa95ff is not an ancestor of 16608b6f, so the README was a real, conflict-free combination (paraphrased — no quote available because these are git results). Row 98 (`docs/decisions/log.md:121`) says "in /away mode a session pushes without asking only for a draft pull request (Q-544 [1]), and a build loop needs review to change `guides/owner-questions.md` (Q-545 [1]" and cites "Q-543 [1]" (excerpt ends inside the row — read).

**Evidence:** `docs/decisions/log.md:121`, commits ed887f00, c9669a5f, befa95ff

---

## Claim 6: "None of the reviewed files has changed on main since the merge [observed]"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `git diff c9669a5f main` over the files the two commits and merges touched and those the pointer tables name; does not establish the state of main after this check.

True for every file in the "What was reviewed" table. Not true for `docs/roadmap.md`, which 16608b6f and ed887f00 changed and which the next paragraph of the report discusses: main has changed it since (17 lines). Two files in the pointer tables also changed on main: `skills/dev-cycle/SKILL.md` (71 lines) and `scripts/build-loop.sh` (14 lines). The searches ran at d1f35fb1, which holds those changes, so the "resolves" results stand.

**Precise version:** "None of the files in this table has changed on main since the merge [observed]. `docs/roadmap.md`, `skills/dev-cycle/SKILL.md` and `scripts/build-loop.sh` have; the pointer check below read their current text."

**Evidence:** `git diff --stat c9669a5f main`; `git merge-base main HEAD` = d1f35fb1

---

## Claim 7: F1, the `gh pr create` line fails after the push, and its replacement

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:26-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the command as written and the replacement, with no terminal, on gh 2.23.0; does not establish a created pull request (no valid login) or another gh version's wording.

As written: "must provide `--title` and `--body` (or `--fill`) when not running interactively", exit 1. With the report's `--title` and `--body`, the same command passes that check and reaches the server: "HTTP 401: Bad credentials". The push is the line above it (`workflows/branch-strategy.md:333`: `git push -u origin dev-refresh-<YYYY-MM-DD>`). `git blame` gives a4c01bdb for line 334. The sentence to add after the block is true and fits.

Command: `timeout 20 gh pr create --draft --base main --head dev-refresh-2026-12-25 [--title … --body …] </dev/null`; cwd C3 `gh/r`; exit 1 for both, for the different reasons quoted; 2026-12-26 02:15:45 UTC.

**Evidence:** `workflows/branch-strategy.md:327-335`, C3 `gh/log.txt`

---

## Claim 8a: F2, the next refresh takes in the last refresh's pull request

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:35-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text of steps 1, 3 and 7 and a local merge reproduction; does not establish a live `gh pr list` that shows a draft.

Step 1: "This is the set you are integrating." (`workflows/branch-strategy.md:237`). Nothing in the procedure (read to :402) skips or closes a refresh PR. `gh pr list --help` has `-s, --state … (default "open")` and a separate `-d, --draft  Filter by draft state`, so drafts are in the open list unless filtered. In a throwaway repo, a new branch from main that merged `feat/a` and then the old `dev-refresh-1` came back with file `c`, which only the dropped branch had; both merges exited 0. `workflows/pr-prep.md:105` does send sessions to this step.

Command: a script of `git merge --no-edit` calls; cwd C3 `gh/m`; exit 0; 2026-12-26 02:15 UTC.

**Evidence:** `workflows/branch-strategy.md:229-262`, `:327-341`, `workflows/pr-prep.md:105`, C3 `gh/log.txt`, C3 `gh/m`

---

## Claim 8b: "[inferred from its help text; no network here]"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:39`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the reason given for not running the command; does not establish that the inference about drafts is wrong (it is right, Claim 8a).

`gh` does reach GitHub from this sandbox: the run in Claim 7 got "HTTP 401: Bad credentials (https://api.github.com/graphql)", exit 1. The branch's own first fact-check records the same answer (`docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:330`). What is missing is a login, not a network. It does not affect any finding.

**Replace with:** "[inferred from its help text; not run, since this session has no GitHub login]"

Command, directory and time: as Claim 7.

**Evidence:** C3 `gh/log.txt`, `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:330`

---

## Claim 8c: F2's two replacement texts are enough

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-42`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the texts are true and agree with the rest of the section; does not establish how a session would act on the mismatch.

Both texts are right and stop the problem. One "Done when" item would then contradict them: "Each open PR head was merged in" (`workflows/branch-strategy.md:397`, excerpt ends inside the item — read). An open refresh PR is now left out on purpose. The report's closing advice is about just this kind of leftover summary.

**Add to F2:** "Change `:397` to begin: 'Each PR head on the recorded list was merged in'"

**Evidence:** `workflows/branch-strategy.md:237`, `:395-399`

---

## Claim 9a: F3, three other places still describe a push alone

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:44-46`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `:401`, `:440` and `:356-358`; does not establish that these are the only such places (Claim 9b names one more).

`:401`: "The fresh branch was pushed as its own ref for inspection"; `:440`: "verify, push as new ref"; `:358`: "nothing is pushed." (excerpts from single lines — each read whole). None is newer than a4c01bdb by `git blame`.

**Evidence:** `workflows/branch-strategy.md:356-358`, `:401`, `:440`

---

## Claim 9b: F3's replacement texts fit the lines they name

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:48-51`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four replacements against the lines around them; does not establish which wording the owner would prefer.

The texts for `:401` and `:440` fit. Two gaps:

- `:356-357` is given as a range, but the text replaces only its middle. The lines are: "**Keep as a separate ref** → nothing is force-pushed; `dev-refresh-<YYYY-MM-DD>` stays up for review and the team's `dev` is left untouched." Pasted over the range, the fragment drops both safety statements.
- `:358` is quoted lower down, at `:366`: `each option's "→ I run… / nothing is pushed" clause is the **conceptual model**`. The change makes that quotation wrong, and F3 does not mention it.

**Replace the report's line 50 with:** "**`:356-357`:** change only 'stays up for review' to 'and its draft PR stay up for review'; keep the rest of the option"
**Replace the report's line 51 with:** "**`:358`:** change 'nothing is pushed' to 'nothing more is pushed, and the draft PR stays open until you say'; change the same words quoted at `:366` to 'nothing more is pushed'"

**Evidence:** `workflows/branch-strategy.md:349-370`

---

## Claim 10: F4, the direct-answer rule leaves out row 12

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:53-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text, its origin and the replacement; does not establish how often a session would misroute.

`global-instructions/CLAUDE.md:7`: "Answer a question directly, unless it is the kind row 3, 4 or 8 describes"; `:26`: "\"run the dev cycle\", \"what should we work on next\"". Before 16608b6f the line read "Answer a question directly unless a row matches it", which covered row 12, so 16608b6f introduced the gap. "the kind row 3, 4, 8 or 12 describes" reads correctly.

**Evidence:** `global-instructions/CLAUDE.md:7`, `:26`, commit 16608b6f

---

## Claim 11: F5, "Opening a PR" does not say that only a draft goes without asking (older)

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:59-63`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the section at :93-106 and the added sentence; does not establish that a session has acted on the silence.

`workflows/branch-strategy.md:94`: "When ready for review, push the feature branch and open a PR targeting main:". The section never mentions approval. `git blame` gives 9eaa04d9 and 394666e8, both older. The added sentence agrees with `global-instructions/CLAUDE.md:103` and `:93`.

**Evidence:** `workflows/branch-strategy.md:93-106`

---

## Claim 12: F6, pr-prep has a session push a rebased branch without naming the force-push (older)

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:65-70`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both lines, their age and both replacements; does not establish the case where the rebase rewrites nothing, in which an ordinary push works (the report says "If that rewrites commits").

`workflows/pr-prep.md:314`: "If you opened a draft PR in step 2, push the rebased branch to trigger CI remotely." Step 2 pushed it (`:141`) and step 4 runs `git rebase -i origin/main` (`:281`). `guides/pr-prep-quick-ref.md:65`: "Push to trigger remote CI if draft PR exists". Blame: 24013120 and 2b51c2f9, both older. "The local checks above" exist at `:302-312`.

**Evidence:** `workflows/pr-prep.md:137-150`, `:278-316`, `guides/pr-prep-quick-ref.md:65`

---

## Claim 13: F7, the setup guide names the wrong script path

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:72-76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the condition, the path the copied text runs, the installer and the origin; does not establish an install into another project.

`guides/cross-project-setup.md:7`: "unless the project also has `scripts/questions.sh`"; the copied section: "Run `~/.claude/scripts/questions.sh check`" (`global-instructions/CLAUDE.md:117`). The installer's payload list includes `scripts` (`devcontainer-config/install.sh:146`: "CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)"). `guides/cross-project-setup.md:44` lists `scripts/` under "What to skip". Blame gives 16608b6f.

**Evidence:** `guides/cross-project-setup.md:7`, `:40-44`, `devcontainer-config/install.sh:136-146`

---

## Claim 14: F8, two loose descriptions in the skill guide (older)

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:78-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count, both quotations, their age and both replacements; does not establish which skills the guide ought to cover.

`skills/` holds 37 directories; the guide names 25 (a grep per name). The 12 missing include eight workflow routers, and all eight workflows are in the table at `guides/workflow-selection.md:123-134`, so the replacement sentence is true. The agent's own file says "Simplifies and refines code for clarity, consistency, and maintainability". "reuse, quality, and efficiency" was already in the old global file (`b0c72baf:global-instructions/CLAUDE.md:85`), though 16608b6f rewrote the guide's line around it, so "older" is right for the words.

**Evidence:** `guides/skill-trigger-guide.md:5`, `:126`, `guides/workflow-selection.md:121-134`, `/home/node/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:3`

---

## Claim 15: "Three lines ask for approval to delete merged branches ... though the global file lets `git branch -d` of a merged branch go without asking"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:85`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three cited lines (also the rubric's C4, line 40); does not establish whether any of them should change.

Right for `workflows/parallel-worktrees.md:62`. The two lines in `workflows/branch-strategy.md` also delete the branch on the remote: `:122` "git push origin --delete feat/landed-feature" and `:436` "`git branch -d feat/name && git push origin --delete feat/name`". The exemption covers only `git branch -d`, so asking is required there, not extra caution. A reader who took the note as a reason to drop the approval would be wrong.

**Add after "without asking.":** "In `branch-strategy.md` the same lines also delete the remote branch, which does need approval."

**Evidence:** `workflows/branch-strategy.md:120-122`, `:436`, `workflows/parallel-worktrees.md:62`, `global-instructions/CLAUDE.md:87`

---

## Claim 16: "What does not resolve: none", with both tables

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:91-129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every hit of the report's three searches in the six directories, plus my own for dropped rules ("one task per session", "context budget", "stop-and-wait", "one fix per diagnosis"); does not establish pointers that paraphrase a rule without any of these words.

I re-ran the searches (233 hits for the first) and compared each target with the new file. The headings that went (such as "Decision-helper skills", "Autonomous Commit Format", "Returning to /active") are named by no live pointer in the six directories; "How workflows compose" and "Plugin-shipped skills" now have their headings in guides (paraphrased — no quote available because the claim covers absence of matches). The loosest one is as the report says: `workflows/research-plan-implement.md:404` cites "the global `Fresh session for implementation` rule", and `global-instructions/CLAUDE.md:67` keeps "a fresh session for implementation that starts from the plan artifact". "Seven places" in `workflows/branch-strategy.md` is right: `:120`, `:187`, `:329`, `:338-339`, `:369`, `:379`, `:419`. The five section names in `scripts/health-check.sh:1199-1203` all exist as headings. Every guide and workflow the global file names exists.

**Evidence:** `global-instructions/CLAUDE.md:5-138`, `guides/owner-questions.md:47-57`, `guides/workflow-selection.md:105-119`, C3 `hits.txt`

---

## Claim 17: The "Operating Modes" table: no rule lost or looser, one stricter

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:131-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row against the old section, the new section and Q-544's option [1]; does not establish how a session applies the text, or rules outside this section.

Q-544 [1]: "It may push the feature branch it made for a draft pull request, and ordinary updates while that stays a draft | You are asked before any other push". New file (`:103`): "this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push". The approval, stop, defer and logging items each have their counterpart (`:87`, `:93-97`, `:104-111`). The old /away list said only "Opening draft PRs", with no word on pushes, as the table says.

**Evidence:** `global-instructions/CLAUDE.md:81-119`, `b0c72baf:global-instructions/CLAUDE.md:205-307`, `docs/working/questions-archive.md:19543-19562`

---

## Claim 18: The order, branch name and mode sentence of the added command are right

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:154-159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers gh 2.23.0's documented `--head` behaviour, step 2's branch and the mode sentence; does not establish a completed push and PR.

`gh pr create --help`: "Use `--head` to explicitly skip any forking or pushing behavior." Step 2: `git checkout -b dev-refresh-<YYYY-MM-DD> main` (`workflows/branch-strategy.md:246`). The sentence at `:328-330` agrees with `global-instructions/CLAUDE.md:93` and `:103`.

Command: `gh pr create --help`; cwd C3 `gh/r`; exit 0; 2026-12-26 02:15 UTC.

**Evidence:** `workflows/branch-strategy.md:239-250`, `:327-335`, C3 `gh/log.txt`

---

## Claim 19: The never line covers `guides/owner-questions.md` and no other guide

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:164`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the settings reader and the gate's `never_res` pattern over every file in `guides/`; does not establish a full refused merge, as the report says.

`scripts/build-loop.sh --settings` prints "never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch". The script's own function gives `^guides/owner-questions\.md(/|$)`, which matched that guide alone.

Command: `timeout 60 bash C3/floor.sh`; cwd the worktree; exit 0; 2026-12-26 02:17:51 UTC. Its output was read in the terminal and not saved; the script is kept so it can be re-run.

**Evidence:** `docs/dev-cycle.md:11`, `scripts/build-loop.sh:1686-1697`, C3 `floor.sh`

---

## Claim 20: Prior art, prior failures

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:166-175`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the stated search returns exactly those three entries and that A2 is Q-545's subject; does not establish that no other entry is relevant.

The search gives FP-008 ("dangling-reference-test-failure-after-removal"), FP-147 ("exit-status-read-through-process-substitution-is-lost") and FP-167 ("tracked-symlink-to-absolute-host-path-is-dangling"), and nothing else (`docs/failure-patterns.md:151`, `:290`, `:310`). Q-545 says "row A2 of the branch's review rubric is the same point" (`docs/working/questions-archive.md:19575`).

**Evidence:** `docs/failure-patterns.md:151`, `:290`, `:310`, `docs/working/questions-archive.md:19575`

---

## Claim 21a: The probe's exit and first line, the count of 94 tests, and the lint

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe, the counts and the lint, and that two of the three suites pass; does not establish that `test/scripts/health-check.bats` passes (Claim 21b).

`scripts/confine-tests.sh --probe`: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", exit 3. `bats --count`: 6 + 21 + 67 = 94. `scripts/hermeticity-lint --root .`: "147 test file(s) checked, no unstubbed network spawns.", exit 0. `scripts/run-tests.sh test/agents-gemini-sync.bats test/scripts/build-loop-read.bats`: 27 ok, 0 not ok, exit 0.

All in the worktree, 2026-12-26 between 02:14 and 02:18 UTC.

**Evidence:** `scripts/run-tests.sh:29`, C3 `tests.txt`

---

## Claim 21b: "94 tests, all pass"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:189`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 67 tests of `test/scripts/health-check.bats` only; does not cast doubt on the other 27, which I ran.

Execution required: my brief said not to re-run this suite because it is slow. The report names no log. A saved `1..94` output would settle it.

**Evidence:** `test/scripts/health-check.bats` (count 67)

---

## Claim 22: The "For the dev cycle" section describes each unit's approval route rightly

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:213-220`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the never line and the self-merge floor for the seven files involved; does not establish the size of the edits, or a full `--check` of a real branch.

The never pattern matched `workflows/branch-strategy.md`; `^workflows(/|$)` covers `workflows/pr-prep.md` too. The floor refuses `global-instructions/CLAUDE.md` ("instr", an instruction file). `guides/pr-prep-quick-ref.md`, `guides/cross-project-setup.md` and `guides/skill-trigger-guide.md` pass both, so F7 and F8 can indeed go in a brief that merges itself. The test proposed for unit 1 works: Claim 7 is that test. If Claims 8c and 9b are accepted, their edits are in `workflows/branch-strategy.md` as well, so the route does not change.

Command: as Claim 19.

**Evidence:** `docs/dev-cycle.md:11`, `:20-61`, `scripts/lib/dev-cycle-read.sh:1092-1109`, C3 `floor.sh`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:39`): the network is there (GitHub answered 401); the login is missing. Say "not run, since this session has no GitHub login".

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14`): the list leaves out the roadmap, the rule map and the review records.
- **Claim 6** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): true of the table's files, not of `docs/roadmap.md`; two files in the pointer tables changed too.
- **Claim 8c** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41`): F2's fix leaves `workflows/branch-strategy.md:397` contradicting it.
- **Claim 9b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:50-51`): the `:356-357` text would drop two safety statements if pasted over the range, and `:366` quotes the words that `:358` changes.
- **Claim 15** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:85`): two of the three lines also delete a remote branch, which does need approval.

### Unverifiable
- **Claim 21b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:189`): 67 of the 94 tests were not re-run, by instruction; a saved log would settle it.

## Goal-Alignment Note

- Success criterion: a report in the skill's format at the output path given to you, with a verdict, evidence and Scope line per claim.
- Answered: all seven points of the brief. Nothing must be fixed before the next image install.
- Out of scope: the 26 KB cut, the owner's choices in Q-543 to Q-545, and the first pass's three records except as evidence.
- Escalate: nothing for the owner. Claims 8c and 9b should be corrected before a brief is written from F2 and F3, since a brief would copy the wording.
- Decisions I made: no entry was added to `docs/reviews/hallucination-patterns.md`, because this run may write only its own file and the one Incorrect claim is not an invented symbol or option.
