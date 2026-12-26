#!/usr/bin/env bats
# @category slow
# Integration test for scripts/health-check.sh
#
# Runs the health-check script ONCE per file (not per test) and asserts
# against the cached output. Negative tests at the bottom run separately
# since they inject broken fixture files.
#
# Compatibility: uses setup_file/teardown_file (bats-core >=1.2.0).
# On older BATS the functions are silently ignored and the lazy-init
# fallback in setup() runs the script on the first test instead.

SCRIPT="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)/scripts/health-check.sh"

# Recursion guard (Q-023): health-check.sh gate 5 runs every bats suite,
# including this one, so a health-check launched from here must not run gate 5
# again. Exported so every `run bash "$SCRIPT"` below inherits it. Gate 5's own
# ordering is tested further down with a stub runner.
export HEALTH_CHECK_SKIP_BATS=1

# Cache shared across all tests in this file. It must be BATS_FILE_TMPDIR, not
# a path built from $$: bats runs each test in its own process, so `$$` differs
# between setup_file and every test. The old "/tmp/bats-hc-cache.$$" never hit,
# and every test re-ran the full health check (~18s each, ~400s per file).
_HC_CACHE_DIR="$BATS_FILE_TMPDIR/hc-cache"

_run_and_cache() {
  mkdir -p "$_HC_CACHE_DIR"
  run bash "$SCRIPT"
  printf '%s' "$output" > "$_HC_CACHE_DIR/output"
  printf '%s' "$status" > "$_HC_CACHE_DIR/status"
}

setup_file() {
  _run_and_cache
}

teardown_file() {
  rm -rf "$_HC_CACHE_DIR"
}

setup() {
  if [ -f "$_HC_CACHE_DIR/output" ]; then
    HC_OUTPUT=$(cat "$_HC_CACHE_DIR/output")
    HC_STATUS=$(cat "$_HC_CACHE_DIR/status")
  else
    _run_and_cache
    HC_OUTPUT=$(cat "$_HC_CACHE_DIR/output")
    HC_STATUS=$(cat "$_HC_CACHE_DIR/status")
  fi
}

# --- assertions (use cached output) ----------------------------------------

@test "health-check exits 0 on this repo" {
  echo "$HC_OUTPUT"
  [ "$HC_STATUS" -eq 0 ]
}

# Print one section of the cached output: from its "── <name>" header up to the
# next header. The assertions below read a gate's own lines, so one gate's pass
# line cannot satisfy another's test, and a ✗ is attributed to its gate.
_section() {
  printf '%s\n' "$HC_OUTPUT" | awk -v h="── $1" '
    index($0, h) == 1 { on = 1; next }
    /^── / { on = 0 }
    on'
}

# Each test pins a line the gate prints only on its passing branch — a section
# header is printed whatever the outcome, so grepping for one proved nothing —
# and, where the gate can fail, that it printed no ✗ of its own.

@test "gate 1: skill frontmatter checks every skill and flags none" {
  local sec; sec="$(_section "Skill YAML frontmatter")"
  echo "$sec"
  [[ "$sec" =~ ✓\ [0-9]+\ skill\(s\)\ checked ]]
  [[ "$sec" != *"✗"* ]]
}

@test "gate 2: every workflow reference in the three MD files resolves" {
  local sec; sec="$(_section "Workflow cross-references")"
  echo "$sec"
  [[ "$sec" == *"✓ global-instructions/CLAUDE.md: all workflow references resolve"* ]]
  [[ "$sec" == *"✓ AGENTS.md: all workflow references resolve"* ]]
  [[ "$sec" == *"✓ GEMINI.md: all workflow references resolve"* ]]
}

@test "gate 3: the three MD files reference the same workflows" {
  _section "MD file consistency" | grep -qF "✓ All MD files reference the same workflows"
}

@test "gate 4: fixture ↔ expected-verdicts coverage has no gaps" {
  local sec; sec="$(_section "Fixture ↔ expected-verdicts")"
  echo "$sec"
  [[ "$sec" == *"✓ fact-check: all fixtures have verdicts and vice versa"* ]]
  [[ "$sec" != *"✗"* ]]
}

@test "directory (tree-mode) fixture sets pass the fixture ↔ verdict check" {
  # self-eval and divergent-design keep one directory per fixture. The check
  # once tested keys with -f only, so every directory key read as missing.
  echo "$HC_OUTPUT" | grep -q "self-eval: all fixtures have verdicts and vice versa"
  echo "$HC_OUTPUT" | grep -q "divergent-design: all fixtures have verdicts and vice versa"
}

@test "gate 5: the nested run skips the BATS gate (recursion guard) with a warning" {
  _section "BATS tests" | grep -qF "⚠ HEALTH_CHECK_SKIP_BATS=1 — BATS gate skipped"
}

@test "gate 6: shellcheck linted the repo's scripts and flagged none" {
  local sec; sec="$(_section "shellcheck")"
  [[ "$sec" == *"✓ scripts/health-check.sh"* ]]
  [[ "$sec" == *"✓ test/scripts/health-check.bats"* ]]
  [[ "$sec" != *"✗"* ]] || { echo "$sec" | grep '✗'; return 1; }
}

@test "gate 7: workflow value-justification scanned the workflows" {
  _section "Workflow value-justification" | grep -qE '[0-9]+ workflow\(s\) checked'
}

@test "gate 8: every hook script is executable" {
  local sec; sec="$(_section "Hook script permissions")"
  echo "$sec"
  [[ "$sec" == *"✓ log-usage.sh is executable"* ]]
  [[ "$sec" =~ ✓\ [0-9]+\ hook\(s\)\ checked ]]
  [[ "$sec" != *"✗"* ]]
}

@test "output ends with All checks passed" {
  echo "$HC_OUTPUT" | grep -q "All checks passed"
}

# ── Negative tests: broken skill files ──────────────────────────────────────
#
# Hermetic: each test copies the real skills/ into $BATS_TEST_TMPDIR/skills,
# injects its broken fixture there, and points health-check.sh at the copy via
# HEALTH_CHECK_SKILLS_DIR. Nothing is written under the real repo, so an
# interrupted run cannot leave a fixture in skills/ (where every consuming
# project would load it as a skill) and concurrent runs cannot race on it.
# The copy is complete so the only difference from the real tree is the
# fixture, and each assertion greps for the message naming that fixture, so
# the failure is attributable to it alone.

REAL_SKILLS_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")/../.." && pwd)/skills"

# Copy skills/ to an isolated tree and print its path. The basename must stay
# "skills": skill names are derived from the /skills/ path component.
_isolated_skills_dir() {
  local dir="$BATS_TEST_TMPDIR/skills"
  cp -R "$REAL_SKILLS_DIR" "$dir"
  printf '%s' "$dir"
}

