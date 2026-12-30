Commit: 70bc3ec8

# Performance Review — fix/memory-review-large-diff (pass 3, full branch)

**Scope:** `git diff main...HEAD`: `devcontainer-config/cc-isolated.sh`, `test/cc-memory.bats`, and the branch's docs
**Date:** 2026-12-29
**Based on:** fact-check r1 and r2 of this pass, as quoted in `shared-p3c.txt`; the pass 2 performance review and rubric

**Verdict: no performance finding blocks the merge.** All four planned edits are sound. `-C "$r"` has one small side effect (finding 2).

### Data Flow and Hot Paths

`memory_review` runs twice per launcher run: before the session, and after it ahead of `git_exit_scan`. This is a **cold path**, but a person waits on it and the exit scan waits behind it. N is the number and size of files the session wrote, and nothing limits either. Ordinary memory is a few small Markdown files.

**Measurements.** "Old" is main's launcher with errexit turned off after sourcing, so that it runs to the end. "Planned" is HEAD plus the four edits: `head && cat`, `-C "$r"`, `--work-tree="$dest.new" checkout-index -a`, and `mv -f`. The machine has 16 cores and was at load 28 to 36, so read the ratios, not the seconds. Except in the last row, every timed call answered "discard".

| Case (runs) | Old | HEAD | Planned |
|---|---|---|---|
| 1 MB text (median of 3) | 0.23 s | 0.26 s | 0.29 s |
| 40 MB text (median of 3) | 2.46 s | 3.79 s | 3.95 s |
| 20 MB random bytes (1) | 1.27 s | 2.19 s | 2.33 s |
| 600 MiB sparse file (1) | 7.2 s | 13.5 s | 13.2 s |
| 5,000 new files, top level (median of 3) | 1.87 s | 2.79 s | 2.73 s |
| 5,000 new files, one subfolder (1) | 1.77 s | 2.21 s | 2.34 s |
| 5,000 kept files plus 1 new (median of 3) | 0.81 s | 1.30 s | 0.96 s |
| 1,000 files renamed and edited (1) | 3.44 s | 5.04 s | 5.33 s |
| 5,000 new files plus a symlink (1) | 1.25 s | 0.22 s | 0.20 s |
| 5,000 kept files, unchanged (median of 3) | 0.04 s | 0.04 s | 0.05 s |

- Every run ended with rc 0.
- After each discard, the top-level names in the memory folder matched the kept state, and no `.new` folder was left.
- Peak memory of the largest process on the 600 MiB file was 1,204 MB on old and 1,205 MB on HEAD.

### Findings

#### 1. A refill that fails leaves its partial copy behind, and the message does not name it

**Severity:** Low
**Location:** `devcontainer-config/cc-isolated.sh:890-892`
**Move:** Trace the memory lifecycle (applied to disk)
**Classification:** Macro (grows with each failed attempt) / Cold path
**Confidence:** High
**Baseline:** 3.0 MB left in `….new` per failed attempt (my probe: three kept 3 MB files, and a file-size limit that made `checkout-index` fail)
**Origin:** this branch introduces it. **Blocks the merge:** no.
**Legibility-target:** for-author

The failure branch prints `anything it moved is in $dest` and returns, leaving `$dest.new` in place. Each attempt picks a new timestamped name. Two failed discards therefore left two `.new` folders, and a later successful discard did not remove them.

The realistic trigger is a full disk, where every retry uses up more of what is left. On main, the partial refill was in `tree`, so the next discard moved it aside. No memory is lost: once the limit was gone, the next discard brought back all four kept files.

**Recommendation:** Optional. Add `rm -rf -- "$dest.new"` to the failure branch. It holds only a refill made from HEAD, and it is outside the mounted folder. It fits on the existing line. Otherwise, add it to the research doc's "For the dev cycle" list.

