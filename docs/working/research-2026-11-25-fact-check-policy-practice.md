# Research: does code review run the number of fact-check passes the owner set?

- **Goal**: Count the fact-check runs each review pass used in the last ten build-loop merges that changed code, compare them with the recorded policy, and say "follows" or where practice differs.
- **Problem framing**: The owner saw three fact-check runs on every review pass and the policy asks for fewer, so runs beyond the policy would be wasted tokens in every loop. Considered and discarded: "the written rules contradict the policy" (an earlier audit read them and found they agree; section 1 confirms that for fix rounds and the final pass).
- **Project state**: research only, one doc and no code · standalone, the first step of the roadmap item "Read whether code review follows the fact-check policy the owner set" · not blocked (cite: docs/working/briefs/2026-11-25-fact-check-policy-practice.md)
- **Task status**: complete (counted, reviewed; one question for the owner, with a tentative pick)

Words used here. A **pass** is one review round over a branch. A **fact-check run** is one agent running the `code-fact-check` skill, which checks the claims in comments, docs and commit messages against the code. The code-review skill (`skills/code-review/SKILL.md`) starts each pass with one or three such runs and then sends out a panel of critics (security, performance and others). A **build loop** is an agent that builds one brief on its own branch; `scripts/build-loop.sh` merges the branch and marks the merge commit with a `Build-loop-gate:` trailer.

## Answer

Practice does not follow the policy, and it differs in the opposite direction from the one the owner reported.

- **No loop in the sample ran more fact-check runs than the policy.** Three runs appear in one pass of one merge out of ten.
- **Nine of the ten loops did not run the code-review skill at all.** Each pass was one reviewer agent briefed by hand: no separate fact-check run, no critic panel.
- **None of the ten ran the final confirming pass at three runs**, which the owner chose on 2026-09-28 (Q-087, the question on how many runs the final pass should make).
- The one loop that did run the fact-check stage used three runs on the first pass and one on the fix round, then stopped. Its rubric says the final pass was not run.
- The written rules agree with the policy for fix rounds and the final pass. They do not say "three on the first pass", which is how the roadmap item, the Ideas audit and this work's brief state the policy. Section 1 has the detail.

So the Idea's cost worry (runs beyond the policy) is not what happens. What happens costs less than the policy and delivers less of it. Whether that is acceptable is the owner's call; the question is at the end of section 6.

## 1. The policy, and where it is written

### In my words

Inside a review-fix loop, every pass except the last makes **one** fact-check run. The last pass, the one run to confirm the branch is clean, makes **three**, merged by taking the most severe verdict. A review outside a loop also makes three. The switch is the `--loop-pass` flag on `/code-review`: with it, one run; without it, three.

### Lines it comes from

