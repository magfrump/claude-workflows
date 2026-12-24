Commit: 57528709

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-merge-entry-open-points (feat/merge-entry-open-points)
**Scope:** `git diff main...HEAD` (merge base ecc696df), plus the messages of 95abf87e and 57528709
**Checked:** 2026-12-24 UTC (run 2 of 3)
**Total claims checked:** 24
**Summary:** 21 verified, 1 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

Conventions:
- `S` = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-22-merge-entry-open-points/r2`. It holds the scripts and captured outputs.
- `WT` = the worktree above. Times are UTC, 2026-12-24. Git is 2.39.5.
- Nothing in the worktree was changed, and no process is left running.
- `docs/reviews/hallucination-patterns.md` exists, but I read only its first lines, so claims were not compared with every logged pattern.

---

## Claim 1: "on merge entries, the `**Open points:**` line in place of `Why it's yours` (step 7 of `skills/dev-cycle/SKILL.md`)"; "From the question line, `If you say no`, a merge entry's `Open points` line and the table alone"

**Location:** `docs/audiences/owner.md:54-57`, `docs/audiences/owner.md:138-140`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the skill text and the Changes note; does not establish that an owner can answer from those lines alone.
**Legibility-target:** for-orchestrator-synthesis

The skill says "in place of the grammar's `**Why it's yours:**` line" (`skills/dev-cycle/SKILL.md:983-984`). The grammar has that line: "- **Why it's yours:** <what only the user can decide" (`global-instructions/CLAUDE.md:247`). The Changes note names the two edited places, register and success test, correctly.

**Evidence:** `docs/audiences/owner.md:54-57`, `skills/dev-cycle/SKILL.md:982-984`, `global-instructions/CLAUDE.md:247`

---

## Claim 2: F21 row: "bounded only by the cc-isolated container (...), `permissions.deny` and the hooks; ... cc-isolated has no Claude Code sandbox (decision-log rows 53 and 88)"

**Location:** `docs/working/plan-build-loop-handoff.md:149`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte equality with the source row and what log rows 53 and 88 say; does not establish the container's live mounts or egress list.
**Legibility-target:** for-orchestrator-synthesis

- A `diff` of the row against "For the dev cycle" 1 in the refresh doc is empty.
- Row 88: "cc-isolated keeps no Claude Code Bash sandbox" and "The boundary stays as row 53 records it for cc-isolated: `permissions.deny` and the hook" (`docs/decisions/log.md:111`).
- Row 53's amendment says "in cc-isolated the sandbox was never there" (`docs/decisions/log.md:76`).

**Evidence:** `docs/working/research-2026-12-22-threat-model-checks-refresh.md:185-191`, `docs/decisions/log.md:76`, `docs/decisions/log.md:111`

---

## Claim 3: "`...threat-model-checks-refresh.md` replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line here"

**Location:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of replaced parts and the line's place under Status; does not list the two small R2 clauses (§6 "Scope", "Worth raising when filing") that the refresh doc says also go.
**Legibility-target:** for-orchestrator-synthesis

The refresh doc's own template reads "(replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line)", which matches item for item.

**Evidence:** `docs/working/research-2026-12-22-threat-model-checks-refresh.md:3`, the same doc's "For the dev cycle" 3

---

## Claim 4: "the Q-487 merge (6977b1a4) changed the skill. It touched none of the sentences this unit edits"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md` ("What exists", last bullet)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hunks of 6977b1a4 in the skill; does not cover the later merge of main at ecc696df (see claim 17).
**Legibility-target:** for-orchestrator-synthesis

The merge changes the image-check paths, section 7c, the GATE_CODE regex line and the record template (paraphrased — no quote available because the evidence is nine separate diff hunks). None is in a sentence this branch edits. The nearest is the regex line inside the "ready, review" bullet.

**Evidence:** `git diff 6977b1a4^1 6977b1a4 -- skills/dev-cycle/SKILL.md`

---

