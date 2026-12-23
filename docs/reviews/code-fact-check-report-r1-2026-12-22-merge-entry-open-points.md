# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-22-merge-entry-open-points`)
**Commit:** 7c56d451
**Scope:** `git diff main...HEAD` on feat/merge-entry-open-points (merge base 782b3b75), `docs/reviews/` left out, plus the three commit messages
**Checked:** 2026-12-22
**Total claims checked:** 32 (split sub-claims counted singly)
**Summary:** 19 verified, 6 mostly accurate, 0 stale, 6 incorrect, 1 unverifiable

**Main finding.** All six Incorrect verdicts trace to one defect or its record. The skill's git command silently drops a hand-resolved merge that kept the branch's own side when both of these hold:
- the merge brought in no other change on the paths the command reads;
- `main` has moved on since that merge.

The draft's `--sparse` caught this case. Adding `--sparse` back beside `--full-history` fixes it in every probe below.

**Execution provenance.** S = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-merge-entry-open-points/fc-final.3OaN7a`. Times are UTC on 2026-12-23, git 2.39.5, GNU grep 3.8, `LC_ALL=C.UTF-8`. The logs sit in the scratch directory, not in the repo, because this run was told to write no repo file.

| Log | Command | cwd | Time, exit |
|---|---|---|---|
| `S/p1.out` | `bash p1.sh S/r MODE still\|moved [extra]` (kept side: text, binary, modify/delete both ways) | S | 04:20:42, git rc 0 each |
| `S/p2.out` | `bash p2.sh` (records only, NUL, latin-1, octopus, amended merge, mode, empty file) | S | 04:21:08, git rc 0 each |
| `S/real.out` | `bash S/real.sh` (the doc's real tips; its last block, a landing lookup for d6395450, failed and is replaced by the next log) | checkout | 04:21:09, not captured |
| `S/d6395450.out` | the skill's command on `d6395450^1..d6395450` with three bases, with and without `--sparse` | checkout | 04:25:25, not captured |
| `S/corp.out` | `python3 S/corp.py` (80 newest build-loop merges) | checkout | 04:21:44, 0 |
| `S/mut.out` | `bats -f 'Open points line on every' test/scripts/build-loop-orchestrator.bats` on seven variants | S/copy | 04:24:53 to 04:25:18, exit per variant in the log |
| `S/two.out` | `bats -f` on the two updated cases, new and old skill | S/copy | 04:23:42, HEAD ok, old not ok |
| `S/floor.out` | `floor PATH x M` from `scripts/lib/dev-cycle-read.sh` | checkout | 04:25:40, 1 = not refused |

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none of the Incorrect verdicts is a fabricated symbol, so nothing needs adding there.

---

## Claim 1: "on merge entries, the `**Open points:**` line in place of `Why it's yours` (step 7 of `skills/dev-cycle/SKILL.md`)"; success test "a merge entry's `Open points` line and the table alone"

**Location:** `docs/audiences/owner.md:55-56`, `:138-140`, `:8-9`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match between the profile's sentences and step 7; does not establish that an owner can pass the success test.
**Legibility-target:** for-orchestrator-synthesis

Step 7 reads "in place of the grammar's `**Why it's yours:**` line" (`skills/dev-cycle/SKILL.md:977-978`; excerpt ends mid-paragraph, which runs to :1019 — read).

**Evidence:** `docs/audiences/owner.md:52-57`, `docs/audiences/owner.md:138-140`, `skills/dev-cycle/SKILL.md:976-1019`

---

## Claim 2: F21 row, "bounded only by the cc-isolated container ... (decision-log rows 53 and 88)"

