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
# a cost-diseased sector"), and the library-fines draft is not one, so the
# phrase is required only when the report has that section, and then in the
# section's body (SKILL.md: "Use the phrase \"cost disease\" in the section
# body"), since the heading itself holds the words. The other six sections
# carry no such condition.
has_cost_disease_section() {
  echo "$REPORT_CONTENT" | grep -qiE '^## (The )?Cost Disease Check'
}

cost_disease_body() {
  echo "$REPORT_CONTENT" | awk 'tolower($0) ~ /^## (the )?cost disease check/ { on = 1; next } /^## / { on = 0 } on'
}

@test "report contains cost-disease language when it has The Cost Disease Check" {
  has_cost_disease_section || skip "The Cost Disease Check omitted, as SKILL.md allows outside a cost-diseased sector"
  cost_disease_body | grep -qi "cost disease"
}

@test "report contains org-chart language (The Org Chart)" {
  echo "$REPORT_CONTENT" | grep -qi "org chart"
}

# --- Aggregate check ---

@test "report covers all Yglesias semantic dimensions" {
  local kw required=()
  for kw in "${YGLESIAS_DIMENSION_KEYWORDS[@]}"; do
    if [ "$kw" = "cost disease" ]; then
      # Read from the section body, since the heading holds the words; not
      # required when the section is omitted.
      if has_cost_disease_section && ! cost_disease_body | grep -qi "cost disease"; then
        echo "Missing dimension keywords: cost disease (in The Cost Disease Check body)" >&2
        return 1
      fi
      continue
    fi
    required+=("$kw")
  done
  assert_dimension_keywords_present "$REPORT_CONTENT" "${required[@]}"
}
