Commit: 8746af78

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-text-only-review (claude-workflows)
**Scope:** `git diff main...HEAD`, full branch feat/text-only-review
**Checked:** 2026-12-28 (runs stamped 2026-12-29 UTC)
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 21
**Summary:** 12 verified, 8 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Raw output is in `/tmp/claude-1000/s/972619912921/scratchpad/fc1/`, called FC1 below. No claim matches a logged hallucination pattern.

**Main finding (claims 6a, 6b).** The replay counts both reds as kept and then assumes that pass 3 runs in both branches. One of the two reds was rated Incorrect by only one of three runs. The other two rated it Mostly accurate, which is amber. With one run, pass 3 there happens about one time in three.

---

## Claim 1: "one fact-check run, the security critic and the API-consistency critic on each pass, two passes, and a third only when the second finds a red"

**Location:** `docs/decisions/log.md:123`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 100's rule, repeated in commit 8746af78's message and in the roadmap note, against the skill and the workflow; does not establish that a session follows it.
**Legibility-target:** for-author

The agents and the third-pass rule match. "Two passes" is the maximum without a red, not the number run. The workflow keeps "the exit conditions" (`workflows/review-fix-loop.md:85`), and exit 1 says "One such pass is enough", so a clean first pass ends the loop. So does a first pass whose "fixes touch only the branch's own records". Precise version: "at most two passes, and a third only when the second finds a red". The narrowing of rows 63 and 90 is stated correctly.

**Evidence:** `workflows/review-fix-loop.md:63-87`, `skills/code-review/SKILL.md:183-193`

---

## Claim 2: "a single pass, with or without a second one after a red, keeps 20 of 36 and neither red, and `scripts/lite-review.py` alone found none of them" (row 100); "(a) and (b) come out the same, since no first pass found a red" (roadmap)

**Location:** `docs/decisions/log.md:123`, `docs/roadmap.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of both texts with the research doc and the rubrics; does not cover "about 33 of 36" (6a) or "two passes" (1).
**Legibility-target:** for-orchestrator-synthesis

Both reds are marked pass 2 in their rubrics: "fact-check 14b (pass 2)" and "Fact-check pass 2, r1 18b and r3 24a". No rubric has a pass-1 red. The candidates (a), (b) and (c) match the roadmap's own list.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-28-_feat..loop-spend-approval.md`, `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md`

---

## Claim 3: "Five merged branches whose changes outside `docs/` are Markdown and tests that pin it"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:12`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file lists of the five merges; does not judge whether each test case meets the skill's condition 2.
**Legibility-target:** for-author

This is true of four merges. The merge ecd983c8 also holds 1ff33c9f, "test(cc-memory): add the missing speed tag", and c1595c8d, "test(build-loop): accept any valid slot count in this repo's settings". Neither pins the changed text. Both came after pass 3, so the state that the three passes reviewed does fit. Precise version: "as reviewed in their three passes".

**Evidence:** `git log ecd983c8^1..ecd983c8^2`; `git diff --stat ecd983c8^1...ecd983c8^2 -- . ':!docs'`

---

## Claim 4: the findings table: 36 faults, 20/10/6 by pass, with the row IDs, and both reds in pass 2

