Commit: 91bab84c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dev-cycle-skill-read-back
**Scope:** branch diff main...HEAD (`skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md`) and the two commit messages. `docs/reviews/` is left out: per the brief, no file of this unit was read there.
**Checked:** 2026-12-23
**Total claims checked:** 24 (Claim 14 is split into 14a and 14b)
**Summary:** 19 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Nothing in the skill text or the tests is wrong. The four "mostly accurate" claims are all in the research doc. Two of them (14b, 15) are copied into the watch the cycle will file, so they are the ones worth fixing. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and there is no new fabrication to log.

**Where things are**
- `RD` = `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md`
- `DD` = `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`
- `K` = `skills/dev-cycle/SKILL.md`
- `T` = `test/scripts/build-loop-orchestrator.bats`
- `R2` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-dev-cycle-skill-read-back/r2`, which holds the captured output.

**Executed runs** (2026-12-23 PST; all but the last from `R2` or below it)

| Run | Command | Exit | Time | Output |
|---|---|---|---|---|
| E1 | `python3 -I b.py /workspace 2026-12-23` (`b.py` is DD's Appendix B block, byte-identical to `ctx2.py`) | 0 | 20:13 | `R2/ctx.log` |
| E2 | `python3 -I wake.py` | 0 | 20:14 | `R2/wake.log` |
| E3 | `python3 m.py R2/repo`: 28 cases on a `git archive` copy, each running `bats -f "brief 2026-12-23-dev-cycle-skill-read-back" test/scripts/build-loop-orchestrator.bats` | 0 | 20:15-20:16 | `R2/mut.log` |
| E4 | Script probes on synthetic transcripts, and `./scripts/hermeticity-lint --root .` in `R2/repo` | see claims | 20:18 | `R2/probe.log` |
| E5 | `scripts/confine-tests.sh --probe`, in the worktree | 3 | 20:18 | `R2/probe.log` |

E1 and E2 read live transcripts, so their counts are true as of those times.

---

## Claim 1: "the skill costs too many tokens", which the design measured as real but small (under 3% of an iteration)

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:4`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the "under 3%" figure measures in DD; does not establish that DD's replay numbers are right.
**Legibility-target:** for-author

In DD the under-3% figure is the **saving** of the chosen design, not what the skill costs: "The pick saves about 14,300 against today, under 3%" (`DD:196`) and "The token saving is real but small" (`DD:11`). DD puts today's skill cost at 139,800 weighted tokens an iteration (the "1. Today" row of its cost table) against an iteration of "about 510,000" (`DD:196`), which is about 27%. Precise version: "the design measured the possible token **saving** as real but small (under 3% of an iteration)".

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:11`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:179-196`

---

## Claim 2: The sizes and offsets in "What exists"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:12-14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file at 025837a9 and the installed copy; "character 1,323" holds at 025837a9 only (at HEAD the Rules start at 2,394), and the older 20,000 cut rests on DD, not on a new observation.
**Legibility-target:** for-automated-gate

Counted directly (paraphrased — no quote available because these are computed sizes): 133,843 bytes and 133,767 characters, and the installed copy is byte-identical. The first 60,000 characters end between `### 4.` (57,986) and `### 4b.` (60,513). The Wait paragraph is last, and its last sentence occurs once.

**Evidence:** `skills/dev-cycle/SKILL.md:1591-1604`, `/opt/claude-workflows/skills/dev-cycle/SKILL.md:673-707`, `test/scripts/build-loop-orchestrator.bats:24`

---

## Claim 3: "found 8 summaries that cut the skill and were followed by an iteration on the cut copy. Part of the file was read back after 2 of them."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's own count as of 20:13 PST; does not establish that either read-back was complete.
**Legibility-target:** for-automated-gate

E1 printed "with an iteration starting on the cut copy: 8 ; of those, part of the file read back: 2" (`R2/ctx.log`). Only one of the two was within 5 minutes; the other came after 26.9.

**Evidence:** `R2/ctx.log`

---

## Claim 4: The Invariants list (last sentence unique, `ctx2.py`'s marker words unchanged, no cycle-record field, no reference file)

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers HEAD's text and changed-file list; does not establish that later edits keep these.
**Legibility-target:** for-automated-gate

