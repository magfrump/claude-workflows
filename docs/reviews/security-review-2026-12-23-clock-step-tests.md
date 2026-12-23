Commit: d73da547

# Security Review — fix/clock-step-tests (test-only clock and same-size fixes)

**Scope:** `main...HEAD` at d73da547, six files under `test/` and `docs/`
**Date:** 2026-12-23
**Based on:** Stage 1 fact-check results in shared.md (21 verified, 4 mostly accurate, 1 unverifiable, 0 incorrect)

One changed pair of tests no longer catches a fault the old versions did: a frozen deadline clock in `cc-first-open.sh` (Finding 1, Low). I found no such loss in the installer or merge-gate tests I mutated. The worktree as I found it has an uncommitted edit to the research doc and an untracked fact-check report. Neither is mine, and I reviewed only the commit.

## Trust Boundary Map

```
B1: [checkout's .claude config, hooks]  → [fo_launch, fo_due deadline]    → [settings on or off for the launch]
B2: [repo content, install answers]     → [install.sh swap, prune]        → [owner's ~/.claude and its backups]
B3: [branch content, repo git config]   → [build-loop.sh fgit/--check/--merge/--start] → [default branch]
B4: [host checkout's HEAD]              → [release paste's id comparison] → [install.sh runs]
```

No boundary is added, moved or removed. The diff changes only what the tests of B1 to B4 would notice.

```
S1: bash SECONDS, real clock     — runtime-mutable — trusted for the deadline in production; replaced by a plain variable in two tests
S2: stub_date epoch and path     — code-constant   — trusted for exec and time (loop index; `command -v date`)
S3: fixture files, filter config — code-constant   — trusted for git commands run in a throwaway repo
S4: $HOME in the test sandbox    — code-constant   — trusted for `find -exec touch` (setup sets it to $S/home)
```

The tests take no outside input. What matters is whether the simulated clock and the changed fixture commit still exercise the guard.

## Findings

#### 1. The deadline tests no longer notice that the deadline's clock has stopped

**Severity:** Low
**Location:** `test/cc-first-open.bats:54-55`, used at `:218` and `:230`
**Boundary:** B1
**Move:** 11 (bypasses for a guardrail), 3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-author

Verbatim: `hold_clock() { unset SECONDS; SECONDS=0; }` and `slow() { SECONDS=$((SECONDS + 2)); }`. The tests supply both the clock and its movement, so nothing checks that `fo_due` reads a clock that runs by itself.

I put `local SECONDS=0;`, and separately `unset SECONDS; SECONDS=0;`, before `FO_END=$((SECONDS + FO_TIMEOUT))` in a scratch copy of `cc-first-open.sh`. Either change freezes the production clock, so a slow read of a hostile checkout is never cut off or reported as incomplete.

| Mutant | Old two tests | New two tests |
|---|---|---|
| `local SECONDS=0` | both fail | both pass |
| `unset SECONDS; SECONDS=0` | both fail | both pass |

With the `local` mutant, all 27 tests of the new `cc-first-open.bats` pass. `cc-first-open.sh` itself is sound today, and `cc-isolated.sh` never mentions `SECONDS`. This is lost regression coverage, not a live hole. That is why it sits below the Medium floor, which is for a property that can be violated now.

**Recommendation:** Check once, without sleeping, that the script reads bash's own `SECONDS`, which carries the integer attribute; a plain or `local` one does not. In the first deadline test, before `hold_clock`:

```bash
fo_jq() { printf '%s\n' "${SECONDS@a}" > "$TEST_TMPDIR/clk"; }; launch; grep -q i "$TEST_TMPDIR/clk"
```

I ran this: it passes on the intact script and fails on both mutants.

#### 2. `commit_all` now differs from `git add -A` for index-flagged files and sparse checkouts

**Severity:** Informational
**Location:** `test/lib/build-loop-fixtures.bash:276`
**Boundary:** B3
**Move:** 2 (implicit assumption)
**Confidence:** High (executed, git 2.39.5)
**Legibility-target:** for-author

Verbatim: `commit_all() { git add -A && git add --renormalize :/ && git commit -q --allow-empty -m "${1:-fixture}"; }`. In a probe:
- **`--assume-unchanged` files:** the new form commits an edit to one; the old form left it out. A future test that hides an edit this way and then calls `commit_all` would lose its hidden edit.
- **Skip-worktree files:** when every tracked file is marked so, the new form prints git's sparse-checkout refusal instead of committing. That is loud, not silent.
- **Clean filters:** they now run on unchanged tracked files too. A future "the filter ran, so the setup is in effect" check placed after a `commit_all` could be met by the fixture itself.

