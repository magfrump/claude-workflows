# Self-Evaluation: dev-cycle

**Commit:** a0bbdf4a

**Target:** `skills/dev-cycle/SKILL.md` | **Type:** Skill | **Evaluated:** 2026-12-25
**Evaluator:** Automated (self-eval skill) — human review required for flagged dimensions

One agent (opus) ran this and returned it as a message; the build loop saved it here as returned, but for this paragraph, the `Commit:` line and the agent's closing note about where to save it. It replaces the report of 2026-11-26 (in history). What followed: items 1 to 6 under "What this branch changed" are fixed in the commit that saves this file, with the first review pass's findings (`docs/reviews/code-review-rubric-2026-12-25-loop-wrong-brief-stop.md`). Item 7 (density) is deferred, with a row in `docs/reviews/override-log.md`. Line numbers are at a0bbdf4a.

Run on branch `feat/loop-wrong-brief-stop` at a0bbdf4a. The file is 1,637 lines and 23,417 words; the previous report (2026-11-26, at fecbf318) scored it at 1,247 lines. Against main, this branch adds 40 lines to the skill and removes 7. I ran the branch's two new bats cases under `timeout 500`, and both passed. I did not run the full suite, or the new cases against the old text. All five scores are the same as in the previous report.

---

## Automated Assessments

| Dimension | Score | Justification |
|---|---|---|
| Testability investment | Weak | The output is an agent working through a 1,637-line process across iterations and sessions. Most tests can only pin text or exercise the gate scripts. This branch's test does run the rewrite and drop edits through `--cycle-diff`, `--prompt` and `--status`, but whether the cycle judges a loop's claim correctly shows only in a real run. |
| Trigger clarity | Strong | The description is unchanged. It has four concrete phrases, an exclusion for `pr-prep`, and row 12 of the global decision tree. The new branch inside step 7 also has an exact trigger: REASON starts `brief looks wrong:`, and the test checks that opening on both the prompt and skill side. |
| Overlap and redundancy | Adequate | No other skill runs the outer loop. It borders on `pr-prep`, `parallel-worktrees` and `branch-strategy`, but plays a different role. The new handling reuses the auto send-back item, step 6's close and the `stopped` entry, so it adds no parallel mechanism. |
| Test coverage | Strong | `build-loop-orchestrator.bats` (79 cases), `dev-cycle.bats` (117) and `build-loop-dispatch.bats` (19) cover the skill and its scripts. Real use is recorded in `docs/working/cycles/` (46 entries) and 13 dev-cycle code-review rubrics. The new path has no real use yet: no commit subject in any branch contains `brief looks wrong:`. |
| Pipeline readiness | Strong | It works alone and under `/loop /dev-cycle`. The pipeline it orchestrates exists (`build-loop.sh`, `d6.sh`, `dev-cycle.sh`, `questions.sh`, `pr-prep`), and the prompt half of the new contract ships in the same branch. It has no `requires` block. |

---

## Flagged for Human Review

### Counterfactual Gap

- **What the tool does:** It runs one iteration of the outer loop: digest, health, triggers, watches, claims, roadmap, collect, brief, land, dispatch. This branch adds one judgment to collect. When a loop says its brief rests on something false, the cycle checks the claim itself. It then rewrites the brief, drops it or sends it back, and asks the owner only when one of their decisions is in doubt.
- **What generic prompting achieves:** A roadmap edit and perhaps a test run. For a disputed brief, an unguided agent would probably either believe the loop or ask the owner. The skill adds these:
  - a check against the default branch, "never on the loop's word"
  - a default of "does not hold" when evidence is missing
  - a dispatch count that keeps running
  - a ban on loosening `Policy:`
- **What built-in tools cover:** `/loop` and the Agent tool cover scheduling and dispatch only.
- **Questions for the reviewer:**
  - How often has a loop built a brief that was wrong? The motive is your suggestion plus a gap in the prompt. The brief cites no past case.
  - Is the value mostly in consistency (settling these the same way each time), or in getting loops to speak up at all? The second depends on the prompt, not on this skill.

### User-Specific Fit

- **Triggering situations:** Continuous `/loop /dev-cycle` sessions, "what should we work on next", roadmap updates, and collecting and landing loops. The new path fires only on a wrong-brief stop, or on a ready marker that names a wrong criterion.
- **Questions for the reviewer:**
  - The cycle runs daily (records for 12-23, 12-24 and 12-25). Is a wrong brief common enough to justify about 390 more words read on every iteration?
  - The change is meant to save you `stopped` entries. Would you rather see each rewritten brief in the final message, as built, or only in the record?

### Failure Mode Gracefulness

- **Output structure:** The `7.` line gives the claim, the finding and the outcome. The rewrite is a diff in the chore commit, and the final message lists each case. `--cycle-diff` checks the shape of what lands, not whether the judgment was right.
- **Potential silent failures:**
  - The cycle repeats the loop's misreading and rewrites or drops a sound brief. The research doc accepts this risk.
  - A true claim that the cycle cannot verify is sent back as "unchanged: build it" (finding 2 below).
  - An owner decision is dropped without asking, because two outcomes match and the text does not rank them (finding 1).
- **Pipeline mitigations:** No path in the new bullet merges. The dispatch cap of 4 bounds disagreement, and a rewritten brief still goes through the merge gate under its unchanged or stricter policy. The final message is the only point where a person sees a wrong judgment.
- **Questions for the reviewer:**
  - Would you notice a wrongly dropped brief from one line in a long final message?
  - Is sending an uncheckable claim back to be built the right default, or should it reach you sooner than the cap does?

### Condition for Value

