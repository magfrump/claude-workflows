Commit: 159378f9

# Security Review: report on the unread commits of four merges (pass 3)

**Scope:** the report `docs/working/research-2026-12-29-post-hoc-review-four-merges.md` whole, weighted to `git diff 3b713f7e..159378f9`
**Date:** 2026-12-29
**Based on:** pass 2's `sec2.md`; no fact-check of this pass was given to me
**Threat model:** S1 in `docs/constraints.md` (honest slips; no restriction may stop all self-merges)

Commit: 159378f9

> ⚠️ **No code fact-check report provided.** Claims below rest on my own reading and probe.

**Result:** two Medium and two Low findings, each fixed by a few words. None needs a redesign. Of pass 2's seven findings, 4, 6 and 7 are closed. Findings 1, 2, 3 and 5 are closed for the case they named, but the new words for 1, 2 and 5 leave a gap. No rule in the new words would hold all self-merges. The first line is safe for a [2] once the file change is committed. It is not safe for a [3].

**Probe:** `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/sec3/p.bats` runs `--check-answer` on throwaway repos with 14 answer histories. It passed and has ended. "SKILL" is `skills/dev-cycle/SKILL.md`; "report" is the report above.

## Trust Boundary Map

```
B1: [owner's answer, session or file] → [--check-answer + reading the lines] → [go, hold, drop]
B2: [go question + open brief]        → [F2's step 10 rule] (moved)          → [next run]
B3: [ready branch + go question]      → [F1's check] (new)                   → [main]
B4: [merge entry's [1]]               → [F1's same check] (new)              → [main]
```

```
S1: answer given in session     request-time     trusted for go/hold/drop; gone when the session ends
S2: answer recorded in entry    runtime-mutable  trusted; the lasting copy of S1
S3: answers-file line on main   runtime-mutable  trusted, but may be malformed, stale or uncommitted
S4: --check-answer's `skip`     derived          UNTRUSTED as "no objection": it can hide a [2]
```

F1 now lets some `skip` results merge. That is right for S1, but a `skip` about an unreadable file says nothing of what the entry itself holds.

## Findings

#### 1. A recorded [2] still merges when an answers file can't be read

**Severity:** Medium
**Location:** report `:50` and `:229`
**Boundary:** B3
**Move:** #3 (error path)
**Confidence:** High on the reading (executed); Low on how often it happens
**Legibility-target:** for-author
**Evidence:**
- report `:50`: "Any other `skip` (a file that can't be read, a [1] against a [3]) is quoted there and does not hold the merge."
- probe, entry recorded [2], file with an unclosed fence: `skip Q-130: an answers file on or after its Opened: date cannot be read: the code fence opened at line 2 of docs/human-author/answers-2026-10-02.txt is never closed, so the file is not read`

The `skip` does not name the `drop`, although the entry reads [2]. A NUL byte gives the same result. The skip also stops step 7 from closing the brief. A later session did not hear the [2], so it could read "given in session" as not met and merge. The same happens when the unreadable file itself holds `Q-130: [2]`: that is an option, not "words", and the last sentence says such a file does not hold the merge. The interim rule has the same gap. This does not reopen the settled point: only the brief with the [2] would be held.

**Recommendation:**
- At `:50`, replace "on a [2] given in session, on a `skip` that names a `drop`, or when a line's words say to stop or not to merge" with "on a [2] given in session or recorded in the entry, on a `skip` that names a `drop`, or when a line for its ID reads [2] or says to stop or not to merge, even in a file the check can't read".
- At `:229`, replace "a [2] in session" with "a [2] in session or recorded in the entry", and "words that say stop" with "a line that reads [2] or says stop".

#### 2. The first line no longer says to give a [3] in session, or to commit the file change

**Severity:** Medium
**Location:** report `:1`
**Boundary:** B1, B2
**Move:** #4 (check and use)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
- report `:1`: "and change any answers-file line that says otherwise. A [3] stops only later runs."
- report `:58`: "once a go is recorded, a [2] or [3] written only in an answers file reads as `skip`, not `drop` or `done` [observed]."
- report `:59`: "With a plain go and one run made, `--prompt` dispatched run 2 while the check read `drop` or `skip`"
- SKILL `:1130-1131`: "an answer in a working tree is" / "not seen until it lands, D8"

- **The [3]:** pass 2's text said "give a [2] or [3] in session". Now only the [2] has that instruction, and the [3] is said to stop later runs. An owner who writes the [3] in a file gets a `skip`, and today's step 10 may start the next run.
- **The file change:** an edit that is not committed is not read, so the check still sees the old [1] and the brief stays open.

**Recommendation:** End line 1 with: "Until that is fixed, give a [2] or [3] in session, and change and commit any answers-file line that says otherwise. With a [2], say in the same message that the finished branch must not be merged and no new run started. A [3] stops only later runs."

#### 3. The check before `--merge --approved` can block a merge the owner has just approved

**Severity:** Low
**Location:** report `:52`
**Boundary:** B4
**Move:** #5
**Confidence:** Medium (read from the text; not run)
**Legibility-target:** for-author
**Evidence:**
- report `:52`: "the same check comes before `--merge --approved`"
- SKILL `:1275-1276`: "an answer of theirs that" / "asks to see the unit before it lands is one"

