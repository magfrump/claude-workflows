Commit: c8f8fc14

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `wt-2026-12-25-post-hoc-review-slim-global`)
**Scope:** the report `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` and the rubric `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md`, at c8f8fc14
**Checked:** 2026-12-25
**Total claims checked:** 29
**Summary:** 26 verified, 2 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

"The report" and "the rubric" below are those two files. Command output is in the run's scratch directory, `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-post-hoc-review-slim-global/d2/` (the brief allows one file in the repository), named per claim. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: The rubric's stamp, scope, status and the paragraph on where rows come from

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:1-8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stamp, the pass counts, the a8557a03 pointer and that the status line follows from the rows; does not establish that the ready marker will carry the two units, since no marker exists yet.
**Legibility-target:** for-orchestrator-synthesis

The template's status for all red and amber rows resolved is "`**Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation`" (`skills/code-review/references/rubric.md:655`), and a red row may close as `Split`: "A 🔴 closed by anything but `Fixed`, `Split` or `Carried` needs the owner's `Q-NNN`". The same table asks a `Split` cell for "the tracked follow-up (Q-ID, roadmap item or branch)". The rubric has none of those and says so: "until then they are tracked only there". The brief forbids editing the roadmap, so this is an open hand-over, not a false statement. The fact-check report at a8557a03 has 25 claims with `Commit: d1f35fb1`, and the one at HEAD has 38 with `Commit: 37cbd1b7` (paraphrased — no quote available because it compares the headers of two versions of one file).

**Evidence:** `skills/code-review/references/rubric.md:229-248`, `skills/code-review/references/rubric.md:651-655`, `git show a8557a03:docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md`

---

## Claim 2: Rows R1 and A1 to A6

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:16-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's finding, line reference, tier source and agreement with F1 to F4, F7 and F8; does not re-judge whether the tiers are the right ones.
**Legibility-target:** for-orchestrator-synthesis

Each cited first-pass claim number has the verdict the row gives: 17a Incorrect, 17c and 17d Stale, 7, 12, 14b and 18a Mostly accurate. The critics' ratings match too: security finding 1 is "**Severity:** Low" (`docs/reviews/security-review-2026-12-25-post-hoc-review-slim-global.md:96`) and API finding F2 is "**Severity:** Inconsistent" (`docs/reviews/api-consistency-review-2026-12-25-post-hoc-review-slim-global.md:53`). The code lines are quoted under claims 10 to 19.

**Evidence:** `docs/reviews/security-review-2026-12-25-post-hoc-review-slim-global.md:92-157`, `docs/reviews/api-consistency-review-2026-12-25-post-hoc-review-slim-global.md:28-155`, `git show a8557a03`

---

## Claim 3: Rows A7 to A17, each "Fixed in 6c8bff74"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:30-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each row names the right second-pass claims and that 6c8bff74 changed the text; does not establish that A12's fix found every line of the same kind (claim 13).
**Legibility-target:** for-orchestrator-synthesis

The eleven rows cite claims 1, 3, 4, 8, 10, 14, 15, 16, 17, 20, 23, 24, 25, 29 and 34. Those are the 15 claims that the second pass did not verify, other than the one Unverifiable (36), and `git show 6c8bff74` has a matching edit for each (paraphrased — no quote available because it compares 15 verdicts with a multi-hunk diff).

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md`, `git show 6c8bff74`

---

## Claim 4: Rows C1 to C7

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:48-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sources, line references and the changed C4; does not settle C5 to C7, which the rubric leaves open.
**Legibility-target:** for-orchestrator-synthesis

C4 now separates the lines correctly. `workflows/parallel-worktrees.md:62` reads "delete merged item branches (branch deletion needs user approval per Operating Modes)", while `workflows/branch-strategy.md:122` and `:436` also run `git push origin --delete`, which the exemption for `git branch -d` does not cover.

**Evidence:** `workflows/parallel-worktrees.md:62`, `workflows/branch-strategy.md:120-122`, `workflows/branch-strategy.md:436`, `workflows/pr-prep.md:440`, `global-instructions/CLAUDE.md:87`

---

## Claim 5: The scan line, Confirmed Good, skipped critics and composition check

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:58-95`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated numbers and quotes; the scan count is for the first pass's range, and does not establish that the log was scanned for the second pass's range.
**Legibility-target:** for-orchestrator-synthesis

