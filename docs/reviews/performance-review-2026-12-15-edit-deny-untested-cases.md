Commit: bcc931ae

# Performance Review: research/edit-deny-untested-cases

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases (20 files, all new). I covered the harness under `runs/edit-deny-probe-2026-12-15/harness/*.txt`, the committed results, and the research doc's run claims.
**Date:** 2026-12-15
**Based on:** docs/reviews/code-fact-check-report-2026-12-15-edit-deny-untested-cases.md (k=1). The parts I used: Claim 12 (`fakeapi.py` and `driver.py` are identical to Appendix A), Claim 13 (harness safety, Verified), and Claim 18's scope note: "Does not establish 'under a minute', which was not timed."

## Data Flow and Hot Paths

`run-all.sh` runs 30 sessions one after another. That count is fact-checked (Claim 18: 1 + 4 + 4 + 15 + 2 + 4).

For each session, `run-probe.sh` does the following:
- Makes a `mktemp -d` under `../tmp`.
- Writes the settings, runs `fixtures.py` and takes a `snap.py` snapshot.
- Starts `fakeapi.py` in the background and waits up to 50 × 0.1 s for its port file.
- Runs `driver.py` → `claude -p` under `timeout ${QPP_TIMEOUT:-120}`.
- Takes a second snapshot, copies the logs to `../out/NAME`, and removes the temp dir in the EXIT trap.

After each session, `run-all.sh` runs `summarize.py`. `check.py` is a separate, manual step over the out dirs.

Data sizes are small and fixed by the command files. I counted the entries:
- p0: 1, e1: 5, e2: 21, e3: 37 commands.
- So a session makes at most about 38 Messages API requests.

`fakeapi.py` re-scans the whole message history on each request, so a session costs O(N²) block visits. With N ≤ 37 that is about 1,400 visits, which is noise next to the `json.loads` of each request body. `snap.py` reads at most 80 characters per file. `summarize.py` looks up results in a dict (`res`, line 25).

**Path temperature: cold for everything.** A person runs it by hand. Nothing calls it on a schedule (brief). The only real-world cost is wall-clock time for the person re-running it, plus repo and review size.

**Baseline:** none was measured. The doc's "30 sessions, under a minute here" (research doc line 61, repeated at line 184 as "re-checks it in under a minute") was not timed (fact-check Claim 18). So every timing finding below is speculative. The byte counts in finding 3 are my own measurement.

**Probe:** I ran a bash analogue of `run-probe.sh`'s control flow from my scratch dir (/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/perf/). It started no `claude`, and nothing was left running:
- A `set -u` script that runs `timeout 1 sleep 5`, records `$?` and then echoes printed `inner exit: 124` and exited with **rc=0**.
- A script with an EXIT trap that was killed by an outer `timeout 1` ran its trap (`trap-ran`, rc=124).

## Findings

#### 1. A hung session costs the full 120 s and does not stop the run: worst case about an hour, against the documented "under a minute"

**Severity:** Low
**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:95-106`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:17-20`
**Move:** Asymptotic behaviour: degrades gracefully or hits a cliff
**Classification:** Macro (wall-clock time scales as sessions × timeout once sessions hang) / Cold path (manual research run)
**Confidence:** High for the control flow (read, plus the analogue probe above). Low for how likely a hang is.
**Legibility-target:** for-author
**Baseline:** no baseline available — flagged as speculative

**Evidence** (`run-probe.sh.txt`):
```
  timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py" "$T/driver.jsonl" -- \
...
echo "driver exit: $?" >> "$T/driver.err"
fi
python3 -I "$H/snap.py" "$T" > "$OUT/snap-after.txt"
...
echo "done: $OUT"
```

**Evidence** (`run-all.sh.txt`):
```
  timeout 250 ./run-probe.sh "$@" >/dev/null || { echo "ABORT: probe $1 failed" >&2; exit 1; }
  echo "== $1"; python3 -I summarize.py "../out/$1"
```

Here is what happens when the inner `timeout` fires:
- The 124 is written to `driver.err`.
- `run-probe.sh` has `set -u` but no `-e`, so it keeps going and exits 0 through the final `echo`. The analogue probe shows this: rc=0 after an inner 124.
- Because of that, `r()`'s abort never fires.
- `summarize.py`'s exit status is not checked either. If no API call happened at all, `open(... "api.jsonl")` raises, and the loop still moves on.

Something that makes every session stall would cost 30 × ~120 s ≈ 60 min before the script ends with a normal-looking last `claude --version` line. Examples: a new `latest` that blocks at startup, or one that stops honouring `ANTHROPIC_BASE_URL`. The doc promises re-runners about a minute (line 184). That is roughly a 60× cliff, and it is easy to read as a slow pass, not a broken one.

