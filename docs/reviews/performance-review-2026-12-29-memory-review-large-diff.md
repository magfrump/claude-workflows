Commit: 7794c8f7

# Performance Review — fix/memory-review-large-diff (full branch, second pass)

**Scope:** `git diff main...HEAD` (`devcontainer-config/cc-isolated.sh`, `test/cc-memory.bats`, docs)
**Date:** 2026-12-29
**Based on:** fact-check results r1 to r3 in `shared-p2c.txt`. The first pass's performance review was read for comparison only; the timings below are my own unless a finding says otherwise.

No performance finding blocks the merge. There are six findings:
- One Medium, which main already has: a wait with no time limit.
- One Low, which main already has: the 1 GB limit per file.
- Four Informational: three from the branch, one on main.

### Data Flow and Hot Paths

`memory_review` runs twice per launcher run: before the session and after it, ahead of `git_exit_scan`. This is a **cold path**, but a person waits on it and the exit scan waits behind it.

N is the number and size of files the session wrote. Nothing limits it. Ordinary memory is a few Markdown files of some kilobytes.

For a changed memory, the branch adds:
- one more full `git diff`
- draining of the shown diff
- in a discard, a `chmod -R` and a move per top-level entry, where main made one rename

**Measurements.** Each cell is the median of 3 runs, on 16 cores under heavy outside load (load average about 22 to 32), so read the ratios and not the absolute times. "Old" is main's launcher with errexit turned off after sourcing, so that it runs to the end. In real use it would have died with 141 on the large cases.

| Case | Old | New | Ratio |
|---|---|---|---|
| Review and discard, 1 MB text file | 0.12 s | 0.20 s | 1.7 |
| Review and discard, 100 MB text file | 5.13 s | 8.37 s | 1.6 |
| Review and discard, 5,000 small new files | 1.67 s | 2.67 s | 1.6 |
| Review and discard, 20,000 small new files | 5.12 s | 8.06 s | 1.6 |
| Discard only, 20,000 files at top level | 0.02 s | 1.11 s | about 55 |
| Discard only, 20,000 files in one subfolder | 0.02 s | 0.16 s | about 8 |
| Discard only, 20,000 kept files plus one new | 1.70 s | 2.29 s | 1.3 |

Every run ended with rc 0. The new launcher printed the "not shown" notice in every review case.

### Findings

#### 1. A FIFO named `.gitattributes` makes the review wait forever

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:903` (the `mgit "$r" add -f -A -- .` line in `memory_review`)
**Move:** Asymptotic behavior (cliff); contention point
**Classification:** Macro (wait with no limit) / Cold path. Raised from Low because it holds up the launch and the exit scan.
**Confidence:** High for the hang. Medium for the Ctrl-C behaviour, which I only read.
**Baseline:** 10 s, the probe's `timeout` limit, reached on both old and new (rc 124). The trace stops at `mgit … add -f -A -- .`
**Origin:** main already has it.
**Legibility-target:** for-orchestrator-synthesis

`find` has already set `odd` to the FIFO when `git add` opens it as an attributes file and blocks. The result is known, but the function stages the tree before acting on it. This confirms r1's Claim 1.

- **After a session:** the exit scan does not run until someone presses Ctrl-C. By reading, that makes `add` fail, which discards the tree and lets the scan follow.
- **Before a session:** there is no INT trap yet, so Ctrl-C ends the launcher and the next launch hangs again.

It takes an odd file name, so an honest session is unlikely to make one. It is still an input for which "the exit scan always follows" is false.

**Recommendation:** Act on `odd` before any git command that reads the tree. This changes what an odd tree prints, because today the diff is shown first. The orchestrator can fix it here or file it. If filed, add it to the research doc's table and its "For the dev cycle" list.

#### 2. A single file over about 1 GB cannot be reviewed

**Severity:** Low
**Location:** `devcontainer-config/cc-isolated.sh:906` (the `--stat` line, the first to fail)
**Move:** Asymptotic behavior (cliff)
**Classification:** Macro (hard size limit) / Cold path
**Confidence:** Medium. I did not re-measure it because of the 1 GB file budget. r2 reports that it reproduces.
**Baseline:** 9.18 s to rc 1 on a 1.1 GB file (first pass's probe, `docs/reviews/performance-review-2026-12-29-memory-review-large-diff.md`)
**Origin:** main already has it. The branch improves it by printing a message.
**Legibility-target:** for-orchestrator-synthesis

The failure comes before the answer is read, so even a discard answer or no terminal refuses every launch until the owner moves the store. The research doc already lists this under "For the dev cycle", so the acknowledgement still holds.

**Recommendation:** None for this branch.

#### 3. The second full diff and the drain make a changed review about 1.6 times slower

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:907-908`
**Move:** Hidden multiplications
**Classification:** Micro (constant factor) / Cold path
**Confidence:** High
**Baseline:** 8.37 s for a 100 MB change (my probe, median of 3); main's function took 5.13 s
**Origin:** the branch introduces it.
**Legibility-target:** for-author

The ratio stayed between 1.6 and 1.7 from 1 MB to 100 MB and from 5,000 to 20,000 files, so the cost is a constant factor and not a new complexity class. At 1 MB it is about 0.08 s, on a loaded machine.

**Recommendation:** Keep it. The drain is needed for correctness, and a single-pass count would only help at sizes a memory folder should not reach.

