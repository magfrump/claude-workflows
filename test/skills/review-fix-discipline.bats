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

load ../hooks/hermetic-git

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
  echo "$l" | grep -qF 'before any further pass, unless the send-back exemption below applies.' \
    || fail "the counter-carry paragraph does not point at the send-back exemption"
  echo "$l" | grep -qF 'once they pass, it runs the block, and on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit (`git commit --allow-empty --only`' \
    || fail "review-fix-loop.md does not record the exempt pass in a Cap-exempt line"
  echo "$l" | grep -qF 'On any other exit, a missing `Loop closed at` line'"'"'s included, the merge or fix commit and its test run stand as an uncounted pass, and the cap decision comes before any further fix, review or test run.' \
    || fail "review-fix-loop.md does not send every other send-back to the cap decision"
}

# The "Exit conditions" section, up to the next heading, hard wraps collapsed.
exits() {
  [ -f "$LOOP" ] || { echo "missing: $LOOP" >&2; return 1; }
  awk '$0 == "### Exit conditions (iterations 1–3)" { on = 1; next } on && /^##/ { exit } on' "$LOOP" \
    | tr '\n' ' ' | tr -s ' '
}

@test "a loop ends after one clean confirming pass, or after the last pass with its findings fixed" {
  local x
  x=$(exits)
  [ -n "$x" ] || fail "review-fix-loop.md has no exit-conditions section"
  echo "$x" | grep -qF 'raised no new Must Fix or Must Address finding (one that a fix introduced, or that came back, counts as new), and none is open (the [status words]' \
    || fail "exit 1 does not ask for a pass that raised nothing new"
  echo "$x" | grep -qF 'One such pass is enough.' \
    || fail "exit 1 does not say one clean pass is enough (Q-397)"
  echo "$x" | grep -qF 'A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last.' \
    || fail "a pass with fixed findings is not sent to another pass"
  echo "$x" | grep -qF 'Only a confirming pass ([pr-prep step 3d](pr-prep.md#3-review-fix-loop)) can end the loop, and the last pass (the third, or the last of a granted bound) is always run as one.' \
    || fail "a pass that is not the confirming one can end the loop"
  echo "$x" | grep -qF "the loop's outcome line says those changes went unread" \
    || fail "a loop can end on fixes no pass read without saying so"
  echo "$x" | grep -qF 'Within those limits, exit the loop at the end of any iteration where one of these holds ("finding" in them means a Must Fix or Must Address one; a Consider item never holds the loop or picks its exit)' \
    || fail "a Consider item can pick the exit"
  echo "$x" | grep -qF 'each of them is now fixed, and none from an earlier pass is open.' \
    || fail "exit 3 does not ask for every finding to be fixed"
  echo "$x" | grep -qF 'a finding ships unfixed: this pass raised it and its row was closed without a fix, or it is a Must Address still open.' \
    || fail "exit 2 does not take a finding closed without a fix"
  echo "$x" | grep -qF 'The loop ends without a further pass or a cap decision' \
    || fail "exit 3 does not say what a loop does whose last pass's findings are fixed"
}

@test "pr-prep and its quick reference point to the exit conditions and do not restate them" {
  local f p
  p='(review-fix-loop.md#exit-conditions-iterations-13)'
  grep -F '**e. Exit or repeat' "$PRPREP" | grep -qF "$p" \
    || fail "pr-prep step 3e does not link to the exit conditions"
  grep -F -- '- [ ] The loop ended on' "$PRPREP" | grep -qF "$p" \
    || fail "pr-prep's checklist does not link to the exit conditions"
  f="$REPO_ROOT/guides/pr-prep-quick-ref.md"
  flat "$f" | grep -qF '(../workflows/review-fix-loop.md#exit-conditions-iterations-13)' \
    || fail "pr-prep-quick-ref.md does not link to the exit conditions"
  if { flat "$PRPREP"; flat "$f"; } | tr -d '*' | grep -qE 'Exit when no Must Fix|No Must Fix items remain|All Must Address items|Final review loop introduced no new|No Must Fix findings remain open|All Must Address findings are resolved'; then
    fail "pr-prep.md or its quick reference restates the exit rule"
  fi
}

