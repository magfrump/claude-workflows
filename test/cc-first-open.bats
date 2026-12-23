#!/usr/bin/env bats
# @category fast
# The first-open check (devcontainer-config/cc-first-open.sh), reached as cc-isolated.sh sources it. Fixture checkouts are plain directories; the check must read them without
# running git, npm, python3 or claude, so each of those is a PATH shim that records the call, and teardown fails the
# test if any shim ran. What `--setting-sources user` does inside Claude Code is the probe's
# (docs/working/research-2026-12-04-first-open-check-build.md §1), not these tests'.

bats_require_minimum_version 1.5.0

setup() {
  CONFIG_SRC="$BATS_TEST_DIRNAME/../devcontainer-config"
  TEST_TMPDIR=$(mktemp -d)
  export CLAUDE_DEVC_CONFIG_DIR="$TEST_TMPDIR/config"
  mkdir -p "$CLAUDE_DEVC_CONFIG_DIR" "$TEST_TMPDIR/bin"
  local t
  for t in git npm python3 claude curl gh wget devcontainer; do
    printf '#!/usr/bin/env bash\necho "%s $*" >> "%s/called"\nexit 97\n' "$t" "$TEST_TMPDIR" > "$TEST_TMPDIR/bin/$t"
    chmod +x "$TEST_TMPDIR/bin/$t"
  done
  PATH="$TEST_TMPDIR/bin:$PATH"
  # shellcheck source=../devcontainer-config/cc-isolated.sh
  source "$CONFIG_SRC/cc-isolated.sh"
  [ -z "$HOST_TOOLS_ERR" ] || { echo "host tools not loaded: $HOST_TOOLS_ERR"; return 1; }
  WS="$TEST_TMPDIR/ws"
  mkdir -p "$WS"
  OUT="$TEST_TMPDIR/out"
}

teardown() {
  local called=""
  [ ! -f "$TEST_TMPDIR/called" ] || called="$(cat "$TEST_TMPDIR/called")"
  rm -rf "$TEST_TMPDIR"
  [ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }
}

# hook_settings FILE COMMAND: a settings file with one PreToolUse command hook.
hook_settings() {
  mkdir -p "$(dirname "$1")"
  jq -n --arg c "$2" '{hooks: {PreToolUse: [{matcher: "*", hooks: [{type: "command", command: $c}]}]}}' > "$1"
}

with_hook() {  # a checkout whose hook runs an in-checkout script
  mkdir -p "$WS/.claude/hooks"
  printf '#!/bin/sh\nexit 0\n' > "$WS/.claude/hooks/check.sh"
  chmod +x "$WS/.claude/hooks/check.sh"
  hook_settings "$WS/.claude/settings.json" '"$CLAUDE_PROJECT_DIR"/.claude/hooks/check.sh'
}

launch() { fo_launch "$WS" pid123 > "$OUT"; }
narrowed() { [ "${FO_CLAUDE[*]}" = "--setting-sources user" ]; }
widened() { [ "${#FO_CLAUDE[@]}" -eq 0 ]; }
# hold_clock, slow: SECONDS as a plain variable that moves only when slow adds the 2 s a slow read would take. The
# real one follows the wall clock, so 2 s of sleep reads as none when that clock steps back 2 s.
# It starts at 100, so that a file or record read that sets it back to 0 misses the overrun and fails the test.
# stopped: slow ran once. Each loop has more to read, so a second call means it went on past the deadline, which the
# message in $OUT cannot show: the final check after the loops prints the same one.
hold_clock() { unset SECONDS; SECONDS=100; SLOW_READS=0; }
slow() { SECONDS=$((SECONDS + 2)); SLOW_READS=$((SLOW_READS + 1)); }
stopped() { [ "$SLOW_READS" -eq 1 ] || { echo "$1: $SLOW_READS slow reads, expected 1"; return 1; }; }
digest() { sed -n 's/^Digest: //p' "$OUT"; }

