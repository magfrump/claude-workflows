Commit: bd967e03

# Security Review: fix/later-no-stops-build

**Scope:** `git diff main...HEAD` (4 files, 2 commits), with steps 7, 8, 9.3 and 10 of `skills/dev-cycle/SKILL.md` read in their enclosing units
**Date:** 2026-12-29
**Based on:** Stage 1 fact-check at bd967e03 (fcsum.md, fc1.md)

**Verdict:** The go check closes the faults it set out to close. A self-merge now looks at the go question first, and every later run rereads it. Two fail-open gaps remain in how it defines a "no". Both can be closed by changing two sentences of the same paragraph, with no script change and no new stop on all merges.

**Execution provenance.** I ran 8 probes with `bats test/scripts/zz-sec-probe.bats` in a `git archive HEAD` copy (exit 0, 2026-12-30T04:52:22Z).
- Source: `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-later-no-stops-build/sec/probe.bats`
- Output: `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-later-no-stops-build/sec/out.txt`

The probes show what the scripts print and accept. What a cycle then does is my reading of the text.

## Trust Boundary Map

```
B1 (moved): [owner's answer in the go entry, questions file on main]  → [--check-answer + go check] → [run starts / branch merges]
B2 (moved): [owner's answer in an answers file on main]               → [--check-answer + own-lines read] → [run starts / branch merges]
B3 (moved): [owner's words in session]                                → [go check; step 9.3's ID-and-option rule] → [run starts / branch merges]
B4:         [cycle's decision after the go check]                     → [build-loop.sh --merge / --prompt] → [main / a new loop]
```

| Label | Source | Mutability | Trust per sink |
|---|---|---|---|
| S1 | Go entry's own answer lines | runtime-mutable | Authoritative for withdrawal; the script reads only part of them (Finding 1) |
| S2 | Answers-file lines | runtime-mutable | Authoritative for withdrawal; may be malformed |
| S3 | Session messages | request-time | Authoritative, but lost with the session until landed |
| S4 | Brief's `Applied:` line | runtime-mutable | A record of a past go, not proof that it still stands |

The owner is trusted. The risk is an honest cycle that misses or misreads a withdrawal, which is in scope under constraint S1. I assumed no hostile branch author.

## Findings

#### 1. A "no" recorded in the go entry itself can be missed, and the merge goes ahead

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:927-930`, `:934-935`, `:1208-1211`
**Boundary:** B1
**Move:** #5 (invert the access control model), #11 (enumerate bypasses)
**Confidence:** High on what the script prints and on the text; Medium on how often it happens
**Legibility-target:** for-author

**Evidence:**
> read the answers files' own lines on main that name or span one of their IDs

> A **no** is a `drop`, a `skip` that names a `drop`, a [2] given in session, landed or not, or a line that reads [2] or says to stop, not to start or not to merge.

> On a `done` (a [3] given in session too) or any other `skip`, no run starts, but a merge goes ahead

The own-lines read covers only the answers files, never the entry's own answer lines. What `--check-answer` prints for a "no" that sits in the entry:

| Entry's own text | Prints | Next run | Merge, by the text |
|---|---|---|---|
| `[2]`, with one malformed answers file in its window | `skip ... cannot be read`, no `drop` | stopped | **goes ahead** |
| `no, stop this and do not merge` | `unrecognized Q-1` | stopped (not `keep`) | **no rule covers it, so it goes ahead** |
| `[1]`, then a line `stop, do not merge it` | `keep Q-1` | **starts** | **goes ahead** |
| `[1] but stop now, do not merge` | `keep Q-1` | **starts** | **goes ahead** |
| `[1]`, then a second line `Q-1: [2]` | `keep Q-1` | **starts** | **goes ahead** |
| `[2]`, status still OPEN | `open Q-1` | stopped (not `keep`) | **no rule covers it, so it goes ahead** |

In the "starts" rows I assume the go was already applied and the text was added later. `:1208-1211` makes the cycle reread only "an answers file's own lines" before each run. The gate is no backstop: with the second row's entry and `Applied: Q-1=go`, `--merge` printed `merged ...`. The owner guide lets the owner answer in "a reply, a file, a commit", so an edit to the entry is an ordinary route.

**Answer to the fact-check's escalation on Claim 3: yes, close it here.**
- It falls short of the branch's goal ("wherever the answer was written").
- The four-merge report's interim rule already had the words "in session or recorded in the entry".
- The fix does not conflict with S1. A malformed file with no recorded "no" still lets every merge through, and only the brief whose own entry says no is held.
- The malformed-file row alone would be marginal. The other rows need no malformed file, and they are the stronger reason.

**Recommendation:** Have the go check read each entry's own answer lines on main as well as the answers files' lines, and count a recorded [2] or stop as a no. Wording is under Finding 2. Point `:1208-1211` at the go check instead of restating a narrower read. Correct the research doc's row ("A recorded [2] reads as `drop`, or as a `skip` that names a `drop`").

#### 2. A "no" given in words in session stops the run but not the merge

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:929-930`, `:1220-1222`
**Boundary:** B3
**Move:** #5 (invert the access control model)
**Confidence:** Medium (a reading of the text; a sensible cycle may well stop anyway)
**Legibility-target:** for-author

