Commit: c8f8fc14

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-25-post-hoc-review-slim-global)
**Scope:** `git diff main...HEAD`: the report `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` and the rubric `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md`
**Checked:** 2026-12-25
**Total claims checked:** 29
**Summary:** 23 verified, 4 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

The hallucination log (`docs/reviews/hallucination-patterns.md`) was read first; no claim matches a logged pattern. In this report "the report" is the research doc, and SCRATCH is `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-post-hoc-review-slim-global/d3`, which holds the raw output of every executed claim. WT is the worktree root. Timestamps are the sandbox clock (UTC).

---

## Claim 1: Rubric rows R1 and A1 to A6: finding, tier, location, source

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:16-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row's location, its pass 1 claim number and verdict, and its agreement with F1 to F4, F7 and F8; does not establish that the follow-up units are filed anywhere (Claim 3).

Pass 1's fact-check report at a8557a03 gives 17a Incorrect, 17c and 17d Stale, and 7, 12, 14b and 18a Mostly accurate, as the rows say (paraphrased — no quote available because the evidence is the heading and verdict lines of seven separate claims). The locations hold the text the rows describe, for example `workflows/branch-strategy.md:334`: `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>`.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md` at a8557a03, `workflows/branch-strategy.md:334`

---

## Claim 2: Rubric rows A7 to A17, "Fixed in 6c8bff74"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:30-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each row matches a pass 2 claim and that 6c8bff74 edits the text it names; does not clear the new wording itself, which Claims 11, 13 and 26 check.

Pass 2 has one Incorrect claim (14) and fourteen Mostly accurate ones (1, 3, 4, 8, 10, 15, 16, 17, 20, 23, 24, 25, 29, 34); the eleven rows cite exactly those fifteen, and `git show 6c8bff74` has a hunk for each (paraphrased — no quote available because the evidence spans fifteen verdict lines and a long diff).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:15-848`, commit 6c8bff74

---

## Claim 3: "The ready marker carries both units for the cycle to file on the roadmap"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the branch at c8f8fc14; does not establish what the marker will say when it is written.

`git log --oneline main..HEAD --grep 'handoff:'` prints nothing, so no ready marker exists yet (paraphrased — no quote available because the claim covers absence of a commit). To verify: read the marker's body once it is committed. The six `Split` rows rest on it, since `skills/code-review/references/rubric.md` asks a `Split` cell for "the tracked follow-up (Q-ID, roadmap item or branch)".

**Evidence:** `git log main..HEAD`, `skills/code-review/references/rubric.md:241`

---

## Claim 4: Rubric header, green rows, confirmed-good rows, skipped critics and composition check

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:1-95`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stamp, run counts, status line, C1 to C7, and the two confirmed rows as records of passes 1 and 2; does not re-derive "537 of 1192 rows", and does not cover this third pass, which the rubric does not record yet.

The status words are ones the format defines, and the passing label is its fixed text: `single-sample review; absence of findings is not an attestation` (`skills/code-review/references/rubric.md:655`). C4's split is right: `workflows/branch-strategy.md:122` reads `git push origin --delete feat/landed-feature`, so `:120` also covers a remote deletion. "five files under `docs/`" is true at 37cbd1b7, the commit pass 2 read; at c8f8fc14 the same command prints eight, because 6c8bff74 committed the three replicate files (paraphrased — no quote available because the evidence is two `git diff --stat` listings).

**Evidence:** `skills/code-review/references/rubric.md:225-248`, `workflows/branch-strategy.md:120-122`, `workflows/branch-strategy.md:436`

---

## Claim 5: "Nothing has to be fixed before the next image install. One command in `workflows/branch-strategy.md` fails as written"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all of F1 to F8 and my own reading of 16608b6f, a4c01bdb and the new Operating Modes text; does not cover the 26 KB cut itself or a real image install.

Nothing contradicts it. The one executable defect stops loudly (Claim 9). No approval, stop or secrets rule is lost (Claim 22), no pointer dangles (Claims 20 and 21), and the rest is wording. The global file is what the owner chose: "ask before any other push" (`global-instructions/CLAUDE.md:103`).

Executed: the command of Claim 9 (WT-external throwaway repo, exit 1, 2026-12-26 02:29:15).

