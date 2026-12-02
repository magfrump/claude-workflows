Commit: eff35199

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-01-review-fix-discipline`)
**Scope:** loop pass 2, partial: `git diff 684c34b7..HEAD` (commits b3f0b794, eff35199, including eff35199's message); self-read. In-scope review artifacts: the rubric file's rows and Status cells, and override-log.md's last row.
**Checked:** 2026-12-01
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 29
**Summary:** 20 verified, 7 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). Closest logged pattern: count claims in commit messages and records (e.g. "All 85 tests ... but the suites hold 97", "mode1-equiv 33 ... holds 25"). Claims 7b and 24b (counts) were checked against it. Neither is a fabrication.

Execution logs (scratchpad, outside the repo, because this run may edit only this report): `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/cfc2/bats.txt`, `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/cfc2/neg.txt`.

---

## Claim 1: Status cells A1–A6, C1–C3: "Fixed in the pass-1 fix commit (the commit after b3f0b794)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:21-26`, `:35-37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the commit after b3f0b794 is eff35199 and that eff35199 contains a change for each of the nine findings; does not establish that each change removes its finding (claims 9–21 test that), nor that the cells meet the status-word rule's "the fixing commit, once known" (it cannot hold its own SHA, so the description is the best a cell written in that commit can do).

`git log --oneline main..HEAD` shows `eff35199 fix(review-fix-loop): address pass-1 findings A1-A6, C1-C3` directly on top of `b3f0b794 docs(review): pass 1 ...`. `git diff --stat b3f0b794 eff35199` shows that the cells themselves were written in eff35199. Per finding: A1 is `workflows/review-fix-loop.md:28`; A2 is `skills/code-review/SKILL.md:727,730`; A3 is `SKILL.md:456-457` plus the research doc's "For the dev cycle" line; A4 and C1 are `skills/code-review/references/rubric.md:435-438`; A5 and A6 are research-doc lines 22, 23 and 35; C2 is `review-fix-loop.md:30`; C3 is `SKILL.md:757`. All appear in the diff (paraphrased — no quote available because the claim spans nine hunks across five files; each hunk is quoted under the claims below).

**Evidence:** `git log main..HEAD`; `git diff --stat b3f0b794 eff35199`; the hunks cited above

---

## Claim 2a: A7 author note: "Commit 684c34b7 sits below this loop's commits, and the loop may not rewrite its branch"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:27`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers 684c34b7's position (an ancestor of b3f0b794 and eff35199, not merged to main) and the rules found against rewriting history; does not establish that any repo rule names a ban on rewriting a build loop's branch.

684c34b7 is below both later commits and is not on main (`git merge-base --is-ancestor 684c34b7 main` → not merged). No later commit can change its message without rewriting history. I found no rule that says in those words that "the loop may not rewrite its branch". The nearest is `global-instructions/CLAUDE.md:224`, which needs user approval in every mode for "Force-push, `git reset --hard`, deleting branches". An interactive rebase, the other way to edit an older message, is also not supported in this environment. The conclusion holds; the cited rule is a paraphrase of a broader one. A precise version: "rewriting it needs a reset or force-push, which needs the owner's approval".

**Evidence:** `git log main..HEAD`; `git merge-base --is-ancestor 684c34b7 main`; `global-instructions/CLAUDE.md:224`; `rg -i "rewrite|force-push|amend"` over `docs/constraints.md`, `skills/dev-cycle/`, `scripts/build-loop.sh`, `workflows/pr-prep.md` (no rule found)

---

## Claim 2b: A7 author note: "The research doc's Verification section states what the suite pins."

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the section lists the five pinned items and that they match the suite's five cases; does not establish that the section names the two unpinned riders as unpinned (it does not, so the reader has to infer them).

`docs/working/research-2026-12-01-review-fix-discipline.md:39`: "`test/skills/review-fix-discipline.bats` (new, 5 cases) pins the fix-discipline section, the pr-prep link, the record-finding tier sentence, the counter carry and past-cap rule, and the skill's exit-rule link with no clean-pass count." That matches the five `@test` names in the executed run (`ok 1` to `ok 5`, claim 18). Neither the 3a rider link (`SKILL.md#step-1-determine-scope`) nor the `Fact-check runs` rider has a pin: `rg "Fact-check runs|step-1-determine-scope"` over both touched suites returns nothing.

