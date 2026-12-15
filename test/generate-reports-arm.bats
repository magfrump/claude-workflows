#!/usr/bin/env bats
# @category fast
# Tests the REPORT_ARM switch of test/skills/generate-reports.bash: the default
# skill arm keeps its system prompt, fixture_base and file names; the
# no-workflow baseline arm drops both the skill's system prompt and the files
# fixture_base copies, keeps every other flag, and writes beside the skill
# arm's files without touching them; any other arm is refused before a run.
# Runs in a copy of the repo layout under a temp dir, against a claude stub
# that parses the argv the generator passes for this suite's runner and
# refuses anything else, so no report is written into
# test/skills/*/output/.

REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"

setup() {
  TEST_TMPDIR=$(mktemp -d)
  mkdir -p "$TEST_TMPDIR/test/skills" "$TEST_TMPDIR/bin"
  cp "$REPO_ROOT/test/skills/generate-reports.bash" "$REPO_ROOT/test/skills/runner-contract.bash" \
    "$REPO_ROOT/test/skills/transcript.jq" "$TEST_TMPDIR/test/skills/"
  GEN="$TEST_TMPDIR/test/skills/generate-reports.bash"
  unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM
  cd "$TEST_TMPDIR" || return 1
  CALLS="$TEST_TMPDIR/calls"
  mkdir -p "$CALLS"

  # A strict stub: every flag the generator passes for this suite's runner
  # (no web grant, no deny-record flags), with its arity; any other flag, a missing value, a repeated --system-prompt-file, --bare
  # (which drops subscription auth) or a stray positional argument exits 2.
  # That is stricter than the real CLI (2.1.347 exits 1 on an unknown flag and
  # accepts --bare and a positional prompt), as a stub must be. It records each flag, the files in its
  # working directory and its stdin, then prints a stream-json run when asked
  # for one.
  cat > "$TEST_TMPDIR/bin/claude" <<'EOF'
#!/usr/bin/env bash
calls="$STUB_CALLS"
n=$(ls "$calls" | wc -l)
rec="$calls/$n"
: > "$rec"
stream="" sysprompt=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    -p|--strict-mcp-config|--restricted|--safe-mode|--verbose)
      printf 'FLAG: %s\n' "$1" >> "$rec"; shift ;;
    --system-prompt-file)
      [ "$#" -ge 2 ] && [ -f "$2" ] || { echo "error: $1 needs a readable file" >&2; exit 2; }
      sysprompt=$((sysprompt + 1))
      [ "$sysprompt" -eq 1 ] || { echo "error: $1 given twice" >&2; exit 2; }
      printf 'SYSPROMPT: %s\n' "$2" >> "$rec"; shift 2 ;;
    --output-format)
      [ "$#" -ge 2 ] && [ -n "$2" ] || { echo "error: $1 needs a value" >&2; exit 2; }
      [ "$2" = stream-json ] && stream=1
      printf 'FLAG: %s %s\n' "$1" "$2" >> "$rec"; shift 2 ;;
    --model)
      [ "$#" -ge 2 ] && [ -n "$2" ] || { echo "error: $1 needs a value" >&2; exit 2; }
      printf 'FLAG: %s %s\n' "$1" "$2" >> "$rec"; shift 2 ;;
    --tools)
      [ "$#" -ge 2 ] || { echo "error: --tools needs a value" >&2; exit 2; }
      printf 'TOOLS: %s\n' "$2" >> "$rec"; shift 2 ;;
    --bare) echo "error: --bare drops subscription auth" >&2; exit 2 ;;
    -*) echo "error: unknown option '$1'" >&2; exit 2 ;;
    *) echo "error: unexpected argument '$1'" >&2; exit 2 ;;
  esac
done
printf 'FILES: %s\n' "$(find . -path ./.git -prune -o -type f -print | LC_ALL=C sort | tr '\n' ' ')" >> "$rec"
{ echo 'STDIN:'; cat; } >> "$rec"
if [ -n "$stream" ]; then
  echo '{"type":"system","subtype":"init","tools":["Read","Grep","Glob"]}'
  echo '{"type":"result","subtype":"success","is_error":false,"result":"# Report"}'
