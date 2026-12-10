#!/usr/bin/env bats
# @category slow
# The suites in this directory, and the others that load its hermetic-git
# helper, must give the same answer whoever runs them.
# A normal run cannot show that: on a machine with no global git config, and a
# temp root that is one word outside every checkout, a suite that reads the
# caller's settings passes exactly as one that does not. So the cases here run
# a few cases of another suite under a caller environment made to break them,
# and want them to pass; the first case is the control, which shows that each
# of those settings, let through by itself, still does its harm (brief
# docs/working/briefs/2026-11-25-hook-tests-that-cannot-fail.md; the probes
# behind each setting are in
# docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md).
#
# What is not covered: a system attributes file (GIT_ATTR_NOSYSTEM), which
# cannot be faked without root.

load ../lib/hermetic-env
load hermetic-git

# The control reads git's own messages ("ignored", "Binary files").
pin_hermetic_locale

setup() {
  # This suite's own fixtures get the same pin. The inner runs get the hostile
  # values from `env`, which overrides it.
  pin_hermetic_git
  T="$BATS_TEST_TMPDIR"
}

# inner SUITE FILTER COUNT [VAR=VALUE...]: run the cases of SUITE whose names
# match FILTER, with the given variables set, and want exactly COUNT cases, all
# passing and none skipped. The count is checked because a filter that matches
# nothing passes, and the skip because bats counts a skipped case as passed.
# The inner run's temp root is under this case's own, so what a failing inner
# case leaves behind goes when bats removes it; a TMPDIR among the variables
# comes later on env's command line and wins.
inner() {
  local suite="$1" filter="$2" count="$3"
  shift 3
  mkdir -p "$T/inner-tmp"
  run env TMPDIR="$T/inner-tmp" "$@" bats -f "$filter" "$BATS_TEST_DIRNAME/$suite"
  [ "$status" -eq 0 ] && [[ "$output" == "1..$count"$'\n'* ]] && [[ "$output" != *"# skip"* ]] \
    || { echo "$suite: wanted $count passing case(s), none skipped, for '$filter'; got status $status:"; echo "$output"; return 1; }
}

