# shellcheck shell=bash
# Shared readers for the bats run logs scripts/run-tests.sh records in
# .bats/.bats/run-logs/ (see "Run logs" in that script's header). Sourced by
# scripts/run-tests.sh and scripts/test-run-report.sh; defines functions only.
#
# A log line is "<state> <absolute file>\t<encoded test name>", <state> being
# passed, failed, or "status-filtered <filter>" for a test that a
# --filter-status run (--failed, --resume) did not run because of its result
# in the run before.

# run_log_newest <dir>: the name of the newest run log, as bats picks it (the
# first of `ls -1r`); empty when there is none. `sed -n 1p` reads all of its
# input, so a long listing cannot SIGPIPE sort under pipefail.
run_log_newest() {
  [[ -d "$1" ]] || return 0
  find "$1" -maxdepth 1 -type f -name '*.log' -printf '%f\n' | sort -r | sed -n 1p
}

# run_log_folded <log> <prev>: print <log> with each "status-filtered ..."
# line replaced by that test's result line in <prev>, the log the run read
# its filter from; a test with no result in <prev> keeps its line, and a test
# bats listed twice is printed once. With no <prev> file, <log> as it is.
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

# run_log_decode: read encoded test names on stdin, print them readable.
# bats writes " " as "_" and any other non-alphanumeric character as
# "-<hex code point>"; only two-digit printable ASCII codes are decoded,
# since a wider code point cannot be told from the digits that follow it.
run_log_decode() {
  awk '
    BEGIN { for (i = 32; i < 127; i++) chr[sprintf("%02x", i)] = sprintf("%c", i) }
    {
      s = $0; sub(/^test_/, "", s); out = ""
      while (s != "") {
        c = substr(s, 1, 1)
        if (c == "_") { out = out " "; s = substr(s, 2) }
        else if (c == "-" && (substr(s, 2, 2) in chr)) { out = out chr[substr(s, 2, 2)]; s = substr(s, 4) }
        else { out = out c; s = substr(s, 2) }
      }
      print out
    }'
}