else
  printf '# Report\n'
fi
EOF
  chmod +x "$TEST_TMPDIR/bin/claude"
  export STUB_CALLS="$CALLS"
  PATH="$TEST_TMPDIR/bin:$PATH"

  # A tree-mode skill shaped like the divergent-design runner: fixture_base
  # copies a workflow file in, the fixture is a REQUEST.md, transcripts kept.
  mkdir -p "$TEST_TMPDIR/skills/demo" "$TEST_TMPDIR/workflows" \
    "$TEST_TMPDIR/test/skills/demo/fixtures/tc-1-thing"
  echo "# demo skill: read workflows/demo.md" > "$TEST_TMPDIR/skills/demo/SKILL.md"
  echo "# THE WORKFLOW" > "$TEST_TMPDIR/workflows/demo.md"
  echo "Pick a queue." > "$TEST_TMPDIR/test/skills/demo/fixtures/tc-1-thing/REQUEST.md"
  cat > "$TEST_TMPDIR/test/skills/demo/runner.bash" <<'EOF'
FIXTURE_TOOLS="Read,Grep,Glob"
FIXTURE_MODE="tree"
FIXTURE_TRANSCRIPT=1
fixture_base() {
  mkdir -p "$1/workflows"
  cp "$REPO_ROOT/workflows/demo.md" "$1/workflows/"
}
fixture_prompt() { printf 'Handle the request below:'; }
EOF
  OUT="$TEST_TMPDIR/test/skills/demo/output"
}

teardown() {
  rm -rf "$TEST_TMPDIR"
}

# call_lines <n> — the recorded call n without its stdin, for argv checks.
call_lines() {
  sed '/^STDIN:$/,$d' "$CALLS/$1"
}

@test "the default arm is the skill arm: system prompt, fixture_base, unsuffixed files" {
  run bash "$GEN" demo
  echo "$output"
  [ "$status" -eq 0 ]
  call_lines 0 | grep -qx "SYSPROMPT: $TEST_TMPDIR/test/skills/../../skills/demo/SKILL.md"
  call_lines 0 | grep -qx 'FILES: ./workflows/demo.md '
  [ -s "$OUT/tc-1-thing.report.md" ]
  [ -f "$OUT/tc-1-thing.stamp" ]
  [ -f "$OUT/tc-1-thing.transcript.jsonl" ]
  # A bare "! cmd" is exempt from errexit, so negations use run.
  run grep -q '^arm ' "$OUT/tc-1-thing.stamp"
  [ "$status" -eq 1 ]
  # An explicit REPORT_ARM=skill is the same run.
  REPORT_ARM=skill run bash "$GEN" demo
  [ "$status" -eq 0 ]
  diff <(call_lines 0) <(call_lines 1)
}

@test "no-workflow: no system prompt file and no fixture_base files reach the model" {
  REPORT_ARM=no-workflow run bash "$GEN" demo
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *"(arm: no-workflow)"* ]]
  [[ "$output" == *"No eval suite grades the no-workflow arm"* ]]
  call_lines 0 | grep -qx 'FILES: '
  run grep -q '^SYSPROMPT:' "$CALLS/0"
  [ "$status" -eq 1 ]
  run grep -q 'THE WORKFLOW' "$CALLS/0"
  [ "$status" -eq 1 ]
}

@test "no-workflow keeps every other flag and the same prompt as the skill arm" {
  run bash "$GEN" demo
  [ "$status" -eq 0 ]
  REPORT_ARM=no-workflow run bash "$GEN" demo
  [ "$status" -eq 0 ]
  # The two calls differ only in the skill arm's system prompt and the files
  # fixture_base copied in.
  diff <(call_lines 0 | grep -v -e '^SYSPROMPT: ' -e '^FILES: ') \
    <(call_lines 1 | grep -v -e '^FILES: ')
  diff <(sed -n '/^STDIN:$/,$p' "$CALLS/0") <(sed -n '/^STDIN:$/,$p' "$CALLS/1")
  for f in -p --strict-mcp-config --restricted --safe-mode; do
    grep -qx -- "FLAG: $f" "$CALLS/1" || { echo "missing $f"; return 1; }
  done
  grep -qx 'TOOLS: Read,Grep,Glob' "$CALLS/1"
  grep -q 'Pick a queue.' "$CALLS/1"
}