# The two tests below look at gate 1 alone but run the whole script, so a stub
# stands in for shellcheck there: the real one lints every shell file each
# time, and the gate 6 tests cover it. The stub passes only the
# call check_shellcheck makes, on a file that exists. Anything else exits 2 and
# says so on stdout (the script drops stderr), which _run_linted_by_stub refuses:
# a failed lint would otherwise satisfy the tests' non-zero exit.
_run_linted_by_stub() {
  local bin="$BATS_TEST_TMPDIR/shellcheck-bin"
  mkdir -p "$bin"
  cat > "$bin/shellcheck" <<'STUB'
#!/bin/sh
[ $# -eq 8 ] && [ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ] && exit 0
echo "shellcheck stub: unexpected call: $*"
exit 2
STUB
  chmod +x "$bin/shellcheck"
  PATH="$bin:$PATH" HEALTH_CHECK_SKILLS_DIR="$1" run bash "$SCRIPT"
  [[ "$output" != *"shellcheck stub: unexpected call"* ]] || { echo "$output"; return 1; }
}

@test "detects skill file with no YAML frontmatter" {
  local skills_dir
  skills_dir="$(_isolated_skills_dir)"
  printf '# A skill file with no YAML frontmatter\n\nJust plain markdown.\n' \
    > "$skills_dir/_test_no_frontmatter.md"

  _run_linted_by_stub "$skills_dir"

  echo "$output"
  [ "$status" -ne 0 ]
  echo "$output" | grep -q "_test_no_frontmatter: no YAML frontmatter found"
}

@test "detects skill file with missing description field" {
  local skills_dir
  skills_dir="$(_isolated_skills_dir)"
  printf -- '---\nname: test-broken-skill\n---\n\nBody text.\n' \
    > "$skills_dir/_test_missing_desc.md"

  _run_linted_by_stub "$skills_dir"

  echo "$output"
  [ "$status" -ne 0 ]
  echo "$output" | grep -q "_test_missing_desc: missing 'description' field"
}

# ── Gate 1 under pipefail: a reader that stops early (2026-10-29 flake) ─────
#
# `echo "$yaml" | grep -q` under the script's pipefail reported a field missing
# from a file that had it whenever grep matched and exited before echo's last
# write: echo died of SIGPIPE (141) and the pipeline failed. Bash line-buffers
# echo, so a few-line frontmatter lost that race only under load; one larger
# than the pipe buffer (64 KiB) loses it every time, which is what these
# fixtures use. Research: docs/working/research-2026-10-29-skill-frontmatter-flake.md.

# Write a skill whose frontmatter holds the given head lines, then ~270 KB of
# an allowed list key, alone in a fresh skills/ dir.
_big_frontmatter_skill() {
  local dir="$BATS_TEST_TMPDIR/skills" head="$1" i
  mkdir -p "$dir"
  {
    printf -- '---\n%s\nnon-goals:\n' "$head"
    for ((i = 0; i < 4000; i++)); do
      printf '  - padding line %d to push the frontmatter past the pipe buffer\n' "$i"
    done
    printf -- '---\n\nBody.\n'
  } > "$dir/_test_big.md"
  printf '%s' "$dir"
}

_run_check_frontmatter() {
  run env HEALTH_CHECK_SKILLS_DIR="$1" \
    bash -c 'source "$1"; check_skill_frontmatter; echo "FAIL=$FAIL"' _ "$SCRIPT"
}

@test "gate 1: a frontmatter larger than the pipe buffer passes when it has every field" {
  local dir
  dir="$(_big_frontmatter_skill $'name: test-big\ndescription: two words')"
  _run_check_frontmatter "$dir"
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *"✓ _test_big"* ]]
  [[ "$output" != *"✗"* ]]
  [[ "$output" == *"FAIL=0"* ]]
}

@test "gate 1: a frontmatter larger than the pipe buffer still fails on a missing name" {
  local dir
  dir="$(_big_frontmatter_skill 'description: two words')"
  _run_check_frontmatter "$dir"
  echo "$output"
  [[ "$output" == *"✗ _test_big: missing 'name' field"* ]]
  [[ "$output" != *"missing 'description'"* ]]
  [[ "$output" == *"FAIL=1"* ]]
}

@test "gate 1: a requires: block in a frontmatter larger than the pipe buffer is still checked for mixed forms" {
  local dir
  dir="$(_big_frontmatter_skill $'name: test-big\ndescription: two words\nrequires:\n  - name: a\n    description: b\n  - bare string')"
  _run_check_frontmatter "$dir"
  echo "$output"
  [[ "$output" == *"✗ _test_big: 'requires' mixes object-form and bare-string entries"* ]]
  [[ "$output" != *"missing '"* ]]
  [[ "$output" == *"FAIL=1"* ]]
}

# ── Gate 5: fast-then-slow ordering (Q-023) ────────────────────────────────
#
# Sources health-check.sh (main only runs when executed) and calls check_bats
# against a stub runner via the HEALTH_CHECK_RUN_TESTS seam, so these tests
# never run the real suites. The stub logs each invocation's arguments and the
# HEALTH_CHECK_SKIP_BATS it saw, and exits with STUB_FAST_RC / STUB_SLOW_RC.

_stub_runner() {
  local stub="$BATS_TEST_TMPDIR/run-tests-stub.sh"
  cat > "$stub" <<'STUB'
#!/usr/bin/env bash
printf '%s skip=%s\n' "$*" "${HEALTH_CHECK_SKIP_BATS:-unset}" >> "$STUB_LOG"
case "$1" in
  --fast) exit "${STUB_FAST_RC:-0}" ;;
  --slow) exit "${STUB_SLOW_RC:-0}" ;;
esac
exit 99
STUB
  chmod +x "$stub"
  printf '%s' "$stub"
}

# A PATH directory for running the gates with neither bats nor shellcheck: only
# what health-check.sh needs to load and reach the two tool checks.
_path_without_linters() {
  local bin="$BATS_TEST_TMPDIR/no-linters"
  mkdir -p "$bin"
  ln -s "$(command -v dirname)" "$bin/dirname"
  printf '%s' "$bin"
}

# Run check_bats with the stub; prints FAIL=<n> last. Gate-5 guard unset here,
# and HEALTH_CHECK_JOBS too unless STUB_JOBS is set, so a value whoever ran
# this suite exported never reaches the gate under test.
# An nproc printing STUB_NPROC (default 16, so the default --jobs is 8 on
# any host) goes first on PATH.
_run_check_bats() {
  local stub
  stub="$(_stub_runner)"
  export STUB_LOG="$BATS_TEST_TMPDIR/stub.log"
  : > "$STUB_LOG"
  local jobs_env=(-u HEALTH_CHECK_JOBS) path="$PATH"
  [[ -n "${STUB_JOBS+set}" ]] && jobs_env=(HEALTH_CHECK_JOBS="$STUB_JOBS")
  mkdir -p "$BATS_TEST_TMPDIR/nproc-bin"
  printf '#!/bin/sh\necho %s\n' "${STUB_NPROC:-16}" > "$BATS_TEST_TMPDIR/nproc-bin/nproc"
  chmod +x "$BATS_TEST_TMPDIR/nproc-bin/nproc"
  path="$BATS_TEST_TMPDIR/nproc-bin:$PATH"
  run env -u HEALTH_CHECK_SKIP_BATS "${jobs_env[@]}" PATH="$path" HEALTH_CHECK_RUN_TESTS="$stub" \
    bash -c 'source "$1"; check_bats; echo "FAIL=$FAIL"' _ "$SCRIPT"
}

@test "gate 5: runs fast then slow when both are green" {
  STUB_FAST_RC=0 STUB_SLOW_RC=0 _run_check_bats
  echo "$output"; cat "$STUB_LOG"
  [ "$status" -eq 0 ]
  [[ "$output" == *"FAIL=0"* ]]
  [ "$(cat "$STUB_LOG")" = "$(printf -- '--fast --jobs 8 skip=1\n--slow --jobs 8 skip=1')" ]
}

@test "gate 5: the default --jobs 8 is lowered to nproc; an empty HEALTH_CHECK_JOBS is the default" {
  STUB_NPROC=4 _run_check_bats
  echo "$output"; cat "$STUB_LOG"
  [[ "$output" == *"FAIL=0"* ]]
  [ "$(cat "$STUB_LOG")" = "$(printf -- '--fast --jobs 4 skip=1\n--slow --jobs 4 skip=1')" ]
  STUB_JOBS='' _run_check_bats
  [ "$(cat "$STUB_LOG")" = "$(printf -- '--fast --jobs 8 skip=1\n--slow --jobs 8 skip=1')" ]
  # An explicit value is not capped.
  STUB_NPROC=4 STUB_JOBS=16 _run_check_bats
  [ "$(cat "$STUB_LOG")" = "$(printf -- '--fast --jobs 16 skip=1\n--slow --jobs 16 skip=1')" ]
}

@test "gate 5: HEALTH_CHECK_JOBS sets --jobs for both runs; 1 is serial" {
  STUB_JOBS=1 _run_check_bats
  echo "$output"; cat "$STUB_LOG"
  [[ "$output" == *"FAIL=0"* ]]
  [ "$(cat "$STUB_LOG")" = "$(printf -- '--fast --jobs 1 skip=1\n--slow --jobs 1 skip=1')" ]
  STUB_JOBS=16 _run_check_bats
  [ "$(cat "$STUB_LOG")" = "$(printf -- '--fast --jobs 16 skip=1\n--slow --jobs 16 skip=1')" ]
}