**Evidence:** `global-instructions/CLAUDE.md:81-111`, SCRATCH/gh/out.txt

---

## Claim 6: What each commit and merge changed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:12-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three table rows, the hand edits in ed887f00, "c9669a5f added nothing of its own" and row 98; does not judge the files the row says were not reviewed.

16608b6f touches four lines of the global file, three guides, `test/agents-gemini-sync.bats`, `docs/audiences/owner.md`, `docs/decisions/log.md`, `docs/roadmap.md`, the reading aid and eight review records. `git show --remerge-diff` prints only `docs/decisions/log.md` and `docs/roadmap.md` for ed887f00 and nothing for c9669a5f. `git diff befa95ff c9669a5f -- guides/sub-agent-briefing.md` is empty (all paraphrased — no quote available because the evidence is file lists and empty diffs). Row 98 says: "in /away mode a session pushes without asking only for a draft pull request (Q-544 [1])" (`docs/decisions/log.md:121`).

**Evidence:** commits 16608b6f, a4c01bdb, ed887f00, c9669a5f; `docs/decisions/log.md:121`

---

## Claim 7: "one `/code-review` pass with one fact-check run (k=1) ... The records are in `docs/reviews/`, under names ending in this brief's name"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where the k=1 pass's records are at c8f8fc14; the two critic reports and the rubric are where it says.

The k=1 fact-check report is no longer there. 6c8bff74 overwrote it: at HEAD that file begins `Commit: 37cbd1b7` and says `**Replication:** k=3`. It is pass 2's check of this report, not pass 1's check of the reviewed commits. The k=1 version is at a8557a03 (`Commit: d1f35fb1`, `**Replication:** k=1`). The rubric's line 8 says so; the report does not.

