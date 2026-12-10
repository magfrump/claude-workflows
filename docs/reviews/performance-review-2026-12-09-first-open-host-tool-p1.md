Commit: 90b2e60d

# Performance Review — feat/first-open-host-tool (pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, focused on `devcontainer-config/cc-first-open.sh` (the A14/A15 fixes: the FO_TIMEOUT deadline per record and per named script, and the FO_MAX_READ cap)
**Date:** 2026-12-09
**Based on:** `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p1.md` (claims 5, 6, 9, 11, 16); probes in `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/perf/probe1.sh`

## Data Flow and Hot Paths

`fo_launch` runs once per launch on the host, before `devcontainer up` (inert on main; the second unit wires it). The owner waits at the terminal while it runs, so the path is cold but it blocks a latency-sensitive step. It reads a checkout that may be hostile, and the checkout's author picks the data sizes. The phases and their bounds:

1. **The walk** (`find`, under `timeout "$FO_TIMEOUT"`). Bounded at 60 s.
2. **The depth walk** (`find -mindepth 41 -quit`, under `timeout`). Bounded at 60 s.
3. **The per-file loop** in `fo_scan`. `fo_due` runs before each file. Each file is size-checked against FO_MAX_READ (64 MiB) before any read. `fo_jq` checks `fo_due` before each record.
4. **Named scripts.** `fo_due` runs before each `fo_rec`.
5. **`fo_screen`.** Outside the deadline (fact-check claim 6).

Probes ran on this host at load average about 19 on 16 cores, while other sessions were running. Absolute times are inflated. Ratios and scaling are what matter.

- A checkout of N copies of `{"model":"x"}` settings files costs about 85 ms per settings file in the scan. 500 files took 41.56 s. 2000 files hit the 60 s deadline after 706.
- The override-log Won't-Fix rows C4-C6 (dated 2026-12-07: jq processes per settings file, the walk's tests, the re-walk and re-hash) are treated as settled. Nothing below re-raises them.

## Findings

#### 1. An instruction-file or .gitattributes read runs outside the FO_TIMEOUT deadline, for minutes and gigabytes

**Severity:** High
**Location:** `devcontainer-config/cc-first-open.sh:275-282`
**Move:** Hidden multiplication / What's the size of N? / Memory lifecycle
**Classification:** Macro (per-match work grows with a file of up to 64 MiB, with no deadline inside it) / Cold path, but it blocks the launch and runs over data the checkout's author controls (the hot-path gate's exception)
**Confidence:** High
**Baseline:** 106.00 s wall time and 425 MB peak RSS for `fo_check` on a checkout holding one 16 MiB `AGENTS.md`, with FO_TIMEOUT=2. Measured by `probe1.sh 16 imports 2`, 2026-12-09, at load average about 19.
**Evidence:**
```
      */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"
        # @ imports that may resolve outside the checkout: named, never read.
        while IFS= read -r d; do FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)"); done \
          < <(grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null || true) ;;
      */.gitattributes) while IFS= read -r d; do FO_HIDE+=("$p: $d"); done \
                          < <(grep -E '(^|[[:space:]])(-diff|binary)([[:space:]]|$)' "$FO_WS/$p" 2>/dev/null || true) ;;
      */.gitmodules|*/.lfsconfig) FO_GIT+=("$p")
        while IFS= read -r d; do FO_GIT+=("  $d"); done < <(grep -iE '^[[:space:]]*url[[:space:]]*=' "$FO_WS/$p" 2>/dev/null || true) ;;
```
(The excerpt is the middle of the `case` in fo_scan's per-file `while` loop at `:252-287`. `fo_due` runs only at `:254`, before each file.)

**The problem.** FO_MAX_READ bounds the size of each file, and `fo_due` bounds the number of files. Nothing bounds the work done per match inside one file:

- Each match becomes one bash `read` from a process-substitution pipe, which reads one byte per syscall.
- Each match then becomes one array append. FO_INSTR, FO_HIDE and FO_GIT have no cap, although `fo_group` shows only 20 entries.

The fact-check's claim 6 treats the per-file reads as bounded by size. That is true of `grep`'s own read, but not of the bash loop that consumes its output.

**Measured** (all with FO_TIMEOUT=2):

| Input | Wall time | Peak RSS | Matches stored |
|---|---|---|---|
| `AGENTS.md`, 1 MiB | 5.62 s | 32 MB | 209,716 |
| `AGENTS.md`, 4 MiB | 22.40 s | 110 MB | 838,862 |
| `AGENTS.md`, 16 MiB | 106.00 s | 425 MB | 3,355,444 |
| `.gitattributes`, 16 MiB | 33.67 s | 169 MB | 2,097,152 |

**At the cap.** Scaling is linear, so one file at FO_MAX_READ (64 MiB) extrapolates to about 7 minutes and about 1.7 GB in the launcher's shell. That figure is not measured. The deadline would be ignored for the whole time.

**The overrun is silent.** Every run returned `FO_ERR=[]`, and the checkout read as complete. `fo_due` is not consulted after the last file (see finding 2).

**Settings stay on.** A checkout with only instruction files has FO_NCONF=0, so it ends `state=on` after paying the full cost. The A14 claim that FO_TIMEOUT bounds the reads does not hold for this phase. Under the earlier 2026-12-06 review's assumption that the A14/A15 fixes bound every phase, this is new evidence, not a re-raise of C6.

**Recommendation:**
- Stop each inner loop with the deadline: `! fo_due || break` inside the `while`.
- Also cap what is kept, since only FO_SHOW entries are ever shown. For example, pipe `grep` through `head -n "$((FO_SHOW * 50))"`, and record "... more" when the cap is hit.

Either change alone bounds the time. The cap also bounds memory.

**Legibility-target:** The author of the A14 fix. The deadline check sits between files, but the per-match bash loops inside one file are where the time goes.

#### 2. A deadline overrun in the last file processed is never reported

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:287-294`, and `fo_check` at `:313-315`
**Move:** Find the work that moved to the wrong place (the deadline check is placed before work, never after it)
**Classification:** Macro (the check's completeness, not a constant factor) / Cold path
**Confidence:** High
**Baseline:** 106.00 s elapsed against FO_TIMEOUT=2, with `FO_ERR` empty and `FO_STATE=on` (`probe1.sh 16 imports 2`, 2026-12-09)
**Evidence:**
```
  done < "$list"
  rm -f "$list"
  for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done
  ...
  return 0
}
```
and in `fo_check`:
```
  fo_scan "$1"
  [ -z "$FO_ERR" ] || return 0