#### 2. The planned `-C "$r"` breaks a relative store path

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:862` (planned edit, not yet in HEAD)
**Move:** Price the deployment environment
**Classification:** Micro / Cold path. This is about correctness, not speed; I report it because the orchestrator asked whether the edits are sound.
**Confidence:** High for the failure. Medium that nobody depends on a relative path.
**Baseline:** no baseline available — flagged as speculative
**Origin:** the planned edit would introduce it. **Blocks the merge:** no.
**Legibility-target:** for-orchestrator-synthesis

With `CC_MEMORY_ROOT=mem`, HEAD completes a review. The planned version stops with `fatal: Invalid path '…/mem/p1/mem'`, because git resolves `--git-dir` after `-C`.

The default path under `$HOME` is absolute, and no file I searched (`devcontainer-config`, `test`, `guides`) sets a relative one. The path is also used as a bind-mount source (`devcontainer.json:83`), which I would expect to need an absolute path anyway. I did not test that.

The edit does fix what it is for. With a FIFO named `.gitattributes` in the launcher's current folder, HEAD hung until my 5 s timeout (rc 124), and the planned version finished with rc 0.

**Recommendation:** Make the edit. No guard is needed unless relative paths are meant to be supported.

#### 3. A changed memory takes about 1.1 to 1.9 times as long to review and discard

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:910-911`
**Move:** Count the hidden multiplications
**Classification:** Micro (constant factor) / Cold path
**Confidence:** High
**Baseline:** 3.79 s for a 40 MB text change (my probe, median of 3); main's function took 2.46 s
**Origin:** this branch introduces it. **Blocks the merge:** no.
**Legibility-target:** for-author

The cost is one more full diff, plus reading the shown diff to its end. The ratio did not grow steadily with size or file count, so this is a constant factor. Git's rename matching now runs once more too: 1,000 renamed and edited files took 5.04 s, against 3.44 s. At ordinary sizes the difference is a few hundredths of a second. Rubric row C6 still holds.

**Recommendation:** None.

#### 4. A single file over about 1 GB still cannot be reviewed

**Severity:** Low
**Location:** `devcontainer-config/cc-isolated.sh:910`
**Move:** Check the asymptotic behavior (cliff)
**Classification:** Macro (hard size limit) / Cold path
**Confidence:** High
**Baseline:** 9.0 s to rc 1 on a 1,100 MiB sparse file (my probe, 1 run)
**Origin:** main already has it. The branch improves it: `main` now prints a message and the exit scan follows. **Blocks the merge:** no.
**Legibility-target:** for-orchestrator-synthesis

Git prints `fatal: unable to generate diff for M.md`. In my run the `--stat` list was printed first and the counting diff failed. The pass 2 performance review named the `--stat` line as the first to fail, which is not what I saw. The review ends before it reads an answer, so a discard answer does not help, and every launch is refused until the owner moves the store. Rubric row C5 still holds.

**Recommendation:** None for this branch. It is already filed.

