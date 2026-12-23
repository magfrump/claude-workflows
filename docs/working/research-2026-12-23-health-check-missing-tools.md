# Research and plan: the health check fails when it cannot run its tests or its lint

- **Goal**: `scripts/health-check.sh` fails, and says what went unchecked, when `bats` or `shellcheck` is missing or when its lint cannot list every file.
- **Problem framing**: a run can end "All checks passed." having checked nothing. Considered and discarded: "the image might lose a tool" (an image check), because the script's exit is what callers trust, wherever it runs.
- **Project state**: this branch delivers the change, its tests and this doc · follow-up to the parallel-lint build · not blocked (cite: docs/working/research-2026-12-23-parallel-shellcheck.md)
- **Task status**: complete

## What exists

- `check_bats` and `check_shellcheck` in `scripts/health-check.sh` warned and returned when their tool was missing; only `fail` sets the exit status. [observed]
- `check_shellcheck` read two `find` calls through process substitutions, which drop the exit status. `find` also walked into the five directories whose files it left out (`-not -path` filters names, it does not stop the walk). [observed]
- `HEALTH_CHECK_SKIP_BATS=1` is set for the runs that `test/scripts/health-check.bats` makes. [observed]

## Invariants

- The files linted, and their order, stay the same. [observed, see "Same files"]
- `HEALTH_CHECK_SKIP_BATS=1` stays a warning. [observed, tested]
- H2 in `docs/constraints.md` (a gate fails closed and names what it could not check).

## Prior art

`top_files` in `scripts/lib/dev-cycle-read.sh` (commit d2dc88c9) met the same race: it lists up to three times and uses only a listing without errors.

## Gotchas

- Failure-pattern grep: FP-147, FP-174, FP-190 (see Prior failures section)
- `find` (findutils 4.9.0) exits 1 both for a directory it cannot read ("Permission denied") and for one deleted during the walk ("No such file or directory"). `-ignore_readdir_race` does not change the second. [observed]
- A directory with read but no search permission lists its files without an error. `shellcheck` then exits 2 on each, as it does for a deleted file, and `[[ -e ]]` is false for both. Only the error text of `stat` tells them apart. [observed]
- `rm -rf` removes an empty directory of mode 000, but not one with files in it, so the test's locked directories are empty. [observed]

## Prior failures

`grep -inE 'find-|shellcheck|health-check|vacuous|fail-open|exit-status|swallow|missing-tool' docs/failure-patterns.md`; these bear on the design:

- FP-147: an exit status read through a process substitution was lost. The same shape as the lint's listing.
- FP-174: a `find` failed when another process deleted an entry during the walk. The reason for the retry.
- FP-190: a swallowed failure left an empty value. Here a failed listing sets a failure even when it printed no error.

## Decision: a vanished directory against an unreadable one

Divergent design, seeded with `docs/constraints.md` and the brief. Hard: a real error always fails (H2); a vanished entry does not; same files, same order; hermetic tests (H3). Soft: S3 (reuse), S8 (small).

| # | Option | Result |
|---|---|---|
| 1 | List up to three times; only an error-free listing counts | **Chosen** |
| 2 | List once and read `find`'s messages, ignoring "No such file or directory" | Never flaky, but depends on message text for the whole gate, and d2dc88c9 rejected it for that |
| 3 | `-ignore_readdir_race` | Does not cover directories |
| 4 | A second `find` for unreadable directories (`! -readable`) | Races as the first does, and misses other errors |
| 5 | `git ls-files` | Drops untracked files, so the set changes |
| 6 | Python's `os.walk` with an error handler | Exact, but another order and a second language in the function |

Option 1 dominates (Path A): it is the repo's reviewed answer to this race (S3). It does not need to tell the two cases apart: an unreadable directory fails every try. What it can get wrong is a listing in which something vanishes three times running, which fails the check, the closed side. That is unlikely because `find` no longer enters `.git`, `.worktrees` and the other three skipped directories, where other sessions do their work.

One-line choices:

- **Prune, not filter:** nothing in a skipped directory can now fail the listing.
- **After a failed listing the listed files are still linted**, so one run shows both problems.
- **A file deleted after it was listed** (`shellcheck` exits 2 and `stat` says it does not exist) is a warning. Before, it failed the check. Any other exit 2 still fails.
- **No opt-out for a missing tool:** the message says to install it.

## The script's other checks

| Check | Can fail a run | Same gap | Here |
|---|---|---|---|
| 1 skill frontmatter | yes | No skills at all fails. A skill directory that cannot be read is skipped silently | Listed below |
| 2 workflow references | yes | A file with no references only warned. A missing file warns too, but check 3 fails for the same file | First fixed |
| 3 same workflows | yes | No: a missing file fails. If no file had references it passed, and check 2 now fails then | Covered |
| 4 fixtures and verdicts | yes | No fixtures at all passed in silence. An unreadable skill directory under `test/skills/` is skipped silently | First fixed, second listed |
| 5 suites | yes | `bats` missing. Suites left out for want of reports are out of scope | Fixed |
| 6 lint | yes | `shellcheck` missing; listing errors | Fixed |
| 8 hooks executable | yes | No hooks at all only warned | Fixed |
| 14 questions doc | yes | No: `questions.sh check` fails when a file is missing | None needed |
| 7, 8's wiring half, 9, 11, 12, 13 | no, only warn | Not applicable | Unchanged |

The lock: without `flock` the script exits 127 with bash's "command not found", having checked nothing, so it is closed. [inferred from `take_lock`]

## Who runs it without the tools

Nobody found. `rg 'health-check\.sh'` over the repo, dot files included, finds these callers: `skills/dev-cycle/SKILL.md` and `workflows/pr-prep.md` (run in the devcontainer, whose `devcontainer-config/Dockerfile` installs both tools), and the two bats suites, which need `bats` to run at all. There is no CI configuration. `test/scripts/health-check-lock.bats` runs a copy of the script in an almost empty repo and never expects exit 0. A person running it on a host without the tools now gets a failure that says what to install.

## Plan

1. `scripts/health-check.sh`: the two tool messages; `_list_shell_files` and the retry; the one-line fixes in checks 2, 4 and 8; the header.
2. `test/scripts/health-check.bats`: a case for each new failure, for the race, and for a file that exists but cannot be read.
3. Compare file lists, run the suites, review, run the full health check.

| Failure to prevent | Guard |
|---|---|
| The listing's error is dropped again | The unreadable-directory case |
| The race makes the check flaky | The deleted-directory case, with the real `find` |
| An unreadable file is taken for a deleted one | `stat` text, not `-e` |

`/pre-mortem`: not triggered (small, reverts cleanly, not an enforcement file by `hooks/live-verify-gate.sh`'s patterns). **Rollback:** `git revert -m 1` of the merge commit.

## Same files

Check 6 of the old script (0e6c7173) and of this branch ran with a `shellcheck` stub that always passes; `cmp` found the outputs identical, order included: 402 files in this worktree, 438 in the main checkout, which has files in the skipped directories.

## Tests

Six new cases. Five fail on the old script. The sixth (a file that exists but cannot be read fails) passes on both: it guards the new deleted-file branch.

- Failure-pattern skip: no new shape; the lost `find` status is FP-147's and the race is FP-174's

## Files read

Last verified: 2026-12-23
- scripts/health-check.sh
- scripts/questions.sh
- scripts/lib/dev-cycle-read.sh
- test/scripts/health-check.bats
- test/scripts/health-check-lock.bats
- docs/constraints.md
- docs/failure-patterns.md
- docs/working/research-2026-12-23-parallel-shellcheck.md

## For the dev cycle

- The roadmap item "the health check fails when `bats` or `shellcheck` is missing" can be closed.
- No guide says a missing tool is skipped (`rg` for both names near "missing", "not installed", "skip").
- **Follow-up, small:** checks 1 and 4 find their directories with shell globs, which skip an unreadable one without a word. The same gap as the lint's, not seen in practice.
