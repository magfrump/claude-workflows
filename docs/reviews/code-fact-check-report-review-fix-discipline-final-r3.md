Commit: d9d796c5
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-01-review-fix-discipline (claude-workflows, branch `feat/review-fix-discipline`)
**Scope:** full branch `git diff main...HEAD` (main 1ef81488, HEAD d9d796c5; delivery mode self-read) plus the messages of 684c34b7, b3f0b794, eff35199, d9d796c5; replicate 3 of the final confirming pass (k=3)
**Checked:** 2026-12-01 (executions at 2026-12-02T02:18Z-02:21Z UTC)
**Total claims checked:** 43
**Summary:** 30 verified, 10 mostly accurate, 3 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 6 entries). The ones closest to this branch are counts in commit messages and research docs (the "All 85 tests" and "mode1-equiv 33" entries). Every count claim below was recomputed by execution, and none repeats those patterns.

Execution-log caveat: this run may edit no file except this report, so the captured outputs are in the session scratchpad and not under `docs/reviews/execution-logs/`: `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcr3/{bats.txt,old-bats.txt,mut-bats.txt,confine.txt,lint.txt}`. Every executed command ran with cwd `/workspace/.worktrees/wt-2026-12-01-review-fix-discipline`, except the 1ef81488 and mutation reproductions, which ran in the scratch copy `.../scratchpad/fcr3/old`.

---

## Claim 1: "Commit: eff35199" / "Fact-check runs: 1, 1" (rubric header lines)

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:1-2`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two lines' position, grammar and values against rubric.md's format paragraphs and the two passes recorded. It does not establish that the count matches the agents each pass actually started, which nothing checks (rubric.md says so).
**Legibility-target:** for-orchestrator-synthesis

rubric.md requires `Commit:` as the file's first line, "each pass rewrites it to the HEAD that pass reviewed" (`skills/code-review/references/rubric.md:20-21`). The `Fact-check runs:` line comes next: "one number for each review pass made so far … whole numbers from 0 to 99 … separated by a comma and one space, and nothing else on the line" (`skills/code-review/references/rubric.md:30-38`). Pass 2 reviewed `684c34b7..eff35199`, and the rubric's Scope line records it: "pass 2 `684c34b7..eff35199` (both `--loop-pass` …)". So `eff35199` is the right stamp, and `1, 1` is right for two k=1 loop passes. There are no marker lines, which fits: no pass short-circuited.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:1-5`, `skills/code-review/references/rubric.md:14-44`

---

## Claim 2: "Status: 🟡 CONDITIONAL PASS — 6 amber item(s) awaiting resolution or justification (raised by pass 2)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line against the rubric's own Status cells at d9d796c5. It does not establish whether the confirming pass will rewrite the line, or which status that pass will assign.
**Legibility-target:** for-author

The line was true when pass 2 wrote it. The same commit (d9d796c5) then set all six pass-2 ambers to fixed: A8 to A13 each read `Fixed in the pass-2 fix commit` (`…rubric…md:42-47`), and A7 reads `Accepted-immutable`. At HEAD no amber row is open, but the status line still says six are awaiting resolution. Under the branch's own record tier this is a misstated verdict, so it keeps its mapped tier and is not demoted to 🟢.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`, `:35-47`

---

## Claim 3a: Status cells "Fixed in eff35199" (A1-A6, C1-C3)

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:35-40,56-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether `git show eff35199` makes each named fix. It does not establish that each fix was complete, and the re-fires A9 and C4 show two were not.
**Legibility-target:** for-orchestrator-synthesis

eff35199 makes the following changes:
- the per-loop paragraph becomes "The cap is **per-branch, not per-session**" (A1);
- mechanics 4 and 5 link the exit conditions in place of "0R+0A" (A2);
- Stage 1 adds "provided more than one clean pass is required" (A3);
- the record list adds "or commit messages" (A4);
- the research doc's FP grep line and size line change (A5, A6);
- the A7 override-log row is added;
- the record tier adds "line a pass reads" (C1);
- the carry rule adds "reconciled against the branch's review artifacts" (C2);
- mechanic 6 now ends "so both carry forward" (C3).

(paraphrased — no quote available because these are nine hunks of one commit; the diff was read in full with `git show eff35199`.)

**Evidence:** `git show eff35199` (workflows/review-fix-loop.md, skills/code-review/SKILL.md, skills/code-review/references/rubric.md, test/skills/review-fix-discipline.bats, docs/working/research-2026-12-01-review-fix-discipline.md, docs/reviews/override-log.md)

---

## Claim 3b: Status cells "Fixed in the pass-2 fix commit" (A8-A13, C4, C6, C7) and C8's "Fixed: the pass-2 fix commit carries `Size:` lines"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:42-47,59-63`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether d9d796c5 makes each fix, and whether the cell meets the status-word rule. It does not establish anything about C5, which stays open.
**Legibility-target:** for-author

d9d796c5 makes every named fix:
- the override-log row gets `[auto: code-review]` (A8);
- the research doc now says "are never replicated within a pass" (A9);
- rubric.md drops "so it is still fixed" (A10);
- both split paragraphs say "this branch's counter" (A11);
- the carry rule drops "as the per-iteration header says" (A12);
- the research doc says "four research-doc lines" (A13);
- the record tier says "line a script or a later pass parses" (C4);
- Stage 1 keeps one k=3 sentence (C6);
- the pin uses `0R ?\+ ?0A` (C7);
- the commit body has `Size:` lines (C8).

(paraphrased — no quote available because these are ten hunks of `git show d9d796c5`.)

The imprecision: rubric.md's status-words table says a `Fixed` cell "must carry … the fixing commit, once known" (`skills/code-review/references/rubric.md:223`). These cells say "the pass-2 fix commit" and not `d9d796c5`. A cell cannot name the commit that writes it, so the sha can only be added by a later edit.

**Evidence:** `git show d9d796c5`, `skills/code-review/references/rubric.md:213-234`

---

## Claim 4: "Delivery mode was self-read although the diff alone (about 28 KB) was inside the 25k-token budget"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the byte size of each pass's diff. It does not establish the token count of the shared block, which also includes enclosing-file context.
**Legibility-target:** for-author

