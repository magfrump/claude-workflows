Commit: aa43fe31

# Performance Review — feat/runtime-log-trigger-route, pass 1 (aa43fe31)

**Scope:** `git diff de858aa0...HEAD`. I read all of `scripts/lib/runtime-log.sh` (95 lines), `scripts/dev-cycle.sh` lines 1-130 and 286-420, and the writer: `devcontainer-config/cc-sni-proxy.py` (`log()`, `handle()`, the daemon start at 255-310).
**Date:** 2026-12-02
**Based on:** `docs/reviews/code-fact-check-report.md` (k=1) and the shared pass-1 context, which routed escalation 3 (`grep -q` under pipefail) to this review.

Method. Every probe ran under `timeout` in `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-1/perf/`. The tools were mawk (`/usr/bin/mawk`) and GNU bash 5.2.15. `rt_section` was driven through its own test override (`DEV_CYCLE_RUNTIME_ROOT` set to a temp root, `DEV_CYCLE_RUNTIME_UID` set to my uid) against synthetic logs. The real `/run` and `/etc` files were only stat'ed and counted, read-only. No probe outlived its run (checked with `ps` before writing this). The machine's load average was 25-37 throughout, so the wall times are upper bounds.

## Data Flow and Hot Paths

`dev-cycle.sh` section 2 loops over `docs/decisions/NNN-*.md` (34 records, 13 with a `## Revisit triggers` section). For each record it runs `trig` twice: once to print the section (`:332`) and once piped to `grep -qF` to see whether the section names the proxy log (`:334`). On a match it sources the lib and calls `rt_section`. Today that happens once, for decision 039.

`rt_section` reads the pins file and then the log through `rt_read`. `rt_read` checks the path, opens an fd, re-checks the fd, and then reads the whole file into `RT_TEXT` with `$(cat <&"$fd")`. The pins text goes to awk through the environment (`ENVIRON["RT_PINS_TXT"]`). The log text goes in as a here-string (`<<< "$log"`). awk then makes one pass. It counts FAIL lines by class, keeps one `by[class name ip]` entry per distinct pair, and pipes those entries to `sort | head -n 30`.

Path temperature: **cold**. This is a CLI that runs once per dev-cycle iteration. The input is a log with no rotation that is truncated only when the proxy starts (`cc-sni-proxy.py:260`, `O_TRUNC`). The proxy writes one line per connection, ALLOW lines included (`:205`, `:208`). So the "runs over large data" exception in the hot-path gate is the one to watch.

Measured growth on this container: `/run/cc-sni-proxy/proxy.log` held 6,128 bytes in 64 lines (60 ALLOW, 1 REJECT, no FAIL) at 23:08 on 2026-12-02. The proxy had started at 22:12, which is about 158 KB per proxy-day at this session's rate. The pins file is 1,797 bytes.

Measured cost of `rt_section` (synthetic log, 1 line in 20 a FAIL, ~500 names × ~1,000 addresses):

| log size | wall | peak RSS (children) |
|---|---|---|
| 6.4 KB (64 lines) | 0.03 s | 10 MB |
| 9.9 MB (100k lines) | 0.73 s | 79 MB |
| 99 MB (1M lines) | 7.09 s | 583 MB |
| 298 MB (3M lines) | 20.45 s | 1,745 MB |

A streaming awk over the same 99 MB file, with the same `by[$3 " " $4]` aggregation, took 0.24 s and 10 MB.

## Findings

#### F1. The 30-pair listing is sorted alphabetically, so `unpinned` pairs (the trigger) are the first to be cut

