Commit: 91bab84c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dev-cycle-skill-read-back (branch feat/dev-cycle-skill-read-back, merge base 025837a9)
**Scope:** whole branch diff against main, with commit messages; `docs/reviews/` left out
**Checked:** 2026-12-23
**Total claims checked:** 26
**Summary:** 22 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Nothing is Incorrect or Stale. The three Mostly accurate items are wording points: two in the research doc, one in a test comment. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and I have no entry to add to it.

**Provenance for executed claims.** `R3` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-dev-cycle-skill-read-back/r3`. `WT` = the worktree above. Mutations ran only in a clone, `R3/repo`, at the same HEAD.

| Run | Command | cwd | Exit | Time | Output |
|---|---|---|---|---|---|
| E1 | `python3 -I ctx2.py WT 2026-12-23` | R3/run | 0 | 2026-12-24T04:14Z | R3/logs/ctx2.log |
| E2 | `python3 -I ctx2.py WT 2026-12-23 2026-12-24T03:56:00` | R3/run | 0 | same | R3/logs/ctx2-until.log |
| E3 | `python3 -I wake.py`, then with `2026-12-23T08:00:00` | R3/run | 0 for the first; second not recorded | same | R3/logs/wake.log, wake-until.log |
| E4 | `python3 -I ../run/ctx2.py WT 2026-11-20` (run as `ctx2.py`) | R3/run | 0 | about 04:20Z | R3/logs/ctx2-all.log |
| E5 | `python3 -I mut.py`: per mutant, `bats -f 2026-12-23-dev-cycle-skill-read-back test/scripts/build-loop-orchestrator.bats` | R3, bats in R3/repo | 0; per mutant in the log | 2026-12-23T20:15-08:00 | R3/logs/mut.log |
| E6 | `python3 -I ../mut2.py`: two more mutants | R3/repo | per mutant in the log | 20:18-08:00 | R3/logs/mut2.log |
| E7 | `bats -j 8 -f 'SKILL\|skill\|Wait\|orchestrat' test/scripts/build-loop-orchestrator.bats` | R3/repo | 0, 29 of 29 ok | 20:18-08:00 | R3/logs/suite.log |
| E8 | `scripts/hermeticity-lint --root .` | WT | 0 | 20:17-08:00 | R3/logs/herm.log |

The three scripts are identical to the code blocks in the design's appendices A, B and C. Transcripts are a time-varying input, so E1 to E4 are true as of the times shown.

---

## Claim 1: "only the first 60,000 characters of the skill come back. The skill now says, inside its first 20,000 characters, when to look for its last sentence, which file to read the rest from, and that a failed read-back is a stop"

**Location:** commit 26e12c37
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text at that commit and the cut size seen in transcripts; does not establish that a model follows the rule or that the cut size will hold.

At that commit the rule read "If the file cannot be read, or the last sentence did not come, that is a stop (the Rules)" (`git show 26e12c37:skills/dev-cycle/SKILL.md`, lines 20-31, whole paragraph). Every cut in E4 on Claude Code 2.1.347 or later is 60,000. "unit 1 of" the design and "the research doc lists the changes" both hold (Claim 7).

**Evidence:** `skills/dev-cycle/SKILL.md:20-32`, R3/logs/ctx2-all.log
**Legibility-target:** for-author

## Claim 2a: "It now asks that the copy and the reads run without a gap to that sentence, has a short range read again, and stops when a gap stays. The tests pin those clauses ... Size: 45 code lines against main."

**Location:** commit 91bab84c
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three clauses, their pins and the line count; does not cover the review findings the message names (2b).

Removing each clause turns test 1 red (E5: "no-gap condition removed", "reread removed", "gap-stays removed"). `git diff --numstat main...HEAD` gives 16 added and 1 deleted in the skill, and 28 added in the bats file, 45 in all.

**Evidence:** `skills/dev-cycle/SKILL.md:21-32`, R3/logs/mut.log
**Legibility-target:** for-author

## Claim 2b: "(rubric A1) ... A2 to A5 and C1 to C3 are fixed too"

**Location:** commit 91bab84c
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing about those rows; establishes neither that they exist nor that they are fixed.

The rubric is a file this brief told me not to read. The orchestrator can settle this by comparing those rows with the diff 26e12c37..91bab84c.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-dev-cycle-skill-read-back.md` (not opened)
**Legibility-target:** for-orchestrator-synthesis