**Location:** `docs/working/research-2026-12-28-text-only-review.md:29-40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every red and amber row of the five rubrics, its pass, and whether its fix touched text outside `docs/`; does not establish that the rubrics are complete.
**Legibility-target:** for-orchestrator-synthesis

I classified every row independently and got the same IDs. Pass 1 is 7+2+3+1+7=20, pass 2 is 4+1+2+0+3=10, and pass 3 is 4+0+0+0+2=6. The excluded rows are deferred or acknowledged (A3 and A7; A6 of the push-rule branch), or concern only a record, a commit message or a test (paraphrased — no quote available because it spans about 60 rubric rows).

**Evidence:** the five rubrics in `docs/reviews/`

---

## Claim 5: "With one fact-check run, pass 2 keeps about 9 of its 10 ... (three of three, though only one called it Incorrect; two of two) ... Pass 3 keeps about 4 of its 6"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:42-45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the share of runs that raised each fault, from the replicate reports in git; does not cover what a lower verdict does to the third pass (6a).
**Legibility-target:** for-orchestrator-synthesis

- **`feat/loop-spend-approval` R1, at 2f16eca3:** r1 claim 19b is Mostly accurate, r2 claim 13b is Mostly accurate, r3 claim 14b is Incorrect.
- **`feat/merge-entry-open-points` R1, at 95abf87e:** r1 18b and r3 24a are both Incorrect.
- **Its A13 and A14:** raised by r1 18c only and by r3 25 only.
- **Pass 3:** A18 and A19 come from r2 only. (On A18's sentence r1 said Unverifiable.) The last branch's A16 has "r1=Verified · r2=Mostly accurate · r3=Verified".

Sums: 8 + 2×0.5 = 9, and 3 + 3×(1/3) = 4.

**Evidence:** `git show 2f16eca39:docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-28-_feat..loop-spend-approval.md`; the same names at c4baf0bd8; `git show 95abf87e7:docs/reviews/code-fact-check-report-r{1,3}-2026-12-22-merge-entry-open-points.md`; the merged report at eaa51de48

---

## Claim 6a: "(d) ... | about 33 | 2 | 12.9 (49%)"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:55`; repeated in `docs/decisions/log.md:123`, `docs/roadmap.md:102`, `workflows/review-fix-loop.md:87` and the commit message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic and the replay's own model; does not predict other branches.
**Legibility-target:** for-author

20 + 9 + 4 = 33 assumes that pass 3 runs in both branches. Under (d) it runs only when the single fact-check run in pass 2 yields a red. For `feat/loop-spend-approval`, two of the three runs gave Mostly accurate, and `skills/code-review/references/rubric.md:397` puts "Mostly Accurate" under "🟡 Must Address". No critic raised a red in that pass.

By the doc's own share method, pass 3 runs there one time in three. The expected values are then:

| | As written | With the trigger's share |
|---|---|---|
| Faults kept | about 33 | about 31 (33 − 2/3 × 2.67) |
| Cost | 12.9M (49%) | about 12.0M (46%) |

Both red faults are still raised and fixed, so "2 kept" holds as faults. One of them would most likely be rated amber. Precise version: "about 31 of 36; 33 if the one run rates the first red Incorrect".

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:42-55`, `skills/code-review/references/rubric.md:397`, the reports in claim 5

---

## Claim 6b: "The fault the roadmap item names ... (A15 of `feat/loop-spend-approval`), is kept: critics raised it in pass 3, which (d) runs there"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:65-66`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether (d) reaches pass 3 on that branch; does not dispute that critics raised A15 in pass 3.
**Legibility-target:** for-author

(d) runs pass 3 there only if the one pass-2 run is the one that said Incorrect (r3). With r1's or r2's verdict the loop ends at pass 2, and A15 ships unseen. This is the fault that the roadmap says the lighter review "must not lose". Precise version: "is kept only when the single run in pass 2 rates R1 Incorrect, as one of three did". This is a doc-only Incorrect, not a code fault.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:42-45`, `docs/roadmap.md:100`, `workflows/review-fix-loop.md:82`

---

## Claim 7: the cost tables (26.0, 5.3 (20%), 12.9 (49%), and the per-pass figures)

**Location:** `docs/working/research-2026-12-28-text-only-review.md:49-55`, `:73-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 15 "Now" cells, all three totals, and the (d) cells recomputed for pass 2 of every branch, pass 1 of `review-briefs`, and pass 3 of the last branch; does not establish that weighted tokens match a bill.
**Legibility-target:** for-orchestrator-synthesis