The saved scan output begins "# override-log-prefilter: 537 of 1192 rows" with range `80541c27..c9669a5f`. Both Confirmed Good quotes are in place: "ask before any other push" (`global-instructions/CLAUDE.md:103`) and "Self-merge never: workflows/ guides/owner-questions.md" (`docs/dev-cycle.md:11`). "Five files under `docs/`" is right for the second pass, which read 37cbd1b7; the branch diff at c8f8fc14 lists eight, because it also has the three replicate files that were since removed from the working tree.

**Evidence:** `global-instructions/CLAUDE.md:103`, `docs/dev-cycle.md:11`, scratch `probe.txt`

---

## Claim 6: "Nothing has to be fixed before the next image install. One command ... fails as written"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what 16608b6f, a4c01bdb and the merges changed, and F1 to F8; does not establish anything about the 26 KB cut itself, which was out of scope.
**Legibility-target:** for-orchestrator-synthesis

No finding, and nothing I saw in the two commits, contradicts this. The always-loaded file states the push rule in full: "a force-push still needs approval, even after a rebase; ask before any other push" (`global-instructions/CLAUDE.md:103`). The faulty command fails loudly and creates nothing (claim 10). The report's last section says plainly that the install delivers the faulty step, so the two statements agree.

**Evidence:** `global-instructions/CLAUDE.md:81-119`, `workflows/branch-strategy.md:327-341`

---

## Claim 7: What each commit and merge changed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file lists, the hand edits in ed887f00 and row 98's account of the three answers; does not review the roadmap, reading aid or review records, which the report also leaves out.
**Legibility-target:** for-orchestrator-synthesis

16608b6f changes four sentences of the global file, three guides, a test comment, the owner profile, row 98, the roadmap, the reading aid and that branch's review records. `git show --remerge-diff --name-only` gives `docs/decisions/log.md` and `docs/roadmap.md` for ed887f00 and nothing for c9669a5f. `guides/sub-agent-briefing.md` does not differ between befa95ff and c9669a5f (paraphrased — no quote available because these are file lists and empty diffs). Row 98 says "in /away mode a session pushes without asking only for a draft pull request (Q-544 [1]), and a build loop needs review to change `guides/owner-questions.md` (Q-545 [1]". That matches the archived answers, and the row's last cell cites Q-543 [1].

**Evidence:** `docs/decisions/log.md:121`, `docs/working/questions-archive.md` (Q-543 to Q-545), `git show 16608b6f`, `git show a4c01bdb`

---

## Claim 8: "How: one `/code-review` pass with one fact-check run (k=1) ... The records are in `docs/reviews/`, under names ending in this brief's name"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where that pass's records are at c8f8fc14; does not question that the pass ran as described.
**Legibility-target:** for-author

The security and API-consistency records are that pass's. The fact-check record is not: 6c8bff74 replaced it. The file under that name now begins "Commit: 37cbd1b7", has "**Scope:** git diff main...HEAD (the report and the rubric)" and "**Replication:** k=3", and checks the report, not the reviewed commits. A reader who follows this sentence for the evidence behind F1, or for the rubric's "Fact-check 17a", finds a different document. The rubric says where the first one is (its line 8); the report does not.