`K:11` still begins "The outer loop. The inner loop", the words `ctx2.py` sets as `MARK`. The diff adds no file under `skills/` and touches no record-template line (paraphrased — no quote available because the claim covers absence of changes).

**Evidence:** `skills/dev-cycle/SKILL.md:11`, `skills/dev-cycle/SKILL.md:1382-1411`

---

## Claim 5: The steps the rule names still exist; what changed since ecc696df; the rule "ends at character 2,392"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:26-36`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all five table rows, the ecc696df..025837a9 diff of the skill, and the offset at HEAD; does not establish that a model checks at those points.
**Legibility-target:** for-automated-gate

- All three headings exist. "Then land WT's branch" follows the reader test and its "2700 s (45 minutes)" bound (`K:1302`).
- Step 10 says "now wait for the check inside this iteration" (`K:1548`), then "Land as step 9 does (1 to 4), always".
- The diff since ecc696df has exactly the three kinds of change named: step 7's merge entry with its Open points text, one dispatch bullet, and the final message's list.
- The rule runs from character 1,323 to 2,392.

**Evidence:** `skills/dev-cycle/SKILL.md:20-33`, `skills/dev-cycle/SKILL.md:867`, `skills/dev-cycle/SKILL.md:1224`, `skills/dev-cycle/SKILL.md:1302`, `skills/dev-cycle/SKILL.md:1489`, `skills/dev-cycle/SKILL.md:1547-1576`

---

## Claim 6: "What I changed from the design's text, and why" (the list, and whether it is complete)

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:40-45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a clause-by-clause comparison of DD section 6's rule and wakeup bullet with HEAD; does not cover the watch text, where RD's new handling of a DAY with no record is a further, unlisted departure from DD's "For the dev cycle" item 3.
**Legibility-target:** for-author

Every difference in the rule falls under a listed bullet. DD's text ends "and check that the last sentence came. … If the file cannot be read, stop.", with no action for a sentence that did not come, as RD says. The Rules' stop text ("Each stop / ends the iteration there … filed once … also in the final message") starts at character 7,234, inside the first 20,000. H2 and S3 say what RD takes from them (`docs/constraints.md:6`, `docs/constraints.md:17`).

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:293-298`, `skills/dev-cycle/SKILL.md:20-31`, `docs/constraints.md:6`, `docs/constraints.md:17`

---

## Claim 7: "29 of 29 in the design"; "no such wakeup has been seen after 2.1.337"; `wake.py` "still shows none since 2026-12-10"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers transcripts on this machine as of 20:14 PST; does not establish what a `/loop /dev-cycle` wakeup does on the current version, which RD also says.
**Legibility-target:** for-automated-gate

DD's table has "(29 of 29)" (`DD:35`). E2 printed `scheduled /loop ('2026-11-25', '2.1.332') ('2026-12-10', '2.1.337')`, so the last one is on that day and version.

**Evidence:** `R2/wake.log`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:35-37`

---

## Claim 8: "one Read of the installed copy from step 4b's heading (line 707) returned everything to the last sentence"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one Read with offset 707 and no limit in my session, about 20:15 PST; does not establish that every session has the same limit, which RD also says.
**Legibility-target:** for-author

I repeated it with the Read tool on `/opt/claude-workflows/skills/dev-cycle/SKILL.md`. It returned line 707 (`### 4b. Deep-audit check (conditional)`) through line 1589 ("Never poll for an answer.") with no truncation. There is no shell command, exit code or output file, because this was a tool call. DD did expect otherwise: "over what one Read returns, hence the ranges".

**Evidence:** `/opt/claude-workflows/skills/dev-cycle/SKILL.md:707-1589`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:297`

---

## Claim 9: "Nothing gives bare `/dev-cycle` as a wakeup's prompt", and the other search results

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:53-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers my own `git grep` over the same tree; in `docs/working/` a wakeup and its prompt named on different lines would be missed, by RD's search and by mine.
**Legibility-target:** for-orchestrator-synthesis

- The hits that pair a wakeup with bare `/dev-cycle` are the design and this unit's own docs, describing observed behavior or forbidding it. `docs/roadmap.md:139` has `claude -p "/dev-cycle"`, but for a host cron job, not a wakeup.
- Decision log row 72 says "one full cycle per iteration under `/loop /dev-cycle`" (`docs/decisions/log.md:95`).
- Steps 9 and 10 both say "never by a wakeup" (`K:1296`, `K:1548`) and name no prompt. The remaining uses are in the Wait paragraph itself.
- The roadmap's Done line agrees: "a `/loop` wakeup adds no copy, and after a summary only its first 60,000 characters return" (`docs/roadmap.md:532`, under `## Done` at 524).

