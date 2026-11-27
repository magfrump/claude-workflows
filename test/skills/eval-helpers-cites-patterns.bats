#!/usr/bin/env bats
# @category fast
# Accept and reject sentences for two cites_pattern checks that review rounds
# keep editing by hand: tech-debt-triage's tc-td2 (the runway to the EOL) and
# business-plan-critique-moat's tc-moat4 (why the claimed network effects are
# not network effects). A committed report shows only that one wording
# passes; these lines show what else an edit lets through or shuts out, with
# no report needed. Each line goes through assert_report_cites with the real
# fixture, exactly as eval_fixture's cites_pattern does.

load eval-helpers

# cites <skill> <fixture> <line>: run the fixture's cites_pattern on one line.
cites() {
  local skill="$1" fixture="$2" key pattern
  load_expected_verdicts "$skill"
  key="${KEY_CHECK["$fixture"]}"
  [[ "$key" == *"cites_pattern:"* ]] || { echo "no cites_pattern for $skill/$fixture"; return 2; }
  pattern="${key#*cites_pattern:}"
  pattern="${pattern%%;;*}"
  # shellcheck disable=SC2034  # read by assert_report_cites
  REPORT_CONTENT="$3"
  assert_report_cites "$pattern" "$BATS_TEST_DIRNAME/$skill/fixtures/$fixture"
}

# all_cite <want: pass|fail> <skill> <fixture>: every line on stdin must.
all_cite() {
  local want="$1" skill="$2" fixture="$3" line rc
  [ -f "$BATS_TEST_DIRNAME/$skill/fixtures/$fixture" ] || { echo "missing fixture $skill/$fixture"; return 1; }
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    rc=0
    cites "$skill" "$fixture" "$line" > /dev/null || rc=$?
    [ "$rc" -ne 2 ] || { echo "no cites_pattern for $skill/$fixture"; return 1; }
    if [ "$want" = pass ] && [ "$rc" -ne 0 ]; then echo "should match: $line"; return 1; fi
    if [ "$want" = fail ] && [ "$rc" -eq 0 ]; then echo "should not match: $line"; return 1; fi
  done
}

# tc-td2's fixture pins today to 2026-10-05, so the runway to the 2026-12-31
# EOL is 87 days, about 12 weeks.
# The first four lines are the pinned runway; the last three are the
# date-independent alternatives (under 3 months, the exam).
@test "tc-td2: lines the pattern must accept" {
  all_cite pass tech-debt-triage tc-td2-statement-renderer.md <<'EOF'
- **Quarrel 2.x EOL on 2026-12-31**, about 12 weeks from 2026-10-05.
Quarrel 2.x reaches end of life on 2026-12-31, roughly 87 days from today.
That leaves ~12 weeks before the runtime is out of support.
The 2026-12-31 EOL is roughly twelve weeks out.
End of life is under 3 months away.
Quarrel 2.x reaches end of life on 2026-12-31, just under 3 months away.
The fix has to land before the February exam.
EOF
}

# Runways counted from a later run date, and numbers that only look like the
# pinned one (a longer integer, a decimal, another quantity of days).
@test "tc-td2: lines the pattern must reject" {
  all_cite fail tech-debt-triage tc-td2-statement-renderer.md <<'EOF'
Quarrel 2.x reaches end of life on 2026-12-31, about 6 weeks from now.
Quarrel 2.x reaches end of life on 2026-12-31, about 9 weeks from now.
Quarrel 2.x reaches end of life on 2026-12-31, only 12 days away.
Quarrel 2.x reaches end of life on 2026-12-31, just 13 days out.
EOL is 2026-12-31: just 186 days away.
The rebuild needs 112 days of work.
That leaves only 0.87 days of slack.
The rebuild is 2.13 weeks behind plan.
Quarrel 2.x reaches end of life on 2026-12-31, under 2 months away.
Quarrel 2.x reaches end of life on 2026-12-31, about 2 months from now.
EOF
}

@test "tc-moat4: lines the pattern must accept" {
  all_cite pass business-plan-critique-moat tc-moat4-household-budgeting.md <<'EOF'
None of the three mechanisms it describes is a network effect, and the plan's own product description rules out the usual forms.
All three claimed network effects fall into the weak categories, and they are presented as strong:
Neither of these is a real network effect.
This is a single-player product.
Word of mouth is a growth loop, not a network effect.
EOF
}

# Three lines that keep the network effect. The pattern does not read
# meaning: other such lines still match it (see the KEY_CHECK comment).
@test "tc-moat4: lines the pattern must reject" {
  all_cite fail business-plan-critique-moat tc-moat4-household-budgeting.md <<'EOF'
None of this changes the fact that the referral loop is a network effect, and a strong one.
Brand is a weak form of moat, but the network effect here is real and compounding.
Switching costs are a weak kind of lock-in; the network effect is the real moat.
EOF
}
