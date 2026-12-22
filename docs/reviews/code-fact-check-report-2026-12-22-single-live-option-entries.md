Commit: a4b6d300

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-single-live-option-entries (claude-workflows)
**Scope:** branch diff `48f27327...a4b6d300`: `docs/working/research-2026-12-22-single-live-option-entries.md` (all 323 lines), k=1 loop pass
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 28
**Summary:** 23 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Shorthand:
- DOC = `docs/working/research-2026-12-22-single-live-option-entries.md`.
- ARCH = `docs/working/questions-archive.md`; LIVE = `docs/working/questions.md`. Neither differs from 48f27327.
- SKILL = `skills/dev-cycle/SKILL.md`.
- FC1 = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/fc1`.

Captured runs (cwd is the worktree unless stated):
- **R1**: `bash FC1/run.sh FC1 > FC1/run.out`, exit 0, 2026-12-22T00:39:22Z. For all 26 entries it runs `floor` on every changed path except the brief, then command C for each rubric.
- **R2**: an inline block written to `FC1/checks.out`, 2026-12-22T00:41:51Z. It holds the individual commands named in the claims below. Exits are printed for the git and `floor` calls. The exit line after `counts` is blank, because the shell was zsh.
- **R3**: scratch repo `FC1/repo`, output in `FC1/scratch.out`, 2026-12-22T00:41:16Z, both exits 0.

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "26 merge entries were opened since 2026-12-09 … `counts --since 2026-12-09` agrees … (Its 23 answered and 22 first options also count entries opened earlier.)"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:10`, `:32`, `:312-317`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers command A's count and the `counts` merge row; does not establish which earlier entries make up the two extra answers.
**Legibility-target:** for-automated-gate

Command A piped to `wc -l` prints 26. `scripts/questions.sh counts --since 2026-12-09` prints `| merge | 26 | 23 | 22 | 0 | 4 |` (`FC1/checks.out`).

**Evidence:** R2 (`FC1/checks.out`)

---

## Claim 2: "Step 7 ("Collect") … writes a merge entry for a review brief's ready branch, and for a self-merge brief whose paths the gate refuses. It fixes the heading, the options … and the line `How it was reviewed`. The Rules bullet "Attention is the budget" adds `If you say no`."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the skill text instructs; does not establish that every cycle followed it.
**Legibility-target:** for-author

- `skills/dev-cycle/SKILL.md`, step 7: "A refusal of the paths … falls through to review: a merge entry as below", and "Options **[1] merge**, **[2] drop**, **[3] changes needed** … and [4] for a loop's pick (below)".
- `skills/dev-cycle/SKILL.md:115`: "with a line `**If you say no:** WHAT`".

**Evidence:** `skills/dev-cycle/SKILL.md:114-116`, `:845-970`

---

## Claim 3: "`Why it's yours` comes from the global instructions' entry grammar ("omit if obvious") and sits below the table. In the 26 entries it appears in 8: Q-477 and the 7 filed after aea56a73."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 26 listed entries; does not cover earlier ones (Q-380 and Q-400 carry the line too, Q-380 above its table).
**Legibility-target:** for-author

- `global-instructions/CLAUDE.md:247`: "- **Why it's yours:** <what only the user can decide — omit if obvious>".
- The line is in Q-477, 483, 485, 486, 487, 488, 490 and 491, and in no other of the 26 (paraphrased — no quote available because the claim covers absence in 18 entries).

**Evidence:** `global-instructions/CLAUDE.md:247`, `docs/working/questions-archive.md:15667`, `docs/working/questions.md:304-578`

---

## Claim 4: "`--approved` … (function `approval`) lands a merge only when the answer reads as option 1 and the entry's heading is exactly `Q-NNN · merge-STEM-SHA12` (or `merge-gate-…`). It never reads the options table."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `approval()` as a necessary condition; does not establish that it is sufficient (the gate's other refusals still apply).
**Legibility-target:** for-author

I read the whole function. Only `"keep $1") ;;` falls through the case; every other arm returns 1. Then:

```bash
[[ "$ANSWER_HEADING" == "$1 · $s" ]] \
  || { MERGE_WHY="$1 approves no merge of this tip: its heading must read …"; return 1; }
```
(`scripts/build-loop.sh`, end of `approval()`, which starts at `:1989`.) `s` is `merge-` or `merge-gate-`, plus `${VERDICT[stem]}-${VERDICT[tip]:0:12}`. No line of it reads a table.