Command, run at 2026-12-02T02:20Z with exit 0: `git diff main...684c34b7 | wc -c` gives `27160`, and `git diff 684c34b7..eff35199 | wc -c` gives `104711`. Pass 1's diff is about 27 KB, which supports the sentence. The sentence sits in a Scope line that covers both passes, though, and pass 2's range diff is about 105 KB because it includes pass 1's review artifacts. At roughly 4 bytes per token, that diff alone is over the 25k-token budget. The claim holds for pass 1 only. This is a record finding, and nothing acts on the number, so the record tier puts it at 🟢.

**Evidence:** command outputs quoted above (re-runnable; the output is two integers)

---

## Claim 5: Confirmed Good: "all 5 cases fail on the four files at 1ef81488; case 5 fails when a clean-pass count is appended" and "No instruction file states a clean-pass count after the branch"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:79-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pin's failure on the pre-branch files, its failure on two appended exit-rule restatements, and an `rg` over the instruction directories. It does not establish that the pin catches paraphrases outside its regex, such as "two passes in a row clean".
**Legibility-target:** for-orchestrator-synthesis

Reproduced in a scratch copy at 2026-12-02T02:19Z:
- With the four files from `git show 1ef81488:<path>` and the HEAD bats file, `bats` exited 1 and all five cases reported `not ok` (`old-bats.txt`).
- With the HEAD files plus an appended "The loop requires 2 consecutive clean passes.", the run exited 1 with only `not ok 5` (`mut-bats.txt`).
- With "merge at 0R + 0A." appended instead, only case 5 failed.
- `rg -n -i '(2|two)[- ](consecutive[- ])?clean|0R ?\+ ?0A' workflows skills guides global-instructions AGENTS.md CLAUDE.md` printed nothing.

**Evidence:** `.../scratchpad/fcr3/old-bats.txt`, `.../scratchpad/fcr3/mut-bats.txt`, `test/skills/review-fix-discipline.bats:70-82`

---

## Claim 6: The branch's override-log row (Accepted-immutable, 684c34b7's message) follows the capture format

**Location:** `docs/reviews/override-log.md:1035`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row's columns and values and its position, against `skills/code-review/references/override-log.md` § Capture format and the log's own entry comment. It does not establish how Step 3.5 matching treats a row whose Original verdict differs from the verdict the finding actually got.
**Legibility-target:** for-author

What matches the format:
- the row has the six columns;
- `PR ref` names the branch;
- the Reason starts `[auto: code-review] commit 684c34b7's message, which no new commit can edit`, as `override-log.md:29-31` requires ("the `Reason` cell starts with `[auto: code-review]`").

Two departures:
- **Original verdict.** The column reads `Fact-check Incorrect`. That is the only Original verdict the schema allows for an Accepted-immutable row (`override-log.md:20`: "for an `Accepted-immutable` row only — `Fact-check Incorrect`"). But the finding was Mostly accurate, and the Reason says so: "(the verdict was Mostly accurate)". Both the immutable-history exception (`rubric.md:421-423`) and the reference (`override-log.md:24-25`) cover a fact-check **Incorrect** only, so this row stretches the exception to a 🟡 Mostly-accurate finding. The schema has no value that fits.
- **Position.** The log's entry comment says "Add new entries at the top so the most recent decisions are easiest to scan" (`docs/reviews/override-log.md:72-73`), and the reference says rows are "reverse-chronological (most recent at the top)" (`override-log.md:37`). The row is appended at the bottom, line 1035 of the table, as the 2026-12-01 row before it was. This is existing practice, not this branch's invention.

**Evidence:** `docs/reviews/override-log.md:72-79,1035`, `skills/code-review/references/override-log.md:15-37`, `skills/code-review/references/rubric.md:421-430`

---

## Claim 7: Sources read: "76 of 97 re-review red and amber rows in the loop's own fixes and records; a narrowing fix chain in all five loops; the skill and the workflow disagree on the exit rule; a re-dispatched loop restarted its counter"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cap research doc's own statements. It does not re-derive that doc's per-row classification.
**Legibility-target:** for-orchestrator-synthesis