@test "gate 5: a HEALTH_CHECK_JOBS outside run-tests.sh's grammar fails the gate and runs nothing" {
  local bad
  for bad in 0 08 1000 -1 abc '8 ' '1;true'; do
    STUB_JOBS="$bad" _run_check_bats
    echo "[$bad] $output"
    [[ "$output" == *"FAIL=1"* ]]
    [[ "$output" == *"HEALTH_CHECK_JOBS='$bad' is not 1 to 999"* ]]
    [ ! -s "$STUB_LOG" ]
  done
}

@test "gate 5: red fast blocks slow and fails the gate" {
  STUB_FAST_RC=1 STUB_SLOW_RC=0 _run_check_bats
  echo "$output"; cat "$STUB_LOG"
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"slow suites not run"* ]]
  [ "$(cat "$STUB_LOG")" = "--fast --jobs 8 skip=1" ]
}

@test "gate 5: red slow after green fast fails the gate" {
  STUB_FAST_RC=0 STUB_SLOW_RC=1 _run_check_bats
  echo "$output"; cat "$STUB_LOG"
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"Slow BATS suites failed"* ]]
  [ "$(wc -l < "$STUB_LOG")" -eq 2 ]
}

# _run_with_load <runner line...>: check_bats in a throwaway repo, with stub load
# files in $LOAD and a runner that runs the lines. $LOGS is the run-log directory.
# load_of <avg10> <running threads> sets the machine's load, for the runner too.
_run_with_load() {
  export LOAD="$BATS_TEST_TMPDIR/load" LOGS="$BATS_TEST_TMPDIR/repo/.bats/.bats/run-logs"
  mkdir -p "$LOAD/proc/pressure" "$LOAD/proc/7/task/7" "$LOAD/proc/7/task/8" "$LOAD/cgroup" "$LOGS"
  echo '7 (a) S b) R 1 7' > "$LOAD/proc/7/task/7/stat"
  echo '8 (R x) S 1 7' > "$LOAD/proc/7/task/8/stat"
  echo 'some avg10=3.50 avg60=4.50 avg300=0.00 total=1' > "$LOAD/cgroup/cpu.pressure"
  load_of() {
    echo "some avg10=$1 avg60=2.00 avg300=0.00 total=1" > "$LOAD/proc/pressure/cpu"
    echo "1.0 1.0 1.0 $2/900 12345" > "$LOAD/proc/loadavg"
  }
  export -f load_of
  load_of 1.25 2
  [ -z "${NO_LOAD_FILES:-}" ] || rm -r "$LOAD"
  # A failed test in the log of an earlier run is not this run's.
  printf 'failed /old.bats\tt\n' > "$LOGS/2026-01-01 00:00:00 UTC.log"
  printf '%s\n' '#!/usr/bin/env bash' "$@" > "$BATS_TEST_TMPDIR/runner"
  chmod +x "$BATS_TEST_TMPDIR/runner"
  run env -u HEALTH_CHECK_SKIP_BATS -u HEALTH_CHECK_JOBS HEALTH_CHECK_RUN_TESTS="$BATS_TEST_TMPDIR/runner" \
    timeout -s KILL 60 bash -c 'trap "" TERM; source "$1"; REPO_ROOT="$2" LOAD_PROC="$3/proc" LOAD_CGROUP="$3/cgroup" LOAD_POLL=0.1
      check_bats; echo "FAIL=$FAIL"' _ "$SCRIPT" "$BATS_TEST_TMPDIR/repo" "$LOAD"
  echo "$output"
}

@test "gate 5: a red set prints the load at the time of the failure, not after the run" {
  # The runner lowers the load only once the failure's reading is there.
  _run_with_load 'log="$LOGS/2026-01-02 00:00:00 UTC.log"; load_of 88.00 40' \
    'printf "passed /a.bats\tt\nfailed /a.bats\tu\n" > "$log"' \
    'for i in {1..200}; do [ -s "${RUN_TESTS_NOT_RUN_FILE%/*}/load" ] && break; sleep 0.1; done' \
    'load_of 1.25 2; exit 1'
  [[ "$output" == *"✗ Fast BATS suites failed"*"as tests failed"*", 1 failed so far:"* ]]
  [[ "$output" == *"this container: CPU pressure 3.50% over 10 s and 4.50% over 60 s; 1 running thread(s)"* ]]
  [[ "$output" == *"system-wide: CPU pressure 88.00% over 10 s and 2.00% over 60 s; 40 running thread(s)"* ]]
  [[ "$output" != *"1.25%"* && "$output" == *"FAIL=1"* ]]
}

@test "gate 5: with no failed test in the log the load is read after the run; files it cannot read are named; a green set prints none" {
  _run_with_load '[ "$1" = --fast ]'
  [[ "$output" == *"✗ Slow BATS suites failed"*"No failed test was seen"*"system-wide: CPU pressure 1.25%"* ]]
  [[ "$output" == *"FAIL=1"* ]]
  _run_with_load 'exit 0'
  [[ "$output" != *"CPU pressure"* && "$output" == *"FAIL=0"* ]]
  NO_LOAD_FILES=1 _run_with_load 'exit 1'
  local l="$BATS_TEST_TMPDIR/load"
  [[ "$output" == *"this container: CPU pressure not read ($l/cgroup/cpu.pressure); running threads not read ($l/proc/<pid>/task)"* ]]
  [[ "$output" == *"system-wide: CPU pressure not read ($l/proc/pressure/cpu); running threads not read ($l/proc/loadavg)"* ]]
  [[ "$output" == *"FAIL=1"* ]]
}

@test "gate 5: HEALTH_CHECK_SKIP_BATS=1 skips the runner with a warning, not a pass" {
  local stub
  stub="$(_stub_runner)"
  export STUB_LOG="$BATS_TEST_TMPDIR/stub.log"
  : > "$STUB_LOG"
  run env HEALTH_CHECK_SKIP_BATS=1 HEALTH_CHECK_RUN_TESTS="$stub" \
    bash -c 'source "$1"; check_bats; echo "FAIL=$FAIL"' _ "$SCRIPT"
  echo "$output"
  [[ "$output" == *"FAIL=0"* ]]
  [[ "$output" == *"BATS gate skipped"* ]]
  [[ "$output" != *"passed"* ]]
  [ ! -s "$STUB_LOG" ]
}

@test "gate 5: a missing bats fails the gate and names what was not run; under HEALTH_CHECK_SKIP_BATS=1 it only warns" {
  local stub bin; stub="$(_stub_runner)"; bin="$(_path_without_linters)"
  export STUB_LOG="$BATS_TEST_TMPDIR/stub.log"; : > "$STUB_LOG"
  run env -u HEALTH_CHECK_SKIP_BATS PATH="$bin" HEALTH_CHECK_RUN_TESTS="$stub" \
    "$BASH" -c 'source "$1"; check_bats; echo "FAIL=$FAIL"' _ "$SCRIPT"
  echo "$output"
  [[ "$output" == *"✗ bats is not installed, so no BATS suite was run — install it"* ]]
  [[ "$output" == *"FAIL=1"* ]]
  [ ! -s "$STUB_LOG" ]
  run env HEALTH_CHECK_SKIP_BATS=1 PATH="$bin" \
    "$BASH" -c 'source "$1"; check_bats; echo "FAIL=$FAIL"' _ "$SCRIPT"
  echo "$output"
  [[ "$output" == *"⚠ HEALTH_CHECK_SKIP_BATS=1"* && "$output" == *"FAIL=0"* ]]
}

# ── Negative tests: one gate at a time against a broken fixture repo ────────
#
# Same seam as gate 5: source health-check.sh (main only runs when executed),
# then repoint REPO_ROOT — a plain global every check_* reads at call time — at
# a throwaway tree under $BATS_TEST_TMPDIR and call a single check. Nothing is
# written under the real repo. Each test asserts the gate's own FAIL signal
# (FAIL=1 for a hard gate; FAIL=0 plus the ⚠ for the soft, warn-only ones, so a
# soft gate silently turning hard is caught too) and the message naming the
# injected defect, with a passing sibling in the same fixture as the positive
# control.
#
# Not covered here: gate 9 (fixture coverage — an informational count with no
# pass/fail branch).