**Evidence:** `docs/decisions/log.md:95`, `docs/roadmap.md:139`, `docs/roadmap.md:532`, `skills/dev-cycle/SKILL.md:1296`, `skills/dev-cycle/SKILL.md:1548`, `skills/dev-cycle/SKILL.md:1594-1603`

---

## Claim 10: The Gotchas' FP descriptions and the `confine-tests.sh --probe` result

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:61-67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five FP entries, the probe's exit code and first line, and a passing hermeticity lint; I did not run the full `scripts/run-tests.sh` suite.
**Legibility-target:** for-automated-gate

All five entries exist with `cause:vacuous-assertion` and the symptoms RD gives. FP-152, for example, is "sed-range-runs-past-file-into-concatenated-siblings-heading" (`docs/failure-patterns.md:295`). E5 exited 3 with exactly the quoted first line. The lint exited 0: "146 test file(s) checked, no unstubbed network spawns."

**Evidence:** `docs/failure-patterns.md:225`, `docs/failure-patterns.md:249`, `docs/failure-patterns.md:295`, `docs/failure-patterns.md:299`, `docs/failure-patterns.md:306`, `R2/probe.log`

---

## Claim 11: "whether the image holds the file is the installer's own test"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:64`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the tests that name the payload or `/opt/claude-workflows`; does not cover host-side checks outside the repo's tests.
**Legibility-target:** for-author

The tests cover the mechanism, not this file in an image. The installer test stages a fixture and checks `[ -e "$root/devcontainer-config/claude-home/skills/stub.md" ]` (`test/cc-isolated-functions.bats:957`). The image half is a grep of the Dockerfile for `^COPY claude-home/ /opt/claude-workflows/` (`test/cc-isolated-functions.bats:827`). I found no test that looks for `skills/dev-cycle/SKILL.md` in a built image. Precise version: "that the image gets the `skills` tree is covered by the installer's and Dockerfile's tests; no test checks this file in a built image". The file is present in the current image.

**Evidence:** `test/cc-isolated-functions.bats:826-847`, `test/cc-isolated-functions.bats:922-960`, `devcontainer-config/Dockerfile:509-535`, `devcontainer-config/install.sh:146`

---

## Claim 12: "about 40 lines"; the skill is not an enforcement file; self-eval is "pr-prep step 3a"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:70-72`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers size, hook patterns and the step reference; does not judge whether skipping `/self-eval` is acceptable (pr-prep lists it for "any new or modified skills/workflows").
**Legibility-target:** for-orchestrator-synthesis

The size is 44 insertions and 1 deletion outside docs. The hook's two path patterns both start `^devcontainer-config/` (`hooks/live-verify-gate.sh:116`, `hooks/live-verify-gate.sh:124`). Self-eval is listed under point **a** of step 3 (`workflows/pr-prep.md:160`).

**Evidence:** `hooks/live-verify-gate.sh:116-124`, `workflows/pr-prep.md:152-160`

---

## Claim 13: The change-to-red-test table

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:74-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row, re-run with my own mutations on a copy; does not establish that every clause of the rule is pinned.
**Legibility-target:** for-automated-gate

- Unchanged, both tests pass. Every listed change turned the named test red and left the other green.
- I also tried each of the six occasions singly, the rule straddling the 20,000 mark, and steps 9 and 10 renamed. The first test went red each time.
- Quoting the last sentence with the pinned phrases intact also fails, by the count check: "the last sentence is in the skill 2 times" (shown in my terminal at 20:17, not saved to a file; the saved case fails on a pinned phrase instead).
- Two clauses are not pinned: ", all in one message" and the wakeup sentence's reason ("which adds this whole skill…"). Removing either stays green. RD does not claim otherwise.

