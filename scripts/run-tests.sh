#!/usr/bin/env bash
# Test runner that selectively executes BATS tests by category.
# Each .bats file must contain a "# @category fast|slow" tag comment.
#
# Hermeticity convention (enforced by test/fixture-hermeticity.bats):
# a suite whose code — including sourced/executed repo scripts — can invoke
# a network-capable binary (claude, curl, wget, gh) must stub it in setup()
# (create the binary under a test-local dir prepended to PATH), or opt out
# with "# @network: allowed — <reason>" in its first 15 lines.
#
# Report-dependent suites carry "# @needs-reports <skill>" and run only when
# that skill has generated reports; the rest are listed as NOT RUN (see
# "Report gating" below).
#
# Usage:
#   scripts/run-tests.sh [--fast|--slow|--all] [--failed|--resume] [--jobs N] [FILE...]
#
# Environment:
#   RUN_TESTS_NOT_RUN_FILE  When set, the number of report-dependent suites
#                           gated out is written to this file. It is
#                           unset before bats runs, so the suites (and any
#                           runner a suite starts) do not inherit the
#                           caller's value.
#
# Flags:
#   --fast    Run only fast tests (pure function tests, <1s each)
#   --slow    Run only slow tests (integration tests, script execution / file I/O)
#   --all     Run all tests (default)
#   --failed  Re-run, in the files the last recorded run covered, only the
#             tests that did not pass in it (bats --filter-status failed).
#             It takes no category flag and no FILE: a narrowed re-run would
#             record only its own files, and the next --failed would then
#             miss failures outside them. Combining them is a usage error
#             (exit 2).
#             Exits 1 when no run is recorded or the last run's log does not
#             hold a result for every test it selected (see "Run logs"); 0
#             with a message naming the last run's scope when it had no
#             failures among the selected files.
#   --resume  Finish the last recorded run after it was stopped partway (a
#             kill, a crash, a machine reset): run, in the files it selected,
#             only the tests its log holds no result for (bats --filter-status
#             missed). Like --failed it takes no category flag and no FILE, and
#             combines with --jobs; it cannot be combined with --failed (exit
#             2). Exits 1 when no run is recorded or the last run left no log
#             of its own; 0 with a message when the last run recorded every
#             test. A file .bats/last-run names must still be a .bats file
#             under test/ (else exit 1); one since removed is left out with a
#             warning. A resumed run's log, once folded (see "Resumed logs"),
#             holds a result for every test bats ran, so --failed and a further
#             --resume work from it as from an uninterrupted run.
#             A Ctrl-C'd run cannot be resumed: bats deletes its log. To end a
#             stuck test, kill that test's own process (the leaf under
#             bats-exec-test in `ps -ef --forest`): bats records it failed and
#             goes on. To stop the whole run, TERM its process group
#             (kill -TERM -- -<pgid>; `ps -o pgid= -p <bats pid>`). A TERM to
#             the bats process alone ends only that process: the suite and the
#             run lock live on, and --resume refuses until they end.
#             scripts/test-run-report.sh reports a run's results so far, while
#             it runs or after it stopped.
#   --jobs N  Run up to N test files at once (see "Parallel runs"). N is 1
#             to 999, digits only, no leading zero; anything else is a usage
#             error (exit 2). 1, the default, runs serially; N above the
#             number of selected files is lowered to it. Combines with every
#             other flag, --failed included.
#   FILE...   Run only these .bats files (absolute, or relative to the repo
#             root, NOT the current directory; each must be under test/ once
#             every symlink in its path, the file's own included, is
#             resolved). A file named twice runs once. The category flags
#             filter them; the tag check and report gating apply as in a full
#             run.
#
# Run logs: every run records per-test results in .bats/ at the repo root
# (gitignored), which is what --failed reads. bats 1.8.2 puts its run-log
# directory next to the FIRST file it is handed, and records nothing when that
# directory is missing, so the runner always hands bats an empty anchor file,
# .bats/run-log-anchor, first: the log then lands in .bats/.bats/run-logs/
# whatever the selection. The runner then execs bats, so bats' exit status and
# signal handling are the runner's own.
#
# Just before the exec it writes .bats/last-run: the selected files, their
# test count (`bats --count`, which adds about 5 s to a full run) and the
# name of the newest log before the run. bats writes a log line per test as
# the test ends, so --failed accepts the newest log (the one bats' own
# --filter-status reads) only when it is not that previous log and holds a
# result (passed, failed or status-filtered) for exactly that many of the
# selected files' tests. A log falls short when the run was killed, is still
# going, a setup_file failed or a file did not parse (bats writes no line for
# those tests). It is no newer log when the run was killed before any test
# ended, or started in the same UTC second as the run before it (bats names
# logs by the second, and a run in the same second appends to that log or,
# with --failed, writes "<time>-1.log", which ranks below "<time>.log").
# --failed refuses all of these. Known limit: a failing teardown_file leaves
# every test's line in place, so --failed then says there is nothing to
# re-run although the run failed. bats deletes the log of a Ctrl-C run itself.
#
# Resumed logs: bats writes a run that --filter-status skipped tests in
# (--failed, --resume) as "status-filtered <filter>" lines, which keep no
# result. Before --failed or --resume reads the newest log, the runner folds
# it: each such line becomes the test's result line in the log that run read
# its filter from (prev-log in .bats/last-run). That log was folded in turn
# before its own successor started, so one level always suffices, and a chain
# of resumes ends, once its last log is folded, in a log that holds a result
# for every test bats ran (none for a file whose setup_file failed or that did
# not parse). This relies on every log of the chain still being there: run
# logs are never pruned, and only this runner writes filtered logs. A
# "status-filtered missed" line the fold cannot resolve may stand for an
# earlier failure, so --failed refuses a log that still holds one. For a log
# a --failed run wrote, folding changes no outcome of the next --failed (a
# test filtered out as passed is written as passed); for a resumed log it is
# what lets --failed see the earlier segment's failures at all.
#
# Only one run at a time records in a checkout: the runner takes an flock on
# .bats/lock before reading or writing any of this, and bats inherits the
# lock's descriptor, so it is held until bats and every process it started
# have exited. A second run meanwhile exits 1. When .bats/ cannot be written
# (or flock is missing), the runner warns and runs without the lock or
# recording, and --failed exits 1.
#
# Locale: when the ambient locale (LC_ALL, else LANG) is not installed, every
# bash subprocess prints a setlocale warning to stderr, and bats' `run` folds
# that into the $output a test asserts on. The runner then exports
# LC_ALL=C.UTF-8 (C when that is missing too) and says so; a working locale
# is left alone. "Installed" is locale_installed in test/lib/hermetic-env.bash.
#
# Parallel runs: --jobs N (N > 1) hands bats `--jobs N
# --no-parallelize-within-files`, so whole files run side by side and the
# tests within a file stay serial, the only way this runner has ever run
# them: no suite has been checked for tests that interfere when run at once.
# The slowest file bounds the speedup (measured on 16 cores: --jobs 16 was
# only about 5% faster than --jobs 8). Files still share the machine: install.sh's
# agent_gate, which install-host.bats runs, refuses when procs_in_checkout
# cannot read the working directory of a live process of the user (a
# non-dumpable one, say), and under --jobs other files' processes are live
# beside it.
# bats runs files through GNU parallel: it aborts, even for one file, when no
# `parallel` is on PATH, and runs no test when the first one is not GNU
# parallel (moreutils ships one too). In both cases the runner warns and runs
# serially instead. It unsets $PARALLEL and $PARALLEL_CSH, so options the
# user set there do not reach bats' run. parallel's config files
# (~/.parallel/config, ~/.parallelrc, /etc/parallel/config and the like)
# still apply. One that breaks the run fails closed: bats reports a test
# count other than expected and exits 1. When the config stopped tests from
# running, --failed refuses the log; when it only changed the output (say
# --tag), the log is complete and --failed re-runs from it.
# bats keeps each file's output together (parallel groups output by default)
# and in file order (--keep-order), so a file's results appear once it and
# every file before it have ended. Every test still writes its own run-log
# line, so the run log, the test-count check and --failed work as in a
# serial run. bats folds parallel's stderr into its output; the locale pin
# above keeps perl's setlocale warnings out of it, and upstream parallel
# prints its citation notice only when its stderr is a terminal, which inside
# bats it never is (Debian's build never prints it). parallel's usage text,
# printed when a config file hands it a bad option, carries the same request
# to cite, so that case shows it.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
TEST_DIR="$REPO_ROOT/test"
RUN_LOG_ANCHOR="$REPO_ROOT/.bats/run-log-anchor"
RUN_LOG_DIR="$REPO_ROOT/.bats/.bats/run-logs"
RUN_LOCK="$REPO_ROOT/.bats/lock"
LAST_RUN="$REPO_ROOT/.bats/last-run"