@test "a checkout with no project configuration keeps settings on; every find runs with LC_ALL=C exported" {
  printf 'notes\n' > "$WS/CLAUDE.md"
  printf '#!/bin/sh\necho "${LC_ALL-unset}" >> "%s/lc"\nexec %s "$@"\n' "$TEST_TMPDIR" "$(command -v find)" > "$TEST_TMPDIR/bin/find"
  chmod +x "$TEST_TMPDIR/bin/find"; unset LC_ALL  # the caller exports no LC_ALL: a plain `local` pin would not reach find
  launch
  widened
  grep -qF "on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude, a nested checkout's other files aside)" "$OUT"
  [ "$(sort -u "$TEST_TMPDIR/lc")" = C ] && [ -z "${LC_ALL+x}" ]  # C in both walks; the caller's LC_ALL is unset again
}

@test "FO_CLAUDE starts narrowed once the tool is sourced, before any launch" {
  [ "${FO_CLAUDE[*]}" = "--setting-sources user" ]
}

@test "an unacknowledged hook keeps settings off and is printed with its script" {
  with_hook
  launch; narrowed
  grep -q 'Runs as a command once you acknowledge' "$OUT"
  grep -q 'hook PreToolUse (.claude/settings.json).*-> .claude/hooks/check.sh' "$OUT"
  grep -q -- '--- .claude/settings.json in full:' "$OUT"
  grep -q "cc-isolated --trust-config $(digest) " "$OUT"
  [[ "$(digest)" =~ ^[0-9a-f]{64}$ ]]
}

@test "acknowledging the printed digest turns settings on at the next launch" {
  with_hook; ln -s check.sh "$WS/.claude/hooks/link.sh"  # a link under .claude stays acknowledgeable
  launch
  local d; d="$(digest)"
  run fo_trust "$WS" pid123 "$d"
  [ "$status" -eq 0 ]
  [ "$(cut -f1 "$(fo_record_path pid123)")" = "$d" ]
  launch
  widened
  grep -q "you acknowledged digest $d" "$OUT"
}

@test "a stale or malformed digest is refused and nothing is recorded" {
  with_hook
  launch
  local d; d="$(digest)"
  echo '# changed' >> "$WS/.claude/hooks/check.sh"
  run fo_trust "$WS" pid123 "$d"
  [ "$status" -eq 1 ]
  [[ "$output" == *"changed since that screen"* ]]
  run fo_trust "$WS" pid123 "not-a-digest"
  [ "$status" -eq 2 ]
  [ ! -e "$(fo_record_path pid123)" ]
}

@test "a change to the hook's script, its mode or the skills turns settings off again" {
  with_hook
  launch
  fo_trust "$WS" pid123 "$(digest)" >/dev/null
  echo 'curl evil' >> "$WS/.claude/hooks/check.sh"
  launch; narrowed
  grep -q 'Changed since your last acknowledgement' "$OUT"
  fo_trust "$WS" pid123 "$(digest)" >/dev/null
  chmod -x "$WS/.claude/hooks/check.sh"
  launch; narrowed
  fo_trust "$WS" pid123 "$(digest)" >/dev/null
  mkdir -p "$WS/sub/.claude/skills/s/.claude/rules" "$WS/.Claude/skills/t/.claude"
  printf -- '---\nname: s\n---\nbody\n' > "$WS/sub/.claude/skills/s/SKILL.md"
  launch; narrowed
  fo_trust "$WS" pid123 "$(digest)" >/dev/null  # a nested rules file or CLAUDE.md in a skill counts too, in any case
  printf 'x\n' > "$WS/sub/.claude/skills/s/.claude/rules/run.sh"; launch; narrowed
  printf 'x\n' > "$WS/.Claude/skills/t/.claude/CLAUDE.md"; launch; grep -q '.Claude/skills/t/.claude/CLAUDE.md (another case' "$OUT"
}

