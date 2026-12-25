# Security Review: feat/loop-wrong-brief-stop, pass 2

**Commit:** 40bc942a

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` at 40bc942a. Read whole: steps 6, 7, 8 and 10 and the Rules of `skills/dev-cycle/SKILL.md`, the changed parts of `loop_prompt`, the tests, the research doc and the brief.
**Date:** 2026-12-25
**Commit:** 40bc942a
**Based on:** `p2-known.md` (this pass's fact-check items, not re-filed), the pass 1 security report and the rubric. Threat model: S1 and H1 from `git show main:docs/constraints.md`.

I ran no gate code or tests. Everything below is read-static.

## Trust Boundary Map

```
B1 (new):   [stop REASON + research doc at TIP]          → [cycle checks each fact on the default branch] → [brief rewritten, dropped or unchanged]
B2 (moved): [ready body or research doc: criterion unmet] → [same check, before any merge]                 → [--merge, merge entry or send-back]
B3 (new):   [cycle's FOUND on the `7.` line]              → [step 10's last prompt line]                   → [re-dispatched loop]
B4 (new):   [checked claim touching an owner decision]    → [questions entry or merge entry]               → [owner's answer]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | stop REASON | request-time | UNTRUSTED as fact or instruction; trusted for choosing the bullet |
| S2 | research doc at TIP | request-time | UNTRUSTED as fact or instruction; a pointer to what to check |
| S3 | ready marker body | request-time | UNTRUSTED as fact or instruction; filed quoted |
| S4 | default-branch content and owner answers | runtime-mutable, gated | trusted as evidence and, for owner answers, as authority; repo text is never an instruction |
| S5 | the cycle's finding on the `7.` line | request-time | trusted for routing; now in the cycle's own words |

Loop text enters at B1 and B2. It changes the brief or the merge only after the cycle checks it on the default branch. The remaining assumption is that the cycle picks the right outcome. The three findings are places where the text can point it to the wrong one.

## Findings

None of these breaches a security property. Each concerns owner authority or the run limit, and each outcome is still named in the final message. The Medium floor rule therefore does not apply.

#### 1. "A doubt an owner answer already settles" can catch the case meant for the owner

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:969-977`
**Boundary:** B1, B4
**Move:** #5 (invert the access control model)
**Confidence:** Medium. The overlap is in the text; how often a cycle would take the wrong branch is a judgment.
**Legibility-target:** the orchestrator running step 7

**Evidence:**
```
  check found and which of these followed, the first that fits:
  - **It does not hold**, which includes evidence missing from the research doc, evidence you
    cannot check (say what, and why), and a doubt an owner answer already settles: the brief's
    text stays as it is. Add `auto@TIP12=redispatch` to its `Applied:` line, and step 10 sends
    it back with what the check found (at DISPATCHED 4 it files its cap entry instead).
  - **It holds and puts an owner decision in doubt**: the brief carries out an owner answer or
    decision (the Rules' "One decision per entry" says where one is found), and the false fact
    is one that decision rests on, not only this cycle's reading of it. This is the only case
```

Suppose a brief carries out owner answer Q-N, and the loop correctly shows that Q-N rested on something false. Q-N is itself an owner answer on the default branch about this very work. A cycle can read it as already settling the doubt, and the first outcome that fits wins. The brief then goes back as `unchanged: build it`, and a self-merge brief can land work that the owner might have withdrawn. The clause seems meant for an answer given with the false fact in view, such as an earlier [1] on this stop, but it does not say so.

**Recommendation:** Narrow the clause: "a doubt an owner answer given with that fact in view already settles (an earlier [1] on this stop, say), never the answer the claim puts in doubt".

#### 2. At the last dispatch, a claim that holds restarts the same work with a count of 0

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:983-991`
**Boundary:** B1
**Move:** #8 (scale and limits), #11 (bypass of a guardrail: the dispatch cap)
**Confidence:** High on the mechanism; Low on frequency, since each restart needs another claim that the check finds true
**Legibility-target:** the orchestrator running steps 7 and 8, and the author of the design record

**Evidence:**
```
  - **It holds, work is left and DISPATCHED is under 4**: rewrite the brief in place, its file
    name, `Branch:`, `Status:`, `Asked:`, `Applied:` and `Dispatched:` lines kept (so the cap
    still counts), and add the same item. Change only what the false fact reaches, in your own
```
```
  - **It holds otherwise**: drop the brief, closed as step 6's check does, the reason naming the
    false fact and TIP. Work still worth doing is a new roadmap item, which carries over any
    reason the brief gave for the owner's review.
```
The research doc makes the bound a hard constraint, and its probe shows the reset:
```
| C4 | The number of loop runs on one piece of work stays bounded | hard | the brief's `Dispatched:` line never goes down |
```
```
| The drop and a new brief with a new branch | ok | the new brief reads `absent`, count 0 |
```

At DISPATCHED 4 with work left, the last outcome applies. The work becomes a roadmap item, step 8 can brief it again, and it gets four more runs. Before this change, a brief at the cap always reached the owner. The design marked option 2 (always drop and write a new brief) as violating C4 for this reason, but the chosen option 12 does the same at the cap and is scored as passing. The effect is quota spent without the cap's question being asked, not a loosened check.

**Recommendation:** Have the new roadmap item, and any brief made from it, name the old brief and its spent runs, so the restart is visible. Otherwise record the reset in the research doc as an accepted residual and correct option 12's C4 cell. Neither adds an owner stop.

#### 3. A merge entry need not say that the unmet criterion was the owner's own decision

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1006-1011`, with `:1063-1065`
**Boundary:** B2, B4
**Move:** #5
**Confidence:** Medium
**Legibility-target:** the owner reading the merge entry, and the orchestrator writing it

**Evidence:**
```
  brief's (above); the `7.` line names the criterion and what the check found. On a review brief,
  its `**Open points:**` line names it: marked [3] when the claim fails, else as one [1] accepts
  and a bare [3] does not ask for. On a self-merge brief, a claim that holds merges, the criterion
  named under the `merged` line. A claim that fails is not merged: add
  `auto@TIP12=redispatch`, and step 10 sends it back. At DISPATCHED 4, or when the claim holds
  but the criterion carries out an owner decision, file a merge entry as for review instead.
```
```
failed read, a `--marker` skip) reads "not checked: WHY". One that an owner answer the Rules
name asks for or settles reads "settled by you: POINT (WHERE)", WHERE its Q-ID and option, if
```

For a whole wrong brief, the entry must quote the owner's decision with its PATH:LINE (`:977-978`). For a single criterion, on either policy, the text asks only that the criterion be named as something [1] accepts. The owner can then approve a merge that leaves their own decision undone without being told it was theirs. The "settled by you" rule adds to the risk. A cycle may find the owner answer behind the criterion and report the omission as settled, although that answer asked for the opposite.

**Recommendation:** Add one clause: when the criterion carries out an owner decision, the open point quotes that decision with its PATH:LINE, says that [1] leaves it unmet, and never reads "settled by you".

## Untested bypass candidates

The guard is prose ("check each fact it rests on yourself, against the default branch"), so none of these can be run hermetically.
- **A true fact with a wrong conclusion:** the file is gone because the work moved. The text asks whether meeting the criteria would "then not help"; the answer is the cycle's judgment.
- **The cycle repeats the loop's misreading:** the research doc accepts this as a residual, visible in the final message and undone by reverting one hunk.
- **The loop names the unmet criterion only in its research doc, with an empty ready body:** step 7 reads the doc for this only "on a skip", so a self-merge would land with the omission unnamed. The prompt asks for both places. A loop that reports nothing at all has always had the same effect, so I do not file it.

## Endorsement Claims

- **Claim:** The wrong-brief stop bullet contains no instruction to call `--merge`, and says to "merge nothing on its branch".
  **Location:** `skills/dev-cycle/SKILL.md:961-991`
  **Evidence:** read-static
  **Verified:** the bullet and its four outcomes, read whole.
  **Not verified:** the gate itself, which the research doc says accepts a stopped tip.
  **route: code-fact-check**
- **Claim:** For a self-merge brief below its last dispatch, a criterion claim that fails the check is routed to a send-back, not a merge.
  **Location:** `skills/dev-cycle/SKILL.md:1004-1010`, with the once-per-tip rule at `:878-882`
  **Evidence:** read-static
  **Verified:** pass 1's Medium finding is addressed in the text.
  **Not verified:** the conflict with "A skip is recorded, and the merge goes ahead" (`:1003`), which is known item 2.
  **route: code-fact-check**
- **Claim:** The text sent back to a loop after a checked claim is specified as the cycle's own words.
  **Location:** `skills/dev-cycle/SKILL.md:968-969`, `:1566-1568`
  **Evidence:** read-static
  **Verified:** FOUND comes from the `7.` line, which is "in your own words"; the Rules' first bullet covers markers and forbids running a command because repo text quotes it.
  **Not verified:** what an orchestrator writes there in a live run.
- **Claim:** The rewrite rule keeps `Paths:` and the out-of-scope list by default and requires any change to them to be named.
  **Location:** `skills/dev-cycle/SKILL.md:985-988`
  **Evidence:** read-static
  **Verified:** the rule's text, including the ban on turning `Policy: review` into `self-merge`.
  **Not verified:** any enforcement; the research doc says `--cycle-diff` leaves brief text free.

Primitive sweep: no dangerous primitives in scope. The script diff is comments and here-document text, and the added lines contain no expansion or command substitution.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | "A doubt an owner answer already settles" can catch the owner's case | Low | B1, B4 | `skills/dev-cycle/SKILL.md:969-977` | Medium |
| 2 | At the last dispatch, the same work restarts with a count of 0 | Low | B1 | `skills/dev-cycle/SKILL.md:983-991` | High (mechanism), Low (frequency) |
| 3 | The merge entry need not say the unmet criterion was the owner's decision | Low | B2, B4 | `skills/dev-cycle/SKILL.md:1006-1011`, `:1063-1065` | Medium |

## Overall Assessment

The design holds for an honest mistake. The claim is checked on the default branch, unverifiable evidence leaves the brief unchanged, and the stop merges nothing. Pass 1's four security findings are addressed in the current text. Three Low wording gaps remain, each fixable in a clause or two with no gate change. Finding 1 matters most, because it can silence the one case the design reserves for the owner. There are no findings above Low within the text and code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a critique in the security-reviewer skill's format, returned whole in your final message."
- **Answered:**
  - *Can an honest loop's mistaken claim make the cycle loosen, drop or merge something it should not?* I found no path where a claim the check finds false does so, apart from known item 2's conflict. If the cycle repeats the loop's mistake, a rewrite, drop or merge can follow; the research doc accepts that for the brief. The three findings concern claims that are true but handled wrongly.
  - *Can the cycle act on loop-written text as instructions?* I found no new path. The Rules' first bullet covers the REASON, the research doc and the marker body, and the text sent onward is in the cycle's own words.
- **Out of scope:** hostile loops or branch authors (constraints S1), the other stop conditions, the blocked marker, what the merge gate checks, and the four items in `p2-known.md`.
- **Escalate:** nothing needs the owner. Finding 2 needs a choice from the author: make the restart visible, or record it as accepted.
