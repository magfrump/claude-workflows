Commit: 91bab84c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dev-cycle-skill-read-back (branch feat/dev-cycle-skill-read-back)
**Scope:** whole branch, 025837a9..91bab84c (`docs/reviews/` left out), plus its two commit messages
**Checked:** 2026-12-23 (runs at 2026-12-24T04:14Z to 04:19Z)
**Total claims checked:** 24
**Summary:** 21 verified, 1 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

The skill rule, the wakeup sentence and both tests hold. The two findings that need a text change are in the research doc's instructions for running the "Did it work?" script (Claims 18 and 19).

**Provenance for every "executed" claim.** All output is in `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-dev-cycle-skill-read-back/r1/`, called R1 below.

| Log | Command (cwd) | Exit, time |
|---|---|---|
| `R1/run.log` | `bash R1/run.sh` (it `cd`s to `R1/clone`, a clone at 91bab84c, for the mutants; to R1/a, b, c for `ctx2.py`; to the worktree for the probe and lint) | unmutated bats 0; probe 3; lint 0; ctx2 0, 0, 1; from 04:14:44Z |
| `R1/run2.log` | `bash R1/run2.sh` (cwd R1, `R1/fake/run`, `R1/clone`) | ctx2 on made-up data: 1, then a pipeline whose exit was not captured; 04:18:10Z |
| `R1/off.log`, `R1/wake.log` | `python3 off.py WORKTREE`; `python3 -I wake.py` (cwd R1) | off.py not captured (piped to tee); wake.py 0; 04:14:19Z |
| `R1/d/out.log` | `python3 -I ../ctx2.py WORKTREE 2026-12-03 2026-12-23T08:00:00` (cwd R1/d) | 0; 04:18Z |

The transcripts are a time-varying input, so counts are true as of those times. No hallucination-log pattern matched a claim, except the resemblance noted in Claim 18.

---

## Claim 1: "A long conversation is summarized without warning, and then only the first part of this skill comes back."

**Location:** `skills/dev-cycle/SKILL.md:20-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what Claude Code 2.1.336 to 2.1.357 put back in this machine's transcripts; does not establish later versions, or the "without warning" wording.

All 14 cuts in the 2026-12-23 run print 60000 characters. Older ones print 20000 (paraphrased — no quote available because the output is a long tuple list).
**Evidence:** `R1/run2.log`, `R1/d/out.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: the occasions: "before your first action after any summary … the start of every iteration, before step 7, before step 9's land, before step 10 and after step 10's wait for the health check"

**Location:** `skills/dev-cycle/SKILL.md:24-26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named place exists, in that order; does not establish that a model performs the check there.

`### 7. Collect` (`:867`), `### 9. Record and land` (`:1224`), "Then land WT's branch (D13" in step 9, `### 10. Dispatch` (`:1489`), and "now wait for the check inside this iteration, never by a wakeup" (`:1548`). (Excerpts end inside their steps; steps 7, 9 and 10 read whole, in the installed copy.)
**Evidence:** `skills/dev-cycle/SKILL.md:867`, `:1224`, `:1489`, `:1548`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "this skill's last sentence, the end of its Wait paragraph"

**Location:** `skills/dev-cycle/SKILL.md:23`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers position and uniqueness in the file at HEAD, line breaks normalized; does not establish that a summary never quotes the sentence (the rule handles that separately).

The file ends `"Answer, then start `/loop /dev-cycle` again." Never poll for an answer.` (`:1604`). The sentence occurs once, and the rule describes it without quoting it.
**Evidence:** `skills/dev-cycle/SKILL.md:1604`, `R1/off.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: the path "/opt/claude-workflows/skills/dev-cycle/SKILL.md", and "Only that file counts"

**Location:** `skills/dev-cycle/SKILL.md:27-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container's image: the file exists, is root-owned and read-only, and is what `~/.claude/skills` links to; does not establish other images.