Replace "The records are in `docs/reviews/`, under names ending in this brief's name." with: "The records are in `docs/reviews/`, under names ending in this brief's name, except that pass's fact-check report: it is at a8557a03, because a later check of this report replaced it."

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:1-12`, `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`

---

## Claim 9: "Of the files these commits changed, only `docs/roadmap.md` has changed on main since the merge"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every file in 16608b6f and a4c01bdb plus the merges' three files, against main at 091167bb; does not cover later commits on main.
**Legibility-target:** for-orchestrator-synthesis

`git diff --quiet c9669a5f main -- <file>` over those files printed one line: "CHANGED docs/roadmap.md".

Provenance: `bash probe.sh`, cwd the worktree, exit 0, 2026-12-26 02:26:37 UTC.

**Evidence:** scratch `probe.txt`

---

## Claim 10: F1: the command exits 1 with no terminal, after the push

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:26-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers gh 2.23.0 with standard input closed; does not establish other gh versions or an interactive run, where gh would ask for the title and body.
**Legibility-target:** for-orchestrator-synthesis

The lines are `git push -u origin dev-refresh-<YYYY-MM-DD>` and then `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>` (`workflows/branch-strategy.md:333-334`), added by a4c01bdb. In a throwaway repository gh printed "must provide `--title` and `--body` (or `--fill`) when not running interactively".

Provenance: `timeout 20 gh pr create --draft --base main --head dev-refresh-2026-12-25 </dev/null` with `GH_TOKEN=x`, cwd scratch `t/`, exit 1, 2026-12-26 02:27:08 UTC.

**Evidence:** `workflows/branch-strategy.md:327-335`, scratch `gh1.txt`

---

## Claim 11: F1's replacement command and added sentence

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the flags are valid and pass the title and body check; does not establish that a pull request is created, which needs a GitHub login.
**Legibility-target:** for-orchestrator-synthesis

With the two flags, gh got past the check and stopped at the login: "HTTP 401: Bad credentials (https://api.github.com/graphql)". The added sentence fits below the block and agrees with step 7's own "so without one, ask before this push" (`workflows/branch-strategy.md:329-330`).

Provenance: the same command with `--title "Integration refresh 2026-12-25: do not merge" --body "<the PRs it merges>"`, run from `probe.sh`, cwd scratch `t/`, exit 1 (the 401), 2026-12-26 02:26:37 UTC.

**Evidence:** `workflows/branch-strategy.md:327-335`, scratch `probe.txt`

---

## Claim 12: F2: the next refresh takes the last refresh's draft as work

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:35-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text of steps 1, 4 and 7, both pr-prep pointers and the merge result; that `gh pr list --state open` includes drafts rests on its help text, as the report says.
**Legibility-target:** for-orchestrator-synthesis

Step 1 says "Record the list. This is the set you are integrating." (`workflows/branch-strategy.md:237`), and step 7 opens a draft without saying to skip or close it. gh's help lists `-s, --state string` with `{open|closed|merged|all}` and a separate `-d, --draft   Filter by draft state`. In a local repository, the first refresh merged `feat/a` and `feat/b`. The second merged `feat/a` and the first refresh's branch, and `b.txt` came back with no conflict. `workflows/pr-prep.md:105` and `:500` both link to the refresh.

Provenance: a scripted git reproduction, cwd scratch `r/w`, final merge exit 0, 2026-12-26 02:24:20 UTC.

**Evidence:** `workflows/branch-strategy.md:229-237`, `workflows/branch-strategy.md:264`, `workflows/pr-prep.md:105`, `workflows/pr-prep.md:500`, scratch `repro.txt`

---

## Claim 13: F2's replacement texts for lines 237 and 397 and step 7

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the three texts are true, fit their lines and remove the contradiction; does not judge whether the workflow should use a draft pull request at all.
**Legibility-target:** for-author

Each text is right where it goes. "Each PR head on the recorded list was merged in" fits the start of `:397`, whose rest ("; conflicts were resolved by ...") still reads correctly. But line 397 was changed because it says every open pull request is merged, and the instruction itself still says so. Step 3 opens "**3. Merge each open PR's head branch in.**" (`workflows/branch-strategy.md:252`), and the quick reference says "`gh pr list --state open`, fresh `dev-refresh-<date>` off main, merge each PR head" (`:440`). Read literally, step 3 merges the `dev-refresh-*` pull request that the new line 237 leaves out. The risk is small, since step 1 defines the set, but step 3 is what a session acts on, while 397 is a checklist item.

Add after the line-397 bullet: "**Change the start of line 252 to:** "**3. Merge the head branch of each PR on the recorded list.**", and in `:440` change "merge each PR head" to "merge each recorded PR head"."

**Evidence:** `workflows/branch-strategy.md:237`, `workflows/branch-strategy.md:252-262`, `workflows/branch-strategy.md:397`, `workflows/branch-strategy.md:440`

---

## Claim 14: F3: the lines that describe a push alone, and their replacements

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:45-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted words at `:356-358`, `:366`, `:401` and `:440` and the fit of each replacement; the new prompt text assumes a draft PR exists, so it does not cover the case, allowed by `:401`, where the user approved a push without one.
**Legibility-target:** for-orchestrator-synthesis

The prompt says "nothing is force-pushed; `dev-refresh-<YYYY-MM-DD>` stays up for" / "review and the team's `dev` is left untouched" (`:356-357`), so changing only "stays up for review" keeps both ends. `:358` ends "nothing is pushed.", and `:366` quotes it as "each option's "→ I run… / nothing is pushed" clause". The shorter "nothing more is pushed" is a true excerpt of the new `:358`. `:440` ends "push as new ref", and `:401` has "was pushed as its own ref for inspection".

**Evidence:** `workflows/branch-strategy.md:349-370`, `workflows/branch-strategy.md:401`, `workflows/branch-strategy.md:440`

---

## Claim 15: F4: the direct-answer rule leaves out row 12, introduced by 16608b6f

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:54-58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text, its origin and the fit of the replacement; does not establish how often a session would misread it.
**Legibility-target:** for-orchestrator-synthesis

Before 16608b6f the sentence was "Answer a question directly unless a row matches it", which covered row 12. It is now "unless it is the kind row 3, 4 or 8 describes" (`global-instructions/CLAUDE.md:7`), and row 12's examples include "what should we work on next" (`:26`). `skills/dev-cycle/SKILL.md:4` has the same phrase as a trigger. "Row 3, 4, 8 or 12" fits the sentence.

**Evidence:** `global-instructions/CLAUDE.md:7`, `global-instructions/CLAUDE.md:26`, `skills/dev-cycle/SKILL.md:4`, `git show 16608b6f -- global-instructions/CLAUDE.md`

---

## Claim 16: F5: "Opening a PR" is silent about drafts (older), and the added words

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:60-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted lines, their age and whether the new words match Q-544 [1]; does not cover marking the draft ready, which no text settles.
**Legibility-target:** for-orchestrator-synthesis

`workflows/branch-strategy.md:94` reads "push the feature branch and open a PR targeting main:", and blame gives 9eaa04d9 and 394666e8, not the reviewed commits. The added words now allow what the answer allows: "It may push the feature branch it made for a draft pull request, and ordinary updates while that stays a draft" (Q-544, option [1]). The sentence on /active agrees with "creating commits, pushing, or creating or updating pull requests" (`global-instructions/CLAUDE.md:93`).

**Evidence:** `workflows/branch-strategy.md:94-99`, `workflows/branch-strategy.md:434`, `global-instructions/CLAUDE.md:93`, `global-instructions/CLAUDE.md:103`, `docs/working/questions-archive.md` (Q-544)

---

## Claim 17: F6: pr-prep's push after a rebase is a force-push (older)

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:66-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines, their age and the two replacements; a rebase that rewrites nothing leaves an ordinary push, which the report's text says and the replacement does not.
**Legibility-target:** for-orchestrator-synthesis

Step 4 runs `git rebase -i origin/main` (`workflows/pr-prep.md:281`), and step 5a says "If you opened a draft PR in step 2, push the rebased branch to trigger CI remotely." (`:314`). The quick reference says "Push to trigger remote CI if draft PR exists" (`guides/pr-prep-quick-ref.md:65`). Blame gives 24013120 and 2b51c2f9. "The local checks above" is right: the check commands are at `:302-312`.

**Evidence:** `workflows/pr-prep.md:278-314`, `guides/pr-prep-quick-ref.md:65`, `global-instructions/CLAUDE.md:87`

---

## Claim 18: F7: the setup guide names the wrong script path, introduced by 16608b6f

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:73-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the condition, the copied text, the installer's payload and the fit of the replacement; does not test a project set up from the guide.
**Legibility-target:** for-orchestrator-synthesis

`guides/cross-project-setup.md:7` ends "unless the project also has `scripts/questions.sh`", a sentence 16608b6f added. The copied section says "Run `~/.claude/scripts/questions.sh check`" (`global-instructions/CLAUDE.md:117`). The installer's payload is `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`), and `:44` of the guide lists `scripts/` under what not to copy.

**Evidence:** `guides/cross-project-setup.md:7`, `guides/cross-project-setup.md:42-44`, `global-instructions/CLAUDE.md:117`, `devcontainer-config/install.sh:146`

---

## Claim 19: F8: two loose descriptions in the skill guide, and the guide's own check

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:79-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of 25 of 37, the check at `:189` and `:207`, the age of both texts and the two replacements; three unnamed skills are not routers and appear in neither guide, which "most" allows.
**Legibility-target:** for-orchestrator-synthesis

The guide says "This guide is a superset covering all skills including manually invoked ones" (`guides/skill-trigger-guide.md:5`, blame 53b9ab0c). A search for each of the 37 skill names finds 25. The check says "# Every skill in skills/ must appear in this guide" (`:189`) and "Both commands should produce no output when the guide is in sync." (`:207`), so it does need the rewording. The plugin's own file says "for clarity, consistency, and maintainability", where `:126` says "reuse, quality and efficiency". Those words came in with 24b8a144, and 16608b6f rewrote the line around them. The skills in neither guide are `audience-profiles`, `constraints-builder` and `reader-testing`.

**Evidence:** `guides/skill-trigger-guide.md:5`, `guides/skill-trigger-guide.md:126`, `guides/skill-trigger-guide.md:184-207`, `guides/workflow-selection.md:121-134`

---

## Claim 20: The three notes with no change proposed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:84-88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lines named; does not decide whether marking a draft ready should need approval.
**Legibility-target:** for-orchestrator-synthesis

For the branch deletion lines, see claim 4. The owner profile's list reads "**Evidence read:** ... the global CLAUDE.md's "Running questions document" and "Returning to /active"" (`docs/audiences/owner.md:11-18`), which is a record of reading. Neither version of the global file mentions marking a draft ready (paraphrased — no quote available because the claim is about absent text).

**Evidence:** `docs/audiences/owner.md:10-18`, `global-instructions/CLAUDE.md:81-111`, `git show b0c72baf:global-instructions/CLAUDE.md`

---

## Claim 21: "What does not resolve: none", with the two tables and the remaining hits

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:90-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers every hit of the report's three searches plus one of mine; does not establish that no file restates an old rule in quite different words, a limit the report states.
**Legibility-target:** for-orchestrator-synthesis

I reran the three searches (the first gives 233 lines in 42 files) and followed the pointers. Every section, row or rule they name is where the tables say. "Operating Modes" does appear in seven places in `workflows/branch-strategy.md`: `:120`, `:187`, `:329`, `:338-339`, `:369`, `:379` and `:419`. The least direct pointers still resolve. `workflows/research-plan-implement.md:404` names "the global `Fresh session for implementation` rule", now "a fresh session for implementation that starts from the plan artifact" (`global-instructions/CLAUDE.md:67`). `workflows/pr-prep.md:212` names the autonomous-commit format, now at `global-instructions/CLAUDE.md:106-109`. A further search (`the global|instructions file|stop-and-wait|failed.hypothes|commit trigger|precedence note` and others) found no pointer that the tables miss. Files with hits that the report does not name, such as `guides/doc-freshness.md`, `guides/sandbox-tool-map.md` and `hooks/web-taint-mark.py`, fall in its last group. Every guide, workflow and skill that the global file names exists.

**Evidence:** `global-instructions/CLAUDE.md:28-67`, `global-instructions/CLAUDE.md:99-119`, `guides/owner-questions.md:47-57`, `guides/workflow-selection.md:105-117`, `scripts/health-check.sh:1199-1203`, `hooks/batch-feedback-routing-reminder.sh:54`, `hooks/dd-routing-reminder.sh:7`, scratch `s1.txt`

---

## Claim 22: The Operating Modes table: no rule lost or looser, one stricter

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:133-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 16 rows against b0c72baf, the new file and Q-544; does not establish how sessions act on the text.
**Legibility-target:** for-orchestrator-synthesis

The old file had "Opening draft PRs" with no word on pushing, and the sample "I will commit and push autonomously after each completed step." The new one has "open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push)" (`global-instructions/CLAUDE.md:103`), which is option [1] of Q-544. The approval list, the stop-and-wait list and the defer rule keep their content (`:87`, `:104`, `:105`). "No secrets in entries: the file leaves the project." is the same in both files.

**Evidence:** `global-instructions/CLAUDE.md:79-117`, `git show b0c72baf:global-instructions/CLAUDE.md`, `docs/working/questions-archive.md` (Q-544)

---

## Claim 23: The added command: order, branch name, sentence about modes

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:156-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order and names against gh's help text and step 2; does not establish a successful run against GitHub.
**Legibility-target:** for-orchestrator-synthesis

gh's help says "Use `--head` to explicitly skip any forking or pushing behavior", so the push has to come first. Step 2 creates the branch with `git checkout -b dev-refresh-<YYYY-MM-DD> main` (`workflows/branch-strategy.md:246`).

**Evidence:** `workflows/branch-strategy.md:239-247`, `workflows/branch-strategy.md:327-335`

---

## Claim 24: The never line is set, and matches no other guide

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:163-166`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parsed setting and the pattern against every file in `guides/`; does not establish a full refused merge, as the report says.
**Legibility-target:** for-orchestrator-synthesis

