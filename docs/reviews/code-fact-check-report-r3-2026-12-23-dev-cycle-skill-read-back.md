Commit: 0bd28392

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dev-cycle-skill-read-back (branch feat/dev-cycle-skill-read-back)
**Scope:** main...HEAD (main ab8dabce), docs/reviews/ left out; the three commit messages included
**Checked:** 2026-12-23 (runs 2026-12-24 04:33-04:38 UTC)
**Total claims checked:** 24
**Summary:** 23 verified, 0 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Notes for the reader:
- Captured output is in `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-dev-cycle-skill-read-back/p3/r3/`, called `R3/` below.
- HEAD is a merge of main. `git show --stat` lists only three briefs and a cycle record for it, none of them on this branch's subject paths.
- I compared the claims with `docs/reviews/hallucination-patterns.md`. None matches a logged pattern. The counts, the class of most past entries, were re-run rather than read.
- "RD" is `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md`. "Design" is `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`.

---

## Claim 1: Commit messages: what each commit did, and "Size: 45 / 46 code lines against main"

**Location:** commits 26e12c37, 91bab84c, 74b985f8
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the described edits and both sizes; does not establish the rubric row numbers (Claim 2).

`git diff --numstat` against main gives `16 1` + `28 0` = 45 at 91bab84c, and `16 1` + `29 0` = 46 at 74b985f8. The diff 26e12c37..74b985f8 shows the no-gap rule, the reread, the stop on a gap, the moved wakeup sentence and the corrected "cannot tell" text (paraphrased — no quote available because the evidence is a multi-hunk diff).
**Evidence:** `skills/dev-cycle/SKILL.md:20-31`, `skills/dev-cycle/SKILL.md:1594-1596`
**Legibility-target:** for-automated-gate

## Claim 2: Commit messages: "(rubric A1)", "(rubric A6, A7)", "A8 to A10, C5 and C6 are fixed too, and C7 is accepted", "A2 to A5 and C1 to C3 are fixed too"

**Location:** commits 91bab84c, 74b985f8
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that the row IDs cannot be checked here; says nothing against them.

The rows are in `docs/reviews/code-review-rubric-2026-12-23-dev-cycle-skill-read-back.md`, which the brief told me not to read (paraphrased — no quote available because the file was off limits). The orchestrator can settle this by reading that rubric. RD's "The review showed two honest slips" (`:63`) has the same source.
**Evidence:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:42`
**Legibility-target:** for-orchestrator-synthesis

## Claim 3: RD "What exists": sizes, cut position, offsets, last sentence once, `sect`

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:12-14`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pre-change file at 025837a9, main and the image; does not describe the branch's file (134,991 characters, Rules at 2,412), which RD does not claim.

`wc` gives 133,843 bytes and 133,767 characters for 025837a9 and for the image; `cmp` finds them and main identical. `## Rules` is at 1,323. Step 4 runs from 57,986 to 60,513, so a 60,000 cut lands inside it. It still does on the branch (59,075 to 61,602). "Never poll for an answer." occurs once. The 20,000 figure for older versions is the Design's own observation.
**Evidence:** `/opt/claude-workflows/skills/dev-cycle/SKILL.md:20`, `/opt/claude-workflows/skills/dev-cycle/SKILL.md:673-707`, `test/scripts/build-loop-orchestrator.bats:24`
**Legibility-target:** for-author

## Claim 4: RD "run over 2026-12-23 alone, found 8 summaries that cut the skill and were followed by an iteration on the cut copy. Part of the file was read back after 2 of them."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts as of the run time; transcripts grow, so later runs can differ.

Command: `timeout 500 python3 -I ctx2.py WORKTREE 2026-12-23`; cwd `R3/run`; exit 0; 2026-12-24 04:33:08 UTC. It printed "with an iteration starting on the cut copy: 8 ; of those, part of the file read back: 2". The scripts in p3 equal the Design's three appendix blocks byte for byte.
**Evidence:** `R3/run/ctx.out`
**Legibility-target:** for-automated-gate

## Claim 5: RD "Invariants": `ctx2.py`'s marker words unchanged; no record field, no reference file

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this diff only.

`SKILL.md:12` still reads "The outer loop. The inner loop". The diff adds no file under `skills/` and does not touch the record template (paraphrased — no quote available because the claim is an absence).
**Evidence:** `skills/dev-cycle/SKILL.md:12`
**Legibility-target:** for-author

