Commit: d9d796c5
# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-review-fix-discipline`, branch `feat/review-fix-discipline`)
**Scope:** full branch `git diff main...HEAD` (base 1ef81488, HEAD d9d796c5, self-read) plus the messages of 684c34b7, b3f0b794, eff35199, d9d796c5; final confirming pass, replicate r1 of k=3
**Checked:** 2026-12-01 (UTC run 2026-12-02T02:19Z)
**Total claims checked:** 51
**Summary:** 40 verified, 8 mostly accurate, 3 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). Claims 18 and 49 (a size count in a record that a later commit moved) resemble the logged count-tally patterns ("All 85 tests ... but the suites hold 97", "mode1-equiv 33 ... holds 25"): a number true at one commit, cited after the code moved. Not fabrications; no new pattern logged.

Captured execution output (scratchpad, not committed; this pass may edit no other file):
`/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcfinal/` — `bats.txt`, `pin-base.txt`, `pin-mut.txt`, `pin-mut2.txt`, `confine.txt`, `herm.txt`, `fp-grep.txt`, `size.txt`.

---

## Claim 1: Rubric first line `Commit: eff35199`

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:1`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the stamp names the HEAD the last pass (pass 2) reviewed, per rubric.md's "each pass rewrites it to the HEAD that pass reviewed"; does not establish the stamp this final pass will write (d9d796c5).
**Legibility-target:** for-orchestrator-synthesis

Line 5 says `pass 2 \`684c34b7..eff35199\``, so the last reviewed HEAD is eff35199. rubric.md:20-21: "The file's first line is `Commit: <reviewed HEAD short SHA>` ... each pass rewrites it to the HEAD that pass reviewed."

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:1-5`, `skills/code-review/references/rubric.md:20-21`

---

## Claim 2: Rubric line `Fact-check runs: 1, 1`

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:2`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grammar (start of line, ", " separators, whole numbers, once, below `Commit:` and above the heading) and the count (two `--loop-pass` passes, k=1 each); does not establish that the count matches the agents actually started (rubric.md says nothing checks that).
**Legibility-target:** for-orchestrator-synthesis

rubric.md:36-38: "`Fact-check runs:` at the start of the line, one space, then whole numbers from 0 to 99 ... separated by a comma and one space, and nothing else on the line". The line is exactly `Fact-check runs: 1, 1`; no marker line exists (no short-circuit was used); line 7 lists one fact-check k=1 report per pass.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:1-7`, `skills/code-review/references/rubric.md:31-44`

---

## Claim 3: Status line "🟡 CONDITIONAL PASS — 6 amber item(s) awaiting resolution or justification (raised by pass 2)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line against the rows' own Status cells at d9d796c5; does not establish what this final pass's status will be.
**Legibility-target:** for-author

Rows A8-A13 all read "Fixed in the pass-2 fix commit" (lines 28-33) and A7 reads `Accepted-immutable` (line 27), so no amber is awaiting. rubric.md's Rubric Status Line: "Zero red but amber open: `**Status: 🟡 CONDITIONAL PASS** — [N] amber item(s) awaiting ...`"; "All red and amber resolved: `**Status: ✅ PASSES REVIEW** ...`". The line was true when pass 2 wrote it and was not updated in the same commit that closed the six rows. Under the branch's record-finding tier this is a record line (no script parses the status line's count), so 🟢-class; the final pass rewrites it anyway.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`, `:27-33`, `skills/code-review/references/rubric.md:636-640`

---

## Claim 4: "Delivery mode was self-read although the diff alone (about 28 KB) was inside the 25k-token budget"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the byte size of each pass's range; does not establish a token count (bytes-to-tokens ratio not measured).
**Legibility-target:** for-author

Command `git diff main...684c34b7 | wc -c` → `27160`; `git diff 684c34b7..eff35199 | wc -c` → `104711` (cwd the worktree, exit 0, 2026-12-02T02:2xZ; output quoted here, not captured to a file — paraphrased — no quote available because the counts were one-number stdout lines). Pass 1's range is ~27 KB, matching "about 28 KB"; the sentence sits after pass 2's description, and pass 2's range (rubric and report files included) is ~105 KB, which is not "about 28 KB". Precise version: "pass 1's diff (about 27 KB)".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7`

---

## Claim 5: Status cells A1-A6 and C1-C3 "Fixed in eff35199"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:21-26`, `:41-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `git diff 684c34b7 eff35199` contains each named fix; does not establish that later commits kept each fix intact (claims 6a, 15, 16, 18 cover later drift).
**Legibility-target:** for-orchestrator-synthesis

In `git diff 684c34b7 eff35199`: A1 — `-The cap is **per-loop, not per-session**` → `+The cap is **per-branch, not per-session**`; A2 — `-   pass (0R+0A, decision 031)` → `+   pass (the [exit conditions](...))`; A3 — `+1−(1−p)³ for N≥3 draws), provided more than one clean pass is required`; A4/C1 — `+review-fix loop's own records (its rubric file, research doc, override-log rows or commit messages)`; A5 — `+- Failure-pattern grep: FP-197, FP-198 (grep of ... for \`first-fix\``; A6 — `+... outside tests and \`docs/\``; C2 — `+... reconciled against the branch's review artifacts (closed rubrics included)`; C3 — `+... so both carry forward`.

**Evidence:** `git diff 684c34b7 eff35199 -- workflows skills docs/working`

---

## Claim 6a: Status cells A8-A13, C4, C6-C8 name fixes the pass-2 fix commit made

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:28-33`, `:44-48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that d9d796c5's diff contains each fix; does not establish the form of the Status cell (claim 6b).
**Legibility-target:** for-orchestrator-synthesis

