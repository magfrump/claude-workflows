Commit: 83802212

# Code Fact-Check Report

**Commit:** 83802212
**Replication:** k=1 (loop pass, decision 031)
**Repository:** branch `fix/bound-review-by-choice`
**Scope:** `git diff refs/heads/main...HEAD` (`docs/failure-patterns.md`, `docs/working/research-2026-12-15-bound-review-by-choice.md`, `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`) and the six commit messages in `refs/heads/main..HEAD`
**Checked:** 2026-12-14
**Total claims checked:** 34
**Summary:** 25 verified, 6 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

The orchestrator's record of the single fact-check agent's report (opus). The agent returned its report as its final message; per-claim evidence is condensed here to the verdict, the location and the point. The agent's execution logs were written to its scratch directory (not kept): `bash scripts/lib/migrations.sh check`, the new bats case, a scratch-repo probe of a staged `git mv` under `git merge`, `scripts/hermeticity-lint`, `scripts/confine-tests.sh --probe` and the eight affected suites.

## Claim 1: FP-212's symptom: by-choice briefs for spent quota and later owner-file changes, "so six merge entries reached the owner, five of them with no decision"

**Location:** `docs/failure-patterns.md:354`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Schema, number, categories and the counts against `docs/working/dd-question-entry-beliefs.md`. Does not establish that all six entries were caused only by the label.

Schema, unique number and categories (`cause:overbroad-guard`, `fix:narrow-the-guard`) hold. The six/five counts match the source's summary (`dd-question-entry-beliefs.md:27`), but its own table (`:20-25`) puts Q-470 at review by gate and Q-464, Q-466, Q-468 at the owner by a floor refusal anyway; only Q-465 and Q-467 reached the owner solely because of the label.

## Claim 2: FP-213's symptom: a `git mv` of a brief merged in step 7, staged before main was merged into the cycle worktree, made that merge refuse

**Location:** `docs/failure-patterns.md:355`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Schema, categories and the event as `docs/working/idea-log.md:424` and `docs/working/cycles/cycle-2026-12-01.md:616-618` record it. Not the session's exact command order.

## Claim 3: Research doc "What exists" (the by-choice sentence's origin, the uses of the needs-the-owner test, the fingerprinted block's extent, the never-line paragraph, the `8.` template, step 7 silent on moving a merged brief)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:10-17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Each listed fact against this branch's files. The loop's own record. Note: `docs/dev-cycle.md:49-55` also names `patterns/` among the accepted costs, which the research doc omits.

## Claim 4: Research doc: the answers-file lines, the counts of reasons (six quota, five later owner file, two reach), "0 of 31"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:21-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** `docs/human-author/answers-12-14-26.txt:9,11`, the eight `review by choice:` sentences in the briefs, `docs/working/research-2026-11-25-rerun-040-asks-research.md:345`. The loop's own record.

## Claim 5: Research doc: "six merge entries that exist only because of the label, five with no decision"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:21`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** The claim against its cited source. The loop's own record.

The same overstatement as Claim 1: "only because of the label" holds for two entries. The motive stands (five held no decision).

## Claim 6: Research doc "Invariants" (both fingerprinted passages byte-identical; the listed bats pins)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:28-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** `bash scripts/lib/migrations.sh check` exit 0; `brief e46e5dd05e85ad95` and `record 8e5db9c25b607a70` on the branch and on main. The loop's own record.

## Claim 7: Research doc "Gotchas" (failure-pattern grep no matches; the installed copy's symlink; the staged-`git mv` probe)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:41-45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The grep over main's library, the symlink in this container, git 2.39.5. The loop's own record.

## Claim 8: Research doc: candidate 10 "would have the cycle rewrite a brief's `Policy:` line, which `--cycle-diff` refuses"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:109`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** `--cycle-diff`'s rules (`scripts/build-loop.sh:240-323,2926-3034`). Not whether another check would object. The loop's own record.

`cycle_rules` has no rule on a brief's `Policy:` line; its brief rules cover `Asked:` lines and renames. Affects only one pruning reason of a rejected candidate, which constraint C3 also prunes.

## Claim 9: Research doc "Prior art" (`docs/decisions/` holds no "by choice"; decision-log row 72; the 2026-12-14 record's last `8.` line)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:35-37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** `rg -n -i 'by choice' docs/decisions` exit 1; `docs/decisions/log.md:95`; `docs/working/cycles/cycle-2026-12-14.md:576`. The loop's own record.

## Claim 10: Research doc: the docs sweep "finds only the two lines of the new paragraph … and `docs/working/plan-build-loop-handoff.md` does not hold the words"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:233`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The literal output of the named command. The loop's own record.

