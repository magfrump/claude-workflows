Commit: 0bd28392

# Security Review — feat/dev-cycle-skill-read-back (whole branch, confirming pass)

**Scope:** `git diff main...HEAD` at 0bd28392 (`docs/reviews/` not read, as briefed); `skills/dev-cycle/SKILL.md` steps 0, 1, 7, 9, 10, the Rules and the Wait paragraph read for flow
**Date:** 2026-12-23
**Based on:** shared3.md (diff, merged fact-check k=3), threat.md (H1, S1 from main)

**Verdict: no blocking findings. One Informational, which settles the escalation: the stop wins, and it fails closed.**

### Trust Boundary Map

```
B1 (new): [cut skill copy + summary text in the conversation] → [the "Is this text whole?" check] → [session that merges, lands, dispatches]
B2 (new): [/opt/claude-workflows/skills/dev-cycle/SKILL.md]   → [Read, as gapless line ranges]    → [rules the session follows]
B3:       [step 10's health-check result]                    → [land on the `10.` line]          → [next iteration's run-or-skip decision]
```

```
S1: skill copy put back after a summary — runtime-mutable (cut by length) — UNTRUSTED for completeness; trusted for what it does contain
S2: the summary's own wording           — runtime-mutable — UNTRUSTED as evidence that the text is whole
S3: the image's SKILL.md                — deploy-time — trusted for instructions (root-owned, mode 0444, read-only directories)
S4: worktree copy, diff, `git show`     — runtime-mutable, loop-writable — UNTRUSTED for instructions
```

The rule lets the session act only when S1 plus S3 cover the file, and it refuses S2 and S4 as substitutes. The source of the instructions is the root-owned payload, which agrees with H1. The check is prose that a model follows, not an enforcement gate. The merge and land gates remain the image's scripts, which this branch does not change.

### The questions asked

**Can a session on a cut copy land, merge or dispatch without the read-back?** Not while following the text.
- "before your first action after any summary" covers a summary at any point, including mid-step.
- The named occasions add a check before step 7 (merge), before step 9's land, before step 10 (dispatch) and after its wait (last land).
- The rule sits at characters 1,323 to 2,412, so both the 20,000 and the 60,000 cut keep it. They also keep the Rules' definition of a stop.
- A session that ignores or misses the rule is the remaining risk. The research doc states it and sets up a watch for it.

**Does every way the read-back can fail end in a stop?** Yes.
- An unreadable file is a stop.
- A failed or short range is a gap: it is read again, and it is a stop if it stays.
- No retry count is given. "or a gap stays" still ends the retries in a stop, so this is not a bypass.

**Is there a reading that passes with text missing?** I found none.

| Slip | Clause that catches it |
|---|---|
| Only the tail was read | "runs without a gap" |
| The middle range errored | "A range that failed or came back short is a gap" |
| The summary quotes the ending | "a summary's own mention of that sentence does not count" |
| Reads made before a later summary | "since the last summary" |
| Read output cleared from context | "can still see" |
| Reading a worktree's copy | "Only that file counts" |

Starting from the last visible heading makes the ranges overlap the cut, so nothing is lost at the seam.

**Can it never pass on a healthy copy?** No sign of that.
- The last sentence occurs once and ends the file.
- One Read of the installed file from line 686 returned everything to the end.
- The longest line (2,522 characters) came back whole.
- Repeating an identical range returned the text again, not a stub.
- A Read refused for size, which one fact-check run met, is a visible error that smaller ranges fix. It does not force a stop.

### Findings