`--settings` printed "never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch". The gate builds `"^$re(/|\$)"` with each dot escaped (`scripts/build-loop.sh:1695`). The two resulting patterns, tried on every guide, matched only `guides/owner-questions.md`.

Provenance: `scripts/build-loop.sh --settings` and the match loop, run from `probe.sh`, cwd the worktree, exit 0, 2026-12-26 02:26:37 UTC.

**Evidence:** `docs/dev-cycle.md:11`, `scripts/build-loop.sh:1682-1712`, scratch `probe.txt`

---

## Claim 25: Prior art, prior failures and the choices made

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:168-187`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited row, the three failure patterns and the brief's scope; does not judge whether other patterns would have helped.
**Legibility-target:** for-orchestrator-synthesis

Row A2 of the earlier rubric is about "The question-entry rules moved from a file a build loop can never merge by itself to one it can", which is Q-545. The search gives FP-008, FP-147 and FP-167 (FP-147 only because "through-process" contains "gh-pr"). The brief limits changes to "the report, the brief's status line and your own review records", as the corrected sentence says.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-_feat..slim-global-instructions.md:30`, `docs/failure-patterns.md:151`, `docs/failure-patterns.md:290`, `docs/failure-patterns.md:310`, `skills/code-review/SKILL.md:714`

