Commit: 5f42828d

# Security Review: feat/test-run-resume

**Scope:** branch diff `git diff main...HEAD` (scripts/run-tests.sh, scripts/lib/run-log.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats, docs/working/questions.md)
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report.md (merged k=3, commit 5f42828d); threat model docs/constraints.md on main (S1, H1)

**User goal:** Get a comprehensive code review of branch feat/test-run-resume before merging it to main.

## Trust Boundary Map

```
B1 (new):   [.bats/last-run file list]              → [--resume: `-f` check only, run-tests.sh:330-337] → [bats exec, run-tests.sh:528]
B2 (new):   [.bats/.bats/run-logs/<newest> + prev]  → [run_log_folded + mktemp/mv, run-tests.sh:304-309] → [log bats' --filter-status reads]
B3 (new):   [.bats/last-run + run logs (no lock)]    → [test-run-report.sh parsing, awk -v, bats --count] → [operator terminal / next command]
B4 (new):   [.bats/lock state]                       → [report's `flock -n ... true`, test-run-report.sh:55-58] → [concurrent run-tests.sh start]
B5:         [argv: --resume/--failed/category/FILE]  → [mutual-exclusion checks, run-tests.sh:194-208] → [mode selection]
```

Input sources:

```
S1: argv to run-tests.sh / test-run-report.sh   — request-time   — trusted (same-uid operator/loop); validated for shape only
S2: .bats/last-run (expected=, prev-log=, files) — runtime-mutable (written by the runner, gitignored, any same-uid
                                                   process or a copied checkout can carry one)
                                                 — UNTRUSTED toward exec (bats file args) and path construction;
                                                   trusted for display/counting
S3: run-log contents (bats-written lines)        — runtime-mutable — UNTRUSTED toward the fold's output (it becomes
                                                   gate evidence for --failed); display-only in the report
S4: run-log file names (find in run-logs dir)    — runtime-mutable — used in path construction under RUN_LOG_DIR only
S5: test-file contents under test/ (and names)   — code in checkout — same trust as the branch (H1 interim exception)
S6: REPO_ROOT (pwd -P of script dir)             — deploy-time     — trusted
```

What enters: the runner now executes a file list it reads back from `.bats/last-run` (S2) instead of only counting with it, and it rewrites the newest run log in place from two logs (S3). The report reads S2/S3 without the lock and probes the lock for an instant. The diff's implicit assumption is that S2 always holds the validated, absolute, under-`test/` list the runner itself wrote for this checkout.

## Findings

#### F1: --resume executes `.bats/last-run`'s file list without the "under test/" check FILE arguments get

**Severity:** Medium
**Location:** `scripts/run-tests.sh:329-337` (compare `scripts/run-tests.sh:240-246`)
**Boundary:** B1
**Move:** #2 (implicit sanitization assumption), #11 (bypass enumeration)
**Confidence:** High that the mechanism exists (executed); Medium-low on how often an honest slip reaches it
**Legibility-target:** for-author

Evidence:

```bash
    # The last run's own selection, minus files since removed.
    while IFS= read -r file; do
      [[ -z "$file" ]] && continue
      if [[ -f "$file" ]]; then
        candidates+=("$file")
      else
        echo "--resume: $file no longer exists; left out"
      fi
    done < <(sed '1,2d' "$LAST_RUN")
```

versus the FILE path:

```bash
    path="$(realpath -e -- "$path")"
    if [[ "$path" != "$(realpath -e -- "$TEST_DIR")"/* ]]; then
      echo "ERROR: not under test/: $arg" >&2
      exit 1
    fi
```