**Evidence:** `scripts/build-loop.sh:1980-2015`, `:3230`

---

## Claim 5: "`--check-answer` maps `[1]`, `[2]`, `[3]` to keep, drop, done whatever the table says."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recorded answers in closed entries, with and without a table; does not cover answers-file or range lines.
**Legibility-target:** for-author

Command: `bash scripts/dev-cycle.sh --check-answer Q-901 Q-902 Q-903 Q-904`, cwd `FC1/repo`, exit 0. It printed `keep Q-901`, `drop Q-902`, `keep Q-903` and `done Q-904`. Q-903 has no table, and Q-904's table has no [3] row.

**Evidence:** R3 (`FC1/scratch.out`), `scripts/dev-cycle.sh:243`, `scripts/lib/dev-cycle-read.sh:1532`

---

## Claim 6: "The owner's reader profile …: they read the question line, the table and the recommendation, skip evidence lists, and ask first "Is this mine to decide?". One of its listed pains is a "why it's yours" that does not match the table (Q-139)."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:20`, `:188`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the profile's words; does not establish line 188's use of Q-139 for two "why me" lines disagreeing (the profile's Q-139 pain is the why-line against the table).
**Legibility-target:** for-author

`docs/audiences/owner.md`, Archetype 1: "The question line, the options table and the recommendation. They skip evidence lists", "Is this mine to decide?", and "a "why it's yours" that doesn't match the table (Q-139)".

**Evidence:** `docs/audiences/owner.md` (Archetype 1; bare path, the section was read whole)

---

## Claim 7: The table's Answer and Filed columns, and "21 answered (20 [1], one [2]), 5 open"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:36-65`, `:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 26 rows; does not cover when each brief, as opposed to each entry, was written.
**Legibility-target:** for-orchestrator-synthesis

- **Answers:** the answer line of each answered entry reads `[1]`, except Q-462: `Q-462: [2] (from docs/human-author/answers-12-14-26.txt:7)`. Q-486, 487, 488, 490 and 491 are OPEN.
- **Filed:** I ran command B for each heading's adding first-parent commit. 19 are before aea56a73 (the last is db4fc926, Q-480) and 7 are after (the first is 09be70c8, Q-483) (paraphrased — no quote available because it is 26 separate history lookups).

**Evidence:** `docs/working/questions-archive.md:13423-16035`, `docs/working/questions.md:304-578`

---

## Claim 8: The table's "Real alternative" and "Open points found" columns

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** `gate` and `unreviewed` cells are mechanically confirmed for all 26; `pick`, `removes` and "real alternative" cells are a reading I find defensible for each, not a measurement; does not establish that the points listed are complete (the doc says so), and see Claim 14 for Q-465.
**Legibility-target:** for-orchestrator-synthesis

- **unreviewed:** command C against each branch's newest rubric lists a commit for exactly Q-450, 453, 462, 464, 471, 483, 485, 487, 488 and 490. Those are the ten rows so marked.
- **gate:** `open`, `stale` or `unread` lines appear only in Q-453, 468, 483 and 487. Those are the four rows so marked.
- **Requested sample:**
  - Q-442: none.
  - Q-450: adc3f68e.
  - Q-462: 43d30b21, and the cycle's own removal.
  - Q-464: 19b702d5. Its [3] reads "for example to restore the five reports under their old text".
  - Q-480: none.
  - Q-483: two stale lines, 7de62b97 and 6c54e869, and change C17.
  - Q-486: none. A1 was deferred by Q-484 [2].
  - Q-488: 6cfd5a3d.
  - Q-490: 333e29d8.
  - Q-491: none.

  All match.

**Evidence:** R1 (`FC1/run.out`), `docs/working/questions-archive.md:13423-16035`, `docs/working/questions.md:304-578`

---

## Claim 9: "No real alternative: 11 of 26. That is 9 of the 19 filed before the bound and 2 of the 7 after"; "it would read "none" 7 times and name open points 19 times"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:70`, `:10`, `:172`, `:179`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the table's rows add up; does not establish that each underlying judgment is right (Claims 8 and 14).
**Legibility-target:** for-automated-gate

