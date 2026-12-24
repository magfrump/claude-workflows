Commit: 0c8fab13

# Performance Review — feat/guard-pass-scratch-files

**Scope:** `git diff main...HEAD`; only `hooks/guard-trusted-writes.py` runs on a hot path.
**Date:** 2026-12-24
**Based on:** docs/reviews/code-fact-check-report-2026-12-24-guard-pass-scratch-files.md (in the worktree)

No finding needs a fix before merge. Three are Low and one is Informational.

### Data Flow and Hot Paths

The guard is a new `python3` process on every Write, Edit, MultiEdit and Bash call, and Claude Code waits for it. The script is compiled from source each time, because a script run by path has no bytecode cache. The new check, `_in_own_scratch`, runs only for a file-tool path already judged soft. It runs before the web-marker check, so soft writes in unmarked sessions pay for it too.

**Measured cost per hook call** (whole process, main vs branch):
- 40 interleaved rounds per case, medians in ms, at most one hook process at a time, against a fixture home.
- The machine was heavily loaded (load average 55–66 on 16 cores). Wall-clock differences came out between −3 and +32 ms, with some faster on the branch, so they are noise. Use the CPU columns (user + system).
- "Paired" is the median of the per-round differences. CPU differences under about 3 ms are not resolved by this run.

| Path | CPU main | CPU branch | CPU diff (paired) | Wall main → branch | Answer main → branch |
|---|---|---|---|---|---|
| Bash (`git status && ls -la`) | 57.3 | 58.7 | +1.3 (+1.6) | 109 → 112 | none → none |
| File, not soft | 63.0 | 60.8 | −2.2 (−2.7) | 114 → 113 | none → none |
| File, not soft, in scratch | 59.2 | 63.0 | +3.8 (+2.1) | 107 → 121 | none → none |
| Soft, own scratchpad, marked | 56.5 | 64.5 | **+8.0 (+7.0)** | 111 → 117 | ask → none |
| Soft, own job `tmp`, marked | 58.5 | 66.3 | **+7.8 (+7.2)** | 114 → 115 | ask → none |
| Soft, elsewhere, marked | 58.0 | 63.4 | +5.3 (+4.9) | 121 → 120 | ask → ask |
| Soft, elsewhere, unmarked | 60.0 | 63.6 | +3.6 (+4.5) | 126 → 123 | none → none |
| Soft, own scratchpad, unmarked | 58.1 | 66.5 | **+8.4 (+7.0)** | 107 → 140 | none → none |
| Soft, scratchpad, path about 2,000 folders deep, marked | 87.5 | 291.0 | +204 (+205) | 164 → 510 | ask → none |

**Where the time goes:**

| Part | Cost | Paid by |
|---|---|---|
| Compiling the longer source (47,668 → 52,366 bytes) | 5.31 → 6.08 ms CPU, about +0.8 | every call, Bash included |
| `import hashlib` | 4.5 ms CPU (min 3.4) | every soft file write with a usable session id |
| The check itself, file directly in the scratchpad | 0.29 ms, 26 `lstat` calls | every soft file write with an absolute path |
| The check itself, 10 folders deep | 0.7–0.8 ms | same |

**Unbounded work:** I found none on paths the kernel accepts. The one super-linear cost is finding 3.

### Findings

#### 1. The scratch check runs before the marker check, so unmarked sessions pay for an answer they cannot use

**Severity:** Low
**Location:** `hooks/guard-trusted-writes.py:876`
**Move:** Work that moved to the wrong place
**Classification:** Micro / Hot path (hook on every tool call; this branch only for soft file writes)
**Confidence:** High
**Baseline:** 58.1 ms CPU per call on main for a soft scratchpad write in an unmarked session (`bench.py`, 40 rounds, 2026-12-24)
**Legibility-target:** for-author
**Evidence:**
```
        if tier == "soft" and not _in_own_scratch(fp, data):
            soft_gate(sid, f"this write targets a trusted-policy file ({name})",
```
With no marker, `soft_gate` returns without an opinion whatever the scratch check says. The call still pays about 4–8 ms CPU for the hash import and the folder walk. The marker check is a single `os.stat`, measured at 0.011 ms. The cost is fixed per call and small next to a 57–63 ms hook.

**Recommendation:** Optional. Read the taint state first and run the scratch check only when the gate would ask. Keep the check outside the Bash route, and keep an unreadable marker passing or asking exactly as it does now.

#### 2. `import hashlib` is most of the added cost on a soft write

**Severity:** Low
**Location:** `hooks/guard-trusted-writes.py:634`
**Move:** Hidden multiplications (a per-process import repeated on every call)
**Classification:** Micro / Hot path (soft file writes only)
**Confidence:** High
**Baseline:** 4.5 ms CPU median for `import hashlib` after the guard's other imports (`extra.py`, 60 fresh processes, 2026-12-24)
**Legibility-target:** for-author
**Evidence:**
```
        import hashlib                    # here, not above: only a SOFT write needs it
```
None of the guard's other imports loads it already. The deferred import is the right place for it: at the top of the file, every Bash call would pay the 4.5 ms. It also runs for soft paths nowhere near a scratch folder, because `_scratch_roots` builds every root before any prefix is compared.

