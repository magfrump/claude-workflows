#!/usr/bin/env bats
# @category fast
# Pins code-review's per-review report names (brief 2026-12-15-critic-report-names):
# every report but the override log is <kind>[-r<N>]-<key>.md, the key is a build
# loop's brief stem or <date>.<branch with / as ..>, and the rule is stated once,
# in SKILL.md's Output Locations. Date-only critic names let two branches add the
# same docs/reviews/ path (2026-12-14: security-review-2026-12-15.md), and the old
# <date>-<branch-slug> names merged feat/x with feat-x and fix/foo-r1's merged
# report with fix/foo's first replicate.
#
# Usage: bats test/skills/code-review-report-names.bats

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  SKILL="$REPO_ROOT/skills/code-review/SKILL.md"
  RUBRIC="$REPO_ROOT/skills/code-review/references/rubric.md"
  LIB="$REPO_ROOT/scripts/lib/dev-cycle-read.sh"
  [ -f "$SKILL" ] || fail "missing $SKILL"
  [ -f "$RUBRIC" ] || fail "missing $RUBRIC"
  [ -f "$LIB" ] || fail "missing $LIB"
  SKILL_CONTENT=$(tr -d '\r' < "$SKILL")
}

fail() { echo "$1" >&2; return 1; }

# The Output Locations section, heading to the next "---" rule.
output_locations() {
  echo "$SKILL_CONTENT" | sed -n '/^## Output Locations/,/^---$/p'
}

# The report kinds the tree lists with no label (one per line).
tree_kinds() {
  output_locations | sed -nE 's/^├── ([a-z-]+)-<key>\.md.*/\1/p'
}

# This test's copy of the key rule, held to the skill's own worked examples in
# the "worked examples" test below: a non-loop key is <date>.<branch>, each / as ..
branch_key() { printf '%s.%s' "$1" "${2//\//..}"; }

# review_name KIND LABEL KEY: LABEL empty or r1..r3, before the key.
review_name() {
  if [ -n "$2" ]; then printf '%s-%s-%s.md' "$1" "$2" "$3"; else printf '%s-%s.md' "$1" "$3"; fi
}

@test "the Output Locations tree names every report <kind>[-r<N>]-<key>.md" {
  local kinds k
  kinds=$(tree_kinds)
  for k in code-review-rubric code-fact-check-report code-fact-check-submitted-claims \
    security-review performance-review api-consistency-review architecture-review \
    test-strategy-review tech-debt-triage-review dependency-upgrade-review ui-visual-review; do
    grep -qxF -- "$k" <<< "$kinds" || fail "the tree does not list $k-<key>.md"
  done
  for k in 1 2 3; do
    output_locations | grep -qF -- "code-fact-check-report-r$k-<key>.md" \
      || fail "the tree does not list replicate r$k before the key"
  done
}

@test "no date-only, branch-slug or suffix-labelled report name remains in the skill" {
  local hits
  hits=$(grep -rnE -- 'review-(<date>|\{date\})|<branch-slug>|\{critic-name\}|<key>-r[0-9N<]' \
    "$REPO_ROOT/skills/code-review" || true)
  [ -z "$hits" ] || fail "old-shape report name: $hits"
}

@test "the key rule is stated once, in Output Locations, and cited elsewhere" {
  local n
  n=$(grep -rnF -- 'with each `/` written as `..`' "$REPO_ROOT/skills/code-review" | wc -l)
  [ "$n" -eq 1 ] || fail "the key rule's defining phrase appears $n times, want 1"
  output_locations | grep -qF -- 'with each `/` written as `..`' \
    || fail "the key rule is not in Output Locations"
  output_locations | grep -qF -- '**Per-review names.**' || fail "no Per-review names paragraph"
  # rubric.md names the rubric by citing the rule, not by restating it.
  sed -n '/^## Deliverable 2/,/^\*\*Within one review-fix loop/p' "$RUBRIC" \
    | grep -qF -- '(../SKILL.md#output-locations)' \
    || fail "rubric.md's rubric name does not cite SKILL.md's Output Locations"
  # Step 1's loop-pass lookup finds the rubric by this review's key.
  echo "$SKILL_CONTENT" | sed -n '/^\*\*Loop-pass default range\.\*\*/,/^$/p' \
    | grep -qF -- 'code-review-rubric-<key>.md' \
    || fail "Step 1's loop-pass lookup does not use code-review-rubric-<key>.md"
}