## Claim 3: "133,843 bytes (133,767 characters) at 025837a9, and the image's copy ... has the same size"; the cut "now end[s] inside step 4"; "The Rules ... start at character 1,323"; the last sentence "occurs once"; "On older Claude Code versions it was 20,000"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:12-14`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the base commit, the installed file and HEAD; does not establish the cut size on future versions.

`wc -c -m` gives 133767 / 133843 for the installed copy, and `cmp` says it is byte-identical to 025837a9's (paraphrased — no quote available because these are command results). `### 4. Claim spot-check` is at 57,986 and `### 4b.` at 60,513, so character 60,000 falls in step 4. At HEAD they are at 59,057 and 61,584, so it still does. E4 shows 20,000 on 2.1.334 to 2.1.337 and 60,000 from 2.1.347.

**Evidence:** `skills/dev-cycle/SKILL.md:686`, `:720`, R3/logs/ctx2-all.log
**Legibility-target:** for-author

## Claim 4: "over 2026-12-23 alone, found 8 summaries that cut the skill and were followed by an iteration on the cut copy. Part of the file was read back after 2 of them"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 2026-12-24T04:14Z; does not establish how much was read back.

E1 and E2 both print: "compactions that cut the skill: 14 ; with an iteration starting on the cut copy: 8 ; of those, part of the file read back: 2".

**Evidence:** R3/logs/ctx2.log, R3/logs/ctx2-until.log
**Legibility-target:** for-author

## Claim 5: The invariants (last sentence ends the Wait paragraph and stands nowhere else; the words `ctx2.py` looks for are unchanged; no record field and no reference file added)

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD; does not bind later edits beyond what test 1 pins.

With whitespace normalized, "Never poll for an answer." occurs once at HEAD, at the file's end. "The outer loop. The inner loop" (`skills/dev-cycle/SKILL.md:12`) occurs once. The skill diff has two hunks, and neither touches the record template (paraphrased — no quote available because this is an absence in the diff).

**Evidence:** `skills/dev-cycle/SKILL.md:12`, `:1604`
**Legibility-target:** for-author

## Claim 6: The step table; "The commits since ... ecc696df changed step 7's merge entry ..., one dispatch bullet in step 10 and the final message's list. No step the rule names moved"; the rule "ends at character 2,392"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:26-36`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence, order and content of each named place; does not establish that these occasions catch every cut.

- Headings: `### 7. Collect` (:867), `### 9. Record and land` (:1224), `### 10. Dispatch` (:1489).
- "Then land WT's branch" (:1422) follows the reader test's "A run still going 2700 s (45 minutes)" bound.
- `:1548` has "now wait for the check inside this iteration", and the block ends "Land as step 9 does (1 to 4), always".
- `git diff ecc696df 025837a9` on the skill has exactly the three areas named. The rule spans characters 1,323 to 2,392.

**Evidence:** `skills/dev-cycle/SKILL.md:20-32`, `:867`, `:1224`, `:1422`, `:1489`, `:1548`
**Legibility-target:** for-author

## Claim 7: "What I changed from the design's text, and why" (the list, and whether it is complete)

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:38-49`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every wording difference between the design's section 6 text and HEAD; does not judge the reasons, or confirm what the review itself showed.

I compared the two texts clause by clause, and each difference is on the list:
- the no-gap definition
- the reread of a short range
- the stop when a gap stays
- the pointer to the Rules, and the final-message clause
- the "own mention" clause
- the reordering
- the reason in the wakeup sentence

The design's dropped "and check that the last sentence came" is covered by the first two bullets. The six occasions are unchanged. The design does end only "If the file cannot be read, stop.", as the second bullet says. H2 does say a gate "refuses and names what went unenforced" (`docs/constraints.md`, H2). The design's check, the last sentence alone, would pass both slips described.

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md` section 6, `skills/dev-cycle/SKILL.md:20-32`
**Legibility-target:** for-author

## Claim 8: "(29 of 29 in the design) ... no such wakeup has been seen after 2.1.337. `wake.py`, run again for this unit, still shows none since 2026-12-10"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this machine's transcripts at 2026-12-24T04:14Z; does not establish what such a wakeup does on the current version.

