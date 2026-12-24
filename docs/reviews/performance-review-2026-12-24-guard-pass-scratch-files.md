Commit: 3dd981f9

# Performance Review — feat/guard-pass-scratch-files

**Scope:** `git diff main...HEAD` (hook code and its new test file)
**Date:** 2026-12-24
**Based on:** shared4.md, three fact-check runs. They left the timing claim (run 1, claim 30) unverifiable.

### Data Flow and Hot Paths

The hook is a fresh Python process on every Write, Edit, MultiEdit and Bash call, so this is a hot path at agent pace. The new check runs only when a file-tool path is already SOFT. Bash and non-soft writes pay only for compiling a longer script, because Python does not cache the byte code of a script it runs directly.

**Measured cost.** Method: child CPU time (user + sys), old and new interleaved with alternating order, one hook process at a time, 60 pairs per case, Python 3.11.2. The machine was busy (load about 30 to 47 on 16 cores), so differences under about 2 ms in the whole-hook rows are noise.

| Path | main, median ms | branch, median ms | Paired difference, median [quartiles] |
|---|---|---|---|
| Not soft (Write) | 53.10 | 53.78 | +1.17 [-4.53, +4.16] |
| Bash, plain | 52.63 | 52.93 | -0.11 [-3.56, +4.60] |
| Bash that asks | 52.72 | 52.51 | +0.26 [-3.43, +4.73] |
| Soft, own scratchpad, marked session | 51.69 | 61.23 | +9.39 [+4.57, +13.36] |
| Soft, own job `tmp`, marked | 53.25 | 58.89 | +4.84 [+1.32, +10.48] |
| Soft, outside scratch, marked | 51.61 | 61.16 | +8.14 [+3.55, +13.88] |
| Soft, outside scratch, unmarked | 52.33 | 60.32 | +6.25 [+2.44, +11.45] |

Parts, measured separately:
- **Compiling the script** (80 runs): median 4.73 → 5.69 ms, minimum 3.29 → 4.13 ms. That is about **+0.8 to 1.0 ms on every call**, the only added cost for Bash and non-soft writes.
- **`import hashlib`** (60 runs, on top of the hook's other imports): **+5.3 ms**, most of the soft-path cost.

**Unbounded work: none found.** The one cost that grows is path depth (finding 2). It peaks near the system's path-length limit.

### Findings

#### 1. Every soft write pays for the scratch check, even in a session that would not ask

**Severity:** Low
**Location:** `hooks/guard-trusted-writes.py:881` (cost at `:637`)
**Move:** Work in the wrong place
**Classification:** Micro / Hot path (once per soft file-tool call, not per item)
**Confidence:** High
**Baseline:** 52.33 ms median CPU per hook call on main (soft, outside scratch, unmarked; 60 interleaved pairs, this review)
**Legibility-target:** for-author
**Evidence:**
```
        if tier == "soft" and not _in_own_scratch(fp, data):
            soft_gate(sid, f"this write targets a trusted-policy file ({name})",
```
```
        import hashlib                    # here, not above: only a SOFT write needs it
```
The check runs before `soft_gate` reads the web marker. A session that never fetched a page therefore spends about 6 ms more on each soft write, for an answer that is "no opinion" either way. This does not grow with data, and it is small beside a 50 ms process start and a model turn. Putting the import inside the function is right: it keeps the 5.3 ms off the Bash and non-soft paths.

**Recommendation:** No change needed before merge. If the file is edited again, running the scratch check only once the session is known to be marked or unreadable would remove the cost from unmarked sessions. I would not swap `hashlib` for the private `_sha256` module (no measurable import cost), because a private name can vanish in a Python release.

#### 2. The `.git` search costs more on very deep paths, with a ceiling

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:650-664`, called twice at `:688-689`
**Move:** Asymptotic behaviour; size of N
**Classification:** Macro in form (one `lstat` per folder level, each on a path as long as the level) / Hot path, held at Informational because N is capped and tiny in practice
**Confidence:** High
**Baseline:** 79.43 ms median CPU on main for a scratch path 1,900 folders deep (60 interleaved pairs, this review)
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
    for d in path.parents:
        try:
            if not stat.S_ISDIR(os.lstat(d / ".git").st_mode):
```

| Folders below scratch | main ms | branch ms | Runs |
|---|---|---|---|
| 100 | 55.48 | 64.42 | 60 |
| 250 | 57.6 | 76.8 | 7 |
| 1,000 | 63.1 | 139.7 | 7 |
| 1,900 | 79.43 | 266.20 | 60 |
| 5,000 | 129.7 | 153.0 | 7 |
| 10,000 | 295.6 | 372.2 | 7 |

The extra cost falls away past the path-length limit: the earlier `lstat(real)` then fails and the function returns before the search. What still grows at 5,000 and 10,000 is mostly path resolution that main already does. These folders did not exist on disk. The 250, 1,000, 5,000 and 10,000 rows used an unmarked session. At 100 levels the cost cannot be told apart from an ordinary scratch write.

**Recommendation:** None. The worst case measured is about 0.2 s, at a depth no real tree reaches.

#### 3. The new test file takes 17 to 31 s, about a third of it in two cases

**Severity:** Informational
**Location:** `test/hooks/guard-scratch-pass.bats:567-582` in shared4.md's numbering (the first and third cases)
**Move:** Hidden multiplication
**Classification:** Micro / Cold path (test suite)
**Confidence:** High for the times, which depend on machine load
**Baseline:** 110.0 s wall and 91.4 s CPU for the existing `guard-trusted-writes.bats` (127 cases, one run, this review)
**Legibility-target:** for-author
**Evidence:**
```
  for n in setup.sh a/b.py "${SOFT_NAMES[@]}"; do expect_all '0 none' "$JOBTMP/$n"; done
```
Two timed runs took 31.0 s and 27.3 s wall, and 26.0 s and 27.8 s CPU. The per-case times of a third run add up to about 17 s. The whole tool-and-caller grid (6 hook runs per path) costs 3.6 s in the job-`tmp` case and 2.4 s in the scratchpad case. No other case exceeded 2.3 s. The file is marked `@category fast`; I found no stated time limit for that category.

**Recommendation:** None required. If suite time matters later, run the grid on one name per folder and a plain Write on the others.

### Endorsements

- The new functions are reached only from the file-tool branch, after `main` has returned for Bash. `[read: hooks/guard-trusted-writes.py, main() to end]`
- The `.git` search reads no file contents; it only calls `lstat`. `[read: hooks/guard-trusted-writes.py:650-664]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Soft writes pay for the check even in unmarked sessions | Low | `hooks/guard-trusted-writes.py:881` | High |
| 2 | `.git` search grows with depth, capped | Informational | `hooks/guard-trusted-writes.py:650` | High |
| 3 | New test file takes 17 to 31 s | Informational | `test/hooks/guard-scratch-pass.bats` | High |

### Overall Assessment

Nothing here should hold the merge. The change adds about 1 ms to Bash and non-soft calls, and roughly 5 to 9 ms to soft file writes, on a hook that already costs about 52 ms. The figures come from a loaded machine: the direction and rough size of the soft-path cost are clear, but not the exact milliseconds. An idle-machine run would sharpen them and would not change the verdict.

I changed nothing in the repository, and my probes have ended. The scripts are `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/perf2/bench.py` and `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/perf2/parts.py`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the performance-reviewer format, returned as the final message, that states the measured cost the change adds to a hook call on each path (soft, not soft, Bash) and any unbounded work.
- Answered: yes, all three paths measured and no unbounded work found
- Out of scope: whether the guard's decisions are right
- Escalate: nothing
