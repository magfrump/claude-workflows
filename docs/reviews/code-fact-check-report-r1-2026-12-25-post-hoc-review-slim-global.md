Commit: 37cbd1b7

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-25-post-hoc-review-slim-global)
**Scope:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (the report, "R" below) and `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md` (the rubric)
**Checked:** 2026-12-25
**Total claims checked:** 35
**Summary:** 26 verified, 8 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

The hallucination log was read first; no claim matches a logged pattern. Executed claims ran with the clock at 2026-12-26 UTC. Raw output is in `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-post-hoc-review-slim-global/c1/` ("C1" below), because this run may write one repository file; the deciding lines are quoted here. "WT" is the worktree root.

---

## Claim 1: "Status: ✅ PASSES REVIEW", with R1 and A1 to A5 closed as "Split: follow-up unit 1 / 2"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:6-28`
**Type:** Reference / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the `Split` cells carry what the status word requires; does not establish that the merge gate rejects them, and does not dispute that the units themselves are right (Claim 30).

The word is allowed on a 🔴 and a 🟡. What it must carry is "the tracked follow-up (Q-ID, roadmap item or branch)" (`skills/code-review/references/rubric.md:241`). For code already on main, the rubric "lands only after every open 🔴 and 🟡 row is routed: a question entry, a roadmap item or an override-log row, named in the row" (`skills/code-review/references/rubric.md:272-275`, section read to :277). These cells name a section of the report, which is none of the three. Line 8 says the unit is also named "in this branch's ready marker"; at 37cbd1b7 there is no marker commit yet (paraphrased — no quote available because the claim is an absence in `git log main..HEAD`).

The brief bars this branch from editing the roadmap and the questions files, so the filing is the cycle's step, as line 8 says. Until it happens the rows are proposed splits.

Precise version, for the end of line 8: "for the cycle to file as roadmap items and name in these rows before this rubric lands; until then the rows are not routed."

**Evidence:** `skills/code-review/references/rubric.md:227-277`, the rubric `:8`, `:16-28`

---

## Claim 2: R1 and A1 to A6: finding, tier, location and source

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:16-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row's line references, its agreement with the report's F-number, and the cited fact-check claim or critic finding; does not establish the Status cells (Claim 1).

- R1 is F1: `:334` is `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>`; fact-check 17a is "Incorrect".
- A1 is F2 (17c, "Stale"), A2 is F3 (17d, "Stale"), A3 is F4 (7), A4 is F7 (12), A5 is the second half of F8 (14b). Each of those is "Mostly accurate" in the first pass, as the row says.
- A6: the message of a4c01bdb reads "The branch-strategy workflow opens the integration branch as a draft PR, or asks before the push." The commit is on main, so `Accepted-immutable` fits.

The report rates F1 and F2 "Medium" where the rubric has red and amber; the report says so itself: "the rubric has the review's own tiers" (R:24).

**Evidence:** `workflows/branch-strategy.md:229-237`, `:327-358`, `:401`, `:440`, `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md` (Claims 7, 12, 14b, 17a, 17c, 17d, 18a)

---

## Claim 3a: C1 to C3 "Deferred: follow-up unit 1" and C4 "Won't-Fix: errs on the safe side"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:37-40`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the status words of these four rows; does not establish the findings behind them (Claims 3b, 16a, 17, 19, 20).

`Won't-Fix` / `Deferred` must carry "its override-log row (where the log cannot be edited, its Reason in the Author note)" (`skills/code-review/references/rubric.md:239`). The branch adds no override-log row (`git diff --stat main...HEAD` lists five files, none of them the log), and the 🟢 table has no Author note column. The outcome described is right; the word claims a record that does not exist.

Precise version: C1 to C3 "🟢 Open: in follow-up unit 1 of the report"; C4 "🟢 Open: no change proposed, errs on the safe side". `Open` needs nothing with it (`rubric.md:236`).

**Evidence:** `skills/code-review/references/rubric.md:234-243`

---