With the design's cutoff, the `/dev-cycle` rows are 6 + 7 + 16 = 29, all "FULL dev-cycle". The last `scheduled /loop` is ('2026-12-10', '2.1.337') with and without the cutoff.

**Evidence:** R3/logs/wake.log, R3/logs/wake-until.log
**Legibility-target:** for-author

## Claim 9: "one Read of the installed copy from step 4b's heading (line 707) returned everything to the last sentence"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one Read in my session, repeating the author's; does not establish the limit in other sessions, which the doc says itself.

I ran Read on `/opt/claude-workflows/skills/dev-cycle/SKILL.md` with offset 707 and no limit, at about 2026-12-24T04:14Z. It returned lines 707 ("### 4b. Deep-audit check (conditional)") to 1589 ("... Never poll for an answer."). A tool result has no exit code or log file.

**Evidence:** `/opt/claude-workflows/skills/dev-cycle/SKILL.md:707-1589`
**Legibility-target:** for-author

## Claim 10: "Nothing gives bare `/dev-cycle` as a wakeup's prompt ..." and the rest of the search section

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:51-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tree and exclusions the doc names; does not cover the excluded directories.

- I repeated the `git grep`. The skill's description, its closing words and row 72 ("one full cycle per iteration under `/loop /dev-cycle`") all use the long form.
- The other step 9 and step 10 uses read "never by a wakeup" (`skills/dev-cycle/SKILL.md:1296`, `:1548`).
- The only bare command near scheduling is `docs/roadmap.md:139`, a possible host cron job running `claude -p "/dev-cycle"`, which is not a wakeup.
- The Done line at `docs/roadmap.md:532` agrees. It says "a `/loop` wakeup adds no copy" without the version limit this doc gives.

**Evidence:** `docs/decisions/log.md:95`, `docs/roadmap.md:139`, `:532`, `skills/dev-cycle/SKILL.md:4`, `:1296`, `:1548`, `:1604`
**Legibility-target:** for-author

## Claim 11: The FP entries (FP-082, FP-106, FP-152, FP-156, FP-163) and what each is

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:61-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entries' existence and glosses; does not establish that no other entry applies, and the installer half-sentence is Claim 12.

All five exist, each with `cause:vacuous-assertion`. FP-152 is "sed-range-runs-past-file-into-concatenated-siblings-heading" (:295). FP-163 is "all-tests-relocate-the-subject-so-real-default-is-untested" (:306).

**Evidence:** `docs/failure-patterns.md:225`, `:249`, `:295`, `:299`, `:306`
**Legibility-target:** for-automated-gate

## Claim 12: "whether the image holds the file is the installer's own test"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:64`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which bats files test staging of `skills/`; does not establish that any test looks inside a built image.

The installer's tests show that a `skills` tree is staged and installed, using stub files: `[ -d "$root/devcontainer-config/claude-home/skills" ]` (`test/cc-isolated-functions.bats:940`; excerpt ends inside its test) and `diff -r "$ROOT/skills" "$CLAUDE_HOME_DIR/skills"` (`test/install-host.bats:297`; excerpt ends inside its test). I found no test that names this file in the image, or that checks the Dockerfile's `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:516`). Precise version: the installer's tests cover staging the skills tree; that the image holds this file was observed, not tested.

**Evidence:** `test/cc-isolated-functions.bats:940`, `test/install-host.bats:297`, `devcontainer-config/Dockerfile:516`
**Legibility-target:** for-author

## Claim 13: "`scripts/confine-tests.sh --probe` exits 3 here. Its first line: 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.'"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe and the hermeticity lint; does not cover the author's full `scripts/run-tests.sh` run, which I did not repeat (E7 ran 29 related tests).

I ran `scripts/confine-tests.sh --probe` in WT at about 2026-12-23T20:14-08:00: exit 3, with the quoted line first. I did not capture that output to a file. The lint exits 0 (E8).

**Evidence:** `scripts/confine-tests.sh`, R3/logs/herm.log, R3/logs/suite.log
**Legibility-target:** for-automated-gate

## Claim 14: "about 40 lines. The skill is not an enforcement file by `hooks/live-verify-gate.sh`'s patterns"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:70`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two patterns and the size; does not judge the choice to skip `/self-eval`.