# Minimal repo: the three instruction files each reference workflows/rpi.md.
_fixture_repo() {
  local root="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$root/global-instructions" "$root/workflows"
  printf -- '---\nvalue-justification: x\n---\n# rpi\n' > "$root/workflows/rpi.md"
  printf 'Use `rpi.md`.\n' > "$root/global-instructions/CLAUDE.md"
  printf 'Use **@./workflows/rpi.md**.\n' > "$root/AGENTS.md"
  printf 'Use **rpi.md**.\n' > "$root/GEMINI.md"
  printf '%s' "$root"
}

# _run_gate <fixture-root> <check_fn>: prints the gate's output, then FAIL=<n>.
_run_gate() {
  run bash -c 'source "$1"; REPO_ROOT="$2"; "$3"; echo "FAIL=$FAIL"' _ "$SCRIPT" "$1" "$2"
  echo "$output"
}

@test "gate 2: a workflow reference with no file fails the gate" {
  local root; root="$(_fixture_repo)"
  printf 'Use `rpi.md` and `ghost.md`.\n' > "$root/global-instructions/CLAUDE.md"
  _run_gate "$root" check_workflow_crossrefs
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ global-instructions/CLAUDE.md references ghost.md but workflows/ghost.md does not exist"* ]]
  [[ "$output" == *"✓ GEMINI.md: all workflow references resolve"* ]]
}

@test "gate 3: MD files referencing different workflows fail the gate" {
  local root; root="$(_fixture_repo)"
  printf 'Use **@./workflows/rpi.md** and **@./workflows/spike.md**.\n' > "$root/AGENTS.md"
  _run_gate "$root" check_md_consistency
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ In AGENTS.md but not global-instructions/CLAUDE.md: spike.md"* ]]
  [[ "$output" != *"All MD files reference the same workflows"* ]]
}

@test "gate 3: a missing instruction file fails the gate instead of shrinking it" {
  local root; root="$(_fixture_repo)"
  rm "$root/GEMINI.md"
  _run_gate "$root" check_md_consistency
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ GEMINI.md not found — MD consistency cannot be checked"* ]]
}

@test "gate 4: fixture/verdict mismatches and a missing verdicts file fail the gate" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/test/skills/foo/fixtures" "$root/test/skills/bar/fixtures" \
           "$root/test/skills/ok/fixtures"
  touch "$root/test/skills/foo/fixtures/unlisted.md" "$root/test/skills/bar/fixtures/x.md" \
        "$root/test/skills/ok/fixtures/a.md"
  printf 'EXPECTED_VERDICT["gone.md"]="pass"\n' > "$root/test/skills/foo/expected-verdicts.bash"
  printf 'EXPECTED_VERDICT["a.md"]="pass"\n' > "$root/test/skills/ok/expected-verdicts.bash"
  _run_gate "$root" check_fixture_verdicts
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ foo: fixture unlisted.md has no expected-verdicts entry"* ]]
  [[ "$output" == *"✗ foo: expected-verdicts references gone.md but fixture does not exist"* ]]
  [[ "$output" == *"✗ bar: has fixtures/ but no expected-verdicts.bash"* ]]
  [[ "$output" == *"✓ ok: all fixtures have verdicts and vice versa"* ]]
}

@test "gate 6: a shellcheck warning fails the gate and names the file" {
  command -v shellcheck >/dev/null 2>&1 || skip "shellcheck not installed"
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/scripts"
  printf '#!/bin/bash\nunused=1\n' > "$root/scripts/bad.sh"          # SC2034
  printf '#!/bin/bash\necho ok\n' > "$root/scripts/good.sh"
  _run_gate "$root" check_shellcheck
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ scripts/bad.sh"* ]]
  [[ "$output" == *"✓ scripts/good.sh"* ]]
}

@test "gate 6: a loop worktree under .worktrees/ is not linted (brief 2026-11-19-worktrees-outside-dot-claude)" {
  command -v shellcheck >/dev/null 2>&1 || skip "shellcheck not installed"
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/scripts" "$root/.worktrees/wt-x/scripts"
  printf '#!/bin/bash\necho ok\n' > "$root/scripts/good.sh"
  printf '#!/bin/bash\nunused=1\n' > "$root/.worktrees/wt-x/scripts/bad.sh"   # SC2034
  printf '#!/bin/bash\nunused=1\n' > "$root/.worktrees/wt-x/scripts/bad.bats"
  _run_gate "$root" check_shellcheck
  [[ "$output" != *"FAIL=1"* ]] || { echo "$output"; return 1; }
  [[ "$output" == *"✓ scripts/good.sh"* && "$output" != *"bad."* ]] || { echo "$output"; return 1; }
}

@test "gate 6: finding no shell files at all fails rather than passing vacuously" {
  command -v shellcheck >/dev/null 2>&1 || skip "shellcheck not installed"
  local root; root="$(_fixture_repo)"
  _run_gate "$root" check_shellcheck
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ No shell files found"* ]]
}

# The tests below run gate 6 on 20 files, more than it lints at once, with a stub
# first on PATH. The stub takes only the gate's own call on one existing file (as
# _run_linted_by_stub's does, but a refusal exits 99, which the gate reports), then
# runs the given lines with the file's path in $f. File names and the root have a
# space in them.
_twenty_files() {   # <stub lines>: sets root and bin
  local i
  root="$BATS_TEST_TMPDIR/a repo"; bin="$BATS_TEST_TMPDIR/gate6-bin"
  mkdir -p "$root" "$bin"
  for i in {01..20}; do echo 'echo ok' > "$root/f $i.sh"; done
  {
    echo '#!/bin/bash'
    echo '[ $# -eq 8 ] && [ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ] || exit 99'
    echo 'f="$8"'
    printf '%s\n' "$1"
  } > "$bin/shellcheck"
  chmod +x "$bin/shellcheck"
}

# The gate's verdict lines for the 20 files, in the order the gate lists them;
# file 13's is $1.
_expected_verdicts() {
  local f
  find "$root" -type f -name '*.sh' | while IFS= read -r f; do
    f="${f##*/}"
    if [[ "$f" == "f 13.sh" ]]; then printf '%s\n' "$1"; else echo "  ✓ $f"; fi
  done
}

# Verdict lines as printed, without colour codes.
_verdicts() { printf '%s\n' "$output" | sed $'s/\x1b\\[[0-9;]*m//g' | grep -E '^  [✓✗]'; }

@test "gate 6: one failing file among many is named, in list order, under its own finding" {
  local root bin
  mkdir "$BATS_TEST_TMPDIR/running"
  # Each call logs how many run beside it. Earlier-listed files are not always
  # the first to end.
  _twenty_files 'r="'"$BATS_TEST_TMPDIR"'/running"; : > "$r/$$"; ls "$r" | wc -l >> "$r.log"
sleep "0.$(( RANDOM % 3 + 1 ))"; rm "$r/$$"
case "$f" in *13.sh) echo "finding in 13"; exit 1 ;; esac'
  PATH="$bin:$PATH" _run_gate "$root" check_shellcheck
  [[ "$output" == *"FAIL=1"* ]]
  diff <(_expected_verdicts "  ✗ f 13.sh") <(_verdicts)
  printf '%s\n' "$output" | grep -A1 -F "finding in 13" | grep -qF "✗ f 13.sh"
  local most; most="$(sort -n "$BATS_TEST_TMPDIR/running.log" | tail -1)"
  echo "most at once: $most"
  (( most > 1 && most <= 8 ))
}

@test "gate 6: a shellcheck that is killed fails the gate and says so" {
  local root bin
  _twenty_files 'case "$f" in *13.sh) kill -KILL $$ ;; esac'
  PATH="$bin:$PATH" _run_gate "$root" check_shellcheck
  [[ "$output" == *"FAIL=1"* ]]
  diff <(_expected_verdicts "  ✗ f 13.sh: shellcheck could not start or did not finish (exit status: 137)") <(_verdicts)
}

@test "gate 6: a shellcheck that cannot start fails every file and says so" {
  local root bin
  _twenty_files ''
  printf '#!/no/such/interpreter\n' > "$bin/shellcheck"
  PATH="$bin:$PATH" _run_gate "$root" check_shellcheck
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" != *"✓"* ]]
  [ "$(_verdicts | grep -cE '✗ f [0-9]{2}\.sh: shellcheck could not start or did not finish \(exit status: 12[67]\)$')" -eq 20 ]
}

