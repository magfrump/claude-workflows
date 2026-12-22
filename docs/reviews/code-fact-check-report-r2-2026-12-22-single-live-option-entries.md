Commit: b16bad91

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-single-live-option-entries
**Scope:** `git diff 48f27327...HEAD`, one file: docs/working/research-2026-12-22-single-live-option-entries.md at b16bad91 ("the doc" below)
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 28 (Claim 8 split into 8a and 8b)
**Summary:** 24 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Nothing is Incorrect. The one item that affects the later build is Claim 24: the drafted ban on naming the floor sits badly with an existing step 7 instruction. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Provenance for executed claims.** Every command ran with the checkout root as cwd, except `probe.sh`, which ran in a fresh scratch repo. All ran on 2026-12-22 between about 00:50Z and 00:56Z. The scripts and most captured output are in `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/r2/` (called R below). The git status checks after the probes were empty, and no probe process is left running. The `questions.sh counts` runs and the outputs of `x.py`, `e.sh` and `f.sh` went to my terminal only, not to a file. Where a claim rests on those, I say so.

---

## Claim 1: "26 merge entries were opened since 2026-12-09 … 21 answered (20 [1], one [2]), 5 open"; 19 before and 7 after the bound

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:10`, `:32`, `:69-70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the entry list, answers and before/after split at 48f27327; does not establish the "real alternative" reading, which is the author's judgment.
**Legibility-target:** for-orchestrator-synthesis

I parsed both questions files independently and found 26 headings. For each, I found the first-parent commit that added the heading and tested it against aea56a73: Q-441 to Q-480 are before (19), and Q-483, 485, 486, 487, 488, 490 and 491 are after (7). Q-462 is `Q-462: [2] (from docs/human-author/answers-12-14-26.txt:7)`, the only answer that is not [1].

**Evidence:** `docs/working/questions-archive.md`, `docs/working/questions.md`; command `python3 -I R/x.py R`, exit 0 (list printed to terminal; extracted entries saved as `R/Q-NNN.md`)

---

## Claim 2: "`Why it's yours` … In the 26 entries it appears in 8: Q-477 and the 7 filed after aea56a73"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence of the string in the 26 entries; does not establish anything about older entries.
**Legibility-target:** for-orchestrator-synthesis

The string occurs in exactly those 8 entries (paraphrased — no quote available because this is a presence count over 26 entries).

**Evidence:** `R/Q-NNN.md`; command as Claim 1

---

## Claim 3: "The gate's own `floor` function does not refuse any of them" (Q-487's two files, Q-490, Q-491)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:12`, `:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` on main 7fb27fa6 for every changed path of the three branches, plus the `workflows/` never line; does not establish floor behavior after Q-487 merges, when its branch adds `cc-exit-scan.sh` to GATE_CODE.
**Legibility-target:** for-orchestrator-synthesis

`floor` returned 1 with an empty reason for `hooks/guard-trusted-writes.py`, `devcontainer-config/init-firewall.sh`, `devcontainer-config/cc-exit-scan.sh` and `devcontainer-config/install.sh`.

- On Q-490 and Q-491, the only refusals are review files (6 and 8) and the brief itself. The brief's own Status change is judged by the caller: "the caller judges the brief's own Status change before this" (`scripts/lib/dev-cycle-read.sh`, comment above `floor`).
- Q-487 also has 6 `gate` paths and `skills/dev-cycle/SKILL.md`, so it is rightly a review entry.
- The entries do say what the doc quotes: "Paths self-merge's floor refuses, so this is review either way" (Q-490 and Q-491).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `scripts/lib/dev-cycle-read.sh:1090-1107`, `docs/dev-cycle.md:11`; `bash R/floor.sh`, exit 0, output `R/floor.out`

---

## Claim 4: what `approval` and `--check-answer` do

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:18-19`, `:170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the whole of `approval`, and the parts of `check_answer` I read; does not establish every skip row of `check_answer`.
**Legibility-target:** for-orchestrator-synthesis

`approval` accepts only `"keep $1") ;;` and then requires `[[ "$ANSWER_HEADING" == "$1 · $s" ]]`, where `s` is `merge-` or `merge-gate-` plus STEM-SHA12 (`scripts/build-loop.sh:1989-2008`; excerpts, enclosing `approval()` read to its end). Drop and done are refused as "option 2" and "option 3". No line of it reads the options table. The whole-heading comparison also supports the statement that a batch entry approves no tip.