**Evidence:** `docs/working/research-2026-12-01-review-fix-discipline.md:37-40`; `test/skills/review-fix-discipline.bats`

---

## Claim 3: Override-log row: "Commit 684c34b7's message says `test/skills/review-fix-discipline.bats` 'pins all of the above'; the two riders (the pr-prep 3a link and the SKILL.md `Fact-check runs:` clause) are not pinned"

**Location:** `docs/reviews/override-log.md:1035`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quote and that neither rider is pinned in the two touched suites or anywhere else in `test/`; does not cover the row's Reason cell (claim 4).

`git log -1 --format=%B 684c34b7`, line 15: "- test/skills/review-fix-discipline.bats pins all of the above." The bullets above it include the SKILL.md `Fact-check runs` rider and the pr-prep link. `rg -l "SKILL.md#step-1-determine-scope" test` returns no file, and `rg "Fact-check runs"` over the new suite returns no match.

**Evidence:** commit 684c34b7 message; `test/skills/review-fix-discipline.bats`; `rg` over `test/`

---

## Claim 4: Override-log row, Reason cell and verdict cells (an `Accepted-immutable` row)

**Location:** `docs/reviews/override-log.md:1035`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the row's conformance to the `Accepted-immutable` machine-row format; does not establish that Step 3.5 matching would actually mis-handle the row (no matcher was run).

`skills/code-review/references/override-log.md:24-30`: an `Accepted-immutable` row is machine-written and "such rows are distinguishable from human overrides: the `Reason` cell starts with `[auto: code-review]` followed by the immutable artifact". The new row's Reason starts "The commit is below this loop's later commits ...", with no `[auto: code-review]` prefix. Earlier rows of the same kind carry it, for example `override-log.md:1017`: "`[auto: code-review] commit f4597df5 (message body); ...`". The `Original verdict` cell, `Fact-check Mostly accurate`, is also outside the schema (`override-log.md:20`: for an `Accepted-immutable` row "only — `Fact-check Incorrect`"). Row 1017 sets a precedent for that cell, so the missing prefix is the defect that makes the row read as a human override. Claims about the content are split out into claims 2a and 3.

**Evidence:** `skills/code-review/references/override-log.md:20-33`; `docs/reviews/override-log.md:966,1017,1035`

---

## Claim 5: Research doc: "Failure-pattern grep: FP-197, FP-198 (grep of `docs/failure-patterns.md` for `first-fix`; both are a first fix that narrowed ... The cap research doc's grep also lists FP-199 to FP-201, defects its re-review loops found.)"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the grep's output and the cap research doc's list; does not establish that no other FP entry describes a narrowing first fix in other words (the grep is literal).

Command: `grep -n 'first-fix' docs/failure-patterns.md`, cwd: the worktree, exit 0, 2026-12-02T02:04Z. It returns exactly two lines, `339:- **FP-197** ...` and `340:- **FP-198** ...-and-the-first-fix-covered-only-lines-startin...`. In the cap research doc, `research-2026-12-01-review-loop-cap-research.md:175` reads "Failure-pattern grep: FP-197, FP-198, FP-199, FP-200, FP-201", and `:185-187` describe FP-199 to FP-201 as defects (a line break in a path, a guard hanging on a FIFO, an overloaded exit status). The output is short, so it is quoted here in full instead of being saved to a log.

**Evidence:** `docs/failure-patterns.md:339-340`; `docs/working/research-2026-12-01-review-loop-cap-research.md:175,185-187`

---

## Claim 6: Research doc: "Failure-pattern skip: ... none is a new failure class beyond FP-197's and FP-198's."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers consistency with claim 5's corrected list; does not establish the judgment that the fix commits add no new failure class (that is a classification, read only against eff35199's diff, which corrects prose).

The line now names the same two IDs as the corrected grep line (claim 5). eff35199's diff changes only prose and one test regex (paraphrased — no quote available because the claim is about the absence of any code change across the whole commit; see `git diff --stat b3f0b794 eff35199`).

**Evidence:** `docs/working/research-2026-12-01-review-fix-discipline.md:22-23`; `git diff --stat b3f0b794 eff35199`

---

## Claim 7: Research doc: "Size: 30 added and 12 removed lines outside tests and `docs/` (rubric 8, workflow 12, skill 8, pr-prep 2 added)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:35`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count at 684c34b7 against the merge base 1ef81488; does not establish the count at the reviewed HEAD (37 added, 17 removed outside tests and `docs/`), which the line does not say it gives, and does not establish that the size re-check was recorded for iteration 1 (eff35199's body has no `Size:` line, which `workflows/review-fix-loop.md:61` asks for).