@test "gate 6: a file whose lint gives no result fails the gate" {
  local root bin
  # Kills the process that would have recorded the status.
  _twenty_files 'case "$f" in *13.sh) kill -KILL "$PPID" ;; esac'
  PATH="$bin:$PATH" _run_gate "$root" check_shellcheck
  [[ "$output" == *"FAIL=1"* ]]
  diff <(_expected_verdicts "  ✗ f 13.sh: shellcheck could not start or did not finish (exit status: none)") <(_verdicts)
}

@test "gate 6: no temporary directory fails the gate" {
  local root bin
  _twenty_files ''
  PATH="$bin:$PATH" TMPDIR="$BATS_TEST_TMPDIR/absent" _run_gate "$root" check_shellcheck
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ no temporary directory for shellcheck's output, so nothing was linted"* ]]
}

@test "gate 6: a missing shellcheck fails the gate and says nothing was linted" {
  local root bin; root="$(_fixture_repo)"; bin="$(_path_without_linters)"
  echo 'echo ok' > "$root/good.sh"
  run env PATH="$bin" "$BASH" -c 'source "$1"; REPO_ROOT="$2"; check_shellcheck; echo "FAIL=$FAIL"' _ "$SCRIPT" "$root"
  echo "$output"
  [[ "$output" == *"✗ shellcheck is not installed, so no shell file was linted — install it"* ]]
  [[ "$output" == *"FAIL=1"* ]]
}

# The locked directories are empty, so rm -rf can remove them though nothing
# unlocks them; find fails on an empty one all the same.
@test "gate 6: a directory the listing cannot read fails the gate by name; one in a skipped directory does not" {
  [ "$(id -u)" -ne 0 ] || skip "root reads every directory"
  local root bin
  _twenty_files ''
  mkdir -p "$root/.worktrees/locked"; chmod 000 "$root/.worktrees/locked"
  PATH="$bin:$PATH" _run_gate "$root" check_shellcheck
  [[ "$output" == *"FAIL=0"* ]]
  mkdir "$root/locked"; chmod 000 "$root/locked"
  PATH="$bin:$PATH" _run_gate "$root" check_shellcheck
  [[ "$output" == *"✗ could not list every shell file in three tries, so some may not have been linted"* ]]
  [[ "$output" == *"$root/locked"*": Permission denied"* ]]
  [[ "$output" == *"FAIL=1"* ]]
  [ "$(_verdicts | grep -c '✓ f ')" -eq 20 ]   # what could be listed is still linted
}

@test "gate 6: a directory deleted, or a file renamed, while the listing runs does not fail it, and the renamed file is linted" {
  local root bin real; real="$(command -v find)"
  _twenty_files ''
  mkdir "$root/doomed"; echo 'echo ok' > "$root/doomed/z.sh"
  # The real find. The first call deletes doomed/ after reading its name and before
  # entering it; the second try's first call (the third) renames a file it has listed.
  cat > "$bin/find" <<EOF
#!/bin/bash
"$real" "\$1" '(' -name doomed -exec rm -r {} ';' -false ')' -o '(' "\${@:2}" ')'
rc=\$?; echo "\$rc" >> "$BATS_TEST_TMPDIR/find.log"
[ "\$(wc -l < "$BATS_TEST_TMPDIR/find.log")" -ne 3 ] || mv "$root/f 13.sh" "$root/f 99.sh"
exit "\$rc"
EOF
  chmod +x "$bin/find"
  PATH="$bin:$PATH" _run_gate "$root" check_shellcheck
  # Three tries of two calls: the deletion failed the first, the rename the second.
  [ "$(tr '\n' ' ' < "$BATS_TEST_TMPDIR/find.log")" = "1 0 0 0 0 0 " ]
  [[ "$output" == *"FAIL=0"* ]]
  [[ "$output" == *"✓ f 99.sh"* && "$output" != *"f 13.sh"* ]]
  [ "$(_verdicts | grep -c '✓ f ')" -eq 20 ]
}

@test "gate 6: the lint gives the same result from any starting directory" {
  command -v shellcheck >/dev/null 2>&1 || skip "shellcheck not installed"
  local root dir first=""; root="$(_fixture_repo)"
  mkdir -p "$root/lib" "$BATS_TEST_TMPDIR/away/lib"
  # Clean only when shellcheck follows lib/v.sh, a path from the repo root; the
  # last starting directory has a lib/v.sh of its own, which does not set it.
  printf '#!/bin/bash\nexport shared=1\n' > "$root/lib/v.sh"
  printf '#!/bin/bash\n# shellcheck source=lib/v.sh\nsource "$1"\necho "$shared"\n' > "$root/user.sh"
  printf '#!/bin/bash\n' > "$BATS_TEST_TMPDIR/away/lib/v.sh"
  for dir in "$root" "$root/lib" / "$BATS_TEST_TMPDIR/away"; do
    cd "$dir"
    _run_gate "$root" check_shellcheck
    [[ "$output" == *"✓ user.sh"* && "$output" == *"FAIL=0"* ]]
    [[ -n "$first" ]] || first="$output"
    [ "$output" = "$first" ]
  done
}

# Mode 444 as well as 000: names can be listed, but nothing in the directory reached.
@test "gates 1 and 4: a directory that cannot be read fails the gate by name, and the rest is checked" {
  [ "$(id -u)" -ne 0 ] || skip "root reads every directory"
  local root d mode; root="$(_fixture_repo)"
  mkdir -p "$root/skills/good" "$root/test/skills/ok/fixtures"
  printf -- '---\nname: good\ndescription: a good one\n---\n' > "$root/skills/good/SKILL.md"
  touch "$root/test/skills/ok/fixtures/a.md"
  echo 'EXPECTED_VERDICT["a.md"]="pass"' > "$root/test/skills/ok/expected-verdicts.bash"
  export HEALTH_CHECK_SKILLS_DIR="$root/skills"
  _run_gate "$root" check_skill_frontmatter
  [[ "$output" == *"FAIL=0"* ]]
  _run_gate "$root" check_fixture_verdicts
  [[ "$output" == *"FAIL=0"* ]]

  mkdir -p "$root/skills/locked" "$root/test/skills/locked" "$root/test/skills/shut/fixtures"
  touch "$root/test/skills/shut/expected-verdicts.bash"
  for mode in 000 444; do
    for d in skills/locked skills; do
      chmod "$mode" "$root/$d"
      _run_gate "$root" check_skill_frontmatter
      chmod 755 "$root/$d"
      [[ "$output" == *"✗ cannot read the directory $d, so what it holds may not have been checked"* && "$output" == *"FAIL=1"* ]]
      [[ "$d" == skills || "$output" == *"✓ good"* ]]
    done
    for d in test/skills/locked test/skills/shut/fixtures test/skills; do
      chmod "$mode" "$root/$d"
      _run_gate "$root" check_fixture_verdicts
      chmod 755 "$root/$d"
      [[ "$output" == *"✗ cannot read the directory $d, so what it holds may not have been checked"* && "$output" == *"FAIL=1"* ]]
      [[ "$d" == test/skills || "$output" == *"✓ ok: all fixtures have verdicts"* ]]
    done
  done
}

@test "gates 2, 4 and 8: finding nothing to check fails the gate" {
  local root; root="$(_fixture_repo)"
  echo 'no references' > "$root/AGENTS.md"
  _run_gate "$root" check_workflow_crossrefs
  [[ "$output" == *"✗ AGENTS.md: no workflow references found, so none were checked"* && "$output" == *"FAIL=1"* ]]
  _run_gate "$root" check_fixture_verdicts
  [[ "$output" == *"✗ No fixtures found under test/skills/, so none were checked"* && "$output" == *"FAIL=1"* ]]
  _run_gate "$root" check_hook_permissions
  [[ "$output" == *"✗ No hook scripts found in hooks/, so none were checked"* && "$output" == *"FAIL=1"* ]]
}

@test "gate 7: a workflow without value-justification warns (soft gate)" {
  local root; root="$(_fixture_repo)"
  printf '# no frontmatter\n' > "$root/workflows/bare.md"
  _run_gate "$root" check_workflow_value_justification
  [[ "$output" == *"FAIL=0"* ]]
  [[ "$output" == *"⚠ bare.md: missing or empty value-justification in frontmatter"* ]]
  [[ "$output" == *"✓ rpi.md: value-justification present"* ]]
  [[ "$output" == *"⚠ 2 workflow(s) checked — 1 missing value-justification"* ]]
}