## Claim 6: RD: what changed since ecc696df, the table of steps, "No step the rule names moved", rule ends at character 2,410

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:26-36`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** "Moved" means order and place in the flow; line numbers did shift.

`git diff ecc696df main -- skills/dev-cycle/SKILL.md` has hunks only in step 7's merge entry, step 10's send-back bullet and the final message. The rule spans characters 1,323-2,410 and `## Rules` starts at 2,412. The reader test's "2700 s (45 minutes)" bound comes before "Then land WT's branch" in step 9.
**Evidence:** `skills/dev-cycle/SKILL.md:20-33`, `skills/dev-cycle/SKILL.md:867`, `skills/dev-cycle/SKILL.md:1224-1430`, `skills/dev-cycle/SKILL.md:1489-1572`
**Legibility-target:** for-author

## Claim 7: RD "What I changed from the design's text, and why" is accurate and complete

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:38-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every wording difference between the Design's quoted rule and the shipped one; not whether the changes are good ones.

Each difference falls under a listed item: whole = no gap; a gap is a stop; the stop points to the Rules; the "own mention" clause; the new order; the reason and place of the wakeup sentence. The Design's "and check that the last sentence came" is gone because the no-gap condition covers it. "all in one message", the path and the "Only that file counts" sentence are word for word. The six occasions are the same. H2 ("fails closed and loudly") and S3 ("never restated") are cited correctly.
**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:292-298`, `docs/constraints.md:6`, `docs/constraints.md:17`
**Legibility-target:** for-orchestrator-synthesis

## Claim 8: RD: "29 of 29 in the design"; no `/loop /dev-cycle` wakeup after 2.1.337, none since 2026-12-10

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what these transcripts show; does not establish what a `/loop /dev-cycle` wakeup adds on today's Claude Code, which RD says itself.

Commands: `python3 -I wake.py` (04:33:11 UTC, exit 0) and the same with `2026-12-23T08:00:00` (04:38:04 UTC, exit 0); cwd `R3/run`. The cutoff run gives 6+7+16 = 29 bare events, all "FULL dev-cycle". The full run gives 46 of 46, 12 of them while a full copy was already there. The last scheduled `/loop` is `('2026-12-10', '2.1.337')`.
**Evidence:** `R3/run/wake.out`, `R3/run/wake-cutoff.out`
**Legibility-target:** for-author

## Claim 9: RD "one Read of the installed copy from step 4b's heading (line 707) returned everything to the last sentence"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this Claude Code version and this size; does not establish it for the orchestrator's session or a larger file.

I repeated it: Read tool, `file_path=/opt/claude-workflows/skills/dev-cycle/SKILL.md`, `offset=707`, no limit, about 04:34 UTC. It returned lines 707 to 1589 without a cut, ending "Never poll for an answer." A Read has no cwd or exit code, and I saved no output file.
**Evidence:** `/opt/claude-workflows/skills/dev-cycle/SKILL.md:707-1589`
**Legibility-target:** for-author

## Claim 10: RD "Other text that names the wakeup prompt": scope and results of the search

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:51-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked text in the stated scope; does not cover the excluded trees.

My repeat of the `git grep` found no bare `/dev-cycle` given as a wakeup prompt. The nearest hit is `docs/roadmap.md:139`, a host cron idea (`claude -p "/dev-cycle"`), which is not a wakeup. The skill's description (`:4`), its closing words (`:1604`) and log row 72 say `/loop /dev-cycle`. The two other uses read "never by a wakeup". The roadmap Done line (`:532`) says "a `/loop` wakeup adds no copy, and after a summary only its first 60,000 characters return", which agrees.
**Evidence:** `skills/dev-cycle/SKILL.md:4`, `skills/dev-cycle/SKILL.md:1296`, `skills/dev-cycle/SKILL.md:1548`, `skills/dev-cycle/SKILL.md:1604`, `docs/decisions/log.md:95`, `docs/roadmap.md:532`
**Legibility-target:** for-author

## Claim 11: RD "Gotchas": the five FP entries, and what the installer's tests cover

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:61-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entries' meaning and that such installer tests exist; I did not run those installer tests.

All five entries read `cause:vacuous-assertion`. FP-152 is `sed-range-runs-past-file-...` and FP-163 is `all-tests-relocate-the-subject-so-real-default-is-untested`. Tests check `[ -d "$root/devcontainer-config/claude-home/skills" ]` and `'^COPY claude-home/ /opt/claude-workflows/'`. No test names this file in a built image (paraphrased — no quote available because the claim is an absence of grep results). The current image has the file.
**Evidence:** `docs/failure-patterns.md:225`, `docs/failure-patterns.md:249`, `docs/failure-patterns.md:295`, `docs/failure-patterns.md:299`, `docs/failure-patterns.md:306`, `test/cc-isolated-functions.bats:827`, `test/cc-isolated-functions.bats:940`
**Legibility-target:** for-author

## Claim 12: RD "`scripts/confine-tests.sh --probe` exits 3 here", with its first line

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container. The hermeticity lint is clean; I did not run the full `scripts/run-tests.sh`.

`timeout 60 bash scripts/confine-tests.sh --probe`; cwd the worktree; about 04:33 UTC; exit 3. First line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." `scripts/hermeticity-lint --root .` exits 0: "146 test file(s) checked, no unstubbed network spawns." Both outputs were seen in the tool result and not saved to a file.
**Evidence:** `scripts/confine-tests.sh`, `scripts/hermeticity-lint`
**Legibility-target:** for-automated-gate

## Claim 13: RD "not an enforcement file by `hooks/live-verify-gate.sh`'s patterns"; self-eval is pr-prep step 3a; "about 40 lines"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:70-72`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's two patterns; does not judge whether skipping self-eval is right (pr-prep asks for it on "any new or modified skills/workflows").