## Claim 5: "Every rule of the draft holds, or its loss is named below" (the departures list)

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:59-79`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a clause-by-clause comparison of the draft with the skill paragraph and the four outside clauses; does not claim that each pure rewording is listed.
**Legibility-target:** for-orchestrator-synthesis

I found no draft rule that is lost and unnamed. The changed ones are all listed:
- the four commands and the ancestor check;
- the `none` sentence;
- the five Status words;
- the empty-marker words;
- "never one the marker or the branch reports as settled";
- "A commit is named once";
- the enforcement-file clause.

Rewordings that are not listed, with no change of rule: "code no review pass read" is now "commits no review pass read"; "starts no new pass" is now "start no new loop run"; "where a quoted reason" is now "where a stated reason".

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:205-263`, `skills/dev-cycle/SKILL.md:982-1026`

---

## Claim 6: "A commit after the stamp that edits only `docs/working/` or `docs/reviews/`, another brief included, is not listed (the loop prompt forbids that edit)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command's silence on such commits and the prompt's ban on editing another brief; "forbids that edit" is true only of the other-brief case, since a loop may edit its own research doc and reviews.
**Legibility-target:** for-orchestrator-synthesis

In the scratch repo the "records-only" and "side docs only" commits print a hash with no `diff --git` line, so they are not listed. The prompt says "Never write the questions files, docs/working/watching.md, the roadmap, docs/dev-cycle.md or any other brief." (`scripts/build-loop.sh`, in `loop_prompt`, from about line 2470).

Provenance: `timeout 60 bash scratch.bash S`, cwd `S`, git command rc=0, 01:00:43.

**Evidence:** `S/scratch.out`, `scripts/build-loop.sh:2470-2495`

---

## Claim 7a: The tip table's STAMPs and printed results, and "The first five rows and the last were run again with the command and filter the skill now has, with the same result"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:82-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all seven rows, run with the command and filter extracted from the skill; does not establish that the author's rerun happened, only that it reproduces.
**Legibility-target:** for-orchestrator-synthesis

Every STAMP is an ancestor of its tip. The results:

| Tip | Listed |
|---|---|
| 8386920a | 6cfd5a3d, 27 and 15 |
| b6bbb898 | 8e60e6c2, 9 and 2 |
| 6f47bd1b | 4365118b, 19 and 14 |
| f1ff9b7e | b74eb930, 7 and 5 |
| e3316992 | nothing |
| ab6ef295^2 | nothing; with its research doc alone, 64d62b3d, 49 and 39 |
| d6395450 | itself, one file; nothing without `--sparse` |

I used `MERGE^1` as main for the first six rows and `dfc78e9ab^1` for the last.

Provenance: `timeout 60 bash S/tips.bash S WT`, cwd `WT`, each git call rc=0, 01:01:08.

**Evidence:** `S/tips.out`

---

## Claim 7b: "6f47bd1b (Q-501, not merged)", "f1ff9b7e (Q-500, not merged)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the two tips are on main at ecc696df; does not affect the listed results.
**Legibility-target:** for-author

Both are ancestors of ecc696df, the main commit this branch merged in. They were merged by f54d2405 and 2105ca8b. Neither was on main at 782b3b75, so the note was true when written. It matters slightly: a reader who reruns those rows against `refs/heads/main`, as "not merged" implies, now gets nothing. Precise version: "not merged when run", or use `MERGE^1`. (Paraphrased — no quote available because the evidence is `git merge-base --is-ancestor` exit codes.)

**Evidence:** `docs/working/research-2026-12-22-merge-entry-open-points.md:82-89`, commits f54d2405 and 2105ca8b

---

## Claim 8: "Of the 80 newest build-loop merges, 68 have a rubric with a usable stamp. On all 68 (main at 782b3b75), the draft's ... and the new one named the same commits; 30 had at least one. So none of them holds an unread side branch"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and equality on those merges, with my own rubric picker; does not establish equality on side-branch histories, which the doc itself says.
**Legibility-target:** for-orchestrator-synthesis

An independent rerun, with the skill's command against the draft's commit and merge commands, printed: `merges=80 usable=68 differ=0 some=30 side-branches=0`.

