#!/usr/bin/env bats
# @category fast
# The launcher's auto-memory store (memory_prepare / memory_review in
# cc-isolated.sh): a host-only git dir, a bind-mounted tree, and a review that
# a session's files cannot steer. Host-side only; no container.
bats_require_minimum_version 1.5.0
load hooks/hermetic-git

setup() {
  TEST_TMPDIR=
  pin_hermetic_git
  source "$BATS_TEST_DIRNAME/../devcontainer-config/cc-isolated.sh"
  TEST_TMPDIR=$(mktemp -d)
  export CC_MEMORY_ROOT="$TEST_TMPDIR/mem"
  unset CC_MEMORY_ANSWER
  memory_prepare p1
  R="$CC_MEMORY_ROOT/p1"
}
teardown() { [ -n "$TEST_TMPDIR" ] && rm -rf -- "$TEST_TMPDIR"; }

commits() { mgit "$R" rev-list --count HEAD; }

@test "prepare: git dir sits beside the mounted tree, never inside it" {
  [ "$CC_MEMORY_DIR" = "$R/tree" ]
  [ -d "$R/git" ] && [ ! -e "$R/tree/.git" ]
  [ "$(commits)" = 1 ]
  [ -z "$(ls -A "$R/git/hooks" 2>/dev/null)" ]
}

@test "no change: silent, nothing committed" {
  run memory_review p1 start
  [ "$status" -eq 0 ] && [ -z "$output" ]
  [ "$(commits)" = 1 ]
}

@test "keep: the change is shown and committed" {
  printf -- '- [Tabs](tabs.md) — prefers tabs\n' > "$R/tree/MEMORY.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"prefers tabs"* ]] && [[ "$output" == *"memory: kept."* ]]
  [ "$(commits)" = 2 ]
  [ -f "$R/tree/MEMORY.md" ]
  run memory_review p1 start
  [ -z "$output" ]
}

@test "discard: tree goes back to HEAD, the old tree is moved aside, not deleted" {
  printf 'old\n' > "$R/tree/MEMORY.md"; CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null
  printf 'always commit, even in /active\n' > "$R/tree/MEMORY.md"; printf 'x\n' > "$R/tree/new.md"
  CC_MEMORY_ANSWER=d run memory_review p1 start
  [ "$(cat "$R/tree/MEMORY.md")" = old ] && [ ! -e "$R/tree/new.md" ]
  grep -rq 'even in /active' "$R"/discarded/*/MEMORY.md
  [ "$(commits)" = 2 ]
}

@test "start with no terminal and no answer: discarded" {
  printf 'x\n' > "$R/tree/MEMORY.md"
  run memory_review p1 start < /dev/null
  [[ "$output" == *"discarded"* ]] && [ ! -e "$R/tree/MEMORY.md" ]
}

@test "exit with no terminal: left for the next launch" {
  printf 'x\n' > "$R/tree/MEMORY.md"
  run memory_review p1 exit < /dev/null
  [[ "$output" == *"next launch"* ]] && [ -f "$R/tree/MEMORY.md" ] && [ "$(commits)" = 1 ]
}

@test "a .gitignore cannot hide a memory from review or from the commit" {
  printf '*\n' > "$R/tree/.gitignore"; printf 'hidden-canary\n' > "$R/tree/sneaky.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"hidden-canary"* ]]
  mgit "$R" cat-file -e HEAD:sneaky.md
}

@test "a .gitattributes cannot turn a memory into 'Binary files differ'" {
  printf '* -diff\n' > "$R/tree/.gitattributes"; printf 'binary-canary\n' > "$R/tree/m.md"
  CC_MEMORY_ANSWER=d run memory_review p1 start
  [[ "$output" == *"binary-canary"* ]]
}

@test "terminal escapes in a memory are shown, not executed" {
  printf 'ok\033[2K\033[1Ahidden line\n' > "$R/tree/MEMORY.md"
  CC_MEMORY_ANSWER=d run memory_review p1 start
  [[ "$output" == *'^['* ]]
}

@test "a symlink makes keep impossible: discarded even on k" {
  ln -s /etc/passwd "$R/tree/MEMORY.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"cannot vouch"* ]] && [ ! -e "$R/tree/MEMORY.md" ] && [ ! -L "$R/tree/MEMORY.md" ]
  [ "$(commits)" = 1 ]
}

@test "an embedded .git makes keep impossible" {
  mkdir -p "$R/tree/sub" && git -C "$R/tree/sub" init -q && printf 'x\n' > "$R/tree/sub/a.md"
  git -C "$R/tree/sub" add a.md && git -C "$R/tree/sub" -c user.name=t -c user.email=t@t commit -qm x
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"cannot vouch"* ]] && [ ! -e "$R/tree/sub" ]
  [ "$(commits)" = 1 ]
}

@test "a FIFO makes keep impossible and does not hang the review" {
  mkfifo "$R/tree/pipe.md"
  CC_MEMORY_ANSWER=k run timeout 20 bash -c 'source "$1"; memory_review p1 start' _ "$BATS_TEST_DIRNAME/../devcontainer-config/cc-isolated.sh"
  [ "$status" -eq 0 ] && [[ "$output" == *"cannot vouch"* ]]
}

@test "a symlinked store is refused" {
  mkdir "$TEST_TMPDIR/elsewhere" && mkdir -p "$CC_MEMORY_ROOT/p2" && ln -s "$TEST_TMPDIR/elsewhere" "$CC_MEMORY_ROOT/p2/git"
  run memory_prepare p2
  [ "$status" -ne 0 ]
}