Both patterns start `^devcontainer-config/`, and neither changed path does. Step 3's part a lists "**Self-eval** (`/self-eval <target>`)". The actual size is 46 changed lines.
**Evidence:** `hooks/live-verify-gate.sh:116-124`, `workflows/pr-prep.md:160`
**Legibility-target:** for-orchestrator-synthesis

## Claim 14: RD's mutation table: each change turned the named test red

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:74-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row of the table, each of the six occasions separately; does not establish that unlisted text is pinned.

`timeout 550 python3 -I ../mut.py`; cwd `R3/clone`; exit 0; 04:33:50 UTC. The control passes both tests, and every listed change turned the named test red and only that one. Two extra probes stayed green: removing ", all in one message" and removing the wakeup sentence's reason. RD, the titles and the comments do not claim either is pinned.
**Evidence:** `R3/mut.py`, `R3/mut.out`
**Legibility-target:** for-automated-gate

## Claim 15: RD "It did not work if" restates the Design's test

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:87`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sameness of meaning with the Design; not the test's statistical strength.

The Design has the same first 6, the same 5 minutes from the first response, and the same span "from the last heading in the cut copy to the end".
**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:301`
**Legibility-target:** for-orchestrator-synthesis

## Claim 16: RD "How to run it", steps 1 to 4

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:89-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list's position, its six fields, and the `+page` and `other` forms; the script does not see a read by `head`, `tail` or another command outside `sed -n`, `cat` and `awk`, and does not print which installed path was read.

Same run as Claim 4. The list is followed by exactly two lines ("references read ...", "compactions ..."), so it is "last but two". Items hold time, cut, minutes, iterations, heading and ranges, for example `('2026-12-23T16:48', 'cut60k', -0.0, 1, '## Done', ['other'])`. The script takes `b['input'].get('limit','page')` for a Read and falls back to `'other'`.
**Evidence:** `R3/run/ctx.out`, `R3/run/ctx2.py`
**Legibility-target:** for-author

## Claim 17: RD: what the script prints and writes, and the three "cannot tell" messages

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:96`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Two messages were triggered; the "compactions, but no record" one was read, not triggered.

- `ctx2.py WORKTREE 2027-01-05` (cwd `R3/run`, 04:33 UTC): exit 1, "cannot tell: no cycle record on or after that day".
- With the marker words changed in the clone (04:37 UTC): exit 1, "cannot tell: the skill no longer holds the words this script finds it by".
- The third fires on `any(s[3] for s in sess.values()) and not cuts`. `cuts` holds only dev-cycle skill records, so sessions that ran no dev cycle do cause it.
- The run printed no conversation text and wrote `ctx2.json`. "about 9 days" is the Design's figure.
- The two exit messages were seen in the tool results and not saved to a file.

**Evidence:** `R3/run/ctx2.py`, `R3/run/ctx2.json`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:301`
**Legibility-target:** for-author

## Claim 18: RD header and "For the dev cycle": "under 3% of an iteration", unit 2, option 10, interim, watch

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:4-5`, `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:114-122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the Design; not the Design's replay itself.