@test "the chat synthesis and the batch workflow leave a loop's end to its exit conditions" {
  local n
  # The paragraph directly under next-action rule 5, the rule that prints "merge".
  n=$(awk '/^5\. \*\*merge\*\*/ { on = 1 } on && /^$/ && ++b == 2 { exit } on && b' \
    "$REPO_ROOT/skills/code-review/references/chat-synthesis.md" | tr '\n' ' ' | tr -s ' ')
  echo "$n" | grep -qF "**Inside a review-fix loop.** The line is still printed as derived, but where rule 4 or 5 gives it, the loop's own [exit conditions](../../../workflows/review-fix-loop.md#exit-conditions-iterations-13) decide what comes next." \
    || fail "the next-action ladder does not leave a loop's next step to its exit conditions"
  flat "$REPO_ROOT/workflows/parallel-worktrees.md" | grep -qF 'An item whose loop has ended ([exit conditions](review-fix-loop.md#exit-conditions-iterations-13)) merges to the target without waiting for the others.' \
    || fail "parallel-worktrees.md step 4.2 does not merge an item once its loop has ended"
}

@test "the drift check runs the installed lite-review.py in claude-workflows too (brief 2026-12-24-loop-prompt-installed-rubric)" {
  local s p f
  s="$(section "$LOOP" '## Fix-commit drift check (lite)' | tr '\n' ' ' | tr -s ' ')"
  for p in \
    '**Which copy runs.** The installed script, in claude-workflows too: a branch must not change the check that reads its own fixes.' \
    "To test a change to the script on purpose, also run the checkout's \`scripts/lite-review.py\` with the same arguments and record that run as a test of the script; it never replaces the installed run." \
    'When there is no installed script, or it exits non-zero or reports an empty diff, say so in the rubric under its `**Scope:**` line, one line for each range left unchecked (`Fix-commit drift check: not done for <range>, <reason>`), and go on to the full pass.' \
    'A reply it prints after `PARSE FAILURE` may still hold findings: read it as candidate findings first'; do
    echo "$s" | grep -qF -- "$p" || fail "review-fix-loop.md's drift check lacks: $p"
  done
  flat "$RUBRIC" | grep -qF 'A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when [review-fix-loop.md](../../../workflows/review-fix-loop.md#fix-commit-drift-check-lite) calls for one.' \
    || fail "rubric.md does not place the drift-check line"
  flat "$PRPREP" | grep -qF "In claude-workflows too, run this installed script, not the checkout's; testing a change to it, a host without it and a run that fails are covered in the section linked below." \
    || fail "pr-prep's drift check does not say to run the installed script"
  for f in "$PRPREP" "$LOOP"; do
    if flat "$f" | grep -qE 'claude-workflows itself,? (the script is )?`scripts/lite-review\.py`'; then
      fail "$f sends a loop in claude-workflows to the checkout's script"
    fi
  done
}

@test "the rubric format places the build loop's Workflow file line (brief 2026-12-24-loops-follow-installed-workflows)" {
  flat "$RUBRIC" | grep -qF "So does a build loop's \`Workflow file: ...\` line, after any \`Skill file:\` line, when its prompt calls for one." \
    || fail "rubric.md does not place the Workflow file line"
}

@test "pr-prep step 3d keeps a confirming pass confirming when its fact-check finds errors" {
  flat "$PRPREP" | grep -qF "a pass started without the flag does not become a loop pass when its fact-check finds errors; the skill's Fact-Check Gate says what runs next." \
    || fail "pr-prep step 3d lets a confirming pass turn into a loop pass"
  grep -qxF '### Fact-Check Gate' "$SKILL" \
    || fail "SKILL.md lost the Fact-Check Gate heading pr-prep names"
}

# The bash block under the send-back paragraph (up to the next heading), run as the loop runs it.
sendback_block() {
  awk '/A send-back with an unchanged code diff needs no cap decision/ { on = 1 }
       on && /^#/ { exit }
       on && /^```bash$/ { inb = 1; next }
       inb && /^```$/ { exit }
       inb' "$LOOP"
}