Before this branch `.bats/last-run`'s list only fed a count; now it chooses which files bats executes. The only gate is `-f`. An honest slip reaches this: copy a checkout with its gitignored `.bats/` (`cp -a`, rsync of the tree), then run `--resume` in the copy. The list holds absolute paths into the original checkout, so the copy's runner runs the original's suites, and through `BATS_TEST_DIRNAME` the original's scripts. It records their results in the copy's log and prints only `basename`s, so nothing on screen shows the switch. Executed in a temp dir: checkout B's `--resume`, given a `last-run` naming `A/test/x.bats`, printed `ran from …/A/test` and `ok 1 t2`. The same path as a FILE argument is refused with "not under test/". The impact is gate integrity: a pass or fail is attributed to the wrong tree. It is not privilege gain, since everything runs as the same uid on code the user owns. A relative path in `last-run` would resolve against the caller's cwd, not REPO_ROOT, but the runner never writes one. That case is hand-edit only (see F6).

**Recommendation:** Run each `last-run` entry through the same `realpath -e` plus under-`$(realpath -e "$TEST_DIR")/` check the FILE loop uses, and leave out (or refuse) what fails, with a message naming the path. This costs about four lines and makes the runner's "only suites under this checkout's test/" invariant hold on every path. Under S1 the owner may judge it Won't-Fix, since bats can always be run directly, but the runner's own invariant is then not uniform.

#### F2: An interrupted fold leaves `.bats/fold.XXXXXX` behind, and a fold resets the log's mode to 0600

**Severity:** Informational
**Location:** `scripts/run-tests.sh:304-309`
**Boundary:** B2
**Move:** #3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-author

```bash
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
```

The failure state is safe. With mawk 1.3.4, writing the fold to `/dev/full` exits 2 ("write failure … No space left on device"), so `set -e` stops before the `mv` and the original log is untouched. No trap removes `fold_tmp`, so each failure leaves a file in `.bats/`. That is harmless: it sits outside the run-log directory, as the comment intends. After a successful fold the log takes mktemp's mode, `600` (executed), where bats' own logs follow the umask. This matters only if the host and container uids that share one checkout ever differ. Neither point is a vulnerability.

**Recommendation:** Optional: `trap 'rm -f -- "$fold_tmp"' EXIT` around the fold. Leaving the mode alone is fine.

#### F3: The report's lock probe can make a concurrently starting run exit 1 (documented)

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:55-58`, header lines 17-19
**Boundary:** B4
**Move:** #4 (TOCTOU / concurrency), #8 (repetition)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

```bash
if [[ -f "$RUN_LOCK" ]] && command -v flock > /dev/null &&
   ! flock -n "$RUN_LOCK" true 2>/dev/null; then
  state=running
fi
```

This is concurrency between sessions, which S1 keeps in scope. If a loop polls the report while another session's gate starts `run-tests.sh` in the same checkout, the gate can lose the race and exit 1 with "another run-tests.sh run is in progress". It fails closed (the gate fails; nothing passes wrongly), the window is one `true` exec, and the header documents it. No change needed unless a loop is ever built that polls the report.

#### F4: The report reads `last-run` and the newest log without the lock, so it can pair a new run's list with an old log

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:48-51, 71-76`
**Boundary:** B3
**Move:** #4
**Confidence:** Medium (read-static)
**Legibility-target:** for-author

```bash
expected="$(sed -n 's/^expected=//p' "$LAST_RUN")"
prev_log="$(sed -n 's/^prev-log=//p' "$LAST_RUN")"
last_log="$(run_log_newest "$RUN_LOG_DIR")"
mapfile -t files < <(sed '1,2d' "$LAST_RUN")
```

`last-run` is read twice and the log once, with no lock. A run starting between the reads gives a report that mixes two runs: for example, a new `last-run` with the old log reads as "stopped before its end". The fold's `mv` is a rename on one filesystem, so the report never sees a half-written log. Only the report's own display and its "Next:" suggestion are affected. Acting on a wrong "Next: --resume" is then caught by the runner's locked checks. Display-only, so not worth a lock.

#### F5: `awk -v f="$f"` applies escape processing to file paths

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:104` (also `:78`, where the patterns are constants)
**Boundary:** B3
**Move:** #12 (primitive sweep)
**Confidence:** High (awk semantics)
**Legibility-target:** for-author

```bash
  [[ -n "$results" ]] && have="$(awk -F'\t' -v f="$f" '$2 == f' <<< "$results" | wc -l)"
