Commit: 201a4f87

# Performance Review — feat/runtime-log-trigger-route, final confirming pass (full branch, de858aa0...201a4f87)

**Scope:** `git diff de858aa0...201a4f87` excluding docs/reviews, plus the branch's commit messages. I read all of `scripts/lib/runtime-log.sh` (115 lines), the `scripts/dev-cycle.sh` hunks at 91-100 and 291-347 with the `set -euo pipefail` at `:111`, the round-2 fix diff (`a8978063..201a4f87`), and passes 1 and 2 (`docs/reviews/performance-review-2026-12-02.md`, `docs/reviews/performance-review-2026-12-02-pass2.md`).
**Date:** 2026-12-02
**Based on:** `docs/reviews/code-fact-check-report.md` (merged, k=3: no Incorrect) and the shared final-pass context (its escalations are correctness or security, not performance; see the Goal-Alignment Note).

Method. Every probe ran under `timeout` in `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-3/perf/`. I reused pass 1's and pass 2's generator and harness (`gen.py`, `meas.py`) so the numbers compare directly. The harness now runs `rt_section` under `set -euo pipefail`, as `dev-cycle.sh:111` does, through `DEV_CYCLE_RUNTIME_ROOT` and `DEV_CYCLE_RUNTIME_UID` against synthetic logs and the same pins file (23 `host-record` lines). Tools: mawk (`/usr/bin/mawk`, the `awk` on PATH) and GNU bash 5.2. Load average was 11-20 during the runs, so wall times are upper bounds. No probe was still running when I wrote this (checked with `ps`). The real `/run` and `/etc` were not read.

## Data Flow and Hot Paths

Section 2 of the digest unsets `RT_LOG`/`RT_PINS`, sources `lib/runtime-log.sh` once, and sets `rt_loaded` (`dev-cycle.sh:296-304`). For each decision record it runs `trig` once into `t` (`:343`), prints it, and calls `rt_section` only when the lib loaded and `t` contains `$RT_LOG` (`:346`). Today that is one record, decision 039.

`rt_section` opens both files through `rt_open` (per-component symlink checks, `-f`, open, fd re-check with one `stat`), then streams `cat` of the pins fd, a lone `\037` line and `cat` of the log fd into one awk (`runtime-log.sh:62-106`). Round 2 wrapped that pipeline in a command substitution (`out="$(...)"`) so the summary prints only on success; awk's output is bounded (heading-free summary of at most ~40 lines: the count line, up to four bold lines, up to 5 quoted lines, 30 pairs, one overflow line), so the capture holds a few KB regardless of log size. awk's state is counters, the pin maps and one `by[class name ip]` entry per distinct pair; `END` pipes the ranked pairs through `sort | cut -f 2- | head -n 30`.

Path temperature: **cold** (once per dev-cycle run), on input that grows with proxy uptime (pass 1 measured about 158 KB per proxy-day on this container). The "runs over large data" exception is the one to watch, and the streaming design keeps it flat.

Measured cost of `rt_section` at 201a4f87 against pass 2 (same generator: 1 line in 20 a FAIL, ~500 names × ~1,000 addresses):

| log size | pass 2 (a8978063) wall / peak child RSS | final (201a4f87, under pipefail) wall / peak child RSS |
|---|---|---|
| 6.4 KB (64 lines) | 0.02 s / 10 MB | 0.03 s / 10 MB |
| 99 MB (1M lines) | 0.85 s / 10 MB | 1.13 s / 10 MB |
| 298 MB (3M lines) | 2.65 s / 17 MB | 3.18 s / 17 MB |

The wall-time difference is within what the load swing explains (pass 2 ran at load 21-28, this at 11-20, but on a shared host); memory is identical. The 3M-line output is 35 lines, with the count line before the pair rows, so mawk flushes its own stdout before the `sort` child writes and the round-2 capture keeps the order (`out-3000000.txt`). All 14 bats cases in `test/scripts/dev-cycle-runtime-log.bats` pass, in 2.86 s wall (`bats.txt`).

Status of earlier findings: pass 1's F1-F4 stay fixed (no round-2 change touches the sort key, the single `trig` run, the streaming read or the pins path). Pass 2's only finding (distinct-pair sort) is unchanged code and is carried below.