#### 4. The in-place discard now costs time per file, and is no longer one atomic step

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:888-890`
**Move:** Asymptotic behavior
**Classification:** Macro (one rename became work per entry) / Cold path
**Confidence:** High for the timing. Medium for the interruption effect, which I read and did not test.
**Baseline:** 1.11 s to discard 20,000 top-level files (my probe, median of 3); main took 0.02 s
**Origin:** the branch introduces it, on purpose, so that the mounted folder survives.
**Legibility-target:** for-author

`chmod -R` visits every file. `find … -exec mv -t … {} +` renames each top-level entry, in batches and not with one process per file. The files are renamed inside the store, not copied, so the discard itself needs no extra space for their contents.

For ordinary memory the cost is too small to notice. The longer window does mean that an interrupt or a failure can leave the tree half moved, where main's `mv` was all or nothing. Fact-check r1 Claim 9, r2 Claim 10 and r3 Claim 6 describe what the next review then shows.

**Recommendation:** Keep the design. Use the wording those claims suggest, so that the message covers a half-finished move.

#### 5. Discarded changes stay on disk twice, with no cleanup

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:887-890` and `:903`
**Move:** Memory lifecycle (applied to disk)
**Classification:** Macro (grows with each discard) / Cold path
**Confidence:** High that both copies remain after a discard. Medium for growth over time.
**Baseline:** 80 MB left in the store's git folder after discarding 20,000 tiny files (my probe, the same on old and new)
**Origin:** main already has it. A long change used to stop the launcher after staging. It now reaches the discard, so such changes will add to `discarded/` more often.
**Legibility-target:** for-orchestrator-synthesis

Each discard keeps the tree under `discarded/`, by design. The objects written by `git add` also stay in the git folder. I found no code in the functions reviewed that removes either. A 100 MB text file left 13 MB of objects, because git compresses them. Many tiny files cost more, because each takes a disk block.

**Recommendation:** Nothing for this branch. If the store is ever seen to grow, file a size line or an age limit for `discarded/`.

#### 6. The new tests roughly triple this file's running time

**Severity:** Informational
**Location:** `test/cc-memory.bats` (the two new discard tests, and everything from "A long change, and a review that fails" on)
**Move:** Hidden multiplications
**Classification:** Micro / Cold path (test suite)
**Confidence:** Medium, because the machine was heavily loaded
**Baseline:** 10.9 s for the 8 new tests (`bats --timing`, median of 3 runs); the 13 older ones took 5.1 s in total
**Origin:** the branch introduces it.
**Legibility-target:** for-author

All 21 tests passed in all 3 runs. The totals for the new tests were 10.9 s, 12.0 s and 7.9 s. The first pass measured about 3.3 s for its six new tests on a quieter machine.

Three tests take most of the time:
- "when any step of the review fails": 1.8 to 4.0 s for eight launches
- "a long change: keep, discard and no terminal": 1.9 to 3.8 s
- "whatever the answer": 1.8 to 2.2 s for three launches

Each review or launch has its own `timeout 60`, far above these times, so load is unlikely to make them flaky.

**Recommendation:** Keep them. They still suit the file's `@category fast` tag. Splitting the joined conditions, as r1's Claims 10 and 12 ask, adds no measurable time.

### Endorsements

- The counted diff goes to `wc -c` and the shown one through `head` and `cat >/dev/null`, so the shell holds a number and not the diff text. `[read: devcontainer-config/cc-isolated.sh:907-908]`
- The discard passes entries to `mv` in batches (`-exec … {} +`), not one process per file. `[read: devcontainer-config/cc-isolated.sh:889]`
- Submitted as a claim: an unchanged memory returns at `diff --cached --quiet`, before the `--stat` and both full diffs. `[unverified — submitted as claim]`
- Submitted as a claim: the two full diffs run one after the other, so the branch does not raise peak memory over main. I did not measure memory in this pass. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence | Origin |
|---|---------|----------|----------|------------|--------|
| 1 | FIFO named `.gitattributes` hangs the review | Medium | `cc-isolated.sh:903` | High | main |
| 2 | One file over about 1 GB cannot be reviewed | Low | `cc-isolated.sh:906` | Medium | main |
| 3 | Second diff and drain: about 1.6 times slower | Informational | `cc-isolated.sh:907-908` | High | branch |
| 4 | Discard costs time per file and is not atomic | Informational | `cc-isolated.sh:888-890` | High / Medium | branch |
| 5 | Discarded changes stay on disk twice | Informational | `cc-isolated.sh:887-890`, `:903` | High / Medium | main |
| 6 | New tests add about 8 to 12 s under load | Informational | `test/cc-memory.bats` | Medium | branch |

### Overall Assessment

The branch is sound for a cold path. It adds a constant factor to the review and a cost per file to the discard, and neither is noticeable at ordinary memory sizes. In the probes, 100 MB in one file and 20,000 files both finished with rc 0. The item that matters most is finding 1: it is on main and unlikely by accident, but it is an unlimited wait in front of the exit scan this branch sets out to guarantee. No more profiling is needed before merge.

## Goal-Alignment Note

**Success criterion:** "a critique structured per the performance-reviewer skill, with "Commit: <HEAD short sha>" as the first line."

**Answered:**
- the two full diffs and the pipes
- the in-place discard
- large files up to 100 MB and up to 20,000 files
- resource lifecycle, on disk
- the time the new tests add

**Out of scope:** I did not measure peak memory, files over 100 MB, macOS, slow disks or a live container. Whether a running container sees the emptied folder still needs the owed host check.

**Escalate:** Finding 1. The orchestrator should decide whether to fix it here or file it. Nothing else needs a decision.

**Cleanup:** no probe process is left running, and the generated stores are removed. The worktree is unchanged. Scripts and raw results are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/perf-p2/`: `probe.sh`, `run.sh`, `run2.sh`, `fifo.sh`, `res.txt`, `res2.txt`, `fifo.old.txt` and `fifo.new.txt`.
