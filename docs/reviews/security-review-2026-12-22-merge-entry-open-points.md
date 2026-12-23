# Security Review — feat/merge-entry-open-points

Commit: cbab1902

**Scope:** `git diff main...HEAD` (docs/reviews left out), read with step 7 and step 10 of `skills/dev-cycle/SKILL.md`, `scripts/lib/rubric-check.sh` and the loop prompt in `scripts/build-loop.sh`
**Date:** 2026-12-22
**Based on:** the Stage 1 fact-check summary in `shared-p1.md` (28 claims: 23 verified, 5 mostly accurate)

No HALT pattern matched. During this review the checkout gained an uncommitted edit to the research doc, which is not mine. I reviewed the committed text.

## Trust Boundary Map

```
B1: [loop's marker, rubric, research doc] → [cycle reads the sources the paragraph lists] → [WHAT: "none that the record shows"] (new)
B2: [commits after the last review]       → [git log command, read by the cycle]          → [WHAT: "commits no review pass read"] (new)
B3: [owner answers on main]               → [settled rule]                                → [WHAT: "settled by you"] (new)
B4: [gate lines, brief, cycle record]     → [first-match REASON list]                     → [REASON the owner reads] (new)
B5: [bare [3] answer]                     → [step 10 send-back line]                      → [loop acts on the [3] row] (moved)
```

```
S1: marker body            — runtime-mutable — UNTRUSTED as evidence of completeness; usable when attributed to the loop
S2: rubric rows, Commit:   — runtime-mutable — UNTRUSTED as proof of review; hex and ancestor checks protect only the argv sink
S3: branch patch text      — runtime-mutable — UNTRUSTED for the cycle's context (may quote outside text)
S4: owner answers on main  — runtime-mutable — trusted for "settled" (existing rule); an approval is tied to its tip
S5: gate lines for TIP     — computed        — trusted for REASON; "clean" is not proof that no row is unresolved
S6: branch research doc    — runtime-mutable — UNTRUSTED, and not read by the new paragraph at all
```

The line turns loop-written records into a short statement that the owner may act on without reading further. The main security property is that "none" is never printed while the committed record names something open. Findings 1 and 2 break that property under honest use.

## Findings

#### 1. "None that the record shows" ignores the research doc, and an empty marker is reported as "the loop named no departure or limit"

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:991-995`
**Boundary:** B1 (S1, S6)
**Move:** 2, implicit assumption; 5, invert the model
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
- a departure from the brief, or a defect or a limit in how the merged result behaves ([3]),
  that the marker ("the loop says ..."), a red or amber rubric row closed without a fix
  (`Acknowledged`, `Deferred`, `Won't-Fix`, `Waived`, `Split`) or the entry's own text names,
  but not a flaw only in a commit message, a review record or a comment. An empty marker body
  adds "the loop named no departure or limit";
```
The loop prompt does not ask for departures or limits in the marker. It asks only for a question (`scripts/build-loop.sh`, `loop_prompt`): `a question goes in your marker's body (a blocked marker, or a ready one after a tentative pick)`. So an empty body means "no tentative pick". Departures normally go in the research doc, as this branch's own "Departures from the draft" section does. The paragraph never sends the cycle there.

**Real case, tip 2e41ba00** (ready marker, empty body):
- The paragraph's command lists no unread commit.
- Every amber row's Status reads Fixed.
- Its research doc, `docs/working/research-2026-12-09-answers-file-marks-answered.md`, says at line 293 `Residual: a forged answer is` / `less visible.`
- At lines 344-345 it says `so the departure narrows, not widens, what the owner asked for. The change touches gate code, which is on the self-merge floor, so` / `its merge entry is the owner's review of this reading in any case.`

Unless the entry's own text happened to raise it, the new rules would report no departure for exactly the point the loop left to the merge entry. They would also add a false statement about what the loop named. In my sweep of the 250 newest first-parent merges on main, 54 ready tips had a usable stamp, and 7 of those had an empty body. Many loops do put notes in the body, which bounds how often this happens.

**Recommendation:** Add the branch's research doc at TIP to the sources, attributed as "the loop's research doc says ...", and make a failed read "not checked". Change the empty-body words to what is known: "the loop's marker is empty". If reading the doc costs too much, the "none" form should name what was read ("none in the gate lines, marker or rubric").

#### 2. Amber rows the gate counts as closed while unfixed fall outside the five listed words

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:992-993`
**Boundary:** B1 (S2, S5)
**Move:** 11, guardrail bypass
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
  that the marker ("the loop says ..."), a red or amber rubric row closed without a fix
  (`Acknowledged`, `Deferred`, `Won't-Fix`, `Waived`, `Split`) or the entry's own text names,
