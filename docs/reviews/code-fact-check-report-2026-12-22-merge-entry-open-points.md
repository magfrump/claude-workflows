# Code Fact-Check Report

**Repository:** claude-workflows (feat/merge-entry-open-points)
**Scope:** `git diff main...HEAD` (merge base ecc696df), and the messages of 95abf87e and 57528709
**Checked:** 2026-12-23
**Total claims checked:** 31
**Summary:** 23 verified, 5 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable
**Commit:** 57528709
**Replication:** k=3

Merged from the r1, r2 and r3 reports beside this file, the most severe verdict of each cluster winning. Pass 1's report, which had this name, is in git at 97b402c0.

---

## Claim 1: "on merge entries, the `**Open points:**` line in place of `Why it's yours` (step 7 of `skills/dev-cycle/SKILL.md`)" and the success test's "a merge entry's `Open points` line"

**Location:** `docs/audiences/owner.md:55-57`, `docs/audiences/owner.md:138`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with the skill text and the Changes note; does not establish that an owner can answer from those lines alone." · r3: "Covers agreement with step 7 and the grammar, and that both named places were edited; does not establish that an owner can in fact answer from those lines alone."
**Scope:** Covers agreement with step 7 on the line's name and what it replaces; does not establish that a reader can answer from those lines alone.

The skill says "one line `**Open points:** WHAT. You are asked because REASON.`, in place of the grammar's `**Why it's yours:**` line" (`skills/dev-cycle/SKILL.md:982-984`; excerpt ends inside the paragraph, which continues to :1026, read). The grammar line exists: "- **Why it's yours:** <what only the user can decide — omit if obvious>" (`global-instructions/CLAUDE.md:247`).

**Evidence:** `docs/audiences/owner.md:52-57`, `docs/audiences/owner.md:138-140`, `skills/dev-cycle/SKILL.md:982-1026`, `global-instructions/CLAUDE.md:247`

Carried from r1, claim 1; `S` is that run's scratch directory.

---

## Claim 2: F21 row, "bounded only by the cc-isolated container (...), `permissions.deny` and the hooks; the last two stop slips, and Bash can get round them; cc-isolated has no Claude Code sandbox (decision-log rows 53 and 88)"

**Location:** `docs/working/plan-build-loop-handoff.md:149`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers byte equality with the source row and what log rows 53 and 88 say; does not establish the container's live mounts or egress list." · r3: "Covers byte identity with the source row and support from log rows 53 and 88; does not establish the container's live openness to each path named."
**Scope:** Covers byte equality with the source row and agreement with log rows 53 and 88; does not establish the running container's firewall or installed deny rules.

A `diff` of the two `| F21 |` lines is empty (paraphrased — no quote available because the evidence is an empty diff). Row 88 says "The boundary stays as row 53 records it for cc-isolated: `permissions.deny` and the hook, with no sandbox" (`docs/decisions/log.md:111`). Row 53 says "in cc-isolated the sandbox was never there" and lists accepted spellings that get past the rules (`docs/decisions/log.md:76`). Row 53's 2026-10-07 amendment describes a sandbox, and row 88 records its rollback.

**Evidence:** `docs/working/plan-build-loop-handoff.md:149`, `docs/working/research-2026-12-22-threat-model-checks-refresh.md:188`, `docs/decisions/log.md:76`, `docs/decisions/log.md:111`

Carried from r1, claim 2; `S` is that run's scratch directory.

---

## Claim 3: "`research-2026-12-22-threat-model-checks-refresh.md` replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line here"

**Location:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the list of replaced parts and the line's place under Status; does not list the two small R2 clauses (§6 "Scope", "Worth raising when filing") that the refresh doc says also go." · r3: "Covers each item listed; does not establish that the list is complete. The refresh doc's opening also retires two clauses that repeat R2's old bound."
**Scope:** Covers the listed parts against the source doc's own list; does not establish that the list is complete: two clauses that repeat R2's old bound are not named.

The source gives the same list for this purpose: "(replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line)" (`docs/working/research-2026-12-22-threat-model-checks-refresh.md:213`). Its line 3 also retires "the clause of §6's "Scope" bullet" and "the R2 clause of the closing "Worth raising when filing"". The pointer's "read it first" sends the reader there.

**Evidence:** `docs/working/research-2026-12-22-threat-model-checks-refresh.md:3`, `docs/working/research-2026-12-22-threat-model-checks-refresh.md:213`

Carried from r1, claim 3; `S` is that run's scratch directory.

---

## Claim 4: "Nothing that runs reads the new line: `--approved` reads the heading and the answer, `--check-answer` the answer."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Scope:** Covers the absence of any reader in the repo's scripts and hooks, and `--check-answer` on three entries holding the line; does not establish a live `--approved` run on such an entry.

A repo-wide `rg` for "Open points" finds only the skill, the bats file and docs, none under `scripts/` or `hooks/` (paraphrased — no quote available because the claim covers absence of code). The new case asserts `"$output" == "keep Q-120"*` for each specimen, and it passes.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1790-1799`, `S/suite.log`

Carried from r1, claim 4; `S` is that run's scratch directory.

---

## Claim 5: "the Q-487 merge (6977b1a4) changed the skill. It touched none of the sentences this unit edits"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md` ("What exists", last bullet)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hunks of 6977b1a4 in the skill; does not cover the later merge of main at ecc696df (see claim 17).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none