@test "no-workflow writes suffixed files and leaves the skill arm's files alone" {
  run bash "$GEN" demo
  [ "$status" -eq 0 ]
  local f before
  before="$(for f in "$OUT"/tc-1-thing.{report.md,stamp,transcript.jsonl}; do sha256sum "$f"; done)"
  REPORT_ARM=no-workflow run bash "$GEN" demo
  [ "$status" -eq 0 ]
  [ "$before" = "$(for f in "$OUT"/tc-1-thing.{report.md,stamp,transcript.jsonl}; do sha256sum "$f"; done)" ]
  [ -s "$OUT/tc-1-thing.no-workflow.report.md" ]
  [ -s "$OUT/tc-1-thing.no-workflow.transcript.jsonl" ]
  [ ! -e "$OUT/tc-1-thing.no-workflow.failed" ]
  [ "$(tail -n 1 "$OUT/tc-1-thing.no-workflow.stamp")" = "arm no-workflow" ]
  # Apart from that line, the stamp is the skill arm's.
  diff "$OUT/tc-1-thing.stamp" <(sed '$d' "$OUT/tc-1-thing.no-workflow.stamp")
}

@test "a failed no-workflow run leaves its own .failed marker, not the skill arm's" {
  cat > "$TEST_TMPDIR/bin/claude" <<'EOF'
#!/usr/bin/env bash
cat > /dev/null
exit 1
EOF
  chmod +x "$TEST_TMPDIR/bin/claude"
  REPORT_ARM=no-workflow run bash "$GEN" demo
  [ "$status" -eq 0 ]
  grep -q 'claude exited 1' "$OUT/tc-1-thing.no-workflow.failed"
  [ ! -e "$OUT/tc-1-thing.failed" ]
  [ ! -e "$OUT/tc-1-thing.no-workflow.stamp" ]
}

@test "an unknown REPORT_ARM is refused before any run, naming the value" {
  local arm
  for arm in baseline "no-workflow " Skill; do
    rm -rf "${CALLS:?}"/*
    REPORT_ARM="$arm" run bash "$GEN" demo
    [ "$status" -eq 1 ] || { echo "accepted '$arm': $output"; return 1; }
    [[ "$output" == *"REPORT_ARM must be skill or no-workflow, got $(printf '%q' "$arm")"* ]] \
      || { echo "value not named for '$arm': $output"; return 1; }
    [ -z "$(ls "$CALLS")" ]
    [ ! -d "$OUT" ] || [ -z "$(ls "$OUT")" ]
  done
}

@test "a fixture named with the reserved .no-workflow suffix is refused before any run" {
  mv "$TEST_TMPDIR/test/skills/demo/fixtures/tc-1-thing" \
    "$TEST_TMPDIR/test/skills/demo/fixtures/tc-1-thing.no-workflow"
  local arm
  for arm in skill no-workflow; do
    REPORT_ARM="$arm" run bash "$GEN" demo
    [ "$status" -eq 1 ] || { echo "$arm accepted it: $output"; return 1; }
    [[ "$output" == *"reserved arm suffix .no-workflow (it would share the no-workflow arm's file names): tc-1-thing.no-workflow"* ]]
    [ -z "$(ls "$CALLS")" ]
  done
}

@test "skill_has_reports counts skill-arm reports, never no-workflow ones" {
  source "$TEST_TMPDIR/test/skills/runner-contract.bash"
  local sk="$TEST_TMPDIR/test/skills"
  REPORT_ARM=no-workflow run bash "$GEN" demo
  [ "$status" -eq 0 ]
  [ -s "$OUT/tc-1-thing.no-workflow.report.md" ]
  if skill_has_reports "$sk" demo; then echo "counted a no-workflow report"; return 1; fi
  run bash "$GEN" demo
  [ "$status" -eq 0 ]
  skill_has_reports "$sk" demo
}
