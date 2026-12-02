#!/usr/bin/env bats
# @category fast
# Pins the review-fix loop's fix discipline, the rubric's record-finding tier and
# the single exit rule (brief docs/working/briefs/2026-12-01-review-fix-discipline.md;
# evidence docs/working/research-2026-12-01-review-loop-cap-research.md).
#
# Usage: bats test/skills/review-fix-discipline.bats

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  LOOP="$REPO_ROOT/workflows/review-fix-loop.md"
  PRPREP="$REPO_ROOT/workflows/pr-prep.md"
  SKILL="$REPO_ROOT/skills/code-review/SKILL.md"
  RUBRIC="$REPO_ROOT/skills/code-review/references/rubric.md"
}

fail() { echo "$1" >&2; return 1; }

# File content with hard wraps collapsed; a missing file fails the read.
flat() {
  [ -f "$1" ] || { echo "missing: $1" >&2; return 1; }
  tr -d '\r' < "$1" | tr '\n' ' ' | tr -s ' '
}

# One "## " section of a file, from its heading to the next "## " heading.
section() {
  [ -f "$1" ] || { echo "missing: $1" >&2; return 1; }
  awk -v h="$2" '$0 == h { on = 1; print; next } on && /^## / { exit } on' "$1" \
    | tr '\n' ' ' | tr -s ' '
}

@test "review-fix-loop.md has the fix-discipline section with its four rules" {
  local s
  s=$(section "$LOOP" "## Fix discipline")
  [ -n "$s" ] || fail "no '## Fix discipline' section in review-fix-loop.md"
  echo "$s" | grep -qF 'fewest lines that remove the finding' \
    || fail "fix discipline: the fewest-lines rule is missing"
  echo "$s" | grep -qF 'restates no rule in a comment or record' \
    || fail "fix discipline: the no-restatement rule is missing"
  echo "$s" | grep -qF 'by path and name, not line number' \
    || fail "fix discipline: the path-and-name citation rule is missing"
  echo "$s" | grep -qF 're-fires after a fix' \
    || fail "fix discipline: the re-fire rule is missing"
}

@test "pr-prep step 3b links to the fix discipline" {
  flat "$PRPREP" | grep -qF '(review-fix-loop.md#fix-discipline)' \
    || fail "pr-prep.md does not link to review-fix-loop.md#fix-discipline"
}

@test "the rubric tiers findings about the loop's own records Consider" {
  local r
  r=$(flat "$RUBRIC")
  echo "$r" | grep -qF "Findings about the loop's own records are 🟢." \
    || fail "rubric.md has no record-finding tier sentence"
  echo "$r" | grep -qF 'unless it misstates a verdict or a fact a reader acts on' \
    || fail "rubric.md does not carve out a misstated verdict or acted-on fact"
}

@test "the cap's counter carries across dispatches and past-cap loops decide first" {
  local l
  l=$(flat "$LOOP")
  echo "$l" | grep -qF 'The counter carries across dispatches on one branch.' \
    || fail "review-fix-loop.md does not carry the counter across dispatches"
  echo "$l" | grep -qF 'never starts again at 1' \
    || fail "review-fix-loop.md does not forbid a re-dispatch restarting at 1"
  echo "$l" | grep -qF 'has no cap decision recorded for the next one writes the [cap decision]' \
    || fail "review-fix-loop.md does not make a past-cap loop write the cap decision first"
}

@test "an auto send-back with an unchanged code diff skips the cap decision" {
  local l
  l=$(flat "$LOOP")
  echo "$l" | grep -qF 'A send-back with an unchanged code diff needs no cap decision.' \
    || fail "review-fix-loop.md has no send-back exemption from the cap decision"
  echo "$l" | grep -qF 'git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- '"':(top)' ':(top,exclude)docs/'" \
    || fail "review-fix-loop.md does not name the merge-tree diff command for the send-back exemption"
  echo "$l" | grep -qF 'means the cap decision comes first' \
    || fail "review-fix-loop.md does not send every other send-back to the cap decision"
}

@test "code-review SKILL.md points to the workflow's exit rule and restates no clean-pass count or 0R+0A" {
  local s
  s=$(flat "$SKILL")
  echo "$s" | grep -qF '(../../workflows/review-fix-loop.md#exit-conditions-iterations-13)' \
    || fail "SKILL.md does not link to the workflow's exit conditions"
  # The heading the link targets must still exist.
  grep -qxF '### Exit conditions (iterations 1–3)' "$LOOP" \
    || fail "review-fix-loop.md lost the heading SKILL.md links to"
  if echo "$s" | grep -qiE '(2|two)[- ](consecutive[- ])?clean|0R ?\+ ?0A'; then
    fail "SKILL.md restates an exit rule: $(echo "$s" | grep -oiE '.{0,40}((2|two)[- ](consecutive[- ])?clean|0R ?\+ ?0A).{0,20}' | head -1)"
  fi
}