Command: `git diff --numstat 1ef81488 684c34b7 -- . ':!test' ':!docs'`, cwd: the worktree, exit 0, 2026-12-02T02:04Z. Output: `8 9 skills/code-review/SKILL.md`, `8 0 .../rubric.md`, `2 2 workflows/pr-prep.md`, `12 1 workflows/review-fix-loop.md`. That sums to 30 added and 12 removed, and the per-file added counts match. At HEAD the same command gives 12/12, 10/1, 2/2 and 13/2, for 37 added and 17 removed. The output is short, so it is quoted here in full.

**Evidence:** `git diff --numstat` at both commits; `workflows/review-fix-loop.md:61`

---

## Claim 7b: Research doc, Review: "Iteration 1 (loop pass at 684c34b7, full scope): 0 red, 7 amber, 3 green. Fixed: ... and three research-doc lines."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:46`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the counts against the rubric and the research-doc lines eff35199 changed; does not establish anything about the rubric's own header, which still records pass 1.

The rubric holds A1–A7 (7 amber), C1–C3 (3 green) and "No red findings" (`code-review-rubric-...md:13,21-27,35-37`), and its line 5 says "full branch `main...684c34b7` (pass 1, `--loop-pass`...)". Outside the Review section itself, eff35199 changed four research-doc lines, not three: the grep line, the skip line, the size line and the "For the dev cycle" k=3 line (diff hunks at `:22-23`, `:35`, `:50`). Precise version: "four research-doc lines (three findings: A5, A6 and A3's second half)".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5,13,21-37`; `git diff 684c34b7..HEAD -- docs/working/research-2026-12-01-review-fix-discipline.md`

---

## Claim 8a: Research doc, For the dev cycle: "Decision-log row 63's k=3 final pass now supplies a replicated draw for the fact-check only"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that k applies only to Stage 1 (the fact-check); does not establish the count of critic draws (claim 8b).

`docs/decisions/log.md:86` (row 63): "A review-fix loop's final confirming pass runs the fact-check at k=3". Decision 031 says k "only replicated the fact-check stage" (`031-review-loop-tier-and-factcheck-policy.md:142`).

**Evidence:** `docs/decisions/log.md:86`; `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:140-143`

---

## Claim 8b: Research doc, For the dev cycle: "the critics, security included, get one draw over code no fix touched"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:50`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the default critic draw count over untouched code per Step 1; does not establish what happens under a pass-1 short-circuit or Step 1's full-scope fallbacks (both change the count).

`skills/code-review/SKILL.md:131`: "by default, code no fix touches is redrawn only on each loop's first and final passes". Pass 1 runs full-branch scope (`:119-121`, no rubric means full scope) with the critic panel, and the final pass "keeps the full-branch default" (`:127`). So by default the critics get two draws of untouched code, one on each of those passes, each unreplicated. They get one only when pass 1 short-circuits, and even then security still runs on enforcement files (mechanic 7). The point the line is making does hold: critics are never replicated within a pass. Precise version: "the critics get one unreplicated draw per pass, two across the loop by default (first and final)". Medium confidence, because "one draw" might have been meant as "one per pass".

**Evidence:** `skills/code-review/SKILL.md:111-133`; `skills/code-review/SKILL.md:760-767` (mechanic 7)

---

## Claim 9: SKILL.md Stage 1: "Decision 031 argued that resampling across a loop's passes supplies the redundancy k=3 supplies within a pass (1−(1−p)ᴺ ≥ 1−(1−p)³ for N≥3 draws), provided more than one clean pass is required; the exit rule does not require that, so the final pass's k=3 below supplies the replicated fact-check draw."

**Location:** `skills/code-review/SKILL.md:454-457`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the attribution of the argument and its proviso to decision 031, the workflow exit rule's single-pass exit, and row 63 as the source of the final pass's k=3; does not establish that k=1 is still safe without 2-clean (decision 031 `:138-147` says it is not, and the research doc defers that to the owner).

