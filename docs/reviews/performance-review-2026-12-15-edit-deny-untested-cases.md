Commit: f19a5334

# Performance Review: research/edit-deny-untested-cases (final confirming pass)

**Scope:** `git diff main...HEAD` on `research/edit-deny-untested-cases` (HEAD f19a5334), self-read. Under review: the research doc, `runs/edit-deny-probe-2026-12-15/harness/*.txt` and `results/*.txt`. The `docs/reviews/` files are this loop's records, read as evidence only.
**Date:** 2026-12-15
**Based on:** this pass's Stage-1 fact-check, k=3 (`docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-15-edit-deny-untested-cases.md`), and the pass-1 rubric (`docs/reviews/code-review-rubric-2026-12-15-edit-deny-untested-cases.md`, rows C5-C9 and C13).

## Data Flow and Hot Paths

Since pass 1 (bcc931ae), only the research doc changed (`git diff --stat bcc931ae HEAD`: `runs/` unchanged, the doc +20/-17). So pass 1's data-flow analysis still holds:
- `run-all.sh` runs 30 sessions one after another.
- Each session is a `mktemp -d`, fixtures, a snapshot, `fakeapi.py` and `driver.py` → `claude -p` under `timeout ${QPP_TIMEOUT:-120}`, then a second snapshot, a copy into `../out/NAME`, and the EXIT trap.
- Inputs are fixed by the command files, at most 37 calls per session.

**Path temperature: cold for everything.** A person runs the harness by hand, and nothing calls it (fact-check r2 Claim 37 / r3 Claim 35: no caller). Every severity below is therefore capped at Low.

**Baseline:** none was measured. The doc's "under a minute here (wall clock, not recorded)" (`:61`) is Unverifiable in the fact-check (r2 Claim 15b, r3 Claim 15). So every timing statement below is speculative.

This pass has two jobs:
1. Check that pass 1's performance dispositions are stated accurately in the doc.
2. Look for anything pass 1 missed in the unchanged harness.

**Pass-1 dispositions, checked against the doc at f19a5334:**

| Rubric row | Disposition | In the doc? | Verdict |
|---|---|---|---|
| C5: a timed-out session exits 0, the run goes on, and a stalled release costs about 60 min | Fixed: stated in Limits | `:68` "A session that hits its `timeout` still lets `run-all.sh` go on" | **Partly.** The control flow is stated (fact-check r2/r3 Claim 18 Verified, executed). The cost of up to 120 s per session is not stated, and `:185` still gives the owner "about a minute" with no qualifier. See finding 2 |
| C6: quadratic list membership in `check.py`/`summarize.py` | Won't-Fix | not needed | Accurate: inputs are bounded by tens of fixture lines and ≤ 37 calls |
| C7: `run-all.txt` is 111 KB | Won't-Fix | not needed | Accurate: `results/` is unchanged since pass 1's measurement |
| C8: a run in place writes untracked `out/` and `tmp/` into `runs/` | Fixed: Method says to run from a copy | `:61` "from a copy of the harness dir made as in steps 1-3 … (a run in place would write untracked `out/` and `tmp/` dirs into `runs/`)" | **Accurate** (see Endorsements) |
| C9: `driver.py` waits 60 s after the result with no handler | Won't-Fix: byte-identical to Appendix A | not needed | The Won't-Fix stands. Its premise, pass 1's "the session's cost stays inside finding 1's 120 s limit", is true for wall-clock time but not for the process. See finding 1 |
| C13: outer `timeout 250` fires first, leaving orphans | Fixed: stated in Limits | `:68` "the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s); stop them by PID" | **Accurate** (r1 Claim 11, r2 Claim 19 and r3 Claim 18 Verified, executed on stand-ins) |

**Probe** (scratch dir `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-final/perf/`, inside a `mktemp -d`; no `claude` was run; the one child left over was stopped by PID and confirmed gone):
- A: a `driver.py`-shaped parent runs `Popen(["sleep","30"])`, closes stdin and calls `p.wait(timeout=1)`, all under `timeout 5`. Output: `inner rc=1`, `elapsed=1s`, `child 1065791 still alive after timeout returned` with `PPID 1`, and `subprocess.TimeoutExpired: Command '['sleep', '30']' timed out after 1 seconds`.
- B: a `set -u` script runs `timeout 1 sleep 5`, then echoes. Output: `inner: 124`, `script rc=0`. This re-confirms C5's control flow.