@test "gate 8: a non-executable hook fails the gate" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/hooks"
  printf '#!/bin/bash\n' > "$root/hooks/inert.sh"; chmod 644 "$root/hooks/inert.sh"
  printf '#!/bin/bash\n' > "$root/hooks/live.sh";  chmod 755 "$root/hooks/live.sh"
  _run_gate "$root" check_hook_permissions
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ inert.sh is not executable"* ]]
  [[ "$output" == *"✓ live.sh is executable"* ]]
}

@test "gate 8b: unwired and target-missing hooks, and an empty deny list, warn (soft gate)" {
  command -v jq >/dev/null 2>&1 || skip "jq not installed"
  local root cfg; root="$(_fixture_repo)"; cfg="$BATS_TEST_TMPDIR/cfg"
  mkdir -p "$root/hooks" "$cfg/hooks"
  cat > "$root/hooks/wiring.json" <<'JSON'
{"hooks":{"PreToolUse":[{"hooks":[
  {"command":"bash {{CLAUDE_DIR}}/hooks/unwired.sh"},
  {"command":"bash {{CLAUDE_DIR}}/hooks/absent.sh"}]}]},
 "permissions":{"deny":["Edit(x)"]}}
JSON
  jq -n --arg c "bash $cfg/hooks/absent.sh" \
    '{hooks:{PreToolUse:[{hooks:[{command:$c}]}]}}' > "$cfg/settings.json"
  CLAUDE_CONFIG_DIR="$cfg" _run_gate "$root" check_hook_wiring
  [[ "$output" == *"FAIL=0"* ]]
  [[ "$output" == *"⚠ not wired: bash $cfg/hooks/unwired.sh"* ]]
  [[ "$output" == *"⚠ wired but target missing: $cfg/hooks/absent.sh"* ]]
  [[ "$output" == *"⚠ permissions.deny is empty"* ]]
  [[ "$output" != *"all targets present"* ]]
}

@test "gate 8b: a wiring file that cannot be read to its end is not a pass" {
  command -v jq >/dev/null 2>&1 || skip "jq not installed"
  local root cfg; root="$(_fixture_repo)"; cfg="$BATS_TEST_TMPDIR/cfg"
  mkdir -p "$root/hooks" "$cfg"
  echo '{}' > "$root/hooks/wiring.json"; echo '{}' > "$cfg/settings.json"
  CLAUDE_CONFIG_DIR="$cfg" _run_gate "$root" check_hook_wiring
  [[ "$output" == *"⚠ found no hook command in hooks/wiring.json, or could not read them all"* && "$output" != *"all targets present"* ]]
  # jq stops at the entry without hooks, after one command that is wired.
  echo '{"hooks":{"A":[{"hooks":[{"command":"bash /dev/null"}]},{},{"hooks":[{"command":"bash /x"}]}]}}' > "$root/hooks/wiring.json"
  echo '{"hooks":{"A":[{"hooks":[{"command":"bash /dev/null"}]}]}}' > "$cfg/settings.json"
  CLAUDE_CONFIG_DIR="$cfg" _run_gate "$root" check_hook_wiring
  [[ "$output" == *"⚠ found no hook command in hooks/wiring.json, or could not read them all"* && "$output" != *"all targets present"* ]]
}

@test "gate 12: a persona last sampled long ago is reported stale" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/skills/old-persona" "$root/skills/new-persona"
  printf -- '---\nname: old-persona\npersona-last-sampled: 2020-01-01\n---\n' \
    > "$root/skills/old-persona/SKILL.md"
  printf -- '---\nname: new-persona\npersona-last-sampled: %s\n---\n' "$(date +%F)" \
    > "$root/skills/new-persona/SKILL.md"
  HEALTH_CHECK_SKILLS_DIR="$root/skills" _run_gate "$root" check_persona_freshness
  [[ "$output" == *"⚠ old-persona: STALE — persona last sampled"* ]]
  [[ "$output" == *"✓ new-persona: fresh (0 days since"* ]]
  [[ "$output" == *"Persona freshness: 2 checked, 1 fresh, 1 stale, 0 invalid"* ]]
}

# _gate12_dst <now-epoch> <sampled-date> <midnight-gap-seconds> <days>: runs gate 12
# under US DST rules with "now" pinned. A POSIX TZ string needs no tzdata, so
# the zone cannot silently fall back to UTC. The shim answers a no-date call
# with the pinned epoch (an @ epoch is the same instant whatever -u or TZ say)
# and passes every -d/--date call to the real date, so it is as strict as date
# on those. The guard checks "now" really sits <gap> seconds after the sampled
# day's local midnight, i.e. that the zone and shim produce the DST day.
_gate12_dst() {
  local now="$1" sampled="$2" gap="$3" days="$4" root shim real
  local tz='EST5EDT,M3.2.0,M11.1.0'
  root="$(_fixture_repo)"; shim="$BATS_TEST_TMPDIR/bin"; real="$(command -v date)"
  mkdir -p "$shim" "$root/skills/dst-persona"
  cat > "$shim/date" <<'SHIM'
#!/usr/bin/env bash
for a in "$@"; do
  case "$a" in -d|-d*|--date|--date=*) exec "$REAL_DATE" "$@" ;; esac
done
exec "$REAL_DATE" -d "@$FAKE_NOW" "$@"
SHIM
  chmod +x "$shim/date"
  printf -- '---\nname: dst-persona\npersona-last-sampled: %s\n---\n' "$sampled" \
    > "$root/skills/dst-persona/SKILL.md"
  [ $(( now - $(TZ="$tz" "$real" -d "$sampled" +%s) )) -eq "$gap" ]
  PATH="$shim:$PATH" REAL_DATE="$real" FAKE_NOW="$now" TZ="$tz" \
    HEALTH_CHECK_SKILLS_DIR="$root/skills" _run_gate "$root" check_persona_freshness
  [[ "$output" == *"✓ dst-persona: fresh ($days days since $sampled)"* ]]
  [[ "$output" == *"Persona freshness: 1 checked, 1 fresh, 0 stale, 0 invalid"* ]]
}

@test "gate 12: a persona sampled today reads 0 days on a DST fall-back day" {
  # Now 2026-11-01 23:30 EST: 24.5 h after that day's 00:00 EDT.
  _gate12_dst 1793593800 2026-11-01 88200 0
}

@test "gate 12: a persona sampled yesterday reads 1 day after a DST spring-forward day" {
  # Now 2026-03-09 00:30 EDT: 23.5 h after 2026-03-08 00:00 EST.
  _gate12_dst 1773030600 2026-03-08 84600 1
}

@test "gate 13: AGENTS.md and GEMINI.md with different sections are flagged" {
  local root; root="$(_fixture_repo)"
  printf '## Skills\n## Only in agents\n' >> "$root/AGENTS.md"
  printf '## Skills\n' >> "$root/GEMINI.md"
  HEALTH_CHECK_SKILLS_DIR="$root/skills" _run_gate "$root" check_md_semantic_divergence
  [[ "$output" == *"⚠ AGENTS.md and GEMINI.md have diverging section structure"* ]]
  [[ "$output" != *"No semantic divergence detected"* ]]
}

@test "gate 13: a skill only the global file names is flagged; one only the siblings name is not" {
  local root f; root="$(_fixture_repo)"
  mkdir -p "$root/skills/only-global" "$root/skills/only-sibling"
  for f in only-global only-sibling; do
    printf -- '---\nname: %s\ndescription: x\n---\n' "$f" > "$root/skills/$f/SKILL.md"
  done
  printf 'Use `only-global`.\n' >> "$root/global-instructions/CLAUDE.md"
  printf 'Use `only-sibling`.\n' | tee -a "$root/AGENTS.md" >> "$root/GEMINI.md"
  HEALTH_CHECK_SKILLS_DIR="$root/skills" _run_gate "$root" check_md_semantic_divergence
  [[ "$output" == *"but not AGENTS.md: only-global"* ]] || { echo "$output"; return 1; }
  [[ "$output" == *"but not GEMINI.md: only-global"* ]] || { echo "$output"; return 1; }
  [[ "$output" != *"only-sibling"* ]] || { echo "$output"; return 1; }
}

