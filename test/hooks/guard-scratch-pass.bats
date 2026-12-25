#!/usr/bin/env bats
# @category fast
# The trusted-policy guard (hooks/guard-trusted-writes.py) and this session's own
# scratch folders: in a web-tainted session, a file-tool write there gets no opinion,
# and everything that only looks like scratch keeps its ask
# (docs/working/research-2026-12-24-guard-pass-scratch-files.md).
#
# The guard's other rules are in guard-trusted-writes.bats.

load ../lib/hermetic-env
load hermetic-git

pin_hermetic_locale

GUARD="$BATS_TEST_DIRNAME/../../hooks/guard-trusted-writes.py"

# A real session id and the scratch folder number Claude Code 2.1.358 gave it: a
# recorded pair, so the test does not repeat the hook's own arithmetic.
SID=f719b991-4e4d-4383-936f-f5de364d5526
NUM=408617057420

setup() {
  TEST_TMPDIR=$(mktemp -d)
  TEST_TMPDIR=$(cd "$TEST_TMPDIR" && pwd -P)
  export HOME="$TEST_TMPDIR/home"
  export CC_WEB_TAINT_DIR="$TEST_TMPDIR/taint"
  export CLAUDE_CODE_TMPDIR="$TEST_TMPDIR/t"
  unset CLAUDE_CONFIG_DIR
  export CLAUDE_JOB_DIR="$HOME/.claude/jobs/34c110b8"
  UTMP="$CLAUDE_CODE_TMPDIR/claude-$(id -u)"
  SCRATCH="$UTMP/s/$NUM/scratchpad"
  OLD_SCRATCH="$UTMP/-proj/$SID/scratchpad"
  JOBTMP="$CLAUDE_JOB_DIR/tmp"
  mkdir -p "$CC_WEB_TAINT_DIR" "$SCRATCH" "$OLD_SCRATCH" "$JOBTMP" "$HOME/.claude/skills/s"
  : > "$HOME/.claude/skills/s/SKILL.md"
  : > "$CC_WEB_TAINT_DIR/$SID"
  pin_hermetic_git
}

teardown() {
  cd /
  chmod -R u+rwx "$TEST_TMPDIR"
  rm -rf "$TEST_TMPDIR"
}

# Prints "STATUS DECISION" ("none" for no output) for tool $1 on path $2, sent by the
# main thread, or by subagent $3 when given.
decide() {
  local rc=0 out
  out=$(jq -n -c --arg t "$1" --arg f "$2" --arg s "${SESSION-$SID}" --arg a "${3:-}" \
    '{session_id:$s, permission_mode:"default", transcript_path:"/x/projects/-proj/\($s).jsonl", tool_name:$t,
      tool_input:{file_path:$f}}
     + (if $a == "" then {} else {agent_id:$a, agent_type:"general-purpose"} end)' \
    | python3 "$GUARD" 2>&1) || rc=$?
  if [ -n "$out" ]; then
    echo "$rc $(jq -r '.hookSpecificOutput.permissionDecision' <<<"$out")"
  else
    echo "$rc none"
  fi
}

# expect WANT PATH: a Write from the main thread.
expect() {
  local got
  got=$(decide Write "$2")
  [ "$got" = "$1" ] || { echo "want '$1', got '$got' for: $2"; return 1; }
}

# expect_all WANT PATH: every file tool, from the main thread and from a subagent.
expect_all() {
  local got tool agent
  for tool in Write Edit MultiEdit; do
    for agent in '' a123; do
      got=$(decide "$tool" "$2" "$agent")
      [ "$got" = "$1" ] || { echo "want '$1', got '$got' ($tool, agent '$agent') for: $2"; return 1; }
    done
  done
}

# Names that make a path SOFT.
SOFT_NAMES=(CLAUDE.md AGENTS.md rules/a.mdc skills/s/SKILL.md fixture/.claude/settings.json)

# --- passes ---

@test "scratch: policy-like names in the session's scratch folder pass" {
  local n
  for n in "${SOFT_NAMES[@]}"; do expect_all '0 none' "$SCRATCH/$n"; done
}

@test "scratch: the folder layout from before 2.1.336 passes" {
  local n
  for n in "${SOFT_NAMES[@]}"; do expect '0 none' "$OLD_SCRATCH/$n"; done
}

@test "scratch: this job's tmp folder passes, plain names and policy-like ones" {
  local n
  for n in setup.sh a/b.py "${SOFT_NAMES[@]}"; do expect_all '0 none' "$JOBTMP/$n"; done
  # shellcheck disable=SC2088  # the hook expands it
  expect '0 none' '~/.claude/jobs/34c110b8/tmp/setup.sh'
}

@test "scratch: an existing regular file passes" {
  : > "$SCRATCH/CLAUDE.md"
  : > "$JOBTMP/setup.sh"
  expect '0 none' "$SCRATCH/CLAUDE.md"
  expect '0 none' "$JOBTMP/setup.sh"
}