## Findings

#### 1. A second orphan path not in Limits: if `claude` lingers after the result, `driver.py`'s own 60 s wait raises and leaves it running with no bound

**Severity:** Low
**Location:** `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:23-24`, `:61-71`; `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:95-100`; `docs/working/research-2026-12-15-edit-deny-untested-cases.md:68`
**Move:** Trace the resource lifecycle
**Classification:** Macro (an unbounded process lifetime, at most one per session) / Cold path (manual research run)
**Confidence:** High for the mechanism (read, plus probe A). Low for how likely it is: not observed, and no stored file records whether `claude` exited promptly.
**Legibility-target:** for-author
**Baseline:** no baseline available — flagged as speculative

**Evidence** (`driver.py.txt`):
```
p = subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                     text=True, bufsize=1)
...
        p.stdin.close()
        break
...
p.wait(timeout=60)
log({"kind": "exit", "code": p.returncode})
```
**Evidence** (`run-probe.sh.txt`):
```
  timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py" "$T/driver.jsonl" -- \
...
echo "driver exit: $?" >> "$T/driver.err"
```
**Evidence** (research doc `:68`): "If `run-all.sh`'s outer `timeout 250` fires before a session's own `timeout`, the trap removes `T` but the inner `timeout` and the session survive, re-parented, for up to `QPP_TIMEOUT` (120 s); stop them by PID"

Here is the path:
- Suppose `claude` does not exit within 60 s of stdin EOF after its `result`.
- `p.wait(timeout=60)` raises `TimeoutExpired`, and `driver.py` exits 1 without killing its child.
- `timeout`'s watched process has exited, so `timeout` returns 1 and never signals its process group.
- `claude` is re-parented to PID 1 (probe A: `PPID 1`). The EXIT trap then removes `T` under it.

Unlike the outer-timeout case in Limits, no `timeout` bounds this process. It lives until `claude` exits on its own, with its `HOME` and config dir deleted. A pass could leave up to 30 of them.

This does not reach the wall clock, which stays inside 60 s per session, so pass 1's finding 5 was right on time. It does reach process lifetime, and the Limits line names only the other orphan path. The code is pre-existing (byte-identical to Appendix A, fact-check Claim 6/12), so C9's Won't-Fix on the harness stands.

**Recommendation:** Keep the harness as is. Add one clause to the Limits bullet, for example: "…and if `claude` outlives `driver.py`'s 60 s post-result wait, it is left running with no timeout; check `ps` after a pass." If the harness is reused, `p.kill()` in a `TimeoutExpired` handler closes the path.

#### 2. C5 is stated as control flow but not as cost; the owner-facing "about a minute" has no qualifier

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:61`, `:68`, `:185`
**Move:** Asymptotic behaviour: degrades gracefully or hits a cliff
**Classification:** Macro (sessions × timeout) / Cold path
**Confidence:** High (read; fact-check r2/r3 Claim 18 Verified for the control flow; r2 Claim 15b / r3 Claim 15 Unverifiable for the timing)
**Legibility-target:** for-author
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
- `:61` "30 sessions, under a minute here (wall clock, not recorded)."
- `:68` "A session that hits its `timeout` still lets `run-all.sh` go on"
- `:185` "`runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt` can re-check it by hand in about a minute, but nothing runs it"

Pass 1's C5 was about cost: up to 120 s per hung session, about 60 min for 30. The fix states that the run goes on, but not what that costs. The owner-facing bullet at `:185` repeats the untimed figure without `:61`'s "not recorded".

One refinement to pass 1's wording ("normal-looking output"): a hung run would mostly be visible.
- A startup hang leaves no `api.jsonl`, and `summarize.py.txt:22` raises on the missing file.
- A hang mid-run prints `NO-RESULT` lines (`summarize.py.txt:49-50`).

So the open issue is the time, not invisibility.

**Recommendation:** Optional doc touch. At `:185` write "about a minute (untimed)". At `:68` add "each costing up to `QPP_TIMEOUT` (120 s)".

#### 3. The suggested asserting check would make this harness unattended and inherit findings 1-2

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:197`
**Move:** Find the work that moved to the wrong place (manual → unattended)
**Classification:** Micro (fixed per run) / Cold path today; it becomes a scheduled path if built
**Confidence:** Medium. The check is not built and has no brief.
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** no baseline available — flagged as speculative

