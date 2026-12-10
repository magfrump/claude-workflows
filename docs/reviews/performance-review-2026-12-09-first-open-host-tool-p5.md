Commit: 1fd5b8e8

# Performance Review — feat/first-open-host-tool (final confirming pass, 1fd5b8e8)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 1fd5b8e8: `devcontainer-config/cc-first-open.sh` (397 lines), `test/cc-first-open.bats`, research docs, one failure-pattern row
**Date:** 2026-12-09
**Based on:** Stage 1 code-fact-check, three replicates merged (brief `critic-final3-brief.md`); this unit's earlier performance reports (`-p1`, `-p2`, `-p4`); override-log rows dated 2026-12-07 and 2026-12-09 (A9, A15, C3, C14, C20 not re-raised)

## Data Flow and Hot Paths

The tool is not wired on main (fact-check: verified by execution). Once the second unit wires it, `fo_launch` runs once per `cc-isolated` launch and `fo_trust` once per acknowledgement, on the host, before the container starts. Every path is therefore **cold**, but it **blocks a latency-sensitive operation** (the owner waits at the launch), which is the hot-path gate's escalation case.

Cost shape at 1fd5b8e8, on the owner's checkout (`/workspace`, 194 matched paths, 34 counted, none refused), this critic's probes, bfs 4.1.1, bash 5.2:

1. **Main walk** (`fo_scan`, `:229-235`): one `find` with `-ipath`/`-iname` case folding and the `[! -~]` range. 1.47-1.57 s under a caller locale of `C`, 3.47-4.14 s under `C.UTF-8` (three runs each, identical match lists).
2. **Depth walk** (`:238`): 0.40-0.41 s in either locale (no pattern matching).
3. **Per-file loop** (`:248-285`): `fo_rec` (readlink, stat, sha256sum), and in the generic arm `awk`/`grep`, about 6.7 ms per counted file (pass-4 measurement). The generic arm's test at `:267` gained a second extglob (`*/.mcp.j*([!/])on`) and now runs on `${p,,}`.
4. **Whole `fo_check`**: 2.7 s with `LANG=C`, 5.0-5.8 s with `LANG=C.UTF-8` (LC_ALL unset), same digest `45d3a6dd8832…`.

What changed since the pass-4 performance critic: commit 1fd5b8e8 added `LC_ALL=C` to `fo_scan`'s `local` list (`:226`), lowercased the path for the non-ASCII extglob, and added the `.mcp.j*on` extglob (`:267`). Finding 1 comes from the first change.

## Findings

