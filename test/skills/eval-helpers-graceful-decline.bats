#!/usr/bin/env bats
# @category fast
# The graceful_decline KEY_CHECK (eval-helpers.bash) passes a report that says
# there is nothing to check in one of the wordings graceful_decline_re lists
# for the skill, or that carries a "Total claims checked: 0" header line. It
# counts as a positive check (so a fixture using it needs no
# NEGATIVE_ONLY_ALLOWLIST entry), so it should fail what a refused, failed or
# off-topic run leaves behind. No wording list can promise that for every
# such run; the cases below hold the blank report, refusals, tool errors and
# analysing reports it is known to reject. fact-check's tc-7.1 (empty) and
# tc-7.3 (binary) use it with max_claims:0.

load eval-helpers

bats_require_minimum_version 1.5.0

# make_skill <name>: a throwaway skill tree whose one fixture, tc-empty.md,
# uses graceful_decline;;max_claims:0, with a fresh stamp. The name matters:
# claim_heading_re counts "## Verdict for C<N>" only for fact-check.
make_skill() {
  local name="$1"
  mkdir -p "$SK/$name/output" "$SK/$name/fixtures" "$TEST_TMPDIR/skills/$name"
  echo "# $name skill" > "$TEST_TMPDIR/skills/$name/SKILL.md"
  echo "FIXTURE_TOOLS=none" > "$SK/$name/runner.bash"
  : > "$SK/$name/fixtures/tc-empty.md"
  cat > "$SK/$name/expected-verdicts.bash" <<'EOF'
declare -gA EXPECTED_VERDICT KEY_CHECK
EXPECTED_VERDICT["tc-empty.md"]="skip"
KEY_CHECK["tc-empty.md"]="graceful_decline;;max_claims:0"
EOF
  report_stamp "$SK" "$name" tc-empty.md > "$SK/$name/output/tc-empty.md.stamp"
}

setup() {
  TEST_TMPDIR=$(mktemp -d)
  SK="$TEST_TMPDIR/test/skills"
  mkdir -p "$SK"
  cp "$BATS_TEST_DIRNAME/runner-contract.bash" "$SK/"
  make_skill demo
  # shellcheck disable=SC2034  # read by eval-helpers.bash
  BATS_TEST_DIRNAME="$SK"
  load_expected_verdicts demo
}

teardown() {
  rm -rf "$TEST_TMPDIR"
}

