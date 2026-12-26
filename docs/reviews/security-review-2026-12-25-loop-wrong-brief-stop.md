# Security Review: feat/loop-wrong-brief-stop, pass 3 (confirming)


**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` at 8e7c2f85. Read whole: `skills/dev-cycle/SKILL.md` (steps 7 and 10 and the Rules in particular), the `scripts/build-loop.sh` diff, the test diffs, the research doc and the brief.
**Date:** 2026-12-25
**Commit:** 8e7c2f85
**Based on:** `p3-known.md` (this pass's fact-check items, not re-filed), the pass 2 security report and the rubric. Threat model: S1 and H1 from `git show main:docs/constraints.md`; the diff does not change that file.

I ran no gate code or tests. Everything below is read-static.

## Trust Boundary Map

```
B1 (new):   [stop REASON + research doc at TIP]            → [cycle checks each fact on the default branch] → [brief rewritten, dropped or unchanged]
B2 (moved): [ready body, or research doc on a marker skip] → [same check, before any merge]                 → [--merge, merge entry or send-back]
B3 (new):   [cycle's FOUND on the `7.` line]               → [step 10's last prompt line]                   → [re-dispatched loop]
B4 (new):   [checked claim touching an owner decision]     → [stopped, capped or merge entry]               → [owner's answer]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | stop REASON | request-time | UNTRUSTED as fact or instruction; trusted for choosing the bullet, which merges nothing |
| S2 | research doc at TIP | request-time | UNTRUSTED as fact or instruction; a pointer to what to check |
| S3 | ready marker body | request-time | UNTRUSTED as fact or instruction; filed quoted |
| S4 | default-branch content, owner answers | runtime-mutable, gated | trusted as evidence; owner answers trusted as authority; other repo text is never an instruction |
| S5 | the cycle's finding on the `7.` line | request-time | trusted for routing and for B3; specified as the cycle's own words |

Loop text enters at B1 and B2. It changes a brief or a merge only after the cycle has checked the claim on the default branch. The design assumes that the cycle's reading is right. Where the cycle cannot check a fact, the text leaves the brief as it was.

## Findings

No findings.

**Pass 2's three Low findings, checked against the current text:**
- **An owner answer read as settling the doubt about itself:** closed. The clause now reads "a doubt the owner settled knowing that fact (an earlier [1] on this stop), never by the very decision in doubt" (`:971-972`).
- **Restart with a count of 0:** made visible. The new roadmap item "names this brief and its count of runs" (`:990-991`), and the research doc records the residual under "The cap".
- **Unmet criterion not named as the owner's decision:** closed. The open point "quotes that decision with its PATH:LINE, says that [1] leaves it unmet, and never reads "settled by you"" (`:1013-1014`).

## Untested bypass candidates

The guard is prose that a model follows, so I traced these through the text and could not execute them.
- **The cycle repeats the loop's misreading:** a rewrite, a drop or a self-merge with an unmet criterion can follow. For the brief, the research doc accepts this ("What stays"). Each outcome is named in the final message.
- **True fact, wrong conclusion** (the file is gone because it moved): step 7 also asks "would meeting the criteria then not help?" The answer is the cycle's judgment.
- **The unmet criterion is named only in the research doc, under a readable ready marker with no body:** step 7 looks in the doc only "on a skip", so a self-merge could land with the omission unnamed. The prompt asks for both places. A loop that reports nothing already had the same effect before this change. Listed in pass 2 and still not filed.
- **Evidence outside the default branch** (image or host state): it counts as evidence the cycle cannot check, so the brief goes back unchanged. At the cap it becomes an owner entry. This fails in the safe direction.

## Endorsement Claims

- **Claim:** The wrong-brief stop bullet and its four outcomes contain no `--merge` step, and the bullet says to "merge nothing on its branch".
  **Location:** `skills/dev-cycle/SKILL.md:961-991`
  **Evidence:** read-static
  **Verified:** the whole bullet, and the once-per-tip rule at `:878-882`, which keeps a sent-back tip away from the gate.
  **Not verified:** the gate's own handling of a stopped tip, which the research doc says it would accept.
  **route: code-fact-check**
- **Claim:** For a self-merge brief, a criterion claim that fails the check, or that cannot be checked, is routed to a send-back, or to a merge entry at DISPATCHED 4.
  **Location:** `skills/dev-cycle/SKILL.md:1004-1012`
  **Evidence:** read-static
  **Verified:** the bullet whole, the "but for a criterion called wrong" exception at `:1003`, and the inherited rule on evidence that cannot be checked at `:970-971`.
  **Not verified:** the filing of that merge entry when `--check` refuses paths (known item 2).
  **route: code-fact-check**
- **Claim:** The outcomes are read in order, with the owner-decision case ahead of the rewrite and the drop.
  **Location:** `skills/dev-cycle/SKILL.md:969-991`
  **Evidence:** read-static
  **Verified:** "the first that fits", the order of the four bullets, and the assertion on that order in `test/scripts/build-loop-orchestrator.bats`.
  **Not verified:** that test's result; I did not run it.
  **route: code-fact-check**
- **Claim:** The text sent back to a loop after a checked claim is specified as the cycle's own words.
  **Location:** `skills/dev-cycle/SKILL.md:967-969`, `:1572-1574`
  **Evidence:** read-static
  **Verified:** FOUND comes from the `7.` line, which is written "in your own words". The Rules' first bullet (`:35-41`) treats markers and reports as data and forbids running a command because repo text quotes it.
  **Not verified:** what an orchestrator writes there in a live run.
- **Claim:** The rewrite rule keeps every other criterion, `Paths:` and the scope by default, requires any change to the last two to be named, and bars turning `Policy: review` into `self-merge`.
  **Location:** `skills/dev-cycle/SKILL.md:983-988`
  **Evidence:** read-static
  **Verified:** the rule's text. Step 8's floor and never-glob rules also apply to the rewritten brief ("Step 8's rules for a brief hold").
  **Not verified:** enforcement by `--cycle-diff`, which the research doc says leaves brief text free.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The script diff changes comments and here-document text. The added prompt text brings in no new expansion or command substitution.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| none | No findings | n/a | n/a | n/a | n/a |

## Overall Assessment

There are no findings within the text and code paths read; endorsement claims are pending execution verification. For an honest loop, the text fails toward leaving things as they are. A claim that is false or cannot be checked leaves the brief unchanged and is not self-merged. A claim that holds against an owner decision goes to the owner, with the decision quoted. The main remaining risk is that the cycle makes the same mistake as the loop. The research doc accepts that for the brief, and the final message shows it. The four items in `p3-known.md` still need their fixes. I saw no fifth item, and none of the four lets a claim the cycle found false merge without the owner's answer.

## Goal-Alignment Note

- **Success criterion:** "a critique in the security-reviewer skill's format, returned whole in your final message."
- **Answered:**
  - *Can an honest loop's mistaken claim lead the cycle to loosen, drop or merge something it should not?* Not by any path I found in the text, provided the cycle's own check finds the mistake. If the cycle repeats the mistake, yes; that is the stated residual.
  - *Can the cycle act on loop-written text as instructions?* I found no path. The Rules cover the REASON, the research doc and the marker body as data, and what goes on to the next loop is specified as the cycle's own words.
- **Out of scope:** hostile loops or branch authors (constraints S1), the other stop conditions, the blocked marker, what the merge gate checks, and the four items in `p3-known.md`.
- **Escalate:** nothing.