Provenance: `timeout 60 bash S/cmp80b.bash S WT 782b3b75`, cwd `WT`, 01:05:56. The exit code shown was that of the closing `tee` (0); the script reached its last line.

**Evidence:** `S/cmp80b.out`

---

## Claim 9: "The test fails on the old text ... With `--sparse`, `--remerge-diff` or `--not refs/heads/main` taken out of the command, the new case fails on the hashes"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old skill text and five mutations in a scratch copy; does not establish that every phrase or flag of the paragraph is pinned.
**Legibility-target:** for-orchestrator-synthesis

- **Old skill (782b3b75):** the new case fails with "no single Open points paragraph", and the two updated cases fail at their changed phrases. Three other cases fail too, because they test main's later health-check change.
- **No `--sparse`:** fails, "want side, code, kept; got" only the code commit's hash on the first line.
- **No `--not refs/heads/main`** and **no `--remerge-diff`:** each fails on the hashes.
- **Filter without `-a`:** the case still fails, but only on its search for the filter text. `-a`'s behaviour is not exercised by the fixture.
- **No `--full-history`:** the case passes, which agrees with the doc's statement that removing it changed no output.

Provenance: `timeout 110 bash S/mut.bash S`, cwd `S/tree`, bats rc 0/1/1/1/1/0, 01:04:31. `timeout 58 bats --jobs 4 --filter 'SKILL.md' test/scripts/build-loop-orchestrator.bats` with the old skill, cwd `S/tree`, rc=1, 01:05:31.

**Evidence:** `S/mut.0.out` to `S/mut.5.out`, `S/old.out`

---

## Claim 10: "gains 47 lines and 4,146 bytes (52 lines added, 5 removed; 129,448 to 133,594 bytes). The paragraph is 45 lines and 3,924 bytes of that, against the draft's 46 and 3,925"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:100`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all the figures here, and "42 lines, 3,565 bytes before review, 45 and 3,924 after" in the options table; does not cover token cost.
**Legibility-target:** for-orchestrator-synthesis

`wc` gives 1540 lines and 129448 bytes at ecc696df, and 1587 and 133594 at HEAD. Numstat is 52 and 5. The paragraph is 45 and 3924, the draft 46 and 3925, and the paragraph at cbab1902 42 and 3565. (Paraphrased — no quote available because the evidence is `wc` and numstat output.)

**Evidence:** `skills/dev-cycle/SKILL.md:982-1026`, `docs/working/research-2026-12-22-single-live-option-entries.md:209-256`

---

## Claim 11a: "Pass 1 of at most 3 finished ... Pass 2 (full branch at 7c56d451) did not finish: two of its three fact-check runs reported ... no critic ran. Its one behavioural defect, the missing `--sparse`, is fixed and tested"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the rubric, the handoff commit 97b402c0 and the test; does not establish the "32 minutes", for which I found no record.
**Legibility-target:** for-orchestrator-synthesis

The rubric says: "Pass 2 (7c56d451, full branch, meant as the final one) did not finish. Two of three fact-check runs reported" and "no critic ran". The fix is verified in claims 9 and 14.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:1-12`, commit 97b402c0

---

## Claim 11b: "The second dispatch merged main in and ran pass 3, the confirming one; the rubric (...) holds its result"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:104`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the state at 57528709 only; the sentence is written ahead of the event it reports (this pass).
**Legibility-target:** for-orchestrator-synthesis

At HEAD the rubric does not hold a pass 3 result. It opens "Commit: cbab1902" and "Fact-check runs: 1, 2", with "Status: 🟡 INCOMPLETE". The sentence becomes true only when the rubric is updated and committed with this pass's result. Check it before the ready marker.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:1-6`

---

## Claim 12: "149 of 153 answers were [1] at 782b3b75"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count by `questions.sh counts` over both questions files at that commit; does not cover later answers.
**Legibility-target:** for-orchestrator-synthesis

The script prints `| merge | 155 | 153 | 149 |` (opened, answered, first option).