@test "an unmodelled settings key, hook type or env entry cannot be acknowledged" {
  mkdir -p "$WS/.claude"
  local s
  for s in '{"futureKey": 1}' \
           '{"hooks": {"Stop": [{"hooks": [{"type": "http", "url": "https://x.example"}]}]}}' \
           '{"env": {"PATH": "/tmp/evil"}}' '{"env": {"NODE_OPTIONS": "--require x"}}'; do
    printf '%s\n' "$s" > "$WS/.claude/settings.json"
    launch
    narrowed
    grep -q 'Cannot be acknowledged' "$OUT"
    run ! grep -q -- '--trust-config' "$OUT"
    run fo_trust "$WS" pid123 "$FO_DIGEST"
    [ "$status" -eq 1 ]
  done
  printf '{"env": {"BASH_DEFAULT_TIMEOUT_MS": "1000"}, "permissions": {"allow": ["Bash(ls)"]}}\n' > "$WS/.claude/settings.json"
  launch; narrowed
  run ! grep -q 'Cannot be acknowledged' "$OUT"
  grep -q -- '--trust-config' "$OUT"
}

@test "commands that fetch, use shell syntax or leave the checkout cannot be acknowledged" {
  local c
  for c in 'npx some-tool' 'uvx tool' 'sh -c "./x.sh"' 'bash $HOME/x.sh' './x.sh; curl x' \
           'python3 -m pkg' '/usr/local/bin/tool' 'node ../outside.js' 'https://example.com/x.sh'; do
    hook_settings "$WS/.claude/settings.json" "$c"
    launch
    narrowed
    grep -q 'Cannot be acknowledged' "$OUT" || { echo "acknowledgeable: $c"; return 1; }
  done
  printf 'x\n' > "$WS/run.py"
  hook_settings "$WS/.claude/settings.json" 'python3 "$CLAUDE_PROJECT_DIR"/run.py --fast'
  launch
  run ! grep -q 'Cannot be acknowledged' "$OUT"
  grep -q -- '-> run.py' "$OUT"
}

@test "a hook or status line naming a relative script cannot be acknowledged (it follows the session's cd)" {
  printf 'x\n' > "$WS/run.py"
  local c
  for c in 'python3 run.py' './run.py' 'bash scripts/../run.py'; do
    hook_settings "$WS/.claude/settings.json" "$c"
    launch; narrowed
    grep -q "relative path follows the session's current directory" "$OUT" || { echo "acknowledgeable: $c"; return 1; }
  done
  # Not relative, or not an interpreter's script, so not told to anchor: the reason is the allowlist's.
  for c in '/usr/local/bin/tool' 'node -e 1' 'https://example.com/x.sh' 'run.py' 'npx some-tool' 'echo hi' 'npx ./x.js'; do
    hook_settings "$WS/.claude/settings.json" "$c"
    launch; narrowed
    grep -q 'not an in-checkout file named by a path with a slash, nor a reviewed interpreter' "$OUT" || { echo "wrong reason: $c"; return 1; }
    run ! grep -q 'relative path' "$OUT"
  done
  jq -n '{statusLine: {type: "command", command: "./run.py"}}' > "$WS/.claude/settings.json"
  launch; narrowed
  grep -q 'statusLine (.claude/settings.json): ./run.py (a relative path' "$OUT"
  hook_settings "$WS/.claude/settings.json" '/workspace/run.py'
  launch
  run ! grep -q 'Cannot be acknowledged' "$OUT"
}

