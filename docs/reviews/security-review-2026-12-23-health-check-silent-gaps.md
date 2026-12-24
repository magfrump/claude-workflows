Commit: ce1b38ca

# Security Review — branch fix/health-check-silent-gaps

**Scope:** full branch diff, main...ce1b38ca. Read in full: `scripts/health-check.sh` from line 60 on, `scripts/run-tests.sh` from line 100 on, and the shared `log-format.sh`, `skill-paths.sh` and `md-utils.sh`.
**Date:** 2026-12-23
**Based on:** fact-check summary (fc3.md); threat model H1, H2, S1

No HALT pattern matched.

## Trust Boundary Map

```
B1: [repo files other sessions write]        → [checks 1, 3, 4, 11: grep/sort/awk pipelines] → [gate verdict: FAIL, "All checks passed."]
B2: [file tree changing or unreadable]       → [_readable_dir; find listing, three tries]    → [what gets checked or run]
B3: [tool exit statuses and signals]         → [set -e, `|| true`, EXIT trap, take_lock]     → [exit status and last message] (changed)
B4: [environment: TMPDIR, PATH, HEALTH_CHECK_*] → [mktemp, lock, subshell cd]                → [temp files, lock, shellcheck processes]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: repo file contents (skills, docs, verdict files) | runtime-mutable | UNTRUSTED for the verdict and for exec |
| S2: file and directory names | runtime-mutable | UNTRUSTED for exec and path use |
| S3: tool exit statuses | run time | UNTRUSTED for the verdict: a killed tool must not read as "no match" |
| S4: environment | set by the operator | trusted for exec; UNTRUSTED for availability |

The gate's inputs are the repo's own files and the exit statuses of the tools it calls. The branch changes B3 most. It adds tolerance for a `grep` that finds nothing, and a trap for everything else. In three checks that tolerance also covers a tool that failed.

## Findings

#### 1. The new `|| true` also accepts a tool that failed, so checks 1 and 4 can print a pass on part of their input

**Severity:** Medium (by the skill's floor rule: the mechanism is demonstrated, and the likelihood goes into Confidence)
**Location:** `scripts/health-check.sh:386` (check 4), `:199` (check 1). Same shape in a soft check: `:876` and `:883` (check 11).
**Boundary:** B3, B1
**Move:** #3, error path
**Confidence:** High on the behaviour (executed). Low on how often it happens: it needs `grep` or `sort` to be killed or to fail after printing part of its output.
**Legibility-target:** the author of the branch, who can act on this without other context

`|| true` is meant for `grep` status 1 (no match), but it accepts every status. At `:386` it sits after the whole pipeline, so it hides a failed `sort` too. I ran three inputs, each with a real defect in it, on the old script (b63f3ec1) and the new one:

| Input and failure | Old | New |
|---|---|---|
| Check 4, verdict entry for a fixture that is gone; `sort` killed after one line | ends, exit 137 | `✓ foo: all fixtures have verdicts and vice versa`, FAIL=0, nothing else said |
| Same; `grep` exits 2 after one line | ends, exit 2 | same pass, FAIL=0 |
| Check 1, unknown key `bogus:`; `grep` killed after one line | ends, exit 137 | `✓ s`, FAIL=0; bash's own "Killed" line is the only sign |
| Check 11, stale doc; `grep` killed after the first path | ends, exit 137 | `✓ ... fresh` |

The old script stopped without a message but failed closed. The new one passes, which is what H2 and this branch's goal rule out. It is a regression from this branch, not older code. The same branch treats a `sort` that fails partway as an error in `run-tests.sh:272` and tests for it. No hostile author is needed: an out-of-memory kill, which the research doc itself names, is enough.

**Recommendation:** Accept only status 1, and only from `grep`. At `:386`: `$({ grep -oP '...' "$verdicts_file" || [[ $? -eq 1 ]]; } | sort -u)`. Any other failure then ends the run, and the new trap names the check. I ran this one-line fix on a copy. The killed `grep` and killed `sort` cases both stop non-zero, and a file with no entry still gets its named failure. Use the same form inside the braces at `:199`. `:324-325` have the same shape, but I found no way for them to change the verdict, because `consistent=false` is already set and only the listed difference could be lost. At `:876`, `head -1` can legitimately end `grep` with SIGPIPE, so allow 141 there or leave that line. Add the `sort` case for check 4 as a test.

#### 2. A command that exits 75 is taken for a held lock, and the last message is then a bash error

**Severity:** Informational (no command in the script is known to exit 75; it fails closed either way)
**Location:** `scripts/health-check.sh:1187-1191`, with the comment at `:1168-1169`
**Boundary:** B3
**Move:** #3, error path
**Confidence:** High (executed with a stub run)
**Legibility-target:** a maintainer who reads "waiting for another health check" when none is running

The branch's new comment says that a run which stops early exits with the failing command's status, and that status can be 75. `take_lock` then prints "waiting for another health check in this repository" and runs everything a second time. On a second 75, with `HEALTH_CHECK_LOCK_WAIT` unset, it ends at `line 1191: HEALTH_CHECK_LOCK_WAIT: unbound variable`, exit 1. The logic is older than the branch. The inline comment "the run never started, so 75 is safe to report as such" does not hold in this case.

**Recommendation:** No change is needed to merge. The cheap repair is to print `${HEALTH_CHECK_LOCK_WAIT:-?}` and say "or a command in the run exited 75".

#### 3. The trap reports an early stop but does not change its exit status

**Severity:** Informational (no reachable path found)
**Location:** `scripts/health-check.sh:1199-1201`
**Boundary:** B3
**Move:** #11, bypasses of a guardrail
**Confidence:** High
**Legibility-target:** whoever adds the next check

If a check ever calls `exit 0`, the run prints "The run stopped early" and still exits 0, so a caller that reads the status sees a pass (executed). No check does this today. The only `exit` statements that run in the script's own shell are in `take_lock` and at the end of `main`. The `exit 125` at `:604` is in a subshell.

**Recommendation:** Optional: in the trap, turn status 0 into 1 when `FINISHED` is empty.

## Bypass candidates tried against the new guards

| Guard | Input | Result |
|---|---|---|
| EXIT trap | TERM, HUP, INT, PIPE, USR1, ABRT, XCPU | Named the check each time; status 128 + signal |
| EXIT trap | QUIT | Bash ignores it; the run goes on and finishes |
| EXIT trap | Unset variable, bad number in arithmetic, bad array subscript, failing subshell | Named each time; exit 1 |
| EXIT trap | `exit 0` in a check | Named, but exit 0 (finding 3) |
| `grep` tolerance | `grep` or `sort` failing partway | Bypassed (finding 1) |
| `run-tests.sh` listing | TERM during `find` | Exit 143; temp file removed |
| `run-tests.sh` listing | `TMPDIR` that does not exist | `mktemp` error; exit 1; no test run |
| `run-tests.sh` listing | Temp file deleted by a cleaner during `find` | Error names the file; exit 1; no test run |
| `run-tests.sh` listing | No `.bats` file at all | "No test files matched category"; exit 1 |
| Lint subshell | Relative `TMPDIR`; a file named `-x $(touch pwn).sh` in a directory with a space | Linted and passed; nothing executed; temp directory removed |

## Untested bypass candidates

- `_readable_dir`: a directory that turns unreadable between the test and the glob that follows. Not run because the window is very short. From reading, the glob would skip it without a word.
- `_readable_dir`: access denied by an ACL or a network mount rather than by mode bits. Not run because there is no such mount here.

`_readable_dir` is therefore left out of the endorsements below.

## Endorsement Claims

- **Claim:** For the seven signals and four error kinds listed above, a run that ends before the summary prints the name of the check and exits non-zero.
  **Location:** `scripts/health-check.sh:1199-1207`
  **Evidence:** executed
  **Verified:** `main` run with a stub first check that raised each one, with `HEALTH_CHECK_LOCK_HELD=1`.
  **Not verified:** the same signals sent while a real `run-tests.sh` or `shellcheck` child is in the foreground.
  **route: code-fact-check**
- **Claim:** The listing's temp file is removed on SIGTERM, and a missing or deleted temp file stops the runner before any test starts.
  **Location:** `scripts/run-tests.sh:266-285`
  **Evidence:** executed
  **Verified:** three runs of a copied runner, as in the table above.
  **Not verified:** a full disk while `find` or `sort` writes the listing.
  **route: code-fact-check**
- **Claim:** The lint subshell passes a file name with a leading dash, a space and `$(...)` as one argument, and works with a relative `TMPDIR`.
  **Location:** `scripts/health-check.sh:604-605`
  **Evidence:** executed
  **Verified:** `check_shellcheck` on a one-file fixture: verdict `✓`, no `pwn` file, empty temp directory afterwards.
  **Not verified:** file names that contain a newline.
  **route: code-fact-check**

### Primitive sweep

Primitive: process start or temp file with repo-derived or environment-derived values, in changed code

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/health-check.sh:605` `exec shellcheck` | S2 | quoted; absolute path | cleared, executed |
| `scripts/health-check.sh:386` `grep -oP` | S1, S3 | quoted path; status ignored | Finding 1 |
| `scripts/health-check.sh:727-728` `jq`, `sed` | S1, S4 | status read | cleared from reading; the `sed` replacement text comes from S4, as before the branch |
| `scripts/health-check.sh:905` `git log -- paths` | S1 | array after `--`; status read | cleared from reading |
| `scripts/health-check.sh:1187`, `:1190` `flock ... bash` | S4 | symlink and file-type test, older than the branch | Finding 2 (status 75 only) |
| `scripts/run-tests.sh:266` `mktemp`, `:285` `rm` | S4 | quoted; `--` | cleared, executed |
| `scripts/run-tests.sh:271` `find`, `:272` `sort` | S2, S3 | both statuses read | cleared, executed |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | `\|\| true` accepts a failed tool; checks 1 and 4 can pass on partial input | Medium | B3, B1 | `scripts/health-check.sh:386`, `:199` | High on behaviour, low on frequency |
| 2 | Exit 75 taken for a held lock | Informational | B3 | `scripts/health-check.sh:1187-1191` | High |
| 3 | Trap leaves exit 0 as it is | Informational | B3 | `scripts/health-check.sh:1199-1201` | High |