The command prints three lines: `skills/dev-cycle/SKILL.md:1101`, `:1116` and `docs/working/plan-build-loop-handoff.md:73` (an unrelated use: gate code "stays on this list by choice"). No doc restates either sentence.

## Claim 11: Research doc "Verification" (206 of 206; fingerprints; hermeticity-lint 140 files; `confine-tests.sh --probe` exit 3; 53 changed code lines)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:240-247`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Each run repeated in this sandbox at 83802212. Not a confined run (no confinement primitive here). The loop's own record.

## Claim 12a: Research doc: the watch's count command leaves out a "none is by choice" line and finds a bare `(review by choice)`

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:276`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The regex against the prescribed form and the bare parenthesis. Not other forms (Claim 12b).

## Claim 12b: Research doc: the same command as the count of by-choice briefs in a record window

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:276`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The command's recall on the records that motivated the change. Not how future cycles will word the line.

It finds 3 of the 8 by-choice briefs in `docs/working/cycles/cycle-2026-12-14.md`; the other five (`:197,230,265,299,334`) are written "(…; review by choice)", where the parenthesis does not open with the words. A cycle that drifts from the prescribed form, the case the watch's Reverse trigger exists for, would be missed.

## Claim 13: Rules clause: the test "governs asking before an act … not the merge of work already done, which the brief's policy lines and the self-merge floor decide (step 8)"

**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Step 8's policy lines (`:1086-1089`), step 7's fall-through (`:901-903`), `floor()` (`scripts/lib/dev-cycle-read.sh:1090-1107`). The clause folds the never globs into "policy lines".

## Claim 14: Rules clause: "a loop's pick inside that work is still put to it (step 7)"

**Location:** `skills/dev-cycle/SKILL.md:137`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Step 7's ready-branch pick handling (`:936-947`).

Step 7 applies the test to a pick only in a review brief's merge entry (`:942-944`); a self-merge brief's pick is named, not tested (`:945-946`). The clause reads broader than step 7 does; it does not contradict it.

## Claim 15: Step 6 rider: "A brief step 7 merges this iteration reads `done` only on main"

**Location:** `skills/dev-cycle/SKILL.md:784-785`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Where step 7's merge lands (`:895-901`, a detached checkout of main) and what `--check-brief` reads (`:217-221`).

## Claim 16: Step 6 rider: "a `git mv` staged when that merge runs makes it refuse, and WT's copy still reads `Status: open`"

**Location:** `skills/dev-cycle/SKILL.md:786-787`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** git 2.39.5, step 9's own merge flags, a staged rename of a file the incoming side modifies. Rename staged: merge exit 2, the file reads `Status: open`. Rename committed first: merge exit 0, the moved file reads `Status: done`.

## Claim 17: Step 6 rider: "so it is moved only after main has been merged into WT (step 9)"

**Location:** `skills/dev-cycle/SKILL.md:785-786`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The rule against step 9's land order and the probe. Not what a cycle does when it leaves that order.

Step 9 commits (`:1339-1341`) before it merges main (`:1377`, `:1383-1384`), so in the documented order a staged move is already committed when the merge runs, and a committed rename merges cleanly. Step 9 gives no point after its merge where the move would be staged and committed. The Flow runs step 6 before step 7, so step 6 never sees a same-iteration merged brief as `done`: the rider guards a move made out of step order (the 0546 iteration made it in step 7). In practice the rule means "leave it for the next iteration", which its last sentence says.

## Claim 18: Step 6 rider: "Left where it is, the next iteration's check moves it."

**Location:** `skills/dev-cycle/SKILL.md:787`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Step 6's In-flight check on the next iteration (`:215-216`, `:766-782`). Not the case where the roadmap line was dropped.

## Claim 19: Step 8: "quota the loop will spend (the entry is filed after the spend and authorizes nothing"

**Location:** `skills/dev-cycle/SKILL.md:1106-1107`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** When step 7 files a review merge entry (`:916-931`) and what `keep` does (`:1032-1039`).

## Claim 20: Step 8: "a spend that needs the owner is asked before the brief is written, by the Rules' "One decision per entry""

**Location:** `skills/dev-cycle/SKILL.md:1107-1108`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The Rules bullet as amended (`:121-137`) and step 8's hold rule (`:1057-1066`). Main's Rules text said nothing about timing.

## Claim 21: Step 8: "a finding that may later lead to a change in an owner file (the later unit that makes that change is stopped by the self-merge floor on its own, and gets its own entry)"

**Location:** `skills/dev-cycle/SKILL.md:1108-1110`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** `floor()` and step 7's fall-through for the files the Rules call "what is theirs". Not host-run or enforcement files outside the floor.

