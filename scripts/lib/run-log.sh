#!/bin/bash
# run-log.sh: readers for the bats run logs scripts/run-tests.sh records in
# .bats/.bats/run-logs/ (see its header); sourced by it and by
# scripts/test-run-report.sh. Not runtime-log.sh, the dev cycle's timing log.
# A log line is "<state> <absolute file>\t<encoded test name>", <state> being
# passed, failed, or "status-filtered <filter>": a test a --filter-status run
# (--failed, --resume) skipped for its result in the log before, or carried
# over from that log's own status-filtered lines for the same filter.

# run_log_newest <dir>: the newest run log's name, or empty. bats takes the
# first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is
# the same pick while the runner keeps <dir> to logs (the fold's temp file is
# elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE.
run_log_newest() {
  [[ -d "$1" ]] || return 0
  find "$1" -maxdepth 1 -type f -name '*.log' -printf '%f\n' | sort -r | sed -n 1p
}

# run_log_folded <log> <prev>: <log> with each status-filtered line whose
# test has a result in <prev> (the log the run filtered from) replaced by that
# result, once per test; other lines as they are. No <prev> file: <log>.
# Why: a status-filtered line keeps no result, so a resumed log alone cannot
# say which earlier tests failed; folded, it is a complete record.
run_log_folded() {
  local log="$1" prev="$2"
  if [[ ! -f "$prev" ]]; then
    cat -- "$log"
    return
  fi
  # FILENAME, not NR == FNR, tells the files apart: a --failed or --resume run
  # that skipped nothing and ended no test leaves an empty log; with that as <prev>
  # NR == FNR would hold for every line of <log>.
  awk '
    FILENAME == ARGV[1] {
      if ($0 ~ /^(passed|failed) /) { t = $0; sub(/^[a-z]+ /, "", t); r[t] = $0 }
      next
    }
    /^status-filtered [a-z]+ / {
      t = $0; sub(/^status-filtered [a-z]+ /, "", t)
      if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }
    }
    { print }
  ' "$prev" "$log"
}

# run_log_results <log> <prev> <last-run>: one line per test of the files
# <last-run> lists, "<state>\t<file>\t<encoded name>", from <log> folded over
# <prev>; the last line wins for a test written twice. Its line count is the
# number of tests the run recorded. The runner and the report both read a
# run's results through it. <state> is passed, failed, or "status-filtered
# <filter>" for a line the fold could not resolve.
run_log_results() {
  local log="$1" prev="$2" last_run="$3"
  run_log_folded "$log" "$prev" |
    sed -nE 's/^(passed|failed|status-filtered [a-z]+) (.*)$/\1\t\2/p' |
    awk -F'\t' 'FILENAME == ARGV[1] { want[$0] = 1; next }
                ($2 in want) { r[$2 "\t" $3] = $1 }
                END { for (k in r) print r[k] "\t" k }' <(run_log_files "$last_run") - |
    sort -t$'\t' -k2,2 -k3,3
}

# .bats/last-run, written before each recorded run: "expected=<bats --count>",
# "prev-log=<newest log then>", then one selected file per line. <key> is a
# literal (it is put in a sed script).
run_log_field() { sed -n "s/^$2=//p" "$1"; }
run_log_files() { sed '1,2d' "$1"; }

# run_log_verdict <results> <expected>: the one rule runner and report apply.
# unresolved: a skipped test's earlier result is gone; bats carries the line
# into every later resume, so only a full run helps. partial: results do not
# match the count (or none was recorded): a stopped run, a failed setup_file
# or unparsable file no resume fills in, or a suite edited since.
# complete: otherwise. RUN_LOG_COUNT_RE: a count bash compares as decimal.
RUN_LOG_COUNT_RE='^(0|[1-9][0-9]{0,17})$'
run_log_verdict() {
  local n=0
  [[ -n "$1" ]] && n="$(wc -l <<< "$1")"
  if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved
  elif [[ ! "$2" =~ $RUN_LOG_COUNT_RE || "$n" -ne "$2" ]]; then echo partial
  else echo complete; fi
}

# The two test lines bats 1.8.2's preprocessor recognises, copied from
# bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test`
# (BATS_TEST_PATTERN_COMMENT, unanchored as there).
RUN_LOG_TEST_RE='^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)$'
RUN_LOG_TEST_RE_COMMENT='[[:blank:]]*([^[:blank:]()]+)[[:blank:]]*\(?\)?[[:blank:]]+\{[[:blank:]]+#[[:blank:]]*@test[[:blank:]]*$'

# run_log_count <file>: how many tests bats would find in it.
run_log_count() { run_log_names "$1" --count; }

# run_log_encode <name> <var>: set <var> to bats 1.8.2's log name for a test
# named <name>, a copy of bats_encode_test_name in bats-preprocess. Encoding a
# known name and matching it is exact; decoding a log name is not: in a UTF-8
# locale "!90" and "←" both encode as "-2190".
run_log_encode() {
  local name="$1" result='test_' hex char i
  if [[ ! "$name" =~ [^[:alnum:]\ _-] ]]; then
    name="${name//_/-5f}"
    name="${name//-/-2d}"
    name="${name// /_}"
    result+="$name"
  else
    for ((i = 0; i < ${#name}; i++)); do
      char="${name:$i:1}"
      if [[ "$char" == ' ' ]]; then
        result+='_'
      elif [[ "$char" =~ [[:alnum:]] ]]; then
        result+="$char"
      else
        printf -v hex -- '-%02x' "'$char"
        result+="$hex"
      fi
    done
  fi
  printf -v "$2" '%s' "$result"
}

# run_log_names <file> [--count]: print "<encoded name>\t<name>" for each
# test of a .bats file, found and named as bats' preprocessor does (either
# test line, quotes around the name stripped, CRs dropped); with --count,
# only how many there are.
run_log_names() {
  local line name encoded n=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line//$'\r'/}"
    [[ "$line" =~ $RUN_LOG_TEST_RE || "$line" =~ $RUN_LOG_TEST_RE_COMMENT ]] || continue
    n=$((n + 1))
    [[ "${2:-}" == --count ]] && continue
    name="${BASH_REMATCH[1]#[\'\"]}"
    name="${name%[\'\"]}"
    run_log_encode "$name" encoded
    printf '%s\t%s\n' "$encoded" "$name"
  done < "$1"
  [[ "${2:-}" == --count ]] && printf '%s\n' "$n"
  return 0
}