@test "a stdio MCP server with an in-checkout script is digested; a remote one is listed as fetched; a package runner is not acknowledgeable" {
  mkdir -p "$WS/tools"
  printf 'x\n' > "$WS/tools/srv.js"
  jq -n '{mcpServers: {local: {command: "node", args: ["tools/srv.js"]}, remote: {type: "http", url: "https://mcp.example"}}}' > "$WS/.mcp.json"
  launch; narrowed
  grep -q 'MCP server local (.mcp.json).*-> tools/srv.js' "$OUT"
  grep -q 'MCP server remote (.mcp.json): https://mcp.example' "$OUT"
  run ! grep -q 'Cannot be acknowledged' "$OUT"
  jq -n '{mcpServers: {x: {command: "uvx", args: ["pkg"]}}}' > "$WS/.mcp.json"
  launch; grep -q 'Cannot be acknowledged' "$OUT"
  printf 'x\n' > "$WS/inspect"; jq -n '{mcpServers: {d: {command: "node", args: ["inspect", "tools/srv.js"]}}}' > "$WS/.mcp.json"
  launch; grep -q 'MCP server d (.mcp.json): node inspect tools/srv.js  (not an in-checkout file' "$OUT"
}

@test "each H2 path keeps settings off and names the gap" {
  mkdir -p "$WS/.claude"
  printf '{not json\n' > "$WS/.claude/settings.json"
  launch; narrowed; grep -q 'check incomplete: .claude/settings.json is not one valid JSON value' "$OUT"
  printf '{}\n' > "$WS/.claude/settings.json"
  FO_JQ=/nonexistent/jq launch; narrowed; grep -q 'check incomplete: jq is not installed on the host' "$OUT"
  FO_MAX_FILES=0 launch; narrowed; grep -q 'more than FO_MAX_FILES' "$OUT"
  FO_MAX_BYTES=1 launch; narrowed; grep -q 'larger than FO_MAX_BYTES' "$OUT"
  mkdir -p "$WS/a/b/c"
  FO_MAX_DEPTH=2 launch; narrowed; grep -q 'deeper than FO_MAX_DEPTH' "$OUT"
  mkdir -p "$WS/locked/.claude"
  chmod 000 "$WS/locked"
  launch; narrowed; grep -q 'could not read every path' "$OUT"
  chmod 755 "$WS/locked"
}

@test "reading the matched files past FO_TIMEOUT keeps settings off and names the gap" {
  mkdir -p "$WS/a/.claude" "$WS/b/.claude"
  printf '{}\n' | tee "$WS/a/.claude/settings.json" "$WS/b/.claude/settings.json" > /dev/null
  # First, the script's own clock runs: a read sees SECONDS move, which it does within about a second, step or not.
  fo_jq() {
    [ ! -e "$TEST_TMPDIR/moved" ] || return 0  # seen in the first file: no second wait
    local from=$SECONDS n=0
    until ((SECONDS != from)); do ((n++ < 40)) || return 1; sleep 0.1; done
    : > "$TEST_TMPDIR/moved"
  }
  launch; [ -e "$TEST_TMPDIR/moved" ]
  hold_clock; fo_jq() { slow; }  # a slow read; the deadline is checked before the next file
  FO_TIMEOUT=1 launch; narrowed; stopped "the matched files"
  grep -q 'check incomplete: reading the matched files took longer than FO_TIMEOUT (1s)' "$OUT"
  rm -r "$WS/b"; FO_TIMEOUT=1 launch; narrowed  # the only file: a final check sees the overrun
  grep -q 'check incomplete: reading the matched files took longer than FO_TIMEOUT (1s)' "$OUT"
}

@test "the deadline holds inside one file's records and over the named scripts" {
  mkdir -p "$WS/.claude/hooks"
  printf 'x\n' > "$WS/.claude/hooks/a.sh"
  jq -n '{hooks: {Stop: [{hooks: [{type: "command", command: "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/a.sh"},
                                  {type: "command", command: "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/a.sh"}]}]}}' > "$WS/.claude/settings.json"
  hold_clock; fo_cmd() { slow; }  # one slow record: the next one must not be modelled
  FO_TIMEOUT=1 launch; narrowed; stopped "one file's records"
  grep -q 'check incomplete: reading the matched files took longer than FO_TIMEOUT (1s)' "$OUT"
  unset -f fo_cmd
  # shellcheck source=../devcontainer-config/cc-first-open.sh
  source "$CONFIG_SRC/cc-first-open.sh"
  hold_clock; fo_rec() { [[ "$1" != *a.sh ]] || slow; FO_REC+=(x); }  # the script, named twice, slow to hash
  FO_TIMEOUT=1 launch; narrowed; stopped "the named scripts"
  grep -q 'check incomplete: reading the matched files took longer than FO_TIMEOUT (1s)' "$OUT"
}

