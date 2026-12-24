# Code Fact-Check Report

**Commit:** 0bd28392
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-23-dev-cycle-skill-read-back
**Scope:** whole branch, `main...HEAD` (`docs/reviews/` left out), plus its three commit messages
**Checked:** 2026-12-23
**Total claims checked:** 29
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Merged from the three replicate reports beside this file, most severe verdict first. Each claim's text is the winning replicate's; "Claim N" inside a claim's text, and the logs named R1, R2, R3 or E1 to E6, are that replicate's own. The reports of passes 1 and 2 (26e12c37, 91bab84c) were in this file before; git keeps them.

---

## Claim 1: "A long conversation is summarized without warning, and then only the first part of this skill comes back"

**Location:** `skills/dev-cycle/SKILL.md:20-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cut recorded on 2026-12-23/24; does not establish what a future Claude Code version does.
**Legibility-target:** for-orchestrator-synthesis

All 14 cuts in E2's `cuts` line are 60,000 characters, on versions 2.1.356 and 2.1.357 (paraphrased — no quote available because the evidence is a list of tuples in script output).

**Evidence:** `R1/ctx/ctx.out` (E2)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "Covers the cuts seen in this machine's transcripts; does not establish future limits."

---

## Claim 2: "runs without a gap to this skill's last sentence, the end of its Wait paragraph"

**Location:** `skills/dev-cycle/SKILL.md:21-24`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where the last sentence stands and that it occurs once; does not establish that a model judges "no gap" correctly.
**Legibility-target:** for-author

The file ends `"Answer, then start `/loop /dev-cycle` again." Never poll for an answer.` (`SK:1604`), inside the paragraph that opens `Wait (D12, Q-152 [2])`. A count gives 1 occurrence. The no-gap condition, the reread and the stop agree: a short range is a gap, it is read again, and a gap that stays is a stop. No retry count is stated.

**Evidence:** `skills/dev-cycle/SKILL.md:1591-1604`, `R1/mut.log` (E1, "quote elsewhere": "the last sentence is in the skill 2 times")
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the text's internal consistency; sets no limit on how often a failed range is retried before the gap "stays"." · r3: "Covers existence, order and uniqueness; does not establish that a model follows the rule." · r3: "Covers what a stop does; the Rules define a stop by cases and effect, not in one definition. A stop after step 10's wait leaves the check's result unlanded, although step 10 says that land is "never skipped"; the text does not say which wins."

---

## Claim 3: the occasions: "at the start of every iteration, before step 7, before step 9's land, before step 10 and after step 10's wait for the health check"

**Location:** `skills/dev-cycle/SKILL.md:24-26`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named place exists, in that order; does not establish that these occasions are enough.
**Legibility-target:** for-orchestrator-synthesis

`### 7. Collect` (`SK:867`), `### 9. Record and land` (`:1224`) with "Then land WT's branch" (`:1422`), and `### 10. Dispatch` (`:1489`) all exist. Step 10 says "now wait for the check inside this iteration, never by a wakeup" (`:1548`) and later "Land as step 9 does (1 to 4), always".

**Evidence:** `skills/dev-cycle/SKILL.md:867`, `:1224`, `:1422`, `:1489`, `:1547-1576`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers that each place exists and is in order; the last applies only when a check is running; does not establish that a model stops there." · r3: "Covers existence, order and uniqueness; does not establish that a model follows the rule."

---

## Claim 4: "Read `/opt/claude-workflows/skills/dev-cycle/SKILL.md` ... Only that file counts"

