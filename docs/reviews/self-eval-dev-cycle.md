# Self-Evaluation: dev-cycle

**Target:** `skills/dev-cycle/SKILL.md` | **Type:** Skill | **Evaluated:** 2026-11-25
**Evaluator:** Automated (self-eval skill) — human review required for flagged dimensions

Run on branch `feat/dev-cycle-owner-facing-fixes` at b240972f by one agent (opus), which returned this report as a message; the build loop saved it here. The eight items under "What this branch changed" were then addressed in the branch's review fix commit, each named in `docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md`.

---

## Automated Assessments

| Dimension | Score | Justification |
|---|---|---|
| Testability investment | Weak | The output is an agent following a 1239-line, 10-step process across iterations, sessions and build loops. Most SKILL.md tests (in `test/scripts/build-loop-orchestrator.bats`, 58 tests, and `test/scripts/dev-cycle.bats`, 108 tests) check that text is present or that the gate scripts behave. Only a real run shows whether an agent applies a rule correctly, and the pastes are among the few parts that can be run as tests. |
| Trigger clarity | Strong | The description names distinct phrases ("run the dev cycle", "maintenance pass", "what should we work on next", "update the roadmap") and excludes pr-prep. It is row 12 of the global decision tree. The only fuzzy edge is "maintenance pass" against tech-debt-triage. |
| Overlap and redundancy | Adequate | No other skill runs the outer loop (roadmap, triggers, collect, dispatch). It touches branch-strategy and parallel-worktrees (parallel build branches) and pr-prep (landing), but hands landing to `scripts/build-loop.sh` and code fixes to pr-prep, which is a different pipeline role. |
| Test coverage | Strong | Many bats files reference it; 6 test files cite `skills/dev-cycle/SKILL.md` directly. There are 30 cycle records under `docs/working/cycles/` (through cycle-2026-11-25.md), about 1,400 commits mention dev-cycle (`git log -i --grep=dev-cycle` counts 1,414 at b240972f; the 1421 first written here came from a count whose command was not kept), and `docs/reviews/` holds code-review rubrics, a code-fact-check and an api-consistency review. |
| Pipeline readiness | Strong | It works standalone and repeats with `/loop /dev-cycle`. It orchestrates a pipeline that exists: `scripts/build-loop.sh`, `d6.sh`, `dev-cycle.sh` and `questions.sh` in the image, plus pr-prep and constraints-builder. pr-prep, codebase-onboarding and review-fix-loop reference it. There is no `requires` block. |

---

## Flagged for Human Review

### Counterfactual Gap