**Evidence:** `scripts/build-loop.sh:1989-2008`, `scripts/lib/dev-cycle-read.sh:1532-1620`

---

## Claim 5: what the owner's reader profile says

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the profile's wording; does not establish that the owner actually reads this way.
**Legibility-target:** for-orchestrator-synthesis

`docs/audiences/owner.md`, archetype 1, says: "The question line, the options table and the recommendation. They skip evidence lists", "Is this mine to decide?", and "a "why it's yours" that doesn't match the table (Q-139)".

**Evidence:** `docs/audiences/owner.md` (Archetype 1: the decider)

---

## Claim 6: `questions.sh counts` figures (26 opened, 23 answered, 22 first option; 148 answered, 144 with [1]; the four others)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:32`, `:72`, `:284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counter's output at this checkout and the identity of the four non-[1] answers; does not establish that the counter reads every old answer format correctly.
**Legibility-target:** for-orchestrator-synthesis

- `bash scripts/questions.sh counts --since 2026-12-09` printed `| merge | 26 | 23 | 22 | 0 | 4 |`.
- `bash scripts/questions.sh counts --since 2026-01-01` printed `| merge | 153 | 148 | 144 | 0 | 8 |`.
- My own scan found Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2] as the only `Q-NNN:` answer lines on merge entries that do not start `[1]`.

**Evidence:** `scripts/questions.sh`; output quoted here from the terminal, not saved to a file

---

## Claim 7: "No real alternative: 11 of 26. That is 9 of the 19 … and 2 of the 7"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:10`, `:70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic over the table's own rows and a plausibility read of the entries; does not establish that a second reader would agree, which the doc says itself ("one reader, not a measurement").
**Legibility-target:** for-orchestrator-synthesis

The rows marked "none" are Q-441, 442, 445, 460, 465, 466, 467, 469 and 480 (9, before) and Q-486 and 491 (2, after). For the 11, I found no unit-specific reason for [2] or [3] in the entry text that contradicts "none" (paraphrased — no quote available because it is an absence claim over 11 entries).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:40-65`, `R/Q-NNN.md`

---

## Claim 8a: "The bound reaches 4 of the 11: Q-465, Q-466, Q-467 and Q-480 … the only rule that refuses anything is the one on review files"; the other five "were held by a path rule"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the briefs' stated policy and `floor` over each branch's changed paths; does not establish that these four would have self-merged under the bound, since the review-file rule would still have refused their files as named.
**Legibility-target:** for-orchestrator-synthesis

- All four briefs carry "review by choice:". `floor` refused only review files on them (13, 8, 10 and 12) plus the brief itself.
- The others are held as stated:
  - Q-441: gate code.
  - Q-442: another branch's rubric, modified.
  - Q-445: gate code and `docs/failure-patterns.md`.
  - Q-460: three `workflows/` files and a decision record.
  - Q-469: `skills/code-review/SKILL.md`.
- Q-466 modifies exactly five shared report files (`code-fact-check-report.md`, `-r1` to `-r3`, `code-fact-check-submitted-claims.md`).

**Evidence:** `docs/working/briefs/closed/2026-12-15-permission-premises-retest.md:30` and the three sibling briefs; `R/floor.out`, `R/fl-NNN.txt`

---

## Claim 8b: "their loops named them after the branch"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the review-file names on the four branches; does not affect Claim 8a's conclusion.
**Legibility-target:** for-author

The rubrics are named after the branch, but not all the other files are. Q-466's `--check` lines list `A docs/reviews/security-review-2026-12-15.md` and `A docs/reviews/tech-debt-triage-review-2026-12-15.md` (date only). Q-467's list `code-fact-check-report-2026-12-15-mod-gap-final-r1.md` (a topic). The precise version: none of the names ends in the brief's full stem, which is what `ownfile` requires (`"$b" == "$2.md" || "$b" == *"-$2.md"`).

**Evidence:** `R/Q-466.md`, `R/Q-467.md`, `scripts/lib/dev-cycle-read.sh` (`ownfile`)

---

## Claim 9: the motive's evidence is second-hand, and no merge entry has been filed since 2026-12-15

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two cited records and filing dates; does not establish the owner's actual experience.
**Legibility-target:** for-orchestrator-synthesis

The cycle record says "(the session's wording, not a quote)" at `docs/working/cycles/cycle-2026-12-14.md:597` and `:694`. The hypothesis record says "On a brief reading, the owner cannot see what decision most of them hold" (`docs/working/dd-question-entry-beliefs.md:7`). All 7 after-bound entries have Opened 2026-12-15.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:597`, `docs/working/dd-question-entry-beliefs.md:7`