| Source | Lines | What it says |
|---|---|---|
| Decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`) | 99, 105-108 | The chosen bundle C2: one run per pass ("k=1"), two clean passes in a row before merge, and a cheap drift check on each fix commit. |
| Decision 031 | 138-147 | One run per pass is safe only when paired with the two-clean-passes rule. |
| Decision 031 | 28-31 | Amended 2026-09-28: one run now applies only to `--loop-pass` passes; the final confirming pass makes three. |
| Decision log row 63 (`docs/decisions/log.md:86`) | whole row | "A review-fix loop's final confirming pass runs the fact-check at k=3 (merged most-severe-wins), not decision 031's k=1. `--loop-pass` passes stay k=1. The final pass is the one run without `--loop-pass`; the flag alone sets k". The owner's answer to Q-087, accepting about 300k more tokens per loop. |
| Decision log row 32 (`docs/decisions/log.md:58`) | whole row | The one-row summary of 031: "(K) drop fact-check to k=1 per pass". |

### Where the skill and the workflows state it

The search the brief names, `rg -n 'k=|replicate' skills/code-review/ workflows/review-fix-loop.md workflows/pr-prep.md`, has, among its matches, the rule at `SKILL.md` lines 20, 132-133, 259, 449-461 and 1300-1301 and at `pr-prep.md:259`; it matches nothing in `review-fix-loop.md`. The other rows below come from reading around those lines, and the bats file from the log row's pointer to it [observed]:

| File | Lines | Statement |
|---|---|---|
| `skills/code-review/SKILL.md` | 20 | Three parallel runs; one on `--loop-pass` passes; three on the loop's final confirming pass. |
| `skills/code-review/SKILL.md` | 448-461 | The rule in full. "The **k=3 protocol below applies to every run without `--loop-pass`**"; "The flag alone sets k". |
| `skills/code-review/SKILL.md` | 126-129 | "Only the final confirming pass (the one run to declare the branch clean) runs without `--loop-pass`"; every earlier pass takes the flag. |
| `skills/code-review/SKILL.md` | 246-251 | `--loop-pass` is set "for every pass except the terminal clean check". |
| `skills/code-review/SKILL.md` | 259, 1300-1302 | Agent count: three fact-check runs, or one on a `--loop-pass`. |
| `workflows/pr-prep.md` | 259 | Fix rounds run `/code-review --loop-pass --range <sha>..HEAD`; the flag "also sets the fact-check replicate count", and the skill owns the number. |
| `workflows/pr-prep.md` | 265-268 | Pass `--loop-pass` "on any pass you expect to be followed by a fix"; run the final confirmation without it. |
| `workflows/review-fix-loop.md` | 8 | States no number; it says the skill owns `--loop-pass`. |
| `test/skills/code-review-factcheck-replication.bats` | 142-158 | Pins the skill text: one run on loop passes, three on every run without the flag. |

### The audit's "the written rules agree": confirmed, with one correction

The Ideas audit (`docs/working/research-2026-11-25-roadmap-ideas-audit.md:124`) said the written rules agree with each other. For **fix rounds (one run)** and **the final pass (three runs)** that is right: the decision, the log row, the skill and pr-prep say the same thing [observed].

The correction is the **first pass**. Three statements of the policy disagree about it:

| Who states it | First pass | Fix rounds | Final pass |
|---|---|---|---|
| The record: decision 031, log row 63 and the skill | one, when run with `--loop-pass` as the skill says every pass but the last is | one | three |
| The owner's note of 2026-10-20 (`docs/human-author/feedback-10-20-26.txt:13`, untracked, in the main checkout) | three ("k=3 only on the initial fact check") | one | "a clean loop iteration required at the end", no number given |
| The roadmap item (`docs/roadmap.md:45`), the Ideas audit (line 354) and this work's brief | three | one | three |

No line in decision 031 or row 63 gives the first pass three runs. The first pass gets three only when it is run without the flag, and one line leaves room for that: pr-prep step 3a (`workflows/pr-prep.md:181`) names the first review as a bare `/code-review`, with no flag. So the written rules do not contradict the policy, but they do not carry "three on the first pass" either, and loops that run the skill have done it both ways (section 3). Which first-pass number is meant is part of the re-evaluation the owner deferred, so this doc records the difference and does not settle it.

The verdicts in section 2 do not depend on which statement is used: every merge in the sample is short of all three.

## 2. The last ten build-loop merges that changed code

### How the ten were chosen

`git log --first-parent --merges --grep='^Build-loop-gate:' 914cec89` lists 136 build-loop merges on main. A merge "changed code" here when it changed at least one path outside `docs/` (100 of the 136). Walking back from the newest:

- **Skipped as docs-only (1):** 61041892 `docs/roadmap-ideas-audit`, which changed two files under `docs/working/`.
- **Counted (10):** the next ten, rows 1 to 10 below.
- **Three more rows (11 to 13)** are given because three of the ten changed no program code: row 1 changed five test stamp files, row 5 an egress allowlist and a guide, row 6 one line of a guide. A reader who would drop those can read rows 2 to 4 and 7 to 13 as the ten. The verdict is the same either way.

### How runs were counted

The brief expected to count from fact-check report files under `docs/reviews/`, named by pass. **None of these thirteen merges added one** [observed: `git diff --name-only --diff-filter=A <merge>^1 <merge> -- docs/reviews` lists at most a rubric]. The last build-loop merge that added fact-check report files is from 2026-11-19. Since 1f244424 (2026-11-19, merged in acbff6c6) the build loop's own instructions tell review agents to return their report "in its final message, not as a file", so the counts below come from each loop's rubric (the review summary it commits under `docs/reviews/`) and from the review section of its research doc. The numbers are what the loop wrote down, not files I could count.

"0" means no agent ran as a fact-check: the pass was one general reviewer. Where that reviewer's stated remit included checking comments or docs against the code, the row says so.

| # | Merge, branch | First pass | Fix rounds | Final pass at three | Counted from | Verdict |
|---|---|---|---|---|---|---|
| 1 | fb75ff9e `fix/restamp-test-strategy-reports` | 3 | 1 | not run | rubric `code-review-rubric-2026-11-25-restamp-test-strategy-reports.md:8` | Differs: fewer. The final pass was skipped. |
| 2 | 33abb585 `feat/board-answer-file` | 0 (one reviewer; remit included docs against code) | 0, 0 (one reviewer each) | not run | rubric `code-review-rubric-2026-11-24-feat-board-answer-file.md:8`; research doc lines 47, 48, 62 | Differs: fewer. No fact-check stage, no final pass. |
| 3 | 8d89a32b `feat/board-html` | 0 (one reviewer; docs against code) | 0 (the same reviewer) | not run | rubric `code-review-rubric-2026-11-24-feat-board-html.md:8`; research doc lines 62, 64 | Differs: fewer. Same as row 2. |
| 4 | 7df8055c `refactor/board-split` | 0 (one reviewer) | 0 (one reviewer) | not run | rubric `code-review-rubric-2026-11-23-board-split.md:3-6`; research doc lines 55, 69 | Differs: fewer. Same as row 2. |
| 5 | 65c65bc5 `fix/egress-android-probe-results` | 1 ("One fact-check review") | none; the fixes were not re-reviewed | not run | research doc line 17; no rubric | Differs: fewer. One run, no later pass. |
| 6 | f96bdadd `docs/validation-gates-literal-pathspecs` | 0 (one reviewer) | 0 (a "Round 2" re-check of the wording fix; who ran it is not stated) | not run | research doc lines 45-46; no rubric | Differs: fewer. |
| 7 | 58efb632 `fix/report-findings-f8-f12` | 0 (one reviewer) | 0 (the same reviewer) | not run | rubric `code-review-rubric-2026-11-20-report-findings-f8-f12.md:6-8`; research doc lines 53, 55 | Differs: fewer. |
| 8 | b62a25c2 `fix/head-readers-set-e` | 0 (one reviewer; claims in comments and the research doc) | none; two fix commits not re-reviewed | not run | rubric `head-readers-set-e-code-review-rubric-2026-11-20.md:3-6`; research doc line 73 | Differs: fewer. |
| 9 | f68df711 `fix/board-weekly-future-date` | 0 (one reviewer who "covered code-fact-check", security, performance and tests) | 0, 0 (one reviewer each) | not run | rubric `code-review-rubric-2026-11-20-board-weekly-future-date.md:3-6` | Differs: fewer. |
| 10 | 3422221b `feat/answers-file-route` | 0 ("one fresh general-purpose reviewer, single pass (k=1), no sub-critic panel"; comment accuracy) | 0 (a second reviewer) | not run | rubric `code-review-rubric-2026-11-20-answers-file-route.md:5` | Differs: fewer. |
| 11 | 7e0e6ce3 `fix/ingest-project-rename` | 0 (one reviewer) | 0 (one reviewer) | not run | rubric `code-review-rubric-2026-11-20-ingest-project-rename.md:3-6` | Differs: fewer. |
| 12 | 40e34124 `fix/questions-check-section` | 0 ("a general-purpose code review of the diff") | none | not run | research doc line 31; no rubric | Differs: fewer. |
| 13 | 9080c90e `fix/six-still-true-rows` | 0 (one reviewer "doing fact-check, security and test review in compact form") | 0 (one reviewer) | not run | rubric `code-review-rubric-2026-11-20-six-still-true-rows.md:6` | Differs: fewer. |

The research docs cited are `docs/working/research-<brief name>.md` for each branch; the brief name is the value of the merge's `Build-loop-gate:` trailer.

### Verdict

- **Follows: 0 of 10.** (0 of 13 with the extra rows.)
- **More runs than the policy: 0 of 10.** The owner's "always three" appears in one pass (row 1, first pass).
- **Fewer runs: 10 of 10.** In nine, no pass had a separate fact-check run or a critic panel; the pass was one reviewer. Row 5 calls its single reviewer a fact-check.
- **Final pass skipped: 10 of 10.** No loop ran a confirming pass at three runs.

Read as generously as the text allows: if the one reviewer is counted as the pass's one fact-check run wherever the rubric or research doc says it checked claims against the code (rows 2, 3, 5, 8, 9, 10), then rows 2, 3, 9 and 10 match the record's "one run" on the first pass and on each reviewed fix round in number (each of the four then ended on a last small fix that no reviewer read), though not in kind (one combined reader, not a fact-check agent followed by critics). Rows 5 and 8 match on the first pass only, since their fixes were not re-reviewed. All six still lack the final pass.

### What the loops' own notes say

Row 1, the only loop that ran the fact-check stage, explains its skipped final pass (rubric line 8):

> Not run: a second full k=3 pass after dbe5ea1b, which changes four lines of the research doc and no stamp.

Row 10 states the departure and gives no reason (rubric line 5):

> Iteration 1: one fresh general-purpose reviewer, single pass (k=1), no sub-critic panel.

The other eight describe one reviewer per pass and do not say it differs from the skill. Three earlier build-loop rubrics do give reasons (the 15th, 20th and 42nd code merges counting back, where the sample is the first ten), and each reason is the size or the kind of the diff:

- 401b5670 `fix/digest-log-encoding` (`code-review-rubric-2026-11-20-digest-log-encoding.md:6`): "The diff adds one config pair to `HARDEN` and drops one per-call flag, so the full parallel critic set was not dispatched (S2)." S2 is the line of `docs/constraints.md` that says to add no new mandatory agent dispatch per pass unless the design states the measured delta and why it pays; every build loop is given the constraints with its instructions.
- 9e27a4ea `feat/codify-trial-set-2` (`code-review-rubric-2026-11-20-codify-trial-set-2.md:15`): "Departures from `code-review`: one reader per pass, not the full panel; security, performance and architecture critics were not dispatched, since nothing reads input, runs or computes a path."
- acbff6c6 `fix/loop-wait-rule` (`code-review-rubric-2026-11-20-fix-loop-wait-rule.md:5`): "one fresh general-purpose reviewer, single pass (k=1), no sub-critic panel: a prompt-text change to one heredoc line plus its test".

Why most loops review this way is not established [inferred]: the notes that give a reason point at small diffs and at S2, and no rule in pr-prep, the review-fix loop or the skill allows a one-reviewer pass in place of `/code-review` (`rg -n -i 'small diff|fast path|lightweight|one reviewer|single reviewer'` over `workflows/pr-prep.md`, `workflows/review-fix-loop.md` and `skills/code-review/SKILL.md` finds one unrelated line, `pr-prep.md:523` on a follow-up step, and no such rule).

## 3. For contrast: build loops that did run the fact-check stage

These are the sixteen earlier build-loop merges whose branch added fact-check report files, or whose rubric says how many fact-check runs its passes made (found by a text search of the rubrics those merges added or changed for "replicate" and "k=3", then read; a seventeenth match, 2a71904f, was an older rubric its branch edited, and its own review was one reviewer per round). For the rows marked "files", each report's `**Replication:**` and `Commit:` header lines were read and the order of the reviewed commits checked with `git merge-base --is-ancestor`. "One reader" is a single general reviewer, as in section 2.

| Merge, branch (merge date) | First pass | Later passes before the final | Final pass at three | Counted from |
|---|---|---|---|---|
| 7a5b4f4a `fix/exit-scan-r6-hookspath` (10-28) | 1 | 1 | yes | files `r6-hookspath-p1…`, `p2…`, `p3…-r1..r3` |
| 3a663f88 `test/q089-source-guard-narrow` (11-05) | 1 | none | yes | files `code-fact-check-report-q089-source-guard*.md` |
| aeab6745 `refactor/d6-block-into-image` (11-06) | 1 | 1 | yes | files `…2026-11-05-d6-block-into-image.md`: base, `i2`, `final-r1..r3` |
| 85080263 `refactor/free-merged-loop-worktrees` (11-06) | 1 | none | yes | rubric `code-review-rubric-2026-11-06-refactor-free-merged-loop-worktrees.md:8` |
| 771c84e8 `feat/owner-entry-gloss-rule` (11-06) | 3 | 1 | yes, then 1 on that pass's own fixes | rubric `code-review-rubric-2026-11-06-feat-owner-entry-gloss-rule.md:8` |
| 3dbf43cb `feat/codify-trial-practices` (11-07) | 1 | none | no: the confirming pass (pass 2) was one reader, "at k=1, not k=3"; then a delta review of the last fix (pass 3, count not stated) | rubric `code-review-rubric-2026-11-06-codify-trial-practices.md:11-14` |
| 9d6d6101 `test/confine-tests-bats` (11-10) | 1 | none | yes, then 1 on that pass's own fixes | files `…2026-11-10-confine-tests-bats.md`: base, `final-r1..r3`, `i3` |
| b0ebed19 `fix/confine-tests-dash-and-fallback` (11-10) | 1 | none | yes, then 1 on that pass's own fixes | files `…2026-11-10-confine-tests-dash-and-fallback.md`: base, `final-r1..r3`, `i3` |
| 1f14e270 `fix/dev-cycle-skill-held-fixes` (11-11) | 1 | one reader, one reader | no: "fact-check ran at k=1, not k=3" | rubric `code-review-rubric-2026-11-10-dev-cycle-skill-held-fixes.md:30-34` |
| 1b50402c `feat/merge-rubric-gate` (11-17) | 3 | pass 2 not stated; pass 3: 3; pass 4: 1; pass 5: one reader | no pass after the last fix | rubric `code-review-rubric-2026-11-14-merge-rubric-gate.md:6-8` |
| 723fae67 `fix/auto-send-back` (11-19) | 1 | 3, then 1 | no pass after the last fix | rubric `code-review-rubric-2026-11-19-fix-auto-send-back.md:6` ("Fact-check passes: k=1, k=3, k=1") |
| 358c2332 `measure/a8-token-measurement` (11-19) | 3 | 1, 1 | not run | files `…2026-11-19-a8*.md`: `r1..r3`, `pass2`, `pass3` |
| eddcaf16 `measure/a8-settling-runs` (11-19) | 3 | 1 | not run | files `…2026-11-19-a8-settling*.md`: `r1..r3`, `pass2` |
| 9e89a31e `measure/a8-cache-probe` (11-19) | 3 | 1, 1 | not run | files `…2026-11-19-measure-a8-cache-probe*.md`: `r1..r3`, `pass2`, `pass3` |
| 61122f34 `fix/guard-worktree-taint` (11-20, reviewed 11-19) | 3 | 1 | yes | rubrics `code-review-rubric-2026-11-19-guard-worktree-taint-pass1.md:6`, `-pass2.md:7`, `code-review-rubric-2026-11-19-fix-guard-worktree-taint.md:2,109` |
| 24d9ba2a `feat/out-of-loop-landings` (11-20) | 3 | a "narrow re-review", count not stated | not run | rubric `code-review-rubric-2026-11-20-out-of-loop-landings.md:4-6` |

What this shows [observed]:

- **Fix rounds made one run.** Three runs after the first pass appear only as a final pass, or in two loops (the middle pass of 723fae67 and pass 3 of 1b50402c) as a pass that was followed by more fixes; whether those two were meant as final passes is not stated [inferred].
- **The first pass is done both ways:** one run in nine of the sixteen, three in seven. That is the gap in the written rules that section 1 describes.
- **The final pass at three was run in eight of the sixteen,** the last one reviewed on 2026-11-19 (61122f34). Six of those eight have the record's shape (one run on each earlier pass, three on the confirming pass), and two of the six (9d6d6101, b0ebed19) then made one more run on that pass's own fixes; the other two of the eight made three on the first pass as well.
- The three `a8` loops, like row 1 of section 2, share another shape: three first, one after, no final pass at three. That is the shape in the owner's note. 24d9ba2a also made three first and ran no final pass; the count of its re-review is not stated.

The owner's note is from 2026-10-20 and these rows start on 2026-10-28, so this doc cannot say what the owner saw then. It can say that no build loop in these sixteen, or in section 2's thirteen, made three runs on every pass.

## 4. What would bring practice back, and what it would cost

Not built; the brief asks only for the description.

- **A sentence where loops read it.** The build loop's instructions (`scripts/build-loop.sh:2151`) say "its review-fix loop"; they could say that each pass is a `/code-review` run, with `--loop-pass` on every pass but the confirming one. Cost: one line of prompt, and every build loop's review rises from one reviewer per pass to full skill passes. The last per-pass measurement (decision 031, lines 59-61, August, on an earlier model) put a full pass at about 0.8 to 1.1M tokens, and review agents are already 36% to 43% of a build loop's tokens (`docs/working/research-2026-11-11-cycle-token-cost.md:248-250`). A later figure, reported and not re-measured here: the roadmap Idea "Size a brief against what its review costs" (`docs/roadmap.md:179-180`) records that three small units on 2026-11-10 each spent 1.3M to 2.0M subagent tokens on review; the Idea does not name the units, but the two build-loop code merges of that day both ran the skill's passes (9d6d6101 and b0ebed19, section 3). Prose has also already failed here: pr-prep names `/code-review` and nine of ten loops did not run it.
- **A count the gate could print.** The merge-time rubric check (`scripts/lib/rubric-check.sh`, advisory, run by `scripts/build-loop.sh --check` and `--merge`) could read one fixed line from the rubric, for example `Fact-check runs: 1, 1, 3`, and print it in the merge entry, or say that the line is missing. Cost: about 30 lines of shell and its bats cases, one line in the rubric format (`skills/code-review/references/rubric.md`), and no extra review tokens. It makes practice visible at every merge; it does not change it, and the line is the loop's own report.

Both touch files that need the owner's review (`scripts/build-loop.sh` and `scripts/lib/` are the gate's own code, which is on the self-merge floor, and `workflows/` is on this repo's "Self-merge never" line, `docs/dev-cycle.md:11`), and the first raises spend by an amount nobody has measured on the current model. Neither should be built before the owner says which practice is wanted (section 6).

## 5. Design choice: which next step to suggest

One choice here has three or more workable options, so it went through the divergent-design steps (`workflows/divergent-design.md`), seeded with `docs/constraints.md` as quoted in this loop's instructions.

**Candidates.** 0: do nothing more, close the item (decision 031 and row 63 stand as written). 1: a sentence in the build loop's instructions that names `/code-review` and its flag for each pass. 2: a sentence in pr-prep 3a that puts the flag on the first pass. 3: a fixed "Fact-check runs:" rubric line that the merge-time rubric check prints. 4: the gate refuses a merge whose rubric shows no final pass at three. 5: write today's practice down as the rule (one reviewer per pass for small units). 6: ask the owner now and hold practice as it is. 7: run the deferred re-evaluation now (measure a skill pass against one reviewer on the current model). 8: close, and add the finding to the deferred re-evaluation's roadmap line with no question. 9: reword constraint S2 so it cannot be read as leave to drop the panel. 10: run the full skill at three runs on every pass (ideal if tokens were free). 11: delete the policy text, since loops do not follow it (naive).

**Constraints.**

- C1, hard (the brief's criterion 5 and the owner's deferral of 2026-10-20): no fact-check number and no review rule changes, and no measurement run starts, without the owner's answer. success: the suggested step's diff touches no `k=` text in `skills/code-review/SKILL.md`, adds nothing under `runs/`, and any rule change cites a Q-ID.
- C2, hard (repo H4: a blocking gate keys on something re-checkable from the artifact; this doc's reading is that a line a loop writes about its own review is not re-checkable in that sense): success: no new refusal in `scripts/build-loop.sh` keyed on a line the loop writes about itself.
- C3, hard (this loop's instructions: never wait for an answer): success: the branch ends on a ready marker and the dev cycle can act on the next step with no answer in hand.
- Soft: repo S2 (no new mandatory dispatch per pass without a measured delta), S3 (reuse the existing mechanism), S4 (mechanical steps in scripts, not prose), S5 (motive first; the status quo is valid), S7 (measure before budgeting), S10 (the owner's attention last).

**Match and prune.**

| # | C1 | C2 | C3 | Covers the gap | Note |
|---|---|---|---|---|---|
| 0 / 8 close, fold in | ✓ | ✓ | ✓ | ~ | Answers the Idea; the gap stays unseen by the owner. |
| 1 instruction sentence | ~ | ✓ | ✓ | ~ | Restores a recorded rule, at an unmeasured cost (S7, S2), by prose that already failed (S4). |
| 2 pr-prep first-pass flag | ~ | ✓ | ✓ | ✗ | Fixes a rule nine of ten loops never reach. |
| 3 printed count | ✓ | ✓ | ✓ | ~ | Shows practice, does not change it; what to count depends on the owner's answer. |
| 4 gate refusal | ✓ | ⚠ | ✓ | ✓ | Blocks on a self-report. |
| 5 write practice down | ⚠ | ✓ | ✓ | ✓ | A rule change only the owner can make. |
| 6 ask and hold | ✓ | ✓ | ✓ | ✓ | One owner judgment. |
| 7 re-evaluate now | ⚠ | ✓ | ✓ | ✓ | A measurement run the owner must be asked about first. |
| 9 reword S2 | ✓ | ✓ | ✓ | ~ | `docs/constraints.md` is the owner's record; the evidence is one rubric. |
| 10, 11 | ⚠ | ✓ | ✓ | ✗ | Each changes the numbers. |

**Survivors and tradeoffs.**

| Approach | Effort | Risk | Covers | Key downside |
|---|---|---|---|---|
| A. Close and fold into the deferred re-evaluation (0 / 8) | none | The owner keeps a wrong picture: the note says "always three", practice is "almost never" | The Idea's question only | The deferred item has no date, so the fact may sit unread |
| B. Ask the owner now; hold practice meanwhile (6) | one question entry | Spends one owner judgment | Both the practice and the first-pass wording get an owner's answer | Attention |
| C. Restore now (1, with 3 as its check) | about a day; a brief the owner must approve | Raises every loop's review spend, unmeasured, days before a re-evaluation that may cut it | The practice, if loops obey | Cost, and work that may be thrown away |

Hypotheses. A: the re-evaluation is asked within a month and uses this doc; counter-evidence is the item still deferred, unasked, at the next Ideas audit. B: the owner answers with one row number within two weeks; counter-evidence is a question back, or no answer in that time. C: at least eight of the next ten code merges show a final pass at three; counter-evidence is fewer than five, or loops citing S2 again.

**Stress tests.**

- *Boring alternative* (against 3 and C): the count line can wait, because this doc's two commands re-run in minutes; and what to count depends on the answer. Candidate 3 became a rider on the owner choosing "restore", not a step of its own.
- *Invert the thesis* (argue for C over B): the policy is already the owner's decision, so following it should need no permission. What survives: that is true of one loop following the rule. C is a different act, raising every loop's spend through files the owner must approve at merge anyway. So C costs the owner one answer too, later and with less in front of them.
- *Revealed preferences*: loops choose one reviewer and give small diffs and S2 as the reason; the owner's note worries about too many runs, and recalls a cheaper policy than the record holds. Both lean away from C.

**Decision: Path C of the workflow (no clear winner, no one to ask in this run).** B and A are within one cell of each other. The axis is spending one owner judgment now against leaving a picture the owner reported themself uncorrected. S10 favours A; the brief's own wording ("deferred until the owner is asked") and the fact that the report came from the owner favour B. Tentative pick: **hold practice as it is and build nothing**, with the question below for the dev cycle to file. Tiebreaker: holding costs nothing and closes off none of the other rows.

See alternatives considered → Pruned candidates.

**Pruned candidates and why.** Each entry is `[candidate]: reason`; later design passes on review cost can grep this. `Prior pruning grep: decision 031's pruned list matched (keywords fact-check, k=, replicate): [C3 T-on + k1 + 1-clean], [C4 T-on + k3 + 2-clean + lite-every-round] and [K=2] carried from 031-review-loop-tier-and-factcheck-policy, not re-proposed; candidate 10 here is close to C4 and is pruned again below.` `[2]: fixes the first-pass wording, which nine of ten loops never reach. [4]: fails C2, a refusal keyed on the loop's own report. [5], [7]: fail C1 as agent actions; kept as rows the owner can pick. [9]: one rubric cites S2, too thin to reword the owner's record; flagged to the dev cycle. [10], [11]: fail C1. [3]: not a step of its own; a rider on "restore". [C restore now]: unmeasured cost through owner-reviewed files; dominated by asking first.`