**Severity:** Medium
**Location:** `scripts/lib/runtime-log.sh:85, 91-93`
**Evidence:**
> `      cnt[c]++; by[c " " name " " ip]++`
> `      for (k in by) { nk++; print "- " k ": " by[k] | "sort | head -n 30" }`
> `      close("sort | head -n 30")`
> `      if (nk > 30) printf "... %d more name and address pairs not listed.\n", nk - 30`
**Move:** What's the size of N (the distinct-pair count is unbounded; the listing caps it)
**Classification:** Macro (truncation order is decided by the class name's spelling) / Cold path, but it decides which evidence the trigger verdict sees
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** a 32-FAIL-line probe log (31 `no-pin` pairs and 1 `unpinned` pair, 2026-12-02, `perf/out-r2.txt`) printed `unpinned ... : 1` in the count line and `... 2 more name and address pairs not listed.`, and listed no `- unpinned` row

Each key starts with its class, so `sort` orders the keys `address-unknown` < `no-pin` < `pinned` < `unpinned`. Whenever there are more than 30 distinct pairs, the rows that `head` drops are the `unpinned` ones first. Those are exactly the rows that name the trigger's name and address. The count line still says the trigger fired, so detection is not lost. What is lost is the evidence the brief asks for ("prints FAIL lines by name and address"). The cycle then has a fired trigger with no name to act on, and the only way to recover it is to read the root-owned log by hand. Pass 30 pairs and this happens: a burst of zone-name (`no-pin`) FAILs during a resolver outage is enough. This is a correctness and legibility issue that sits inside the `sort | head` pipe I was asked to look at, not a speed issue.

**Recommendation:** Sort by class priority, not by spelling. For example, print `rank " " k` with `unpinned` = 1, `pinned` = 2, `no-pin` = 3 and `address-unknown` = 4, then pipe through `sort -k1,1n -k2 | head -n 30 | cut -d' ' -f2-`. The other option is to always list every `unpinned` pair and cap only the other classes. Add a bats case with more than 30 `no-pin` pairs plus one `unpinned` pair, and assert that the `unpinned` row is printed.

#### F2. Escalation 3 confirmed: `grep -q` under pipefail can silently skip the runtime-evidence section once a trigger section passes ~4 KB

**Severity:** Low
**Location:** `scripts/dev-cycle.sh:296, 332-334`
**Evidence:**
> `trig() { awk '/^## Revisit triggers/ { on = 1; next } on && /^## / { exit } on && NF { print }'; }`
> `  trig < "$f" | sed 's/^/> /'`
> `  if trig < "$f" | env LC_ALL=C grep -qF -- /run/cc-sni-proxy/proxy.log; then`
**Move:** Hidden multiplication (the second `trig` per record) / resource lifecycle (the early reader exit)
**Classification:** Micro (one extra awk per record) / Cold path; the SIGPIPE is a correctness hazard and does not depend on load
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 200 runs per size under `set -o pipefail` with mawk, with the log path on the section's first line (`perf/esc3.sh`, 2026-12-02). The `if` was false in 0/200 runs at 2,000 bytes, 10/200 at 4,000, 15/200 at 8,000, 12/200 at 16,000, 77/200 at 65,536, and 200/200 at 200,000 and 1,000,000 bytes.

`grep -q` exits on its first match. If awk writes another buffered chunk after that, awk dies of SIGPIPE (status 141). `pipefail` then makes the condition false, and the record prints with no "Runtime evidence" block and no "NOT read" line. That fails open and silently, which goes against H2 ("fails closed and loudly"). Today the risk is latent: decision 039's section is 440 bytes, and the largest trigger section in the repo is 2,071 bytes (decision 015). A future edit that grows 039's section past mawk's ~4 KB output buffer turns the miss into a race, and past about 200 KB into a certainty. The second `trig` run per record costs about 20 ms (0.256 s for the extra pass over the 13 trigger records, measured at load ~30). That is negligible, but it is the same line.

**Recommendation:** Run `trig` once per record and test the captured text in bash: `t="$(trig < "$f")"; printf '%s\n' "$t" | sed 's/^/> /'; if [[ "$t" == *"/run/cc-sni-proxy/proxy.log"* ]]; then`. This also preserves the current output, because `$(…)` strips only trailing newlines and `trig` prints no blank lines. Measured with that form: 0/200 false at 4,000, 65,536 and 200,000 bytes (`perf/esc3fix.sh`). It removes the double run too. Using `grep -F … >/dev/null` (no `-q`) also works if a pipe is preferred.

#### F3. The whole log is materialized in bash about three times; peak memory is ~5.9× the log size and the cost is linear in proxy uptime

**Severity:** Low
**Location:** `scripts/lib/runtime-log.sh:37, 55, 94`
**Evidence:**
> `  elif ! RT_TEXT="$(cat <&"$fd")"; then RT_WHY="read failed"; fi`
> `    if [[ "$p" == "$RT_PINS" ]]; then pins="$RT_TEXT"; else log="$RT_TEXT"; fi`
> `    }' <<< "$log"`
**Move:** Trace the memory lifecycle (a stream materialized into a full buffer) / what's the size of N
**Classification:** Macro (memory and time linear in an unrotated log) / Cold path (once per cycle), on data that grows with uptime
**Confidence:** High (the measurements), Medium (the realistic log sizes)
**Legibility-target:** for-author
**Baseline:** 6,128 bytes / 64 lines in `/run/cc-sni-proxy/proxy.log` over 56 minutes of proxy uptime on this container (2026-12-02 22:12 → 23:08). In the synthetic probe, `rt_section` took 7.09 s and 583 MB peak RSS on a 99 MB log, against 0.24 s and 10 MB for a streaming awk over the same file.

The command substitution builds one copy. The `log=` assignment builds a second. The here-string expands a third, which bash 5.2 also writes to a temp file. `RT_TEXT` is a global and is never unset, so one full copy stays in the digest's bash process for the rest of the run, sections 3 onward. At the measured rate the log stays small: about 158 KB per proxy-day, so 100 MB would take years of continuous uptime. The cost rises with a busier session, because every TLS connection writes an ALLOW line. At 100 times the observed rate, a month-long container reaches the 99 MB row (7 s, ~0.6 GB). A container with a memory limit could OOM-kill the digest well before the 298 MB row (1.7 GB). That is why this is Low and not Informational. It is not a problem today.

**Recommendation:** Stream instead of slurping. After the fd checks pass, return the open fd for the log and run awk directly on it (`awk … <&"$fd"`), so the security property (the fd that was checked is the fd that is read) is kept. At minimum, `unset RT_TEXT log` after the awk call. Pin a size check in the tests, or document the expected bound, so a later reader knows the slurp was a choice.

#### F4. The pins text passes through one environment string, which fails with E2BIG above 128 KiB

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:57-59`
**Evidence:**
> `  RT_PINS_TXT="$pins" LC_ALL=C awk '`
> `      n = split(ENVIRON["RT_PINS_TXT"], L, "\n")`
**Move:** What's the size of N
**Classification:** Macro (a hard cliff at a fixed size) / Cold path
**Confidence:** High (the cliff), Medium (what the digest does after it)
**Legibility-target:** for-author
**Baseline:** the pins file is 1,797 bytes today. In the probe, a 121,070-byte value passed (`length` = 121,069) and a 141,850-byte value failed with "argument list too long" (2026-12-02, `perf/`).

Linux caps each single env string at MAX_ARG_STRLEN (32 pages, 128 KiB). A pins file of about 3,200 `host-record` lines would make awk fail to exec. `rt_section` would then return non-zero from inside the `else` body at `dev-cycle.sh:340`, and under `set -e` I expect the whole digest to abort. That is loud, which is H2-conformant, but it is a cliff, not a degradation. I reasoned the abort and did not execute it. At roughly 70 bytes per pinned name, the cliff is far beyond any realistic allowlist.

**Recommendation:** No change needed now. If F3's streaming change is made, read the pins the same way (an fd or a `/dev/fd/N` path read with `getline` in `BEGIN`), which removes the cliff for free.

## Endorsements

- The `[[ -f ]]` check before `exec {fd}<` keeps the digest from blocking forever on a FIFO planted at either path. The open-then-`/dev/fd` re-check adds no second read of the file. [read: scripts/lib/runtime-log.sh:30-37]
- awk's memory is bounded by distinct (class, name, address) triples, not by line count. Output is capped at 30 listed pairs plus one overflow line, so a long log yields a bounded digest section (verified: the 298 MB probe's section was 35 lines: blank, heading, override, count line, 30 pairs, overflow line). [read: scripts/lib/runtime-log.sh:85, 91-93]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Alphabetical sort + `head -n 30` drops `unpinned` (trigger) pairs first | Medium | `scripts/lib/runtime-log.sh:85, 91-93` | High |
| F2 | `grep -q` under pipefail silently skips runtime evidence for trigger sections over ~4 KB; `trig` runs twice | Low | `scripts/dev-cycle.sh:332-334` | High |
| F3 | Log slurped into bash about three times (~5.9× RSS), linear in uptime; `RT_TEXT` never freed | Low | `scripts/lib/runtime-log.sh:37, 55, 94` | High / Medium |
| F4 | Pins via one env string: E2BIG cliff at 128 KiB | Informational | `scripts/lib/runtime-log.sh:57-59` | High / Medium |