Both patterns start `^devcontainer-config/` (`enforcement=` and `host_tools=` in the hook), so neither changed path matches. 44 lines were added. The "pr-prep step 3a" reference is right: step 3, part a, lists Self-eval (`workflows/pr-prep.md:160`).

**Evidence:** `hooks/live-verify-gate.sh`, `workflows/pr-prep.md:160`
**Legibility-target:** for-automated-gate

## Claim 15: The mutation table ("the test named went red")

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:74-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row, each occasion removed on its own; does not establish that text outside the table is pinned.

Every row reproduced with the test the table names (E5, E6), and the unchanged file passes both. Three changes outside the table stay green: removing ", all in one message", removing the wakeup sentence's reason, and rewording "Then land WT's branch" (Claim 23).

**Evidence:** R3/logs/mut.log, R3/logs/mut2.log
**Legibility-target:** for-orchestrator-synthesis

## Claim 16a: The restated "It did not work if" test, steps 1, 2 and 4, the list's position and most of its fields, and the "cannot tell" messages

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:85-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers running the steps as written and agreement with the design's test; the "ranges read" field is 16b.

- The list is third from last in the output ("last but two"), with the six fields in the order given.
- `ctx2.json` is written to the current directory.
- A future DAY printed "cannot tell: no cycle record on or after that day", exit 1. The script's two other "cannot tell" exits concern the marker words and missing summary records.
- "other" does appear for one item on 2026-12-23.
- "about 9 days" is the design's figure.

**Evidence:** R3/logs/ctx2.log, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md` Appendix B
**Legibility-target:** for-author

## Claim 16b: "the ranges read within 5 minutes"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:93`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the script records for a Read; does not establish how often a Read fails or comes back short.

The script records the range each call asked for, not what came back. It reads only `tool_use` blocks: `if isinstance(b,dict) and b.get('type')=='tool_use':`, then `'%s+%s'%(b['input'].get('offset',1),b['input'].get('limit','page'))` (design, Appendix B; excerpt ends inside the per-line loop, remainder read). It never looks at a tool result. So a Read that errored or came back short counts as covered, which is the slip the new rule was written for (`:40`). Precise version: "the ranges asked for within 5 minutes; whether each came back whole has to be looked up".

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md` Appendix B
**Legibility-target:** for-author

## Claim 17: Figures and next steps taken from the design ("under 3% of an iteration"; unit 2 is two blocks; option 10 is the hook; the interim; Appendix C is `wake.py`)

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:4-5`, `:114-122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the design doc; does not re-derive the design's cost replay.

The design says "The pick saves about 14,300 against today, under 3%", lists option 10 as "A hook that puts the text back after a compaction", and gives the same interim and watch in its "For the dev cycle" items 2 and 3. All twelve paths under "Files read" exist.

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md` sections 3 and 6, "For the dev cycle"
**Legibility-target:** for-author

## Claim 18: The rule's occasions, "this skill's last sentence, the end of its Wait paragraph", and the path

