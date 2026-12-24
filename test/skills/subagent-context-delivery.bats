#!/usr/bin/env bats
# @category fast
# Guards the lever #3 follow-on correction (brief 2026-11-19-lever3-followons):
# the review skills, the divergent-design workflow, the orchestrated-review
# pattern and the sub-agent briefing guide no longer say that sub-agents cannot
# read the orchestrator's files (so skill text must be pasted), nor that a shared
# prompt block is a cacheable prefix. The 2026-11-19 A8 measurement found every
# agent read its skill file by path and no cross-agent cache saving through the
# Agent tool (runs/review-arms/a8-2026-11-19/cache-probe.md). The code-review
# skill's own guard is test/skills/code-review-context-delivery.bats.
#
# Usage: bats test/skills/subagent-context-delivery.bats

load ../lib/hermetic-env

ROOT="$BATS_TEST_DIRNAME/../.."
FILES=(
  skills/draft-review/SKILL.md
  skills/matrix-analysis/SKILL.md
  workflows/divergent-design.md
  patterns/orchestrated-review.md
  guides/sub-agent-briefing.md
)

@test "every guarded file exists" {
  local p
  for p in "${FILES[@]}"; do
    [ -f "$ROOT/$p" ] || { echo "missing: $p"; return 1; }
  done
}

@test "no guarded file says sub-agents cannot read the orchestrator's files" {
  local p
  for p in "${FILES[@]}"; do
    run grep -nE -i 'sub-?agents? cannot read|cannot read (your|the orchestrator.s) (files|filesystem)|Paste skill file contents|Paste those contents directly' "$ROOT/$p"
    [ "$status" -eq 1 ] || { echo "$p: $output"; return 1; }
  done
}

@test "no guarded file calls a shared prompt block a cacheable prefix" {
  local p
  for p in "${FILES[@]}"; do
    run grep -nE -i 'cacheable' "$ROOT/$p"
    [ "$status" -eq 1 ] || { echo "$p: $output"; return 1; }
  done
}

@test "draft-review gives fact-check and critic agents their skill file by path" {
  local f="$ROOT/skills/draft-review/SKILL.md" start
  # Each range ends at its own step 4, before the next heading; assert that line exists so a
  # reword cannot let the range run on and match text from another section.
  for start in 'For each fact-check agent, you MUST:' 'For each critic agent instance, you MUST:'; do
    awk -v s="$start" 'index($0, s) == 1 { on = 1; next } on && /^#/ { exit } on && /^4\. Include the full draft text/ { found = 1; exit } END { exit !found }' "$f" \
      || { echo "no step 4 after: $start"; return 1; }
    awk -v s="$start" 'index($0, s) == 1 { on = 1 } on && (/^#/ || /^4\./) { exit } on' "$f" | grep -q 'read that whole file with the Read tool' \
      || { echo "no by-path read under: $start"; return 1; }
    awk -v s="$start" 'index($0, s) == 1 { on = 1 } on && (/^#/ || /^4\./) { exit } on' "$f" | grep -q 'only when the agent cannot reach the path' \
      || { echo "no paste-only-when rule under: $start"; return 1; }
  done
}

# --- which copy of a skill file a reviewer follows (brief 2026-12-23-review-briefs-installed-skills) ---
# Nine build loops whose session had loaded the installed code-review skill still briefed their
# reviewers with the reviewed worktree's skill files; the wording allowed both copies.

REVIEW_SKILLS=(skills/code-review/SKILL.md skills/draft-review/SKILL.md)

# The rule's section of file $1 on one line, so that wrapping cannot split a phrase.
copy_rule() {
  awk '/^### Which copy an agent follows$/ { on = 1; next } on && /^#|^> / { exit } on' "$ROOT/$1" \
    | tr -s '[:space:]' ' '
}

@test "each review skill states once that agents follow the installed skill file" {
  local p rule want
  for p in "${REVIEW_SKILLS[@]}"; do
    [ "$(grep -c '^### Which copy an agent follows$' "$ROOT/$p")" -eq 1 ] || { echo "$p: rule heading not there once"; return 1; }
    rule="$(copy_rule "$p")"
    for want in \
      'Every agent follows the **installed** skill file, `$HOME/.claude/skills/<name>/SKILL.md`' \
      'a branch must not change the rules of its own review' \
      'This holds in claude-workflows itself' \
      'when the branch edits that same skill' \
      "A skill's own files (\`references/\`, \`personas.md\`, \`patterns/\`, \`guides/\`, \`workflows/\`), linked or only named, come from the same copy as its skill file: the installed ones" \
      "The \`docs/\` files a skill names are the project's" \
      'Tell each agent both in its prompt'; do
      [[ "$rule" == *"$want"* ]] || { echo "$p: rule lacks: $want"; echo "rule: $rule"; return 1; }
    done
    grep -qE 'never (the|a) copy in the repo or worktree' <<< "$rule" || { echo "$p: rule does not refuse the checkout's copy"; return 1; }
  done
}

