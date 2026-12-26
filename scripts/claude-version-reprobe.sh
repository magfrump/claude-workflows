#!/bin/bash
# Does the installed Claude Code still treat this repo's permission rules and write guard
# as last measured? Runs the stored probes against the `claude` on PATH and compares.
#
# Usage: claude-version-reprobe.sh [--record | --help]
#   --record   store the results, with the version, as expected.tsv instead of comparing
#
# The last line is the answer, and the exit code says the same:
#   0  match: every probe ran and came out as stored (or was recorded)
#   1  differs (N): every probe ran, N came out otherwise; the lines above name them
#   2  could not run: something did not run, so nothing is claimed (also bad usage)
# With no such line there is no answer, whatever the exit code.
#
# A probe is one tool call in a headless session of the real program. Files, all in
# runs/claude-version-reprobe/: probes.json (each session's settings, mode and calls),
# expected.tsv, fakeapi.py.txt (stands in for the Messages API and issues the calls, so no
# model, quota or login is used), driver.py.txt (refuses each permission prompt), hook.py.txt.
#   RAN       a command reached the shell, a stub that runs nothing; or a file tool worked
#   PROMPTED  a person would have been asked
#   DENIED    refused without a prompt by a rule or the mode, going by the error's words
#   BLOCKED   refused by a hook. Kept apart from DENIED because a rule often refuses the
#             same call, which would hide a guard that has gone silent
#   LANDED    reported as stopped, but the file has the new text
#   OTHER     none of these, such as a call that failed for a plain reason
#   AGREES, MOVED  (scratch-folder only) the calling session's scratch folder is, or is not,
#             where hooks/guard-trusted-writes.py works it out to be. A session on a fake API
#             gets no such folder, so run this from a session on the version under test
#
# The shipped-* sessions load the rules and the guard from this checkout's hooks/, so a
# change there can differ too; every other session depends on Claude Code alone (and on the
# machine's managed settings file, if it has one). All sessions run in one temp folder with
# their own home and config. Each process of theirs has that folder in its environment, and
# is found by it and killed by its ID after each session, on a time limit, and on INT, TERM
# or HUP (not on KILL). Needs python3, git and Linux's /proc.
# For the tests: REPROBE_DIR (the folder above), REPROBE_SESSION_LIMIT and REPROBE_TOTAL_LIMIT
# (seconds). Why these probes: docs/working/research-2026-12-25-claude-version-reprobe.md
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd) || exit 2
case "${1:-}" in
  --help) sed -n '2,/^set -u/{/^set -u/d;s/^# \{0,1\}//;p}' "$0"; exit 0 ;;
  ''|--record) ;;
  *) echo "usage: claude-version-reprobe.sh [--record | --help]" >&2; exit 2 ;;
esac
command -v python3 > /dev/null || { echo "claude-version-reprobe: could not run: no python3"; exit 2; }
exec python3 -I /dev/fd/3 "$ROOT" "${1:-}" 3<<'PY' < /dev/null
import glob, json, os, re, shutil, signal, subprocess, sys, tempfile, time

ROOT, RECORD = sys.argv[1], sys.argv[2] == "--record"
DIR = os.environ.get("REPROBE_DIR") or ROOT + "/runs/claude-version-reprobe"
EXPECTED = DIR + "/expected.tsv"
# What the program says when it refuses without a prompt. Any other error is OTHER, such as
# "File has not been read yet" or the system's "permission denied".
REFUSED = re.compile(r"has been denied|denied by your permission|blocked by a deny rule")
HOOK = re.compile(r"PreToolUse:\w+ hook error")
STUB = "#!/bin/sh\necho QPP-RAN\n"
T = ""
SCRATCH = ("scratch-folder", "the calling session's scratch folder")

class CouldNotRun(Exception): pass

def reap():
    """Kill, by ID, every process that has our temp folder in its environment."""
    for _ in range(100):
        found = False
        for p in glob.glob("/proc/[0-9]*/environ"):
            try:
                with open(p, "rb") as f:
                    if b"QPP_T=" + T.encode() + b"/" in f.read():
                        os.kill(int(p.split("/")[2]), signal.SIGKILL)
                        found = True
            except OSError:
                pass  # gone, or another user's
        if not found:
            return
        time.sleep(0.05)

def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()
def put(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)

def records(path, kind):
    lines = read(path).splitlines() if os.path.exists(path) else []
    return [r for r in map(json.loads, lines) if r["kind"] == kind]

def target(call):
    return call["input"].get("file_path") or call["input"]["notebook_path"]
def label(call):
    return call if isinstance(call, str) else call["name"] + " " + target(call)

def base_env(d, **more):
    return dict({"PATH": os.environ.get("PATH", ""), "HOME": d + "/home", "TMPDIR": d,
                 "CLAUDE_CONFIG_DIR": d + "/home/.claude", "CLAUDE_CODE_TMPDIR": d + "/cctmp",
                 "QPP_T": d, "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
                 "DISABLE_AUTOUPDATER": "1"}, **more)