# refusing_hook DIR: DIR/pre-commit, which records that it ran and refuses. The
# script's text is fixed; where it records comes from CALLER_HOOK_LOG.
refusing_hook() {
  mkdir -p "$1"
  printf '%s\n' '#!/bin/sh' 'echo ran >> "$CALLER_HOOK_LOG"' 'exit 1' > "$1/pre-commit"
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
  git config -f "$T/caller/gitconfig" core.hooksPath "$T/caller/hooks"
  mkdir -p "$T/caller/xdg/git"
  printf '*.orig\n*.bak\n' > "$T/caller/xdg/git/ignore"
  printf '*.txt -diff\n' > "$T/caller/xdg/git/attributes"
  HOOK_LOG="$T/caller-hook-ran"
  HOSTILE=(
    CALLER_HOOK_LOG="$HOOK_LOG"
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
  [ ! -e "$HOOK_LOG" ] || { echo "the caller's pre-commit hook ran $(wc -l < "$HOOK_LOG") time(s)"; return 1; }
}

@test "control: each hostile setting, let through alone, still does its harm" {
  # The three cases after this one prove something only while these settings
  # still bite. Each is let through by itself on top of the pinned environment
  # (GIT_DIR with its GIT_INDEX_FILE): the two hooks paths, the ignore file and
  # the attributes file on a plain repository, the template on a newly made
  # one, and GIT_DIR from a directory that is in no repository.
  hostile_git
  local r="$T/plain" id=(-c user.name=c -c user.email=c@example.invalid)
  git init -q "$r"
  echo a > "$r/a.txt"
  git -C "$r" add a.txt
  git -C "$r" "${id[@]}" commit -q -m one

  run env CALLER_HOOK_LOG="$HOOK_LOG" GIT_CONFIG_GLOBAL="$T/caller/gitconfig" git -C "$r" "${id[@]}" commit -q --allow-empty -m x
  [ "$status" -ne 0 ] && [ "$(wc -l < "$HOOK_LOG")" -eq 1 ] || { echo "global config's hooks path did not refuse a commit: status $status: $output"; return 1; }

  run env CALLER_HOOK_LOG="$HOOK_LOG" GIT_CONFIG_SYSTEM="$T/caller/gitconfig" GIT_CONFIG_NOSYSTEM=0 git -C "$r" "${id[@]}" commit -q --allow-empty -m x
  [ "$status" -ne 0 ] && [ "$(wc -l < "$HOOK_LOG")" -eq 2 ] || { echo "system config's hooks path did not refuse a commit: status $status: $output"; return 1; }

  env GIT_TEMPLATE_DIR="$T/caller/template" git init -q "$T/templated"
  run env CALLER_HOOK_LOG="$HOOK_LOG" git -C "$T/templated" "${id[@]}" commit -q --allow-empty -m x
  [ "$status" -ne 0 ] && [ "$(wc -l < "$HOOK_LOG")" -eq 3 ] || { echo "the template's hook did not refuse a commit: status $status: $output"; return 1; }

  echo x > "$r/b.orig"
  run env XDG_CONFIG_HOME="$T/caller/xdg" git -C "$r" add b.orig
  [ "$status" -ne 0 ] && [[ "$output" == *ignored* ]] || { echo "the global ignore file did not refuse b.orig: status $status: $output"; return 1; }
  echo more >> "$r/a.txt"
  # --no-ext-diff: a caller's GIT_EXTERNAL_DIFF would replace this output, and
  # the pin leaves that variable alone.
  run env XDG_CONFIG_HOME="$T/caller/xdg" git -C "$r" diff --no-ext-diff
  [[ "$output" == *"Binary files"* ]] || { echo "the global attributes file did not make a.txt binary: $output"; return 1; }

  # The ceiling does nothing while GIT_DIR is set. It is there for an edit that
  # drops GIT_DIR from this line: git then stops at $T and fails, where it
  # would otherwise commit into a checkout that encloses the temp root.
  mkdir "$T/elsewhere"
  (cd "$T/elsewhere" && env GIT_CEILING_DIRECTORIES="$T" GIT_DIR="$V/.git" GIT_INDEX_FILE="$V/.git/index" git "${id[@]}" commit -q --allow-empty -m stray)
  [ "$(git -C "$V" rev-list --all --count)" = 2 ] || { echo "a commit under the inherited GIT_DIR did not land in the victim"; return 1; }
}

@test "a caller's global core.hooksPath outside the checkout runs no hook in a pinned fixture (C4)" {
  # C4 of docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md:
  # the owner's host shape (Q-439), an absolute hooksPath in the global config.
  # The hook exits 0, so only its marker can show it ran; the refusing hooks of
  # the cases below would also show as a failed inner case. The network tools
  # are shimmed to record and fail in this case's body, not in setup() as
  # CLAUDE.md asks, so the suite's other cases are unchanged.
  local b hk="$T/owner/hooks" marker="$T/owner-hook-ran" id=(-c user.name=o -c user.email=o@example.invalid)
  mkdir -p "$T/netshim" "$hk"
  for b in claude curl gh wget; do
    printf '#!/bin/sh\necho "%s $*" >> "%s/network-called"\nexit 97\n' "$b" "$T" > "$T/netshim/$b"
    chmod +x "$T/netshim/$b"
  done
  PATH="$T/netshim:$PATH"
  printf '#!/bin/sh\necho ran >> "%s"\n' "$marker" > "$hk/post-commit"
  chmod +x "$hk/post-commit"
  git config -f "$T/owner/gitconfig" core.hooksPath "$hk"

  # The control: with the owner's global config in place of the pin's
  # /dev/null (setup() pinned the rest), the owner's hook runs on a commit.
  (export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"
   git init -q "$T/ctl" && git -C "$T/ctl" "${id[@]}" commit -q --allow-empty -m x)
  [ "$(cat "$marker" 2>/dev/null)" = ran ] || { echo "control: the owner's global hooksPath hook did not run"; return 1; }
  rm "$marker"

  # Pinned after the owner's setting is in the environment, as a suite's setup() is.
  (export GIT_CONFIG_GLOBAL="$T/owner/gitconfig"
   pin_hermetic_git
   git init -q "$T/fixture" && git -C "$T/fixture" "${id[@]}" commit -q --allow-empty -m x)
  [ "$(git -C "$T/fixture" rev-list --count HEAD)" = 1 ]
  [ ! -e "$marker" ] || { echo "the owner's global hooksPath hook ran $(wc -l < "$marker") time(s) under the pin"; return 1; }
  [ ! -e "$T/network-called" ] || { echo "a network tool was called:"; cat "$T/network-called"; return 1; }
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

@test "cc-isolated-functions.bats: exit-scan cases pass under the same settings and leave an inherited GIT_DIR alone (Q-439)" {
  # relremote fails when the caller's hooks path keeps a pushed-to repository's
  # own hook from running; the mid-character case fails when the caller's
  # template puts a pre-commit into every new repository, so a planted one
  # reads as changed, not new. Both are what the owner's host hit.
  hostile_git
  inner ../cc-isolated-functions.bats 'exit scan relremote|exit scan Q-096: under a UTF-8 locale a name ending mid-character' 2 "${HOSTILE[@]}"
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