**Location:** `skills/dev-cycle/SKILL.md:26-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the running image and the Dockerfile's copy target; does not establish that the next image holds the new text.
**Legibility-target:** for-orchestrator-synthesis

The path is a regular file, `-r--r--r-- 1 root root 133843`. The session's own skill path resolves to it. The Dockerfile has `COPY claude-home/ /opt/claude-workflows/`, then `chown -R root:root` and mode 0444.

**Evidence:** `devcontainer-config/Dockerfile:509-535`, `ls -la` and `readlink -f` output
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the current image; that image predates this branch, so its file does not hold the rule yet." · r3: "Covers existence, order and uniqueness; does not establish that a model follows the rule."

---

## Claim 5: "that is a stop (the Rules), and the final message says that the skill's text was cut"

**Location:** `skills/dev-cycle/SKILL.md:30-31`
**Type:** Reference / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the Rules' definition; does not establish that a stop before a land leaves its filing on main (the skill says that uncommitted filing is discarded).
**Legibility-target:** for-author

The Rules say: "Each stop ends the iteration there ... and is filed once: in the `you: judgment` entry the step names, if it names one ... else the line and stderr go in one agent work item (below) ... either way also in the final message". The new rule names no entry, so the agent-item branch applies. "The final message says" adds to that and contradicts nothing.

**Evidence:** `skills/dev-cycle/SKILL.md:33-172` (Rules, "Scripts run through d6")
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what the Rules say a stop does; does not establish handling for a summary that lands between iterations." · r3: "Covers what a stop does; the Rules define a stop by cases and effect, not in one definition. A stop after step 10's wait leaves the check's result unlanded, although step 10 says that land is "never skipped"; the text does not say which wins."

---

## Claim 6: "never bare `/dev-cycle`, which adds this whole skill to the conversation again each time"

**Location:** `skills/dev-cycle/SKILL.md:1594-1596`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers every scheduled bare `/dev-cycle` in the transcripts, versions 2.1.337 to 2.1.356; does not establish the harness's rule, nor that `/loop /dev-cycle` adds none today (the text does not claim that).
**Legibility-target:** for-orchestrator-synthesis

All 27 of 27 scheduled `/dev-cycle` wakeups added `FULL dev-cycle`: 15 when the copy was cut, 12 when it was full. Medium because this is observation of an external program.

**Evidence:** `R1/ctx/wake.out` (E3)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every bare `/dev-cycle` in this machine's transcripts to 04:32Z; does not establish that `/loop /dev-cycle` adds none on versions after 2.1.337." · r3: "Covers all 46 bare events recorded up to the run, on 2.1.334 to 2.1.357; does not establish that `/loop /dev-cycle` adds none now, and the skill does not say so."

---

## Claim 7: first test's title and comments on the 20,000 bytes, the blank line and "sect stops before it"

**Location:** `test/scripts/build-loop-orchestrator.bats:1831-1848`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the window, the blank-line guard and the reason `awk` replaces `sect`; does not establish that 20,000 stays the smallest cut.
**Legibility-target:** for-automated-gate

`r="$(head -c 20000 "$K" | awk ...` prints `END` only at the blank line. A rule moved past the mark, or straddling it, goes red ("the rule is not whole in the first 20,000 bytes"). `sect` exits at `/^### /`, and step 9's record template holds `### Steps` (`SK:1390`) before the land text at `:1422`.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:22-24`, `R1/mut.log` (E1)
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers what each assertion checks and that it goes red (claim 13's run); ", all in one message" is not asserted." · r3: "Covers the position check; 20,000 is the smallest cut seen in the transcripts, not a guaranteed floor."

---

## Claim 8: first test's comments on what is asserted ("What whole means ... when to check, what to read, and a stop"; "What the rule names is where it says"; "nowhere else")

**Location:** `test/scripts/build-loop-orchestrator.bats:1838-1852`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each clause the comments name; does not cover the rule's opening sentence or "all in one message", which no assertion pins (removing "all in one message" stays green) and no comment claims.
**Legibility-target:** for-automated-gate

Each of the 27 changes to something this test asserts turned it red. These include each of the six occasions alone, the gap half of the stop alone, and each of the three headings. "Rule quotes the last sentence" goes red at the wording check first; the once-only count was shown to work separately, by adding the sentence elsewhere.

**Evidence:** `R1/mut.log` (E1)
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers what each assertion checks and that it goes red (claim 13's run); ", all in one message" is not asserted." · r3: "Covers each asserted clause and heading; pins that the named text exists in its step, not its order within the step."

---

## Claim 9: "SKILL.md's Wait paragraph gives every wakeup the prompt /loop /dev-cycle, never bare /dev-cycle"

**Location:** `test/scripts/build-loop-orchestrator.bats:1855-1858`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the sentence is present in the Wait paragraph; does not cover its reason clause, or a contradicting sentence elsewhere.
**Legibility-target:** for-automated-gate

It goes red both when the prompt is made bare and when the sentence is removed. The first test stays green in both cases, as RD's table says.

**Evidence:** `R1/mut.log` (E1)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that the Wait paragraph holds that sentence; does not check its reason clause or look for a contradicting sentence elsewhere." · r3: "Covers the sentence's presence in the Wait paragraph; the reason clause after it is not pinned."

---

## Claim 10: sizes and offsets (133,843 bytes, 133,767 characters, the same in the image; the cut now ends in step 4; Rules at 1,323; last sentence once; 20,000 on older versions; "under 3%")

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:4`, `:12-14`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file at 025837a9 and the installed copy, which are byte-identical by `cmp`; does not describe HEAD, which has 134,991 characters with the Rules at 2,412.
**Legibility-target:** for-author

Step 4 starts at character 57,986 and step 4b at 60,513, so character 60,000 falls in step 4, and still does at HEAD. DS has "20,000 characters on Claude Code 2.1.336 and 2.1.337" and "saves about 14,300 against today, under 3%". The cuts recorded so far end at `## Done`, because they were of the previous image's shorter file.

**Evidence:** `skills/dev-cycle/SKILL.md:686`, `:720`; DS:42, DS:196; `wc` and `cmp` output
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with the design; does not re-derive its replay." · r2: "Covers file offsets and byte equality of the image copy with 025837a9; does not establish a cut observed in step 4 in a live session." · r3: "Covers the pre-change file at 025837a9, main and the image; does not describe the branch's file (134,991 characters, Rules at 2,412), which RD does not claim." · r3: "Covers agreement with the Design; not the Design's replay itself."

---

## Claim 11: "found 8 summaries that cut the skill and were followed by an iteration on the cut copy. Part of the file was read back after 2 of them"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers record day 2026-12-23 as of 04:32Z; does not establish how much was read back.
**Legibility-target:** for-orchestrator-synthesis

E2 prints "with an iteration starting on the cut copy: 8 ; of those, part of the file read back: 2".

**Evidence:** `R1/ctx/ctx.out` (E2)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "True of the transcripts at 2026-12-24T04:32Z; does not establish that either read-back was complete." · r3: "Covers the counts as of the run time; transcripts grow, so later runs can differ."

---

## Claim 12: Invariants (last sentence only at the end; the marker words unchanged; no record field, no reference file)

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD; does not cover later edits beyond what the tests pin.
**Legibility-target:** for-automated-gate

`ctx2.py` exits with "cannot tell: the skill no longer holds the words" when `MARK` is missing, and it ran to the end against HEAD. The diff touches SK in the rule and the Wait paragraph only, and adds nothing under `skills/dev-cycle/references/`.

**Evidence:** `R1/ctx/ctx.out` (E2), `git diff --stat main...HEAD`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers HEAD's text and the branch diff; does not bind later edits beyond what the test pins." · r3: "Covers this diff only."

---

## Claim 13: the step table, "The commits since ... (ecc696df) changed ...", "No step the rule names moved", "ends at character 2,410"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:26-36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ecc696df..025837a9 on SK and all five table rows; "moved" means order and heading, not line number.
**Legibility-target:** for-author

The word diff has four places: the entry-body lines, the new `**Open points.**` paragraph, one step 10 bullet ("or is a merge entry's [3]"), and the final message's list ("with their open points"). The rule runs from character 1,323 to 2,410. The 45-minute bound ("2700 s (45 minutes)") comes before the land.

**Evidence:** `git diff ecc696df 025837a9 -- skills/dev-cycle/SKILL.md`; `skills/dev-cycle/SKILL.md:20-33`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers headings, order, the named phrases and the full ecc696df..main skill diff; the "always lands" cell holds when the `1.` line reads `running at`." · r3: ""Moved" means order and place in the flow; line numbers did shift."

---

## Claim 14: "What I changed from the design's text, and why": the list and its completeness

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:40-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a clause-by-clause comparison of DS:295 and DS:298 with `SK:20-31` and `:1594-1596`; does not judge the reasons.
**Legibility-target:** for-orchestrator-synthesis

Every difference is covered by a bullet: the no-gap definition, "can still see", the reread, the gap stop, the pointer to the Rules, the summary's mention, the order, and the wakeup reason and its place. DS does end "and check that the last sentence came ... If the file cannot be read, stop", with no outcome given for a missing last sentence. DS does expect the missing part to be "over what one Read returns". The Rules end at character 14,530 at HEAD, inside the first 20,000. The 29-of-29 figure is Claim 15.

**Evidence:** DS:293-300; `skills/dev-cycle/SKILL.md:20-31`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers a clause-by-clause comparison with `DESIGN:295` and `DESIGN:298`, plus the wakeup counts; does not cover what a review report said, since those files were off limits." · r3: "Covers every wording difference between the Design's quoted rule and the shipped one; not whether the changes are good ones."

---

## Claim 15: "bare `/dev-cycle` adds the whole skill again each time (29 of 29 in the design)"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the design's 29 counts; the conclusion, and the skill's own sentence, stand (Claim 6).
**Legibility-target:** for-author

The design's row is "`/dev-cycle`, typed **or** as a wakeup prompt ... 29 of 29". With the design's cutoff, `wake.py` splits that into 13 scheduled wakeups (6 cut, 7 full) and 16 typed commands whose state before was `none`. For those 16 it was the session's first load, not "again". The precise version: 29 of 29 added the whole text, 13 of them as wakeups in a running conversation (27 of 27 by now).

**Evidence:** DS:35, `R1/ctx/extra.log` (E3b), `R1/ctx/wake.out` (E3)
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers a clause-by-clause comparison with `DESIGN:295` and `DESIGN:298`, plus the wakeup counts; does not cover what a review report said, since those files were off limits." · r3: "Covers what these transcripts show; does not establish what a `/loop /dev-cycle` wakeup adds on today's Claude Code, which RD says itself."

---

## Claim 16: "its reason did not hold here … In this session one Read of the installed copy from step 4b's heading (line 707) returned everything to the last sentence."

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
**Replicate verdicts:** r1=Verified · r2=Unverifiable · r3=Verified
**Replicate annotations:** r1: "Covers one Read from line 707 in my session, not the author's; does not establish it for other sessions, versions or a longer file." · r3: "Covers this Claude Code version and this size; does not establish it for the orchestrator's session or a larger file."

---

## Claim 17: "no such wakeup has been seen after 2.1.337 ... still shows none since 2026-12-10"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the transcripts on this machine as of 04:33Z; does not cover other machines.
**Legibility-target:** for-orchestrator-synthesis

E3 prints `scheduled /loop ('2026-11-25', '2.1.332') ('2026-12-10', '2.1.337')`.

**Evidence:** `R1/ctx/wake.out` (E3)
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers a clause-by-clause comparison with `DESIGN:295` and `DESIGN:298`, plus the wakeup counts; does not cover what a review report said, since those files were off limits." · r3: "Covers what these transcripts show; does not establish what a `/loop /dev-cycle` wakeup adds on today's Claude Code, which RD says itself."

---

## Claim 18: the search for other text naming the wakeup prompt, and its results

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:53-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers my re-run of the described searches with the same exclusions; "other uses" is read as uses outside the Wait paragraph, which has further wakeup mentions that the new sentence governs.
**Legibility-target:** for-orchestrator-synthesis

- No hit gives bare `/dev-cycle` as an instruction for a wakeup. The nearest are DS:35, which describes past behaviour, and `docs/roadmap.md:139`, a cron idea using `claude -p "/dev-cycle"`.
- The skill's description (`SK:4`), its closing words (`:1604`) and log row 72 ("under `/loop /dev-cycle` (C5)") agree.
- The two other uses read "never by a wakeup" (`SK:1296`, `:1548`).
- `docs/roadmap.md:532` sits under `## Done` (`:524`) and says "a `/loop` wakeup adds no copy, and after a summary only its first 60,000 characters return".

**Evidence:** `git grep` output; `docs/decisions/log.md:95`; `docs/roadmap.md:532`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the same terms and exclusions rerun at HEAD; does not cover the excluded directories." · r3: "Covers tracked text in the stated scope; does not cover the excluded trees."

---

## Claim 19: the failure-pattern entries FP-082, FP-106, FP-152, FP-156, FP-163 and their glosses

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:61-64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each entry's symptom and cause; does not establish that no other entry applies.
**Legibility-target:** for-author

All five read `cause:vacuous-assertion`. FP-152's symptom is `sed-range-runs-past-file-into-concatenated-siblings-heading`, and FP-163's is `all-tests-relocate-the-subject-so-real-default-is-untested`. Both match the glosses.

**Evidence:** `docs/failure-patterns.md:225`, `:249`, `:295`, `:299`, `:306`
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers the FP lines, the installer tests' text, the probe and the lint; does not establish that the full `scripts/run-tests.sh` passes." · r3: "Covers the entries' meaning and that such installer tests exist; I did not run those installer tests."

---

## Claim 20: "the installer's tests cover copying the `skills` tree and the Dockerfile's `COPY` line, and no test looks for this file in a built image (it is in the current one)"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:64`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that these assertions exist; those two suites were not run, and only `test/` was searched for the image path.
**Legibility-target:** for-author

`diff -r "$ROOT/skills" "$CLAUDE_HOME_DIR/skills"` (`test/install-host.bats:297`) and `grep -E '^COPY claude-home/ /opt/claude-workflows/'` (`test/cc-isolated-functions.bats:827`). The only hit for `/opt/claude-workflows/skills` under `test/` is this branch's own wording pin.

**Evidence:** `test/install-host.bats:297`, `test/cc-isolated-functions.bats:826-827`
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the FP lines, the installer tests' text, the probe and the lint; does not establish that the full `scripts/run-tests.sh` passes." · r3: "Covers the entries' meaning and that such installer tests exist; I did not run those installer tests."

---

## Claim 21: "`scripts/confine-tests.sh --probe` exits 3 here. Its first line: ..."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe and the lint (exit 0); I ran the changed suite (78 of 78 ok), not all of `scripts/run-tests.sh`.
**Legibility-target:** for-automated-gate

Exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, word for word.

**Evidence:** `R1/probe.log` (E4), `R1/lint.log` (E5), `R1/suite.log` (E6)
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers the FP lines, the installer tests' text, the probe and the lint; does not establish that the full `scripts/run-tests.sh` passes." · r3: "Covers this container. The hermeticity lint is clean; I did not run the full `scripts/run-tests.sh`."

---

## Claim 22: "the rule, the wakeup sentence and two tests, about 40 lines"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:70`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the size of SK plus T against main; nothing depends on the figure.
**Legibility-target:** for-author

`git diff --numstat` gives SK 16 added and 1 removed, and T 29 added: 45 added, 46 changed. It was 41 at the first commit. The precise version is "about 45", which the last commit message already has ("46 code lines").

**Evidence:** `git diff --numstat main...HEAD -- skills test`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r2: "Covers changed lines in `skills/` and `test/`; the doc's own lines are not counted." · r3: "Covers the hook's two patterns; does not judge whether skipping self-eval is right (pr-prep asks for it on "any new or modified skills/workflows")."

---

## Claim 23: "The skill is not an enforcement file by `hooks/live-verify-gate.sh`'s patterns"; the self-eval note

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:70-72`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate's two patterns and that pr-prep step 3a names self-eval; whether skipping it is justified is a judgment, not checked.
**Legibility-target:** for-orchestrator-synthesis

Both patterns start `^devcontainer-config/` (`hooks/live-verify-gate.sh:116` and `host_tools=` below it). Step 3a lists "**Self-eval** ... rubric assessment of any new or modified skills/workflows" (`workflows/pr-prep.md:160`), and the doc states openly that it was not run.

**Evidence:** `hooks/live-verify-gate.sh:113-127`, `workflows/pr-prep.md:160`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the hook's two patterns and where the self-eval step stands; does not judge the reason for skipping it, which pr-prep lists for "any new or modified skills/workflows"." · r3: "Covers the hook's two patterns; does not judge whether skipping self-eval is right (pr-prep asks for it on "any new or modified skills/workflows")."

---

## Claim 24: the change/red-test table

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:74-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row, reproduced with my own script; does not establish what the author's script did.
**Legibility-target:** for-automated-gate

Every listed change turned the named test red and left the other green. The clone was clean afterwards.

**Evidence:** `R1/mut.log` (E1)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every row, with each occasion removed on its own; does not establish that all wording is pinned." · r3: "Covers every row of the table, each of the six occasions separately; does not establish that unlisted text is pinned."

---

## Claim 25: "How to run it": the steps, the output's place and fields, `OFFSET+page`, `other`, the three "cannot tell" messages, `ctx2.json`, 9 days

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:89-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script as printed in DS Appendix B; of the three messages only "no cycle record" was triggered, the other two were read in the code. It does not establish that nobody resumes an old-image session after DAY.
**Legibility-target:** for-orchestrator-synthesis

- Appendix B's one Python block is byte-identical to `ctx2.py`.
- `print(sorted(ev))` is followed by exactly two prints ("references read", "compactions"), so the list is last but two. Its fields come in the documented order.
- `b['input'].get('limit','page')` and `or 'other'` match the text.
- `if any(s[3] for s in sess.values()) and not cuts` fires when only non-dev-cycle sessions were summarized.
- A DAY with no record printed "cannot tell: no cycle record on or after that day", exit 1.
- DS:301 has "about 56 iterations, or 9 days".

**Evidence:** DS:445-541, `R1/ctx/ctx.out` (E2), `R1/ctx/extra.log` (E3b)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the commands, the output's position and fields, and the three "cannot tell" exits; does not cover a session resumed across the release, where a cut made before DAY is listed if a later iteration follows it." · r3: "Covers the list's position, its six fields, and the `+page` and `other` forms; the script does not see a read by `head`, `tail` or another command outside `sed -n`, `cat` and `awk`, and does not print which installed path was read." · r3: "Two messages were triggered; the "compactions, but no record" one was read, not triggered."

---

## Claim 26: the restated "It did not work if" test, and "For the dev cycle"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:87`, `:116-122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with DS:301-302 and DS:330-333; does not establish that the test tells a good rule from a bad one.
**Legibility-target:** for-orchestrator-synthesis

The same terms appear: first 6, followed by an iteration on that copy, within 5 minutes of the first response, from the last heading to the end. The outcomes match too: unit 2 to Next, or option 10 and no unit 2. If a wakeup adds a copy, "the form stays and only the cost estimate changes" (DS:298).

**Evidence:** DS:298-302, DS:330-333
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers agreement with the design; does not predict the outcome." · r3: "Covers sameness of meaning with the Design; not the test's statistical strength." · r3: "Covers agreement with the Design; not the Design's replay itself."

---

## Claim 27: what the three commit messages say was changed, and their sizes

**Location:** commits 26e12c37, 91bab84c, 74b985f8
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the described changes and line counts; not the rubric row IDs (Claim 28).
**Legibility-target:** for-author

- 26e12c37: the parent version of the rule told the reader to "Look for this skill's last sentence", and made a failed read-back a stop.
- 91bab84c: it replaces that with "runs without a gap", the reread and the gap stop, and pins them in T. 16+1+28 = 45 lines, as stated.
- 74b985f8: it splits the "cannot tell" messages, says the script "prints the ranges asked for, not what came back", moves the wakeup sentence to the first wakeup, adds "and can still see", and pins "Then land WT's branch". 16+1+29 = 46 lines, as stated.

**Evidence:** `git diff 26e12c37 91bab84c`, `git diff 91bab84c 74b985f8`, `git diff --numstat`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the described content against each commit's own tree, and the sizes 45 and 46; does not cover the rubric row labels (claim 25)." · r3: "Covers the described edits and both sizes; does not establish the rubric row numbers (Claim 2)."

---

## Claim 28: rubric rows ("A1", "A2 to A5 and C1 to C3 are fixed too", "A6, A7", "A8 to A10, C5 and C6 are fixed too, and C7 is accepted")

**Location:** commits 91bab84c, 74b985f8
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the mapping from row IDs to fixes; the changes themselves are Claim 27.
**Legibility-target:** for-orchestrator-synthesis

The rows are in the rubric under `docs/reviews/`, which my brief told me not to read (paraphrased — no quote available because the source file is off limits to this run). Anyone allowed to open that rubric can check it.

**Evidence:** `git log main..HEAD`
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers nothing about the rows; the changes tied to A1, A6 and A7 are in the diffs." · r3: "Covers only that the row IDs cannot be checked here; says nothing against them."

---

## Claim 29: "after a summary the orchestrator works without the second half of its rules and nothing tells it to look"

**Location:** `DOC:4`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what a cut copy says about being cut; does not establish how often the note is acted on.
**Legibility-target:** for-author

The missing half is right. "Nothing tells it to look" is too strong, because Claude Code's own note does. `DESIGN:39` says the cut text ends "[... skill content truncated for compaction; use Read on the skill path if you need the full text]". `DESIGN:209` says "only the truncation note says so". Precise version: nothing in the skill tells it to look, only Claude Code's truncation note.

**Evidence:** `DESIGN:39`, `DESIGN:209`
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 15** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`)
- **Claim 22** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:70`)
- **Claim 29** (`DOC:4`)

### Unverifiable
- **Claim 16** (`DOC:47`)
- **Claim 28** (commits 91bab84c, 74b985f8)

## Escalations

- r1, r2, r3 → orchestrator: compare the rubric rows named in 91bab84c and 74b985f8 with the rubric (Claim 28).
- r2 → orchestrator: one default Read from line 707 was refused in its session (26,458 tokens against 25,000), against `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:47` (Claim 16).
- r3 → security-reviewer: a stop after step 10's wait leaves the check's result unlanded, although step 10 says that land is "never skipped"; the text does not say which wins (`skills/dev-cycle/SKILL.md:26`, `:30`, `:1546-1572`).

## Verdict stability

Clusters: 29. Agreed: 26. Disagreed: 3. Agreement rate: 90%.

- Claim 15: r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
- Claim 16: r1=Verified · r2=Unverifiable · r3=Verified
- Claim 22: r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