**Revisit triggers.** `if a merged behavioural or security defect is traced to a claim a fact-check run would have checked. if the owner's answer picks restore or codify. if the next ten code merges again show no final pass at three and no owner answer after 14 days.`

### Smaller choices, one line each

- **What "changed code" means.** Any path outside `docs/`, with three spare rows for a stricter reading; the stricter reading needs a judgment per file and gives the same verdict.
- **What counts as a fact-check run.** An agent run as a fact-check, by the loop's own description; a general reviewer who also checked claims is noted in the row, not counted, and the generous count is given beside the verdict.
- **Which statement of the policy to grade against.** The record (decision 031, row 63), as the brief's first criterion directs; the verdicts are the same under the other two.
- **A rubric file for this branch.** Not written: the brief says the research doc is the whole output, so this branch's review record is the section below.

## 6. Question for the owner (for the dev cycle to file)

Build loops mostly do not run the code-review skill: in the last ten code merges, nine reviewed each pass with one hand-briefed reviewer, and none ran the final pass at three fact-check runs that you chose in Q-087 (how many runs the final pass makes). Nothing ran more than the policy. What should build loops do?

Q-087's answer is decision-log row 63 (`docs/decisions/log.md:86`). "Re-evaluation" below is the one you deferred on 2026-10-20: whether three is the right number, and what the lite review is worth on the current model. The cost figure in row [2] is from decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md:59-61`).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Hold** (tentative pick) | Change nothing now; this finding goes into the deferred re-evaluation | None | Loops keep merging on one reviewer's read, below the recorded policy, until that re-evaluation is run |
| **[2] Restore the recorded policy** | Loop instructions name `/code-review` for every pass; the merge check prints the runs per pass | One merge to approve; more review tokens per loop (last measured in August at 0.8 to 1.1M per full pass) | Tokens spent on passes the re-evaluation may then cut |
| **[3] Make today's practice the rule** | pr-prep says a small unit may be reviewed by one reviewer per pass; the skill's counts apply above a size line | One merge to approve | Small units never get a replicated fact-check or a critic panel |
| **[4] Run the re-evaluation now** | Measure a skill pass against one reviewer on the current model, then choose | A measurement run's tokens, and one more answer after it | The run costs more than the choice was worth |