I ran `loop-spend.py` on all the review agents, not a sample. Every "Now" cell agrees to rounding, for example 1.31, 2.70, 2.64 and 1.32, 1.84, 2.63. The sums are 26.01, 5.27 (20.3%) and 12.87 (49.5%, which rounds to 49% from the unrounded 49.48).

One small residue: the last branch's 1.84 includes the hung run, which the script prints as "0.42M+ ... at least: 1 not marked finished". That cell and the 26.0 total are therefore floors, and the doc does not say so.

Command: `python3 scripts/loop-spend.py AGENT_ID` per agent, from the worktree or FC1. The loop's exit code was not recorded, but every agent printed a `spent` line. About 2026-12-29T04:56Z.

**Evidence:** FC1/spend.log (46 agents; the push-rule, consistency and last-branch pass-3 agents were printed to the terminal only)

---

## Claim 8: "(c) was run on 2026-12-28 on the first commit of each branch ...: 3, 1, 1, 2 and 0 findings, none of them one of the 36"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:60-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the saved outputs' counts and their mismatch with the 36; does not establish which commit range or script copy was used, which the outputs do not show.
**Legibility-target:** for-orchestrator-synthesis

The saved outputs read "3 finding(s)", "1 finding(s)", "1 finding(s)", "2 finding(s)" and "FINDINGS: NONE", each with "exit 0". I compared the seven findings with the 36 rows and found no match. The nearest is `gh pr list` truncating at 30, which is not a rubric row.

**Evidence:** `/tmp/claude-1000/s/972619912921/scratchpad/lite/U1.txt` to `/tmp/claude-1000/s/972619912921/scratchpad/lite/U5.txt`

---

## Claim 9: "One ... was in text that the first pass's fix had added. The other ... was in the original text"; "In the three without, pass 3 found only green rows and faults in the records"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:57-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the origin of the two reds and the pass-3 rows; does not show that a red causes later findings (five branches).
**Legibility-target:** for-orchestrator-synthesis

Commit 1a25e7b6, the pass-1 fix, adds "session, replaces any answer line the entry holds". The first commit cbab1902 already has the `git ... log --full-history --remerge-diff` command without `--sparse`. In the other three branches, the pass-3 ambers are all research-doc or commit-message rows.

**Evidence:** `git show 1a25e7b6 -- skills`, `git show cbab1902:skills/dev-cycle/SKILL.md`, the five rubrics

---

## Claim 10: "it alone raised 78 of 391 findings in document loops ... Performance goes: by the roadmap's reading of that count, dropping it would lose 1"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:94-97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted figures and their sources; does not re-derive the count.
**Legibility-target:** for-orchestrator-synthesis

The source has "391 rows, named by one source alone {'fact': 217, 'secur': 78, 'perf': 1, 'api': 23}". The roadmap has "Dropping only performance would lose 1".

**Evidence:** `docs/working/research-2026-12-22-fix-discipline-passes.md:354`, `docs/roadmap.md:143`

---

## Claim 11: the prompt line "When the skill's "Text-only scope" section covers your branch, follow "Text-only branches" ... instead: no --loop-pass, one fact-check run a pass, fewer passes."

**Location:** `scripts/build-loop.sh:2485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the skill, the workflow and the rest of the prompt, and that the prompt carries the line; does not establish loop behaviour. "Fewer" can be three after a red in pass 2.
**Legibility-target:** for-orchestrator-synthesis

"Instead" replaces the earlier clause about `--loop-pass` and three runs. The later lines defer to "one of the exit conditions in ~/.claude/workflows/review-fix-loop.md" and state no pass count. An installed skill without the section does not cover the branch, so the full rule applies.

Command: `timeout 110 bats -f 'every review pass a run' test/scripts/build-loop-dispatch.bats`, cwd the worktree, printed `ok 1` (exit code not captured). With the clause shortened in a copy, it exits 1.

**Evidence:** `scripts/build-loop.sh:2476-2540`, FC1/mutations.log (last line)

---

## Claim 12a: "This prints `text-only`" (and `full` for anything it does not know)

**Location:** `skills/code-review/SKILL.md:166-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command under mawk 1.3.4 (gawk and busybox are not installed) on the cases below; does not cover symlinks, submodules, mode changes or a user's `diff.relative` setting being judged by content.
**Legibility-target:** for-orchestrator-synthesis

