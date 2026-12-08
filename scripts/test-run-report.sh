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
# Counting a file's tests takes `bats --count` per file (about 5 s for the
# whole suite). Test names are decoded from bats' log encoding; a non-ASCII
# character shows as bats wrote it ("-2014" for an em dash, say).
#
# Exit status: 0 when a report was printed, 1 when there is no recorded run.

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

# The log as one record: status-filtered lines resolved, one line per test of
# this run's files, the last line winning for a test written twice.
results="$(run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" |
  sed -nE 's/^(passed|failed|status-filtered [a-z]+) (.*)$/\1\t\2/p' |
  awk -F'\t' 'NR == FNR { want[$0] = 1; next }
              ($2 in want) { r[$2 "\t" $3] = $1 }
              END { for (k in r) print r[k] "\t" k }' <(printf '%s\n' "${files[@]}") - |
  sort -t$'\t' -k2,2 -k3,3)"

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

# Per file: complete, partway, not started.
partial=() untouched=() done_count=0
for f in "${files[@]}"; do
  [[ -z "$f" ]] && continue
  have=0
  [[ -n "$results" ]] && have="$(awk -F'\t' -v f="$f" '$2 == f' <<< "$results" | wc -l)"
  total="$(bats --count "$f" 2>/dev/null)" || total="?"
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
  awk -F'\t' '$1 == "failed" { print $3 }' <<< "$results" | run_log_decode |
    paste -d '\t' <(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results") - |
    while IFS=$'\t' read -r f name; do
      echo "  ${f#"$REPO_ROOT"/}: $name"
    done
fi

echo ""
if [[ "$state" == running ]]; then
  echo "Next: wait for the run, or stop it with kill -TERM on its bats process (Ctrl-C makes bats delete this log), then scripts/run-tests.sh --resume."
elif [[ "$complete" != true ]]; then
  echo "Next: scripts/run-tests.sh --resume runs the tests without a result (under the same wrapper as the run, e.g. scripts/confine-tests.sh -- scripts/run-tests.sh --resume)."
elif [[ "$failed" -gt 0 ]]; then
  echo "Next: scripts/run-tests.sh --failed re-runs the $failed failed tests."
else
  echo "Every test passed."
fi
