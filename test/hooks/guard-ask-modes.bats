#!/usr/bin/env bats
# @category fast
# The trusted-policy guard (hooks/guard-trusted-writes.py) by permission mode: a write
# it would ask about is asked about in the modes its ASK_MODES names, and denied in any
# other mode, or when the call names none, because Claude Code can drop an ask there
# (docs/working/research-2026-12-24-guard-ask-by-mode.md).
#
# The guard's other rules are in guard-trusted-writes.bats, guard-subagent-deny.bats and
# guard-scratch-pass.bats, where every payload that should be asked about names the
# mode `default`.
#
# The backticks in the texts looked for are the texts' own, not for this shell.
# shellcheck disable=SC2016

load ../lib/hermetic-env

pin_hermetic_locale

GUARD="$BATS_TEST_DIRNAME/../../hooks/guard-trusted-writes.py"

ASKING=(default acceptEdits dontAsk plan auto)
# `-` stands for a call with no permission_mode. The rest: the one real mode that drops
# an ask, a spelling that only looks like a listed one, an unknown name, an empty one.
REFUSING=(bypassPermissions - Default someNewMode '')

setup() {
  TEST_TMPDIR=$(mktemp -d)
  TEST_TMPDIR=$(cd "$TEST_TMPDIR" && pwd -P)
  export HOME="$TEST_TMPDIR/home"
  export CC_WEB_TAINT_DIR="$TEST_TMPDIR/taint"
  export CLAUDE_CODE_TMPDIR="$TEST_TMPDIR/t"
  unset CLAUDE_CONFIG_DIR CLAUDE_JOB_DIR
  PROJ="$TEST_TMPDIR/proj"
  mkdir -p "$HOME" "$CC_WEB_TAINT_DIR" "$PROJ/.claude/skills/s" "$PROJ/.claude/worktrees/w"
  : > "$CC_WEB_TAINT_DIR/marked"
  : > "$PROJ/.claude/skills/s/SKILL.md"
  ln -s "$PROJ/.claude/skills" "$PROJ/lnk"
  # Too long for a file name, so the mark cannot be read, for any uid.
  UNREADABLE=$(printf 'a%.0s' {1..300})
}

teardown() {
  cd /
  rm -rf "$TEST_TMPDIR"
}

# decide MODE SESSION TOOL TARGET [AGENT]: prints "STATUS DECISION" ("none" for no
# output). TARGET is a command for Bash, a path for the file tools.
decide() {
  local rc=0
  jq -n -c --arg m "$1" --arg s "$2" --arg t "$3" --arg x "$4" --arg a "${5:-}" \
    '{session_id:$s, tool_name:$t,
      tool_input:(if $t == "Bash" then {command:$x} else {file_path:$x} end)}
     + (if $m == "-" then {} else {permission_mode:$m} end)
     + (if $a == "" then {} else {agent_id:$a, agent_type:"general-purpose"} end)' \
    | python3 "$GUARD" > "$TEST_TMPDIR/out" 2>&1 || rc=$?
  if [ -s "$TEST_TMPDIR/out" ]; then
    echo "$rc $(jq -r '.hookSpecificOutput.permissionDecision' "$TEST_TMPDIR/out")"
  else
    echo "$rc none"
  fi
}

reason() { jq -r '.hookSpecificOutput.permissionDecisionReason' "$TEST_TMPDIR/out"; }

# expect WANT MODE SESSION TOOL TARGET [AGENT]
expect() {
  local got
  got=$(decide "${@:2}")
  [ "$got" = "$1" ] || { echo "want '$1', got '$got' for: ${*:2}"; return 1; }
}

# says TEXT / silent_on TEXT: the last reason holds, or does not hold, TEXT.
says() { [[ "$(reason)" == *"$1"* ]] || { echo "lacks '$1': $(reason)"; return 1; }; }
silent_on() { [[ "$(reason)" != *"$1"* ]] || { echo "holds '$1': $(reason)"; return 1; }; }

# Soft files: a skill, a project's settings, an agent, a root file, a repository's own
# skill, one reached through a link, a .git below .claude/worktrees.
soft_files() {
  SOFT=("$PROJ/.claude/skills/s/SKILL.md" "$PROJ/.claude/settings.json"
    "$PROJ/.claude/agents/a.md" "$PROJ/CLAUDE.md" "$PROJ/skills/s/SKILL.md"
    "$PROJ/lnk/s/SKILL.md" "$PROJ/.claude/worktrees/w/.git")
}

# Soft shell writes: a skill, an agent, a root file.
SOFT_BASH=('echo x >> .claude/skills/s/SKILL.md' 'echo x > .claude/agents/a.md' 'echo x >> AGENTS.md')

# The rule reads the mode alone, so one file and one command go through every mode, and
# every file, tool and command through one mode of each kind.
@test "ask modes: in each listed mode a soft write in a marked session asks" {
  soft_files
  local m f t c
  for m in "${ASKING[@]}"; do
    expect '0 ask' "$m" marked Write "${SOFT[0]}"
    expect '0 ask' "$m" marked Bash "${SOFT_BASH[0]}"
  done
  for f in "${SOFT[@]}"; do expect '0 ask' default marked Write "$f"; done
  for t in Edit MultiEdit; do expect '0 ask' default marked "$t" "${SOFT[0]}"; done
  for c in "${SOFT_BASH[@]}"; do expect '0 ask' default marked Bash "$c"; done
}

