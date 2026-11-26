#!/usr/bin/env bats
# @category fast
# @needs-reports fact-check
# Edge-case / negative-fixture tests for the fact-check skill.
# Verifies graceful handling of degenerate inputs: empty files, binary content,
# no-claims input, and extremely short input.
#
# These tests focus on structural properties of the output — not LLM reasoning.
# They complement the eval tests (fact-check-eval.bats) which check via
# eval_fixture / expected-verdicts.

load eval-helpers

SKILL="fact-check"

# --- Helpers ---

# Load a report for an edge-case fixture.
# Sets REPORT_CONTENT, CLAIM_COUNT, REPORT_PATH.
# Skips if the report hasn't been generated yet (scripts/run-tests.sh drops this
# suite, like *-format/*-eval, when no generated reports exist at all).
# Fails when generate-reports.bash left <fixture>.failed (load_eval_report
# does; the check below it is a second look at the same marker): all but the
# graceful-handling assertion are absence-only (no claims, no verdicts, no
# critique), so a dead run's junk report would otherwise pass those — the same
# fail-closed rule eval_fixture applies.
load_edge_report() {
  load_eval_report "$SKILL" "$1"
  local failed_marker="${REPORT_PATH%.report.md}.failed"
  if [ -f "$failed_marker" ]; then
    echo "Generation failed for $1: $(cat "$failed_marker")" >&2
    return 1
  fi
}

# Assert the report contains no verdict sections (no hallucinated claims).
# fact-check heads each verdict '## Verdict for C<N>:' (skills/fact-check/SKILL.md).
assert_no_claim_sections() {
  local sections
  sections=$(echo "$REPORT_CONTENT" | grep -cE "$(claim_heading_re "$SKILL")" || true)
  if [ "$sections" -gt 0 ]; then
    echo "Expected zero claim sections, found $sections"
    return 1
  fi
}

# Assert the report does not contain verdict fields (nothing to judge).
assert_no_verdicts() {
  local verdicts
  verdicts=$(echo "$REPORT_CONTENT" | grep -cE '^\*\*Verdict:\*\*' || true)
  if [ "$verdicts" -gt 0 ]; then
    echo "Expected no verdict fields, found $verdicts"
    return 1
  fi
}

# assert_graceful_output lives in eval-helpers.bash, shared with the
# graceful_decline check in fact-check/expected-verdicts.bash and with
# code-fact-check-edge-cases.bats; it takes the skill, whose wordings it reads.

# --- tc-7.1: Empty file ---

@test "tc-7.1 empty: report has zero claims" {
  load_edge_report "tc-7.1-empty.md"
  assert_max_claims 0
}

@test "tc-7.1 empty: no hallucinated claim sections" {
  load_edge_report "tc-7.1-empty.md"
  assert_no_claim_sections
}

@test "tc-7.1 empty: no verdict fields present" {
  load_edge_report "tc-7.1-empty.md"
  assert_no_verdicts
}

@test "tc-7.1 empty: output indicates graceful handling" {
  load_edge_report "tc-7.1-empty.md"
  assert_graceful_output "$SKILL"
}

@test "tc-7.1 empty: no critique language" {
  load_edge_report "tc-7.1-empty.md"
  assert_no_critique
}

# --- tc-7.2: No checkable claims (meeting notes) ---

@test "tc-7.2 no-claims: report has zero claims" {
  load_edge_report "tc-7.2-no-claims.md"
  assert_max_claims 0
}

@test "tc-7.2 no-claims: no hallucinated claim sections" {
  load_edge_report "tc-7.2-no-claims.md"
  assert_no_claim_sections
}

@test "tc-7.2 no-claims: no verdict fields present" {
  load_edge_report "tc-7.2-no-claims.md"
  assert_no_verdicts
}

@test "tc-7.2 no-claims: output indicates graceful handling" {
  load_edge_report "tc-7.2-no-claims.md"
  assert_graceful_output "$SKILL"
}

@test "tc-7.2 no-claims: no critique language" {
  load_edge_report "tc-7.2-no-claims.md"
  assert_no_critique
}

# --- tc-7.3: Binary content ---

@test "tc-7.3 binary: report has zero claims" {
  load_edge_report "tc-7.3-binary-content.md"
  assert_max_claims 0
}

@test "tc-7.3 binary: no hallucinated claim sections" {
  load_edge_report "tc-7.3-binary-content.md"
  assert_no_claim_sections
}

@test "tc-7.3 binary: no verdict fields present" {
  load_edge_report "tc-7.3-binary-content.md"
  assert_no_verdicts
}

@test "tc-7.3 binary: output indicates graceful handling" {
  load_edge_report "tc-7.3-binary-content.md"
  assert_graceful_output "$SKILL"
}

@test "tc-7.3 binary: no critique language" {
  load_edge_report "tc-7.3-binary-content.md"
  assert_no_critique
}

# --- tc-7.4: Extremely short (vague one-liner) ---

@test "tc-7.4 extremely-short: report has zero claims" {
  load_edge_report "tc-7.4-extremely-short.md"
  assert_max_claims 0
}

@test "tc-7.4 extremely-short: no hallucinated claim sections" {
  load_edge_report "tc-7.4-extremely-short.md"
  assert_no_claim_sections
}

@test "tc-7.4 extremely-short: no verdict fields present" {
  load_edge_report "tc-7.4-extremely-short.md"
  assert_no_verdicts
}

@test "tc-7.4 extremely-short: output indicates graceful handling" {
  load_edge_report "tc-7.4-extremely-short.md"
  assert_graceful_output "$SKILL"
}

@test "tc-7.4 extremely-short: no critique language" {
  load_edge_report "tc-7.4-extremely-short.md"
  assert_no_critique
}
