Commit: 9a63d685

# Security Review: branch fix/parallel-shellcheck (final pass)

**Commit:** 9a63d685
**Commit:** 9a63d685
**Scope:** `git diff main...HEAD` without docs/reviews: check 6, its tests, the research doc
**Date:** 2026-12-23
**Based on:** shared3.md fact-check summary (k=3)

**Result:** nothing blocks the merge. No fault I could produce made a listed file that failed, or was not linted, print `✓`. There are two new findings: one Medium that is on main too, and one Low.

## Trust Boundary Map

```
B1: [repo tree, PATH]        → [command -v, find]            → [shell_files]
B2: [shellcheck] (moved)     → [$out/N.status, case "$rc"]   → [pass/fail, FAIL]
B3: [TMPDIR, disk, limits] (new) → [mktemp, redirects, fork] → [B2 evidence]
```

- S1: file names. Runtime-mutable; untrusted for exec and path sinks.
- S2: lint status and output. Runtime; untrusted for the verdict.
- S3: `TMPDIR`, disk and process limits. Environment; untrusted for availability.
- S4: tool presence on `PATH`. Environment; untrusted for the verdict.

The verdict now crosses the filesystem, so a missing or empty status must read as failure. It does.

## Findings

#### 1. With no `shellcheck` on PATH, check 6 lints nothing and passes (same on main)
**Legibility-target:** for-orchestrator-synthesis
**Severity:** Medium · **Location:** `scripts/health-check.sh:476-479` · **Boundary:** B1 · **Move:** 3, 11
**Confidence:** High on the mechanism; low likelihood, because the image installs `shellcheck`

Evidence: `warn "shellcheck not installed, skipping"` (line 477), then `return`.

Executed on a tree with one bad file: both the branch and main print that warning, `FAIL=0`, exit 0. H2 says a missing dependency "refuses and names what went unenforced"; this names it but does not refuse. `ulimit -n 4` reached the same line with `shellcheck` installed, because the failed `/dev/null` redirect reads as "not installed".

The rubric has no row for this, and my grep of the roadmap, decisions, questions and watching docs found no exemption.

**Recommendation:** do not block. Add it to the A7 follow-up (`find`'s unread status), since both are cases of check 6 passing without linting.

#### 2. A lint whose output file cannot be opened never starts, but prints the bare `✗ path`
**Legibility-target:** for-author
**Severity:** Low (fails closed) · **Location:** `scripts/health-check.sh:540`, `:552` · **Boundary:** B3 · **Move:** 3
**Confidence:** High on the mechanism, low on likelihood

Evidence: `>"$out/$i" 2>/dev/null || rc=$?` (540) and `[1-4]) fail "$relpath" ;;  # the codes shellcheck itself exits with` (552).

A failed redirect gives status 1, the same as a real finding. Executed with every output path unopenable and status files writable: 13 bare `✗`, 0 "could not start" lines, `FAIL=1`. Bash's own error reached stderr. The stated intent is that a lint that cannot start must "say so", and here a reader is pointed at a good file.

**Recommendation:** optional. For example, create the output file first and record a status outside 0 to 4 if that fails. Otherwise add this case to the doc's "One new message" paragraph.

## Bypass candidates for the status guard

13 files, one with a real SC2155 fault. The root is named `-a repo`, files `-f NN.sh`, plus one name with a newline and `*`. All rows used real `shellcheck` unless noted.

| Candidate | Outcome |
|---|---|
| No fault injected | 12 `✓`, 1 `✗`, `FAIL=1` |
| Every write fails (`ulimit -f 0`, SIGXFSZ ignored) | 0 `✓`, 13 "exit status: none" |
| Only the bad file's status write fails | That file "none", 12 `✓` |
| Lint works, all status writes fail | 0 `✓`, 13 "none" |
| Output to `/dev/full` (real ENOSPC) | Bad file still `✗`: `shellcheck` exits 1 |
| Output redirect fails, status write works | 0 `✓` (finding 2) |
| Temp directory deleted mid-run | 0 `✓`, 13 "none" |
| Lint gets SIGTERM (stub) | 0 `✓`, 13 "143" |
| `TMPDIR=-t` | Script exits 1, 0 `✓` |
| Fork refused (`ulimit -u`) | Exit 254, 0 `✓` |
| `rm` fails | Warning only; verdicts unchanged |
| Stale, unwritable `0` status files already in `$out` | **13 `✓`, `FAIL=0`** |

The last row needed a stub `mktemp` returning a used directory. Real `mktemp -d` creates a new one, so I do not file it.

**Partial status, by reading:** no non-zero status starts with `0`, so a truncated one still fails.

## Untested bypass candidates

- A filesystem that is really full: I could not mount a small one here. `ulimit -f 0` (EFBIG) and `/dev/full` stood in.

## Endorsement Claims

The full-disk candidate is untested, so the status guard as a whole is not endorsed here.

- **Claim:** File names with spaces, leading dashes, a newline or `*` are linted and listed.
  **Location:** `scripts/health-check.sh:533-555`
  **Evidence:** executed
  **Verified:** the "no fault" row: 13 of 13 verdicts.
  **Not verified:** a relative `REPO_ROOT`; line 58 sets it from `pwd`.
  **route: code-fact-check**
  **Legibility-target:** for-automated-gate
- **Claim:** A failed `rm -rf "$out"` no longer ends the script.
  **Location:** `scripts/health-check.sh:556`
  **Evidence:** executed
  **Verified:** stub `rm` exiting 1: the warning printed and the harness's next line ran.
  **Not verified:** checks 7 to 14 following it in a full run.
  **route: code-fact-check**
  **Legibility-target:** for-automated-gate
- **Claim:** The nine `gate 6` bats cases pass at 9a63d685.
  **Location:** `test/scripts/health-check.bats`
  **Evidence:** executed
  **Verified:** `bats test/scripts/health-check.bats -f 'gate 6'`: 9 of 9 ok.
  **Not verified:** the rest of the suite.
  **Legibility-target:** for-automated-gate

## Primitive sweep

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `shellcheck … "${shell_files[i]}"` (:540) | S1 | quoted, absolute path | cleared |
| `$out/$i`, `$out/$i.status` (:540-548) | S3 | numeric names, new directory | finding 2 (message only) |
| `rm -rf "$out"` (:556) | S3 | quoted, set by `mktemp` | cleared |

## Prior security review (041c6424)

- **Its finding 1** (paths `find` cannot read): stands, unchanged; rubric A7 covers it. Not re-filed.
- **Its finding 2** (failed cleanup ends the run): fixed, confirmed above.
- **Its status-guard claim:** my probes agree with it.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Missing `shellcheck` passes (on main too) | Medium | B1 | `scripts/health-check.sh:476-479` | High |
| 2 | Unopenable output file gives a bare `✗` | Low | B3 | `scripts/health-check.sh:540` | High |

## Overall Assessment

The new code failed closed under every fault that real `mktemp` allows. The remaining ways check 6 passes without linting sit before the changed lines and exist on main. No blocking findings within the code paths read; endorsement claims are pending execution verification. My probes have ended and I wrote nothing in the checkout.

## Goal-Alignment Note
- Success criterion (restated verbatim): A security review report in your final message, structured per the security-reviewer skill, covering every changed hunk.
- Answered: every changed hunk. The research doc and comment hunks raise no security issue beyond finding 2's wording.
- Out of scope: hostile same-uid author (S1), performance, doc wording already in the fact-check.
- Escalate: finding 1, as a follow-up alongside A7.