- "None" in the alternatives column: Q-441, 442, 445, 460, 465, 466, 467, 469 and 480 before (9), Q-486 and 491 after (2).
- "None" in the points column: Q-442, 460, 465, 466, 480, 486 and 491 (7), which leaves 19.

(Paraphrased — no quote available because it is a tally over DOC:40-65.)

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:40-65`

---

## Claim 10: "The bound reaches 4 of the 11: Q-465, Q-466, Q-467 and Q-480, which were review by choice with no other rule holding the work. The other pre-bound five … were held by a path rule"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the briefs' stated reasons and `floor` on each branch's paths as built; does not establish what a self-merge brief for the same work would name its review files today.
**Legibility-target:** for-author

**What holds.**
- All four briefs carry a `review by choice:` sentence.
- The other five are held by path: `questions.sh` for Q-441 and Q-445, another branch's rubric for Q-442, `workflows/` and decision 012 for Q-460, and `skills/code-review/SKILL.md` for Q-469.

**What is imprecise.** "No other rule holding the work" is not true of the branches as built. For Q-466, `floor` refuses five modified shared records:

```
floor:review M docs/reviews/code-fact-check-report-r1.md
… -r2.md, -r3.md, code-fact-check-report.md, code-fact-check-submitted-claims.md
```

- The entry says so itself: "this branch rewrites `docs/reviews/code-fact-check-report.md`, its `-r1` to `-r3` copies …, which hold an earlier unit's reports on main" (`docs/working/questions-archive.md:15307`). That is the same rule that holds Q-442.
- All four branches also add review files named after the branch or date, not the brief stem, and `floor` refuses those (13, 8, 10 and 12 refused review paths, counting Q-466's five).
- The doc makes this exception for Q-490 and Q-491 at line 80, but not here.

**Precise version:** "with no rule but the review-file naming one holding the work (Q-466 also rewrote five shared report files)". The conclusion that the bound removes these four still looks right, since fact-check reports have had per-review names since 9e746c8f.

**Evidence:** R1 (`FC1/run.out`), `docs/working/questions-archive.md:15307`, `scripts/lib/dev-cycle-read.sh:1049-1054`, `:1090-1110`

---

## Claim 11: "All merge entries so far: 148 answered, 144 with [1] … The four others are Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2]."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:72`, `:269`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `counts` tool's classification and the four exceptions; does not re-read all 144 [1] answers by hand.
**Legibility-target:** for-automated-gate

`scripts/questions.sh counts --since 2026-01-01` prints `| merge | 153 | 148 | 144 | 0 | 8 |`. Of the merge entries with a plain `Q-NNN:` answer line, a separate parse finds a non-[1] answer only in those four.

**Evidence:** R2 (`FC1/checks.out`), `docs/working/questions-archive.md:7010`, `:10615`, `:12023`, `:14680`

---

## Claim 12: "The bound did not remove most of these entries. The 5 now open … one of them has a settled gap, one has nothing open and three have an open point. The evidence … is second-hand … No merge entry has been filed since 2026-12-15"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited records and the entry dates; does not establish what the owner experiences.
**Legibility-target:** for-author

- `docs/working/cycles/cycle-2026-12-14.md:597`: "(the session's wording, not a quote)".
- `docs/working/dd-question-entry-beliefs.md:7`: "On a brief reading, the owner cannot see what decision most of them hold."
- No entry in either file has an `Opened:` date after 2026-12-15 (paraphrased — no quote available because the claim covers absence of matching lines).

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:597`, `docs/working/dd-question-entry-beliefs.md:7`, `:46`

---

## Claim 13a: "Both entries say "Paths self-merge's floor refuses" … It returns "not refused" for both files. Nothing else on those two branches is held except review files, which are named after the branch rather than the brief."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:80`, `:323`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` with main's instruction files at 7fb27fa6 plus the never glob; does not run `--merge` end to end.
**Legibility-target:** for-orchestrator-synthesis

I ran command D as the appendix describes. Output: `hooks/guard-trusted-writes.py exit 1` and `devcontainer-config/init-firewall.sh exit 1`, both with an empty `FLOOR_WHY` (exit 0 would mean refused). The other paths refused are 6 and 8 `review` ones. Three of Q-491's are named by neither branch nor stem exactly, for example `security-review-2026-12-15-firewall-residual-gradle-final.md`. That does not change the finding.

**Evidence:** R1 (`FC1/run.out`), R2 (`FC1/checks.out`), `docs/working/questions.md:498`, `:546`, `docs/dev-cycle.md:11`

---

## Claim 13b: "two open entries, Q-490 and Q-491, say the self-merge floor refuses their files. The gate's own `floor` function does not refuse them."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:12`, `:284`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the list of open entries with this slip is complete; does not change the finding about the two named.
**Legibility-target:** for-author