```

`-v` interprets backslash escapes, so a test path that contains a backslash compares unequal and that file shows as "not started". The value is used only for an equality test and is never evaluated as awk code, so this cannot inject anything; it can only miscount the display. `ENVIRON` or `awk -F'\t' '$2 == f' f="$f"` has the same issue. Passing the value through `ENVIRON["F"]` avoids it. Not worth changing for a repo whose test names carry no backslashes.

#### F6: A hand-crafted `.bats/last-run` or run log steers --resume, the fold and the report (out of scope)

**Severity:** Informational
**Location:** `scripts/run-tests.sh:295-337`, `scripts/lib/run-log.sh:28-45`
**Boundary:** B1, B2
**Move:** #1 (runtime-mutable ⇒ compromise-reachable)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Same-uid code that deliberately writes `last-run` (relative paths, paths outside the repo) or plants `passed` lines in the previous log can choose what `--resume` runs. It can also make the fold write `passed` for a test that never ran, so a later `--failed` skips it. This needs a deliberately hostile loop or planted files: **out of scope (constraints S1)**. It is recorded once here and not counted toward any HALT.

## Untested bypass candidates

Guardrails the diff adds: the `--resume` argument exclusions (B5), the `-f` filter on `last-run` entries (B1), and the fold's precondition (B2). Each candidate was traced or executed:

- `--resume -- test/x.bats`: traced. `--` appends to `requested`, which the check at `:199` refuses.
- `--resume --jobs 2`: traced. Allowed by design, and documented.
- `--failed --resume` in either order: traced. Refused at `:194`; the bats test covers it.
- `last-run` entry outside test/ (copied checkout): **executed**. It gets through: F1.
- `last-run` entry with an embedded newline: traced. Splits into two non-existent paths, which are left out; fails safe.
- Fold with `prev-log` empty or pointing at a missing file: traced. The fold is skipped (`-f` false), and the unresolved `status-filtered` lines still count as recorded. Same as before the branch.

No candidates remain untested.

## Endorsement Claims

- **Claim:** `test-run-report.sh`'s per-file `bats --count` (bats 1.8.2) counts tests by text preprocessing and executes no code from the test files, so the report, which runs outside the confinement wrapper, runs no suite code.
  **Location:** `scripts/test-run-report.sh:105`
  **Evidence:** read-static
  **Verified:** read `/usr/libexec/bats-core/bats-exec-suite:112-181, 285-286` (`bats_gather_tests` reads `bats-preprocess` output; `--count` prints and exits before `setup_suite` is sourced at `:402`) and `bats-preprocess:1-60` (text rewriting only).
  **Not verified:** the bats version installed on the host where the Q-429 run takes place.
  **route: code-fact-check**

- **Claim:** The in-place fold runs only after `flock -n 9` has succeeded. Under --resume/--failed, the no-lock branch exits 1 before the fold, so no runner-started bats appends to the log during the `mv`.
  **Location:** `scripts/run-tests.sh:271-309`
  **Evidence:** read-static
  **Verified:** read the lock block `:271-284` and the fold block `:289-309`.
  **Not verified:** a leftover test process that closed fd 9 but still writes to the run log (bats-exec-test appends at `bats-exec-test:186`).
  **route: code-fact-check**

- **Claim:** If the fold's write fails, the original log is left unmodified.
  **Location:** `scripts/run-tests.sh:306-308`
  **Evidence:** executed
  **Verified:** `run_log_folded` with output to `/dev/full` under mawk 1.3.4 returned 2, and the next line (`mv`) is not reached under `set -e`.
  **Not verified:** a full end-to-end `run-tests.sh --resume` on a full disk.

- **Claim:** The fold replaces a `status-filtered` line only with a `passed` or `failed` line that appears verbatim in the previous log; an unresolved line keeps its `status-filtered` state rather than becoming `passed`.
  **Location:** `scripts/lib/run-log.sh:34-44`
  **Evidence:** read-static
  **Verified:** read the awk program: `r[t]` is set only from `^(passed|failed) ` lines of `<prev>`, and other lines are printed unchanged.
  **Not verified:** a `<prev>` log written by bats run directly, outside the runner (not folded first).
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec with file-path arguments (bats)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:528` `exec bats … "${files[@]}"` (--resume path) | S2 | `-f`, `@category` tag | F1 |
| `scripts/run-tests.sh:528` (FILE / full-run path) | S1, S5 | realpath under test/ / `find "$TEST_DIR"` | cleared: unchanged by the diff |
| `scripts/run-tests.sh:517` `bats --count "${files[@]}"` | S2 (resume), S5 | as above | cleared: count only; same file set as :528 |
| `scripts/test-run-report.sh:105` `bats --count "$f"` | S2 | none (the report does no selection) | cleared: preprocessing only (Endorsement 1); same-uid S2 |

