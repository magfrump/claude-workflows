# Self-Evaluation: dev-cycle

**Target:** `skills/dev-cycle/SKILL.md` | **Type:** Skill | **Evaluated:** 2026-11-26
**Evaluator:** Automated (self-eval skill) — human review required for flagged dimensions

One agent (opus) ran this on branch `feat/dev-cycle-owner-facing-fixes` at commit fecbf318 and returned it as a message; the build loop saved it here. Saved as returned but for three things: one line under "Clean" (the agent wrote that the listing grep "returns only open-watch asks"; the same pass's fact-check showed it prints closed watches' asks too, so the line says what the test shows), two long quotes shortened, and the agent's closing note left out. It replaces the report run at b240972f (in history at d6a45169). The file was 1,247 lines at fecbf318. Against main, the branch then added 103 lines and removed 10. The branch's one new bats case, run alone under `timeout 300`, passed.

What followed this report: the five items under "What this branch changed" were triaged with the review pass that ran beside it (iteration 4 in `docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md`). Item 1 is fixed in the commit that saves this file (the sentence names a slug and bounds the paste further; rubric rows R1, A33 to A35). Items 2, 3 and 5 were declined, each with a row in `docs/reviews/override-log.md` (rubric C79 to C81). Item 4 asks for nothing. Line numbers below are the report's own, at fecbf318.

---

## Automated Assessments

| Dimension | Score | Justification |
|---|---|---|
| Testability investment | Weak | The output is an agent working through a 1,247-line, 10-step process across iterations, sessions and build loops. Most tests of SKILL.md check that text is present (`test/scripts/build-loop-orchestrator.bats` has 57 cases, `test/scripts/dev-cycle.bats` has 108) or that the gate scripts behave correctly. A few lines can be run for real: the release paste, this branch's watching.md grep and its grep/xargs filter. Whether an agent applies a given rule correctly shows only in a real run. |
| Trigger clarity | Strong | The description names distinct phrases ("run the dev cycle", "maintenance pass", "what should we work on next", "update the roadmap") and excludes pr-prep. It is row 12 of the global decision tree. The only fuzzy edge is "maintenance pass" against tech-debt-triage. |
| Overlap and redundancy | Adequate | No other skill runs the outer loop (roadmap, triggers, collect, dispatch). It touches parallel-worktrees and branch-strategy (parallel build branches) and pr-prep (landing). It hands landing to `scripts/build-loop.sh` and code fixes to pr-prep, so its role in the pipeline is different. |
| Test coverage | Strong | 6 test files cite `skills/dev-cycle/SKILL.md` directly. There are 30 cycle records under `docs/working/cycles/` (through `cycle-2026-11-25.md`), and `git log -i --oneline --grep=dev-cycle` counts 1,468 commits at fecbf318. `docs/reviews/` holds 9 code-review rubrics for dev-cycle units plus a code-fact-check, a security review, a performance review and an API-consistency review. |
| Pipeline readiness | Strong | It works on its own and repeats under `/loop /dev-cycle`. The pipeline it orchestrates exists: `scripts/build-loop.sh`, `d6.sh`, `dev-cycle.sh` and `questions.sh` in the image, plus pr-prep and constraints-builder. `workflows/pr-prep.md`, `workflows/codebase-onboarding.md`, `workflows/review-fix-loop.md` and `skills/constraints-builder/` reference it. It has no `requires` block. |

---

## Flagged for Human Review

### Counterfactual Gap

- **What the tool does:** It runs one iteration of the repo's outer loop:
  1. Start a worktree and read the digest.
  2. Run the health check, cleanup and migrations.
  3. Check revisit triggers, watches, claims and whether a deep audit is due.
  4. Brainstorm if one is due, then update the roadmap.
  5. Collect build-loop results through the gate, write build briefs (now with riders attached), record and land.
  6. Dispatch build loops.

  Hundreds of past rulings are written into it as rules (log rows, Q-IDs, F-numbers). They say how to read each script output, what is filed where, and, as of this branch, what each owner-facing entry must say: how a unit was reviewed, and what waits for a release.
- **What generic prompting achieves:** "Do a maintenance pass and plan next work" would produce a roadmap edit and perhaps a test run. It would leave out almost everything that makes the skill worth having:
  - the gate's output contracts
  - the three homes for asks
  - what counts as a stop
  - the `Main at:` anchoring
  - the rules for host pastes
  - the rules for reading answers
  - this branch's additions: wording each `rubric` line into "How it was reviewed", and the single list of what waits for a release