---

## Claim 10: the briefs' quoted reasons, the Q-477 rule, and the image

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes, the skill rule, ancestry, and the cycle's record that the release ran; does not independently inspect the installed image.
**Legibility-target:** for-orchestrator-synthesis

- **Briefs:** both say "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice."
- **Rule:** the skill lists "the kind of path the work changes" as not a reason, "beyond the floor" and the never line (`skills/dev-cycle/SKILL.md:1121`). The same text is in 554c19a7.
- **Q-477:** it names "(`hooks/`, `devcontainer-config/install.sh`)" as no longer held.
- **Ancestry:** aea56a73 is an ancestor of 554c19a7 (exit 0).
- **Image:** `docs/working/cycles/cycle-2026-12-15.md:635` records "Image check: C 554c19a732bc … the release ran". 554c19a7 is dated 13:22 -0800; Q-490 and Q-491 were filed at 16:20 -0800.
- **Newest brief on such a file:** `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:34` reads `Policy: self-merge`.

**Evidence:** `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md:35`, `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:28`, `skills/dev-cycle/SKILL.md:1121`

---

## Claim 11: the roadmap Idea, and "for a review brief `--check` prints no floor verdict"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:84`, `:301`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--check` on a review-policy brief and the code path; does not say deny lines are impossible there (rules every merge applies, `nrules`, still run).
**Legibility-target:** for-orchestrator-synthesis

`check_line` sets `sm=1` only when `"$pol" == self-merge`, and `srules`, the only caller of `floor` there, runs only when `sm` is set. I ran `--check` on Q-491's brief at its tip. It printed `ok`, `path` and `rubric` lines, and no floor statement, for paths the floor does refuse. The Idea reads "a check that runs the floor and the never globs over a review brief's paths and says when neither refuses any of them" and cites the Q-490 and Q-491 briefs, so Q-487 is a third case.

**Evidence:** `scripts/build-loop.sh:1705-1719`, `scripts/build-loop.sh:1893-1964`, `docs/roadmap.md:131`; `bash R/h.sh`, exit 0 (inner `--check` rc=0), output `R/h.out`

---

## Claim 12: the "Open points found" column

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:36-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers every listed point being supported and the five "none" rows holding; does not establish completeness, which the doc disclaims ("not necessarily every one that holds").
**Legibility-target:** for-orchestrator-synthesis

I ran command C for all 26 entries. Q-452 and Q-453 I did by hand, with stamps 6b5d901e and 63b878a1.

- **Unreviewed code** after the last pass: Q-450, 453, 462, 464, 471, 483, 485, 487, 488 and 490, exactly the rows marked plain "unreviewed".
- **Document rule:** Q-442, 466, 467 and 470 have deliverable changes after the pass. Q-465, 468 and 480 have none.
- **Hand-resolved merges outside the excluded folders:** none after any entry's own stamp.
- **"review" rows:** Q-453 (`open … R1 red`), Q-468 (`unread … line 25`), Q-483 and Q-487 (`stale`, 3 fix commits). All supported.
- **"departs", "limit", "pick", "removes" and "not undone":** each supported by the entry or marker text.

Points the drafted test would also name, which the column omits:
- Q-450 departs: its plan-doc edit "is outside the files the brief named".
- Q-464, Q-468 and Q-471 also match "other", since the table's own fifth column gives an entry-text reason for [3].
- Q-477 arguably matches "removes or loosens … a review".

None of these changes a "none" row or a flagged/not-flagged count. They do bear on Claim 17.

**Evidence:** `python3 -I R/c.py`, exit 0, `R/c.out`; `bash R/d.sh`, exit 0, `R/d.out`; `R/Q-NNN.md`

---

## Claim 13: "Q-486 comes out as "none": Q-484 [2] chose to defer its gap"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:100`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rubric rows A1 and A2 and the post-pass commits; does not judge whether deferring was wise.
**Legibility-target:** for-orchestrator-synthesis

The entry reads `Q-484: [2] (from docs/human-author/answers-12-15-26.txt:33)`, and its option [2] is "Merge with A1 deferred; the cycle writes a brief for the fix". The marker quoted in that entry also disclosed A2 ("A2, deferred until Step 3.5 is next edited; option [1] would fix it too"). Nothing outside `docs/` changed after the last pass.