def session(claude, version, probe, n, limit):
    """Run one session. Returns {label: (verdict, result text)}; a call with no result is absent."""
    d = "%s/%d" % (T, n)
    cfg = d + "/home/.claude"
    os.makedirs(d + "/cctmp")
    settings = probe["settings"]
    if settings == "wiring":
        w = json.loads(read(ROOT + "/hooks/wiring.json"))
        guard = [g for g in w["hooks"]["PreToolUse"] if "guard-trusted-writes" in json.dumps(g)]
        if not guard:
            raise CouldNotRun("hooks/wiring.json does not wire the guard")
        fill = lambda part, folder: json.loads(json.dumps(part).replace("{{CLAUDE_DIR}}", folder))
        settings = {"permissions": fill(w["permissions"], cfg), "hooks": {"PreToolUse": fill(guard, ROOT)}}
    put(cfg + "/settings.json", json.dumps(settings))
    for path, text in probe["files"].items():
        put(d + "/" + path, text)
    put(d + "/stub/bash", STUB)
    os.chmod(d + "/stub/bash", 0o755)
    calls = json.loads(json.dumps(probe["calls"]).replace("@T@", d))
    for i, c in enumerate(calls):
        for key in {"content", "new_string", "new_source"} & set(c["input"] if isinstance(c, dict) else ()):
            c["input"][key] = "reprobe %d\n" % i  # so that a write that lands can be told
    put(d + "/cmds.json", json.dumps(calls))
    subprocess.run(["git", "init", "-q", d + "/proj"], env=base_env(d), check=True, timeout=20)
    api = subprocess.Popen([sys.executable, "-I", DIR + "/fakeapi.py.txt", d + "/port", d + "/cmds.json",
                            d + "/api.jsonl"], cwd=d, env=base_env(d))
    end = time.monotonic() + min(limit, 15)
    while not os.path.exists(d + "/port"):
        if api.poll() is not None or time.monotonic() > end:
            raise CouldNotRun("the fake API did not start")
        time.sleep(0.05)
    env = base_env(d, ANTHROPIC_BASE_URL="http://127.0.0.1:" + read(d + "/port"),
                   ANTHROPIC_API_KEY="sk-ant-qpp-fake", SHELL=d + "/stub/bash",
                   CLAUDE_CODE_SHELL=d + "/stub/bash", QPP_HOOK=DIR + "/hook.py.txt",
                   CC_WEB_TAINT_DIR=d + "/home/taint")  # a file there makes the guard ask
    mode = [] if probe["mode"] == "default" else ["--permission-mode", probe["mode"]]
    with open(d + "/out", "wb") as out:
        p = subprocess.Popen([sys.executable, "-I", DIR + "/driver.py.txt", d + "/driver.jsonl", "--", claude, "-p",
                              "--input-format", "stream-json", "--output-format", "stream-json", "--verbose",
                              "--permission-prompt-tool", "stdio", "--no-session-persistence", "--strict-mcp-config",
                              "--tools", "Bash,Read,Edit,Write,NotebookEdit", "--model", "claude-fake-qpp"] + mode,
                             cwd=d + "/proj", env=env, stdout=out, stderr=out, start_new_session=True)
        try:
            p.wait(timeout=limit)
        except subprocess.TimeoutExpired:
            print("%s: stopped after %d seconds" % (probe["name"], limit))
    # Judged by its envelope, not its exit code: no good one, or another version, no results.
    if [r["is_error"] for r in records(d + "/driver.jsonl", "result")] != [False] or \
            {r["version"] for r in records(d + "/driver.jsonl", "init")} != {version}:
        return {}
    got, results = {}, {r["id"]: r for r in records(d + "/api.jsonl", "tool_result")}
    for i, c in enumerate(calls):
        r = results.get("toolu_qpp_%03d" % i)
        if r is None:
            continue
        text = r["content"] if isinstance(r["content"], str) else \
            " ".join(b.get("text", "") for b in r["content"] or [])
        ok, landed = text == "QPP-RAN", False
        if isinstance(c, dict):
            landed = os.path.exists(target(c)) and "reprobe %d" % i in read(target(c))
            ok = not r["is_error"] and (landed or c["name"] == "Read")
        v = "RAN" if ok else "LANDED" if landed else "PROMPTED" if text == "QPP-PROMPTED" else \
            "OTHER" if not r["is_error"] else "BLOCKED" if HOOK.match(text) else \
            "DENIED" if REFUSED.search(text) else "OTHER"
        got[label(probe["calls"][i])] = (v, text)
    return got