#### 1. A stop after step 10's wait leaves the health-check result unlanded, against "never skipped" (the escalation, settled)

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:25-31`, `:1566-1567`, `:518-520`
**Boundary:** B3
**Move:** #3, check the error path
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence** (verbatim):
- `:26` "step 10 and after step 10's wait for the health check. If the text is not whole, Read"
- `:30-31` "If the file cannot be read, or a gap stays, that is a / stop (the Rules), and the final message says that the skill's text was cut."
- `:1566-1567` "Land as step 9 does (1 to 4), always: this land is / never skipped or left for the next block."
- `:518-520` "Anything else runs the check: a commit / since that is not `chore`, another SHA, `failed at`, `not run`, no result (a session that / ended first), or `passed at` later in the `10.` line."

The stop should win, and the text supports that reading. The Rules say a stop "ends the iteration there". The "never skipped" sentence tells a session that is still running not to defer the land. A session that could not read the file back may not have that sentence in view at all.

The outcome is safe:
- **No false pass.** An unrecorded result reads as "no result", so the next iteration runs the check again.
- **A lost failure is found again** by that run, at the cost of one more check.
- **The release entry does not overclaim.** With no recorded pass covering M, step 0.1 has it say that what merged since the last pass is not checked.
- **Earlier dispatches are already landed** by step 10's first land.
- **A leftover health checkout** is removed by this session's next iteration (step 1).

Landing under rules the session cannot see would be the worse choice (H2).

**Recommendation:** No change needed for this merge. If the step 10 sentence is edited later, "never skipped, except by a stop" would remove the doubt. It is not worth another review round.

## Untested bypass candidates

- **A session that does not notice a summary happened, or skips the check.** This is model behaviour and no hermetic test can show it. The research doc's watch (first 6 qualifying summaries) is the test.
- **A conversation resumed after an image release.** The cut copy would then be the old text and the read-back the new text. The rule has no version check. Not reproduced; both parts would be released, root-owned text, and the scripts that gate are the image's own.
- **Reads after a real summary.** My repeat-Read probe ran in a session with no summary.

### Endorsement Claims

- **Claim:** The rule's paragraph lies whole inside the file's first 20,000 bytes, and "Never poll for an answer." occurs once, at the end of the file.
  **Location:** `skills/dev-cycle/SKILL.md:20-31`, last line
  **Evidence:** executed
  **Verified:** offsets and counts computed with python3; both new bats tests pass at 0bd28392.
  **Not verified:** what Claude Code puts back after a live summary under the new text.
  **route: code-fact-check** (the merged fact-check already covers the skill text and both tests)
- **Claim:** The read-back path is root-owned and not writable by the session's uid.
  **Location:** `/opt/claude-workflows/skills/dev-cycle/SKILL.md`
  **Evidence:** executed
  **Verified:** `ls -l` shows `-r--r--r-- root root`, with directories `dr-xr-xr-x root root`; the file is byte-identical to main's copy. `~/.claude/skills` is a link to the same tree.
  **Not verified:** the image built after this merge, which must be released before the rule is live.
- **Claim:** As written, an unrecorded health-check result leads the next iteration to run the check.
  **Location:** `skills/dev-cycle/SKILL.md:510-520`
  **Evidence:** read-static
  **Verified:** step 1's two skip conditions and its "Anything else runs the check" list.
  **Not verified:** an actual iteration following a stop at this point.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds prose and two bats tests that read a fixed repo file; no exec of variable text, network call or deserialization.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Stop after step 10's wait leaves the check's result unlanded; stop wins, fails closed | Informational | B3 | `skills/dev-cycle/SKILL.md:25-31`, `:1566-1567` | High |

### Overall Assessment

The change narrows what a session may do on incomplete rules and loosens no gate. It takes its text from the root-owned image (H1) and ends its failure paths in a stop (H2). Its friction is a few Reads after a summary, which is proportionate under S1. The one residual worth watching is whether sessions actually follow the rule, and the branch already plans that watch. No findings within the paths read block the merge. The read-static claim above is limited to the hop it names.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report structured per the security-reviewer skill, returned as your final message.
- Answered: yes; all the rule questions answered and the escalation settled (the stop wins, Informational).
- Out of scope: `docs/reviews/` contents and other runs' reports, as briefed; live post-summary behaviour, not testable here.
- Escalate: nothing
- Decisions I made: put `Commit:` on the first line as the brief asks, where the skill puts the title first; rated the step 10 conflict Informational because the outcome fails closed, where Low for unclear wording was the alternative.
