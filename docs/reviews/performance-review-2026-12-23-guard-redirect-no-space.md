Commit: be3cc29e

# Performance Review: fix/guard-redirect-no-space

**Scope:** `git diff main...HEAD` (3 commits); the only runtime change is `SOFT_FRAG` in `hooks/guard-trusted-writes.py`
**Date:** 2026-12-23
**Based on:** the partial fact-check result in the task (timing claim unconfirmed; `>` about 1.8 times slower)

**Answer to the main question** (for-orchestrator-synthesis): I found no input on which the new alternative costs more than linear time, by reading or by probe. A normal command costs about 0.5 µs more in this pattern, against about 40 ms for the whole hook process. Nothing here blocks the merge.

### Data Flow and Hot Paths

The guard is a PreToolUse hook. It starts a new Python process for every Bash, Edit, Write and MultiEdit call. For Bash, `bash_targets` runs a few regex searches over the command text. `SOFT_FRAG` runs last, and only if a write primitive matched and no HARD rule did. N is the command's length: usually tens to hundreds of characters, a few KiB for heredocs. Path temperature: hot by frequency (every Bash call), with small N.

**Why `>[|&!]*` stays linear** (for-orchestrator-synthesis, Confidence: High)
- An attempt at this alternative must start on a `>`, and the class `[|&!]` does not contain `>`. The run scanned from one `>` therefore ends at or before the next `>`, so runs from different starts never overlap.
- Within one run of length k, the greedy match backs off at most k times. Each step makes a constant-size check for `AGENTS` or `CLAUDE`, and none of the class's characters can start a name. That is O(k) per run and O(N) in total.
- No sibling alternative can start on `>`, and none contains a repeat. Nothing is nested, so no text can be split in two ways.

**Probe** (CPU time, minimum of 7 to 9 runs, Python 3.11.2, machine load about 26, so treat the absolute numbers as rough):

| Input | 32K | 64K | 128K | 256K | main at 128K |
|---|---|---|---|---|---|
| `>` repeated | 3.3 ms | 6.2 | 11.4 | 24.2 | 5.0 |
| `&` repeated | 0.9 | 1.8 | 4.5 | 10.2 | 4.4 |
| `\|` repeated | 1.2 | 2.4 | 5.1 | 9.6 | 4.7 |
| one `>`, then all `&` | 3.9 | 5.0 | 11.0 | 21.2 | 5.0 |
| `>` + 1023 `&`, repeated | 2.7 | 5.3 | 10.9 | 23.0 | 4.7 |
| one `>`, all `&`, then `CLAUDE.m` (near miss) | 2.7 | 5.2 | 9.6 | 20.3 | 4.9 |

I also tried every repeating unit of 1 to 3 characters over the alphabet `>`, `|`, `&`, `!`, `)`, space, `C`, `c`, `.`. A few looked superlinear in that quick pass (up to 7.7 times the time for 4 times the input). I re-timed the six top units from 32K to 512K: each doubling costs about 2 times, so the earlier ratios were noise. The worst was about 53 ms at 512K.

**Cost of a normal command:**

| Measure | main | branch |
|---|---|---|
| `SOFT_FRAG`, 28-character command | 1.65 µs | 2.12 µs |
| `SOFT_FRAG`, 89-character command | 5.28 µs | 5.84 µs |
| whole `bash_targets`, 89 characters | 15.3 µs | 15.1 µs (no measurable change) |
| whole hook process, CPU | 40.8 ms | 42.3 ms (minimum of 10, within noise) |

Compiling the pattern costs about 0.4 ms in both versions.

### Findings

