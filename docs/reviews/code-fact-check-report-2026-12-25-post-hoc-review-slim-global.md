Commit: c8f8fc14

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** git diff main...HEAD (the report and the rubric)
**Checked:** 2026-12-25
**Total claims checked:** 34
**Summary:** 6 mostly accurate, 1 stale, 2 unverifiable, 25 verified
**Commit:** c8f8fc14
**Replication:** k=3

---

## Claim 1: Where the rubric's rows come from

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which pass's claim numbers each part of the rubric cites; does not establish that the ready marker will carry the two units, since no marker commit exists yet.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=—
**Replicate annotations:** r2: "Covers the stamp, the pass counts, the a8557a03 pointer and that the status line follows from the rows; does not establish that the ready marker will carry the two units, since no marker exists yet."

The sentence is right about the rows it names. It leaves out two other places that cite pass 1's numbers. The Confirmed Good rows say "fact-check claim 9" and "fact-check claim 4" (`:70-71`), and the composition check says "security table, fact-check 9" (`:95`). In the merged report now in the tree, Claim 9 is "The a4c01bdb row, and what ed887f00 and c9669a5f did" and Claim 4 is "C1 to C7: findings, locations and sources". In the report at a8557a03, claim 9 is the /away push sentence and claim 4 is the never line, which is what the rows mean.

Precise version: "R1, A1 to A6, C1 to C7, the Confirmed Good rows and the composition check come from pass 1, whose fact-check report is at a8557a03 under the merged report's name; A7 to A17 come from pass 2."

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:70-71`, `:95`; `git show a8557a03:docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md`; `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:115`

(evidence and wording from r1)

---

## Claim 2: The ready marker carries both follow-up units

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the branch at c8f8fc14; does not establish what the marker will say when it is written.
**Replicate verdicts:** r1=— · r2=— · r3=Unverifiable · single-replicate detection
**Replicate annotations:** none

`git log --oneline main..HEAD --grep 'handoff:'` prints nothing, so no ready marker exists yet (paraphrased — no quote available because the claim covers absence of a commit). To verify: read the marker's body once it is committed. The six `Split` rows rest on it, since `skills/code-review/references/rubric.md` asks a `Split` cell for "the tracked follow-up (Q-ID, roadmap item or branch)".

**Evidence:** `git log main..HEAD`, `skills/code-review/references/rubric.md:241`

(evidence and wording from r3)

---

## Claim 3: Rubric rows R1 and A1 to A6

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:16-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the tiers, sources, line references, status words and agreement with F1 to F4, F7 and F8; does not establish that the cycle will file the two units.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each row's finding, line reference, tier source and agreement with F1 to F4, F7 and F8; does not re-judge whether the tiers are the right ones." · r3: "Covers each row's location, its pass 1 claim number and verdict, and its agreement with F1 to F4, F7 and F8; does not establish that the follow-up units are filed anywhere (Claim 3)."

Pass 1's report gives 17a Incorrect, 17c and 17d Stale, and 7, 12, 14b and 18a Mostly accurate, as the rows say (paraphrased — no quote available because the claim is a mapping across seven headings). `Split` is allowed on red and amber and needs "the tracked follow-up (Q-ID, roadmap item or branch)" (`skills/code-review/references/rubric.md:241`). The rubric says at `:8` that the units are not filed yet and that this branch may not file them. a4c01bdb is on main, so `Accepted-immutable` fits A6. The security critic rates finding 1 "Low" and the API critic rates it "Inconsistent", as R1 says.

**Evidence:** `skills/code-review/references/rubric.md:234-247`, `workflows/branch-strategy.md:229-237`, `:327-358`, `:401`, `:440`

(evidence and wording from r1)

---

## Claim 4: Rubric rows A7 to A17, fixed in 6c8bff74

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:30-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each row cites the right pass 2 claim and that 6c8bff74 changed the text it names; does not establish that each fix is complete (Claims 14 and 25 cover two that are not quite).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that each row names the right second-pass claims and that 6c8bff74 changed the text; does not establish that A12's fix found every line of the same kind (claim 13)." · r3: "Covers that each row matches a pass 2 claim and that 6c8bff74 edits the text it names; does not clear the new wording itself, which Claims 11, 13 and 26 check."

The eleven rows cite 15 claims, which are the 1 Incorrect and 14 Mostly accurate claims of the merged report. The diff of 6c8bff74 holds an edit for each one (paraphrased — no quote available because the check is a one-to-one mapping over a whole commit).

**Evidence:** `git show 6c8bff74`, `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:864-890`

(evidence and wording from r1)

---

## Claim 5: Rubric rows C1 to C7

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:48-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers lines, sources, severities and status words; does not establish the two things C6 and C7 themselves call unverifiable, nor the "537 of 1192 rows" scan at `:60`, which was not re-run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers sources, line references and the changed C4; does not settle C5 to C7, which the rubric leaves open." · r3: "Covers the stamp, run counts, status line, C1 to C7, and the two confirmed rows as records of passes 1 and 2; does not re-derive "537 of 1192 rows", and does not cover this third pass, which the rubric does not record yet."

C4's correction is right. `workflows/branch-strategy.md:121-122` runs `git branch -d feat/landed-feature` and then `git push origin --delete feat/landed-feature`, and `:436` pairs the same two commands. `workflows/parallel-worktrees.md:62` has only "delete merged item branches (branch deletion needs user approval per Operating Modes)". `Open` needs nothing beside it (`skills/code-review/references/rubric.md:236`).

**Evidence:** `workflows/branch-strategy.md:120-122`, `:436`, `workflows/parallel-worktrees.md:62`, `workflows/pr-prep.md:314`, `:440`

(evidence and wording from r1)

---

## Claim 6: Rubric header, skipped critics, scan line, composition check

**Location:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:1-6`, `:81-86`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two stamp lines, the pass status under the rubric's own closing rule, and "five files" at the commit pass 2 read; does not establish how the merge gate reads the file.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the stated numbers and quotes; the scan count is for the first pass's range, and does not establish that the log was scanned for the second pass's range." · r3: "Covers the stamp, run counts, status line, C1 to C7, and the two confirmed rows as records of passes 1 and 2; does not re-derive "537 of 1192 rows", and does not cover this third pass, which the rubric does not record yet."

