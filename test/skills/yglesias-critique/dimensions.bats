#!/usr/bin/env bats
# @category fast
# @needs-reports yglesias-critique
# Validates that a generated yglesias-critique report covers the expected semantic
# dimensions. Report-dependent: scripts/run-tests.sh runs this suite (tagged
# @needs-reports) only when this skill has generated reports. The
# offline half — each keyword is one the SKILL.md template prescribes — is
# dimensions-skill.bats, which always runs.
#
# Usage: REPORT_PATH=path/to/report.md bats test/skills/yglesias-critique/dimensions.bats
#   (defaults to the generated full-critique fixture report,
#    test/skills/yglesias-critique/output/tc-ygl7-library-fines.md.report.md —
#    produce it with: bash test/skills/generate-reports.bash yglesias-critique)

load ../helpers
load ../critic-dimensions

setup() {
  # The generated full-critique fixture report, never a committed docs/reviews/
  # artifact; resolve_skill_report (helpers.bash) fails on a missing, failed,
  # empty or stale (stamp-mismatched) report once yglesias-critique has reports.
  # shellcheck disable=SC2034  # read by resolve_skill_report
  SKILL_TESTS_DIR="$BATS_TEST_DIRNAME/.."
  resolve_skill_report yglesias-critique tc-ygl7-library-fines.md
  load_generic_report "$REPORT_PATH"
}

# --- Per-keyword dimension checks ---

@test "report contains mechanism language (The Goal vs. the Mechanism)" {
  echo "$REPORT_CONTENT" | grep -qi "mechanism"
}

@test "report contains lever language (The Boring Lever)" {
  echo "$REPORT_CONTENT" | grep -qi "lever"
}

@test "report contains money/cost language (Follow the Money)" {
  echo "$REPORT_CONTENT" | grep -qi "money"
}

@test "report contains scale language (The Scale Test)" {
  echo "$REPORT_CONTENT" | grep -qi "scale"
}

@test "report contains adoption language (Political Survival)" {
  echo "$REPORT_CONTENT" | grep -qi "adoption"
}

# SKILL.md makes The Cost Disease Check conditional ("If relevant: is this in
# a cost-diseased sector"), and the committed report on the library-fines
# draft leaves the section out, so the phrase is required only when the
# report has that section, and then in the section's body (SKILL.md: "Use the
# phrase \"cost disease\" in the section body"), since the heading itself
# holds the words. No other section opens
# with "If relevant". Which keywords are conditional, and the section each
# belongs to, is YGLESIAS_CONDITIONAL_KEYWORDS (critic-dimensions.bash); the
# section is found at any heading level (dimension_section_body), so a report
# that renders it as "### " or numbers it is graded, not skipped.
# dimensions-conditional.bats runs this suite on reports that have the section.
@test "report contains cost-disease language when it has The Cost Disease Check" {
  local section body
  section="$(conditional_keyword_section "cost disease" "${YGLESIAS_CONDITIONAL_KEYWORDS[@]}")"
  body="$(dimension_section_body "$REPORT_CONTENT" "$section")" \
    || skip "The Cost Disease Check omitted, as SKILL.md allows outside a cost-diseased sector"
  echo "$body" | grep -qi "cost disease"
}

@test "report contains org-chart language (The Org Chart)" {
  echo "$REPORT_CONTENT" | grep -qi "org chart"
}

# --- Aggregate check ---

@test "report covers all Yglesias semantic dimensions" {
  local kw section body required=()
  for kw in "${YGLESIAS_DIMENSION_KEYWORDS[@]}"; do
    if section="$(conditional_keyword_section "$kw" "${YGLESIAS_CONDITIONAL_KEYWORDS[@]}")"; then
      # Read from the section body, since the heading holds the words; not
      # required when the section is omitted.
      if body="$(dimension_section_body "$REPORT_CONTENT" "$section")" \
          && ! echo "$body" | grep -qi "$kw"; then
        echo "Missing dimension keywords: $kw (in the body of its section)" >&2
        return 1
      fi
      continue
    fi
    required+=("$kw")
  done
  assert_dimension_keywords_present "$REPORT_CONTENT" "${required[@]}"
}
