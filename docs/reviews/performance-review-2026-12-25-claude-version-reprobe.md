Commit: c17bc193

# Performance Review — feat/claude-version-reprobe

**Scope:** `git diff main...HEAD` (script, fake API, driver, hook, bats file)
**Date:** 2026-12-25
**Based on:** the merged three-run fact-check in the shared review block

### Data Flow and Hot Paths
This is a command run by hand, or later by the dev cycle, about once per Claude Code version. Everything in it is a **cold path**. It runs 27 sessions one after another, and each starts `git init`, a fake API, a driver and a real `claude`. N is fixed by `probes.json`: 242 calls, at most 40 in one session. The bats file is the only part that runs often, because it is tagged `fast`.

What I measured on this 16-core machine:

| Measurement | Result |
|---|---|
| One real run, load average about 25–30 | 23.5 s wall, exit 0, `match: 243 probes`; temp folder empty afterwards |
| Slowest and fastest session in that run | 1.52 s (`p9-nohook`, 40 calls) and 0.45 s. The limit is 60 s |
| From the session's result line to its folder being gone, including `reap()` | 0.06–0.16 s per session |
| CPU for the whole run (children waited for) | about 22 s (16.6 user + 5.3 system); processes `reap()` kills may not all be counted |
| One `/proc/[0-9]*/environ` walk, about 35 processes, 150 kB | 0.5–1.4 ms |
| Bats file, normal | 23.2 s wall, 8 of 8 pass |
| Bats file pinned to one core, alone / with 3 / with 7 busy loops on that core | 22 / 63 / 131 s wall, 8 of 8 pass each time |

I did not run the real script under the one-core squeeze, only the bats file.

### Findings

#### The bats file is tagged `fast`, but seven of its eight tests take over a second

**Severity:** Low
**Location:** `test/scripts/claude-version-reprobe.bats:2` (tag) and `:76` (the `--record` run in `setup()`)
**Evidence:**
```
# @category fast
  "$SCRIPT" --record > /dev/null
```
`scripts/run-tests.sh:27` defines the tag: `--fast    Run only fast tests (pure function tests, <1s each)`. The next line gives `--slow` as `integration tests, script execution / file I/O`.
**Move:** Hidden multiplications
**Classification:** Micro (fixed cost per test) / Hot path for the developer loop (runs in every fast suite)
**Confidence:** High on the timings. Medium on whether it matters, since the tag is already used loosely: `cc-mod-check.bats` is also `fast` and has one 2.2 s test, though its other 20 tests are each under 0.7 s.
**Baseline:** 23.2 s wall for the file, measured with `bats --timing` at load average about 30, 2026-12-25
**Legibility-target:** for-author

The tests took 0.9 to 6.2 s each. `setup()` runs the whole script once per test to record expected results, so eight tests pay for eight extra runs. Test 6 bounds that cost: it took 0.93 s in all, including setup. Test 4 also waits out a fixed 5 s limit. In a serial fast suite this adds about 23 s, and 1 to 2 minutes on a starved core.

**Recommendation:** Change the tag to `slow`, a one-word fix that matches the definition. If it should stay `fast`, record once in `setup_file` and copy `expected.tsv` into each test. The stored rows hold `@T@`, not real paths, so one copy should fit every test. That saves at most about 6 s.

#### The header gives no run time or upper bound for a caller to plan with

**Severity:** Informational
**Location:** `scripts/claude-version-reprobe.sh:32-36`; limits at `:186-187`, `:123`, `:126`
**Evidence:**
```
# is found by it and killed by its ID after each session, on a time limit, and on INT, TERM
# or HUP (not on KILL). Needs python3, git and Linux's /proc.
# For the tests: REPROBE_DIR (the folder above), REPROBE_SESSION_LIMIT and REPROBE_TOTAL_LIMIT
```
**Move:** Price the deployment environment
**Classification:** Micro / Cold path
**Confidence:** High on the arithmetic, Medium on the consequence
**Baseline:** 23.5 s wall for one real run at load average about 25–30, 2026-12-25
**Legibility-target:** for-orchestrator-synthesis