`git diff --name-only main...37cbd1b7` lists 5 files. The same command at c8f8fc14 lists 8, because the replicate files were added later, so the "five files" cell is right only for pass 2, which its row names. "Fact-check runs: 1, 3" matches one loop pass and one three-run pass.

**Evidence:** `skills/code-review/references/rubric.md:34-50`, `git diff --name-only main...37cbd1b7`

(evidence and wording from r1)

---

## Claim 7: Nothing has to be fixed before the next image install

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every finding F1 to F8 and the full diffs of 16608b6f and a4c01bdb outside review records, the roadmap and the reading aid; does not establish how live sessions behave with the new file, which is not installed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what 16608b6f, a4c01bdb and the merges changed, and F1 to F8; does not establish anything about the 26 KB cut itself, which was out of scope." · r3: "Covers all of F1 to F8 and my own reading of 16608b6f, a4c01bdb and the new Operating Modes text; does not cover the 26 KB cut itself or a real image install."

No finding breaks an install or drops an approval, stop or secrets rule. The one command that fails does so loudly, in a workflow that needs GitHub pull requests (Claim 9). Nothing else in the two commits contradicts the line (paraphrased — no quote available because the claim covers an absence across two diffs).

Command: `gh pr create --draft --base main --head dev-refresh-2026-12-25 </dev/null` under `timeout 20`, in `d1/gh/w`, exit 1, 2026-12-26T02:24:09Z.

**Evidence:** `git show 16608b6f`, `git show a4c01bdb`, `d1/gh/out1.txt`

(evidence and wording from r1)

---

## Claim 8: What each commit and merge changed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:14-16`, `:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file lists, the merges' own edits and row 98's three answers; does not establish that ed887f00's roadmap edit is itself right.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the file lists, the hand edits in ed887f00 and row 98's account of the three answers; does not review the roadmap, reading aid or review records, which the report also leaves out." · r3: "Covers the three table rows, the hand edits in ed887f00, "c9669a5f added nothing of its own" and row 98; does not judge the files the row says were not reviewed."

16608b6f changes 17 files, and the row now accounts for all of them: four hunks in `global-instructions/CLAUDE.md`, three guides, the test comment, the owner profile, the log, the roadmap, the reading aid and the review records. `git show --remerge-diff ed887f00` shows hand edits only in `docs/decisions/log.md` and `docs/roadmap.md`; for c9669a5f it is empty. `guides/sub-agent-briefing.md` does not differ between befa95ff and c9669a5f. Row 98 says "in /away mode a session pushes without asking only for a draft pull request (Q-544 [1]), and a build loop needs review to change `guides/owner-questions.md` (Q-545 [1]". (paraphrased otherwise — no quote available because the evidence is file lists and empty diffs)

**Evidence:** `git show --stat 16608b6f`, `git show --remerge-diff ed887f00`, `git show --remerge-diff c9669a5f`, `docs/decisions/log.md:121`

(evidence and wording from r1)

---

## Claim 9: Where the first pass's records are

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where the k=1 pass's three records are now; does not dispute the two critic reports or the rubric, which are where it says.
**Replicate verdicts:** r1=Stale · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers where that pass's records are at c8f8fc14; does not question that the pass ran as described." · r3: "Covers where the k=1 pass's records are at c8f8fc14; the two critic reports and the rubric are where it says."