**Evidence:** `R2/mut.log`, `test/scripts/build-loop-orchestrator.bats:1831-1857`

---

## Claim 14a: The restated "It did not work if" test, and steps 1 to 3 of how to run it

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:87-93`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with DD, the command, the list's position and its field order; "no iteration under the old image counts" assumes no session cut before DAY is resumed on or after it, since the script also lists pre-DAY summaries whose next iteration falls on DAY.
**Legibility-target:** for-orchestrator-synthesis

The criterion matches DD's (`DD:301`) in number, window and coverage. The Appendix B block ran as described. The list is the third line from the end, with the six fields in the order RD gives. "About 9 days" is DD's estimate.

**Evidence:** `R2/ctx.log`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:301`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:445-541`

---

## Claim 14b: "Compare the ranges with the line of that heading … A range the script prints as `other` … has to be looked up in the transcript."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:94`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the script prints for a Read with no limit; does not establish how often that form will occur.
**Legibility-target:** for-author

`other` is not the only form that needs a lookup. A Read with no limit prints `OFFSET+page` (the script has `b['input'].get('limit','page')`), which gives no end line. E4 on a synthetic transcript printed `['686+page']`. The script also records the call and not its result, so a range that failed or came back short looks complete. Claim 8's own single Read would print as `707+page`. Precise version: "a range printed as `other` or ending in `+page` has to be looked up, and the script does not show whether a read failed or came back short".

**Evidence:** `R2/probe.log`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:445-541`

---

## Claim 15: "Any other "cannot tell" means that the test has no result and the script needs repair."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:96` (repeated at `:119`)
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's three "cannot tell" exits; does not establish how likely the harmless case is. The rest of the paragraph (what is printed, `ctx2.json`, the no-record message) is right.
**Legibility-target:** for-author

"No result" holds for all three exits. "Needs repair" does not always hold for the third. The script exits there when `any(s[3] for s in sess.values()) and not cuts`, and `sess` covers every transcript in the project directory changed since DAY, not only dev-cycle sessions. So one summarized non-cycle session, before any dev-cycle session has been cut, prints "cannot tell: compactions, but no record of the skill text put back" with a working script. E4 reproduced this, exit 1. Line 119 would then file a needless repair item. Precise version: add "unless only sessions that ran no dev cycle were summarized; then run it again later".

**Evidence:** `R2/probe.log`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:445-541`

---

## Claim 16: The "For the dev cycle" section, apart from Claim 15's point

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:116-122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with DD's outcomes, option 10, the two noted facts and the interim; does not establish that the cycle will file the watch.
**Legibility-target:** for-orchestrator-synthesis

DD has the same outcomes: "All six read back whole within 5 minutes: unit 2 moves to Next", else "a roadmap item, for the hook (option 10) or for the script" (`DD:332`). The interim matches DD's item 2, but keys on the cut itself instead of the truncation note.

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:298-302`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:328-337`

---

## Claim 17: The rule "Is this text whole?"

**Location:** `skills/dev-cycle/SKILL.md:20-31`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the occasions, the last sentence, the path, the stop and the rule's internal agreement; does not establish that a model follows it.
**Legibility-target:** for-orchestrator-synthesis

- **Occasions:** all exist where named (Claim 5).
- **Last sentence:** "Never poll for an answer." ends the Wait paragraph and the file (`K:1604`).
- **Path:** the file exists, root-owned, mode 0444, and is the released copy of the skill.
- **Stop:** the Rules say "Each stop / ends the iteration there", is "filed once", "also in the final message", and they cover stops both before and after step 9's land. A stop at any named occasion therefore has a defined effect.
- **Agreement:** a failed or short range is "a gap: Read it again", and only a gap that "stays" is a stop. The no-gap test, the reread and the stop do not conflict.

**Evidence:** `skills/dev-cycle/SKILL.md:20-31`, `skills/dev-cycle/SKILL.md:1591-1604`, `/opt/claude-workflows/skills/dev-cycle/SKILL.md:1`

---

## Claim 18: bare `/dev-cycle` "adds this whole skill to the conversation again each time"

**Location:** `skills/dev-cycle/SKILL.md:1600-1602`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `/dev-cycle` typed or as a wakeup prompt on Claude Code 2.1.334 to 2.1.357; does not cover the skill being called through the Skill tool, or later versions.
**Legibility-target:** for-automated-gate

In E2 every bare `/dev-cycle` added the full text: 27 of 27 scheduled (12 of them with a full copy already there) and 19 of 19 typed.

**Evidence:** `R2/wake.log`

---

## Claim 19: The first test's title and comments

**Location:** `test/scripts/build-loop-orchestrator.bats:1831-1852`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against its assertion; "the smallest copy a summary has left" rests on DD's 20,000-character observation.
**Legibility-target:** for-automated-gate

- "read from the first 20,000 bytes alone (never more than 20,000 characters)": `head -c 20000` counts bytes, and a UTF-8 character takes at least one.
- "The blank line after it must be there too": the straddling case failed with "the rule is not whole in the first 20,000 bytes".
- "at the end of the Wait paragraph and nowhere else": the end check and the count check each went red alone.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1831-1852`, `R2/mut.log`

