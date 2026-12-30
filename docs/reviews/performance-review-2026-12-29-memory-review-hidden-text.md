Commit: c0ea35f5

# Performance Review: fix/memory-review-hidden-text, pass 3

**Scope:** `git diff main...HEAD` (performance: `devcontainer-config/cc-isolated.sh:856-934`)
**Date:** 2026-12-29
**Based on:** fcsum3.md (fact-check, pass 3)

**Result: nothing at Critical, High or Medium. Two Low, two Informational. None needs to block the merge.** I found no memory tree that holds the review or the exit scan without end.

### Data Flow and Hot Paths

The review runs twice per launch: before Claude starts, and at exit before `git_exit_scan`. It is a cold path, but the owner and the exit scan wait for it. N is what the session left in the tree. After the size check it is at most 500,000 bytes and 5,000 entries. Before that check, two `find` walks and (on refusal) the discard run over an unbounded N.

Measurements come from real `memory_prepare` / `memory_review` runs of both launchers, with a timer around each `mgit` step. git was 2.39.5 on 16 cores. Other reviews were running (load 4 to 18), so timings are upper-side and single-shot unless a run count is given.

### Findings

#### 1. The size check walks the whole tree after it already knows the answer

**Severity:** Low
**Location:** `devcontainer-config/cc-isolated.sh:906`
**Move:** Size of N; asymptotic behavior
**Classification:** Macro (linear in an unbounded N) / Cold path that the exit scan waits for
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 3,374 ms for the size check on 300,000 folders (scratch benchmark, this review)
**On main too:** No, main has no size check. Main then runs `git add` and the diffs on such a tree, which costs more (finding 2).

Evidence: `awk -v limit="$limit" -v most="$most" '{ s += $1 } END { exit (s > limit || NR > most) }'`. The verdict is known at entry 5,001, but `awk` decides only in `END`.

| Tree | Shape check (line 904) | Size check as is | Size check that stops at the limit |
|---|---|---|---|
| 300,000 empty files, top level | 364 ms | 958 ms | 100 ms |
| 300,000 folders | 3,742 ms | 3,374 ms | 165 ms |
| 100,000 locked folders | 995 ms | 1,379 ms | 178 ms |

This is linear and happens once per such tree, because the discard moves it aside. Making the tree took far longer than checking it (58 s for the 300,000 folders). The shape check walks everything too, so the fix removes about half of the walking, not all of it.

**Recommendation:** Same line, no growth: `'{ s += $1 } s > limit || NR > most { exit 1 }'`. `find` then ends on a closed pipe, and `pipefail` still gives a refusal. I timed this form only on trees that are refused. Run the "exactly at both limits" and "`awk` missing" tests if you take it. Leaving it as is would also be reasonable.

#### 2. The discard moves top-level entries one by one, with no bound on their number

**Severity:** Low
**Location:** `devcontainer-config/cc-isolated.sh:890`
**Move:** Hidden multiplication
**Classification:** Macro (linear) / Cold path that the exit scan waits for
**Confidence:** High for the measurements, Medium for the extrapolation
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** 10,889 ms for a whole refused review of 300,000 top-level empty files (scratch benchmark, this review)
**On main too:** Yes, and slower: 100,000 such files took 10,851 ms on main and 2,707 ms on this branch.

Evidence: `find "$r/tree" -mindepth 1 -maxdepth 1 -exec mv -t "$dest" -- {} +`. Moving the 100,000 files again on their own took 2,424 ms, so `mv` is nearly all of the cost. It is one rename per top-level entry. A tree with everything under one folder needs one rename: 300,000 folders under one parent took 6,585 ms in all, mostly the two walks. By proportion, a million top-level files would take about 36 s. That happens once, and the next review starts clean.

100,000 locked folders took 11,030 ms in all on this branch. I did not time that case on main.

**Recommendation:** None needed. The mounted folder has to stay, so it cannot be renamed whole. If you want it recorded, add one sentence to the research doc: "a refused tree costs time in proportion to its top-level entries, about 10 s for 300,000".

