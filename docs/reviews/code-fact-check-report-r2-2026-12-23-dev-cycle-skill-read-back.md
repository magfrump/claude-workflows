Commit: 0bd28392

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dev-cycle-skill-read-back (feat/dev-cycle-skill-read-back)
**Scope:** `main...HEAD` without `docs/reviews/`, plus the three commit messages
**Checked:** 2026-12-23 local (2026-12-24 04:32 to 04:38 UTC)
**Total claims checked:** 25
**Summary:** 21 verified, 2 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Paths used below:
- `DOC` = `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md`
- `DESIGN` = `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`
- `SKILL` = `skills/dev-cycle/SKILL.md`
- `BATS` = `test/scripts/build-loop-orchestrator.bats`
- `W` = the worktree
- `R2` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-dev-cycle-skill-read-back/p3/r2`, my scratch directory with captured output

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`. I ran only the branch's two new tests and the lint, not the full suite.

---

## Claim 1: "after a summary the orchestrator works without the second half of its rules and nothing tells it to look"

**Location:** `DOC:4`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what a cut copy says about being cut; does not establish how often the note is acted on.
**Legibility-target:** for-author

The missing half is right. "Nothing tells it to look" is too strong, because Claude Code's own note does. `DESIGN:39` says the cut text ends "[... skill content truncated for compaction; use Read on the skill path if you need the full text]". `DESIGN:209` says "only the truncation note says so". Precise version: nothing in the skill tells it to look, only Claude Code's truncation note.

**Evidence:** `DESIGN:39`, `DESIGN:209`

---

## Claim 2: The possible saving is "real but small (under 3% of an iteration)"; unit 2 waits on this unit's result

**Location:** `DOC:4-5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the design; does not re-derive its replay.
**Legibility-target:** for-orchestrator-synthesis

`DESIGN:196`: "The pick saves about 14,300 against today, under 3%." `DESIGN:334`: "**Unit 2** goes to Next, held by that watch."

**Evidence:** `DESIGN:196`, `DESIGN:334`

---

## Claim 3: "133,843 bytes (133,767 characters) at 025837a9", same size in the image; the 60,000 cut ends inside step 4; 20,000 on older versions; the Rules start at character 1,323; the last sentence occurs once; `sect` pins by section

**Location:** `DOC:12-14`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers file offsets and byte equality of the image copy with 025837a9; does not establish a cut observed in step 4 in a live session.
**Legibility-target:** for-orchestrator-synthesis

- Computed sizes and offsets match, and the image copy is identical to 025837a9 (paraphrased — no quote available because these are computed counts).
- Step 4 starts at 57,986 and 4b at 60,513 at 025837a9; at HEAD they start at 59,075 and 61,602.
- All 14 cuts in today's transcripts end at `## Done` (step 6), because those sessions held older, shorter text. "Now end inside step 4" therefore rests on the offsets, as the doc's second source says.
- The 20,000 figure is `DESIGN:42`. The helper is `BATS:24`: `sect() { awk -v h="$1" …`.

**Evidence:** `SKILL:686`, `SKILL:720`, `DESIGN:42`, `BATS:24`, `R2/ctx.out`

---

## Claim 4: "run over 2026-12-23 alone, found 8 summaries that cut the skill and were followed by an iteration on the cut copy. Part of the file was read back after 2 of them."

**Location:** `DOC:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** True of the transcripts at 2026-12-24T04:32Z; does not establish that either read-back was complete.
**Legibility-target:** for-orchestrator-synthesis

`python3 -I ctx2.py W 2026-12-23`, cwd `R2`, exit 0, 04:32Z. It printed: "with an iteration starting on the cut copy: 8 ; of those, part of the file read back: 2". The script is identical to the design's Appendix B. Transcripts grow, so later runs can differ.

**Evidence:** `R2/ctx.out`

---

## Claim 5: Invariants: the last sentence ends the Wait paragraph and stands nowhere else; `ctx2.py`'s marker words are unchanged; no record field and no reference file

**Location:** `DOC:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers HEAD's text and the branch diff; does not bind later edits beyond what the test pins.
**Legibility-target:** for-orchestrator-synthesis