`-r--r--r-- 1 root root 133843`, and `/home/node/.claude/skills -> /opt/claude-workflows/skills`. The Dockerfile has `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:516`). The installed copy differs from HEAD only by this branch's 16 added lines and 1 removed.
**Evidence:** `devcontainer-config/Dockerfile:516`, `:533-535`, `R1/run2.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: the no-gap condition, the reread and "that is a stop (the Rules), and the final message says that the skill's text was cut" agree with each other and with the Rules

**Location:** `skills/dev-cycle/SKILL.md:21-31`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency of the text; does not establish that the Rules list this stop by name (they do not; the rule's pointer is what makes it one) or that it is followed.

A failed or short range "is a gap: Read it again", and "a gap stays" leads to the stop, so the parts chain. The Rules say "Each stop / ends the iteration there", "is filed once", and "also in the final message" (`:89-95`). Starting at the last visible heading covers a cut inside a section.
**Evidence:** `skills/dev-cycle/SKILL.md:20-31`, `:79-99`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "never bare `/dev-cycle`, which adds this whole skill to the conversation again each time"

**Location:** `skills/dev-cycle/SKILL.md:1600-1602`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `/dev-cycle` prompt recorded here on 2.1.334 to 2.1.357; does not establish that `/loop /dev-cycle` adds none on the current version (the sentence does not say so).

`wake.py`: 27 scheduled (15 after a cut, 12 with a full copy present) and 19 typed, 46 of 46 `FULL dev-cycle`.
**Evidence:** `R1/wake.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: test 1's title and comments (rule within the first 20,000 bytes with its blank line; "never more than 20,000 characters"; last sentence "at the end of the Wait paragraph and nowhere else")

**Location:** `test/scripts/build-loop-orchestrator.bats:1831-1852`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the clauses the test pins; does not establish step order, step 9's "Then land WT's branch" text, "all in one message", or the opening "A long conversation is summarized…" sentence: removing each of those three texts stays green.

Unmutated: `1..2`, both ok. The test went red for the rule removed or moved past the mark, each of the six occasions removed singly, each pinned clause removed, the last sentence quoted in or outside the rule ("the last sentence is in the skill 2 times"), the last sentence removed, text added after it, the Wait paragraph renamed, and each of the three step headings renamed. The comment says "the steps", which the heading checks meet.
**Evidence:** `test/scripts/build-loop-orchestrator.bats:1831-1852`, `R1/run.log`, `R1/run2.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: test 2's title: "SKILL.md's Wait paragraph gives every wakeup the prompt /loop /dev-cycle, never bare /dev-cycle"

**Location:** `test/scripts/build-loop-orchestrator.bats:1854-1857`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the prompt sentence inside the Wait paragraph; does not establish the reason clause ("which adds this whole skill…"), whose removal stays green, and the title does not claim it.

Red with a bare prompt, with the sentence removed, and with the Wait paragraph renamed.
**Evidence:** `test/scripts/build-loop-orchestrator.bats:1854-1857`, `R1/run.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: sizes and offsets: "133,843 bytes (133,767 characters) at 025837a9", same size in the image, a cut that ends "inside step 4", the Rules at "character 1,323", the rule ending "at character 2,392", "On older Claude Code versions it was 20,000"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:12-13`, `:36`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated numbers; does not establish a comfortable margin for "inside step 4" at 025837a9.

All numbers match. The loaded copy drops the 526-character front matter and gains a line I infer to be 68 characters (that reproduces the design's 119,482 exactly). On that reckoning step 4b's heading loads at about 60,055, so the cut is in step 4 by about 55 characters at 025837a9, and by about 1,100 at HEAD. No cut of the current image has been observed yet: every cut on 2026-12-23 ended after `## Done`, in an older copy.
**Evidence:** `R1/off.log`, `R1/run2.log`, `R1/d/out.log`
**Legibility-target:** for-author

---

## Claim 10: "`ctx2.py`, run over 2026-12-23 alone, found 8 summaries that cut the skill and were followed by an iteration on the cut copy. Part of the file was read back after 2 of them."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count as of 04:18Z; does not establish that either read-back was complete (one was printed `other`, one came 26.9 minutes late).

"compactions that cut the skill: 14 ; with an iteration starting on the cut copy: 8 ; of those, part of the file read back: 2". The scratch `ctx2.py`, `wake.py` and `map.py` are identical to the design's appendices.
**Evidence:** `R1/run.log`, `R1/off.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: the invariants: marker words unchanged, no record field, no reference file; the bats file pins sentences through `sect`

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:14`, `:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this diff; does not establish anything about unit 2.

`The outer loop. The inner loop` still opens the intro (`skills/dev-cycle/SKILL.md:11`). The diff adds no file under `skills/` and does not touch the record template (paraphrased — no quote available because the claim covers absence of a change).
**Evidence:** `skills/dev-cycle/SKILL.md:11`, `test/scripts/build-loop-orchestrator.bats:1848`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "The commits since … (ecc696df) changed step 7's merge entry …, one dispatch bullet in step 10 and the final message's list. No step the rule names moved", and the table

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:26-34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ecc696df..025837a9 for this one file; does not establish earlier drift from 09c05dad.

`git diff -U0` shows hunks only at old lines 935-937 and 980 (merge entry, Open points), 1460 (dispatch bullet) and 1519 (final message). The reader test's "2700 s (45 minutes)" (`:1302`) comes before "Then land WT's branch". The check's land is "always: this land is never skipped".
**Evidence:** `skills/dev-cycle/SKILL.md:1302`, `:1546-1566`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "What I changed from the design's text, and why": what the design said, and completeness

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:40-45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the differences between the design's quoted rule (its line 295) and the shipped text; does not establish that "the review showed two honest slips", whose source this brief bars me from reading.

The design ended "and check that the last sentence came … If the file cannot be read, stop." Every substantive difference is in the list: the no-gap test, the reread, the stop on a gap, the pointer and final message, the summary's mention, the order, and the wakeup reason. The only unlisted difference is wording ("the wakeup's prompt" became "Every wakeup's prompt"). H2 and S3 read as cited. The stop's definition ends at character 8,063, inside 20,000. "29 of 29" is in the design.
**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:35`, `:295-298`, `docs/constraints.md:6`, `:17`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "no such wakeup has been seen after 2.1.337. `wake.py` … still shows none since 2026-12-10"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers scheduled `/loop` prompts in this project's transcripts; does not establish other projects.

