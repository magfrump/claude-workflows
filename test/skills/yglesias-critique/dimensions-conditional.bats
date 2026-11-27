#!/usr/bin/env bats
# @category fast
# The conditional dimension keyword ("cost disease", required only when the
# report has The Cost Disease Check, and then in that section's body), tested
# on hand-written reports. dimensions.bats grades one generated report, which
# omits the section, so on its own it never reaches the branch that reads the
# section's body. Here dimensions.bats itself runs, in a nested bats, against
# each report through REPORT_PATH, so the cases see the suite as it ships.

load ../critic-dimensions

setup() {
  REPORT="$BATS_TEST_TMPDIR/report.md"
}

# write_report <cost-disease section text, or empty>: a critique whose six
# unconditional sections each use their keyword, then the given section, then
# the closing section.
write_report() {
  {
    printf '# Critique\n\n'
    printf '## The Goal vs. the Mechanism\nThe goal is fine; the mechanism is not.\n\n'
    printf '## The Boring Lever\nThe boring lever is a fee waiver.\n\n'
    printf '## Follow the Money\nThe money comes from the materials budget.\n\n'
    printf '## The Scale Test\nAt scale the gap grows.\n\n'
    printf '## The Org Chart\nThe org chart puts this under circulation.\n\n'
    printf '## Adoption Survival\nAdoption depends on the board.\n\n'
    [ -z "$1" ] || printf '%b\n\n' "$1"
    printf '## Overall Assessment\nWorth doing.\n'
  } > "$REPORT"
}

# dims: run dimensions.bats on $REPORT; sets output to its TAP lines.
dims() {
  run env REPORT_PATH="$REPORT" bats --tap "$BATS_TEST_DIRNAME/dimensions.bats"
}

# The per-keyword test and the aggregate test, by name, so a renumbering of
# dimensions.bats does not silently point these at other tests.
KEYWORD_TEST='report contains cost-disease language when it has The Cost Disease Check'
AGGREGATE_TEST='report covers all Yglesias semantic dimensions'

tap_line() { printf '%s\n' "$output" | grep -E "^(not )?ok [0-9]+ $1"; }

# ran_ok <test name>: the test passed and was not skipped. (A bare "! cmd"
# line fails a bats test only as the last command of the test or helper, so
# the negative is spelled out.)
ran_ok() {
  tap_line "$1" | grep -q '^ok ' || { echo "not ok: $1"; return 1; }
  if tap_line "$1" | grep -q '# skip'; then echo "skipped: $1"; return 1; fi
}

@test "section omitted: the keyword test skips and the aggregate passes" {
  write_report ""
  dims
  [ "$status" -eq 0 ]
  tap_line "$KEYWORD_TEST" | grep -q '^ok .*# skip'
  tap_line "$AGGREGATE_TEST" | grep -q '^ok '
}

@test "section present with the phrase in its body: both pass, neither skips" {
  write_report '## The Cost Disease Check\nLibraries are not a cost disease sector.'
  dims
  [ "$status" -eq 0 ]
  ran_ok "$KEYWORD_TEST"
  ran_ok "$AGGREGATE_TEST"
}

@test "section present, phrase only in the heading: both fail" {
  write_report '## The Cost Disease Check\nNot relevant here.'
  dims
  [ "$status" -ne 0 ]
  tap_line "$KEYWORD_TEST" | grep -q '^not ok '
  tap_line "$AGGREGATE_TEST" | grep -q '^not ok '
}

@test "section at another heading level is still a section: heading-only fails" {
  write_report '### The Cost Disease Check\nNot relevant here.'
  dims
  [ "$status" -ne 0 ]
  tap_line "$KEYWORD_TEST" | grep -q '^not ok '
  tap_line "$AGGREGATE_TEST" | grep -q '^not ok '
}

@test "numbered section heading is still a section: heading-only fails" {
  write_report '## 6. The Cost Disease Check\nNot relevant here.'
  dims
  [ "$status" -ne 0 ]
  tap_line "$KEYWORD_TEST" | grep -q '^not ok '
  tap_line "$AGGREGATE_TEST" | grep -q '^not ok '
}

@test "the phrase in a later section does not count for the section's body" {
  write_report '### The Cost Disease Check\nNot relevant here.\n\n### Aside\nBaumol called it cost disease.'
  dims
  [ "$status" -ne 0 ]
  tap_line "$KEYWORD_TEST" | grep -q '^not ok '
}

@test "a subsection inside the section belongs to its body" {
  write_report '## The Cost Disease Check\nSee below.\n\n### Detail\nThis is not a cost disease sector.'
  dims
  [ "$status" -eq 0 ]
  ran_ok "$KEYWORD_TEST"
}

@test "every conditional keyword is one of the dimension keywords" {
  local entry kw found
  [ "${#YGLESIAS_CONDITIONAL_KEYWORDS[@]}" -gt 0 ]
  for entry in "${YGLESIAS_CONDITIONAL_KEYWORDS[@]}"; do
    found=""
    for kw in "${YGLESIAS_DIMENSION_KEYWORDS[@]}"; do
      [ "$kw" = "${entry%%|*}" ] && found=1
    done
    [ -n "$found" ] || { echo "${entry%%|*} is conditional but not a dimension keyword"; return 1; }
  done
}
