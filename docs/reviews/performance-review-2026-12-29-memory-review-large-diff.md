Commit: 1fe1614a

# Performance Review — fix/memory-review-large-diff

**Scope:** `git diff main...HEAD` (`devcontainer-config/cc-isolated.sh`, `test/cc-memory.bats`, three docs)
**Date:** 2026-12-29
**Based on:** the code fact-check results in `shared2.txt` (this pass)

No finding blocks the merge. There are five findings: one Low and four Informational.

### Data Flow and Hot Paths

`memory_review` runs twice per launcher run: once before the session and once after it. It is a **cold path**, but a person waits on it, and after a session it comes before `git_exit_scan`. An unchanged memory returns at `diff --cached --quiet`, before any of the new work.

For a changed memory, git now produces three diffs: `--stat`, the counted full diff and the shown full diff. The old code produced two, and cut the second one short with SIGPIPE.

N is the size of the memory change. The session in the container writes it, and nothing enforces a bound. Ordinary memory is kilobytes of Markdown.

**Measurements.** I ran `memory_review p1 exit` with no terminal, on git 2.39.5 and 16 cores, with other work on the machine (load average 3 to 5). Each figure is a single run. "Old" is main's launcher with errexit turned off after sourcing, so its time covers the whole function. In real use the old launcher ended at the 141. "Peak RSS" is the largest single process.

| Change | Old wall | New wall | Peak RSS, old / new | New result |
|---|---|---|---|---|
| 1 MB new text | 0.07 s | 0.06 s | 13 / 13 MB | notice, rc 0 |
| 10 MB new text | 0.20 s | 0.43 s | 80 / 80 MB | notice, rc 0 |
| 100 MB new text | 1.92 s | 4.04 s | 714 / 713 MB | notice, rc 0 |
| 500 MB new text | 10.38 s | 19.32 s | 3383 / 3383 MB | notice, rc 0 |
| 50 MB random bytes | 1.26 s | 1.94 s | 100 / 100 MB | notice, rc 0 |
| 5,000 new one-line files | 0.69 s | 0.92 s | 10 / 10 MB | notice, rc 0 |
| 2 MB file, lines shuffled against HEAD | 1.61 s | 2.68 s | 72 / 71 MB | notice, rc 0 |
| 10 MB file, lines shuffled against HEAD | 22.04 s | 28.80 s | 334 / 334 MB | notice, rc 0 |
| 1.1 GB single text file | 9.29 s | 9.18 s | 1186 / 1186 MB | `fatal: unable to generate diff for M.md`, rc 1 |

### Findings

#### 1. A single file over about 1 GB can never be reviewed, so every launch refuses until the owner moves the store

**Severity:** Low
**Location:** `devcontainer-config/cc-isolated.sh:906` (first step to fail), `:1166` (the refusal)
**Move:** Asymptotic behavior (cliff)
**Classification:** Macro (hard size cliff) / Cold path (once before and once after a session)
**Confidence:** High for the failure and rc 1. Medium for the exact threshold: 500 MB passed, 1.1 GB failed, nothing between was tried.
**Baseline:** 9.18 s to reach `rc=1` on a 1.1 GB text file (my probe, table above)
**Legibility-target:** for-orchestrator-synthesis

Git refuses to diff a file this large, so `mgit "$r" diff --cached HEAD --stat --text -- | cat -v || return 1` returns 1.
- **After a session:** the launcher prints its message and the exit scan still follows, as intended.
- **Before a session:** the launch refuses every time, even with `CC_MEMORY_ANSWER=d` or no terminal, because the failure comes before the answer is read.