A normal run fits easily in a 120 s foreground command. A slow one may not: the total limit is 300 s. A session's limit is also fixed before its `git init` (up to 20 s) and fake API start (up to 15 s). A session starting with 60 s left can therefore end about 35 s past the total, near 335 s plus clean-up. That still meets "about 5 minutes". A caller that uses KILL at a shorter limit leaves the fake API behind, because `fakeapi.py.txt:136` is a bare `serve_forever()`. The header admits the KILL gap but not the time to allow.

**Recommendation:** Add one header line, such as "Takes about 30 seconds, at most about 6 minutes; give it that long". The later dev-cycle change should use a limit of at least 400 s and send TERM first.

#### `reap()` gives up silently after 100 rounds

**Severity:** Informational
**Location:** `scripts/claude-version-reprobe.sh:61-75`
**Evidence:**
```
    for _ in range(100):
...
        if not found:
            return
        time.sleep(0.05)
```
(the quote skips the walk itself; I read the whole function)
**Move:** Trace the memory lifecycle (processes)
**Classification:** Micro / Cold path
**Confidence:** High on the code, Low that it ever happens
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

If a killed process is still visible after about 5 s, for example stuck in disk wait, the function returns as if it had succeeded. The folder is then deleted and the run can still say `match`. The verdict stays right, but the promise of no leftover processes fails without a word. In my real run the whole step ended within 0.16 s, so the margin is large.

**Recommendation:** Optional: print one line when the loop runs out. Not worth a fix round alone.

**Considered and not filed:**
- **The `/proc` walk.** It costs about 1 ms, at least twice per session. Its cost grows with the number of processes on the machine and is far below the cost of starting `claude`.
- **The fake API re-reading the whole message history on each request.** This is quadratic, but N is at most 40.
- **Running sessions in parallel.** It would shorten a 24 s cold job at the price of more code and more load, against S8 (keep it small).
- **The 5 s limit in the hung-session test.** It also covers that test's canary session, but it passed with about one eighth of a core.

### Endorsements (evidence-gated)
- The 50 ms wait for the fake API's port ends when the API exits or after at most 15 s, so it is bounded. `[read: scripts/claude-version-reprobe.sh:126-130]`
- Each session's folder is removed before the next session starts, so disk use follows one session, not 27. `[read: scripts/claude-version-reprobe.sh:213-222]`
- A broken setup should cost one session, not 27, because the canary stops the run when it fails. `[unverified — submitted as claim]`
- The real script should still finish inside its 300 s total on a core shared with seven busy processes, since it needs about 22 s of CPU. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Bats file tagged `fast` takes 23 s | Low | `test/scripts/claude-version-reprobe.bats:2`, `:76` | High |
| 2 | No run time or upper bound in the header | Informational | `scripts/claude-version-reprobe.sh:32-36` | High |
| 3 | `reap()` gives up silently | Informational | `scripts/claude-version-reprobe.sh:61-75` | High (code), Low (likelihood) |

### Overall Assessment
Nothing here blocks the merge on performance grounds. The run is short and its size is fixed. At a load average of 25–30, the slowest session used about 1.5 s of its 60 s. The bats file passed even with roughly one eighth of a core, so I found no load-related flake. The one change worth making is the test tag. No further profiling is needed.

My probes left nothing behind: the busy loops were ended by recorded PID, both temp folders are empty, and no re-probe process was running at the last check. The worktree already held uncommitted files under `docs/reviews/` when I started; I changed nothing in it.

## Goal-Alignment Note
- **Success criterion:** "a markdown report, first line `Commit: c17bc193`, structured per the performance-reviewer skill."
- **Answered:** run time and limits under load, the `/proc` walk, waits and polling, resource lifecycle, and the bats file's cost.
- **Out of scope:** the fact-check's 14 claims (not re-reported), the correctness of verdicts, and the real script under one-core starvation (not run; one real run was allowed).
- **Escalate:** none.