The merge changes the image-check paths, section 7c, the GATE_CODE regex line and the record template (paraphrased — no quote available because the evidence is nine separate diff hunks). None is in a sentence this branch edits. The nearest is the regex line inside the "ready, review" bullet.

**Evidence:** `git diff 6977b1a4^1 6977b1a4 -- skills/dev-cycle/SKILL.md`

Carried from r2, claim 4; `S` is that run's scratch directory.

---

## Claim 6: "Departures from the draft" is complete ("Every rule of the draft holds, or its loss is named below")

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:59-80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers a clause-by-clause comparison of the draft with the skill paragraph and the four outside clauses; does not claim that each pure rewording is listed." · r3: "Covers a clause-by-clause comparison of the draft's paragraph and four clauses with the skill; does not establish that every wording change is listed."
**Scope:** Covers a clause-by-clause comparison of the draft paragraph and its four outside clauses with the skill at HEAD; does not establish that each departure is a good choice.

I found no lost rule that is unnamed. The cut or changed ones are each listed:
- the four commands and the ancestor check;
- the `none` sentence and the empty-marker words;
- the five Status words;
- "never one the marker or the branch reports as settled";
- the condition on the step 10 [3] clause.

"The other two are as drafted" holds for ", the `**Open points:**` line (below)" (`skills/dev-cycle/SKILL.md:935`) and "with their open points and anything not checked, if any" (`:1566`). Two harmless additions are not itemized: the `git -C WT show 'TIP:PATH'` read command, and naming an earlier approval by its Q-ID where the draft said "quoted here". The second follows from the listed "in the cycle's own words".

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:203-265`, `skills/dev-cycle/SKILL.md:935-939`, `skills/dev-cycle/SKILL.md:982-1026`, `skills/dev-cycle/SKILL.md:1505-1508`, `skills/dev-cycle/SKILL.md:1565-1566`

Carried from r1, claim 6; `S` is that run's scratch directory.

---

## Claim 7: "H1 to H4 rule out nothing below: no option adds a gate or a script."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:33`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Incorrect · single-replicate detection
**Replicate annotations:** none
**Scope:** Covers the stated reason only; does not refute the conclusion that H1 to H4 rule out no option, and changes no choice made.

The first table under that sentence has option d, "A script or a gate line that prints them", rejected because "the brief rules out script changes". So one option does add a script or gate line. The accurate form is "no kept option adds a gate or a script". Impact is low: one clause in a working doc.

**Evidence:** `docs/working/research-2026-12-22-merge-entry-open-points.md:33`, option d in the table under choice 1

Carried from r3, claim 5; `S` is that run's scratch directory.

---

## Claim 8: "`--full-history` stays although removing it changed no output on git 2.39.5"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the old skill text and five mutations in a scratch copy; does not establish that every phrase or flag of the paragraph is pinned." · r3: "Covers the new test's fixture on git 2.39.5; does not re-establish the claim on real tips or other git versions."
**Scope:** Covers 17 scratch scenarios and the 8 real-tip runs; does not establish other git versions or every history shape.

`S/tips2.log` is identical to `S/tips.log`. The scratch output differs only in commit hashes, once the hashes are masked. The new bats case still passes without the flag (rc 0), so the test does not pin it, which fits the doc's account.

**Evidence:** `S/tips2.log`, `S/scen2.log`, `S/last.log`, `S/mut2.log`

Carried from r1, claim 5; `S` is that run's scratch directory.

---

## Claim 9: "A commit after the stamp that edits only `docs/working/` or `docs/reviews/`, another brief included, is not listed (the loop prompt forbids that edit)."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:75`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=—
**Replicate annotations:** r2: "Covers the command's silence on such commits and the prompt's ban on editing another brief; "forbids that edit" is true only of the other-brief case, since a loop may edit its own research doc and reviews."
**Scope:** Covers the "not listed" behavior (executed) and which edits the prompt forbids; does not establish what loops do in practice.