- **Overlap:** an open entry already asks part of this. Q-376 (the entry of 2026-11-25 on twenty-eight roadmap Ideas that need the owner) has a line B4, "should a small unit get a lighter review?", with park as its default. This finding is that small units already get one. Row [3] here is a yes to B4.
- **Interim:** [1]. Tiebreaker: holding costs nothing and closes off none of the other rows.
- **If the answer differs:** nothing is redone; [2] and [3] each become one brief (section "For the dev cycle").

## Research notes

### What exists

- The policy's record: decision 031 and decision-log rows 32 and 63 (section 1), and row 60 (`docs/decisions/log.md:83`), which among other things made loop passes review only the change since the last pass [observed].
- The skill's rule and its pin: `skills/code-review/SKILL.md` and `test/skills/code-review-factcheck-replication.bats` (section 1) [observed].
- The loop's step order: `workflows/pr-prep.md` step 3 (3a names `/code-review`; 3d names the flag for fix rounds and the confirming pass) [observed].
- What a build loop is told: the instructions heredoc in `scripts/build-loop.sh` near line 2151 ("then pr-prep's failure-pattern advisory (its Step 0) and its review-fix loop") and line 2164 (reports come back as messages) [observed].
- What reads a rubric at merge: `scripts/lib/rubric-check.sh`, advisory; it reads the red and amber tables and no run count [observed]. Gate 1h in `scripts/self-improvement.sh` (near line 1695) reads a fact-check report's `**Replication:**` field for a different loop, the self-improvement script [observed, not traced further].