Primitive: file write / rename
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:306-308` mktemp + mv over the log | S3, S4 | lock held; tmp outside the log dir | F2 (Informational) |
| `scripts/run-tests.sh:518-522` write `last-run` | S5 | lock held | cleared: pre-existing; the list now feeds F1 |

Primitive: awk with interpolated values
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/test-run-report.sh:104` `-v f="$f"` | S2 | none | F5 (display only) |
| `scripts/test-run-report.sh:78` `-v s="$1"` | constants | n/a | cleared: fixed regexes |
| `scripts/lib/run-log.sh:34-44, 52-63` | S3 via data, not program text | program text is a static literal | cleared |

Primitive: shell re-parse (`eval`, `sh -c`): none in the diff.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | --resume runs last-run's list without the under-test/ check | Medium | B1 | `scripts/run-tests.sh:329-337` | High (mechanism, executed) |
| 2 | Failed fold leaves tmp; folded log mode 0600 | Informational | B2 | `scripts/run-tests.sh:304-309` | High |
| 3 | Report's lock probe can fail a concurrent start | Informational | B4 | `scripts/test-run-report.sh:55-58` | High |
| 4 | Report reads last-run and log unlocked | Informational | B3 | `scripts/test-run-report.sh:48-51` | Medium |
| 5 | `awk -v` escape processing on paths | Informational | B3 | `scripts/test-run-report.sh:104` | High |
| 6 | Hand-crafted last-run or log steers resume/fold | Informational, out of scope (constraints S1) | B1, B2 | `scripts/run-tests.sh:295-337` | High |

## Overall Assessment

The branch adds no command-injection or shell re-parse surface. Values reach bats as argv elements, awk programs are static, and the fold is lock-guarded and fails before the `mv` on a write error. The one real design gap is F1. `--resume` makes `.bats/last-run` an exec input for the first time but keeps only an existence check, so the runner's "only suites under this checkout's test/" rule, which FILE arguments enforce, does not hold on the resume path. A copied checkout is enough to run another tree's suites and report them as this one's. The fix is small and local: reuse the FILE loop's realpath check. Everything else is Informational. No findings beyond these within the code paths read; endorsement claims 1, 2 and 4 are pending execution verification. The fact-check's Claim 1 (kill -TERM leaves the lock held) and Claim 2 (name decoding) are correctness issues owned by that report; they are not security findings.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/security-review-2026-12-08.md (first line `Commit: 5f42828d`), structured per the security-reviewer skill.
- **Answered:** Yes. The security design review of `main...HEAD` covers all four focus areas: the fold (F2, Endorsements 2-4), last-run trust under --resume (F1, executed), the report's flock (F3), and awk/output interpolation (F5, sweep).
- **Out of scope:** hostile-author manipulation of `.bats/` (F6, constraints S1); the TERM-advice and decoder correctness issues (fact-check Claims 1-2).
- **Escalate:** none (no HALT pattern matched).
- **Decisions:** the owner decides on F1: apply the realpath check, or record Won't-Fix under S1 proportionality.
