Commit: a8978063

# Performance Review — feat/runtime-log-trigger-route, pass 2 (round-1 fix range aa43fe31..a8978063)

**Scope:** `git diff aa43fe31..a8978063` excluding docs/reviews (the round-1 fix commit 17b960b7). I read all of `scripts/lib/runtime-log.sh` (108 lines), `scripts/dev-cycle.sh` lines 1-20, 91-100 and 286-350, the test names in `test/scripts/dev-cycle-runtime-log.bats`, and pass 1's review (`docs/reviews/performance-review-2026-12-02.md`).
**Date:** 2026-12-02
**Based on:** `docs/reviews/code-fact-check-report.md` (pass 2, k=1) and the shared pass-2 context (escalations E1 and E2 are correctness, not performance; see the Goal-Alignment Note).

Method. Every probe ran under `timeout` in `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-2/perf/`. I reused pass 1's generator and harness (`gen.py`, `meas.py`, `run.sh`, copied there) so the numbers compare directly: `rt_section` driven through `DEV_CYCLE_RUNTIME_ROOT` and `DEV_CYCLE_RUNTIME_UID` against synthetic logs, with the same 1,797-byte pins file. Tools: mawk, GNU bash 5.2. The machine's load average was 21-28 throughout, so wall times are upper bounds. No probe was running when I wrote this (checked with `ps`). The real `/run` and `/etc` were not read.

## Data Flow and Hot Paths

Section 2 of the digest now sources `lib/runtime-log.sh` once, before the record loop (`dev-cycle.sh:295-301`). For each of the records with a `## Revisit triggers` section it runs `trig` once into `t` (`:340`), prints `t` through `sed` when non-empty (`:341`), and calls `rt_section` when `t` contains `$RT_LOG` (`:343`). Pass 1 counted 34 records, 13 with a triggers section; one (decision 039) matches today.

`rt_section` opens the pins file and the log through `rt_open` (path checks, open, fd re-check), then streams `cat` of the pins fd, a lone `\037` line and `cat` of the log fd into one awk (`runtime-log.sh:60-101`). awk keeps pin maps, counters, at most 5 quoted "other" lines and one `by[class name ip]` entry per distinct pair; in `END` it pipes every `by` entry, prefixed with a class rank, through `sort | cut -f 2- | head -n 30`. Both fds are closed at `:102`.

Path temperature: **cold** (once per dev-cycle run). Input size grows with proxy uptime (pass 1: 6,128 bytes in 56 minutes, about 158 KB per proxy-day). The "runs over large data" exception was the one pass 1 watched, and the fix removed it.

Measured cost of `rt_section` after the fix, against pass 1's table (same generator: 1 line in 20 a FAIL, ~500 names × ~1,000 addresses):

| log size | pass 1 wall / peak child RSS | pass 2 wall / peak child RSS |
|---|---|---|
| 6.4 KB (64 lines) | 0.03 s / 10 MB | 0.02 s / 10 MB |
| 9.9 MB (100k lines) | 0.73 s / 79 MB | 0.09 s / 10 MB |
| 99 MB (1M lines) | 7.09 s / 583 MB | 0.85 s / 10 MB |
| 298 MB (3M lines) | 20.45 s / 1,745 MB | 2.65 s / 17 MB |

Status of pass 1's findings:

- **F1 (alphabetical sort cuts `unpinned` first): fixed.** A probe log with 40 `no-pin` pairs and 1 `unpinned` pair (`out-f1.txt`) printed `- unpinned api.anthropic.com 203.0.113.9: 1` as the first row and `... 11 more name and address pairs not listed (unpinned are listed first).` The bats case "past 30 pairs the unpinned ones are listed first" covers it. `sort` runs under the `LC_ALL=C` awk was started with, so the rank prefix sorts the same in every locale.
- **F2 (`grep -q` under pipefail; `trig` twice per record): fixed.** `trig` runs once per record into `t`, and the match is a bash pattern test, so no reader exits early and nothing can SIGPIPE. The bats case "a trigger section past the pipe buffer still gets its evidence" covers it (a ~96 KB section).
- **F3 (log slurped about three times, ~5.9× RSS): fixed.** Peak child RSS is now flat at 10-17 MB up to a 298 MB log, and nothing is held in a bash variable after the section (`RT_TEXT` and the here-string are gone).
- **F4 (pins through one env string, E2BIG at 128 KiB): fixed.** A 204,194-byte pins file (5,000 `host-record` lines) read in 0.02 s and the unpinned row printed (`out-bigpins.txt`); the pass-1 value of this size failed with "argument list too long".

