Commit: 2ffecdd9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-bound-review-by-choice (branch `fix/bound-review-by-choice`)
**Scope:** `git diff refs/heads/main...HEAD` (skills/dev-cycle/SKILL.md, test/scripts/build-loop-orchestrator.bats, docs/failure-patterns.md, docs/working/research-2026-12-15-bound-review-by-choice.md, the rubric and five override-log rows, 13 commit messages); final confirming pass, replicate fc32
**Checked:** 2026-12-15 (UTC)
**Total claims checked:** 26
**Summary:** 24 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log `docs/reviews/hallucination-patterns.md` read first. The one relevant pattern is test-count miscounts (":33 'the fast suite (2481 ok)'" and ":28 'All 85 tests'"). Each test count this diff states was executed, not taken from the text (Claims 17, 18).

Execution logs, all under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-bound-review-by-choice/fc32/`: `probe/probe.log` (git probe), `bats.log`, `mut/mut.log` (mutation run), `suites.log`, `migrations.log`, `hermeticity.log`, `confine.log`. Every process I started has exited. The only bats processes still running belong to another session's worktree (`wt-2026-12-15-git-exec-state-answer-filter`), and I did not touch them.

---

## Claim 1: "Its reason is something the owner's answer to the merge entry can still change … which of **[2] drop** and **[3] changes needed** it could end in"

**Location:** `skills/dev-cycle/SKILL.md:1103-1107`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the option numbers and labels match step 7's merge entry (brief item 1g). Does not establish that a cycle can tell a "real choice" from a non-reason (that is a judgment the text leaves to the cycle, not something code checks).

Step 7 defines the merge entry's options as `SKILL.md:930-931`: "Options **[1] merge**, **[2] drop**, **[3] changes needed** (the answer's note goes back to the loop), and [4] for a loop's pick". The numbers and labels match. Step 7 acts on them as `:1038`: "`drop` closes the brief; `done` re-dispatches it".

**Evidence:** `skills/dev-cycle/SKILL.md:930-931`, `:1034-1041`

---

## Claim 2: "quota the loop will spend (it is spent before the entry is filed, so no answer to the entry can stop it; …)"

**Location:** `skills/dev-cycle/SKILL.md:1108-1109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the timing: a review brief's merge entry is filed only once the loop's state reads `ready`. Does not establish that the answer has no effect on later spending: a [3] answer re-dispatches, which is a new spend, and the "the entry can stop it" wording covers only the spend already made.

Step 7 files the entry only on `ready`, `SKILL.md:918-919`: "- **ready**, review: `--check BRIEF --expect TIP`. On `ok`, one merge entry". A `ready` branch is a finished loop. So the quota is spent before the entry exists.

**Evidence:** `skills/dev-cycle/SKILL.md:918-933`, `:1034-1041`

---

## Claim 3: "a spend that needs the owner is asked before the brief is written, by the Rules' 'One decision per entry'"

**Location:** `skills/dev-cycle/SKILL.md:1109-1110`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the Rules bullet holds the test (which includes spending quota) and the new clause that the test governs asking before an act. The filing and holding itself happens in steps 6 and 8. Does not establish which sources settle a routine loop's quota spend (see Claim 22).

The Rules bullet, `:129-130`: "An item needs the owner when acting on it would change what is theirs (…), spend their time or quota". The new clause, `:134-135`: "The test governs asking before an act (a spend, an edit to what is theirs), while an answer can still stop it". Step 8 holds an item that has an open call, `:1059`: "Take the Now items whose first step needs no open choice". It also files such a call this iteration, `:1066-1067`: "a call any step produces is filed this iteration".

**Evidence:** `skills/dev-cycle/SKILL.md:121-139`, `:826`, `:1059-1068`

---

## Claim 4: "a finding that may later lead to a change in what is theirs (the later unit that makes that change has its own policy line, from the rules above)"

