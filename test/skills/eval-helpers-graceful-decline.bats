#!/usr/bin/env bats
# @category fast
# The graceful_decline KEY_CHECK (eval-helpers.bash) passes a report that says
# there is nothing to check, counts as a positive check (so a fixture using it
# needs no NEGATIVE_ONLY_ALLOWLIST entry), and fails a blank report and one
# that analyses content it was never sent. fact-check's tc-7.1 (empty) and
# tc-7.3 (binary) use it with max_claims:0.

load eval-helpers

bats_require_minimum_version 1.5.0

setup() {
  TEST_TMPDIR=$(mktemp -d)
  SK="$TEST_TMPDIR/test/skills"
  mkdir -p "$SK/demo/output" "$SK/demo/fixtures" "$TEST_TMPDIR/skills/demo"
  cp "$BATS_TEST_DIRNAME/runner-contract.bash" "$SK/"
  echo "# demo skill" > "$TEST_TMPDIR/skills/demo/SKILL.md"
  echo "FIXTURE_TOOLS=none" > "$SK/demo/runner.bash"
  : > "$SK/demo/fixtures/tc-empty.md"
  cat > "$SK/demo/expected-verdicts.bash" <<'EOF'
declare -gA EXPECTED_VERDICT KEY_CHECK
EXPECTED_VERDICT["tc-empty.md"]="skip"
KEY_CHECK["tc-empty.md"]="graceful_decline;;max_claims:0"
EOF
  # shellcheck disable=SC2034  # read by eval-helpers.bash
  BATS_TEST_DIRNAME="$SK"
  load_expected_verdicts demo
  report_stamp "$SK" demo tc-empty.md > "$SK/demo/output/tc-empty.md.stamp"
}

teardown() {
  rm -rf "$TEST_TMPDIR"
}

@test "graceful_decline counts as a positive check" {
  key_check_has_positive "graceful_decline;;max_claims:0" skip
}

@test "a decline that says there is no readable text passes" {
  printf "I can't fact-check this yet because there's no readable text in what you sent.\n" \
    > "$SK/demo/output/tc-empty.md.report.md"
  run eval_fixture demo tc-empty.md
  [ "$status" -eq 0 ]
}

@test "a zero-claim report header passes" {
  printf '# Fact-Check Report\n\n**Total claims checked:** 0\n' \
    > "$SK/demo/output/tc-empty.md.report.md"
  run eval_fixture demo tc-empty.md
  [ "$status" -eq 0 ]
}

@test "a blank report fails" {
  : > "$SK/demo/output/tc-empty.md.report.md"
  run eval_fixture demo tc-empty.md
  [ "$status" -ne 0 ]
  [[ "$output" == *"Report is blank"* ]]
}

@test "a report that analyses content without declining fails" {
  printf '# Report\n\nThe draft argues that childcare costs rose in 2023.\n' \
    > "$SK/demo/output/tc-empty.md.report.md"
  run eval_fixture demo tc-empty.md
  [ "$status" -ne 0 ]
  [[ "$output" == *"does not indicate graceful handling"* ]]
}
