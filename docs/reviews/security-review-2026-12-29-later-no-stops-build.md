Commit: 28a5b286

# Security Review — fix/later-no-stops-build, pass 2

**Scope:** `git diff main...HEAD` (4 commits), read with steps 7, 8, 9.3 and 10 of `skills/dev-cycle/SKILL.md` and `check_answer` in `scripts/lib/dev-cycle-read.sh`
**Date:** 2026-12-29
**Based on:** fact-check pass 2 (`fc2.md`, k=1, 0 Incorrect); rubric of pass 1 (R1, A1-A7, C1-C4)

**Verdict:** the text now holds for every no that is written on main as a [2], or in words on a go question's lines. One fail-open state is left that this branch can close: a no given only in words in session is never written down, so the next session merges past it (Finding 1). No Critical or High finding, and nothing here stops all self-merges.

## Trust Boundary Map

```
B1: [owner's words in session]            → [go check, "in session, landed or not"]  → [merge / run]
B2: [owner's answer on main: entry, file] → [--check-answer + lines read by hand]    → [merge / run]
B3: [owner's [1] on a merge entry]        → [go check, "after its merge entry"]      → [--merge --approved]
B4: [go check's result (prose)]           → [--merge / --prompt, which do not re-check it] → [main / build loop]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: session words | request-time, lost when the session ends | Trusted to hold; to approve, only with an ID and an option |
| S2: go entry's lines on main | runtime-mutable | Trusted to hold; to approve, only the newest entry's `keep` |
| S3: answers-file lines on main | runtime-mutable, may be malformed | As S2; a malformed file stops runs only |
| S4: merge entry's [1] | runtime-mutable | Trusted for one tip |

The owner is trusted throughout. The risk is an honest cycle that misses or loses a withdrawal. B4 is unenforced by any script. That is A2 in the rubric, already acknowledged with a follow-up, so I do not raise it again.

## Findings

#### 1. A no given in words in session lasts only as long as that session

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1221-1223`, against `:929-930`
**Boundary:** B1
**Move:** 4 (check to use), 3 (error path)
**Confidence:** High on the text, Medium on how often it happens
**Legibility-target:** for-author

**Evidence:**
> Any other answer, or a note you cannot apply,
> starts nothing and gets no `Applied:` item: the entry stays as it is (one given in session is
> not written), and the final message asks for a plain [1], [2] or [3].

The owner says "don't merge that one yet" and does not answer the follow-up question. This session holds the branch. The next session, or another one running at the same time, sees `[1]`, `keep` and `Q-NNN=go`. It then merges a self-merge branch or starts the next run, so the approval outlives its withdrawal.

Taking the `go` item off does not help, because `keep` puts it back in the next iteration. The research doc admits the limit ("A no for as long as a session knows of it"). Pass 1 closed A1 with that limit as an author note, but the fix is cheap, and S10 rules out safety that depends on the user remembering.

**Recommendation:** at `:1222-1223`, replace "(one given in session is not written)" with:

> (one given in session is not written, but words that say to stop are quoted under the entry's answer line until a later [1] in session takes them out)

The go check already reads "the lines under it", so nothing else changes. I ran this in a scratch copy with the entry at `[1]` and a quoted line under it. `--cycle-diff` printed `ok` with no `--answered`, and `--check-answer` still printed `keep`. The gate therefore accepts the edit, and the go check is what reads the no. The "takes them out" clause matters: without it a later [1] would leave the brief held. An entry that is still open has no answer line, but no run starts on it anyway.

#### 2. An approved merge does not read its own entry's words (older than this branch)

**Severity:** Medium (the skill's floor rule for a named mechanism)
**Location:** `skills/dev-cycle/SKILL.md:1229-1230`, `:927-930`
**Boundary:** B3
**Move:** 5 (cases the check does not cover)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
> - A merge entry: `keep` makes the go check (above), then runs `--merge BRIEF --expect TIP --approved Q-NNN`

The go check reads only the lines of `approve-STEM` and `reapprove-` entries. Suppose the owner writes `Q-MERGE: no, wait` in an answers file after a recorded [1], or `Q-MERGE: [1] but not before Friday`. The script reads `keep`, and the merge goes ahead. The lib lists this as a known limit ("a same-line prose refusal ... reads as prose, so a recorded option stands"). The go bullet makes up for it with "Read the whole answer first"; the merge bullet does not. The final message quotes such a note only after the merge.

This is outside the brief's goal, which is about go questions, so it should not block. The new pointer is the natural place for it.

**Recommendation:** "`keep` makes the go check (above), this entry's own lines read too, then runs ...". Otherwise file it with A2's follow-up.

#### 3. A plain `drop` older than an approved merge gets two actions (fact-check Claim 5)

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:931`, `:937-939`, `:1214-1216`
**Boundary:** B3
**Move:** 4
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> A `drop` closes the brief (below); after it, or a [2] in session,

> An
>   approved merge is held only by a no given after its merge entry was filed: that entry's [1]
>   answers any earlier one.

**Answer to the escalation: the merge entry's [1] should win.** It is the owner's later word and it names this one tip. It was also given on an entry that quoted the earlier no, since "one filed after any other names that no". Closing the brief would discard work the owner had just approved. No unapproved merge follows either way, so this is not fail-open. A `drop` given after the merge entry was filed must still close the brief.

**Recommendation:** at `:931`, "A `drop` closes the brief (below), unless an approved merge answers it (last bullet);". In the research doc's row for a no given after the merge entry was filed, add "a `drop` closes the brief".

#### 4. The go check reads lines written before the question existed (fact-check Claim 6)

**Severity:** Low (friction, fails closed)
**Location:** `skills/dev-cycle/SKILL.md:927-929`
**Boundary:** B2
**Move:** 11
**Confidence:** High on the text; no live case
**Legibility-target:** for-author

**Evidence:**
> read on main each entry's own answer lines and the answers files' lines that name or span its ID

**Answer to the escalation: it matters a little, as friction and not as a hole.** A line about an older question with the same number, or a range written before this entry existed, would hold one brief. To clear it, the owner would have to edit an unrelated old answer. The script leaves both out on purpose (rows 17 and 24). I scanned main: none of the 12 go questions (Q-553 to Q-570) is named or spanned by any answers-file line today.

**Recommendation:** after "span its ID", add "(not one last changed before the entry was on main: it is about another question)". This covers old files and old ranges, and does not drop an old file's line that was edited later.

#### 5. No rule for a running loop when the owner says stop in words in session

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1214-1216`, `:1226-1228`
**Boundary:** B1
**Move:** 5
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> stop the loop's task, if this session runs it, as soon as you read the [2]

> A new number, or a no in words, in a file alone
>   does not stop a running loop

A [2] in session stops the loop, and words in a file do not. Words in session ("stop that build") fall between the two. At worst the current run finishes on quota the owner took back; its merge and its next run are still held. A cycle would probably stop it, but the text does not say so.

**Recommendation:** "as soon as you read the [2], or words in session that say to stop the build;".

#### 6. "Wherever it is written" means wherever it is committed on main

**Severity:** Informational (accepted design D8)
**Location:** `skills/dev-cycle/SKILL.md:925-928`, `:1154-1155`
**Boundary:** B2
**Move:** 5
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> go back, wherever it is written.

> an answer in a working tree is
> not seen until it lands, D8

A no saved in an answers file but not committed stops nothing. Reading uncommitted text only to hold would be safe, but D8 settled this, so I suggest wording only: "wherever it is written on main, or said in session".

## Bypass candidates for the go check (move 11)

Each was traced through the text, and through `check_answer` where a script reads it.

| Candidate | Outcome |
|---|---|
| Entry reads [2], beside a malformed file | Held: the entry's own lines are read (R1 is fixed) |
| Words under the entry's [1], or in a file | Held |
| [2] in session, not landed yet | Held, and no merge entry is filed |
| Words in session, then a new session | **Merges: Finding 1** |
| Words on the merge entry's own ID | **Merges: Finding 2** |
| An older go question's no, newest [1] given earlier | Held |
| Two answers in one commit, order unknown | Held, and the owner is asked |
| Newest question open or unclear, no words that stop | No run; a merge goes ahead, as intended. A surprise that is ready goes to a merge entry instead |
| [3] hold | No run; finished work merges, as the option says |
| Approved merge sent back for a conflict, with an older no | The run is held and named: fails closed |
| Malformed file, no readable no | No run; merges go ahead, so S1 holds |

**Order:** the check stands before `--merge`, before `--check` with its merge entry, and before `--start` and `--prompt`. I found no path in the text where a merge or a run comes first.

**Friction:** a no holds one brief. A malformed file stops runs for the briefs it reaches, and no merges.

## Untested bypass candidates

- The owner's no lands on main between the go check and `--merge` in the same iteration. Not tested: no script re-checks it. The gap is short, and A2's follow-up would close it.
- A live cycle that skips or misreads the prose check. Not tested: it needs a live model run.

## Endorsement Claims

The go check has untested candidates, so it is not endorsed as a whole.

- **Claim:** a quoted line under a go entry's `Q-NNN: [1]` passes `--cycle-diff` without `--answered`, and leaves `--check-answer` at `keep`.
  **Location:** `scripts/build-loop.sh:221-231`
  **Evidence:** executed
  **Verified:** one bats case in a `git archive HEAD` copy printed `cycle-diff: 0 ok` and `check-answer: keep Q-130`.
  **Not verified:** the same edit on an entry already moved to the archive file.
  **route: code-fact-check**
- **Claim:** no answers-file line on main names or spans a current go question's ID.
  **Location:** `docs/human-author/answers-*` on main
  **Evidence:** executed
  **Verified:** a scan of lines starting `Q-N:` or `Q-A..B:` against 12 entries found no match.
  **Not verified:** list-marked or worded lines, such as "- Q-554:".
  **route: code-fact-check**

The order in the self-merge bullet, the check before every run, and the malformed-file rule are already verified (fact-check Claims 17, 18 and 19).

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff changes prose and one text-pinning test.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | A session no in words is not kept | Medium | B1 | `SKILL.md:1221-1223` | High / Medium |
| 2 | Approved merge ignores words on its own entry (older) | Medium | B3 | `SKILL.md:1229-1230` | Medium |
| 3 | Older `drop` against an approved merge | Low | B3 | `SKILL.md:931`, `:937-939` | High |
| 4 | Lines older than the question are read | Low | B2 | `SKILL.md:927-929` | High |
| 5 | Running loop, stop in words in session | Low | B1 | `SKILL.md:1214-1216` | Medium |
| 6 | "Wherever" means committed on main | Informational | B2 | `SKILL.md:925-928` | High |

## Overall Assessment

The design is sound: one check, placed before each merge and run, that fails closed on a no and stays open for a malformed file. Pass 1's red is fixed. Every remaining item is a clause in the same few paragraphs, not a structural fault. The most important is Finding 1, because it is the one state in the brief's own scope where an approval still outlives its withdrawal. Findings 3, 4 and 5 fit in the same edit. Finding 2 can be one more clause or a follow-up. This is not a categorical all-clear: a script does not enforce the check, and the two endorsement claims above await the fact-check.

## Goal-Alignment Note

- **Success criterion:** a security review in the skill's format, starting with a `Commit: <HEAD short SHA>` line, returned as your final message.
- **Answered:** whether an approval can outlive its withdrawal (yes, in Finding 1's state, and in Finding 2's for merge approvals); states with no rule (Finding 5); order (none wrong in the text); friction under S1 (holds). Claim 5: the merge entry's [1] wins. Claim 6: friction only, no live case, one clause fixes it.
- **Out of scope:** changes to the gate scripts (A2), hostile authors (S1), a live cycle's behaviour, and the full test suite, which I did not run.
- **Escalate:** to the orchestrator, whether Finding 2 goes in this branch or with A2's follow-up.
- **Decisions I made:**
  - The `Commit:` line comes before the title, as you asked, though the skill puts the title first.
  - I raised A1's accepted limit again as Finding 1, because the probe shows a fix the gate already accepts.
  - I rated Finding 2 Medium by the skill's floor rule, though it is older than this branch.
  - The probe is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-later-no-stops-build/sec2/copy/test/scripts/zz.bats`. Nothing in the repo was edited.
