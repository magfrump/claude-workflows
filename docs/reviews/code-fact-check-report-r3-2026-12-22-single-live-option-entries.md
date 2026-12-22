Commit: b16bad91

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-single-live-option-entries (claude-workflows)
**Scope:** docs/working/research-2026-12-22-single-live-option-entries.md at b16bad91 (branch diff 48f27327...HEAD). Other docs/reviews files on the branch were not opened.
**Checked:** 2026-12-22 (UTC; runs 00:51Z to 00:55Z)
**Total claims checked:** 24
**Summary:** 19 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

"DOC" is the research doc. "LOG" is `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/r3/log`. Every command ran with the worktree as its directory, except the scratch-repo probe (`.../r3/repo`). No logged hallucination pattern recurs. The nearest is "`build-loop.sh --check-answer` claimed": DOC:19 names the option without a script, and DOC:170 correctly gives it to `dev-cycle.sh`.

---

## Claim 1: "26 merge entries were opened since 2026-12-09 … 21 answered (20 [1], one [2]), 5 open … 19 before / 7 after"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:10`, `:32`, `:69-70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers commands A and B, the answer lines, the script's 26/23/22 figures, and "no merge entry filed since 2026-12-15"; does not establish the "real alternative" readings (claim 3).

- Command A printed 26 headings.
- For command B, I took each first-parent commit adding a heading and tested it against aea56a73: 19 before, 7 after (Q-483, 485, 486, 487, 488, 490, 491).
- `bash scripts/questions.sh counts --since 2026-12-09` (exit 0, 00:51Z) printed `| merge | 26 | 23 | 22 | 0 | 4 |`.

**Evidence:** `docs/working/questions.md:304`, `docs/working/questions-archive.md`; command output was read in the session, headings saved at `LOG/../heads.txt` and commits at `LOG/../map.txt`

---

## Claim 2: "148 answered, 144 with [1] … The four others are Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2]"

**Location:** DOC:72, DOC:284
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the totals and the four IDs; does not establish anything about re-dispatch entries.

`bash scripts/questions.sh counts --since 2026-01-01` (exit 0, 00:51Z) printed `| merge | 153 | 148 | 144 | 0 | 8 |`. A scan of every `· merge-` entry's answer line for anything but `[1]` returned exactly those four.

**Evidence:** `docs/working/questions-archive.md`; the counts were read in the session, source text saved at `LOG/../all.md`

---

## Claim 3: "11 with no real alternative (9 + 2)", 15 with one, all 15 flagged, 6 flagged without one, 5 "none", 21 named

**Location:** DOC:10, DOC:38-65, DOC:70, DOC:104, DOC:185
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the rows add up, and that each stated reason is in its entry's text (all 26 entries read); does not establish that another reader would classify them alike, which DOC:34 says itself.

- No alternative: Q-441, 442, 445, 460, 465, 466, 467, 469, 480 before the bound; Q-486 and Q-491 after.
- "none" points: Q-460, 465, 480, 486, 491.
- Flagged without an alternative: Q-441, 442, 445, 466, 467, 469.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:40-65`

---

## Claim 4: "name open points 21 times, in 13 different combinations"

**Location:** DOC:185
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the distinct values of the last table column; does not establish how varied the rendered lines would be.

13 is right only if "unreviewed (document)" counts as a different point from "unreviewed". DOC:93 defines it as the same point: "that document counts too ("document" in the table above)". By points, Q-442 and Q-466 ("unreviewed (document)") join Q-464, Q-471 and Q-485 ("unreviewed"), which leaves 12.

Precise version: "12 different combinations of points (13 counting the document case apart)". The boilerplate argument is unaffected.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:41`, `:48`, `:50`, `:55`, `:60`, `:93`, `:185`

---

## Claim 5: the "Open points found" column under the test as written

**Location:** DOC:36-65, DOC:88-104
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed point holding, and no point holding on the five "none" rows; does not establish that every row lists all its points, which DOC:36 disclaims.

I ran command C for every entry with the STAMP from its rubric (00:51:46Z, exit 0).