@test "ask modes: in any other mode, or with none named, a file tool is refused" {
  soft_files
  local m f t
  for m in "${REFUSING[@]}"; do expect '0 deny' "$m" marked Write "${SOFT[0]}"; done
  for f in "${SOFT[@]}"; do expect '0 deny' bypassPermissions marked Write "$f"; done
  for t in Edit MultiEdit; do expect '0 deny' bypassPermissions marked "$t" "${SOFT[0]}"; done
  expect '0 deny' bypassPermissions marked Write "${SOFT[0]}" agent1
}

@test "ask modes: in any other mode, or with none named, the main thread's Bash is refused" {
  local m c
  for m in "${REFUSING[@]}"; do expect '0 deny' "$m" marked Bash "${SOFT_BASH[0]}"; done
  for c in "${SOFT_BASH[@]}"; do expect '0 deny' bypassPermissions marked Bash "$c"; done
}

@test "ask modes: a mode that is no string is refused, not an error" {
  local v
  for v in null 5 '["default"]' '{"default":1}'; do
    jq -n -c --argjson v "$v" --arg f "$PROJ/CLAUDE.md" \
      '{session_id:"marked", permission_mode:$v, tool_name:"Write", tool_input:{file_path:$f}}' \
      | python3 "$GUARD" > "$TEST_TMPDIR/out"
    says 'a question to the owner is not known to work' || { echo "mode $v"; return 1; }
  done
}

@test "ask modes: a mark that cannot be read counts as marked, and the refusal names the error" {
  local t x
  for t in Write Bash; do
    x="$PROJ/CLAUDE.md"; [ "$t" = Write ] || x="${SOFT_BASH[0]}"
    expect '0 ask' default "$UNREADABLE" "$t" "$x"
    expect '0 deny' bypassPermissions "$UNREADABLE" "$t" "$x"
    says 'File name too long'
    says "Name the guard's error in your report too"
  done
}

@test "ask modes: an unmarked session, an ordinary file and own scratch get no answer in any mode" {
  local m sid=f719b991-4e4d-4383-936f-f5de364d5526
  : > "$CC_WEB_TAINT_DIR/$sid"   # its scratch number is the recorded one in guard-scratch-pass.bats
  for m in "${ASKING[@]}" "${REFUSING[@]}"; do
    expect '0 none' "$m" clean Write "$PROJ/.claude/skills/s/SKILL.md"
    expect '0 none' "$m" clean Bash "${SOFT_BASH[0]}"
    expect '0 none' "$m" marked Write "$PROJ/notes.txt"
    expect '0 none' "$m" marked Bash 'echo x > notes.txt'
    expect '0 none' "$m" "$sid" Write \
      "$CLAUDE_CODE_TMPDIR/claude-$(id -u)/s/408617057420/scratchpad/CLAUDE.md"
  done
}

@test "ask modes: the hard rules decide the same in every mode" {
  local m
  for m in "${ASKING[@]}" "${REFUSING[@]}"; do
    expect '0 none' "$m" marked Write "$HOME/.claude/settings.json"
    expect '0 deny' "$m" marked Write "$HOME/.claude/skills/../CLAUDE.md"
    expect '0 deny' "$m" clean Bash 'echo x > .claude/settings.json'
  done
}

# No refusal may point to a mode where no prompt may come, or to a fresh session, which
# has no mark: text drafted from a page would land there unseen.
no_false_way_out() {
  silent_on '`auto`'; silent_on '`plan`'; silent_on '`dontAsk`'
  silent_on 'new session'; silent_on 'fresh session'
}

@test "ask modes: the file-tool refusal names the mode and the way on" {
  expect '0 deny' bypassPermissions marked Write "$PROJ/CLAUDE.md"
  says 'In permission mode bypassPermissions, a question to the owner is not known to work'
  says '(CLAUDE.md)'
  says 'leave the file as it is, go on with the rest, and name the change in your report'
  says "Don't make it with another tool or a script"
  says 'in `default` or `acceptEdits` mode'
  no_false_way_out
  expect '0 deny' - marked Write "$PROJ/CLAUDE.md"
  says 'With no permission mode named in this call'
  says 'the guard did not recognise it and needs fixing, outside Claude'
  no_false_way_out
}

@test "ask modes: the Bash refusal, for both callers, does not send the write to Edit or Write" {
  local a
  for a in '' agent1; do
    expect '0 deny' bypassPermissions marked Bash "${SOFT_BASH[0]}" "$a"
    says 'In permission mode bypassPermissions, a question to the owner is not known to work'
    says 'two separate commands'
    says 'leave the file as it is, go on with the rest, and name the change in your report'
    says 'in `default` or `acceptEdits` mode'
    silent_on 'Edit or Write tool'
    silent_on 'main thread would be asked'
    silent_on 'can ask too'
    no_false_way_out
  done
  # In a listed mode a subagent still gets the way through Edit or Write.
  expect '0 deny' default marked Bash "${SOFT_BASH[0]}" agent1
  says 'make that change with the Edit or Write tool, where the owner can be asked'
  silent_on 'not known to work'
}

@test "ask modes: off the list, the hard Bash refusal says when Edit or Write works" {
  expect '0 deny' bypassPermissions marked Bash 'echo x > .claude/settings.json'
  says 'or Write tool, but only if this session fetched no web content'
  expect '0 deny' default marked Bash 'echo x > .claude/settings.json'
  silent_on 'but only if'
}

@test "ask modes: a control character in the mode's name does not reach the text" {
  expect '0 deny' $'x\e[31m\ny' marked Write "$PROJ/CLAUDE.md"
  says 'In permission mode x [31m y, a question'
}