Provenance: `timeout 60 bash WT/scripts/questions.sh counts --since 2026-01-01`, cwd `S/cnt` (the two files at 782b3b75), rc=0, 01:06:21.

**Evidence:** `S/counts.out`

---

## Claim 13: "(rows 680, 683; being an enforcement file alone does not put a path there)"

**Location:** `skills/dev-cycle/SKILL.md:936-938`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `floor` function on five paths; does not cover a repo whose `Self-merge never:` line names such files.
**Legibility-target:** for-orchestrator-synthesis

`floor` returns 1 (not refused) for `devcontainer-config/init-firewall.sh`, `hooks/live-verify-gate.sh` and `hooks/wiring.json`. It returns 0 for `scripts/build-loop.sh` (`gate`) and `skills/dev-cycle/SKILL.md` (`instr`). It has no arm for enforcement files. (Paraphrased — no quote available because the claim covers the absence of code.)

Provenance: `timeout 60 bash S/floor.bash WT`, cwd `WT`, 01:06:34. Per-path codes are in the output.

**Evidence:** `S/floor.out`, `scripts/lib/dev-cycle-read.sh:1091-1108`

---

## Claim 14: "each hash followed by a `diff --git` line is one (under a merge, a file resolved by hand)"; and "a git call that failed or warned ... reads "not checked: WHY""

**Location:** `skills/dev-cycle/SKILL.md:991-996`, `skills/dev-cycle/SKILL.md:1008-1009`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact command and filter on two scratch repos and the seven real tips; does not cover user git config such as `diff.submodule=log`, or other git versions.
**Legibility-target:** for-author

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

---

## Claim 15: The gate terms: a `rubric` line that "reads `open` or `stale`, or `unread` for a fault in the file, or counts paths outside `docs/` with no rubric", "the docs-only `none`", "an `unread` line naming a failed read", "its `deny` lines", "a `--marker` skip"

**Location:** `skills/dev-cycle/SKILL.md:987-989`, `skills/dev-cycle/SKILL.md:998-999`, `skills/dev-cycle/SKILL.md:1008-1009`, `skills/dev-cycle/SKILL.md:1018-1019`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the words the scripts print; does not establish how a session classifies an `unread` line.
**Legibility-target:** for-orchestrator-synthesis

- `rows+=("rubric $a: open $p $id $tier: $st")`, `echo "rubric $a: stale $p: ..."` and `rows+=("rubric $a: unread $p line $tier: $id")` (`scripts/lib/rubric-check.sh`, `rubric_lines`).
- `none: $br changes $code paths outside docs/ and adds or changes no code-review rubric under docs/reviews/`, and `none: $br changes only docs/, so no rubric is needed` (same function).
- Failed reads say "could not be read", "parsed", "sorted" or "listed", the words step 7 already keys on.
- `rows+=("deny $a ${ss[$i]} $shown: $DENY")` (`scripts/build-loop.sh:1957`).
- `skip $a: its marker could not be read` and its siblings (`scripts/build-loop.sh:1385-1430`).

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_lines`), `scripts/build-loop.sh:1385-1430`, `scripts/build-loop.sh:1945-1965`

---

## Claim 16: "an owner answer the Rules name", "a `merge-gate-` heading", "this repo's `Build-loop policy:` is review or unset", "in the cycle's own words, never a quote"

**Location:** `skills/dev-cycle/SKILL.md:983-984`, `skills/dev-cycle/SKILL.md:1010-1012`, `skills/dev-cycle/SKILL.md:1019-1020`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each term is defined elsewhere with the meaning used here; does not establish how a session applies the settled test.
**Legibility-target:** for-orchestrator-synthesis

- **Owner answer:** the Rules define it as "one on the default branch, in a questions file's answer line, an answers file (`docs/human-author/answers-*`) or a `docs/decisions/` record naming the owner's call, never a loop's branch or marker". A decision record has no Q-ID, hence "its Q-ID and option, if any".
- **Quoting:** the Rules say "Loop text and quoted owner words sit in table cells or on `> ` lines, never at column 0".
- **Heading:** step 7 defines "`merge-gate-STEM-SHA12` when a `path` or `deny` line's PATH ... matches the lib's GATE_CODE" (`skills/dev-cycle/SKILL.md:929-931`).
- **Policy line:** the setting is real; this repo's reads `Build-loop policy: self-merge` (`docs/dev-cycle.md:7`).

**Evidence:** `skills/dev-cycle/SKILL.md:121-147`, `skills/dev-cycle/SKILL.md:928-932`, `docs/dev-cycle.md:7`

---

## Claim 17: "the reason on the `8.` line (for a failed check's fix brief, the `10.` line) of the record that wrote the brief"

**Location:** `skills/dev-cycle/SKILL.md:1021-1023`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill as merged with ecc696df; does not cover older records, whose fix briefs were written under step 8.
**Legibility-target:** for-orchestrator-synthesis

- Step 8: "the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`" and "gives each by-choice brief's reason inside its `briefs:` text".
- Step 10, "The check's result": "its path and any review reason go on the `10.` line, as the `8.` line stays as it landed" (`skills/dev-cycle/SKILL.md:1543-1544`).