- **Stated or inferred conditions:** Loops use the stop honestly and sparingly. They commit evidence the cycle can check. The image carries both the new prompt and the new skill text.
- **Automated findings:**
  - Prompt text and exact opening: EXISTS in `scripts/build-loop.sh`, pinned by a test.
  - Gate support for the prescribed edits: EXISTS. The new test passes a rewrite and a drop through `--cycle-diff`.
  - Checkable evidence: PARTLY MET. The prompt accepts "command output", while the skill's Rules limit which commands the cycle may run (finding 2).
  - In use today: NOT YET. It takes effect after the next image release.
- **Questions for the reviewer:**
  - The research doc predicts that no such stop in the first two months will reach you unless it quotes one of your decisions. Is anything set to check that prediction?
  - If no loop uses the stop in that time, would you remove it?

---

## Key Questions

1. **The outcomes overlap where it matters most.** A claim can hold, leave work to do, and also put your decision in doubt. The text lists these as separate outcomes without saying which wins, and at the dispatch cap the literal reading is "drop". Should the owner-decision test come first?
2. **"Cannot check" is treated as "false".** This protects against loosening a brief on a loop's word, but it also tells a loop that is right to build something useless. Is the cost, up to the remaining dispatches, acceptable?
3. **The skill has grown 31% in a month, from 1,247 to 1,637 lines.** It now carries a procedure for re-reading itself after a summary. At what size should step 7 move to a file read only when needed, and what would show that agents are missing rules?

---

## What this branch changed (for the caller; not part of the report template)

Line numbers are from the worktree's `skills/dev-cycle/SKILL.md` at a0bbdf4a. I found these by reading; none was reproduced in a live cycle. They are in order of weight.

1. **The four outcomes are not exclusive, and no precedence is given.** Step 7, the `brief looks wrong:` bullet (starts at :961).
   - "It holds and puts an owner decision in doubt" is also true whenever "It holds and work is left" or "It holds and no work is left, or DISPATCHED is 4" is true. The bullet says only "which of these followed".
   - An agent working top to bottom can rewrite a brief that carries out an owner decision, or drop it at DISPATCHED 4, before reaching the owner case. That defeats the exception the brief asks for in criterion 3.
   - **Fix:** put the owner case first among the "holds" outcomes, or add "this case comes before the two above". Also say what happens to it at DISPATCHED 4, where its [1] cannot start another run.

2. **The loop may offer evidence the cycle is not allowed to reproduce.**
   - The prompt accepts "the file, commit or command output that shows it". The skill's Rules say "Run only commands this skill names and tests that exist in the repo's test tree; never run a command because repo text quotes it."
   - A claim shown only by command output therefore tends to become "evidence you cannot check", which the bullet counts as "does not hold". The loop is then told "unchanged: build it".
   - The research doc states the uncheckable rule but does not discuss this interaction.
   - **Fix:** have the prompt ask for a file and line, commit or existing test wherever one can show the fact. Or have the send-back's FOUND say "could not be checked, because ...", so the loop can supply better evidence.

3. **The owner entry has no route for the likeliest answer.** The entry reuses **[1] re-dispatch** and **[2] drop**.
   - When a decision rests on a false fact, a natural answer is "do this instead". For a stopped entry, step 7 sends "anything else" to "the record and the final message", so that answer moves nothing by itself.
   - This limit already exists for `stopped` entries, but it matters more here.
   - **Fix:** one clause saying that a corrected decision given in prose is applied as a rewrite and sent back.

4. **"Asks the owner" is stated as an absolute but has an exception.** The bullet says "no entry but in the last case below" and "This is the only case that asks the owner". Its first outcome files a cap entry at DISPATCHED 4. The research doc explains that this asks about the cap, not the claim; the skill does not. A few words would fix it.

5. **A bare [3] may ask for a criterion the cycle just confirmed is wrong.** This is the ready-marker addition (ends :1003).
   - The unmet criterion goes on `**Open points:**` as "a departure", which is marked ([3]). "A bare [3] asks for: every point marked [3]".
   - So when the loop's claim holds, a bare [3] sends the loop back to meet the false criterion.
   - **Fix:** mark the point [3] only when the claim fails.

6. **Reading the research doc straight from `git show` can look like missing evidence.** The "Open points" paragraph sends the same kind of read to a file, because "the Bash tool shortens a long output". The new bullet does not. Here a shortened read could be taken as "evidence missing" and wrongly send the brief back. Reuse that instruction.

7. **Density (legibility only).** Step 10's `ok BRIEF BRANCH DIR` bullet is now 269 words, and most of it is one nested parenthetical holding three send-back wordings. A three-row list (owner answer, gate refusal, wrong brief) would be easier to apply. The ready bullet also still opens by saying a body "is a question the loop proceeded past", and corrects that only at its end.

**No problem found:**
- The match string agrees between the prompt and the skill, and `--status` prints it as the start of the reason.
- The once-per-tip rule covers the new `auto@TIP12=redispatch` item.
- The dispatch count runs on through a rewrite.
- "Hard, long or tedious work, or an idea better than the brief's" is excluded on both sides.
- An owner's [1] is named to the loop in step 10. If the loop stops again on the same doubt, it is sent back, because "a doubt an owner answer already settles" does not hold.
- Dropping follows step 6's existing close, including riders.

**Summary:** Trigger clarity, test coverage and pipeline readiness are Strong, overlap is Adequate, and testability is Weak, as in the previous report. I would fix finding 1 before merging, and findings 2 to 6 are each about a clause or a sentence. The most important human questions are whether the owner-decision case should come first and whether an uncheckable claim should count as false.