**Location:** `skills/dev-cycle/SKILL.md:20-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named place and the file exist; does not establish that a session notices a summary.

Each occasion exists (Claim 6). The Wait paragraph opens at `:1591` and the file ends "Never poll for an answer." (`:1604`). The path is a root-owned `-r--r--r--` file, readable here.

**Evidence:** `skills/dev-cycle/SKILL.md:20-32`, `:1591-1604`, `/opt/claude-workflows/skills/dev-cycle/SKILL.md`
**Legibility-target:** for-author

## Claim 19: "that is a stop (the Rules), and the final message says that the skill's text was cut"

**Location:** `skills/dev-cycle/SKILL.md:31-32`
**Type:** Reference / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the Rules' definition and that a 20,000-character copy holds it; does not establish what a stop means between iterations, where there is none to end.

The Rules say "Each stop ends the iteration there ... and is filed once ... either way also in the final message" (elided; whole bullet read). That text starts at character 7,234, inside the smallest cut seen. The rule adds what the message says and contradicts nothing there.

**Evidence:** `skills/dev-cycle/SKILL.md:31-32`, Rules bullet "Scripts run through d6"
**Legibility-target:** for-author

## Claim 20: The no-gap condition, the reread and the stop agree with each other

**Location:** `skills/dev-cycle/SKILL.md:21-32`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the logic of the paragraph; does not establish compliance.

"Whole" is "runs without a gap to this skill's last sentence". A range that "failed or came back short is a gap: Read it again", and "a gap [that] stays" is the stop. The read starts at the last visible heading, so it overlaps the copy and leaves no hole at the cut. The file's one mention of the ending describes it without quoting it, so the rule cannot satisfy itself.

**Evidence:** `skills/dev-cycle/SKILL.md:21-32`
**Legibility-target:** for-author

## Claim 21: "never bare `/dev-cycle`, which adds this whole skill to the conversation again each time"

**Location:** `skills/dev-cycle/SKILL.md:1600-1602`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all observed `/dev-cycle` wakeups up to 2.1.356 and typed ones up to 2.1.357; does not establish that `/loop /dev-cycle` adds none today, which the sentence does not claim.

E3: 27 of 27 scheduled `/dev-cycle` wakeups added the full text, 12 of them while a full copy was already there. So did 19 of 19 typed ones.

**Evidence:** R3/logs/wake.log
**Legibility-target:** for-author

## Claim 22: Test 1's title and first comments ("the first 20,000 bytes alone (never more than 20,000 characters), the smallest copy a summary has left. The blank line after it must be there too")

**Location:** `test/scripts/build-loop-orchestrator.bats:1831-1838`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the placement check and the pinned clauses; does not pin ", all in one message" or the opening sentence.

Moving the rule past the mark, or letting the mark cut it, both give "the rule is not whole in the first 20,000 bytes" (E5). 20,000 is the smallest cut in E4. Each pinned clause goes red when removed.

**Evidence:** R3/logs/mut.log, R3/logs/ctx2-all.log
**Legibility-target:** for-author

## Claim 23: "What the rule names is where it says: the steps, step 10's wait, and the last sentence at the end of the Wait paragraph and nowhere else"

**Location:** `test/scripts/build-loop-orchestrator.bats:1845-1851`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three headings, step 10's wait and the last sentence; does not establish that step 9 still holds a land, or that the steps stay in order.

Renaming any of the three headings, rewording step 10's wait, or adding a second copy of the last sentence goes red (E5, E6). The rule also names "step 9's land", but only step 9's heading is checked: changing "Then land WT's branch" to "Then finish" leaves both tests green (E5, "step 9 land para renamed"). Precise version: "the steps' headings, step 10's wait, and the last sentence ...", or add an assertion on the land.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1847-1851`, `skills/dev-cycle/SKILL.md:1422`, R3/logs/mut.log, R3/logs/mut2.log
**Legibility-target:** for-author

## Claim 24: "SKILL.md's Wait paragraph gives every wakeup the prompt /loop /dev-cycle, never bare /dev-cycle"

**Location:** `test/scripts/build-loop-orchestrator.bats:1854-1857`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence's presence in the Wait paragraph; does not cover its reason clause or a session's actual wakeups.

It goes red when the prompt is made bare and when the sentence is removed. It stays green when only the reason is removed, which the title does not claim to cover.

**Evidence:** R3/logs/mut.log
**Legibility-target:** for-author

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:64`): the installer's tests cover staging a skills tree with stubs, not that the image holds this file.
- **Claim 16b** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:93`): `ctx2.py` lists the ranges asked for, so a failed or short Read counts as covered when the watch is judged. Of the three, this one could change a result: say to check that each range came back whole.
- **Claim 23** (`test/scripts/build-loop-orchestrator.bats:1845`): "step 9's land" is named by the rule, but only step 9's heading is pinned.

### Unverifiable
- **Claim 2b** (commit 91bab84c): that A2 to A5 and C1 to C3 are fixed needs the rubric, which this pass was told not to read.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the code-fact-check format covering every checkable claim in the diff, returned as your final message.
- Answered: yes — all five listed areas checked; one commit-message clause left Unverifiable because its source was off limits
- Out of scope: the full `scripts/run-tests.sh` run (I ran 29 related tests and the lint), the design's cost replay, and the four review files in the diff
- Escalate: compare rubric rows A2 to A5 and C1 to C3 with 26e12c37..91bab84c (Claim 2b); consider the Claim 16b wording before the watch is filed from this doc
- Decisions I made: rated Claim 23 Mostly accurate because the comment can be read as covering everything the rule names; reading "the steps" as headings only would make it Verified