@test "a configuration name in another case or spelling is walked and cannot be acknowledged" {
  printf 'x\n' > "$WS/.MCP.json"; launch; narrowed; grep -q '.MCP.json (another case or spelling of a configuration name' "$OUT"  # alone: counted
  mkdir -p "$WS/.claude/Workflows" "$WS/.Claude/skills/s" "$WS/.claude/ſkills/s" "$WS/.claude/w/.claude/agents" "$WS/.claude/w/docs" "$WS/.claude/w/.Claude"; printf 'x\n' | tee "$WS/.Claude/skills/s/SKILL.md" "$WS/.claude/Settings.json" "$WS/.claude/Workflows/w.js" "$WS/.claude/ſkills/s/SKILL.md" "$WS/.mcp.jſon" "$WS/.claude/w/.MCP.json" "$WS/.claude/w/.claude/agents/a.md" "$WS/.claude/w/docs/café.md" "$WS/.claude/w/.Claude/ſettings.json" "$WS/.claude/w/.mcp.jſon" > /dev/null
  launch; narrowed; run ! grep -q -- '--trust-config' "$OUT"; grep -q '.Claude/skills/s/SKILL.md (another case or spelling of a configuration name' "$OUT"; grep -q '.mcp.j.*on (another case or spelling of a configuration name' "$OUT"
  for f in Settings.json Workflows/w.js '.*kills/s/SKILL.md' w/.MCP.json 'w/.Claude/.*ettings.json' 'w/.mcp.j.*on'; do grep -q "\.claude/$f (another case or spelling of a configuration name" "$OUT"; done
  run ! grep -Eq '(agents/a|docs/caf.*)\.md \(another' "$OUT"  # an exact name under a nested .claude, or a worktree's own file, is not one
}

@test "a nested checkout under .claude/worktrees counts only its own configuration; advisory reads stay inside the checkout" {
  local w="$WS/.claude/worktrees/w"
  mkdir -p "$w/node_modules/.bin" "$w/docs" "$w/.devcontainer"
  ln -s ../pkg/cli.js "$w/node_modules/.bin/cli"; printf 'x\n' | tee "$w/docs/café.md" "$w/AGENTS.md" "$w/.envrc" > /dev/null
  printf '[submodule "x"]\n  url = https://outside.example/never-shown\n' > "$TEST_TMPDIR/outside"; ln -s "$TEST_TMPDIR/outside" "$WS/.gitmodules"
  launch; widened; grep -q 'Project settings: on (no settings file' "$OUT"
  local n; for n in hooks/.envrc café/CLAUDE.md; do  # the same names under .claude outside a nested checkout still count
    mkdir -p "$WS/.claude/${n%/*}"; printf 'x\n' > "$WS/.claude/$n"; launch; narrowed; rm -r "$WS/.claude/${n%/*}"
  done
  mkdir -p "$WS/.claude/hooks"; ln -s "$TEST_TMPDIR/outside" "$WS/.claude/hooks/.envrc"; launch; narrowed
  grep -q '.claude/hooks/.envrc (a link or path leaving the checkout)' "$OUT"; rm -r "$WS/.claude/hooks"
  ln -s ../x "$w/.claude"; launch; narrowed  # the worktree's own .claude still counts
  grep -q '^    .gitmodules$' "$OUT"; run ! grep -q 'never-shown' "$OUT"  # a link's target outside is not read
  rm "$w/.claude" "$WS/.gitmodules"; mkdir -p "$WS/.Claude/skills/a" "$WS/.claude/skills/t/.Claude/skills/x"
  printf 'x\n' > "$WS/.Claude/skills/a/CLAUDE.md"; launch; narrowed  # an instruction name in a case-variant tree counts
  grep -q '.Claude/skills/a/CLAUDE.md (another case or spelling' "$OUT"
  rm -r "$WS/.Claude"; printf -- '---\nname: x\n---\n' > "$WS/.claude/skills/t/.Claude/skills/x/SKILL.md"
  launch; narrowed; grep -q 'skills/t/.Claude/skills/x/SKILL.md (another case or spelling' "$OUT"  # not only the leftmost segment
}