The Design: "The pick saves about 14,300 against today, under 3%." Its section 6 and its "For the dev cycle" items 2 to 4 give the same outcomes, and its Appendix C is `wake.py`. RD refines the Design's "cannot tell" outcome by adding "run it again later", as it explains.
**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:196`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:302`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:331-333`
**Legibility-target:** for-orchestrator-synthesis

## Claim 19: Skill: the occasions the rule names exist; the last sentence ends the Wait paragraph; the path is the real image path

**Location:** `skills/dev-cycle/SKILL.md:20-28`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence, order and uniqueness; does not establish that a model follows the rule.

Steps 7, 9 and 10 exist, with "Then land WT's branch" and "now wait for the check inside this iteration". The file ends `again." Never poll for an answer.`, inside the paragraph opening "Wait (D12". The path is a root-owned 0444 file, identical to main's skill.
**Evidence:** `skills/dev-cycle/SKILL.md:867`, `skills/dev-cycle/SKILL.md:1224`, `skills/dev-cycle/SKILL.md:1489`, `skills/dev-cycle/SKILL.md:1548`, `skills/dev-cycle/SKILL.md:1604`
**Legibility-target:** for-author

## Claim 20: Skill: "that is a stop (the Rules), and the final message says that the skill's text was cut", and its agreement with the no-gap condition and the reread

**Location:** `skills/dev-cycle/SKILL.md:22-31`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium (prose read against prose)
**Verification mode:** static
**Scope:** Covers what a stop does; the Rules define a stop by cases and effect, not in one definition. A stop after step 10's wait leaves the check's result unlanded, although step 10 says that land is "never skipped"; the text does not say which wins.

The Rules: "Each stop ends the iteration there ... and is filed once ... either way also in the final message". That sits before character 14,531, so a 20,000-character copy keeps it. The rule's parts agree: whole = copy plus visible reads with no gap; a failed or short range is a gap and is read again; a gap that stays is a stop.
**Evidence:** `skills/dev-cycle/SKILL.md:33-110`, `skills/dev-cycle/SKILL.md:1546-1572`
**Legibility-target:** for-orchestrator-synthesis

## Claim 21: Skill: "never bare `/dev-cycle`, which adds this whole skill to the conversation again each time"

**Location:** `skills/dev-cycle/SKILL.md:1594-1596`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 46 bare events recorded up to the run, on 2.1.334 to 2.1.357; does not establish that `/loop /dev-cycle` adds none now, and the skill does not say so.

Same `wake.py` run as Claim 8: all 27 scheduled and 19 typed bare events show "FULL dev-cycle".
**Evidence:** `R3/run/wake.out`
**Legibility-target:** for-author

## Claim 22: Test 1's title and comments on the 20,000 bytes and the blank line

**Location:** `test/scripts/build-loop-orchestrator.bats:1831-1837`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the position check; 20,000 is the smallest cut seen in the transcripts, not a guaranteed floor.

Same run as Claim 14. Removing the rule, or moving it past 20,000, gives "the rule is not whole in the first 20,000 bytes". A byte is never more than one character, so `head -c 20000` is the stricter reading, as the comment says. `END` is printed only at the blank line.
**Evidence:** `test/scripts/build-loop-orchestrator.bats:1836-1837`, `R3/mut.out`
**Legibility-target:** for-automated-gate

## Claim 23: Test 1's comments on the rule's clauses, the named steps, "sect stops before it", and the last sentence "at the end of the Wait paragraph and nowhere else"

**Location:** `test/scripts/build-loop-orchestrator.bats:1838-1852`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each asserted clause and heading; pins that the named text exists in its step, not its order within the step.

Same run as Claim 14; each removal is red, for example "the last sentence is in the skill 2 times". `sect` exits at the next `^### `, which in step 9 is the record template's `### Steps` (character 115,592), before "Then land WT" (117,732). So the comment is right.
**Evidence:** `test/scripts/build-loop-orchestrator.bats:24`, `skills/dev-cycle/SKILL.md:1390`, `R3/mut.out`
**Legibility-target:** for-automated-gate

## Claim 24: Test 2's title: the Wait paragraph gives every wakeup the prompt `/loop /dev-cycle`, never bare

**Location:** `test/scripts/build-loop-orchestrator.bats:1855-1858`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence's presence in the Wait paragraph; the reason clause after it is not pinned.

Same run as Claim 14: red for the bare prompt and for the sentence removed. All 28 tests matching `SKILL|skill` in this suite pass on the branch (`timeout 580 bats -f 'SKILL|skill' ...`, cwd `R3/clone`, 04:36:55 UTC, exit 0).
**Evidence:** `R3/mut.out`, `R3/orch.out`
**Legibility-target:** for-automated-gate

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
- **Claim 2** (commits 91bab84c, 74b985f8): the rubric row IDs; compare them with this branch's rubric, which I was told not to read.

No fabrication was found, so there is nothing to add to `docs/reviews/hallucination-patterns.md`. The worktree is unchanged and no process I started is still running.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the code-fact-check format covering every checkable claim in the diff, returned as your final message.
- Answered: yes; the only gap is the rubric row IDs in two commit messages.
- Out of scope: `docs/reviews/*-2026-12-23-dev-cycle-skill-read-back.md` (forbidden); the Design's replay figures (not in this diff); the full test suite.
- Escalate: check Claim 2's row IDs against the rubric.
- Decisions I made: Treated the stop after step 10's wait against "never skipped" as a scope residue in Claim 20, not a contradiction; the alternative is to split it out as an open point.