#### 1. `local LC_ALL=C` does not reach the walk's `find`, so the walk, about 60% of the launch check, runs 2.3-2.8× slower under a UTF-8 host locale

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:226` (the `local`), `:229-235` (main walk), `:238` (depth walk), and the per-file `grep`/`awk`/`jq` children at `:270`, `:276`, `:278`, `:280`, `fo_jq`
**Move:** Find the work that moved to the wrong place / price the deployment environment (host locale is an input)
**Classification:** Micro (constant factor per visited path, ×2.3-2.8) / Cold path that blocks the launch, over the whole checkout (escalated as hot)
**Confidence:** High (mechanism and timing measured with bfs here) / Medium (the factor with the host's own `find`, which was not measured)
**Baseline:** main walk 1.47-1.57 s with caller `LANG=C` against 3.47-4.14 s with `LANG=C.UTF-8` (LC_ALL unset), three runs each, 444k-path owner checkout, this critic's probe 2026-12-09 at 1fd5b8e8. Whole `fo_check`: 2.7 s against 5.0-5.8 s.

The fact-check found that `local LC_ALL=C` does not export the variable when the caller has not exported LC_ALL (reproduced: a child of `g() { local LC_ALL=C; env; }` sees no LC_ALL; with an exported caller LC_ALL it sees `C`). So the `find` processes, and the per-file `grep`/`awk`/`jq`, use the host locale. Under a UTF-8 locale the walk's `-ipath`/`-iname` matching (multibyte case folding over every visited path) costs 2.3-2.8× more on the owner's checkout. The match list is the same in both locales there. The launch check goes from 2.7 s to 5.0-5.8 s. The 60 s `FO_TIMEOUT` on the walk is also reached on a checkout 2-3× smaller than under `C`. Past that point settings are off at every launch with no way to acknowledge. A typical host exports `LANG=*.UTF-8` and leaves LC_ALL unset, which is the slow case. The fact-check's planned correctness fix (pin the walk's locale) also recovers this time. The two concerns share one fix.

**Recommendation:** Change `:226` to `local list err rc p d deep; local -x LC_ALL=C` (the `-x` exports the local to every child of `fo_scan` and restores the caller's value on return). **0 lines** added: tool stays 397, unit 800. Probed on a scratch copy: 25/25 bats cases pass under `LANG=C.UTF-8`, the owner's checkout keeps the same digest (34 counted, none refused), and `fo_check` drops from 5.0-5.75 s to 3.39-3.42 s under `LANG=C.UTF-8`. The fact-check's alternative, an `LC_ALL=C` prefix on both `timeout … find` calls, also costs 0 lines and gets the walk's share (about 2-2.5 s). It leaves `grep`/`awk`/`jq` on the host locale, which matters little for speed. Re-measure with the host's `find` (GNU findutils, if that is what the host has) at the owner's host check. The 2.3-2.8× factor is bfs's.

#### 2. Test 12's `FO_TIMEOUT=1` also bounds both walks, so a walk slowed by load fails the test with the walk's message, not the deadline's

**Severity:** Low
**Location:** `test/cc-first-open.bats:215-223`; `devcontainer-config/cc-first-open.sh:236-239`
**Move:** Find the contention point (test under a loaded host)
**Classification:** Micro (fixed cost per run) / Cold (test suite only; no runtime effect)
**Confidence:** Low (mechanism read from code; the load failure was not reproduced)
**Baseline:** no baseline available — flagged as speculative

The fact-check saw test 12 fail once in a full-suite run under load and pass 9/9 alone. In that case `FO_TIMEOUT=1` sets the per-file deadline the test means to exercise. It also sets `timeout 1` on the main walk and the depth walk (`:229`, `:238`). If either walk, or the `timeout`/`find` startup, takes over 1 s on a loaded host, `fo_scan` sets "the walk took longer…" or "the depth walk failed or took longer…" and returns before the loop. Settings stay off, which is correct. But the test's `grep -q 'reading the matched files took longer…'` fails. The deadline path itself is deterministic: `fo_jq` is stubbed to `sleep 2` against `FO_END = SECONDS + 1`. So this message mismatch is the likely flake mechanism. Under a UTF-8 locale (finding 1) the walk takes longer, which makes the mismatch more likely. Test 13 (`:225`) has the same shape.

**Recommendation:** When a failure is seen, print `$OUT` (`|| { cat "$OUT"; return 1; }`) to confirm which message fired, which costs about +2 test lines (unit to 802). Alternatively, accept it as a known load-sensitive case: the research doc already calls cases 12 and 13 load-sensitive. A tool-side knob that separates the walk's timeout from the read deadline would cost a tool line the file does not have.

## Endorsements (evidence-gated)

- With `local -x LC_ALL=C`, the owner's checkout keeps its digest and count (34 counted, none refused, digest `45d3a6dd8832…`) and the suite passes 25/25 under `LANG=C.UTF-8` [unverified — submitted as claim: this critic's run on a scratch copy of the tool with that one-token change; not run against the branch itself].
- The new `.mcp.j*([!/])on` extglob at `:267` stays within override row C20's envelope. Realistic paths (under 100 characters) take 0.05-0.06 ms per call, about the same as at bee9faa8. A pathological 1,884-character path of 40 `.claude/.mcp.jxxx…` segments takes 14.0-14.6 ms against 7.5-8.0 ms before, about 2× the pass-4 worst case, still cut off by the per-file `fo_due` [unverified — submitted as claim: this critic's 10-call microbenchmark, bash 5.2, under `C` and `C.UTF-8`].
- The FO_TIMEOUT deadline still applies before each matched file, each settings record and each named script, with a final `fo_due` after the loops. 1fd5b8e8 did not touch those lines [read: devcontainer-config/cc-first-open.sh:221, :193, :250, :287, :292].
- The owner's checkout at 1fd5b8e8 scans as 34 counted, none refused [fact-check: Stage 1 "the owner's checkout 34 counted, none refused" — verified by execution].

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `local LC_ALL=C` is not exported, so `find` (and `grep`/`awk`/`jq`) run in the host locale: walk 1.5 s → 3.5-4.1 s, launch check 2.7 s → 5.0-5.8 s under C.UTF-8; 0-line fix `local -x LC_ALL=C` | Medium | `devcontainer-config/cc-first-open.sh:226`, `:229-238` | High (bfs) / Medium (host find) |
| 2 | Test 12 (and 13): `FO_TIMEOUT=1` also times both walks, so a walk slowed by load fails with the walk's message, not the deadline's | Low | `test/cc-first-open.bats:215-223`; `devcontainer-config/cc-first-open.sh:236-239` | Low |

## Overall Assessment

The tool's performance posture is unchanged in shape. It is a once-per-launch host check, bounded by FO_TIMEOUT, FO_MAX_FILES, FO_MAX_READ and per-match caps, and it fails closed on every overrun. The deferred A15 and A9 populations are as recorded. The one finding worth acting on before merge is finding 1. The pass-4 locale fix pins only bash's own matching, not the `find` walk that dominates the launch check. Under a typical UTF-8 host locale that walk costs about 2.5× more. Exporting the local (`local -x LC_ALL=C`) fixes the fact-check's correctness concern and recovers about 2-2.5 s per launch on the owner's checkout, for 0 lines. It was probed here with 25/25 cases passing and the same digest. Finding 2 concerns test reliability only. The one measurement still owed is the walk's locale factor with the host's own `find`, which belongs at the owner's host check.