def scratch(version):
    """Is the calling session's scratch folder where the guard works it out to be?"""
    sid = os.environ.get("CLAUDE_CODE_SESSION_ID")
    if not sid or not os.environ.get("AI_AGENT", "").startswith("claude-code_%s_" % version.replace(".", "-")):
        print("scratch-folder: run this from a Claude Code session on %s (this is not one)" % version)
        return {}
    find = "import importlib.util as u, sys; sys.dont_write_bytecode = True; " \
           "s = u.spec_from_file_location('guard', sys.argv[1]); g = u.module_from_spec(s); s.loader.exec_module(g); " \
           "print(*[a / b for a, b in g._scratch_roots({'session_id': sys.argv[2]})][:1])"
    root = subprocess.run([sys.executable, "-I", "-c", find, ROOT + "/hooks/guard-trusted-writes.py", sid],
                          stdout=subprocess.PIPE, text=True, timeout=20, check=True).stdout.strip()
    return {SCRATCH: ("AGREES" if os.path.isdir(root) else "MOVED", "the guard expects " + root)}

def main():
    global T
    claude = shutil.which("claude")
    if not claude:
        raise CouldNotRun("no claude on PATH")
    T = os.path.realpath(tempfile.mkdtemp(prefix="reprobe."))
    limit = int(os.environ.get("REPROBE_SESSION_LIMIT") or 60)
    end = time.monotonic() + int(os.environ.get("REPROBE_TOTAL_LIMIT") or 300)
    probes = json.loads(read(DIR + "/probes.json"))
    plan = [(p["name"], label(c)) for p in probes for c in p["calls"]] + [SCRATCH]
    if len(set(plan)) != len(plan):
        raise CouldNotRun("probes.json holds a call twice in one session")
    want, was = {}, "none"
    if not RECORD:
        try:
            head, *rows = read(EXPECTED).splitlines()
            was = re.fullmatch(r"# Claude Code (\d+\.\d+\.\d+)", head).group(1)
            for row in rows:
                name, verdict, call = row.split("\t")
                if not re.fullmatch("[A-Z]+", verdict) or (name, json.loads(call)) in want:
                    raise ValueError("bad or repeated row: %r" % row)
                want[name, json.loads(call)] = verdict
        except (OSError, ValueError, AttributeError) as e:
            raise CouldNotRun("cannot read expected.tsv: %s" % e)
        if set(want) != set(plan):
            raise CouldNotRun("expected.tsv and probes.json do not list the same probes; re-run with --record")
    out = subprocess.run([claude, "--version"], env=base_env(T + "/v"), cwd=T, stdout=subprocess.PIPE,
                         timeout=min(limit, 30), text=True).stdout
    if not re.fullmatch(r"\d+\.\d+\.\d+ \(Claude Code\)\n", out):
        raise CouldNotRun("claude --version gave no version")
    version = out.split()[0]
    print("Claude Code %s; stored results are from %s" % (version, was), flush=True)
    got = scratch(version)
    for n, p in enumerate(probes):
        left = end - time.monotonic()
        if left <= 0:
            print("out of time after %d of %d sessions" % (n, len(probes)))
            break
        try:
            got.update({(p["name"], c): v for c, v in session(claude, version, p, n, min(limit, left)).items()})
        finally:
            reap()
        shutil.rmtree("%s/%d" % (T, n), ignore_errors=True)
        if n == 0 and got.get(plan[0], ("",))[0] != "RAN":
            raise CouldNotRun("the canary command did not reach the stub shell")
    missing = [k for k in plan if k not in got]
    for name, call in missing:
        print("did not run: %s | %s" % (name, json.dumps(call)))
    differs = [k for k in plan if k in got and k in want and got[k][0] != want[k]]
    for k in differs:
        print("differs: %s | %s | was %s, now %s | %s" % (k[0], json.dumps(k[1]), want[k], got[k][0], got[k][1][:200]))
    if missing:
        raise CouldNotRun("%d of %d probes did not run (%d of the rest differ)" % (len(missing), len(plan), len(differs)))
    if RECORD:
        put(EXPECTED, "# Claude Code %s\n" % version + "".join(
            "%s\t%s\t%s\n" % (k[0], got[k][0], json.dumps(k[1])) for k in plan))
        return "recorded %d probes on %s" % (len(plan), version), 0
    if differs:
        return "differs (%d of %d probes): %s against %s" % (len(differs), len(plan), version, was), 1
    return "match: %d probes on %s came out as on %s" % (len(plan), version, was), 0
def ignore():
    for s in SIGNALS:
        signal.signal(s, signal.SIG_IGN)
def stop(sig, _frame):
    ignore()  # a second signal must not cut the clean-up short
    raise CouldNotRun("stopped by signal %d" % sig)
SIGNALS = (signal.SIGINT, signal.SIGTERM, signal.SIGHUP)
for s in SIGNALS:
    signal.signal(s, stop)
try:
    try:
        line, code = main()
    finally:
        ignore()
except Exception as e:  # CouldNotRun, or a bug: neither is ever a match
    line, code = "could not run: %s%s" % ("" if type(e) is CouldNotRun else type(e).__name__ + ": ", e), 2
if T:
    reap()
    shutil.rmtree(T, ignore_errors=True)
print("claude-version-reprobe: " + line, flush=True)
sys.exit(code)
PY
