Commit: 956dae67

# API Consistency Review: fix/spend-figures-one-meaning

**Scope:** `git diff main...HEAD`: the interface of `scripts/loop-spend.py`, and the `spent:` line as steps 7, 8, 9 and 10 of `skills/dev-cycle/SKILL.md` write and read it
**Date:** 2026-12-29
**Based on:** fc-summary3.md (the fact-check so far)

### Baseline Conventions
- **Script:** it takes one positional ID.
  - Exit 0 prints two lines, exit 1 prints `? REASON`, and exit 2 prints usage on stderr.
  - `+` means "at least".
- **Record lines:** `;`-separated text keyed by `STEM`. Step 10 writes `STEM dispatched N, task ID, lock UTC LOCKTIME`. Earlier blocks are never edited, so old forms stay in the records.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `STEM run N spent:` | record field | `STEM dispatched N`, `STEM spent:` | `skills/dev-cycle/SKILL.md`, steps 7 and 10 | Consistent; N is the dispatch number |
| `, ended DATE` | record field | `ended UTC TIME`, `notified UTC ENDTIME` | `skills/dev-cycle/SKILL.md`, steps 7, 9 and 10 | Consistent; it is a local date, and the text says so |
| `last context C tokens` | record field | `last context N tokens` | step 7 on main | Consistent; the letter changed because N is now the run |

The script has no new flags, exit codes or output fields.

### Findings

#### 1. A numberless `spent:` line from a cycle on the older skill text can be credited to the wrong run

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:893` (step 7, **Spend**)
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** Medium. The misreading follows from the two texts, but I found no such line in the records yet.
**Legibility-target:** the dev-cycle agent reading `spent:` lines in steps 7 and 8

Evidence, new reader (the quote ends inside its paragraph): "A brief's `spent:` lines with no run number are its runs' in order, from run 1."

Evidence, old writer (`git show main:skills/dev-cycle/SKILL.md`, **Spend**): "For each build loop whose task notification this session read since the last iteration".

The old text logs only runs whose notification that session read. It can therefore skip run 1 and still write a numberless line for run 2. The new reader takes that line as run 1's.

Sequence:
1. Run 1's session closes, so run 1 gets no line.
2. A cycle on the old text re-dispatches the brief as run 2, reads its notification, and writes `STEM spent: W2 …`.
3. A cycle on the new text reads W2 as run 1's figure, sees no line for run 2, and logs W2 again as `run 2`.

Results:
- Step 8 sums the build as W2 + W2. Run 1 is never named as missing, although step 8 would otherwise leave the build out.
- `Spent today` counts W2 twice when both lines are in one day's record.

A mixed order fails the same way: `run 1 spent:` from a new cycle, then a numberless line for run 2 from an old one.

The window is real:
- The installed skill, `/home/node/.claude/skills/dev-cycle/SKILL.md`, still has the old sentence, so cycles keep writing numberless lines until it is updated.
- Re-runs are common: `docs/working/cycles` holds 44 `dispatched 2` or higher entries with a task ID.

The lines there today are safe. Each of those briefs shows only `dispatched 1`.

**Recommendation:** Tie a numberless line to the run it was written for, not to a count. For example: "A `spent:` line with no run number is for the brief's newest run dispatched before it in the record." The search prints lines in file order, so the reader can apply this directly. It gives run 1 for every existing line. It can still be wrong if a later run was dispatched before the earlier one's line was written, which is rarer.

### What Looks Good
- The script's arguments, output shape and exit codes are the same as on main, so the older skill text can call the new script and the newer text can call the old one. `[unverified — submitted as claim]`
- Apart from finding 1, each case I was asked to trace reads back as it was written. `[unverified — submitted as claim]`
  - **Sent back:** each run has its own number, and step 8 sums them.
  - **Ended in another session:** a later run, a closed brief or a marker after the lock time shows that it ended.
  - **`?`:** the run has a line, so it is not logged again. Step 8 leaves the build out, and the day's total reads `N+?`.
  - **`+`:** it is kept in both sums.
  - **Asked about twice:** SIZE comes from the newest go question, and the build's size from its last run.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | A numberless line from the older skill text can be credited to the wrong run, so one run counts twice and another is not named | Minor | `skills/dev-cycle/SKILL.md:893` | Medium |

### Overall Assessment
The change fits the existing conventions, and the script's interface is backward-compatible. The one gap is in the handover between the two skill texts: the rule for old lines assumes the old writer never skipped a run. One reworded sentence, plus the matching pin in `test/scripts/build-loop-orchestrator.bats`, fixes it. It affects only briefs with several runs that were logged while the older text is installed.

### Goal-Alignment Note
- **Success criterion:** "a critique structured per the api-consistency-reviewer skill, each finding with severity, location, verbatim evidence, confidence and a Legibility-target tag."
- **Answered:** yes, with one finding. I ran the script with four malformed IDs, one unknown ID and three real ones, and ran the step 7 search on the real records. The step-to-step cases, finding 1 included, were traced by reading, not by running a cycle.
- **Out of scope:** the items already decided in the override log, and limits the research doc accepts (a reused run number, a dispatch never started, a run dropped while it still runs).
- **Escalate:** nothing.