The sentence is about the one pass with "one fact-check run (k=1)". That pass's fact-check report was in the tree at a8557a03. The file with that name now is headed "Commit: 37cbd1b7" and "**Replication:** k=3", and checks this report instead. A reader who follows the sentence to see why F1 is a finding opens the wrong record: its Claim 17 is "F3's replacement texts fit the lines around them". The rubric already says where the old one is (`:8`).

Precise version: "The critics' reports and the rubric are in `docs/reviews/`, under names ending in this brief's name. That pass's fact-check report is at a8557a03 under the same kind of name; the file there now is a later check of this report."

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md:1-12`, `git show --stat a8557a03`

(evidence and wording from r1)

---

## Claim 10: Only docs/roadmap.md has changed on main since the merge

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers c9669a5f to main at 091167bb; does not establish anything about later commits.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Covers every file in 16608b6f and a4c01bdb plus the merges' three files, against main at 091167bb; does not cover later commits on main." · r3: "Covers main at 091167bb; true for 16608b6f, a4c01bdb and the merges' own hand edits, not for everything the merge brought in."

For 16608b6f, a4c01bdb and the files the merges combined or hand-edited, it is true: `git diff --name-only c9669a5f main` over those paths prints only `docs/roadmap.md`. But the table just above lists the merges among the parts, and they also brought in `skills/dev-cycle/SKILL.md`, which 0cba36d7 changed after c9669a5f. That is one of the six files the report's own pointer table checks. The check itself is not affected, because it ran at d1f35fb1, which holds the later version. (paraphrased — no quote available because the evidence is `git diff --name-only` output)

Precise version: "Of the files that 16608b6f and a4c01bdb changed or the merges combined, only `docs/roadmap.md` has changed on main since the merge. `skills/dev-cycle/SKILL.md`, which the merge also brought in, changed in 0cba36d7; the pointer check below read the later version [observed]."

**Evidence:** `git diff --name-only c9669a5f main`, `git diff --name-only c9669a5f^1 c9669a5f`

(evidence and wording from r1)

---

## Claim 11: F1: the command exits 1 after the push

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:26-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers gh 2.23.0 with standard input closed; does not establish other gh versions or an interactive run, where gh would ask for the title and body.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the failure with no terminal, the quoted message, the origin (a4c01bdb), and that the new command gets past the title and body check; does not establish that a draft is created, which needs a login." · r3: "Covers gh 2.23.0 with stdin closed, and that a4c01bdb introduced the line; does not cover newer gh versions."
**Legibility-target:** for-orchestrator-synthesis

The lines are `git push -u origin dev-refresh-<YYYY-MM-DD>` and then `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>` (`workflows/branch-strategy.md:333-334`), added by a4c01bdb. In a throwaway repository gh printed "must provide `--title` and `--body` (or `--fill`) when not running interactively".

Provenance: `timeout 20 gh pr create --draft --base main --head dev-refresh-2026-12-25 </dev/null` with `GH_TOKEN=x`, cwd scratch `t/`, exit 1, 2026-12-26 02:27:08 UTC.

**Evidence:** `workflows/branch-strategy.md:327-335`, scratch `gh1.txt`

(evidence and wording from r2)

---

## Claim 12: F1's replacement command and added sentence

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the flags are valid and pass the title and body check; does not establish that a pull request is created, which needs a GitHub login.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the failure with no terminal, the quoted message, the origin (a4c01bdb), and that the new command gets past the title and body check; does not establish that a draft is created, which needs a login." · r3: "Covers that the flags are valid and get past the title and body check; does not establish that a real repository accepts the pull request (no login here)."
**Legibility-target:** for-orchestrator-synthesis

With the two flags, gh got past the check and stopped at the login: "HTTP 401: Bad credentials (https://api.github.com/graphql)". The added sentence fits below the block and agrees with step 7's own "so without one, ask before this push" (`workflows/branch-strategy.md:329-330`).

Provenance: the same command with `--title "Integration refresh 2026-12-25: do not merge" --body "<the PRs it merges>"`, run from `probe.sh`, cwd scratch `t/`, exit 1 (the 401), 2026-12-26 02:26:37 UTC.

**Evidence:** `workflows/branch-strategy.md:327-335`, scratch `probe.txt`

(evidence and wording from r2)

---

## Claim 13: F2: the next refresh picks up the last one

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:35-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism, the quoted words and the pr-prep lines; does not establish that `gh pr list` returns drafts on a live repo, which the report itself marks as inferred.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the text of steps 1, 4 and 7, both pr-prep pointers and the merge result; that `gh pr list --state open` includes drafts rests on its help text, as the report says." · r3: "Covers the mechanism, the merge reproduction and the two replacement texts; that `--state open` includes drafts stays inferred, as the report itself says."

Step 1 says "Record the list. This is the set you are integrating." (`workflows/branch-strategy.md:237`) and its command has no draft filter. `gh pr list --help` lists `-d, --draft` as "Filter by draft state", with state "open" by default. Merging an old refresh branch into a new one brought back a file from a branch no longer on the list, with no conflict. `workflows/pr-prep.md:105` and `:500` both link to the refresh.

Command: throwaway-repo script, `git merge --no-ff --no-edit dev-refresh-2026-12-01`; cwd `d1/gh/w`; exit 0; 2026-12-26T02:24Z. The result is the repo left in `d1/gh/w`, which holds `closed.txt`.

**Evidence:** `workflows/branch-strategy.md:229-237`, `:264`, `workflows/pr-prep.md:105`, `:500`, `d1/gh/w`

(evidence and wording from r1)

---

## Claim 14: F2's texts for lines 237 and 397 are enough

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the three texts are true, fit their lines and remove the contradiction; does not judge whether the workflow should use a draft pull request at all.
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1: "Covers that each text is true and fits its line; does not establish that no other line reads too wide: step 3's heading "Merge each open PR's head branch in" (`workflows/branch-strategy.md:252`) still does, though `:237` defines the set." · r3: "Covers the mechanism, the merge reproduction and the two replacement texts; that `--state open` includes drafts stays inferred, as the report itself says."
**Legibility-target:** for-author

Each text is right where it goes. "Each PR head on the recorded list was merged in" fits the start of `:397`, whose rest ("; conflicts were resolved by ...") still reads correctly. But line 397 was changed because it says every open pull request is merged, and the instruction itself still says so. Step 3 opens "**3. Merge each open PR's head branch in.**" (`workflows/branch-strategy.md:252`), and the quick reference says "`gh pr list --state open`, fresh `dev-refresh-<date>` off main, merge each PR head" (`:440`). Read literally, step 3 merges the `dev-refresh-*` pull request that the new line 237 leaves out. The risk is small, since step 1 defines the set, but step 3 is what a session acts on, while 397 is a checklist item.

Add after the line-397 bullet: "**Change the start of line 252 to:** "**3. Merge the head branch of each PR on the recorded list.**", and in `:440` change "merge each PR head" to "merge each recorded PR head"."

**Evidence:** `workflows/branch-strategy.md:237`, `workflows/branch-strategy.md:252-262`, `workflows/branch-strategy.md:397`, `workflows/branch-strategy.md:440`

(evidence and wording from r2)

---

## Claim 15: F2's text for step 7: close it once dev is promoted

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the wording against step 7's own terms; the instruction's intent, and its other two sentences, are right.
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "Covers that each text is true and fits its line; does not establish that no other line reads too wide: step 3's heading "Merge each open PR's head branch in" (`workflows/branch-strategy.md:252`) still does, though `:237` defines the set." · r2: "Covers whether the three texts are true, fit their lines and remove the contradiction; does not judge whether the workflow should use a draft pull request at all."

In this workflow the refresh is what gets promoted, and `dev` is what it replaces: "Promoting it means force-pushing over the shared `dev`", where "it" is the refresh (`workflows/branch-strategy.md:351-352`), and "If promotion over the shared `dev` was requested" (`:402`). `dev` is never itself promoted, and "dev is promoted" can be read as `dev` going to `main`.

Precise version: "Close it once the refresh is promoted to `dev`, or when a later refresh replaces it."

**Evidence:** `workflows/branch-strategy.md:349-358`, `workflows/branch-strategy.md:402`

(evidence and wording from r3)

---

## Claim 16: F3: the lines that describe a push alone

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:45-47`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `:401`, `:440` and `:356-358`; no fourth place in the file was found.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers `:356-358`, `:366`, `:401` and `:440` with the edits applied; does not establish the prompt's wording for a refresh the user let through with no draft PR." · r2: "Covers the quoted words at `:356-358`, `:366`, `:401` and `:440` and the fit of each replacement; the new prompt text assumes a draft PR exists, so it does not cover the case, allowed by `:401`, where the user approved a push without one."