Decision 031 `:130-132`: "across N k=1 passes at 1−(1−p)ᴺ. **These are equal at N=3 and the loop favors k=1 for N≥3** — *provided the defect survives to be re-drawn*, i.e. provided we require more than one clean pass." The workflow's exit, `workflows/review-fix-loop.md:46`: "Exit the loop at the end of any iteration where:". Neither of its two conditions asks for a second clean pass. Row 63 (`log.md:86`) sets the final pass's fact-check to k=3.

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:128-147`; `workflows/review-fix-loop.md:44-51`; `docs/decisions/log.md:86`

---

## Claim 10: SKILL.md mechanic 4: "Ambers gate merge only on the final pass (the [exit conditions](../../workflows/review-fix-loop.md#exit-conditions-iterations-13))"

**Location:** `skills/code-review/SKILL.md:725-727`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the link target and that the exit conditions make every open amber need a disposition (fixed, acknowledged, or an author note) before exit; does not establish that "gate" means "must be zero", which it no longer does under exit condition 2.

The anchor resolves to `### Exit conditions (iterations 1–3)` (`workflows/review-fix-loop.md:44`), and case 5 of the suite checks it (claim 18). Condition 2 (`:49`): "This exit, a `🟡 CONDITIONAL PASS`, needs a filled `Author note` in every open 🟡 row (why it ships open; a `—` cell does not pass)". So an amber without a disposition blocks exit, and the sentence still reads true. Medium confidence, because exit is evaluated "at the end of any iteration" (`:46`), and "only on the final pass" holds only because pr-prep makes the clean, exiting pass the non-`--loop-pass` one (`SKILL.md:126-127`).

**Evidence:** `workflows/review-fix-loop.md:44-51`; `skills/code-review/SKILL.md:126-128,725-731`

---

## Claim 11: SKILL.md mechanic 5: "the amber inventory is complete for the merge decision"

**Location:** `skills/code-review/SKILL.md:728-730`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the terminal pass runs without `--loop-pass`, so the short-circuit (which applies "only when `--loop-pass` was passed", `:691`) cannot drop critics; does not establish the panel's recall.

`SKILL.md:691-693`: "Applies **only** when `--loop-pass` was passed ... Skip this section entirely on a normal (terminal or standalone) run." Dropping "0R+0A" leaves the sentence true.

**Evidence:** `skills/code-review/SKILL.md:691-693,728-733`

---

## Claim 12: SKILL.md mechanic 6: "the pass that creates it copies any marker line, and the `Fact-check runs:` line, from the previous dated file, so both carry forward, unless that file is closed"

**Location:** `skills/code-review/SKILL.md:756-758`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement with rubric.md's paragraphs on the `Fact-check runs:` line and the closed-loop restart; does not establish any checker that enforces the copy (rubric.md `:49-50`: "Nothing checks the count ...").

rubric.md `:39-43`: "a new dated file within the loop copies the line with the `Commit:` stamp ... The line counts one loop, as the marker lines mark one: a pass that starts a new loop, as SKILL.md's Step 1 decides it, writes the line afresh with its own number." That matches "both carry forward, unless that file is closed". The link anchor `#deliverable-2-code-review-rubric` resolves to `## Deliverable 2: Code Review Rubric` (`rubric.md:7`).

**Evidence:** `skills/code-review/references/rubric.md:7,30-50`; `skills/code-review/SKILL.md:749-758`

---

## Claim 13a: rubric.md: "under decision 031's 0R+0A merge standard"

**Location:** `skills/code-review/references/rubric.md:420`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the attribution; does not cover the clause that follows it (claim 13b).