@test "gate 14: a duplicated question id fails the gate" {
  # The gate runs the real scripts/questions.sh; QUESTIONS_LIVE/_ARCHIVE (its
  # own env overrides, honoured by check_questions_doc) point it at a fixture.
  local d="$BATS_TEST_TMPDIR/q" qs
  qs="$(dirname "$SCRIPT")/questions.sh"
  mkdir -p "$d"
  (cd "$d" && bash "$qs" init >/dev/null 2>&1)
  local s
  for s in one two; do
    printf '\n### Q-001 · %s\n**Needs:** agent · **Opened:** 2026-09-26 · **Status:** OPEN\n\nq?\n' \
      "$s" >> "$d/docs/working/questions.md"
  done
  run env QUESTIONS_LIVE="$d/docs/working/questions.md" \
          QUESTIONS_ARCHIVE="$d/docs/working/questions-archive.md" \
      bash -c 'source "$1"; check_questions_doc; echo "FAIL=$FAIL"' _ "$SCRIPT"
  echo "$output"
  [[ "$output" == *"FAIL=1"* ]]
  [[ "$output" == *"✗ duplicate id: Q-001"* ]]
  [[ "$output" == *"✗ questions doc: structure or index problems"* ]]
}

@test "gate 5: report suites the runner gated out are warned about with their count, never passed" {
  local stub="$BATS_TEST_TMPDIR/run-tests-nr.sh"
  cat > "$stub" <<'STUB'
#!/usr/bin/env bash
[ "$1" = --fast ] && echo 47 > "$RUN_TESTS_NOT_RUN_FILE"
exit 0
STUB
  chmod +x "$stub"
  run env -u HEALTH_CHECK_SKIP_BATS -u HEALTH_CHECK_JOBS HEALTH_CHECK_RUN_TESTS="$stub" \
    bash -c 'source "$1"; check_bats; echo "FAIL=$FAIL"' _ "$SCRIPT"
  echo "$output"
  [[ "$output" == *"FAIL=0"* ]]
  [[ "$output" == *"⚠ 47 report-dependent BATS suite(s) NOT RUN"* ]]
  [[ "$output" == *"Fast BATS suites passed (excluding 47 report-dependent suite(s) not run)"* ]]
}

@test "gate 11: thoughts docs are checked in all three field spellings; field-less notes are not" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/docs/thoughts" "$root/src"
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
  git -C "$root" init -q
  git -C "$root" config user.email t@example.com
  git -C "$root" config user.name t
  echo a > "$root/src/a.sh"; echo b > "$root/src/b.sh"
  git -C "$root" add -A
  GIT_COMMITTER_DATE=2020-01-01T00:00:00 git -C "$root" commit -qm init --date=2020-01-01T00:00:00
  printf 'Last verified: 2021-01-01 (with a note)\nRelevant paths: src/a.sh · src/b.sh (the helper)\n' > "$root/docs/thoughts/plain.md"
  printf '`Last verified`: 2021-01-01\n`Relevant paths`: `src/b.sh`\n' > "$root/docs/thoughts/ticked.md"
  printf '**Last verified:** 2021-01-01\n**Relevant paths:** src/a.sh\n' > "$root/docs/thoughts/bold.md"
  printf '# a note with no freshness fields\n' > "$root/docs/thoughts/untracked.md"
  echo a2 >> "$root/src/a.sh"
  git -C "$root" add -A
  GIT_COMMITTER_DATE=2022-01-01T00:00:00 git -C "$root" commit -qm touch-a --date=2022-01-01T00:00:00
  _run_gate "$root" check_doc_freshness
  [[ "$output" == *"FAIL=0"* ]]
  [[ "$output" == *"docs/thoughts/plain.md: STALE — 1 commit(s)"* ]]
  [[ "$output" == *"docs/thoughts/bold.md: STALE — 1 commit(s)"* ]]
  # Positive control: b.sh has not changed since 2021.
  [[ "$output" == *"docs/thoughts/ticked.md: fresh"* ]]
  [[ "$output" != *"untracked.md"* ]]
  [[ "$output" == *"Freshness: 3 checked, 1 fresh, 2 stale, 0 missing fields"* ]]
}

# FAIL= is printed after the check, so seeing it shows that the run went on.
@test "gate 11: a doc without a date, without paths or without either is warned about, and the run goes on" {
  local root doc; root="$(_fixture_repo)"
  mkdir -p "$root/docs/spikes"
  printf 'Relevant paths: src/a.sh\n' > "$root/docs/spikes/no-date.md"
  printf 'Last verified: 2021-01-01\n' > "$root/docs/spikes/no-paths.md"
  printf '# neither\n' > "$root/docs/spikes/neither.md"
  printf 'Last verified: someday\nRelevant paths: src/a.sh\n' > "$root/docs/spikes/bad-date.md"
  _run_gate "$root" check_doc_freshness
  for doc in no-date no-paths neither; do
    [[ "$output" == *"⚠ docs/spikes/$doc.md: missing freshness fields (Last verified / Relevant paths)"* ]]
  done
  [[ "$output" == *"⚠ docs/spikes/bad-date.md: 'Last verified' is not a valid date: someday"* ]]
  [[ "$output" == *"Freshness: 0 checked, 0 fresh, 0 stale, 4 missing fields"* ]]
  [[ "$output" == *"FAIL=0"* ]]
}

@test "gate 11: dir/ and globs are followed; a path git does not know and a date that is no real day are warned about" {
  local root doc; root="$(_fixture_repo)"
  mkdir -p "$root/docs/spikes" "$root/src/sub"
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_{AUTHOR,COMMITTER}_{NAME,EMAIL}=t
  git -C "$root" init -q
  echo a > "$root/src/a.sh"; echo b > "$root/src/sub/b.sh"; echo g > "$root/gone.sh"
  git -C "$root" add -A
  GIT_COMMITTER_DATE=2020-01-01T00:00:00 git -C "$root" commit -qm init
  git -C "$root" rm -q gone.sh
  GIT_COMMITTER_DATE=2020-06-01T00:00:00 git -C "$root" commit -qm gone
  echo a2 >> "$root/src/a.sh"
  GIT_COMMITTER_DATE=2022-01-01T00:00:00 git -C "$root" commit -qam touch-a
  _doc() { printf '**Last verified:** %s\n**Relevant paths:** %s\n' "$2" "$3" > "$root/docs/spikes/$1.md"; }
  _doc dir 2021-01-01 'src/'
  _doc glob 2021-01-01 '`src/*.sh`'
  _doc star 2021-01-01 '**/a.s?'
  _doc quiet 2021-01-01 'src/sub/, src/s*/b.sh, gone.sh (e.g. was/here.sh)'
  _doc typo 2021-01-01 'src/sub/, scr/'
  _doc noglob 2021-01-01 'src/*.py, src/a.sh'
  _doc noday 2021-02-30 'src/a.sh'
  _run_gate "$root" check_doc_freshness
  for doc in dir glob star noglob; do
    [[ "$output" == *"⚠ docs/spikes/$doc.md: STALE — 1 commit(s)"* ]]
  done
  # A deleted path was tracked once, and what is in parentheses is commentary.
  [[ "$output" == *"✓ docs/spikes/quiet.md: fresh"* && "$output" != *"quiet.md: lists"* ]]
  [[ "$output" == *"⚠ docs/spikes/typo.md: lists scr/, which matches nothing in git's index or this branch's history"* ]]
  [[ "$output" != *"typo.md: fresh"* ]]
  [[ "$output" == *"⚠ docs/spikes/noglob.md: lists src/*.py, which matches nothing"* ]]
  [[ "$output" == *"⚠ docs/spikes/noday.md: 'Last verified' is not a valid date: 2021-02-30"* ]]
  [[ "$output" == *"Freshness: 5 checked, 1 fresh, 4 stale, 2 missing fields"* && "$output" == *"FAIL=0"* ]]
}

# A frontmatter without a key, a file without references and a verdicts file without
# an entry each once ended the whole run at a grep that found nothing.
@test "gate 1: a frontmatter with no key at all fails the gate, and the run goes on" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/skills/keyless"
  printf -- '---\njust words\n---\n' > "$root/skills/keyless/SKILL.md"
  HEALTH_CHECK_SKILLS_DIR="$root/skills" _run_gate "$root" check_skill_frontmatter
  [[ "$output" == *"✗ keyless: missing 'name' field"* ]]
  [[ "$output" == *"✓ 1 skill(s) checked"* && "$output" == *"FAIL=1"* ]]
}