`:401`: "The fresh branch was pushed as its own ref for inspection". `:440`: "verify, push as new ref". `:358`: "tell me what to change; nothing is pushed", though by then the step has pushed.

**Evidence:** `workflows/branch-strategy.md:356-358`, `workflows/branch-strategy.md:401`, `workflows/branch-strategy.md:440`

(evidence and wording from r3)

---

## Claim 17: F3's replacement texts

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:49-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each text put into its line and the quotation at `:366`; does not judge style.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers `:356-358`, `:366`, `:401` and `:440` with the edits applied; does not establish the prompt's wording for a refresh the user let through with no draft PR." · r2: "Covers the quoted words at `:356-358`, `:366`, `:401` and `:440` and the fit of each replacement; the new prompt text assumes a draft PR exists, so it does not cover the case, allowed by `:401`, where the user approved a push without one."

`:356-357` becomes "`dev-refresh-<YYYY-MM-DD>` and its draft PR stay up for review and the team's `dev` is left untouched". `:358` becomes "tell me what to change; nothing more is pushed, and the draft PR stays open until you say." `:366` quotes the clause as `"→ I run… / nothing is pushed"`, and with "nothing more is pushed" it still quotes `:358`. The two `:401` branches match step 7 ("without one, ask before this push", `:329-330`).