Decision 031 `:12`: "Merge standard is **0R + 0A**".

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:12`

---

## Claim 13b: rubric.md: "a comment fix costs the same as an ack, so it is still fixed"

**Location:** `skills/code-review/references/rubric.md:420-421`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the present-tense "is still fixed" against the workflow's exit rule; does not establish whether loops in practice fix or acknowledge such ambers.

The reasoning depends on 0R+0A, under which an amber has to be closed. The live exit rule lets an amber ship open with an author note (`workflows/review-fix-loop.md:49`, condition 2), so a comment-only 🟡 is not guaranteed to be fixed. The commit's `Notes:` frames the clause as "attributed history, not as an exit rule". The attribution now covers the standard, but the consequence still reads as current behaviour. Precise version: "under decision 031's 0R+0A standard a comment fix cost the same as an ack". Condition 2 already existed on main (`git show main:workflows/review-fix-loop.md`, line 47), so this predates the branch. The edit touched the sentence without fixing the consequence.

**Evidence:** `skills/code-review/references/rubric.md:411-428`; `workflows/review-fix-loop.md:46-49`

---

## Claim 14: rubric.md: "A finding whose only subject is the review-fix loop's own records (its rubric file, research doc, override-log rows or commit messages) is tiered 🟢 Consider ... unless it misstates a verdict or a fact a reader acts on", alongside the immutable-history exception in the same file

**Location:** `skills/code-review/references/rubric.md:434-441`, `:421-428`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the two rules do not contradict each other: the record rule sets a tier, and the exception applies only to a fact-check Incorrect, taking it out of tiering when the artifact cannot be edited; does not establish a stated precedence for a commit-message finding that both keeps its tier and sits in an uneditable commit (neither paragraph says which applies first).

The exception at `:421-424`: "a fact-check Incorrect about a claim in an *already-merged commit message* (or any artifact no new commit can edit) is not a tier at all". The record rule at `:434-436` adds "commit messages" to the record list. Any commit message on a branch is already history that no new commit can edit, so every commit-message finding that keeps its tier and earns Incorrect also falls under the exception. A Mostly-accurate one, like A7, falls under neither rule's text: the exception names only Incorrect, but the status-word table (`:226`, "`Accepted-immutable` | 🟡 | a claim no commit can edit") admits it. Reading the two rules in order (tier, then the exception for an Incorrect) gives a consistent result. That order is inferred, not stated (paraphrased — no quote available because the claim is about a precedence the text leaves out).

**Evidence:** `skills/code-review/references/rubric.md:411-441`; status-word table at `rubric.md` `### Status words`

---

## Claim 15: rubric.md: "a wrong tier, Status cell, count, line a pass reads (the `Commit:` stamp, a marker line, `Fact-check runs:`) ... keeps its mapped tier"

**Location:** `skills/code-review/references/rubric.md:437-439`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that each named line is read by a later pass or gate; does not establish that these are the only such lines (for example, `Loop closed at` is a marker line and is covered by "a marker line").

The `Commit:` stamp is read by Step 1 (`SKILL.md:117`: "The rubric's stamp is its first line, `Commit: <sha>`"). The marker lines are read by mechanic 6 (`SKILL.md:749-751`). `Fact-check runs:` is appended to by each pass and printed by `scripts/build-loop.sh --check`/`--merge` (`rubric.md:38,44-46`).

**Evidence:** `skills/code-review/SKILL.md:111-125,749-758`; `skills/code-review/references/rubric.md:30-50`

---

## Claim 16: Test case 5 name and regex: "restates no clean-pass count or 0R+0A"; `grep -qiE '(2|two)[- ](consecutive[- ])?clean|0R\+0A'`

