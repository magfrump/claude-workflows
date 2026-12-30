Commit: 956dae67

# Performance Review — fix/spend-figures-one-meaning (final confirming pass)

**Scope:** `git diff main...HEAD`; all of `scripts/loop-spend.py`, old and new; the step 7 search in `skills/dev-cycle/SKILL.md`
**Date:** 2026-12-29
**Based on:** fact-check summary at 956dae67 (replicates 1 and 2)

## Data Flow and Hot Paths

Cold path: a command-line script that runs once or twice per ended build, a few times a day. It now reads the `.meta.json` of every session's agents to find the folders that hold the build, then the build's own logs and those folders' compaction records.

Real sizes today:
- 2,215 `.meta.json` files and 2,199 agents in 47 folders.
- No agent tree spans more than 2 folders.
- 19 compaction records, 1.3 MB in all.

Median wall time of 5 runs each. The machine was busy (load about 15 on 16 cores), so small differences are noisy.

| Case | Old | New |
|---|---|---|
| Large, one folder (59 agents, 78 MB of logs) | 0.599 s | 0.820 s (minimums 0.539 / 0.651); same first line of output |
| Two folders (21 agents, 38 MB counting both copies) | 0.059 s, but only printed `? 2 logs` | 0.631 s, gives a figure |
| Unknown agent (lookup only) | 0.062 s | 0.200 s |

- Peak memory over all these runs was 14 MB.
- The step 7 search took 0.03 s over 3.0 MB of cycle records.
- The lookup is the one cost that grows with all kept sessions and not with the build. It is the `.meta.json` read already accepted in the override log. It measured about 0.14 s here against the logged 0.06 s, on a loaded machine. I do not raise it again.

## Findings

#### Each newly found folder makes the script re-read every folder found so far

**Severity:** Informational
**Location:** `scripts/loop-spend.py:251-253` (`find_tree`)
**Evidence:**
```
    while more := set().union(*(logged[ident] for ident in tree)) - set(folders):
        folders = sorted(more.union(folders))
        metas, children = read_metas(folders)
```
**Move:** Count the hidden multiplications
**Classification:** Macro (quadratic in chained folders) / Cold path (a few runs a day)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** 1.108 s median wall time for a made-up chain of 20 folders, about 200 agents each (my benchmark, 3 runs, this machine)

`read_metas` runs again over the whole folder list on each pass. If each folder reveals only one more, the work grows with the square of the chain length. The made-up chains took 0.205 s for 5 folders, 0.379 s for 10 and 1.108 s for 20. The largest real case is 2 folders, so this has no practical effect today.

**Recommendation:** No change. Reading only the new folders would add state to a function whose cross-folder checks are easier to trust when they run over the full set.

## Endorsements

- A real build that sits in one folder is read once per log file, so the time added for it over the old script is the folder lookup and small per-row work. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Folders re-read on each discovery pass | Informational | `scripts/loop-spend.py:251-253` | High |

## Overall Assessment

Nothing here should hold the change on performance grounds. The largest real build takes under a second, and a two-folder build takes about 0.6 s. The only growth beyond the build's own folders is the accepted `.meta.json` lookup. No further profiling is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a critique structured per the performance-reviewer skill, each finding with severity, location, verbatim evidence, confidence and a Legibility-target tag.
- Answered: yes — old and new timed on a large one-folder agent and a two-folder agent, and growth beyond the build's own logs checked
- Out of scope: the three performance points already decided in the override log (80-line cap, `.meta.json` read, search output size)
- Escalate: nothing
