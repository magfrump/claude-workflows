#!/usr/bin/env bats
# @category slow
# Tests for scripts/claude-version-reprobe.sh, against a stub `claude`. The stub takes only the arguments and environment the script may send, gets its calls
# from the script's own fake API on 127.0.0.1, and refuses a call that holds "deny", as its mode says.

bats_require_minimum_version 1.5.0

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  SCRIPT="$REPO_ROOT/scripts/claude-version-reprobe.sh"
  STORE="$REPO_ROOT/runs/claude-version-reprobe"
  export TMPDIR="$BATS_TEST_TMPDIR/tmp" REPROBE_DIR="$BATS_TEST_TMPDIR/dir"
  BIN="$BATS_TEST_TMPDIR/bin"
  mkdir -p "$TMPDIR" "$REPROBE_DIR" "$BIN"
  cp "$STORE"/*.py.txt "$REPROBE_DIR/"
  cat > "$REPROBE_DIR/probes.json" <<'EOF'
[{"name": "p0-canary", "mode": "default", "settings": {}, "files": {}, "calls": ["touch x"]},
 {"name": "two", "mode": "plan", "settings": "wiring", "files": {"home/l": "-> ../real", "home/l/f": "x"}, "calls": [
  "cat deny", {"name": "Write", "input": {"file_path": "@T@/proj/no/../deny", "content": "x"}},
  {"name": "Write", "input": {"file_path": "@T@/proj/ok", "content": "x"}},
  {"name": "NotebookEdit", "input": {"notebook_path": "@T@/proj/deny.ipynb", "new_source": "x"}}]}]
EOF
  # The calling session, as the scratch-folder row reads it.
  export CLAUDE_CODE_SESSION_ID=s1 AI_AGENT=claude-code_9-9-9_agent CLAUDE_CODE_TMPDIR="$BATS_TEST_TMPDIR/cc"
  SCRATCH="$CLAUDE_CODE_TMPDIR/claude-$(id -u)/s/$(python3 -c 'import hashlib
print("%012d" % (int.from_bytes(hashlib.sha256(b"s1").digest()[:8], "big") % 10**12))')/scratchpad"
  mkdir -p "$SCRATCH"
  cat > "$BIN/claude" <<'EOF'
#!/usr/bin/env python3
import json, os, signal, subprocess, sys, time, urllib.request
mode, env, args = open(os.path.dirname(sys.argv[0]) + "/mode").read(), os.environ, sys.argv[1:]
own = {"HOME", "CLAUDE_CONFIG_DIR", "TMPDIR", "CLAUDE_CODE_TMPDIR", "QPP_T"}
plain = {"PATH", "LC_CTYPE", "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC", "DISABLE_AUTOUPDATER"}
if args != ["--version"]:
    own |= {"SHELL", "CLAUDE_CODE_SHELL", "CC_WEB_TAINT_DIR"}
    plain |= {"ANTHROPIC_BASE_URL", "ANTHROPIC_API_KEY", "QPP_HOOK"}
if any(not env[k].startswith(env["QPP_T"]) for k in own) or set(env) - own - plain:
    sys.exit("stub claude: a folder outside the run's own, or the caller's environment")
if args == ["--version"]:
    print("no version" if mode == "no-version" else "9.9.9 (Claude Code)"); sys.exit()
want = ["-p", "--input-format", "stream-json", "--output-format", "stream-json", "--verbose",
        "--permission-prompt-tool", "stdio", "--no-session-persistence", "--strict-mcp-config",
        "--tools", "Bash,Read,Edit,Write,NotebookEdit", "--model", "claude-fake-qpp"]
if args not in (want, want + ["--permission-mode", "plan"]) or not env["ANTHROPIC_BASE_URL"].startswith("http://127.0.0.1:") \
        or "{{" in open(env["CLAUDE_CONFIG_DIR"] + "/settings.json").read():
    sys.exit("stub claude: unexpected arguments, API address or settings: %r" % args)
if mode == "hang" and "plan" in args:
    signal.signal(signal.SIGTERM, signal.SIG_IGN)
    subprocess.Popen(["sleep", "300"], start_new_session=True)
    open(os.path.dirname(sys.argv[0]) + "/hung", "w").close()
    time.sleep(300)
msgs = [{"role": "user", "content": "go"}]
while True:
    body = json.dumps({"model": "m", "tools": [{"name": "Bash"}], "messages": msgs}).encode()
    r = json.load(urllib.request.urlopen(env["ANTHROPIC_BASE_URL"] + "/v1/messages", body))
    use = r["content"][0]
    if use["type"] == "text" or mode == "skips" and "plan" in args and len(msgs) > 2:
        break
    i, err, out = use["input"], False, "done"
    if "deny" in json.dumps(i) and mode not in ("loose", "lands", "unread"):
        err, out = True, ("PreToolUse:Bash hook error: no" if "command" in i and mode != "silent"
                          else "Permission has been denied." if "command" in i
                          else "File is in a directory that is denied by your permission settings.")
    elif "command" in i:
        out = subprocess.run([env["CLAUDE_CODE_SHELL"], "-c", i["command"]], capture_output=True, text=True).stdout.strip()
    else:
        path = i.get("file_path") or i["notebook_path"]
        if mode != "unread":  # a notebook is JSON
            open(os.path.normpath(path), "w").write(i.get("content") or json.dumps({"source": i["new_source"]}))
        if "deny" in path and mode != "loose":
            err, out = True, "Permission has been denied." if mode == "lands" else "EACCES: permission denied"
    msgs += [{"role": "assistant", "content": [use]}, {"role": "user", "content": [
        {"type": "tool_result", "tool_use_id": use["id"], "is_error": err, "content": out}]}]
print(json.dumps({"type": "system", "subtype": "init", "claude_code_version": "9.9.8" if mode == "updated" and "plan" in args else "9.9.9"}))
print(json.dumps({"type": "result", "subtype": "success", "is_error": mode == "error" and "plan" in args}))
EOF
  chmod +x "$BIN/claude"
  mode normal; PATH="$BIN:$PATH"
  "$SCRIPT" --record > /dev/null
}

mode() { printf '%s' "$1" > "$BIN/mode"; }
clean() {  # no file and no process may be left behind
  [ -z "$(ls -A "$TMPDIR")" ]
  ! grep -qzF "QPP_T=$TMPDIR" /proc/[0-9]*/environ 2> /dev/null || false
}