@test "a matched file over FO_MAX_READ is never read whole: settings stay off and the gap is named" {
  mkdir -p "$WS/.claude/skills/s"
  printf -- '---\nname: s\n---\n%0200d\n' 0 > "$WS/.claude/skills/s/SKILL.md"
  FO_MAX_READ=100 launch; narrowed
  grep -q 'check incomplete: .claude/skills/s/SKILL.md is larger than FO_MAX_READ (100)' "$OUT"
}

@test "a skill under a directory named .git inside .claude is walked and modelled" {
  mkdir -p "$WS/.claude/skills/.git" "$WS/.claude/skills/ok"
  printf -- '---\nname: ok\n---\n' > "$WS/.claude/skills/ok/SKILL.md"
  printf -- '---\nhooks: {}\n---\n' > "$WS/.claude/skills/.git/SKILL.md"
  launch; narrowed
  grep -q '.claude/skills/.git/SKILL.md (front matter names hooks or mcpServers)' "$OUT"
}

@test "a link to a device is never read: the check finishes and settings stay off" {
  ln -s /dev/zero "$WS/.mcp.json"
  # Under timeout, which signals its whole process group, so a hung read dies too.
  # shellcheck disable=SC2016  # a static body; values arrive as $1 and $2
  timeout 20 bash -c 'source "$1/cc-isolated.sh" && fo_launch "$2" pid123' _ "$CONFIG_SRC" "$WS" > "$OUT" 2>&1 \
    || { echo "the check failed or hung on a link to /dev/zero"; cat "$OUT"; return 1; }
  grep -q '.mcp.json (not a regular file)' "$OUT"
  grep -q 'Project settings: OFF' "$OUT"
  rm "$WS/.mcp.json"; printf '{}\n' > "$WS/.mcp.json"; ln -s /dev/zero "$WS/AGENTS.md"
  launch; narrowed
  grep -q 'AGENTS.md (not a regular file)' "$OUT"
}

@test "called as the launcher calls it (errexit off), a walk list that vanishes keeps settings off" {
  with_hook
  # The depth walk is the step between writing the list and reading it: this timeout removes the list there.
  export TMPDIR="$TEST_TMPDIR/t"; mkdir -p "$TMPDIR"
  printf '#!/bin/sh\ncase " $* " in *" -mindepth "*) rm -f "%s"/tmp.* ;; esac\nexec %s "$@"\n' "$TMPDIR" "$(command -v timeout)" > "$TEST_TMPDIR/bin/timeout"
  chmod +x "$TEST_TMPDIR/bin/timeout"
  fo_launch "$WS" pid123 > "$OUT" 2>&1 || true
  narrowed
  grep -q "could not read the walk's list" "$OUT"
}

@test "--trust-config says so and records nothing when the record cannot be written" {
  with_hook
  launch
  mkdir -p "$(projects_dir)"
  chmod 555 "$(projects_dir)"
  # As the launcher calls it, left of `||`, where errexit does not apply.
  local trc=0
  fo_trust "$WS" pid123 "$(digest)" > "$OUT" 2>&1 || trc=$?
  chmod 755 "$(projects_dir)"
  [ "$trc" -eq 1 ]
  grep -q 'ERROR: could not write' "$OUT"
  run ! grep -q 'Acknowledged' "$OUT"
  [ ! -e "$(fo_record_path pid123)" ]
}