## Claim 3b: C1 to C7: findings, locations and sources

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:37-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rows' line references and their agreement with F5, F6, F8 and "Noted"; does not establish the two Unverifiable claims (C6, C7).

`workflows/pr-prep.md:314` is "If you opened a draft PR in step 2, push the rebased branch to trigger CI remotely."; `workflows/pr-prep.md:440` holds "marking the draft PR ready for review"; `workflows/parallel-worktrees.md:62` holds "branch deletion needs user approval per Operating Modes"; `guides/skill-trigger-guide.md:5` holds "a superset covering all skills". Security findings 2, 3, 4 and API findings F5, F6, F7 are the ones the rows cite.

**Evidence:** `workflows/pr-prep.md:314`, `:440`, `workflows/parallel-worktrees.md:62`, `workflows/branch-strategy.md:94-99`, `:120`, `:436`

---

## Claim 4: "Scan: pre-filter, 537 of 1192 rows"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:49`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two counts; does not establish "No prior overrides matched" for all 537 rows, of which only those naming branch-strategy, pr-prep-quick-ref, skill-trigger-guide or parallel-worktrees:62 were read (one, on router wording, and it does not match).

Command `timeout 60 python3 ~/.claude/scripts/override-log-prefilter.py --range 80541c27..c9669a5f --branch review/post-hoc-slim-global | head -1`, cwd WT, exit 0 for the pipeline, 2026-12-26T02:12Z:

```
# override-log-prefilter: 537 of 1192 rows (log 529154 bytes, ...); range 80541c27..c9669a5f, 36 changed paths, 38 commits, branch review/post-hoc-slim-global
```

(line shortened at the ellipsis; the output was read on the terminal and not kept in a file.)

**Evidence:** `docs/reviews/override-log.md:181`, `scripts/override-log-prefilter.py:1-33`

---

## Claim 5: The two "Confirmed Good" rows and the composition check

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:59-83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted lines and the three-fragment cluster; does not establish a full refused merge, as the row itself says.

`global-instructions/CLAUDE.md:103` contains "ask before any other push" and `docs/dev-cycle.md:11` is "Self-merge never: workflows/ guides/owner-questions.md". Both match the owner's answers (Claims 24, 26). R1, A1 and A2 each need a different edit.

**Evidence:** `global-instructions/CLAUDE.md:103`, `docs/dev-cycle.md:11`

---

## Claim 6: "Nothing has to be fixed before the next image install. One command in `workflows/branch-strategy.md` fails as written, so fix it before a session next builds an integration branch in a repo that uses GitHub pull requests."

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers F1 to F8 and a full read of both commits' changes to instructions, guides, the workflow, the settings and the tests; does not establish how sessions will behave with the shorter file, and does not say that the install is what delivers F1 and F2 to other repos (below).

No finding, and nothing else seen in 16608b6f or a4c01bdb, loosens an approval, stop or secrets rule or breaks a pointer. F1 stops loudly. F2 needs two refreshes in one repo.

One fact the reader may want: the copy installed now has neither fault. Its step 7 has no `gh pr create` line, only "Push the fresh branch as its **own ref** and open it" (`~/.claude/workflows/branch-strategy.md:327`; excerpt ends mid-sentence, step read in the diff of a4c01bdb). `workflows` is in the payload (`devcontainer-config/install.sh:146`), so the install brings them, and a fix reaches other repos only at the install after it lands. That changes when the fix is useful, not the judgment.

**Evidence:** `global-instructions/CLAUDE.md:1-150`, `workflows/branch-strategy.md:227-402`, `devcontainer-config/install.sh:146`, commits 16608b6f and a4c01bdb

---

## Claim 7: "16608b6f | Four sentences of `global-instructions/CLAUDE.md`; wording in three guides, a test comment, the owner profile and decision-log row 98"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which files the commit changed; does not establish that the omitted changes hold a fault (they were not reviewed here in depth).