**Recommendation:**
- Have `run-probe.sh` exit non-zero when the driver's status is 124, so `r()` aborts on the first hang. For example, keep `$?` in a variable and `exit 3` after the copies when it is 124.
- Optionally lower the `QPP_TIMEOUT` default to about 30 s for `-p` runs. A normal session is a few seconds, if the doc's untimed figure holds.
- Wrap `run-all.sh` in `SECONDS`/`date +%s` so "under a minute" becomes a recorded baseline.

#### 2. `check.py` diffs snapshots with list membership, which is quadratic in the number of files under T

**Severity:** Informational
**Location:** `runs/edit-deny-probe-2026-12-15/harness/check.py.txt:28-31`
**Move:** What's the size of N / asymptotic behaviour
**Classification:** Macro (O(B·A) string compares) / Cold path (manual, run once per pass)
**Confidence:** Medium. The quadratic shape is certain; the size of N is not measured.
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
```
    before = lines(os.path.join(d, "snap-before.txt"))
    after = lines(os.path.join(d, "snap-after.txt"))
    gone = [l for l in before if l not in after]
    new = [l for l in after if l not in before]
```

N is the number of snapshot lines left after the `STATE` filter. That means the fixtures (tens of files) plus any files Claude Code writes under `T` (`TMPDIR=$T` and the config dir) whose path the filter does not name. Today N is small and the cost is negligible.

The size is set by whatever a future `latest` writes under `CFG` or `TMPDIR`, not by this repo. At about 10⁴ unfiltered lines this becomes about 10⁸ compares per probe. `summarize.py:62` has the same shape (issued calls × hook-log lines, each ≤ about 37), which is bounded by the command files and needs no change.

**Recommendation:** Build `set(after)` and `set(before)` once and test membership against those, keeping the list iteration so the output order does not change. It is a two-line change. This is optional at today's sizes.

#### 3. The committed `run-all.txt` is 111 KB raw but about 3 KB compressed: the cost falls on review context, not repo size

**Severity:** Informational
**Location:** `runs/edit-deny-probe-2026-12-15/results/run-all.txt` (914 lines)
**Move:** Price the deployment environment (repo and review cost)
**Classification:** Micro (fixed, one-time) / Cold path
**Confidence:** High (measured)
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** `run-all.txt` measured with `wc -c` and `gzip -9c | wc -c` at bcc931ae on 2026-12-15: 111,336 bytes raw, 3,239 bytes compressed. Same check for the other two: `check.txt` 3,964 / 551 and `hook-logs.txt` 5,299 / 559.

**Evidence:** `914 lines, max 283, total 110422` (awk over `run-all.txt`), with 30 `== ` blocks.

What this costs:
- Git stores the file zlib-compressed, so the history cost is a few KB.
- The pr-prep size gate already leaves out `runs/` (`test/pr-prep-size-gate.bats:54`, "step 1a's command counts code but not docs/, runs/ or test/skills/*/output/").
- The real cost is review: the diff passes 100 KB, which moved this review pass to self-read delivery.

The file is the research doc's primary evidence: line-cited by the fact-check, and the record the "same verdict on every line" comparison across passes is made against. Trimming it would weaken what it is for.

**Recommendation:** No change. If later probe units grow it a lot, consider committing it gzipped or keeping only the first 70 columns the pass comparison uses. Do not trim this one.

#### 4. Re-run output lands in un-ignored `out/` and `tmp/` dirs under `runs/`

**Severity:** Informational
**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:30`, `:41`, `:103-105`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:12-13`
**Move:** Trace the memory lifecycle (on-disk growth)
**Classification:** Micro / Cold path
**Confidence:** Medium
**Legibility-target:** for-author
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
```
OUT=$H/../out/$NAME
...
cp "$T"/*.jsonl "$T"/*.log "$T"/driver.out "$T"/driver.err "$T"/cmds.json "$OUT"/ 2>/dev/null
```
`git check-ignore -v runs/edit-deny-probe-2026-12-15/out/x runs/edit-deny-probe-2026-12-15/tmp/x` printed nothing (rc=1).

The doc says "drop the suffix to run" (line 48). If someone does that in place, each pass writes 30 out dirs into `runs/edit-deny-probe-2026-12-15/out/` and makes `tmp/` there. Each out dir holds two snapshots, `api.jsonl`, `driver.jsonl` with the init tool list, and the settings. Each pass replaces the out dirs (`rm -rf -- "$OUT"`), so this does not grow without limit. But none of it is ignored, so a later `git add runs/` would commit it. A temp dir is left in `tmp/` only if `run-probe.sh` gets SIGKILL: the EXIT trap ran under `timeout`'s SIGTERM in the probe.

**Recommendation:** Add `runs/edit-deny-probe-2026-12-15/out/` and `tmp/` to `.gitignore`, or say in the doc to copy the harness to a scratch dir before running it.