usage() {
  echo "Usage: $0 [--fast|--slow|--all] [--failed|--resume] [--jobs N] [FILE...]" >&2
}

category="all"
category_set=false
failed_only=false
resume=false
jobs=1
requested=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --fast)   category="fast"; category_set=true; shift ;;
    --slow)   category="slow"; category_set=true; shift ;;
    --all)    category="all";  category_set=true; shift ;;
    --failed) failed_only=true; shift ;;
    --resume) resume=true; shift ;;
    --jobs)
      # At most 3 digits, so the value never overflows bash arithmetic and
      # parallel never sizes thousands of job slots. health-check.sh checks
      # HEALTH_CHECK_JOBS with this same regex: keep the two equal.
      if [[ ! "${2:-}" =~ ^[1-9][0-9]{0,2}$ ]]; then
        echo "--jobs takes a number from 1 to 999, got: ${2:-(nothing)}" >&2
        usage
        exit 2
      fi
      jobs="$2"
      shift 2
      ;;
    -h|--help)
      sed -n '2,/^$/{ s/^# //; s/^#$//; p }' "$0"
      exit 0
      ;;
    --) shift; requested+=("$@"); break ;;
    -*)
      echo "Unknown flag: $1" >&2
      usage
      exit 1
      ;;
    *) requested+=("$1"); shift ;;
  esac
