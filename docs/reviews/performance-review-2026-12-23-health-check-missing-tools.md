Commit: 3fa1b1bf

# Performance Review — fix/health-check-missing-tools (final confirming pass)

**Scope:** `git diff main...HEAD` at 3fa1b1bf, `docs/reviews/` left out
**Date:** 2026-12-23
**Based on:** Stage 1 merged fact-check summary (k=3) in shared2.md

**Result: no Critical, High, Medium or Low finding. Two Informational findings; neither needs a change before merge.**

### Data Flow and Hot Paths
`check_shellcheck` runs once per health check. It is a cold path: a developer or loop gate that takes minutes.
- **Listing:** two `find` walks per try, at most three tries, with 1 s before tries 2 and 3.
- **N:** 402 linted files in the worktree and 438 in the main checkout. N grows with the repo's shell files.
- **Still-there test:** one builtin `[[ -e ]]` per listed file, so O(N) with no fork.
- **Lint loop:** unchanged.

Measurements were taken on 16 cores at load average 12–22 (other sessions active). Old is main's `find` expression; new is the branch's `_list_shell_files`.

| Checkout | Old listing (3 runs) | New listing (3 runs) | Still-there test |
|---|---|---|---|
| Worktree, 402 files | 35 / 48 / 52 ms | 81 / 118 / 97 ms | 4–6 ms |
| /workspace, 438 files | 3728 / 3772 / 3484 ms | 142 / 143 / 110 ms | 5–12 ms |

The new listing is about 50 ms slower in a small worktree. The likely cause is that the five `-path` tests now run before the cheaper `-type`/`-name` tests (inferred, not isolated). It is about 3.5 s faster in the main checkout, because it no longer walks the skipped directories. The 50 ms is not worth a finding.

### Findings

#### 1. The two retry cases spend about 4 s in real sleeps

**Severity:** Informational
**Location:** `scripts/health-check.sh:534`; `test/scripts/health-check.bats:598` and `:613`
**Evidence:**
```
        (( try == 1 )) || sleep 1
```
```
  [[ "$output" == *"✗ could not list every shell file in three tries, so some were not linted"* ]]
```
```
  [ "$(tr '\n' ' ' < "$BATS_TEST_TMPDIR/find.log")" = "1 0 0 0 0 0 " ]
```
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed cost) / Cold path (slow test tier)
**Confidence:** High
**Baseline:** 2421 ms for the unreadable-directory case (`bats -T`, this review). The race case took 2317 ms.
**Legibility-target:** the maintainer of `health-check.bats`
**On main:** no; the retry and both cases are new.

Each case reaches the third try, so each waits 2 s. The runner uses `--no-parallelize-within-files`, so the waits add up in series, to about 4.7 s for this file. The cost is fixed and does not grow with the repo. The other three new cases took 51–65 ms each. I did not measure the whole file, so I can't say whether it sets the slow tier's total time.

**Recommendation:** Optional. `sleep` is found through PATH, so a do-nothing `sleep` stub in each case's `$bin` would remove the wait without touching the script. Leaving it is also reasonable, since it exercises the shipped default.

#### 2. A run killed during the retry wait leaves its temporary directory behind

**Severity:** Informational
**Location:** `scripts/health-check.sh:524-587`
**Evidence:**
```
    if ! out="$(mktemp -d)"; then
```
```
    rm -rf "$out" || warn "could not remove $out"  # cleanup decides nothing
```
**Move:** Trace the memory lifecycle
**Classification:** Micro / Cold path
**Confidence:** High
**Baseline:** 1 directory left per killed run (SIGTERM probe, this review)
**Legibility-target:** the maintainer of `health-check.sh`
**On main:** yes, the same problem. Main's version killed during its lint also left 1 directory.

The script has no exit trap, so only the two normal `rm -rf` calls clean up. The branch creates the directory before the listing instead of after it. That widens the window by the listing time, plus up to 2 s when it retries. The lint that follows is in the window on both versions. Each leftover is small: file lists and lint output.

**Recommendation:** None for this branch. If a cleanup trap is ever added, it should cover `nr_dir` in check 5 too.

### Endorsements

All are `route: code-fact-check`; what I ran is stated for each.

- The old and new listings are byte-identical, order included, in the worktree (402) and /workspace (438). Ran both and compared with `cmp`. `[unverified — submitted as claim]`
- On its normal exits the listing code leaves no temporary directory. Ran `check_shellcheck` with a private `TMPDIR` for no files, success, and an unreadable directory; 0 entries remained each time. `[unverified — submitted as claim]`
- The retry is rarely needed in practice. Listed repeatedly for 15 s in each checkout: 0 `find` errors in 133 listings of /workspace and 0 in 159 of the worktree. This loop did not run the still-there test, and a short sample can't rule out rare failures. `[unverified — submitted as claim]`
- The two retry cases are stable under load. Ran both 24 times, 8 bats processes at once, at load about 18: 48 of 48 passed, in 2266–2612 ms. They assert call order and counts, not elapsed time. `[unverified — submitted as claim]`
- The added wait is bounded at 2 s per run, since the loop is `for try in 1 2 3` and sleeps only before tries 2 and 3. `[read: scripts/health-check.sh:533-543]`

### Summary Table

| # | Finding | Severity | Location | Confidence | On main |
|---|---------|----------|----------|------------|---------|
| 1 | Retry cases spend about 4 s in real sleeps | Informational | `scripts/health-check.sh:534`, `health-check.bats:598, 613` | High | No |
| 2 | Killed run leaves its temporary directory | Informational | `scripts/health-check.sh:524-587` | High | Yes |

### Overall Assessment
The change is sound on performance. It makes the listing much faster in the main checkout, where the skipped directories are large. The still-there test costs milliseconds, and the retry adds at most 2 s plus two more listings, only when a listing fails. Nothing here is structural, and no further profiling is needed.

### Probe notes
- I ran the cases from a scratch copy with `setup_file` and the lazy run removed. In that copy "gate 6: shellcheck linted the repo's scripts" failed, because it reads the cached output I removed. That is an artifact of the copy, not a branch failure. The other 13 selected cases passed.
- A safety check blocked my first version of the residue probe, which contained `rm -rf tmp/*`. It did not run. I redid the probe with no removals.
- Probe files, including two leftover temporary directories, remain in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-missing-tools/perf2`. No directory there is locked, and no probe process is running. I wrote nothing in any checkout.

### Goal-Alignment Note
- **Success criterion:** a critique in the performance-reviewer skill's structure, returned in the final message.
- **Answered:** yes. It covers the listing, the still-there test, the retry and its wait, the temporary directory's lifecycle, and the new tests' time and flakiness.
- **Out of scope:** the rename-during-walk window and check 11's silent stop (both already in Stage 1), the full health-check and suite times (not run, per the ground rules), and the unchanged lint loop.
- **Escalate:** nothing.