"Never poll for an answer." is the file's last text and occurs once with whitespace collapsed. `SKILL:11` still has "The outer loop. The inner loop". The diff touches one skill file, one test and docs (paraphrased — no quote available because the claim covers absence).

**Evidence:** `SKILL:11`, `SKILL:1604`

---

## Claim 6: All steps the rule names still exist; what changed since ecc696df; the table; the rule "ends at character 2,410"

**Location:** `DOC:26-36`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers headings, order, the named phrases and the full ecc696df..main skill diff; the "always lands" cell holds when the `1.` line reads `running at`.
**Legibility-target:** for-orchestrator-synthesis

- The diff has only step 7's merge-entry changes, one step 10 dispatch bullet and the final-message list.
- The headings are at `SKILL:867`, `SKILL:1224` and `SKILL:1489`.
- The reader test's bound is "2700 s (45 minutes)", and it comes before "Then land WT's branch".
- Step 10: "now wait for the check inside this iteration" and "Land as step 9 does (1 to 4), always".
- The rule spans offsets 1,323 to 2,410.

**Evidence:** `SKILL:20-31`, `SKILL:867`, `SKILL:1224`, `SKILL:1489`, `SKILL:1548`

---

## Claim 7: The list of changes from the design's text, its reasons, and its completeness

**Location:** `DOC:40-45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a clause-by-clause comparison with `DESIGN:295` and `DESIGN:298`, plus the wakeup counts; does not cover what a review report said, since those files were off limits.
**Legibility-target:** for-orchestrator-synthesis

- Every substantive difference is listed. The only unlisted one is trivial: "the wakeup's prompt" became "Every wakeup's prompt".
- The design's check was "check that the last sentence came", with no outcome given when it did not. Both named slips would pass it.
- The Rules' stop text starts at character 7,252, inside 20,000.
- H2 asks for a gate that "refuses"; S3 says "never restated".
- `python3 -I wake.py 2026-12-23T08:00:00`, cwd `R2`, exit 0, 04:37Z: bare `/dev-cycle` 6+7+16 = 29, all `FULL dev-cycle`. Scheduled `/loop` was last seen 2026-12-10 on 2.1.337. The uncut run (04:32Z) agrees on that date.

**Evidence:** `DESIGN:295`, `DESIGN:298`, `docs/constraints.md:6`, `docs/constraints.md:17`, `R2/wake-cutoff.out`, `R2/wake.out`

---

## Claim 8: "its reason did not hold here … In this session one Read of the installed copy from step 4b's heading (line 707) returned everything to the last sentence."

**Location:** `DOC:47`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one repeat of the same Read on the same image file; does not establish what the author's session returned, or what a Read with `allow_large` returns.
**Legibility-target:** for-author

Line 707 is right for the installed copy, but **my repeat gave the opposite result**. `Read(/opt/claude-workflows/skills/dev-cycle/SKILL.md, offset=707)`, with no limit, at about 04:37Z, failed: "File content (26458 tokens) exceeds maximum allowed tokens (25000) … set limit to 728 or less". There is no shell exit code, because this was a tool call.

So the design's reason ("over what one Read returns") does hold for a default Read here. The doc's "Limits vary" allows for this, and the rule itself is unaffected: it asks for ranges and treats a failed one as a gap. Settling the claim needs the author's call and its parameters. A safe rewording says that one Read may refuse the whole range (26,458 tokens against a 25,000 limit in one session).

**Evidence:** `R2/read707.txt`, `DESIGN:297`

---

## Claim 9: The search for the wakeup prompt and its results

**Location:** `DOC:53-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the same terms and exclusions rerun at HEAD; does not cover the excluded directories.
**Legibility-target:** for-orchestrator-synthesis

- No hit gives bare `/dev-cycle` as the prompt to use. The bare hits near "wakeup" are this doc, its brief, the design and the new test, all describing or forbidding it.
- Log row 72 says "one full cycle per iteration under `/loop /dev-cycle`".
- `SKILL:1296` and `SKILL:1548` both say "never by a wakeup".
- `docs/roadmap.md:532` is under `## Done` and says a `/loop` wakeup adds no copy.