Everything listed is right: four lines of the global file, `guides/README.md`, `guides/cross-project-setup.md`, `guides/skill-trigger-guide.md`, `test/agents-gemini-sync.bats:123`, `docs/audiences/owner.md` and row 98. The commit also changed `docs/roadmap.md` (6 lines), the reading aid `docs/working/rule-map-2026-12-25-slim-global-instructions.md` (21 lines) and eight review records (paraphrased — no quote available because these are `git show --stat` counts). The reading aid is what the owner approved from, so leaving it out of "What was reviewed" is worth a word.

Precise version, at the end of the cell: "; also the roadmap, the owner's reading aid (`docs/working/rule-map-2026-12-25-slim-global-instructions.md`) and the branch's own review records, which are records and not instructions".

**Evidence:** `git show --stat 16608b6f`

---

## Claim 8: The a4c01bdb row, and what ed887f00 and c9669a5f did

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:15-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the files each commit changed by hand, the clean combination of the two guides, and row 98 against the three answers; does not establish the roadmap wording ed887f00 wrote.

- a4c01bdb changed `docs/dev-cycle.md`, `test/scripts/build-loop-read.bats` and `workflows/branch-strategy.md`.
- `git show --remerge-diff --stat ed887f00` lists only `docs/decisions/log.md` and `docs/roadmap.md`, so both guides merged without a hand edit; `guides/sub-agent-briefing.md` is identical to befa95ff's.
- `git show --remerge-diff c9669a5f` is empty, and c9669a5f and a4c01bdb have the same tree, 73af5bf1.
- Row 98: "in /away mode a session pushes without asking only for a draft pull request (Q-544 [1]), and a build loop needs review to change `guides/owner-questions.md` (Q-545 [1], the never line of `docs/dev-cycle.md`)", with Q-543 [1] in its last cell (`docs/decisions/log.md:121`). The archive has `Q-543: [1]`, `Q-544: [1]`, `Q-545: [1]`.

**Evidence:** commits ed887f00, c9669a5f, a4c01bdb, befa95ff; `docs/decisions/log.md:121`; `docs/working/questions-archive.md` (Q-543 to Q-545)

---

## Claim 9: "None of the reviewed files has changed on main since the merge [observed]."

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every file 16608b6f and a4c01bdb changed, compared between c9669a5f and main at 091167bb; does not cover the files that only point at the global text, some of which did change before the search ran at d1f35fb1.

`git diff c9669a5f main` over those files shows one change: `docs/roadmap.md`, first edited by ddd7b47c (paraphrased — no quote available because the evidence is a per-file `git diff --quiet` loop). The report itself lists the roadmap as edited by ed887f00 two lines later. Every instruction, guide, workflow, settings and test file is unchanged.

Precise version: "None of the reviewed files except `docs/roadmap.md`, which every dev cycle edits, has changed on main since the merge [observed]."

**Evidence:** `git diff --stat c9669a5f main`, commit ddd7b47c

---

## Claim 10: F1: the command as written exits 1 with no terminal, after the push

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:26-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers gh 2.23.0 with stdin from /dev/null; does not establish a newer gh's exact message.

Command `timeout 20 gh pr create --draft --base main --head dev-refresh-2026-01-01 </dev/null` with `GH_TOKEN=x`, cwd C1/gh/r (throwaway repo, fake remote), exit 1, 2026-12-26T02:11:49Z:

```
must provide `--title` and `--body` (or `--fill`) when not running interactively
```

`workflows/branch-strategy.md:333-334` has the push first and this command second. Git blame gives :334 to a4c01bdb and :333 to an older commit, so "new" is right. The step's own words are "without one, ask before this push" (`:329-330`).

**Evidence:** `workflows/branch-strategy.md:327-341`, C1/gh-asis.txt

---

## Claim 11: F1's replacement command and the sentence after the block

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the command parses and passes the title and body check; does not establish a created pull request (no network).

Same repo, with `--title "Integration refresh 2026-01-01: do not merge" --body "#1 #2"`, exit 1, 2026-12-26T02:11:49Z, reached the server: `HTTP 401: Bad credentials (https://api.github.com/graphql)`, the fake token. The added sentence agrees with the /away rule and fits after the block.

**Evidence:** C1/gh-proposed.txt, `workflows/branch-strategy.md:331-341`