```

**The problem.** `fo_due` only runs before a unit of work. When the final file, record or named script runs past FO_END, nothing checks the deadline again. The check then reports itself complete. Combined with finding 1, a checkout's author can make the launch take minutes while the launcher prints no reason.

This does not by itself turn settings on. That still needs a clean digest or FO_NCONF=0. But it makes the "check incomplete" message unreliable as a sign that the time budget was exceeded.

**Recommendation:** Call `fo_due` once more at the end of `fo_scan`, before `return 0`. Its result is not otherwise needed; the call sets FO_ERR when the budget was exceeded. Add a test where only one file overruns.

**Legibility-target:** The author and the owner reading the launch line. An overrun must surface as "check incomplete", not as a silent slow launch.

#### 3. fo_screen's full print of each settings file runs after the deadline

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:337-341`
**Move:** Trace the deployment environment (the latency the owner sees)
**Classification:** Micro (one `jq .`, `scan_vis` and `awk` per settings file, already capped by FO_MAX_BYTES) / Cold path
**Confidence:** Medium
**Baseline:** About 7 s of screen time over 16.96 s of check time for 200 settings files. `fo_launch` took 23.94 s, `fo_check` alone 16.96 s, and the screen printed 806 lines (`probe1.sh 200 settings 60`, 2026-12-09, at load average about 16).
**Evidence:**
```
  for f in "${FO_SETTINGS[@]}"; do
    echo "  --- $(fo_vis "$f") in full:"
    "$FO_JQ" . "$FO_WS/$f" 2>/dev/null | scan_vis \
      | awk '{ if (NR <= 200) print "    " $0 } END { if (NR > 200) print "    ... " NR - 200 " more lines: read the file itself" }' || true
  done
```

**The problem.** This confirms the fact-check's claim 6 with a measured size:

- The screen adds about 40% to the scan time, outside the deadline.
- Each settings file prints up to 201 lines, with no cap on the number of files. A checkout with about 700 settings files, the most that fit within the 60 s budget on this host, would add about 25 s and up to about 140,000 lines of output.

The cost is bounded indirectly, because every screened file was already parsed by `fo_jq` within the deadline. It is not unbounded.

**Recommendation:** Optional. Cap the number of settings files printed in full, for example at FO_SHOW, and list the rest by name. Alternatively, state in the FO_TIMEOUT comment that the screen is outside the budget, which is the precise wording the fact-check gives.

**Legibility-target:** The owner, who reads the screen before acknowledging. A few hundred settings files printed in full is unreadable, and it delays the launch.

#### 4. A settings file is hashed up to 64 MiB before the 1 MiB check rejects it

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:262`, and `fo_jq` at `:126`
**Move:** Find the work that moved to the wrong place
**Classification:** Micro (one extra `sha256sum` per oversized settings file, which then ends the check) / Cold path
**Confidence:** High (from reading the code; not timed)
**Baseline:** no baseline available — flagged as speculative
**Evidence:**
```
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue; FO_SETTINGS+=("$p")
```
then in `fo_jq`:
```
  if [ "$(wc -c < "$FO_WS/$f")" -gt "$FO_MAX_BYTES" ]; then FO_ERR="$f is larger than FO_MAX_BYTES ($FO_MAX_BYTES)"; return 1; fi
