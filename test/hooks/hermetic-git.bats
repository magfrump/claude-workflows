#!/usr/bin/env bats
# @category slow
# The suites in this directory must give the same answer whoever runs them.
# A normal run cannot show that: on a machine with no global git config, and a
# temp root that is one word outside every checkout, a suite that reads the
# caller's settings passes exactly as one that does not. So each case here runs
# a few cases of another suite under a caller environment made to break them,
# and wants them to pass (brief
# docs/working/briefs/2026-11-25-hook-tests-that-cannot-fail.md; the probes
# behind each setting are in
# docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md).
#
# What is not covered: a system attributes file (GIT_ATTR_NOSYSTEM), which
# cannot be faked without root.

load hermetic-git

setup() {
  # This suite's own fixtures stay out of the caller's settings too. The inner
  # runs get the hostile values from `env`, which overrides these.
  pin_hermetic_git
  T="$BATS_TEST_TMPDIR"
}

# inner SUITE FILTER COUNT [VAR=VALUE...]: run the cases of SUITE whose names
# match FILTER, with the given variables set, and want exactly COUNT cases, all
# passing. The count is checked because a filter that matches nothing passes.
inner() {
  local suite="$1" filter="$2" count="$3"
  shift 3
  run env "$@" bats -f "$filter" "$BATS_TEST_DIRNAME/$suite"
  [ "$status" -eq 0 ] && [[ "$output" == "1..$count"$'\n'* ]] \
    || { echo "$suite: wanted $count passing case(s) for '$filter', got status $status:"; echo "$output"; return 1; }
}

# refusing_hook DIR: DIR/pre-commit, which records that it ran and refuses.
refusing_hook() {
  mkdir -p "$1"
  printf '#!/bin/sh\necho ran >> "%s"\nexit 1\n' "$T/caller-hook-ran" > "$1/pre-commit"
  chmod +x "$1/pre-commit"
}

# hostile_git: build the caller's settings under $T and set HOSTILE to the
# variables that name them:
#   - a victim repository, as GIT_DIR and GIT_INDEX_FILE;
#   - a global and a system config whose hooks path holds a refusing pre-commit;
#   - a template directory with the same hook;
#   - a global ignore file and a global attributes file under XDG_CONFIG_HOME.
hostile_git() {
  V="$T/victim"
  git init -q -b main "$V"
  git -C "$V" -c user.name=v -c user.email=v@example.invalid commit -q --allow-empty -m only
  cp "$V/.git/index" "$T/index.before"
  refusing_hook "$T/caller/hooks"
  refusing_hook "$T/caller/template/hooks"
  printf '[core]\n\thooksPath = %s\n' "$T/caller/hooks" > "$T/caller/gitconfig"
  mkdir -p "$T/caller/xdg/git"
  printf '*.orig\n*.bak\n' > "$T/caller/xdg/git/ignore"
  printf '*.txt -diff\n' > "$T/caller/xdg/git/attributes"
  HOSTILE=(
    GIT_DIR="$V/.git" GIT_INDEX_FILE="$V/.git/index"
    GIT_CONFIG_GLOBAL="$T/caller/gitconfig"
    GIT_CONFIG_SYSTEM="$T/caller/gitconfig" GIT_CONFIG_NOSYSTEM=0
    GIT_TEMPLATE_DIR="$T/caller/template"
    XDG_CONFIG_HOME="$T/caller/xdg"
  )
}

# caller_untouched: the victim repository is as it was, and no hook of the
# caller's ran.
caller_untouched() {
  [ "$(git -C "$V" rev-list --all --count)" = 1 ] && [ "$(git -C "$V" for-each-ref --format=x | wc -l)" = 1 ] \
    || { echo "the caller's repository changed:"; git -C "$V" log --all --oneline | head; git -C "$V" for-each-ref; return 1; }
  cmp -s "$T/index.before" "$V/.git/index" || { echo "the caller's index changed:"; git -C "$V" ls-files -s | head; return 1; }
  [ ! -e "$T/caller-hook-ran" ] || { echo "the caller's pre-commit hook ran $(wc -l < "$T/caller-hook-ran") time(s)"; return 1; }
}

@test "live-verify-gate.bats passes under a caller's git config, hooks, ignore and attributes files, and leaves an inherited GIT_DIR alone" {
  # The comment-only case fails under a global `*.txt -diff`; the stray-sibling
  # case fails under a global `*.orig` ignore; both fail when a hook of the
  # caller's refuses the fixture's first commit.
  hostile_git
  inner live-verify-gate.bats 'a comment-only edit to an egress list passes without a trailer|a stray sibling of a host tool' 2 "${HOSTILE[@]}"
  caller_untouched
}

@test "guard-trusted-writes.bats: a worktree case passes under the same settings and leaves an inherited GIT_DIR alone" {
  hostile_git
  inner guard-trusted-writes.bats 'a worktree path that does not exist, or is not a git worktree, is not exempt' 1 "${HOSTILE[@]}"
  caller_untouched
}

@test "log-usage.bats: the project and branch cases pass under the same settings and leave an inherited GIT_DIR alone" {
  hostile_git
  inner log-usage.bats 'outside a git repo|on a detached checkout' 3 "${HOSTILE[@]}"
  caller_untouched
}

@test "log-usage.bats: the outside-a-repo cases pass with the temp root inside a checkout" {
  # Without the ceiling reaching the hook, it reports the enclosing checkout:
  # project "enclosing", branch "encl".
  git init -q -b encl "$T/enclosing"
  git -C "$T/enclosing" -c user.name=e -c user.email=e@example.invalid commit -q --allow-empty -m only
  mkdir "$T/enclosing/tmp"
  inner log-usage.bats 'outside a git repo' 2 TMPDIR="$T/enclosing/tmp"
}

@test "live-verify-gate.bats: the -F cases pass with a blank in the temp root's path" {
  mkdir "$T/tmp root"
  inner live-verify-gate.bats 'F message file|a host-tool commit needs Host-tool-tested' 3 TMPDIR="$T/tmp root"
}