No current test in the fixture's suites is affected. The one `--assume-unchanged` use (`build-loop-orchestrator.bats:1476`) has no later `commit_all`. The filter tests either clear their marks after the last `commit_all` or make none once the filter is set.

**Recommendation:** Optional: one clause in the comment saying that it also stages `--assume-unchanged` edits and runs clean filters on every tracked file.

## Endorsement Claims

- **Claim:** With the gate's filter pinning disabled, the filter-driver tests fail under the new `commit_all` as they did under the old.
  **Location:** `test/lib/build-loop-fixtures.bash:276`
  **Evidence:** executed
  **Verified:** emptied `fgit`'s driver list in a scratch clone. The same six tests (three in check, one each in merge, dispatch and free) failed with both fixtures, and all six pass on intact code.
  **Not verified:** mutants of non-filter checks in `build-loop.sh`, such as the path floor.
  **route: code-fact-check**
- **Claim:** T8 catches the mtime-preserving leak the old T8 caught, and one it missed.
  **Location:** `test/install-host.bats:296-310`
  **Evidence:** executed
  **Verified:** a file dated 2025 left in `$HOME` fails both versions. The same leak with the parent directory's time put back passes the old and fails the new.
  **Not verified:** a leak outside `$HOME`, or one dated before 2002 with the parent's time restored.
  **route: code-fact-check**
- **Claim:** T38 catches this run's backup becoming a prune candidate, and T41 catches ordering by name.
  **Location:** `test/install-host.bats:794-812`, `:822-840`
  **Evidence:** executed
  **Verified:** old and new agree on both mutants. T38 alone misses name ordering in both versions. The new T38 also fails if the installer makes a `date` call the stub does not know.
  **Not verified:** two installs within one second, which neither version covers.
  **route: code-fact-check**
- **Claim:** The deadline tests still catch a limit that is one second or three times too long.
  **Location:** `test/cc-first-open.bats:215-239`
  **Evidence:** executed
  **Verified:** the first test fails on both mutants, old and new; the second passes on both, old and new.
  **Not verified:** removal of a single in-loop check, which the author reports neither version catches.
- **Claim:** The `b` to `bb` edits in the release-paste test give the paste the same kind of difference as before.
  **Location:** `test/scripts/build-loop-orchestrator.bats:724`, `:769`
  **Evidence:** read-static
  **Verified:** the paste compares `git rev-parse "HEAD:$p"` with `"M:$p"`, which are object ids. Only the directory entries' edits changed; the file entries already grew.
  **Not verified:** I did not run this test or mutate the paste; the author's run shows a removed refusal is still caught.

## Primitive sweep

Primitive: process exec / shell re-parse
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/install-host.bats:229` (generated `date` stub, `exec "%s" -d "@%s"`) | S2 | two-form `case`, else exit 2 | cleared: both values are fixture-made |
| `test/install-host.bats:799` (`env 'PATH="$HOME/../clock:$PATH"'`, re-parsed by `script -c`) | S4 | quoted inside the re-parsed string | cleared: static text, as `run_pty` already works |
| `test/install-host.bats:301` (`find "$HOME" … -exec touch -h`) | S4 | `$HOME` set in `setup()`; `-h` does not follow links | cleared: stays in the sandbox home |
| `test/lib/build-loop-fixtures.bash:276` (git runs clean filters) | S3 | throwaway repo, global and system config off | Finding 2 (Informational) |
| `test/scripts/build-loop-check.bats:288` (`bash -c` body) | S3 | static body, values as `$1` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Deadline tests pass when the deadline's clock is frozen | Low | B1 | `test/cc-first-open.bats:54` | High |
| 2 | `commit_all` stages hidden edits and runs filters more widely | Informational | B3 | `test/lib/build-loop-fixtures.bash:276` | High |

## Overall Assessment

The change adds no attack surface and touches no production or gate code, so H1 is not engaged. The most important thing to address is Finding 1, a one-line fix in place with no sleep. Without it, the branch's claim that nothing was loosened is not quite true for the two deadline tests. Finding 2 needs no change before merge. Beyond these there are no findings within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the security-reviewer skill, returned as your final message."
- **Answered:** the design review, and whether a changed test now lets through a fault it used to catch. Yes for the `cc-first-open` deadline pair. No loss found in T8, T38 or the six filter-driver tests. No loss is expected from reading the release-paste edits.
- **Out of scope:** the in-loop deadline checks no test covers, a gap that was there before; the uncommitted research-doc edit; whole-suite runs of the build-loop tests.
- **Escalate:** nothing needs a halt. Finding 1 needs the author's decision before merge, because the brief requires that no check be loosened.

Every probe ran under `timeout` in my scratch directory and none is still running. My last `git status` of the worktree showed only the two pre-existing entries named at the top.