**Location:** `docs/working/plan-build-loop-handoff.md:148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte equality with the prescribed row and that rows 53 and 88 support the "no Claude Code sandbox" clause; does not establish the container's actual openings.
**Legibility-target:** for-orchestrator-synthesis

A `diff` of the two `| F21 |` lines is empty, and the row occurs once in the plan. Row 88 begins "cc-isolated keeps no Claude Code Bash sandbox" (`docs/decisions/log.md:111`).

**Evidence:** `docs/working/research-2026-12-22-threat-model-checks-refresh.md:188`, `docs/decisions/log.md:76`, `docs/decisions/log.md:111`

---

## Claim 3: "replaces checks C2, C3 and C8 and row R2 here; read it first"

**Location:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of replaced parts; does not establish that the replacement checks are themselves right.
**Legibility-target:** for-author

The four named parts are right, but the list is short. The refresh doc's own wording for such a pointer is "(replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line)" (`docs/working/research-2026-12-22-threat-model-checks-refresh.md:213`). Its line 3 also names a clause of §6's "Scope" bullet and the closing "Worth raising when filing" clause.

A precise version adds "row R8's trigger and the '4-7 | R2' script line".

**Evidence:** `docs/working/research-2026-12-22-threat-model-checks-refresh.md:3`, `:205-213`

---

## Claim 4: "Nothing that runs reads the new line"; "two of them change here"; the Q-487 merge "touched none of the sentences this unit edits"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:10-13`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `scripts/`, `hooks/`, the two changed pins and 6977b1a4's skill hunks; does not establish what future scripts read.
**Legibility-target:** for-orchestrator-synthesis

- No file under `scripts/` or `hooks/` holds "Open points" (paraphrased — no quote available because the claim covers absence of code).
- `approval` compares only the answer and `"$ANSWER_HEADING" == "$1 · $s"` (`scripts/build-loop.sh`, function at :1990, read whole).
- 6977b1a4's hunks fall at new lines 306, 326, 331-332, about 450, 926, 1304 and 1313. None is a line this branch edits (paraphrased — no quote available because it covers a whole diff).

**Evidence:** `scripts/build-loop.sh:1990`, `test/scripts/build-loop-orchestrator.bats:535`, `test/scripts/build-loop-orchestrator.bats:1595`

---

## Claim 5: Option b "Finds what the draft's finds: yes"; "b is shorter and never worse on the evidence below"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:40`, `:44`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equality of the commits found by the draft's commands and the new one; does not dispute that b is shorter or that it matches on the 68 sampled merges.
**Legibility-target:** for-author

When `main` moves on after a merge that kept the branch's own side, and that merge brought in nothing else on the paths read, the new command prints nothing. The draft's `--sparse` command lists the merge. From `S/p1.out`:

```
== text main=moved  ; merge is 37e21b5
git rc 0
-- draft:
37e21b5
diff --git a/f b/f
```

Binary, modify/delete and delete/modify conflicts behave the same way. With `main` still at the merged commit, all four are found.

The likely mechanism is history simplification. Git compares a merge only with its relevant parents, and a parent that is only an ancestor of the `--not` commit stops counting. The merge then looks unchanged and is skipped. This is inferred from the outputs, not read in git's source.

**Evidence:** `S/p1.out`, `S/d6395450.out`

---

## Claim 6: Size table "46 lines, 3,925 bytes", "42 lines, 3,565 bytes before review, 44 and 3,871 after"; "Each of the seven has a case among the design doc's 26 entries"; "78 files outside `docs/` on Q-480"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:41`, `:50-55`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and the cited entries; does not establish that "every rule holds" for option b (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

`wc -lc` on each paragraph gives 46/3925 (draft), 42/3565 (cbab1902) and 44/3871 (HEAD). `git diff --name-only 67c7415b 822bfd9a1f5d` outside `docs/` gives 78. The design table has all seven points, with Q-462, Q-467 and Q-452 as the single cases named. (Paraphrased — no quote available because these are computed counts.)

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`, `:90-98`, `:210-255`

---

## Claim 7: "`--full-history` stays although removing it changed no output on git 2.39.5"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the new test's fixture; does not establish the same on every real tip, nor what the git manual promises.
**Legibility-target:** for-orchestrator-synthesis

With ` --full-history` removed from the skill's command, the new case still passes: "### without --full-history ... exit 0".

**Evidence:** `S/mut.out`

---

## Claim 8a: "The draft's `--sparse` is gone: with `--full-history` it changed none of the commits listed with a diff"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:61`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--full-history` with and without `--sparse`; it is true on the 68 sampled merges and false in general and on a real commit in this repo.
**Legibility-target:** for-author

`--sparse` restores the lost merge in all four conflict kinds (`S/p1.out`). On the real d6395450, with its landing's first parent as base:

```
== d6395450^1..d6395450 --not dfc78e9ab^1 
== d6395450^1..d6395450 --not dfc78e9ab^1 --sparse
d63954508
 1 file changed, 100 deletions(-)