**Location:** `skills/dev-cycle/SKILL.md:1110-1112`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that every later brief gets a `Policy:` line from step 8's rules. Does not claim, and does not establish, that the later unit waits for the owner: a file that runs on the owner's host (`devcontainer-config/install.sh`, `hooks/`) is on neither the floor nor the never line, so it can self-merge. `docs/dev-cycle.md:44-55` records that as an accepted cost. The rewritten sentence no longer says otherwise.

Step 8's policy rule, `:1087-1091`: "`Policy: self-merge` only when `--settings` prints `policy self-merge set` and every path the work needs is off the self-merge floor and the never globs … else `Policy: review`". The Rules' list of what is the owner's, `:129-130`: "(an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`, their host)".

**Evidence:** `skills/dev-cycle/SKILL.md:1087-1091`, `:129-130`; `docs/dev-cycle.md:44-55`

---

## Claim 5: "beyond the floor, the owner's `Self-merge never:` line says which kinds of path wait for them, and a glob to add there, for a file that runs on their host or for any other kind, is its own question"

**Location:** `skills/dev-cycle/SKILL.md:1112-1115`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the never line is the owner's own per-repo list of path kinds that self-merge never lands, and that editing it (in `docs/dev-cycle.md`) is the owner's call. Does not establish that the floor and the never line are the only things that send a path to the owner: the brief's `Paths:` allowlist also turns a self-merge into review, and the N rules refuse the cycle's own files, `docs/dev-cycle.md` and `docs/constraints.md` on every merge, ending as `stopped`. The sentence does not claim otherwise.

The never line is read and applied in `scripts/build-loop.sh:1709-1710`: `{ DENY="matched by ${NEVER[$i]} in the Self-merge never: line of docs/dev-cycle.md"; return 0; }`. The owner's line, `docs/dev-cycle.md:11`: "Self-merge never: workflows/". Its paragraph, `docs/dev-cycle.md:44-47`: "Globs that self-merge never lands … Here it holds only `workflows/` (Q-149 [2] …)". The Rules count "their host" as the owner's (`SKILL.md:130`), and the N rules deny `docs/dev-cycle.md` on every merge (`scripts/build-loop.sh:1643-1645`, the `cycle|settings` case). So a glob added there is the owner's call.

**Evidence:** `docs/dev-cycle.md:11,44-55`; `scripts/build-loop.sh:1630-1657,1680-1720,1219-1229`

---

## Claim 6: "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`"

**Location:** `skills/dev-cycle/SKILL.md:1115-1117`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers consistency with step 8's policy rule, with step 9's template and with existing records, and that no script parses the `8.` line's content. Does not cover a brief that is review because the repo's own policy is review (outside this paragraph, by its opening words; rubric C9).