True of the two named, but a third open entry has the same slip in part. Q-487 says: "the paths self-merge's floor refuses (the gate's own code: …; and two enforcement files, `devcontainer-config/cc-exit-scan.sh` and `devcontainer-config/install.sh`)" (`docs/working/questions.md:387`). `floor` returns not refused for both:

```
devcontainer-config/cc-exit-scan.sh exit 1
devcontainer-config/install.sh exit 1
```

- Q-487 is still correctly a review entry, because its other paths are gate code.
- Its branch would add `cc-exit-scan.sh` to GATE_CODE, but main's gate does not have that yet.

**Precise version:** name Q-487 as a third, partial case, and add it to "For the dev cycle" item 2.

**Evidence:** R2 (`FC1/checks.out`), `docs/working/questions.md:387`, `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 14: "Their briefs say "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice". But the rule the owner approved in Q-477 [1] … Q-477's entry named `hooks/` … The rule was already in the installed image (554c19a7) when both entries were filed. The newest brief on such a file … is self-merge."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers when the entries were filed; does not establish that the rule was installed when Q-490's brief chose review: that brief was added at caba75bb (12:57 -0800), before 554c19a7 (13:22), though after aea56a73 reached main.
**Legibility-target:** for-author

- **Briefs:** line 35 of the guard brief and line 28 of the firewall brief both hold the quoted words. Each continues "which needs the live-verify trailer and the owner's merge review".
- **Q-477:** "a unit that changes a file run on your host (`hooks/`, `devcontainer-config/install.sh`) is no longer held for your read because of what it touches."
- **Ancestry:** `git merge-base --is-ancestor aea56a73 554c19a7` succeeds. Both entries were filed at 794e9ce9 (16:20 -0800).
- **Newest brief:** `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:34` reads `Policy: self-merge`.

**Evidence:** `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md:35`, `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:28`, `docs/working/questions-archive.md:15667-15690`, `skills/dev-cycle/SKILL.md:1066-1130`

---

## Claim 15: "The test finds nothing open on 7 entries (Q-442, Q-460, Q-465, Q-466, Q-480, Q-486, Q-491), and my reading of the text agrees on all 7. It flags 4 entries I read as having no alternative"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:99`, `:179`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers applying the doc's own six-point test to the seven; does not establish how a cycle would apply "residual".
**Legibility-target:** for-author

Six of the seven hold up. Q-465 does not on the test's own wording. The `pick` point holds when "the marker names a pick, a departure from the brief, or a defect or residual it leaves" (DOC:92). Q-465's marker says:

> One amber (a comment-only gap in the quoted probe script) re-fired after a fix and was acknowledged rather than fixed at the cap.

(`docs/working/questions-archive.md:15272-15273`.) That is a defect the unit leaves, named in the marker.

- Read strictly, the split is 6 "none" and 20 named, with 5 extra flags rather than 4.
- The point is trivial, so either the count needs correcting or the test needs a floor for trivial residuals. The draft bullet in the skill text (DOC:208-209) has the same ambiguity.
- The error is on the over-flagging side, which the doc says it prefers.

**Evidence:** `docs/working/questions-archive.md:15256-15278`, `docs/working/research-2026-12-22-single-live-option-entries.md:92`, `:208-209`

---

## Claim 16: "Of the four merge entries ever answered with something other than [1], none would read "none": Q-288 names a numbering clash and suggests [3] itself …, Q-380 advises against merging …, Q-400 has three open rows, and Q-462 removes a check."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:99`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the four entries contain and that one point holds for each; does not establish predictive value (the doc says the points were written knowing these cases).
**Legibility-target:** for-orchestrator-synthesis