- **What the tool does:** It runs one iteration of the repo's outer loop: start a worktree and read the digest; run the health check and cleanup, then migrations; check revisit triggers, watches, claims and whether a deep audit is due; brainstorm if due, then update the roadmap; collect build-loop results through the gate, write build briefs, record and land; dispatch loops. Hundreds of encoded rulings (log rows, Q-IDs, F-numbers) say how each script output is read and what is filed where.
- **What generic prompting achieves:** "Do a maintenance pass and plan next work" would produce a roadmap edit and maybe a test run. It would leave out the gate's output contracts, the three homes for asks, what counts as a stop, the `Main at:` anchoring, the rules for host pastes, and the answer-reading rules. Those are nearly all of the skill's value.
- **What built-in tools cover:** `/loop` and the Agent tool give scheduling and dispatch only.
- **Questions for the reviewer:**
  - How much of the value comes from encoded past fixes (consistency) versus moves an agent would not think of?
  - At 1239 lines, does an agent still apply a rule found deep in the file (for example step 7's sub-paragraphs) as reliably as one near the top?
  - Is the gap largest on full cycles with a merge, or on light passes?

### User-Specific Fit

- **Triggering situations:** a continuous `/loop /dev-cycle` session; "what should we work on next"; roadmap updates; collecting and landing build loops in the owner's repos.
- **Questions for the reviewer:**
  - It runs many times a day here (three records in the last three days). Is that frequency staying the same or growing?
  - Does it still serve the goal of spending as little owner attention as possible, given the entries it files?
  - Do you read the final messages and entries it produces, or skim them?

### Failure Mode Gracefulness

- **Output structure:** cycle records with fixed numbered lines, questions and watch entries in a checked grammar, and gate verdict lines quoted as printed. `--cycle-diff` and `--land-cycle` refuse many malformed lands, so many failures are caught mechanically.
- **Potential silent failures:**
  - A rule the agent skips or misreads that no gate checks: holds copied forward, riders passed over, a release ask left off.
  - A plain-words summary (the new "How it was reviewed" line) that misstates the rubric lines.
  - A list-driven rule that quietly finds "none" because no data is yet in the expected shape. The new release list does exactly this at b240972f (see below).
  - The skill's sheer length makes partial application likely and hard to see.
- **Pipeline mitigations:** the gate scripts in the image, `questions.sh check`, step 4's claim spot-check, and the deep-audit trigger whenever a skill changes.
- **Questions for the reviewer:**
  - Which ungated rules have you seen skipped in practice?
  - Is the share of failures that are gated, against those that are only prose, still acceptable as the file grows?
  - Have you seen a "none" that was really "not in the shape the skill expects"?

### Condition for Value

- **Stated or inferred conditions:** the image holds the gate scripts (d6.sh); `docs/constraints.md` exists (dispatch requires it); a build-loop policy is set; the owner answers entries; the agent can hold a ~1200-line procedure.
- **Automated findings:**
  - `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh` and `scripts/questions.sh`: EXIST.
  - The gate refusal strings that step 7's new paragraph keys on, "holds an untracked or ignored PATH, a path the merge adds" and "holds PATH, where the merge adds a directory": EXIST at `scripts/build-loop.sh:1838,1844`.
  - Path lines (`path BRIEF S PATH`) after a checkout refusal: documented at `scripts/build-loop.sh:413-421`.
  - Any `- **At the next release:**` line in `docs/working/watching.md`: DOES NOT EXIST.
- **Questions for the reviewer:**
  - Are these conditions met in all four repos, or only here?
  - Is there a size past which the skill should be split, for example a reference file for step 7's sub-procedures?

---

## Key Questions

1. **The skill's length is now its main risk.** Each fix adds a carefully placed paragraph, but the gate checks only part of the file. Should the next deep audit measure which prose-only rules agents actually apply, and move the rest to scripts or a reference file?
2. **A rule keyed to a line shape finds nothing until the data has that shape.** The release list reads `- **At the next release:** ASK` lines, but no watch carries one yet, and "None found: no heading" makes the miss invisible. Should the merge of this branch, or the same iteration, add the line to watch Q-167 before the next release entry is written?
3. **The plain-words summaries are a new silent-failure surface.** "How it was reviewed" restates gate lines in words. Is it enough that it "changes no verdict", or should a test pin its wording against each rubric line type?

---

## What this branch changed

**Scores against the skill at 4e006c48:** no dimension's label moves. Testability stays Weak (the first new test runs the main-checkout paste, including line-broken copies; the other additions are prose rules checked for presence). Test coverage stays Strong, with more tests. Trigger clarity, overlap and pipeline readiness are unchanged. Failure-mode risk gets slightly worse as the file grows.

**Additions an agent could not apply as written (at b240972f; line numbers are that commit's):**

1. **The release list has no data yet (lines 308-319).** No `- **At the next release:**` line exists; watch Q-167 is prose, and the skill only said to write such lines when a step defers something, not to convert an existing watch.
2. **Step 0.1 reads WT before WT exists (line 314).**
3. **Where the owner's release replies come from is unclear (lines 327-331)**, and how an in-session reply reaches the watch.
4. **MAIN_WT is used in two senses (lines 884-886).**
5. **The held directory is only WTB in one case (lines 898-899)**, and the paste hardcodes `.worktrees/`.
6. **Riders (lines 1014-1026):** the brief's `Paths:` is needed "before writing a brief"; the return rule sits only in step 8, with nothing in step 6; a dropped brief returns only the item, not its riders as their own Ideas; "the `8.` line names it" has no slot in the record template.
7. **The xargs route merges exit codes (lines 214-220)**, which erases the difference a `build-loop.sh` answer depends on; the rule did not say it is limited to check modes.
8. **"How it was reviewed" has no wording for `superseded` (lines 867-876).**

**Additions with no problem found:** step 6's `git mv` sentence; the pointers to the terminal entry; the Wait paragraph's fallback-wakeup sentence.
