Commit: a962abd8

# Performance Review: fix/guard-redirect-no-space (final confirming pass)

**Scope:** `git diff main...HEAD` (5 commits). Runtime change: `SOFT_FRAG` and the longer `SUBAGENT_BASH` in `hooks/guard-trusted-writes.py`. Test change: three tests in `test/hooks/guard-subagent-deny.bats`.
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-guard-redirect-no-space.md` (k=3) and a fresh CPU-time probe on the shipped old and new guard files

**Result** (for-orchestrator-synthesis): nothing blocks the merge. There is one Informational finding, on test cost. On every shape I timed, the new pattern's cost grew linearly. The added cost does not show in the time of the whole hook.

### Data Flow and Hot Paths

The guard is a PreToolUse hook that starts a new Python process per gated call. For Bash, `bash_targets` searches the command text with several regexes. `SOFT_FRAG` runs last, only when a write primitive matched and no hard rule did. N is the command length: usually tens to hundreds of characters, a few KiB for a heredoc. The path is hot by frequency, with small N.

**Why the new alternative is linear** (for-orchestrator-synthesis, Confidence: High)
- `>[|&!]*` can only start on a `>`, and its class does not contain `>`. Runs from different starts therefore cannot overlap.
- Backing off inside a run does a constant-size check per step.
- No sibling alternative starts on `>`, and none holds a repeat.

**Probe: `SOFT_FRAG` alone.** CPU time, minimum of 5, load about 51, so read the ratios and not the absolute values. Growth is for 16 times the input, so 16 is linear.

| Input | new 128K | growth 32K to 512K | new/old at 128K |
|---|---|---|---|
| `>` repeated | 13.0 ms | 16.9 | 2.78 |
| `>&` repeated | 12.2 ms | 14.8 | 2.78 |
| `>\|&!` repeated | 11.5 ms | 18.6 | 2.42 |
| `\`, `{`, `)` or `,` repeated | 10.9 to 11.2 ms | 15.8 to 18.2 | 2.22 to 2.40 |
| one `>`, then all `&` | 11.3 ms | 15.1 | 2.38 |
| same, ending in a near miss of the name | 10.4 ms | 15.3 | 2.27 |
| `&`, `\|` or `!` repeated | 4.7 to 5.0 ms | 16.5 to 16.9 | 0.94 to 1.05 |

Plain letters grew 20.9 times on this run. Their new/old ratio is 0.96 and the new alternative cannot start on them, so I read that as machine noise.

**Probe: normal use**

| Measure | main | branch | ratio |
|---|---|---|---|
| `bash_targets`, 28 characters | 6.0 µs | 5.7 µs | 0.95 |
| `bash_targets`, 89 characters | 14.9 µs | 15.3 µs | 1.03 |
| `bash_targets`, 32 KiB prose heredoc | 4.15 ms | 4.17 ms | 1.00 |
| `bash_targets`, 32 KiB HTML heredoc | 3.95 ms | 4.25 ms | 1.08 |
| whole hook process, CPU, minimum of 25 | 44.1 ms | 43.6 ms | 0.99 |
| whole hook process, CPU, median of 25 | 54.4 ms | 57.8 ms | 1.06 |

The two whole-process figures point opposite ways, so there is no measurable difference. A 4 KiB heredoc gave 0.73, which is also noise: the branch cannot make that search faster.

**Message** (for-orchestrator-synthesis): `SUBAGENT_BASH` grew from 1186 to 1225 characters. It is sent only when a subagent's command is refused, so the cost is negligible.

### Findings

#### 1. The three new tests about double this test file's CPU time

**Severity:** Informational
**Location:** `test/hooks/guard-subagent-deny.bats:135-171`
**Evidence:**
```
  for c in "${UNSPACED[@]}"; do
    expect "0 ask" "$c" tainted
    expect "0 deny" "$c" tainted agent1
    expect "0 none" "$c" clean
    expect "0 none" "$c" clean agent1
  done
```
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed cost per test run) / Cold path (test suite only)
**Confidence:** High for the count; Medium for the share (one run each, on a loaded machine)
**Baseline:** 10.9 s CPU for the three new tests, this review's `bats --filter` run on 2026-12-23
**Legibility-target:** for-author

The tests start the hook 84 times: 17 spellings × 4 calls, 6 × 2 and 2 × 2. Each call also starts `jq` once or twice. The whole file took 21.0 s CPU, so the new tests are about 52% of it. The number of starts grows with spellings × callers × sessions. The first test accounts for 68 of the 84. Half of those are the clean-session calls, which all check one rule: no taint, no opinion.

**Recommendation:** None needed for this merge. If the list grows, run the clean-session pair on one or two spellings, which would save 30 to 32 starts now. Keep the tainted pair for every spelling, since that is what the tests pin.

### Not raised again (for-orchestrator-synthesis)

- **Timing sentence, research doc :98.** Fact-check claim 20 already covers it ("about twice"). My ratio for `>` is 2.78, which agrees with its suggested wording, "two to three times as long".
- **`WRITE_PRIMITIVE` quadratic on some long lines.** Deferred in the override log and not touched here. It runs before `SOFT_FRAG`.

### Endorsements (evidence-gated)

- `SOFT_FRAG` stays linear on one repeated character, and `&` or `|` alone cost about the same as before. (for-orchestrator-synthesis) `[fact-check: claim 20 — Mostly accurate; it confirms these two parts by execution and disputes only the "about twice" figure for `>`]`
- `bash_targets` searches `SOFT_FRAG` only after `WRITE_PRIMITIVE` matched and the hard rules returned nothing. The diff leaves that order as it was. (for-orchestrator-synthesis) `[read: hooks/guard-trusted-writes.py:662-681]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | New tests about double the file's CPU time (84 hook starts) | Informational | `test/hooks/guard-subagent-deny.bats:135-171` | High (count), Medium (share) |

### Overall Assessment

The runtime change is a constant factor of up to about 2.8 on one regex, and only on text packed with the newly listed characters. On ordinary commands Python start-up dominates, and I could not measure a difference. The only real added cost is about 11 s CPU per run of this test file, which is acceptable for a security gate's regression tests. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** a performance report on the branch, structured per the performance-reviewer skill, returned as the final message and not saved to a file.
- **Answered:** whether the new regex can grow worse than linearly (no such input found, by argument and probe); its cost on normal commands and on the whole hook; the cost of the longer message; the cost of the new tests.
- **Out of scope:** what the guard should stop, false-stop counts, and the accuracy of FP-220 to FP-225.
- **Escalate:** nothing.

`shared3.md` did not exist at my first read. I read it whole once it appeared, before any probe. My 14 `bats` tests (3 filtered, then all 11) passed. They ran in the worktree beside your full test run, so they added load to it. I edited nothing there, and no probe of mine is still running. The probe is `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/perf2/p.py`.