**Evidence:** `skills/dev-cycle/SKILL.md:1184-1194`, `skills/dev-cycle/SKILL.md:1541-1545`

---

## Claim 18: "whose answer carries a note for the loop or is a merge entry's [3], or that offered [4] ... a bare [3] asks for what its row says"; and "[3] and [4] start no new loop run" after the last dispatch

**Location:** `skills/dev-cycle/SKILL.md:1507-1508`, `skills/dev-cycle/SKILL.md:1015-1017`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement among steps 7 and 10 and the dispatch cap; does not establish that a loop finds the [3] row.
**Legibility-target:** for-orchestrator-synthesis

- Step 7: "`done` re-dispatches it, naming the ID". An answer of `[3]`, `3` or `done` reads as `done`, so every [3] gets a `redispatch` item, and step 10 now names it.
- For [4], step 7 says an `unrecognized` answer on an entry offering [4] "re-dispatches as `done`". The clause keeps that.
- Step 10: "A brief `--status` read with DISPATCHED 4 (the cap, D1) or more is never dispatched again", with `DISPATCH_CAP=4` (`scripts/build-loop.sh:2206`). This supports the last-dispatch sentence.

**Evidence:** `skills/dev-cycle/SKILL.md:1077-1130`, `skills/dev-cycle/SKILL.md:1503-1522`, `scripts/build-loop.sh:2206`

---

## Claim 19: "(merge entries marked, with their open points and anything not checked, if any; several open ones ...)"

**Location:** `skills/dev-cycle/SKILL.md:1565-1567`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the clause's match with the draft and with step 7's terms; does not establish what final messages will say.
**Legibility-target:** for-orchestrator-synthesis

The words equal the draft's: "(merge entries marked, with their open points and anything not checked, if any; …". "Not checked" is the form step 7 defines, and the rest of the sentence is unchanged.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:258-263`, `skills/dev-cycle/SKILL.md:1565-1567`

---

## Claim 20: The new test case's title and comments ("over a branch whose reviewed commit is followed by a records-only commit, a code commit, a merge of main that kept the branch's side of a conflict, and a merge of a side branch"; "without --sparse git then skips the kept merge"; "Every hash above a "diff --git" line, and no other"; "An entry holding one answers as before")

**Location:** `test/scripts/build-loop-orchestrator.bats:1759-1821`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole case and the suite at HEAD; the fixture does not exercise `-a`, a kept-theirs or hand-edited merge, the document rule or STAMP validation, and the pinned prose is matched as text only.
**Legibility-target:** for-orchestrator-synthesis

The fixture builds the history the comment describes and takes both the command and the filter from the skill. The `--sparse` comment is confirmed by mutation (claim 9). Each specimen entry prints `keep Q-120`. The suite is green, 76 of 76.