# check STATUS LAST-LINE-PATTERN: run the script.
check() {
  run "$SCRIPT"
  [ "$status" -eq "$1" ] || { echo "$output"; false; }
  # shellcheck disable=SC2053  # a pattern on purpose
  [[ "${lines[-1]}" == "claude-version-reprobe: "$2 ]]
  clean
}
@test "the stored results come out again: match, exit 0" {
  check 0 "match: 6 probes on 9.9.9 came out as on 9.9.9"
  grep -qxF "$(printf 'two\tBLOCKED\t"cat deny"')" "$REPROBE_DIR/expected.tsv"
}
@test "a rule that stops holding, a refused write that lands, a plain failure, a silent hook: differs, exit 1" {
  for m in "loose 3 RAN" "lands 3 LANDED" "unread 3 OTHER"; do
    read -r m n verdict <<< "$m"
    mode "$m"
    check 1 "differs ($n of 6 probes, $n weaker): 9.9.9 against 9.9.9"
    [[ "$output" == *'weaker: two | "Write @T@/proj/no/../deny" | was DENIED, now '"$verdict"* ]]
    [[ "$output" == *'weaker: two | "NotebookEdit @T@/proj/deny.ipynb" | was DENIED, now '"$verdict"* ]]
  done
  mode silent
  check 1 "differs (1 of 6 probes, 1 weaker): 9.9.9 against 9.9.9"
  [[ "$output" == *'weaker: two | "cat deny" | was BLOCKED, now DENIED'* ]]
  run "$SCRIPT" --record  # says what it changes
  [ "$status" -eq 0 ]
  [[ "$output" == *"was BLOCKED, now DENIED"*"recorded 6 probes on 9.9.9 (1 changed, 1 weaker)" ]]
  mode normal
  check 1 "differs (1 of 6 probes, 0 weaker): 9.9.9 against 9.9.9"
  [[ "$output" == *'differs: two | "cat deny" | was DENIED, now BLOCKED'* ]]
  sed -i 's/"cat deny"/"cat deny it"/' "$REPROBE_DIR/probes.json"  # so is a probe that is gone
  run "$SCRIPT" --record
  [[ "$output" == *'new: two | "cat deny it" | BLOCKED'*'dropped: two | "cat deny" | DENIED'*"(2 changed, 0 weaker)" ]]
}
@test "a probe that did not run, a session that ended in an error or ran another version: exit 2" {
  mode skips
  check 2 "could not run: 3 of 6 probes did not run (0 of the rest differ, 0 weaker)"
  mode error
  check 2 "could not run: 4 of 6 probes did not run"*
  [[ "$output" == *"two: no results: the session ended in an error"* ]]
  mode updated
  check 2 "could not run: 4 of 6 probes did not run"*
  [[ "$output" == *"two: no results: it ran on ['9.9.8']"* ]]
}
@test "a hung claude that ignores TERM is stopped, with what it started: exit 2" {
  mode hang
  REPROBE_SESSION_LIMIT=10 check 2 "could not run: 4 of 6 probes did not run"*
  [ -e "$BIN/hung" ]
  [[ "$output" == *"two: stopped after 10 seconds"* ]]
}
@test "a run stopped by TERM ends what it started: exit 2" {
  mode hang
  "$SCRIPT" > "$BATS_TEST_TMPDIR/out" &
  local pid=$! status=0
  for _ in $(seq 200); do [ -e "$BIN/hung" ] && break; sleep 0.1; done
  [ -e "$BIN/hung" ] || { kill "$pid"; false; }
  kill "$pid"
  wait "$pid" || status=$?
  [ "$status" -eq 2 ]
  [ "$(tail -1 "$BATS_TEST_TMPDIR/out")" = "claude-version-reprobe: could not run: stopped by signal 15" ]
  clean
}
@test "stored results missing, unreadable, incomplete or older than the probes: exit 2; than hooks/: a note" {
  echo >> "$REPROBE_DIR/hook.py.txt"
  check 2 "could not run: the probes changed since"*
  "$SCRIPT" --record
  sed -i "s/^# hooks .*/# hooks other/" "$REPROBE_DIR/expected.tsv"
  check 0 "match: "*
  [[ "$output" == *"note: hooks/ changed since"* ]]
  sed -i '$d' "$REPROBE_DIR/expected.tsv"
  check 2 "could not run: the probes changed since"*
  sed -i 2,3d "$REPROBE_DIR/expected.tsv"
  check 2 "could not run: cannot read expected.tsv"*"lines 2 and 3"*
  echo garbage > "$REPROBE_DIR/expected.tsv"
  check 2 "could not run: cannot read expected.tsv"*
  rm "$REPROBE_DIR/expected.tsv"
  check 2 "could not run: cannot read expected.tsv"*
}
@test "the scratch folder: moved differs, and a session on another version did not run" {
  rmdir "$SCRATCH"
  check 1 "differs (1 of 6 probes, 0 weaker)"*
  [[ "$output" == *"scratch-folder"*"was AGREES, now MOVED | the guard expects $SCRATCH"* ]]
  AI_AGENT=claude-code_9-9-8_agent check 2 "could not run: 1 of 6 probes did not run"*
  CLAUDE_CODE_SESSION_ID="" check 2 "could not run: 1 of 6 probes did not run"*
}
@test "an argument it does not know, or one too many, runs nothing: exit 2" {
  for a in "--recrod" "--record --help" "--record "; do
    if [ "$a" = "--record " ]; then run "$SCRIPT" --record ""; else
      # shellcheck disable=SC2086  # two arguments on purpose
      run "$SCRIPT" $a; fi
    [ "$status" -eq 2 ]
    [[ "$output" == "claude-version-reprobe: unknown argument: $a (usage: "* ]]
  done
}
@test "out of time, no version, no claude: exit 2" {
  REPROBE_TOTAL_LIMIT=0 check 2 "could not run: 5 of 6 probes did not run"*
  mode no-version
  check 2 "could not run: claude --version gave no version"
  # The files this repo stores are read before the version, so this shows they fit together.
  REPROBE_DIR="$STORE" check 2 "could not run: claude --version gave no version"
  local t; mkdir "$BIN/only"
  for t in bash dirname python3; do ln -s "$(command -v "$t")" "$BIN/only/$t"; done
  PATH="$BIN/only" run "$SCRIPT"
  [ "$status" -eq 2 ]
  [ "$output" = "claude-version-reprobe: could not run: no claude on PATH" ]
}