---

## Claim 20: The second test's title

**Location:** `test/scripts/build-loop-orchestrator.bats:1854-1857`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence's presence in the Wait paragraph; it does not pin the sentence's reason clause, and the title does not say it does.
**Legibility-target:** for-automated-gate

It went red both when the prompt was made bare and when the sentence was removed (E3).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1854-1857`, `R2/mut.log`

---

## Claim 21: Commit 26e12c37's message

**Location:** commit `26e12c37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill text at that commit; does not cover its "Confidence" line.
**Legibility-target:** for-automated-gate

At that commit the rule says "Look for this skill's last sentence", names the image path, and ends "If the file cannot be read, or the last sentence did not come, that is a stop". The wakeup sentence is there with its reason.

**Evidence:** `skills/dev-cycle/SKILL.md:20-31` (as of 26e12c37)

---

## Claim 22: Commit 91bab84c's description of the change, and "45 code lines against main"

**Location:** commit `91bab84c`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old and new rule text, the pinned clauses and the size; the rubric IDs are Claim 23.
**Legibility-target:** for-automated-gate

The earlier text checked only "that the last sentence came", so a hole in the middle passed it. The no-gap, reread and stop clauses are each pinned (E3). The size is 16+1 lines in the skill and 28 in the test, 45 in all.

**Evidence:** `skills/dev-cycle/SKILL.md:20-31`, `R2/mut.log`

---

## Claim 23: "(rubric A1)", "A2 to A5 and C1 to C3 are fixed too", and "The review showed two honest slips that pass it"

**Location:** commit `91bab84c`; `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:40`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only what pass 1 reported and which rows were fixed; both slips would indeed pass the design's last-sentence check.
**Legibility-target:** for-orchestrator-synthesis

The rubric and pass 1's reports are the files the brief told me not to read (paraphrased — no quote available because reading them is excluded). Checking needs someone to compare the rubric's rows A1-A5 and C1-C3 with this commit's diff.

**Evidence:** commit `91bab84c`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 14b** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:94`): ranges printed as `OFFSET+page` also need a transcript lookup, and the script does not show failed or short reads.
- **Claim 15** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:96`, `:119`): one "cannot tell" also appears when only non-cycle sessions were summarized; that needs a later rerun, not a repair.
- **Claim 1** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:4`): "under 3%" is the design's saving, not the skill's cost.
- **Claim 11** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:64`): the tests cover staging and the Dockerfile's COPY line, not this file in an image.

### Unverifiable
- **Claim 23** (commit `91bab84c`; `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:40`): compare the rubric's rows with the commit.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the code-fact-check format covering every checkable claim in the diff, returned as your final message.
- Answered: yes — all five areas in the brief are covered; only the rubric references could not be checked.
- Out of scope: this unit's files under `docs/reviews/` (excluded by the brief), the full `scripts/run-tests.sh` suite (not run), and whether skipping `/self-eval` is acceptable.
- Escalate: fix claims 14b and 15 before the watch is filed from this doc; someone who may read the rubric should confirm Claim 23.
- Decisions I made: rated Claim 15 "Mostly accurate" and not "Incorrect", because the repair advice fails only when no dev-cycle session has been cut yet; grouped closely related claims, as the brief asked, instead of one entry per sentence.