`scheduled /loop ('2026-11-25', '2.1.332') ('2026-12-10', '2.1.337')`.
**Evidence:** `R1/wake.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "one Read of the installed copy from step 4b's heading (line 707) returned everything to the last sentence"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a repeat in my own session; does not establish the author's session, or a Read from step 4's heading, where the next cut will send the reader (that range is longer).

I made one Read with offset 707 and no limit. It returned `### 4b. Deep-audit check (conditional)` to `Never poll for an answer.` (line 1589) with no truncation. The mode is static because a Read tool call leaves no log file.
**Evidence:** `/opt/claude-workflows/skills/dev-cycle/SKILL.md:707-1589`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "Other text that names the wakeup prompt": the search and its three results

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:53-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tracked tree less the stated exclusions; does not establish the excluded folders.

I repeated the searches and found no bare `/dev-cycle` as a wakeup's prompt. The nearest is `docs/roadmap.md:139`, an idea for a host cron job running `claude -p "/dev-cycle"`, which is not a wakeup. Log row 72 has "one full cycle per iteration under `/loop /dev-cycle` (C5)". `docs/roadmap.md:532`, under `## Done` (`:524`), says "a `/loop` wakeup adds no copy, and after a summary only its first 60,000 characters return".
**Evidence:** `docs/decisions/log.md:95`, `docs/roadmap.md:139`, `:532`, `skills/dev-cycle/SKILL.md:4`, `:1296`, `:1548`, `:1604`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: the gotchas, plan and mutation table (FP entries; probe exit 3 and its first line; "not an enforcement file"; "pr-prep step 3a"; "about 40 lines"; each listed change goes red in the named test)

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:61-83`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five FP entries, the probe, the gate's two patterns, and all 15 mutants of the table; does not establish that the installer's test covers this very file (it stages a stub `skills` directory, and I did not run it).

FP-082, 106, 152, 156 and 163 exist and all carry `cause:vacuous-assertion`. The probe prints `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` and exits 3; the hermeticity lint exits 0. The gate's patterns both begin `^devcontainer-config/` (`hooks/live-verify-gate.sh:116`, `:124`). Self-eval is under step 3's "a. Generate reviews". Every table row went red in the test it names.
**Evidence:** `docs/failure-patterns.md:225`, `:249`, `:295`, `:299`, `:306`, `hooks/live-verify-gate.sh:116`, `:124`, `workflows/pr-prep.md:160`, `test/cc-isolated-functions.bats:883`, `R1/run.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "Any other "cannot tell" means that the test has no result and the script needs repair."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:96` (repeated as an action at `:119`)
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's third message, "compactions, but no record of the skill text put back"; does not refute the claim for the second message (marker words gone), where repair is right.

The script exits this way when any session has a compaction and none has put the skill back: `if any(s[3] for s in sess.values()) and not cuts: sys.exit('cannot tell: compactions, but no record of the skill text put back')`. `sess` holds every `/workspace` transcript touched since DAY, not only dev-cycle ones. So early in the watch, one summary in an unrelated session triggers it with a healthy script.

I reproduced it with a made-up transcript of one compaction in a session that never held the skill, with only the script's transcript path changed. It printed that message and exited 1. A reader following `:119` would file a needless repair item instead of running it again later.

Fix: say that this message can also mean that no cycle session has been summarized since DAY, so run it again later, and repair only if a cycle session was.

This is not a fabricated symbol, so there is nothing for the hallucination log.
**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:461-462`, `:494-495`, `R1/run2.log`
**Legibility-target:** for-author

---