```

**The problem.** `fo_rec` hashes the settings file, accepting anything up to FO_MAX_READ (64 MiB), before `fo_jq` rejects files over FO_MAX_BYTES (1 MiB). The first oversized file ends the check, so this happens once per launch, at a cost of a fraction of a second. Correctness is unaffected.

**Recommendation:** None required. If `fo_scan` is touched for finding 1, the FO_MAX_BYTES check could move ahead of `fo_rec` for settings files.

**Legibility-target:** The author. The ordering cost is real but negligible; noted so that no one mistakes it for an unbounded read.

## Endorsements

- `fo_jq` checks the deadline before each record, and named scripts are checked before each `fo_rec`. The A14 fix does bound the record loop and the named-script loop. [fact-check: claim 9 — Verified]
- Every per-file read in the loop is preceded by a `stat -L` size check against FO_MAX_READ, and `fo_rec` checks its own cap. The one uncapped read is the owner's acknowledgement record, which lives in the host config directory, not in the checkout. [fact-check: claim 5 — Mostly accurate]
- A device, FIFO or socket that the walk matched is never opened, so a link to `/dev/zero` cannot stall a read. [fact-check: claim 11 — Verified]
- Both `find` walks run under `timeout "$FO_TIMEOUT"`, and their exit statuses (124 and non-zero) are read as errors. [fact-check: claim 6 — Mostly accurate]
- About 85 ms per settings file in the scan (load average about 19) means a checkout with more than about 700 settings files hits the 60 s deadline and launches with settings off. The deadline fails closed, as designed. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Instruction-file or .gitattributes read runs outside the deadline (106 s, 425 MB for 16 MiB; about 7 min and 1.7 GB extrapolated at the cap) | High | `devcontainer-config/cc-first-open.sh:275-282` | High |
| 2 | An overrun in the last file processed is never reported | Low | `devcontainer-config/cc-first-open.sh:287-294` | High |
| 3 | fo_screen's full print runs after the deadline (about 7 s for 200 files) | Informational | `devcontainer-config/cc-first-open.sh:337-341` | Medium |
| 4 | Settings file hashed before the 1 MiB check | Informational | `devcontainer-config/cc-first-open.sh:262` | High |

## Overall Assessment

The A14/A15 fixes bound most of the check:

- both walks;
- the number of files read;
- the records within one settings file;
- the named scripts;
- the size of any one checkout file.

The remaining gap is inside one file. The `@` import, `.gitattributes` and `.gitmodules`/`.lfsconfig` scans turn each grep match into one bash `read`, at one byte per syscall, and one array append. Neither is checked against the deadline or capped. A single 64 MiB instruction file can therefore hold the launch for minutes and grow the launcher's shell by more than a gigabyte, with no "check incomplete" message.

Both problems can be fixed in place:

- a `fo_due` check in the three inner loops, plus a cap on stored matches;
- one final `fo_due` at the end of `fo_scan`.

Each needs a test: one file over FO_TIMEOUT, and an inner loop that must stop. Probe timings were taken under heavy host load. A quiet-host rerun of `probe1.sh 16 imports 2` would firm up the absolute numbers, but the linear scaling and the bypassed deadline do not depend on load.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** a markdown report saved to /workspace/.worktrees/wt-2026-12-09-first-open-host-tool/docs/reviews/performance-review-2026-12-09-first-open-host-tool-p1.md, structured per the performance-reviewer skill, with `Commit: 90b2e60d` as its first line.
- **Answered:** yes. Every phase of a check on a hostile or very large checkout was traced to its bound:
  - the walk, the depth walk, the per-file loop, records, named scripts and the screen;
  - the one unbounded phase (finding 1), measured at three sizes;
  - the silent overrun (finding 2).
- **Out of scope:**
  - the override-log Won't-Fix rows C4-C6 (no new evidence against their reasoning);
  - the `cc-isolated.sh` wiring and the guide (second unit);
  - the `docs/reviews` copies;
  - security consequences of the screen flood, which belong to the security critic.
- **Escalate:** finding 1, as a fix-round item. The deadline that A14 claims does not bound the import, `.gitattributes` and `.gitmodules` scans.
- **Decisions I made:**
  - Finding 1 is High, not Critical. Its cost is bounded by FO_MAX_READ: one file, about 7 minutes. It is cold-path, and the owner can interrupt it.
  - Probe numbers are reported as measured under load; the 64 MiB figure is marked as extrapolated.
  - All probes ran under `timeout` in scratch directories, which were removed. No probe was still running at report time.