- Q-288: "If you approve both, answer this one **[3]** with "renumber to FP-182 and FP-183 after Q-287"".
- Q-380: "**My read: do not merge it as it stands.**"
- Q-400: `rubric …: open … A10 amber`, and the same for A11 and A13.
- Q-462: "Merge the removal of the out-of-loop landings check".

**Evidence:** `docs/working/questions-archive.md:7010-7055`, `:10615-10728`, `:12023-12072`, `:14680-14742`

---

## Claim 17: "the personal detail Q-467 reported in a branch's history"; "an approval at an earlier tip whose code has since changed (Q-487)"; "Q-484 [2] chose to defer its gap"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:97`, `:107`, `:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entries' text; does not check the branch history Q-467 describes.
**Legibility-target:** for-author

- Q-467: "an early commit on the branch, 27d7c4e4, named your subscription tier and a personal plugin name. … they stay in this repo's history".
- Q-487: "An approval names one tip, and this one's code differs."
- Q-486: "left for a follow-up unit, as your Q-484 [2] answer ("merge now, fix later") chose".

**Evidence:** `docs/working/questions-archive.md:15364-15423`, `docs/working/questions.md:304-429`

---

## Claim 18: "decision 040's list. Carried forward from 040: `[11] shorter entries` ("wrong measure: clarity, not length") and `[5] generated view`."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two cited rows; the quoted reason is lightly repunctuated.
**Legibility-target:** for-author

- `docs/decisions/040-questions-doc-owner-only.md:70`: "- [11] shorter entries: wrong measure (clarity, not length)."
- `:64`: "- [5] generated view: closure and rot unchanged."

**Evidence:** `docs/decisions/040-questions-doc-owner-only.md:64`, `:70`

---

## Claim 19: The constraint glosses (H2, H3, H4, S3, S4, S5, S8, S10)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:25`, `:137-142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each short gloss matches its line; does not judge the match table's ratings.
**Legibility-target:** for-author

`docs/constraints.md:12`: "H4: An LLM judgment is a detector, never an enforcement primitive"; `:6`: "H2: A gate or boundary fails closed and loudly". The other six match too (paraphrased — no quote available because they are six separate one-line glosses).

**Evidence:** `docs/constraints.md:6-23`

---

## Claim 20: "an entry with the new line passes both. An entry with no table is still read as an answer … A batch entry's answer is read too, but `approval` compares the whole heading, so it approves no tip"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:164`, `:261`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `questions.sh check` and `--check-answer` on four scratch entries; the `approval` half is from reading, as the doc itself says.
**Legibility-target:** for-automated-gate