### Overall Assessment

The trap, the temp file handling and the lint subshell held up in every case I ran, and I found no new hole in paths, temp files or subshells. The answer to the main question is yes, in one way: in checks 1 and 4 the gate can still pass without saying what it did not check, when `grep` or `sort` fails partway. This branch introduced that, because the old script stopped there. The fix is a few characters per line, needs no redesign, and makes the trap cover the case. I recommend fixing finding 1 before the merge; findings 2 and 3 can go to the dev cycle. Beyond finding 1: no findings of Medium or above within the code paths read; endorsement claims pending execution verification.

## Submitted claims

1. "An early end by an error or a catchable signal is named and exits non-zero, because the EXIT trap prints unless `FINISHED` is set." `scripts/health-check.sh:1199-1207`. Does not cover: SIGKILL, a check that calls `exit 0`, or a tool failure hidden by `|| true` (finding 1).
2. "The runner's temp file is cleaned up on SIGTERM, and losing it stops the run before any test." `scripts/run-tests.sh:266-285`. Does not cover: SIGKILL (the file stays behind), or a full disk.
3. "The lint subshell does not execute or split file names, and its output lands in the right place with a relative `TMPDIR`." `scripts/health-check.sh:604-605`. Does not cover: names with a newline, or a `.shellcheckrc` in the change itself (the known H1 exception).

## Goal-Alignment Note

- **Answered:** whether the gate can still pass or stop silently (yes, finding 1), and whether the new code opens a hole of its own (none found in paths, temp files, trap or subshells; the hole is in the new error tolerance).
- **Out of scope:** nothing here depends on a hostile author (S1). I did not repeat items from the fact-check summary.
- **Not done:** I dropped one probe of check 8b (a `settings.json` with trailing garbage), because the write guard blocked the command that would have created that scratch file. The code it targeted, the `permissions.deny` count, is older than the branch. I did not run the full health check or the test suite.
- **State left behind:** I changed nothing in the worktree. It holds four untracked `docs/reviews/code-fact-check-report-*` files that are not mine. No probe process is still running. Probe files are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-silent-gaps/sec3`.
