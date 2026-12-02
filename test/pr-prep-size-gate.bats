#!/usr/bin/env bats
# @category fast
# Pins pr-prep step 1a's size gate: the sentence saying generated report output
# and review-run data do not count, and the command's pathspec that leaves them
# out. The command is read from workflows/pr-prep.md and run against a scratch
# repo, so removing an exclusion from the doc fails here (Q-376 line B1).

load lib/hermetic-env
load hooks/hermetic-git

setup() {
  pin_hermetic_locale
  pin_hermetic_git   # keeps the caller's repo-local git env, config, ignores and hooks out
  # pin_hermetic_git leaves these: each changes how a pathspec or a bash child behaves.
  unset GIT_LITERAL_PATHSPECS GIT_ICASE_PATHSPECS GIT_GLOB_PATHSPECS GIT_NOGLOB_PATHSPECS BASH_ENV
  WORKFLOW_DIR="${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}"
  PR_PREP="$WORKFLOW_DIR/pr-prep.md"
  [ -f "$PR_PREP" ] || { echo "missing $PR_PREP" >&2; return 1; }
  # The step 1a count line: the only `git diff --numstat "$BASE"...HEAD` in the doc.
  COUNT_CMD=$(grep -F 'git diff --numstat "$BASE"...HEAD' "$PR_PREP")
  [ "$(printf '%s\n' "$COUNT_CMD" | grep -c .)" -eq 1 ] \
    || { echo "expected exactly one step 1a count line, got: $COUNT_CMD" >&2; return 1; }
  # bats gives each test its own empty BATS_TEST_TMPDIR, removed afterwards.
  REPO="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$REPO" && cd "$REPO" || return 1
  git init -q -b main .
  git config user.email t@example.invalid
  git config user.name t
  git commit -q --allow-empty -m base
}

lines() { # write N lines to a path, creating its directory
  mkdir -p "$(dirname "$2")"
  seq 1 "$1" > "$2"
}

run_count() {
  # Run the doc's line as a script file (not spliced into a `bash -c` string),
  # from a subdirectory of the scratch repo (step 1a says the count is the same
  # from any directory), with $BASE set as step 1a sets it.
  printf '%s\n' "$COUNT_CMD" > "$BATS_TEST_TMPDIR/count.sh"
  (cd "$REPO/scripts" && BASE=main bash -- "$BATS_TEST_TMPDIR/count.sh")
}

@test "step 1a says generated output and review-run data do not count, and names the directories" {
  run grep -F 'Generated report output and review-run data do not count' "$PR_PREP"
  [ "$status" -eq 0 ]
  run grep -F '`test/skills/*/output/`' "$PR_PREP"
  [ "$status" -eq 0 ]
  run grep -F '`runs/`' "$PR_PREP"
  [ "$status" -eq 0 ]
}

@test "step 1a's command counts code but not docs/, runs/ or test/skills/*/output/" {
  git checkout -q -b unit
  lines 7 scripts/tool.sh
  lines 5 test/skills/foo/runner.bash
  lines 100 docs/working/notes.md
  lines 200 runs/review-arms/r1/results.md
  lines 50 runs/review-arms/r1/run-host.sh
  lines 300 test/skills/foo/output/tc-1.md.report.md
  lines 40 test/skills/bar/output/tc-2.stamp
  git add -A && git commit -q -m unit
  run run_count
  [ "$status" -eq 0 ]
  [ "$output" = "12" ]
}

@test "step 1a's command still counts an output/ directory outside test/skills/*/" {
  git checkout -q -b unit
  lines 9 scripts/output/gen.sh
  lines 4 test/output/case.bats
  lines 3 test/skills/a/b/output/x.md   # two levels down: the glob's * is one level
  git add -A && git commit -q -m unit
  run run_count
  [ "$status" -eq 0 ]
  [ "$output" = "16" ]
}