#### 5. `driver.py` stops reading after `result` and waits 60 s with no handler (pre-existing, unchanged from Appendix A)

**Severity:** Informational
**Location:** `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:57-71`
**Move:** Trace the resource lifecycle
**Classification:** Micro / Cold path
**Confidence:** Low. It depends on Claude Code writing to stdout or lingering after `result`, which was not seen.
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
```
    elif t == "result":
        ...
        p.stdin.close()
        break
...
p.wait(timeout=60)
log({"kind": "exit", "code": p.returncode})
```

After `break`, nothing drains `p.stdout`. If `claude` writes more than a pipe buffer after `result`, or does not exit on stdin EOF, `p.wait` takes the full 60 s and raises `TimeoutExpired`. In that case the `exit` record is never logged, and the session's cost stays inside finding 1's 120 s limit. Fact-check Claim 12 found this file identical to the re-test's, so it is not new in this branch.

**Recommendation:** None needed for this unit. If the harness is reused, drain or close `p.stdout` before `wait`, and catch `TimeoutExpired`: kill the child and log `{"kind": "exit", "code": "timeout"}`.

## Endorsements

- `fakeapi.py` writes the port to `PORTFILE + ".tmp"` and `os.replace`s it into place, so `run-probe.sh`'s `test -s "$T/port"` poll cannot read a partial port. The wait is capped at 50 × 0.1 s, and then `PORT=$(cat ...) || exit 1` fails closed, so a fake API that fails to start costs at most about 5 s and aborts the run. [read: runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt:132-135, runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:66-69]
- `snap.py` does not follow directory symlinks, so the fixture links back into the config dir (`proj/cfg-link`, `proj/sk`, `home/lnk-dir`) do not double the walk or loop it. Reads are capped at 80 characters per file. [fact-check: claim 5 — Verified (states "`snap.py` does not follow links")]
- Every session runs under two nested timeouts (inner 120 s on the driver, outer 250 s on `run-probe.sh`), and an outer kill still runs the EXIT trap that stops the fake API and removes the temp dir. [unverified — submitted as claim: checked only on a bash analogue, not on `run-probe.sh` itself]
- The `claude` stderr goes to a file (`2> "$T/driver.err"`), not to a pipe `driver.py` would have to drain, so stderr cannot fill a pipe and block the session. [read: runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:95-99, runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:23-24]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A hung session costs 120 s and does not abort; worst case about 60 min, against "under a minute" | Low | `harness/run-probe.sh.txt:95-106`, `harness/run-all.sh.txt:17-20` | High (control flow) / Low (how likely) |
| 2 | `check.py` snapshot diff is O(B·A) list membership | Informational | `harness/check.py.txt:28-31` | Medium |
| 3 | `run-all.txt` 111,336 B raw / 3,239 B gzip: costs review context, not repo size | Informational | `results/run-all.txt` | High |
| 4 | Re-run `out/` and `tmp/` under `runs/` are not ignored | Informational | `harness/run-probe.sh.txt:30,41,103-105`, `harness/run-all.sh.txt:12-13` | Medium |
| 5 | `driver.py` 60 s `wait` with undrained stdout and no handler (pre-existing) | Informational | `harness/driver.py.txt:57-71` | Low |

## Overall Assessment

The performance side is fine for what this is: a cold research harness run by hand, with inputs fixed by command files of at most 37 entries. No finding blocks the merge.

The one worth a small edit is finding 1. A hang can neither abort the run nor show up in it, so a broken `latest` would turn the promised one-minute re-check into an hour of normal-looking output. It is a few lines in `run-probe.sh`, and it also lets the "under a minute" claim be measured, which it has not been (fact-check Claim 18). Findings 2-5 are optional hardening for when the harness is reused.

The committed results are large raw but compress about 34× (111,336 / 3,239 bytes). They are the evidence the doc rests on, so keeping them is right. No profiling is needed. A single timed `run-all.sh` pass would settle the one baseline the doc states.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/performance-review-2026-12-15-edit-deny-untested-cases.md, structured per the performance-reviewer skill.
- Answered: yes. I covered all the areas the brief named: port wait, timeouts, fakeapi per-request work, `snap.py`'s walk, the `summarize`/`check` scans, 30 sequential sessions, and results size.
- Out of scope: correctness of the verdicts and the counts (fact-check Claims 1, 20-22). `summarize.py`'s 220-character truncation (Claim 19) is a display question, not a performance one. Running the harness itself, which needs a live `claude` session (forbidden by the brief).
- Escalate: finding 1, if the author wants the re-run to fail fast. Otherwise nothing.
- Decisions I made: I treated every path as cold, because it is a manual research tool, so the severity cap is Low. I counted the doc's "under a minute" as untimed, following fact-check Claim 18, so all timing findings are speculative.
