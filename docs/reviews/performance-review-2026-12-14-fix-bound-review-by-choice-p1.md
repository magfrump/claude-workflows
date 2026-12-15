Commit: 83802212

# Performance Review: fix/bound-review-by-choice

**Scope:** `git diff refs/heads/main...HEAD` (4 files, +335/-3), worktree `/workspace/.worktrees/wt-2026-12-15-bound-review-by-choice`
**Date:** 2026-12-14
**Based on:** the Stage 1 code-fact-check summary in `shared-pass1.md` (34 claims; FC17 bears on the step 6 rider)

## Data Flow and Hot Paths

- **`test/scripts/build-loop-orchestrator.bats` (the one executable change).** One new text-pin case. It is cold: it runs once per suite run, in the test gate and in review-fix loops. It calls `sect '### 8. Build briefs'` **once, before** the `for` loop, not inside it. The loop runs 8 bash `[[ == *…* ]]` substring matches over that string in memory. After the loop come two `grep -n` passes and one `awk` pass over `skills/dev-cycle/SKILL.md` (118,773 bytes), then one more `sect` (step 6). That makes 5 linear scans of a 118 KB file, each O(file). Nothing in the case is nested.
- **`skills/dev-cycle/SKILL.md`.** Agent-read prose that the orchestrator session loads once per dev-cycle iteration, from the installed copy after a release. It grows from 116,734 to 118,773 bytes (+2,039 B, +1.75%, about 510 tokens at 4 B/token).
- **`docs/failure-patterns.md` and the research doc.** Read on demand by pr-prep's failure-pattern grep and by a loop that cites them. +2 lines in the library. The research doc is not on any recurring path.

## Findings

#### Skill text grows about 510 tokens per dev-cycle iteration read

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1101-1117` (also `:134-137` and `:784-787`)
**Move:** Price the deployment environment (cost per read)
**Classification:** Micro (fixed per-read constant) / Cold-to-warm path (once per cycle iteration, not per item)
**Confidence:** High for the size; Low for the net quota effect
**Baseline:** no baseline available, flagged as speculative. Sizes measured: 116,734 B on main, 118,773 B at HEAD (`wc -c`).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
`review by choice:`. Its reason is something the owner's answer to the merge entry can still
change: a real choice of theirs about the finished work (whether it lands at all, or in what
...
can be counted from the records alone.
```

Each dev-cycle iteration's orchestrator reads about 2 KB (about 510 tokens) more skill text, 1.75% of the file. The goal of the text is to stop self-mergeable briefs from becoming merge entries. On 2026-12-14 that cost six entries, five holding no decision. One avoided entry saves one owner read and one held merge, and that saving is in the binding budget (owner attention), not tokens. So the trade is favourable if the text works even once in many iterations. That is a guess from code structure: whether it works is the research doc's watch, which no hermetic test can measure.

**Recommendation:** No change. Price it as accepted. If anyone tracks skill size against context budget, note +1.75% here.

## Cleared (scope checked, no finding)

- **New bats case run time.** Measured with `bats -T` on this machine, 3 runs, at load average 22–25 then 19 on 16 cores (another session's full `build-loop-orchestrator.bats` suite was running at the same time). The new case took 141 / 88 / 64 ms. Across the same runs, the 21 cases matched by the `SKILL.md` filter (the new case and 20 existing text pins) had medians of 95 / 74 / 62 ms. Each run also had one outlier at 10–14 s, from a case in that set that is not the new one. The new case sits at about the neighbour median. With `bl_setup` and bats startup, a filtered run of either the new case or the "reader-tests a high-stakes owner entry" neighbour took about 1.7 s wall time (6 runs in about 10 s, all `ok`). It adds about 0.1 s to a 69-case suite. The 5 scans of a 118 KB file are linear and unnested. Cleared.
- **Step 6 rider: repeated per-iteration work or a held slot.** Checked `skills/dev-cycle/SKILL.md:212-232` (holds-a-slot rule), `:765-788` (In flight / the rider) and `:1055-1062` (step 8's queue count).
  - **No slot held.** A merged brief left in `briefs/` holds no slot. `--check-brief` reads main, where the merged brief already says `done`, and line 224 says a brief holds a slot "unless it is under `closed/` or `--check-brief` prints `done` or `dropped` for it". Step 8's queue counts only "open briefs whose loop step 7 read as absent or working", so a merged one is not counted.
  - **No extra work.** The brief does get one more `--check-brief` call and its `git mv` in the next iteration. But the fact-check's FC17 shows that this was already the effective order before the rider: step 6 runs before step 7, so a same-iteration merge was never moved in that iteration. The rider writes down the existing deferral and does not add a second check. Cleared.
- **`docs/failure-patterns.md` (+2 lines).** It is grepped by keyword in pr-prep. Two lines on a list of about 213 entries cost nothing that can be measured. Cleared.
- **Owner time (the cost the change is meant to save).** The change removes per-day merge entries and adds none. The text tells the cycle to write `Policy: self-merge` when there is no reason. The rider adds no owner-facing step. The research doc names one side effect the change could cause (an ask-before-brief entry citing quota), and it was already in the brief and the watch, so it is not repeated here.

## Endorsements

- `sect` is evaluated once outside the 8-phrase loop, and the loop only does in-memory substring matches. [read: test/scripts/build-loop-orchestrator.bats:24, 366-375]
- A merged-but-unmoved brief holds no slot and is not counted in step 8's queue. [read: skills/dev-cycle/SKILL.md:222-225, 1058-1061]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Skill text +2,039 B (about 510 tokens) per iteration read | Informational | `skills/dev-cycle/SKILL.md:1101-1117` | High (size) / Low (net) |

## Overall Assessment

From a performance view this change has almost no cost. The only executable addition is a cold text-pin case that runs at its neighbours' median (64–141 ms under heavy load). The skill grows 1.75%, a per-read token cost that is small next to the owner reads it is meant to save. The step 6 rider holds no slot and repeats no work: it writes down the deferral the flow already had (FC17). Nothing needs a fix. No profiling is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every cost the diff adds (test run time, and the owner's or a cycle's time and quota that the new skill text causes or saves) is either reported as a finding with verbatim evidence and a severity, or explicitly cleared with the scope that was checked.
- Answered: yes
- Out of scope: whether the text actually reduces by-choice briefs (the research doc's post-release watch; cannot be measured hermetically)
- Escalate: nothing
- Decisions I made: put the high-load timing numbers next to the neighbours' medians from the same runs instead of waiting for a quiet machine; did not stop the other session's bats processes (PIDs 2016373-2016388, another worktree), which were not mine.
