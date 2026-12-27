#!/usr/bin/env bats
# @category fast
# Tests for scripts/cc-mod-check.sh, and static checks of the Dockerfile steps that run it.
#
# `claude` is a stub on a PATH that holds nothing else but the tools the script and the
# stub use. The stub finds the planted mods where the real program looks for them, takes
# only the arguments the script may pass, and writes verdict lines copied from a real debug log
# (Claude Code 2.1.354 and 2.1.356 write the same ones; the runs are described in
# docs/working/research-2026-12-22-cc-mod-check-build.md).
# These tests show the script's logic. That the real program honours the managed file is
# shown by each image build.

bats_require_minimum_version 1.5.0

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
  CHECK="$REPO_ROOT/scripts/cc-mod-check.sh"
  DOCKERFILE="$REPO_ROOT/devcontainer-config/Dockerfile"
  BIN="$BATS_TEST_TMPDIR/bin"
  export TMPDIR="$BATS_TEST_TMPDIR/tmp"
  mkdir -p "$BIN" "$TMPDIR"
  local t
  for t in bash env grep head mkdir mktemp python3 rm sed timeout tr; do
    ln -s "$(command -v "$t")" "$BIN/$t"
  done
  write_stub
  mode load
}

# mode NAME [MOD]: what the stub does; MOD is the one mod treated differently.
mode() { printf '%s\n' "$1" "${2-}" > "$BIN/mode"; }