**Location:** `test/skills/review-fix-discipline.bats:71-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the case passes on HEAD and fails when the literal `0R+0A` is appended to SKILL.md; does not establish that it catches decision 031's spaced spelling `0R + 0A` (the regex has no optional spaces), or `0R+0A` in rubric.md (only SKILL.md is checked).

Positive: run as in claim 18, `ok 5 ...`. Negative probe: copied the four checked files into a fresh scratch tree and appended `Ambers gate merge (0R+0A).` to the copy of SKILL.md. Command: `timeout 120 bats -f 'restates no clean-pass' test/skills/review-fix-discipline.bats`, cwd `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/cfc2/probe`, exit 1, 2026-12-02T02:05:01Z. Output: `not ok 1 ...` with `SKILL.md restates an exit rule: ule 5 still applies. Ambers gate merge (0R+0A).` The probe ran in the foreground under `timeout` and has exited.

**Evidence:** `test/skills/review-fix-discipline.bats:71-82`; `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/cfc2/neg.txt`

---

## Claim 17: (brief's question) No other suite in `test/` pins "0R+0A" in SKILL.md

**Location:** `test/`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the literal and spaced spellings under `test/`; does not cover fixtures outside `test/`.

`rg -n "0R\+0A|0R \+ 0A" test` returns one hit, `test/skills/review-fix-discipline.bats:71`, the case-5 name. Line 79's escaped regex does not match a literal search. `rg "0R\+0A" skills workflows guides global-instructions` returns only `skills/code-review/references/rubric.md:420` (paraphrased — no quote available because the claim is about the absence of matches).

**Evidence:** `rg` over `test/`, `skills/`, `workflows/`, `guides/`, `global-instructions/`

---

## Claim 18: Both touched suites pass at HEAD

**Location:** `test/skills/review-fix-discipline.bats`, `test/skills/code-review-factcheck-replication.bats`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these two suites at eff35199 run directly with bats; does not establish the full test gate or the confined run (`scripts/confine-tests.sh`).

Command: `timeout 300 bats test/skills/review-fix-discipline.bats test/skills/code-review-factcheck-replication.bats`, cwd: the worktree, exit 0, 2026-12-02T02:04:48Z. Output `1..23`, all `ok` (cases 1–5 and 6–23).

**Evidence:** `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/cfc2/bats.txt`

---

## Claim 19: "The cap is **per-branch, not per-session**: the counter belongs to the branch, not to the conversation, and another branch, a split's included, starts at zero."

**Location:** `workflows/review-fix-loop.md:28`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers consistency with the superseding-loop paragraph (`:32`), the early split trigger (`:55`), the size re-check (`:63`), the cap gate's `split` and `escalate` (`:83,86`), pr-prep 3e (`pr-prep.md:277`) and `parallel-worktrees.md:58`; does not cover the sibling wording that still calls the counter the loop's (claim 20), or a cap-gate `split` that repurposes the current branch as the integration branch (under this rule it keeps its past-cap count, and no text says what happens to that branch's loop).

Early split, `:55`: "It moves to its own branch and loop with a fresh counter". Size re-check, `:63`: "the unit that stays on this branch keeps this loop's iteration counter, so a split never resets the cap". Cap gate `split`, `:86`: "open per-piece branches, and start a new loop (with a fresh counter) on each piece". `escalate`, `:83`: "a new `Iteration 4 of N` header must reflect the revised bound". pr-prep 3e defers to "[review-fix-loop.md § Hard cap]". `parallel-worktrees.md:58`: "each has its own iteration counter" (one per item branch). None of these contradicts a per-branch counter. The superseding-loop paragraph (`:32`) is about carrying rows forward and says nothing about the counter.

**Evidence:** `workflows/review-fix-loop.md:24-97`; `workflows/pr-prep.md:277`; `workflows/parallel-worktrees.md:58`

---

## Claim 20: (brief's question) No other text in workflows/ or skills/ still calls the counter per-loop

**Location:** `workflows/review-fix-loop.md:55`, `:63`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers an `rg` over workflows/, skills/, guides/, global-instructions/, AGENTS.md and CLAUDE.md for `per-loop|per loop|loop instance|loop's counter|fresh counter|counter`; does not cover the "once per loop" short-circuit bound (`SKILL.md:696,749`), which is about the marker, not the iteration counter.

No text says "per-loop" or "loop instance" any more. Two sentences still give the counter to the loop: `:55` "the rest continues toward exit on this loop's counter", and `:63` "keeps this loop's iteration counter". Read with `:30`, which says a re-dispatched loop continues the branch's count, they mean the same thing, so this is wording residue rather than a contradiction. Precise version: "the branch's counter".

**Evidence:** `workflows/review-fix-loop.md:28-30,55,63`; `rg` output as scoped

---

## Claim 21: "continues the branch's count, reconciled against the branch's review artifacts (closed rubrics included) as the [per-iteration header](#per-iteration-header) says"

