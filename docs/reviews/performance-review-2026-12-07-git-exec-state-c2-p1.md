# Performance Review — feat/git-exec-state-c2 (pass 1)

**Scope:** `git diff e9e38cce..HEAD` (HEAD a0585514): scripts/lib/git-exec-state.sh, scripts/dev-cycle.sh section 7c and `--git-exec-baseline`, install.sh staging, test/scripts/git-exec-state.bats; enclosing devcontainer-config/cc-exit-scan.sh read for the snapshot's cost
**Date:** 2026-12-07
**Based on:** docs/reviews/code-fact-check-report-2026-12-07-git-exec-state-c2-p1.md (Claim 12: 6 s warm digest; the 42 s cold figure was not reproduced) plus probes run for this review (`/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/perf1/`)

## Data Flow and Hot Paths

`dev-cycle.sh` runs section 7c once per dev-cycle iteration (`scripts/dev-cycle.sh:811`). `--git-exec-baseline` runs only when an owner answers an entry. Section 7c works like this:

1. `ges_recorded` greps the cycle records until one holds a hash line. There are 36 records now, and the scan forks `realpath` plus `grep` for each one.
2. `ges_run` opens a subshell, and `ges_load` runs `bash -n` on the 1,361-line scan and then sources it (8-9 ms measured).
3. `git_exec_snapshot` walks the **main checkout's whole working tree** with `find -P /workspace -mindepth 2 -name .git` (`cc-exit-scan.sh:995`). Then, for each of the 65 `.git` entries it finds, it walks that git dir, which takes a `find -type l` over the whole git dir and a `find -name HEAD` under modules/ and worktrees/. It also forks `git config --list` (`_snap_host_config`) and stat, sha256sum and `$(printf %q)` subshells for each record.
4. `ges_global` reads the global config.
5. One perl process filters and hashes the records, followed by `sort -u`, an awk split and `scan_diff`.

Measured on this host with a warm cache and a cwd under /workspace:

- /workspace holds 515,094 entries, 456,701 of them outside `.git` dirs.
- `external/` (benchmark clones) holds 439,197 entries, or 85% of the tree. Each `.worktrees/*` checkout holds about 6,100 entries (53,725 across 10), and the embedded git dirs hold 57,607.
- The snapshot produced 606 raw records and kept 542.
- Timings: `git_exec_snapshot` took 7.58 s and 5.31 s on two runs, `ges_global` under 0.01 s, the perl pass 0.01 s, and the bare `find -name .git` 0.55 s.
- The full digest at HEAD took 9.0 s and 7.9 s, so section 7c is about 60-70% of the digest's wall clock.
- On a fixture repo the size of the tests' repo, the snapshot takes 54-63 ms.

Path temperature: this is a **cold** path, once per iteration and unattended, with no request handler. It still sits on every iteration's critical path, and the tree it walks has no bound.

## Findings

