#!/usr/bin/env bats
# @category fast
# Pins code-review's per-review report names (brief 2026-12-15-critic-report-names):
# every report but the override log is <kind>[-r<N>]-<key>.md, the key is a build
# loop's brief stem or <date>-_<branch with / as ..>, and the rule is stated once,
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
# the "worked examples" test below: a non-loop key is <date>-_<branch>, each / as ..
branch_key() { printf '%s-_%s' "$1" "${2//\//..}"; }

# review_name KIND LABEL KEY: LABEL empty or r1..r3, before the key.
review_name() {
  if [ -n "$2" ]; then printf '%s-%s-%s.md' "$1" "$2" "$3"; else printf '%s-%s.md' "$1" "$3"; fi
}

@test "the Output Locations tree names every required report kind <kind>[-r<N>]-<key>.md" {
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

@test "no placeholder date-only, branch-slug or <key>-r<N> report name remains in the skill" {
  local hits
  hits=$(grep -rnE -- 'review-(<date>|\{date\})|<branch-slug>|\{critic-name\}|<key>-r[0-9N<]' \
    "$REPO_ROOT/skills/code-review" || true)
  [ -z "$hits" ] || fail "old-shape report name: $hits"
}

@test "the key rule's defining phrase is in Output Locations only, and cited elsewhere" {
  local n
  n=$(grep -rnF -- 'with each `/` written as `..`' "$REPO_ROOT/skills/code-review" | wc -l)
  [ "$n" -eq 1 ] || fail "the key rule's defining phrase appears $n times, want 1"
  output_locations | grep -qF -- 'with each `/` written as `..`' \
    || fail "the key rule is not in Output Locations"
  output_locations | grep -qF -- '**Per-review names.**' || fail "no Per-review names paragraph"
  # A review is keyed to a brief by its instructions or by the brief's Branch: line,
  # and a --pr review never is, by either route (pass-2 security fix, final-pass E2).
  local flat
  flat=$(output_locations | tr '\n' ' ' | tr -s ' ')
  grep -qF -- 'its `Branch:` line names the branch under review' <<< "$flat" \
    || fail "Output Locations does not key a review to a brief by its Branch: line"
  grep -qF -- 'when a run with no `--pr` serves a brief,' <<< "$flat" \
    || fail "Output Locations does not keep --pr reviews off a brief's key"
  # rubric.md names the rubric by citing the rule, not by restating it.
  sed -n '/^## Deliverable 2/,/^\*\*Within one review-fix loop/p' "$RUBRIC" \
    | grep -qF -- '(../SKILL.md#output-locations)' \
    || fail "rubric.md's rubric name does not cite SKILL.md's Output Locations"
  # Step 1's loop-pass lookup finds the rubric by this review's key.
  echo "$SKILL_CONTENT" | sed -n '/^\*\*Loop-pass default range\.\*\*/,/^$/p' \
    | grep -qF -- 'code-review-rubric-<key>.md' \
    || fail "Step 1's loop-pass lookup does not use code-review-rubric-<key>.md"
  # ...and does not restate the non-loop key's form, which could then drift from
  # Output Locations unnoticed (final-pass fact-check E1).
  local step1
  step1=$(echo "$SKILL_CONTENT" | sed -n '/^\*\*Loop-pass default range\.\*\*/,/^$/p')
  ! grep -qF -- '-_<branch>' <<< "$step1" || fail "Step 1 restates the non-loop key form"
  ! grep -qF -- '`..`' <<< "$step1" || fail "Step 1 restates the key's / encoding"
}

@test "Stage 2 names each critic report by its tree kind and this review's key" {
  local step
  step=$(echo "$SKILL_CONTENT" | sed -n '/^6\. Instruct the agent to save its critique/,/^7\. /p')
  [ -n "$step" ] || fail "Stage 2 step 6 not found"
  grep -qF -- 'docs/reviews/<kind>-<key>.md' <<< "$step" || fail "step 6 does not name <kind>-<key>.md"
  tr '\n' ' ' <<< "$step" | tr -s ' ' | grep -qF -- 'never `security-reviewer-review`' \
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
        # (a part other than the last may end with ., and none may start with one).
        for b in feat/x feat-x fix/foo fix/foo-r1 fix-foo-r1 a./b a.-b a/b.c \
          critic-report-names main; do
          review_name "$k" "$l" "$(branch_key 2026-12-15 "$b")"; echo
        done
        review_name "$k" "$l" "2026-12-15-_.a1b2c3d"; echo   # detached HEAD
        review_name "$k" "$l" "2026-12-15-_.pr42"; echo      # --pr 42
        review_name "$k" "$l" "2026-12-15-critic-report-names"; echo
      done
    done <<< "$kinds"
  )
  dup=$(sort <<< "$names" | uniq -d)
  [ -z "$dup" ] || fail "colliding names: $dup"
  [ "$(wc -l <<< "$names")" -ge 100 ] || fail "too few names generated: the kind list is empty?"
}

# ownfile is a suffix match, so a non-loop key for a branch whose name ends in
# -<stem> would pass it too (research doc, For the dev cycle); this checks the
# same report under this brief's own branch's non-loop key.
@test "every build-loop name passes the gate's real own-file rule, and the branch's non-loop key does not" {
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

# The gate's rubric reader (rubric_lines) groups dated rubrics by this pattern
# and reads only the newest per slug; a key it does not match makes it read
# every dated file, and landings.sh then prints an older file's Carried reds as
# open (pass-1 review, architecture A1). The pattern is copied here and held to
# the gate's own text, so a change on either side fails this test. The --pr and
# detached keys are the skill's own worked examples, so a change to either
# example in Output Locations fails here too (pass-2 review); a change to the
# prose around them does not.
@test "every key form keeps the gate's dated-rubric pattern" {
  local re='^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$' k n
  grep -qF -- "$re" "$REPO_ROOT/scripts/lib/rubric-check.sh" \
    || fail "scripts/lib/rubric-check.sh no longer holds the pattern this test copies"
  output_locations | grep -qF -- '(`2026-12-15-_.pr42`)' \
    || fail "Output Locations' --pr example is not 2026-12-15-_.pr42"
  output_locations | grep -qF -- '`.<short HEAD SHA>` (`2026-12-15-_.a1b2c3d`)' \
    || fail "Output Locations' detached-HEAD example is not 2026-12-15-_.a1b2c3d"
  for k in 2026-12-15-critic-report-names "$(branch_key 2026-12-15 feat/x)" \
    "$(branch_key 2026-12-15 main)" 2026-12-15-_.pr42 2026-12-15-_.a1b2c3d; do
    n=$(review_name code-review-rubric '' "$k")
    [[ "$n" =~ $re ]] || fail "$n does not match the gate's dated-rubric pattern"
    [ "${BASH_REMATCH[1]}" = 2026-12-15 ] || fail "$n: the gate reads date ${BASH_REMATCH[1]}"
  done
}
