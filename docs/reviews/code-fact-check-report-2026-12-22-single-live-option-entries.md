# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-22-single-live-option-entries)
**Scope:** `48f27327...aeeb02ee`, the research document `docs/working/research-2026-12-22-single-live-option-entries.md`
**Checked:** 2026-12-21
**Total claims checked:** 34
**Summary:** 28 verified, 4 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable
**Commit:** aeeb02ee
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict first. Earlier passes' reports are this file at aeeb02ee (pass 2) and b16bad91 (pass 1). Two claims a critic submitted are in `docs/reviews/code-fact-check-submitted-claims-2026-12-22-single-live-option-entries.md`.

---

## Claim 1: "26 merge entries were opened since 2026-12-09 ... 26 merge entries opened. (Its 23 answered and 22 first options also count entries opened earlier.)"

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:10, docs/working/research-2026-12-22-single-live-option-entries.md:32
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers appendix command A and `questions.sh counts --since 2026-12-09`; does not establish that any entry's `Opened:` date is itself right.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

Command A printed 26 headings. `counts` printed `| merge | 26 | 23 | 22 | 0 | 4 |`, against 21 answered in the list. (Run inline; output not saved to a file, except the headings in F1/heads.)

**Evidence:** `docs/working/questions.md`, `docs/working/questions-archive.md` at 48f27327; F1/heads