An owner may answer the go question with "[1], but do not merge before I have seen it". The cycle then files a merge entry, as it should, and the owner answers [1]. The new check still finds the old words "do not merge" and holds the branch. It fails on the cautious side and affects one branch at a time. But it overrides a newer yes with an older no, and the owner must edit an old line to get out.

**Recommendation:** At `:52` write: "the same check comes before `--merge --approved`, but only a no given after the merge entry was filed holds the merge: its [1] answers any earlier one."

#### 4. The rule for older questions is missing from the merge check, and an old [3] can outlast a newer [1]

**Severity:** Low
**Location:** report `:117`, with `:50`
**Boundary:** B2, B3
**Move:** #5
**Confidence:** Medium (read from the text)
**Legibility-target:** for-author
**Evidence:**
- report `:117`: "Run `--check-answer` on the older entries too. When one reads `drop` or `done`, or a `skip` that names either, start nothing, and on a `drop` merge nothing; ask for the answer on the newest."
- report `:50`: "First run `--check-answer` on the brief's newest `approve-STEM` or `reapprove-` entry"

- **Order:** the row sits in step 7's answers part, which runs after the merges. F1's bullet reads only the newest entry, so a [2] in a file on the older question can still come too late. This is F1's own fault again.
- **No way out:** the owner writes [3] on the old question, is asked to answer the newest, and later gives [1] there. The old line still reads as a hold, so nothing starts, and nothing tells the owner to change that line.

It is Low because it needs a second ask and an answer on the wrong ID.

**Recommendation:**
- At `:117`, replace "ask for the answer on the newest" with "ask for the answer on the newest and for that older line to be changed to match". Replace "on a `drop` merge nothing" with "on a `drop`, or a `skip` that names one, merge nothing".
- At `:50`, after "if it has one," add "and on its older ones,".

## Pass 2's findings

| Pass 2 | State at 159378f9 |
|---|---|
| 1. First line and interim rule miss `drop` | Closed for `drop`; finding 2 is what is left in the first line, finding 1 in the interim rule |
| 2. Any `skip` holds merges | Closed; finding 1 is the opposite gap |
| 3. A "no" in words reads `keep` | Closed by `:50`, `:62`, `:63` and the new case row at `:161` |
| 4. `reapprove-` numbering | Closed |
| 5. "No" on an older question | The silence is closed; finding 4 is left |
| 6. `Loop closed at` on a send-back | Closed |
| 7. F3 dropped required evidence | Closed; F3 is now Low |

## Untested bypass candidates

- **A [2] given in session between the check and `--merge`.** The window is seconds long.
- **A live cycle following any of the proposed sentences.** They are instruction text, so only their inputs could be run.

One bypass was tested and needs no change here: `Q-130-131: [2]`, a dash where the range needs two dots, reads `keep` for both questions once a go is recorded. That is a limit of the answer reader. For the first ID, reading the lines as F1 now asks would show it.

## Endorsement Claims

- **Claim:** With a recorded [1], each of these file forms of [2] prints a `skip` holding the word `drop`: plain, with text after it, a range, a range with text, a range over 20 entries, on the line after a bare ID, and a second line that contradicts the first.
  **Location:** report `:50`; `scripts/lib/dev-cycle-read.sh:1652-1695`
  **Evidence:** executed
  **Verified:** the seven histories in `p.bats`.
  **Not verified:** the same forms on a `reapprove-` entry.
  **route: code-fact-check**
- **Claim:** Under F1's words, an unreadable answers file alone does not hold a self-merge whose go question is recorded [1].
  **Location:** report `:50-51`
  **Evidence:** read-static
  **Verified:** the sentence, read against the `skip` lines the probe printed.
  **Not verified:** a live cycle following it.

Primitive sweep: no dangerous primitives in scope (the branch adds only Markdown).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Recorded [2] merges when a file can't be read | Medium | B3 | report `:50`, `:229` | High / Low |
| 2 | First line: a [3] must be in session too, and the file change committed | Medium | B1, B2 | report `:1` | High |
| 3 | An old "do not merge" blocks a newer approval | Low | B4 | report `:52` | Medium |
| 4 | Older questions: missing from the merge check, and no way out | Low | B2, B3 | report `:117`, `:50` | Medium |

## Overall Assessment

The fixes now go the right way and respect S1. Correct the first line first, because the owner acts on it today. Finding 1 should be in the text before unit 1 is briefed, or the brief will carry the gap. Findings 3 and 4 can be corrected in the same edit. Beyond these there are no findings within the text read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a short report in the security-reviewer format, returned as your final message, each finding saying what words to change. No findings is a fine result."
- **Answered:** whether each pass 2 finding is closed (table above); whether the new words open anything (findings 1, 3 and 4); a rule that would hold all self-merges (none found); the first line (safe for a [2] once the file change is committed, not for a [3]: finding 2).
- **Out of scope:** the settled points, the rubric, and whether the token counts are right.
- **Escalate:** finding 2, since this is the last pass and the owner relies on that line.
- **Decisions I made:** I rated finding 1 Medium although it needs two slips at once, because the result is a merge against a recorded "no". Nothing in the repository was changed.
