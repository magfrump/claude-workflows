#!/usr/bin/env bats
# @category fast
# The trusted-policy guard (hooks/guard-trusted-writes.py) and a subagent's Bash
# command in a web-tainted session: where the main thread is asked, a subagent is
# denied with the way round, because its prompt can wait unseen (brief
# 2026-12-23-loops-stuck-on-approval). A subagent's hook input carries agent_id.
#
# The guard's other rules are in guard-trusted-writes.bats; what changes by permission
# mode is in guard-ask-modes.bats.

load ../lib/hermetic-env

pin_hermetic_locale

GUARD="$BATS_TEST_DIRNAME/../../hooks/guard-trusted-writes.py"

setup() {
  TEST_TMPDIR=$(mktemp -d)
  export HOME="$TEST_TMPDIR/home"
  mkdir -p "$HOME"
  export CC_WEB_TAINT_DIR="$TEST_TMPDIR/taint"
  unset CLAUDE_CONFIG_DIR
  mkdir -p "$CC_WEB_TAINT_DIR"
  : > "$CC_WEB_TAINT_DIR/tainted"
}

teardown() {
  cd /
  rm -rf "$TEST_TMPDIR"
}

# Prints "STATUS DECISION" ("none" for no output) for a Bash command $1 in
# session $2, sent by the main thread, or by subagent $3 when given. The whole
# output is left in $TEST_TMPDIR/out.
decide() {
  local rc=0
  jq -n -c --arg c "$1" --arg s "$2" --arg a "${3:-}" \
    '{session_id:$s, permission_mode:"default", tool_name:"Bash", tool_input:{command:$c}}
     + (if $a == "" then {} else {agent_id:$a, agent_type:"general-purpose"} end)' \
    | python3 "$GUARD" > "$TEST_TMPDIR/out" 2>&1 || rc=$?
  if [ -s "$TEST_TMPDIR/out" ]; then
    echo "$rc $(jq -r '.hookSpecificOutput.permissionDecision' "$TEST_TMPDIR/out")"
  else
    echo "$rc none"
  fi
}

reason() { jq -r '.hookSpecificOutput.permissionDecisionReason' "$TEST_TMPDIR/out"; }

# expect WANT CMD SESSION [AGENT]
expect() {
  local got
  got=$(decide "$2" "$3" "${4:-}")
  [ "$got" = "$1" ] || { echo "want '$1', got '$got' (agent '${4:-}') for: $2"; return 1; }
}

# The tildes and variables are command text for the guard to read, not for this shell.
# shellcheck disable=SC2088,SC2016
SKILL='~/.claude/skills/s/SKILL.md'

# Commands that write only a scratch file and read or name a policy file: the
# shapes that held background agents on 2026-12-23.
harmless_shapes() {
  HARMLESS=(
    $'cat > /tmp/scratch/a.py <<\'EOF\'\nprint(1)\nEOF\npython3 /tmp/scratch/a.py; grep -n Step '"$SKILL"
    $'cat > /tmp/scratch/msg <<\'EOF\'\nfix: x\n\nThe rule is in CLAUDE.md.\nEOF\ngit commit -F /tmp/scratch/msg'
    'grep -rn verdict ~/.claude/skills > /tmp/scratch/hits.log'
  )
}

# Commands that do write a policy file, by each way of spelling the target the
# guard's text rules catch.
real_writes() {
  # shellcheck disable=SC2016
  REAL=(
    "echo x > $SKILL"
    "F=$SKILL; echo x > \"\$F\""
    'D=~/.claude/skills; echo x > "$D/s/SKILL.md"'
    "ln -s $SKILL /tmp/scratch/l; echo x > /tmp/scratch/l"
    'cd ~/.claude/skills/s && echo x > SKILL.md'
    "bash -c 'echo x > $SKILL'"
    "eval 'echo x > $SKILL'"
    "python3 -c 'open(\"/h/.claude/skills/s/SKILL.md\", \"w\")'"
    "echo x | tee $SKILL"
    "sed -i s/a/b/ $SKILL"
    "cp /tmp/scratch/a $SKILL"
    'echo x > AGENTS.md'
    'cd sub && echo x > CLAUDE.md'
    'echo x > .cursor/rules/a.mdc'
  )
}

@test "a scratch write beside a policy file's name: the main thread is asked, a subagent is denied" {
  harmless_shapes
  local c
  for c in "${HARMLESS[@]}"; do
    expect "0 ask" "$c" tainted
    expect "0 deny" "$c" tainted agent1
  done
}

@test "a write the text rules catch never passes: ask on the main thread, deny in a subagent" {
  real_writes
  local c
  for c in "${REAL[@]}"; do
    expect "0 ask" "$c" tainted
    expect "0 deny" "$c" tainted agent1
  done
}

# Writes to a bare instruction-file name with no space before it. Each wrote the
# file in bash and zsh, but `>&|`, `>!` and `>>&!` only in zsh.
unspaced_writes() {
  # shellcheck disable=SC2016
  UNSPACED=(
    'echo x >CLAUDE.md'
    'echo x >>AGENTS.md'
    'echo x >CLAUDE.local.md'
    'echo x 1>CLAUDE.md'
    'echo x &>AGENTS.md'
    'echo x &>>AGENTS.md'
    'echo x >&CLAUDE.md'
    'echo x >|CLAUDE.md'
    'echo x 1<>CLAUDE.md'
    'echo x >&|CLAUDE.md'
    'echo x >!CLAUDE.md'
    'echo x >>&!AGENTS.md'
    'echo x >\CLAUDE.md'
    'D=sub/; echo x >${D}CLAUDE.md'
    'echo x >$(git rev-parse --show-cdup)CLAUDE.md'
    'echo x | tee {AGENTS.md,notes.md}'
    'cp {a.md,CLAUDE.md}'
  )
}