**Evidence:** `workflows/branch-strategy.md:327-370`, `workflows/branch-strategy.md:401`, `workflows/branch-strategy.md:440`

(evidence and wording from r3)

---

## Claim 18: F4: row 12 is left out

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:54-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted text, its origin and the replacement; does not establish how often a session would be misled.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the text, its origin and the fit of the replacement; does not establish how often a session would misread it." · r3: "Covers the text, its origin and the replacement; does not measure how often a session would misroute."

`global-instructions/CLAUDE.md:7`: "Answer a question directly, unless it is the kind row 3, 4 or 8 describes". Row 12 (`:26`) gives "what should we work on next". Before 16608b6f the line was "unless a row matches it", which covered row 12. "row 3, 4, 8 or 12" fits the sentence.

**Evidence:** `global-instructions/CLAUDE.md:7`, `:26`, `git show 16608b6f`

(evidence and wording from r1)

---

## Claim 19: F5: the quoted words, the :434 row and the added text

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:60-64`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two locations, the quotation and where the added words can go; the added sentence itself is right against Q-544 [1] and `global-instructions/CLAUDE.md:93` and `:103`.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the quoted lines, their age and whether the new words match Q-544 [1]; does not cover marking the draft ready, which no text settles." · r3: "Covers `:94-99`, the row at `:434` and the added sentence; the quoted words are line 94's only (`:434` reads "Push feature branch, PR targets main"), and the report does not say what to put in that row."

The finding is real and older (`git blame`: 9eaa04d9, 394666e8). The quoted words are only at `:94`. The row at `:434`, which 6c8bff74 added to the finding, reads "| Open PR | Push feature branch, PR targets main |". The two-sentence addition doesn't fit a table cell, and the report gives no words for that row, so a brief written from F5 would have to invent them.

Precise version of the location line: "`workflows/branch-strategy.md:94-99`: "push the feature branch and open a PR targeting main"; the quick-reference row at `:434` says the same in fewer words." Label the existing words "**Add after the first sentence of `:94`:**", and add a bullet: "**Change `:434` to:** "Push feature branch, PR targets main (in /away mode, a draft)"".

**Evidence:** `workflows/branch-strategy.md:93-106`, `:434`

(evidence and wording from r1)

---

## Claim 20: F6: the push after a rebase

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:66-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both lines, their age and both replacements; does not establish that a session has force-pushed because of them.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both lines, their age and the two replacements; a rebase that rewrites nothing leaves an ordinary push, which the report's text says and the replacement does not." · r3: "Covers both locations, their age and both replacement texts; the replacement calls every push after a rebase a force-push, and one that rewrote nothing would not be (the report's own first paragraph has that condition)."

Step 2 says "Push the branch and open a draft PR" (`workflows/pr-prep.md:141`), step 4 runs `git rebase -i origin/main`, and `:314` says "push the rebased branch to trigger CI remotely". Both lines date from April 2026. The replacements agree with "a force-push still needs approval, even after a rebase" (`global-instructions/CLAUDE.md:103`).

**Evidence:** `workflows/pr-prep.md:137-150`, `:278-314`, `guides/pr-prep-quick-ref.md:65`

(evidence and wording from r1)

---

## Claim 21: F7: the script path

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:73-77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text, its origin, line 44 and the replacement; does not establish that every target project has the installed script.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the condition, the copied text, the installer's payload and the fit of the replacement; does not test a project set up from the guide." · r3: "Covers the condition, line 44 and the replacement sentence; does not test a project set up from the guide."

`guides/cross-project-setup.md:7`: "unless the project also has `scripts/questions.sh`", from 16608b6f. The copied text says "Run `~/.claude/scripts/questions.sh check`" (`global-instructions/CLAUDE.md:117`). `:42-44` says `scripts/` should not be copied. `devcontainer-config/install.sh:139` names the installed script. The replacement completes the sentence.

**Evidence:** `guides/cross-project-setup.md:7`, `:40-44`, `global-instructions/CLAUDE.md:117`, `devcontainer-config/install.sh:139`

(evidence and wording from r1)

---

## Claim 22: F8: the skill guide's descriptions and its own check

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:79-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count of 25 of 37, both quotations, the guide's own check and both replacements; does not establish exact words for the reworded check, which the report leaves to the brief.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the count of 25 of 37, the check at `:189` and `:207`, the age of both texts and the two replacements; three unnamed skills are not routers and appear in neither guide, which "most" allows." · r3: "Covers the count, both quotations, their age, the replacement texts and the check at `:189` and `:207`; does not supply words for the reworded check, and neither does the report."

The guide's own first loop finds 25 of the 37 skills. Eight of the missing 12 are workflow routers, and all eight are in `guides/workflow-selection.md`. `:189` says "Every skill in skills/ must appear in this guide" and `:207` says "Both commands should produce no output", so both do need rewording; the second command prints nothing now. The agent file says "clarity, consistency, and maintainability". 16608b6f rewrote `:126` around "reuse, quality and efficiency", as the report now says.

Command: the loop of `guides/skill-trigger-guide.md:190-195`, counting; cwd the worktree; exit 0; 2026-12-26T02:24Z (output read in the terminal, 25 "in" and 12 "out"; it can be run again in a second).

**Evidence:** `guides/skill-trigger-guide.md:5`, `:126`, `:184-207`, `guides/workflow-selection.md`

(evidence and wording from r1)

---

## Claim 23: The three notes with no change proposed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:84-88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three notes; does not establish what the owner would want for marking a draft ready.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the lines named; does not decide whether marking a draft ready should need approval." · r3: "Covers the cited lines and the new parenthesis on `:120` and `:436`; "no text says" rests on a search of the six directories and both versions of the global file."

The deletion note matches Claim 4. The /away list allows opening a draft and pushing to it "while the PR is a draft" and says nothing on marking it ready; the old list said only "Opening draft PRs". `docs/audiences/owner.md:17-18` names "Returning to /active" inside its "**Evidence read:**" list.

**Evidence:** `global-instructions/CLAUDE.md:87`, `:103`, `docs/audiences/owner.md:10-18`

(evidence and wording from r1)

---

## Claim 24: The table of the six files the digest listed

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:103-112`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every pointer in the six rows at c8f8fc14; does not judge the content pointed at.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers the report's searches re-run, plus a search for every bold phrase and heading of the old file that the new one lacks; does not establish that the "What it points at" cells are complete, nor find a rule restated in quite different words." · r2: "Covers every hit of the report's three searches plus one of mine; does not establish that no file restates an old rule in quite different words, a limit the report states."

