Commit: 63555aa3

## Submitted Claims

Checked 2026-12-23. 5 claims: 5 verified. The probes ran on `git archive 63555aa3` copies under `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/p3sc` (cwd of every command, called $P below), with stub runners and a stub `bats`. Neither the real suites nor `scripts/health-check.sh` as a whole was run. Scripts and raw output are in $P, a scratch directory that is not kept, so the figures that matter are repeated here.

### S1: `_run_suites` passes a non-zero runner status on, so a red set sets FAIL=1; also when the temporary directory is gone, the run-log directory is missing, or `rm -rf` fails

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:496-511`, `scripts/health-check.sh:554-571`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fast and the slow set with each of the three faults, a runner killed by a signal, and a red set whose log holds a failed test; does not establish that `run-tests.sh` itself returns non-zero for every failure, nor the behaviour on a full disk.

The status is taken before anything else can change it and is returned last: `HEALTH_CHECK_SKIP_BATS=1 "$@" || rc=$?` (`scripts/health-check.sh:505`) and `return "$rc"` (`:509`). Both callers test it with `if`, which switches `set -e` off inside, so a failing `_note_load` cannot end or change the run. `fail` comes before `_say_load` and `rm -rf` in both branches (`:555-557`, `:568-571`), and the removal is guarded: `rm -rf "$nr_dir" || warn "could not remove $nr_dir"` (`:571`).

| Probe | Set | Result |
|---|---|---|
| Runner exits 7 / exits 3 | fast / slow | FAIL=1, exit 1 |
| Runner killed with KILL | fast | FAIL=1, exit 1 |
| Runner deletes the temporary directory, then fails | fast, slow | FAIL=1, exit 1, plus a "No such file or directory" line from `:491` |
| No run-log directory | fast, slow | FAIL=1, exit 1 |
| `rm -rf` fails (a read-only subdirectory) | fast, slow | FAIL=1, exit 1, "could not remove" warning |
| Red, with a failed test in the log | fast | FAIL=1, exit 1, one reading printed |

Beside the claim: when `mktemp -d` itself fails (`:552`), the script stops at once with status 1 through `set -e`. That is red too, but FAIL is not set.

**Evidence:** `scripts/health-check.sh:482-576`; `bash c125.sh "$P"`, 2026-12-23T23:35:46Z, exit 0, output `out-c125.txt`; `bash extra.sh "$P"`, 23:36:41Z, exit 0, output `out-extra.txt`
**Legibility-target:** the person deciding whether this branch can merge

### S2: Stopping the watching loop does not hang the run where TERM is ignored, and the loop ends by itself after the script is killed with KILL

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:503-507`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a normal stop with TERM ignored, and the loop's end once the killed script has been reaped by its parent or by PID 1 of this container; does not cover a parent that never reaps it (the loop then goes on), a process id reused within one look, or the test runner, which goes on after the script is killed.

The loop is stopped with a signal that cannot be ignored: `kill -KILL "$watcher" 2>/dev/null || true` (`:506`). With `trap '' TERM`, a look every 20 s and the output read through a pipe, a green and a red run each ended in 0.2 s, so neither the `wait` nor the leftover `sleep` held them.

The loop's own condition is `while sleep "$LOAD_POLL" && kill -0 "$$"` (`:503`). `kill -0` still succeeds on a killed process that nobody has reaped:

| Script killed with KILL | Loop |
|---|---|
| Not yet reaped (state Z), after two more looks | Still running |
| Then reaped, look every 0.3 s / 2 s | Gone after 0.25 s / 0.15 s (at most one look) |
| Its parent already gone, so PID 1 reaps it | Gone when checked 2 s later |

