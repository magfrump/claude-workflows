# Research: bound "review by choice" in the dev-cycle skill

- **Goal**: Bound, in the text of `skills/dev-cycle/SKILL.md`, when a brief that could self-merge may be written `Policy: review` "by choice", so that it reaches the owner as a merge entry only for a reason that entry can still act on.
- **Problem framing**: The step that sets a brief's policy lets the cycle choose review with any one-sentence reason, and the cycle filled that gap with the Rules' "needs the owner" test, applied to the merge instead of to the act. Considered and discarded: "the merge entry's format hides that only [1] is live" (the hypothesis record's rank 4): true, but it explains why the owner could not see the empty entries, not why they were filed, and it is a separate roadmap item.
- **Project state**: this branch changes three passages of the dev-cycle skill, one bats test and the failure-pattern library · standalone, the first of the two fixes the hypothesis record ranks · not blocked (cite: docs/working/dd-question-entry-beliefs.md)
- **Task status**: complete (review-fix loop, three iterations: pass 1 found 0 red and 5 amber, pass 2 found 0 red and 7 amber, all fixed; pass 3 found 0 red and 0 amber and closed the loop at 2ffecdd9)

Brief: `docs/working/briefs/2026-12-15-bound-review-by-choice.md` (dispatched at 5913dbe1, dispatch 1). Branch `fix/bound-review-by-choice`. Workflow: research-plan-implement with no plan gate, then pr-prep's failure-pattern advisory and its review-fix loop. The plan is a section of this doc: `docs/working/plan-*.md` is gitignored, and this is the one file the loop force-adds. No checkpoint file: the change is three passages in one file, built in the session that planned it.

## What exists

- **The by-choice sentence** (`skills/dev-cycle/SKILL.md`, step 8, the paragraph's last sentence): "A review brief the policy rules above would let self-merge says why in one sentence holding `review by choice:`." It was added on 2026-12-01 (5be5d979) as a rider, to make such briefs countable with `rg`. It gives no criteria and no cost. [observed]
- **The "needs the owner" test** (the Rules' "One decision per entry" bullet): "An item needs the owner when acting on it would change what is theirs (...), spend their time or quota, reorder priorities they stated, or rest on a fact only they have, and no answer or decision of theirs settles it". Step 6 uses it to decide whether an item gets an entry before it is built; step 7 uses it to decide whether a loop's tentative pick is offered as option [4] of a merge entry. [observed]
- **What sets a brief's policy** (step 8, inside the block the `brief` convention is fingerprinted from): `Policy: self-merge` only when `--settings` prints `policy self-merge set` and every path the work needs is off the self-merge floor and the never globs, with a `Paths:` line; else `Policy: review`. Apart from the policy, `--merge` refuses some paths on every merge, under either policy and under `--approved` (`nrules` in `scripts/build-loop.sh`: the cycle's own files, `docs/dev-cycle.md`, `docs/constraints.md`), and such a branch ends as `stopped`: a review brief's at once, a self-merge brief's after a merge entry whose [1] the gate refuses (step 7; `docs/dev-cycle.md`, the Policy paragraph). [observed]
- **Where the owner said which merges wait for them**: `docs/dev-cycle.md`, the never-line paragraph. It holds only `workflows/` (Q-149 [2]: "you chose not to have most merging wait on you") and lists the costs accepted with that: self-merged `skills/`, `guides/`, `patterns/`, `scripts/`, `test/`, `hooks/` and `install.sh`. [observed]
- **The cycle record's `8.` line**: its template line is `8. briefs: <written this iteration, or none>; queue <k>/<slots> (...)`. The 2026-12-14 records marked a by-choice brief with the words "review by choice" and no reason, three in a parenthesis of their own and five as the last clause of a longer one. [observed]
- **Step 6's move of a closed brief**: `git mv` to `docs/working/briefs/closed/` when `--check-brief` prints `done` or `dropped`. Step 7 says nothing about moving a brief it merges; the next iteration's step 6 check does it. [observed]

## The evidence behind the motive (S5: is the benefit real?)

- `docs/working/dd-question-entry-beliefs.md` (read in full): eight by-choice briefs on 2026-12-14 and six merge entries on briefs the cycle marked that way, five with no decision. Its table shows that four of the six would have reached the owner anyway (Q-470 through the gate, since its branch also edits a `SKILL.md`, and Q-464, Q-466 and Q-468 through a floor refusal over shared report files), so two (Q-465, Q-467) exist for no cause but the label. The owner answered all six [1]: `Q-463..469: [1]` and `Q-470: [1]` (`docs/human-author/answers-12-14-26.txt`, lines 9 and 11). [observed]
- The eight reason sentences, from the briefs: six cite quota the loop spends, five a later change to an owner file, two what the change reaches ("which every loop and pr-prep pass runs", "an access boundary"). [observed]
- The earlier window: `docs/working/research-2026-11-25-rerun-040-asks-research.md` found five such entries in 2026-11-20 to 11-25. Two had a stated reason ("host code", "an enforcement file"), one rested on a mistaken belief, one on habit, one had none; "across the window the owner's read changed the outcome of 0 of 31 merge entries" (its line 345). [observed]
- So in both windows the cycle's choice of review has not yet produced one changed outcome. The motive is real, and the status quo is not a valid outcome here.

## Invariants

- The `brief` convention's fingerprint (`scripts/lib/migrations.sh`, `conv_source brief`) covers step 8 from "For each, write `docs/working/briefs/" to the line holding "line a loop's merge changes."; the `record` fingerprint covers step 9's record template. A change inside either needs a registry line in `scripts/lib/migrations.sh`, which is gate code and out of this brief's scope. Both passages stay byte-identical. [observed: `bash scripts/lib/migrations.sh check`]
- `test/scripts/build-loop-orchestrator.bats` pins, among others: "says why in one sentence holding `review by choice:`" (step 8); "An item needs the owner when acting on it would change what is theirs", "rest on a fact only they have, and no answer or decision of theirs settles it" and the sentence ending "is applied, one line quoting it with its PATH:LINE" (the Rules bullet); the `git mv` sentence in step 6; and the record template's `8.` line whole ("The 8. line gains no field"). All stay as they are. [observed]
- Step 7's use of the test for a loop's pick ("if it needs the owner by the Rules' test, offers ... **[4] merge with ALT**") must still read true after the Rules gain their clause. [observed]
- The skill is read in other repos, whose `docs/constraints.md` differs: the new text names no constraint by number.

## Prior art

- Step 8's riders paragraph already describes what the `8.` line holds in prose ("the record's `8.` line names it and the test it failed beside the brief, inside its `briefs:` text"), leaving the fingerprinted template alone. The by-choice reason follows that pattern.
- The 2026-12-14 record's last `8.` line already writes "(review: `skills/dev-cycle/` is gate code; ...)" for plain review and "None is review by choice."
- `docs/decisions/` says nothing about "by choice" (`rg -n -i 'by choice' docs/decisions` prints nothing). Decision-log row 72 (D5) records the floor plus "a per-project `Self-merge never:` line" as what keeps a path from self-merging. Left alone, as the brief asks.

## Gotchas

- Failure-pattern grep: no matches found
  - Keywords: `by.choice|merge.entr|owner.attention|attention|policy:|self-merge|dev-cycle/SKILL|skill-text|git.mv|staged|closed/` over `docs/failure-patterns.md`.
- **The new text is live only after a release.** A cycle reads `skills/dev-cycle/SKILL.md` from the installed image copy (`~/.claude/skills` resolves to `/opt/claude-workflows/skills`), so the watch's window starts at the first cycle record written after the release that carries this merge.
- **"The owner's answer can still change whether it lands" is true of every merge entry**, because [2] drop is always there. The positive test alone bounds nothing (stress test below); the sentence has to make the reason name a choice and an option.
- **A staged `git mv` blocks a merge.** Probe in a scratch repo: with the brief's rename staged and not committed, `git merge refs/heads/main` (main having changed the brief's `Status:` line) exits 2, "Your local changes to the following files would be overwritten by merge". Committed first, the merge follows the rename and the moved brief reads `Status: done`. So the 0546 refusal needs the move staged before the merge, which is what the rider's sentence rules out.

## Design choice 1: the shape of the by-choice sentence (divergent design)

Prior pruning grep: no matches found for [by choice, merge entr, review brief, policy: review, owner's attention] in `docs/decisions/*.md` "Pruned candidates" sections. No adjacent prior decision, so no candidate 0.

### Candidates

1. Do nothing: keep the sentence as it is.
2. An exclusion list: keep "by choice" and name the brief's three non-reasons.
3. A positive test alone: the reason must be something the owner's answer to the merge entry can still change.
4. A positive test with a named choice, plus the non-reasons: the reason names a real choice of the owner's about the finished work and the option ([2] drop or [3] changes needed) it could end in; the non-reasons are listed; with no such reason the brief is self-merge.
5. Drop "by choice": a brief the policy rules let self-merge is always written self-merge.
6. The owner's word only: such a brief is review only when an answer of the owner's on the default branch asks to see that unit, quoted with its PATH:LINE.
7. Ask first: a by-choice brief needs its own `you: judgment` entry, answered before the brief is written.
8. A budget: at most one by-choice brief per cycle day.
9. A gate-checked vocabulary: `--check-brief` refuses a by-choice sentence whose reason is not from a fixed list.
10. Re-test at collect: step 7 re-reads the reason when the loop is ready and self-merges the branch if it no longer holds.
11. Change the entry, not the brief: a by-choice brief ends in a `you: fyi` line, read and not decided.
12. Naive: add "sparingly; attention is the budget" to the sentence.
13. Ideal if effort were free: the owner lists the kinds of unit they want to see in a settings line, and the cycle has no discretion at all.

Health check: 2, 3, 4 and 12 all reword one sentence (agent text), so 7 to 11 and 13 were added on other dimensions: dispatch order (7, 10), a cap (8), gate code (9), the entry format (11), the settings (13). A do-nothing (1), a naive (12) and an effort-free option (13) are present.

### Constraints

- C1 (hard, brief criterion 2): the text names the three non-reasons (quota the loop will spend; a finding that may later lead to a change in an owner file; a path the floor or a never glob refuses, which is plain review). success: a bats case finds all three phrases in `sect '### 8. Build briefs'`.
- C2 (hard, brief criterion 2): the text says what it still allows, if anything, and that a reason is something the owner's answer to the merge entry can still change. success: the same bats case pins that sentence.
- C3 (hard, the brief's out-of-scope list): no change to the gate's scripts, the merge entry's format, `docs/constraints.md`, `docs/decisions/` or `docs/dev-cycle.md`. success: `git diff --name-only refs/heads/main...HEAD` lists only `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/failure-patterns.md`, the brief and this unit's own working docs and reviews, plus the rows the review loop appends to the shared `docs/reviews/override-log.md`.
- C4 (hard, the convention fingerprints): success: `bash scripts/lib/migrations.sh check` exits 0 with no new registry line.
- C5 (hard, repo H3): success: `scripts/run-tests.sh test/scripts/build-loop-orchestrator.bats` passes in the sandbox with a new case, and `scripts/hermeticity-lint --root .` passes.
- C6 (hard, repo H4): a judgment the text asks of the cycle enforces nothing. success: H4's own `rg` over the gate scripts prints nothing, and no script reads the reason.
- C7 (soft, repo S10): the owner reads an entry only when their answer can change something.
- C8 (soft, repo S6): the observable can come out negative, and a reader of an `8.` line can tell an allowed reason from one that is not.
- C9 (soft, repo S5): what real use needs is kept: a way to put a real choice to the owner with the finished work in hand.
- C10 (soft, repo S3): the Rules' test is pointed at, never restated.
- C11 (soft, repo S4): the prose sits at the step that sets the policy.
- C12 (soft, repo S8): small, and one revert undoes it.

### Compatibility matrix

| # | Approach | C1 | C2 | C3 | C4 | C5 | C6 | C7 | C8 | C9 | C10-12 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | do nothing | ✗ | ✗ | ✓ | ✓ | ✓ | ✓ | ⚠ | ✗ | ✓ | ✓ |
| 2 | exclusion list | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✓ |
| 3 | positive test alone | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✓ |
| 4 | test, named choice, non-reasons | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ |
| 5 | drop "by choice" | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ |
| 6 | the owner's word only | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ |
| 7 | ask first | ~ | ~ | ✓ | ✓ | ✓ | ✓ | ⚠ | ~ | ✓ | ~ |
| 8 | a budget | ✗ | ✗ | ✓ | ✓ | ✓ | ✓ | ~ | ~ | ✓ | ✓ |
| 9 | gate-checked vocabulary | ✓ | ~ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ |
| 10 | re-test at collect | ~ | ~ | ✗ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ |
| 11 | a `you: fyi` entry | ✗ | ✗ | ✗ | ✓ | ✓ | ✓ | ~ | ~ | ✓ | ~ |
| 12 | "sparingly" | ✗ | ✗ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ | ✓ | ✓ |
| 13 | a settings line | ~ | ~ | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✗ |

Pruned candidates:

- 1, 12: fail C1 and C2; the motive is established, so the status quo is not kept.
- 2: fails C2, and C8: a reason not on the list passes, and the earlier window's reasons ("host code", "an enforcement file") are not on the brief's list. Its list is folded into 4.
- 3: fails C1; and alone it bounds nothing, since [2] drop makes it true of every merge entry. Folded into 4.
- 7: two entries for one unit (⚠ on C7, the constraint the brief names first).
- 8: fails C1 and C2, and the number would be a budget nobody measured.
- 9, 10, 11, 13: each needs gate code, the entry format or a settings key (C3). 11 is the roadmap's own next item ("show on a merge entry when nothing but [1] is live"); 10 would have the cycle rewrite a brief's `Policy:` line after its loop was dispatched, which no step does today.

Three survive: 4, 6 and 5.

### Tradeoff matrix

| Approach | Effort | Risk | Hard constraints met | Key downside |
|---|---|---|---|---|
| 4 test, named choice, non-reasons | about 17 lines of skill text, 12 of test | medium: a cycle can still argue a reason into the allowed set | 6/6 | "a real choice of theirs" is read by the cycle |
| 6 the owner's word only | about 10 lines, 8 of test | low for attention; medium for a unit the owner would have wanted to see | 6/6 | stricter than the brief's goal: no way to ask with the finished work in hand |
| 5 drop "by choice" | about 6 lines, 6 of test | as 6, and the owner's own request has no rule to follow | 6/6 | fails C9 |

Falsifiable hypotheses:

- 4: if chosen, every by-choice brief in the ten cycle records after the release names a choice and an option on its `8.` line; counter-evidence is one whose reason is a named non-reason or names no choice.
- 6: if chosen, every by-choice brief in those ten records quotes an owner answer; counter-evidence is the owner saying, after a self-merge, that they wanted to see that unit first.
- 5: if chosen, the count in those ten records is zero; counter-evidence is the owner asking to see a unit and the cycle improvising a route for it.

Stress tests:

- **Push to extreme (4).** "Something the owner's answer can still change" holds for every merge entry, because the answer can always be [2] drop. So the sentence must have the reason name the choice and the option it could end in, and the choice must be a real one of the owner's that no answer or decision of theirs has settled. Changed 4's wording; this is the mitigation of its key downside.
- **Boring alternative (2 against 4).** The list alone is shorter, but two of the 2026-12-14 reasons and two of the 2026-11 ones are about what kind of path the work changes or how widely it runs, which the brief's three do not name. The owner settled that class in `docs/dev-cycle.md` (the never line and the costs accepted with it). So 4 names the kind of path as a non-reason too (design note below).
- **Invert the thesis (argue for 6).** In two windows the cycle's choice of review produced no changed outcome (0 of 31, then six entries all answered [1]). The owner's standing answers point the same way: Q-149 [2] (most merging does not wait on them) and their correction of 2026-10-20 that hardening had added stops nobody asked for. What survives for 4: the brief's Goal is 4 in so many words ("only for a reason that entry can still act on"); a small unit whose landing is a real choice is cheaper to put to the owner as the finished work than as a description asked beforehand; and 6 is one sentence away if 4 fails. That last point makes 6 the pre-named fallback, not a rival to settle now.
- **Failure-driven.** A new failure 4 and 6 both enable: barred from by-choice, a cycle files an entry before the brief that cites quota for an ordinary loop run. The Rules' test already exempts what an answer or decision settles (decision-log row 72 in `docs/decisions/log.md`, the build-loop design the owner walked, `Build-loop slots:` included, is one), and the watch below counts that shape too. Not solved in this unit.

### Decision presentation

```
┌─ DECISION: bound when a self-mergeable brief may be review "by choice" ─┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes        │
└─────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                        effort        risk     coverage     key downside
  ───  ──────────────────────────────  ────────────  ───────  ───────────  ──────────────────────────────
   4 ★ test, named choice, non-reasons ● ~29 lines   ◐ med    ● 6/6 hard   ◐ the cycle reads "real choice" (mitig.)
   6   the owner's word only           ● ~18 lines   ◐ med    ● 6/6 hard   ◐ stricter than the brief's goal
   5   drop "by choice"                ● ~12 lines   ◐ med    ● 6/6 hard   ○ the owner's request has no rule

╭─ [4] test, named choice, non-reasons   ★ recommended ───────────────────╮
│ effort    ~29 lines (17 of skill text, 12 of test)      risk   medium   │
│ coverage  6/6 hard · 6/6 soft (C8 partial)                              │
│ hypothesis  If chosen, every by-choice brief in the ten cycle records   │
│             after the release names a choice and an option on its       │
│             8. line; counter-evidence = one whose reason is a named     │
│             non-reason or names no choice.                              │
│ stress-tests applied                                                    │
│   · push to extreme → the reason must name the choice and the option    │
│   · boring alternative → the kind of path joins the non-reasons         │
│   · invert the thesis → 6 becomes the pre-named fallback                │
│ key downside  "a real choice of theirs" is the cycle's reading;         │
│               mitigated by the named choice and the watch's rule        │
╰─────────────────────────────────────────────────────────────────────────╯

▶ recommend [4] test, named choice, non-reasons · confidence 82% · runner-up [6], axis = how much is left to the cycle's reading
```

Expand another candidate's card by naming its number; the rows above carry each one's data.

### Decision (Path A, with a trigger-bound rule)

**Candidate 4**, because it is the brief's Goal as written and the only survivor that keeps a way to put a real choice to the owner with the finished work in hand. The axis of disagreement with 6 is how much is left to the cycle's reading; the project's stated preference on it is S10 (spend the owner's attention last), which favours 6, and the brief's Goal, which names 4. The evidence that would settle it arrives after the merge, so the decision is a rule, not a question for the owner now:

| Branch | Trigger, over the ten cycle records after the release that carries this merge | Action |
|---|---|---|
| Continue | no by-choice brief, or only ones whose `8.` line names a choice and an option | keep candidate 4 |
| Revisit | two by-choice briefs whose merge entries the owner answers [1] with nothing changed | re-read whether the allowed set earns its keep, before another is written |
| Reverse | one by-choice brief whose reason is a named non-reason or names no choice | replace the allowed set with candidate 6 (the owner's word only): one sentence, its own review unit |

Currently operating under: Continue.

## Other design choices (one line each)

- **The Rules' clause.** Two wordings: the bare clause the brief gives, or one that also says what does decide the merge. Picked the second ("the brief's policy (step 8) and `--merge` (step 7) decide whether that waits for them"), so the clause cannot be read as "merging work that edits their files needs no owner". Review pass 1 corrected its first wording, which said a loop's pick is always put to the test; step 7 does that only where a merge entry names the pick. Review pass 2 took the list of what `--merge` checks out of the clause: each list the clause tried left a check out, and step 7 is the one place that describes them.
- **A fourth non-reason: the kind of path, or how many sessions run the change.** The brief names three; this one is added because it is the other reason class both windows show, and the owner's never line already settles it (`docs/dev-cycle.md`, Q-149 [2]). Leaving it out would let "host code" pass as a by-choice reason and make the watch's falsifier a matter of opinion. Flagged in "For the dev cycle" so the merge entry can say so.
- **Where the reason appears on the record.** In step 8's prose, as `(review by choice: REASON)` inside the `8.` line's `briefs:` text. The template's `8.` line is fingerprinted and a test pins it whole, so it gains no field.
- **The token `review by choice:` stays.** A test pins it, the briefs and records hold it, and `rg` counts it.
- **Where the rider goes, and what it says.** Step 6, beside the `git mv` sentence, which is where the move is described. The brief's sentence is "moved to `closed/` only after main has been merged into the cycle's worktree". Step 9 commits before it merges main and has no step after that merge that stages a move, so the rider gives the one place the rule can be kept: the brief is not moved in the iteration that merges it, and the next iteration's check moves it, in a worktree made from the main that holds the merge (review pass 1, rubric row A3).
- **The by-choice paragraph stays outside the fingerprinted brief block**, where the 2026-12-01 unit put the sentence for the same reason.

## Plan

Approach: one test commit that pins the three passages (failing), then the skill text, then the failure-pattern entries and the docs sweep. All skill edits sit outside the two fingerprinted passages.

1. `test/scripts/build-loop-orchestrator.bats`: one new case pinning step 8's bounded sentence, the Rules' clause and step 6's rider (about 25 lines). Fails on main's text.
2. `skills/dev-cycle/SKILL.md`, step 8: replace the by-choice sentence with the bounded paragraph (about 17 lines).
3. `skills/dev-cycle/SKILL.md`, the Rules' "One decision per entry" bullet: one clause after the sentence that ends "with its PATH:LINE." (3 lines).
4. `skills/dev-cycle/SKILL.md`, step 6: the rider's sentence after "stage it again by name before step 9's commit." (4 lines).
5. `docs/failure-patterns.md`: FP-212 (the by-choice briefs) and FP-213 (the staged move).
6. Docs sweep (`rg -n 'by choice' skills workflows guides docs/working/plan-build-loop-handoff.md`), the verification runs, this doc's last sections.
7. Review-fix loop; then the brief's Status line, open to done, in the final change.

Implementation order: `1 → [2, 3, 4] → 5 → 6 → 7`.

Size: about 25 lines of skill text and 25 of test, far under the 400-line cap; `SKILL.md` is already 1450 lines and is not one of the files S8 names.

Test specification (manual: the change is prose whose only executable check is a pin, so the `test-strategy` skill was not run):

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| step 8 holds the bounded sentence | the allowed test, the four non-reasons, review without the sentence for a refused path, the self-merge default and the `8.` line's form are each found in step 8's section | characterization | `missing: <phrase>` names the first phrase not found |
| the Rules bullet holds the clause | the clause is inside the "One decision per entry" bullet | characterization | the same |
| step 6 holds the rider | the sentence is in step 6's section | characterization | the same |
| what was pinned before still holds | the existing cases (the 2026-11-26 brief's, the record template's `8.` line) pass unchanged | regression | bats names the case |
| fingerprints unchanged | `test/scripts/convention-migrations.bats` passes with no registry line added | regression | `refuse brief:` or `refuse record:` names the moved source |

Failure modes considered. `/pre-mortem`: not triggered (no enforcement file by `hooks/live-verify-gate.sh`'s patterns, under 500 lines, no trust boundary). `/architecture-review`: not triggered (one module, `skills/dev-cycle/`, and its test).

| Failure mode | Guard |
|---|---|
| The new paragraph lands inside the fingerprinted brief block | `bash scripts/lib/migrations.sh check` and `convention-migrations.bats` |
| The Rules' clause contradicts step 7's use of the test for a loop's pick | read against step 7 in research; the review's brief names this check (acceptance criterion 7) |
| The positive test is satisfied by any merge entry | the sentence requires a named choice and option; pinned by the test |
| The record's reason is promised but the template still says nothing | prose in step 8, pinned; the template's line pinned unchanged by the existing case |

Risks: the text is read by a model, so its effect shows only in later cycle records (the watch). Estimated context cost: research ~60k, implementation ~15k, review ~80k. Actual context cost (post-implementation): the review cost far more than estimated. Its subagents used about 545k tokens in pass 1 (four agents) and about 1,037k in pass 2 (six agents), by their completion notices; the main loop's own context was not measured; pass 3's count is under Verification.

## Rollback

`git revert -m 1 <this branch's merge commit>` on main restores the three passages, the test and the library. Nothing else needs undoing: no schema, data or settings change, and the installed copy follows main at the next release (`devcontainer-config/install.sh` in the release paste). A brief written under the new text keeps whatever `Policy:` line it has; none needs editing.

## Docs

- The skill text is the doc (brief criterion 6). `rg -n 'by choice' skills workflows guides docs/working/plan-build-loop-handoff.md` finds the new paragraph's lines and one unrelated line (`docs/working/plan-build-loop-handoff.md:73`, on gate code that stays on the floor "by choice"): no workflow, guide or other skill restates either sentence.
- `docs/decisions/` (left alone, as the brief asks) says nothing about "by choice": `rg -n -i 'by choice' docs/decisions` prints nothing. Decision-log row 72 (D5) names the floor and the per-project never line as what keeps a path from self-merging, which the new paragraph agrees with.
- `docs/dev-cycle.md` (the owner's, out of scope) is unchanged and still true: the paragraph points at its `Self-merge never:` line and repeats none of it.
- `docs/failure-patterns.md`: FP-212 (the by-choice briefs; cause `overbroad-guard`, fix `narrow-the-guard`) and FP-213 (the staged move; cause `ordering`, fix `reorder`).

## Verification

- `scripts/run-tests.sh --jobs 4` on `test/scripts/build-loop-orchestrator.bats`, `test/scripts/convention-migrations.bats`, `test/scripts/build-loop-free.bats`, `test/scripts/build-loop-health-prep.bats`, `test/questions-doc.bats`, `test/scripts/skill-paths.bats`, `test/skills/workflow-routers.bats` and `test/agents-gemini-sync.bats` (every suite that reads this skill's text, plus the skill-path and router checks): 206 of 206 pass with the skill text in place. The new case failed on main's text first ("missing: says why in one sentence ...").
- `bash scripts/lib/migrations.sh check`: exit 0; `fingerprint` prints the same five values before and after (brief `e46e5dd05e85ad95`, record `8e5db9c25b607a70`).
- `scripts/hermeticity-lint --root .`: 140 test files checked, no unstubbed network spawns.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`; the tests were not run confined.
- The staged-move mechanism: probed in a scratch repo (Gotchas above).
- Not verified here: that a cycle reading the new text writes fewer by-choice briefs. That is the watch below; no hermetic test can show it.
- Not run: `/self-eval dev-cycle` (pr-prep step 3a). The change rewords three passages and adds no step, input or output, and no loop since 2026-11-25 has rewritten that shared record for a skill-text unit.
- Size: 53 changed code lines against main before review (pr-prep step 1a's count); 60 after review pass 1's fixes; 59 after pass 2's.
- After review pass 1's fixes: the same eight suites again, 206 of 206; `bash scripts/lib/migrations.sh check` exit 0; `scripts/hermeticity-lint --root .` exit 0.
- After review pass 2's fixes: the same three checks again, with the same results (206 of 206, exit 0, exit 0).
- After review pass 3 and the merge of the default branch (one conflict, in `docs/reviews/override-log.md`, both sides' rows kept): the same three checks on the merged tip, with the same results; size still 59. Pass 3's subagents used about 1,026k tokens (seven agents).

## Files read

Last verified: 2026-12-14
skills/dev-cycle/SKILL.md
docs/working/dd-question-entry-beliefs.md
docs/working/briefs/2026-12-15-bound-review-by-choice.md
docs/working/briefs/2026-12-1*.md
docs/working/briefs/closed/2026-11-26-dev-cycle-one-decision-entries.md
docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md
docs/working/research-2026-11-25-rerun-040-asks-research.md
docs/working/cycles/cycle-2026-12-01.md
docs/working/cycles/cycle-2026-12-14.md
docs/working/idea-log.md
docs/roadmap.md
docs/dev-cycle.md
docs/human-author/answers-12-14-26.txt
docs/decisions/log.md
docs/failure-patterns.md
scripts/lib/migrations.sh
scripts/build-loop.sh
test/scripts/build-loop-orchestrator.bats
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md

## For the dev cycle

- **The watch to file** (brief criterion 4; a `trigger` entry in `docs/working/watching.md`). Subject: by-choice briefs after the bound. Window: the first ten cycle record files (`docs/working/cycles/cycle-*.md`) dated after the release that carries this merge, since a cycle reads the skill from the installed image copy and the old sentence steers every cycle until then. Count: list every `8.` line that holds the words, with `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/` over those files, and read each line: a brief marked by choice counts one, in whatever form the line marks it, and a line that only says none is by choice counts zero. The command prints lines from every record, so a line from a record outside the window is not counted and cannot fire the watch: the nine lines it prints from `cycle-2026-12-14.md` were written before the bound (eight mark a brief by choice with no reason, and one says none is by choice). (The narrower `\(review by choice` finds 3 of the 8 briefs so marked on 2026-12-14; the other five were written as the last clause of a longer parenthesis.) A brief marked without the form the skill gives, `(review by choice: REASON)` in a parenthesis of its own, counts as one whose reason names no choice. Fires on the first by-choice brief whose reason is one the sentence names as not a reason (quota, a later change to what is the owner's, the kind of path or how widely it runs, a path the floor or a never glob refuses) or that names no choice and no option ([2] drop or [3] changes needed): file agent work to replace the allowed set with "the owner's word only" (candidate 6 above: review for a self-mergeable brief only when an answer of the owner's asks to see that unit, quoted with its PATH:LINE), as its own review unit. Second look, no rule change by itself: two by-choice briefs in the window whose merge entries the owner answered [1] with nothing changed. Closes itself after the tenth record with no firing, the close line giving the count and each reason.
- **A displaced symptom the same watch can note.** With by-choice bounded, a cycle might instead file a `you: judgment` entry before a brief, citing quota for an ordinary loop run. The Rules' test already exempts what an answer or decision of the owner's settles (decision-log row 72 in `docs/decisions/log.md` is one: it records the build-loop design the owner walked, `Build-loop slots:` included), so such an entry would be the same misreading one step earlier. Nothing in this unit counts it mechanically.
- **Beyond the brief's three non-reasons, a fourth: the kind of path the work changes, or how many sessions run it.** It is the other reason class in both windows ("host code", "an enforcement file", "which every loop and pr-prep pass runs"), and the never-line paragraph of `docs/dev-cycle.md` (Q-149 [2]) records that the owner settled which kinds of path wait for them. The merge entry should say this in a line, since the owner asked for the first three and not, in so many words, for this one. Taking it out is a one-clause change if they prefer.
- **The Rules' clause has a second half the brief did not ask for**: "a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)". It keeps the new clause from contradicting step 7, which offers a loop's pick as option [4] when the pick needs the owner by the same test.
- **A residual this unit states and does not change** (security review, pass 1): step 7 puts a loop's tentative pick to the owner only in a merge entry. A self-merged brief's pick is named in the record and the final message, as before this unit. With fewer briefs written review by choice, more picks take that second path. A cycle that foresees such a choice when it writes the brief can still write it review by choice, naming the choice. The same holds for a later unit that changes a file that runs on the owner's host (`devcontainer-config/install.sh`, `hooks/`): neither the floor nor today's never line holds that kind of path, a cost the never-line paragraph of `docs/dev-cycle.md` records as accepted. Step 8 says only that a glob for such a file is its own question; review pass 2 took out a sentence saying such a path self-merges, which left out the brief's `Paths:` line.
- **The rider is in** (step 6, four lines): no `Rider left out:` line. It says the brief is left for the next iteration's check to move, which is how "only after main has been merged into the cycle's worktree" can be kept without a new step in step 9 (design note above).
- **Open briefs written before this merge keep their `Policy:` lines.** The new sentence governs briefs written after the release; nothing here asks the cycle to rewrite a by-choice brief already dispatched.
- **`docs/failure-patterns.md` gains FP-212 and FP-213.** If main gains an FP-212 first, the gate's duplicate-number refusal sends this branch back for a renumber.
- **Not in this unit, as the brief says**: the merge entry's format (the roadmap's "show on a merge entry when nothing but [1] is live"), and the review-fix cap that sends every capped loop to the owner.