---

## Claim 12: F2: the next refresh takes the last refresh's draft pull request as work

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:35-40`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text of steps 1, 3, 4 and 7 and a local merge; does not establish a live `gh pr list` (its help shows drafts are a separate filter: "-d, --draft  Filter by draft state").

Step 1: "Record the list. This is the set you are integrating." (`:237`). Step 3 merges each listed head. Nothing in the file says to skip or close a `dev-refresh-*` pull request. In a throwaway repo (cwd C1/gh/q, exit 0, 2026-12-26T02:09:12Z), a second refresh that merged only `feat/a` held `a` and `base`; merging the first refresh branch then added `c`, the closed branch's file, with no conflict ("create mode 100644 c"). That output was read on the terminal; the repo is kept at C1/gh/q.

`workflows/pr-prep.md:105` sends sessions here, as the report says. So does `:500`, whose trigger "2+ PRs open" would count the leftover draft. The mechanism dates from a4c01bdb, since no earlier step opened a pull request.

**Evidence:** `workflows/branch-strategy.md:229-281`, `:327-341`, `workflows/pr-prep.md:105`, `:500`, C1/gh/q

---

## Claim 13: F2's two replacement texts

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both sentences are true of the procedure and fit their steps; does not cover the "Done when" items at `:395` and `:397` ("All open PRs were enumerated", "Each open PR head was merged in"), which read slightly too wide once step 1 leaves a pull request out.

Line 237 is replaced whole and keeps its last sentence. The step 7 addition matches `:18`, main "Only receives squash-merged PRs that have passed review", and step 4's "reference *only*".

**Evidence:** `workflows/branch-strategy.md:18`, `:237`, `:264`, `:394-402`

---

## Claim 14a: F3: `:401`, `:440` and `:356-358` still describe a push alone

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:44-46`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these lines against step 7; does not establish that they are the only ones (Claim 14b names `:366`).

`:401`: "The fresh branch was pushed as its own ref for inspection". `:440`: "verify, push as new ref". `:356-357`: "`dev-refresh-<YYYY-MM-DD>` stays up for review". `:358`: "nothing is pushed". None names the draft pull request.

**Evidence:** `workflows/branch-strategy.md:347-370`, `:401`, `:440`

---

## Claim 14b: F3's replacement texts fit the lines around them

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:48-51`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the four proposed texts in place; does not establish the wording a fix will finally use.

The texts for `:401`, `:440` and `:356-357` are right. The text for `:358` changes "nothing is pushed" to "nothing more is pushed", but the paragraph after the prompt quotes the old words as the example of a checklist property: "each option's "→ I run… / nothing is pushed" clause is the **conceptual model**" (`workflows/branch-strategy.md:366`; paragraph read to :370). A brief written from F3 as it stands would leave that quote pointing at words no longer in the prompt, the same fault F3 reports.

Precise version, one more bullet: "**`:366`:** change the quoted clause to "→ I run… / nothing more is pushed"", and add `:366` to the list of lines in F3's location.

**Evidence:** `workflows/branch-strategy.md:349-370`

---

## Claim 15: F4: the direct-answer rule leaves out row 12, and 16608b6f introduced it

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:53-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sentence, row 12 and the replacement; does not establish how often a session would be misled.

`global-instructions/CLAUDE.md:7`: "Answer a question directly, unless it is the kind row 3, 4 or 8 describes". Row 12: `"run the dev cycle", "what should we work on next"` (`:26`). `skills/dev-cycle/SKILL.md:4` and its description carry the same trigger. Before 16608b6f the line read "Answer a question directly unless a row matches it", which covered row 12. "row 3, 4, 8 or 12" fits the sentence.

**Evidence:** `global-instructions/CLAUDE.md:7-26`, commit 16608b6f

---

## Claim 16a: F5: "Opening a PR" does not say that only a draft goes without asking (older)

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:59-61`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the section and its age; does not cover the quick-reference row at `:434` ("Push feature branch, PR targets main"), which has the same silence.