"Operating Modes" occurs in seven places in `workflows/branch-strategy.md` (`:120`, `:187`, `:329`, `:338-339` across a line break, `:369`, `:379`, `:419`). `scripts/health-check.sh:1199-1203` lists the five section names, and all five are headings of the new file. `guides/workflow-selection.md:110` holds "**Codebase onboarding → RPI**". `guides/owner-questions.md:47` holds "**Route, don't rank.**", with the four route names (counts and heading matches paraphrased — no quote available because they are search results over whole files).

**Evidence:** `workflows/branch-strategy.md:120-419`, `scripts/health-check.sh:1199-1203`, `guides/workflow-selection.md:110`, `guides/owner-questions.md:47-49`, `skills/dev-cycle/SKILL.md:54-134`

(evidence and wording from r3)

---

## Claim 25: What does not resolve: none, and the second table

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:92-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all hits of the report's four searches, rerun, plus one wider search for unnamed restatements; does not rule out a restatement that shares no words with the old file.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers the report's searches re-run, plus a search for every bold phrase and heading of the old file that the new one lacks; does not establish that the "What it points at" cells are complete, nor find a rule restated in quite different words." · r2: "Covers every hit of the report's three searches plus one of mine; does not establish that no file restates an old rule in quite different words, a limit the report states."

I reran the four commands and read the hits. I found no pointer whose target is gone. The new row is right: `guides/README.md:31` says "grounding the debugging defaults", and `guides/pr-prep-quick-ref.md:52` and `patterns/requesting-user-input.md:111` name /away mode. `guides/skill-creation.md:137` also names "the Operating Modes approvals", which its row leaves out; it resolves. `Fresh session for implementation` is described correctly as no longer a named rule: the file has "a fresh session for implementation that starts from the plan artifact" (`global-instructions/CLAUDE.md:67`). Every guide and workflow the global file names exists.

Executed: the four commands at `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:95-98`, cwd WT, 2026-12-26 between 02:30 and 02:32, exit 0 (1 for the `diff`, which found the dropped headings). They are read-only searches of tracked files; their output was read in the session and not saved, so rerun them to see it.

**Evidence:** `guides/README.md:31`, `guides/pr-prep-quick-ref.md:52`, `patterns/requesting-user-input.md:111`, `workflows/research-plan-implement.md:404`, `global-instructions/CLAUDE.md:67`

(evidence and wording from r3)

---