---

## Claim 26a: The probe's exit and first line, 94 tests, and the lint

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe, the test count, the lint, and a pass of 27 of the 94 tests; the other 67 are claim 26b.
**Legibility-target:** for-orchestrator-synthesis

The probe printed "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." and exited 3. `bats --count` over the three suites gives 94. The lint printed "147 test file(s) checked, no unstubbed network spawns." `test/agents-gemini-sync.bats` and `test/scripts/build-loop-read.bats` passed, 27 of 27.

Provenance: `probe.sh` (exit 0, 2026-12-26 02:26:37 UTC) and `timeout 300 bats test/agents-gemini-sync.bats test/scripts/build-loop-read.bats` (exit 0, 02:25:23 UTC), cwd the worktree.

**Evidence:** scratch `probe.txt`, scratch `two.txt`

---

## Claim 26b: The three suites passed at d1f35fb1, "exit 0, 94 of 94 pass"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the 67 tests of `test/scripts/health-check.bats` and the recorded exit status; the brief told this run not to rerun that suite.
**Legibility-target:** for-orchestrator-synthesis

Execution is required and was ruled out by the brief. The author's saved log agrees with the sentence: 94 lines starting "ok", none starting "not ok", ending "ok 94". It records neither the exit status nor the commit. Rerunning the suite would settle it. No change of wording is needed.