## Overall Assessment

The change is cold-path and cheap at today's data: 0.03 s for the 6 KB log this container has. No finding blocks on speed. The most important item is F1. It is not a speed problem, but the 30-row cap combined with an alphabetical sort removes the trigger's own evidence first, exactly when there is the most to read. The fix is a one-line sort key plus one test. F2 confirms escalation 3 as a real but latent H2 fail-open. The one-capture fix is small, measured, and also removes the duplicate `trig`. F3 is a structural choice (slurp, not stream) whose cost grows with proxy uptime. It is fixable in place by awk-reading the checked fd, and it needs no benchmark beyond the table above. All findings are fixable in place; none points to a structural problem in the design.

## Goal-Alignment Note
- Success criterion (restated verbatim): a performance review saved to docs/reviews/performance-review-2026-12-02.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (first line `Commit: aa43fe31`), structured per the performance-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note; your final message carries the summary.
- Answered: yes. All five focus items are covered: the slurp and here-string (F3), the awk pass (endorsement and F4), the sort|head pipe (F1), the per-record trig re-run (F2), and escalation 3 (F2, confirmed by execution).
- Out of scope: escalation 1 (case-sensitive name matching) is correctness/security. Escalation 2 (the literal copy of RT_LOG at `dev-cycle.sh:334`) is architecture, though F2's fix touches the same line. NUL bytes being dropped by `$(…)` is a correctness note, not performance.
- Escalate: F1 is mainly a correctness/legibility defect of the trigger evidence. The orchestrator should make sure it reaches the fix round even though it was filed by the performance critic. F2's fix and escalation 2's fix edit the same line, so they should be done together.
- Decisions I made: I filed F1 at Medium, not Low, because it hides the trigger's evidence rather than costing time. I filed F2 at Low because no current record is large enough to trigger it, and I measured the race instead of assuming it. F4's "digest aborts under set -e" is reasoned, not executed.