- **Code after the last pass:** Q-450, 453, 462, 464, 471, 483, 485, 487, 488, 490, matching every plain "unreviewed" row.
- **Deliverable document after it:** Q-442, 466, 467, 470.
- **Hand-resolved files in that range:** only `docs/reviews/` files (Q-477, Q-480), which PATHS excludes.
- **"none" rows:** the ranges hold no code. Q-460's marker, which its entry does not quote, names no departure or limit. Q-480's marker is empty. Q-486's marker names only A1, which Q-484 [2] deferred.

Points that hold but are not listed, allowed by the disclaimer:
- Q-473's "Known limits": the undated model id.
- Under the drafted text, Q-468's only rubric is `unread`, so its code point would also read "not checked".

**Evidence:** `LOG/unrev.txt`, `LOG/rub.txt`, `LOG/draft.txt`

---

## Claim 6: "22 changed their own research doc after the last review pass" and "60 changed lines" for Q-466

**Location:** DOC:102
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers first-parent, non-merge commits after each STAMP; does not establish how much each edit mattered.

All but Q-445, 465, 468 and 480 changed it. Q-466's 0851751c shows "36 insertions(+), 24 deletions(-)" and does include harness commands (for example `rm -rf -- "$OUT" && mkdir -p -- "$OUT"`).

**Evidence:** `LOG/unrev.txt`, `LOG/draft.txt` (00:53:46Z, exit 0); Q-442's range (f70d17e1..48baf40f, commit 0f0ec889) was read in the session

---

## Claim 7: "The bound reaches 4 of the 11 … the only rule that refuses anything is the one on review files … Q-466's also rewrote five shared report files. The other pre-bound five … were held by a path rule"

**Location:** DOC:71
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `floor` and the `workflows/` glob on every changed path of the nine branches; does not establish what the per-merge `nrules` would say.

- **Q-465, 466, 467, 480:** only `REFUSED(review)` lines. Their closed briefs all carry `review by choice:`.
- **Q-466:** modifies `code-fact-check-report.md`, `-r1`, `-r2`, `-r3` and `code-fact-check-submitted-claims.md`.
- **The other five:** Q-441 and Q-445 hit `gate` (`scripts/questions.sh`). Q-442 hits `review` (another branch's rubric). Q-460 hits `record` plus the never glob. Q-469 hits `instr`.

**Evidence:** `LOG/floor.txt` (`bash .../r3/floor.sh`, 00:52:55Z, exit 0)

---

## Claim 8: the floor claim in Q-487, Q-490 and Q-491

**Location:** DOC:12, DOC:78-82, DOC:300
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor result, the entries' and briefs' words, the image commit, and Q-477's text; does not establish which skill text was in force when the briefs were written (Q-490's brief, caba75bb at 12:57 -0800, predates the 13:52 install).

- `floor` returned "not refused" for `hooks/guard-trusted-writes.py`, `devcontainer-config/init-firewall.sh`, `devcontainer-config/cc-exit-scan.sh` and `devcontainer-config/install.sh`.
- On the Q-490 and Q-491 branches, the only refusals are review files.
- Both briefs hold the quoted words: "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice."
- aea56a73 is an ancestor of 554c19a7 (13:22 -0800). The entries landed at 794e9ce9 (16:20 -0800).
- `2026-12-22-auto-approve-narrowing.md:34` reads `Policy: self-merge`.

**Evidence:** `LOG/floor.txt`, `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md:35`, `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:28`, `docs/working/questions-archive.md:16131`

---

## Claim 9: "The roadmap already has an Idea for this … a check that runs the floor over a review brief's paths"

**Location:** DOC:84
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the Idea's existence and gist; does not establish that it covers Q-487 (claim 24).

`docs/roadmap.md:131`: "a check that runs the floor and the never globs over a review brief's paths and says when neither refuses any of them."

**Evidence:** `docs/roadmap.md:131`

---

## Claim 10: "for a review brief `--check` prints no floor verdict and the skill gives the cycle no command that does"

**Location:** DOC:84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `check_line` and the skill's floor mentions; does not cover a self-merge brief, whose fall-through does print `deny` lines.

`check_line` calls the floor's caller only when `sm` is set, and `sm` is set only for a self-merge policy:

```
[[ "$pol" != self-merge || "$AUTH" == approved ]] || sm=1  # the S rules and the checkout
[[ -n "$DENY" || -z "$sm" || "$p" == "$a" ]] || srules "$stem" "$p" "${lps[$i]}" "${ss[$i]}" "$co"
```
(two lines of `check_line`, `scripts/build-loop.sh:1893-1964`, read whole)