- **What built-in tools cover:** `/loop` and the Agent tool provide scheduling and dispatch only.
- **Questions for the reviewer:**
  - How much of the value comes from past fixes written down (consistency), and how much from moves an agent would not think of?
  - At 1,247 lines, does an agent apply a rule buried deep in the file (step 0.1's release-ask paragraph, step 7's sub-paragraphs) as reliably as one near the top?
  - Is the gap largest on full cycles that include a merge or a release entry, which is where this branch's additions apply?

### User-Specific Fit

- **Triggering situations:** a continuous `/loop /dev-cycle` session; "what should we work on next"; roadmap updates; collecting and landing build loops in the owner's repos.
- **Questions for the reviewer:**
  - It runs several times a day (three records in the last three days). Is that frequency holding or growing?
  - This branch exists so the owner stops learning four things late: a merge retried in silence, how a unit was reviewed, what waits for a release, and riders passed over. Do the new lines in merge and release entries actually reach you, or do they make entries you already skim longer?
  - Do you read the "How it was reviewed" line, or is the gate's verdict enough for you?

### Failure Mode Gracefulness

- **Output structure:** Cycle records with fixed line templates (the `8. briefs:` line is fingerprinted, and the branch's test pins it as unchanged), questions and watching entries that `questions.sh check` validates, and gate outputs quoted verbatim. Failures that break a template or a gate are easy to see.
- **Potential silent failures:**
  - An agent writes a "How it was reviewed" line that reads plausibly but misstates a `rubric` line. The rule is "plain words and nothing else", and nothing checks the wording against the gate output.
  - An agent misses a release ask because a step that deferred something wrote it into a plan or record instead of a watch line. The rule forbids this, but nothing enforces it.
  - A rider is attached when it should not be, or left in Ideas when it should be attached. The four tests (a)-(d) depend on the Idea describing itself.
  - The hand-written `you: terminal` entry for a merge refused by files in the main checkout. Its paste now has no tested shape (see "What this branch changed").
- **Pipeline mitigations:**
  - The gate (`build-loop.sh --merge`/`--check`) decides every merge, so a bad entry line changes no verdict.
  - `questions.sh check` catches malformed entries.
  - The owner reviews the release paste, and the paste refuses to run when its checks fail.
  - The "How it was reviewed" line is explicitly a quote of the record: it "changes no verdict and adds no check".
- **Questions for the reviewer:**
  - Have you seen a cycle entry that misreported the gate's review state?
  - Is a host paste written by hand, with no shape rules, acceptable until the planned script lands?
  - Is the ratio of detectable to silent failures acceptable, given that most of this branch's additions are prose an agent applies with no checker?

### Condition for Value

- **Stated or inferred conditions:**
  - The build-loop gate scripts exist in the image and on main.
  - The owner reads the entries.
  - The repo uses `docs/working/watching.md` and the roadmap's Ideas section.
  - The image and release process exists (`image-lag` entries).
- **Automated findings:**
  - `scripts/build-loop.sh`: EXISTS. It still prints both refusal lines the new sentence quotes, which the test checks.
  - `scripts/lib/rubric-check.sh`: EXISTS. It prints six kinds of `rubric` line, and every one has a wording in "How it was reviewed", which the test checks.
  - `docs/working/watching.md` with a `## Closed` heading: assumed by the grep, which the test exercises on a fixture.
  - Roadmap Ideas: EXIST (`docs/roadmap.md`).
- **Questions for the reviewer:**
  - Are the conditions met in all four owner repos, or only in this one? For example, do the others have a watching.md?
  - The move-aside mechanism is meant to return as a tested script in its own unit. Is that unit on the roadmap with a trigger, or is it inventory?

---

## Key Questions

1. **The skill keeps growing by encoding fixes.** This branch adds about 100 lines. Most are single sentences of 60 to 120 words with nested conditions (the xargs rule, the release-ask close, "How it was reviewed"). At what length or density does an agent's adherence to one rule start to fall, and how would you notice?
2. **Item 1 trades a tested mechanism for a sentence an agent carries out by hand.** The owner chose this (Q-380 [3]), and it avoids three rounds of amber findings. But the sentence asks the cycle to write a host paste with none of the shape rules the release paste has. Is that acceptable until the planned script exists, and what would bring that unit forward?
3. **The release-ask list has no rule for retiring an answered ask.** An ask whose answer was recorded keeps its `At the next release:` line until step 3 closes the whole watch. Should a sent-back line retire its ask, so the next release entry does not ask the owner again?

---

## What this branch changed

These are the weak points in the branch's own changes to the skill, in order of weight. All line numbers are from `skills/dev-cycle/SKILL.md` at fecbf318.

1. **The hand-filed main-checkout entry has no shape for its paste, and nothing to find an open entry by.** `skills/dev-cycle/SKILL.md:908-914`: "the cycle files by hand one `you: terminal` entry that names each refused path as the gate printed it and each brief that waits, its one paste moving those files aside, deleting nothing and moving nothing git tracks, an open such entry being rewritten only when it does not yet name them, and never joined by a second."
   - **The paste.** The gate prints paths through `showpath`, which prints `?` for any path it does not consider safe (`scripts/build-loop.sh:1408`). A hand-written `mv` built from "each refused path as the gate printed it" could therefore hold a literal `?`, which is a glob in the owner's shell. The sentence also does not say where the paste runs (which checkout), and requires no quoting and no `--`. The release paste at :293-302 spells all of this out.
   - **Finding an open entry.** The test asserts the entry has no slug (`main-checkout-files` must be absent). So "an open such entry ... never joined by a second" must be found by reading entry text, with no stated key.
   - **Why it is still accepted.** This follows from the owner's Q-380 [3] answer, and the sentence is explicitly an interim until a tested script lands. It is worth one more clause: quote each path, add `--`, name the main checkout as the directory, and say that a `?` path is named in the entry but left out of the paste.
2. **An answered release ask is never retired, so it can be asked again.** `skills/dev-cycle/SKILL.md:336-343`: "is written into that ask's watch as a line `- **YYYY-MM-DD, sent back at the release of image C:** TEXT` ... for step 3 to close by the watch's own criterion; an ask nothing answers stays in its watch for the next release entry ... The close adds nothing else to the entry, and no new entry asks again."
   - The `- **At the next release:** ASK` line stays after the sent-back line is written. So if step 3 does not close the watch (its criterion is not yet met), the next `image-lag` entry lists the same ask again.
   - Suggested fix: the sent-back line replaces its ask's `At the next release:` line, or the grep skips an ask that is followed by a sent-back line.
3. **The xargs rule is one 120-word sentence in the Rules, and it relies on a referent from another paragraph.** `skills/dev-cycle/SKILL.md:214-224`: "A list of names a command printed for a `dev-cycle.sh` check mode (step 1's merged branches, say) needs no shell array, ... run the d6 line with `xargs -r` before `bash` and `MODE < FILE` in place of `ARG...`."
   - The behaviour is right, and it is tested: the filter, the empty file, and exits 123, 124 and 123-for-127.
   - But "the d6 line" points to text elsewhere in the Rules, and one sentence carries five clauses with parentheticals inside them. Splitting it into a template line plus one sentence on exit codes would make it easier to follow. This is a legibility point, not a correctness one.
4. **"How it was reviewed" is checked for coverage but not for correct application.** `skills/dev-cycle/SKILL.md:890-906`: "WHAT being the gate's `rubric` lines in plain words and nothing else, a clause for each line it printed."
   - The test proves that every kind of `rubric` line has a wording. It does not, and cannot, prove that an agent's line matches the gate output.
   - This is acceptable because the line "changes no verdict and adds no check". It is the branch's main silent-failure surface, and the line needs a reviewer to read it against the quoted `rubric` lines just above it in the record.
5. **The rider return depends on a search whose command is not named.** `skills/dev-cycle/SKILL.md:720-723`: "a rider its line names that the loop's research doc (`docs/working/research-STEM.md`, through `--check-path`) says was left out, on a line starting `Rider left out:` (a search for that, not a read of the doc)".
   - `--check-path` only clears the path for opening. The search itself is left to the agent. This is minor: a `grep -n '^Rider left out:'` in the text would make it concrete.

Clean, one line each:
- The step 6 re-stage rider (:731-733) is clear and tested.
- The fallback-wakeup rider (:1239-1241) is clear and tested.
- The rider tests (a)-(d) and the "record names the test it failed" rule (:1020-1034) are clear.
- The release-ask listing grep (:324) was run on a fixture by the test; it prints each ask under its watch's heading, and the reader takes those above the `## Closed` line.
- The `8.` record line is unchanged (test-pinned).
- Item 1's removed mechanism leaves no residue in the skill: no second `sh -c` line, and no `DEF_WT`, `held-` or `:ADDED` text, which the test checks.