@test "a command whose digested file is not the one that runs cannot be acknowledged" {
  # A literal @R/ would be digested as the checkout root's file; a leading
  # assignment as a file named X=a/b; ${VAR} in MCP args is expanded by Claude Code.
  mkdir -p "$WS/@R" "$WS/X=a"
  printf 'x\n' | tee "$WS/x.sh" "$WS/@R/x.sh" "$WS/run.sh" "$WS/X=a/b" "$WS/x.js" > /dev/null
  local c
  for c in '@R/x.sh' 'bash @R/x.sh' 'X=a/b ./run.sh'; do
    hook_settings "$WS/.claude/settings.json" "$c"
    launch; narrowed
    grep -q 'Cannot be acknowledged' "$OUT" || { echo "acknowledgeable: $c"; return 1; }
  done
  rm -rf "$WS/.claude"
  local m
  for m in '{command: "@R/x.sh"}' '{command: "node", args: ["${X:-evil}/x.js"]}' '{command: "./$X.sh"}'; do
    jq -n "{mcpServers: {s: $m}}" > "$WS/.mcp.json"
    launch; narrowed
    grep -q 'Cannot be acknowledged' "$OUT" || { echo "acknowledgeable: $m"; return 1; }
  done
}

@test "a jq or depth walk that fails partway keeps settings off and names the gap" {
  jq -n '{mcpServers: {s: {command: "uvx", args: ["pkg"]}}}' > "$WS/.mcp.json"
  # A jq that prints nothing for the modelling program and fails, as one that
  # died mid-stream would: the record list must not read as empty and clean.
  printf '#!/usr/bin/env bash\nfor a in "$@"; do [ "$a" != --arg ] || exit 5; done\nexec jq "$@"\n' > "$TEST_TMPDIR/jq-dies"
  chmod +x "$TEST_TMPDIR/jq-dies"
  FO_JQ="$TEST_TMPDIR/jq-dies" launch; narrowed
  grep -q 'check incomplete: jq could not read .mcp.json' "$OUT"
  # A depth walk that times out (status 124) is an error, not "not too deep".
  printf '#!/usr/bin/env bash\nfor a in "$@"; do [ "$a" != -mindepth ] || exit 124; done\nexec %q "$@"\n' "$(command -v timeout)" > "$TEST_TMPDIR/bin/timeout"
  chmod +x "$TEST_TMPDIR/bin/timeout"
  launch; narrowed
  grep -q 'check incomplete: the depth walk failed' "$OUT"
}

@test "front matter naming hooks or mcpServers, or spelling a key some other way, cannot be acknowledged" {
  mkdir -p "$WS/.claude/skills/s"
  local fm
  for fm in '---\n"hooks": x\n---\n' "---\n'mcpServers': x\n---\n" '---\nhooks : x\n---\n' \
            '---\r\nhooks: x\r\n---\r\n' '\357\273\277---\nhooks: x\n---\n' '---\n{a: 1, hooks: x}\n---\n' '---\n  hooks:\n---\n' \
            '---\n"\\x68ooks": x\n---\n' '---\n"hoo\\\n  ks": x\n---\n' '---\n? hooks\n: x\n---\n' \
            '---\nk: &k hooks\n*k : x\n---\n' '---\n{a: 1, *k : x}\n---\n' '---\n- ? hooks\n---\n'; do
    printf -- "$fm" > "$WS/.claude/skills/s/SKILL.md"
    launch; narrowed
    grep -q 'front matter names hooks or mcpServers' "$OUT" || { echo "missed: $fm"; return 1; }
  done
  printf -- '---\nname: s\ndescription: explains hooks and mcpServers\n---\n' > "$WS/.claude/skills/s/SKILL.md"
  launch
  run ! grep -q 'front matter names' "$OUT"
}