`git diff eff35199 d9d796c5`: A8 — override-log Reason now starts `[auto: code-review]` and Original verdict `Fact-check Incorrect`; A9 — `+... the critics, security included, are never replicated within a pass`; A10 — `+pointer), map it to 🟡, not 🔴: a stale *comment* ...`; A11 — both `this loop's counter`/`this loop's iteration counter` → `this branch's`; A12 — `as the [per-iteration header](#per-iteration-header) says` removed; A13 — `three research-doc lines` → `four`; C4 — `+count, line a script or a later pass parses`; C6 — the `so the final pass's k=3 below supplies the replicated fact-check draw` clause removed; C7 — regex `0R ?\+ ?0A`; C8 — d9d796c5's body has both `Size:` lines.

**Evidence:** `git diff eff35199 d9d796c5 -- workflows skills test docs/working docs/reviews/override-log.md`

---

## Claim 6b: Status cells read "Fixed in the pass-2 fix commit"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:28-33`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Status-word contract; does not establish any parser's behavior (parsers read only the first word, `Fixed`, which is correct).
**Legibility-target:** for-author

rubric.md Status words: "`Fixed` | all | fixed | the fixing commit, once known". The fixing commit is now known (d9d796c5); the cells name it only descriptively. A commit cannot cite its own SHA, so the next pass (this one) is where the SHA would be written. First word `Fixed` parses correctly.

**Evidence:** `skills/code-review/references/rubric.md:213-229`

---

## Claim 7: A7 Status `Accepted-immutable`, note "No new commit can edit 684c34b7's message; override-log row of 2026-12-01 (`feat/review-fix-discipline`)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status word's required content (the artifact) and that the named log row exists; does not establish that the immutable exception (written for fact-check Incorrect) is the right path for a Mostly-accurate verdict (claim 9).
**Legibility-target:** for-orchestrator-synthesis

Status words table: "`Accepted-immutable` | 🟡 | a claim no commit can edit | the artifact". The override log's last row is dated 2026-12-01, PR ref `feat/review-fix-discipline`, about "Commit 684c34b7's message".

**Evidence:** `skills/code-review/references/rubric.md:229`, `docs/reviews/override-log.md` (last row)

---

## Claim 8: C5 🟢 Open — "a record finding about an unmerged commit message"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the record tier as of eff35199 lists commit messages and that the two named clauses are loose wording, not a misstated verdict; does not settle the precedence question in claim 36.
**Legibility-target:** for-orchestrator-synthesis