## Findings

#### F1. Every distinct pair is sorted to keep 30 (carried from pass 2, unchanged)

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:92, 103-104`
**Evidence:**
> `      cnt[c]++; by[c " " name " " ip]++`
> `      for (k in by) { nk++; split(k, K, " "); print rank[K[1]] "\t- " k ": " by[k] | "sort | cut -f 2- | head -n 30" }`
> `      close("sort | cut -f 2- | head -n 30")`
**Move:** What's the size of N (distinct (name, address) pairs, not lines)
**Classification:** Macro (memory and sort work linear in distinct pairs) / Cold path, on data that grows with uptime
**Confidence:** High (the measurement), Low (that real logs ever hold this many distinct pairs)
**Legibility-target:** for-author
**Baseline:** a 89 MB synthetic log of 1,000,000 FAIL lines, every one a distinct name and address pair, took 6.06 s and 123 MB peak child RSS (pass 2, 2026-12-02, `review-2/perf/out-distinct.txt`); the 3M-line log with ~47,600 distinct pairs took 3.18 s and 17 MB in this pass.

The only state that still grows with the log is the `by` array and the `sort` it feeds, which reads every distinct pair to print 30. The cost is linear in distinct pairs, and the realistic count is bounded by the names and addresses the container contacts, which is small. Lines 92 and 103-104 did not change in round 2, so pass 2's worst-case measurement still applies. It is not a problem at any plausible size.

**Recommendation:** No change needed. If it ever matters, keep only the `unpinned` pairs plus a running top 30 per class in awk and drop the external `sort`.

## Endorsements

- The log and the pins are still read once, straight from the checked fds, by one awk pass: peak child RSS is 10 MB at a 99 MB log and 17 MB at a 298 MB log under the round-2 code. [read: scripts/lib/runtime-log.sh:26-43, 53-62, 109]
- The round-2 command substitution holds only awk's bounded output (35 lines at the 3M-line log), not the log, so the fail-closed capture costs no memory that scales with input. [read: scripts/lib/runtime-log.sh:61-110]
- `trig` runs once per record and the dispatch is a bash pattern test gated on `rt_loaded`, so no reader can exit early into a SIGPIPE. [read: scripts/dev-cycle.sh:296-304, 343-346]
- The lib is sourced once per digest run, not once per matching record. [read: scripts/dev-cycle.sh:296-304]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Every distinct pair is sorted to keep 30 (6.06 s / 123 MB at 1M distinct pairs, synthetic) | Informational | `scripts/lib/runtime-log.sh:92, 103-104` | High / Low |

## Overall Assessment

The branch's performance posture is settled. The runtime-evidence section is a cold-path, single streaming pass whose memory is flat in log size (10-17 MB up to 298 MB) and whose output is capped at about 40 lines. Round 2's changes (the success-gated capture, the `pins` counter, the bold cannot-tell lines, the `rt_loaded` dispatch) add no measurable cost; the timings move within load noise and memory is unchanged. The one remaining item is Informational and needs no change. No finding blocks the merge on performance grounds, and no further benchmark is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a performance review saved to docs/reviews/performance-review-2026-12-02-final.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (first line `Commit: 201a4f87`), structured per the performance-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note; your final message carries the summary.
- Answered: yes. The full branch was reviewed at 201a4f87, the round-2 fix diff was read for new performance problems (none), and the cost was re-measured under the digest's own `set -euo pipefail`.
- Out of scope: the shared context's escalations are correctness or security, not performance. On the unchecked `sort | cut | head` pipe (runtime-log.sh:103-104): awk ignores `close()`'s status, so a failing `sort` would drop the pair rows without a refusal; that is an H2 question for security/architecture. `head` closing early is not a cost problem, because `sort` reads all input before writing and awk never blocks on it. The no-pin wording for an exact never-pinned name and the `orig_dst` keying are classification questions.
- Escalate: nothing new from this critic.
- Decisions I made: I carried pass 2's distinct-pair finding at Informational with its pass-2 worst-case baseline instead of re-running the 1M-distinct probe, because lines 92 and 103-104 are unchanged since that measurement.