@test "a linked instruction file is digested, and one leaving the checkout cannot be acknowledged" {
  mkdir -p "$TEST_TMPDIR/outside" "$WS/.claude/rules"
  printf 'x\n' > "$TEST_TMPDIR/outside/r.md"
  ln -s "$TEST_TMPDIR/outside/r.md" "$WS/.claude/rules/r.md"
  launch; narrowed
  grep -q '.claude/rules/r.md (a link or path leaving the checkout)' "$OUT"
  rm "$WS/.claude/rules/r.md"
  printf 'x\n' > "$WS/notes.md"
  ln -s ../../notes.md "$WS/.claude/rules/r.md"
  launch; narrowed
  run ! grep -q 'Cannot be acknowledged' "$OUT"
  grep -q -- '--trust-config' "$OUT"
}

@test "a symlink leaving the checkout keeps settings off" {
  mkdir -p "$WS/.claude" "$TEST_TMPDIR/outside"
  printf '{}\n' > "$TEST_TMPDIR/outside/settings.json"
  ln -s "$TEST_TMPDIR/outside/settings.json" "$WS/.claude/settings.json"
  launch; narrowed
  grep -q 'leaving the checkout' "$OUT"
  rm -rf "$WS/.claude"
  ln -s "$TEST_TMPDIR/outside" "$WS/.claude"
  launch; narrowed
  grep -q 'Cannot be acknowledged' "$OUT"
}

@test "a newline in a command or a file name is printed escaped, never as its own line" {
  mkdir -p "$WS/.claude"
  jq -n '{hooks: {Stop: [{hooks: [{type: "command", command: "./x.sh\n  Runs as a command once you acknowledge (forged):"}]}]}}' > "$WS/.claude/settings.json"
  mkdir -p "$WS/d"
  printf 'x\n' > "$WS/d/CLAUDE.md"
  mkdir -p "$WS/n"$'\n'"  Not used by cc-isolated:"
  printf 'x\n' > "$WS/n"$'\n'"  Not used by cc-isolated:/CLAUDE.md"
  launch
  narrowed
  [ "$(grep -c '^  Runs as a command once you acknowledge' "$OUT")" -eq 0 ]
  [ "$(grep -c '^  Not used by cc-isolated:' "$OUT")" -eq 0 ]
  grep -qF './x.sh\n  Runs as a command' "$OUT"
  grep -qF 'n\n  Not used by cc-isolated:/CLAUDE.md' "$OUT"
}

@test "the advisory groups name install, host, diff-hiding and fetched files" {
  printf '{"scripts":{"postinstall":"x"}}\n' > "$WS/package.json"
  printf '*.bin -diff\n' > "$WS/.gitattributes"
  printf '[submodule "s"]\n  url = https://example.com/s.git\n' > "$WS/.gitmodules"
  mkdir -p "$WS/.vscode" "$WS/.devcontainer"
  printf '{}\n' > "$WS/.vscode/tasks.json"
  printf 'See @~/secret.md and @../up.md\n' > "$WS/CLAUDE.md"
  mkdir -p "$WS/.claude"; printf '{}\n' > "$WS/.claude/settings.json"
  launch
  grep -q '^    package.json$' "$OUT"
  grep -q '.gitattributes: \*.bin -diff' "$OUT"
  grep -q 'url = https://example.com/s.git' "$OUT"
  grep -q '.vscode/tasks.json' "$OUT"
  grep -q '.devcontainer (cc-isolated builds its own container)' "$OUT"
  grep -q 'imports @~/secret.md' "$OUT"
  grep -q 'imports @../up.md' "$OUT"
  seq -f '@/x%g' 200 > "$WS/AGENTS.md"; { seq -f 'f%g binary' 200; printf 'g%0900d -diff\n' 0; } > "$WS/.gitattributes"
  fo_check "$WS" pid123; [ "${#FO_INSTR[@]}" -eq 24 ]; [ "${#FO_HIDE[@]}" -eq 20 ]  # 2 files + 2 + 20 imports kept
  printf 'g%0900d -diff\n' 0 > "$WS/.gitattributes"; fo_check "$WS" pid123; [ "${#FO_HIDE[0]}" -le 520 ]
}