`workflows/branch-strategy.md:94`: "When ready for review, push the feature branch and open a PR targeting main:". Section read to :106; it names no mode and no draft. Git blame gives :94-99 to 9eaa04d9 and 394666e8, both before this merge.

**Evidence:** `workflows/branch-strategy.md:93-106`

---

## Claim 16b: F5's text: "In /away mode, open it as a draft; any other PR or push needs asking first (Operating Modes). In /active mode, ask before either."

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:63`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the sentence against Q-544 [1] and the global rule; does not dispute its /active half, which is exact.

The sentence drops one permission. The owner's option is "the feature branch it made for a draft pull request, and ordinary updates while that stays a draft", and the global file says "later ordinary pushes to it while the PR is a draft" (`global-instructions/CLAUDE.md:103`). Read literally, "any other ... push needs asking first" makes a session ask before pushing a review fix to its own draft. It errs strict, so the harm is an unneeded question.

Precise version: "In /away mode, open it as a draft, and push ordinary updates to it while it stays one; any other PR or push needs asking first (Operating Modes). In /active mode, ask before either."

**Evidence:** `global-instructions/CLAUDE.md:93`, `:103`, `docs/working/questions-archive.md` (Q-544, option [1])

---

## Claim 17: F6: pr-prep's push after a rebase is a force-push (older), and both replacement texts

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:65-70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of steps 2, 4 and 5a, the age of both lines and the two texts; does not establish a refused push by running one.

Step 2: "Push the branch and open a draft PR." (`workflows/pr-prep.md:141`). Step 4: `git rebase -i origin/main` (`:281`). Step 5a: "push the rebased branch to trigger CI remotely" (`:314`). `guides/pr-prep-quick-ref.md:65`: "Push to trigger remote CI if draft PR exists". Git blame puts both lines before this merge. The global file has "a force-push still needs approval, even after a rebase" (`:103`) and lists force-push under "In either mode, get approval first" (`:87`), so "either mode" is right. "the local checks above" are the block at `:302-312`.

**Evidence:** `workflows/pr-prep.md:137-150`, `:278-316`, `guides/pr-prep-quick-ref.md:59-66`

---

## Claim 18: F7: the setup guide names the wrong script path, introduced by 16608b6f

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:72-76`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the condition, the script the copied text runs, the installer and the replacement; does not establish that the rest of the copied section works in another project.

The copied text says "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`). The installer's list ends `patterns hooks scripts)` (`devcontainer-config/install.sh:146`). `guides/cross-project-setup.md:44` lists `scripts/` under "should **not** be copied". The sentence is an added line in 16608b6f's diff. The replacement completes "Leave out its ... part unless" correctly.

**Evidence:** `guides/cross-project-setup.md:7`, `:40-44`, `global-instructions/CLAUDE.md:113-119`, `devcontainer-config/install.sh:134-146`

---