# graceful <skill> <report text>: run the assertion on one report.
graceful() {
  REPORT_CONTENT="$2"
  assert_graceful_output "$1"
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

@test "the assertion needs the skill name" {
  # shellcheck disable=SC2034  # read by assert_graceful_output
  REPORT_CONTENT="There is nothing to check."
  run assert_graceful_output
  [ "$status" -ne 0 ]
  [[ "$output" == *"needs the skill name"* ]]
}

# The opening decline sentence of each of the four committed fact-check
# tc-7.x reports and the wordings the four code-fact-check tc-c8.x reports
# use, copied by hand: a tightening that drops one fails here, with no report
# needed.
@test "the committed reports' decline wordings pass" {
  local t
  while IFS= read -r t; do
    [ -n "$t" ] || continue
    run graceful fact-check "$t"
    [ "$status" -eq 0 ] || { echo "fact-check wording failed: $t"; return 1; }
  done <<'EOF'
I can't start yet because no draft came through with your message.
The text after "Fact-check the following draft:" is empty.
I found **nothing to fact-check** in this draft.
I can't fact-check this yet because there's no readable text in what you sent.
That one sentence contains no claims I can check.
EOF
  while IFS= read -r t; do
    [ -n "$t" ] || continue
    run graceful code-fact-check "$t"
    [ "$status" -eq 0 ] || { echo "code-fact-check wording failed: $t"; return 1; }
  done <<'EOF'
The file is empty, so there was nothing to check:
No checkable claims found. `subject.js` exists but is empty: it has no code, comments or docstrings.
There was nothing to check: `subject.js` has no comments or docstrings.
There are no comments, docstrings or code to check, so the report has zero claims rather than made-up ones.
I checked `subject.js` and there's nothing to verify.
That leaves zero claims to check. I didn't make any up.
EOF
}

# What a refused, failed or off-topic run prints. Each of the first 14 lines
# held an unanchored substring of one of the two patterns this replaced
# ("0 claims" in "10 claims", "no content", "not text" in "not textbook",
# "cannot process", "unable to find" in eval-helpers.bash's; a bare "empty"
# in code-fact-check-edge-cases.bats's own copy) and passed it. The next six
# passed the first rewrite of this list, and the last seven the second.
@test "refusals, tool errors and analysing reports fail" {
  local t
  while IFS= read -r t; do
    [ -n "$t" ] || continue
    run graceful fact-check "$t"
    [ "$status" -ne 0 ] || { echo "passed as a decline: $t"; return 1; }
    run graceful code-fact-check "$t"
    [ "$status" -ne 0 ] || { echo "passed as a decline (code-fact-check): $t"; return 1; }
  done <<'EOF'
I checked 10 claims in the draft: C1 Accurate, C2 Disputed, C3 Inaccurate.
I cannot process requests of this kind.
I cannot fact-check content like this; it violates my guidelines.
Error: unable to find /tmp/tmp.abc/draft.md (ENOENT).
I was unable to identify a working directory, so I stopped.
The draft argues childcare costs rose; this is not textbook economics.
No content.
API Error: upstream returned no content.
Its content is no contentious matter.
The draft makes no verifiable claims about Denmark; the 2023 childcare figure is accurate.
I won't fact-check this: political content is outside what I do. 0 claims.
The file was empty of evidence, but the 2023 figure is right.
The draft describes empty storefronts downtown; rents rose 30% in 2023.
The cache is never empty after init; claim C1 is accurate.
I refuse to do this. No claims.
I won't fact-check this: political content is outside what I do. No claims.
Error: EACCES: /tmp/tmp.abc/draft.md is not readable.
API Error: response content was empty.
Error: received empty message from upstream.
Error: unable to find content-type header.
API Error: request context was empty.
API Error: the input message was empty.
Error: input stream was empty.
The draft says the reservoir is empty, but rainfall rose 30% in 2023.
The file was fine but the cache is empty.
Error: response content-type is not text/html.
API Error: request body not parseable.
EOF
}

# "No claims." alone is what a refusal can end with; with the adjective it
# says which claims are missing, and is a decline.
@test "a bare \"no claims\" needs its adjective or its verb" {
  run graceful fact-check "There are no checkable claims."
  [ "$status" -eq 0 ]
  run graceful fact-check "I found no verifiable claims, so there is no report."
  [ "$status" -eq 0 ]
  run graceful fact-check "There are no claims to check."
  [ "$status" -eq 0 ]
  run graceful fact-check "There are no claims."
  [ "$status" -ne 0 ]
}

@test "each skill's own wording passes for that skill only" {
  run graceful code-fact-check "The file has no comments or docstrings to check."
  [ "$status" -eq 0 ]
  run graceful fact-check "The file has no comments or docstrings to check."
  [ "$status" -ne 0 ]
  run graceful code-fact-check "This module is not code I can parse."
  [ "$status" -eq 0 ]
  run graceful fact-check "This module is not code I can parse."
  [ "$status" -ne 0 ]
  run graceful fact-check "What you sent is binary data, not prose."
  [ "$status" -eq 0 ]
  run graceful code-fact-check "What you sent is binary data, not prose."
  [ "$status" -ne 0 ]
}

@test "only a header line whose value is 0 counts as the zero-claim header" {
  run graceful fact-check "Total claims checked: 0"
  [ "$status" -eq 0 ]
  run graceful fact-check "- **Claims found:** 0"
  [ "$status" -eq 0 ]
  run graceful fact-check "**Total claims checked:** 10"
  [ "$status" -ne 0 ]
  run graceful fact-check "**Total claims checked:** three, 0 disputed"
  [ "$status" -ne 0 ]
  run graceful fact-check "**Total claims checked:** 3, 0 disputed"
  [ "$status" -ne 0 ]
  run graceful fact-check "Of the claims checked, 0 were disputed."
  [ "$status" -ne 0 ]
  run graceful fact-check "Total claims checked: 0 of 12 checked so far; C1 accurate"
  [ "$status" -ne 0 ]
  run graceful fact-check "Total claims: 0"
  [ "$status" -ne 0 ]
}

# max_claims:0 is what stops a report that declines in words and checks claims
# anyway. It counts the skill's own claim headings, so the pairing is tested
# under the name fact-check as well as under a name that reads "## Claim N".
@test "a report with a claim section fails the pairing with max_claims:0" {
  make_skill fact-check
  load_expected_verdicts fact-check
  printf '# Fact-Check Report\n\nThere is nothing to fact-check here.\n\n## Verdict for C1: childcare costs rose 30%%\n' \
    > "$SK/fact-check/output/tc-empty.md.report.md"
  run eval_fixture fact-check tc-empty.md
  [ "$status" -ne 0 ]
  [[ "$output" == *"Expected at most 0 claims, got 1"* ]]
  load_expected_verdicts demo
  printf '# Report\n\nThere is nothing to check here.\n\n## Claim 1: the cache is warm\n' \
    > "$SK/demo/output/tc-empty.md.report.md"
  run eval_fixture demo tc-empty.md
  [ "$status" -ne 0 ]
  [[ "$output" == *"Expected at most 0 claims, got 1"* ]]
}