**Evidence:**
> a [2] given in session, landed or not, or a line that reads [2] or says to stop

> Any other answer, or a note you cannot apply, starts nothing and gets no `Applied:` item: the entry stays as it is (one given in session is not written)

In session, only a [2] counts as a no. "Q-554: stop, don't merge it", or "[3], and don't merge the branch", is "any other answer" or a hold. Those start nothing, but no sentence holds the merge, and a [3] explicitly lets it go ahead. The same words in an answers file do hold it. The in-session words are also not written down, so a later session sees a plain `keep`.

Step 9.3's strict ID-and-option rule is right for granting an approval. A withdrawal should need less proof than a grant.

**Recommendation:** Suggested text for both findings, replacing the "run ... not to merge" part of the paragraph:

> run `--check-answer` on every such entry of the brief, older ones too, and read on main each entry's own answer lines and the answers files' lines that name or span its ID, each with the lines under it before the next `Q-` line, in a file the script cannot read too. A **no** is a `drop`, a `skip` that names a `drop`, or a [2] or words that say to stop, not to start or not to merge, in any of those lines or in session, landed or not.

Pin "each entry's own answer lines" and "or in session" in the new test.

#### 3. The answer the final message asks for does not always clear the hold

**Severity:** Low (fails closed; the cost is friction)
**Location:** `skills/dev-cycle/SKILL.md:932-933`, `:936-938`
**Boundary:** B2
**Move:** #3 (check the error path)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> The final message quotes any other no with its PATH:LINE, names the finished branch it holds and asks for the answer in session.

> An older entry's no, `done` or `skip` (never its go) counts as the newest's, unless the owner gave the newest a [1] after it.