rubric.md:433-435: "A finding whose only subject is the review-fix loop's own records (its rubric file, research doc, override-log rows or commit messages) is tiered 🟢 Consider". Pass-2 claims 24a/24b were Mostly accurate (per the row's Severity cell). eff35199 is not on `main`.

**Evidence:** `skills/code-review/references/rubric.md:433-440`

---

## Claim 9: Override-log row — Original verdict `Fact-check Incorrect`, Reason "[auto: code-review] commit 684c34b7's message, which no new commit can edit (the verdict was Mostly accurate)"

**Location:** `docs/reviews/override-log.md` (last row, branch-added)
**Type:** Reference / Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row against the capture format and pass-1 claim 27; does not establish Step 3.5 matching behavior beyond the format text.
**Legibility-target:** for-author

Format: "`Original verdict` | ... for an `Accepted-immutable` row only — `Fact-check Incorrect`"; Reason "starts with `[auto: code-review]` followed by the immutable artifact" — both satisfied. Pass-1 report: `## Claim 27: ... "pins all of the above."` / `**Verdict:** Mostly accurate`. So the Original-verdict cell states a verdict the pass did not give, corrected in the same row's Reason. The immutable exception is written for "a fact-check Incorrect" (rubric.md:421); the row follows an existing precedent (`override-log.md:81`, efbaf62c: "The verdict was Mostly accurate, recorded here because the claim is immutable"). Precise version: the format has no Original-verdict value for an immutable Mostly-accurate claim; the row borrows the Incorrect value and says so.

**Evidence:** `skills/code-review/references/override-log.md:20-35`, `docs/reviews/code-fact-check-report-review-fix-discipline-pass1.md:440-444`, `docs/reviews/override-log.md:81`

---

## Claim 10: Research doc Sources — "76 of 97 re-review red and amber rows in the loop's own fixes and records; a narrowing fix chain in all five loops; the skill and the workflow disagree on the exit rule; a re-dispatched loop restarted its counter"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cap research doc; does not re-derive that doc's classification of the 97 rows.
**Legibility-target:** for-orchestrator-synthesis

Cap doc: "P1: about 78% of re-review findings are in the loop's own fixes and records (F plus L, 76 of 97)" (:198); "All five loops had a chain of fixes that narrowed instead of removing a cause" (:344); "P5: the skill's 2-clean statement and the workflow's exit conditions disagree" (:202); "the second dispatch counted its new pass as \"Iteration 1 of 3\" of a new run" (:151).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:151`, `:198`, `:202`, `:344`

---

## Claim 11: Research doc Findings — SKILL.md's three 2-clean statements; the workflow never had 2-clean; the replication bats pinned it; the cap section was per-loop

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:16-18`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the main-side text; does not establish other repos' copies.
**Legibility-target:** for-orchestrator-synthesis

Removed lines in the branch diff: `-including the first of 2-clean's two clean passes`, `-(which requires **2 consecutive clean passes** before merge)`, `-  with the 2-consecutive-clean rule)`, `-  stage1_flat | grep -qiE '2 consecutive clean passes|2-consecutive-clean'`, `-The cap is **per-loop, not per-session**. ... resets the count to zero.` `git show main:workflows/review-fix-loop.md | grep -i clean` returns only exit condition 1 ("**Clean convergence.** No Must Fix items remain ...") and two unrelated uses — no clean-pass count.

**Evidence:** `git diff main...HEAD`, `git show main:workflows/review-fix-loop.md` (lines 2, 20, 46, 95)

---

## Claim 12: "Failure-pattern grep: FP-197, FP-198 (grep of `docs/failure-patterns.md` for `first-fix` ...). The cap research doc's grep also lists FP-199 to FP-201"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's output and the cap doc's list; does not establish that `build-loop.sh --check` accepts the line (it requires only a non-empty value).
**Legibility-target:** for-orchestrator-synthesis

Command `grep -n 'first-fix' docs/failure-patterns.md | cut -c1-40`, cwd the worktree, exit 0, 2026-12-02T02:22:23Z → `339:- **FP-197** ...`, `340:- **FP-198** ...`. Cap doc :175 "Failure-pattern grep: FP-197, FP-198, FP-199, FP-200, FP-201".

**Evidence:** `docs/failure-patterns.md:339-340`, `docs/working/research-2026-12-01-review-loop-cap-research.md:175-187`, `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcfinal/fp-grep.txt`

---

## Claim 13: "A `Loop closed at` line starts a new loop for Step 1's review range and the short-circuit marker. The counter rule says that line does not reset the iteration counter"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers SKILL.md Step 1, mechanic 6 and the carry paragraph; does not establish how `Fact-check runs:` interacts (claim 43).
**Legibility-target:** for-orchestrator-synthesis

SKILL.md:122-123 "If that file carries a `Loop closed at <sha>` line ... this pass starts a new one: use full-branch scope, treat the file as having no short-circuit marker"; review-fix-loop.md:30 "(a `Loop closed at` line resets the review range, not this counter)".

**Evidence:** `skills/code-review/SKILL.md:117-135`, `workflows/review-fix-loop.md:30`

---

## Claim 14: "`docs/constraints.md` labels (S3) are repo-local; ... its new section says 'the rule's one source' without the label"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers S3's text and the section's wording; does not establish that the workflow is installed elsewhere.
**Legibility-target:** for-orchestrator-synthesis

`docs/constraints.md:17` "S3: ... one source of truth per rule or grammar, never restated." `workflows/review-fix-loop.md:104` "- restates no rule in a comment or record, and points to the rule's one source instead;" — no `S3`.

**Evidence:** `docs/constraints.md:17`, `workflows/review-fix-loop.md:104`

---

## Claim 15: Design note "Counter carry: ... Only a split's new branch starts fresh, matching the existing split rules."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:30`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the note against the workflow at HEAD; does not establish any behavior change (the workflow's own rule is consistent).
**Legibility-target:** for-author

This is the phrase A1 removed from the workflow as contradicting "the reset for an unrelated branch" (rubric A1). The workflow now reads `workflows/review-fix-loop.md:28`: "the counter belongs to the branch, not to the conversation, and another branch, a split's included, starts at zero." The design note still says "Only a split's new branch starts fresh". Precise version: "any other branch, a split's included, starts fresh". A record line that states what the workflow says (the rubric's own tell keeps "claim about what ... a fix does" at its mapped tier).

**Evidence:** `workflows/review-fix-loop.md:28`, `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:21`

---

## Claim 16: Design note "The tell is ... a wrong tier, Status cell, count, or claim about the code or a fix keeps its tier."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:31`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the note's list against rubric.md at HEAD; does not establish anything about the tier's application.
**Legibility-target:** for-author

rubric.md:436-438 now keeps the tier for "a wrong tier, Status cell, count, line a script or a later pass parses (the `Commit:` stamp, a commit trailer, a `Failure-pattern` line) or claim about what the code or a fix does". The design note omits the parsed-line class added by C1/C4.

**Evidence:** `skills/code-review/references/rubric.md:433-440`

---

## Claim 17: Design notes on placement and riders ("before the fix-drift check, linked from pr-prep step 3b in one clause; the section intro list names it"; Fact-check runs rider "one clause in the short-circuit's once-per-loop mechanic"; 3a "pointer is now a link")

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:32-34`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers placement and wording; does not establish that the riders are pinned (they are not; claim 47).
**Legibility-target:** for-orchestrator-synthesis

`## Fix discipline` at review-fix-loop.md:99, `## Fix-commit drift check (lite)` at :108; intro :8 "... the fix-drift check, the fix discipline, and the two re-fire filters"; pr-prep.md:203 "then fix it by the [fix discipline](review-fix-loop.md#fix-discipline)"; SKILL.md:756 "copies any marker line, and the [`Fact-check runs:` line](...)"; pr-prep.md:181 "[the skill's Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)".

**Evidence:** `workflows/review-fix-loop.md:8`, `:99`, `:108`, `workflows/pr-prep.md:181`, `:203`, `skills/code-review/SKILL.md:750-757`

---

## Claim 18: "Size: 30 added and 12 removed lines outside tests and `docs/` (rubric 8, workflow 12, skill 8, pr-prep 2 added)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:35`
**Type:** Configuration / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at 684c34b7, eff35199 and HEAD with tests and `docs/` excluded; does not establish the step-1a count (which includes tests: 149 at HEAD, claim 50).
**Legibility-target:** for-author

Command `git diff --numstat main...<c> -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)test/'`, cwd the worktree, exit 0, 2026-12-02T02:22:23Z. At 684c34b7: 8/9 SKILL.md, 8/0 rubric.md, 2/2 pr-prep.md, 12/1 review-fix-loop.md = 30 added, 12 removed (matches the line). At HEAD: `11 12 skills/code-review/SKILL.md`, `10 2 .../rubric.md`, `2 2 workflows/pr-prep.md`, `15 4 workflows/review-fix-loop.md` = 38 added, 20 removed. At eff35199 (when A6 "corrected" the line) it was already 37/17. The line was true at 684c34b7 and names no commit. Precise version at HEAD: "38 added and 20 removed (rubric 10, workflow 15, skill 11, pr-prep 2 added)".

**Evidence:** `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcfinal/size.txt`

---

## Claim 19: "`test/skills/review-fix-discipline.bats` (new, 5 cases) pins ... Run against the four files at 1ef81488, all five cases fail; with a clean-pass count appended to the new skill, case 5 fails."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 5 cases' fail-on-base and the clean-pass and spaced-0R+0A mutations; does not establish that the list is complete (case 5 also bans `0R+0A`, which the line does not mention, and the riders are unpinned).
**Legibility-target:** for-orchestrator-synthesis

In a mktemp dir under the scratchpad holding the four files from `git show 1ef81488:<f>` and the HEAD bats file: `timeout 120 bats test/skills/review-fix-discipline.bats` → exit 1, `not ok 1` … `not ok 5`. With HEAD files plus `requires two consecutive clean passes` appended to SKILL.md: exit 1, only `not ok 5`. With `the 0R + 0A merge` appended instead: exit 1, `not ok 5`. Timestamp 2026-12-02T02:19-02:22Z.

**Evidence:** `test/skills/review-fix-discipline.bats:1-82`, `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcfinal/pin-base.txt`, `.../fcfinal/pin-mut.txt`, `.../fcfinal/pin-mut2.txt`

---

## Claim 20: "`scripts/confine-tests.sh --probe` exit 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` ... `scripts/hermeticity-lint --root .` (pass)"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox now; does not establish the author's run environment.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 scripts/confine-tests.sh --probe`, cwd the worktree, 2026-12-02T02:19:42Z → exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`. `timeout 120 scripts/hermeticity-lint --root .` → exit 0, `hermeticity-lint: 159 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcfinal/confine.txt`, `.../fcfinal/herm.txt`

---

## Claim 21: Review, iteration 1 — "0 red, 7 amber, 3 green. Fixed: ... and four research-doc lines. One amber ... is Accepted-immutable"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers counts against the rubric at b3f0b794 and the eff35199 diff; does not establish that every fix (C2, C3) is listed.
**Legibility-target:** for-orchestrator-synthesis

b3f0b794's rubric: `**Status: 🟡 CONDITIONAL PASS** — 7 amber item(s)`; rows C1-C3. eff35199 changed four research-doc lines (the two Failure-pattern lines, the Size line, the "For the dev cycle" k=3 sentence).

**Evidence:** `git show b3f0b794:docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md`, `git diff 684c34b7 eff35199 -- docs/working`

---

## Claim 22: Review, iteration 2 — "0 red, 6 amber, 5 green, all in the fixes or the loop's records ... the class 'a line a script or a later pass parses' in place of a list"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:47`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers counts (A8-A13, C4-C8) and each row's subject; does not re-classify using the cap doc's exact F/L/P method.
**Legibility-target:** for-author

Counts match the rubric. Two parts are loose: (a) A11's lines ("this loop's counter" in the early split trigger and the size re-check) are unchanged main text no fix wrote (`git diff 684c34b7 eff35199` does not touch them); the finding arose from A1's fix but sits in older lines. (b) rubric.md:437-438 keeps a list after the class: "line a script or a later pass parses (the `Commit:` stamp, a commit trailer, a `Failure-pattern` line)" — class plus examples, not "in place of a list". Precise version: "all caused by the fixes or in the loop's records"; "a class, with examples".

**Evidence:** `workflows/review-fix-loop.md:55`, `:63`, `skills/code-review/references/rubric.md:436-438`

---

## Claim 23: "Decision 031's fourth revisit trigger fired again (... ten of ten runs, per the cap research doc's finding 5)"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cap doc; does not re-audit the ten runs.
**Legibility-target:** for-orchestrator-synthesis

Cap doc :135-143: "**5. The fix-drift check did not catch what the next pass found.** ... Ten runs were followed by a review pass. Each time, that pass found F rows ..." and "That trigger has fired again on these loops."

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:135-143`

---

## Claim 24: "Decision 031 C2 paired k=1 with 2-clean ('2-clean is what makes k=1 safe') ... after this unit no instruction states it. ... row 63's k=3 final pass now supplies a replicated draw for the fact-check only; the critics, security included, are never replicated within a pass."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:52`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quote, an `rg` over instruction dirs, and the critic agent count; does not establish files outside `workflows/ skills/ guides/ global-instructions/ AGENTS.md CLAUDE.md`.
**Legibility-target:** for-orchestrator-synthesis

Decision 031:143 "**2-clean is what makes k=1 safe**"; :142 "(k only replicated the fact-check stage)". SKILL.md:259 "Total agent count (3 fact-check replicates, or 1 on a `--loop-pass`, + N critics". `rg -n -i '(2|two)[- ](consecutive[- ])?clean|0R ?\+ ?0A' workflows skills guides global-instructions AGENTS.md CLAUDE.md`, cwd the worktree, 2026-12-02T02:2xZ → no output, exit 1 (paraphrased — no quote available because the claim covers absence: zero matches; no capture file written).

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:138-147`, `skills/code-review/SKILL.md:259`

---

## Claim 25: Falsifier — "against 78%; at or above 70% means the discipline did not take"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cap doc; does not establish that anyone will measure it.
**Legibility-target:** for-orchestrator-synthesis

Cap doc :308 "If the F plus L share of re-review rows stays at or above 70% over the next five loops, the discipline did not take."

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:198`, `:308`

---

## Claim 26: SKILL.md Step 1 — "Every earlier pass in the loop takes the delta range" and "Cost to recall: ... weakens decision 031's N≥3 resampling argument for k=1 on that code"

**Location:** `skills/code-review/SKILL.md:128-133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the sentence still reads true after Stage 1's edit; does not establish that "weakens" is the strongest accurate word — Stage 1 now says the argument's proviso is unmet by the exit rule, so on untouched code the argument does not hold at all, which Step 1 understates.
**Legibility-target:** for-orchestrator-synthesis

Step 1: "code no fix touches is redrawn only on each loop's first and final passes, which weakens decision 031's N≥3 resampling argument". Stage 1:455-456: "provided more than one clean pass is required, which the exit rule does not." Two draws (<3) on untouched code; still true, now a weaker statement than Stage 1's.

**Evidence:** `skills/code-review/SKILL.md:117-135`, `:448-461`

---

## Claim 27: Stage 1 "(whose exit rule is [review-fix-loop.md's](../../workflows/review-fix-loop.md#exit-conditions-iterations-13))"

**Location:** `skills/code-review/SKILL.md:449`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the relative path and GitHub slug resolve; does not establish other renderers' slugging of the en dash.
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:44` `### Exit conditions (iterations 1–3)` → slug `exit-conditions-iterations-13`. Pinned by `test/skills/review-fix-discipline.bats` case 5 (`grep -qxF '### Exit conditions (iterations 1–3)' "$LOOP"`).

**Evidence:** `workflows/review-fix-loop.md:44`, `test/skills/review-fix-discipline.bats:76-77`

---

## Claim 28: "Decision 031 argued that resampling across a loop's passes supplies the redundancy k=3 supplies within a pass (1−(1−p)ᴺ ≥ 1−(1−p)³ for N≥3 draws), provided more than one clean pass is required, which the exit rule does not."

**Location:** `skills/code-review/SKILL.md:454-456`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers decision 031's argument and proviso and the workflow exit conditions; does not establish pr-prep 3e's own restatement (which also names no clean-pass count).
**Legibility-target:** for-orchestrator-synthesis

Decision 031:130-132: "across N k=1 passes at 1−(1−p)ᴺ. **These are equal at N=3 and the loop favors k=1 for N≥3** — *provided the defect survives to be re-drawn*, i.e. provided we require more than one clean pass." review-fix-loop.md:48 exit 1: "No Must Fix items remain and every Must Address item is resolved or acknowledged" — no pass count; exit 2 likewise.

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:128-132`, `workflows/review-fix-loop.md:44-51`

---

## Claim 29: "the final pass's k=3 restores the within-pass redundancy on that code (decision log 63, Q-087 [2], amending decision 031's k=1 for that pass)"

**Location:** `skills/code-review/SKILL.md:459-461`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers log row 63's text; does not establish redundancy for the critics (fact-check only).
**Legibility-target:** for-orchestrator-synthesis

Log row 63: "**A review-fix loop's final confirming pass runs the fact-check at k=3 ..., not decision 031's k=1.** ... Amends 031 C2, which priced both clean passes at k=1. | User answer to Q-087 ([2]) ... k=3 on the final pass restores within-pass redundancy there."

**Evidence:** `docs/decisions/log.md:86`

---

## Claim 30: Short-circuit mechanics 4-5 — "Ambers gate merge only on the final pass (the [exit conditions](...))"; "complete for the merge decision"

**Location:** `skills/code-review/SKILL.md:724-731`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the link and that exit conditions 1-2 gate open ambers (fix, qualifying note, or author note on exit 2); does not establish mechanic 7's interaction beyond its unchanged text.
**Legibility-target:** for-orchestrator-synthesis

review-fix-loop.md:49 exit 2: "needs a filled `Author note` in every open 🟡 row". Link target as in claim 27. The pin bans `0R ?\+ ?0A`; `rg` finds none in SKILL.md (claim 24).

**Evidence:** `skills/code-review/SKILL.md:702-731`, `workflows/review-fix-loop.md:46-51`

---

## Claim 31: Mechanic 6 — "copies any marker line, and the [`Fact-check runs:` line](references/rubric.md#deliverable-2-code-review-rubric), from the previous dated file, so both carry forward, unless that file is closed"

**Location:** `skills/code-review/SKILL.md:750-757`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with rubric.md's format paragraph and anchor; does not establish the `Commit:` stamp copy (rubric.md states it; mechanic 6 does not need to).
**Legibility-target:** for-orchestrator-synthesis

rubric.md:41-44: "a new dated file within the loop copies the line with the `Commit:` stamp ... a pass that starts a new loop, as SKILL.md's Step 1 decides it, writes the line afresh". Anchor `## Deliverable 2: Code Review Rubric` at rubric.md:7.

**Evidence:** `skills/code-review/references/rubric.md:7`, `:31-44`

---

## Claim 32: Important Reminders — "k=1 per `--loop-pass` inside the review-fix loop; k=3 for standalone single-pass reviews and the loop's final confirming pass (decision log 63)"

**Location:** `skills/code-review/SKILL.md:1299-1305`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Stage 1 and log row 63; does not establish runtime agent counts.
**Legibility-target:** for-orchestrator-synthesis

Stage 1:457-458 "The **k=3 protocol below applies to every run without `--loop-pass`**: standalone single-pass reviews and a loop's final confirming pass". The "paired with the 2-consecutive-clean rule" clause is gone (diff).

**Evidence:** `skills/code-review/SKILL.md:448-461`, `docs/decisions/log.md:86`

---

## Claim 33: rubric.md subject-scoped red — "map it to 🟡, not 🔴: a stale *comment* no longer carries a code defect's merge-blocking authority"

**Location:** `skills/code-review/references/rubric.md:420-421`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the sentence after removal agrees with the mapping table and exit condition 2; does not establish decision 031's original wording (which still says "so it is still fixed").
**Legibility-target:** for-orchestrator-synthesis

Mapping table :383 "🟡 Must Address | ... **Incorrect (high) on a comment/doc only**". Exit 2 lets a 🟡 ship with an author note, which the removed clause ("so it is still fixed") contradicted.

**Evidence:** `skills/code-review/references/rubric.md:379-384`, `:413-430`, `workflows/review-fix-loop.md:49`

---

## Claim 34: Record-finding tier — list "(its rubric file, research doc, override-log rows or commit messages)" and the tell

**Location:** `skills/code-review/references/rubric.md:433-440`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the fix-discipline list and the cap doc's L class; does not settle precedence (claim 36).
**Legibility-target:** for-orchestrator-synthesis

review-fix-loop.md:105 "(rubric, research doc, override-log row, commit message)"; cap doc :15 "20 sat in the loop's own records: the rubric, the research doc, override-log rows and commit messages." The pin's two strings are present (case 3 passes).

**Evidence:** `workflows/review-fix-loop.md:105`, `docs/working/research-2026-12-01-review-loop-cap-research.md:15`

---

## Claim 35: "line a script or a later pass parses (the `Commit:` stamp, a commit trailer, a `Failure-pattern` line)"

**Location:** `skills/code-review/references/rubric.md:437-438`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers one parser for each example; does not establish that every line in a record that some tool reads is covered by these examples (e.g. `Fact-check runs:`, read by `scripts/build-loop.sh --check` advisory, still falls under the class).
**Legibility-target:** for-orchestrator-synthesis

`Commit:` stamp: SKILL.md:117 "The rubric's stamp is its first line, `Commit: <sha>`" — the next loop pass computes its range from it. Commit trailer: `hooks/live-verify-gate.sh:16` "message must carry a `Live-verified:` trailer". `Failure-pattern` line: `scripts/build-loop.sh:1601` `0) fp_has "Failure-pattern grep:" "$GATE_TMP/fpdoc"` and :1640 `fp_has "Failure-pattern skip:"`.

**Evidence:** `skills/code-review/SKILL.md:117-130`, `hooks/live-verify-gate.sh:16-27`, `scripts/build-loop.sh:1601-1645`

---

## Claim 36: Record tier "is tiered 🟢 Consider, whatever its mapped tier" — interaction with the immutable-history exception and the Escalation Rule

**Location:** `skills/code-review/references/rubric.md:433-435`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the three rules' texts and this branch's two cases; does not establish which order the author intended.
**Legibility-target:** for-author

Three rules claim overlapping cases and none states an order: the immutable exception (:421-423) says a fact-check Incorrect about a commit message "is not a tier at all"; the record tier says a commit-message finding "is tiered 🟢 Consider, whatever its mapped tier"; the Escalation Rule (:487-489) lets convergence plus a fact-check Incorrect "escalate one tier (🟢 → 🟡 ...)". On this branch two Mostly-accurate commit-message findings took different paths: A7 (684c34b7) → `Accepted-immutable` 🟡 row plus log row; C5 (eff35199) → 🟢 Open. The difference comes from timing (the commit-message member was added in eff35199), but the text does not say which rule a later pass applies first. The claim is right for findings that are not about immutable history and lack converging corroboration.

**Evidence:** `skills/code-review/references/rubric.md:418-440`, `:475-495`, `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:27`, `:45`

---

## Claim 37: The two touched suites pass

**Location:** `test/skills/review-fix-discipline.bats:1`, `test/skills/code-review-factcheck-replication.bats:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two suites at d9d796c5; does not establish the full gate or the health check.
**Legibility-target:** for-orchestrator-synthesis

`timeout 300 bats test/skills/review-fix-discipline.bats test/skills/code-review-factcheck-replication.bats`, cwd the worktree, 2026-12-02T02:19:15Z → exit 0, `1..23`, all `ok`.

**Evidence:** `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcfinal/bats.txt`

---

## Claim 38: `review-fix-discipline.bats` comments and test names match assertions

**Location:** `test/skills/review-fix-discipline.bats:2-4`, `:18`, `:24`, `:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header comment, the helper comments, each @test name and case 5's inline comment; does not establish that the header's "single exit rule" is pinned beyond the SKILL.md link and bans (the workflow's own exit text is not asserted).
**Legibility-target:** for-orchestrator-synthesis

`flat()` "a missing file fails the read" — `[ -f "$1" ] || { echo "missing: $1" >&2; return 1; }`; `section()` "from its heading to the next \"## \" heading" — `awk -v h="$2" '$0 == h { on = 1; print; next } on && /^## / { exit } on'`; case 5 "The heading the link targets must still exist." — `grep -qxF '### Exit conditions (iterations 1–3)' "$LOOP"`; case 5's name "restates no clean-pass count or 0R+0A" — regex `(2|two)[- ](consecutive[- ])?clean|0R ?\+ ?0A`. Header "Pins the review-fix loop's fix discipline, the rubric's record-finding tier and the single exit rule" — cases 1-2, 3, 4-5. No `skip` on file presence.

**Evidence:** `test/skills/review-fix-discipline.bats:1-82`

---

## Claim 39: Replication bats comment — "Decision log 63 narrows that k=1 to --loop-pass passes (asserted below). The loop's exit rule is the workflow's, linked, not restated (test/skills/review-fix-discipline.bats pins that)."

**Location:** `test/skills/code-review-factcheck-replication.bats:143-146`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test body and the sibling suite; does not establish anything about the unchanged `skip "self-improvement.sh not found"` elsewhere in the file (pre-existing, outside this diff).
**Legibility-target:** for-orchestrator-synthesis

Below: `grep -qiE 'k=3 protocol below applies to every run without .--loop-pass.'` and `grep -qF 'workflows/review-fix-loop.md#exit-conditions-iterations-13'`; "not restated" is case 5 of review-fix-discipline.bats.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:142-165`

---

## Claim 40: pr-prep 3a — "[the skill's Step 1](../skills/code-review/SKILL.md#step-1-determine-scope)"

**Location:** `workflows/pr-prep.md:181`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the link target; does not establish a pin (none asserts this link).
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:95` `### Step 1: Determine scope` → `step-1-determine-scope`.

**Evidence:** `skills/code-review/SKILL.md:95`

---

## Claim 41: pr-prep 3b — "then fix it by the [fix discipline](review-fix-loop.md#fix-discipline)"

**Location:** `workflows/pr-prep.md:203`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the link and the step it sits in; does not establish the discipline's effect.
**Legibility-target:** for-orchestrator-synthesis

`workflows/review-fix-loop.md:99` `## Fix discipline`; the section's own back-link "[pr-prep step 3b](pr-prep.md#3-review-fix-loop)" targets `#### 3. Review-fix loop` (pr-prep.md:174).

**Evidence:** `workflows/review-fix-loop.md:99-106`, `workflows/pr-prep.md:174`, `:195-203`

---

## Claim 42: "The cap is **per-branch, not per-session**: ... another branch, a split's included, starts at zero."

**Location:** `workflows/review-fix-loop.md:28`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the early split trigger, the size re-check, and the cap gate's `split`; does not establish the counter of a PR "repurposed as the integration branch" by the cap gate (unaddressed, pre-existing).
**Legibility-target:** for-orchestrator-synthesis

:55 "It moves to its own branch and loop with a fresh counter, and the rest continues toward exit on this branch's counter"; :63 "the unit that stays on this branch keeps this branch's iteration counter, so a split never resets the cap"; :86 "open per-piece branches, and start a new loop (with a fresh counter) on each piece".

**Evidence:** `workflows/review-fix-loop.md:24-32`, `:53-63`, `:69-89`

---

## Claim 43: Counter-carry paragraph — continues the branch's count "reconciled against the branch's review artifacts (closed rubrics included), and never starts again at 1 (a `Loop closed at` line resets the review range, not this counter). A loop that finds its branch already past the cap writes the [cap decision] before any further pass."

**Location:** `workflows/review-fix-loop.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the superseding-loop paragraph, the per-iteration header, the cap gate, pr-prep 3e, SKILL.md Step 1 and mechanic 6, and rubric.md's `Fact-check runs:` paragraph; does not establish what a loop does when an `escalate` authorization ("Iteration 4 of N") is already recorded — the text says only "writes the cap decision", not whether an existing one counts.
**Legibility-target:** for-orchestrator-synthesis

Per-iteration header :42 "stop and reconcile against the prior review artifacts" (the carry paragraph no longer attributes the closed-rubrics clause to it). Superseding loop :32 governs carried rows, not the counter. Step 1 (SKILL.md:121-123) and mechanic 6 restart the range and marker on `Loop closed at`; rubric.md:42-43 restarts `Fact-check runs:` ("writes the line afresh"), which is why the carry rule names closed rubrics as a source. Cap gate :83 "a new `Iteration 4 of N` header must reflect the revised bound". pr-prep 3e (pr-prep.md:277) defers to "[review-fix-loop.md § Hard cap]". Pinned by case 4.

**Evidence:** `workflows/review-fix-loop.md:28-42`, `:83`, `skills/code-review/SKILL.md:117-135`, `:750-757`, `skills/code-review/references/rubric.md:31-44`, `workflows/pr-prep.md:277`

---

## Claim 44: "In five loops, 76 of 97 red and amber rows a re-review pass raised were in the loop's own fixes and records, and each loop had a fix chain that narrowed a finding instead of removing its cause"

**Location:** `workflows/review-fix-loop.md:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cap doc; does not re-classify the rows. The cap doc's chain table records the Questions chain as "R6's fix removed the second reader" — its last fix removed the cause, while earlier ones narrowed; the doc itself states all five narrowed.
**Legibility-target:** for-orchestrator-synthesis

Cap doc :13-16 "97 red or amber findings ... 56 sat in lines a fix commit of the same loop wrote ... 20 sat in the loop's own records"; :344 "All five loops had a chain of fixes that narrowed instead of removing a cause."

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:13-25`, `:116-124`, `:342-344`

---

## Claim 45: Fix discipline's four rules

**Location:** `workflows/review-fix-loop.md:103-106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the brief's criterion 2 and the divergence-detection link; does not establish adherence on this branch.
**Legibility-target:** for-orchestrator-synthesis

Brief (1ef81488): "each fix writes the fewest lines that remove the finding's cause; no rule is restated in a comment or record (point to its one source, S3); records cite code by path and name, not line number; a finding that re-fires after a fix is a sign to remove the restatement or rethink the approach, not to narrow the fix." Link `#divergence-detection-stuck-loop-signal` → `## Divergence detection (stuck-loop signal)` (:145).

**Evidence:** `git show 1ef81488:docs/working/briefs/2026-12-01-review-fix-discipline.md`, `workflows/review-fix-loop.md:145`

---

## Claim 46: Intro — "This document owns ... the fix-drift check, the fix discipline, and the two re-fire filters"

**Location:** `workflows/review-fix-loop.md:8`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the section exists in this file; does not establish that no other file restates the rules.
**Legibility-target:** for-orchestrator-synthesis

`## Fix discipline` at :99; pr-prep 3b links rather than restates (claim 41).

**Evidence:** `workflows/review-fix-loop.md:8`, `:99`

---

## Claim 47: Commit 684c34b7 message (all bullets; "pins all of the above")

**Location:** commit 684c34b7 message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against `git diff main...684c34b7`; does not re-raise "pins all of the above", which matches the settled override-log row (Accepted-immutable, 2026-12-01, `feat/review-fix-discipline`).
**Legibility-target:** for-author

Every file bullet matches the 684c34b7 diff (claims 17, 34, 45). "test/skills/review-fix-discipline.bats pins all of the above" — the riders (pr-prep 3a link, SKILL.md `Fact-check runs:` clause) are not asserted by any case (paraphrased — no quote available because the claim covers absence: neither `step-1-determine-scope` nor `Fact-check runs` appears in the bats file). Considered override: settled row, not re-raised.

**Evidence:** `test/skills/review-fix-discipline.bats:1-82`, `docs/reviews/override-log.md` (last row)

---

## Claim 48: Commit b3f0b794 — "Loop pass at 684c34b7: fact-check k=1, security, api-consistency; performance skipped (no evidence in domain). 0 red, 7 amber, 3 green."

**Location:** commit b3f0b794 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric committed in b3f0b794; does not establish which agents actually ran.
**Legibility-target:** for-orchestrator-synthesis

That rubric: `Commit: 684c34b7`, `Fact-check runs: 1`, "7 amber item(s)", rows C1-C3; the commit adds the three named reports.

**Evidence:** `git show --stat b3f0b794`, `git show b3f0b794:docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md`

---

## Claim 49: Commit eff35199 — "A5, A6: research doc's failure-pattern line and size line corrected"; Notes "rubric.md's rationale line keeps 'decision 031's 0R+0A merge standard' as attributed history, not as an exit rule"

**Location:** commit eff35199 message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size numbers at eff35199 and the rubric.md text at eff35199; does not repeat C5's pass-2 finding about the override-log row wording.
**Legibility-target:** for-author

The Size line's scope wording was corrected ("outside tests and `docs/`"), but its numbers (30 added, 12 removed) describe 684c34b7; at eff35199 the same count is 37/17 (numstat as in claim 18). The Notes' "attributed history": eff35199's rubric.md read "under decision 031's 0R+0A merge standard a comment fix costs the same as an ack, so it is still fixed" — a present-tense rule clause, removed at d9d796c5 (A10). Rubric C5 already records this message as 🟢 Open; immutable for this pass.

**Evidence:** `git diff 684c34b7 eff35199`, `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcfinal/size.txt`

---

## Claim 50: Commit d9d796c5 — pass-2 summary, bullets A8-A13, C4, C6-C8, "Size: 145 ... (after iteration 1's fixes)", "Size: 149 ... (after iteration 2's fixes)", Notes on C5

**Location:** commit d9d796c5 message
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against `git diff eff35199 d9d796c5` and step 1a's count at eff35199 and d9d796c5; does not establish that the 145 count was taken before the eff35199 commit (the rule asks for it in "the commit that follows it", and eff35199 carried none — C8).
**Legibility-target:** for-orchestrator-synthesis

pr-prep.md:91's command `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' | awk '{ n += $1 + $2 } END { print n+0 }'` with BASE=main, cwd the worktree, exit 0, 2026-12-02T02:2xZ → 684c34b7: `133`; eff35199: `145`; d9d796c5: `149`. Bullets match claim 6a; "0 red, 6 amber, 5 green" matches rows A8-A13, C4-C8.

**Evidence:** `workflows/pr-prep.md:91`, `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fcfinal/size.txt` (also prints 133 at 684c34b7; the d9d796c5 message names no 684c34b7 count)

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- **Claim 3** (`docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`): status line says 6 amber awaiting; all six are Fixed in d9d796c5.
- **Claim 15** (`docs/working/research-2026-12-01-review-fix-discipline.md:30`): "Only a split's new branch starts fresh" is the phrase A1 removed; the workflow now says any other branch starts at zero.
- **Claim 18** (`docs/working/research-2026-12-01-review-fix-discipline.md:35`): size line describes 684c34b7 (30/12); HEAD is 38 added, 20 removed (rubric 10, workflow 15, skill 11, pr-prep 2).

### Mostly Accurate
- **Claim 4** (rubric `:7`): "about 28 KB" fits pass 1's range (~27 KB), not pass 2's (~105 KB).
- **Claim 6b** (rubric `:28-33`): "Fixed in the pass-2 fix commit" — the fixing commit is now known (d9d796c5).
- **Claim 9** (`docs/reviews/override-log.md`, last row): Original verdict "Fact-check Incorrect" for a Mostly-accurate claim, disclosed in Reason; follows the efbaf62c precedent.
- **Claim 16** (research doc `:31`): the tell list omits the parsed-line class.
- **Claim 22** (research doc `:47`): A11 sits in older lines, not fix-written ones; the class still carries an example list.
- **Claim 36** (`skills/code-review/references/rubric.md:433-435`): no stated order between the record tier, the immutable exception and the Escalation Rule's 🟢→🟡 lift (A7 and C5 took different paths).
- **Claim 47** (commit 684c34b7): "pins all of the above" — settled Accepted-immutable row; not re-raised.
- **Claim 49** (commit eff35199): the "corrected" size line's numbers were already stale at eff35199; "attributed history" covered a present-tense clause (rubric C5).

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at the output path below, structured per the code-fact-check skill.
- Answered: yes — 51 claims across the ten areas the brief named, saved at `docs/reviews/code-fact-check-report-review-fix-discipline-final-r1.md`.
- Out of scope: decision 031's own text (the owner's file, unchanged by the branch); code-quality judgments; the full test gate and health check.
- Escalate: claim 36 (precedence of the record tier vs the immutable exception and the Escalation Rule) is a rule-text ambiguity a critic may want to weigh; captured execution output is in the session scratchpad, not `docs/reviews/execution-logs/`, because this pass may edit no file but the report.
- Decisions I made: treated the rubric's and research doc's record lines as claims per the brief, not tiering them (tiering is the orchestrator's); did not re-raise 684c34b7's "pins all" beyond noting the settled override row; split claim 6 because fix content (Verified) and cell form (Mostly accurate) diverge.