**Evidence:** `docs/decisions/log.md:95`, `docs/roadmap.md:532`, `SKILL:1296`, `SKILL:1548`

---

## Claim 10: Gotchas: the five FP entries, what the installer's tests cover, and the probe

**Location:** `DOC:61-66`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FP lines, the installer tests' text, the probe and the lint; does not establish that the full `scripts/run-tests.sh` passes.
**Legibility-target:** for-orchestrator-synthesis

- FP-082, FP-106, FP-152, FP-156 and FP-163 say what the doc says (for example FP-163, "all-tests-relocate-the-subject-so-real-default-is-untested").
- `test/cc-isolated-functions.bats:827` greps `^COPY claude-home/ /opt/claude-workflows/`; line 940 checks the staged `skills` directory.
- No test opens the image's skill file (paraphrased — no quote available because the claim covers absence). The file is in the current image, root-owned and read-only.
- `scripts/confine-tests.sh --probe`, cwd `W`, 04:37Z, exit 3, with the quoted first line.
- `scripts/hermeticity-lint --root .`, cwd `W`, about 04:36Z, exit 0.

**Evidence:** `docs/failure-patterns.md:225`, `docs/failure-patterns.md:249`, `docs/failure-patterns.md:295`, `docs/failure-patterns.md:299`, `docs/failure-patterns.md:306`, `test/cc-isolated-functions.bats:827`, `test/cc-isolated-functions.bats:940`, `R2/probe.out`, `R2/lint.out`

---

## Claim 11: "One step: the rule, the wakeup sentence and two tests, about 40 lines."

**Location:** `DOC:70`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers changed lines in `skills/` and `test/`; the doc's own lines are not counted.
**Legibility-target:** for-author

The first commit had 41 lines. HEAD has 46 (skill +16 −1, test +29), which is what commit 74b985f8 states. Precise version: "46 lines", or "about 45".

**Evidence:** `SKILL:20-31`, `SKILL:1594-1596`, `BATS:1831-1858`

---

## Claim 12: The skill is not an enforcement file by the gate's patterns; self-eval is pr-prep step 3a and was not run

**Location:** `DOC:70-72`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's two patterns and where the self-eval step stands; does not judge the reason for skipping it, which pr-prep lists for "any new or modified skills/workflows".
**Legibility-target:** for-orchestrator-synthesis

Both patterns start with `^devcontainer-config/(`, so no path under `skills/` matches. `workflows/pr-prep.md:160` lists self-eval under step 3's "a. Generate reviews".

**Evidence:** `hooks/live-verify-gate.sh:110-125`, `workflows/pr-prep.md:160`

---

## Claim 13: The mutation table: each change turns the named test red

**Location:** `DOC:74-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row, with each occasion removed on its own; does not establish that all wording is pinned.
**Legibility-target:** for-automated-gate

`python3 ../mut.py`, cwd `R2/copy`, exit 0, 04:34Z, running `bats -f 'brief 2026-12-23-dev-cycle-skill-read-back'` per change. The unchanged file passes both tests before and after. Every listed change turned only the named test red. Two clauses the table does not list are unpinned, and removing them stays green: ", all in one message", and the wakeup sentence's "which adds this whole skill … each time".

**Evidence:** `R2/mut.out`

---

## Claim 14: The restated "It did not work if" test, how to run it, and the messages

**Location:** `DOC:87-96`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commands, the output's position and fields, and the three "cannot tell" exits; does not cover a session resumed across the release, where a cut made before DAY is listed if a later iteration follows it.
**Legibility-target:** for-orchestrator-synthesis

- The condition matches `DESIGN:301`.
- The list is the third line from the end, with the six fields in the stated order.
- `OFFSET+page` and `other` come from the script's `b['input'].get('limit','page')` and `or 'other'`.
- `python3 -I ctx2.py W 2026-12-24`, cwd `R2`, exit 1, 04:32Z: "cannot tell: no cycle record on or after that day".
- The "compactions, but no record" exit counts any session but only dev-cycle skill text, as the doc says (static).
- "About 9 days" is `DESIGN:301`; 8 in one day is claim 4.

**Evidence:** `DESIGN:301`, `DESIGN:460`, `DESIGN:487`, `DESIGN:495`, `DESIGN:533`, `R2/ctx.out`

---

## Claim 15: "For the dev cycle": the watch, its outcomes, the two facts to note, and the interim

**Location:** `DOC:116-122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the design; does not predict the outcome.
**Legibility-target:** for-orchestrator-synthesis