#### 5. A discard costs time per entry and is not one atomic step; kept copies are never cleaned up

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:887-894`
**Move:** Check the asymptotic behavior; trace the memory lifecycle
**Classification:** Macro (one rename became work per entry) / Cold path
**Confidence:** High for the timing. Medium for the interruption effect, which I read and did not test.
**Baseline:** 1.30 s to review and discard 5,000 kept files plus one new one (my probe, median of 3); main took 0.81 s
**Origin:** the per-entry work is this branch's, on purpose. The lack of cleanup is on main already. **Blocks the merge:** no.
**Legibility-target:** for-author

Refilling beside the folder adds a second batch of moves. The number of file writes is the same as main's, because main also rewrote every kept file from HEAD. Both moves go through `find … -exec mv … {} +`, so `mv` runs once per batch, not once per file. An interrupt between the moves leaves the folder empty or half filled, and the next review then shows kept memory as deleted. Rubric row C11 still holds.

**Recommendation:** None.

#### 6. The nine new tests add about 6 seconds to this file

**Severity:** Informational
**Location:** `test/cc-memory.bats`
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path (test suite)
**Confidence:** Medium, because the machine was busy
**Baseline:** 6.4 s for the nine new tests (`bats --timing`, median of 3 runs); the 13 older ones took 2.7 s
**Origin:** this branch introduces it. **Blocks the merge:** no.
**Legibility-target:** for-author

All 22 tests passed in all three runs. The slowest is "a long change: keep, discard and no terminal" at 1.4 to 2.6 s. Next are "when any step of the review fails" (1.3 to 1.5 s) and "whatever the answer" (0.9 to 1.0 s). The limits of 20 s and 60 s are far above these times, so load is unlikely to make them flaky. Rubric row C6 says the tests add "about 2 s"; that is now too low.

**Recommendation:** Keep the tests. Correct the figure in C6 when the rubric is updated.

### Planned edits

**Legibility-target:** for-orchestrator-synthesis

The whole test file passes with all four edits applied (22 of 22, one run), and their timings are close to HEAD's.

- **`head -c "$max" && cat >/dev/null`:** sound. When `head` succeeds, `cat` still drains the pipe. When `head` fails, the group is non-zero and `|| return 1` acts on it.
- **`-C "$r"`:** sound for absolute paths; see finding 2.
- **`--work-tree="$dest.new" checkout-index -a`:** sound. The later `--work-tree` overrides the one in `mgit`, and the refill was complete in every probe.
- **`mv -f` for the move back in:** no cost. I did not test the read-only case it is meant for.

### Endorsements

- The counting diff goes to `wc -c` and the shown one through `head` and `cat >/dev/null`, so the shell holds a number and not the diff text. `[read: devcontainer-config/cc-isolated.sh:910-911]`
- A tree with a symlink or special file goes to the discard before `git add` and the diffs. `[read: devcontainer-config/cc-isolated.sh:904-906]`
- Submitted as a claim: the branch does not raise peak memory over main, because the two full diffs run one after the other. My one probe, on a 600 MiB file, agrees. `[unverified — submitted as claim]`
- Submitted as a claim: an unchanged memory costs the same as on main. My probe with 5,000 kept files took 0.04 s on both. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence | Origin | Blocks |
|---|---|---|---|---|---|---|
| 1 | Failed refill leaves `$dest.new` behind | Low | `cc-isolated.sh:890-892` | High | branch | no |
| 4 | A file over about 1 GB cannot be reviewed | Low | `cc-isolated.sh:910` | High | main | no |
| 2 | `-C "$r"` breaks a relative store path | Informational | `cc-isolated.sh:862` | High | planned edit | no |
| 3 | Review takes about 1.1 to 1.9 times as long | Informational | `cc-isolated.sh:910-911` | High | branch | no |
| 5 | Discard costs time per entry; no cleanup | Informational | `cc-isolated.sh:887-894` | High / Medium | branch / main | no |
| 6 | New tests add about 6 s | Informational | `test/cc-memory.bats` | Medium | branch | no |

### Overall Assessment

The performance posture is good for a cold path that a person waits on. The branch pays a constant factor for a correct pipe and an exact notice. It made trees with special files faster to handle, because they now skip staging and both diffs. No structural problem showed up. The one new item worth a small edit is finding 1, and it can also be filed. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the performance-reviewer skill, with "Commit: <HEAD short sha>" as the first line."
- **Answered:** the two full diffs, the pipes, the discard and its refill, very large files, very many files, resource lifecycle, added test time, and the four planned edits. Rubric rows C5, C6 and C11 still hold, apart from C6's test-time figure.
- **Out of scope:** security of the discard, wording of the docs, and behaviour in a real container. I did not test Ctrl-C during a discard or a disk that is really full; a file-size limit stood in for the latter. All probe processes have ended, and the worktree is unchanged.
- **Escalate:** nothing blocks. The orchestrator should decide whether to add the `rm -rf -- "$dest.new"` cleanup (finding 1) together with the planned edits.