### Invariants

- This work changes no code, test, skill, workflow or instruction file, and runs nothing but `git`, `rg` and file reads (the brief's criterion 6) [observed: the branch diff is this doc and, in the branch's last change, the brief's Status line].
- It does not judge whether three is the right number or what the lite review is worth (criterion 5).

### Prior art

- The Ideas audit (`docs/working/research-2026-11-25-roadmap-ideas-audit.md`, lines 124 and 354) read the written rules and noted that "few rubrics record it, and two say the loop ran one reviewer with no panel". This doc is the count that note asked for.
- The review-gap audit and its follow-ups (`docs/working/research-2026-11-13-review-gap-audit.md`, `research-2026-11-20-review-gap-ba-compare.md`) read rubric rows, not how many agents a pass used.

### Gotchas

Failure-pattern grep: FP-064, FP-083, FP-088, FP-188 (see Prior failures section)

- The counting method the brief names (report files named by pass) stopped working on 2026-11-19: loops no longer commit those files. Any later read of this question has the rubric's prose and nothing else, unless a count line is added.
- A rubric named `code-review-rubric-…` does not mean the code-review skill ran. Of the ten in section 2, eight added a rubric; seven of those carry that name over one-reviewer passes (rows 2, 3, 4, 7, 8, 9 and 10; row 8's file puts the brief's name first).
- The wider tallies in this doc that rest on a text match are marked as such; only the per-row counts were read line by line.

### Prior failures

`rg -n -i 'fact-check|replicat|k=3|k=1|loop-pass|review pass|single reviewer|rubric' docs/failure-patterns.md` matched four entries:

- FP-064 (a rubric overwritten each run destroys earlier findings): a rubric is rewritten per pass, so a pass's count can be lost. Section 3 uses per-pass report files where they exist and the rubric's own pass-by-pass sentence otherwise.
- FP-083 (a stale replicate matched by a bare glob): `docs/reviews/` holds other branches' reports. Each file was tied to its merge by `git diff --diff-filter=A <merge>^1 <merge>` and its `Commit:` line, never by name alone.
- FP-088 (unanimity overstated; fix the denominator): every count here names its denominator (10, 13, 16, 39, 100, 136).
- FP-188 (a rubric line vanished silently under a git encoding setting): not in play; no rubric line here was read through `git log`.

### Wider view, by text match only

Of the 100 build-loop merges that changed a path outside `docs/`, 39 added or changed a code-review rubric and 8 added fact-check report files (the last on 2026-11-19). Searching one rubric file per merge (the first by path), 19 match `one fresh|fresh general-purpose|fresh reviewer|fresh-context reviewer|single pass \(k=1\)|second fresh` and 18 match `replicate|k=3`, both without regard to case [observed as text matches; the 18 were then read for sections 2 and 3, the 19 were not each read]. The other 61 merges carry no rubric; their review notes are in their research docs, and a sample of ten of them shows single-reviewer rounds in research docs dated from 2026-11-07 (`research-2026-11-07-q125-sandbox-on-main.md:58`, `research-2026-11-11-light-pass.md:137`, `research-2026-11-12-host-board-listing.md:33`).

### Plan (as carried out)

1. Read decision 031, log rows 32, 60 and 63, the skill's and the workflows' statements; write the policy and check the audit's claim.
2. List the gated merges; classify by paths; take ten plus three spare.
3. For each, read the rubric's opening lines and the research doc's review section; count runs per pass; quote the loops' notes.
4. Tabulate earlier loops that ran the stage, for contrast.
5. Describe the two ways back and their cost; run the design steps on the next step to suggest; write the owner's question.
6. Review-fix loop on this doc; set the brief's Status line to done.

Moved to plan: diminishing returns after the tenth row repeated the pattern of the second. Test strategy: none applies, since the branch has no code; the check on this doc is the fact-check in the review record. Pre-mortem and checkpoint: not triggered (one doc, one session).

## Files read

Last verified: 2026-11-25

- docs/working/briefs/2026-11-25-fact-check-policy-practice.md (at 914cec89)
- docs/decisions/031-review-loop-tier-and-factcheck-policy.md
- docs/decisions/030-lightweight-review-path.md (header and decision)
- docs/decisions/log.md (rows 32, 60, 63)
- docs/working/questions-archive.md (Q-087)
- docs/human-author/feedback-10-20-26.txt (untracked; main checkout)
- docs/roadmap.md (lines 45, 179-180), docs/working/idea-log.md (lines 81, 188, 342)
- docs/working/questions.md (Q-376, line B4)
- docs/working/research-2026-11-25-roadmap-ideas-audit.md
- docs/working/research-2026-11-11-cycle-token-cost.md (lines 240-256)
- docs/working/research-2026-11-20-review-gap-ba-compare.md
- skills/code-review/SKILL.md
- skills/code-review/references/rubric.md (matches only)
- workflows/pr-prep.md, workflows/review-fix-loop.md, workflows/research-plan-implement.md, workflows/divergent-design.md
- test/skills/code-review-factcheck-replication.bats (lines 142-158)
- scripts/build-loop.sh (header comments, lines 2143-2165), scripts/lib/rubric-check.sh (header comments)
- docs/failure-patterns.md
- docs/reviews/ (the rubrics and fact-check reports named in sections 2 and 3)
- docs/working/research-*.md of the thirteen branches in section 2
- runs/review-arms/a8-2026-11-20/results.md (opening)

## Review record

This branch's review, kept here because the brief makes this doc the whole output (no rubric file, no report files; the reviewers' reports came back as messages). It follows pr-prep's review-fix loop and the code-review skill, with these departures: no file under `docs/reviews/`; the reviewers read the doc from the worktree instead of getting it inlined; the lite fix-drift check was not run, because the brief allows no command but `git`, `rg` and reads; and the override log (`docs/reviews/override-log.md`) was searched for this doc's path and topic, not read row by row. No prior overrides matched this diff. The three core critics (security, performance, API consistency) were skipped at the skill's critic gate on every pass: the diff is one working doc, with no code, input handling or public surface.