| Case | Prints |
|---|---|
| Empty diff; tests only; `.MD` | `full` |
| Deleted `.md`; a name with a space; `é.md` | `text-only` |
| Deleted `.sh` beside a `.md`; `.sh` renamed to `.md` | `full` |
| Name with a quote, newline or backslash | `full` (safe side) |
| No `main` (git fails) | nothing on stdout, exit 128 |
| This branch | `full` |

Residue where it prints `text-only` for something that is not plain text:
- a symlink `link.md` pointing to a script
- an executable `x.md` with a shebang
- a submodule named `sub.md`
- a run from a subdirectory with `diff.relative=true` set, which hides changed files outside it (without the setting it printed `full`)

Command: `bash run.sh`, cwd FC1/cmd, exit 0, 2026-12-29T04:56:06Z. In `out.txt` the cases after `submod_md` still carry the submodule; the tests-only case was rerun clean in `out2.txt` (04:57:43Z).

**Evidence:** `skills/code-review/SKILL.md:170-177`, FC1/cmd/out.txt, FC1/out2.txt

---

## Claim 12b: "Every changed file is a `.md` file outside a test folder, or a test file"

**Location:** `skills/code-review/SKILL.md:166-167`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which folders and files the two patterns treat as tests; does not judge which they should.
**Legibility-target:** for-author

"Test folder" means exactly `test/` or `tests/` in the command: `!/(^|\/)tests?\//`. `__tests__/a.md` and `testdata/a.md` print `text-only`. The "test file" pattern also takes any `_test.EXT`, so `deploy_test.sh` beside a `.md` prints `text-only`. Condition 2 can still catch these by reading. Precise version: "outside a `test/` or `tests/` folder". Same run as 12a.

**Evidence:** `skills/code-review/SKILL.md:171-175`, FC1/cmd/out.txt

---

## Claim 13: "Stage 1 runs **one** fact-check agent ... Stage 2 runs the security and API-consistency critics, both always ... Step 5 selects no contextual critic", with the matching k=1 notes elsewhere

**Location:** `skills/code-review/SKILL.md:183-195`; also `:20`, `:27`, `:316`, `:514-517`, `:1413` and `skills/code-review/references/rubric.md:35`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency among the places that set k and the critic set; does not cover `--loop-pass` (14). The `--all-critics` entry in Step 6 still describes only the Stage 1.5 gate, not its new second effect.
**Legibility-target:** for-orchestrator-synthesis

Each place that sets k names the exception, for example "k=1 on a text-only scope (decision log 100)". The new section explicitly overrides Stage 1.5 ("Stage 1.5 skips neither"). The heading `## ⏭️ Skipped Core Critics` and the loop-pass paragraph that it points to both exist.

**Evidence:** `skills/code-review/SKILL.md:255-318`, `:507-519`, `:841-898`

---

## Claim 14: "`--loop-pass` changes nothing but the Fact-Check Gate's pause, which it still skips: the pass reviews the full branch and never short-circuits"

**Location:** `skills/code-review/SKILL.md:190-191`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every use of `--loop-pass` in the skill, the rubric reference and the two workflows; does not establish which text a session follows where they disagree.
**Legibility-target:** for-author

The section overrides the range and the short-circuit by name. Two other effects of the flag are not named and still say otherwise:

- **Stage 2.5** (`:1109`): "On a `--loop-pass`, skip it too". By the new sentence, the stage would run.
- **Closing the loop** (`:148-150`): "Only the final confirming pass ... runs without `--loop-pass` ... when it is clean, it adds `Loop closed at`". Whether a clean text-only pass run with the flag closes the loop is not said.

