Commit: aeeb02ee

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-single-live-option-entries (claude-workflows)
**Scope:** `git diff 48f27327...HEAD`, docs/working/research-2026-12-22-single-live-option-entries.md at aeeb02ee ("DOC" below)
**Checked:** 2026-12-21 local (2026-12-22 UTC)
**Total claims checked:** 27
**Summary:** 24 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution provenance:
- Scripts and raw output are in `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/f1/` ("F1" below).
- All ran 2026-12-22, about 01:03 to 01:10 UTC. The scripts `cd` to the checkout, except the scratch-repo parts of `e.sh` and `h.sh`.
- `python3 -I c.py` → `c.out`: command C for every entry.
- `bash d.sh F1` → `d.out`: command D for every entry's changed paths.
- `bash m.sh F1` → `m.out`, exit 0: the draft's git commands and other probes.
- `bash e.sh` → `e.out`: the first scratch repo, and `build-loop.sh --check`.
- `bash h.sh` → `h.out`: the second scratch repo, and merge parents.
- Exit codes of `c.py`, `d.sh`, `e.sh` and `h.sh` themselves were not captured. The gate calls inside them print their own.
- `git status --short` in the checkout was empty after the runs.

The hallucination log was read. No claim matches a logged pattern.

---

## Claim 1: "26 merge entries were opened since 2026-12-09 ... 26 merge entries opened. (Its 23 answered and 22 first options also count entries opened earlier.)"

**Location:** DOC:10, DOC:32
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers appendix command A and `questions.sh counts --since 2026-12-09`; does not establish that any entry's `Opened:` date is itself right.
**Legibility-target:** for-author

Command A printed 26 headings. `counts` printed `| merge | 26 | 23 | 22 | 0 | 4 |`, against 21 answered in the list. (Run inline; output not saved to a file, except the headings in F1/heads.)

**Evidence:** `docs/working/questions.md`, `docs/working/questions-archive.md` at 48f27327; F1/heads

---

## Claim 2: "21 answered (20 [1], one [2]), 5 open", 19 before / 7 after the bound, and the "Filed" column

**Location:** DOC:69-70 and the table
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the answer lines and first-parent filing order against aea56a73; does not establish which image rule each brief was written under.
**Legibility-target:** for-author