The skill's floor mentions name no command (paraphrased — no quote available because the claim is an absence of grep results).

**Evidence:** `scripts/build-loop.sh:1893-1964`, `skills/dev-cycle/SKILL.md:901`, `:927`, `:1098`

---

## Claim 11: `approval` checks option 1 and the exact heading, and never reads the options table

**Location:** DOC:18, DOC:24, DOC:143, DOC:170
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole of `approval` and `check_answer`; does not establish the other refusals `--merge` can give after approval.

```
[[ "$ANSWER_HEADING" == "$1 · $s" ]] \
  || { MERGE_WHY="$1 approves no merge of this tip: …"; return 1; }
```
(`scripts/build-loop.sh:1989-2007`; excerpt is the last statement, message shortened; whole function read)

**Evidence:** `scripts/build-loop.sh:1989-2007`, `scripts/lib/dev-cycle-read.sh:1532-1660`

---

## Claim 12: "`--check-answer` maps `[1]`, `[2]`, `[3]` to keep, drop, done whatever the table says"; an entry with the new line passes both tools; one with no table, or a batch one, is still read; `seen` is no option

**Location:** DOC:19, DOC:164, DOC:170, DOC:276
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these entry shapes in a scratch repo; does not cover `--cycle-diff` or `--land-cycle` over the new line.

- `bash scripts/questions.sh check` exited 0 with "structure valid, indexes current".
- `bash scripts/dev-cycle.sh --check-answer Q-901 … Q-907` exited 0. It printed keep, drop and done for the three options, `keep` for the entry with no table, `unrecognized` for `seen`, `open` for the unanswered entry, and `keep` for the batch one.

**Evidence:** `LOG/scratch.txt` (cwd `.../r3/repo`, 00:54:34Z), `scripts/lib/dev-cycle-read.sh:1170-1180`

---

## Claim 13: what step 7, the grammar and the owner profile say; "`Why it's yours` … appears in 8: Q-477 and the 7 filed after aea56a73"

**Location:** DOC:16, DOC:17, DOC:20
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited texts and the count of 8; does not establish the owner's current habits.

The profile says "The question line, the options table and the recommendation. They skip evidence lists", "Is this mine to decide?", and lists the Q-139 pain. A grep of the 26 entries finds the line in Q-477, 483, 485, 486, 487, 488, 490 and 491.

**Evidence:** `skills/dev-cycle/SKILL.md:113-117`, `:918-936`, `docs/audiences/owner.md:120`, `global-instructions/CLAUDE.md:247`

---

## Claim 14: "The evidence … is second-hand … the session's wording, not a quote"

**Location:** DOC:76
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two records; does not establish what the owner said.

`cycle-2026-12-14.md:597`: "(the session's wording, not a quote)".

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:597`, `docs/working/dd-question-entry-beliefs.md:7`

---

## Claim 15: "none would read 'none'" (Q-288, Q-380, Q-400, Q-462)

**Location:** DOC:104
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four entries' text; does not establish the test's result on other pre-2026-12-09 entries, which DOC says were not run.

- **Q-288:** "A numbering clash to know about … answer this one **[3]**".
- **Q-380:** "My read: do not merge it as it stands."
- **Q-400:** three `open … amber: 🟡 Open` rubric lines.
- **Q-462:** removes section 6b, and "The cycle filed this removal itself".

**Evidence:** `docs/working/questions-archive.md` (entries Q-288, Q-380, Q-400, Q-462)

---

## Claim 16: the prior pruning grep and decision 040's carried-forward candidates

**Location:** DOC:119
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two 040 lines; does not establish that no other record's pruned list is relevant.

"[11] shorter entries: wrong measure (clarity, not length)." and "[5] generated view: closure and rot unchanged."

**Evidence:** `docs/decisions/040-questions-doc-owner-only.md:57-72`

---

## Claim 17a: the three drafted git commands work

**Location:** DOC:212-218, DOC:338
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commands on real branches with a hand-resolved merge, under git 2.39.5; does not cover a branch with another side branch merged in, which DOC:112 concedes.

Run as `git -C WT -c log.showSignature=false …` on Q-487's tip b6bbb898:

- **STAMP dffa3867:** the log listed 8e60e6c2, 6c54e869 and 7de62b97. `show --shortstat` gave each one's size. The merge form listed `scripts/lib/dev-cycle-read.sh`.
- **STAMP fe2dd03c (the rubric's `Commit:`):** the log listed 8e60e6c2 only, and no merge file.

All exited 0. The document rule on Q-466 returned 0851751c.

**Evidence:** `LOG/draft.txt` (`bash .../r3/draft.sh`, 00:53:46Z)

---

## Claim 17b: the drafted paragraph fits the existing skill text ("the paragraph and the two clauses above" are the whole skill change)

**Location:** DOC:235-238, DOC:273
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the draft against the Rules, step 7, step 10 and the entry grammar; does not establish how a cycle would resolve the overlap.

One sentence collides with step 7 text that the change leaves in place. The draft says: "Never state that the floor or a gate rule holds a path unless a gate line for this TIP says so." Step 7 still requires, for the same review entry:

```
and a note on each path
  that is an instruction or prompt file, a dot path or gate code, which self-merge's floor
  would have refused (rows 680, 683)