Precise version, after "in this brief's name": "; that pass's fact-check report was since overwritten by a check of this report, and is at a8557a03."

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:1-13` at HEAD and at a8557a03

---

## Claim 8: "Of the files these commits changed, only `docs/roadmap.md` has changed on main since the merge"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers main at 091167bb; true for 16608b6f, a4c01bdb and the merges' own hand edits, not for everything the merge brought in.

"These commits" follows a table that also lists the merge c9669a5f. The merge changed `skills/dev-cycle/SKILL.md` (one of the six files the brief names), and main has changed that file since, in 0cba36d7 (paraphrased — no quote available because the evidence is two `git diff --name-only` lists, `c9669a5f^1 c9669a5f` and `c9669a5f main`). No finding is affected: the pointer search ran at d1f35fb1, which already holds 0cba36d7.

Precise version: "Of the files that 16608b6f and a4c01bdb changed, only `docs/roadmap.md` has changed on main since the merge [observed]."

**Evidence:** `git diff --name-only c9669a5f main`, `git diff --name-only c9669a5f^1 c9669a5f`, commit 0cba36d7

---

## Claim 9: F1: the command exits 1 with no terminal, after the push

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:26-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers gh 2.23.0 with stdin closed, and that a4c01bdb introduced the line; does not cover newer gh versions.

Output: `must provide `--title` and `--body` (or `--fill`) when not running interactively`, then `exit 1`. The line before it is `git push -u origin dev-refresh-<YYYY-MM-DD>` (`workflows/branch-strategy.md:333`), and `git show a4c01bdb` adds line 334.

Executed: `GH_TOKEN=x timeout 20 gh pr create --draft --base main --head dev-refresh-2026-12-25 </dev/null`, cwd SCRATCH/gh/r, exit 1, 2026-12-26 02:29:15.

**Evidence:** `workflows/branch-strategy.md:327-335`, SCRATCH/gh/out.txt

---

## Claim 10: F1's replacement command and the sentence after the block

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the flags are valid and get past the title and body check; does not establish that a real repository accepts the pull request (no login here).

With `--title` and `--body` the command reaches GitHub: `HTTP 401: Bad credentials (https://api.github.com/graphql)`. The sentence after the block agrees with the step ("without one, ask before this push", `workflows/branch-strategy.md:329-330`).

Executed: the same command with `--title "Integration refresh 2026-12-25: do not merge" --body "#1 #2"`, cwd SCRATCH/gh/r, exit 1 (the 401), 2026-12-26 02:29:15.

**Evidence:** `workflows/branch-strategy.md:327-335`, SCRATCH/gh/out.txt

---

## Claim 11a: F2: the next refresh picks up the last refresh's pull request; the texts for lines 237 and 397

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:35-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism, the merge reproduction and the two replacement texts; that `--state open` includes drafts stays inferred, as the report itself says.

Step 1 says "The open PRs ... are the source of truth for what's in flight" (`workflows/branch-strategy.md:229-230`), and nothing in the section excludes `dev-refresh-*`. The help text lists `-d, --draft             Filter by draft state` as a separate filter. In my reproduction, merging the old refresh branch printed `create mode 100644 closed.txt` and exit 0, with no conflict. `workflows/pr-prep.md:105` and `:500` both link the procedure.

"Record the list, leaving out any `dev-refresh-*` PR ..." fits line 237, whose second sentence it keeps. Line 397 becomes "Each PR head on the recorded list was merged in; conflicts were resolved by ...", which reads on correctly and agrees with it. Step 3's title at `:252` still says "Merge each open PR's head branch in"; line 237 defines the set, so that is not a contradiction.

Executed: `git merge --no-edit dev-refresh-old`, cwd SCRATCH/gh/m2, exit 0, 2026-12-26 02:29:28.

**Evidence:** `workflows/branch-strategy.md:229-262`, `workflows/branch-strategy.md:395-399`, `workflows/pr-prep.md:105`, `workflows/pr-prep.md:500`, SCRATCH/gh/merge.txt, SCRATCH/gh/out.txt

---

## Claim 11b: F2's text for step 7: "Close it once `dev` is promoted, or when a later refresh replaces it."

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the wording against step 7's own terms; the instruction's intent, and its other two sentences, are right.

In this workflow the refresh is what gets promoted, and `dev` is what it replaces: "Promoting it means force-pushing over the shared `dev`", where "it" is the refresh (`workflows/branch-strategy.md:351-352`), and "If promotion over the shared `dev` was requested" (`:402`). `dev` is never itself promoted, and "dev is promoted" can be read as `dev` going to `main`.

Precise version: "Close it once the refresh is promoted to `dev`, or when a later refresh replaces it."

**Evidence:** `workflows/branch-strategy.md:349-358`, `workflows/branch-strategy.md:402`

---

## Claim 12: F3: three places still describe a push alone

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:45-47`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `:401`, `:440` and `:356-358`; no fourth place in the file was found.

`:401`: "The fresh branch was pushed as its own ref for inspection". `:440`: "verify, push as new ref". `:358`: "tell me what to change; nothing is pushed", though by then the step has pushed.

**Evidence:** `workflows/branch-strategy.md:356-358`, `workflows/branch-strategy.md:401`, `workflows/branch-strategy.md:440`

---

## Claim 13: F3's four replacement texts

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:49-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each text put into its line and the quotation at `:366`; does not judge style.

`:356-357` becomes "`dev-refresh-<YYYY-MM-DD>` and its draft PR stay up for review and the team's `dev` is left untouched". `:358` becomes "tell me what to change; nothing more is pushed, and the draft PR stays open until you say." `:366` quotes the clause as `"→ I run… / nothing is pushed"`, and with "nothing more is pushed" it still quotes `:358`. The two `:401` branches match step 7 ("without one, ask before this push", `:329-330`).

**Evidence:** `workflows/branch-strategy.md:327-370`, `workflows/branch-strategy.md:401`, `workflows/branch-strategy.md:440`

---

## Claim 14: F4: the direct-answer rule leaves out row 12

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:54-58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text, its origin and the replacement; does not measure how often a session would misroute.

`global-instructions/CLAUDE.md:7`: "unless it is the kind row 3, 4 or 8 describes"; `:26` gives "what should we work on next" for row 12. The words before 16608b6f were "Answer a question directly unless a row matches it", which covered row 12, so 16608b6f did introduce the gap.

**Evidence:** `global-instructions/CLAUDE.md:7`, `global-instructions/CLAUDE.md:26`, commit 16608b6f

---

## Claim 15: F5: "Opening a PR" is silent about drafts, is older, and the added words match Q-544 [1]

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:60-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `:94-99`, the row at `:434` and the added sentence; the quoted words are line 94's only (`:434` reads "Push feature branch, PR targets main"), and the report does not say what to put in that row.

Blame dates both places to 394666e8 and 9eaa04d9, before this merge. The added words allow a draft and "ordinary updates to it while it stays one", as Q-544 [1] does: "ordinary updates while that stays a draft" (`docs/working/questions-archive.md:19557`). "In /active mode, ask before either" matches "creating commits, pushing, or creating or updating pull requests" (`global-instructions/CLAUDE.md:93`).

**Evidence:** `workflows/branch-strategy.md:93-106`, `workflows/branch-strategy.md:434`, `docs/working/questions-archive.md:19557`, `global-instructions/CLAUDE.md:93-103`

---

## Claim 16: F6: pr-prep's push after a rebase is a force-push

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:66-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both locations, their age and both replacement texts; the replacement calls every push after a rebase a force-push, and one that rewrote nothing would not be (the report's own first paragraph has that condition).

Step 2 says "Push the branch and open a draft PR", step 4 runs `git rebase -i origin/main` (`workflows/pr-prep.md:281`), and `:314` says "push the rebased branch to trigger CI remotely". "Rely on the local checks above" points at the checks listed at `:300-312`.

**Evidence:** `workflows/pr-prep.md:138-150`, `workflows/pr-prep.md:278-314`, `guides/pr-prep-quick-ref.md:65`

---

## Claim 17: F7: the setup guide names the wrong script path

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:73-77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the condition, line 44 and the replacement sentence; does not test a project set up from the guide.

`guides/cross-project-setup.md:7`: "unless the project also has `scripts/questions.sh`". The copied section says "Run `~/.claude/scripts/questions.sh check`" (`global-instructions/CLAUDE.md:117`), and `:44` lists `scripts/` under what not to copy. The image stages it: "`scripts` is staged for two reasons" (`devcontainer-config/install.sh:136`; excerpt of a comment), and the installed copy exists here.

**Evidence:** `guides/cross-project-setup.md:7`, `guides/cross-project-setup.md:44`, `global-instructions/CLAUDE.md:117`, `devcontainer-config/install.sh:136-137`

---

## Claim 18: F8: the skill guide's two loose descriptions and its own check

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:79-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count, both quotations, their age, the replacement texts and the check at `:189` and `:207`; does not supply words for the reworded check, and neither does the report.

The count printed `25 of 37`; the twelve missing are eight workflow routers and `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing`, so "most of the other skills; the workflow routers are in `guides/workflow-selection.md`" is true. `:189` reads "Every skill in skills/ must appear in this guide". The plugin's own file says "Simplifies and refines code for clarity, consistency, and maintainability". The old words were in the old global file at b0c72baf ("for reuse, quality, and efficiency", line 85), so "the words are older" holds, and 16608b6f is the last commit on `:126`.

Executed: a loop counting `skills/*/SKILL.md` names found in the guide, cwd WT, exit 0, 2026-12-26 02:30:16.

**Evidence:** `guides/skill-trigger-guide.md:5`, `guides/skill-trigger-guide.md:126`, `guides/skill-trigger-guide.md:186-207`, SCRATCH/run.txt

---

## Claim 19: The three "Noted, no change proposed" items

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:84-88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited lines and the new parenthesis on `:120` and `:436`; "no text says" rests on a search of the six directories and both versions of the global file.

`workflows/parallel-worktrees.md:62`: "branch deletion needs user approval per Operating Modes". `workflows/branch-strategy.md:436`: "`git branch -d feat/name && git push origin --delete feat/name`", which also deletes the remote branch. `docs/audiences/owner.md:17-18` lists "Returning to /active" under "**Evidence read:**".

**Evidence:** `workflows/parallel-worktrees.md:62`, `workflows/branch-strategy.md:120-122`, `workflows/branch-strategy.md:436`, `docs/audiences/owner.md:10-18`

---

## Claim 20: The table of the six files the digest listed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:103-112`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every pointer in the six rows at c8f8fc14; does not judge the content pointed at.

"Operating Modes" occurs in seven places in `workflows/branch-strategy.md` (`:120`, `:187`, `:329`, `:338-339` across a line break, `:369`, `:379`, `:419`). `scripts/health-check.sh:1199-1203` lists the five section names, and all five are headings of the new file. `guides/workflow-selection.md:110` holds "**Codebase onboarding → RPI**". `guides/owner-questions.md:47` holds "**Route, don't rank.**", with the four route names (counts and heading matches paraphrased — no quote available because they are search results over whole files).

**Evidence:** `workflows/branch-strategy.md:120-419`, `scripts/health-check.sh:1199-1203`, `guides/workflow-selection.md:110`, `guides/owner-questions.md:47-49`, `skills/dev-cycle/SKILL.md:54-134`

---

## Claim 21: "What does not resolve: none", the second table and the remaining hits

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:92-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all hits of the report's four searches, rerun, plus one wider search for unnamed restatements; does not rule out a restatement that shares no words with the old file.

I reran the four commands and read the hits. I found no pointer whose target is gone. The new row is right: `guides/README.md:31` says "grounding the debugging defaults", and `guides/pr-prep-quick-ref.md:52` and `patterns/requesting-user-input.md:111` name /away mode. `guides/skill-creation.md:137` also names "the Operating Modes approvals", which its row leaves out; it resolves. `Fresh session for implementation` is described correctly as no longer a named rule: the file has "a fresh session for implementation that starts from the plan artifact" (`global-instructions/CLAUDE.md:67`). Every guide and workflow the global file names exists.

Executed: the four commands at `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:95-98`, cwd WT, 2026-12-26 between 02:30 and 02:32, exit 0 (1 for the `diff`, which found the dropped headings). They are read-only searches of tracked files; their output was read in the session and not saved, so rerun them to see it.

**Evidence:** `guides/README.md:31`, `guides/pr-prep-quick-ref.md:52`, `patterns/requesting-user-input.md:111`, `workflows/research-plan-implement.md:404`, `global-instructions/CLAUDE.md:67`

---

## Claim 22: The "Operating Modes" table: no rule lost, none looser

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:133-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all sixteen rows against the whole section at b0c72baf, the new section and Q-544; does not predict how sessions will behave.

The old section allowed "Opening draft PRs" and did not mention a push for it, apart from its sample "I will commit and push autonomously after each completed step". The new text allows the push "you made for one" and "later ordinary pushes to it while the PR is a draft", and says "ask before any other push" (`global-instructions/CLAUDE.md:103`). That is option [1]: "It may push the feature branch it made for a draft pull request, and ordinary updates while that stays a draft". The approval list, both stop conditions, and "No secrets in entries: the file leaves the project." are all present.

**Evidence:** `global-instructions/CLAUDE.md:79-117`, `global-instructions/CLAUDE.md` at b0c72baf, `docs/working/questions-archive.md:19543-19562`

---

## Claim 23: The added command: order, branch name, sentence about modes; the never line

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:156-166`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `--head`, the branch and base names, and the printed settings line; a full refused merge was not run, as the report also says.

`gh pr create --help`: "Use `--head` to explicitly skip any forking or pushing behavior." Step 2 runs `git checkout -b dev-refresh-<YYYY-MM-DD> main` (`workflows/branch-strategy.md:246`). The settings line prints `never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch`. The entry is a literal path, so it matches no other guide.

Executed: `scripts/build-loop.sh --settings`, cwd WT, exit 0, 2026-12-26 02:30:16.

**Evidence:** `workflows/branch-strategy.md:239-247`, `docs/dev-cycle.md:11`, SCRATCH/run.txt, SCRATCH/gh/out.txt

---

## Claim 24: Prior art, prior failures, and the choices made in this loop

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:168-187`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three library entries, row A2 of the older rubric and the brief's scope; does not check how the earlier passes were run.

The search the report names hits exactly FP-008, FP-147 and FP-167. Row A2 of the older rubric is the owner-questions point, Q-545. The brief puts out of scope "Changing any file but the report, the brief's status line and your own review records", as the reworded sentence says.

**Evidence:** `docs/failure-patterns.md:151`, `docs/failure-patterns.md:290`, `docs/failure-patterns.md:310`, `docs/reviews/code-review-rubric-2026-12-25-_feat..slim-global-instructions.md:30`, `docs/working/briefs/2026-12-25-post-hoc-review-slim-global.md`

---

## Claim 25a: The probe's exit and first line, the count of 94, the lint

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe, the counts, the lint, and a pass of two of the three suites; the third is Claim 25b.

First line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, exit 3. `bats --count` gives 6, 21 and 67, which is 94. The lint prints `147 test file(s) checked, no unstubbed network spawns.` The two shorter suites pass, 27 of 27.

Executed, cwd WT: `scripts/confine-tests.sh --probe` (exit 3), `bats --count` per suite (exit 0) and `scripts/hermeticity-lint --root .`, 2026-12-26 02:30:16; `bats test/agents-gemini-sync.bats test/scripts/build-loop-read.bats` (exit 0), about 02:31.

**Evidence:** SCRATCH/run.txt, SCRATCH/bats.txt

---

## Claim 25b: "run at d1f35fb1 (exit 0, 94 of 94 pass)"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 67 health-check tests, which were not run; the other 27 pass (Claim 25a).

Execution required, and blocked: my brief says not to re-run the slow health-check suite. To verify, run `scripts/run-tests.sh --all test/scripts/health-check.bats` or read the author's saved output. The report names no log.

**Evidence:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`

---

## Claim 26a: The follow-up units: files, never line, owner's approval, and what the install delivers

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:215-222`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which paths need the owner and the installed copy here; does not cover the count of wording fixes (Claim 26b) or the host's installed copy.

`workflows/branch-strategy.md` and `workflows/pr-prep.md` match the never line `workflows/`. `guides/pr-prep-quick-ref.md`, `guides/cross-project-setup.md` and `guides/skill-trigger-guide.md` match neither it nor the floor (`floor allows`), so F7 and F8 alone could merge themselves. `global-instructions/CLAUDE.md: floor refuses (instr)`, so unit 2 needs the owner. The installed `branch-strategy.md` has no `gh pr create` line (paraphrased — no quote available because the claim covers absence; `grep -c` printed 0). F4's "One word" is the added "12", with "or" moved.

Executed: `bash SCRATCH/floor.sh`, which sources `scripts/lib/dev-cycle-read.sh` and calls `floor` on each path, cwd WT, exit 0, 2026-12-26 02:32:35.

**Evidence:** `docs/dev-cycle.md:11`, `scripts/lib/dev-cycle-read.sh:1092-1109`, SCRATCH/floor.txt

---

## Claim 26b: "F7 and F8 ... are three wording fixes"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:219`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count only; the files and the policy are right (Claim 26a).

6c8bff74 added a fourth to F8: "The guide's own check (`:189` and `:207`) still expects every skill to be named, so reword it to match" (report line 81). The others are F7's condition, and F8's lines 5 and 126. A brief written from this summary would leave the guide saying "most" while its check says "Every skill in skills/ must appear in this guide" (`guides/skill-trigger-guide.md:189`).

Precise version: "are four small fixes, the last being the guide's own check (`guides/skill-trigger-guide.md:189` and `:207`), that can ride along, or go alone in a brief that merges itself."

**Evidence:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:77-82`, `guides/skill-trigger-guide.md:186-207`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): the k=1 fact-check report was overwritten by pass 2's; say it is at a8557a03.
- **Claim 8** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): "these commits" includes the merge, which also changed `skills/dev-cycle/SKILL.md`; name 16608b6f and a4c01bdb.
- **Claim 11b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:43`): the refresh is promoted to `dev`; `dev` is not promoted.
- **Claim 26b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:219`): F7 and F8 are now four fixes, not three.

### Unverifiable
- **Claim 3** (`docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`): the ready marker does not exist yet; read it once written.
- **Claim 25b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`): the 67 health-check tests were not run, on instruction.

## Goal-Alignment Note

- Success criterion: a report in the skill's format at the output path given to you, with a verdict, evidence and Scope line per claim.
- Answered: the opening judgment holds; F1 to F8 are real, correctly dated and correctly placed; both pointer tables and the Operating Modes table hold; every edit in 6c8bff74 was checked, and two small wording errors remain in or because of it (Claims 8 and 26b).
- Out of scope: the 26 KB cut, the owner's choices in Q-543 to Q-545, and a real pull request on GitHub.
- Escalate: nothing blocks the install or the merge of this branch.
- Decisions I made: raw output stays in my scratch directory, not `docs/reviews/execution-logs/`, because the brief allows one repository file; the hallucination log was not edited, since no claim was Incorrect.
