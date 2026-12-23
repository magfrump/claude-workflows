Commit: f9051aae

# Security Review — fix/health-check-missing-tools

**Scope:** `main...HEAD` (f9051aae): `scripts/health-check.sh`, `test/scripts/health-check.bats`, research doc
**Date:** 2026-12-23
**Based on:** shared.md (diff, threat model S1/H1/H2, Stage 1 fact-check summary)

**Method:** I read `check_bats`, `check_shellcheck`, `_list_shell_files`, checks 1-4, 8 and 14, `take_lock`, `main`, and `run-tests.sh` lines 60-420. I sourced the old script (main) and the new one and ran single checks on nine fixtures with each. The full health check and the bats suite were not run, as briefed.

## Trust Boundary Map

```
B1 (moved): [filesystem walk, changed by other sessions] → [find ×3, exit status]            → [list of files to lint]
B2 (new):   [shellcheck exit 2 + stat text]              → [is it ENOENT?]                   → [warn (passes) | fail]
B3 (moved): [PATH: bats, shellcheck]                     → [command -v]                      → [fail | run]
B4:         [HEALTH_CHECK_SKIP_BATS from environment]    → [== 1]                            → [warn, suites not run]
B5 (moved): [repo globs, checks 2/4/8]                   → [count > 0]                       → [pass | fail]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: file tree under `$REPO_ROOT` | runtime-mutable (other sessions) | UNTRUSTED for the verdict "everything was linted"; paths reach subprocesses as their own argv elements |
| S2: `find` exit status and errors | runtime | trusted for the verdict (non-zero refuses); the text is only printed |
| S3: `shellcheck` status and `stat` text | runtime | `stat` text decides fail against warn, so it is UNTRUSTED for completeness |
| S4: PATH and environment | caller-set | trusted under S1 (honest loop); a wrong value is an honest slip |

Listing errors are now fail-closed. The one place the diff adds a pass is B2: a file that was listed but not linted no longer fails the run.

## Findings

#### 1. Files renamed or moved after the listing are never linted, and the gate passes

**Severity:** Medium
**Location:** `scripts/health-check.sh:576-582` (list fixed at 539, zero-file guard at 543)
**Boundary:** B2, B1
**Move:** #4 (time of check to time of use), #3 (error path), #11
**Confidence:** High on the mechanism (executed). Low on how often it happens: it needs a rename between the listing and that file's lint.
**Legibility-target:** the branch author, and whoever trusts a green run before a merge
**On main:** No, this is a regression. Main fails in the same situation.

**Evidence:**
```
                if [[ "$rc" == 2 && "$(LC_ALL=C stat -- "${shell_files[i]}" 2>&1)" == *": No such file or directory" ]]; then
                    warn "$relpath: deleted while the check ran, so not linted"
```
Probe: real shellcheck, four files in `lib/`, and `lib/` renamed to `lib2/` once linting starts. All four files still exist.
```
main:   ✗ lib/3.sh  ✗ lib/2.sh  ✗ lib/4.sh  ✗ lib/1.sh   FAIL=1
branch: ⚠ lib/3.sh: deleted while the check ran, so not linted   (same for all four)   FAIL=0
```
ENOENT on the old path does not mean the file is gone. A rename, a move, or another session switching branches in a shared checkout looks the same. The new path was never listed, so nothing lints it. The warning then says "deleted", which is wrong.

There is also no floor. The guard at line 543 counts files *listed*, not files *linted*, so a run that linted nothing passes check 6. Moving the whole root away gave the same `FAIL=0`. In a full run, check 8 would then fail for want of hooks, by reading. A renamed test subdirectory or a single renamed file has no such backstop.

This is an honest concurrency slip, so it is in scope under S1. It is also the outcome H2 and this PR set out to remove. The warning does name each old path, so it is not silent.

**Recommendation:** Keep the warning for real deletions, but when any file has vanished, list again. Fail if the second listing errors or holds a path that was not in the first ("appeared while the check ran, not linted: rerun"). Also fail if no file was linted. A bats case that renames a directory from the shellcheck stub would cover it.

#### 2. Three different directories vanishing on three tries fails a healthy repo, with misleading advice

**Severity:** Informational
**Location:** `scripts/health-check.sh:529-538`
**Boundary:** B1
**Move:** #3
**Confidence:** High that it can happen (by reading; the fact-check agrees). Low likelihood.
**Legibility-target:** whoever reads the failure
**On main:** No. Main ignored listing errors, so it never failed here.

**Evidence:**
```
    # deletes during the walk. Only the first kind fails every try, and only a