```
(`skills/dev-cycle/SKILL.md:926-928`; the bullet continues to :936 — read)

For a review brief, `--check` prints `path` lines and no floor verdict (claim 10). So that note states a floor refusal that no gate line gives, and the new "Never" forbids it if read entry-wide.

Precise version: limit the sentence to this line ("In this line, never state …"), or except the paths step 7's own note covers. The second reading keeps the ban that would have stopped the Q-490 and Q-491 slip. I found no other contradiction.

**Evidence:** `skills/dev-cycle/SKILL.md:918-936`, `docs/working/research-2026-12-22-single-live-option-entries.md:235-238`

---

## Claim 18: Q-491 applied: "the one commit after the last pass changed only the research doc"

**Location:** DOC:248
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what d57fec3f changed and the example's quotes; does not affect the "none" outcome, which is right.

`git show --stat d57fec3f` lists eight files: the research doc, the brief's Status line, and six files under `docs/reviews/` (four fact-check reports, the rubric, a new security review).

Precise version: "changed only records: the research doc, the brief's status and review files". The example's other statements match the entry and the brief (`"it changes an enforcement file"`).

**Evidence:** `LOG/unrev.txt`, `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:28`

---

## Claim 19: Q-488 and Q-462 applied

**Location:** DOC:255-269
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the figures, commits, A20 and the briefs' reasons; does not establish that the shortened question and "If you say no" text equals the originals (it is a paraphrase).

- **6cfd5a3d:** "2 files changed, 27 insertions(+), 15 deletions(-)", which is 42 lines, in `skills/code-review/SKILL.md` and one bats file.
- **A20:** the entry says an open loop "could skip the other reviewers once more. Each loop's last pass still runs every reviewer".
- **43d30b21:** 5 insertions and 5 deletions outside records, in the `rubric-check.sh` header comment and the skill's step 9 text.
- **Q-462's brief:** `Policy: review` with no reason. The original entry names 43d30b21 only as the test-suite commit.

I found no further point holding on either (marker of 2461f5f8 read).

**Evidence:** `LOG/unrev.txt`, `docs/working/briefs/closed/2026-12-15-remove-out-of-loop-check.md:27`, `docs/working/briefs/2026-12-15-critic-report-names.md:42`

---

## Claim 20: "What would have to change": files, bats pin, owner.md, step 10 phrase, no script reads the line

**Location:** DOC:241-244, DOC:271-276
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the named files and phrases; does not establish that the full bats suite passes with the draft inserted (not run).

- **Pin:** `"the ${q}**How it was reviewed:**$q line (below), and a note on each path"` (`test/scripts/build-loop-orchestrator.bats:1595`).
- **owner.md Register:** "The dev cycle adds the `**If you say no:**` line" (`:53-54`).
- **owner.md success test:** "From the question line, `If you say no` and the table alone" (`:136`).
- **Step 10:** "a plain line on what each asks (merge / entries marked; several open ones also as one block" (`skills/dev-cycle/SKILL.md:1466-1467`, a line break inside the phrase).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1595`, `docs/audiences/owner.md:53-54`, `:136`, `skills/dev-cycle/SKILL.md:1466-1467`

---

## Claim 21: the failure-pattern gotcha

**Location:** DOC:288-291
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-automated-gate
**Scope:** Covers the grep's three hits and their content; does not establish that no other pattern applies.