Iteration 1 of 3. Pass 1, a loop pass over `914cec89..5a8ab2f1` (the whole branch): one fact-check run (opus), 43 claims: 28 Verified, 9 Mostly accurate, 5 Incorrect, 1 Unverifiable. All fifteen (the fourteen findings and the one Unverifiable) are about this doc's own sentences, so each finding is amber under decision 031's tier rule (a wrong doc sentence misleads a reader and breaks nothing). All were fixed in the commit after:

| ID | Finding (pass 1) | Verdict | Status |
|---|---|---|---|
| A1 | The "report in its final message" instruction was credited to 91b09182; 1f244424 introduced it | Incorrect | Fixed: cites 1f244424 |
| A2 | Row 6's fix rounds read "none"; its research doc records a round-2 re-check | Incorrect | Fixed: the cell says so and cites lines 45-46 |
| A3 | The generous reading said six rows match "one run" on fix rounds; rows 5 and 8 had fixes with no re-review | Incorrect | Fixed: four rows match on both, two on the first pass only |
| A4 | The invariant said the branch diff already held the brief's Status line | Incorrect | Fixed: the Status line changes in the branch's last change |
| A5 | "Nine of the ten" rubrics carry the code-review name over a one-reviewer pass; eight added a rubric and seven fit | Incorrect | Fixed: eight and seven, rows named |
| A6 | The named search does not match every row of the skill-and-workflow table | Mostly accurate | Fixed: says which lines it matches |
| A7 | Row 6 changed "one sentence" of a guide; the line holds two | Mostly accurate | Fixed: "one line" |
| A8 | The three reason-giving rubrics were called "just outside the sample" and all about size | Mostly accurate | Fixed: positions given; "size or kind" |
| A9 | The S2 paraphrase left out "unless the design states the measured delta" | Mostly accurate | Fixed |
| A10 | The absence search "finds none"; it finds one unrelated line | Mostly accurate | Fixed |
| A11 | 61122f34's final pass was cited at rubric line 2; the count is at line 109 | Mostly accurate | Fixed: cites both |
| A12 | 24d9ba2a was grouped under "one after"; its re-review count is not stated | Mostly accurate | Fixed: stated apart |
| A13 | Constraint H4 was paraphrased as covering self-reports, which it does not name | Mostly accurate | Fixed: reworded |
| A14 | The denominator list named an 11 the doc never uses and left out 16 and 39 | Mostly accurate | Fixed |
| C1 | The count of 19 single-reviewer text matches could not be reproduced without the pattern | Unverifiable | Fixed: the pattern is given |