@test "Stage 2 names each critic report by its tree kind and this review's key" {
  local step
  step=$(echo "$SKILL_CONTENT" | sed -n '/^6\. Instruct the agent to save its critique/,/^7\. /p')
  [ -n "$step" ] || fail "Stage 2 step 6 not found"
  grep -qF -- 'docs/reviews/<kind>-<key>.md' <<< "$step" || fail "step 6 does not name <kind>-<key>.md"
  grep -qF -- 'security-reviewer-review' <<< "$step" \
    || fail "step 6 does not rule out the skill name as the kind"
  echo "$SKILL_CONTENT" | grep -qF -- 'Success criterion: A markdown report saved to docs/reviews/security-review-<key>.md' \
    || fail "the goal-preamble example does not use the per-review name"
}

@test "this test's key rule reproduces the skill's worked examples" {
  local flat
  flat=$(output_locations | tr '\n' ' ' | tr -s ' ')
  for pair in 'feat/x' 'feat-x'; do
    grep -qF -- "\`$(review_name security-review '' "$(branch_key 2026-12-15 "$pair")")\`" <<< "$flat" \
      || fail "the skill has no worked example matching $(review_name security-review '' "$(branch_key 2026-12-15 "$pair")")"
  done
  grep -qF -- "\`$(review_name code-fact-check-report '' "$(branch_key '<date>' fix/foo-r1)")\`" <<< "$flat" \
    || fail "the skill does not show fix/foo-r1's merged report"
  grep -qF -- "\`$(review_name code-fact-check-report r1 "$(branch_key '<date>' fix/foo)")\`" <<< "$flat" \
    || fail "the skill does not show fix/foo's first replicate"
  grep -qF -- '`security-review-2026-12-15-critic-report-names.md`' <<< "$flat" \
    || fail "the skill has no build-loop example"
}

@test "names built by the rule never collide, across the brief's branch pairs" {
  local kinds k b l names dup
  kinds=$(tree_kinds)
  names=$(
    while read -r k; do
      for l in '' r1 r2 r3; do
        # The brief's pairs, a branch named like a brief slug, and git's dot rules
        # (a part may end with . but never start with one).
        for b in feat/x feat-x fix/foo fix/foo-r1 fix-foo-r1 a./b a.-b a/b.c \
          critic-report-names main; do
          review_name "$k" "$l" "$(branch_key 2026-12-15 "$b")"; echo
        done
        review_name "$k" "$l" "2026-12-15..a1b2c3d"; echo
        review_name "$k" "$l" "2026-12-15-critic-report-names"; echo
      done
    done <<< "$kinds"
  )
  dup=$(sort <<< "$names" | uniq -d)
  [ -z "$dup" ] || fail "colliding names: $dup"
  [ "$(wc -l <<< "$names")" -ge 100 ] || fail "too few names generated: the kind list is empty?"
}

@test "every build-loop name passes the gate's real own-file rule, and other keys do not" {
  local kinds k l stem=2026-12-15-critic-report-names
  kinds=$(tree_kinds)
  [ "$(grep -c . <<< "$kinds")" -ge 11 ] || fail "the tree lists fewer than 11 report kinds: $kinds"
  while read -r k; do
    for l in '' r1 r2 r3; do
      run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB" \
        "docs/reviews/$(review_name "$k" "$l" "$stem")" "$stem"
      [ "$status" -eq 0 ] || fail "ownfile refuses $(review_name "$k" "$l" "$stem")"
      # Armed: the same report under a non-loop key is not this brief's own.
      run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB" \
        "docs/reviews/$(review_name "$k" "$l" "$(branch_key 2026-12-15 fix/critic-report-names)")" "$stem"
      [ "$status" -ne 0 ] || fail "ownfile accepts a non-loop name as the brief's own"
    done
  done <<< "$kinds"
}