```

With `--sparse`, records-only commits also print a bare hash. The skill's rule already ignores a hash with no `diff --git` line under it.

**Evidence:** `S/p1.out`, `S/d6395450.out`

---

## Claim 8b: "One command replaces three and the `merge-base --is-ancestor` check" (also "The draft used three commands", :35)

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:61`, `:35`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of the draft's git commands only.
**Legibility-target:** for-author

The draft names four commands besides the ancestor check: `log --first-parent --no-merges`, `show --shortstat`, `log --first-parent --merges --sparse --remerge-diff` and `log --first-parent --merges --format=%P` (`docs/working/research-2026-12-22-single-live-option-entries.md:218-224`). Say "four", or "three and the side-branch check's two".

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:217-227`

---

## Claim 9: "Every rule of the draft holds, or its loss is named below"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:18`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a rule-by-rule comparison of the draft (design doc :210-263) with skill :976-1019, :931-932, step 10 and the final message; does not judge whether an unlisted change is good.
**Legibility-target:** for-author

One draft rule is lost and not named: a merge that kept the branch's own side is always found (Claims 5 and 8a). The Departures list says the opposite, that dropping `--sparse` changed nothing.

These smaller changes keep or widen the rule but are also unlisted:
- Last dispatch: the draft says "[3] starts no new pass"; the skill says "[3] and [4] start no new loop run" (`skills/dev-cycle/SKILL.md:1010-1011`).
- Not checked: "a failed git call" became "a git call that failed or warned" (:1002-1003).
- The docs-only words changed from "no review record, docs only" to "no review pass read it (docs only, so none was required)" (:992).
- An earlier approval is "named by its Q-ID" instead of "quoted here" (:998-999).

Every other draft rule is in the skill or on the list (paraphrased — no quote available because it covers two whole paragraphs).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:210-263`, `skills/dev-cycle/SKILL.md:976-1019`, `docs/working/research-2026-12-22-merge-entry-open-points.md:59-76`, `S/p1.out`

---

## Claim 10: The reasons under "Changed after review pass 1"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:66-73`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the loop prompt, the rubric parser, the 98,678-byte figure, the column-0 rule and step 7's naming of the ID; does not establish how often loops leave a marker empty.
**Legibility-target:** for-orchestrator-synthesis

- Loop prompt: "a question goes in your marker's body" (`scripts/build-loop.sh:2477`). No other use of the body is asked for.
- A non-fixed amber closes on its note: `return ("closed", $qids) if $qids ne "-" || $ovr || ...` (`scripts/lib/rubric-check.sh`, `classify`, read whole).
- The largest patch output over the 68 merges is 98678 bytes (`S/corp.out`).
- "never at column 0" is in the Rules (`skills/dev-cycle/SKILL.md:145`), and step 7 says "`done` re-dispatches it, naming the ID".

**Evidence:** `scripts/build-loop.sh:2477-2485`, `scripts/lib/rubric-check.sh:75-87`, `skills/dev-cycle/SKILL.md:143-146`, `S/corp.out`

---

## Claim 11: "Known limits"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:74`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two limits listed and whether they are all; "the loop prompt forbids that edit" holds for other briefs, not for every edit under `docs/working/`.
**Legibility-target:** for-author

Both listed limits are true. The prompt says never to write "the roadmap, docs/dev-cycle.md or any other brief" (`scripts/build-loop.sh`, end of `loop_prompt`). Two limits are missing: the lost kept-side merge (Claim 18b) and the filter's failure on a NUL byte (Claim 18c).

