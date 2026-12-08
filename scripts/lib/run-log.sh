#!/bin/bash
# run-log.sh: readers for the bats run logs scripts/run-tests.sh records in
# .bats/.bats/run-logs/ (see "Run logs" and "Resumed logs" in that script's
# header). Sourced by scripts/run-tests.sh and scripts/test-run-report.sh;
# defines functions only. Not to be confused with runtime-log.sh, the dev
# cycle's timing log.
#
# A log line is "<state> <absolute file>\t<encoded test name>", <state> being
# passed, failed, or "status-filtered <filter>": a test a --filter-status run
# (--failed, --resume) did not run because of its result in the log before,
# or one bats carried over from that log's own status-filtered lines for the
# same filter.

# run_log_newest <dir>: the newest run log's name, or empty. bats takes the
# first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is
# the same pick while the runner keeps <dir> to logs (the fold's temp file is
# elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE.
run_log_newest() {
  [[ -d "$1" ]] || return 0
  find "$1" -maxdepth 1 -type f -name '*.log' -printf '%f\n' | sort -r | sed -n 1p
}

# run_log_folded <log> <prev>: print <log> with each status-filtered line
# whose test has a result line in <prev>, the log the run read its filter
# from, replaced by that result line, printed once however often bats listed
# the test. A status-filtered line whose test has no result in <prev> is
# printed as it is, as often as it occurs. With no <prev> file, <log> as it is.
#
# Why: bats' status-filtered line keeps only the filter, not the result, so
# a resumed run's log alone cannot say which earlier tests failed, and bats'
# own --filter-status failed would count every one of them as not passed.
# Folded, the log is a complete record on its own.
run_log_folded() {
  local log="$1" prev="$2"
  if [[ ! -f "$prev" ]]; then
    cat -- "$log"
    return
  fi
  # FILENAME, not NR == FNR, tells the files apart: bats can leave an empty
  # log (a --failed run killed before its first test ends), and with an empty
  # <prev> NR == FNR would hold for every line of <log>.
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
# number of tests the run recorded. The runner's --failed and --resume checks,
# its --failed file pick and the report all read a run's results through it. <state> is passed, failed, or
# "status-filtered <filter>" for a line the fold could not resolve.
run_log_results() {
  local log="$1" prev="$2" last_run="$3"
  run_log_folded "$log" "$prev" |
    sed -nE 's/^(passed|failed|status-filtered [a-z]+) (.*)$/\1\t\2/p' |
    awk -F'\t' 'FILENAME == ARGV[1] { if (FNR > 2) want[$0] = 1; next }
                ($2 in want) { r[$2 "\t" $3] = $1 }
                END { for (k in r) print r[k] "\t" k }' "$last_run" - |
    sort -t$'\t' -k2,2 -k3,3
}

# The two test lines bats 1.8.2's preprocessor recognises, copied from
# bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test`
# (BATS_TEST_PATTERN_COMMENT, unanchored as there).
RUN_LOG_TEST_RE='^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)$'
RUN_LOG_TEST_RE_COMMENT='[[:blank:]]*([^[:blank:]()]+)[[:blank:]]*\(?\)?[[:blank:]]+\{[[:blank:]]+#[[:blank:]]*@test[[:blank:]]*$'

# run_log_count <file>: how many tests bats would find (run_log_names --count).
run_log_count() {
  run_log_names "$1" --count
}

# run_log_encode <name> <var>: set <var> to bats 1.8.2's log name for a test
# named <name>, a copy of bats_encode_test_name in bats-preprocess. Encoding a
# known name and matching it is exact; decoding a log name is not, as "-e91"
# can be U+0E91 or "é" followed by "1".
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