```
```
        fail "could not list every shell file, so some were not linted — make what find names here readable, or remove it, then rerun:"
```
This is the closed side, and pruning the busy directories makes it unlikely. But the comment is too strong. The message also offers no useful step when `find` printed "No such file or directory", or printed nothing (probe E gave the heading with no path under it).

**Recommendation:** Say "usually" in the comment, and add "or just rerun, if it names something already deleted" to the message.

#### 3. Checks 4 and 5 can still print a pass over an unreadable directory; only check 6 catches it

**Severity:** Informational
**Location:** `scripts/health-check.sh:346-370`; `scripts/run-tests.sh:256-258` (outside this PR's allowed files)
**Boundary:** B5
**Move:** #11
**Confidence:** High for check 4 (executed). Medium for check 5 (read only).
**Legibility-target:** whoever picks up the research doc's follow-up
**On main:** Yes, for both checks. Main was worse, because check 6 did not fail there either.

**Evidence:**
```
        for fixture in "$skill_dir"/fixtures/*; do
            [[ -f "$fixture" || -d "$fixture" ]] || continue
```
```
  done < <(find "$TEST_DIR" -name '*.bats' -print0 | sort -z)
```
With a `fixtures/` directory of mode 300 holding `a` and `b`, and a verdict only for `a`, check 4 printed `✓ x: all fixtures have verdicts and vice versa`, `FAIL=0`. Check 6 on the same tree reported the listing failure for that directory. So the full run fails, but `run-tests.sh` run alone has no such backstop.

**Recommendation:** Nothing before merge. Add `run-tests.sh`'s listing to the existing follow-up about checks 1 and 4.

#### 4. An exported `HEALTH_CHECK_SKIP_BATS=1` still ends in "All checks passed." with no suite run

**Severity:** Informational
**Location:** `scripts/health-check.sh:413-416`
**Boundary:** B4
**Move:** #5
**Confidence:** High (by reading)
**Legibility-target:** the owner, as a known limit
**On main:** Yes, identical. The PR keeps it on purpose and its header says so.

**Evidence:**
```
        warn "HEALTH_CHECK_SKIP_BATS=1 — BATS gate skipped (nested run; the outer run gates the suites)"
```
The variable is needed as a recursion guard. A caller that leaves it exported gets a green outer run, and the warning then wrongly says an outer run covers the suites.

**Recommendation:** None required here. A later fix could make the final line say "passed, BATS suites not run".

## Bypass candidates tried (move #11)

| Candidate | Main | Branch |
|---|---|---|
| Directory renamed after listing | fails | **passes (Finding 1)** |
| Whole root moved after listing | fails | **check 6 passes (Finding 1)** |
| `find` exits 1, prints a partial list and no error | passes | fails |
| `find` exits 1, lists nothing | fails | fails |
| File of mode 000, real shellcheck | fails | fails |
| Directory readable but not searchable | fails | fails |
| Empty `fixtures/`, verdicts file without keys | aborts, exit 1, no message | same: closed but unexplained |
| Unlistable `fixtures/` | check 4 passes, check 6 does not flag the listing | check 4 passes, check 6 fails on the listing |
| Glob characters in the root path (`g[1]`) | archive/ is linted too | same: over-lints, never under-lints |

## Untested bypass candidates

- **A file renamed during the walk without any `find` error** (moved from an unvisited directory to a visited one). It would be missed silently. Not tested because the timing is hard to force; main has the same gap.
- **A `stat` binary whose own failure text ends in "No such file or directory"** (for example a broken interpreter). It would turn an exit 2 into a warning. Not tested because it needs a broken coreutils.

## Endorsement Claims

- **Claim:** When `find` exits non-zero on every try, check 6 sets FAIL=1, even with no error text and a partial list.
  **Location:** `scripts/health-check.sh:483-488, 532-538`
  **Evidence:** executed
  **Verified:** `find` stubs with a partial and an empty listing. The partial case gave FAIL=0 on main and FAIL=1 on the branch.
  **Not verified:** a listing that fails because the temp filesystem is full.
  **route: code-fact-check**
- **Claim:** A shell file that exists but is unreadable (mode 000), or sits in a directory without search permission, fails check 6 with the real shellcheck.
  **Location:** `scripts/health-check.sh:576-582`
  **Evidence:** executed
  **Verified:** both cases gave FAIL=1. This covers the case the fact-check notes the bats test does not really exercise, since that test uses a readable file.
  **Not verified:** `stat` implementations other than the one in this container.
  **route: code-fact-check**
- **Claim:** With bats or shellcheck absent from PATH, the check calls `fail` before returning.
  **Location:** `scripts/health-check.sh:418-421, 493-496`
  **Evidence:** read-static
  **Verified:** both branches, and that `main` exits with `$FAIL`.
  **Not verified:** I did not run the two new bats cases for this.
  **route: code-fact-check**

## Primitive sweep

Primitive: process execution with filesystem-derived arguments, on changed or adjacent lines

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `health-check.sh:485-486` `find` | S1 root path | quoted argv; the root is absolute | cleared: an unescaped pattern only over-lints (probe H) |
| `health-check.sh:564` `shellcheck` | S1 | quoted argv, absolute path | cleared |
| `health-check.sh:578` `stat` | S1 | `--`, quoted | cleared for injection; its meaning is Finding 1 |
| `health-check.sh:545, 586` `rm -rf "$out"` | `mktemp -d` result | returns early if `mktemp` fails | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence | On main |
|---|---|---|---|---|---|---|
| 1 | Renamed or moved files go unlinted and the gate passes | Medium | B2, B1 | `health-check.sh:576-582` | High (mechanism) | No, regression |
| 2 | Three separate races fail a healthy repo; advice misleads | Informational | B1 | `health-check.sh:529-538` | High | No |
| 3 | Checks 4 and 5 pass over an unreadable directory | Informational | B5 | `health-check.sh:346-370`, `run-tests.sh:256-258` | High / Medium | Yes |
| 4 | Exported SKIP_BATS still ends green | Informational | B4 | `health-check.sh:413-416` | High | Yes |

## Overall Assessment

The branch closes the holes it names, and its listing logic fails closed in every error case I ran. Finding 1 is the one to address. To tolerate deletions, the branch now passes when listed files were not linted, and it cannot tell a deletion from a rename. The fix is small and local, not architectural. Apart from Finding 1 there are no findings above Informational within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** a critique in the security-reviewer skill's structure, returned in the final message.
- **Answered:** Yes. *Can it still pass without having checked?* Yes: Finding 1 (new in this branch) and Finding 4 (already on main, intended). Finding 3 is a false pass line inside a run that check 6 fails. *Can it fail when nothing is wrong?* Only in the unlikely race of Finding 2.
- **Out of scope:** hostile branches or planted tools (constraints S1); the missing-`flock` and unbounded-wait items deferred earlier; changes to `run-tests.sh`.
- **Escalate:** nothing meets the HALT bar. Finding 1 needs a decision before merge: fix it, or accept it on record.
- **Leftovers:** my probe fixtures remain in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-missing-tools/sec`. My first probe script was refused by the harness safety check because it contained `rm`, so the version I ran deletes nothing. Permissions on the locked directories were restored. No probe process was left running.
