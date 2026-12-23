Commit: 041c6424

# Security Review: branch fix/parallel-shellcheck

**Commit:** 041c6424
**Scope:** `git diff main...HEAD` (041c6424), check 6 and its tests
**Date:** 2026-12-23
**Based on:** fc-summary.md, pass 1

**Result:** I found no path, by reading or by probing, where a listed file that failed lint or was not linted ends as a pass. Two findings: one Medium that predates this diff, and one Low.

## Trust Boundary Map

```
B1: [repo tree]                       → [find → shell_files]          → [files to lint]
B2: [shellcheck process] (moved)      → [$out/N.status, case on $rc]  → [pass/fail, FAIL]
B3: [TMPDIR, disk, process limit] (new) → [mktemp -d, redirects, fork] → [B2 evidence]
```

- S1: repo file names. Runtime-mutable; untrusted for exec and path sinks. Always quoted, absolute if `REPO_ROOT` is, and never used in output file names.
- S2: shellcheck status and output. Runtime; untrusted for the verdict. Only exactly `0` passes.
- S3: `TMPDIR`. Environment; trusted for location, untrusted for availability.

The verdict now crosses the filesystem, so the diff relies on a missing or empty status reading as failure. It does.

## Findings

#### 1. Files that `find` cannot reach are never linted, and the check passes (predates this diff)
**Legibility-target:** for-orchestrator-synthesis
**Severity:** Medium · **Location:** `scripts/health-check.sh:503-512` · **Boundary:** B1 · **Move:** 3, 11
**Confidence:** High on the mechanism, Low that it happens in practice

Evidence: `done < <(find "$REPO_ROOT" -type f \( -name '*.sh' -o -name '*.bash' \) \` (continues to line 505). The exit status of the process substitution is not read, and the only guard is a zero-file list.

Executed: with one `chmod 000` directory holding a `.sh` file, `find` printed "Permission denied". Check 6 reported 20 passes, `FAIL=0`, exit 0, and never named the unread directory. That breaks H2. The same code is on main (lines 504 and 511 there), so the branch neither causes nor worsens it.

**Recommendation:** Do not block this merge. File a follow-up that captures each `find` status and fails by name. That must tolerate a directory vanishing mid-listing (FP-147, FP-174).

#### 2. A failed cleanup ends the whole health check without a verdict
**Legibility-target:** for-author
**Severity:** Low · **Location:** `scripts/health-check.sh:555` · **Boundary:** B3 · **Move:** 3
**Confidence:** High on the mechanism, Low on likelihood

Evidence: `rm -rf "$out"` is the last command of `check_shellcheck`, which `main` calls plainly under `set -euo pipefail`.

Executed: with an undeletable entry in `$out`, all 20 files printed `✓`, then the script exited 1 at that line. In a real run, checks 7 to 14 and the "Some checks failed." line would not appear; only `rm`'s own error explains the exit. This fails closed, so it is not a bypass and sits below the Medium floor.

Related: Ctrl-C skips this line and leaves the directory behind (fact-check). It holds only lint output and is mode 0700.

**Recommendation:** `rm -rf "$out" || true`, or a yellow warning. Cleanup should not decide the gate.

## Bypass candidates for the status guard (all executed, 20-file fixture)

| Candidate | Outcome |
|---|---|
| Temp directory deleted mid-run | 20 `✗ … (exit status: none)`, exit 1 |
| Temp directory made read-only mid-run | 20 `✗`, exit 1 (then finding 2) |
| No file writes possible (`ulimit -f 0`) | 0 `✓`, `FAIL=1`, exit 1 |
| Fork refused (`ulimit -u`, 36 limits tried) | Exit 254 with no `✓`, or bash's retries succeeded and all 20 were linted; no partial pass |
| Real shellcheck with a finding, stdout to `/dev/full` | Exits 1, so it fails |
| Newline in a file name | Linted and listed (21 of 21) |
| Lint stopped with SIGSTOP | The check hangs (killed at 8 s), no `✓`. By reading, the old loop also blocked on a stopped lint |

**Pacing loop, by reading:** if `$(jobs -rp | wc -l)` came back empty, `(( ))` would error, the loop would end and the next lint would start, so pacing is lost but no verdict. At 8 running jobs `wait -n` blocks. A miss costs one extra pass, and I saw no spin.

**Tests:** the killed, no-result and one-failing cases compare every verdict line and require `FAIL=1`, so an empty comparison cannot pass alone. The no-temp-directory case (`test/scripts/health-check.bats:555`) does not assert that `✓` is absent. That is minor, because its exact message is followed by `return`. All 9 `gate 6` cases passed here.

## Endorsement Claims

- **Claim:** A listed file prints `✓` only when its status file reads exactly `0`; missing and empty statuses fail.
  **Location:** `scripts/health-check.sh:545-554`
  **Evidence:** executed
  **Verified:** the table above, plus the killed and no-result bats cases.
  **Not verified:** a real full filesystem (ENOSPC). `ulimit -f 0` stood in for it.
  **route: code-fact-check**
  **Legibility-target:** for-automated-gate
- **Claim:** A failed `mktemp -d` fails the check by name and lints nothing.
  **Location:** `scripts/health-check.sh:527-530`
  **Evidence:** executed
  **Verified:** the bats case with an absent `TMPDIR`.
  **Not verified:** a missing `mktemp` binary.
  **route: code-fact-check**
  **Legibility-target:** for-automated-gate
- **Claim:** When a fork is refused, the script exits non-zero or lints every file.
  **Location:** `scripts/health-check.sh:531-543`
  **Evidence:** executed
  **Verified:** 36 process limits on bash 5.2.15.
  **Not verified:** which line each refusal hit; many probably hit the earlier `find` forks. Other bash versions were not tried.
  **route: code-fact-check**
  **Legibility-target:** for-automated-gate

## Primitive sweep

Primitive: process exec and path use

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `shellcheck … "${shell_files[i]}"` | S1 | quoted, own argv element | cleared |
| `>"$out/$i"`, `>"$out/$i.status"`, `cat` | S3 | numeric names, private directory | cleared |
| `rm -rf "$out"` (:555) | S3 | quoted, set by a successful `mktemp` | finding 2 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Unreadable paths skipped silently (predates diff) | Medium | B1 | `scripts/health-check.sh:503-512` | High / Low likelihood |
| 2 | Cleanup failure aborts the run | Low | B3 | `scripts/health-check.sh:555` | High / Low likelihood |

## Overall Assessment

The new code fails closed under every fault I injected. The most useful fix on this branch is the one-line change for finding 2; finding 1 matters more but belongs in its own change. No findings block the merge within the code paths read; endorsement claims are pending execution verification.

All my probes have ended, and I wrote nothing in the checkout. It does hold an untracked `docs/reviews/code-fact-check-report-2026-12-23-parallel-shellcheck.md`, which is not mine.

## Goal-Alignment Note
- Success criterion (restated verbatim): A security critique in your final message, structured per the security-reviewer skill.
- Answered: whether a failed or unlinted file can pass. No for listed files; yes for files `find` cannot reach, as on main.
- Out of scope: hostile same-uid author (S1), performance, doc wording.
- Escalate: finding 1 as a follow-up item, not a merge blocker.