A related gap when the flag is absent, as the workflow asks: only a `--loop-pass` run is told to remove an old `Loop closed at` line (`:132-147`). A second text-only loop on the same rubric has no such instruction. The rubric's "writes the line afresh" rule for `Fact-check runs:` rests on that same step. The send-back block fails safely here, since it compares the two SHAs.

**Evidence:** `skills/code-review/SKILL.md:132-153`, `:302-307`, `:752-837`, `:1108-1112`, `skills/code-review/references/rubric.md:22-46`

---

## Claim 15: the two new tests, "its command prints text-only for .md files and tests alone, full for anything else, and nothing when git fails" and "one fact-check run, security and API consistency always, no performance critic, and the loop's pass count in the workflow"

**Location:** `test/skills/code-review-factcheck-replication.bats:239-302`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each title names; does not establish that the rest of the rule is pinned (list below).
**Legibility-target:** for-orchestrator-synthesis

Both pass at HEAD (42 `ok` lines over three files, rc=0). Each of these edits, made in a copy, turns one red:
- dropping `--no-renames`
- dropping the `!other` test or the `text` test
- three fact-check runs instead of one
- a third pass on "any finding"
- dropping "with the same counter"

These edits leave both tests green:
- "never short-circuits" changed to "may short-circuit"
- condition 2's "A script, a hook, a fixture ..." sentence removed
- "A first or second pass is also the last" reversed
- "has an earlier last pass" removed
- pr-prep 3d's "item 1 does not apply" clause removed
- the plan-summary sentence removed

Command: `timeout 60 bats -f 'text-only scope' test/skills/code-review-factcheck-replication.bats` per edit, cwd FC1/mut (a `git archive` copy), exit codes in the log, 2026-12-29T04:57:36Z.

**Evidence:** FC1/mutations.log, FC1/mut/base.log

---

## Claim 16: "An inherited GIT_DIR or global config would send the fixture's commits elsewhere."

**Location:** `test/skills/code-review-factcheck-replication.bats:243`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the comment against the helper's own explanation; does not test every config key.
**Legibility-target:** for-author

This is right for `GIT_DIR`. For config, the helper gives a different reason: "A global or system config can name a hooks path or a signing setting, and both apply to the fixture's commits". Precise version: "an inherited GIT_DIR would send the commits elsewhere, and a global config could run its hooks or signing on them".

**Evidence:** `test/hooks/hermetic-git.bash` (header)

---

## Claim 17: "A text-only branch is the exception: fewer passes, none with `--loop-pass`, one fact-check run each"; "item 1 does not apply: run `/code-review` on the full branch"

**Location:** `workflows/pr-prep.md:159`, `:235`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers pr-prep step 3 against the workflow and the skill; does not cover sessions' behaviour. The quick reference's link is correct.
**Legibility-target:** for-author

Both sentences agree with the workflow. Step 3d's later paragraph has no exception and says the opposite: "Pass `--loop-pass` to `/code-review` on any pass you expect to be followed by a fix — i.e., every pass except the one you run to *confirm* the branch is clean" (`:243`). A text-only first pass fits that description. The harm is small, since the skill makes the flag nearly inert on this scope (14). Precise version: add the text-only exception there too.

**Evidence:** `workflows/pr-prep.md:159`, `:235-246`, `guides/pr-prep-quick-ref.md:23`

---

## Claim 18: "The last pass is the second. It is the third only when the second raised a Must Fix finding ... Everything else in this document holds, the exit conditions ... included"

**Location:** `workflows/review-fix-loop.md:73`, `:77-85`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rules walked through exits 1 to 3, the cap and the cap gate; does not cover how a session resolves the gap named below.
**Legibility-target:** for-author

