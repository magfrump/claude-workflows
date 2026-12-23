#!/usr/bin/env bash
# Report the results so far of the last scripts/run-tests.sh run in this
# checkout, from its run log: while it is still running, after it finished,
# or after it was stopped partway (a kill, a crash, a machine reset).
#
# Usage:
#   scripts/test-run-report.sh
#
# It prints how many tests have a result and how many failed, which files are
# complete, partway or not started, each failed test's name, and what comes
# next, by the runner's own rule (run_log_verdict in lib/run-log.sh).
# It reads .bats/last-run and the last two run logs and writes nothing. It
# tries the run lock for an instant, so a run started then can fail to lock.
# A file's total is counted from the file as it is now, as bats' preprocessor
# finds tests, running no bats and no test code; after an edit it can differ
# from the run's. A failed name no longer in its file shows in bats' encoding.
# A test killed with the run can count as failed: on a TERM bats' exit trap
# records it unless the process reading bats' output died first.
#
# Exit status: 0 when a report or a one-line state was printed, 1 when
# .bats/last-run is missing, 2 for a bad argument.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
RUN_LOG_DIR="$REPO_ROOT/.bats/.bats/run-logs"
RUN_LOCK="$REPO_ROOT/.bats/lock"
LAST_RUN="$REPO_ROOT/.bats/last-run"

case "${1:-}" in
  "") ;;
  -h|--help) sed -n '2,/^$/{ s/^# //; s/^#$//; p }' "$0"; exit 0 ;;
  *) echo "Usage: $0" >&2; exit 2 ;;
esac

# shellcheck source=lib/run-log.sh
source "$REPO_ROOT/scripts/lib/run-log.sh"

if [[ ! -f "$LAST_RUN" ]]; then
  echo "No recorded run in this checkout (.bats/last-run is missing)." >&2
  exit 1
fi

expected="$(run_log_field "$LAST_RUN" expected)"
prev_log="$(run_log_field "$LAST_RUN" prev-log)"
last_log="$(run_log_newest "$RUN_LOG_DIR")"
mapfile -t files < <(run_log_files "$LAST_RUN")

# Running: the lock is held. A missing flock or lock file says nothing.
state=stopped
if [[ -f "$RUN_LOCK" ]] && command -v flock > /dev/null &&
   ! flock -n "$RUN_LOCK" true 2>/dev/null; then
  state=running
fi

if [[ -z "$last_log" || "$last_log" == "$prev_log" ]]; then
  if [[ "$state" == running ]]; then
    echo "A run is in progress and no test has ended yet (${#files[@]} files, ${expected:-?} tests)."
  else
    echo "The last run left no log of its own: it was stopped before any test ended, a Ctrl-C deleted it, or it started in the same second as the run before. Run the tests again."
  fi
  exit 0
fi

# The log as one record, as the runner's --failed and --resume checks read it.
results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"

count_state() { [[ -z "$results" ]] && { echo 0; return; }; awk -F'\t' -v s="$1" '$1 ~ s' <<< "$results" | wc -l; }
recorded=0
[[ -n "$results" ]] && recorded="$(wc -l <<< "$results")"
passed="$(count_state '^(passed|status-filtered failed)$')"
failed="$(count_state '^failed$')"
unresolved="$(count_state '^status-filtered missed$')"

# The runner's verdict decides what is next; the count, the label.
next="$(run_log_verdict "$results" "$expected")"
verdict=ended
[[ "$expected" =~ $RUN_LOG_COUNT_RE && "$recorded" -eq "$expected" ]] ||
  verdict="stopped before its end, or a setup_file failed"
[[ "$state" == running ]] && verdict="in progress"

echo "Run log: $last_log ($verdict)"
line="Recorded $recorded of ${expected:-?} tests: $passed passed, $failed failed"
[[ "$unresolved" -gt 0 ]] && line+=", $unresolved skipped by --resume with no earlier result"
[[ "$expected" =~ $RUN_LOG_COUNT_RE ]] && line+=", $((expected - recorded)) without a result"
echo "$line"

# Per file: complete, partway, not started. One pass counts each file's
# recorded tests.
declare -A have_of=()
if [[ -n "$results" ]]; then
  while IFS=$'\t' read -r n f; do
    have_of[$f]=$n
  done < <(awk -F'\t' '{ n[$2]++ } END { for (f in n) print n[f] "\t" f }' <<< "$results")
fi
partial=() untouched=() done_count=0
for f in "${files[@]}"; do
  [[ -z "$f" ]] && continue
  have="${have_of[$f]:-0}"
  total="?"
  [[ -f "$f" ]] && total="$(run_log_count "$f")"
  rel="${f#"$REPO_ROOT"/}"
  if [[ "$have" -eq 0 ]]; then
    untouched+=("$rel ($total)")
  elif [[ "$total" =~ ^[0-9]+$ && "$have" -ge "$total" ]]; then
    done_count=$((done_count + 1))
  else
    partial+=("$rel ($have of $total)")
  fi
done
echo "Files: ${#files[@]} selected, $done_count complete, ${#partial[@]} partway, ${#untouched[@]} not started"
if [[ ${#partial[@]} -gt 0 ]]; then
  echo "  Partway (a run in order stopped, or is, in the last one):"
  printf '    %s\n' "${partial[@]}"
fi
if [[ ${#untouched[@]} -gt 0 ]]; then
  echo "  Not started:"
  printf '    %s\n' "${untouched[@]}"
fi

if [[ "$failed" -gt 0 ]]; then
  echo ""
  echo "Failed ($failed):"
  declare -A name_of=() named=()
  while IFS=$'\t' read -r _ f id; do
    if [[ -z "${named[$f]:-}" ]]; then
      named[$f]=1
      if [[ -f "$f" ]]; then
        while IFS=$'\t' read -r enc name; do
          name_of["$f"$'\t'"$enc"]="$name"
        done < <(run_log_names "$f")
      fi
    fi
    echo "  ${f#"$REPO_ROOT"/}: ${name_of["$f"$'\t'"$id"]:-$id}"
  done < <(awk -F'\t' '$1 == "failed"' <<< "$results")
fi

echo ""
if [[ "$state" == running ]]; then
  echo "Next: wait for the run. To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>); a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log. Then scripts/run-tests.sh --resume, under the same wrapper as the run."
elif [[ "$next" == partial ]]; then
  echo "Next: scripts/run-tests.sh --resume runs the tests without a result (under the same wrapper as the run, e.g. scripts/confine-tests.sh -- scripts/run-tests.sh --resume). If a resume adds no result, a setup_file failed or a file did not parse: the run's output names it. A test killed with the run can be listed as failed; --failed re-runs it once the run is complete."
elif [[ "$next" == unresolved ]]; then
  echo "Next: run the full selection again. $unresolved test(s) a --resume skipped have no earlier result (a log of the chain is gone), so --failed and --resume refuse this log."
elif [[ "$failed" -gt 0 ]]; then
  echo "Next: scripts/run-tests.sh --failed re-runs the $failed failed tests."
else
  echo "Every test passed."
fi
