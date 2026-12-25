Commit: 2299e1f5

# Performance Review — feat/guard-refuse-by-mode (pass 2, final confirming pass)

**Scope:** `git diff main...HEAD` on the full branch (the guard hook, its tests, the guides)
**Date:** 2026-12-24
**Based on:** Stage 1 fact-check reports `hold/r1.md` and `hold/r2.md` of this commit; pass 1's `docs/reviews/performance-review-2026-12-24-guard-refuse-by-mode.md`, opened after I had read the guard code

**Result:** no findings. Pass 1's one item (the test grid) is fixed correctly and lost no cover of the rule as written.

### Data Flow and Hot Paths

The guard starts as a new Python process before every Bash, Edit, Write and MultiEdit call and blocks it, so it is a hot path. Each run handles one JSON payload.

| Path | What the branch adds |
|---|---|
| Every call that parses | one dictionary read (`hooks/guard-trusted-writes.py:854`) and the compile of 3,925 more source characters |
| Hard Bash refusal | one membership test on a five-name tuple and one short string (`:873-875`) |
| Soft write, marked or unreadable session | the same membership test (`:368`) |
| Refused soft write | text formatting, then exit (`:370-391`) |

The guard diff adds no import, file read, regex, loop or subprocess. Nothing added grows with the command, the path or the session's length. `_clean(mode, 40)` walks the whole mode string before cutting it, but Claude Code sets that string, it is short, and this happens only on the refusal path.

**Measurement.** A script run by path is compiled on every start, so compiling is the only added cost every call pays that is worth measuring. I compiled each source 300 times in shuffled order, with the old source twice as a control, and read process CPU time. Load average was about 47.

| Source | Characters | Min ms | 10th percentile ms | Median ms |
|---|---|---|---|---|
| old | 52,767 | 4.348 | 5.125 | 5.659 |
| old (control) | 52,767 | 4.698 | 5.152 | 5.619 |
| new | 56,692 | 4.609 | 5.404 | 5.918 |

- **Added cost:** about 0.26 to 0.30 ms per call at the median. The two old medians differ by 0.04 ms.
- **In proportion:** about 0.4% to 0.5% of pass 1's 64.4 ms median for a whole guard run. It agrees with pass 1's estimate of about 0.3 ms.
- **Limit:** this measures the compile step alone. I did not repeat pass 1's whole-process comparison. The commits since then changed only refusal text, branch order on the refusal path, and comments, so its result still applies.

This is too small to file. Most of the added text is comments and refusal wording that serve the reader.

### Findings

No findings.

**Check of pass 1's item (test grid, Informational).** The fix at `test/hooks/guard-ask-modes.bats:88-114` is right.

- **Cost:** by my count from the loops, tests 1 to 3 now start the guard 21, 15 and 8 times (44), against 55, 50 and 15 (120) before. By pass 1's count of about 216, the whole file drops to about 140. I counted these and did not time the file again.
- **Cover kept:** every mode still meets one file and one command. Every soft file and command still meets one asking mode and one refusing mode.
- **Why that is enough:** the decision is `can_ask = mode in ASK_MODES` (`hooks/guard-trusted-writes.py:368`; `soft_gate` read whole, `:359-400`), which does not read the file or the command.
- **What was given up:** the full grid would also have caught a later rule that depends on both the mode and the folder. Pass 1 named that trade as acceptable, and the guard has no such rule.
- **MultiEdit in an asking mode:** r2 Claim 19 notes this file does not send it. The old grid did not send it either, so the trim did not lose it, and `guard-subagent-deny.bats` covers it.

### Endorsements (evidence-gated)

- The mode adds one dictionary read to each call that parses, and is otherwise used only in the hard-Bash refusal and in `soft_gate`. `[read: hooks/guard-trusted-writes.py:832-947, :359-400]`
- `soft_gate` returns for an unmarked session before it tests the mode or formats refusal text. `[read: hooks/guard-trusted-writes.py:308-326, :365-368]`
- A refused soft write exits through `emit` before the ask that calls `fetch_summary`, so it skips that function's read of up to 64 KB of the fetch log. `[read: hooks/guard-trusted-writes.py:247-252, :273-306, :369-400]`
- Answers in the five listed modes are byte-identical to the old guard on the payloads tried, so the ask path gained no output. `[fact-check: r2 claim 18 — Verified]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

### Overall Assessment

The change adds a fixed cost of about 0.3 ms to a process that takes about 64 ms, and that cost does not grow with input. Nothing needs fixing or profiling before landing. If hook start-up time ever becomes a concern, the target is what every run already did before this branch.

**Legibility-target:** for-orchestrator-synthesis (whole report; there are no findings to tag one by one)

## Goal-Alignment Note

**Success criterion:** a review structured per the performance-reviewer skill, returned in full in the final message, for the goal of landing a small, correct change to the write guard.

**Answered:**
- What the branch adds on each path of the guard, from reading `soft_gate`, `main` and the functions they call on the soft path.
- The added per-call compile cost, measured with a control.
- Whether pass 1's fix is right and kept its cover: yes.

**Out of scope:** correctness, security and wording. I did not run any test file (r1 and r2 both report all 11 new cases passing), repeat the whole-process benchmark, or measure on a quiet machine.

**Escalate:** nothing. I changed nothing in the worktree, and none of my processes is still running.