| Case | Outcome under the text |
|---|---|
| Clean pass 1 | It is a confirming pass, so exit 1 ends the loop after one |
| Amber in pass 1, text fixed | Pass 2 runs and is last; its ambers, fixed, end by exit 3 |
| Red in pass 1 | Fixed, then pass 2; no third pass unless pass 2 raises a red itself |
| Red in pass 2, text fixed | Pass 3 runs and is last; its findings, fixed, end by exit 3 |
| Fixes to records only | That pass is last, exit 3; in pass 2 this holds even after a red |
| Fix adds a script | The next pass runs under the full rules, same counter |

The gap: a last pass at 2 where no exit holds, for example an open amber with an empty `Author note`, or a pass-1 red still open that pass 2 did not raise again. The gate is keyed to pass 3: "If none of these conditions holds at the end of iteration 3, you have hit the cap" (`:75`). So the text gives neither another pass nor a cap decision. Precise version: say that the gate applies at the end of the text-only loop's last pass.

**Evidence:** `workflows/review-fix-loop.md:28-87`, the "Iteration 4" section

---

## Claim 19: "one pass found 20 of the 36 ... and neither of the two red ones, which the second pass found ... for about half the review tokens. It was chosen with those five branches in view"

**Location:** `workflows/review-fix-loop.md:87`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these figures and the caveat; "about 33 of the 36" in the same paragraph is claim 6a.
**Legibility-target:** for-orchestrator-synthesis

The figures match the research doc and my recount (claims 4 and 7). The research doc says the same of the choice: "(d) was chosen after seeing them".

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:47-55`, `:85`

---

## Claims Requiring Attention

### Incorrect
- **Claim 6b** (`docs/working/research-2026-12-28-text-only-review.md:65-66`): A15 "is kept" holds only if the single pass-2 run rates R1 Incorrect, which one of three runs did. Doc-only.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`docs/decisions/log.md:123`, the roadmap note, the commit message): "two passes" should be "at most two"; a clean first pass ends the loop.
- **Claim 3** (`docs/working/research-2026-12-28-text-only-review.md:12`): one merge also has two unrelated test edits, made after its pass 3.
- **Claim 6a** (same doc `:55`, and four copies of the figure): with the third-pass trigger's share counted, about 31 of 36 for 46%, not 33 for 49%.
- **Claim 12b** (`skills/code-review/SKILL.md:166-167`): "test folder" is only `test/` and `tests/`, and `*_test.sh` counts as a test file.
- **Claim 14** (`skills/code-review/SKILL.md:190-191`): Stage 2.5's `--loop-pass` skip and the `Loop closed at` rules are not reconciled.
- **Claim 16** (`test/skills/code-review-factcheck-replication.bats:243`): the reason given for global config is not the real one.
- **Claim 17** (`workflows/pr-prep.md:243`): the "Pass `--loop-pass`" paragraph lacks the text-only exception.
- **Claim 18** (`workflows/review-fix-loop.md:75-85`): no gate is defined when a text-only loop's last pass, the second, meets no exit.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** a report structured per the code-fact-check skill, returned in full, covering the seven named claim groups.
- **Answered:** all seven. (1) 12a, 12b. (2) 13, 14, 17. (3) 18. (4) 11. (5) 3 to 10. (6) 1, 2. (7) 15. All review-agent costs were recomputed, not a sample.
- **Out of scope:** whether the rule is a good trade; gawk and busybox awk (not installed); the 391-row count itself; whether sessions follow the text. No file in the worktree was changed.
- **Escalate:**
  - To the orchestrator: 6a and 6b bear on the design. The third pass depends on one fact-check run's severity rating, the judgment that `skills/code-review/SKILL.md` Stage 1 ("Why three") calls "a coin flip" for a single sample.
  - To security-reviewer: 12a's residue. A symlink, an executable `.md`, a submodule named `.md`, or `diff.relative=true` each print `text-only`.
  - To api-consistency-reviewer: 14 and 17, the places where `--loop-pass` still means something else.
  - To test-strategy, if it runs: the unpinned edits listed in 15.