#### 3. An ordinary review costs 7 to 12 ms more

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:856-866, 906-909`
**Move:** Work moved to the wrong place (checked; it did not)
**Classification:** Micro / Cold path
**Confidence:** Medium (a mean of 20 runs each, on a shared machine)
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** 17 ms per unchanged review on main (mean of 20, 35 files of about 57 KB, bash start included)
**On main too:** Not applicable; this is the added cost.

| Case | main | branch |
|---|---|---|
| Nothing changed | 17 ms | 24 ms |
| Small change, kept | 34 ms | 46 ms |
| `memory_prepare` | 10 ms | 11 ms |

The branch adds a `compgen` subshell and a `timeout` process for each git call, one `find` with `awk`, and `write-tree`. Nobody will notice it.

**Recommendation:** None.

#### 4. A kept slow `.gitattributes` costs its time again at each review, and the restore has no limit of its own

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:857, 891`
**Move:** Asymptotic behavior
**Classification:** Macro / Cold path; needs the owner to answer keep to a visibly odd pattern
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** 1,681 ms for `checkout-index` where `git add` took 3,339 ms on the same kept tree (six-fold pattern, three deep files)
**On main too:** Yes, without any limit.

The restore reads only the last kept state, which passed `git add` when it was kept. In the one case measured it took about half as long as `git add`. If that ratio holds, a tree kept just under the limit would cost up to about 30 s at each review, plus about 15 s for a discard. That is slow but bounded.

**Recommendation:** None. Limiting the restore would block launches, as the research doc already says.

### What I tried that did not hold it up

- **A deep file kept earlier, then deleted while the slow `.gitattributes` arrives.** `git add` never matches the deleted path, so its 30 s limit would not help if the diff matched it. On the branch every diff took 2 to 5 ms, with both the six-fold and the nine-fold pattern. On main the six-fold pattern cost 1.9 to 2.5 s for each diff, and the nine-fold one was still running when my 45 s limit ended it. **So comparing two tree objects also closes a hang that main has.** The research doc does not mention this. It is worth a test or a sentence, because a return to `diff --cached` would bring the hang back.
- **Rename detection:** 1,000 files all replaced (about 490 KB) took 2.9 s on both launchers. 2,400 files took 0.7 s on the branch and 0.8 s on main.
- **Very long names:** 4,950 files with paths of about 3.8 KB took 3.3 s on both.
- **4,900 nested folders,** ending in a file or a FIFO: discarded in 1.7 s.
- **Six text shapes near 500,000 bytes:** the slowest, random blank and one-letter lines, took 2.6 to 2.8 s for each diff. Three diffs make about 8 s, in line with the documented 7 s and the fact-check's 6 to 12 s.

### Endorsements (evidence-gated)

- `git add` on the 49-byte pattern ends after about 31 s and becomes a discard, and a paused terminal does not end a diff. `[fact-check: "Verified, executed" list — verified]`
- The slowest text at the limit stays at 6 to 12 s on a loaded machine. `[fact-check: "Verified, executed" list — verified]`
- A diff between two tree objects does not match the patterns of the tree's `.gitattributes`, at least in git 2.39.5. `[unverified — submitted as claim]` (I ran it as described above; the fact-check has no verdict on it.)

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Size check walks the whole tree after the verdict is known | Low | `cc-isolated.sh:906` | High |
| 2 | Discard renames each top-level entry | Low | `cc-isolated.sh:890` | High / Medium |
| 3 | Ordinary review costs 7 to 12 ms more | Informational | `cc-isolated.sh:856-866, 906-909` | Medium |
| 4 | Kept slow pattern costs its time again; restore unlimited | Informational | `cc-isolated.sh:857, 891` | Medium |

### Overall Assessment

The change is in good shape. In the hostile trees I ran on both launchers, the branch was faster than main or about equal. What remains grows linearly, happens once per tree, and needs hundreds of thousands of entries to reach ten seconds. The only fix I would consider is the same-line edit in finding 1, and it is optional.

### Goal-Alignment Note

- **Success criterion restated:** a report in the skill's format, where each finding has a severity, location, measured cost, whether main has it, and a fix without added lines, and which says plainly when a severity is empty.
- **Answered:** yes. The four pass 2 changes were looked at: the `git add` limit (4), counting folders (1), locked folders in batches (2), and the size check that counts everything (1).
- **Out of scope:** writes by a live process between the checks and `git add` (accepted); the full diff made twice (A4, acknowledged).
- **Escalate:** nothing.
- **Decisions I made:** I did not re-run the full 30 s limit, since the fact-check executed it. I stopped at 300,000 entries and extrapolated to a million. I rated findings 1 and 2 Low because the cost is linear and happens once per tree. My test stores are deleted, no process of mine is running, and the worktree is unchanged.