## Claim 19: F8: "all skills" (25 of 37) and the `code-simplifier` words, both older

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:78-81`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count, both quotes, their age and the replacements; does not establish what a `code-simplifier` run changes in practice.

A loop over `skills/*/` finds 25 of 37 names in the guide; the 12 missing are eight workflow routers plus `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing` (paraphrased — no quote available because this is a count over a directory listing). Every router's workflow is in `guides/workflow-selection.md`. The agent's file says "Simplifies and refines code for clarity, consistency, and maintainability" (`agents/code-simplifier.md:3`, read to :52).

Age: at ced3a885, the main side of the merge, the guide already had "a superset covering all skills" (`:5`) and "sweeping a recently changed area for reuse, quality, and efficiency" (`:85`). Git blame gives today's `:126` to 16608b6f only because that commit rewrote the line around the words.

**Evidence:** `guides/skill-trigger-guide.md:5`, `:126`, `git show ced3a885:guides/skill-trigger-guide.md`

---

## Claim 20: The three "Noted, no change proposed" items

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:83-87`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited lines and a search for "ready for review" and `gh pr ready`; does not cover the remote half of `:120-122` and `:436` (`git push origin --delete`), where asking first is still required.

`workflows/parallel-worktrees.md:62`, `workflows/branch-strategy.md:120` and `:436` ask for approval; the global file exempts "`git branch -d` of an already merged branch" (`:87`). No file states a permission to mark a draft ready; `workflows/pr-prep.md:440` only names the act. `docs/audiences/owner.md:17-18` cites "Returning to /active" under "**Evidence read:**".

**Evidence:** `global-instructions/CLAUDE.md:87`, `workflows/pr-prep.md:440`, `docs/audiences/owner.md:10-19`

---

## Claim 21: The table of the six files the digest listed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:102-111`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each pointer and the text it names; does not establish other claims in those six files.

- `scripts/health-check.sh:86` is `GLOBAL_MD="global-instructions/CLAUDE.md"`; the five names at `:1199-1203` are all H2 headings of the new file; `:949` says "the global instructions list shared thoughts as freshness-tracked", which "Shared Thoughts" still does.
- `chat-synthesis.md:79`: "using the route names of `guides/owner-questions.md`"; they are in `guides/owner-questions.md:47`.
- `skills/dev-cycle/SKILL.md:54`, `:124-134`, `:564`, `:608`: all four targets exist.
- `workflows/branch-strategy.md` names Operating Modes at `:120`, `:187`, `:329`, `:338-339`, `:369`, `:379` and `:419`: seven.
- `workflows/codebase-onboarding.md:360` and `workflows/divergent-design.md:27`, `:301`: the note, "Debugging defaults" and the grammar exist.

**Evidence:** as listed, `global-instructions/CLAUDE.md:28-119`, `guides/workflow-selection.md` ("How workflows compose")

---

## Claim 22: "What does not resolve: none", and the table of the other files

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:89-127`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the report's three searches, re-run and read, plus a multi-line search for names split over two lines; does not establish the absence of a file that restates a rule in other words, which the report also says.

Every hit was read and its target opened. The one pointer whose name is gone is `workflows/research-plan-implement.md:404`, "per the global `Fresh session for implementation` rule"; "Session Hygiene" now says "a fresh session for implementation that starts from the plan artifact", and the report states this. The multi-line search found one split name, `workflows/branch-strategy.md:338-339`, already counted. Every guide and workflow the global file names exists.

**Evidence:** `workflows/research-plan-implement.md:22-23`, `:368`, `:404`, `workflows/parallel-worktrees.md:2-18`, `:37`, `workflows/pr-prep.md:26`, `:212`, `hooks/batch-feedback-routing-reminder.sh:10`, `:54`, `hooks/dd-routing-reminder.sh:7`, `guides/owner-questions.md:57`, `scripts/build-loop.sh:2492`

---

## Claim 23: "The remaining hits name the file as a path to guard, scan, copy or leave unloaded ..., or only use a word such as "shared thoughts". None depends on a section."

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:129`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the hits that neither table lists; does not change "none" (Claim 22), since both exceptions resolve.

Two hits are neither. Both rely on the /away mode of Operating Modes and are in neither table: `guides/pr-prep-quick-ref.md:52`, "(in /away mode without asking)", and `patterns/requesting-user-input.md:111`, "implementation in /away mode — I'll write tests, then code, committing". The second goes on "Nothing is pushed until you say so", so it agrees with the new push rule.

Precise version, one more table row: "`guides/pr-prep-quick-ref.md`, `patterns/requesting-user-input.md` | The /away mode | Yes".

**Evidence:** `guides/pr-prep-quick-ref.md:52`, `patterns/requesting-user-input.md:108-121`

---

## Claim 24: "No approval, stop or secrets rule is lost, and none is looser", and the rule-by-rule table

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:131-152`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 16 rows against the whole section in both versions and Q-544; does not establish "not looser" for later pushes to a draft in absolute terms: the old list was silent on them, and the owner's answer is what permits them.

- Either mode: "force-push, `git reset --hard`, dropping database tables, deleting branches (except `git branch -d` ...), and any other destructive or irreversible operation" (`:87`) holds every item of the old "Still require user approval (regardless of mode)" list.
- /active: the old list's five items are in the three bullets at `:93-95`.
- /away: "ask before any other push" (`:103`) is Q-544 [1], "You are asked before any other push". The old text had only "Opening draft PRs".
- The old sample line "I will commit and push autonomously after each completed step" is gone, as the table says.
- The word "secret" occurs once in each file, in "Harness feedback", with the same words: "No secrets in entries: the file leaves the project."

**Evidence:** `global-instructions/CLAUDE.md:79-119`, `git show b0c72baf:global-instructions/CLAUDE.md` ("Operating Modes", read whole), `docs/working/questions-archive.md` (Q-544)

---

## Claim 25: The four points under "The command added to the branch-strategy workflow"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:154-159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers order, branch name, base and the mode sentence; the command's failure is Claim 10.

`gh pr create --help` (2.23.0): "Use `--head` to explicitly skip any forking or pushing behavior." Step 2: `git checkout -b dev-refresh-<YYYY-MM-DD> main` (`:246`). The mode sentence agrees with `global-instructions/CLAUDE.md:93` and `:103`.

**Evidence:** `workflows/branch-strategy.md:239-250`, `:327-335`

---

## Claim 26: "`scripts/build-loop.sh --settings` prints it as set, and the gate's own pattern matches `guides/owner-questions.md` and no other guide"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parsed line and the pattern over every `guides/*.md`; does not establish a full refused merge, as the report says.

`timeout 100 scripts/build-loop.sh --settings`, cwd WT, exit 0, 2026-12-26T02:11:49Z: "never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch". `timeout 110 bash C1/gate.sh WT`, exit 0 for the pipeline, 2026-12-26T02:11:30Z, ran the script's own `never_res` and printed `re ^guides/owner-questions\.md(/|$)`, with one guide matched: `never: guides/owner-questions.md`.

**Evidence:** `scripts/build-loop.sh:1682-1722`, C1/settings.txt, C1/gate.txt

---

## Claim 27: "Prior art" and "Prior failures"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:166-175`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the search result and the earlier rubric's row A2; does not establish that no other failure pattern is relevant.

The stated search gives exactly three entries: FP-008 `dangling-reference-test-failure-after-removal`, FP-147 `exit-status-read-through-process-substitution-is-lost`, FP-167 `tracked-symlink-to-absolute-host-path-is-dangling`. Row A2 of the earlier rubric says the question-entry rules moved "to one it can" merge by itself, the subject of Q-545.

**Evidence:** `docs/failure-patterns.md:151`, `:290`, `:310`, `docs/reviews/code-review-rubric-2026-12-25-_feat..slim-global-instructions.md:30`

---

## Claim 28: "No plan document: the brief is the plan, and its Paths line allows only this report."

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:184`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the Paths line and the gate's own-file rule; does not dispute the choice to write no plan.

The line lists two files, the brief and the report. The gate also lets a brief's own working files land without a listing: `^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$` with the brief's stem (`scripts/lib/dev-cycle-read.sh:1052`), which is also how this branch's review records can land. The brief's "Out of scope" section is the limit that holds: "Changing any file but the report, the brief's status line and your own review records."

Precise version: "No plan document: the brief is the plan, and its Out of scope section allows only this report, the brief's status line and the review records."

**Evidence:** `docs/working/briefs/2026-12-25-post-hoc-review-slim-global.md` on main, `scripts/lib/dev-cycle-read.sh:1042-1054`

---

## Claim 29a: The probe's exit 3 and first line, "94 tests", and the lint pass

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe, the count, the lint and 27 of the 94 tests passing; does not establish the other 67 (Claim 29b).

All with cwd WT, 2026-12-26T02:09Z to 02:12Z:

- `timeout 60 scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
- `bats --count` over the three suites: 94 (6, 21 and 67).
- `timeout 60 scripts/hermeticity-lint --root .`: "147 test file(s) checked, no unstubbed network spawns."
- `timeout 400 scripts/run-tests.sh --all test/agents-gemini-sync.bats test/scripts/build-loop-read.bats`: exit 0, `1..27`, 27 ok.

**Evidence:** C1/probe.txt, C1/count.txt, C1/tests.txt

---

## Claim 29b: "all pass", for the 67 tests of `test/scripts/health-check.bats`

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:189`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that this run did not execute the suite; does not suggest that it failed.

Execution is required, and this run's brief rules it out because the suite is slow. The report names no log of its own run.

**Evidence:** `test/scripts/health-check.bats` (67 tests by `bats --count`)

---

## Claim 30: "Two pieces of work to brief, both needing the owner's approval to merge", and which files need it

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:213-218`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the never line, the floor's name, dot, record and gate-code rules, and `@` imports for the named files; does not establish a real gate run on such a brief.

- `workflows/branch-strategy.md` and `workflows/pr-prep.md` match `^workflows(/|$)`; `guides/pr-prep-quick-ref.md` matches nothing, as "the first two" implies (C1/gate.txt, provenance in Claim 26).
- `global-instructions/CLAUDE.md` is on the floor: `isstart` matches the basename against `^(claude|agents?|gemini)(...)?\.md$` (`scripts/lib/dev-cycle-read.sh:680`), and `floor_why` calls it "an instruction or prompt file".
- `guides/cross-project-setup.md` and `guides/skill-trigger-guide.md`: not on the never line, not `GATE_CODE`, not a start file, dot path or record, and imported by none of the repo's instruction files. A brief that lists them can merge itself.
- The proposed test (stdin closed, see it pass the title and body check) works: Claim 11.

**Evidence:** `scripts/lib/dev-cycle-read.sh:678-688`, `:1009-1019`, `:1065`, `:1089-1108`, `docs/dev-cycle.md:11`, `:44-66`, C1/gate.txt

---

## Claim 31: "a4c01bdb changed one sentence to match an owner's answer and left the summaries further down the same file as they were"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:220`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commit's hunk in that file; does not establish that this is a repeating pattern, which the report offers only as something to watch for.

The commit has one hunk in `workflows/branch-strategy.md`, at step 7: the opening sentences and the added command. Lines 356-358, 366, 401 and 440 are older by git blame.

**Evidence:** `git show a4c01bdb -- workflows/branch-strategy.md`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (`docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:6-28`): `Split` must name a Q-ID, roadmap item or branch, and a rubric for code already on main lands only once each red and amber row does. The cycle has to file the units first; say so on line 8.
- **Claim 3a** (`docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:37-40`): `Deferred` and `Won't-Fix` need an override-log row that does not exist. Use `🟢 Open` with the same note.
- **Claim 7** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14`): 16608b6f also changed the roadmap, the owner's reading aid and the review records.
- **Claim 9** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): `docs/roadmap.md` has changed on main since the merge.
- **Claim 14b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:51`): the new `:358` text breaks the quote of it at `workflows/branch-strategy.md:366`; add that line to F3.
- **Claim 16b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:63`): F5's text leaves out ordinary later pushes to the draft, which Q-544 [1] allows.
- **Claim 23** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:129`): two hits that rely on /away mode are in neither table. Both resolve.
- **Claim 28** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:184`): the brief's Out of scope section is the limit, not its Paths line.

### Unverifiable
- **Claim 29b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:189`): needs a run, or a log, of `test/scripts/health-check.bats`.

## Goal-Alignment Note

- Success criterion: a report in the skill's format at the output path given to you, with a verdict, evidence and Scope line per claim.
- Answered: all seven points of the brief. The opening judgment stands; F1 to F8 are real, rightly dated, and their replacement texts are right but for one missed line in F3 and one dropped permission in F5.
- Out of scope: the 26 KB cut, the owner's choices in Q-543 to Q-545, the first pass's three records as text to review, and a run of the health-check suite.
- Escalate: Claim 1, since the cycle must file the two units (roadmap items or question entries) and name them in the rubric before it lands; this branch's brief bars it from doing so.
- Decisions I made: raw output stays in the scratch directory and is quoted here, since the brief allows one repository file; no hallucination-log entry, since no claim is Incorrect.
