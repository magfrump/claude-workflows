Commit: 57528709

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-merge-entry-open-points (branch feat/merge-entry-open-points)
**Scope:** `git diff main...HEAD` (merge base ecc696df), plus the code and docs the new text names. Run r1 of 3.
**Checked:** 2026-12-24 UTC
**Total claims checked:** 26
**Summary:** 23 verified, 1 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No claim matches a logged pattern in `docs/reviews/hallucination-patterns.md`, and there is no new fabrication to log.

**Execution provenance.** Outputs and scripts are in `S` = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-22-merge-entry-open-points/r1`. All runs were on 2026-12-24 UTC, git 2.39.5. "Worktree" is the path above. `S/copy` is a `git archive HEAD` copy, so nothing was mutated in the worktree.

| Log | Command | cwd | Exit | UTC |
|---|---|---|---|---|
| `S/scen.log` | `timeout 60 bash S/scen.sh skills/dev-cycle/SKILL.md S/scen` (takes command and filter from the skill text) | scratch repos it creates | 0 | 01:00:39 |
| `S/scen2.log`, `S/scen3.log` | the same without `--full-history` / without `--sparse` | same | not captured | about 01:03 |
| `S/tips.log`, `S/tips2.log` | `timeout 60 bash S/tips.sh` / without `--full-history` | worktree | each git call prints `rc 0` | about 01:00 / 01:03 |
| `S/mut2.log` | `bash S/mut.sh` (new bats case, six skill variants) | `S/copy` | per variant, in the log | ended 01:06:50 |
| `S/mut.log` | new and updated cases on the skill of 782b3b75 | `S/copy` | not captured; `not ok` lines in the log | 01:00:51 to 01:01:58 |
| `S/suite.log` | `timeout 500 scripts/run-tests.sh --jobs 4 test/scripts/build-loop-orchestrator.bats` | `S/copy` | 0, 76 of 76 ok | 01:03:57 to 01:05:57 |
| terminal only, not captured to a file | `timeout 60 bash S/cmp.sh 782b3b75` | worktree | not captured | about 01:02 |
| `S/last.log` | NUL filter, watch filing, no-sparse extract | mixed | 0 for the watch check | 01:03:32 |
| `S/more.log` | Q-480 path count | worktree | not captured | 01:03:56 |
| `S/counts.log` | `scripts/questions.sh counts --since 2026-01-01` | clone at 782b3b75 | 0 | 01:06:10 |

The suite could not run in the worktree: "another run-tests.sh run is in progress in this checkout" (rc 1). The 76 of 76 is from the copy of HEAD.

---

## Claim 1: "on merge entries, the `**Open points:**` line in place of `Why it's yours` (step 7 of `skills/dev-cycle/SKILL.md`)" and the success test's "a merge entry's `Open points` line"

**Location:** `docs/audiences/owner.md:55-57`, `docs/audiences/owner.md:138`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with step 7 on the line's name and what it replaces; does not establish that a reader can answer from those lines alone.

The skill says "one line `**Open points:** WHAT. You are asked because REASON.`, in place of the grammar's `**Why it's yours:**` line" (`skills/dev-cycle/SKILL.md:982-984`; excerpt ends inside the paragraph, which continues to :1026, read). The grammar line exists: "- **Why it's yours:** <what only the user can decide — omit if obvious>" (`global-instructions/CLAUDE.md:247`).

**Evidence:** `docs/audiences/owner.md:52-57`, `docs/audiences/owner.md:138-140`, `skills/dev-cycle/SKILL.md:982-1026`, `global-instructions/CLAUDE.md:247`

---

## Claim 2: F21 row, "bounded only by the cc-isolated container (...), `permissions.deny` and the hooks; the last two stop slips, and Bash can get round them; cc-isolated has no Claude Code sandbox (decision-log rows 53 and 88)"

**Location:** `docs/working/plan-build-loop-handoff.md:149`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte equality with the source row and agreement with log rows 53 and 88; does not establish the running container's firewall or installed deny rules.