**Evidence:** "turning `run-all.sh` into a check that fails (expected verdict per row, run on a `claude --version` change) would give their residual risk the detector it now lacks."

A per-row verdict comparison would catch a hang, because rows would be missing or show `NO-RESULT`. Three things would come with it, though:
- The harness's exit 0 on an inner timeout.
- Both orphan paths: Limits' outer-timeout case, and finding 1.
- A worst case of 30 × 120 s with no measured baseline to size the timeout against.

An unattended run makes these the default, not a footnote.

**Recommendation:** Nothing on this branch. If the dev cycle files that item, its brief should require three things: an inner timeout fails the run; no process outlives the run (kill the child on `TimeoutExpired`, `ps` check at the end); one timed pass to set `QPP_TIMEOUT` against a recorded baseline.

## Endorsements

- C8's copy procedure keeps re-run output out of `runs/`. `OUT=$H/../out/$NAME` and `mkdir -p ../tmp`, from `$W/harness` (interactive step 1, `mkdir -p "$W/harness" "$W/tmp" && cd "$W/harness"`), resolve to `$W/out` and `$W/tmp`. [read: runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:30, runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:12-13, docs/working/research-2026-12-15-edit-deny-untested-cases.md:170-171]
- The Limits statements on the no-fail re-run and on the outer-timeout orphans (C5's control flow, C13) match executed stand-ins. [fact-check: r2 Claim 18 — Verified; r2 Claim 19 — Verified; r3 Claim 18 — Verified]
- When the inner `timeout` itself fires (as opposed to finding 1's path), GNU `timeout` without `--foreground` signals its whole process group. So `claude`, which `driver.py` started in that group, is stopped together with the driver. [unverified — submitted as claim]
- The committed `results/` files are byte-unchanged since pass 1's size measurement (111,336 B raw for `run-all.txt`), so C7's Won't-Fix rests on a current number. [read: `git diff --stat bcc931ae HEAD` lists no `runs/` path]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A second orphan path: `driver.py`'s 60 s `wait` raises and leaves `claude` with no bound; Limits names only the outer-timeout path | Low | `harness/driver.py.txt:23-24,61-71`; `harness/run-probe.sh.txt:95-100`; doc `:68` | High (mechanism) / Low (likelihood) |
| 2 | C5 stated as control flow, not cost; `:185` "about a minute" has no qualifier | Informational | doc `:61`, `:68`, `:185` | High |
| 3 | The suggested asserting check would run the harness unattended and inherit 1-2 | Informational | doc `:197` | Medium |

## Overall Assessment

The performance posture is unchanged from pass 1 and fine for a cold research harness run by hand: bounded inputs, no hot path, and no finding that blocks the merge.

Of pass 1's six performance dispositions:
- C8 and C13 are stated accurately.
- C6, C7 and C9's Won't-Fix reasons hold.
- C5 is stated as control flow but not as cost.

The one new item is a second orphan path (finding 1). It is pre-existing and conditional on `claude` lingering after stdin EOF. Its cost is a stray process, not wall-clock time. One clause in Limits would state it, and the harness can stay byte for byte as it ran. No profiling is needed. A single timed `run-all.sh` pass would give the doc's only timing figure a baseline.

## Goal-Alignment Note
- Success criterion (verbatim): a markdown report saved to docs/reviews/performance-review-2026-12-15-edit-deny-untested-cases.md (overwrite the pass-1 file), structured per the performance-reviewer skill.
- Answered: yes. I checked the pass-1 dispositions C5-C9 and C13 against the doc at f19a5334, and re-read the unchanged harness for anything pass 1 missed.
- Out of scope: verdict correctness and the E3 guard-column wording (fact-check's Incorrect finding). Security of the harness. Running `claude`, which the brief forbids.
- Escalate: finding 1, if the author wants Limits to list every orphan path before merge. Otherwise nothing.
- Decisions I made: I treated every path as cold, so the cap is Low. I modelled finding 1 with `sleep` standing in for `claude`, so whether 2.1.347 ever lingers after stdin EOF is not shown. I did not commit, per the brief.