@test "each review skill names the file used when there is no installed copy" {
  local p rule want
  for p in "${REVIEW_SKILLS[@]}"; do
    rule="$(copy_rule "$p")"
    for want in \
      '**No installed copy**' \
      'the path the user or this session gives for that skill, the file beside the copy of this skill that this session loaded, and, in claude-workflows only, the checkout'"'"'s.' \
      'skip that skill and name the gap' \
      'Its own files then come from that same copy, and its line covers them' \
      'Never use such a file quietly' \
      'the plan summary, the chat synthesis and the rubric' \
      '`Skill file: <name> from <path>, not installed`' \
      '`; the branch could have edited it`'; do
      [[ "$rule" == *"$want"* ]] || { echo "$p: rule lacks: $want"; echo "rule: $rule"; return 1; }
    done
  done
}

@test "the rubric formats and plan steps carry the fallback line" {
  grep -q 'Skill file: \.\.\.' "$ROOT/skills/code-review/references/rubric.md" || { echo "rubric.md does not mention the line"; return 1; }
  tr -s '[:space:]' ' ' < "$ROOT/skills/code-review/references/chat-synthesis.md" \
    | grep -qF 'Directly under the scope summary, one `Skill file: ...` line for each skill file that is not the installed one' \
    || { echo "chat-synthesis.md has no place for the line"; return 1; }
  grep -q 'plus the `Skill file:` line of' "$ROOT/skills/draft-review/SKILL.md" || { echo "draft-review's rubric format does not mention the line"; return 1; }
  grep -q '^- For each skill file that is not the installed one: its `Skill file:` line' "$ROOT/skills/draft-review/SKILL.md" || { echo "draft-review's chat format does not mention the line"; return 1; }
  grep -q '^If the scan surfaced nothing and every skill file was the installed one,' "$ROOT/skills/draft-review/SKILL.md" || { echo "draft-review's empty-scan line can drop the skill-file line"; return 1; }
  local p
  for p in "${REVIEW_SKILLS[@]}"; do
    grep -q '^- Any agent whose skill file is not the installed one' "$ROOT/$p" || { echo "$p: plan step does not list it"; return 1; }
    grep -q '\[Which copy an agent follows\](#which-copy-an-agent-follows) finds no file for a listed' "$ROOT/$p" || { echo "$p: missing-skill rule does not link the rule"; return 1; }
  done
}

@test "no review skill offers the checkout's or the session's copy as a reviewer's skill file" {
  local p flat
  for p in "${REVIEW_SKILLS[@]}"; do
    flat="$(tr -s '[:space:]' ' ' < "$ROOT/$p")"
    run grep -oE -i "the repo's .?skills/.? inside claude-workflows|skill file (as )?this session loaded" <<< "$flat"
    [ "$status" -eq 1 ] || { echo "$p: $output"; return 1; }
  done
}

@test "every dispatch step that hands over a skill file says installed" {
  local p n
  for p in "${REVIEW_SKILLS[@]}"; do
    # Two dispatch steps per skill (fact-check, critics), each linking the rule.
    n="$(tr -s '[:space:]' ' ' < "$ROOT/$p" | grep -oE "absolute path of (the|its|that critic's) installed [^.]{0,40}skill file \(.{0,110}\[Which copy an agent follows\]\(#which-copy-an-agent-follows\)" | wc -l)"
    [ "$n" -eq 2 ] || { echo "$p: $n of 2 dispatch steps name the installed file and link the rule"; return 1; }
    n="$(tr -s '[:space:]' ' ' < "$ROOT/$p" | grep -oF "that its own files (\`references/\`, \`personas.md\`, \`patterns/\`, \`guides/\`, \`workflows/\`) come from that same copy and \`docs/\` files are the project's" | wc -l)"
    [ "$n" -eq 2 ] || { echo "$p: $n of 2 dispatch steps pass on the own-files rule"; return 1; }
    grep -q '^- \*\*Give each agent its installed skill file by path;' "$ROOT/$p" || { echo "$p: reminder does not say installed"; return 1; }
  done
  tr -s '[:space:]' ' ' < "$ROOT/skills/code-review/SKILL.md" | grep -q 'give it the installed `code-fact-check` skill file by path' \
    || { echo "code-review: the submitted-claims dispatch does not say installed"; return 1; }
}