The cap doc supports each part:
- "**P1**: about 78% of re-review findings are in the loop's own fixes and records (F plus L, 76 of 97)" (`docs/working/research-2026-12-01-review-loop-cap-research.md:198`);
- "All five loops had a chain of fixes that narrowed instead of removing a cause" (`:344`);
- "**P5**: the skill's 2-clean statement and the workflow's exit conditions disagree" (`:202`);
- "The every-pass unit also shows the counter leaking" (`:149`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:13-25,104-110,149,198-202,342-344`

---

## Claim 8: Findings: SKILL.md said "requires **2 consecutive clean passes**" (Stage 1), "the first of 2-clean's two clean passes" (Step 1), "paired with the 2-consecutive-clean rule" (Important Reminders); the workflow never had that rule; the cap section said per loop and was silent on a re-dispatch

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:16-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three quoted SKILL.md phrases, the workflow's text at main, and the old pin. It does not establish that no other file stated 2-clean at main.
**Legibility-target:** for-orchestrator-synthesis

The branch diff's removed lines carry all three SKILL.md phrases: "(which requires **2 consecutive clean passes** before merge)", "including the first of 2-clean's two clean passes", and "(paired with the 2-consecutive-clean rule)". At main, the workflow's only "clean" lines are prose ("converged cleanly") and exit condition 1, "No Must Fix items remain and every Must Address item is resolved or acknowledged" (`git show main:workflows/review-fix-loop.md`, line 46). Its cap paragraph read "The cap is **per-loop, not per-session** … resets the count to zero" (line 28 at 1ef81488). The old pin grepped `'2 consecutive clean passes|2-consecutive-clean'` (removed line in `test/skills/code-review-factcheck-replication.bats`).

**Evidence:** `git diff main...HEAD -- skills/code-review/SKILL.md test/skills/code-review-factcheck-replication.bats`, `git show main:workflows/review-fix-loop.md`

---

## Claim 9: "Failure-pattern grep: FP-197, FP-198 (grep of `docs/failure-patterns.md` for `first-fix`; both are a first fix that narrowed …). The cap research doc's grep also lists FP-199 to FP-201"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's result and the two entries' content. It does not establish that no other library entry is relevant under a different search term.
**Legibility-target:** for-orchestrator-synthesis

`grep -n 'first-fix' docs/failure-patterns.md` (exit 0, 2026-12-02T02:19Z) returns exactly two lines:
- `339: - **FP-197** … a-first-fix-that-only-narrowed-the-shape …`
- `340: - **FP-198** … the-first-fix-covered-only-lines-starting-with-the-header-marker …`

The cap doc's line `:175` reads "Failure-pattern grep: FP-197, FP-198, FP-199, FP-200, FP-201". The line also has the form `scripts/build-loop.sh:1601` checks for: `fp_has "Failure-pattern grep:"`.

**Evidence:** `docs/failure-patterns.md:339-343`, `docs/working/research-2026-12-01-review-loop-cap-research.md:175-187`, `scripts/build-loop.sh:1601-1602` (output quoted inline; the two lines are the whole output)

---

## Claim 10: "Failure-pattern skip: any fix commits on this branch correct this unit's own prose after review; none is a new failure class beyond FP-197's and FP-198's."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the line's gate-readable form and the fact that the branch's two `fix(` commits touch only prose, the pin and the review records. It does not establish the judgment that no fix-commit defect is a new failure class.
**Legibility-target:** for-orchestrator-synthesis

The two `fix(` commits are eff35199 and d9d796c5. Their `--stat` lists only `.md` files and `test/skills/review-fix-discipline.bats`. The gate's skip test is `fp_has "Failure-pattern skip:"` (`scripts/build-loop.sh:1640`), and line 23 starts with that text. The re-fires this loop logged (A9 re-firing A3, C4 re-firing C1) are narrowed first fixes, the same shape as FP-197 and FP-198, so the "no new class" judgment is plausible.

**Evidence:** `git show --stat eff35199 d9d796c5`, `scripts/build-loop.sh:1640-1645`

---

## Claim 11: "A `Loop closed at` line starts a new loop for Step 1's review range and the short-circuit marker. The counter rule says that line does not reset the iteration counter, so the two do not read as contradicting."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:24`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Step 1, mechanic 6, rubric.md's `Fact-check runs:` paragraph and the carry rule. It does not establish how a reader reconciles a restarted `Fact-check runs:` line with the carried counter beyond "reconciled against the branch's review artifacts".
**Legibility-target:** for-orchestrator-synthesis

The sources agree:
- Step 1: "If that file carries a `Loop closed at <sha>` line … this pass starts a new one: use full-branch scope, treat the file as having no short-circuit marker" (`skills/code-review/SKILL.md:120-123`).
- Carry rule: "(a `Loop closed at` line resets the review range, not this counter)" (`workflows/review-fix-loop.md:30`).
- rubric.md: "a pass that starts a new loop … writes the line afresh with its own number" (`skills/code-review/references/rubric.md:41-42`).

Range, marker and run-count line reset; the iteration counter does not. Nothing contradicts.

**Evidence:** `skills/code-review/SKILL.md:111-133,749-757`, `workflows/review-fix-loop.md:28-30`, `skills/code-review/references/rubric.md:30-44`

---

## Claim 12: "Counter carry: the brief fixes it (carries across dispatches on one branch). Only a split's new branch starts fresh, matching the existing split rules."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:30`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the design note against the workflow text at HEAD. It does not establish any defect in the workflow itself.
**Legibility-target:** for-author

The note repeats the workflow sentence that pass 1's A1 flagged and eff35199 removed (`-… Only a split's new branch starts a fresh counter.`). The workflow now reads "another branch, a split's included, starts at zero" (`workflows/review-fix-loop.md:28`). Read alone, "Only a split's new branch starts fresh" still implies an unrelated branch does not start fresh, which A1 judged a contradiction. This is a record line that no reader acts on, so the record tier puts it at 🟢.

**Evidence:** `workflows/review-fix-loop.md:28`, `git show eff35199 -- workflows/review-fix-loop.md`

---

## Claim 13: "Record-finding tier: … The tell is 'what would a reader do differently': a wrong tier, Status cell, count, or claim about the code or a fix keeps its tier."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:31`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the design note's summary of the tell against rubric.md at HEAD. It does not establish placement, which is correct: the paragraph sits in Unified Severity Mapping right after the subject-scoped red.
**Legibility-target:** for-author

rubric.md's tell now also keeps the tier of a "line a script or a later pass parses (the `Commit:` stamp, a commit trailer, a `Failure-pattern` line)" (`skills/code-review/references/rubric.md:437-438`). That class was added by eff35199 and d9d796c5 (C1, C4). The design note's list leaves it out. Placement is right: `### Unified Severity Mapping` (`rubric.md:375`) contains the paragraph at `:433`, right after "Fact-check red is scoped by subject" (`:413`).

**Evidence:** `skills/code-review/references/rubric.md:375,413-440`

---

## Claim 14a: "Size: 30 added and 12 removed lines outside tests and `docs/` (rubric 8, workflow 12, skill 8, pr-prep 2 added)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:35`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at 684c34b7 and at HEAD. It does not establish which commit the author meant, since the line names none.
**Legibility-target:** for-author

`git diff --numstat main...684c34b7 -- ':(top)' ':(top,exclude)docs/'` (exit 0, 2026-12-02T02:20Z) shows the per-file added and removed lines below. Counts outside the tests match the line exactly: 30 added and 12 removed.

| File | Added | Removed |
|---|---|---|
| SKILL.md | 8 | 9 |
| rubric.md | 8 | 0 |
| pr-prep.md | 2 | 2 |
| review-fix-loop.md | 12 | 1 |

The same command at HEAD gives these counts, 38 added and 20 removed:

| File | Added | Removed |
|---|---|---|
| SKILL.md | 11 | 12 |
| rubric.md | 10 | 2 |
| pr-prep.md | 2 | 2 |
| review-fix-loop.md | 15 | 4 |

eff35199 edited this line (A6) and left the numbers at the first commit's values. The research doc's "Task status: implementation complete" frames it as describing the branch. The line is a count, so the record tier's carve-out keeps it at its mapped tier.

**Evidence:** numstat outputs reproduced in the tables above; recompute with the command shown

---

## Claim 14b: "Always-loaded context does not change: these files load on demand."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:35`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the fact that no changed file is a CLAUDE.md, AGENTS.md or global-instructions file. It does not establish runtime loading by harnesses outside this repo.
**Legibility-target:** for-orchestrator-synthesis

The changed non-docs files are `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md` and two bats files (numstat above). The repo CLAUDE.md says "Never import another file into this one" (`CLAUDE.md:3`), so none of these files is imported into always-loaded context.

**Evidence:** `CLAUDE.md:3`, `git diff --name-only main...HEAD`

---

## Claim 15: "`test/skills/review-fix-discipline.bats` (new, 5 cases) pins … Run against the four files at 1ef81488, all five cases fail; with a clean-pass count appended to the new skill, case 5 fails."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case count, what each case pins, and both reproductions. It does not establish that the pins cover the two riders (they do not, as A7 settled), and the line does not claim they do.
**Legibility-target:** for-orchestrator-synthesis

The file has five `@test` blocks: fix-discipline section, pr-prep link, record tier, counter carry and past-cap, exit-rule link plus ban (`test/skills/review-fix-discipline.bats:31-82`). Both reproductions are in Claim 5. Since d9d796c5, case 5 also bans `0R ?\+ ?0A`, which the line does not mention (an omission, not an error).

**Evidence:** `test/skills/review-fix-discipline.bats:31-82`, `.../scratchpad/fcr3/old-bats.txt`, `.../scratchpad/fcr3/mut-bats.txt`

---

## Claim 16: "`scripts/confine-tests.sh --probe` exit 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the touched suites ran with `scripts/run-tests.sh` plus `scripts/hermeticity-lint --root .` (pass)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe's exit code and first line in this sandbox, and the lint passing at HEAD. It does not establish the probe's result on the author's host.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 scripts/confine-tests.sh --probe` (2026-12-02T02:20Z) exited 3. Its first line is `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` `timeout 120 scripts/hermeticity-lint --root .` exited 0 with `hermeticity-lint: 159 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `.../scratchpad/fcr3/confine.txt`, `.../scratchpad/fcr3/lint.txt`

---

## Claim 17a: Review section: "Iteration 1 … 0 red, 7 amber, 3 green … four research-doc lines … One amber … Accepted-immutable"; "Iteration 2 … 0 red, 6 amber, 5 green … Two re-fired … The rubric's subject-scoped red lost its 'so it is still fixed' clause"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:46-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and named fixes against the rubric rows and the commits. It does not cover the "all in the fixes or the loop's records" clause, which is Claim 17b.
**Legibility-target:** for-orchestrator-synthesis

The counts check out:
- The rubric's amber table has A1 to A7 from pass 1 and A8 to A13 from pass 2. Its green table has C1 to C3 from pass 1 and C4 to C8 from pass 2. Neither pass found a red ("No red findings.").
- eff35199 changed four existing research-doc lines: FP grep, FP skip, Size, and the "For the dev cycle" k=3 bullet.
- The rubric's Scope line names the two re-fires: "A9 re-fires A3's research-doc sentence and C4 re-fires C1".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7,13,35-63`, `git show eff35199 -- docs/working/`

---

## Claim 17b: "0 red, 6 amber, 5 green, all in the fixes or the loop's records"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:47`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each pass-2 row's subject. It does not establish how the cap doc's F, L and P classes would code A11.
**Legibility-target:** for-author

A11's subject is "this loop's counter" in the early split trigger and the size re-check. Those sentences were unchanged from main until d9d796c5 fixed them (`git show eff35199 -- workflows/review-fix-loop.md` touches only lines 28-30). A11 is therefore older text that the A1 fix made inconsistent, not a line a fix wrote or a record. The other ten rows are in fix-written lines or records.

**Evidence:** `git show eff35199 -- workflows/review-fix-loop.md`, `git show d9d796c5 -- workflows/review-fix-loop.md`

---

## Claim 18: "Decision 031's fourth revisit trigger fired again (the fix-drift check misses what the next pass finds: ten of ten runs, per the cap research doc's finding 5)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the trigger's identity and the cap doc's count. It does not re-derive the ten runs.
**Legibility-target:** for-orchestrator-synthesis

Decision 031's fourth revisit trigger reads "`if the fix-drift lite-check misses a fix-introduced defect that a full pass then catches`" (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md:214`). The cap doc's finding 5 says "Ten runs were followed by a review pass. Each time, that pass found F rows in the checked range that the check had not reported" (`docs/working/research-2026-12-01-review-loop-cap-research.md:137`), and adds "That trigger has fired again" (`:143`).

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:209-218`, `docs/working/research-2026-12-01-review-loop-cap-research.md:133-143`

---

## Claim 19: "Decision 031 C2 paired k=1 with 2-clean ('2-clean is what makes k=1 safe'). The workflow never adopted 2-clean, and after this unit no instruction states it. Decision-log row 63's k=3 final pass now supplies a replicated draw for the fact-check only; the critics, security included, are never replicated within a pass."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote from decision 031, the row-63 scope, and Stage 2's single dispatch per critic. It does not establish that every critic dispatch mode, chain mode included, is single-draw beyond reading Stage 2's dispatch section.
**Legibility-target:** for-orchestrator-synthesis

The sources support each part:
- Decision 031 says "So the pairing is not belt-and-suspenders: **2-clean is what makes k=1 safe**" (`031…md:142-143`).
- Row 63 says "**A review-fix loop's final confirming pass runs the fact-check at k=3**" (`docs/decisions/log.md:86`), so the replication is the fact-check's only.
- The `rg` in Claim 5 found no clean-pass count in any instruction file.
- Stage 2 dispatches one agent per critic (paraphrased — no quote available because Stage 2's dispatch rules span `skills/code-review/SKILL.md:881-966`, and no replication step appears there).

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:138-147`, `docs/decisions/log.md:86`, `skills/code-review/SKILL.md:881-966`

---

## Claim 20: "Falsifier for the unit (from the cap research doc): the share … against 78%; at or above 70% means the discipline did not take."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cap doc. It does not establish whether the falsifier is measurable.
**Legibility-target:** for-orchestrator-synthesis

The cap doc says: "If the F plus L share of re-review rows stays at or above 70% over the next five loops, the discipline did not take" (`docs/working/research-2026-12-01-review-loop-cap-research.md:308`), and "against this doc's 78%" (`:355`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:198,308,355`

---

## Claim 21: "Every earlier pass in the loop takes the delta range."

**Location:** `skills/code-review/SKILL.md:128-129`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the edited sentence against its own paragraph (the whole "Loop-pass default range" paragraph, `:111-136`, was read). It does not establish any change in behavior, because the branch only removed a clause from this sentence.
**Legibility-target:** for-author

The same paragraph sends a loop's first pass to full scope: "If there is no such file … use full-branch scope" and, after `Loop closed at`, "use full-branch scope" (`skills/code-review/SKILL.md:119-123`). Stage 1 also says untouched code "is drawn only on the loop's first and final passes" (`:459-460`). The precise version is: every earlier pass after the first takes the delta range. The branch edited this sentence, removing "including the first of 2-clean's two clean passes", but kept the overstatement, which was already there at main.

**Evidence:** `skills/code-review/SKILL.md:111-136,459-460`

---

## Claim 22: "Cost to recall: by default, code no fix touches is redrawn only on each loop's first and final passes, which weakens decision 031's N≥3 resampling argument for k=1 on that code; the mitigation is that the final confirming pass reviews the full branch at k=3 (decision log 63, Q-087 [2])."

**Location:** `skills/code-review/SKILL.md:131-133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with row 63 and with the edited Stage 1 paragraph. It does not establish the recall cost numerically.
**Legibility-target:** for-orchestrator-synthesis

Row 63 says "so by default code no fix touched is drawn only on the loop's first and final passes, which weakens 031's N≥3 across-pass resampling argument for that code. k=3 on the final pass restores within-pass redundancy there" (`docs/decisions/log.md:86`). The Stage 1 edit leaves this sentence intact and consistent: Stage 1 now adds that the argument's proviso does not hold, which strengthens "weakens" and does not contradict it.

**Evidence:** `docs/decisions/log.md:86`, `skills/code-review/SKILL.md:448-461`

---

## Claim 23: Stage 1 "Replication is loop-aware": the exit-rule link; "Decision 031 argued that resampling across a loop's passes supplies the redundancy k=3 supplies within a pass (1−(1−p)ᴺ ≥ 1−(1−p)³ for N≥3 draws), provided more than one clean pass is required, which the exit rule does not"; "the final pass's k=3 restores the within-pass redundancy on that code (decision log 63, Q-087 [2], amending decision 031's k=1 for that pass)"

**Location:** `skills/code-review/SKILL.md:448-461`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paragraph (read whole, `:448-461`), decision 031's argument and proviso, row 63, the anchor, and the workflow's exit conditions. It does not establish whether decision 031's 2-clean scoping (default only for behavior/security/contract branches) still binds, which is the owner's question in research-doc line 52.
**Legibility-target:** for-orchestrator-synthesis

The sources match:
- Decision 031: "**These are equal at N=3 and the loop favors k=1 for N≥3** — *provided the defect survives to be re-drawn*, i.e. provided we require more than one clean pass" (`031…md:130-132`).
- The exit conditions require no clean-pass count: "Exit the loop at the end of any iteration where: 1. **Clean convergence.** No Must Fix items remain …" (`workflows/review-fix-loop.md:46-48`).
- Row 63 "Amends 031 C2, which priced both clean passes at k=1" (`docs/decisions/log.md:86`), so "amending decision 031's k=1 for that pass" is accurate.
- The anchor `#exit-conditions-iterations-13` resolves to `### Exit conditions (iterations 1–3)` (`workflows/review-fix-loop.md:44`), which bats case 5 also checks.
- The paragraph states the final pass's k=3 once (C6 fixed).

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:128-147`, `docs/decisions/log.md:86`, `workflows/review-fix-loop.md:44-51`

---

## Claim 24: Mechanics 4-5: "Ambers gate merge only on the final pass (the exit conditions)"; "the amber inventory is complete for the merge decision"

**Location:** `skills/code-review/SKILL.md:724-731`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both mechanics after the edits (mechanics 1-7 and the bound paragraph read, `:702-768`) and the link target. It does not establish what "gate" means under exit condition 2, which lets ambers ship with author notes. The link defers that to the workflow.
**Legibility-target:** for-orchestrator-synthesis

Mechanic 4 now links "(the [exit conditions](../../workflows/review-fix-loop.md#exit-conditions-iterations-13))" and mechanic 5 reads "complete for the merge decision". Neither "0R+0A" nor a clean count remains (Claim 5's `rg`). Exit condition 2 needs "a filled `Author note` in every open 🟡 row" (`workflows/review-fix-loop.md:49`), so ambers do gate merge through the exit conditions.

**Evidence:** `skills/code-review/SKILL.md:702-768`, `workflows/review-fix-loop.md:46-49`

---

## Claim 25: Mechanic 6: "the pass that creates it copies any marker line, and the `Fact-check runs:` line, from the previous dated file, so both carry forward, unless that file is closed (`Loop closed at`), which starts a new loop per Step 1."

**Location:** `skills/code-review/SKILL.md:749-757`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with rubric.md's two paragraphs on new dated files. It does not establish any script enforcing the copy.
**Legibility-target:** for-orchestrator-synthesis

rubric.md says "a new dated file within the loop copies the line with the `Commit:` stamp" and "a pass that starts a new loop … writes the line afresh" (`skills/code-review/references/rubric.md:39-42`). It also says "the new file copies the `Commit:` stamp and any marker line from the previous one" (`:17`). The link anchor `#deliverable-2-code-review-rubric` resolves to `## Deliverable 2: Code Review Rubric` (`rubric.md:7`).

**Evidence:** `skills/code-review/references/rubric.md:7,14-44`

---

## Claim 26: Important Reminders: "k=1 per `--loop-pass` inside the review-fix loop; k=3 for standalone single-pass reviews and the loop's final confirming pass (decision log 63)"

**Location:** `skills/code-review/SKILL.md:1299-1305`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the edited bullet against Stage 1 and row 63. It does not cover the other reminders, which were unchanged except that the `rg` found no exit-rule restatement in them.
**Legibility-target:** for-orchestrator-synthesis

The bullet matches Stage 1's "**k=3 protocol below applies to every run without `--loop-pass`**" (`:456`) and row 63. The removed "(paired with the 2-consecutive-clean rule)" leaves nothing dangling.

**Evidence:** `skills/code-review/SKILL.md:448-461,1297-1305`, `docs/decisions/log.md:86`

---

## Claim 27: rubric.md subject-scoped red after the clause removal: "map it to 🟡, not 🔴: a stale *comment* no longer carries a code defect's merge-blocking authority."

**Location:** `skills/code-review/references/rubric.md:413-431`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paragraph's coherence and agreement with decision 031's T policy. It does not establish whether the third revisit trigger of decision 031 (which depends on "fix costs the same as ack") still makes sense now that the rubric no longer states that premise.
**Legibility-target:** for-orchestrator-synthesis

The sentence still matches the "misinformed reader" demotion in decision 031 and the `Incorrect (high) on a comment/doc only` 🟡 cell (`rubric.md:381`). With "so it is still fixed" removed, the paragraph states no exit rule, which agrees with exit condition 2. The immutable-history exception that follows (`:421-430`) is unchanged.

**Evidence:** `skills/code-review/references/rubric.md:379-381,413-431`, `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:209-218`

---

## Claim 28a: "a line a script or a later pass parses (the `Commit:` stamp, a commit trailer, a `Failure-pattern` line)"

**Location:** `skills/code-review/references/rubric.md:437-438`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of a parser for each of the three examples. It does not establish that the class is exhaustive. Marker lines and `Fact-check runs:` are also parsed (SKILL.md mechanic 6, `scripts/lib/rubric-check.sh`) and fall under the class without being listed.
**Legibility-target:** for-orchestrator-synthesis

Each example has a parser:
- **`Commit:` stamp.** A later pass parses it: "The rubric's stamp is its first line, `Commit: <sha>`. If that file exists, its stamp is an ancestor of HEAD (`git merge-base --is-ancestor <sha> HEAD`)…" (`skills/code-review/SKILL.md:117-118`).
- **Commit trailer.** A script parses it: "every remaining set carries its trailer (Live-verified: for …" and "a remaining set lacks its trailer → exit 2 (blocks;" (`hooks/live-verify-gate.sh:43-45`).
- **`Failure-pattern` line.** A script parses it: `0) fp_has "Failure-pattern grep:" "$GATE_TMP/fpdoc"` (`scripts/build-loop.sh:1601`) and `! fp_has "Failure-pattern skip:" "$GATE_TMP/fpdoc"` (`:1640`).

**Evidence:** `skills/code-review/SKILL.md:111-125`, `hooks/live-verify-gate.sh:16-45`, `scripts/build-loop.sh:384-400,1601-1645`

---

## Claim 28b: "A finding whose only subject is the review-fix loop's own records (its rubric file, research doc, override-log rows or commit messages) is tiered 🟢 Consider, whatever its mapped tier, unless …"

**Location:** `skills/code-review/references/rubric.md:433-440`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how the paragraph interacts with the immutable-history exception and the Escalation Rule, as both are written. It does not establish the intended precedence, which no file states.
**Legibility-target:** for-author

The rule's mechanism and its outcome for typical record findings are right, but "whatever its mapped tier" overstates, for two reasons:

1. **Overlap with the immutable-history exception.** That exception (`rubric.md:421-430`) also covers commit messages: "an *already-merged commit message* (or any artifact no new commit can edit) is not a tier at all". Now that commit messages are in the record list, a fact-check Incorrect about an unmerged branch commit's message fits both rules, and neither says which wins. The branch applied them differently to the same kind of subject. A7 (684c34b7's message, Mostly accurate) went to `Accepted-immutable` with a log row. C5 (eff35199's message, Mostly accurate) went to `🟢 Open` under the record tier (`…rubric…md:41,60`).
2. **The Escalation Rule can still lift.** It says "With corroboration [incl. 'a fact-check verdict of **Incorrect**'], escalate one tier (🟢 → 🟡 …)" (`rubric.md:484-491`), and it is not excepted. A 🟢 record finding flagged by two critics with a fact-check Incorrect could therefore end at 🟡.

The precise version would name these two rules as taking precedence, or as being overridden.

**Evidence:** `skills/code-review/references/rubric.md:413-440,475-490`, `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:41,60`

---

## Claim 29: Bats comments match assertions; the two suites pass

**Location:** `test/skills/review-fix-discipline.bats:1-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every comment in the new suite, the edited comment block in `test/skills/code-review-factcheck-replication.bats:143-146`, and one run of both suites at HEAD. It does not establish confined execution (the probe reports no primitive, Claim 16).
**Legibility-target:** for-orchestrator-synthesis

Command, run at 2026-12-02T02:18:22Z: `timeout 300 bats test/skills/review-fix-discipline.bats test/skills/code-review-factcheck-replication.bats`. It exited 0 with `1..23`, all `ok`.

The comments match what the code does:
- "File content with hard wraps collapsed; a missing file fails the read" fits `flat()`, which does `[ -f "$1" ] || { …; return 1; }` then `tr '\n' ' ' | tr -s ' '` (`:19-22`).
- "One '## ' section … to the next '## ' heading" fits the awk `$0 == h { on = 1 …} on && /^## / { exit }` (`:25-29`).
- "The heading the link targets must still exist" fits `grep -qxF '### Exit conditions (iterations 1–3)' "$LOOP"` (`:75-77`).
- The replication suite's comment says "The loop's exit rule is the workflow's, linked, not restated (test/skills/review-fix-discipline.bats pins that)". It asserts the link (`grep -qF 'workflows/review-fix-loop.md#exit-conditions-iterations-13'`), and the ban is case 5 of the new suite. "Decision log 63 narrows that k=1 … (asserted below)" fits the two `k=3` greps that follow.
- No test `skip`s on a missing file, and both helpers fail on one, as CLAUDE.md requires.

**Evidence:** `.../scratchpad/fcr3/bats.txt`, `test/skills/review-fix-discipline.bats:1-82`, `test/skills/code-review-factcheck-replication.bats:141-163`

---

## Claim 30: pr-prep 3a link "[the skill's Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)" and 3b "fix it by the [fix discipline](review-fix-loop.md#fix-discipline)"

**Location:** `workflows/pr-prep.md:181,203`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both anchors resolving and the 3b clause being one clause. It does not cover the rest of 3a's bullet, which is unchanged.
**Legibility-target:** for-orchestrator-synthesis

`### Step 1: Determine scope` (`skills/code-review/SKILL.md:95`) slugs to `step-1-determine-scope`. `## Fix discipline` (`workflows/review-fix-loop.md:99`) slugs to `fix-discipline`. Bats case 2 pins the 3b link.

**Evidence:** `skills/code-review/SKILL.md:95`, `workflows/review-fix-loop.md:99`

---

## Claim 31: Intro: "This document owns the review-fix loop's control rules: … the fix-drift check, the fix discipline, and the two re-fire filters"

**Location:** `workflows/review-fix-loop.md:8`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list against the file's sections. It does not establish the "Each rule is stated in one place" claim for every rule in the repo.
**Legibility-target:** for-orchestrator-synthesis

Each listed rule has a section in the file: Hard cap `:24`, Exit conditions `:44`, Early split `:53`, Size re-check `:59`, Fix discipline `:99`, Fix-commit drift check `:108`, Divergence detection `:145`, Re-flagged settled decisions `:191`.

**Evidence:** `workflows/review-fix-loop.md:8,24-191`

---

## Claim 32a: Hard cap: "The cap is **per-branch, not per-session**: the counter belongs to the branch … and another branch, a split's included, starts at zero." / "The counter carries across dispatches on one branch. … reconciled against the branch's review artifacts (closed rubrics included), and never starts again at 1 (a `Loop closed at` line resets the review range, not this counter)."

**Location:** `workflows/review-fix-loop.md:28-30`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the superseding-loop paragraph, the per-iteration header, the early split trigger, the size re-check, the cap gate's split, pr-prep 3e, SKILL.md Step 1 and mechanic 6, and rubric.md's `Fact-check runs:` paragraph (each read whole). It does not cover the past-cap sentence, which is Claim 32b.
**Legibility-target:** for-orchestrator-synthesis

The other rules agree:
- **Early split trigger.** "It moves to its own branch and loop with a fresh counter, and the rest continues toward exit on this branch's counter" (`:55`).
- **Size re-check.** "the unit that stays on this branch keeps this branch's iteration counter, so a split never resets the cap" (`:63`).
- **Cap gate's `split`.** "start a new loop (with a fresh counter) on each piece" (`:86`). The pieces are new branches.
- **Per-iteration header.** "stop and reconcile against the prior review artifacts" (`:42`), compatible with the carry rule, which no longer attributes the reconciliation to the header (A12).
- **Superseding-loop paragraph.** Governs open rows, not the counter (`:32`).
- **pr-prep 3e.** Defers the header and the gate to "review-fix-loop.md § Hard cap" (`workflows/pr-prep.md:277`).
- **Step 1 and rubric.md.** Reset only range, marker and run-count line on `Loop closed at` (Claim 11).

**Evidence:** `workflows/review-fix-loop.md:24-97`, `workflows/pr-prep.md:277`, `skills/code-review/SKILL.md:111-133,749-757`, `skills/code-review/references/rubric.md:30-44`

---

## Claim 32b: "A loop that finds its branch already past the cap writes the [cap decision](#iteration-4-cap-exceeded-decision-gate) before any further pass."

**Location:** `workflows/review-fix-loop.md:30`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the sentence against the cap gate's three options. It does not establish any observed misreading.
**Legibility-target:** for-author

The anchor resolves (`### Iteration 4: cap-exceeded decision gate`, `:69`), and the rule is right for the case it targets: a re-dispatch at or past 3 with no recorded decision. It is silent on a branch that already has a recorded cap decision:
- Under `escalate`, the human "may authorize additional iterations … a new `Iteration 4 of N` header must reflect the revised bound they granted" (`:83`). A re-dispatched loop on that branch is "past the cap", and read literally the sentence makes it write a second cap decision even though an authorization exists.
- Under `split`, "The current PR is either closed or repurposed as the integration branch" (`:86`). The repurposed branch keeps its count under the per-branch rule, and the sentence does not say whether the recorded `split` covers further passes there.

The precise version would say "…without a recorded cap decision covering the next iteration…".

**Evidence:** `workflows/review-fix-loop.md:30,69-89`

---

## Claim 33: "In five loops, 76 of 97 red and amber rows a re-review pass raised were in the loop's own fixes and records, and each loop had a fix chain that narrowed a finding instead of removing its cause (`docs/working/research-2026-12-01-review-loop-cap-research.md`)."

**Location:** `workflows/review-fix-loop.md:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cited doc's counts and its chain finding. It does not establish that every link of every chain was a narrowing: the doc's table describes the questions chain as two readers of one grammar, and the every-pass chain as restating.
**Legibility-target:** for-orchestrator-synthesis

The cited doc says: "56 sat in lines a fix commit of the same loop wrote … 20 sat in the loop's own records" (`:14-15`), and 56 + 20 = 76 of "97 red or amber findings" (`:13`). It also says "Every loop had a stuck-loop chain" (`:118`), and "All five loops had a chain of fixes that narrowed instead of removing a cause" (`:344`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:13-25,118-128,342-344`

---

## Claim 34: The four fix-discipline rules

**Location:** `workflows/review-fix-loop.md:103-106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with brief criterion 2, the divergence-detection anchor and bats case 1. It does not establish any change in fix behavior, which only the unit's falsifier can show.
**Legibility-target:** for-orchestrator-synthesis

Brief criterion 2 lists the same four rules: "fewest lines that remove the finding's cause; no rule is restated … records cite code by path and name, not line number; a finding that re-fires … rethink the approach, not to narrow the fix" (`git show 1ef81488:docs/working/briefs/2026-12-01-review-fix-discipline.md`). The anchor `#divergence-detection-stuck-loop-signal` resolves to `## Divergence detection (stuck-loop signal)` (`:145`). Bats case 1 greps all four phrases inside the section, and it passed (Claim 29).

**Evidence:** `workflows/review-fix-loop.md:99-106,145`, `test/skills/review-fix-discipline.bats:31-43`

---

## Claim 35: Commit 684c34b7's message

**Location:** `684c34b7` (commit message)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every bullet against `git show 684c34b7`. It does not cover the size count: the message makes no size claim (133 code lines at this commit, under the ~400 entry gate).
**Legibility-target:** for-author

All bullets match the diff except "test/skills/review-fix-discipline.bats pins all of the above". The two riders (pr-prep 3a link, SKILL.md `Fact-check runs:` clause) have no assertion. This is already settled as A7 `Accepted-immutable`, with the override-log row in Claim 6, so it is not re-raised. "Notes: decision 031 C2's 2-clean pairing is no longer stated in any instruction; flagged … in the research doc's 'For the dev cycle'" is true (Claims 5 and 19).

**Evidence:** `git show 684c34b7`, `docs/reviews/override-log.md:1035`

---

## Claim 36: Commit b3f0b794's message: "Loop pass at 684c34b7: fact-check k=1, security, api-consistency; performance skipped (no evidence in domain). 0 red, 7 amber, 3 green."

**Location:** `b3f0b794` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the rubric. It does not cover the rubric's state at b3f0b794 beyond its row counts.
**Legibility-target:** for-orchestrator-synthesis

The rubric records A1 to A7 and C1 to C3 from pass 1, no reds, and a Skipped Core Critics row reading "performance-reviewer | No corroborating evidence in domain" (`…rubric…md:35-41,56-58,97-99`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7,35-58,97-99`

---

## Claim 37: Commit eff35199's message

**Location:** `eff35199` (commit message)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against `git show eff35199`. It does not cover the C5 items beyond noting that they are settled as 🟢 Open.
**Legibility-target:** for-author

The bullets match the diff (Claim 3a), and "A3: … the final pass's k=3 is the replicated fact-check draw" was true at this commit (later reworded by C6). The imprecise parts are already recorded as C5 (🟢 Open), so they are not re-raised:
- "override-log row added" was a row not yet in machine-row form;
- "Notes: … keeps 'decision 031's 0R+0A merge standard' as attributed history" sits beside a present-tense clause ("so it is still fixed").

The message also has no `Size:` line, though the size re-check asks for one "in the body of the commit that follows it" (`workflows/review-fix-loop.md:61`). This is C8, compensated in d9d796c5.

**Evidence:** `git show eff35199`, `workflows/review-fix-loop.md:61`, `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:60,63`

---

## Claim 38: Commit d9d796c5's message, including "Size: 145 code lines against main (after iteration 1's fixes)" and "Size: 149 code lines against main (after iteration 2's fixes)"

**Location:** `d9d796c5` (commit message)
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both `Size:` counts with pr-prep step 1a's command at each commit, the pass summary, and each fix bullet. It does not cover C4's "a class instead of a list" beyond noting that the rubric keeps three parenthetical examples of the class.
**Legibility-target:** for-orchestrator-synthesis

Command (2026-12-02T02:20Z, exit 0), from `workflows/pr-prep.md:91`: `git diff --numstat main...<c> -- ':(top)' ':(top,exclude)docs/' | awk '{ n += $1 + $2 } END { print n+0 }'`. It gives `684c34b7: 133`, `b3f0b794: 133`, `eff35199: 145` and `d9d796c5: 149`. The two `Size:` lines are correct.

The rest of the message checks out:
- "Pass 2 … loop pass over 684c34b7..eff35199: fact-check k=1, security, api-consistency; 0 red, 6 amber, 5 green" matches the rubric (A8 to A13, C4 to C8).
- The fix bullets match the diff (Claim 3b).
- "Notes: C5 … stays Consider under the branch's own record tier" matches C5's `🟢 Open`.

**Evidence:** command outputs quoted inline (four integers); `workflows/pr-prep.md:86-96`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 2** (`docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`): the status line says 6 ambers are awaiting resolution, but all six Status cells read Fixed at d9d796c5. It is a misstated verdict line, so it keeps its tier under the record rule. The confirming pass rewrites it.
- **Claim 12** (`docs/working/research-2026-12-01-review-fix-discipline.md:30`): the design note still says "Only a split's new branch starts fresh", the wording A1 removed from the workflow. It should read "another branch, a split's included, starts at zero" (🟢 record).
- **Claim 14a** (`docs/working/research-2026-12-01-review-fix-discipline.md:35`): the size line gives 684c34b7's counts (30 added, 12 removed). At HEAD they are 38 added and 20 removed (rubric 10/2, workflow 15/4, skill 11/12, pr-prep 2/2). A count keeps its mapped tier.

### Mostly Accurate
- **Claim 3b** (rubric `:42-47,59-63`): Fixed cells say "the pass-2 fix commit" rather than `d9d796c5`, which the status-words table asks for once known.
- **Claim 4** (rubric `:7`): "the diff alone (about 28 KB) was inside the 25k-token budget" holds for pass 1 (27,160 B). Pass 2's range diff was 104,711 B.
- **Claim 6** (`docs/reviews/override-log.md:1035`): Original verdict `Fact-check Incorrect` on a Mostly-accurate finding, which stretches an exception scoped to Incorrect (disclosed in the Reason). The row is appended at the bottom against the log's "add new entries at the top" comment, as was the row before it.
- **Claim 13** (research doc `:31`): the tell list omits the "line a script or a later pass parses" class.
- **Claim 17b** (research doc `:47`): "all in the fixes or the loop's records". A11 is older text that a fix made inconsistent.
- **Claim 21** (`skills/code-review/SKILL.md:128-129`): "Every earlier pass in the loop takes the delta range". The first pass takes full scope; this was already true at main, and the branch edited the sentence.
- **Claim 28b** (`skills/code-review/references/rubric.md:433-440`): "whatever its mapped tier" states no precedence against the immutable-history exception (both cover commit messages; A7 and C5 were handled differently) or against the Escalation Rule's Incorrect-corroborated lift.
- **Claim 32b** (`workflows/review-fix-loop.md:30`): the past-cap sentence is silent on a branch whose cap decision is already recorded (an escalate authorization for "Iteration 4 of N", or a split's repurposed integration branch).
- **Claim 35** (684c34b7 message): "pins all of the above" is already settled as A7 Accepted-immutable; not re-raised.
- **Claim 37** (eff35199 message): already settled as C5 (🟢 Open), and the missing `Size:` line is C8; not re-raised.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at the output path below, structured per the code-fact-check skill.
- Answered: yes. All ten focus areas were checked, the bats suites and the 1ef81488 and mutation reproductions were run, and the sizes were recomputed at every commit.
- Out of scope: the content of the four pass-1/pass-2 critic reports and the two prior fact-check reports, which were used as inputs only. Their claims were not re-verdicted, except where the rubric cites them.
- Escalate: no reds. Claims 2 and 14a are records that keep their tier under the branch's own carve-out (a verdict line and a count). Claims 28b and 32b are rule-text ambiguities for the author: the record tier's precedence, and the past-cap sentence when a decision is already recorded. Execution logs sit in the session scratchpad, because only the report could be written.
- Decisions I made: I treated A7 and C5 (the commit-message findings) as settled and did not re-raise them. I verdicted the research doc's size line Stale rather than Incorrect, because it was exact at 684c34b7.
