#!/usr/bin/env bash
# Keeps out of a hook suite the caller's git settings that the suite's git
# commands read: the ones listed below. Load it from a suite in test/hooks/ with
#
#   load hermetic-git
#
# or with the path from the suite's own directory: `load hooks/hermetic-git`
# from test/, `load ../hooks/hermetic-git` from test/skills/. Then call `pin_hermetic_git` in setup(), before the
# suite's first git command.
#
# A suite that builds a repository, or runs a hook that calls git, otherwise
# takes part of its answer from whoever runs it. What each line is for (the
# probes are in docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md):
#
#   - An inherited GIT_DIR (a run from a git hook, say) sends the fixture's
#     commits to that repository, and an inherited GIT_INDEX_FILE builds them
#     from that repository's index. git lists every such variable itself,
#     GIT_CONFIG_COUNT and GIT_CONFIG_PARAMETERS among them.
#   - A global or system config can name a hooks path or a signing setting,
#     and both apply to the fixture's commits.
#   - The global ignore and attributes files are not config: git finds them
#     under XDG_CONFIG_HOME (or ~/.config), so they follow that variable. A
#     global `*.orig` ignore makes `git add` refuse a fixture file; a global
#     `*.txt -diff` turns a comment-only diff into "Binary files differ".
#   - `git init` copies its template directory, hooks included, into a new
#     repository. An empty one replaces the caller's and the system's.
#
# Not unset: GIT_EXTERNAL_DIFF, which changes only what a `git diff` prints.
# The live-verify hook refuses it by flag, and so does the one fixture diff
# (hermetic-git.bats, the control case).
#
# test/scripts/ has its own copy of the unset and the two config pins, in
# test/lib/build-loop-fixtures.bash. This file is here, not in test/lib/,
# because the brief that added it was held to test/hooks/.
#
# Uses BATS_TEST_TMPDIR, which bats removes when the run ends.
pin_hermetic_git() {
  local empty="$BATS_TEST_TMPDIR/hermetic-git-empty"
  mkdir -p "$empty" || return 1
  # shellcheck disable=SC2046  # word splitting is wanted: one name per line
  unset $(git rev-parse --local-env-vars)
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1
  export XDG_CONFIG_HOME="$empty" GIT_TEMPLATE_DIR="$empty"
}
