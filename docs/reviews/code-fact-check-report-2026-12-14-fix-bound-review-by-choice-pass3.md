Commit: 2ffecdd9

# Code Fact-Check Report

**Commit:** 2ffecdd9
**Replication:** k=3
**Repository:** branch `fix/bound-review-by-choice`
**Scope:** `git diff refs/heads/main...HEAD` (skill prose, the bats pin, FP-212 and FP-213, the research doc, the loop's review records) and the commit messages in `refs/heads/main..HEAD`
**Checked:** 2026-12-14
**Total claims checked:** 22
**Summary:** 18 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Merged by the orchestrator from three replicates (opus, identical prompts), most severe verdict wins, annotations by union. The replicates checked 24, 26 and 28 claims; this report carries one section per cluster. Replicate reports, each the agent's full saved copy: `code-fact-check-report-2026-12-14-fix-bound-review-by-choice-pass3-r1.md`, `-pass3-r2.md`, `-pass3-r3.md`. Evidence is condensed here to the deciding lines; the replicate reports hold the rest. This is the loop's third pass and its second confirming pass; the reports named `-final*` are pass 2's, at 1163216d.

## Claim 1: Step 8: the reason is "something the owner's answer to the merge entry can still change", naming "which of **[2] drop** and **[3] changes needed** it could end in"

**Location:** `skills/dev-cycle/SKILL.md:1103-1106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** The labels and numbers match step 7's merge entry (`:930-931`: "Options **[1] merge**, **[2] drop**, **[3] changes"). Does not establish that a cycle will apply the bound; only later records can show that.

## Claim 2: Step 8: "quota the loop will spend (it is spent before the entry is filed, so no answer to the entry can stop it"

**Location:** `skills/dev-cycle/SKILL.md:1108-1109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "a [3] answer re-dispatches, which is a new spend and outside the clause (`:1038`)"
**Scope:** Step 7 files a review brief's merge entry only once the loop reads `ready` (`:918-919`). Covers the spend before the entry; does not cover a spend a [3] answer starts.

## Claim 3: Step 8: "a spend that needs the owner is asked before the brief is written, by the Rules' "One decision per entry""

**Location:** `skills/dev-cycle/SKILL.md:1109-1110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** The Rules list spending the owner's quota in the test (`:129-130`), the new clause puts the ask before the act (`:134-135`), and steps 6 and 8 hold and file such items (`:826`, `:1059-1068`).

## Claim 4: Step 8: "a finding that may later lead to a change in what is theirs (the later unit that makes that change has its own policy line, from the rules above)"

**Location:** `skills/dev-cycle/SKILL.md:1110-1112`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "does not say the later unit waits: a file that runs on the owner's host is off the floor and can self-merge, which `docs/dev-cycle.md:44-55` records as an accepted cost; the text no longer claims otherwise"
**Scope:** Every brief gets a policy line from step 8's rule (`:1087-1091`). Does not establish which policy the later unit gets.

## Claim 5: Step 8: "beyond the floor, the owner's `Self-merge never:` line says which kinds of path wait for them, and a glob to add there, for a file that runs on their host or for any other kind, is its own question"

**Location:** `skills/dev-cycle/SKILL.md:1112-1115`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that the floor and the never line are the only things that send a path to the owner: the `Paths:` allowlist also turns a self-merge into review, and the N rules refuse some paths on every merge; the sentence does not claim otherwise" · r3: "the Rules' 'their host' (`:130`) is still undefined for repo files that run on the host; this predates the branch"
**Scope:** `scripts/build-loop.sh` reads and applies the line (`:1708-1711`); `docs/dev-cycle.md:11` holds it and is the owner's file, which every merge refuses to change.

## Claim 6: Step 8: "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`"

**Location:** `skills/dev-cycle/SKILL.md:1115-1117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** Matches the policy rule (`:1087-1091`), the unchanged and pinned template line, and records that already write `(review: ...)` (`docs/working/cycles/cycle-2026-12-14.md:19,98,576`). `rg` over `scripts/`, `test/` and `hooks/` finds no reader of an `8.` line's content, only template pins and `8. briefs: none` fixtures.

## Claim 7: Step 8: "A merge entry costs the owner a read and holds finished work until they answer"

**Location:** `skills/dev-cycle/SKILL.md:1117-1118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** An open merge entry waits (`:1028`, `:1034`).

## Claim 8: Step 8: the record form "in a parenthesis of its own directly after the brief's path, `(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis"

**Location:** `skills/dev-cycle/SKILL.md:1118-1122`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "the order beside a rider note is unstated (rubric C10, declined)"
**Scope:** Consistent with the riders rule for the same line (`:1134-1136`) and the pinned template. Nothing parses the line.

## Claim 9: Rules: "The test governs asking before an act (a spend, an edit to what is theirs), while an answer can still stop it, not the merge of work already done: the brief's policy (step 8) and `--merge` (step 7) decide whether that waits for them"

**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "the Rules' 'their host' is still undefined for repo files that run on the host (predates the branch; rubric row A7)"
**Scope:** Step 8 sets the policy (`:1087-1091`); `scripts/build-loop.sh:1336` combines the repo's and the brief's policy, a review brief merges only under `--approved`, and a path refusal falls through to a merge entry (`:903-906`). No other decider is left out.

## Claim 10: Rules: "a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)"

**Location:** `skills/dev-cycle/SKILL.md:137-139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** Step 7, `:944-948`: [4] is offered only if the pick needs the owner; a self-merge brief's record and final message name it under its `merged` line.

## Claim 11: Step 6 rider: "a `git mv` still staged when main is merged into WT makes that merge refuse"

**Location:** `skills/dev-cycle/SKILL.md:788-789`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** all: "under step 9's written order (commit, then merge main) a same-iteration move would be committed first and the merge would succeed; the rider guards against a move made out of that order, as iteration 2026-12-02-0546 made"
**Scope:** Each replicate ran a scratch-repo probe on git 2.39.5 with step 9's merge flags: with the rename staged, exit 2 ("Your local changes to the following files would be overwritten by merge"); with it committed first, exit 0 and the moved file reads `Status: done`.

## Claim 12: Step 6 rider: "A brief step 7 merges this iteration is not moved in it: it reads `done` only on main, WT's copy still reads `Status: open` ... The next iteration's check moves it, in a worktree made from that main."

**Location:** `skills/dev-cycle/SKILL.md:786-789`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "two earlier cycles moved a brief merged in the same iteration, after merging main (`cycle-2026-12-01.md:618`, `cycle-2026-12-02.md:396`); the rider ends that practice"
**Scope:** Step 7 merges from a gate checkout of main (`:897-902`); WT is made from main at the iteration's start (`:420-421`); the next iteration's step 6 moves a brief that reads `done` on main (`:771-784`); a `done` brief holds no slot meanwhile (`:225-226`); no other step moves a merged brief.

## Claim 13: No other sentence of the skill contradicts, duplicates in other words or is left stale by the three passages

**Location:** `skills/dev-cycle/SKILL.md` (Rules and steps 6 to 9 read whole)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** Searches for `by choice`, `Policy: review`, `needs the owner`, `git mv`, `closed/`, `(review:` and `merge entr`. Does not cover other skills or workflows beyond the research doc's docs sweep.

## Claim 14: The bats case asserts what its title and comments say, passes, and fails if any of the three passages is removed

**Location:** `test/scripts/build-loop-orchestrator.bats:542`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "the removal check was read statically (each `want` is an exact substring with `|| return 1`)" · r2: "ran the test body against scratch copies with one passage altered each; each printed `missing:` for its own passage"
**Scope:** `bats --filter 'bounds review by choice'` gives `ok 1`, exit 0, in all three runs.

## Claim 15: FP-212 and FP-213: schema, unique numbers, allowed categories, and the facts in each symptom

**Location:** `docs/failure-patterns.md:354-355`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "FP-213's date is the date the pattern was recorded, as the schema defines it; the incident was 2026-12-02" · r3: "the 0546 cycle record says only that main was merged in and the brief moved in a second commit; the refusal itself rests on `docs/working/idea-log.md:424`"
**Scope:** Counts and reason classes match `docs/working/dd-question-entry-beliefs.md:19-27,52`; the four categories are in the file's tables; main ends at FP-211.

## Claim 16: Research doc (the loop's own record), "What exists": "`--merge` refuses some paths on every merge ... and step 7 files such a branch as `stopped`"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:14`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "the skill text makes no such claim, so nothing a cycle acts on is affected"
**Scope:** The list of refused paths is right and such a branch ends as `stopped`. Under self-merge it first reaches the owner as a merge entry whose [1] the gate then refuses (`skills/dev-cycle/SKILL.md:904-906`; `docs/dev-cycle.md:33-34`); the sentence leaves that route out.

## Claim 17: Research doc (the loop's own record), "What exists": "The 2026-12-14 records wrote a by-choice brief as "(review by choice)" with no reason"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:16`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r1+r3: "the same doc's watch paragraph states this correctly"
**Scope:** No reason holds for all eight. Three use the bare parenthesis (`cycle-2026-12-14.md:19,98,466`); five write it as the last clause of a longer one (`:197,230,265,299,334`).

## Claim 18: Research doc (the loop's own record), the watch: its `rg` command prints nine lines of `cycle-2026-12-14.md`, which "give no reason"; the narrower pattern finds 3 of 8

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:278`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "eight of the nine mark a by-choice brief with no reason; the ninth (`:576`) matches only on 'None is review by choice', and its three briefs carry `(review: ...)` reasons"
**Scope:** The command was run by all three: nine lines, all in that record; the 3-of-8 and five-in-a-longer-parenthesis counts are right. Does not establish how the watch behaves on later records.

## Claim 19: Research doc (the loop's own record): "The Rules' test already exempts what an answer or decision of the owner's settles (the `Build-loop slots:` line is one)"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:132,279`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "`:279` is in 'For the dev cycle', which a later cycle reads; the displaced-symptom note is the one place that relies on it"
**Scope:** The Rules list where a settling answer may sit (`skills/dev-cycle/SKILL.md:132-134`: a questions answer line, an answers file, a `docs/decisions/` record). `docs/dev-cycle.md`, where the slots line lives, is not on the list; decision-log row 72 (`docs/decisions/log.md:95`) is the record that settles routine loop spending. Does not establish whether a cycle would treat a routine loop's quota as settled.

## Claim 20: Research doc (the loop's own record): the remaining factual claims (answers-file lines; the two-of-six split; "0 of 31"; the never line and its accepted costs; the `nrules` list; the fingerprints; the `docs/decisions` search and the docs sweep; the test counts; step 9 commits before it merges main; the size, 59)

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "ran only the orchestrator suite (69 of 69) and counted the other seven; r1 and r2 ran all eight"
**Scope:** Eight suites 206 ok, 0 not ok; `bash scripts/lib/migrations.sh check` exit 0 with brief `e46e5dd05e85ad95` and record `8e5db9c25b607a70`; hermeticity-lint exit 0, 140 files; `confine-tests.sh --probe` exit 3; HEAD's numstat gives 59. Does not cover the doc's design reasoning or estimates.

## Claim 21: Review records (the loop's own): the rubric's `Fixed (14555a93)` and `Fixed (bc05643f)` rows, its Confirmed Good rows at HEAD, and the five override-log rows

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md`, `docs/reviews/override-log.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Scope:** Each Fixed row matches what its commit changed; every Confirmed Good row's cited lines hold at HEAD; the skill grew 119106 - 116734 = 2,372 bytes, as the override-log row says.

## Claim 22: Commit messages: each factual claim about what its commit does

**Location:** `git log refs/heads/main..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable (the size figures, the token totals and the drift check's exit codes) · r2=Verified · r3=Verified
**Replicate annotations:** all: "e808eecc's 'one sentence' is the recorded miscount of rubric row C3, skipped as briefed"
**Scope:** Change lists, dispositions and test results reproduce. r2 re-derived the size (59); the token totals come from task notices that are not in the repo, and no replicate re-ran the fix-drift check, so those two atoms stay unverified by any replicate.

## Escalations

None. r1 and r3 wrote "nothing"; r2 wrote "nothing blocking" and asked only that the rider's note on Claim 11 be kept (it is, in that claim's annotations).

## Verdict stability

22 clusters. All reporting replicates agreed on 19. Verdicts differed on 3: Claim 16 (r2 Mostly accurate; r1, r3 Verified), Claim 18 (r3 Mostly accurate; r1, r2 Verified) and Claim 22 (r1 Unverifiable on three atoms; r2, r3 Verified). Claims 17 and 19 were each surfaced by two replicates, which agreed. Agreement rate: 19 of 22, 86%. On the 15 clusters about the skill, the test and the failure-pattern entries, it is 15 of 15.

One departure from strict most-severe-wins, on the loop's own records and stated in its claim: Claim 22 is written Verified where one replicate could not verify three atoms; another replicate executed one of them (the size), and the other two (token totals, drift-check exit codes) are named in the claim's Scope as unverified by any replicate.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, review records, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes (all three replicates); no contradicting sentence found in the skill.
- Out of scope: the research doc's design reasoning and estimates; commit e808eecc's "one sentence" (rubric row C3); the rubric's own `Commit:` and Scope lines, which this pass rewrites.
- Escalate: nothing.
- Decisions I made: (replicates) r1 and r3 read the bats removal check statically, r2 ran it; r3 ran one suite and counted the rest; r2 graded Claims 16 and 19 Mostly accurate, not Incorrect, because each leaves out a route and states no wrong mechanism.

---

Stage 2.5 (one agent, opus, k=1 by design) gave verdicts on the four claims the critics routed, split into six atoms and numbered from 23. Its section follows as returned: 4 verified, 1 incorrect (23b), 1 unverifiable (25b).

## Submitted Claims

## Claim 23a: "outside `docs/reviews/`, the changed paths are exactly the four files `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/failure-patterns.md` and `docs/working/research-2026-12-15-bound-review-by-choice.md`"

**Submitted by:** security-reviewer
**Location:** `git diff --name-only refs/heads/main...HEAD`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the merge entry's description of what the branch touches
**Scope:** Covers the set of paths changed between the merge base 5913dbe1 and HEAD 2ffecdd9. It does not cover paths the merge result against current main (069c1fe3) would change, and it does not cover anything under `docs/reviews/`.

Command: `git diff --name-only refs/heads/main...HEAD`. Cwd: the worktree. Exit 0. Run at 2026-12-15T07:33:02Z. It printed 17 paths. Thirteen are under `docs/reviews/`. The other four are exactly the ones the claim names:

```
docs/failure-patterns.md
docs/working/research-2026-12-15-bound-review-by-choice.md
skills/dev-cycle/SKILL.md
test/scripts/build-loop-orchestrator.bats
```

No path under `scripts/`, `hooks/` or `devcontainer-config/` appears in the list.

**Evidence:** `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/sub3/c23-names.txt`

---

## Claim 23b: "No gate file changed"

**Submitted by:** security-reviewer
**Location:** `scripts/lib/dev-cycle-read.sh:1055-1063`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the security review's What Looks Good list, and any merge entry that repeats it
**Scope:** Covers the repo's own definition of "the gate's own files" (GATE_CODE) checked against the four non-review paths. It does not dispute the narrower reading "no gate script changed": no `scripts/` path changed, and no file in the live-verify-gate enforcement set changed.

The repo names this set "the gate's own files", and it includes `skills/dev-cycle/`:

```
# The gate's own files: a change to them lands only through a merge-gate-
# review entry, never a self-merge. ... skills/dev-cycle/ because its
# SKILL.md states the call (U4c; plan D4, F52).
...
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'
```
(`scripts/lib/dev-cycle-read.sh:1055-1063`)

`floor_why` gives it the same name: `gate) echo "the gate's own code, which lands only through a merge-gate- review entry" ;;` (`scripts/lib/dev-cycle-read.sh:1119`). I sourced the `GATE_CODE=` line and tested each of the four non-review paths, lower-cased, against it. Cwd: the sub3 scratch dir. Exit 0. Run at 2026-12-15T07:33:37Z. Output: `GATE  skills/dev-cycle/SKILL.md`, and `other` for the three remaining paths.

So one gate file did change: `skills/dev-cycle/SKILL.md`. The same reviewer's claim 24 relies on exactly this fact. The sentence becomes true if it is narrowed to "no gate script changed (nothing under `scripts/`)", which matches the shared context's "No gate script changes". A reader who takes "gate file" to mean GATE_CODE would wrongly conclude the merge-gate route does not apply.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1055-1063`, `scripts/lib/dev-cycle-read.sh:1095`, `scripts/lib/dev-cycle-read.sh:1119`, `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/sub3/c24-regex.txt`

---

## Claim 24: "This branch cannot self-merge. `skills/dev-cycle/SKILL.md` matches GATE_CODE, so it lands only through a merge-gate entry."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/dev-cycle-read.sh:1063`, `scripts/lib/dev-cycle-read.sh:1092-1095`, `scripts/build-loop.sh:1902`, `scripts/build-loop.sh:1954`, `scripts/build-loop.sh:1991-2007`, `scripts/build-loop.sh:3222-3231`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the merge entry's heading and route for this branch (`merge-gate-STEM-SHA12`)
**Scope:** Covers three things: `--merge` without `--approved` refuses this brief, the self-merge floor refuses `skills/dev-cycle/SKILL.md`, and `--approved` requires the `merge-gate-` heading when a changed path matches GATE_CODE. It does not cover a hand merge outside `build-loop.sh`, and its tests were run on fixtures, not on this branch's real merge.

The branch is blocked from self-merging by three independent mechanisms:

1. **Policy.** The brief on main reads `Policy: review` (`git show refs/heads/main:docs/working/briefs/2026-12-15-bound-review-by-choice.md`, line 28). Under `--merge` with no `--approved`, the dispatch refuses it: `if [[ "$AUTH" == self-merge && "${VERDICT[policy]}" != self-merge ]]; then v="refuse $a: the brief's policy is review; --merge lands it only with --approved Q-NNN"` (`scripts/build-loop.sh:3229`).
2. **Floor.** The self-merge floor would refuse this path even under a self-merge policy (`scripts/lib/dev-cycle-read.sh:1092-1095`). Its reason word is `instr`, not `gate`, because `truthrule` runs before the GATE_CODE test and `isstart` treats a `SKILL.md` as an instruction file. The floor test pins `skills/dev-cycle/SKILL.md "$INSTR"` (`test/scripts/build-loop-check.bats:276`).
3. **Approval heading.** Under `--approved`, check_line sets `[[ ! "${lps[$i]}" =~ $GATE_CODE ]] || gc=1` (`scripts/build-loop.sh:1954`). `approval()` then requires the gate heading: `[[ -z "${VERDICT[gate]}" ]] || { s="merge-gate-"; ...}` (`scripts/build-loop.sh:1991`), and refuses any other heading with `"$1 approves no merge of this tip: its heading must read ..."` (`scripts/build-loop.sh:2006-2007`).

The claim's mechanism, "matches GATE_CODE, so lands only through a merge-gate entry", is the `--approved` path, and it holds. Its conclusion, "cannot self-merge", holds on all three grounds above.

Executed (cwd: the worktree, both exit 0):
- `bats --filter 'merge-gate-STEM-SHA12|policy is review' test/scripts/build-loop-merge.bats`, run at 2026-12-15T07:33:37Z: `ok 1 --merge --approved needs merge-gate-STEM-SHA12 when a changed path is the gate's own code, the dev-cycle skill included, compared lower-cased (T35, F52, U3a3)`.
- `bats --filter 'refuses a review brief and a caller git' test/scripts/build-loop-merge.bats`, run at 2026-12-15T07:33:48Z: `ok 1 --merge refuses a review brief ... (U3a2)`.

**Evidence:** `scripts/build-loop.sh:1902`, `scripts/build-loop.sh:1954`, `scripts/build-loop.sh:1991-2007`, `scripts/build-loop.sh:3222-3231`, `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1092-1095`, `test/scripts/build-loop-check.bats:276`, `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/sub3/c24-regex.txt`, `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/sub3/c24-bats.txt`, `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/sub3/c24-bats2.txt`

---

## Claim 25a: "given the 2026-12-14 baseline (2 of 6 entries had no cause but the label)"

**Submitted by:** performance-reviewer
**Location:** `docs/working/dd-question-entry-beliefs.md:20-27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the research doc's motive section and any watch counted against this baseline
**Scope:** Covers the baseline figures as the beliefs record states them. It does not re-derive, from each branch's diff, whether Q-464, Q-466 and Q-468 would have been floor-refused.

The table lists six `review by choice` entries. Q-470 is "Yes, by gate". Q-464, Q-466 and Q-468 are "Only by ... accident". Q-465 and Q-467 are the two that reached the owner for no other cause: `| Q-465 | ... | review by choice | No: the branch holds only its own research doc and reviews |` and `| Q-467 | ... | No: the same |` (`docs/working/dd-question-entry-beliefs.md:24-25`). Line 27 says "six exist because the cycle wrote `Policy: review` on a brief that could have self-merged". The 2026-12-14 cycle record has eight `review by choice)` brief labels (`docs/working/cycles/cycle-2026-12-14.md:19,98,197,230,265,299,334,466`). That matches the research doc's "eight by-choice briefs".

**Evidence:** `docs/working/dd-question-entry-beliefs.md:11-27`, `docs/working/cycles/cycle-2026-12-14.md:19`, `docs/working/research-2026-12-15-bound-review-by-choice.md:37`

---

## Claim 25b: "Under the new text, fewer self-mergeable briefs reach the owner as merge entries than under main's text"

**Submitted by:** performance-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1102-1122`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** the post-release watch on by-choice briefs (the research doc's falsifiable hypothesis for candidate 4)
**Scope:** Covers what the new text says. It does not establish how a cycle session will act on that text. It also does not establish that the text is in effect: no cycle reads it until a release ships it.

The new text names as non-reasons the reasons the baseline briefs gave: "quota the loop will spend", "a finding that may later lead to a change in what is theirs" and "the kind of path the work changes, or how many sessions run it". It ends: "a brief with no such reason is written `Policy: self-merge`" (`skills/dev-cycle/SKILL.md:1106-1117`). Main's text had only "says why in one sentence holding `review by choice:`". On paper, then, Q-465- and Q-467-type briefs would now be written self-merge.

The claim itself is a prediction about how an agent will behave after a release, and nothing can run it now. Three facts block a verdict:
- Cycles read the installed copy, so the new text is live only after a release (shared context; research doc Gotchas, line 59).
- The research doc rates candidate 4's risk as "medium: a cycle can still argue a reason into the allowed set" (`docs/working/research-2026-12-15-bound-review-by-choice.md:133`).
- What would verify it: the research doc's own measure, the `(review by choice: REASON)` count across the ten cycle records after the release, compared with the 2026-12-14 baseline.

**Evidence:** `skills/dev-cycle/SKILL.md:1102-1122`, `docs/working/research-2026-12-15-bound-review-by-choice.md:59`, `docs/working/research-2026-12-15-bound-review-by-choice.md:133-139`

---

## Claim 26: "Step 8's allowed example, 'an answer of theirs that asks to see the unit before it lands is one, quoted with its PATH:LINE', is consistent with the test before it ('that no answer or decision of theirs has settled'), and reuses the Rules' 'quoting it with its PATH:LINE' form, but does not itself say where such an answer may be read from (the Rules' list: the default branch, a questions answer line, an answers file or a `docs/decisions/` record, never a loop's branch or marker)."

**Submitted by:** api-consistency-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1102-1107`, `skills/dev-cycle/SKILL.md:129-134`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the cycle session reading step 8 when it writes a by-choice brief
**Scope:** Covers the wording of step 8's by-choice paragraph and the Rules bullet at HEAD. "Consistent" is checked as no textual contradiction: an answer that asks to see the unit settles whether the owner reviews, not whether the work lands. It does not establish that the example also meets the paragraph's other requirement, naming the choice and the [2] or [3] option it could end in.

Step 8 at HEAD reads: "a real choice of theirs about the finished work (whether it lands at all, or in what form) that no answer or decision of theirs has settled, ...; an answer of theirs that asks to see the unit before it lands is one, quoted with its PATH:LINE." (`skills/dev-cycle/SKILL.md:1103-1107`). The Rules bullet reads: "no answer or decision of theirs settles it: one on the default branch, in a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record naming the owner's call, never a loop's branch or marker, is applied, one line quoting it with its PATH:LINE." (`skills/dev-cycle/SKILL.md:131-134`). The step 8 example's "quoted with its PATH:LINE" reuses that form.

I searched step 8 (`skills/dev-cycle/SKILL.md:1057-1139`) for `answer|PATH:LINE|default branch|decisions/|marker`. The only hits are the default-branch sentence about briefs landing (line 1101) and the by-choice paragraph's own lines. The paragraph names no source for the owner's answer and does not point to the Rules' list. Its only reference to the Rules concerns spends: "by the Rules' 'One decision per entry'" (`skills/dev-cycle/SKILL.md:1109-1110`).

**Evidence:** `skills/dev-cycle/SKILL.md:124-145`, `skills/dev-cycle/SKILL.md:1057-1139`

---

## Claims Requiring Attention

### Incorrect
- **Claim 23b** (`scripts/lib/dev-cycle-read.sh:1055-1063`): "No gate file changed" is false under the repo's own name for GATE_CODE ("The gate's own files"), because `skills/dev-cycle/SKILL.md` matches it. Narrow the sentence to "no gate script (nothing under `scripts/`) changed".

### Unverifiable
- **Claim 25b** (`skills/dev-cycle/SKILL.md:1102-1122`): this predicts how a cycle will behave after a release. Checking it needs the post-release cycle records' `(review by choice: REASON)` counts compared with the 2026-12-14 baseline (6 entries, 2 with no cause but the label).

## Goal-Alignment Note

- **Success criterion (verbatim):** "Each of the four submitted claims has a verdict (Verified, Mostly accurate, Incorrect, Stale or Unverifiable) with its Verification mode, a Scope line and the evidence that decides it."
- **Answered:** Yes. Each of the four claims has a verdict, a mode, a Scope line and its evidence. Claims 1 and 3 were split because their parts earned different verdicts: 23a Verified and 23b Incorrect, 25a Verified and 25b Unverifiable. Claims 24 and 26 are Verified. Claims 23a, 23b and 24 rest on commands I ran.
- **Out of scope:** I harvested no other claims from the diff. I made no judgment on whether the new step 8 text is good design.
- **Escalate:** Claim 23b. If the security review's What Looks Good list keeps the sentence "No gate file changed", it contradicts that same review's claim 24 and GATE_CODE's own name. It should be narrowed before the merge entry quotes it.