**Evidence:** `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-post-hoc-review-slim-global/tests.txt`

---

## Claim 27: "For the dev cycle": which files need the owner's approval, and what can merge itself

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:215-220`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the never line and the self-merge floor for each file named, and the installed copy's lack of the command; does not establish a full gate run on a real branch.
**Legibility-target:** for-orchestrator-synthesis

Two of unit 1's files are under `workflows/`, which the never line holds. `floor` refused `global-instructions/CLAUDE.md` with the word `instr` ("an instruction or prompt file, which sessions load from the checkout"), so unit 2 needs approval too. It allowed `guides/cross-project-setup.md`, `guides/skill-trigger-guide.md` and `guides/pr-prep-quick-ref.md`, and the never patterns match none of these, so F7 and F8 can go in a brief that merges itself. The installed `workflows/branch-strategy.md` has no `gh pr create` line (count 0).

Provenance: `bash floor.sh` (sources `scripts/lib/dev-cycle-read.sh`, calls `floor` for each path against main 091167bb), cwd the worktree, exit 0, 2026-12-26 02:26:20 UTC.

**Evidence:** `docs/dev-cycle.md:11`, `scripts/lib/dev-cycle-read.sh:1092-1109`, `scripts/build-loop.sh:1702-1720`, scratch `floor.txt`

---

## Claim 28: "a4c01bdb changed one sentence ... and left the summaries further down the same file as they were"

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:222`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a4c01bdb's one hunk in the workflow; does not cover whether a whole-file search would have been enough.
**Legibility-target:** for-orchestrator-synthesis