**Evidence:** `S/p1.out`, `S/p2.out`, `scripts/build-loop.sh:2477-2500`

---

## Claim 12a: "The command on real tips", rows 1 to 6

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:80-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hashes and counts for the six tips with the bases the doc states; does not establish the Q-numbers of the two unmerged tips.
**Legibility-target:** for-orchestrator-synthesis

Every row reproduced: 6cfd5a3d 27/15, 8e60e6c2 9/2, 4365118b 19/14, b74eb930 7/5, nothing, and nothing with 64d62b3d 49/39 for the research doc alone.

**Evidence:** `S/real.out`

---

## Claim 12b: "d6395450 (kept its own side of a conflict) | its first parent | itself, one file"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:90`, `:92`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this row under the base the doc states for merged tips ("`MERGE^1` stands in for `refs/heads/main`").
**Legibility-target:** for-author

d6395450 reached main in dfc78e9ab. With `dfc78e9ab^1` as base the command prints nothing. With `d6395450^1` it prints two commits, d63954508 and cebb32cde. "Itself, one file" appears only with cebb32cd, the merged-in parent, as base. That base stands for a main that has not moved since the merge, and the doc does not say it was used. The row is the doc's only real case of this shape, and under the stated method it shows the defect.

**Evidence:** `S/d6395450.out`

---

## Claim 13: "Of the 80 newest build-loop merges, 68 have a rubric with a usable stamp ... named the same commits; 30 had at least one"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 80 newest at 782b3b75; does not establish equality on tips outside the sample, which holds no kept-side merge that shows the difference.
**Legibility-target:** for-orchestrator-synthesis

My independent script printed "usable 68 some 30 maxbytes 98678" and an empty list of differences.

**Evidence:** `S/corp.out`

---

## Claim 14: "The test fails on the old text ... With `--remerge-diff` or `--not refs/heads/main` taken out of the command, the new case fails on the hashes"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases on the old skill and the two mutations; does not establish that the test catches the loss of `--sparse` (it does not, Claim 22b).
**Legibility-target:** for-orchestrator-synthesis

The old skill gives "no single Open points paragraph", and the two updated cases fail with "missing:" and their changed phrase. Both mutations fail at "want side ..., code ..., kept ...; got: ...". HEAD passes all three.

**Evidence:** `S/mut.out`, `S/two.out`

---

## Claim 15: "gains 46 lines and 4,093 bytes (51 lines added, 5 removed; 124,407 to 128,500 bytes)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:98`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill file from 782b3b75 to HEAD.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat` gives 51 and 5. `wc -lc` gives 1491/124407 and 1537/128500 (paraphrased — no quote available because these are computed counts).

**Evidence:** `skills/dev-cycle/SKILL.md:1-1537`

---

## Claim 16: Gotchas: the failure-pattern grep, and "`--not refs/heads/main` prints nothing for a tip that main already holds"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:102-107`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's three hits and the empty output for a merged tip; does not establish that `MERGE^1` is a faithful stand-in for a kept-side merge (Claim 12b), nor the zsh remark.
**Legibility-target:** for-orchestrator-synthesis

The grep prints FP-184, FP-212 and FP-213 only. An empty result for a merged tip follows from the range itself: `--not main` excludes every commit main holds. I also saw it for d6395450 with `refs/heads/main` as base (that one run was not logged).

**Evidence:** `docs/failure-patterns.md:326`, `:354`, `:355`

---

## Claim 17a: The watch "carries the design doc's falsifier" and is ready to file

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:111-126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the conditions and the grammar; its re-check command inherits Claim 18b's blind spot, so it can miss a wrong "none".
**Legibility-target:** for-orchestrator-synthesis

Every condition of the design doc's "Falsifier" is present (paraphrased — no quote available because it compares two lists). Inserted into a copy of `watching.md` with an ID and a date, `questions.sh check` printed "questions: structure valid, indexes current", exit 0. That run (04:23, cwd S/copy) was not logged.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:299-305`

---

## Claim 17b: "144 of 148 answers were [1] before the line existed"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:123`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figure's date only; the conclusion that an all-[1] record proves nothing is unaffected.
**Legibility-target:** for-author