(Text from replicate 1, its claim 1; shorthand names are that replicate's own.)

---

## Claim 2: "21 answered (20 [1], one [2]), 5 open", 19 before / 7 after the bound, and the "Filed" column

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:69-70 and the table
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the answer lines and first-parent filing order against aea56a73; does not establish which image rule each brief was written under.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not re-derive older answers recorded in other formats"
**Legibility-target:** for-author

Every entry was read. Q-462 is the only `[2]`; Q-486, 487, 488, 490 and 491 are OPEN. Command B gives "before" for Q-441 to Q-480 (19) and "after" for the last seven, all filed 2026-12-15. (Command B's output was read inline, not saved.)

**Evidence:** `docs/working/questions-archive.md` and `docs/working/questions.md` (F1/Q-*.txt, extracted) (extracted entries)

(Text from replicate 1, its claim 2; shorthand names are that replicate's own.)

---

## Claim 3: Table arithmetic: 11 with no real alternative (9+2), 5 "none", 21 named, 13 combinations, all 15 real alternatives flagged, 6 flagged without one

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:70, docs/working/research-2026-12-22-single-live-option-entries.md:104, docs/working/research-2026-12-22-single-live-option-entries.md:185
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sums over the table's own labels; does not establish that each label is right (Claims 5 and 6).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish Q-486's cell"
**Legibility-target:** for-author

Recounted by hand from the 26 rows: 9+2 with no alternative, 5 "none", 21 named in 13 distinct label sets, 6 flagged of the 11, 15 of 15 flagged (paraphrased — no quote available because the claim is a tally over the whole table).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md` (section "The entries")

(Text from replicate 1, its claim 3; shorthand names are that replicate's own.)

---

## Claim 4: "148 answered, 144 with [1] ... The four others are Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2]", and none of the four would read "none"

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:72, docs/working/research-2026-12-22-single-live-option-entries.md:104, docs/working/research-2026-12-22-single-live-option-entries.md:295
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and what the four entries say; does not establish how the test does on other pre-2026-12-09 entries (the doc says it was not run on them).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Q-462 stays flagged by 'unreviewed' even if 'removes' is contested"
**Legibility-target:** for-author

`counts --since 2026-01-01` printed `| merge | 153 | 148 | 144 |` (inline, not saved). Q-288 has "A numbering clash to know about" and suggests **[3]**. Q-380 says "do not merge it as it stands". Q-400 has three `open` rubric lines (A10, A11, A13). Q-462 removes a check.

**Evidence:** `docs/working/questions-archive.md` (Q-288, Q-380, Q-400, Q-462)

(Text from replicate 1, its claim 4; shorthand names are that replicate's own.)

---

## Claim 5: The "Open points found" labels for "unreviewed", "unreviewed (document)" and "review"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`, table under "The entries"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every "unreviewed" and "review" label, present or absent; the judgment labels were checked only by reading the entries, and the column itself says it may omit points.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Does not establish that each row lists every point"
**Legibility-target:** for-author

- Command C lists code after STAMP for exactly Q-450, 453, 462, 464, 471, 483, 485, 487, 488 and 490.
- It lists the deliverable document for Q-442, 466, 467 and 470, and nothing for Q-465 and Q-480. Q-468's document is also unchanged since its stamp 67c7415b (h.out).
- `open`, `stale` or faulty `unread` rubric lines occur only in Q-453, 468, 483 and 487.

**Evidence:** `F1/c.out`, F1/h.out, F1/Q-*.txt

(Text from replicate 1, its claim 5; shorthand names are that replicate's own.)

---

## Claim 6: "(Q-486's rubric also defers a wording row and a token-saving row, which I do not count as limits.)"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:100`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High (on the omission); Medium (on whether C1 must flip the cell)
**Verification mode:** static
**Scope:** Covers the Deferred rows of the rubric at 55d31cfd; does not decide whether the author would count C1 as a limit.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r3: "does not establish that Q-486 must be flagged, which stays a judgment once the full list is stated"
**Legibility-target:** for-author

Besides A1, the rubric defers six rows, not two: A2 (wording), C6 (token saving), and also C1, C2, C4 and C7. C1 describes how the merged script behaves:

> | C1 | `--text` makes a binary file's bytes changed lines: a 50 MB binary took 21.1 s against 0.18 s before 1ed1641f; about 280 MB would reach the 120 s timeout, which falls back to the full read | … | Deferred: override-log row 2026-12-15 (revisit trigger in the row) |

(`docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md` at 55d31cfd, "Consider" table, row C1; cells elided at "…"; rest of the table read.)

This matters because the last edit widened the "departs, limit" test to "a Deferred or Won't-Fix row of the rubric … names … a defect or limit in how the merged result behaves" (docs/working/research-2026-12-22-single-live-option-entries.md:95). Read literally, C1 is such a row. Q-484 [2] settled A1 only, and Q-486's entry text never mentions C1. So the "none" for Q-486 rests on an incomplete list.

If C1 counts, these figures move:
- "none" goes from 5 to 4, and named from 21 to 22.
- Label combinations go from 13 to 14 ("limit" alone would be new).
- Entries flagged without an alternative go from 6 to 7.
- "two have no open point" (docs/working/research-2026-12-22-single-live-option-entries.md:76) becomes one.

Fix: list the omitted rows and say why C1 does not count, for example that it costs time only and falls back to the full read. Or flag Q-486.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:30-48` (at 55d31cfd), `docs/reviews/override-log.md:1148` (at 55d31cfd), `docs/working/research-2026-12-22-single-live-option-entries.md:95`

(Text from replicate 2, its claim 15a; shorthand names are that replicate's own.)

---

## Claim 7: "Q-484 [2] chose to defer its gap"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:100`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rubric row A1 only; does not establish that Q-484 settles any other deferred row.
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** r2: "does not establish that Q-484 settles any other deferred row"
**Legibility-target:** for-orchestrator-synthesis

Q-484 reads "Q-484: [2]", and its [2] row reads "**[2] Merge now, fix later** | Merge with A1 deferred".

**Evidence:** `docs/working/questions-archive.md` (Q-484)

(Text from replicate 2, its claim 15b; shorthand names are that replicate's own.)

---

## Claim 8: "Over the 26 entries it would read "none" 5 times and name open points 21 times, in 13 different combinations of the table's labels."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:185`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count against the table and the draft's wording rules; does not include the effect of Claim 15a.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-author

21 named and 13 combinations are exact ("(document)" counted as its own label; 12 without it). The "none" count no longer matches the draft's wording for Q-486. docs/working/research-2026-12-22-single-live-option-entries.md:235-236 says: "With no point, none "not checked" and none settled, WHAT is "none that the record shows"; with only settled ones, "none open; settled by you: ..."."

Q-486 has a settled point, so its line would use the second form. Precise version: "none that the record shows" 4 times, "none open; settled by you" once, open points named 21 times.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:61`, `docs/working/research-2026-12-22-single-live-option-entries.md:100`, `docs/working/research-2026-12-22-single-live-option-entries.md:231-236`

(Text from replicate 2, its claim 19; shorthand names are that replicate's own.)

---

## Claim 9: "Of the 26 branches, 22 changed their own research doc after the last review pass"; Q-466 "60 changed lines of the deliverable, harness commands included"

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:102
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers research docs against the newest rubric's `Commit:` stamp; does not establish that each stamp is truly the last pass.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

`c.out` ends `doc changed after stamp: 22`; the exceptions are Q-445, 465, 468 and 480. 0851751c changed Q-466's doc by 36+24 lines, harness shell lines among them (`rm -rf -- "$OUT" && mkdir -p -- "$OUT"`).

**Evidence:** `F1/c.out`; commit 0851751c

(Text from replicate 1, its claim 7; shorthand names are that replicate's own.)

---

## Claim 10: The bound reaches Q-465, 466, 467 and 480; only the review-file rule refuses anything there; Q-466 rewrote five shared report files; the other five pre-bound entries were held by a path rule

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:71
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` with today's lib and main, plus the `workflows/` glob; does not re-run the gate as it stood when the entries were filed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "does not establish that a loop briefed as self-merge would have named its reports differently"
**Legibility-target:** for-author

- For the four, every refusal is `REFUSED review`. All four briefs hold `review by choice:`.
- Q-466 has five `M` review files, the fact-check report set.
- Q-441 and 445 are refused as gate, Q-442 as another branch's review record, Q-460 as `workflows/` plus a decision record, Q-469 as an instruction file.

**Evidence:** `F1/d.out`, F1/m.out, F1/h.out

(Text from replicate 1, its claim 8; shorthand names are that replicate's own.)

---

## Claim 11: "The other pre-bound five (Q-441, Q-442, Q-445, Q-460, Q-469) were held by a path rule, so the same work would be filed again today"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which floor rule refuses each of the five; does not establish what a future cycle would file.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** none
**Legibility-target:** for-author

The conclusion holds for all five. The contrast with the four above does not hold for Q-442: its only refusals are also from the review-file rule. `S/floor.log` lists 12 `REFUSED(review)` paths for Q-442 and nothing else refused.

What separates Q-442 is that its brief requires editing another branch's record (`docs/working/briefs/2026-12-09-post-hoc-review-test-run-resume.md:24` at 48baf40f: "Fix row A11 so it has as many cells as its header (9)"). `ownfile` never allows a modified review:

> `scripts/lib/dev-cycle-read.sh:1048-1049`: "(a modified or deleted review is never its own: reviews are records)"

Precise version: "Q-442 was held by the same review-file rule, but its brief required editing another branch's rubric, so no naming choice avoids it."

The other four do hit other rules: Q-441 `gate`; Q-445 `gate` and `record`; Q-460 `record` (plus the `workflows/` never glob); Q-469 `instr`.

**Evidence:** `S/floor.log`, `scripts/lib/dev-cycle-read.sh:1044-1055`

(Text from replicate 3, its claim 8; shorthand names are that replicate's own.)

---

## Claim 12: `Why it's yours` appears in 8 of the 26 entries: Q-477 and the 7 filed after aea56a73

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:17
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers presence and position in these 26 entries; does not cover earlier merge entries.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: older entries (Q-380, Q-400) also carry the line
**Legibility-target:** for-author

A grep over the extracted entries hits exactly Q-477, 483, 485, 486, 487, 488, 490 and 491, each below the table (paraphrased — no quote available because the claim is a count over 26 entries).

**Evidence:** `docs/working/questions-archive.md` and `docs/working/questions.md` (F1/Q-*.txt, extracted)

(Text from replicate 1, its claim 9; shorthand names are that replicate's own.)

---

## Claim 13: `--approved` accepts only option 1 under the exact heading and never reads the table; `--check-answer` maps [1]/[2]/[3] to keep/drop/done

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:18-19
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `approval` read whole, and `--check-answer` run on [1], [2] and open entries; [3] was read in code, not run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

`[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (scripts/build-loop.sh, `approval`, from :1989). `if (substr(s, 1, 3) == "[3]") return "done"` (scripts/lib/dev-cycle-read.sh, `OPTION_AWK`). Runs printed `keep Q-001`, `drop Q-002` and `open Q-002`, exit 0.

**Evidence:** `scripts/build-loop.sh:1980-2013`; F1/e.out, F1/h.out

(Text from replicate 1, its claim 10; shorthand names are that replicate's own.)

---

## Claim 14: "an entry with the new line passes both [checks]. An entry with no table is still read as an answer"; `seen` reads as no option

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:170, and the match table's row 8
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "none" and settled forms on well-formed files; does not cover the "not checked" form. `seen` was read in code, not run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1: "does not cover the 'not checked' form"
**Legibility-target:** for-author

`questions.sh check` printed `✓ questions: structure valid, indexes current`, exit 0, with both forms present. The table-less entry read `drop Q-002` when answered. `option()` returns `unrecognized` for any text outside 1/2/3/keep/drop/done.

**Evidence:** `F1/h.out`, F1/e.out; `scripts/lib/dev-cycle-read.sh` (`OPTION_AWK`)

(Text from replicate 1, its claim 11; shorthand names are that replicate's own.)

---

## Claim 15: Q-490, 491 and 487 claim a floor refusal that `floor` does not make; nothing else on the Q-490 and Q-491 branches is held except review files; Q-487's other named paths are gate code

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:12, docs/working/research-2026-12-22-single-live-option-entries.md:80
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four files with command D; does not establish whether these units should have been review for other reasons.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: does not hold for cc-exit-scan.sh once Q-487 merges, since its branch adds it to GATE_CODE
**Legibility-target:** for-author

`d.out` reads `ok M` for `hooks/guard-trusted-writes.py`, `devcontainer-config/init-firewall.sh`, `cc-exit-scan.sh` and `install.sh`. The only refusals on the first two branches are 6 and 8 review files. The entries' quoted words are exact.

**Evidence:** `F1/d.out`; `docs/working/questions.md` (Q-487, Q-490, Q-491)

(Text from replicate 1, its claim 12; shorthand names are that replicate's own.)

---

## Claim 16: The two briefs' quoted reasons; the Q-477 rule; 554c19a7 contained the rule and was the installed image; the newest such brief is self-merge

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:82
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief text, ancestry and the image commit in the cycle record; does not establish which skill text the filing session had loaded.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: Q-490's brief predates the install at 13:52
**Legibility-target:** for-author

- Both briefs hold "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice."
- aea56a73 is an ancestor of 554c19a7. Both entries landed at 794e9ce9, 16:20, and that iteration's record says "Image check: C 554c19a732bc on main".
- `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:34` reads `Policy: self-merge`.

**Evidence:** `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md:35`, `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:28`; `skills/dev-cycle/SKILL.md:1111-1127`

(Text from replicate 1, its claim 13; shorthand names are that replicate's own.)

---

## Claim 17: The roadmap Idea "Flag a review brief that nothing forces to review" is a check running the floor over a review brief's paths, and would not catch Q-487

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:84, and "For the dev cycle" item 4
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Idea's wording; does not establish that a build of it would work.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

"a check that runs the floor and the never globs over a review brief's paths and says when neither refuses any of them" (`docs/roadmap.md:131`). Q-487 has refused gate paths, so that check stays silent on it.

**Evidence:** `docs/roadmap.md:131`

(Text from replicate 1, its claim 14; shorthand names are that replicate's own.)

---

## Claim 18: "for a review brief `--check` prints no floor verdict and the skill gives the cycle no command that does"

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the checkout's `build-loop.sh`, run on the Q-490 brief; does not run the image copy.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

`--check` exited 0 with `ok`, `path` and `rubric` lines and no deny, refuse or floor text. The floor call sits in `srules`, skipped when not self-merge: `[[ -n "$DENY" || -z "$sm" || "$p" == "$a" ]] || srules ...` (scripts/build-loop.sh:1955). The only other caller, `scripts/approval-reask-scan.sh:272`, is not named in the skill.

**Evidence:** `F1/e.out`; `scripts/build-loop.sh:1705-1717`, `docs/working/research-2026-12-22-single-live-option-entries.md:1955`

(Text from replicate 1, its claim 15; shorthand names are that replicate's own.)

---

## Claim 19: The motive evidence is "the session's wording, not a quote"; no merge entry filed since 2026-12-15

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:76
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cycle record and the questions files at 48f27327; does not cover anything the owner said in session.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

"(the session's wording, not a quote)" (`docs/working/cycles/cycle-2026-12-14.md:597`, `docs/working/research-2026-12-22-single-live-option-entries.md:694`). The newest merge entries are Q-490 and Q-491, opened 2026-12-15. The section's "two have no open point" depends on Claim 6.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:597`; `docs/working/questions.md:533`

(Text from replicate 1, its claim 16; shorthand names are that replicate's own.)

---

## Claim 20: "Code came in by a merged side branch. … a branch other than main merged into it goes unseen"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:112`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** Medium (still true of the command; stale as a stated failure of the test)
**Verification mode:** static
**Scope:** Covers this line and the test's "unreviewed" row (`docs/working/research-2026-12-22-single-live-option-entries.md:93`) against the draft at aeeb02ee; does not establish how often side-branch merges happen.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Stale
**Replicate annotations:** none
**Legibility-target:** for-author

The line dates from b16bad91. The last commit then added to the draft:

> `docs/working/research-2026-12-22-single-live-option-entries.md:217-218`: "A merged parent that is not on the default branch counts too."

So the drafted rule now claims to cover the case listed here as one it gets wrong. Neither the test's row at `docs/working/research-2026-12-22-single-live-option-entries.md:93` nor this bullet was updated.

The draft also gives no way to see such a parent. Its merges command uses `--remerge-diff --name-only --format=`, which prints nothing for a merge with no hand resolution. A cycle running only the three commands would still miss it.

To fix, either name the check for parents in the draft and drop this bullet, or say here that the clause depends on a check the commands do not make.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:93`, `docs/working/research-2026-12-22-single-live-option-entries.md:112`, `docs/working/research-2026-12-22-single-live-option-entries.md:212-219`; `S/scr2.log` (line history)

(Text from replicate 3, its claim 17; shorthand names are that replicate's own.)

---

## Claim 21: The draft's three git commands work as written, `--sparse` is needed for d6395450, and Q-487's hand-resolved merge is found at fe2dd03c, which a later pass reviewed

**Location:** DOC (draft block; Gotchas, docs/working/research-2026-12-22-single-live-option-entries.md:304; appendix C)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 with the `log.showSignature=false` pin and `:(top)` pathspecs, from the root and a subdirectory; does not cover octopus merges.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not cover octopus merges"; r2+r3: no command detects a cleanly merged side branch
**Legibility-target:** for-author

- On d6395450, `--sparse` printed `test/auto-approve-allowed-commands.bats`; without it, nothing. Both exited 0.
- `dffa3867..b6bbb898` printed `scripts/lib/dev-cycle-read.sh`. The newest rubric's stamp is fe2dd03c itself, so from that stamp nothing prints.
- The `log` and `show --shortstat` forms work, and so does the document pathspec.

**Evidence:** `F1/m.out`

(Text from replicate 1, its claim 18; shorthand names are that replicate's own.)

---

## Claim 22: The draft block: each bullet has one meaning and none contradicts the skill or the entry grammar

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:205-246`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium (a reading of prose instructions)
**Verification mode:** static
**Scope:** Covers the block against steps 7, 8 and 10 and the Rules; does not establish how a cycle would follow it. This verdicts the submitted check, not a sentence of the doc.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: the two docs-only wordings; r3: also merged parents, and "[3] is only recorded" against step 10's capped entry
**Legibility-target:** for-author

I found no direct contradiction. The override of `Why it's yours` is explicit, the seven bullets match the seven table rows, and `docs/working/research-2026-12-22-single-live-option-entries.md:246` agrees with "it changes no verdict". Three places lack a single reading:

1. **Merged parents.** "A merged parent that is not on the default branch counts too" comes with no command that shows one (Claim 17).
2. **Docs-only `none`.** `docs/working/research-2026-12-22-single-live-option-entries.md:219-220` says "skip this point, and for the docs-only `none` write 'docs only, with no review record'". `docs/working/research-2026-12-22-single-live-option-entries.md:234-235` then gives WHAT as "none that the record shows" when there is no point. The text does not say whether the docs-only phrase replaces that wording, joins it or counts as a point. It also skips the document rule just above it for a docs-only deliverable that has no rubric.
3. **"[3] is only recorded".** `docs/working/research-2026-12-22-single-live-option-entries.md:238-239` matches Q-486's text, but step 10 does more at the cap. It files an entry: "slug `capped-STEM-N` … with options **[1] keep** … and **[2] drop**" (`skills/dev-cycle/SKILL.md`, step 10; excerpt, rest of the bullet read).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:205-246`; `skills/dev-cycle/SKILL.md:918-970`, `docs/working/research-2026-12-22-single-live-option-entries.md:1043-1050`, `docs/working/research-2026-12-22-single-live-option-entries.md:1410-1464`

(Text from replicate 3, its claim 23; shorthand names are that replicate's own.)

---

## Claim 23: Q-491 example: no point holds; the one commit after the last pass, besides the marker, changed only the research doc, the brief's status and review records

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:257-280`, "Applied to three real entries"
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commits after 0fc972f7 and the rubric's Deferred rows; does not re-review the comment's accuracy.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

After the stamp: d57fec3f (8 files, all of those kinds) and the marker e3316992. Deferred rows C2 to C4 concern the cycle's records and an existing guide, not the merged comment. The brief quote is exact.

**Evidence:** commit d57fec3f; `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:40-42` at e3316992

(Text from replicate 1, its claim 20; shorthand names are that replicate's own.)

---

## Claim 24: Q-488 example: two points; 42 changed lines in 6cfd5a3d in the skill and one test file; the skipped-reviewers effect, "never in their last"

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:266-271
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count, the files, row A20 and the absence of other Deferred limits; does not establish that A20's bound holds in practice.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

`2 files changed, 27 insertions(+), 15 deletions(-)`. A20: "each loop's terminal pass runs the full panel at k=3 and never short-circuits". The brief says review because the skill files are instruction files.

**Evidence:** `F1/c.out`, F1/h.out; `docs/working/briefs/2026-12-15-critic-report-names.md:42`

(Text from replicate 1, its claim 21; shorthand names are that replicate's own.)

---

## Claim 25: Q-462 example: 10 changed lines in 43d30b21, a comment and skill text; gate code in `scripts/dev-cycle.sh` and three other files; what the original entry said

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:273-280
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff, the gate paths and the entry's wording; does not establish why the owner chose [2].
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

`2 files changed, 5 insertions(+), 5 deletions(-)`: a header comment in `scripts/lib/rubric-check.sh` and step 9 text. Gate files: `dev-cycle.sh`, `landings.sh`, `rubric-check.sh` and the skill. The entry has "The cycle filed this removal itself", and names 43d30b21 only as where "the full suite passed".

**Evidence:** `F1/c.out`, F1/d.out; `docs/working/questions-archive.md` (Q-462)

(Text from replicate 1, its claim 22; shorthand names are that replicate's own.)

---

## Claim 26: "the cycle proposed removing this check, and no answer of yours asks for that"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:278`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the owner answers on the default branch about this check; does not establish that the owner meant to approve removing it.
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2: "does not establish that the owner meant to approve removing it"
**Legibility-target:** for-author

No answer requests the removal in so many words, and the owner did choose [2]. But the owner approved the check itself on Q-353 [1], and that entry said it would retire:

> The skill's step 4 files each listed landing as a post-hoc review item and records the count; the step removes itself after ten days of zero.

(QA:9507, inside the "What changes" bullet; whole entry read. Heading `Q-353 · merge-gate-2026-11-20-out-of-loop-landings-93e88269fbd1`, answer `Q-353: [1]`.)

So the absolute wording leaves out the one owner answer that bears on it. Precise version: "the cycle proposed removing this check; your Q-353 [1] approved a step that 'removes itself after ten days of zero', but no answer asks for the digest section to go."

This also matters for the test. A cycle applying "no owner answer asks for it" could read Q-353 [1] as settling the point. That would drop "removes" on the only real [2] the test was written around. The entry would still be flagged by "unreviewed".

**Evidence:** `docs/working/questions-archive.md:9497-9507`, `docs/working/questions-archive.md:14688`

(Text from replicate 2, its claim 25b; shorthand names are that replicate's own.)

---

## Claim 27: The three clauses' anchors, and the bats pin "line (below), and a note on each path"

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:249-253, docs/working/research-2026-12-22-single-live-option-entries.md:285
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted anchors and the pins found by grep in `test/`; does not run the suite against an edited skill.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that three kinds are all the floor refuses"
**Legibility-target:** for-orchestrator-synthesis

The anchors are at `skills/dev-cycle/SKILL.md:926-928` and `docs/working/research-2026-12-22-single-live-option-entries.md:1466-1467` ("(merge / entries marked; several open ones"). The pin is at `test/scripts/build-loop-orchestrator.bats:1595`, and the first clause would break it. No test pins the step 10 parenthesis.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md`, and the files cited in the text above

(Text from replicate 1, its claim 23; shorthand names are that replicate's own.)

---

## Claim 28: What `docs/audiences/owner.md` says: reading habits, first question, the Q-139 pain, success test, Register paragraph

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:20, docs/working/research-2026-12-22-single-live-option-entries.md:286
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the profile's text; does not establish that the profile is right about the owner.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none
**Legibility-target:** for-author

"From the question line, `If you say no` and the table alone" (:136). "The dev cycle adds the `**If you say no:**` line" (:53-54). "Is this mine to decide?" (:94). "a "why it's yours" that doesn't match the table (Q-139)" (:120).

**Evidence:** `docs/audiences/owner.md:51-55`, `docs/working/research-2026-12-22-single-live-option-entries.md:94`, `docs/working/research-2026-12-22-single-live-option-entries.md:108`, `docs/working/research-2026-12-22-single-live-option-entries.md:120`, `docs/working/research-2026-12-22-single-live-option-entries.md:136`

(Text from replicate 1, its claim 24; shorthand names are that replicate's own.)

---

## Claim 29: Gotchas: 78 files outside `docs/` for Q-480; Q-485's rubric clean with an unreviewed fix; Q-487's branch adds two GATE_CODE paths; the failure-pattern grep

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:298-305
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four facts; does not cover how the draft would re-anchor after Q-487 lands.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

- 78 files, and no non-merge commit listed for Q-480.
- aa7838c0 follows stamp 1aa2088d while the gate line reads `clean`.
- The branch's pattern ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`.
- The grep returns FP-184, FP-212 and FP-213, the last by its `ref:` only.

**Evidence:** `F1/m.out`, F1/c.out; `docs/failure-patterns.md:326`, `docs/working/research-2026-12-22-single-live-option-entries.md:354-355`

(Text from replicate 1, its claim 25; shorthand names are that replicate's own.)

---

## Claim 30: "about 45 skill lines"; "'removes' is also a judgment: Q-460 deleted a checklist step that served only a retired loop"

**Location:** docs/working/research-2026-12-22-single-live-option-entries.md:177, docs/working/research-2026-12-22-single-live-option-entries.md:104
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block's length and Q-460's diff; does not decide whether that deletion should count as "removes".
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "does not decide whether that deletion should count as 'removes'"
**Legibility-target:** for-author

The block is 42 lines, plus three clauses. Q-460's diff drops the item "*If DD was invoked within a multi-round generation/picker context*", used by "the retired self-improvement loop".

**Evidence:** `F1/m.out`; `workflows/divergent-design.md` diff at f6eabe7b

(Text from replicate 1, its claim 26; shorthand names are that replicate's own.)

---

## Claim 31: Decision 040's pruned candidates, Q-020 as the grammar's table rule, "owner call" already used by the skill

**Location:** DOC, "Criterion 3" and docs/working/research-2026-12-22-single-live-option-entries.md:194
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these three references; does not re-judge the design matrix, which is opinion.
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** none
**Legibility-target:** for-author

"[5] generated view: closure and rot unchanged." and "[11] shorter entries: wrong measure (clarity, not length)." (`docs/decisions/040-questions-doc-owner-only.md:64`, `docs/working/research-2026-12-22-single-live-option-entries.md:70`). Q-020 is named at `docs/audiences/owner.md:52`. "owner call" is at `skills/dev-cycle/SKILL.md:813` and `docs/working/research-2026-12-22-single-live-option-entries.md:1075`.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md`, and the files cited in the text above

(Text from replicate 1, its claim 27; shorthand names are that replicate's own.)

---

## Claim 32: Step 7 fixes the heading, the options and `How it was reviewed`; the Rules add `If you say no`

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's ready bullets and the "Attention is the budget" rule; does not establish that past entries obeyed them.
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:951-952`: "Every merge entry, and the record under every `merged` line, has one line `**How it was reviewed:** WHAT`". `docs/working/research-2026-12-22-single-live-option-entries.md:115`: "with a line `**If you say no:** WHAT`".

**Evidence:** `skills/dev-cycle/SKILL.md:109-120`, `skills/dev-cycle/SKILL.md:915-972`

(Text from replicate 2, its claim 2; shorthand names are that replicate's own.)

---

## Claim 33: "26 merge entries … 11 gave no reason … reaches 4 of those 11. Of the 7 entries filed after it, 2 are of this kind."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with RD's table and the entry list; does not establish that a second reader would call the same 11 "no alternative".
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "does not establish that a second reader would call the same 11 'no alternative'"
**Legibility-target:** for-orchestrator-synthesis

A script over the table gives 26 rows, 11 "none" (9 before, 2 after), and 19 before / 7 after (paraphrased — no quote available because it is a tally over 26 rows).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`

(Text from replicate 2, its claim 1; shorthand names are that replicate's own.)

---

## Claim 34: Appendix commands A to D work as described

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:338-351`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers A, C and D for the entries stated in Claims 7, 8 and 10; B was run for Q-477, Q-480 and the seven after-entries.
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none
**Legibility-target:** for-orchestrator-synthesis

- All ran at exit 0, 2026-12-22 01:08 UTC.
- A printed 26 headings.
- D works with `ROOT_REAL`, `source`, `resolve_main` and `floor PATH STEM STATUS` as written.
- B gives "before" for Q-477 and Q-480 and "after" for the other seven.

**Evidence:** `LOGS/log-counts.txt`, `LOGS/log-c.txt`, `LOGS/log-floor.txt`

(Text from replicate 2, its claim 30; shorthand names are that replicate's own.)

---

## Claims Requiring Attention

### Incorrect

- **Claim 6**: "(Q-486's rubric also defers a wording row and a token-saving row, which I do not count as limits.)"

### Stale

- **Claim 20**: "Code came in by a merged side branch. … a branch other than main merged into it goes unseen"

### Mostly Accurate

- **Claim 8**: "Over the 26 entries it would read "none" 5 times and name open points 21 times, in 13 different combinations of the table's labels."
- **Claim 11**: "The other pre-bound five (Q-441, Q-442, Q-445, Q-460, Q-469) were held by a path rule, so the same work would be filed again today"
- **Claim 22**: The draft block: each bullet has one meaning and none contradicts the skill or the entry grammar
- **Claim 26**: "the cycle proposed removing this check, and no answer of yours asks for that"

### Unverifiable

- None.

## Escalations

- `docs/working/research-2026-12-22-single-live-option-entries.md:100` (r1, r3; to orchestrator): the "limit" wording that Q-486's rows fail is also in the draft a later unit will copy.
- `docs/working/research-2026-12-22-single-live-option-entries.md:112` (r3; to orchestrator): the draft counts a merged side branch and shows no way to find one.
- `docs/working/research-2026-12-22-single-live-option-entries.md:226` (r2; to orchestrator): "no owner answer asks for it" can be read as met by Q-353 [1], on the only real [2] case.

All three were handled by the orchestrator: rubric rows A24, A25 and A28.

## Verdict stability

34 clusters; the reporting replicates agreed on 30 and disagreed on 4. Agreement: 88%.

- Claim 11: r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
- Claim 20: r1=Mostly accurate · r2=— · r3=Stale
- Claim 22: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 26: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