The commit's only hunk in `workflows/branch-strategy.md` is at step 7, now `:327-335`. The lines at `:356-358`, `:401` and `:440` are unchanged by it.

**Evidence:** `git show a4c01bdb -- workflows/branch-strategy.md`, `workflows/branch-strategy.md:356-358`, `workflows/branch-strategy.md:401`, `workflows/branch-strategy.md:440`

---

## Claims Requiring Attention

### Incorrect

None.

### Stale

None.

### Mostly Accurate

- **Claim 8** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): the first pass's fact-check report is no longer in `docs/reviews/`; say that it is at a8557a03.
- **Claim 13** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-43`): F2 changes line 397 but not `:252` or `:440`, which also say to merge each open PR's head; add both.

### Unverifiable

- **Claim 26b** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`): needs a rerun of `test/scripts/health-check.bats`, which the brief ruled out; the author's log agrees with the claim.

## Goal-Alignment Note

- Success criterion: a report in the skill's format at the output path given to you, with a verdict, evidence and Scope line per claim.
- Answered: all eight checks in the brief; nothing contradicts "nothing has to be fixed before the next image install", and no pointer is broken.
- Out of scope: the 26 KB cut, the owner's choices in Q-543 to Q-545, a rerun of the health-check suite, a run against GitHub.
- Escalate: nothing.
- Decisions I made: command output stays in the scratch directory, since the brief allows one file in the repository; the test sentence is split, because 67 of its 94 tests were not rerun.