All 12 bats cases pass, in 4.5 s wall (`bats.txt`).

## Findings

#### F1. Every distinct pair is sorted to keep 30

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:89, 98-100`
**Evidence:**
> `      cnt[c]++; by[c " " name " " ip]++`
> `      for (k in by) { nk++; split(k, K, " "); print rank[K[1]] "\t- " k ": " by[k] | "sort | cut -f 2- | head -n 30" }`
> `      close("sort | cut -f 2- | head -n 30")`
**Move:** What's the size of N (distinct (name, address) pairs, not lines)
**Classification:** Macro (memory and sort work linear in distinct pairs) / Cold path, on data that grows with uptime
**Confidence:** High (the measurement), Low (that real logs ever hold this many distinct pairs)
**Legibility-target:** for-author
**Baseline:** a 89 MB synthetic log of 1,000,000 FAIL lines, every one a distinct name and address pair, took 6.06 s and 123 MB peak child RSS (2026-12-02, `out-distinct.txt`); the 3M-line log with ~47,600 distinct pairs took 2.65 s and 17 MB.

With streaming in place, the only state that still grows with the log is the `by` array and the `sort` it feeds: `sort` reads every distinct pair to emit 30. The cost is linear in distinct pairs, not lines, and the realistic count is bounded by the number of names and addresses the container actually contacts, which is small (the live log had 64 lines, no FAIL). This is the residue pass 1's endorsement already named ("bounded by distinct triples"), now measured at its worst case; it is not a problem at any plausible size.

**Recommendation:** No change needed. If it ever matters, keep only the `unpinned` pairs plus a running top-30 per class in awk and drop the external `sort`.

## Endorsements

- The log and the pins are read once, straight from the checked fds, by one awk pass, so the fd that was checked is the fd that is read and memory no longer scales with the log (10 MB at 99 MB, 17 MB at 298 MB, measured above). [read: scripts/lib/runtime-log.sh:26-43, 53-60, 102]
- Each record now runs `trig` once instead of twice, and the trigger match is a bash pattern test, not a pipe into `grep -q`. [read: scripts/dev-cycle.sh:304, 340-343]
- The lib is sourced once per digest run, not once per matching record. [read: scripts/dev-cycle.sh:295-301]
- When awk fails inside `rt_section` (a PATH shim `awk` that exits 2), the digest stops with status 2 and does not print the text that follows: `set -e` is in force for the last command of the `||` list at `:343`, so the failure is loud, not swallowed by the closing `exec`. [unverified — submitted as claim: probed with a stand-alone `errexit.sh` that reproduces `:343` under `set -euo pipefail`, not with the full `dev-cycle.sh`]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Every distinct pair is sorted to keep 30 (6.06 s / 123 MB at 1M distinct pairs) | Informational | `scripts/lib/runtime-log.sh:89, 98-100` | High / Low |

## Overall Assessment

The fix range resolves all four pass-1 findings, and I confirmed each by running it. The section is now a single streaming pass whose memory is flat in log size (10-17 MB up to 298 MB), 8× faster than pass 1 at every size measured, with the trigger's own rows listed first. The only remaining growth is in distinct pairs, and it costs 6 s even in a synthetic worst case no real container approaches. No finding blocks the merge on performance grounds, and no benchmark beyond the table above is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): a performance review saved to docs/reviews/performance-review-2026-12-02-pass2.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (first line `Commit: a8978063`), structured per the performance-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note; your final message carries the summary.
- Answered: yes. Pass 1's F1-F4 each checked by execution and found fixed; the fix range reviewed for new performance problems (one Informational).
- Out of scope: E1 (an exported `RT_LOG` with the lib missing reaches the undefined `rt_section`, exit 127) and E2 (non-`host-record` pins lines skipped without a count) are correctness/H2 questions, not performance. The `\037` separator and the missing-trailing-newline case are correctness; on reading, `printf '\n\037\n'` makes a missing newline harmless, and an extra empty pins line is skipped by the `^host-record=` test.
- Escalate: nothing new from this critic.
- Decisions I made: I filed the distinct-pair sort as Informational, not Low, because realistic distinct-pair counts are tiny and the synthetic worst case still finishes in 6 s. The awk-failure endorsement is tagged unverified because I probed it with a reduced script, not the full digest.