It matches `DESIGN:331-333`: "All six read back whole within 5 minutes: unit 2 moves to Next". `DESIGN:302` names option 10 as the fallback, "and do not build unit 2".

**Evidence:** `DESIGN:298`, `DESIGN:302`, `DESIGN:331-333`

---

## Claim 16: "A long conversation is summarized without warning, and then only the first part of this skill comes back."

**Location:** `SKILL:20-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cuts seen in this machine's transcripts; does not establish future limits.
**Legibility-target:** for-orchestrator-synthesis

Same run as claim 4 (exit 0, 04:32Z): all 14 put-back copies are 60,000 characters, on 2.1.356 and 2.1.357.

**Evidence:** `R2/ctx.out`

---

## Claim 17: The occasions: any summary, every iteration's start, "before step 7, before step 9's land, before step 10 and after step 10's wait for the health check"

**Location:** `SKILL:24-27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each place exists and is in order; the last applies only when a check is running; does not establish that a model stops there.
**Legibility-target:** for-orchestrator-synthesis

`SKILL:867` is `### 7. Collect`. Step 9 has "Then land WT's branch". `SKILL:1489` is `### 10. Dispatch`. `SKILL:1548` has "now wait for the check inside this iteration".

**Evidence:** `SKILL:867`, `SKILL:1224-1488`, `SKILL:1489`, `SKILL:1548`

---

## Claim 18: "this skill's last sentence, the end of its Wait paragraph"; the no-gap condition, the reread and the stop agree

**Location:** `SKILL:21-31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text's internal consistency; sets no limit on how often a failed range is retried before the gap "stays".
**Legibility-target:** for-orchestrator-synthesis

The Wait paragraph is the last one and ends "Never poll for an answer." The three parts chain: whole means "without a gap"; "A range that failed or came back short is a gap: Read it again"; "or a gap stays, that is a stop". The rule describes the sentence without quoting it.

**Evidence:** `SKILL:20-31`, `SKILL:1591-1604`

---

## Claim 19: "that is a stop (the Rules), and the final message says that the skill's text was cut"

**Location:** `SKILL:30-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the Rules say a stop does; does not establish handling for a summary that lands between iterations.
**Legibility-target:** for-orchestrator-synthesis

The Rules: "Each stop ends the iteration there … and is filed once … either way also in the final message." The new clause adds content to that message and contradicts nothing. That text is at character 7,252, so a 20,000-character copy has it.

**Evidence:** `SKILL:33-184` (the Rules, "Scripts run through d6" bullet)

---

## Claim 20: "`/opt/claude-workflows/skills/dev-cycle/SKILL.md`" is the image's path