The reviewer also noted that 771c84e8 ran one more run on its final pass's own fixes; the section 3 row now says so.

Iteration 2 of 3. The final confirming pass, over the whole branch at 8bfad0ec (`914cec89..8bfad0ec`), run without `--loop-pass`: three fact-check runs (opus, the same brief, each blind to the others), 34, 27 and 33 claims. Merged by most severe verdict: no Incorrect at high confidence, one Incorrect at medium confidence from one run, seven Mostly accurate, and the pass-1 counts above Unverifiable in all three (the reviewers cannot see a message). Every other claim was Verified by all three, including each row of the two tables, the counts (136, 100, 39, 8, 19, 18) and every quotation.

| ID | Finding (final pass) | Runs r1 · r2 · r3 | Status |
|---|---|---|---|
| B1 | The list of lines the named search matches left out `SKILL.md:132-133` and gave range ends that are not matches | Mostly · Mostly · Mostly | Fixed |
| B2 | The 3dbf43cb row left out its third pass, a delta review after the confirming pass | Mostly · Mostly · Verified | Fixed |
| B3 | "Six of those eight have the record's shape exactly": two of the six made one more run after the three-run pass | Mostly · Verified · Mostly | Fixed |
| B4 | The prior-pruning line left out decision 031's C4 entry and paraphrased C3's label | Mostly · Mostly · Mostly | Fixed: all three labels verbatim |
| B5 | "a skill reference" is not on the self-merge floor, and `workflows/` is refused by the "Self-merge never" line, not the floor | Unverifiable · Verified · Incorrect (medium) | Fixed in section 4 and in the dev-cycle section; "Policy: review" stands |
| B6 | "wherever the rubric says": row 5 has no rubric, its sentence is in its research doc; rows 2, 3, 9 and 10 each ended on a last fix no reviewer read | Verified, with the second point · Verified · Mostly | Fixed: both said |
| B7 | The reading of constraint H4 as covering a loop's own report sat inside the paraphrase of H4 | Verified · Verified · Mostly | Fixed: marked as this doc's reading |
| B8 | "rows 32, 60 and 63 (section 1)": section 1 does not cite row 60 | not raised · not raised · Mostly | Fixed |
| B9 | "All fourteen findings" sat over a table of fifteen rows | not raised · noted · not raised | Fixed |