This is not a regression. Under errexit the old launcher also ended here. The new code at least names the folder to move. "However much Claude's saved memory changed, the launcher finishes its memory review" (the plan's goal) is therefore not literally true at this size.

**Recommendation:** No code change needed in this branch. Qualify the plan's goal, for example "up to git's own diff limit of about 1 GB per file; past it the launch refuses and names the folder". If the owner wants discard to work there too, file it as a follow-up.

#### 2. The second full diff and the draining make very large reviews about 1.3 to 2.2 times slower

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:907-908`
**Move:** Hidden multiplications
**Classification:** Micro (constant factor) / Cold path
**Confidence:** High
**Baseline:** 4.04 s for a 100 MB change, against 1.92 s with the old function run to its end (my probe)
**Legibility-target:** for-author

Total work stays proportional to the old work. The added cost was not measurable at 1 MB and was 0.2 s at 10 MB. It reaches seconds only at sizes a memory folder should not have. The drain is needed for correctness, and the separate count avoids relying on how `head` buffers.

**Recommendation:** Keep it. A single-pass count would save seconds only in the rare case and would cost readability and the line budget.

#### 3. A large rewrite of a kept file is slow with no progress line

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:906-908`
**Move:** Asymptotic behavior
**Classification:** Macro (superlinear line matching in git's diff) / Cold path
**Confidence:** High for the timing. Medium for the cause, which I inferred from the shape and did not profile.
**Baseline:** 28.80 s for a 10 MB file with its lines shuffled, against 22.04 s on the old function (my probe)
**Legibility-target:** for-orchestrator-synthesis

Going from 2 MB to 10 MB (5 times) took the new review from 2.68 s to 28.80 s (about 11 times). Most of this was there before; the branch adds about 7 s at 10 MB. An owner might press Ctrl-C while the screen is still. After a session, the pre-mortem and `main`'s INT trap cover that case. Before a session, no trap is set yet, so Ctrl-C ends the launch.

**Recommendation:** Nothing for this branch. A size check before the diff would be the real fix if this is ever seen in use.

#### 4. Peak memory is about 7 times the size of a new text file

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:906-908`
**Move:** Memory lifecycle
**Classification:** Macro (memory grows with input) / Cold path
**Confidence:** High
**Baseline:** 3383 MB peak RSS for a 500 MB text file, the same on old and new (my probe)
**Legibility-target:** for-orchestrator-synthesis

The memory belongs to git's diff, not to the new shell code. The two full diffs run one after the other, so the branch did not raise the peak at any size measured. On a small host, a file of several hundred MB could get git killed. By reading, that gives a non-zero pipeline status and takes the handled path; I did not test it.

**Recommendation:** None for this branch.

#### 5. The new tests add about 2 seconds, mostly from one test

**Severity:** Informational
**Location:** `test/cc-memory.bats:110-236`
**Move:** Hidden multiplications
**Classification:** Micro / Cold path (test suite)
**Confidence:** Medium (one run)
**Baseline:** 3325 ms for the six new tests, against 1247 ms for the 13 existing ones (`bats --timing`, one run, all 19 passed)
**Legibility-target:** for-author

The slowest is "main: the exit scan follows the review of a long change", at 1495 ms for three launches. "a long change: keep, discard…" takes 720 ms for six reviews. Both fit the file's `@category fast` tag. The missing test from fact-check claims 7 and 13b (a failure of the shown diff alone) should cost little: the existing failing-step test runs six launches in 632 ms, about 105 ms each.

**Recommendation:** Keep the tests as they are. Add the missing row without concern for time.

### Endorsements

- The counted diff goes straight to `wc -c` and the shown diff through `head` and `cat >/dev/null`, so the shell variable holds a number and not the diff text. `[read: devcontainer-config/cc-isolated.sh:907-908]`
- Submitted as a claim: an unchanged memory pays for none of the new diffs, because the function returns at `diff --cached --quiet` first. `[unverified — submitted as claim]`
- Submitted as a claim: the branch does not raise peak memory over main at any size from 1 MB to 1.1 GB. My probe shows this for single processes, not for the sum of a pipeline. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A file over about 1 GB cannot be reviewed; launches refuse until the store is moved | Low | `cc-isolated.sh:906`, `:1166` | High |
| 2 | Second full diff and draining: about 1.3 to 2.2 times slower from 10 MB up | Informational | `cc-isolated.sh:907-908` | High |
| 3 | Large rewrites slow and silent (mostly pre-existing) | Informational | `cc-isolated.sh:906-908` | High / Medium |
| 4 | Peak memory about 7 times a new text file (pre-existing) | Informational | `cc-isolated.sh:906-908` | High |
| 5 | New tests add about 2 s | Informational | `test/cc-memory.bats:110-236` | Medium |

### Overall Assessment

The performance posture is sound for this path. The branch adds a constant factor to a cold step, did not raise peak memory in the probes, and has no visible cost at realistic memory sizes. The very large cases that are slow or fail come from git's own diff and were there before. The one thing worth acting on is wording: the plan's "however much" should mention the roughly 1 GB per-file limit. No further profiling is needed before merge.

## Goal-Alignment Note

**Success criterion:** "a critique structured per the performance-reviewer skill, with "Commit: <HEAD short sha>" on top."

**Answered:** the cost of the second full diff, draining, memory use and time on changes from 1 MB to 1.1 GB, and the running time of the new tests.

**Out of scope:** disk growth from discarded trees and leftover git objects, and the `--stat` output, which the 200,000-byte limit does not cover (about 80 KB for 5,000 files). Both predate the branch. I did not test macOS, slow disks or a live container.

**Escalate:** nothing blocks the merge. For the orchestrator: decide whether finding 1 is a wording fix now or also a follow-up so that discard works past git's limit.

Probe cleanup: all probes have ended and their temporary stores are removed. The probe script and raw results are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/perf-p1/` (`probe.sh`, `big.txt`). I changed nothing in the worktree.