Every entry was read. Q-462 is the only `[2]`; Q-486, 487, 488, 490 and 491 are OPEN. Command B gives "before" for Q-441 to Q-480 (19) and "after" for the last seven, all filed 2026-12-15. (Command B's output was read inline, not saved.)

**Evidence:** F1/Q-*.txt (extracted entries)

---

## Claim 3: Table arithmetic: 11 with no real alternative (9+2), 5 "none", 21 named, 13 combinations, all 15 real alternatives flagged, 6 flagged without one

**Location:** DOC:70, DOC:104, DOC:185
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sums over the table's own labels; does not establish that each label is right (Claims 5 and 6).
**Legibility-target:** for-author

Recounted by hand from the 26 rows: 9+2 with no alternative, 5 "none", 21 named in 13 distinct label sets, 6 flagged of the 11, 15 of 15 flagged (paraphrased — no quote available because the claim is a tally over the whole table).

**Evidence:** DOC (section "The entries")

---

## Claim 4: "148 answered, 144 with [1] ... The four others are Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2]", and none of the four would read "none"

**Location:** DOC:72, DOC:104, DOC:295
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and what the four entries say; does not establish how the test does on other pre-2026-12-09 entries (the doc says it was not run on them).
**Legibility-target:** for-author

`counts --since 2026-01-01` printed `| merge | 153 | 148 | 144 |` (inline, not saved). Q-288 has "A numbering clash to know about" and suggests **[3]**. Q-380 says "do not merge it as it stands". Q-400 has three `open` rubric lines (A10, A11, A13). Q-462 removes a check.

**Evidence:** `docs/working/questions-archive.md` (Q-288, Q-380, Q-400, Q-462)

---

## Claim 5: The "Open points found" labels for "unreviewed", "unreviewed (document)" and "review"

**Location:** DOC, table under "The entries"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every "unreviewed" and "review" label, present or absent; the judgment labels were checked only by reading the entries, and the column itself says it may omit points.
**Legibility-target:** for-author

- Command C lists code after STAMP for exactly Q-450, 453, 462, 464, 471, 483, 485, 487, 488 and 490.
- It lists the deliverable document for Q-442, 466, 467 and 470, and nothing for Q-465 and Q-480. Q-468's document is also unchanged since its stamp 67c7415b (h.out).
- `open`, `stale` or faulty `unread` rubric lines occur only in Q-453, 468, 483 and 487.

**Evidence:** F1/c.out, F1/h.out, F1/Q-*.txt

---

## Claim 6: "That is how Q-486 comes out as 'none' ... (Q-486's rubric also defers a wording row and a token-saving row, which I do not count as limits.)" and "The test finds nothing open on 5 entries (... Q-486 ...)"

**Location:** DOC:100 (also DOC:61, DOC:76, DOC:104, DOC:185)
**Type:** Reference / Behavioral
**Verdict:** Incorrect
**Confidence:** High on the row list; Medium on the consequence for the "none" label
**Verification mode:** static
**Scope:** Covers the Deferred and Won't-Fix rows of the rubric at 55d31cfd against the test's wording; does not establish how the owner would weigh them.
**Legibility-target:** for-author

The parenthesis accounts for two deferred rows besides A1. The rubric defers six: A2 (wording), C6 (output size), and also C1, C2, C4 and C7, which the doc does not mention. C1 and C2 describe how the merged script and skill behave. From `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md` at 55d31cfd:

```
:42 | C1 | `--text` makes a binary file's bytes changed lines: a 50 MB binary took 21.1 s against 0.18 s before 1ed1641f; about 280 MB would reach the 120 s timeout, which falls back to the full read | performance-reviewer | Low | for-author | — | Deferred: override-log row 2026-12-15 (revisit trigger in the row) |
:43 | C2 | `Scan: full read (...)` has no defined content for a crash or a timeout, and the chat deliverable has no `Scan:` line | api-consistency-reviewer | Informational | for-author | C13 of 2026-12-14 (Deferred) | Deferred: override-log row 2026-12-15, with C13's contract test |
```

(excerpt ends :43; the Consider table continues to C7 at :48 — read)

The test as written holds when "a Deferred or Won't-Fix row of the rubric ... names ... a defect or limit in how the merged result behaves". C1 meets that literally. Q-484 [2] does not settle it: that question asks only "how should the gap its last review pass found (rubric row A1) be handled?". So by the doc's own rule Q-486 reads "limit", not "none".

If Q-486 is relabelled:
- the "none" count is 4, not 5;
- 22 entries are named, not 21;
- 7 no-alternative entries are flagged, not 6;
- a "limit"-only label makes 14 combinations, not 13;
- option 7's "5 of the 26" and "two [open entries] have no open point" also move.

A smaller mismatch: even with only A1, the drafted text would print "none open; settled by you: ..." for Q-486, not the bare "none" that the stress test counts.

Fix, either way:
- relabel Q-486 and update the counts; or
- name C1, C2, C4 and C7 and narrow the "limit" rule so that wall-time or informational rows do not count. The draft block would need the same narrowing.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:30-48` at 55d31cfd; `docs/working/questions-archive.md` (Q-484); `docs/working/questions.md:304` (Q-486)

---

## Claim 7: "Of the 26 branches, 22 changed their own research doc after the last review pass"; Q-466 "60 changed lines of the deliverable, harness commands included"

**Location:** DOC:102
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers research docs against the newest rubric's `Commit:` stamp; does not establish that each stamp is truly the last pass.
**Legibility-target:** for-author

`c.out` ends `doc changed after stamp: 22`; the exceptions are Q-445, 465, 468 and 480. 0851751c changed Q-466's doc by 36+24 lines, harness shell lines among them (`rm -rf -- "$OUT" && mkdir -p -- "$OUT"`).

**Evidence:** F1/c.out; commit 0851751c

---

## Claim 8: The bound reaches Q-465, 466, 467 and 480; only the review-file rule refuses anything there; Q-466 rewrote five shared report files; the other five pre-bound entries were held by a path rule

**Location:** DOC:71
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` with today's lib and main, plus the `workflows/` glob; does not re-run the gate as it stood when the entries were filed.
**Legibility-target:** for-author

- For the four, every refusal is `REFUSED review`. All four briefs hold `review by choice:`.
- Q-466 has five `M` review files, the fact-check report set.
- Q-441 and 445 are refused as gate, Q-442 as another branch's review record, Q-460 as `workflows/` plus a decision record, Q-469 as an instruction file.

**Evidence:** F1/d.out, F1/m.out, F1/h.out

---

## Claim 9: `Why it's yours` appears in 8 of the 26 entries: Q-477 and the 7 filed after aea56a73

**Location:** DOC:17
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers presence and position in these 26 entries; does not cover earlier merge entries.
**Legibility-target:** for-author

A grep over the extracted entries hits exactly Q-477, 483, 485, 486, 487, 488, 490 and 491, each below the table (paraphrased — no quote available because the claim is a count over 26 entries).

**Evidence:** F1/Q-*.txt

---

## Claim 10: `--approved` accepts only option 1 under the exact heading and never reads the table; `--check-answer` maps [1]/[2]/[3] to keep/drop/done

**Location:** DOC:18-19
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `approval` read whole, and `--check-answer` run on [1], [2] and open entries; [3] was read in code, not run.
**Legibility-target:** for-author

`[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (scripts/build-loop.sh, `approval`, from :1989). `if (substr(s, 1, 3) == "[3]") return "done"` (scripts/lib/dev-cycle-read.sh, `OPTION_AWK`). Runs printed `keep Q-001`, `drop Q-002` and `open Q-002`, exit 0.

**Evidence:** `scripts/build-loop.sh:1980-2013`; F1/e.out, F1/h.out

---

## Claim 11: "an entry with the new line passes both [checks]. An entry with no table is still read as an answer"; `seen` reads as no option

**Location:** DOC:170, and the match table's row 8
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "none" and settled forms on well-formed files; does not cover the "not checked" form. `seen` was read in code, not run.
**Legibility-target:** for-author

`questions.sh check` printed `✓ questions: structure valid, indexes current`, exit 0, with both forms present. The table-less entry read `drop Q-002` when answered. `option()` returns `unrecognized` for any text outside 1/2/3/keep/drop/done.

**Evidence:** F1/h.out, F1/e.out; `scripts/lib/dev-cycle-read.sh` (`OPTION_AWK`)

---

## Claim 12: Q-490, 491 and 487 claim a floor refusal that `floor` does not make; nothing else on the Q-490 and Q-491 branches is held except review files; Q-487's other named paths are gate code

**Location:** DOC:12, DOC:80
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four files with command D; does not establish whether these units should have been review for other reasons.
**Legibility-target:** for-author

`d.out` reads `ok M` for `hooks/guard-trusted-writes.py`, `devcontainer-config/init-firewall.sh`, `cc-exit-scan.sh` and `install.sh`. The only refusals on the first two branches are 6 and 8 review files. The entries' quoted words are exact.

**Evidence:** F1/d.out; `docs/working/questions.md` (Q-487, Q-490, Q-491)

---

## Claim 13: The two briefs' quoted reasons; the Q-477 rule; 554c19a7 contained the rule and was the installed image; the newest such brief is self-merge

**Location:** DOC:82
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief text, ancestry and the image commit in the cycle record; does not establish which skill text the filing session had loaded.
**Legibility-target:** for-author

- Both briefs hold "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice."
- aea56a73 is an ancestor of 554c19a7. Both entries landed at 794e9ce9, 16:20, and that iteration's record says "Image check: C 554c19a732bc on main".
- `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:34` reads `Policy: self-merge`.

**Evidence:** `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md:35`, `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:28`; `skills/dev-cycle/SKILL.md:1111-1127`

---

## Claim 14: The roadmap Idea "Flag a review brief that nothing forces to review" is a check running the floor over a review brief's paths, and would not catch Q-487

**Location:** DOC:84, and "For the dev cycle" item 4
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Idea's wording; does not establish that a build of it would work.
**Legibility-target:** for-orchestrator-synthesis

"a check that runs the floor and the never globs over a review brief's paths and says when neither refuses any of them" (`docs/roadmap.md:131`). Q-487 has refused gate paths, so that check stays silent on it.

**Evidence:** `docs/roadmap.md:131`

---

## Claim 15: "for a review brief `--check` prints no floor verdict and the skill gives the cycle no command that does"

**Location:** DOC:84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the checkout's `build-loop.sh`, run on the Q-490 brief; does not run the image copy.
**Legibility-target:** for-orchestrator-synthesis

`--check` exited 0 with `ok`, `path` and `rubric` lines and no deny, refuse or floor text. The floor call sits in `srules`, skipped when not self-merge: `[[ -n "$DENY" || -z "$sm" || "$p" == "$a" ]] || srules ...` (scripts/build-loop.sh:1955). The only other caller, `scripts/approval-reask-scan.sh:272`, is not named in the skill.

**Evidence:** F1/e.out; `scripts/build-loop.sh:1705-1717`, `:1955`

---

## Claim 16: The motive evidence is "the session's wording, not a quote"; no merge entry filed since 2026-12-15

**Location:** DOC:76
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cycle record and the questions files at 48f27327; does not cover anything the owner said in session.
**Legibility-target:** for-author

"(the session's wording, not a quote)" (`docs/working/cycles/cycle-2026-12-14.md:597`, `:694`). The newest merge entries are Q-490 and Q-491, opened 2026-12-15. The section's "two have no open point" depends on Claim 6.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:597`; `docs/working/questions.md:533`

---

## Claim 17: "Code came in by a merged side branch. The command follows the branch's own line of commits, so a branch other than main merged into it goes unseen."

**Location:** DOC:112, against DOC:217-218
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the limit bullet against the drafted text; does not establish that a cycle would notice such a parent.
**Legibility-target:** for-author

True of the commands: `--first-parent --no-merges` never lists a side branch's commits. But the draft changed in this commit to say "A merged parent that is not on the default branch counts too" (DOC:217-218). So the drafted test does cover the case, while criterion 2 lists it as a miss and the test table has no such clause.

The draft gives no command for spotting such a parent. Precise version: "the commands do not show it; the draft tells the cycle to count it, by looking at each merge's parents." No merge after STAMP on the 25 branches with a stamp in `c.out` has a non-main parent, so no table row changes. (Q-468 was not covered by that probe.)

**Evidence:** DOC:112, DOC:217-218; F1/h.out

---

## Claim 18: The draft's three git commands work as written, `--sparse` is needed for d6395450, and Q-487's hand-resolved merge is found at fe2dd03c, which a later pass reviewed

**Location:** DOC (draft block; Gotchas, DOC:304; appendix C)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 with the `log.showSignature=false` pin and `:(top)` pathspecs, from the root and a subdirectory; does not cover octopus merges.
**Legibility-target:** for-author

- On d6395450, `--sparse` printed `test/auto-approve-allowed-commands.bats`; without it, nothing. Both exited 0.
- `dffa3867..b6bbb898` printed `scripts/lib/dev-cycle-read.sh`. The newest rubric's stamp is fe2dd03c itself, so from that stamp nothing prints.
- The `log` and `show --shortstat` forms work, and so does the document pathspec.

**Evidence:** F1/m.out

---

## Claim 19: Each bullet of the draft block has one meaning and none contradicts the rest of the skill or the entry grammar

**Location:** DOC (draft block, DOC:219-220 and DOC:234 on)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the block read against the Rules, step 7, step 8, step 10 and the grammar; does not test how a model applies it.
**Legibility-target:** for-author

I submitted this claim from brief item 8; the doc does not state it in these words. No contradiction found with the skill's `[4]`, dispatch cap, `8.` line or `log.showSignature` rules. One instruction has two readings, the docs-only `none` line:

> "A `none` rubric line leaves no STAMP: skip this point, and for the docs-only `none` write "docs only, with no review record"" (DOC:219-220)

> "With no point, none "not checked" and none settled, WHAT is "none that the record shows"" (DOC:234 on)

For a docs-only branch with no rubric and no other point, both apply. The text does not say whether the phrase replaces "none that the record shows", follows it, or counts as a point. One clause would settle it.

**Evidence:** DOC:219-220, DOC:234; `skills/dev-cycle/SKILL.md:918-970`

---

## Claim 20: Q-491 example: no point holds; the one commit after the last pass, besides the marker, changed only the research doc, the brief's status and review records

**Location:** DOC, "Applied to three real entries"
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commits after 0fc972f7 and the rubric's Deferred rows; does not re-review the comment's accuracy.
**Legibility-target:** for-author

After the stamp: d57fec3f (8 files, all of those kinds) and the marker e3316992. Deferred rows C2 to C4 concern the cycle's records and an existing guide, not the merged comment. The brief quote is exact.

**Evidence:** commit d57fec3f; `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md:40-42` at e3316992

---

## Claim 21: Q-488 example: two points; 42 changed lines in 6cfd5a3d in the skill and one test file; the skipped-reviewers effect, "never in their last"

**Location:** DOC:266-271
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count, the files, row A20 and the absence of other Deferred limits; does not establish that A20's bound holds in practice.
**Legibility-target:** for-author

`2 files changed, 27 insertions(+), 15 deletions(-)`. A20: "each loop's terminal pass runs the full panel at k=3 and never short-circuits". The brief says review because the skill files are instruction files.

**Evidence:** F1/c.out, F1/h.out; `docs/working/briefs/2026-12-15-critic-report-names.md:42`

---

## Claim 22: Q-462 example: 10 changed lines in 43d30b21, a comment and skill text; gate code in `scripts/dev-cycle.sh` and three other files; what the original entry said

**Location:** DOC:273-280
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff, the gate paths and the entry's wording; does not establish why the owner chose [2].
**Legibility-target:** for-author

`2 files changed, 5 insertions(+), 5 deletions(-)`: a header comment in `scripts/lib/rubric-check.sh` and step 9 text. Gate files: `dev-cycle.sh`, `landings.sh`, `rubric-check.sh` and the skill. The entry has "The cycle filed this removal itself", and names 43d30b21 only as where "the full suite passed".

**Evidence:** F1/c.out, F1/d.out; `docs/working/questions-archive.md` (Q-462)

---

## Claim 23: The three clauses' anchors, and the bats pin "line (below), and a note on each path"

**Location:** DOC:249-253, DOC:285
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted anchors and the pins found by grep in `test/`; does not run the suite against an edited skill.
**Legibility-target:** for-orchestrator-synthesis

The anchors are at `skills/dev-cycle/SKILL.md:926-928` and `:1466-1467` ("(merge / entries marked; several open ones"). The pin is at `test/scripts/build-loop-orchestrator.bats:1595`, and the first clause would break it. No test pins the step 10 parenthesis.

**Evidence:** as cited

---

## Claim 24: What `docs/audiences/owner.md` says: reading habits, first question, the Q-139 pain, success test, Register paragraph

**Location:** DOC:20, DOC:286
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the profile's text; does not establish that the profile is right about the owner.
**Legibility-target:** for-author

"From the question line, `If you say no` and the table alone" (:136). "The dev cycle adds the `**If you say no:**` line" (:53-54). "Is this mine to decide?" (:94). "a "why it's yours" that doesn't match the table (Q-139)" (:120).

**Evidence:** `docs/audiences/owner.md:51-55`, `:94`, `:108`, `:120`, `:136`

---

## Claim 25: Gotchas: 78 files outside `docs/` for Q-480; Q-485's rubric clean with an unreviewed fix; Q-487's branch adds two GATE_CODE paths; the failure-pattern grep

**Location:** DOC:298-305
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four facts; does not cover how the draft would re-anchor after Q-487 lands.
**Legibility-target:** for-author

- 78 files, and no non-merge commit listed for Q-480.
- aa7838c0 follows stamp 1aa2088d while the gate line reads `clean`.
- The branch's pattern ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`.
- The grep returns FP-184, FP-212 and FP-213, the last by its `ref:` only.

**Evidence:** F1/m.out, F1/c.out; `docs/failure-patterns.md:326`, `:354-355`

---

## Claim 26: "about 45 skill lines"; "'removes' is also a judgment: Q-460 deleted a checklist step that served only a retired loop"

**Location:** DOC:177, DOC:104
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the block's length and Q-460's diff; does not decide whether that deletion should count as "removes".
**Legibility-target:** for-author

The block is 42 lines, plus three clauses. Q-460's diff drops the item "*If DD was invoked within a multi-round generation/picker context*", used by "the retired self-improvement loop".

**Evidence:** F1/m.out; `workflows/divergent-design.md` diff at f6eabe7b

---

## Claim 27: Decision 040's pruned candidates, Q-020 as the grammar's table rule, "owner call" already used by the skill

**Location:** DOC, "Criterion 3" and DOC:194
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these three references; does not re-judge the design matrix, which is opinion.
**Legibility-target:** for-author

"[5] generated view: closure and rot unchanged." and "[11] shorter entries: wrong measure (clarity, not length)." (`docs/decisions/040-questions-doc-owner-only.md:64`, `:70`). Q-020 is named at `docs/audiences/owner.md:52`. "owner call" is at `skills/dev-cycle/SKILL.md:813` and `:1075`.

**Evidence:** as cited

---

## Claims Requiring Attention

### Incorrect
- **Claim 6** (DOC:100, also :61, :76, :104, :185): the doc names two of the six rows Q-486's rubric defers besides A1. C1 (21 s on a 50 MB binary, timeout near 280 MB) and C2 describe merged behaviour, and Q-484 [2] settles only A1. By the test as written Q-486 is "limit", not "none". Relabel it and update the counts, or narrow the "limit" rule in both the test and the draft.

### Stale
- None.

### Mostly Accurate
- **Claim 17** (DOC:112): the doc says a merged side branch "goes unseen", but the draft at DOC:217-218 now says such a parent "counts too". Align the two, and say how the cycle spots one.
- **Claim 19** (DOC:219-220 against DOC:234): for a docs-only branch with no rubric, two instructions give two different WHAT texts. Say which one is written.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a code-fact-check report (standard schema) covering all eight "claims that particularly need checking" and any other checkable claim."
- **Answered:** all eight items. Item 1: Claims 1-4, 7. Item 2: 5, 6. Item 3: 10, 15. Item 4: 8, 12-14. Item 5: 4. Item 6: 23, 24. Item 7: 20-22. Item 8: 18, 19. Other claims: 9, 11, 16, 17, 25-27.
- **Out of scope:** the design pick, the match table's opinions, and `docs/reviews/`. I did not open any earlier finding for this unit, but saw their file names in a directory listing.
- **Escalate:** Claim 6. It moves several published counts, and the same "limit" wording is in the draft the later unit will build from.
- **Decisions I made:** logs stay in the scratch directory, since the shared file forbids new files in the repo. No hallucination-pattern entry is proposed: Claim 6 is an incomplete list, not a fabricated symbol.
