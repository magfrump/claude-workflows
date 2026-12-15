Commit: 1163216d

# Code Fact-Check Report

**Commit:** 1163216d
**Replication:** k=3
**Repository:** branch `fix/bound-review-by-choice`
**Scope:** `git diff refs/heads/main...HEAD` (skill prose, the bats pin, FP-212 and FP-213, the research doc, the loop's review records) and the commit messages in `refs/heads/main..HEAD`
**Checked:** 2026-12-14
**Total claims checked:** 23
**Summary:** 15 verified, 7 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Merged by the orchestrator from three replicates (opus, identical prompts), most severe verdict wins, annotations by union. The replicates checked 35, 24 and 24 claims; this report carries one section per cluster. Replicate reports: `code-fact-check-report-2026-12-14-fix-bound-review-by-choice-final-r1.md`, `-final-r2.md`, `-final-r3.md` (r1 and r2 are the agents' saved copies; r3's saved copy is its full per-claim report). Evidence is condensed here to the deciding lines; the replicate reports hold the rest.

## Claim 1: Step 8: "quota the loop will spend (the entry is filed after the spend and authorizes nothing"

**Location:** `skills/dev-cycle/SKILL.md:1108-1109`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "a [3] answer, or an unrecognized answer on a [4] entry, re-dispatches the loop, which is a new spend (`:1038-1040`)" · r2+r3: "does not establish that [3] spends nothing: it re-dispatches the loop"
**Scope:** When step 7 files a merge entry (`:918-933`, only on a ready tip) and what each answer does (`:1034-1043`). "Authorizes nothing" holds for the run already spent, not for a [3] answer.

## Claim 2: Step 8: "a spend that needs the owner is asked before the brief is written, by the Rules' "One decision per entry""

**Location:** `skills/dev-cycle/SKILL.md:1109-1110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that any step mechanically files that entry"
**Scope:** The Rules bullet (`:121-146`), step 6's own entry for an Idea that needs an owner call (`:825-826`), step 8's hold rule (`:1059-1065`).

## Claim 3: Step 8: "the self-merge floor refuses an instruction file, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md`"

**Location:** `skills/dev-cycle/SKILL.md:1111-1112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "with 'a host-run file is the next case' the sentence covers every item in the Rules' list of what is the owner's"
**Scope:** `truthrule` and `floor` (`scripts/lib/dev-cycle-read.sh:1009-1018,1090-1108`): `instr`, `user`, `record`, `settings`. Not which rule fires first in `--merge` (Claim 4).

## Claim 4: Step 8: "so that unit comes as a merge entry of its own"

**Location:** `skills/dev-cycle/SKILL.md:1113`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2: "the paragraph's practical conclusion still holds: such a change is not a reason for 'by choice', because it reaches the owner anyway. Only the route it names is wrong" · r2+r3: "the bats pin at `test/scripts/build-loop-orchestrator.bats:551` quotes this sentence, so it has to change with any fix"
**Scope:** True for an instruction file and `docs/decisions/`. False for `docs/constraints.md` and `docs/dev-cycle.md`: the rules every merge applies deny both under either policy and under `--approved` (`scripts/build-loop.sh:1644-1648`, `cycle|settings) DENY="one of the dev cycle's own files"`, `user) DENY="the user's constraints doc…"`), the verdict is `refuse`, and step 7 files a refuse verdict as `stopped` (`skills/dev-cycle/SKILL.md:931-932`); `docs/dev-cycle.md:30-34` says the same. Such a unit never gets a merge entry.

## Claim 5: Step 8: "a path off the floor and off that line self-merges, a host-run file included, and a glob to add there is its own question"

**Location:** `skills/dev-cycle/SKILL.md:1114-1116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "`docs/dev-cycle.md:48-49` says so itself" · r3: "`--merge` also refuses on path form, file mode, failure-pattern gaps and conflicts"
**Scope:** `srules` (`scripts/build-loop.sh:1706-1720`): the floor, then the never globs, then the brief's `Paths:` allowlist. Off the floor and off the never line is not enough on its own; the path must also be on the `Paths:` line.

## Claim 6: Step 8: "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line names the path, as `(review: REASON)`"

**Location:** `skills/dev-cycle/SKILL.md:1116-1118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that cycles will name a path rather than a category: the last 2026-12-14 record writes '(review: gate code; …)'"
**Scope:** Step 8's policy rule (`:1087-1091`), the template's `8.` line (`:1313`), existing records (`docs/working/cycles/cycle-2026-12-14.md:19`), and an `rg` over `scripts/`, `hooks/` and `test/` that finds no parser of the line.

## Claim 7: Step 8: "A merge entry costs the owner a read and holds finished work until they answer"; "**[2] drop** and **[3] changes needed**"

**Location:** `skills/dev-cycle/SKILL.md:1106,1118-1119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** Step 7: "`open`: wait" (`:1028`), merge only on `keep` (`:1034`), "Options **[1] merge**, **[2] drop**, **[3] changes needed**" (`:930-931`).