Verdict stability: of the nine clusters above, three runs agreed on two (B1, B4); the other seven were raised by one or two runs. All nine are sentences in this doc, so all are amber, and none is a claim the findings in sections 1 to 3 rest on.

Iteration 3 of 3, the cap. One fact-check run (opus), a loop pass over the fix delta `8bfad0ec..c73cc6d3`: 18 claims, 16 Verified, 2 Unverifiable (the three runs' counts above, which are messages and not in the repo), nothing Incorrect or Mostly accurate. All nine corrections hold. No second three-run pass followed: the loop is at its cap, and the delta is 26 added and 10 removed lines of this doc. This paragraph and the next were written after the last pass, and no reviewer has read them.

**Status: passes review.** 0 red; 23 amber, all fixed (14 from pass 1, 9 from the final pass). Review converged in 3 iterations; 0 Must Fix resolved, 0 Must Address acknowledged (all 23 were fixed, none left open with a note). Single-sample review; absence of findings is not an attestation. Fact-check runs per pass: 1, then 3, then 1. Reviewer tokens: 199k; 189k, 174k and 197k; 135k; about 0.89M in all.

## For the dev cycle

**Close the roadmap item** "Read whether code review follows the fact-check policy the owner set". Its question is answered: practice does not follow the policy, and it runs fewer fact-check runs than the policy, never more. The Idea behind it ("Check that code review follows decision 031's k policy") can close with it.

**File one owner question**, from section 6 (it is also in this branch's ready marker). Route: `you: judgment`. Interim: [1] hold, so nothing waits on the answer. It overlaps line B4 of the open entry Q-376 ("should a small unit get a lighter review?", `docs/working/questions.md:61`): the cycle can file it as its own entry that names B4, or carry this finding into B4, whichever costs the owner fewer reads.

**Write no brief until it is answered.** What each answer would start:

- [2] Restore. Goal: build loops run `/code-review` for every review pass (`--loop-pass` on all but the confirming pass), and each rubric carries a fixed "Fact-check runs:" line that the merge-time rubric check prints. Paths: `scripts/build-loop.sh` (the instructions heredoc), `workflows/pr-prep.md` (step 3a), `skills/code-review/references/rubric.md`, `scripts/lib/rubric-check.sh`, `test/scripts/`. Policy: review (the gate's code is on the self-merge floor and `workflows/` is on the repo's "Self-merge never" line).
- [3] Make practice the rule. Goal: pr-prep states when one reviewer per pass may stand in for `/code-review`, and what such a rubric must say. Paths: `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, `scripts/build-loop.sh` if the instructions name it. Policy: review.
- [4] Re-evaluate now. That is the re-evaluation the roadmap item marks as deferred (`docs/roadmap.md:45`, last sentence but one); this doc is its first input.
- [1] Hold. Keep one roadmap line for the deferred re-evaluation, pointing at this doc, and nothing else.

**Three smaller things this read turned up**, none needing the owner:

1. The roadmap item (`docs/roadmap.md:45`) and the Ideas audit state the policy as three runs on the first pass. The record gives the first pass one run when it carries `--loop-pass` (section 1). Whoever rewrites the roadmap line should quote decision-log row 63, not the item's own wording.
2. Counting from fact-check report files no longer works: build loops have not committed them since 2026-11-19. A later read has only the rubric's prose.
3. One rubric (401b5670) cites constraint S2 as its reason for not sending out the critic panel. If more do, the constraint's wording is being read as leave to skip review steps; `docs/constraints.md` is the owner's record, so that would be a question, not an edit.
