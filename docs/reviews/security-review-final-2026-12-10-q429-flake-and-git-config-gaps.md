Commit: 38555170

# Security Review — test/q429-flake-git-config-gaps (final pass)

**Scope:** `git diff f54fe7db..38555170 -- test/ docs/working/` (test/scripts/board.bats, test/cc-isolated-functions.bats, test/hooks/hermetic-git.bats, docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md)
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report-final-2026-12-10-q429-flake-and-git-config-gaps.md (k=3 merged); threat model H1/S1 from docs/constraints.md on main, as quoted in the brief

The branch is test-only. It changes no enforcement file, no file under `scripts/`, `hooks/` or `devcontainer-config/`, and no line of docs/constraints.md.

## Trust Boundary Map

```
B1: [caller's git env: GIT_CONFIG_GLOBAL/SYSTEM, NOSYSTEM, hooksPath] → [pin_hermetic_git (test/hooks/hermetic-git.bash)] → [fixture git commands in a suite]
B2: [planted hooks in the checkout (.git/hooks, .githooks)]          → [git_exit_scan / git_exec_snapshot (cc-exit-scan.sh)] → [scan verdict + "ran/" marker oracle]
B3: [board.sh writes through a symlink into out/]                     → [ls -lR --time-style=+%s.%N before/after + cmp] → [test verdict "nothing lands through it"]
B4: [test-built shell text (TEST_TMPDIR, $T paths)]                   → [printf into shim / hook scripts] → [/bin/sh execution in the test]
```

| Label | Source | Mutability | Trust (per sink) |
|---|---|---|---|
| S1 | Caller's global/system git config and env (owner host shape) | runtime-mutable (owner/agent can write ~/.gitconfig) | UNTRUSTED toward exec sinks (hooksPath, fsmonitor); the cases construct it as a test-owned file, so inside the cases it is a fixture |
| S2 | Hooks planted under `$SCAN_WS/.git/hooks` and `.githooks` | test-built per case | UNTRUSTED toward exec (the scan must name, never run them; `ran/` checks this) |
| S3 | `TEST_TMPDIR` (from `mktemp -d`) and `$T` (`BATS_TEST_TMPDIR`) | deploy-time (from TMPDIR) | trusted for path construction; interpolated into script text (see B4 row of the sweep) |
| S4 | `ls -lR` output of `$BATS_TEST_TMPDIR/out` | request-time (per listing) | oracle data only; no exec sink |