I reproduced it. `bash scripts/questions.sh check` in `FC1/repo` exits 0 with "structure valid, indexes current". `--check-answer` reads the entry with the new line, the one with no table and the batch-headed one. No script reads `Why it's yours` either: among `test`, `scripts`, `skills`, `global-instructions`, `guides` and `workflows`, the string is only in `global-instructions/CLAUDE.md` (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** R3 (`FC1/scratch.out`), `scripts/build-loop.sh:1989-2015`

---

## Claim 21: The draft's git commands work as written

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:204-207`, `:216`, `:321`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `log` and `show --shortstat` with those pathspecs under `git -c log.showSignature=false`; does not cover a wrong but valid STAMP (the doc names that risk).
**Legibility-target:** for-orchestrator-synthesis

- `git -c log.showSignature=false log --first-parent --no-merges --format=%h 258c310c..8386920a -- ':(top)' ':(top,exclude)docs/'` prints `6cfd5a3d`, exit 0.
- The same over `0f07c52a..2461f5f8` prints `43d30b21`, exit 0.
- An unknown STAMP exits 128, which the draft turns into "not checked".
- The skill's `--literal-pathspecs` pin, which would break `:(top)`, applies only to `add`, `mv` and `rm` ("`add`, `mv` and `rm` run as `git --literal-pathspecs -C PATH add -- FILE…`", `skills/dev-cycle/SKILL.md`, "The orchestrator's git").
- A rubric's first line is `Commit: <reviewed HEAD short SHA>` (`skills/code-review/references/rubric.md:20`), so STAMP is readable.

**Evidence:** R2 (`FC1/checks.out`), `skills/dev-cycle/SKILL.md:88-104`, `skills/code-review/references/rubric.md:20`

---

## Claim 22: The draft is consistent with the rest of the skill and the grammar, and its insertion points exist

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:195-229`, `:261`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers contradictions with step 7, step 10, the Rules and the global grammar; does not establish that every bullet has one meaning (Claim 15 on "residual", Claim 23 on REASON).
**Legibility-target:** for-orchestrator-synthesis

- Dropping the why-line is allowed: the grammar says "omit if obvious" (`global-instructions/CLAUDE.md:247`).
- "The `**How it was reviewed:**` line (below), and a note on each path" is in step 7.
- "a plain line on what each asks" is in the final-message paragraph (`skills/dev-cycle/SKILL.md:1466`), inside step 10. The existing text there continues "(merge entries marked; …", so the new clause gives two parentheses in a row.
- The draft's rule on settled points matches "One decision per entry", which already has an owner answer quoted "with its PATH:LINE".

**Evidence:** `skills/dev-cycle/SKILL.md:121-148`, `:924-927`, `:1466-1468`, `global-instructions/CLAUDE.md:247`

---

## Claim 23: Applied to Q-491: "you are asked because the brief chose review … No gate rule holds these paths."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:238`, with the REASON rule at `:217-222`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the worked example follows from the drafted rule on Q-491's paths (the same applies to Q-490); does not dispute that the firewall file itself is not held.
**Legibility-target:** for-author

The substance is right for `init-firewall.sh`. "No gate rule holds these paths" is not literally true of the branch: `floor` refuses its 8 review files (R1: `review-refused: 8`), as the doc says at line 80. The gate's reason is:

```bash
review) echo "a review record (only an added review named STEM.md or NAME-STEM.md lands)" ;;
```
(`scripts/lib/dev-cycle-read.sh:1121`; excerpt ends inside `floor_why()`, rest read.)

- The drafted REASON list includes "a record or another unit's file the floor refuses". Its fallback, "the brief chose review: WHY; no gate rule holds these paths", applies only "When no rule holds a path".
- A cycle applying the draft literally to Q-491 would therefore name a review-record rule, not the wording in the example.

**Precise version:** have the draft say to leave the branch's own review files out of REASON.

**Evidence:** R1 (`FC1/run.out`), `scripts/lib/dev-cycle-read.sh:1049-1054`, `:1108-1126`

---

## Claim 24: "42 changed lines that no review pass has read (6cfd5a3d, in `skills/code-review/SKILL.md` and one test file)"; "10 changed lines came after the last review pass (43d30b21, a comment and skill text)"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:245`, `:252`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines outside `docs/`; 6cfd5a3d also changes a research doc, which the count leaves out by rule.
**Legibility-target:** for-automated-gate

- `git show --shortstat … 6cfd5a3d`: "2 files changed, 27 insertions(+), 15 deletions(-)", which is 42.
- `43d30b21`: "2 files changed, 5 insertions(+), 5 deletions(-)", which is 10: the header comment of `scripts/lib/rubric-check.sh`, and skill step 9.

**Evidence:** R2 (`FC1/checks.out`)

---

## Claim 25: "The original Q-462 said "The cycle filed this removal itself" below its "If you say no" line, and did not mention 43d30b21."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:254`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** The second half carries the verdict; the first half (the quoted sentence and its place) is right, at `docs/working/questions-archive.md:14688`.
**Legibility-target:** for-author

The entry does mention 43d30b21:

> The loop reports the full suite passed at 43d30b21 (2849 of 2849).

(`docs/working/questions-archive.md:14696`.) What it left out is that this commit came after the last review pass and that no pass read it. Its `How it was reviewed` line says only "0 red and 9 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3".

**Fix:** "and named 43d30b21 only as the commit the test suite passed at, not as unreviewed". The point the example makes survives.

**Evidence:** `docs/working/questions-archive.md:14688`, `:14696`, `:14704`

---

## Claim 26: "What would have to change": the file list, the pinned phrase, owner.md's success test

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:256-261`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three files named and the pin; does not run the suite against an edited skill.
**Legibility-target:** for-orchestrator-synthesis

- `test/scripts/build-loop-orchestrator.bats:1595` pins `"the ${q}**How it was reviewed:**$q line (below), and a note on each path"`. The new clause falls inside that phrase, so the pin breaks as stated.
- I found no pin on "what each asks" in that file.
- `docs/audiences/owner.md`: "From the question line, `If you say no` and the table alone, they can answer with a bare option number."
- SKILL matches GATE_CODE through `^skills/dev-cycle/`.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1595`, `docs/audiences/owner.md` (Archetype 1, "Success test"), `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 27: "Failure-pattern grep: FP-184, FP-212, FP-213", with the glosses

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:273-276`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command's hits and each gloss; does not search for other relevant patterns.
**Legibility-target:** for-automated-gate

The command returns exactly lines 326 (FP-184), 354 (FP-212) and 355 (FP-213). FP-213 matches only in `ref:docs/working/research-2026-12-15-bound-review-by-choice.md`. FP-212 reads "dev-cycle-marked-eight-briefs-review-by-choice". FP-184 reads "no-questions-file-branch-read-as-nothing-open".

**Evidence:** R2 (`FC1/checks.out`), `docs/failure-patterns.md:326`, `:354-355`

---

## Claim 28: "Q-485's rubric reads clean while its last fix came after the last pass"; "78 files for Q-480, none from the loop's own commits"; "Q-487's branch adds two paths to GATE_CODE and edits the same skill file"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:277-279`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The 78 is files outside `docs/` (the whole diff is 199 files), a qualifier the doc leaves implicit.
**Legibility-target:** for-author

- **Q-485:** its gate line is `clean … 1 red and 26 amber rows, none open`, while command C lists aa7838c0.
- **Q-480:** `git diff --name-only 67c7415b 822bfd9a -- ':(top)' ':(top,exclude)docs/' | wc -l` prints 78, and the first-parent log over the same paths prints nothing.
- **Q-487:** b6bbb898's GATE_CODE adds `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (line 1064 of `scripts/lib/dev-cycle-read.sh` at that tip), and the branch changes `skills/dev-cycle/SKILL.md`.

**Evidence:** R1 (`FC1/run.out`), R2 (`FC1/checks.out`), `scripts/lib/dev-cycle-read.sh:1063`

---

## Claims Requiring Attention

### Incorrect
- **Claim 25** (`docs/working/research-2026-12-22-single-live-option-entries.md:254`): Q-462's entry does mention 43d30b21 (`questions-archive.md:14696`), as the commit the suite passed at. Say it did not say the commit was unreviewed.

### Stale
- None.

### Mostly Accurate
- **Claim 10** (`docs/working/research-2026-12-22-single-live-option-entries.md:71`): "no other rule holding the work" leaves out the review-file rule. Q-466's branch rewrites five shared reports the floor refuses.
- **Claim 13b** (`docs/working/research-2026-12-22-single-live-option-entries.md:12`, `:284`): Q-487 has the same floor slip in part (`questions.md:387` lists `cc-exit-scan.sh` and `install.sh`). Add it.
- **Claim 15** (`docs/working/research-2026-12-22-single-live-option-entries.md:99`, `:179`): Q-465's marker names an acknowledged, unfixed amber, so `pick` holds on the test's own wording. Correct the 7, 4 and 19, or narrow "residual" in the test and the draft bullet.
- **Claim 23** (`docs/working/research-2026-12-22-single-live-option-entries.md:238`, `:217-222`): the floor refuses Q-491's branch-named review files, so the drafted REASON rule does not produce the example's wording. Exclude the branch's own review files in the draft.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a code-fact-check report (standard schema, k=1 loop pass) covering all eight "claims that particularly need checking" and any other checkable claim.
- **Answered:** all eight. Item 1: Claims 1, 7, 9, 10, 11. Item 2: 7, 8. Item 3: 4, 5, 13a. Item 4: 13a, 13b, 14. Item 5: 16. Item 6: 26. Item 7: 3, 18, 24, 27, 28. Item 8: 15, 21, 22, 23.
- **Out of scope:** the quality of the pick, the match-table ratings, the effort estimates, and an end-to-end `--merge` run.
- **Escalate:** Claim 25 needs a text fix. Claims 15 and 23 matter beyond this doc because the same wording is in the drafted skill text.
- **Decisions I made:** I skipped the hallucination-log step, because the repo is read-only for this review and the one Incorrect verdict is a misreading, not a fabricated symbol. Split claims 13a and 13b count as one in the total and as two in the verdict tally by severity: 13 counts under "mostly accurate".
- **Cleanup:** no process of mine is running, and the worktree has no changes. Scratch output stays in FC1.