A `diff` of the two `| F21 |` lines is empty (paraphrased — no quote available because the evidence is an empty diff). Row 88 says "The boundary stays as row 53 records it for cc-isolated: `permissions.deny` and the hook, with no sandbox" (`docs/decisions/log.md:111`). Row 53 says "in cc-isolated the sandbox was never there" and lists accepted spellings that get past the rules (`docs/decisions/log.md:76`). Row 53's 2026-10-07 amendment describes a sandbox, and row 88 records its rollback.

**Evidence:** `docs/working/plan-build-loop-handoff.md:149`, `docs/working/research-2026-12-22-threat-model-checks-refresh.md:188`, `docs/decisions/log.md:76`, `docs/decisions/log.md:111`

---

## Claim 3: "`research-2026-12-22-threat-model-checks-refresh.md` replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line here"

**Location:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the listed parts against the source doc's own list; does not establish that the list is complete: two clauses that repeat R2's old bound are not named.

The source gives the same list for this purpose: "(replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line)" (`docs/working/research-2026-12-22-threat-model-checks-refresh.md:213`). Its line 3 also retires "the clause of §6's "Scope" bullet" and "the R2 clause of the closing "Worth raising when filing"". The pointer's "read it first" sends the reader there.

**Evidence:** `docs/working/research-2026-12-22-threat-model-checks-refresh.md:3`, `docs/working/research-2026-12-22-threat-model-checks-refresh.md:213`

---

## Claim 4: "Nothing that runs reads the new line: `--approved` reads the heading and the answer, `--check-answer` the answer."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the absence of any reader in the repo's scripts and hooks, and `--check-answer` on three entries holding the line; does not establish a live `--approved` run on such an entry.

A repo-wide `rg` for "Open points" finds only the skill, the bats file and docs, none under `scripts/` or `hooks/` (paraphrased — no quote available because the claim covers absence of code). The new case asserts `"$output" == "keep Q-120"*` for each specimen, and it passes.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1790-1799`, `S/suite.log`

---

## Claim 5: "`--full-history` stays although removing it changed no output on git 2.39.5"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 17 scratch scenarios and the 8 real-tip runs; does not establish other git versions or every history shape.

`S/tips2.log` is identical to `S/tips.log`. The scratch output differs only in commit hashes, once the hashes are masked. The new bats case still passes without the flag (rc 0), so the test does not pin it, which fits the doc's account.

**Evidence:** `S/tips2.log`, `S/scen2.log`, `S/last.log`, `S/mut2.log`

---

## Claim 6: "Departures from the draft" is complete ("Every rule of the draft holds, or its loss is named below")

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:59-80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a clause-by-clause comparison of the draft paragraph and its four outside clauses with the skill at HEAD; does not establish that each departure is a good choice.

I found no lost rule that is unnamed. The cut or changed ones are each listed:
- the four commands and the ancestor check;
- the `none` sentence and the empty-marker words;
- the five Status words;
- "never one the marker or the branch reports as settled";
- the condition on the step 10 [3] clause.

"The other two are as drafted" holds for ", the `**Open points:**` line (below)" (`skills/dev-cycle/SKILL.md:935`) and "with their open points and anything not checked, if any" (`:1566`). Two harmless additions are not itemized: the `git -C WT show 'TIP:PATH'` read command, and naming an earlier approval by its Q-ID where the draft said "quoted here". The second follows from the listed "in the cycle's own words".

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:203-265`, `skills/dev-cycle/SKILL.md:935-939`, `skills/dev-cycle/SKILL.md:982-1026`, `skills/dev-cycle/SKILL.md:1505-1508`, `skills/dev-cycle/SKILL.md:1565-1566`

---

## Claim 7: "A commit after the stamp that edits only `docs/working/` or `docs/reviews/`, another brief included, is not listed (the loop prompt forbids that edit)."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:75`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the "not listed" behavior (executed) and which edits the prompt forbids; does not establish what loops do in practice.