"Unless ... a [1] after it" covers only an older entry's no. Suppose an answers file says `Q-1: no, stop` and the owner then gives [1] in session on the same entry. `--check-answer` prints `keep`, but the line still "says to stop", so the go check holds the brief again and asks again for the answer it already has. A [2] in session against a file's [1] has the same mismatch (the fact-check's Claim 9). `:1222-1227` does name the file line, but only as the general rule for changing an answer. S1 and S10 both weigh against a hold whose stated remedy does not clear it.

**Recommendation:** End the sentence with "asks for the answer in session and for that line to be changed". Alternatively, let a later [1] on the same entry settle words that came before it, as it already does for older entries.

#### 4. The go check's timing leaves out the filing of a merge entry

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:926-927`, `:931-932`, `:977`
**Boundary:** B1, B2
**Move:** #4 (time of check to time of use)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> Make this check with each iteration's answers (below), before each merge, and again before each run (step 10)

> after it, or a [2] in session, no merge entry is filed either.

This builds on the fact-check's Claim 5. The "ready, review" bullet files the entry before "Then answers" and has no pointer to the check. After a `drop` this only wastes an owner question, because the brief closes and nothing merges.

The case that matters is a no that is not a `drop`. The merge entry is then filed, and its [1] "answers any earlier one", yet nothing makes the entry mention the no it would override. The owner could approve without being reminded. The final message does quote the no, which is why this is Low.

**Recommendation:** Write "before each merge or merge entry", and have the merge entry name any standing no that its [1] would override.

#### 5. No script enforces the go check

**Severity:** Medium (floor rule; pre-existing, disclosed, and out of this brief's scope, so not a blocker)
**Location:** `docs/working/research-2026-12-29-later-no-stops-build.md` ("Not enforced by a script"); `skills/dev-cycle/SKILL.md:956-957`
**Boundary:** B4
**Move:** #4 (time of check to time of use)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
> `--merge` and `--prompt` still accept a brief whose go was taken back, as long as it reads `Status: open`.

The fact-check ran this with the go entry at `drop`, and `--merge` merged. A cycle that skips the check through an honest slip therefore still merges. The branch improves on main and states the limit plainly.

**Recommendation:** File a roadmap item: `--merge` refuses when a go entry of the brief reads `drop` or prints a `skip` that names one, and lets any other `skip` pass, as S1 needs. S4 favors a script for this mechanical part. Do not hold this branch for it.

#### 6. A deleted go line stops runs but not the merge

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:934-935`
**Boundary:** B2
**Move:** #11 (enumerate bypasses)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
> or any other `skip`, no run starts, but a merge goes ahead

When a go recorded from an answers file has its line deleted, the script prints `skip ... records "Q-1: [1] (from ...)", but no line ...` (fact-check run R1). A deletion is not clearly a "no", and the final message quotes the `skip`, so letting the merge through is defensible. Unlike a malformed file, this `skip` concerns one brief, so holding it would not breach S1.

**Recommendation:** None required. If the owner would read a deletion as a withdrawal, add it to the list of noes.

### States and orders checked

| Candidate bypass | How checked | Outcome |
|---|---|---|
| Entry [1], file [2] | fact-check run | Held: the `skip` names a `drop` |
| Prose no in a file beside a session go | fact-check run + text | Held by the own-lines read |
| [2] inside a malformed file, or in a second file beside one | fact-check run + text | Held by the own-lines read |
| Near-range `Q-1...2: [2]` | fact-check run + text | Held: "name or span" |
| No in the entry's own text | executed | **Finding 1** |
| No in words, in session | text | **Finding 2** |
| `open` or `unrecognized` from `--check-answer` | executed | Runs stop; the go check has no merge rule for either (Finding 1) |
| Self-merge before answers are read | text | Closed: the check comes first at `:956-957` |
| Second run after a send-back or an answered block | text | Closed: step 10 covers "every run" |
| Older entry's no, newest unanswered | text | Held |
| No after the merge entry was filed, then that entry's [1] | text | Held until the no is changed: fails closed, and matches criterion 3 |

## Untested bypass candidates

- **A file line that names the brief but no Q-ID** ("stop the later-no build"). The own-lines read looks for IDs only. Not tested, because the outcome depends on the cycle's judgment. Answers are keyed by ID throughout, so I do not ask for a change.
- **A no that lands on main between the go check and the `--merge` call.** The window is one command long, and the check is repeated before each merge. Not exercised.
- **A [2] in session whose land is refused, after which the session ends.** "Landed or not" protects only the session that heard it. Not exercised.

## Endorsement Claims

The guardrail as a whole has untested candidates, so I do not endorse it. These are narrower claims.

- **Claim:** Step 7's self-merge bullet places the go check before the `--merge` command.
  **Location:** `skills/dev-cycle/SKILL.md:955-957`
  **Evidence:** read-static
  **Verified:** the bullet reads "make the go check first (above), which a no fails, then `--merge BRIEF --expect TIP`".
  **Not verified:** a live cycle following that order.
  **route: code-fact-check**
- **Claim:** Step 10's condition applies the go check to every run of a brief that has an `approve-STEM` or `reapprove-` entry, not just the first.
  **Location:** `skills/dev-cycle/SKILL.md:1650-1655`
  **Evidence:** read-static
  **Verified:** the condition's text, against main's narrower one in the diff.
  **Not verified:** `--prompt`, which accepts the brief without this condition.
  **route: code-fact-check**
- **Claim:** One malformed answers file, with no readable "no", holds no merge under the go check's text.
  **Location:** `skills/dev-cycle/SKILL.md:934-935`
  **Evidence:** read-static
  **Verified:** the "any other `skip`" rule; the fact-check ran the `skip` it applies to.
  **Not verified:** a merge run with such a file present.
  **route: code-fact-check**

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is prose and text-matching tests.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | A no in the go entry itself can be missed | Medium | B1 | `skills/dev-cycle/SKILL.md:927-935` | High (text), Medium (frequency) |
| 2 | A no in words in session does not hold the merge | Medium | B3 | `skills/dev-cycle/SKILL.md:929-930`, `:1220-1222` | Medium |
| 5 | No script enforces the check (pre-existing) | Medium | B4 | research doc; `skills/dev-cycle/SKILL.md:956-957` | High |
| 3 | The requested answer does not always clear the hold | Low | B2 | `skills/dev-cycle/SKILL.md:932-938` | Medium |
| 4 | No check before a merge entry is filed | Low | B1, B2 | `skills/dev-cycle/SKILL.md:926-932`, `:977` | Medium |
| 6 | A deleted go line does not hold the merge | Informational | B2 | `skills/dev-cycle/SKILL.md:934-935` | High |

## Overall Assessment

The change is a clear improvement on main, and its structure is right: one rule, placed ahead of the merges. The weakness is the default. Runs fail closed, because they need a positive `keep`, while merges fail open, because they go ahead unless a listed "no" is seen. S1 justifies that default for merges, so the list of noes has to be complete, and today it misses the entry's own text and in-session words. Fix Findings 1 and 2 before merging, in the one paragraph. Findings 3 and 4 are a few words each and fit the same edit. Finding 5 is a follow-up unit.

Friction is acceptable. One malformed file now stops every later run of the briefs whose go entries it affects, not only first runs, but criterion 4 asks for that and the `10.` line names the reason. Endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a security review in the skill's format, starting with a `Commit: <HEAD short SHA>` line, returned as your final message."
- **Answered:** Whether the text keeps an approval from outliving its withdrawal: mostly, with two fail-open gaps (Findings 1 and 2). States with no rule: `open` and `unrecognized`, for merges. Orders where an action comes before the check: none left for a merge or a run; one for filing a merge entry (Finding 4). Friction under S1: Finding 3. Claim 3's escalation: yes, close it here.
- **Out of scope:** hostile branch authors (S1); changes to the gate scripts; label and naming overlaps (Claims 14 and 17, with the API-consistency reviewer); how a live cycle behaves.
- **Escalate:** Finding 5 to the orchestrator, as a roadmap item for `--merge`. The three routed claims to code-fact-check.
- **Decisions I made:** I put the `Commit:` line first, as the task asks, although the skill puts the title first. I rated Finding 5 Medium under the skill's floor rule but not as a blocker. I rated Finding 6 Informational because a deletion is not clearly a "no".