@test "the send-back block exits 0 only for an unchanged code diff" {
  local blk repo rub rc side
  blk="$BATS_TEST_TMPDIR/block.sh"
  sendback_block > "$blk"
  [ -s "$blk" ] || fail "no bash block under the send-back paragraph"
  # An inherited GIT_DIR or global config would send the fixture's commits elsewhere.
  pin_hermetic_git
  repo="$BATS_TEST_TMPDIR/r"; rub="$repo/docs/reviews/rubric.md"
  git init -q -b main "$repo"
  cd "$repo" || return 1
  git config user.email t@example.invalid; git config user.name t
  mkdir docs docs/reviews
  printf 'a\n' > a.txt; printf 'm\n' > m.txt; printf 'k\n' > k.txt; printf 'd\n' > docs/x.md
  git add .; git commit -qm init
  git checkout -qb feat
  printf 'b\n' >> a.txt; printf 'k2\n' >> k.txt; printf 'r\n' >> docs/x.md; git commit -qam feat
  stamp() { printf 'Commit: %s\nLoop closed at %s\n' "$1" "$2" > "$rub"; }
  stamp "$(git rev-parse --short HEAD)" "$(git rev-parse HEAD)"
  git add "$rub"; git commit -qm rubric
  check() { rc=0; RUBRIC="$rub" bash "$blk" >/dev/null 2>&1 || rc=$?; }

  # A gap fix under docs/, without merging main, after main moved code: exempt.
  git checkout -q main; printf 'm2\n' >> m.txt; git commit -qam m2; git checkout -q feat
  printf 'skip\n' >> docs/x.md; git commit -qam gap
  check; [ "$rc" -eq 0 ] || fail "docs-only gap fix without a merge: exit $rc, want 0"
  # A clean merge of main, then a conflict that lies only under docs/: exempt.
  git merge -q --no-edit main
  git checkout -q main; printf 'M\n' >> docs/x.md; git commit -qam md; git checkout -q feat
  git merge -q --no-edit main >/dev/null 2>&1 || true
  git checkout -q --ours docs/x.md; git add docs/x.md; git commit -qm res
  check; [ "$rc" -eq 0 ] || fail "docs-only conflict: exit $rc, want 0"
  # Each of these leads to the cap decision.
  printf 'z\n' >> m.txt
  check; [ "$rc" -ne 0 ] || fail "an uncommitted code edit exited 0"
  git commit -qam code
  check; [ "$rc" -ne 0 ] || fail "a code edit after review exited 0"
  local reviewed; reviewed=$(sed -n 's/^Loop closed at //p' "$rub")
  stamp HEAD HEAD
  check; [ "$rc" -ne 0 ] || fail "a Loop closed at line naming HEAD exited 0"
  git reset -q --hard HEAD~1
  stamp "$(git rev-parse --short main)" "$reviewed"
  check; [ "$rc" -ne 0 ] || fail "a Commit: line naming another commit than Loop closed at exited 0"
  git checkout -q -- "$rub"
  git checkout -q main; printf 'M\n' >> a.txt; git commit -qam ma; git checkout -q feat
  git merge -q --no-edit main >/dev/null 2>&1 || true
  git checkout -q --ours a.txt; git add a.txt
  check; [ "$rc" -ne 0 ] || fail "a staged code resolution before the merge commit exited 0"
  git commit -qm res2
  check; [ "$rc" -ne 0 ] || fail "a code conflict resolved by the loop exited 0"
  git reset -q --hard HEAD~1
  git checkout -q main; git reset -q --hard HEAD~1; git rm -q k.txt; git commit -qm rmk; git checkout -q feat
  git merge -q --no-edit main >/dev/null 2>&1 || true
  git add k.txt; git commit -qm res3
  check; [ "$rc" -ne 0 ] || fail "a modify/delete conflict kept by the loop exited 0"
  git reset -q --hard HEAD~1
  printf 'Commit: x\n' > "$rub"
  check; [ "$rc" -ne 0 ] || fail "a rubric with no Loop closed at line exited 0"
  # An empty commit with HEAD's tree that no branch holds: same code, not an ancestor.
  side=$(git commit-tree -p HEAD -m side "$(git rev-parse 'HEAD^{tree}')")
  stamp "$side" "$side"
  check; [ "$rc" -ne 0 ] || fail "a REVIEWED that is not an ancestor of HEAD exited 0"
  local msg
  msg=$(env -u RUBRIC bash "$blk" 2>&1) && fail "the block ran with RUBRIC unset"
  [[ $msg == *"set RUBRIC"* ]] || fail "the block's RUBRIC guard did not stop it: $msg"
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