The command as written returns FP-184, FP-212 and FP-213. FP-213 matches only in its `ref:` path.

**Evidence:** `docs/failure-patterns.md:326`, `:354`, `:355` (output read in the session, 00:52Z)

---

## Claim 22: "`git diff STAMP TIP` overstates unreviewed work …: 78 files for Q-480, none from the loop's own commits"

**Location:** DOC:293
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the file count and the fe2dd03c sentence; the point of the gotcha holds.

`git diff --name-only 67c7415b 822bfd9a` lists 199 files. With the doc's own PATHS it lists 82. Only with all of `docs/` excluded does it list 78.

Precise version: "78 files outside `docs/`" (or 82 under PATHS). The rest is right: no commit of the loop's touches PATHS, and `--remerge-diff` finds `scripts/lib/dev-cycle-read.sh` at fe2dd03c, which is the later pass's `Commit:` stamp.

**Evidence:** `LOG/draft.txt` (199 and 82); the 78 was read in the session

---

## Claim 23: "Q-487's branch adds two paths to GATE_CODE and edits the same skill file"; Q-485's rubric reads clean though its last fix came after; loops may merge only main

**Location:** DOC:112, DOC:292, DOC:294
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the branch at b6bbb898; does not establish where the draft would conflict.

The branch's pattern adds `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`. The loop prompt says "You may merge the default branch, and no other branch, into your own branch".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063` (main and b6bbb898), `scripts/build-loop.sh:2469-2530`

---

## Claim 24: "The roadmap Idea … is the mechanical fix for that slip. Q-487's two files are a third case for it."

**Location:** DOC:301
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the second sentence against the Idea as worded; the first sentence holds for Q-490 and Q-491, and nothing here disputes that Q-487 misstates two files.

The Idea's check reports only a brief that nothing holds: it "says when neither refuses any of them" (`docs/roadmap.md:131`). On Q-487's branch the floor refuses seven gate or prompt files, `scripts/build-loop.sh` and `skills/dev-cycle/SKILL.md` among them, so the check would stay silent. DOC:80 says the same: "its other paths are gate code, so it is rightly a review entry". A cycle acting on DOC:301 would add a case the check cannot catch.

Fix, either one:
- Say that Q-487 shows the same wording slip but needs a per-path report, which is a wider check than the Idea.
- Drop the sentence.

**Evidence:** `docs/roadmap.md:131`, `docs/working/research-2026-12-22-single-live-option-entries.md:80`, `:301`, `LOG/floor.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 24** (`docs/working/research-2026-12-22-single-live-option-entries.md:301`): Q-487 is not a case for the roadmap Idea. That check fires only when no path is refused, and Q-487 has seven refused gate or prompt files.

### Stale
- None.

### Mostly Accurate
- **Claim 17b** (`…:235-238`): the entry-wide "Never state that the floor … holds a path" collides with step 7's required floor note (`skills/dev-cycle/SKILL.md:926-928`). Scope it to the line.
- **Claim 4** (`…:185`): 13 combinations counts "(document)" as a separate point; by the doc's own seven points it is 12.
- **Claim 18** (`…:248`): d57fec3f also changed the brief's status and six review files, not "only the research doc".
- **Claim 22** (`…:293`): 78 files is the count outside `docs/`; it is 82 under the doc's PATHS and 199 unfiltered.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a code-fact-check report (standard schema) covering all eight "claims that particularly need checking" and any other checkable claim."
- **Answered:** all eight. Item 1: claims 1-4, 6, 7. Item 2: claim 5. Item 3: claims 10-12. Item 4: claims 7-9, 24. Item 5: claim 15. Item 6: claim 20. Item 7: claims 18, 19. Item 8: claims 17a, 17b. Others: claims 13, 14, 16, 21-23.
- **Out of scope:** the quality of the pick, and design-matrix scores that rest on judgment. The bats suite was not run with the draft inserted.
- **Escalate:** claims 24 and 17b. The follow-up unit would copy both forward.
- **Decisions I made:** I read "a third case for it" as a claim that the Idea's check covers Q-487. If it meant only "a third instance of the wording slip", claim 24 drops to Mostly accurate. The hallucination log needs no entry, since nothing was fabricated. I wrote no repo file, and no process I started is still running.