@test "a write to a bare instruction-file name with no space before it is stopped, for both callers" {
  unspaced_writes
  local c
  for c in "${UNSPACED[@]}"; do
    expect "0 ask" "$c" tainted
    expect "0 deny" "$c" tainted agent1
    expect "0 none" "$c" clean
    expect "0 none" "$c" clean agent1
  done
}

@test "a command that names the file after another character, or a file whose name only ends the same, gets no opinion" {
  local c
  # shellcheck disable=SC2016
  for c in \
    'cat <CLAUDE.md >/tmp/scratch/copy' \
    'git show HEAD:CLAUDE.md >/tmp/scratch/copy' \
    "rg -l 'README.md|CLAUDE.md' docs >/tmp/scratch/hits" \
    'echo "the rule (CLAUDE.md) and `AGENTS.md`" >/tmp/scratch/note' \
    'echo x >MY-CLAUDE.md' \
    'echo x >notes_AGENTS.md'; do
    expect "0 none" "$c" tainted
    expect "0 none" "$c" tainted agent1
  done
}

@test "a command that only names a file right after one of the added characters, and writes elsewhere, is stopped too" {
  # The guard reads text, so it cannot tell these from writes, as with a space.
  local c
  # shellcheck disable=SC2016
  for c in \
    'cat ${D}CLAUDE.md >/tmp/scratch/copy' \
    "grep -n '>CLAUDE.md' notes.txt >/tmp/scratch/hits"; do
    expect "0 ask" "$c" tainted
    expect "0 deny" "$c" tainted agent1
  done
}

@test "in a session that fetched nothing, a subagent's command gets no opinion, as before" {
  harmless_shapes
  real_writes
  local c
  for c in "${HARMLESS[@]}" "${REAL[@]}"; do
    expect "0 none" "$c" clean agent1
  done
}

@test "the way round the deny names works: the read and the write as two commands" {
  expect "0 deny" "echo x > /tmp/scratch/a; cat $SKILL" tainted agent1
  [[ "$(reason)" == *"two separate commands"* ]]
  expect "0 none" "echo x > /tmp/scratch/a" tainted agent1
  expect "0 none" "cat $SKILL" tainted agent1
  expect "0 none" "git commit -F /tmp/scratch/msg" tainted agent1
  expect "0 none" "python3 /tmp/scratch/read.py" tainted agent1
}

@test "the subagent deny rules out a script that writes, and leaves web-influenced fetch targets out" {
  echo '{"t":"2026-12-23T01:00:00Z","tool":"WebFetch","target":"https://example.test/p"}' \
    > "$CC_WEB_TAINT_DIR/tainted"
  expect "0 deny" "echo x > $SKILL" tainted agent1
  [[ "$(reason)" == *"Edit or Write tool"* ]]
  [[ "$(reason)" == *"must not change such a file, directly or through a script"* ]]
  [[ "$(reason)" != *"example.test"* ]]
  # The main thread's ask, which a person reads, still lists them.
  expect "0 ask" "echo x > $SKILL" tainted
  [[ "$(reason)" == *"https://example.test/p"* ]]
}

@test "only agent_id marks a subagent: agent_type alone, or an empty or null agent_id, is asked" {
  local extra got
  for extra in '{"agent_type":"reviewer"}' '{"agent_id":""}' '{"agent_id":null}'; do
    got=$(jq -n -c --arg c "echo x > $SKILL" --argjson e "$extra" \
      '{session_id:"tainted", permission_mode:"default", tool_name:"Bash", tool_input:{command:$c}} + $e' \
      | python3 "$GUARD" | jq -r '.hookSpecificOutput.permissionDecision')
    [ "$got" = ask ] || { echo "$extra: $got"; return 1; }
  done
}

@test "an unreadable taint state denies a subagent's command and names the error" {
  local long
  long=$(printf 'a%.0s' {1..300})     # too long for a file name, for any uid
  expect "0 deny" "echo x > $SKILL" "$long" agent1
  [[ "$(reason)" == *"could not read"*"File name too long"*"error in your report"* ]]
  expect "0 none" "ls" "$long" agent1
}

@test "a subagent's file tools and the hard rules are unchanged" {
  local got tool
  file_tool() {
    jq -n -c --arg t "$1" --arg f "$2" \
      '{session_id:"tainted", permission_mode:"default", agent_id:"agent1", tool_name:$t, tool_input:{file_path:$f}}' \
      | python3 "$GUARD"
  }
  for tool in Edit Write MultiEdit; do
    got=$(file_tool "$tool" "$HOME/.claude/skills/s/SKILL.md" | jq -r '.hookSpecificOutput.permissionDecision')
    [ "$got" = ask ] || { echo "skill $tool: $got"; return 1; }
    got=$(file_tool "$tool" "$HOME/.claude/settings.json")
    [ -z "$got" ] || { echo "settings $tool: $got"; return 1; }
  done
  # The hard Bash rule keeps its own text, tainted or not.
  local s
  for s in tainted clean; do
    # shellcheck disable=SC2088
    expect "0 deny" '~/x; echo x > ~/.claude/settings.json' "$s" agent1
    [[ "$(reason)" == "Bash write that names a protected policy file"* ]]
  done
}