**Recommendation:** None needed. Finding 1's reordering would remove it from unmarked sessions. `_sha256` imports in 0.12 ms, but it is a private module, so I do not recommend it.

#### 3. The folder walk grows faster than linearly with path depth

**Severity:** Low
**Location:** `hooks/guard-trusted-writes.py:651-659`, called twice at `:684-685`; `root in written.parents` at `:683`
**Move:** Asymptotic behaviour; size of N
**Classification:** Macro in shape, but N is capped by the kernel's path limit on real paths / Hot path. Lowered from the matrix's High because realistic depth is about 1–15 folders.
**Confidence:** High
**Baseline:** 87.5 ms CPU per call on main for a path about 2,000 folders deep (`bench.py`, 40 rounds, 2026-12-24)
**Legibility-target:** for-author
**Evidence:**
```
    for d in path.parents:
        try:
            if not stat.S_ISDIR(os.lstat(d / ".git").st_mode):
                return True
```
Each level builds a path and does an `lstat` that the kernel resolves from the top. The walk runs once for the written path and once for the resolved one, even when they are the same. In-process medians for the check, beside `classify_path`, which main already runs:

| Folders below the scratchpad | New check | `classify_path` |
|---|---|---|
| 1 (file directly in it) | 0.29 ms | 0.39 ms |
| 10 | 0.82 ms | 0.44 ms |
| 100 | 5.8 ms | 1.3 ms |
| 1,000 | 134 ms | 17 ms |
| 1,000, folders really exist | 679 ms | 193 ms |
| about the path limit | 255 ms | 25 ms |

- A plain path past the limit stops early: 5,000 levels took 49 ms and returned False, so the ask stays.
- One contrived shape avoids that early stop: a link in scratch to its own folder, repeated in the written path. 20,000 repeats took 1.1 s (`classify_path` 0.24 s) and returned False. The kernel would refuse to write such a path, and nobody types one by accident, so S1 puts it out of scope.

**Recommendation:** None needed at real depths. Skipping the second walk when `written == real` would halve the `.git` lookups in the common case, but saves well under 1 ms there.

#### 4. The added source is compiled on every call, Bash included

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:89-105`, `:619-687`
**Move:** Hidden multiplications
**Classification:** Micro / Hot path (every Write, Edit, MultiEdit and Bash call)
**Confidence:** Medium (the compile difference is measured; it is inside the noise of the whole-hook runs)
**Baseline:** 5.31 ms CPU to compile main's version (`extra.py`, 150 interleaved rounds, 2026-12-24)
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `wc -lc`: main 800 lines, 47,668 bytes; branch 884 lines, 52,366 bytes.

This is the only cost the change adds to Bash and non-soft calls: about 0.8 ms on a hook that takes about 57–63 ms CPU. It is a property of the whole file, not of this change.

**Recommendation:** Nothing on this branch. If the hook's start-up time ever matters, moving the body into an importable module would let Python cache the compiled form. That needs its own review, because a cached file becomes another thing the gate trusts.

### Endorsements

- Bash calls never reach the new check, so their only added cost is compiling the longer file. `[fact-check: claim 17 — Verified]`
- The check is called only for soft paths, and any error keeps the ask. `[fact-check: claim 32 — Verified]`
- The new code inspects files only with `lstat` and `realpath` and opens none, so a pipe at the target should not block the hook. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Scratch check runs before the marker check | Low | `hooks/guard-trusted-writes.py:876` | High |
| 2 | `import hashlib` is most of the soft-write cost | Low | `hooks/guard-trusted-writes.py:634` | High |
| 3 | Folder walk super-linear in depth, bounded on real paths | Low | `hooks/guard-trusted-writes.py:651-659` | High |
| 4 | Added source compiled on every call | Informational | `hooks/guard-trusted-writes.py:89-105`, `:619-687` | Medium |

### Overall Assessment

The performance posture is sound. The common paths (Bash and non-soft files) gain about 0.8 ms of compile time, which the whole-hook timings cannot resolve. Soft file writes gain about 4–8 ms CPU, mostly the hash import. In marked sessions, that cost buys the removal of a prompt that waits on a person. The only change worth considering is finding 1's reordering, and it is optional. No more profiling is needed for the decision; a quiet machine would give usable wall-clock figures.

Not measured: network or otherwise slow filesystems, macOS, and Python versions other than 3.11.2. The scripts are `bench.py`, `inproc.py` and `extra.py` in /tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/perf1/. All probe processes have ended, the fixture folders are removed, and I changed nothing in the repository.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the performance-reviewer format, returned as the final message, that states the measured cost the change adds to a hook call on each path (soft, not soft, Bash) and any unbounded work.
- Answered: yes, with CPU time as the reliable measure because machine load made wall-clock differences noise
- Out of scope: the self-link path of finding 3 (a deliberately hostile shape, S1)
- Escalate: nothing