@test "gate 3: a file with no references beside ones that have some fails the gate, and the run goes on" {
  local root; root="$(_fixture_repo)"
  echo 'no references' > "$root/AGENTS.md"
  _run_gate "$root" check_md_consistency
  [[ "$output" == *"✗ In global-instructions/CLAUDE.md but not AGENTS.md: rpi.md"* && "$output" == *"FAIL=1"* ]]
  # The other way round: the first file, which the others are compared with, has none.
  printf 'Use **rpi.md**.\n' > "$root/AGENTS.md"
  echo 'no references' > "$root/global-instructions/CLAUDE.md"
  _run_gate "$root" check_md_consistency
  [[ "$output" == *"✗ In GEMINI.md but not global-instructions/CLAUDE.md: rpi.md"* && "$output" == *"FAIL=1"* ]]
}

@test "gate 1: a skill directory without a SKILL.md is named" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/skills/good" "$root/skills/empty" "$root/skills/dangling"
  printf -- '---\nname: good\ndescription: a good one\n---\n' > "$root/skills/good/SKILL.md"
  ln -s nowhere "$root/skills/dangling/SKILL.md"
  HEALTH_CHECK_SKILLS_DIR="$root/skills" _run_gate "$root" check_skill_frontmatter
  [[ "$output" == *"⚠ empty: no SKILL.md in this directory"* && "$output" == *"⚠ dangling: no SKILL.md in this directory"* ]]
  [[ "$output" != *"good: no SKILL.md"* && "$output" != *"skills: no SKILL.md"* && "$output" == *"FAIL=0"* ]]

  # No directory at all: the flat layout.
  rm -r "$root/skills"/*
  printf -- '---\nname: flat\ndescription: a flat one\n---\n' > "$root/skills/flat.md"
  HEALTH_CHECK_SKILLS_DIR="$root/skills" _run_gate "$root" check_skill_frontmatter
  [[ "$output" == *"✓ flat"* && "$output" != *"no SKILL.md"* && "$output" == *"FAIL=0"* ]]
}

@test "gate 4: a verdicts file with no fixtures/ beside it fails the gate" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/test/skills/orphan"
  echo 'EXPECTED_VERDICT["gone.md"]="pass"' > "$root/test/skills/orphan/expected-verdicts.bash"
  _run_gate "$root" check_fixture_verdicts
  [[ "$output" == *"✗ orphan: has expected-verdicts.bash but no fixtures/"* && "$output" == *"FAIL=1"* ]]
}

@test "gate 4: a verdicts file with no entry fails the gate, and the run goes on" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/test/skills/foo/fixtures"
  echo '# no entries' > "$root/test/skills/foo/expected-verdicts.bash"
  _run_gate "$root" check_fixture_verdicts
  [[ "$output" == *'✗ foo: no EXPECTED_VERDICT["<fixture>"] entry found in expected-verdicts.bash'* ]]
  [[ "$output" != *"✓ foo"* && "$output" == *"FAIL=1"* ]]
}

@test "gates 1, 4 and 11: a grep or sort that fails partway is not a match that found nothing" {
  local root real; root="$(_fixture_repo)"; real="$(command -v grep)"
  mkdir -p "$root/test/skills/foo/fixtures" "$root/skills/s" "$root/docs/spikes" "$root/sort" "$root/grep"
  touch "$root/test/skills/foo/fixtures/a.md"
  printf 'EXPECTED_VERDICT["%s"]="x"\n' a.md gone.md > "$root/test/skills/foo/expected-verdicts.bash"
  printf '#!/bin/sh\nhead -n 1\nexit 2\n' > "$root/sort/sort"
  # Only the calls with -o (the lists) fail, after one line.
  cat > "$root/grep/grep" <<EOF
#!/bin/bash
[[ "\$1" == -o* ]] || exec "$real" "\$@"
"$real" "\$@" | head -n 1; exit 2
EOF
  chmod +x "$root/sort/sort" "$root/grep/grep"
  local tool
  for tool in sort grep; do
    PATH="$root/$tool:$PATH" _run_gate "$root" check_fixture_verdicts
    [[ "$output" == *"✗ foo: could not read every entry in expected-verdicts.bash"* ]]
    [[ "$output" != *"✓ foo"* && "$output" == *"FAIL=1"* ]]
  done

  # Checks 1 and 11 end the run there, and the EXIT trap names them.
  printf -- '---\nname: s\ndescription: a skill\nwhen: now\nbogus: x\n---\n' > "$root/skills/s/SKILL.md"
  PATH="$root/grep:$PATH" HEALTH_CHECK_SKILLS_DIR="$root/skills" _run_gate "$root" check_skill_frontmatter
  [[ "$output" != *"✓"* && "$output" != *"FAIL=0"* ]]
  printf 'Last verified: 2021-01-01\nRelevant paths: src/a.sh, src/b.sh\n' > "$root/docs/spikes/s.md"
  PATH="$root/grep:$PATH" _run_gate "$root" check_doc_freshness
  [[ "$output" != *"✓"* && "$output" != *"FAIL=0"* ]]
}

@test "gate 11: what it cannot read or compare is warned about, never fresh" {
  local root; root="$(_fixture_repo)"
  mkdir -p "$root/docs/spikes" "$root/docs/thoughts" "$root/bin"
  printf 'Last verified: 2021-01-01\nRelevant paths: src/a.sh\n' > "$root/docs/spikes/s.md"
  printf '#!/bin/sh\nexit 128\n' > "$root/bin/git"; chmod +x "$root/bin/git"
  PATH="$root/bin:$PATH" _run_gate "$root" check_doc_freshness
  [[ "$output" == *"⚠ docs/spikes/s.md: git log failed for its tracked paths"* ]]
  [[ "$output" == *"Freshness: 0 checked, 0 fresh"* && "$output" == *"FAIL=0"* ]]

  [ "$(id -u)" -ne 0 ] || return 0   # root reads everything
  cp "$root/docs/spikes/s.md" "$root/docs/thoughts/t.md"
  chmod 000 "$root/docs/spikes/s.md" "$root/docs/thoughts/t.md"
  _run_gate "$root" check_doc_freshness
  [[ "$output" == *"⚠ docs/spikes/s.md: cannot be read"* && "$output" == *"⚠ docs/thoughts/t.md: cannot be read"* ]]
  [[ "$output" == *"Freshness: 0 checked"* && "$output" == *"FAIL=0"* ]]
  rm -r "$root/docs/thoughts"
  local d
  for d in docs/spikes docs; do
    chmod 000 "$root/$d"
    _run_gate "$root" check_doc_freshness
    chmod 755 "$root/$d"
    [[ "$output" == *"✗ cannot read the directory $d,"* && "$output" == *"FAIL=1"* && "$output" != *"nothing to check"* ]]
  done
}

@test "a run killed outright is reported by the process that holds its lock" {
  local root="$BATS_TEST_TMPDIR/killed"
  mkdir -p "$root/scripts"
  GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git -C "$root" init -q
  echo 'kill -9 $$' > "$root/scripts/health-check.sh"
  run env -u HEALTH_CHECK_LOCK_HELD bash -c 'source "$1"; REPO_ROOT="$2"; take_lock' _ "$SCRIPT" "$root"
  echo "$output"
  [ "$status" -eq 137 ]
  [[ "$output" == *"The health check, or a command in it, was killed (exit status 137): some checks may not have run"* ]]
}

@test "a run that stops partway names the check it stopped in; one that ends normally does not" {
  run bash -c 'source "$1"; export HEALTH_CHECK_LOCK_HELD=1
    check_skill_frontmatter() { section "First thing"; false; }
    main' _ "$SCRIPT"
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *'✗ The run stopped early, in "First thing": the rest of that check and every later one did not run'* ]]
  [[ "$output" != *"checks passed"* && "$output" != *"checks failed"* ]]
  [[ "$HC_OUTPUT" == *"All checks passed."* && "$HC_OUTPUT" != *"stopped early"* ]]
}