In a normal run the parent is `flock` or a shell, which waits for the script (paraphrased — no quote available because the reaping is done by those programs, not by this repo's code).

**Evidence:** `scripts/health-check.sh:494-510`, `scripts/health-check.sh:1285-1309`; `bash c125.sh "$P"` (as S1); `python3 c2kill.py "$P"`, 2026-12-23T23:36:04Z, exit 0, output `out-c2kill.txt`; `out-extra.txt` (as S1)
**Legibility-target:** the person deciding whether this branch can merge

### S3: A `# @category` other than fast or slow ends scripts/run-tests.sh with status 1 before a test starts, with --fast, --slow and --all

**Submitted by:** security-reviewer
**Location:** `scripts/run-tests.sh:398-420`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first line starting with `# @category ` in each file the run considers; does not cover a second, mistyped tag below a good one (ignored) or, when files are named, a mistyped file that is not among them (not looked at).

The check is `if [[ "$tag" != fast && "$tag" != slow ]]; then` (`scripts/run-tests.sh:399`), before the filter on the wanted category. The failure ends the run at `matched=$(collect_tests "$category") || exit 1` (`:420`), ahead of both calls of bats (`:561`, `:572`).

A stub `bats` counted its calls. With each of `--fast`, `--slow` and `--all`, these gave exit 1 and no call: `fsat`, `Fast`, `fast` with a carriage return, `fast` with a trailing blank, and `fast slow`. An empty tag, a tab after `@category`, an indented tag and a NUL byte above the tag also gave exit 1 and no call, through the older "no tag" error. `fsat` did the same with no flag and with `--jobs 4 --fast`.

Exit 0, as the scope says: `# @category fast` followed by `# @category fsat`, and `--fast test/good.bats` with the mistyped file elsewhere under `test/`.

**Evidence:** `scripts/run-tests.sh:382-425`, `scripts/run-tests.sh:557-572`; `bash c3.sh "$P/k"`, 2026-12-23T23:36:18Z, exit 0, output `out-c3.txt`
**Legibility-target:** the person deciding whether this branch can merge

### S4: For a listed path that `git ls-files` finds, check 11 starts no `git log --full-history`

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:1008-1009`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number of `--full-history` calls per listed path (file, `dir/`, glob, staged new file); does not say check 11 is free for such a path (one `git ls-files` each, plus one `git log --since` per doc) and measures no time.

The second lookup runs only when the first succeeded with nothing found: `|| { [[ -z "$found" ]] \` (`:1008`), continued by `&& ! found="$(git -C "$REPO_ROOT" log -1 --full-history --format=%h -- "$path" 2>/dev/null)"; }; then` (`:1009`).

A `git` wrapper logged every call of `check_doc_freshness` in a small repo:

| Listed | `--full-history` calls |
|---|---|
| `src/a.sh` | 0 |
| `src/, src/*.sh, src/new.sh` (the last only staged) | 0 |
| `src/a.sh (nope.sh)` | 0 |
| `gone.sh` (deleted) | 1 |
| `nope.sh` (never tracked) | 1 |
| `src/a.sh, gone.sh` | 1, for `gone.sh` |

**Evidence:** `scripts/health-check.sh:962-1032`; `bash c4.sh "$P"`, 2026-12-23T23:36:20Z, exit 0, output `out-c4.txt`
**Legibility-target:** the person deciding whether this branch can merge

### S5: When both test sets are green and no failed test appears in the run log, check 5 takes no load reading

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:482-510`, `scripts/health-check.sh:554-570`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers calls of `_load_reading`; does not say the watching is free (every 2 s the loop still lists the log directory and counts failed lines), and does not hold if the newest log is removed during a set and an older one with failures becomes the newest.

`_load_reading` has two callers. `_say_load` is called only in the two red branches (`:556`, `:569`). `_note_load` calls it only behind `if (( n > ${seen:-$n} ))` (`:488`), where `n` counts the failed lines of the newest log and the first look only records it.

With `_load_reading` wrapped to count its calls, and a failed test in an earlier run's log:

| Both sets green | Readings |
|---|---|
| New logs with only passed tests | 0 |
| No run-log directory | 0 |
| Temporary directory deleted during the run | 0 |
| Contrast: a failed line is added to each new log | 2 |
| Newest log removed during each set, an older one has a failed line | 2 (not printed) |

The last row was forced by the stub runner; no path in this repo that does it in a green run was looked for.

**Evidence:** `scripts/health-check.sh:461-576`; `bash c125.sh "$P"` (as S1), output `out-c125.txt`
**Legibility-target:** the person deciding whether this branch can merge

## Goal-Alignment Note

- Success criterion (restated verbatim): a report at the output path with one entry per claim.
- Answered: yes, five claims, five verdicts, all executed
- Out of scope: the real suites, a full health check and any timing under load (the brief rules them out)
- Escalate: nothing
- Decisions I made: S2 is Verified, not Mostly accurate, because a killed script is reaped in every normal way of starting it; the unreaped case is in its scope. Raw output stays in the scratch directory, not under `docs/reviews/execution-logs/`, because the brief allows one file in the worktree.