Provenance: `timeout 500 scripts/run-tests.sh --jobs 4 test/scripts/build-loop-orchestrator.bats`, cwd `WT`, rc=0, 01:03:18.

**Evidence:** `S/suite.out`, `S/mut.1.out`

---

## Claim 21: Commit 95abf87e: "Without it git skips a merge that kept the branch's own side once main has moved past the merged commit ... The test now moves main on and fails without the flag. The filter reads a patch with a NUL byte as text. This corrects cbab1902's "keeps every rule"... no review pass has read this change; the rubric says so"

**Location:** commit 95abf87e (message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every statement of fact in the message; "two fact-check runs found it" rests on rubric row R1, not on the runs themselves.
**Legibility-target:** for-orchestrator-synthesis

- **Skipped merge:** without `--sparse`, the scratch repo loses only the kept-ours merge, and d6395450 prints nothing.
- **NUL byte:** confirmed with a late NUL (claim 14).
- **Rubric at that commit:** it says "no finished pass has read the fixes", and R1 credits "Fact-check pass 2, r1 18b and r3 24a".
- **cbab1902:** its message does say "the paragraph keeps every rule of the design doc's draft".

Provenance: as claims 7a, 9 and 14.

**Evidence:** `S/scratch.out`, `S/tips.out`, `S/mut.1.out`, `S/edge.out`, `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:1-24`

---

## Claim 22: Commit 57528709: "Main now writes a failed health check's fix brief in step 10 and puts its review reason on the 10. line, so the Open points reasons name that line too ... the test pins it"

**Location:** commit 57528709 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main at ecc696df against 782b3b75, and the pinned phrase; does not cover whether older records follow the rule.
**Legibility-target:** for-orchestrator-synthesis

The skill at 782b3b75 has no "fix brief" or "review reason" text. At ecc696df it has "its path and any review reason go on the `10.` line". The test pins "(for a failed check's fix brief, the `10.` line) of the record that wrote the brief", and it is green (claim 20).

**Evidence:** `skills/dev-cycle/SKILL.md:1021-1023`, `skills/dev-cycle/SKILL.md:1541-1545`, `test/scripts/build-loop-orchestrator.bats:1759-1821`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 7b** (`docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`): Q-501 and Q-500 are marked "not merged", but both are on main at ecc696df. Say "not merged when run".

### Mostly Accurate
- **Claim 14** (`skills/dev-cycle/SKILL.md:991-996`, `:1008-1009`): right for every ordinary case. A hand edit inside an octopus merge is not listed, and git's warning about it goes into FILE, where the filter drops it, so "warned" cannot read as "not checked". Name the limit, or let the filter pass `^diff: warning`. Low reach, since loops may merge only the default branch.

### Unverifiable
- **Claim 11b** (`docs/working/research-2026-12-22-merge-entry-open-points.md:104`): "the rubric holds its result" is ahead of the facts at 57528709. It needs the committed rubric to carry pass 3.

## Goal-Alignment Note

- **Success criterion:** "a code-fact-check report on the claims in the branch's diff, structured per the code-fact-check skill, returned as your final message."
- **Answered:** all seven listed areas. The git command and filter ran on two scratch repos and seven real tips. The 80-merge comparison was redone independently (68 usable, 0 differ, 30 with a commit). The new test was mutated five ways and run on the old skill. The suite is green, 76 of 76.
- **Out of scope:** design quality, whether the line helps the owner, the full suite, and main's own changes. The two declined findings were not raised again.
- **Escalate:** nothing blocks. Before the ready marker, make sure the rubric is updated so that claim 11b is true.
- **Decisions I made:**
  - I rated claim 14 Mostly accurate, not Incorrect: the rule and its result hold for every history a loop is allowed to make.
  - I rated claim 11b Unverifiable because it describes this pass, still in progress.
  - I did not verdict cbab1902's message. Its "the draft's three" commands and "keeps every rule" are already on record as staying as written (rubric A1, A11, A12).
  - I wrote nothing to the hallucination log: no claim was a fabrication, and the pass is read-only.