**Location:** `SKILL:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the current image; that image predates this branch, so its file does not hold the rule yet.
**Legibility-target:** for-orchestrator-synthesis

The file is there, `-r--r--r-- root root`, 133,843 bytes. `devcontainer-config/Dockerfile:516`: `COPY claude-home/ /opt/claude-workflows/`.

**Evidence:** `devcontainer-config/Dockerfile:516`

---

## Claim 21: "never bare `/dev-cycle`, which adds this whole skill to the conversation again each time"

**Location:** `SKILL:1594-1596`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every bare `/dev-cycle` in this machine's transcripts to 04:32Z; does not establish that `/loop /dev-cycle` adds none on versions after 2.1.337.
**Legibility-target:** for-orchestrator-synthesis

`python3 -I wake.py`, cwd `R2`, exit 0, 04:32Z: all 27 scheduled and 19 typed bare `/dev-cycle` prompts added `FULL dev-cycle`. In 12 of the scheduled ones a full copy was already there.

**Evidence:** `R2/wake.out`

---

## Claim 22: First test: its title and three comments

**Location:** `BATS:1831-1853`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each assertion checks and that it goes red (claim 13's run); ", all in one message" is not asserted.
**Legibility-target:** for-automated-gate

- 20,000 bytes can never hold more than 20,000 characters; here they are slightly fewer, since 20,000 characters take 20,014 bytes.
- 20,000 is the smallest cut the design saw (`DESIGN:42`).
- "sect stops before it" is right: `sect` on step 9 finds "Then land WT's branch" 0 times, because the record template's `### Steps` ends it.
- The "nowhere else" count also catches a quote wrapped over two lines.

**Evidence:** `BATS:1831-1853`, `SKILL:1390`, `R2/mut.out`

---

## Claim 23: Second test: "gives every wakeup the prompt /loop /dev-cycle, never bare /dev-cycle"

**Location:** `BATS:1855-1858`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the Wait paragraph holds that sentence; does not check its reason clause or look for a contradicting sentence elsewhere.
**Legibility-target:** for-automated-gate

It goes red when the prompt is made bare and when the sentence is removed (claim 13's run).

**Evidence:** `BATS:1855-1858`, `R2/mut.out`

---

## Claim 24: What the three commit messages say about the change, and their size notes

**Location:** commits 26e12c37, 91bab84c, 74b985f8
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the described content against each commit's own tree, and the sizes 45 and 46; does not cover the rubric row labels (claim 25).
**Legibility-target:** for-orchestrator-synthesis

- 26e12c37's rule says "Look for this skill's last sentence" and has the stop.
- 91bab84c has "runs without a gap", the reread and "or a gap stays", and its tests pin them.
- 74b985f8 moves the wakeup sentence to the first wakeup, adds "and can still see", pins step 9's land and corrects the "cannot tell" text.
- Sizes: 16+1+28 = 45 and 16+1+29 = 46.

**Evidence:** `SKILL:20-31`, `SKILL:1591-1604`, `BATS:1831-1858`, `DOC:85-96`

---

## Claim 25: Rubric references: "rubric A1", "A2 to A5 and C1 to C3 are fixed", "A6, A7", "A8 to A10, C5 and C6 are fixed too, and C7 is accepted"

**Location:** commits 91bab84c, 74b985f8
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing about the rows; the changes tied to A1, A6 and A7 are in the diffs.
**Legibility-target:** for-orchestrator-synthesis

The rubric is one of the `docs/reviews/*-2026-12-23-dev-cycle-skill-read-back.md` files I was told not to read. Checking needs a comparison of its row labels and statuses with these messages.

**Evidence:** commits 91bab84c, 74b985f8

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`DOC:4`): "nothing tells it to look" should read "nothing in the skill tells it to look"; Claude Code's truncation note does say so.
- **Claim 11** (`DOC:70`): "about 40 lines" is 46 at HEAD.

### Unverifiable
- **Claim 8** (`DOC:47`): one Read from line 707 did not return everything when I repeated it; it was refused at 26,458 tokens against a 25,000 limit. Reword the sentence and "its reason did not hold here", or name the parameters used. The skill's rule needs no change.
- **Claim 25** (commits 91bab84c, 74b985f8): rubric row labels need a check by someone allowed to read the rubric.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the code-fact-check format covering every checkable claim in the diff, returned as your final message.
- Answered: yes; all five named areas covered, with the rubric row labels the one part I could not check.
- Out of scope: the `docs/reviews/` files for this branch (told not to read), the full test suite (not run), and design quality.
- Escalate: claim 8, a doc sentence that a repeat contradicts; claims 1 and 11 are one-phrase fixes.
- Decisions I made: rated claim 8 Unverifiable, not Incorrect, because it describes the author's own session; grouped related claims, as the brief asks.