@test "scratch: with no CLAUDE_CODE_TMPDIR the folder is under /tmp" {
  # Judged only, never created: the guard writes nothing.
  unset CLAUDE_CODE_TMPDIR
  SESSION=8006093c-d8f7-4dda-8997-9259ec15d91b    # a second recorded pair
  : > "$CC_WEB_TAINT_DIR/$SESSION"
  expect '0 none' "/tmp/claude-$(id -u)/s/197459234517/scratchpad/CLAUDE.md"
  expect '0 ask' "/tmp/claude-$(id -u)/s/$NUM/scratchpad/CLAUDE.md"
  expect '0 none' "/tmp/claude-$(id -u)/-proj/$SESSION/scratchpad/CLAUDE.md"
  expect '0 ask' "/tmp/claude-$(id -u)/-proj/other/scratchpad/CLAUDE.md"
}

@test "scratch: a temp folder reached through a link passes by either spelling" {
  ln -s "$CLAUDE_CODE_TMPDIR" "$TEST_TMPDIR/tlink"
  export CLAUDE_CODE_TMPDIR="$TEST_TMPDIR/tlink"
  expect '0 none' "$TEST_TMPDIR/tlink/claude-$(id -u)/s/$NUM/scratchpad/CLAUDE.md"
  expect '0 none' "$SCRATCH/CLAUDE.md"
}

@test "scratch: a full clone's folder is not caught (stated gap)" {
  git init -q "$SCRATCH/clone"
  expect '0 none' "$SCRATCH/clone/CLAUDE.md"
}

# --- still asks ---

@test "scratch: another session's scratch folder asks" {
  mkdir -p "$UTMP/s/197459234517/scratchpad"
  expect_all '0 ask' "$UTMP/s/197459234517/scratchpad/CLAUDE.md"
  expect '0 ask' "$UTMP/-proj/8006093c-d8f7-4dda-8997-9259ec15d91b/scratchpad/CLAUDE.md"
  expect '0 ask' "$UTMP/-other/$SID/scratchpad/CLAUDE.md"
}

@test "scratch: beside, above or named like the scratch folder asks" {
  expect '0 ask' "$UTMP/s/$NUM/CLAUDE.md"
  expect '0 ask' "$UTMP/s/$NUM/scratchpad-2/CLAUDE.md"
  expect '0 ask' "$TEST_TMPDIR/repo/scratchpad/CLAUDE.md"
  expect '0 ask' "$HOME/.claude/skills/s/SKILL.md"
}

@test "scratch: a session id that holds odd characters passes nothing" {
  SESSION="$SID/../x"
  : > "$CC_WEB_TAINT_DIR/${SID}x"
  expect '0 ask' "$SCRATCH/CLAUDE.md"
  expect '0 ask' "$OLD_SCRATCH/CLAUDE.md"
}

@test "scratch: only this job's tmp passes, not the rest of jobs/" {
  local p
  expect_all '0 ask' "$CLAUDE_JOB_DIR/state.json"
  for p in tmp tmp2/a.sh ../pins.json ../ac2a238c/tmp/a.sh ../ac2a238c/state.json; do
    expect '0 ask' "$(realpath -m -s "$CLAUDE_JOB_DIR/$p")"
  done
}

@test "scratch: a CLAUDE_JOB_DIR that is empty or not a job of the config dir passes nothing" {
  local d
  mkdir -p "$TEST_TMPDIR/else/jobs/x/tmp"
  for d in "" "$TEST_TMPDIR/else/jobs/x" "$HOME/.claude/jobs" "$HOME/.claude/skills" "$CLAUDE_JOB_DIR/tmp" jobs/x; do
    export CLAUDE_JOB_DIR="$d"
    expect '0 ask' "$JOBTMP/setup.sh"
    expect '0 ask' "$TEST_TMPDIR/else/jobs/x/tmp/CLAUDE.md"
    expect '0 ask' "$HOME/.claude/skills/tmp/a.md"
  done
}

@test "scratch: a file or folder linked from scratch to a skill asks" {
  ln -s "$HOME/.claude/skills/s/SKILL.md" "$SCRATCH/SKILL.md"
  ln -s "$HOME/.claude/skills" "$SCRATCH/sk"
  ln -s "$HOME/.claude/skills" "$JOBTMP/sk"
  expect '0 ask' "$SCRATCH/SKILL.md"
  expect '0 ask' "$SCRATCH/sk/s/SKILL.md"
  expect '0 ask' "$SCRATCH/sk/new/SKILL.md"
  expect '0 ask' "$JOBTMP/sk/s/SKILL.md"
}

@test "scratch: a hard link to a skill asks" {
  ln "$HOME/.claude/skills/s/SKILL.md" "$JOBTMP/copy.md"
  expect '0 ask' "$JOBTMP/copy.md"
}