**Location:** `workflows/review-fix-loop.md:30`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the anchor and what the header section says; does not establish how a count is read from a closed rubric (the rubric records no iteration number; the closest records are the `Fact-check runs:` line, which restarts after `Loop closed at`, and commit subjects like b3f0b794's "(iteration 1 of 3)").

The anchor resolves to `### Per-iteration header` (`:34`). The header section says to reconcile only when unsure, and does not mention closed rubrics. Its text at `:42`: "if you cannot produce the header (e.g., because you are uncertain which iteration you are in), stop and reconcile against the prior review artifacts before continuing." The cited section supports "reconciled against the review artifacts". The "closed rubrics included" qualifier and the always-reconcile reading are new in `:30`, not something the header says.

**Evidence:** `workflows/review-fix-loop.md:30,34-42`; `skills/code-review/references/rubric.md:39-43`

---

## Claim 22: b3f0b794 message: "Loop pass at 684c34b7: fact-check k=1, security, api-consistency; performance skipped (no evidence in domain). 0 red, 7 amber, 3 green."

**Location:** commit b3f0b794 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the rubric b3f0b794 committed; does not re-verify the pass-1 reports.

Rubric line 1, `Commit: 684c34b7`. Line 7 lists fact-check k=1, security and api-consistency. Line 67: "performance-reviewer | No corroborating evidence in domain". The tables hold 0 red, 7 amber and 3 green.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:1-7,13,21-37,67`

---

## Claim 23: eff35199 message bullets A1–A6, C1–C3 (the counter belongs to the branch; the short-circuit links the exit conditions and the pin bans 0R+0A; the k=1 rationale states 031's proviso and the final pass's k=3; the record list adds commit messages and lines a pass reads; the failure-pattern and size lines are corrected; the counter is reconciled against artifacts; mechanic 6 says both lines carry forward)

**Location:** commit eff35199 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each bullet describes a change present in eff35199; does not establish that every change is fully correct (see claims 8b, 13b, 20, 21 for the residue).

Each bullet matches a hunk in `git diff b3f0b794 eff35199`: `review-fix-loop.md:28,30` (A1, C2); `SKILL.md:727,730` and the bats `:71,79-80` (A2); `SKILL.md:456-457` (A3); `rubric.md:435,438` (A4, C1); research doc `:22,35` (A5, A6); `SKILL.md:757` (C3). Paraphrased — no quote available because the bullets span seven files and each hunk is quoted under its own claim above.

**Evidence:** `git diff b3f0b794 eff35199`

---

## Claim 24a: eff35199 message: "A7 (a commit message) is Accepted-immutable, override-log row added."

**Location:** commit eff35199 message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the row was added and the status set; does not repeat claim 4's format analysis.

The row exists (`override-log.md:1035`), and A7's Status reads `Accepted-immutable`. The row does not follow the machine-row format, because it has no `[auto: code-review]` prefix (claim 4). Precise version: add the prefix.

**Evidence:** `docs/reviews/override-log.md:1035`; `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:27`

---

## Claim 24b: eff35199 message, Notes: "rubric.md's rationale line keeps 'decision 031's 0R+0A merge standard' as attributed history, not as an exit rule."

**Location:** commit eff35199 message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the attribution and the clause after it; does not establish that a reader would take it as an exit rule.

The attribution is added (claim 13a), but the same sentence goes on in the present tense, "so it is still fixed" (claim 13b). That consequence follows only under 0R+0A, so the sentence is not purely history.

**Evidence:** `skills/code-review/references/rubric.md:420-421`

---

## Claims Requiring Attention

### Incorrect
- **Claim 4** (`docs/reviews/override-log.md:1035`): the `Accepted-immutable` row's Reason cell lacks the required `[auto: code-review]` prefix (override-log.md reference `:29-30`), so it reads as a human override. Its Original-verdict value is also outside the schema (precedent: row 1017).
- **Claim 8b** (`docs/working/research-2026-12-01-review-fix-discipline.md:50`): the line says critics get "one draw" over untouched code. Per `SKILL.md:131` they get two by default, on the first and final passes, each unreplicated.

### Mostly Accurate
- **Claim 2a** (rubric A7 author note): no rule says in those words that "the loop may not rewrite its branch". The nearest is the global approval rule for force-push and `git reset --hard`.
- **Claim 7b** (research doc Review): eff35199 changed four research-doc lines, not three.
- **Claim 13b** (`rubric.md:420-421`): "so it is still fixed" is present tense; the live exit condition 2 lets an amber ship with an author note.
- **Claim 20** (`review-fix-loop.md:55,63`): "this loop's counter" and "this loop's iteration counter" still give the counter to the loop.
- **Claim 21** (`review-fix-loop.md:30`): the per-iteration header says to reconcile against artifacts only when unsure, and says nothing of closed rubrics.
- **Claim 24a** (eff35199 message): the row was added but not in machine-row format.
- **Claim 24b** (eff35199 Notes): the line is not purely attributed history (see 13b).

### Other observations (not claims)
- eff35199's body has no `Size:` line, which `workflows/review-fix-loop.md:61` asks for after each iteration's fixes. At HEAD: 37 added and 17 removed outside tests and `docs/`.
- Case 5's ban does not match decision 031's spaced spelling `0R + 0A`.

---

## Goal-Alignment Note

The pass-1 fixes serve the PR's goal of one exit rule. SKILL.md no longer names `0R+0A` or a clean-pass count, the pin enforces that, and the counter rule is per branch throughout, apart from two "this loop's counter" phrasings. The remaining drift is in the loop's own records: the override-log row's format, the research doc's critic-draw count, and the 0R+0A consequence clause. No executable or gate behaviour is wrong.
