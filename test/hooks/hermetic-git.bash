#!/usr/bin/env bash
# Keeps the caller's git settings out of a hook suite. Load it from a suite in
# test/hooks/ with
#
#   load hermetic-git
#
# and call `pin_hermetic_git` in setup(), before the suite's first git command.
#
# A suite that builds a repository, or runs a hook that calls git, otherwise
# takes part of its answer from whoever runs it. What each line is for (the
# probes are in docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md):
#
#   - An inherited GIT_DIR or GIT_INDEX_FILE (a run from a git hook, say) sends
#     the fixture's commits to that repository. git lists every such variable
#     itself, GIT_CONFIG_COUNT and GIT_CONFIG_PARAMETERS among them.
#   - A global or system config can name a hooks path, a signing setting or a
#     diff driver, and all of them apply to the fixture and to the hook.
#   - The global ignore and attributes files are not config: git finds them
#     under XDG_CONFIG_HOME (or ~/.config), so they follow that variable. A
#     global `*.orig` ignore makes `git add` refuse a fixture file; a global
#     `*.txt -diff` turns a comment-only diff into "Binary files differ".
#   - `git init` copies its template directory, hooks included, into a new
#     repository. An empty one replaces the caller's and the system's.
#
# test/scripts/ has its own copy of the first two lines, in
# test/lib/build-loop-fixtures.bash. This file is here, not in test/lib/,
# because the brief that added it was held to test/hooks/.
#
# Uses BATS_TEST_TMPDIR, which bats removes after the test.
pin_hermetic_git() {
  local empty="$BATS_TEST_TMPDIR/hermetic-git-empty"
  mkdir -p "$empty" || return 1
  # shellcheck disable=SC2046  # word splitting is wanted: one name per line
  unset $(git rev-parse --local-env-vars)
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1
  export XDG_CONFIG_HOME="$empty" GIT_TEMPLATE_DIR="$empty"
}
