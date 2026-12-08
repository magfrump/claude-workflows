#!/usr/bin/env bash
# Report the results so far of the last scripts/run-tests.sh run in this
# checkout, from its run log: while it is still running, after it finished,
# or after it was stopped partway (a kill, a crash, a machine reset).
#
# Usage:
#   scripts/test-run-report.sh
#
# It prints how many of the run's tests have a result and how many failed,
# which files are complete, partway or not started, each failed test's file
# and name, and the command that comes next: --resume when the run stopped
# before its end, --failed when it ended with failures.
#
# It reads .bats/last-run (the run's files and test count) and the newest log
# in .bats/.bats/run-logs/, as scripts/run-tests.sh writes them (see "Run
# logs" and "Resumed logs" in its header). It writes nothing and does not
# wait for the run lock; to say whether a run is in progress it tries the
# lock for an instant, so a run started in that instant can exit 1 with
# "another run-tests.sh run is in progress".
#
# A file's test total is counted from the file as it is now, with the @test
# pattern bats' preprocessor uses (run_log_count), so it runs no bats and no
# test code; after a suite was edited it can disagree with the run's own
# total. A failed test's name is found by encoding each name in its file as
# bats does and matching (run_log_names); a name no longer in the file shows
# in bats' encoding.
#
# Exit status: 0 when a report was printed, 1 when there is no recorded run,
# 2 for a bad argument.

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

expected="$(sed -n 's/^expected=//p' "$LAST_RUN")"
prev_log="$(sed -n 's/^prev-log=//p' "$LAST_RUN")"
last_log="$(run_log_newest "$RUN_LOG_DIR")"
mapfile -t files < <(sed '1,2d' "$LAST_RUN")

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
    echo "The last run left no log of its own: it was stopped before any test ended, or a Ctrl-C deleted it. Run the tests again."
  fi
  exit 0
fi

# The log as one record, as the runner's --failed and --resume checks read it.
results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"

count_state() { [[ -z "$results" ]] && { echo 0; return; }; awk -F'\t' -v s="$1" '$1 ~ s' <<< "$results" | wc -l; }
recorded=0
[[ -n "$results" ]] && recorded="$(wc -l <<< "$results")"
passed="$(count_state '^passed$')"
failed="$(count_state '^failed$')"
unresolved="$(count_state '^status-filtered')"

complete=false
[[ "$expected" =~ ^[0-9]+$ && "$recorded" -eq "$expected" ]] && complete=true
case "$state:$complete" in
  running:*)    verdict="in progress" ;;
  stopped:true) verdict="ended" ;;
  *)            verdict="stopped before its end" ;;
esac

echo "Run log: $last_log ($verdict)"
line="Recorded $recorded of ${expected:-?} tests: $passed passed, $failed failed"
[[ "$unresolved" -gt 0 ]] && line+=", $unresolved skipped by --failed/--resume with no earlier result"
[[ "$expected" =~ ^[0-9]+$ ]] && line+=", $((expected - recorded)) without a result"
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
  echo "Next: wait for the run. To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>); a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log. Then scripts/run-tests.sh --resume."
elif [[ "$complete" != true ]]; then
  echo "Next: scripts/run-tests.sh --resume runs the tests without a result (under the same wrapper as the run, e.g. scripts/confine-tests.sh -- scripts/run-tests.sh --resume)."
elif [[ "$failed" -gt 0 ]]; then
  echo "Next: scripts/run-tests.sh --failed re-runs the $failed failed tests."
else
  echo "Every test passed."
fi