`questions.sh counts --since 2026-01-01` gives 148 answered and 144 first option at 48f27327, the design doc's base. It gives 153 and 149 at 782b3b75, this branch's base, where the line still did not exist. Add "as of 48f27327" or use 149 of 153.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:72`, `docs/working/questions-archive.md`

---

## Claim 18a: "commits no review pass read ... each hash followed by a `diff --git` line is one": ordinary cases

**Location:** `skills/dev-cycle/SKILL.md:985-989`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers code commits, records-only commits, a side branch's commits, amended or hand-changed merges, an octopus merge, mode-only and empty-file commits, latin-1 text, and kept sides while main still sits at the merged commit; does not cover Claims 18b and 18c, submodules or unusual git config.
**Legibility-target:** for-orchestrator-synthesis

Records-only prints nothing (grep exit 1). Every other case above printed its hash with a `diff --git` line. Kept binary and modify/delete merges print no "files changed" line but do print the header, so they are found.

**Evidence:** `S/p1.out`, `S/p2.out`, `S/mut.out`

---

## Claim 18b: The same rule, for "(under a merge, a file resolved by hand)" once main has moved on

**Location:** `skills/dev-cycle/SKILL.md:985-989`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a merge of main (or of a branch main already holds) that kept the branch's side of every conflict and changed no other path the command reads, when main has since advanced; when the merge also brought in another file on those paths, it is found.
**Legibility-target:** for-author

The command exits 0 with no warning and omits the merge. Nothing then triggers "not checked", and the line can read "none that the record shows". Each cycle's own land moves main, so main having advanced is the usual state. The narrow part is that the merge brings in nothing else outside `docs/reviews/` and `docs/working/`.

- Text, binary and both modify/delete directions are all lost with main moved. The "extra" variants, where main also changed another file, are found.
- d6395450 is a real instance (Claim 12b).
- With ` --sparse` added after `--full-history`, every case is found, and the 68 real merges give the same commits as before.

**Evidence:** `S/p1.out`, `S/d6395450.out`, `S/mut.out`, `S/corp.out`

---

## Claim 18c: "read only `grep -E '^([0-9a-f]+$|diff --git | [0-9]+ files? changed)' FILE`"

**Location:** `skills/dev-cycle/SKILL.md:987-989`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the filter drops or lets through on git's patch output with GNU grep 3.8; does not cover other grep builds.
**Legibility-target:** for-author

The filter keeps the right lines on ordinary patches. There are two exceptions:
- **A NUL byte in the patch.** Git treats a file as text when its first NUL comes after about 8,000 bytes, so the NUL reaches the output. Grep then prints only "grep: ../out.log: binary file matches", exit 0, and no hash at all. The commits on either side of that one are lost too. `grep -a` avoids it; that is standard GNU behaviour, not run on this case here.
- **A false count.** An unchanged context line whose text is `3 files changed` passes as a count line. No hash is added or lost.

**Evidence:** `S/p2.out`

---

## Claim 19: The paragraph's words for the gate's lines (`open`, `stale`, `unread`, `none`, `deny`, `--marker` skip)

**Location:** `skills/dev-cycle/SKILL.md:982-992`, `:1002-1003`, `:1012-1015`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the printed forms in `rubric_lines`, `--marker`, `--settings` and the deny line; does not establish that a cycle classifies each correctly.
**Legibility-target:** for-orchestrator-synthesis

- `rubric_lines` prints "open", "unread", "stale", "superseded", "clean", and "none: $br changes $code paths outside docs/ and adds or changes no code-review rubric" or "changes only docs/, so no rubric is needed" (`scripts/lib/rubric-check.sh`, function read whole).
- `--marker` prints `skip BRIEF: WHY` (`scripts/build-loop.sh:136`).
- The deny form is `deny BRIEF S PATH: WHY` (:478).
- The policy line is `policy self-merge|review set|unset: WHY` (:27).

**Evidence:** `scripts/lib/rubric-check.sh:228-346`, `scripts/build-loop.sh:27`, `:136`, `:478`, `:1384-1426`

---

## Claim 20: The paragraph's and step 10's references to the rest of the skill (`8.` line, `Applied:`, [4], last dispatch, bare [3], files to read)

**Location:** `skills/dev-cycle/SKILL.md:978-979`, `:993`, `:1009-1017`, `:1492-1495`, `:1517-1518`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named line, file and rule exists and agrees; "newest rubric" depends on the rubric's own `Commit:` line being right.
**Legibility-target:** for-orchestrator-synthesis

- Step 8 puts reasons on the `8.` line as "`(review: REASON)`" and "`(review by choice: REASON)`". This unit's own brief has one in the cycle record.
- "DISPATCHED 4 (the cap, D1) or more is never dispatched again" (step 10) supports the last-dispatch sentence.
- The loop prompt fixes the research doc at `docs/working/research-$s.md` (`scripts/build-loop.sh:2486`), and rubric.md makes the first line `Commit: <reviewed HEAD short SHA>` (:22).
- The step 10 wording agrees with step 7's "`done` re-dispatches it, naming the ID".

**Evidence:** `skills/dev-cycle/SKILL.md:942-953`, `:1072-1105`, `:1173-1183`, `:1490-1507`, `skills/code-review/references/rubric.md:22`

---

## Claim 21: "being an enforcement file alone does not put a path there"

**Location:** `skills/dev-cycle/SKILL.md:931-932`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three enforcement files and one floored path; does not list everything the floor refuses.
**Legibility-target:** for-orchestrator-synthesis

`floor` returned "not refused" for `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh` and `devcontainer-config/init-firewall.sh`, and "refused" for `skills/dev-cycle/SKILL.md`.

**Evidence:** `S/floor.out`

---

## Claim 22a: The new case's comments and the structural part of its title

**Location:** `test/scripts/build-loop-orchestrator.bats:1674-1713`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers place, order of points, forms, reasons and the three specimens read by `--check-answer`; pins wording only, not how a cycle applies it.
**Legibility-target:** for-orchestrator-synthesis

The case passes on HEAD and checks each titled item. The specimens cover "not checked", settled and [4], as the comment "A specimen of each form no real example showed" says.

**Evidence:** `S/mut.out`, `test/scripts/build-loop-orchestrator.bats:1674-1733`

---

## Claim 22b: "its git command and filter find what no pass read"

**Location:** `test/scripts/build-loop-orchestrator.bats:1674`, `:1714-1732`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture as built, where main stays at the merged commit; does not establish the title's claim once main has moved.
**Legibility-target:** for-author

The comment describes the fixture correctly. The title holds only because the fixture never moves main after the merge. Adding one later commit on main makes the case fail, with the kept merge missing from `got`. With `--sparse` also added to the skill's command, it passes again.

The precise fix is that later main commit in the fixture, together with the command change.

**Evidence:** `S/mut.out` ("main-advanced" exit 1, "main-advanced+sparse" exit 0)

---

## Claim 23: "the paragraph keeps every rule of the design doc's draft; departures are listed"; "One git command replaces the draft's three"

**Location:** commit cbab1902 (message)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "keeps every rule" clause, which carries the verdict; the F21, owner-profile and step 7 sentences are accurate, and "three" is off by one (Claim 8b).
**Legibility-target:** for-author

That commit's command already had `--full-history --remerge-diff` and no `--sparse`, so it loses the same merge as Claim 18b. The message cannot be edited without rewriting the branch. A correction in the research doc or the fix commit is enough.

**Evidence:** `S/p1.out`, `docs/working/research-2026-12-22-single-live-option-entries.md:217-227`

---

## Claim 24: "The loop's research doc is now a source ... The test pins the new words and runs the filter. Records of pass 1 added."

**Location:** commit 779f651f (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the commit changed; "agree with the rules already in the skill" was checked only for the rules in Claims 10 and 20.
**Legibility-target:** for-orchestrator-synthesis

The commit's stat shows the skill, test, owner profile, research doc and review records changed. The test extracts the filter with `grep -oE` and runs it (`test/scripts/build-loop-orchestrator.bats:1726-1728`).

**Evidence:** `skills/dev-cycle/SKILL.md:976-1019`, `test/scripts/build-loop-orchestrator.bats:1726-1728`

---

## Claim 25a: "name the enforcement-file clause among the departures"

**Location:** commit 7c56d451 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one-line change.
**Legibility-target:** for-orchestrator-synthesis

The commit changes one line of the research doc. The list now says 'being one "alone does not put a path there"' (`docs/working/research-2026-12-22-merge-entry-open-points.md:76`).

**Evidence:** `docs/working/research-2026-12-22-merge-entry-open-points.md:76`

---

## Claim 25b: "Found by the fix-drift check after review pass 1"

**Location:** commit 7c56d451 (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the origin of the finding only.
**Legibility-target:** for-orchestrator-synthesis

The evidence would be this unit's own review records, which this run was told not to read (paraphrased — no quote available because the source was off limits).

**Evidence:** commit 7c56d451

---

## Claims Requiring Attention

### Incorrect
- **Claim 18b** (`skills/dev-cycle/SKILL.md:986`): the root defect. The command silently omits a merge that kept the branch's own side once main has moved on, if the merge changed nothing else on the paths read. Add `--sparse` after `--full-history`.
- **Claim 5** (`docs/working/research-2026-12-22-merge-entry-open-points.md:40`, `:44`): option b does not find everything the draft's commands find. It is true again once `--sparse` is back.
- **Claim 8a** (`docs/working/research-2026-12-22-merge-entry-open-points.md:61`): `--sparse` does change which commits are listed with a diff.
- **Claim 9** (`docs/working/research-2026-12-22-merge-entry-open-points.md:18`): one draft rule is lost unnamed, and four small wording changes are unlisted ([4] in the last-dispatch sentence is the main one).
- **Claim 12b** (`docs/working/research-2026-12-22-merge-entry-open-points.md:90`): with the stated base, d6395450 prints nothing. State the base used, or rerun the row after the fix.
- **Claim 23** (commit cbab1902): "keeps every rule" is false for the same reason. Correct it in the doc or the fix commit.

### Stale
None.

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7`): add row R8's trigger and the "4-7 | R2" script line.
- **Claim 8b** (`docs/working/research-2026-12-22-merge-entry-open-points.md:35`, `:61`): the draft used four commands, not three.
- **Claim 11** (`docs/working/research-2026-12-22-merge-entry-open-points.md:74`): two limits are missing (18b, unless fixed, and 18c).
- **Claim 17b** (`docs/working/research-2026-12-22-merge-entry-open-points.md:123`): 144 of 148 is dated 48f27327; at this branch's base it is 149 of 153.
- **Claim 18c** (`skills/dev-cycle/SKILL.md:988`): a NUL byte in a patch makes grep print no hashes, with exit 0; `grep -a` avoids it.
- **Claim 22b** (`test/scripts/build-loop-orchestrator.bats:1714-1732`): the fixture never moves main after the merge, so the test cannot see 18b.

### Unverifiable
- **Claim 25b** (commit 7c56d451): needs this unit's review records.

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a report in the skill's format that verdicts every checkable claim the diff adds or changes."
- **Answered:** all seven listed areas. The command and filter ran in scratch repos, on the seven real tips and on the 80 newest merges. The gate words, draft rules, numbers, F21 row, pointer, test, owner profile, commit messages and watch text were checked against their sources.
- **Out of scope:** whether the line's design is right, code quality, and whether the owner finds the line useful. The full `build-loop-orchestrator.bats` suite was not run, only the cases this unit adds or changes and two other step 7 cases.
- **Escalate:** Claim 18b, before the branch is offered for merge. It can produce a false "none that the record shows", which the line is meant never to do.
- **Decisions I made:** agreeing claims were grouped into one verdict, and dependent false claims were each marked Incorrect although they share one cause. Logs stay in the scratch directory because no repo file was to be written. No tracked file was changed, and no process I started is still running.