Prose: the diff adds no production boundary. It adds tests that exercise B1 (the pin keeps an owner's global hooksPath from running a hook in a fixture) and B2 (the exit scan still names a `.git/hooks` plant under an absolute global hooksPath, and reads system config when git does). B3 is a test oracle whose format changed from clock-relative to epoch-with-nanoseconds, which strictly adds information. B4 is pre-existing script-generation style, copied for the network shims.

## Findings

No findings.

## Untested bypass candidates

Move #11 applied to the one guard-like oracle the diff modifies (B3, the listing comparison) and to the two new scan/pin assertions (B1, B2). Every candidate below was dispositioned by trace or execution; none is left untested, but they are recorded here so the dispositions are auditable.

| Candidate | Guard | Disposition |
|---|---|---|
| A create-then-delete directly in `out/` (top-level mtime is not part of `ls -lR out`) | B3 | **Tested** (executed in scratch: top-level create+delete leaves the listing identical; the same in a subdirectory changes it). Not reachable here: in all three cases every planted symlink points at an entry *inside* `out/` (`out/log`, `out/heads`, `out/ab`, `out/p`, `out/d`, `out/x`), never at `out/` itself, so a write through a symlink lands in a listed entry or a listed subdirectory. |
| A write that keeps size and restores mtime | B3 | Traced: needs a deliberate `touch -d`/`utimensat` by the writer; out of scope (constraints S1: hostile writer). Unchanged by this diff; the old format hid strictly more. |
| A same-size rewrite within one timestamp tick, or after a clock step back | B3 | Traced: the second listing now prints `%s.%N`; a write after the before-listing gets a new mtime, which differs at nanosecond precision even after a backward step (the step yields an earlier, still different value). Only an exactly equal ns value would hide it. |
| Env set in one C4 case leaking into later cases (`export GIT_CONFIG_GLOBAL`, `unset GIT_CONFIG_NOSYSTEM`) | B1 | Traced: bats runs each `@test` in its own process; hermetic-git.bats wraps both halves in `( … )` subshells. |
| Unsetting `GIT_CONFIG_NOSYSTEM` reaching the runner's real `/etc/gitconfig` | B1/B2 | Traced: `GIT_CONFIG_SYSTEM` is exported to the test-owned file (cc-isolated-functions.bats diff line 164) before the `unset` (line 173), so git reads the fixture, not the host file. |
| The scan running the planted hook instead of naming it | B2 | Executed: both C4 scan cases assert `[ -z "$(ls -A "$TEST_TMPDIR/ran")" ]`; all three C4 cases pass at 38555170. |

## Endorsement Claims

- **Claim:** The new hermetic-git.bats case fails when the pin stops overriding the caller's global config, so it binds B1 for the absolute-hooksPath shape.
  **Location:** `test/hooks/hermetic-git.bats:195-227`, `test/hooks/hermetic-git.bash:42`
  **Evidence:** executed
  **Verified:** case passes at 38555170 (this review's run, TMPDIR in scratch); the fact-check's mutant (helper without `GIT_CONFIG_GLOBAL=/dev/null`) fails it.
  **Not verified:** the pin's second copy in `test/lib/build-loop-fixtures.bash:15-16` under the same shape (pass-1 F2, deferred as rubric C2).
  **route: code-fact-check**

- **Claim:** The exit scan names a hook planted in `.git/hooks` while an absolute global `core.hooksPath` is in effect, without running it, and the case's `--show-scope` precondition shows git sees the global setting.
  **Location:** `test/cc-isolated-functions.bats:139-155`
  **Evidence:** executed
  **Verified:** case passes at 38555170; fact-check mutant (scan skipping `.git/hooks` under a global hooksPath) fails it.
  **Not verified:** a global hooksPath set through an `include`/`includeIf` in the global file rather than directly.
  **route: code-fact-check**

- **Claim:** The scan reads a `GIT_CONFIG_SYSTEM` file's relative hooksPath once `GIT_CONFIG_NOSYSTEM` is unset, and the pin keeps it out.
  **Location:** `test/cc-isolated-functions.bats:157-182`; `devcontainer-config/cc-exit-scan.sh:612` (`(cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list)`)
  **Evidence:** executed
  **Verified:** case passes at 38555170; fact-check mutant (`--global` only at :612) fails the unpinned half.
  **Not verified:** a system file that sets an *absolute* hooksPath outside the checkout (the walked-inside-checkout path is the one exercised).
  **route: code-fact-check**

- **Claim:** The three board.bats listing pairs compare epoch-nanosecond mtimes, which a backward clock step does not reformat.
  **Location:** `test/scripts/board.bats:451-454, 596-599, 621-623`
  **Evidence:** executed
  **Verified:** the three cases pass at 38555170; scratch probe confirmed the format exposes a subdirectory create+delete.
  **Not verified:** the reported 2% flake rate's disappearance beyond the author's 120 recorded runs (unverifiable tallies per fact-check).

## Primitive sweep

Primitive: generated shell script text (printf of a path into an executed `#!/bin/sh` file)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/cc-isolated-functions.bats:132` (`net_shims`) | S3 `TEST_TMPDIR` | `"%s"` quoted in the script | cleared — `mktemp -d` path, deploy-time; a `"` or `$` in TMPDIR is an operator choice, not reachable input |
| `test/hooks/hermetic-git.bats:205` (netshim) | S3 `$T` | `"%s"` quoted | cleared — same reason |
| `test/hooks/hermetic-git.bats:209` (owner post-commit hook) | S3 `$T` | `"%s"` quoted | cleared — same reason |
| `test/cc-isolated-functions.bats:1641` (`plant_hook`, pre-existing, not in diff) | S3 `TEST_TMPDIR` | unquoted `%s` | cleared — unchanged by this diff; listed for completeness |

Primitive: process exec of git hooks (hooksPath sink)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hermetic-git.bats:216` (control commit) | S1 fixture owner config | none, by design | cleared — the control is meant to run the test-owned marker hook |
| `hermetic-git.bats:223` (pinned commit) | S1 | `pin_hermetic_git` | cleared — asserts no marker |
| `cc-isolated-functions.bats:150, 169, 177` (`git_exit_scan`) | S2 | scan's own `core.hooksPath=/dev/null` | cleared — `ran/` asserted empty |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings | — | — | — | — |

## Overall Assessment

This is a test-only change that strengthens existing guards without touching their logic: the board oracle now has nanosecond precision, and three new cases pin the pin (B1) and the exit scan (B2) against the owner's real host shapes, each shown by mutant to bind. I found no security issue within the code paths read and executed. Pass-1's F1 (no `--show-scope` precondition) is fixed at `cc-isolated-functions.bats:147`. Pass-1's F2 (the copy of the pin in `test/lib/build-loop-fixtures.bash` is not run under the owner shape) is still an open coverage gap, filed as rubric C2 outside this brief. It is not a security finding, because that copy sets the same three overrides. All endorsement claims are `Evidence: executed` and name their `Not verified` hop, so this change is safe to merge as far as security is concerned.

Legibility-target: owner reading the final rubric; every claim above cites the file:line and the run or mutant behind it.

## Goal-Alignment Note

- **Goal:** final confirming review pass on a test-only branch before self-merge.
- **Alignment:** aligned. No findings; the security-relevant intent (C4 gaps I1/I2 closed with binding cases, the flake fixed without weakening the "nothing lands" oracle) is met.
- **Out of scope / deferred:** pass-1 F2 / rubric C2 (build-loop-fixtures pin copy under the owner shape), left to the dev cycle as the research doc records.