## Claim 26: The Operating Modes table

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:133-154`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 16 rows against both sections read whole and Q-544 [1]; does not establish how sessions behave under the new text.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all 16 rows against b0c72baf, the new file and Q-544; does not establish how sessions act on the text." · r3: "Covers all sixteen rows against the whole section at b0c72baf, the new section and Q-544; does not predict how sessions will behave."

The old /away list had "Opening draft PRs" and no push rule. The new line has "this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push". Q-544 [1] is "It may push the feature branch it made for a draft pull request, and ordinary updates while that stays a draft". The old sample confirmation was "I will commit and push autonomously after each completed step." The secrets sentence is word for word the same, outside this section in both.

**Evidence:** `git show b0c72baf:global-instructions/CLAUDE.md`, `global-instructions/CLAUDE.md:79-119`, `docs/working/questions-archive.md:19543-19562`

(evidence and wording from r1)

---

## Claim 27: The added command: order, branch name, modes sentence

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:156-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order and names against gh's help text and step 2; does not establish a successful run against GitHub.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers `--head`'s effect, the branch and base, and the never line as read and as turned into a pattern; does not establish a full refused merge, which the report also says was not run." · r3: "Covers `--head`, the branch and base names, and the printed settings line; a full refused merge was not run, as the report also says."
**Legibility-target:** for-orchestrator-synthesis

gh's help says "Use `--head` to explicitly skip any forking or pushing behavior", so the push has to come first. Step 2 creates the branch with `git checkout -b dev-refresh-<YYYY-MM-DD> main` (`workflows/branch-strategy.md:246`).

**Evidence:** `workflows/branch-strategy.md:239-247`, `workflows/branch-strategy.md:327-335`

(evidence and wording from r2)

---

## Claim 28: The never line is set and matches no other guide

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:163-166`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parsed setting and the pattern against every file in `guides/`; does not establish a full refused merge, as the report says.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "Covers `--head`'s effect, the branch and base, and the never line as read and as turned into a pattern; does not establish a full refused merge, which the report also says was not run." · r3: "Covers `--head`, the branch and base names, and the printed settings line; a full refused merge was not run, as the report also says."
**Legibility-target:** for-orchestrator-synthesis

`--settings` printed "never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch". The gate builds `"^$re(/|\$)"` with each dot escaped (`scripts/build-loop.sh:1695`). The two resulting patterns, tried on every guide, matched only `guides/owner-questions.md`.

Provenance: `scripts/build-loop.sh --settings` and the match loop, run from `probe.sh`, cwd the worktree, exit 0, 2026-12-26 02:26:37 UTC.

**Evidence:** `docs/dev-cycle.md:11`, `scripts/build-loop.sh:1682-1712`, scratch `probe.txt`

(evidence and wording from r2)

---

## Claim 29: Prior art, prior failures, choices made

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:168-187`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the search's three results, row A2 and the brief's scope; does not establish that no other failure pattern applies.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the cited row, the three failure patterns and the brief's scope; does not judge whether other patterns would have helped." · r3: "Covers the three library entries, row A2 of the older rubric and the brief's scope; does not check how the earlier passes were run."

The search returns FP-008, FP-147 and FP-167 and nothing else. Row A2 of the earlier rubric is the question-entry rules moving to a file a build loop can merge, which is Q-545. The brief's Out of scope section bars "Changing any file but the report, the brief's status line and your own review records", which is what the corrected sentence says.

**Evidence:** `docs/failure-patterns.md:151`, `:290`, `:310`, `git show main:docs/working/briefs/2026-12-25-post-hoc-review-slim-global.md`

(evidence and wording from r1)

---

## Claim 30: The probe, the lint, the count of 94 tests

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the exit code and quoted line, the lint, the count, and a pass of the 27 tests in two of the suites; does not establish the pass of the 67 health-check tests (Claim 24).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the probe, the test count, the lint, and a pass of 27 of the 94 tests; the other 67 are claim 26b." · r3: "Covers the probe, the counts, the lint, and a pass of two of the three suites; the third is Claim 25b."

The probe exits 3 and its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." The three files hold 6, 21 and 67 tests, which make 94. The first two suites print `1..27`, all ok. The lint exits 0.

Commands, cwd the worktree: `timeout 60 scripts/confine-tests.sh --probe`, exit 3; `timeout 60 scripts/hermeticity-lint --root .`, exit 0; `timeout 300 scripts/run-tests.sh --all test/agents-gemini-sync.bats test/scripts/build-loop-read.bats`, exit 0; 2026-12-26T02:23Z to 02:26Z.

**Evidence:** `d1/probe.txt`, `d1/lint.txt`, `d1/fast2.txt`

(evidence and wording from r1)

---

## Claim 31: The three suites passed at d1f35fb1, 94 of 94

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that no captured output of that run is in the branch; does not suggest that it failed.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers the 67 tests of `test/scripts/health-check.bats` and the recorded exit status; the brief told this run not to rerun that suite." · r3: "Covers the 67 health-check tests, which were not run; the other 27 pass (Claim 25a)."

Execution required: the brief for this check says not to re-run this suite. No test, script or instruction file differs between d1f35fb1 and HEAD (`git diff --stat` prints nothing), so a pass at d1f35fb1 would still hold (paraphrased — no quote available because the evidence is an empty diff). It takes the run's output file, or a new run of `test/scripts/health-check.bats`, to verify it.

**Evidence:** `test/scripts/health-check.bats`, `git diff --stat d1f35fb1 HEAD -- test scripts global-instructions docs/dev-cycle.md`

(evidence and wording from r1)

---

## Claim 32: F7 and F8 are three wording fixes

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:219`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count against F7 and F8 as they now stand; the rest of the sentence, that they can merge themselves, is right (Claim 26).
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the never line and the self-merge floor for each file named, and the installed copy's lack of the command; does not establish a full gate run on a real branch." · r3: "Covers the count only; the files and the policy are right (Claim 26a)."

