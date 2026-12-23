# Code Fact-Check Report

**Commit:** 9be64be4
**Replication:** k=1 (loop pass, decision 031)

**Repository:** claude-workflows, checkout `/workspace/.worktrees/wt-2026-12-22-asks-rerun-2026-12` (HEAD 9be64be4, merge base cd7435d0)
**Scope:** `git diff main...HEAD`, one file: `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc")
**Checked:** 2026-12-22 (Pacific); runs between 2026-12-23T00:40Z and 00:50Z
**Total claims checked:** 28
**Summary:** 23 verified, 3 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

The count tables in 3.1 to 3.6, 4 and 8 all reproduce. The two Incorrect claims both concern the Q-482 repair: why its search misses the slips, and the drafted text meant to fix it. As drafted, that text would not catch the two entries it was written for.

**Order:** severity first, as the caller asked, not file order. Verified claims are short.

**Execution provenance.** Every command ran with cwd = the checkout, under `timeout` where it could hang. Outputs and scripts are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/fc1/` ("fc1/"). Where no output file is named, the output was read in-session and not saved.

| Tag | Command | Exit | Output |
|---|---|---|---|
| E1 | `python3 fc1/a.py` (appendix command A, extracted verbatim), 00:40:29Z | 0 | `a.out` |
| E2 | `scripts/questions.sh counts --since D1 --until D2`, 8 windows | exit codes not recorded; every table printed | `counts.out` |
| E3 | `python3 fc1/a2.py` (A's parser, listing entries and landings) | not recorded | `a2.out` |
| E4 | `python3 fc1/waits.py` (first commit adding each heading to each file) | not recorded | `waits.out` |
| E5 | `bash fc1/b.sh fc1/a2.out` (appendix command B) | 0 | `b.out` |
| E6 | `python3 fc1/c.py` (appendix command C) | not recorded | not saved; rerun `c.py` |
| E7 | `bash fc1/lit.sh` (`floor` on every existing path the Q-490 and Q-491 briefs name) | 1 (status of the last `floor` call, not a failure) | not saved; rerun `lit.sh` |
| E8 | `scripts/approval-reask-scan.sh --since 2026-12-02` | 0 | not saved |
| E9 | `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/` | not recorded | not saved |

`docs/reviews/hallucination-patterns.md` was read in part (first 40 lines). No claim matches a pattern seen there.

---

## Claim 1: "the watch on it (Q-482) cannot see that kind of slip, because it searches for words those briefs lack"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:22` (repeated at `:280`; related wording at `:405`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the stated reason why the search misses Q-490 and Q-491; does not refute the outcome (it does miss them, Claim 26).

Two parts of the mechanism are wrong.

1. **The briefs do contain the words.** Both say it, in the negative:
   - `git show caba75bbe:docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md`, line 35: "It is not held for review by choice."
   - `git show 259ad177f:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md`: the same sentence.
2. **The search never reads briefs.** It reads the cycle records' `8.` lines. `docs/working/watching.md`, Q-482, **Window**: "Count with `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/`".

The search misses the slips because the record lines carry another reason:
- `docs/working/cycles/cycle-2026-12-15.md:513`: "2026-12-15-guard-taint-check-fail-closed (review: an enforcement file)"
- `docs/working/cycles/cycle-2026-12-15.md:784`: "(review: an enforcement file, `devcontainer-config/init-firewall.sh`)"

Line 405 ("finds only lines that say 'review by choice'. Q-490's and Q-491's briefs deny it, so that search passes over both") has the same wrong link between brief text and search result. A reader who greps the briefs would find the words and doubt the finding.

**Suggested correction:**
- `:22` and `:280`: "because it searches the cycle records for 'review by choice', and the records list these briefs as `(review: an enforcement file)`".
- `:405`: "Its `rg` reads the records' `8.` lines and finds only those that say 'review by choice'. The lines for Q-490's and Q-491's briefs say `(review: an enforcement file)`, so it passes over both."

**Evidence:** E9; `docs/working/watching.md:294`; `docs/working/cycles/cycle-2026-12-15.md:513`, `:784`

---

## Claim 2: "a brief with `Policy: review` … when neither the self-merge floor nor the `Self-merge never:` line refuses any path the brief names … Before the window: two such briefs, both of 2026-12-15 (Q-490, Q-491)"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:408-409`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the literal test "any path the brief names" on the two briefs it cites; does not refute the narrower test on changed paths, which gives exactly these two.

Run literally, the test does not match either brief, because both name paths the floor refuses. From E7:

| Brief | Paths it names that `floor` refuses |
|---|---|
| guard-taint-check (Q-490) | `docs/constraints.md` (user), `docs/reviews/override-log.md` (review), a security review file (review), `docs/roadmap.md`, `docs/working/idea-log.md` and `docs/working/watching.md` (cycle), another unit's research doc (working) |
| firewall-residual (Q-491) | `docs/roadmap.md`, `docs/working/idea-log.md` and `docs/working/watching.md` (cycle), another unit's research doc (working) |

Most of these are in the usual out-of-scope bullet or in "read this first" lines. Q-491's brief ends: "Editing `docs/roadmap.md`, the questions files, `docs/working/watching.md` or `docs/working/idea-log.md`: the dev cycle owns those." That bullet also appears in the first-open-wiring brief and this unit's own brief. So the amended watch would almost never fire, and "two such briefs" is false under its own text.

Falling back to the `Paths:` line does not work alone: Q-491's brief has none (paraphrased — no quote available because this is an absence; its policy block goes from `Policy: review` straight to the prose reason).

**Suggested correction:** "…when neither … refuses any path the brief's work **changes** (its `Paths:` line if it has one, else the files its acceptance criteria tell the loop to edit; not paths it only reads, cites or puts out of scope)". Make the same change to "check its paths with `floor`". The step 8 "Riders" text already says "a review brief: the paths its acceptance criteria name", but that alone is too wide here, since criterion 1 of Q-491's brief names `docs/working/watching.md` to read.

**Evidence:** E7; `git show 259ad177f:docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:16,35`

---

## Claim 3: "A skill prompt file (`skills/*/SKILL.md`) alone | Q-469, Q-470, Q-488" and "2b+2c … 3: Q-469, Q-470, Q-488"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:145`, `:221`; follows through to `:223`, `:247`, `:292`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which refused paths hold Q-469 and Q-486; does not change the 8/3/4/2/9 split or the nine "no path rule" entries.

Q-469's branch also changed a second path the floor refuses (`fc1/b.out`):

```
== Q-469 2026-12-15-fact-check-report-names 404031d1 ...
   M docs/reviews/override-log.md REFUSED:review
   M skills/code-review/SKILL.md REFUSED:instr
```

The doc's stated exclusion (`:140`) is for "a review file not named after its brief", because a self-merge brief "would simply name it correctly". `docs/reviews/override-log.md` is a shared log that is modified in place, so renaming cannot fix it, and `ownfile` accepts only added reviews (`scripts/lib/dev-cycle-read.sh:1053`: `[[ "$3" == A && "$1" == docs/reviews/* …`).

Consequences:
- 2b+2c frees 2 entries (Q-470, Q-488), not 3. Q-469 would still be refused.
- "With 2b+2c also Q-486" (`:223`) does not hold either: Q-486 also has `M docs/reviews/override-log.md REFUSED:review`.
- The combined reach is 3 (Q-470, Q-488, Q-473). "At most 5" (`:247`, `:292`) is still true as a bound but loose. The prune verdict only gets stronger.

**Suggested correction:** label the row "A skill prompt file, alone or (Q-469) with the shared override log". Set 2b+2c to "2: Q-470, Q-488 (Q-469 also changes the override log)", 2e to "1: Q-473 (Q-486 also changes a skill prompt and the override log)", and the combined figure to "at most 3". Or say explicitly that override-log rows are left out, and why.

**Evidence:** E5 (`b.out`); `scripts/lib/dev-cycle-read.sh:1049-1054`, `:1091-1108`

---

## Claim 4: "The bars sit above every value seen in a window of 20 or more landings"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:298`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the three back-test rows against their bars; the conclusion that no condition would have fired is confirmed.

True for the share row (highest 0.65 against 0.75) and the open-entries row (0 against 2). Not true for the middle row. Its bar is "12 or more, and more than the merges", and three windows with 20 or more landings passed the 12: 15 (11-13), 16 (12-01) and 13 (12-09). Only the second half, N over M, kept it unmet (15 < 20, 16 < 27, 13 < 26).

**Suggested correction:** "No window of 20 or more landings met any of the three. In the second row three windows passed 12; it is the 'more than the merges' half that was never met."

**Evidence:** E1 (`a.out`), E2 (`counts.out`)

---

## Claim 5: "Q-464 and Q-466 also overwrote shared fact-check reports, which the floor refuses"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:161`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which of the nine entries' tips modified shared report files; does not affect Q-480, whose tip modifies none.

True of both, but Q-468 did it too. Its tip against the base it was filed on shows `M docs/reviews/code-fact-check-report.md` and `M docs/reviews/code-fact-check-submitted-claims.md`. Its own entry text says "like the branches behind Q-464 and Q-466, this one rewrites `docs/reviews/code-fact-check-report.md`". Command B hides this, because for Q-468 the base it gives is the tip itself (the doc says so at `:376`).

**Suggested correction:** "Q-464, Q-466 and Q-468 also overwrote…" (Q-480, the re-ask, moved them to its own names).

**Evidence:** `git diff --name-status BASE 0525e2f61cf0`, BASE = merge base with the last first-parent commit before 2026-12-14 23:00; entry Q-468 in `docs/working/questions-archive.md`; `b.out`

---

## Verified claims

Compact form: each entry has the mandatory fields on one or two lines. **Legibility-target** is for-orchestrator-synthesis and **Confidence** is High unless stated. **Location** is a line range in the doc. All prose here is paraphrased — no quote available because each verdict rests on a table of command output.

## Claim 6: table 3.1, per-day and per-cycle-day rates
**Location:** `:65-75` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers all five rows and ratios, rows 1 and 2 also against the November doc's 3.1; does not cover why today's counter gives 33 merges for 11-20 to 11-25 (the row is stated at 16480344). · **Evidence:** E1, E2; `docs/working/research-2026-11-25-rerun-040-asks-research.md` section 3.1

## Claim 7: answers and sittings (23/22, 10/4, 6/2; 11 on 3 dates; 16 on 7)
**Location:** `:76-77` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers the counter's output; does not check how the counter classifies free-text answers. · **Evidence:** E2

## Claim 8: table 3.2, empty days, non-gate counts (18/26, 11/27, 12/36), and 040's trigger days (12, 13, 11 and 11, 2, 22, 11)
**Location:** `:79-94` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers every cell and the first-parent date list; "met" uses the doc's stated reading of a cycle as a day. · **Evidence:** E1, E3; `git log --first-parent --format=%as cd7435d0`

## Claim 9: table 3.3, and the 1.00 and 0.72 explanation
**Location:** `:98-110` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers all rows and that five entries filed 12-15 (Q-486, Q-487, Q-488, Q-490, Q-491) landed 12-21; a hand merge under another subject is not counted. · **Evidence:** E1, E3

## Claim 10: 22 of 26 led to a landing; Q-462, Q-464, Q-468, Q-483 did not; the re-ask chain
**Location:** `:111` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers Q-462 `[2]`, the three conflict refusals, Q-468→Q-480, Q-483→Q-487 and Q-464→Q-479; does not re-run the gate. · **Evidence:** E5, E8; `docs/working/cycles/cycle-2026-12-15.md:19`, `:22`, `:599`

## Claim 11: wait table; "every other … under 12 hours"; one such wait in November
**Location:** `:115-124` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Q-453 111.2 h, Q-454 110.0 h, longest other 10.3 h (Q-480); Q-493 (21.9 h) opened after the window, so it is no counterexample; times are archive commits, not when the owner answered. · **Evidence:** E4

## Claim 12: the six counted entries; four of six hold other work; cause of the gap marked inferred
**Location:** `:125-127`, `:136` · **Type:** Reference · **Verdict:** Verified · **Verification mode:** static · **Scope:** Covers the iteration-0208 `8.` line (Q-486, Q-487, Q-491), Q-479's `Blocks:` line, and the 6d147331 and Q-493 quotes; does not establish why no cycle ran. · **Evidence:** `docs/working/cycles/cycle-2026-12-21.md:218`; `docs/working/watching.md:364`

## Claim 13: merge entries with a `Blocks:` line: 6/20, 4/36, 13/27, 26/26
**Location:** `:129-135` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers the counts and that most window lines name only the branch's own item (exceptions: Q-452, Q-477, Q-490). · **Evidence:** E1

## Claim 14: the nine entries no path rule held, and the 8/3/4/2/9 split
**Location:** `:138-150` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers `floor` plus `workflows/` on all 26 branches, with Q-468 and Q-483 read by later entry or earlier base; "forced" leaves out report-file names as the doc says; row 2's word "alone" is Claim 3. · **Evidence:** E5

## Claim 15: the briefs' reasons, and "none of the twelve meets the rule"
**Location:** `:150-160` · **Type:** Reference · **Verdict:** Verified · **Confidence:** Medium (applying the bound is a judgment, which the doc says) · **Verification mode:** static · **Scope:** Covers each brief's first committed version against `skills/dev-cycle/SKILL.md:1114-1134`; no reason names a live [2] or [3] choice, and Q-453's brief gives none; for Q-464 the doc shortens the reason (the brief adds "so the owner reads its harness change before it lands"). · **Evidence:** briefs at 88770d8b6, 7536a05e8, 84f3e83a7, c32b1c9c1, dfcea8102, fcee528be, 6473b5d72, c7a092326, 0859857d8, caba75bbe, 259ad177f

## Claim 16: timings (seven filed before 00:58; briefs 12:57 and 15:37; image commit 13:22)
**Location:** `:160-162` · **Type:** Reference · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Latest of the seven is Q-480 at 00:18; aea56a73 is 00:58:36; 554c19a7 is 13:22:14 and contains it; the next cycle record confirms the install; the exact install time is not on record. · **Evidence:** E4; `git log --diff-filter=A`; `docs/working/cycles/cycle-2026-12-15.md:635`

## Claim 17: "nine briefs, no slip"
**Location:** `:163` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Exactly nine added after 15:37 (one at 15:47 on 12-15, five on 12-21, three on 12-22); eight self-merge; `auto-approve-narrowing` touches `hooks/`, `cc-mod-check-build` touches `devcontainer-config/Dockerfile`; the ninth, `override-log-silent-skips`, is held by the floor; what the unfinished ones finally change is not covered. · **Evidence:** `git log --diff-filter=A -- docs/working/briefs/`; `floor` run on sample paths

## Claim 18: the bound's worth (17, 37, 9.3)
**Location:** `:165` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Arithmetic only (37 / 4 = 9.25); the doc calls it a ceiling. · **Evidence:** E1

## Claim 19: table 3.6
**Location:** `:171-176` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers 26/26, 26/36, 17/26 and 6, 4, 0; the "4" rests on Claim 12's reading. · **Evidence:** E1, E6

## Claim 20: section 4's table, and the eight send-backs
**Location:** `:178-196` · **Type:** Reference · **Verdict:** Verified · **Verification mode:** static · **Scope:** November columns match; all eight concern a branch at or past the review cap (Q-451 is also out of dispatches); a pick is named in Q-449, Q-459 ("lean"), Q-463, Q-484 and open Q-479, not in Q-448, Q-451 or Q-454; answers were [3], [3], [1], [2] against a pick of [1] each time, so one followed and three overruled; the cause (Q-384) is inferred. · **Evidence:** the eight entries in `docs/working/questions.md` and `docs/working/questions-archive.md`

## Claim 21: section 5, the overlap of five with the other doc's eleven
**Location:** `:199-202` · **Type:** Reference · **Verdict:** Verified · **Verification mode:** static · **Scope:** The eleven are Q-441, 442, 445, 460, 465, 466, 467, 469, 480, 486, 491; the overlap is 465, 466, 467, 480, 491; the other six are path-held; that doc does say its line "cannot catch the slip"; it says the bound "reaches 4 of the 11", which fits because Q-491 was filed after the bound. · **Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md`, "The entries", "The counts", "The floor claim"

## Claim 22: section 6.1's other removal counts
**Location:** `:216-236` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** Medium ("would have" is inferred) · **Verification mode:** executed · **Scope:** Covers rows 0, 1 (26 to 4 days), 2a, 7 to 11, 16, 17 (8 asks, 5 name a pick), 18 (Q-448, Q-454, Q-463), 20 (5) and the fates of November's [4], [6], [12], [13]; `would-carry=0` reproduced; rows 2b+2c and 2e are Claim 3. · **Evidence:** E3, E5, E8

## Claim 23: owner answers (Q-323 [2], Q-444 [2], Q-384 [1], Q-477 [1], Q-493 [3])
**Location:** `:35`, `:125`, `:202`, `:246`, `:249` · **Type:** Reference · **Verdict:** Verified · **Verification mode:** static · **Scope:** Option numbers and meanings match; Q-493 reads "[3] for now; this week is double usage with a free reset, we can revisit on 12/27", and its [3] is "Keep three loops, no question". · **Evidence:** those entries in `docs/working/questions-archive.md`

## Claim 24: section 8's back-test values, and Q-422/Q-424 at three cycle days
**Location:** `:300-309` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** All 21 cells reproduce; the sentence about the bars is Claim 4. · **Evidence:** E1, E2, E6

## Claim 25: the drafted watch's commands run and give its stated numbers
**Location:** `:386-401` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** Covers the commands and counts for conditions 2, 3 and 4 and the first-line date pair at all seven digests, run at cd7435d0; does not test condition 1, the failure branches or a future digest. · **Evidence:** E1, E2, E6

## Claim 26: Q-482's current search misses Q-490 and Q-491
**Location:** `:405` (outcome only) · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** The `rg` returns only `cycle-2026-12-14.md` lines; the reason given is Claim 1. The records of 12-15 also predate the watch's window ("dated after the release … is installed"), so these two would not count anyway, as the draft's "Before the window" says. · **Evidence:** E9; `docs/working/watching.md:288-297`

## Claim 27: background references
**Location:** `:32-59`, `:206-210`, `:290`, `:414-415` · **Type:** Reference · **Verdict:** Verified · **Verification mode:** static · **Scope:** Covers 040's trigger text, Q-381's closing and four conditions, Q-413 and Q-446, step 8's non-reasons, the floor, never-line and review-cap descriptions, `approval`, H1 to H4 each having a `success:` line, P2, P5 and P6, the pruning grep and both roadmap Ideas. Small note: the printed failure-pattern grep already matches FP-153, so "carried from the November doc's list" is not needed. · **Evidence:** `docs/decisions/040-questions-doc-owner-only.md:96`; `docs/working/watching.md:232`, `:275`, `:346`; `docs/dev-cycle.md:44-48`; `docs/failure-patterns.md:226`, `:295`, `:318`, `:354`; `docs/roadmap.md:112`, `:136`; `workflows/review-fix-loop.md:24-28`

## Claim 28: appendix commands A, B and C
**Location:** `:346-378` · **Type:** Behavioral · **Verdict:** Verified · **Verification mode:** executed · **Scope:** A runs as printed; B and C run as described, including B's warning that Q-468's and Q-483's base is the tip itself. · **Evidence:** E1, E5, E6

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`:22`, `:280`, `:405`): the briefs do contain "review by choice" (in the negative), and Q-482's `rg` reads cycle records, not briefs. Say the records list these briefs as `(review: an enforcement file)`.
- **Claim 2** (`:408-409`): "any path the brief names" excludes both cited briefs, because each names floor-refused paths it only reads or puts out of scope. Change it to the paths the work changes.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`:145`, `:221`, `:223`, `:247`, `:292`): Q-469 and Q-486 also modify `docs/reviews/override-log.md`, so 2b+2c frees 2, and 2b+2c with 2e frees 3, not 5.
- **Claim 4** (`:298`): three windows passed the "12 or more" half of the second bar.
- **Claim 5** (`:161`): Q-468's tip overwrote the shared reports too.

### Unverifiable
- None.

---

## Goal-Alignment Note

- **Success criterion restated:** a code-fact-check report on the one new document, returned whole as the final message.
- **Answered:** all seven weighted groups, checked against git, the questions files, cycle records, first committed briefs, the counter and the gate's own `floor`. The pick ("no rule change, repair Q-482") does not depend on any wrong number, but the repair text needs Claim 2's fix before the doc lands.
- **Out of scope:** whether the pick is right, the 85% confidence, prose quality, and whether the bars are good ones.
- **Escalate:** nothing for the owner. Claims 1 and 2 are for the author to fix before merge.
- **Decisions I made:**
  - Ordered by severity, and compressed the Verified claims.
  - Read "Legibility-target" from `patterns/orchestrated-review.md`.
  - Rated Claim 2 Incorrect, not Mostly accurate, because the drafted text will be pasted into a watch and followed literally.
  - Did not append to `docs/reviews/hallucination-patterns.md` (read-only brief). Neither Incorrect claim invents a symbol, so neither qualifies.
  - No edits, commits or subagents. A last check found none of my scripts running, and the checkout is clean.