**Evidence:** `docs/working/questions-archive.md` (Q-484), `R/c.out`

---

## Claim 14: "22 changed their own research doc after the last review pass"; Q-466 "60 changed lines … harness commands included"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers first-parent, non-merge commits after each newest rubric's `Commit:`; does not establish that each stamp is the true last pass.
**Legibility-target:** for-orchestrator-synthesis

All 26 except Q-445, 465, 468 and 480 have such a commit, which gives 22. For Q-466, 0851751c shows `1 file changed, 36 insertions(+), 24 deletions(-)`, and the diff edits the `run-all.sh` and `run-probe.sh` harness text.

**Evidence:** `R/c.out`, `R/d.out`, commit 0851751c

---

## Claim 15: 5 "none", 6 flagged without an alternative, all 15 with one flagged; "none [of the four] would read "none""

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row arithmetic and the content of Q-288, 380, 400 and 462; does not test other entries before 2026-12-09, as the doc says.
**Legibility-target:** for-orchestrator-synthesis

- Q-288: "A numbering clash to know about … answer this one **[3]**".
- Q-380: "**My read: do not merge it as it stands.**"
- Q-400: three `open … amber: 🟡 Open` rubric lines (A10, A11, A13).
- Q-462: "Merge the removal of the out-of-loop landings check".

**Evidence:** `docs/working/questions-archive.md` (those entries), `docs/working/research-2026-12-22-single-live-option-entries.md:40-65`

---

## Claim 16: "an entry with the new line passes both. An entry with no table is still read as an answer"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-491's real entry with the drafted line in place of `Why it's yours`, open and answered [1], with and without a table; does not run the batch-entry case.
**Legibility-target:** for-orchestrator-synthesis

In all four variants `questions.sh check` exited 0. `--check-answer` printed `open Q-491` when unanswered and `keep Q-491` when answered [1].

**Evidence:** `bash R/probe.sh`, all inner exits 0, output `R/probe.out`

---

## Claim 17: "it would read "none" 5 times and name open points 21 times, in 13 different combinations"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:185`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers counting over the table as printed; the 5 and 21 hold exactly, and only the 13 needs a qualifier.
**Legibility-target:** for-author

13 is right only if "unreviewed" and "unreviewed (document)" count as different points and "departs" and "limit" count separately. The test has seven points: it puts the document rule inside "unreviewed" and lists "departs, limit" as one row. Folding the document variant gives 12 combinations. Folding "departs" with "limit" as well gives 11.

The figure also rests on a column the doc calls incomplete, while this sentence says what the line "would read" (see the omissions in Claim 12). Precise version: "13 different combinations of the labels in the table above". The point being made, that the line would not be boilerplate, stands.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:36`, `:40-65`, `:90-98`

---

## Claim 18: "five of the seven points stay a judgment"; option 7 covers "5 of the 26"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:178-179`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the seven-point table; does not establish how hard the gate change would be.
**Legibility-target:** for-orchestrator-synthesis

Only "review" (the gate's `rubric` lines) and "unreviewed" (git) can be computed. The other five rest on marker, brief or entry text (paraphrased — no quote available because this is a classification of the doc's own table rows).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:90-98`

---

## Claim 19: Q-491: "the one commit after the last pass changed only the research doc"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:248`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 0fc972f7..e3316992; the "no point holds" conclusion is unaffected.
**Legibility-target:** for-author

Two commits follow the last pass: d57fec3f and the marker commit e3316992 ("handoff: ready"). d57fec3f changed eight files: five fact-check and rubric files and one security review under `docs/reviews/`, the brief's Status line, and the research doc. Precise version: "the one commit after the last pass, besides the marker, changed only review records, the brief's status and the research doc". Command C prints nothing for it, so "none" is correct. The quoted reason and the "refused (403)" description match the brief and the entry.

**Evidence:** `R/h.out`, `R/c.out`, commit d57fec3f

---

## Claim 20: Q-488 applied example (42 changed lines in 6cfd5a3d; A20; the brief's reason)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:255-260`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers, files, A20 effect and brief reason; does not judge the wording for the owner.
**Legibility-target:** for-orchestrator-synthesis