```
and `scripts/lib/rubric-check.sh`, `rubric_parse` header:
```
# An amber, whatever its first word, closes on a qualifying author note
```
**Executed:** I ran `rubric_parse` on a scratch rubric. Three amber rows, each with a qualifying note, all printed `closed`: Status `🟡 Open` ("revisit when the reader changes"), `Fixed in part` ("rest on the roadmap") and `Stands` ("row 53"). The gate prints no `open` line for such rows, so the first point does not fire. Their words are not on the list, so a cycle reading it literally skips this point too. The result can be "none that the record shows" over a row whose Status says Open.

The shape is real. Across the 2026-11 and 2026-12 rubrics, 10 amber rows start with `Open` and 4 with `Stands`, and all are classed closed.

**Recommendation:** Define the class by what it is not: "a red or amber row whose Status is not a full `Fixed` or `Resolved`, whatever its word". Keep the existing exclusion for commit-message flaws, which covers `Accepted-immutable`. Pin the new wording in the test.

#### 3. The command prints whole unreviewed patches when only hashes, file headers and counts are needed

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:983-985`
**Boundary:** B2 (S3)
**Move:** 3, error path; 1, trust boundaries
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
- commits no review pass read ([3]), each with its changed lines: every hash followed by a
  `diff --git` line (under a merge, a file resolved by hand) in the output of
  `git -C WT -c log.showSignature=false log --full-history --remerge-diff --shortstat -p --format=%h STAMP..TIP --not refs/heads/main -- ':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`,
```
There are two honest failure modes:
- **Truncation.** On tip 565bcb9c the command printed 98,678 bytes, and two other tips printed about 29,000. A tool that shortens long output can drop later hashes or `diff --git` lines while the command still exits 0. The "failed git call" rule does not catch that. I did not reproduce a truncated read. This depends on the session's output limit, hence Medium confidence.
- **Injection.** The patch text of commits that no reviewer has read enters the context of the session that writes merge entries and runs merges. If a loop copied outside text into a file, that text arrives here unreviewed. That chain is in scope under S1.

**Recommendation:** Send the output to a file, check git's exit status, then print only the hash lines, the `diff --git` lines and the shortstat lines. A plain pipe to `grep` would hide git's failure, so keep the two steps separate or use `pipefail`. Say that incomplete output is "not checked".

#### 4. "A commit under one point only" can drop the fact that it was never reviewed

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:979`
**Boundary:** B2
**Move:** 5, invert the model
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
words, with the option that acts on it (a commit under one point only):
```
Suppose a commit made after the last review also removes a check. It fits the unread point ([3]) and the removal point ([2]). Placed under removal only, the owner is offered [2] and never told that the code was unread. This stays Low because the line still names an open point, so it does not read as clearance.

**Recommendation:** "Name a commit once, with every point that holds for it", or say that the unread fact is always kept.

#### 5. Some unread content prints nothing, and the "none" form does not say so

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:984-989`
**Boundary:** B2
**Move:** 11, guardrail bypass
**Confidence:** High on the behaviour, Low on how often it matters
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
  ancestor of TIP. When the brief's deliverable is a file under `docs/working/`, run it with
  that path alone after `--` too. The docs-only `none` is this point, as "no review record,
  docs only";
```
I executed two cases in a scratch repo:
- A commit after the stamp that adds `docs/working/briefs/b.md` prints nothing. Briefs are the task text that later loops follow.
- An octopus merge with a hand-added file prints `diff: warning: Skipping remerge-diff for octopus merges.` and no `diff --git` line, so the hash rule passes over it.

Both are Low because the loop prompt forbids editing other briefs and merging any branch but the default one, so an honest loop rarely reaches them. This extends fact-check Claim 8, the docs-only side branch.

**Recommendation:** Treat a `Skipping remerge-diff` warning as "not checked". Either count `docs/working/briefs/` files other than the unit's own, or record the exclusion as a known limit in the research doc.

#### 6. `refs/heads/main` is hard-coded

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:985`
**Boundary:** B2
**Move:** 3, error path
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
  `git -C WT -c log.showSignature=false log --full-history --remerge-diff --shortstat -p --format=%h STAMP..TIP --not refs/heads/main -- ':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`,
```
In a repo whose default branch is `master`, this exits 128 with `fatal: bad revision 'refs/heads/main'` (executed). It fails loudly, and the paragraph turns a failed git call into "not checked", so the owner is not misled. The point is just never checked there. Line 1400 already uses the wording "(or master)".

**Recommendation:** Add "(or master)".

## Untested bypass candidates

- **A valid but wrong `Commit:` stamp**, for example one advanced without a review. The hex and ancestor checks accept it. The fact-check already notes this, and I did not look for a real case.
- **Two rubrics with different slugs on one branch.** "The newest rubric" has no stated tie-break. Not tested.
- **A green (Consider) row that records a behaviour limit.** The text covers red and amber only. Rubric row C6 at 2e41ba00 is such a row (`Won't-Fix (stated residual, S1)`). I did not measure how often this happens.
- **`color.ui=always`.** Executed: the `diff --git` line gains colour codes. A person or model still reads it, but an exact-match filter added for finding 3 would miss it, so that filter should pass `--no-color`.