#### 1. The recorded slow-pattern timing is wrong for `&` and `|`, and does not say what was timed

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:98`
**Evidence:** "a slow pattern (128 KiB of `>`, `&` or `|` takes 10 to 14 ms, 5 to 9 before)"
**Move:** Check the asymptotic behavior, not just the constant
**Classification:** Micro (constant factor, documentation only) / Hot path (per Bash call), negligible at real N
**Confidence:** Medium (loaded machine; the ratios are steadier than the absolute values)
**Baseline:** 11.4 ms CPU for `SOFT_FRAG.search` on 128 KiB of `>`, this review's probe
**Legibility-target:** for-author

For the pattern alone, only `>` fits the claim: 5.0 to 11.4 ms. `&` and `|` did not measurably change (4.4 to 4.5 ms and 4.7 to 5.1 ms), as expected, since neither can start the new alternative. Timing the whole of `bash_targets` does not reproduce the sentence either: `>` goes from 12.7 to 20.9 ms. With a write in front, `&` goes from 12.0 to 12.8 ms and `|` from 12.0 to 13.5 ms. The conclusion the line supports, that the pattern is not slow, holds. `measure.py.txt` contains no timing code, so the figure cannot be re-run from the branch.

**Recommendation:** Reword to something like: "the pattern stays linear; 128 KiB of `>` takes about twice as long as before (about 5 to 11 ms), `&` and `|` about the same". Optional; not a merge condition.

#### 2. Existing, not from this branch: `WRITE_PRIMITIVE` is quadratic on repeated `sed`

**Severity:** Informational (out of scope for this merge)
**Location:** `hooks/guard-trusted-writes.py:627`
**Evidence:** `r"|\btee\b|\bsed\b[^\n|;&]*\s-\w*i\w*\b"`
**Move:** Check the asymptotic behavior, not just the constant
**Classification:** Macro (O(n²)) / Hot path. Lowered from the default High because the branch does not touch it and the input needs many `sed` words on one line with no `|`, `;` or `&` between them.
**Confidence:** High for the growth, which was measured; Low that a real command reaches it
**Baseline:** 149.7 ms CPU for `WRITE_PRIMITIVE.search` on 8 KiB of repeated `sed `, this review's probe
**Legibility-target:** for-orchestrator-synthesis

The time was 10.0, 39.3 and 149.7 ms at 2, 4 and 8 KiB, about 4 times per doubling. Every `sed` rescans the rest of the line. By reading only, the `dd` and interpreter alternatives (`[^\n]*`) have the same shape. This pattern runs before `SOFT_FRAG`, so the guard's worst case is set here and not by this change.

**Recommendation:** No action on this branch. If wanted, file it as its own unit; a realistic trigger would be one very long single-line command.

### Endorsements (evidence-gated)

- The new alternative's cost is linear in command length, because runs that start at different `>` characters cannot overlap. Measured from 32 KiB to 256 KiB, and to 512 KiB for six units. (for-orchestrator-synthesis) `[unverified — submitted as claim]`
- `SOFT_FRAG` is compiled once per process at module level, and is searched only after `WRITE_PRIMITIVE` matches and the HARD rules do not. The branch leaves that order as it was. (for-orchestrator-synthesis) `[read: hooks/guard-trusted-writes.py:657-676]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Recorded timing wrong for `&` and `\|`, basis not stated | Informational | `docs/working/research-2026-12-23-guard-redirect-no-space.md:98` | Medium |
| 2 | Existing quadratic `sed` alternative in `WRITE_PRIMITIVE` | Informational, out of scope | `hooks/guard-trusted-writes.py:627` | High (growth) |

### Overall Assessment

The change adds a constant factor of about 2 to one regex on inputs full of `>` or the other newly listed characters (`\`, `{`, `}`, `,`, `)`), and well under a microsecond on ordinary commands. Python start-up dominates the hook's cost. The most useful fix is the wording in finding 1. No further benchmarking is needed for this merge.

## Goal-Alignment Note

- **Success criterion:** a performance report on the branch, structured per the performance-reviewer skill, returned as the final message.
- **Answered:** whether `>[|&!]*`, alone or beside its siblings, can backtrack more than linearly (none found, by argument and probe); what a normal command costs; the disputed timing claim (holds roughly for `>`, not for `&` or `|`).
- **Out of scope:** security coverage of the pattern, the false-stop counts, and the correctness of FP-220 to FP-225. Finding 2 predates the branch.
- **Escalate:** nothing blocks the merge. Whether to file finding 2 as its own unit is the orchestrator's call.

Probe scripts are in `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/perf1/` (`p.py`, `q.py`). None of my processes is still running, and I changed nothing in the worktree.
