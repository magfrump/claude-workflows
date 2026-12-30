Commit: efb36bd4

# Security Review: fix/later-no-stops-build, pass 3 (last)

**Scope:** `git diff main...HEAD`, whole branch. Steps 7, 8 (The owner's go), 9.3 and 10 of `skills/dev-cycle/SKILL.md` were read in place.
**Date:** 2026-12-29
**Based on:** code fact-check pass 3 (`fc3.md`, `fcsum.md`), and my own six-case probe of `--check-answer` and `--cycle-diff` in a scratch copy of HEAD

**Short answer**
- **Can an approval outlive its withdrawal?** Yes, in one narrow case: words said in session about a *merge* entry that already holds a [1] are not clearly written down, so a new session can merge (Finding 1).
- **Can the check hold merges it should let through?** One malformed file does not. Read word for word, though, the check's own sentence would hold every one (Finding 2, Claim 11).
- Both fixes are a few words.

### Trust Boundary Map

```
B1: [owner's words in session]                 → [go check, step 9.3 writing] → [--merge / --prompt]
B2: [answer lines in questions/answers files]  → [--check-answer + go check]  → [--merge / --prompt]
B3: [cycle- or loop-written entry body]        → [go check reads "lines"]     → [no / not a no]
```

```
S1: owner's session words        — request-time    — trusted as the decision; lost at session end unless written
S2: answers files on main        — runtime-mutable — trusted as the decision; UNTRUSTED for well-formedness (one can be malformed)
S3: questions-file answer lines  — runtime-mutable — trusted as the decision
S4: questions-file entry body    — runtime-mutable — UNTRUSTED as an owner's answer (cycle and loop text; always names [2])
```

The branch moves the check ahead of the merge and widens what counts as a no. It assumes that session words reach main (B1), and that a reader can tell the owner's text from the cycle's (B3). Each assumption has one gap.

### Findings

#### 1. A "don't merge" said in session about an approved merge entry has no written home

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1224-1226`, `:1232-1241`
**Boundary:** B1
**Move:** #4 (check to use), #11
**Confidence:** Medium
**Legibility-target:** for-author

A8's fix quotes stop words "under the entry's answer line", but that rule sits in the `approve-STEM` bullet and covers an answer to the *go* entry. Nothing in the merge-entry bullet says the same. Step 9.3 counts a merge entry's answer only when it names the ID and an option, so prose is not written there.

How it goes wrong:
1. The owner gives [1] on a merge entry, and it lands.
2. The merge waits for the next iteration, or is retried because of MAIN_WT's state.
3. The owner says "wait, don't merge that one".
4. The session ends. The next session sees a plain `keep` and merges.

Within the same session the merge is held correctly.

The probe shows the fix is workable. A `> ` quote under a merge entry's [1] passes `--cycle-diff` (`ok`), and `--check-answer` still prints `keep`. So the merge bullet's reading of the entry's own lines is what has to catch it.

**Recommendation:** Append to the merge-entry bullet: "Words in session that say not to merge are quoted under this entry's answer line, as on a go entry (above)."
- No pinned phrase changes.
- It also settles the question sent to api-consistency-reviewer: the quote belongs to the merge entry, so a later [1] on that entry takes it out.
- Quoting under the go entry instead would be worse. It would also block a re-dispatch after a [3] "changes needed".

#### 2. Read literally, the go check finds a no in every go entry and stops every self-merge (Claim 11)

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:928-931`; same looseness at `:1232`
**Boundary:** B3
**Move:** #1, #5
**Confidence:** Medium on the text; Low that a cycle would read it this way
**Legibility-target:** for-author

I agree with the fact-check, and would fix this before merging. The sentence reads each entry's answer lines "with the lines under it before the next `Q-` line", and counts "a [2] ... in any of those lines" as a no.
- **Go entries:** the lines under the answer are the cycle's own body, which says "A [2] or a [3] frees the one build slot".
- **Merge entries:** the body holds a `**[2] drop**` table row, and "this entry's own lines read for a no too" has the same problem.

The literal result is the one S1 forbids: no self-merge passes. The likelier harm is one cycle holding a finished branch and asking again for an answer already given.

**Recommendation:** Two small replacements:
- `:929`: "each with the lines under it" → "each with **the owner's words** under it". This is not pinned by the test.
- `:1232`: "this entry's own lines read for a no too" → "**the owner's words in this entry** read for a no too". This is pinned, so change the test's quote with it.

The `> ` quotes are the owner's words, so they still count.

#### 3. After quoted stop words, the text does not say what a [3] does (Claim 14, the escalation to me)

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1224-1226`, against `:936-937`
**Boundary:** B1
**Move:** #5
**Confidence:** High
**Legibility-target:** for-author

**Answer: keep the branch held.**
- "Don't merge" is about the finished work. [3] hold says only "start nothing more while tokens are short", and the entry never tells the owner that a [3] releases a merge.
- Releasing on [3] would let a merge outlive a no the owner never took back.
- Holding costs one branch and one owner line, so S1 is not touched.

The fact-check's alternative, "a later [1] or [3]", would open that gap. The current text already holds, but only by implication, and it reads like an oversight.

**Recommendation:** After "takes them out", add "; a [3] does not". The pinned phrase stays whole.

#### 4. A no given between a merge entry's filing and its [1] still stops the merge

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:938-941`
**Boundary:** B2
**Move:** #4
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

The cut-off is when the entry was *filed*, not when it was approved. Suppose the owner writes "not yet" on the go question in a file after filing, and later gives [1] on the merge entry. The merge is held, although the approval is the last word. It fails closed, affects one branch, and the final message says how to clear it.

**Recommendation:** No change needed in this pass. If the sentence is reopened, "given after that entry's [1]" is shorter and matches "the last word wins".

### Bypasses tried against the go check

| Candidate | How | Outcome |
|---|---|---|
| Malformed answers file (NUL byte), a go and a merge entry both at [1] | executed | `skip` on both, naming no `drop`. By the text a self-merge goes ahead. An approved merge waits, because its own entry must read `keep` (existing behaviour) |
| Quoted words holding `<!--` | executed | On main, this would make every entry in `questions.md` a `skip`. `--cycle-diff` refuses the edit first ("refuses its index copy whole"), so it cannot land that way. Cleared; this closes the fact-check's untested case |
| Stop words quoted under a merge entry | executed | Gate `ok`, answer still `keep`; only the prose read catches it (Finding 1) |
| Stale [2] line for a reused number, in a file edited later | fact-check case I | `skip` naming a `drop`, so that one brief is held although `:929` passes over the line itself. Fails closed, one branch |
| Go taken back and merge approved in one commit | text | Order unknown, so the no stands and the owner is asked |
| [2] in session while a file still says [1] | text | `skip` naming a `drop`: held, later sessions included |

## Untested bypass candidates

- **A live cycle following this text.** It needs a live `claude`, which this review may not run. The rule is prose only, which is accepted as A2.
- **Context compaction between the owner's words and the landing of the quote.** This cannot be reproduced here.

### Endorsement Claims

The go check has untested candidates, so it is not endorsed as a whole. These are narrower script facts:

- **Claim:** One answers file holding a NUL byte makes `--check-answer` print a `skip` that names no `drop`, for a go entry and a merge entry recorded [1].
  **Location:** `scripts/lib/dev-cycle-read.sh`
  **Evidence:** executed
  **Verified:** one run at efb36bd4, both IDs
  **Not verified:** other malformations, such as a carriage return or an open fence
  **route: code-fact-check**
- **Claim:** `--cycle-diff` refuses a questions file whose quoted line opens an HTML comment and does not close it.
  **Location:** `scripts/build-loop.sh`
  **Evidence:** executed
  **Verified:** one run, "refuse docs/working/questions.md: --check-answer refuses its index copy whole (odd 8 comment)"
  **Not verified:** the same edit through `--land-cycle`
  **route: code-fact-check**
- **Claim:** `--cycle-diff` accepts a `> ` line added under an answered merge entry, and the entry then still reads `keep`.
  **Location:** `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`
  **Evidence:** executed
  **Verified:** one run of each, in `questions.md`
  **Not verified:** the same edit in the archive file
  **route: code-fact-check**

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is prose and test string matches.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | "Don't merge" in session about an approved merge entry is not written down | Medium | B1 | `skills/dev-cycle/SKILL.md:1232-1241` | Medium |
| 2 | Literal reading makes every go a no (Claim 11) | Medium | B3 | `skills/dev-cycle/SKILL.md:928-931`, `:1232` | Medium |
| 3 | [3] after stop words: keep held, and say so (Claim 14) | Low | B1 | `skills/dev-cycle/SKILL.md:1224-1226` | High |
| 4 | A no between filing and [1] still holds | Low | B2 | `skills/dev-cycle/SKILL.md:938-941` | Medium |

### Overall Assessment

The design holds up: the check comes before the merge, unclear order favours the no, and an unreadable file stops runs but not self-merges. The remaining gaps are in wording, not structure. Finding 1 matters most, because it is the only path I found where a withdrawal is lost. Findings 1 to 3 together add about 25 words and change one pinned test phrase. I found no other gaps within the text and script paths read; the endorsement claims are pending the orchestrator's own verification.

## Goal-Alignment Note

- **Success criterion:** a security review in the skill's format, starting with a `Commit: <HEAD short SHA>` line, returned as your final message.
- **Answered:**
  - Approval outliving withdrawal: yes, one path (Finding 1).
  - Over-holding: a malformed file does not stop self-merges (executed); the literal wording would (Finding 2).
  - Escalation (Claim 14): a [3] keeps the branch held (Finding 3).
  - Claim 11: agreed, fix it with "the owner's words" in both places.
- **Out of scope:** A2 and C4 (accepted; no new evidence), a hostile author (S1), and the gate scripts' own logic.
- **Escalate:** To the orchestrator: this is the last pass, so decide whether to apply Findings 1 to 3 now or record them. I recommend applying them. To api-consistency-reviewer: Finding 1's wording answers the question about which [1] clears words said about a merge entry.
- **Decisions I made:**
  - The `Commit:` line comes before the title, as your criterion asks; the skill puts the title first.
  - Finding 2 is Medium under the skill's floor rule, with the doubt placed in Confidence.
  - My probe and its output are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-later-no-stops-build/sec3/` (`copy/test/scripts/zz-probe.bats`, `probe.out`). The `probe.bats` beside them is a first draft that did not run. Nothing in the repo was changed.
