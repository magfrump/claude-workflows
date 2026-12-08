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

# run_log_newest <dir>: the name of the newest run log; empty when there is
# none. bats takes the first name of `ls -1r` in <dir>, whatever its suffix;
# this lists only *.log files, which is the same pick as long as the runner
# keeps <dir> to logs (its fold writes its temp file elsewhere). `sed -n 1p`
# reads all of its input, so a long listing cannot SIGPIPE sort under pipefail.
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
  awk '
    NR == FNR {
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
# number of tests the run recorded, which the runner's --failed and --resume
# checks and the report both use. <state> is passed, failed, or
# "status-filtered <filter>" for a line the fold could not resolve.
run_log_results() {
  local log="$1" prev="$2" last_run="$3"
  run_log_folded "$log" "$prev" |
    sed -nE 's/^(passed|failed|status-filtered [a-z]+) (.*)$/\1\t\2/p' |
    awk -F'\t' 'NR == FNR { if (FNR > 2) want[$0] = 1; next }
                ($2 in want) { r[$2 "\t" $3] = $1 }
                END { for (k in r) print r[k] "\t" k }' "$last_run" - |
    sort -t$'\t' -k2,2 -k3,3
}

# The @test line bats 1.8.2's preprocessor recognises (BATS_TEST_PATTERN in
# bats-preprocess), and an ERE for grep with the same match.
RUN_LOG_TEST_RE='^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)$'
RUN_LOG_TEST_ERE='^[[:blank:]]*@test[[:blank:]]+.*[^[:blank:]][[:blank:]]+\{'

# run_log_count <file>: how many tests bats finds in a .bats file, counted the
# way its preprocessor finds them, without running bats or the file.
run_log_count() {
  grep -cE -- "$RUN_LOG_TEST_ERE" "$1" || true
}

# run_log_encode <name> <var>: set <var> to bats 1.8.2's log name for a test
# named <name>: a copy of bats_encode_test_name in bats-preprocess. A name of
# only alphanumerics, spaces, "_" and "-" writes "_" as -5f, then "-" as -2d
# (so "_" ends up -2d5f), then " " as "_". Any other name keeps alphanumerics,
# writes " " as "_" and every other character as "-" and its hex code (a code
# point in a UTF-8 locale, so an em dash is -2014). Encoding a known name and
# matching it is exact; decoding a log name is not, as "-2014" cannot be told
# from "-20" followed by "14".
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

# run_log_names <file>: print "<encoded name>\t<name>" for each test of a
# .bats file, found and named as bats' preprocessor does (quotes around the
# name stripped, CRs dropped).
run_log_names() {
  local line name encoded
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line//$'\r'/}"
    [[ "$line" =~ $RUN_LOG_TEST_RE ]] || continue
    name="${BASH_REMATCH[1]#[\'\"]}"
    name="${name%[\'\"]}"
    run_log_encode "$name" encoded
    printf '%s\t%s\n' "$encoded" "$name"
  done < "$1"
}