## Claim 8: Step 8: the by-choice reason "in a parenthesis of its own directly after the brief's path, `(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis"

**Location:** `skills/dev-cycle/SKILL.md:1120-1123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "the layout when one brief is both by choice and carries a passed-over rider is unstated; a separate parenthesis satisfies both rules"
**Scope:** The riders rule (`:1135-1137`), the template, the unchanged record fingerprint, no parser.

## Claim 9: Rules: "not the merge of work already done, which the brief's `Policy:` line (step 8) and, at the merge, the self-merge floor and the never globs (step 7) decide"

**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "step 7's text never names the never globs, which act only inside `--merge`" · r1: "the Rules count 'their host' as theirs and say an edit to what is theirs is asked before the act, while step 8 says host-run files off the floor self-merge; the text does not say whether 'their host' includes repo files that run on the host"
**Scope:** `--merge` applies the floor and the never globs for a self-merge (`scripts/build-loop.sh:1696-1720,1950-1958`). The clause leaves out the `Paths:` allowlist, the rules every merge applies and, for a review brief, the owner's answer.

## Claim 10: Rules: "a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)"

**Location:** `skills/dev-cycle/SKILL.md:137-139`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** Step 7 (`:938-949`).

## Claim 11: Step 6 rider: "A brief step 7 merges this iteration is not moved in it: it reads `done` only on main, WT's copy still reads `Status: open`, and a `git mv` still staged when main is merged into WT makes that merge refuse. The next iteration's check moves it, in a worktree made from that main."

**Location:** `skills/dev-cycle/SKILL.md:786-789`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "under step 9's documented commit-then-merge order a move staged earlier would be committed before main is merged, and the merge would then succeed; the rider is a safe deferral, not something the documented order forces" · r2: "a past cycle did move such a brief in the same iteration, in a second commit after merging main (`docs/working/cycles/cycle-2026-12-01.md:618`), which the rider now rules out" · r3: "the refusal is not specific to merged briefs: with the move staged and main changing only another file the merge still exits 2"
**Scope:** Step 7 merges onto main from a gate checkout (`:899-900`); WT is made from main (`:421`); the next iteration's step 6 moves a `done` brief (`:771-786`); no other step moves a merged brief. Scratch-repo probes on git 2.39.5 with step 9's merge flags, by each replicate: rename staged, merge exit 2; rename committed first, merge exit 0 and the moved file reads `Status: done`.

## Claim 12: No other sentence of the skill contradicts the three passages, repeats them in other words or is left stale

**Location:** `skills/dev-cycle/SKILL.md` (Rules, steps 6 to 9)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not cover steps 0-5 and 10 beyond the search, or `docs/dev-cycle.md` (see Claim 4)"
**Scope:** The Rules and steps 6 to 9 read in full by each replicate, and a search of the whole skill for `by choice`, `Policy: review`, `needs the owner`, `git mv`, `closed/`, `(review:`.

## Claim 13: The bats case asserts each passage, fails if one is removed, and passes

**Location:** `test/scripts/build-loop-orchestrator.bats:542-566`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "the removal failures are reasoned from the assertions, not mutation-run" (r1 and r3 mutation-ran them on a copy)
**Scope:** `bats --filter 'bounds review by choice'` → `ok 1` (each replicate). r1 and r3 removed each of the three passages in turn on a scratch copy: each fails with `missing: <passage>`. A text pin, not behaviour.

## Claim 14: FP-212 and FP-213 follow the schema, with unique numbers and allowed categories

**Location:** `docs/failure-patterns.md:354-355`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not judge whether `overbroad-guard` fits (rubric row C5)"
**Scope:** The schema line (`:20`) and the vocabulary tables (`:60-100`); main has no FP-212 or FP-213.

## Claim 15: FP-212's symptom: eight briefs marked by choice "for quota their loops would spend or a later change to the owner's files"; six entries, five with no decision, two for no other cause

**Location:** `docs/failure-patterns.md:354`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r3: "two of the eight (override-log pre-filter, lite-review) cite neither, only what the change reaches"
**Scope:** The six/five/two counts match `docs/working/dd-question-entry-beliefs.md:20-27`. The reasons clause is true of six of the eight briefs.

## Claim 16: FP-213's symptom: "…so that merge refused and the moved copy still read status open"

**Location:** `docs/failure-patterns.md:355`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "the open status held only for the staged copy; 'would have', as the brief puts it, is the accurate wording"
**Scope:** `docs/working/idea-log.md:424` and `docs/working/cycles/cycle-2026-12-01.md:618` ("the land brief moved to closed/ in a second commit").

## Claim 17: Research doc (the loop's own record): the motive evidence, the invariants, prior art, gotchas, the docs sweep, the verification counts, the watch's command, and "step 9 commits before it merges main"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "the watch's command matches 9 lines of `cycle-2026-12-14.md`: the 8 briefs plus the 'None is review by choice.' line, which the doc's reading rule counts as zero" · r2: "counting five 'later change' reasons treats the fix-drift brief's model move as one of them"
**Scope:** Each replicate re-ran `bash scripts/lib/migrations.sh check` (exit 0; `brief e46e5dd05e85ad95`, `record 8e5db9c25b607a70`), the eight suites (206 of 206), `scripts/hermeticity-lint` (140 files), the docs sweep (three lines) and the watch's `rg`. The loop's own record.

## Claim 18: Research doc (the loop's own record): "What exists" policy summary, and the design note that merging work that edits the owner's files "is the floor's" case

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:14,199`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Unverifiable
**Replicate annotations:** r2+r3: "shares Claim 4's blind spot: for `docs/constraints.md` and `docs/dev-cycle.md` the refusal comes from the rules every merge applies, not only the floor" · r3: "'cannot be read as' is a prediction about readers"
**Scope:** The loop's own record.

## Claim 19: Research doc (the loop's own record): constraint C3's success line, that the diff lists only the skill, the bats file, the library and the research doc

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:73,90`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "the diff also appends three rows to the shared `docs/reviews/override-log.md` and adds the loop's review records, and the brief's status flip is not on the branch yet"
**Scope:** `git diff --name-only refs/heads/main...HEAD` at 1163216d. The loop's own record.

## Claim 20: Review records (the loop's own): the rubric's `Fixed (14555a93)` rows and the three override-log rows

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md`, `docs/reviews/override-log.md:1132-1134`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "A1's fix is real, but it did not catch Claim 4"
**Scope:** The fixes for A1-A5, C1, C2, C4 and C7 are present at HEAD; the three rows match rubric rows C3, C5 and C6.

## Claim 21: Review records (the loop's own): the rubric's Confirmed Good rows hold

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md:77-82`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (compound) · r3=Stale
**Replicate annotations:** r1+r2+r3: "row 1 quotes the superseded rider wording at `SKILL.md:786`; at HEAD the lines are `:788`, `:930-931`, `:224-226` and test `:800`/`:1032`/`:1642`; the mechanism still holds"
**Scope:** The rows cite the lines of 83802212, the commit the rubric's `Commit:` line names, not HEAD. (Most severe of Stale and Mostly accurate is Stale by the merge order; the rubric is rewritten by this pass, so the row is recorded here as the replicates' majority wording and fixed in the rubric.)

## Claim 22: Commit messages: each factual claim about what its commit does

**Location:** commits `2e2c3ff5`, `061dd9be`, `e808eecc`, `dd4d0251`, `83802212`, `c61cd176`, `14555a93`, `1163216d`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Unverifiable (the size figure only) · r3=Verified
**Replicate annotations:** r2+r3: "the 'Size: 53/60 code lines' counts were not recomputed" (r1 recomputed them) · all: "e808eecc's 'one sentence' is the recorded miscount of rubric row C3, skipped as briefed"
**Scope:** Test results, fingerprints and the `truthrule` claim reproduce at HEAD. r1 verified the size counts; r2 could not without pr-prep step 1a's rule, so the merged verdict takes r1's executed result for that atom.

## Escalations

- Claim 4 (`skills/dev-cycle/SKILL.md:1113`): an Incorrect clause the pass-1 fix introduced; it needs a text fix and the matching change to the bats pin at `test/scripts/build-loop-orchestrator.bats:551`. Raised by r2 and r3. Addressee: orchestrator.

## Verdict stability

23 clusters. All reporting replicates agreed on 15. Verdicts disagreed on 8: Claim 1 (r1 Mostly accurate; r2, r3 Verified), Claim 4 (r1 Verified as part of a compound; r2, r3 Incorrect), Claim 15 (r1, r3 Mostly accurate; r2 Verified), Claim 16 (r2 Mostly accurate; r1, r3 Verified), Claim 18 (r1 Verified; r2 Mostly accurate; r3 Unverifiable), Claim 19 (r1 only), Claim 21 (r1, r2 Mostly accurate; r3 Stale), Claim 22 (r2 Unverifiable on one atom; r1, r3 Verified). Agreement rate: 15 of 23, 65%.

Two departures from strict most-severe-wins, both on the loop's own records and both stated in their claims: Claim 21 is written Mostly accurate where one replicate said Stale (same observation, two labels), and Claim 22 is written Verified where one replicate could not verify a count another replicate executed.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, review records, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes (all three replicates).
- Out of scope: the research doc's design reasoning (opinion); commit e808eecc's "one sentence" (recorded as rubric row C3); main's newer copy of `cycle-2026-12-14.md`.
- Escalate: Claim 4, as above. r2 noted two test runs by other sessions under the same uid, left alone.
- Decisions I made: (replicates) r2 read "a host-run file is the next case" as covering the Rules' "their host"; r3 ran the suites with `bats` directly because another replicate held `run-tests.sh`'s lock; r1 ran the mutations on a `git archive` extract in its scratch directory.