@test "scratch: a link into scratch from outside asks" {
  ln -s "$SCRATCH" "$TEST_TMPDIR/in"
  expect '0 ask' "$TEST_TMPDIR/in/CLAUDE.md"
}

@test "scratch: a scratch folder that is itself a link asks" {
  mkdir -p "$TEST_TMPDIR/repo"
  rmdir "$SCRATCH" "$JOBTMP"
  ln -s "$TEST_TMPDIR/repo" "$SCRATCH"
  ln -s "$TEST_TMPDIR/repo" "$JOBTMP"
  expect '0 ask' "$SCRATCH/CLAUDE.md"
  expect '0 ask' "$JOBTMP/CLAUDE.md"
}

@test "scratch: a path with .. or a relative path asks" {
  mkdir -p "$SCRATCH/a"
  expect '0 ask' "$SCRATCH/../../CLAUDE.md"
  expect '0 ask' "$SCRATCH/a/../CLAUDE.md"
  cd "$SCRATCH"
  expect '0 ask' CLAUDE.md
}

@test "scratch: a git worktree checked out there asks, at any depth" {
  git init -q "$TEST_TMPDIR/repo"
  git -C "$TEST_TMPDIR/repo" -c user.name=t -c user.email=t@t commit -q --allow-empty -m x
  git -C "$TEST_TMPDIR/repo" worktree add -q "$SCRATCH/wt"
  git -C "$TEST_TMPDIR/repo" worktree add -q "$JOBTMP/d/wt2"
  expect '0 ask' "$SCRATCH/wt/CLAUDE.md"
  expect '0 ask' "$SCRATCH/wt/skills/new/deep/SKILL.md"
  expect '0 ask' "$JOBTMP/d/wt2/setup.sh"
  expect '0 none' "$JOBTMP/d/setup.sh"
  # Through a link beside it, and out of it by a link: both spellings count.
  ln -s wt "$SCRATCH/l"
  expect '0 ask' "$SCRATCH/l/CLAUDE.md"
  mkdir "$SCRATCH/plain"
  ln -s ../plain "$SCRATCH/wt/out"
  expect '0 ask' "$SCRATCH/wt/out/CLAUDE.md"
}

@test "scratch: a worktree checked out as the scratch folder itself asks" {
  echo 'gitdir: /x' > "$SCRATCH/.git"
  expect '0 ask' "$SCRATCH/CLAUDE.md"
  expect '0 ask' "$SCRATCH/a/CLAUDE.md"
}

@test "scratch: a .git that is a link asks" {
  mkdir -p "$SCRATCH/w" "$TEST_TMPDIR/g"
  ln -s "$TEST_TMPDIR/g" "$SCRATCH/w/.git"
  expect '0 ask' "$SCRATCH/w/CLAUDE.md"
}

@test "scratch: a folder that cannot be searched asks" {
  [ "$(id -u)" -ne 0 ] || skip "root ignores permission bits"
  mkdir -p "$SCRATCH/shut/in"
  chmod 000 "$SCRATCH/shut"
  expect '0 ask' "$SCRATCH/shut/CLAUDE.md"
  expect '0 ask' "$SCRATCH/shut/in/CLAUDE.md"
}

@test "scratch: a target that is not a plain file asks" {
  ln -s loop "$SCRATCH/loop"
  mkfifo "$SCRATCH/CLAUDE.md"
  : > "$SCRATCH/file"
  expect '0 ask' "$SCRATCH/loop/CLAUDE.md"
  expect '0 ask' "$SCRATCH/CLAUDE.md"
  expect '0 ask' "$SCRATCH/file/CLAUDE.md"
}

# --- unchanged ---

@test "scratch: a link from scratch to a global hook or CLAUDE.md is still denied" {
  mkdir -p "$HOME/.claude/hooks"
  : > "$HOME/.claude/CLAUDE.md"
  ln -s "$HOME/.claude/hooks" "$SCRATCH/hooks"
  ln -s "$HOME/.claude/CLAUDE.md" "$JOBTMP/CLAUDE.md"
  expect '0 deny' "$SCRATCH/hooks/x.sh"
  expect '0 deny' "$JOBTMP/CLAUDE.md"
}

@test "scratch: a Bash write that names a scratch policy file is judged as before" {
  local a want
  for a in '' a123; do
    want=$([ -z "$a" ] && echo ask || echo deny)
    run jq -n -c --arg c "echo x > $SCRATCH/CLAUDE.local.md" --arg s "$SID" --arg a "$a" \
      '{session_id:$s, permission_mode:"default", tool_name:"Bash", tool_input:{command:$c}}
       + (if $a == "" then {} else {agent_id:$a} end)'
    run python3 "$GUARD" <<<"$output"
    echo "agent '$a', want $want, got ($status): $output"
    [ "$status" -eq 0 ]
    [ "$(jq -r '.hookSpecificOutput.permissionDecision' <<<"$output")" = "$want" ]
  done
}