Step 8's rule, `:1088-1091`, makes such a brief `Policy: review`, so the sentence matches it. The template line is unchanged, `:1312`: "8. briefs: <written this iteration, or none>; queue <k>/<slots> (…)". Existing records already use the form, for example `docs/working/cycles/cycle-2026-12-14.md:19`: "(review: `workflows/` never self-merges)". `rg -n 'review by choice|8\\?\. briefs|\(review:' scripts/ test/ hooks/` printed only test lines: the template pins (`build-loop-orchestrator.bats:800,1642`), the `8. briefs: none` fixture (`:1032`) and the text pins. No reader parses the line.

**Evidence:** `skills/dev-cycle/SKILL.md:1088-1091,1312`; `docs/working/cycles/cycle-2026-12-14.md:19,98,576`; `test/scripts/build-loop-orchestrator.bats:800,1032,1642` (command run from the worktree, exit 0, 2026-12-15T07:2xZ; output inline in this session, no file kept, since it was a search)

---

## Claim 7: "A merge entry costs the owner a read and holds finished work until they answer"

**Location:** `skills/dev-cycle/SKILL.md:1117-1118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's handling of an unanswered merge entry. Does not cover the in-session batch answer route, which still needs the owner's message.

`SKILL.md:1028`: "- `open`: wait; the final message lists it with its brief." It merges only on `keep`, `:1034`: "`keep` runs `--merge BRIEF --expect TIP --approved Q-NNN`".

**Evidence:** `skills/dev-cycle/SKILL.md:1028-1043`

---

## Claim 8: "The record's `8.` line gives each by-choice brief's reason inside its `briefs:` text, in a parenthesis of its own directly after the brief's path, `(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis"

**Location:** `skills/dev-cycle/SKILL.md:1118-1122`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the template (unchanged), with the riders rule's prose for the same line, and with readers (none parse it, Claim 6). Does not establish how two parentheses are ordered when a brief carries both a by-choice reason and a rider note (rubric C10, declined).

The riders rule writes to the same field in prose, `:1134-1136`: "the record's `8.` line names it and the test it failed beside the brief, inside its `briefs:` text". The two rules do not conflict. The template line is pinned whole and passes (`build-loop-orchestrator.bats:1641-1642`, in the 206-test run, Claim 17).

**Evidence:** `skills/dev-cycle/SKILL.md:1118-1122,1134-1137,1312`

---

## Claim 9: "The test governs asking before an act … not the merge of work already done: the brief's policy (step 8) and `--merge` (step 7) decide whether that waits for them"

**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what decides whether a finished unit's merge waits. Nothing outside the two named mechanisms decides it, and the repo-level `Build-loop policy:` line is covered because both `--status` and `--merge` apply it. Does not cover failure routes that end as `stopped` (a conflict, an N-rule deny), which also involve the owner. Those are `--merge`'s and `--check`'s refusals, which "`--merge` (step 7)" broadly covers.

The effective policy is the AND of the repo's and the brief's, `scripts/build-loop.sh:1336`: `[[ "$POLICY" == self-merge && "${BRIEF[policy]-}" == "Policy: self-merge" ]] && pol=self-merge`. `--merge` refuses a review brief without approval, `:3229`: `v="refuse $a: the brief's policy is review; --merge lands it only with --approved Q-NNN"`. Step 7 picks `--merge` or `--check` by that policy (`SKILL.md:897,918`).

**Evidence:** `scripts/build-loop.sh:1336,3229,1630-1657,1700-1720`; `skills/dev-cycle/SKILL.md:897-933`

---

## Claim 10: "a loop's pick is still put to it where a merge entry names it, and a self-merged brief's pick is named under its `merged` line (step 7)"

**Location:** `skills/dev-cycle/SKILL.md:137-139`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's two routes for a loop's tentative pick. Does not establish that a self-merged pick reaches the owner before landing (it does not; the research doc names this as a residual).

`SKILL.md:944-948`: "A review brief's merge entry names the pick in [1]'s cell and, if it needs the owner by the Rules' test, offers … **[4] merge with ALT** …; a self-merge brief's record and final message name it under its `merged` line (or its fall-through entry, as review)." The clause matches this, and the earlier Rules text at `:128` ("a loop's pick goes on the `7.` line (step 7)") is consistent with it.

**Evidence:** `skills/dev-cycle/SKILL.md:938-949`, `:128`

---

## Claim 11: "a `git mv` still staged when main is merged into WT makes that merge refuse"

**Location:** `skills/dev-cycle/SKILL.md:787-789`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 with step 9's merge flags, on a brief whose `Status:` line main changed. Does not establish that a staged move can reach that merge under step 9's written order. Step 9.2 commits the index before any merge of main (`:1344-1346`: "Committing first leaves WT clean, so main can be merged in"). With the move committed first, the merge succeeds and the moved file reads `Status: done` (case B). So the hazard arises only when a cycle departs from that order, as iteration 2026-12-02-0546 did.

Command (cwd `…/fc32/probe/repo/WT`, 2026-12-15T07:21:16Z): `git -c rerere.enabled=false -c commit.gpgSign=false merge --no-edit --no-ff --no-verify -q refs/heads/main`.
- Case A (rename staged): exit 2, "error: Your local changes to the following files would be overwritten by merge: docs/working/briefs/closed/b.md".
- Case B (rename committed): exit 0, `closed/b.md` first line `Status: done`.

**Evidence:** `skills/dev-cycle/SKILL.md:786-789,1344-1346,1397-1399`; `…/fc32/probe/probe.log`

---

## Claim 12: "A brief step 7 merges this iteration is not moved in it: it reads `done` only on main, WT's copy still reads `Status: open` … The next iteration's check moves it, in a worktree made from that main."

**Location:** `skills/dev-cycle/SKILL.md:786-789`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where step 7's merge lands, how WT is made, that the next step 6 moves a `done` brief, and that no other step moves a merged brief in the same iteration. Does not cover `drop`, which still moves a brief in step 7 (`:1038`, "`drop` closes the brief"). That is a move for a dropped brief, not a merged one, and does not conflict.

- Step 7 merges from a gate checkout of main, not WT (`:897-902`: "run from a gate checkout, not WT").
- WT is made at the iteration's start from MAIN (`:420-421`: "`worktree add -b chore/dev-cycle-DATE-HHMM WT MAIN`"). So WT's copy predates the merge and reads `open`.
- Step 6 runs before step 7. The next iteration's step 6 moves a brief `--check-brief` reads as `done` on main (`:771-784`).
- `--check-brief` reads the default branch (`:219-220`). Until it is moved, a done brief holds no slot (`:225-226`).
- A grep for moves of a brief (`move…brief`, `closes the brief`, `git mv`, `closed/`) finds no other instruction to move a merged brief in step 7 or step 9.

**Evidence:** `skills/dev-cycle/SKILL.md:217-235,420-428,767-791,897-903,1038`

---

## Claim 13: No other step of the skill contradicts, duplicates in different words, or leaves stale the three new passages (brief item 4)

**Location:** `skills/dev-cycle/SKILL.md` (whole; steps 6, 7, 8, 9 and the Rules read in full)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers every hit of `by choice`, `Policy: review`, `needs the owner`, `git mv`, `closed/`, `(review:` and `merge entr` in the skill, and full reads of the Rules (`:20-171`) and steps 6-9 (`:749-1399`). Does not cover other skills or workflows: the docs sweep covers those (Claim 19). Medium confidence because this is a reading of prose.

- `by choice` appears only at `:1103` and `:1120`.
- `needs the owner` appears at `:124` and `:128` (the Rules) and `:945` (step 7's [4], which the new clause carves out explicitly).
- `git mv` appears at `:782-788` only.
- `(review:` appears only at `:1117`.
- The 0546 behaviour the rider forbids ("brief moved to closed/" in step 7, `docs/working/cycles/cycle-2026-12-01.md:616`) came from no current instruction.

**Evidence:** `skills/dev-cycle/SKILL.md:121-139,767-791,897-1055,1057-1138,1334-1399` (paraphrased — no quote available because the claim is about the absence of conflicting text across the file)

---

## Claim 14: Test "SKILL.md bounds review by choice to a reason the merge entry's answer can still change, puts the needs-the-owner test before the act, and leaves a brief merged in step 7 for the next iteration to move" asserts what its title and comments say

**Location:** `test/scripts/build-loop-orchestrator.bats:542-566`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three passages' text and where the paragraph sits relative to the fingerprinted block. Does not establish any cycle's behaviour.

`sect` (`:24`) takes a step's section, up to the next `### `, joined into one line. `want` (`:544`) is a substring match that prints `missing: <phrase>`.
- `timeout 300 bats --filter 'bounds review by choice' test/scripts/build-loop-orchestrator.bats` (cwd worktree, 2026-12-15T07:23:03Z) printed `ok 1 …`, exit 0.
- Mutation run: I re-ran the test body against scratch copies of SKILL.md, each with one passage altered. The unaltered copy passed (rc=0). Every alteration (step 8 opening, its non-reasons, its record sentence, the Rules clause's head, the Rules clause's tail, and the step 6 rider) printed `missing: …` for its own passage.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:24,542-566`; `…/fc32/bats.log`; `…/fc32/mut/mut.log` (cwd `…/fc32/mut`, exit 0 per case)

---

## Claim 15: FP-212 (schema, number, categories, symptom facts)

**Location:** `docs/failure-patterns.md:354`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the schema form, that the number is unique (main ends at FP-211), that the categories exist in the vocabulary, and the symptom facts against the hypothesis record. Does not judge whether the cause category fits best (rubric C5, declined).

- Vocabulary: `:68` "`overbroad-guard` | the check was correct but rejected legitimate input as well" and `:93` "`narrow-the-guard`".
- Hypothesis record, `docs/working/dd-question-entry-beliefs.md:27`: "six exist because the cycle wrote `Policy: review` on a brief that could have self-merged".
- `:24-25` give Q-465 and Q-467 as "No" (reached the owner for no other cause). `:19` gives Q-470 as holding "a real pick", so five of the six held no decision.
- E1 (`:52`) gives the three reason kinds: quota, a later owner-file change, blast radius.

**Evidence:** `docs/failure-patterns.md:20-30,60-100,354`; `docs/working/dd-question-entry-beliefs.md:11-27,52`

---

## Claim 16: FP-213 "git mv of a brief merged in step 7 was staged before main was merged into the cycle worktree so that merge refused while the staged copy still read status open"

**Location:** `docs/failure-patterns.md:355`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism (Claim 11's probe), the categories, the number, and the incident in the records. The date field is the date the pattern was recorded, as the schema defines it (`:25`), not the incident's date (2026-12-02).

- Idea log, `docs/working/idea-log.md:424`: "Move a brief merged in step 7 only after merging main into WT (signal: the 0546 merge of main refused over a staged `git mv`)".
- Record, `cycle-2026-12-01.md:616`: "merged at eb75f60e …; brief moved to closed/". Its `:618` reads "after merging main at eb75f60e in; the land brief moved to closed/ in a second commit".
- Vocabulary: `:65` `ordering` and `:96` `reorder`.

**Evidence:** `docs/working/cycles/cycle-2026-12-01.md:601-631`; `docs/working/idea-log.md:424`; `…/fc32/probe/probe.log`

---

## Claim 17: Research doc "Verification": "206 of 206 pass"; "`bash scripts/lib/migrations.sh check`: exit 0; … brief `e46e5dd05e85ad95`, record `8e5db9c25b607a70`"; "140 test files checked"; "`confine-tests.sh --probe`: exit 3"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:240-245` (the loop's own record)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD 2ffecdd9 only. Does not re-run the checks at the earlier commits the doc dates them to.

All run from the worktree:
- `timeout 580 scripts/run-tests.sh --jobs 4 <the eight suites>`: exit 0, 206 `ok`, 0 `not ok`. The `^@test` counts in the eight files also sum to 206.
- `bash scripts/lib/migrations.sh check`: exit 0. `fingerprint` printed `brief e46e5dd05e85ad95` and `record 8e5db9c25b607a70`.
- `scripts/hermeticity-lint --root .`: "140 test file(s) checked, no unstubbed network spawns.", exit 0.
- `scripts/confine-tests.sh --probe`: exit 3, "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."

**Evidence:** `…/fc32/suites.log`, `…/fc32/migrations.log`, `…/fc32/hermeticity.log`, `…/fc32/confine.log` (timestamps inside each, 2026-12-15T07:23-07:25Z)

---

## Claim 18: Research doc Invariants: the `brief` fingerprint spans from "For each, write `docs/working/briefs/" to "line a loop's merge changes."; the listed tests pin the named strings

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:28-31` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchors and each named pin. Does not cover pins outside `test/scripts/`.

- Fingerprint anchors, `scripts/lib/migrations.sh:105`: `/^For each, write `docs\/working\/briefs\// { s = 2 } … /line a loop.s merge changes\./`.
- The named pins are present: `build-loop-orchestrator.bats:516-517` (the Rules strings), `:537` (`review by choice:`), `:1638` (`git mv` stages …) and `:1641-1642` ("The 8. line gains no field").

**Evidence:** `scripts/lib/migrations.sh:77-110`; `test/scripts/build-loop-orchestrator.bats:510-520,537,1638-1642`

---

## Claim 19: Research doc Prior art / Docs: `rg -n -i 'by choice' docs/decisions` prints nothing; the docs sweep finds the new lines and one unrelated line at `plan-build-loop-handoff.md:73`; the 12-14 record's last `8.` line writes "(review: `skills/dev-cycle/` is gate code; …)" and "None is review by choice."

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:52-55,231-234` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the searches as stated. Does not establish what the decision-log row's D5 implies beyond its text.

- `rg -n -i 'by choice' docs/decisions`: no output.
- The sweep printed `SKILL.md:1103`, `:1120` and `plan-build-loop-handoff.md:73` ("it stays on this list by choice").
- `cycle-2026-12-14.md:576` holds "(review: `skills/dev-cycle/` is gate code; rider …)" and "None is review by choice."
- Decision-log row 72, D5: "plus a per-project `Self-merge never:` line".

**Evidence:** `docs/decisions/log.md:95`; `docs/working/plan-build-loop-handoff.md:73`; `docs/working/cycles/cycle-2026-12-14.md:576` (commands run from the worktree, output inline)

---

## Claim 20: Research doc evidence: the two-of-six split (Q-465, Q-467); four reach the owner anyway (Q-470 by gate; Q-464, Q-466, Q-468 by a floor refusal); answers on lines 9 and 11; "0 of 31" at the earlier doc's line 345; the eight reason sentences

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:21-24` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited sources. Does not re-read the eight briefs; the reason counts were checked against the hypothesis record's E1.

- Answers file, `docs/human-author/answers-12-14-26.txt:9`: "Q-463..469: [1]" and `:11`: "Q-470: [1]".
- Hypothesis record, `dd-question-entry-beliefs.md:19-25`, gives the table split.
- Earlier research doc, `research-2026-11-25-rerun-040-asks-research.md:345`: "across the window the owner's read changed the outcome of 0 of 31 merge entries".
- `dd-question-entry-beliefs.md:52`: "Six of the eight … cite quota … Five cite a later change … Two cite blast radius".

**Evidence:** files and lines above

---

## Claim 21: Research doc "What exists": "`--merge` refuses some paths on every merge … (`nrules` …: the cycle's own files, `docs/dev-cycle.md`, `docs/constraints.md`), and step 7 files such a branch as `stopped`"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:14` (the loop's own record)
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `nrules` list and the end state. Does not cover the route to that state, which the sentence leaves out.

The `nrules` list is right (`scripts/build-loop.sh:1643-1647`, the `cycle|settings` and `user` cases). Such a branch does end as `stopped`, but under self-merge it first comes to the owner as a merge entry. `SKILL.md:904-906`: "falls through to review: a merge entry as below … (a deny from a rule every merge applies refuses again under `--approved`, and is then filed as `stopped`)". `docs/dev-cycle.md:33-34` says the same: "under self-merge it first comes to you as a merge entry, whose `[1] merge` the gate then refuses, so it ends as stopped". The precise version: "a review brief's branch is filed as `stopped`; a self-merge brief's comes first as a merge entry whose [1] the gate refuses, then `stopped`". This is a working record and the skill text makes no such claim, so it misleads nothing a cycle acts on.

**Evidence:** `scripts/build-loop.sh:1630-1657`; `skills/dev-cycle/SKILL.md:903-908`; `docs/dev-cycle.md:30-34`

---

## Claim 22: Research doc: "The Rules' test already exempts what an answer or decision settles (the slots line is one)" / "(the `Build-loop slots:` line is one)"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:132,279` (the loop's own record; `:279` is in "For the dev cycle", which a later cycle reads)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the Rules' list of sources that count as a settling answer or decision. Does not establish whether a cycle would treat routine loop quota as settled. The decision log arguably settles it, but no text says so.

The Rules name the sources that settle an item, `SKILL.md:132-134`: "one on the default branch, in a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record naming the owner's call". `docs/dev-cycle.md`, where the `Build-loop slots:` line lives, is not one of them. What settles routine loop spending under the Rules' own list is a `docs/decisions/` record. Decision-log row 72 (`docs/decisions/log.md:95`) records D9 ("`Build-loop slots:` (default 3)") and D10/D12 (loops start autonomously, walked by the user). The precise version would cite that row, not the settings line itself. A cycle that applies the Rules literally would not find the slots line in the list. This matters for the displaced-symptom watch note, which is the one place that relies on it.

**Evidence:** `skills/dev-cycle/SKILL.md:128-134`; `docs/dev-cycle.md:9`; `docs/decisions/log.md:95`

---

## Claim 23: Research doc "For the dev cycle", the watch: `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/` prints nine lines of `cycle-2026-12-14.md`, none giving a reason; the narrower `\(review by choice` finds 3 of the 8 briefs; the other five are the last clause of a longer parenthesis

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:278` (the loop's own record)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's records. Does not establish how the watch will behave on future records.

The command printed 9 lines, all in `cycle-2026-12-14.md` (`:19,98,197,230,265,299,334,466,576`).
- `:19`, `:98` and `:466` hold a bare "(review by choice)".
- `:197`, `:230`, `:265`, `:299` and `:334` end a longer parenthesis with "; review by choice)", for example `:197`: "(roadmap Now "probe the mod gap", triage A1; review by choice)".
- `:576` reads "None is review by choice."
- None of the nine gives a reason.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md` (lines listed); command run from the worktree, output inline

---

## Claim 24: Research doc: "Step 9 commits before it merges main and has no step after that merge that stages a move"; "`~/.claude/skills` resolves to `/opt/claude-workflows/skills`"; `SKILL.md` "already 1450 lines"; size "59 after pass 2's"

**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:43,187,204,247` (the loop's own record)
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers step 9's numbered order, the symlink on this host, main's line count and HEAD's numstat. Does not cover the image copy's contents.

- Step 9's order, `SKILL.md:1344-1346`: "2. Commit the index as staged … Committing first leaves WT clean, so main can be merged in". After a merge of main the next step is "go back to 3", and no step after that stages a move.
- `readlink -f ~/.claude/skills` gives `/opt/claude-workflows/skills`.
- `git show refs/heads/main:skills/dev-cycle/SKILL.md | wc -l` gives 1450.
- `git diff --numstat` shows SKILL.md 30/3 and the bats file 26/0, so 59.

**Evidence:** `skills/dev-cycle/SKILL.md:1334-1399` (commands run from the worktree, output inline)

---

## Claim 25: Rubric rows marked Fixed (14555a93) / Fixed (bc05643f), and the Confirmed Good rows, at HEAD

**Location:** `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md` (the loop's own record)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers A1-A12, C1, C2, C4, C7, C8 and C11-C14 against the two commits' diffs, and the seven Confirmed Good rows at HEAD. Does not re-check the header and Scope lines, which this pass rewrites.

- `git show 14555a93 -- skills/dev-cycle/SKILL.md` removes "owner file" and adds the host-run and floor-list wording (A1). It rewrites the Rules clause with the pick split (A2) and replaces the rider with "is not moved in it … The next iteration's check moves it" (A3). It adds "in a parenthesis of its own … never the bare words or a clause of a longer parenthesis" (A4).
- `git show bc05643f` removes the floor list and the merge-entry route (A6) and both host-run clauses (A7, A8). It changes the Rules clause to "the brief's policy (step 8) and `--merge` (step 7)" (A9), the quota wording (A10), the FP-212 and FP-213 symptoms (A11, A12), and the record wording "gives the path or the rule that refuses it" (C8). The pins change with them.
- Confirmed Good rows reproduced at HEAD:
  - git probe: Claim 11.
  - Fingerprints: Claim 17.
  - No parser of the `8.` line: Claim 6.
  - Test and mutation run: Claim 14.
  - Option labels: `:930-931`.
  - Slot rule: `:225-226`.
  - Floor rows: `scripts/lib/dev-cycle-read.sh:1012-1017`, `elif isstart "$1"; then TRUTH_WHY="instr"` … `docs/constraints.md ]]; then TRUTH_WHY="user"`.
  - The row's quote of `SKILL.md:788` matches HEAD.

**Evidence:** commits 14555a93, bc05643f; `scripts/lib/dev-cycle-read.sh:1010-1018`; executed logs as in Claims 11, 14, 17

---

## Claim 26: The five override-log rows, and the branch's commit messages

**Location:** `docs/reviews/override-log.md` (last five rows; the loop's own record); `git log refs/heads/main..HEAD` (13 commits)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each factual statement about what each commit or row does. e808eecc's "one sentence" (rubric C3) is excluded as instructed. Does not re-verify the suite counts at the historical commits the messages date them to; at HEAD it is 206 of 206.

- The size row's "2,372 bytes": main's SKILL.md is 116734 bytes and HEAD's is 119106, a difference of 2372. Its line range `:1102-1122` matches HEAD.
- 1163216d and 93002660 say the declined rows each have an override-log row. Their rows exist: 1163216d adds three, and bc05643f adds two (C9, C10), as bc05643f's message says.
- The file lists in each commit's `--stat` match its message: aa3a1940 (research only), 2e2c3ff5 (test only), 061dd9be (SKILL.md only), e808eecc (SKILL.md plus FP-212 and FP-213), 83802212 (the answers on "two lines": lines 9 and 11) and 2ffecdd9 (one line of the research doc).

**Evidence:** `git log --stat refs/heads/main..HEAD`; `docs/reviews/override-log.md` (tail)

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- none

### Mostly Accurate
- **Claim 21** (`docs/working/research-2026-12-15-bound-review-by-choice.md:14`): an N-rule branch under self-merge reaches the owner as a merge entry first and only then becomes `stopped`. It is not filed as `stopped` directly. This is the loop's own record.
- **Claim 22** (`docs/working/research-2026-12-15-bound-review-by-choice.md:132,279`): "the slots line is one" of the answers or decisions the Rules count. The Rules' list does not include `docs/dev-cycle.md`. The settling source is decision-log row 72 (D9, D10). This is the loop's own record, in the section a later cycle reads.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim the diff makes (skill prose, test title and comments, failure-pattern entries, research doc, review records, commit messages) has a verdict backed by the code or text that actually exercises it, and any sentence elsewhere in the skill that the new sentences contradict is reported.
- Answered: yes (no contradicting sentence found in the skill)
- Out of scope: design-rationale and estimate text in the research doc (the candidate matrix, the effort estimates, the confidence figure), which are not checkable claims; e808eecc's "one sentence" (rubric C3), as the brief instructs
- Escalate: nothing blocking. Optionally note on Claim 11 that the staged-move hazard cannot arise under step 9's written order (it commits before merging main) and arises only off that order. The rider's sentence is a true conditional and its rule (do not move in the same iteration) is consistent with every step.
- Decisions I made: I did not split Claim 12 from Claim 11, because the mechanism (executed) and the routing (static) earn the same verdict. I graded Claims 21 and 22 Mostly accurate rather than Incorrect because both are working-record text whose conclusion holds and whose omission is a route, not a refuted mechanism.