"Not listed" is right: the records-only scenario prints two bare hashes and no `diff --git` line. The parenthesis is right for another brief only. The prompt says "Never write the questions files, docs/working/watching.md, the roadmap, docs/dev-cycle.md or any other brief" (`scripts/build-loop.sh`, `loop_prompt`'s last paragraph; whole function read). It does not forbid other edits under those directories, and loops must write their research doc and reviews there. Precise version: "(the loop prompt forbids editing another brief)".

**Evidence:** `scripts/build-loop.sh:2440-2500`, `S/scen.log`

Carried from r1, claim 7; `S` is that run's scratch directory.

---

## Claim 10: the tip table's STAMP and Printed columns, and "nothing without `--sparse`" for d6395450

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:82-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all seven rows, run with the command and filter extracted from the skill; does not establish that the author's rerun happened, only that it reproduces." · r3: "Covers all seven rows and that each of the first six STAMPs is the tip's rubric `Commit:` line; does not cover the "not merged" labels (Claim 8)."
**Scope:** Covers all seven rows with `MERGE^1` as the base; does not establish that each stamp names what a pass really read.

Every row reproduced:

| Tip | Printed |
|---|---|
| 8386920a | 6cfd5a3d, 27/15 |
| b6bbb898 | 8e60e6c2, 9/2 |
| 6f47bd1b | 4365118b, 19/14 |
| f1ff9b7e | b74eb930, 7/5 |
| e3316992 | bare hashes only |
| ab6ef295^2 | bare hashes only; for its research doc alone, 64d62b3d, 49/39 |
| d6395450 | itself, one file; empty without `--sparse` |

"Nothing" in the table means no hash with a `diff --git` line. With `--sparse`, bare hashes do print. I matched the stamp to the unit's rubric for 8386920a (258c310c) and ab6ef295^2 (aeeb02ee). The other stamps were used as the doc gives them.

**Evidence:** `S/tips.log`

Carried from r1, claim 8a; `S` is that run's scratch directory.

---

## Claim 11: "6f47bd1b (Q-501, not merged)" and "f1ff9b7e (Q-500, not merged)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r2: "Covers whether the two tips are on main at ecc696df; does not affect the listed results." · r3: "Covers the merge state at ecc696df, which this branch has merged in; does not affect the printed results, which hold with `MERGE^1`."
**Scope:** Covers the merge state of both tips at ecc696df, which this branch contains; does not affect the figures in those rows.

Both were unmerged at 782b3b75 and are merged at ecc696df. The merges are f54d2405 "Merge branch 'feat/cc-mod-check' (build-loop approved merge)" and 2105ca8b "Merge branch 'fix/override-log-silent-skips' (build-loop approved merge)", both 2026-12-23. The consequence is practical: a reader who re-runs these rows against `refs/heads/main`, as "not merged" implies, gets nothing and needs `MERGE^1`. The two `git merge-base --is-ancestor` and `git log --first-parent --merges` checks ran in the worktree at about 01:02 and 01:06 UTC; their output was not saved to a file.

**Evidence:** `docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`, commits f54d2405 and 2105ca8b

Carried from r1, claim 8b; `S` is that run's scratch directory.

---

## Claim 12: "Of the 80 newest build-loop merges, 68 have a rubric with a usable stamp. On all 68 (main at 782b3b75), the draft's commit and merge commands and the new one named the same commits; 30 had at least one."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the counts and equality on those merges, with my own rubric picker; does not establish equality on side-branch histories, which the doc itself says." · r3: "Covers commit and hand-resolved-merge lists for those merges at 782b3b75; does not compare the draft's separate side-branch check."
**Scope:** Covers the current command (with `--sparse`) against the draft's first-parent commands on that sample; does not establish the draft's separate side-branch check, which the doc says rests on a scratch repo.

My own comparison printed `n=80 usable=68 same=68 atleastone=30 biggest=98723`. That output was not saved to a file; the script is `S/cmp.sh`. The largest patch output is now 98,723 bytes. The doc's 98,678 (`:69`) predates `--sparse`, and the difference has no effect on the reason given. The "78 files outside `docs/` on Q-480" (`:41`) also reproduces as 78.

**Evidence:** `S/cmp.sh`, `S/more.log`

Carried from r1, claim 9; `S` is that run's scratch directory.

---

## Claim 13: "With the skill of 782b3b75, the new case fails at "no single Open points paragraph", and the two updated cases fail at their changed phrase. With `--sparse`, `--remerge-diff` or `--not refs/heads/main` taken out of the command, the new case fails on the hashes."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the old skill text and five mutations in a scratch copy; does not establish that every phrase or flag of the paragraph is pinned." · r3: "Covers one flag removed at a time and the whole old skill; does not cover removal of `-a` from the filter, which the fixture (no NUL byte) does not exercise."
**Scope:** Covers those four mutations run in a copy; does not establish that every phrase in the paragraph is pinned.

The base passes (rc 0), and each of the three flag removals gives rc 1. On the old skill:
- the new case prints "no single Open points paragraph";
- the step 10 case prints "missing: whose answer carries a note for the loop or is a merge entry's [3] ...";
- the step 7 case prints "missing: the `**How it was reviewed:**` line (below), the `**Open points:**` line (below), and a note on each path".

**Evidence:** `S/mut.log`, `S/mut2.log`

Carried from r1, claim 10; `S` is that run's scratch directory.

---

## Claim 14: "gains 47 lines and 4,146 bytes (52 lines added, 5 removed; 129,448 to 133,594 bytes). The paragraph is 45 lines and 3,924 bytes of that, against the draft's 46 and 3,925."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:100`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all the figures here, and "42 lines, 3,565 bytes before review, 45 and 3,924 after" in the options table; does not cover token cost." · r3: "Covers all figures, and the earlier "42 lines, 3,565 bytes before review"; does not judge whether the size is justified."
**Scope:** Covers `wc` and `--numstat` figures at ecc696df and HEAD, and the "42 lines, 3,565 bytes before review" figure at cbab1902; does not establish token cost.

`git diff --numstat` gives `52 5`, and `wc -c` gives 129448 and 133594. The paragraph with its trailing blank line is 46 lines and 3,925 bytes, so 45 and 3,924 without it. The draft is 46 and 3,925 with no blank line. At cbab1902 the paragraph is 43 and 3,566 with the blank, so 42 and 3,565. These `wc` runs were in the worktree at about 01:00 to 01:02 UTC, exit 0, output not saved to a file.

**Evidence:** `skills/dev-cycle/SKILL.md:982-1026`, `docs/working/research-2026-12-22-single-live-option-entries.md:209-256`

Carried from r1, claim 11; `S` is that run's scratch directory.

---

## Claim 15: "Its one behavioural defect, the missing `--sparse`, is fixed and tested."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:104`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers agreement with the rubric, the handoff commit and the committed r1 and r3 reports; does not establish the "32 minutes", which no other record gives (the rubric says "30-minute limit")." · r2: "Covers agreement with the rubric, the handoff commit 97b402c0 and the test; does not establish the "32 minutes", for which I found no record."
**Scope:** Covers what pass 2 found about how the command and filter behave; does not verify the 32-minute figure (the handoff commit says only "past the 30-minute limit").

`--sparse` is fixed and tested (Claim 10). Pass 2 also found a second, smaller behavioural fault. Rubric row A13 reads "A NUL byte in a patch makes the filter print no hashes, with exit 0". I reproduced it: without `-a`, grep prints only "binary file matches" and exits 0. It is fixed by `grep -aE` but not tested. The precise version is "its one red defect", or name both.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md` rows R1 and A13, `S/out-extra.txt`

Carried from r3, claim 12; `S` is that run's scratch directory.

---

## Claim 16: "The second dispatch merged main in and ran pass 3, the confirming one; the rubric (...) holds its result."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:104`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers the state at 57528709 only; the sentence is written ahead of the event it reports (this pass)." · r3: "Covers the rubric as committed at HEAD; does not establish what pass 3 will conclude or that its result will be written there."
**Scope:** Covers the rubric at 57528709; does not establish what the rubric will hold once this pass is recorded.

The merge of main is real (6ba26b0a). The sentence is written ahead of the event: at HEAD the rubric still reads `Commit: cbab1902`, `Fact-check runs: 1, 2` and "**Status: 🟡 INCOMPLETE**: pass 2 of at most 3 did not finish". It becomes true only when pass 3's result is committed to that file. If that does not happen, the sentence is wrong.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:1-6`

Carried from r1, claim 12b; `S` is that run's scratch directory.

---

## Claim 17: the ready-to-file watch, and "149 of 153 answers were [1] at 782b3b75"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:115-131`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the count by `questions.sh counts` over both questions files at that commit; does not cover later answers." · r3: "Covers the repo's own counter over the 782b3b75 questions files; does not audit how the counter classes each entry."
**Scope:** Covers the watch's grammar and the count; does not establish that a later digest will read the watch.

`questions.sh counts` at 782b3b75 prints `| merge | 155 | 153 | 149 | 0 | 8 |` (opened, answered, first option). With an ID and date filled in and the block placed in `docs/working/watching.md` in the copy, `questions.sh index` then `check` print "structure valid, indexes current".

**Evidence:** `S/counts.log`, `S/last.log`

Carried from r1, claim 13; `S` is that run's scratch directory.

---

## Claim 18: "self-merge's floor would have refused (rows 680, 683; being an enforcement file alone does not put a path there)"

**Location:** `skills/dev-cycle/SKILL.md:936-939`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the `floor` function on five paths; does not cover a repo whose `Self-merge never:` line names such files." · r3: "Covers the floor function and one enforcement file; does not list which enforcement files are on the floor for another reason."
**Scope:** Covers the `floor` function's branches; does not establish the owner's separate `Self-merge never:` globs.

`floor` has no enforcement-file branch. It tests `truthrule`, `GATE_CODE`, working and review files, `truthwalk`, and paths below an instruction file's name, then ends `return 1` (`scripts/lib/dev-cycle-read.sh:1091-1108`, whole function read).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1091-1108`, `scripts/lib/dev-cycle-read.sh:1064`

Carried from r1, claim 14; `S` is that run's scratch directory.

---

## Claim 19: "a `rubric` line reads `open` or `stale`, or `unread` for a fault in the file, or counts paths outside `docs/` with no rubric", with the docs-only `none` and "an `unread` line naming a failed read"

**Location:** `skills/dev-cycle/SKILL.md:988-990`, `skills/dev-cycle/SKILL.md:998-999`, `skills/dev-cycle/SKILL.md:1008-1009`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the words the scripts print; does not establish how a session classifies an `unread` line." · r3: "Covers every line form `rubric_lines` can print; does not establish that an agent sorts each `unread` reason correctly."
**Scope:** Covers every line form `rubric_lines` prints; does not establish that a session sorts each `unread` reason into the right kind.

The printed forms are:
- `open $p $id $tier: $st`
- `stale $p: $nfix fix(...) commits on $br follow its last change`
- `unread $p line $tier: $id` and `unread $p: no red or amber table` (faults in the file)
- `unread $p: could not be read`, `could not be parsed`, `could not be sorted`, `could not be listed` (failed reads)
- `none: $br changes $code paths outside docs/ and adds or changes no code-review rubric`
- `none: $br changes only docs/, so no rubric is needed`

All are in `scripts/lib/rubric-check.sh`, `rubric_lines`, whole function read. The rule on a Status that is "not a plain `Fixed` or `Resolved`" also fits `classify`, which can close an amber of any first word on its note (`return ("closed", $qids) if $qids ne "-" || $ovr || ...`).

**Evidence:** `scripts/lib/rubric-check.sh:240-365`, `scripts/build-loop.sh:1947-1964`

Carried from r1, claim 15; `S` is that run's scratch directory.

---

## Claim 20: "each hash followed by a `diff --git` line is one (under a merge, a file resolved by hand)"; and "a git call that failed or warned ... reads "not checked: WHY""

**Location:** `skills/dev-cycle/SKILL.md:991-996`, `skills/dev-cycle/SKILL.md:1008-1009`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact command and filter on two scratch repos and the seven real tips; does not cover user git config such as `diff.submodule=log`, or other git versions.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers the command and filter as written, on 17 scratch scenarios and the real tips; does not establish a stamp that is valid but wrong, commits only under the two record directories, other git versions, or a `master` repo (not run)." · r3: "Covers the cases below plus Claims 7 and 9, on git 2.39.5; does not cover octopus merges, submodule changes, a valid but wrong STAMP, or a tip main already holds."

**What holds.** The command listed exactly the 11 unread commits of the main scratch repo and no other. In that repo the output is right for:
- merges that kept ours (with main moved on), kept theirs, or were edited by hand;
- a hand edit added to a conflict-free merge;
- a side branch, and both parents of a clean octopus merge;
- a commit touching code and `docs/working/`;
- binary, mode-only and empty-file commits.

It lists none of: clean merges, records-only commits, a conflict only in `docs/working/`, an empty commit, or main's own commits. The count line sits between the hash and its `diff --git` line, which does not mislead.

**The exception.** A merge with three or more parents that holds a hand edit prints its hash with no `diff --git` line, so it is not listed. Git's warning goes to stdout, so it lands in FILE:

```
diff: warning: Skipping remerge-diff for octopus merges.
```

The skill reads "only" the filter's output, and the filter drops that line. Stderr is empty and git exits 0. So the "warned" rule cannot fire, and the line could read "none that the record shows".

**How much it matters.** Little. The loop prompt allows only "the default branch, and no other branch" to be merged in, and none of the 68 real merges held an unmerged side branch. The draft's commands also used `--remerge-diff`. This is new evidence on rubric row C2, whose "a warning is 'not checked'" does not take effect for this warning. Precise version: name the octopus case as a known limit, or let the filter pass `^diff: warning`.

**`grep -a`.** It is needed: with a NUL after git's 8,000-byte binary check, plain `grep -E` prints only "binary file matches", exit 0.

Provenance: `timeout 60 bash scratch.bash S`, cwd `S`, git rc=0, 01:00:43. `timeout 60 bash S/edge.bash S`, cwd `S`, exit 0, 01:06:07.

**Evidence:** `S/scratch.out`, `S/edge.out`, `S/e.raw`, `S/tips.out`, `scripts/build-loop.sh:2470-2495`

Carried from r2, claim 14; `S` is that run's scratch directory.

---

## Claim 21: "a `--marker` skip", "One that an owner answer the Rules name asks for or settles", "WHERE its Q-ID and option, if any, and PATH:LINE"

**Location:** `skills/dev-cycle/SKILL.md:1008-1012`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that each term is defined elsewhere with the meaning used here; does not establish how a session applies the settled test." · r3: "Covers that each term exists with the meaning used; does not establish that each REASON case will arise in practice."
**Scope:** Covers that each term resolves to a definition in the same skill that fits; does not establish the behavior of `--marker` itself.

Step 7's ready bullet runs `--marker BRIEF` and says "A skip is recorded, and the merge goes ahead", so a merge entry can exist beside a skip. The Rules name the answers: "one on the default branch, in a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record naming the owner's call, never a loop's branch or marker". A decision record has no Q-ID, which "if any" allows for.

**Evidence:** `skills/dev-cycle/SKILL.md:20-158`, `skills/dev-cycle/SKILL.md:943-959`

Carried from r1, claim 17; `S` is that run's scratch directory.

---

## Claim 22: "The [3] row says what a bare [3] asks for ... When the brief has used its last dispatch, the line says that [3] and [4] start no new loop run."

**Location:** `skills/dev-cycle/SKILL.md:1015-1017`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement among steps 7 and 10 and the dispatch cap; does not establish that a loop finds the [3] row." · r3: "Covers agreement between steps 7 and 10; does not cover a merge entry filed before this text ships, whose [3] row may not say what a bare [3] asks for."
**Scope:** Covers agreement with steps 7 and 10 on [3], [4] and the cap; does not establish what happens to a brief after a capped answer beyond the `capped-` entry.

Step 7 says "`done` re-dispatches it, naming the ID" and that on an entry offering [4] an `unrecognized` answer "re-dispatches as `done`" (`skills/dev-cycle/SKILL.md:1107-1112`). Step 10 says "A brief `--status` read with DISPATCHED 4 (the cap, D1) or more is never dispatched again" (`:1518`), and the code has `DISPATCH_CAP=4` (`scripts/build-loop.sh:2206`).

**Evidence:** `skills/dev-cycle/SKILL.md:1101-1120`, `skills/dev-cycle/SKILL.md:1518-1521`, `scripts/build-loop.sh:2206`

Carried from r1, claim 18; `S` is that run's scratch directory.

---

## Claim 23: the REASON list: `deny` lines, `merge-gate-` heading, `Build-loop policy:`, "the reason on the `8.` line (for a failed check's fix brief, the `10.` line) of the record that wrote the brief"

**Location:** `skills/dev-cycle/SKILL.md:1018-1025`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the skill as merged with ecc696df; does not cover older records, whose fix briefs were written under step 8." · r3: "Covers agreement with steps 8 and 10 as merged from ecc696df; does not establish that past records carry a reason in either place."
**Scope:** Covers that each named source exists and carries what is claimed; does not establish how often each reason applies.

- `deny` lines: `rows+=("deny $a ${ss[$i]} $shown: $DENY")` (`scripts/build-loop.sh:1957`). Step 7 sends a self-merge refusal with "`deny` lines following" to a merge entry.
- `merge-gate-STEM-SHA12` and `GATE_CODE` are defined in step 7's review bullet.
- `Build-loop policy: self-merge` is the setting's form (`docs/dev-cycle.md:7`), and step 10 handles `policy review unset: WHY`.
- `8.` line: step 8 says "the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`".
- `10.` line: step 10 says "its path and any review reason go on the `10.` line, as the `8.` line stays as it landed" (`skills/dev-cycle/SKILL.md:1543`).

**Evidence:** `skills/dev-cycle/SKILL.md:1126-1191`, `skills/dev-cycle/SKILL.md:1532-1561`, `scripts/build-loop.sh:1957`, `docs/dev-cycle.md:7`

Carried from r1, claim 19; `S` is that run's scratch directory.

---

## Claim 24: step 10, "its merge entry's included, whose answer carries a note for the loop or is a merge entry's [3], or that offered [4] ... a bare [3] asks for what its row says"

**Location:** `skills/dev-cycle/SKILL.md:1505-1508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement among steps 7 and 10 and the dispatch cap; does not establish that a loop finds the [3] row." · r3: "Covers agreement between steps 7 and 10; does not cover a merge entry filed before this text ships, whose [3] row may not say what a bare [3] asks for."
**Scope:** Covers agreement with step 7 for owner answers given as [3], and the final-message clause at :1565-1566; does not establish the auto send-back line, which is separate and unchanged.

Every [3] on a merge entry now reaches the loop by ID, matching step 7's "`done` re-dispatches it, naming the ID". "What its row says" is backed by the paragraph's rule that the [3] row always states what a bare [3] asks for, or that it needs a note. The final message reads "(merge entries marked, with their open points and anything not checked, if any; several open ones also as one block".

**Evidence:** `skills/dev-cycle/SKILL.md:1101-1120`, `skills/dev-cycle/SKILL.md:1500-1517`, `skills/dev-cycle/SKILL.md:1565-1567`

Carried from r1, claim 20; `S` is that run's scratch directory.

---

## Claim 25: step 10, "its merge entry's included, whose answer carries a note for the loop or is a merge entry's [3], or that offered [4] ... a bare [3] asks for what its row says"

**Location:** `skills/dev-cycle/SKILL.md:1505-1508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the clause's match with the draft and with step 7's terms; does not establish what final messages will say." · r3: "Covers agreement with the draft's clause and the paragraph's "not checked" form; does not require the final message to repeat settled points."
**Scope:** Covers agreement with step 7 for owner answers given as [3], and the final-message clause at :1565-1566; does not establish the auto send-back line, which is separate and unchanged.

Every [3] on a merge entry now reaches the loop by ID, matching step 7's "`done` re-dispatches it, naming the ID". "What its row says" is backed by the paragraph's rule that the [3] row always states what a bare [3] asks for, or that it needs a note. The final message reads "(merge entries marked, with their open points and anything not checked, if any; several open ones also as one block".

**Evidence:** `skills/dev-cycle/SKILL.md:1101-1120`, `skills/dev-cycle/SKILL.md:1500-1517`, `skills/dev-cycle/SKILL.md:1565-1567`

Carried from r1, claim 20; `S` is that run's scratch directory.

---

## Claim 26: the new case's title and comments ("its git command and filter find what no pass read"; "without --sparse git then skips the kept merge"; "Every hash above a "diff --git" line, and no other")

**Location:** `test/scripts/build-loop-orchestrator.bats:1760-1822`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the whole case and the suite at HEAD; the fixture does not exercise `-a`, a kept-theirs or hand-edited merge, the document rule or STAMP validation, and the pinned prose is matched as text only." · r3: "Covers the comments and what the case proves (text pinned, command and filter taken from the skill, three entry forms still answered); does not prove kept-theirs, hand-edited or binary cases, `-a`, `--full-history`, or "the weightiest first"."
**Scope:** Covers one fixture (record commit, code commit, kept-ours merge, side-branch merge, main moved on) and the flags `--sparse`, `--remerge-diff` and `--not`; does not establish kept-theirs, hand-edited or NUL cases, or a need for `--full-history`, none of which it tests.

The case takes both strings from the skill text with `grep -oE`, so it runs the skill's own command. It passes at HEAD and fails under each of the three flag mutations (`S/mut2.log`). Without `--sparse` it reports the kept merge missing: "want side ddedbb5, code 8529d97, kept 790de75; got: 8529d97 ddedbb5". Changing `-aE` to `-E` also fails, but because the filter's text is no longer found, not because of a NUL fixture.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1760-1822`, `S/mut.log`, `S/mut2.log`, `S/suite.log`

Carried from r1, claim 21; `S` is that run's scratch directory.

---

## Claim 27: commit 95abf87e, "Without it git skips a merge that kept the branch's own side once main has moved past the merged commit ... Two fact-check runs of review pass 2 found it. The test now moves main on and fails without the flag. The filter reads a patch with a NUL byte as text."

**Location:** commit 95abf87e (message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every statement of fact in the message; "two fact-check runs found it" rests on rubric row R1, not on the runs themselves." · r3: "Covers the mechanism, the test, the NUL case and the history it cites; does not independently confirm that the third fact-check hung, beyond the handoff commit and the rubric saying so."
**Scope:** Covers the message's behavioral and review-history statements; does not establish why the third run hung.

In the no-sparse run, "kept ours, main moved" loses the merge. Both committed reports describe the defect (r1: "The draft's `--sparse` caught this case"; r3: "The skill's git command dropped the draft's `--sparse`"). The rubric at that commit says "no finished pass has read the fixes", which matches the Notes line. The correction of cbab1902 is apt: that message says "the paragraph keeps every rule of the design doc's draft".

**Evidence:** `S/scen3.log`, `S/mut2.log`, `S/last.log`, `docs/reviews/code-fact-check-report-r1-2026-12-22-merge-entry-open-points.md:14`, `docs/reviews/code-fact-check-report-r3-2026-12-22-merge-entry-open-points.md:10`

Carried from r1, claim 22; `S` is that run's scratch directory.

---

## Claim 28: commit 57528709, "Main now writes a failed health check's fix brief in step 10 and puts its review reason on the 10. line, so the Open points reasons name that line too." / "the test pins it"

**Location:** commit 57528709 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers main at ecc696df against 782b3b75, and the pinned phrase; does not cover whether older records follow the rule." · r3: "Covers step 10 on main and the pin; does not establish that any cycle has yet written such a brief."
**Scope:** Covers step 10's text at HEAD and the pinned phrase; does not establish that the image's copy of the skill has it yet.

Step 10 says "gets a fix brief now (...; its path and any review reason go on the `10.` line ...)" (`skills/dev-cycle/SKILL.md:1541-1544`; excerpt ends inside the paragraph, which continues to :1561, read). The bats case pins "(for a failed check's fix brief, the `10.` line) of the record that wrote the brief" and passes.

**Evidence:** `skills/dev-cycle/SKILL.md:1532-1561`, `skills/dev-cycle/SKILL.md:1021-1023`, `S/suite.log`

Carried from r1, claim 23; `S` is that run's scratch directory.

---

## Submitted Claims

## Claim 29: "with a STAMP that names no commit, the skill's git command exits non-zero and writes an error to stderr, which the paragraph maps to 'not checked'"

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:992`, `skills/dev-cycle/SKILL.md:1008-1009`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill's `git log` command on git 2.39.5 with ten STAMP values, and the paragraph's text for a failed call. Does not establish that git rejects a STAMP naming a real commit that is not an ancestor of TIP, nor that an agent will notice the error or do the "hex only and an ancestor" check.

True when STAMP resolves to no object. Not true for every STAMP that "names no commit": an existing blob or tree id, or an empty STAMP, exits 0 with nothing on stderr.

| STAMP | Exit | Stderr | Commits listed |
|---|---|---|---|
| valid ancestor (control) | 0 | empty | 2 |
| `deadbeef` (absent) | 128 | `fatal: bad revision 'deadbeef..<TIP>'` | 0 |
| absent 40-hex id; 40 zeros | 128 | `fatal: Invalid revision range ...` | 0 |
| `abc`; `unknown` | 128 | `fatal: bad revision ...` | 0 |
| existing **blob** id | **0** | **empty** | 2 |
| existing **tree** id | **0** | **empty** | 2 |
| **empty** | **0** | **empty** | **0** |
| STAMP = TIP | 0 | empty | 0 |

- **Blob or tree id:** listed the same two commits as the control. In this fixture that hides nothing.
- **Empty STAMP:** the range becomes `..TIP`, which starts at the current HEAD. TIP was checked out here, so the output was empty and looks like "no unreviewed commits".

The mapping half is right, and a separate clause covers the exit-0 cases (`skills/dev-cycle/SKILL.md:1008-1009`):

> A point whose source could not be read (no usable STAMP beside a rubric, a git call that failed or warned, [...]) reads "not checked: WHY".

"Usable" is set by `skills/dev-cycle/SKILL.md:995-996`: "STAMP is the `Commit:` line of the newest rubric a `rubric` line names, hex only and an ancestor of TIP." For blob, tree and empty values the protection is that instruction, not git's exit status.

Precise version: "with a STAMP that resolves to no object, git exits 128 with a `fatal:` line; an empty, blob or tree STAMP exits 0 silently and is caught only by the 'no usable STAMP' rule."

Provenance:
- Command: `git -C SUB/r29 -c log.showSignature=false log --no-color --full-history --sparse --remerge-diff --shortstat -p --format=%h "$STAMP..$TIP" --not refs/heads/main -- ':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`
- cwd `SUB/r29`; exit codes in the table; 2026-12-24T01:14:23Z.

**Evidence:** `skills/dev-cycle/SKILL.md:991-998`, `skills/dev-cycle/SKILL.md:1008-1009`, `SUB/claim29.log`

---

## Claim 30: "the `Open points` line changes no verdict and removes no option, and no script reads the `Why it's yours` line it replaces"

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1025-1026`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `questions.sh` (`check`, `index`, `open`, `archive`, `counts`), `--check-answer`, and a static read of the merge gate's approval function. Does not establish that the line's content will be correct, that it will not sway the owner, or how a line hard-wrapped so that a continuation starts with the entry's own `Q-NNN:` would be read (the skill asks for one line).

**Requested `questions.sh check` run.** A merge entry with an `Open points` line and no `Why it's yours` line passed: `✓ questions: structure valid, indexes current`, exit 0. Two controls (only `Why it's yours`; neither line) gave the same output, exit code and index row.

**No verdict changes.**
- On the `Open points` entry, `--check-answer Q-001` printed `open Q-001` before an answer. It printed `keep Q-001` once `[1]` was recorded and archived. `counts` recorded it as a merge answered with the first option.
- The gate's approval reads the answer word and the heading only: `case "$r" in "keep $1") ;;` (`scripts/build-loop.sh:1999-2000`) and `[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (`scripts/build-loop.sh:2007`) (excerpts; enclosing `approval()` spans :1990-2009, read).
- The answer reader takes only a line starting with the entry's ID, `if (index(line, id ":") == 1)` (`scripts/lib/dev-cycle-read.sh:1209`), or an answer label, `/^\*\*answer(:|ed| \()/` (`scripts/lib/dev-cycle-read.sh:1211`) (excerpts; the program ends at :1228, read). `**Open points:**` matches neither.

**No option is removed.** The paragraph says so ("it changes no verdict and removes no option", `skills/dev-cycle/SKILL.md:1025-1026`). Its other option text only describes them: "The [3] row says what a bare [3] asks for" (:1015) and "the line says that [3] and [4] start no new loop run" (:1016-1017).

**No script reads `Why it's yours`.** paraphrased — no quote available because the claim covers absence of code: a case-insensitive, no-ignore search of `scripts/`, `hooks/`, `devcontainer-config/` and non-Markdown files in `skills/` found no match for the label.

The branch's own test for this paragraph also passes (`ok 1`, exit 0). It checks that three specimen `Open points` lines still answer `keep`.

Provenance (each under `timeout 60`):
- `bash SUB/tree/scripts/questions.sh check` and the other subcommands, plus `bash SUB/tree/scripts/dev-cycle.sh --check-answer Q-001`; cwd `SUB/r30`; all exit 0; 2026-12-24T01:14:45Z.
- `bats -f 'Open points line on every merge entry' test/scripts/build-loop-orchestrator.bats`; cwd `SUB/tree`; exit 0; about 2026-12-24T01:14:57Z.

**Evidence:** `skills/dev-cycle/SKILL.md:982-1026`, `scripts/questions.sh:223-278`, `scripts/questions.sh:381-522`, `scripts/build-loop.sh:1990-2009`, `scripts/lib/dev-cycle-read.sh:1168-1228`, `SUB/claim30.log`, `SUB/claim30-bats.log`, `SUB/claim31.log`

---

## Claim 31: "no script consumer of merge entries breaks when an entry has no `Why it's yours` line; only instruction text and test pins name `Why it's yours` or `If you say no`"

**Submitted by:** api-consistency-reviewer
**Location:** `global-instructions/CLAUDE.md:247`
**Type:** Architectural / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the entry readers in this repo at 57528709: six run on such an entry, `build-loop.sh`'s approval and `--cycle-diff` awk programs read statically. Does not establish behavior of consumers outside the repo, or of a full `--merge`, `--cycle-diff` or `board.sh html` run.

The second half carries the verdict. The first half holds.

**No consumer breaks.** On a merge entry with `Open points` and no `Why it's yours`, these all exited 0:
- `questions.sh` (Claim 30)
- `board.sh`, which listed the entry
- `board.sh answer`, which wrote `[1]`: "The cycle's reader reads it as keep"
- `dev-cycle.sh --check-answer`, which printed `keep Q-001`
- `approval-reask-scan.sh`, which ran with all counts 0 (a single entry has no re-ask to classify)

Read statically, `--cycle-diff`'s key reader emits only headings, `**Needs:**` lines, answer lines and lines already in its `mark` list (`scripts/build-loop.sh:2632-2637`), for example `/^\*\*Needs:\*\*/ { print id "\t" f "\tn\t" $0; next }` (:2636).

The grammar also marks the line optional: `- **Why it's yours:** <what only the user can decide — omit if obvious>` (`global-instructions/CLAUDE.md:247`).

**"Only instruction text and test pins" is too narrow.** Among code files, only `test/scripts/build-loop-orchestrator.bats` names either label (:474, :1768, :1796). Outside code, they also appear in:
- the owner's audience profile, which is reader-testing input. Its success test uses one: "From the question line, `If you say no`, a merge entry's `Open points` line and the table" (`docs/audiences/owner.md:138`; also :55-56, :122, :344). This branch's profile already describes the replacement.
- `docs/roadmap.md:821`
- an owner answers file, as quoted prose (`docs/human-author/answers-10-12-26.txt:20`)
- records under `docs/reviews/` and `docs/working/` (paraphrased — no quote available because the matches span dozens of files)

None of these is a script, so the no-breakage conclusion stands.

Precise version: "no script names either label; they appear in instruction text, one test file, the owner audience profile, and docs or records."

Provenance (each under `timeout 60`):
- `board.sh`, `board.sh answer r31 Q-001 "[1]"`, `dev-cycle.sh --check-answer Q-001`, `approval-reask-scan.sh SUB/r31`, all from `SUB/tree/scripts/`, the board calls with a scratch `HOME` and `BOARD_REGISTRY`; cwd `SUB/r31`; all exit 0; 2026-12-24T01:15:20Z.
- Search: `rg -uuu -n -i "s yours|say no\b|open.points" scripts hooks devcontainer-config skills -g '!*.md'`; cwd `SUB/tree`; exit 1 (no match); 2026-12-24T01:14:57Z.

**Evidence:** `global-instructions/CLAUDE.md:241-258`, `scripts/build-loop.sh:2628-2638`, `scripts/approval-reask-scan.sh:185-192`, `scripts/lib/board-collect.sh:102-108`, `scripts/lib/board-answer.sh:155-170`, `docs/audiences/owner.md:55-56`, `docs/audiences/owner.md:138`, `SUB/claim31-run.log`, `SUB/claim31.log`

---

## Escalations

- `docs/working/research-2026-12-22-merge-entry-open-points.md`, "Where the review stands": the rubric has to hold pass 3 before the ready marker, or the sentence is false (r1, r2, r3; addressee: orchestrator).

## Verdict stability

28 clusters. The reporting runs agreed on 25 and disagreed on 3 (89% agreement):

- Claim 9: r1=Mostly accurate · r2=Verified · r3=—
- Claim 15: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 20: r1=Verified · r2=Mostly accurate · r3=Verified