Before 6c8bff74 it was three: one in F7 and two in F8. That commit added a fourth to F8: "The guide's own check (`:189` and `:207`) still expects every skill to be named, so reword it to match." The count here was not changed. A brief that takes "three" from this section could leave the check contradicting the guide's new opening.

Precise version: "are small wording fixes, the guide's own check at `:189` and `:207` included, that can ride along, or go alone in a brief that merges itself."

**Evidence:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:77`, `:81-82`, `git show 6c8bff74`

(evidence and wording from r1)

---

## Claim 33: Which units need the owner's approval

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:215-222`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the never line and the self-merge floor for the six files named, the installed copy in this container, and the closing pattern; does not establish what is installed on the owner's host.
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers the never line and the self-merge floor for each file named, and the installed copy's lack of the command; does not establish a full gate run on a real branch." · r3: "Covers which paths need the owner and the installed copy here; does not cover the count of wording fixes (Claim 26b) or the host's installed copy."

`Self-merge never: workflows/ guides/owner-questions.md` (`docs/dev-cycle.md:11`) covers the two workflow files, so unit 1 needs review. `INSTRUCTION_FILE` matches any `claude.md` (`scripts/lib/dev-cycle-read.sh:681`), so unit 2 does too. The three guides match neither the never line, nor `GATE_CODE` (`:1065`), nor any rule of `truthrule`, so a brief for the two F7 and F8 guides can merge itself. A search of the installed `workflows/branch-strategy.md` finds no `gh pr create`. a4c01bdb left `:356-358`, `:401` and `:440` as they were. (paraphrased in part — no quote available because three of these are absences)

**Evidence:** `docs/dev-cycle.md:11`, `scripts/lib/dev-cycle-read.sh:681-689`, `:1009-1020`, `:1065`, `:1092-1110`

(evidence and wording from r1)

---

## Claim 34: a4c01bdb left the summaries as they were

**Location:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md:222`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a4c01bdb's one hunk in the workflow; does not cover whether a whole-file search would have been enough.
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

The commit's only hunk in `workflows/branch-strategy.md` is at step 7, now `:327-335`. The lines at `:356-358`, `:401` and `:440` are unchanged by it.

**Evidence:** `git show a4c01bdb -- workflows/branch-strategy.md`, `workflows/branch-strategy.md:356-358`, `workflows/branch-strategy.md:401`, `workflows/branch-strategy.md:440`

(evidence and wording from r2)

---

## Claims Requiring Attention

### Stale
- **Claim 9** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): Where the first pass's records are

### Mostly accurate
- **Claim 1** (`docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`): Where the rubric's rows come from
- **Claim 10** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:18`): Only docs/roadmap.md has changed on main since the merge
- **Claim 14** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:41-43`): F2's texts for lines 237 and 397 are enough
- **Claim 15** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:43`): F2's text for step 7: close it once dev is promoted
- **Claim 19** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:60-64`): F5: the quoted words, the :434 row and the added text
- **Claim 32** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:219`): F7 and F8 are three wording fixes

### Unverifiable
- **Claim 2** (`docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:8`): The ready marker carries both follow-up units
- **Claim 31** (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md:191`): The three suites passed at d1f35fb1, 94 of 94

## Escalations

None. All three runs reported nothing to escalate.

## Verdict stability

- Clusters: 34; agreed: 27; disagreed: 7; agreement rate 79% (a cluster only one run raised counts as agreed)
- Claim 1: r1=Mostly accurate · r2=Verified (compound) · r3=—
- Claim 9: r1=Stale · r2=Mostly accurate · r3=Mostly accurate
- Claim 10: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 14: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
- Claim 15: r1=Verified (compound) · r2=Mostly accurate (compound) · r3=Mostly accurate
- Claim 19: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 32: r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate

## Goal-Alignment Note

- Answered: yes; collated from three runs, whose own notes are in their reports.