"Not listed" is right: the records-only scenario prints two bare hashes and no `diff --git` line. The parenthesis is right for another brief only. The prompt says "Never write the questions files, docs/working/watching.md, the roadmap, docs/dev-cycle.md or any other brief" (`scripts/build-loop.sh`, `loop_prompt`'s last paragraph; whole function read). It does not forbid other edits under those directories, and loops must write their research doc and reviews there. Precise version: "(the loop prompt forbids editing another brief)".

**Evidence:** `scripts/build-loop.sh:2440-2500`, `S/scen.log`

---

## Claim 8a: the tip table's STAMP and Printed columns, and "nothing without `--sparse`" for d6395450

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:82-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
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

---

## Claim 8b: "6f47bd1b (Q-501, not merged)" and "f1ff9b7e (Q-500, not merged)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the merge state of both tips at ecc696df, which this branch contains; does not affect the figures in those rows.

Both were unmerged at 782b3b75 and are merged at ecc696df. The merges are f54d2405 "Merge branch 'feat/cc-mod-check' (build-loop approved merge)" and 2105ca8b "Merge branch 'fix/override-log-silent-skips' (build-loop approved merge)", both 2026-12-23. The consequence is practical: a reader who re-runs these rows against `refs/heads/main`, as "not merged" implies, gets nothing and needs `MERGE^1`. The two `git merge-base --is-ancestor` and `git log --first-parent --merges` checks ran in the worktree at about 01:02 and 01:06 UTC; their output was not saved to a file.

**Evidence:** `docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`, commits f54d2405 and 2105ca8b

---

## Claim 9: "Of the 80 newest build-loop merges, 68 have a rubric with a usable stamp. On all 68 (main at 782b3b75), the draft's commit and merge commands and the new one named the same commits; 30 had at least one."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the current command (with `--sparse`) against the draft's first-parent commands on that sample; does not establish the draft's separate side-branch check, which the doc says rests on a scratch repo.

My own comparison printed `n=80 usable=68 same=68 atleastone=30 biggest=98723`. That output was not saved to a file; the script is `S/cmp.sh`. The largest patch output is now 98,723 bytes. The doc's 98,678 (`:69`) predates `--sparse`, and the difference has no effect on the reason given. The "78 files outside `docs/` on Q-480" (`:41`) also reproduces as 78.

**Evidence:** `S/cmp.sh`, `S/more.log`

---

## Claim 10: "With the skill of 782b3b75, the new case fails at "no single Open points paragraph", and the two updated cases fail at their changed phrase. With `--sparse`, `--remerge-diff` or `--not refs/heads/main` taken out of the command, the new case fails on the hashes."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers those four mutations run in a copy; does not establish that every phrase in the paragraph is pinned.

The base passes (rc 0), and each of the three flag removals gives rc 1. On the old skill:
- the new case prints "no single Open points paragraph";
- the step 10 case prints "missing: whose answer carries a note for the loop or is a merge entry's [3] ...";
- the step 7 case prints "missing: the `**How it was reviewed:**` line (below), the `**Open points:**` line (below), and a note on each path".

**Evidence:** `S/mut.log`, `S/mut2.log`

---

## Claim 11: "gains 47 lines and 4,146 bytes (52 lines added, 5 removed; 129,448 to 133,594 bytes). The paragraph is 45 lines and 3,924 bytes of that, against the draft's 46 and 3,925."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:100`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `wc` and `--numstat` figures at ecc696df and HEAD, and the "42 lines, 3,565 bytes before review" figure at cbab1902; does not establish token cost.

`git diff --numstat` gives `52 5`, and `wc -c` gives 129448 and 133594. The paragraph with its trailing blank line is 46 lines and 3,925 bytes, so 45 and 3,924 without it. The draft is 46 and 3,925 with no blank line. At cbab1902 the paragraph is 43 and 3,566 with the blank, so 42 and 3,565. These `wc` runs were in the worktree at about 01:00 to 01:02 UTC, exit 0, output not saved to a file.

**Evidence:** `skills/dev-cycle/SKILL.md:982-1026`, `docs/working/research-2026-12-22-single-live-option-entries.md:209-256`

---

## Claim 12a: "Pass 1 ... finished, and its fixes are in. Pass 2 (full branch at 7c56d451) did not finish: two of its three fact-check runs reported, the third hung and was stopped ..., and no critic ran. Its one behavioural defect, the missing `--sparse`, is fixed and tested."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the rubric, the handoff commit and the committed r1 and r3 reports; does not establish the "32 minutes", which no other record gives (the rubric says "30-minute limit").

The rubric says "Two of three fact-check runs reported ... the second hung and was stopped at the build loop's 30-minute limit ... and no critic ran" (`docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:10`). The fix is executed under Claims 10 and 16.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:1-18`, commit 97b402c0

---

## Claim 12b: "The second dispatch merged main in and ran pass 3, the confirming one; the rubric (...) holds its result."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:104`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rubric at 57528709; does not establish what the rubric will hold once this pass is recorded.

The merge of main is real (6ba26b0a). The sentence is written ahead of the event: at HEAD the rubric still reads `Commit: cbab1902`, `Fact-check runs: 1, 2` and "**Status: 🟡 INCOMPLETE**: pass 2 of at most 3 did not finish". It becomes true only when pass 3's result is committed to that file. If that does not happen, the sentence is wrong.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:1-6`

---

## Claim 13: the ready-to-file watch, and "149 of 153 answers were [1] at 782b3b75"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:115-131`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the watch's grammar and the count; does not establish that a later digest will read the watch.

`questions.sh counts` at 782b3b75 prints `| merge | 155 | 153 | 149 | 0 | 8 |` (opened, answered, first option). With an ID and date filled in and the block placed in `docs/working/watching.md` in the copy, `questions.sh index` then `check` print "structure valid, indexes current".

**Evidence:** `S/counts.log`, `S/last.log`

---

## Claim 14: "self-merge's floor would have refused (rows 680, 683; being an enforcement file alone does not put a path there)"

**Location:** `skills/dev-cycle/SKILL.md:936-939`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `floor` function's branches; does not establish the owner's separate `Self-merge never:` globs.

`floor` has no enforcement-file branch. It tests `truthrule`, `GATE_CODE`, working and review files, `truthwalk`, and paths below an instruction file's name, then ends `return 1` (`scripts/lib/dev-cycle-read.sh:1091-1108`, whole function read).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1091-1108`, `scripts/lib/dev-cycle-read.sh:1064`

---

## Claim 15: "a `rubric` line reads `open` or `stale`, or `unread` for a fault in the file, or counts paths outside `docs/` with no rubric", with the docs-only `none` and "an `unread` line naming a failed read"

**Location:** `skills/dev-cycle/SKILL.md:988-990`, `skills/dev-cycle/SKILL.md:998-999`, `skills/dev-cycle/SKILL.md:1008-1009`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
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

---

## Claim 16: "commits no review pass read ... `git -C WT ... log ... --full-history --sparse --remerge-diff ...` ... `grep -aE ...`: each hash followed by a `diff --git` line is one (under a merge, a file resolved by hand)"

**Location:** `skills/dev-cycle/SKILL.md:991-996`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the command and filter as written, on 17 scratch scenarios and the real tips; does not establish a stamp that is valid but wrong, commits only under the two record directories, other git versions, or a `master` repo (not run).

In every scenario the hashes with a `diff --git` line were exactly the expected unread code commits:

| Scenario | Listed |
|---|---|
| Kept ours or kept theirs, main unmoved and moved on | the merge and the branch's commit |
| Hand-edited conflict, main moved on | the merge and the branch's commit |
| `-s ours` merge, main moved on | the merge |
| Clean merge | only the branch's commit; the merge is a bare hash |
| Clean merge with an extra edit | the merge |
| Side branch, cut after or before the stamp; octopus | each side commit |
| Records-only commits; conflict only in a record; empty commit | none |
| Commit touching both `docs/working/` and code | listed, counting the code file only |
| Other `docs/` path, binary or NUL patch, mode, rename, delete, empty file | each listed |

Two notes:
- The count line sits between the hash and its `diff --git` line, so "followed by" is not "immediately followed by".
- `-a` is needed: on the patch with NUL bytes, the filter prints 0 lines without it and 13 with it.

Without `--sparse`, the kept-ours merge drops out once main moves on.

**Evidence:** `S/scen.log`, `S/scen3.log`, `S/tips.log`, `S/last.log`

---

## Claim 17: "a `--marker` skip", "One that an owner answer the Rules name asks for or settles", "WHERE its Q-ID and option, if any, and PATH:LINE"

**Location:** `skills/dev-cycle/SKILL.md:1008-1012`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each term resolves to a definition in the same skill that fits; does not establish the behavior of `--marker` itself.

Step 7's ready bullet runs `--marker BRIEF` and says "A skip is recorded, and the merge goes ahead", so a merge entry can exist beside a skip. The Rules name the answers: "one on the default branch, in a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record naming the owner's call, never a loop's branch or marker". A decision record has no Q-ID, which "if any" allows for.

**Evidence:** `skills/dev-cycle/SKILL.md:20-158`, `skills/dev-cycle/SKILL.md:943-959`

---

## Claim 18: "The [3] row says what a bare [3] asks for ... When the brief has used its last dispatch, the line says that [3] and [4] start no new loop run."

**Location:** `skills/dev-cycle/SKILL.md:1015-1017`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with steps 7 and 10 on [3], [4] and the cap; does not establish what happens to a brief after a capped answer beyond the `capped-` entry.

Step 7 says "`done` re-dispatches it, naming the ID" and that on an entry offering [4] an `unrecognized` answer "re-dispatches as `done`" (`skills/dev-cycle/SKILL.md:1107-1112`). Step 10 says "A brief `--status` read with DISPATCHED 4 (the cap, D1) or more is never dispatched again" (`:1518`), and the code has `DISPATCH_CAP=4` (`scripts/build-loop.sh:2206`).

**Evidence:** `skills/dev-cycle/SKILL.md:1101-1120`, `skills/dev-cycle/SKILL.md:1518-1521`, `scripts/build-loop.sh:2206`

---

## Claim 19: the REASON list: `deny` lines, `merge-gate-` heading, `Build-loop policy:`, "the reason on the `8.` line (for a failed check's fix brief, the `10.` line) of the record that wrote the brief"

**Location:** `skills/dev-cycle/SKILL.md:1018-1025`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each named source exists and carries what is claimed; does not establish how often each reason applies.

- `deny` lines: `rows+=("deny $a ${ss[$i]} $shown: $DENY")` (`scripts/build-loop.sh:1957`). Step 7 sends a self-merge refusal with "`deny` lines following" to a merge entry.
- `merge-gate-STEM-SHA12` and `GATE_CODE` are defined in step 7's review bullet.
- `Build-loop policy: self-merge` is the setting's form (`docs/dev-cycle.md:7`), and step 10 handles `policy review unset: WHY`.
- `8.` line: step 8 says "the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`".
- `10.` line: step 10 says "its path and any review reason go on the `10.` line, as the `8.` line stays as it landed" (`skills/dev-cycle/SKILL.md:1543`).

**Evidence:** `skills/dev-cycle/SKILL.md:1126-1191`, `skills/dev-cycle/SKILL.md:1532-1561`, `scripts/build-loop.sh:1957`, `docs/dev-cycle.md:7`

---

## Claim 20: step 10, "its merge entry's included, whose answer carries a note for the loop or is a merge entry's [3], or that offered [4] ... a bare [3] asks for what its row says"

**Location:** `skills/dev-cycle/SKILL.md:1505-1508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with step 7 for owner answers given as [3], and the final-message clause at :1565-1566; does not establish the auto send-back line, which is separate and unchanged.

Every [3] on a merge entry now reaches the loop by ID, matching step 7's "`done` re-dispatches it, naming the ID". "What its row says" is backed by the paragraph's rule that the [3] row always states what a bare [3] asks for, or that it needs a note. The final message reads "(merge entries marked, with their open points and anything not checked, if any; several open ones also as one block".

**Evidence:** `skills/dev-cycle/SKILL.md:1101-1120`, `skills/dev-cycle/SKILL.md:1500-1517`, `skills/dev-cycle/SKILL.md:1565-1567`

---

## Claim 21: the new case's title and comments ("its git command and filter find what no pass read"; "without --sparse git then skips the kept merge"; "Every hash above a "diff --git" line, and no other")

**Location:** `test/scripts/build-loop-orchestrator.bats:1760-1822`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one fixture (record commit, code commit, kept-ours merge, side-branch merge, main moved on) and the flags `--sparse`, `--remerge-diff` and `--not`; does not establish kept-theirs, hand-edited or NUL cases, or a need for `--full-history`, none of which it tests.

The case takes both strings from the skill text with `grep -oE`, so it runs the skill's own command. It passes at HEAD and fails under each of the three flag mutations (`S/mut2.log`). Without `--sparse` it reports the kept merge missing: "want side ddedbb5, code 8529d97, kept 790de75; got: 8529d97 ddedbb5". Changing `-aE` to `-E` also fails, but because the filter's text is no longer found, not because of a NUL fixture.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1760-1822`, `S/mut.log`, `S/mut2.log`, `S/suite.log`

---

## Claim 22: commit 95abf87e, "Without it git skips a merge that kept the branch's own side once main has moved past the merged commit ... Two fact-check runs of review pass 2 found it. The test now moves main on and fails without the flag. The filter reads a patch with a NUL byte as text."

**Location:** commit 95abf87e (message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message's behavioral and review-history statements; does not establish why the third run hung.

In the no-sparse run, "kept ours, main moved" loses the merge. Both committed reports describe the defect (r1: "The draft's `--sparse` caught this case"; r3: "The skill's git command dropped the draft's `--sparse`"). The rubric at that commit says "no finished pass has read the fixes", which matches the Notes line. The correction of cbab1902 is apt: that message says "the paragraph keeps every rule of the design doc's draft".

**Evidence:** `S/scen3.log`, `S/mut2.log`, `S/last.log`, `docs/reviews/code-fact-check-report-r1-2026-12-22-merge-entry-open-points.md:14`, `docs/reviews/code-fact-check-report-r3-2026-12-22-merge-entry-open-points.md:10`

---

## Claim 23: commit 57528709, "Main now writes a failed health check's fix brief in step 10 and puts its review reason on the 10. line, so the Open points reasons name that line too." / "the test pins it"

**Location:** commit 57528709 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers step 10's text at HEAD and the pinned phrase; does not establish that the image's copy of the skill has it yet.

Step 10 says "gets a fix brief now (...; its path and any review reason go on the `10.` line ...)" (`skills/dev-cycle/SKILL.md:1541-1544`; excerpt ends inside the paragraph, which continues to :1561, read). The bats case pins "(for a failed check's fix brief, the `10.` line) of the record that wrote the brief" and passes.

**Evidence:** `skills/dev-cycle/SKILL.md:1532-1561`, `skills/dev-cycle/SKILL.md:1021-1023`, `S/suite.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 8b** (`docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`): Q-501 and Q-500 are marked "not merged", but both tips are merged at ecc696df, which this branch contains (f54d2405, 2105ca8b). Drop the words or say "not merged when first run".

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-22-merge-entry-open-points.md:75`): the loop prompt forbids editing another brief, not every edit under `docs/working/` or `docs/reviews/`. Say "forbids editing another brief".

### Unverifiable
- **Claim 12b** (`docs/working/research-2026-12-22-merge-entry-open-points.md:104`): "the rubric holds its result" is written ahead of pass 3. It needs the rubric updated and committed (at HEAD it still shows pass 2, INCOMPLETE, `Commit: cbab1902`).

## Goal-Alignment Note

- **Success criterion:** a code-fact-check report on the claims in the branch's diff, structured per the code-fact-check skill, returned as your final message.
- **Answered:** all seven listed areas. The git command and filter list every unread code commit and no other in all 17 scratch scenarios and on the real tips. The new case fails without `--sparse` and without `--not refs/heads/main`. The size figures, F21 row, log rows, departures list and both commit messages hold. No Incorrect verdict; the two small doc fixes are both in the research doc.
- **Out of scope:** quality of the paragraph as instruction text, the two findings already declined, and main's own changes.
- **Escalate:** the rubric must record pass 3 before the branch is marked ready, or Claim 12b's sentence is false.
- **Decisions I made:**
  - I ran the orchestrator suite in a scratch copy of HEAD, because another run held the worktree's lock.
  - I ran the command against `MERGE^1` for merged tips, as the research doc says to.
  - I treated the pointer line's two unnamed clauses as residue, not a defect, since it copies its source's own list.
  - A few exit codes and two outputs were not captured to files. The provenance table and the claims say which.