## Claim 19: steps 3 and 4: the list "last but two", its fields, and "Compare the ranges with the line of that heading … A range the script prints as `other` … has to be looked up"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:93-94`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output position (line 18 of 20), the field order and the meaning of `other`, all correct; does not establish that a printed range was actually returned.

The missing qualifier: the script prints what was asked for, not what came back. It reads only `tool_use` inputs: `'%s+%s'%(b['input'].get('offset',1),b['input'].get('limit','page'))`. In my made-up transcript a Read that returned an error still printed `['686+page']`. A Read without a limit always prints `+page`, which gives no end line.

The rule counts a failed or short range as a gap, so comparing ranges alone could pass a cut that was never repaired. The precise version: a `+page` range, and whether any range failed or came back short, also have to be looked up in the transcript.
**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:487`, `:530-535`, `R1/run2.log`
**Legibility-target:** for-author

---

## Claim 20: the restated "It did not work if" test; DAY; "cannot tell: no cycle record on or after that day"; "Six such summaries were estimated at about 9 days"; what the script prints and writes

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:87-92`, `:96`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the design's test, the usage line and the no-record message; does not establish a session resumed across the release (it could hold the old text).

It matches the design's line 301: first 6, cut and followed by an iteration, 5 minutes from the first response, last heading to the end, "or 9 days". With a future DAY the script printed the quoted message and exited 1. It writes `ctx2.json` in the current directory. The output holds counts, times, headings, ranges, versions, and iteration, session and model names.
**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:301`, `R1/run.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "For the dev cycle": the watch's outcomes, the two facts to note, the interim

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:116-122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the design's section 6 and its items 2 and 3; does not cover `:119`, which carries Claim 18's error.

The design has "All six read back whole within 5 minutes: unit 2 moves to Next", "build option 10, the hook … and do not build unit 2", and the interim of reading "from the last heading it can see to the end".
**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:302`, `:331-332`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: commit 26e12c37's message

**Location:** commit 26e12c37
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against that commit's own tree; does not establish the "Confidence: high" tag.

That version of the rule says when to look for the last sentence, names the file, and ends "If the file cannot be read, or the last sentence did not come, that is a stop (the Rules)". It added 14 lines to the skill, so it stays inside the first 20,000 characters.
**Evidence:** `git show 26e12c37:skills/dev-cycle/SKILL.md` lines 20-31
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23a: commit 91bab84c: the old rule looked for the last sentence alone, the new one asks for no gap, rereads and stops, the tests pin those clauses; "Size: 45 code lines against main"

**Location:** commit 91bab84c
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text change, the pins and the size; does not cover the rubric rows (23b).

The old text reads "and check that the last sentence came", and nothing in it treated a missing middle as a failure. The mutants for each new clause go red. `git diff --numstat main...HEAD` gives 16 + 1 and 28 + 0, which is 45.
**Evidence:** `git show 26e12c37:skills/dev-cycle/SKILL.md` lines 20-31, `R1/run.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23b: commit 91bab84c: "(rubric A1)" and "A2 to A5 and C1 to C3 are fixed too"

**Location:** commit 91bab84c
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond the rubric's existence in the commit's file list; does not establish what those rows say or whether they are fixed.

The rubric is one of the files this brief says not to read. Checking it needs a reader allowed to open `docs/reviews/code-review-rubric-2026-12-23-dev-cycle-skill-read-back.md` (paraphrased — no quote available because the file was out of bounds; the full name is inferred from git's shortened listing).
**Evidence:** commit 91bab84c
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 18** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:96`, `:119`): "compactions, but no record of the skill text put back" also appears when only unrelated sessions were summarized. Say to run it again later in that case, not to repair the script.

### Stale
- None.

### Mostly Accurate
- **Claim 19** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:94`): the ranges are what was requested. Add that `+page` ranges, and whether any Read failed or came back short, must be looked up in the transcript.

### Unverifiable
- **Claim 23b** (commit 91bab84c): needs the pass 1 rubric, which this brief bars.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the code-fact-check format covering every checkable claim in the diff, returned as your final message.
- Answered: yes — all five listed areas checked, with the tests mutated in a scratch clone; the worktree is unchanged and none of my processes is left running.
- Out of scope: the other runs' reports under `docs/reviews/` (barred), so claims that cite the rubric or "the review" are not confirmed; the full test suite was not run.
- Escalate: Claims 18 and 19 both affect the watch the dev cycle will file from this doc, so fix them before the merge or carry the corrections into the watch text.
- Decisions I made: rated Claim 18 Incorrect rather than Mostly accurate, because a reader acting on it files the wrong item; the alternative is to treat it as a missing qualifier.