True for the Rules' listed files (an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`): the floor refuses each and the refusal falls through to a merge entry. "Owner file" is not defined anywhere in the skill. The floor does not stop host-run or enforcement files (`install.sh`, `hooks/`; `docs/dev-cycle.md:49-55` says those self-merge), and two of the eight motivating reasons named such files.

## Claim 22: Step 8: "the owner's `Self-merge never:` line says which kinds wait for them, and a glob to add there is its own question"

**Location:** `skills/dev-cycle/SKILL.md:1110-1112`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** `docs/dev-cycle.md:11,44-47`, its reader (`scripts/build-loop.sh:1219-1236`), and `--cycle-diff` refusing a cycle edit to that file.

## Claim 23: Step 8: "A path the floor or a never glob refuses is not a choice: that brief is plain review and names the path."

**Location:** `skills/dev-cycle/SKILL.md:1112-1113`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Consistency with step 8's policy rule (`:1085-1089`). "Names the path" is new; no other step requires it.

## Claim 24: Step 8: "A merge entry costs the owner a read and holds finished work until they answer"

**Location:** `skills/dev-cycle/SKILL.md:1113-1114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Step 7's review route (`:1026-1036`, `:1060-1062`). Not auto send-backs.

## Claim 25: Step 8: "which of **[2] drop** and **[3] changes needed** it could end in"

**Location:** `skills/dev-cycle/SKILL.md:1104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The merge entry's option labels (`:928-929`).

## Claim 26: Step 8: the record's `8.` line gives each by-choice reason "as `(review by choice: REASON)` after the brief's path"

**Location:** `skills/dev-cycle/SKILL.md:1114-1117`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The template (`:1307`), the unchanged fingerprint, and every script or test that reads records: none parses the `8.` line's content. Not whether a REASON holding `; ` reads unambiguously to a person.

## Claim 27: The new test's title (bounds review by choice, the needs-the-owner test before the act, a merged brief moved only after main is merged in)

**Location:** `test/scripts/build-loop-orchestrator.bats:542-565`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The case passes and pins each of the three passages literally (removing any one fails its own assertion; reasoned, not mutation-run). A text pin, not behaviour.

## Claim 28: Test comment: the paragraph sits below the block the brief convention is fingerprinted from

**Location:** `test/scripts/build-loop-orchestrator.bats:557-559`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The line comparison (1101 > 1098, the end marker in `scripts/lib/migrations.sh:105`).

## Claim 29: Commit 061dd9be: both passages outside the fingerprinted blocks; the three non-reasons; the record's `8.` line carries the reason

**Location:** commit `061dd9be`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The commit's description against the final diff.

## Claim 30: Commit e808eecc: "Step 6 gains one sentence"; four changed lines outside tests; the staged rename makes `git merge` exit 2

**Location:** commit `e808eecc`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The three statements. The added text is two sentences, not one; the other two statements hold.

## Claim 31: Commit dd4d0251: no other doc restates either sentence; `docs/decisions/` says nothing about "by choice"; 53 code lines

**Location:** commit `dd4d0251`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** "Restates", which the plan's unrelated "by choice" does not do.

## Claim 32: Commit 83802212: the three corrections it names

**Location:** commit `83802212`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The corrections as stated. Not the count command's full recall (Claim 12b).

## Claim 33: Commit 2e2c3ff5: the test "fails until the skill text lands"

**Location:** commit `2e2c3ff5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Main's text lacks the pinned phrases. Not a run of the test at that commit.

## Contradiction sweep (the brief's criterion: no other step contradicts the new sentences)

The agent read steps 6, 7, 8, 9 and the Rules in full and searched for `by choice`, `Policy: review`, `needs the owner`, `git mv`, `closed/`, `merge itself` and `quota`. It found no sentence the three new passages contradict or leave stale. Step 7's [4] rule is narrower than the new Rules clause (Claim 14), and the Flow's step order means the rider governs an out-of-order move (Claim 17).

## Escalations

- Claim 12b: the watch's regex under-counts by-choice briefs on real records. Addressee: orchestrator.
- Claim 17: the rider's step-9 timing has no landing step after the merge. Addressee: orchestrator.
- Claim 21: "owner file" is undefined, and host-run or enforcement files self-merge. Addressee: orchestrator.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes.
- Out of scope: the research doc's design-rationale prose (candidate ranking, stress tests, the Decision section) is opinion, not checkable; the brief's own `Status: open` line is not in the diff yet.
- Escalate: Claims 12b, 17 and 21, as above.
- Decisions I made: Claim 17 rated Mostly accurate, not Incorrect (each atom is true as git behaviour; the gap is that step 9's own order never reaches the case). Claim 27's removal cases were reasoned from the assertions, not mutation-run, because the worktree must not be modified.