#### 1. Section 7c's cost grows with everything in the main checkout, mostly data git exec state does not need

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:75-82` (`ges_snapshot` → `git_exec_snapshot "$ws" "$ws"`); the walk is at `devcontainer-config/cc-exit-scan.sh:995`
**Move:** What's the size of N? / Price the deployment environment
**Classification:** Macro (cost is O(working-tree entries) + O(embedded repos × per-repo forks)) / Cold path (once per iteration), escalated one step because it runs over large, unbounded data on every iteration
**Confidence:** High (timings measured; growth is read from the code)
**Baseline:** `git_exec_snapshot` took 5.31 s warm on /workspace (515,094 entries, 65 `.git` entries), probe `perf1/probe.txt`, 2026-12-07. The full digest took 7.9 s warm, up from roughly 2 s before 7c (inferred from the difference, not measured on base).

Each iteration pays a `find` over 456,701 non-git entries, 85% of them under `external/`. It then pays about 73 ms per embedded repo ((5.31 − 0.55) s / 65): a `git config --list` fork plus several stat, sha256sum and `$(…)` forks per record, and a second `find` over each embedded git dir. Together these add up to 57,607 entries that the first `find` already descended into, because it does not prune at `.git`. Nothing bounds either term. Each benchmark clone added under `external/` grows the walk, and each build-loop worktree adds about 6,100 entries and one more `.git` file to walk. The research doc's cold figure (42 s for the snapshot) is plausible for a cold cache at this size but unverified (fact-check Claim 12). An iteration after a container restart pays it. Nothing in the digest puts a time limit on the scan, so a slow or hung mount under /workspace would stall the whole digest rather than produce "NOT checked".

**Recommendation:** Keep the whole-tree walk. It is what catches an embedded repo anywhere, and pruning it is a security decision, not a performance one. The biggest gain is outside the code: memory already places the benchmark work (SWRBench) in a separate project, so moving `external/` out of the main checkout cuts about 85% of the walk. In code, consider wrapping the section in a `timeout` that yields "NOT checked — the scan did not finish in N s" (fail closed, like the other NOT checked lines). Pruning the first `find` at `.git` (`-name .git -prune`) would save the second visit of the 57,607 git-dir entries, about 11% of the walk, but it changes what the scan can see. Clear it with the security reviewer before doing it. Re-measure on the host with a cold cache before treating 42 s as the figure.

#### 2. The scan's temp dirs sit outside `ges_run`'s cleanup, so an aborted scan leaks one or two dirs per iteration

**Severity:** Low
**Location:** `scripts/lib/git-exec-state.sh:161` (`ges_run`), `:29`/`:35` (`ges_global`'s `mktemp -d`), `devcontainer-config/cc-exit-scan.sh:986`/`:1037` (`git_exec_snapshot`'s `mktemp -d` and its `rm -rf`)
**Move:** Trace the memory lifecycle
**Classification:** Micro (a bounded leak per event) / Cold path (once per iteration)
**Confidence:** Medium (read from code; the `set -u` death itself was execution-verified by the fact-check report, Claim on `ges_run ges_section`, line 243)
**Baseline:** no baseline available — flagged as speculative

`ges_run` removes only the dir it creates (`$d`). `git_exec_snapshot` and `ges_global` each call `mktemp -d` in the default `$TMPDIR` and remove their own dir only when the function returns. dev-cycle.sh runs under `set -euo pipefail`. An unbound variable, or a signal such as the iteration's timeout or a Ctrl-C, kills the subshell before those `rm -rf` lines run, so `_snap_tmp` stays behind. It holds the find lists and the `git config` outputs, a few KB to a few hundred KB at today's size. One such leak happens per affected iteration, and a persistent cause (a renamed local, as in the fact-check probe) leaks on every iteration until it is fixed. The fact-check also found the same death makes the section silent, which is the larger problem. This finding covers only the residue.

**Recommendation:** In `ges_run`'s subshell, set `TMPDIR="$d"` and export it (`( export TMPDIR="$d"; "$1" "$2" "$d" )`), so every nested `mktemp -d` lands under `$d` and the existing `rm -rf -- "$d"` collects it whatever way the subshell exits.

#### 3. The test suite pays the whole digest for every case

**Severity:** Informational
**Location:** `test/scripts/git-exec-state.bats:27-32` (`sec`), `:82-86` (25-case loop); every digest run in `test/scripts/dev-cycle.bats` and its siblings
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path (test time only)
**Confidence:** High
**Baseline:** `bats test/scripts/git-exec-state.bats` took 33 s wall clock for 8 tests (run 2026-12-07, `perf1/bats.out`). Section 7c on a fixture repo took 54-63 ms (`perf1/p2.txt`).

Test 2 runs `bash "$DC"`, the whole digest, once per case after a `cp -a` restore, so 25 runs plus `accept`. Most of the 33 s is digest work that has nothing to do with section 7c. Separately, every existing digest test (about 55 runs in dev-cycle.bats alone) now pays about 60 ms for 7c over its fixture, which adds roughly 3-4 s to the suite. That is acceptable as it stands. The tests deliberately exercise the digest's real call path (CLAUDE.md: "Test a check in its real default position").

**Recommendation:** None required. If suite time becomes a concern, keep a few cases end-to-end and drive the rest of test 2's loop through `ges_run ges_section` with the lib sourced.

## Endorsements

- Records are filtered, hashed and rewritten in one perl process over all records, not one fork per record. That pass took 0.01 s on 606 records. [read: scripts/lib/git-exec-state.sh:42-82]
- The perl filter's nested loops cost O(records × candidate worktree dirs), and both factors are small here (606 × about 11). Growth is linear in worktree count, not quadratic in records. [read: scripts/lib/git-exec-state.sh:47-71]
- `_snap_cfg_hooks` caches each config's hooksPath and remote values by real path, so N worktrees that share one common config cost one `git config` read for that step, not N. [read: devcontainer-config/cc-exit-scan.sh:673-684]
- `ges_list` caps every printed list at 50 lines with a "… N more" line, so a first run on a large checkout does not flood the digest. [read: scripts/lib/git-exec-state.sh:97]
- `ges_recorded` returns at the first record that holds a hash line. Its cost is at most one `realpath` and one `grep` per cycle record. [read: scripts/lib/git-exec-state.sh:126]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Per-iteration walk of the whole main checkout (85% `external/`), no time limit; 5.3 s warm, about 60-70% of the digest | Medium | `scripts/lib/git-exec-state.sh:75-82`, `cc-exit-scan.sh:995` | High |
| 2 | Scan temp dirs outside `ges_run`'s cleanup leak on a `set -u`/signal death | Low | `scripts/lib/git-exec-state.sh:29,161`; `cc-exit-scan.sh:986` | Medium |
| 3 | Test suite runs the full digest per case (33 s file; about 60 ms added to every digest test) | Informational | `test/scripts/git-exec-state.bats:27-86` | High |

## Overall Assessment

The branch's own code is cheap. The lib adds one perl pass, a few awk and sort passes and a handful of forks, all under 0.1 s. All of the cost is the reused cc-exit-scan snapshot, which section 7c now points at the main checkout's whole working tree once per iteration. On this host that is 5-8 s warm, about two-thirds of the digest, and an unverified 42 s cold. It grows linearly with every file under /workspace and every embedded repo or worktree. Nothing in the code is the wrong complexity class, and nothing needs fixing before merge. Finding 1 is a capacity note for the owner: the largest lever is `external/`'s 439k entries, which belong elsewhere, and a `timeout` would turn a hung scan into the existing fail-closed "NOT checked" line. Finding 2 is a one-line hardening in `ges_run`. A cold-cache measurement on the host is still needed to settle the 42 s figure.