6cfd5a3d with PATHS shows `2 files changed, 27 insertions(+), 15 deletions(-)`, which is 42 lines in `skills/code-review/SKILL.md` and `test/skills/code-review-report-names.bats`. The entry's A20 text supports the limit: "it could skip the other reviewers once more. Each loop's last pass still runs every reviewer". The brief says the `SKILL.md` files "are instruction files, which the self-merge floor always refuses". The example paraphrases that as "a skill's prompt file" and leaves out the floor half, which fits the draft's own rule. I found no further point that clearly holds.

**Evidence:** `R/c.out`, `R/Q-488.md`, `docs/working/briefs/2026-12-15-critic-report-names.md:42`

---

## Claim 21: Q-462 applied example and what the original said

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:262-269`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff size, brief, marker and original wording; "no answer of yours asks for that" rests on the entry, brief and marker naming none, not on a search of every answers file.
**Legibility-target:** for-orchestrator-synthesis

- 43d30b21 with PATHS shows `2 files changed, 5 insertions(+), 5 deletions(-)`: a comment in `scripts/lib/rubric-check.sh` and text in `skills/dev-cycle/SKILL.md`.
- The brief has a bare `Policy: review` line with no reason.
- The original says "The cycle filed this removal itself" below its "If you say no" line. It names 43d30b21 only in "the full suite passed at 43d30b21 (2849 of 2849)".

**Evidence:** `R/c.out`, `R/Q-462.md`, `docs/working/briefs/closed/2026-12-15-remove-out-of-loop-check.md:27`

---

## Claim 22: the files, bats pin, owner.md passages and step 10 phrase to change; "No script changes"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:243-244`, `:274-276`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named locations and a grep for other pins or restatements; does not run the bats suite against the edited skill.
**Legibility-target:** for-orchestrator-synthesis

- **Pin:** `"the ${q}**How it was reviewed:**$q line (below), and a note on each path"` at `test/scripts/build-loop-orchestrator.bats:1595`. The inserted clause breaks it, as the doc says.
- **owner.md success test:** "From the question line, `If you say no` and the table alone".
- **owner.md Register:** "The dev cycle adds the `**If you say no:**` line".
- **Step 10:** "a plain line on what each asks (merge entries marked; several open ones …". No bats file pins that phrase.
- Within the instruction, skill, workflow, guide, audience and test trees, only the skill and `owner.md` mention "If you say no".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1595`, `docs/audiences/owner.md`, `skills/dev-cycle/SKILL.md:1466-1468`

---

## Claim 23: the draft's three git commands

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:212-218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-487's branch over 235efefa..b6bbb898, including the hand-resolved merge fe2dd03c; does not cover a side branch other than main merged in, which the doc lists as a known gap.
**Legibility-target:** for-orchestrator-synthesis

With `git -c log.showSignature=false` and PATHS:
- the commit list printed `8e60e6c2`;
- `show --shortstat` printed `3 files changed, 9 insertions(+), 2 deletions(-)`;
- the merge form printed `scripts/lib/dev-cycle-read.sh`.

All exited 0. Without PATHS, the merge form also lists `docs/reviews/override-log.md`, which matches the entry's two stated conflicts. Clean merges (Q-470, 477, 480, 485) listed no file.

**Evidence:** `bash R/d.sh`, output `R/d.out`; `R/c.out`

---

## Claim 24: in `skills/dev-cycle/SKILL.md`, "the paragraph and the two clauses above" are what has to change

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:273` (draft text at `:233-238`)
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the draft against the Rules, step 7 and step 10 of the skill; the other bullets each have one workable meaning and I found no conflict with the entry grammar.
**Legibility-target:** for-author

Two existing sentences pull against the draft, and neither is in the list of edits:

1. **The floor ban against the path note.** The draft ends: "Never state that the floor or a gate rule holds a path unless a gate line for this TIP says so." Step 7's review bullet already requires "a note on each path that is an instruction or prompt file, a dot path or gate code, which self-merge's floor would have refused" (`skills/dev-cycle/SKILL.md:926-928`). For a review brief, `--check` prints no floor line (Claim 11). Read entry-wide, the draft forbids a note that step 7 demands, for example Q-488's correct note on `skills/code-review/SKILL.md`. Read as applying to this line only, there is no conflict. The doc's Summary (`:12`) uses the narrow form, "The new line may name a gate rule only when…", but the draft sentence does not say "in this line".
2. **Quoted deny lines near the top.** REASON's first case is "the gate's `deny` lines, quoted". The Rules' "One screen" sentence says "text quoted verbatim (gate lines, a marker body; not step 7's one-line reason) goes last" (`skills/dev-cycle/SKILL.md`, "One decision per entry" bullet). A refused self-merge can also have many deny lines, while the draft asks for "one line".

**Evidence:** `skills/dev-cycle/SKILL.md:121-147`, `skills/dev-cycle/SKILL.md:920-934`, `docs/working/research-2026-12-22-single-live-option-entries.md:12`

---

## Claim 25: "`git diff STAMP TIP` overstates unreviewed work …: 78 files for Q-480, none from the loop's own commits"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:293`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 67c7415b..822bfd9a; the conclusion (the loop changed none of them) holds.
**Legibility-target:** for-author

`git diff STAMP TIP` as written lists 199 files. 78 is the count outside `docs/`. With the draft's own PATHS it is 82. Precise version: "78 files outside `docs/`". The commit list with PATHS is empty for Q-480, so "none from the loop's own commits" is right for those files.

**Evidence:** `bash R/f.sh` (terminal: `all=199 nodocs=78 paths=82`), `R/d.out` (199 and 82), `R/c.out`

---

## Claim 26: fe2dd03c "which a later pass did review"; Q-487's branch "adds two paths to GATE_CODE"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:293-294`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch's rubric stamp and its GATE_CODE line; does not judge the review's quality.
**Legibility-target:** for-orchestrator-synthesis

The newest rubric on b6bbb898 reads `Commit: fe2dd03c`. The branch's GATE_CODE ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`, which is absent on main. The branch also changes `skills/dev-cycle/SKILL.md`.

**Evidence:** `R/c.out`, `R/d.out`, `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 27: the gate's `clean` line does not mean the whole tip was reviewed (Q-485)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-485's gate line and history; does not trace every path that yields `clean`.
**Legibility-target:** for-orchestrator-synthesis

The entry quotes `clean … 1 red and 26 amber rows, none open`, while aa7838c0 (4 files outside the excluded folders) follows the stamp 1aa2088d.

**Evidence:** `R/Q-485.md`, `R/c.out`

---

## Claim 28: the pruning carry-over and the failure-pattern grep

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:119`, `:288-291`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers decision 040's list and the stated grep; I did not re-run the pruning grep over every decision record.
**Legibility-target:** for-orchestrator-synthesis

Decision 040 has "[11] shorter entries: wrong measure (clarity, not length)" and "[5] generated view". The stated grep returns exactly FP-184, FP-212 and FP-213, and FP-213 matches only through its `ref:` path.

**Evidence:** `docs/decisions/040-questions-doc-owner-only.md:57-72`, `docs/failure-patterns.md:326`, `docs/failure-patterns.md:354-355`; `bash R/e.sh` (terminal)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 24** (`docs/working/research-2026-12-22-single-live-option-entries.md:273`, draft `:236-237`): limit the "Never state that the floor…" sentence to this line, or list step 7's path-note sentence as a third edit. Also reconcile quoting `deny` lines near the top with the Rules' "goes last".
- **Claim 17** (`:185`): "13 different combinations" counts the table's labels. By the test's seven points it is 11 or 12, and the column is not complete.
- **Claim 25** (`:293`): say "78 files outside `docs/`"; the command as written lists 199.
- **Claim 19** (`:248`): the commit also changed review records and the brief's status, not only the research doc.
- **Claim 8b** (`:71`): some of those review files are named by date or topic, not branch. What matters is that none ends in the brief's stem.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a code-fact-check report (standard schema) covering all eight "claims that particularly need checking" and any other checkable claim.
- **Answered:** all eight. Item 1: Claims 1, 6, 7, 8, 14, 15, 17. Item 2: Claims 12, 13. Item 3: Claims 4, 11. Item 4: Claims 3, 8a, 10, 11. Item 5: Claims 6, 15. Item 6: Claim 22. Item 7: Claims 19 to 21. Item 8: Claims 23, 24.
- **Out of scope:** whether the pick is right, and whether a second reader would agree on "real alternative". I did not read the earlier pass's findings under `docs/reviews/`.
- **Escalate:** Claim 24 item 1 is the only finding that would carry into the build unit; the rest are wording.
- **Decisions I made:** I treated the disclaimed incompleteness of the "Open points found" column as Verified with a narrowed scope, and listed the omitted points in Claim 12. I did not touch the hallucination log, because nothing qualifies and the repo is read-only.