## Endorsement Claims

- **Claim:** The command lists a mode-only commit after the stamp, and commits from two side branches brought in by a merge.
  **Location:** `skills/dev-cycle/SKILL.md:985`
  **Evidence:** executed
  **Verified:** scratch repo, git 2.39.5; each hash was followed by a `diff --git` line.
  **Not verified:** the git version in the released image.
- **Claim:** STAMP is restricted to hex and to an ancestor of TIP before it reaches the command line.
  **Location:** `skills/dev-cycle/SKILL.md:986-987`
  **Evidence:** read-static
  **Verified:** the instruction text states both conditions.
  **Not verified:** that a cycle applies the hex test before its ancestor check, which also takes STAMP as an argument.
- **Claim:** The settled rule excludes claims made only by the marker or the branch, and excludes approvals of an earlier tip for code changed since.
  **Location:** `skills/dev-cycle/SKILL.md:1001-1004`
  **Evidence:** read-static
  **Verified:** the paragraph, read with the Rules' "One decision per entry" list of owner sources.
  **Not verified:** how a cycle judges whether a given answer covers a given point.
- **Claim:** For a self-merge brief that falls through to review, the first REASON ("the gate refused PATH") matches the one route by which step 7 files that entry.
  **Location:** `skills/dev-cycle/SKILL.md:1010-1016`
  **Evidence:** read-static
  **Verified:** step 7's self-merge bullet, where only a refusal of paths falls through; other refusals are stopped, sent back or retried.
  **Not verified:** the exact `--merge` output for each refusal.

## Primitive sweep

Primitive: git command built from repo text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/dev-cycle/SKILL.md:985`, STAMP | S2 | hex only, ancestor of TIP | cleared for option and shell injection, read-static |
| `skills/dev-cycle/SKILL.md:985`, TIP | gate's SHA | from `--status` | cleared |
| `skills/dev-cycle/SKILL.md:987-988`, deliverable path | brief on main | placed after `--`; the Rules' `--check-path` covers files named by repo text | cleared, read-static |
| `test/scripts/build-loop-orchestrator.bats:1720-1729`, `bash -c "$g"` | the repo's own skill text | must match once; values passed as `$1` to `$3` | cleared: test only, checked-in text |

The last row's line range is approximate.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Research doc not a source; empty marker misreported | Medium | B1 | `skills/dev-cycle/SKILL.md:991-995` | High |
| 2 | Unfixed amber rows with unlisted words are missed | Medium | B1 | `skills/dev-cycle/SKILL.md:992-993` | High |
| 3 | Full patch output: truncation and unreviewed text in context | Medium | B2 | `skills/dev-cycle/SKILL.md:983-985` | Medium |
| 4 | One-point rule can hide "unread" | Low | B2 | `skills/dev-cycle/SKILL.md:979` | Medium |
| 5 | Brief edits and octopus merges print nothing | Low | B2 | `skills/dev-cycle/SKILL.md:984-989` | High / Low |
| 6 | `refs/heads/main` hard-coded | Informational | B2 | `skills/dev-cycle/SKILL.md:985` | High |

## Overall Assessment

The design is sound: the line is advisory, removes no option, attributes loop claims, and turns failed reads into "not checked". The weakness is the "none" form, which claims more than its sources support. Findings 1 and 2 are the ones to fix before this is offered for merge, because each lets an honest cycle write "none that the record shows" when the committed record shows something. Finding 1 matters most. All six are fixable with small wording changes in the one paragraph, plus test pins. This is not a clean verdict: the read-static endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the security-reviewer skill, returned as the final message."
- **Answered:** Yes. False "none" outcomes are findings 1, 2 and 5. Loop words passing as fact is finding 1. Unsafe or silently failing command text is findings 3, 5 and 6. I found no path to a false "settled" or a false REASON in the text read.
- **Out of scope:** deliberately hostile loops, branches or planted git config (constraint S1). I did not re-verify the fact-check's verified claims or run the bats suite.
- **Escalate:** nothing needs the owner before the fixes.
- **Questions:** Should the cycle read the branch's research doc for every merge entry (more reading per entry), or should the "none" form name the sources it did read? I recommend reading the doc, because loops already record departures there.
- **Decisions:** I rated findings 4 and 5 Low because the line still names a point (4) and an honest loop is barred from the triggering acts (5).
- **Probe cleanup:** one of my commands hung waiting on stdin and I stopped it by task ID. No probe of mine is still running. Scratch files are only in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-merge-entry-open-points/sec-p1/`.