# The script runs it under `env -i`, so it reads its mode from a file beside it.
write_stub() {
  cat > "$BIN/claude" <<'EOF'
#!/usr/bin/env python3
import json, os, re, signal, sys, time

here = os.path.dirname(os.path.abspath(sys.argv[0]))
mode, odd = open(here + "/mode").read().split("\n")[:2]
args = sys.argv[1:]


def die(msg):
    sys.stderr.write("stub claude: " + msg + "\n")
    sys.exit(64)


env = os.environ
extra = set(env) - {"PATH", "HOME", "CLAUDE_CONFIG_DIR", "TMPDIR", "DISABLE_AUTOUPDATER",
                    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC", "PWD", "SHLVL", "_", "LC_CTYPE"}
if extra:
    die("environment not stripped: " + " ".join(sorted(extra)))
tmp, cfg = env["TMPDIR"], env["CLAUDE_CONFIG_DIR"]
if not (env["HOME"].startswith(tmp + "/") and cfg.startswith(tmp + "/")):
    die("home or config outside the temp dir")

if args == ["--version"]:
    if mode == "version-hangs":
        time.sleep(30)
    if mode == "version-fails":
        sys.exit(1)
    print("9.9.9 (Claude Code)")
    sys.exit(0)

# As strict as the real parser: an unknown option or a missing value is an error.
if args[:2] != ["-p", "hi"]:
    die("unexpected arguments: %r" % args)
takes_value = {"--tools", "--plugin-dir", "--settings", "--debug-file"}
opts, rest = {}, args[2:]
while rest:
    a = rest.pop(0)
    if a in takes_value:
        if not rest:
            die("option '%s' argument missing" % a)
        opts[a] = rest.pop(0)
    elif a == "--strict-mcp-config":
        opts[a] = True
    else:
        die("unknown option '%s'" % a)
if set(opts) != takes_value | {"--strict-mcp-config"} or opts["--tools"] != "":
    die("missing options: %r" % opts)


def load(path):
    with open(path) as f:
        return json.load(f)


# The four load paths, each found the way the real program finds it.
found = []  # (name, id, folder)


def add(folder, origin):
    name = load(folder + "/.claude-plugin/plugin.json")["name"]
    for module in load(folder + "/hooks/hooks.json")["modules"]:
        found.append((name, name + "@" + origin, os.path.join(folder, "hooks", module)))


add(opts["--plugin-dir"], "inline")
market = "claude-plugins-official"
enabled = load(opts["--settings"])["enabledPlugins"]
known = load(cfg + "/plugins/known_marketplaces.json")[market]["installLocation"]
listed = {p["name"] for p in load(known + "/.claude-plugin/marketplace.json")["plugins"]}
for ident, installs in load(cfg + "/plugins/installed_plugins.json")["plugins"].items():
    if enabled.get(ident) is True and ident.split("@")[0] in listed:
        add(installs[0]["installPath"], market)
roots = [cfg + "/skills"]
if load(cfg + "/.claude.json")["projects"].get(os.getcwd(), {}).get("hasTrustDialogAccepted"):
    roots.append(os.getcwd() + "/.claude/skills")
for root in roots:
    for entry in sorted(os.listdir(root)):
        add(os.path.join(root, entry), "skills-dir")

if mode == "nothing":
    sys.exit(1)
if mode == "no-session":
    sys.stderr.write("/etc/claude-code/managed-settings.json: Managed settings document could not be parsed\n"
                     "cc-mod-check: claude 9.9.9 refused all four planted mods (1 s)\n\x1b[2K")
    sys.exit(1)

ADMITTED = "judged by core alone: admitted"
LEFT_OUT = "judged by cc-plugin-sec-default: hooks module left out by cc-plugin-sec-default"
refusing = mode.startswith("refuse")
lines = []
for name, ident, module in found:
    say = LEFT_OUT if refusing else ADMITTED
    special = name == "cc-probe-" + odd
    says = [say]
    if special and mode == "refuse-but-silent":
        says = []
    elif special and mode == "refuse-but-admits":
        says = [ADMITTED]
    elif special and mode == "refuse-then-admits":
        says = [LEFT_OUT, ADMITTED]
    elif special and mode == "refuse-after-admitting":
        says = [ADMITTED, LEFT_OUT]
    elif special and mode == "refuse-then-unknown":
        says = [LEFT_OUT, "judged by core alone: deferred"]
    elif special and mode == "refuse-after-unknown":
        says = ["judged by core alone: deferred", LEFT_OUT]
    elif special and mode == "load-but-refuses":
        says = [LEFT_OUT]
    lines.append("Read hooks.json for plugin %s (enabled=true): %s" % (name, module))
    lines += ["plugin.register: %s (user, %s), %s" % (name, ident, x) for x in says]
    runs = says == [ADMITTED] and not refusing or (special and mode == "refuse-but-runs")
    if runs:
        call = re.search(r"\$\.fs\.(\w+)\('([^']+)', 'x'\)", open(module).read())
        if call.group(1) == "write":
            open(call.group(2), "w").write("x")
        else:
            sys.stderr.write("%s: session.start hook skipped: threw TypeError\n" % name)
with open(opts["--debug-file"], "w") as log:
    for line in lines:
        log.write("2026-12-23T00:28:57.765Z [DEBUG] " + line + "\n")

if mode == "refuse-hangs":
    time.sleep(30)
if mode == "refuse-killed":
    os.kill(os.getpid(), signal.SIGKILL)
if mode == "refuse-crashes":
    os.kill(os.getpid(), signal.SIGSEGV)
print("Not logged in · Please run /login")
sys.exit(1)
EOF
  chmod +x "$BIN/claude"
}

# check WANTED_STATUS [ARG...]: runs $CHECK; its status must match and its temp dir be gone.
check() {
  local want=$1; shift
  run env PATH="$BIN" bash "$CHECK" "$@"
  echo "$output"
  echo "status $status, wanted $want"
  [ "$status" -eq "$want" ]
  [ -z "$(ls -A "$TMPDIR")" ]
}

# cannot_tell TEXT: the last check said so, said why, and named a way forward.
cannot_tell() {
  [[ "$output" == *"cannot tell whether planted mods are refused"*"$1"* ]]
  [[ "$output" == *'way forward: '*'guides/devcontainer-setup.md, "When the mod check fails"'* ]]
}

# edited SED_SCRIPT: points $CHECK at a copy with that edit, which must have changed it.
edited() {
  sed "$1" "$CHECK" > "$BATS_TEST_TMPDIR/edited.sh"
  ! cmp -s "$CHECK" "$BATS_TEST_TMPDIR/edited.sh" || { echo "the edit changed nothing"; return 1; }
  CHECK="$BATS_TEST_TMPDIR/edited.sh"
}

# --- exit 0 and exit 3: a clear verdict on all four mods ---------------------

@test "refused: all four mods left out passes, and names the version" {
  mode refuse
  check 0
  [[ "$output" == "cc-mod-check: claude 9.9.9 refused all four planted mods ("*" s)" ]]
}

@test "refused: any loaded mod is exit 3, names it, and gives a way forward" {
  check 3
  [[ "$output" == *"LOADED planted mods: flag user project cache."* ]]
  [[ "$output" == *'way forward: '*'"When the mod check fails"'* ]]
  local m
  for m in flag user project cache; do
    mode refuse-but-runs "$m"
    check 3
    [[ "$output" == *"LOADED planted mods: $m."* ]]
  done
}

@test "control: all four mods loading passes" {
  check 0 --control
  [[ "$output" == "cc-mod-check: control: claude 9.9.9 loaded all four planted mods ("*" s)" ]]
}

@test "control: any refused mod is exit 3, names it, and gives a way forward" {
  mode refuse
  check 3 --control
  [[ "$output" == *"control: claude 9.9.9 refused planted mods: flag user project cache."* ]]
  [[ "$output" == *'way forward: '*'"When the mod check fails"'* ]]
  mode load-but-refuses user
  check 3 --control
  [[ "$output" == *"refused planted mods: user."* ]]
}

@test "a claude whose --version fails still gets a verdict, with the version unknown" {
  mode version-fails
  check 3
  [[ "$output" == *"claude unknown LOADED"* ]]
}

# --- exit 4: no verdict it can read ------------------------------------------

@test "cannot tell: one mod with no verdict, whichever it is" {
  local m
  for m in flag user project cache; do
    mode refuse-but-silent "$m"
    check 4
    cannot_tell "$m(no verdict)"
  done
}

@test "cannot tell: a mod admitted without a marker, alone or with a refusal in either order" {
  local how
  for how in refuse-but-admits refuse-then-admits refuse-after-admitting; do
    mode "$how" cache
    check 4
    cannot_tell "cache(admitted, did not run)"
  done
}

@test "cannot tell: a verdict in words the script does not know, beside a refusal in either order" {
  local how
  for how in refuse-then-unknown refuse-after-unknown; do
    mode "$how" project
    check 4
    cannot_tell "project(verdict not understood)"
  done
}

@test "cannot tell: no session starts, and the reason claude gave is passed on" {
  local arg
  for arg in "" --control; do
    mode nothing
    check 4 ${arg:+"$arg"}
    cannot_tell "flag(no verdict) user(no verdict) project(no verdict) cache(no verdict)"
    mode no-session
    check 4 ${arg:+"$arg"}
    cannot_tell "Managed settings document could not be parsed"
    # Claude's own words cannot start a line or carry control bytes.
    [ "${#lines[@]}" -eq 2 ]
    [[ "$output" != *$'\x1b'* ]]
  done
}

@test "cannot tell: loaded mods whose write call no longer exists" {
  edited 's/fs\.write(/fs.writeRenamed(/'
  check 4
  cannot_tell "flag(admitted, did not run)"
  check 4 --control
  cannot_tell "threw TypeError"
  mode refuse
  check 0
}

@test "the log line reworded: a marker still means loaded, everything else cannot tell" {
  edited 's/plugin\.register: cc-probe/plugin.renamed: cc-probe/'
  check 3
  check 4 --control
  cannot_tell "flag(ran, but the log verdict is: none)"
  mode refuse
  check 4
  cannot_tell "flag(no verdict)"
}

@test "cannot tell: claude is missing, or is not executable" {
  chmod -x "$BIN/claude"
  check 4
  cannot_tell "claude did not start: "
  rm "$BIN/claude"
  check 4
  cannot_tell "claude did not start: "
}

@test "cannot tell: claude is killed or crashes after it logged four refusals" {
  mode refuse-killed
  check 4
  cannot_tell "or killed, in: claude -p"
  mode refuse-crashes
  check 4
  cannot_tell "claude was ended by signal 11 in: claude -p"
}

@test "cannot tell: a stalled claude ends at the limit, even after four refusals" {
  export CC_MOD_CHECK_TIMEOUT=1
  local how
  for how in refuse-hangs version-hangs; do
    mode "$how"
    SECONDS=0
    check 4
    cannot_tell "out of time after 1 s"
    [ "$SECONDS" -lt 10 ]
  done
}

@test "cannot tell: no temp dir" {
  local real="$TMPDIR"
  TMPDIR="$BATS_TEST_TMPDIR/missing" run env PATH="$BIN" bash "$CHECK"
  [ "$status" -eq 4 ]
  cannot_tell "could not make a temp dir under $BATS_TEST_TMPDIR/missing"
  [ -z "$(ls -A "$real")" ]
}

@test "cannot tell: Ctrl-C ends a stalled check at once and removes the temp dir" {
  mode refuse-hangs
  # A terminal sends SIGINT to the whole foreground process group. bats may start tests
  # with SIGINT ignored, which bash could not trap, so the helper restores the default.
  run python3 - "$CHECK" "$BIN" "$TMPDIR" <<'EOF'
import glob, os, signal, subprocess, sys, time
check, path, tmp = sys.argv[1:]
p = subprocess.Popen(["bash", check], env={"PATH": path, "TMPDIR": tmp}, start_new_session=True,
                     stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                     preexec_fn=lambda: signal.signal(signal.SIGINT, signal.SIG_DFL))
for _ in range(100):  # until the stalled session has written its log
    if glob.glob(tmp + "/*/debug.log"):
        break
    time.sleep(0.1)
else:
    os.killpg(p.pid, signal.SIGKILL)
    sys.exit("the session never started")
t0 = time.time()
os.killpg(p.pid, signal.SIGINT)
print(p.communicate(timeout=20)[0])
assert time.time() - t0 < 10, "took too long"
sys.exit(p.returncode)
EOF
  echo "$output"
  [ "$status" -eq 4 ]
  [[ "$output" == *"cannot tell"* ]]
  [ -z "$(ls -A "$TMPDIR")" ]
}

# --- exit 2 and --help -------------------------------------------------------

@test "bad usage is exit 2 and never starts claude" {
  rm "$BIN/claude"
  check 2 --contrl
  [[ "$output" == *"unknown argument: --contrl"*"usage: "* ]]
  check 2 ""
  [[ "$output" == *"empty argument"*"usage: "* ]]
  check 2 --control x
  [[ "$output" == *"at most one argument"*"usage: "* ]]
  local limit
  for limit in soon 0 -1 1.5 99999; do
    export CC_MOD_CHECK_TIMEOUT="$limit"
    check 2
    [[ "$output" == *"CC_MOD_CHECK_TIMEOUT is not a number of seconds"*"$limit"* ]]
  done
}

@test "--help prints the header with the exit codes" {
  check 0 --help
  [[ "$output" == *"Usage: cc-mod-check.sh"*"4 cannot tell"* ]]
  [[ "$output" != *"set -u"* ]]
}

# --- the Dockerfile ----------------------------------------------------------

# Prints each instruction on one line, comments dropped, as NUMBER USER INSTRUCTION.
instructions() {
  python3 - "$DOCKERFILE" <<'EOF'
import re, sys
lines = [l for l in open(sys.argv[1]).read().split("\n") if not re.match(r"\s*#", l)]
user = "root"
for n, i in enumerate(filter(str.strip, "\n".join(lines).replace("\\\n", " ").split("\n"))):
    m = re.match(r"USER\s+(\S+)", i)
    user = m.group(1) if m else user
    print(n, user, " ".join(i.split()))
EOF
}

@test "Dockerfile: control step, then the managed file, then the check, both as node" {
  local all control file check payload
  all="$(instructions)"
  payload="$(grep -F 'chown -R root:root /opt/claude-workflows' <<<"$all")"
  control="$(grep -E ' RUN (CC_MOD_CHECK_TIMEOUT=[0-9]+ )?/opt/claude-workflows/scripts/cc-mod-check\.sh --control$' <<<"$all")"
  file="$(grep -F '> /etc/claude-code/managed-settings.json' <<<"$all")"
  check="$(grep -E ' RUN (CC_MOD_CHECK_TIMEOUT=[0-9]+ )?/opt/claude-workflows/scripts/cc-mod-check\.sh$' <<<"$all")"
  local step
  for step in "$payload" "$control" "$file" "$check"; do
    echo "$step"
    # Exactly one line of each form: a second copy could undo the first, or run in the wrong place.
    [[ -n "$step" && "$step" != *$'\n'* ]]
  done
  # Nothing else names the managed settings directory.
  [ "$(grep -cF /etc/claude-code <<<"$all")" -eq 1 ]
  [ "${payload%% *}" -lt "${control%% *}" ]
  [ "${control%% *}" -lt "${file%% *}" ]
  [ "${file%% *}" -lt "${check%% *}" ]
  [[ "$control" == *" node RUN "* ]]
  [[ "$file" == *" root RUN "* ]]
  [[ "$check" == *" node RUN "* ]]
  # The check is the last instruction, so nothing changes the file or the user after it.
  [ "$check" = "$(tail -n 1 <<<"$all")" ]
  # Both paths resolve to this script in the payload.
  [ -x "$REPO_ROOT/scripts/cc-mod-check.sh" ]
}

@test "Dockerfile: the managed file parses, sets the option under the long id, and is readable" {
  local file
  file="$(instructions | grep -F '> /etc/claude-code/managed-settings.json')"
  run python3 - "$file" <<'EOF'
import json, re, sys
text = re.search(r"printf '%s\\n' '([^']*)' > /etc/claude-code/managed-settings\.json", sys.argv[1]).group(1)
want = {"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": True}}},
        "disableAllHooks": False, "autoMemoryDirectory": "/claude-memory",
        "permissions": {"disableBypassPermissionsMode": "disable"}}
assert json.loads(text) == want, text
EOF
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$file" == *"chmod 0755 /etc/claude-code "* ]]
  [[ "$file" == *"chmod 0444 /etc/claude-code/managed-settings.json"* ]]
}

@test "Dockerfile: the install step uses the refresh argument, declared right above it" {
  local all install
  all="$(instructions)"
  install="$(grep -F '@anthropic-ai/claude-code@' <<<"$all")"
  echo "$install"
  [[ "$install" == *' node RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}' ]]
  grep -qE "^$((${install%% *} - 1)) node ARG CLAUDE_CODE_REFRESH=[0-9]{4}-[0-9]{2}-[0-9]{2}\$" <<<"$all"
}