done

if [[ "$failed_only" == true && "$resume" == true ]]; then
  echo "--failed and --resume cannot be combined: --resume first, then --failed" >&2
  usage
  exit 2
fi
if [[ "$resume" == true ]] && { [[ "$category_set" == true ]] || [[ ${#requested[@]} -gt 0 ]]; }; then
  echo "--resume runs the rest of the last run's own selection and takes no --fast/--slow/--all or FILE" >&2
  usage
  exit 2
fi
if [[ "$failed_only" == true ]] && { [[ "$category_set" == true ]] || [[ ${#requested[@]} -gt 0 ]]; }; then
  echo "--failed re-runs every failure of the last run and takes no --fast/--slow/--all or FILE" >&2
  usage
  exit 2
fi

mode_flag=--failed
[[ "$resume" == true ]] && mode_flag=--resume

# --- Locale pin -------------------------------------------------------------
# shellcheck source=../test/lib/hermetic-env.bash
source "$TEST_DIR/lib/hermetic-env.bash"
ambient_locale="${LC_ALL:-${LANG:-}}"
if ! locale_installed "$ambient_locale"; then
  pinned=C
  locale_installed C.UTF-8 && pinned=C.UTF-8
  export LC_ALL="$pinned"
  echo "Locale $ambient_locale is not installed; running with LC_ALL=$pinned"
fi

# --- Candidate files --------------------------------------------------------
# FILE... when given, else every .bats under test/.

# test_file_path <arg>: print <arg> (absolute, or relative to the repo root)
# fully resolved, or say why it is not a test file and return 1. Fully
# resolved (directory and file symlinks alike), so a symlink cannot lead out
# of test/ and an alias path to a real suite is accepted. --resume checks
# .bats/last-run's files with it too.
test_file_path() {
  local arg="$1" path="$1"
  [[ "$path" == /* ]] || path="$REPO_ROOT/$path"
  if [[ ! -f "$path" ]]; then
    echo "ERROR: no such test file: $arg" >&2
    return 1
  fi
  if [[ "$path" != *.bats ]]; then
    echo "ERROR: not a .bats file: $arg" >&2
    return 1
  fi
  path="$(realpath -e -- "$path")"
  if [[ "$path" != "$(realpath -e -- "$TEST_DIR")"/* ]]; then
    echo "ERROR: not under test/: $arg" >&2
    return 1
  fi
  printf '%s\n' "$path"
}

candidates=()
if [[ ${#requested[@]} -gt 0 ]]; then
  declare -A seen=()
  for arg in "${requested[@]}"; do
    path="$(test_file_path "$arg")" || exit 1
    [[ -n "${seen[$path]:-}" ]] && continue
    seen[$path]=1
    candidates+=("$path")
  done
elif [[ "$resume" == true ]]; then
  : # filled from .bats/last-run once the lock is held, below
else
  while IFS= read -r -d '' file; do
    candidates+=("$file")
  done < <(find "$TEST_DIR" -name '*.bats' -print0 | sort -z)
fi

# shellcheck source=lib/run-log.sh
source "$REPO_ROOT/scripts/lib/run-log.sh"

# newest_log: the name of the newest run log, as bats picks it (the first of
# `ls -1r`); empty when there is none (run_log_newest in lib/run-log.sh).
newest_log() {
  run_log_newest "$RUN_LOG_DIR"
}

# --- Lock and recording -----------------------------------------------------
# See "Run logs" in the header. The lock is taken before --failed reads the
# log, so it never reads one a concurrent run is still writing.
recording=false
if command -v flock > /dev/null && mkdir -p "$RUN_LOG_DIR" 2>/dev/null &&
   { : > "$RUN_LOG_ANCHOR"; } 2>/dev/null && { exec 9> "$RUN_LOCK"; } 2>/dev/null; then
  if ! flock -n 9; then
    echo "another run-tests.sh run is in progress in this checkout" >&2
    exit 1
  fi
  recording=true
elif [[ "$failed_only" == true || "$resume" == true ]]; then
  echo "ERROR: $mode_flag: cannot write the run log under ${RUN_LOG_DIR#"$REPO_ROOT"/} (or flock is missing)" >&2
  exit 1
else
  echo "WARNING: cannot write ${RUN_LOG_DIR#"$REPO_ROOT"/} (or flock is missing); running without recording (--failed will not see this run)" >&2
fi

# --failed needs a complete recorded run, and --resume an incomplete one,
# whatever the selection and gating below leave; both read the log bats'
# --filter-status will read, folded first (see "Resumed logs" in the header).
if [[ "$failed_only" == true || "$resume" == true ]]; then
  last_log="$(newest_log)"
  if [[ -z "$last_log" || ! -f "$LAST_RUN" ]]; then
    echo "$mode_flag: no recorded run in ${RUN_LOG_DIR#"$REPO_ROOT"/}; run the tests without $mode_flag first" >&2
    exit 1
  fi
  expected="$(sed -n 's/^expected=//p' "$LAST_RUN")"
  prev_log="$(sed -n 's/^prev-log=//p' "$LAST_RUN")"
  if [[ "$last_log" == "$prev_log" ]]; then
    echo "$mode_flag: the last run left no log of its own (killed before any test ended, or started in the same second as the run before it); run the full selection without $mode_flag" >&2
    exit 1
  fi
  # Fold only when there is a status-filtered line and a log it came from.
  # The temp file sits outside the log directory: bats takes the first name
  # of `ls -1r` there as the previous log, whatever its suffix.
  # The temp file is removed if the fold fails, and the folded log keeps the
  # log's own mode (mktemp creates 0600).
  if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
     grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    trap 'rm -f -- "$fold_tmp"' EXIT
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
    trap - EXIT
  fi
  # One line per test of the last run's files with a line in the log
  # (run_log_results in lib/run-log.sh, which the report counts with too).
  results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"
  recorded=0
  [[ -n "$results" ]] && recorded="$(wc -l <<< "$results")"
  if [[ "$failed_only" == true ]]; then
    if [[ ! "$expected" =~ ^[0-9]+$ || "$recorded" -ne "$expected" ]]; then
      echo "--failed: the last run ($last_log) recorded $recorded of ${expected:-?} tests: it did not complete, or a setup_file failed or a file did not parse. Run --resume to finish a run that was stopped; otherwise run the full selection without --failed" >&2
      exit 1
    fi
    # See "Resumed logs" in the header: an unresolved missed line may hide
    # an earlier failure that --failed would then skip.
    unresolved="$(grep -c $'^status-filtered missed\t' <<< "$results" || true)"
    if [[ "$unresolved" -gt 0 ]]; then
      echo "--failed: the last run ($last_log) holds $unresolved test(s) a --resume skipped whose earlier result is no longer in ${prev_log:-a previous log}; run the full selection without --failed" >&2
      exit 1
    fi
    last_scope="$(sed '1,2d' "$LAST_RUN" | wc -l)"
  else
    if [[ "$expected" =~ ^[0-9]+$ && "$recorded" -eq "$expected" ]]; then
      echo "--resume: the last run ($last_log) recorded all $expected tests; nothing to resume (scripts/test-run-report.sh reports it; --failed re-runs its failures)"
      exit 0
    fi
    # The last run's own selection, minus files since removed. Each must
    # still pass the FILE check: last-run is a record, and a checkout copied
    # with its .bats/ would otherwise run the original's suites as its own.
    while IFS= read -r file; do
      [[ -z "$file" ]] && continue
      if [[ ! -e "$file" ]]; then
        echo "WARNING: --resume: $file no longer exists; left out" >&2
        continue
      fi
      path="$(test_file_path "$file")" || {
        echo "--resume: .bats/last-run names a file this checkout does not run; run the tests without --resume" >&2
        exit 1
      }
      candidates+=("$path")
    done < <(sed '1,2d' "$LAST_RUN")
    if [[ ${#candidates[@]} -eq 0 ]]; then
      echo "--resume: none of the last run's files exists any more; run the tests without --resume" >&2
      exit 1
    fi
    echo "=== Resuming $last_log: $recorded of ${expected:-?} tests recorded; running the rest ==="
  fi
fi

# Keep the candidates matching the requested category.
collect_tests() {
  local wanted="$1"
  local files=() untagged=() file

  for file in "${candidates[@]}"; do
    # Extract the @category tag from the file (first match only)
    local tag
    tag=$(grep -m1 '^# @category ' "$file" 2>/dev/null | sed 's/^# @category //' || true)

    # An untagged suite used to be skipped with a warning, which left two
    # suites unrun by every runner. Collect them and fail below instead.
    if [[ -z "$tag" ]]; then
      untagged+=("$file")
      continue
    fi

    if [[ "$wanted" == "all" || "$tag" == "$wanted" ]]; then
      files+=("$file")
    fi
  done

  if [[ ${#untagged[@]} -gt 0 ]]; then
    printf 'ERROR: no "# @category fast|slow" tag in %s\n' "${untagged[@]}" >&2
    return 1
  fi

  [[ ${#files[@]} -eq 0 ]] || printf '%s\n' "${files[@]}"
}

matched=$(collect_tests "$category") || exit 1

if [[ -z "$matched" ]]; then
  echo "No test files matched category: $category" >&2
  exit 1
fi

# Report gating, per skill. A suite that grades generated skill reports carries
# "# @needs-reports <skill>" in its first 15 lines; it runs only when that skill's
# test/skills/<skill>/output/ holds a generated report (skill_has_reports in
# test/skills/runner-contract.bash, the definition the suites themselves use).
# Gating by tag, not filename: arithmetic-eval-format.bats lints SKILL.md and
# needs no report, so it always runs; and per skill, not globally, so one
# skill's reports never switch on another skill's suites to fail or skip.
#
# A gated-out suite is not a failure (reports are model runs, generated on
# purpose), but it is not a pass either: every one is listed as NOT RUN on
# stdout, and the count is written to $RUN_TESTS_NOT_RUN_FILE when that is set
# (scripts/health-check.sh reads it to warn). Generate reports with
# test/skills/generate-reports.bash <skill> and commit what it writes to output/
# (reports are trackable once generated; Q-071 [1]).
# shellcheck source=../test/skills/runner-contract.bash
source "$TEST_DIR/skills/runner-contract.bash"

filtered=""
not_run=()
bad_tags=()
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  # Header only (first 15 lines, as for @network), so a suite whose body writes
  # a tagged fake suite in a heredoc is not itself gated.
  needs=$(head -15 "$f" | grep -m1 -E '^# @needs-reports( |$)' || true)
  if [[ -z "$needs" ]]; then
    filtered+="$f"$'\n'
    continue
  fi
  skill="${needs#\# @needs-reports}"
  skill="${skill//[[:space:]]/}"
  # A misspelled skill would keep the suite out of every run for good.
  if [[ -z "$skill" || ! -f "$REPO_ROOT/skills/$skill/SKILL.md" ]]; then
    bad_tags+=("$f")
    continue
  fi
  if skill_has_reports "$TEST_DIR/skills" "$skill"; then
    filtered+="$f"$'\n'
  else
    not_run+=("${f#"$TEST_DIR"/} [$skill]")
  fi
done <<< "$matched"
matched="${filtered%$'\n'}"

if [[ ${#bad_tags[@]} -gt 0 ]]; then
  printf 'ERROR: "# @needs-reports <skill>" must name a skill with skills/<skill>/SKILL.md in %s\n' "${bad_tags[@]}" >&2
  exit 1
fi

if [[ -n "${RUN_TESTS_NOT_RUN_FILE:-}" ]]; then
  echo "${#not_run[@]}" > "$RUN_TESTS_NOT_RUN_FILE"
fi
# The file is this run's answer to its caller, so bats and the suites must not
# inherit the path: a suite that runs the runner again (eval-helpers-gating.bats
# does, with no override) would otherwise overwrite the caller's count with its
# fixture's (Q-110: the health check said 4 where this run listed 50). Refusing
# an inherited value instead cannot work, since the health check itself passes
# it through the environment.
unset RUN_TESTS_NOT_RUN_FILE

if [[ ${#not_run[@]} -gt 0 ]]; then
  echo "=== NOT RUN: ${#not_run[@]} report-dependent suite(s) — no generated reports for their skill ==="
  printf '  %s\n' "${not_run[@]}"
  echo "  Generate with: bash test/skills/generate-reports.bash <skill>"
  echo ""
fi

# --failed: keep the files with a failure in the last run. Its log holds a
# line for every test of every file it covered (checked above): passed,
# failed, or status-filtered (skipped by an earlier --failed because it had
# passed). So "has a failed line" is exactly bats' "did not pass". Files the
# last run did not cover are out of its scope and left out.
if [[ "$failed_only" == true && -n "$matched" ]]; then
  # Log lines are "failed <absolute file>\t<test id>".
  failed_files="$(sed -n 's/^failed //p' "$RUN_LOG_DIR/$last_log" | cut -f1 | sort -u)"
  kept=""
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    if grep -qxF "$f" <<< "$failed_files"; then
      kept+="$f"$'\n'
    fi
  done <<< "$matched"
  matched="${kept%$'\n'}"
  if [[ -z "$matched" ]]; then
    echo "--failed: no failed tests among the selected files in the last recorded run ($last_log, $last_scope file(s)); nothing to re-run"
    exit 0
  fi
fi

if [[ -z "$matched" ]]; then
  echo "No runnable test files after report-gating for category: $category"
  exit 0
fi

if [[ "$failed_only" == true ]]; then
  echo "=== Re-running failed $category tests ==="
elif [[ "$resume" == true ]]; then
  echo "=== Running the rest of the last run ==="
else
  echo "=== Running $category tests ==="
fi
echo "$matched" | while read -r f; do
  echo "  $(basename "$f")"
done
echo ""

mapfile -t files <<< "$matched"
bats_args=()
[[ "$failed_only" == true ]] && bats_args+=(--filter-status failed)
[[ "$resume" == true ]] && bats_args+=(--filter-status missed)
# See "Parallel runs" in the header. N is first lowered to the file count,
# so a one-file run needs no parallel. Otherwise bats needs GNU parallel, so
# that is what is checked: the first `parallel` on PATH, the one
# bats runs, with --plain so the user's parallel config cannot fail the check.
requested_jobs="$jobs"
(( jobs > ${#files[@]} )) && jobs=${#files[@]}
# bats reads BATS_NUMBER_OF_PARALLEL_JOBS when it is given no --jobs flag,
# so an inherited one would run a --jobs 1 run in parallel, within files
# too; it reads BATS_NO_PARALLELIZE_ACROSS_FILES either way, and an
# inherited one aborts a --jobs 1 run and serializes a --jobs N run.
unset BATS_NUMBER_OF_PARALLEL_JOBS BATS_NO_PARALLELIZE_ACROSS_FILES
if [[ "$jobs" -gt 1 ]]; then
  unset PARALLEL PARALLEL_CSH
  if [[ "$(parallel --plain --version 2>/dev/null)" == "GNU parallel"* ]]; then
    bats_args+=(--jobs "$jobs" --no-parallelize-within-files)
  else
    echo "WARNING: --jobs $requested_jobs needs GNU parallel, and the first parallel on PATH is missing or is not GNU parallel; running serially" >&2
  fi
fi

if [[ "$recording" == true ]]; then
  bats_args+=("$RUN_LOG_ANCHOR")
  # See "Run logs" in the header. A count bats cannot give is recorded as "?",
  # which --failed refuses.
  expected="$(bats --count "${files[@]}" 2>/dev/null)" || expected="?"
  {
    echo "expected=$expected"
    echo "prev-log=$(newest_log)"
    printf '%s\n' "${files[@]}"
  } > "$LAST_RUN"
fi

# Pass all matched files to bats in a single invocation for proper TAP output,
# the (test-free) run-log anchor first — see "Run logs" in the header. fd 9
# (the lock) stays open in bats.
exec bats "${bats_args[@]}" "${files[@]}"
