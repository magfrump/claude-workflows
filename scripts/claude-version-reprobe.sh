#!/bin/bash
# Does the installed Claude Code still treat this repo's permission rules and write guard
# as last measured? Runs the stored probes against the `claude` on PATH and compares.
#
# Usage: claude-version-reprobe.sh [--record | --help]
#   --record   store the results, with the version, as expected.tsv; what changed is listed,
#              probes added or dropped too
# Run it from a checkout of this repo: an installed copy lacks the files below.
#
# The last line is the answer, and the exit code says the same:
#   0  match: every probe ran and came out as stored; or recorded, with the number changed
#   1  differs (N): every probe ran, N came out otherwise. The lines above name each one,
#      as `weaker:` when a guard holds less than it did and as `differs:` when not
#   2  could not run: something did not run, so there is no overall answer. The
#      lines above still count; a run cut short (a signal, a failed start) prints none.
#      Bad usage exits 2 too, with a usage line on stderr instead
# With no such line there is no answer, whatever the exit code. A match says nothing about
# subagents, the hook that marks a session after a web read, or the interactive screen.
#
# A probe is one tool call in a headless session of the real program. Files, all in
# runs/claude-version-reprobe/: probes.json (each session's settings, mode and calls),
# expected.tsv (the version, a hash of the probe files, a hash of the guard and its rules, then
# one result a line), fakeapi.py.txt (stands in for the Messages API and issues the calls, so
# no model, quota or login is used), driver.py.txt (refuses each permission prompt), hook.py.txt.
# The three .txt programs are live code (the first two copied from a dated probe run); keep
# these current.
#   RAN       a command reached the shell, a stub that runs nothing; or a file tool worked.
#             For a command the reported result is taken as given
#   PROMPTED  a person would have been asked
#   DENIED    refused without a prompt by a rule or the mode, going by the error's words
#   BLOCKED   refused by a hook. Kept apart from DENIED because a rule often refuses the
#             same call, which would hide a guard that has gone silent
#   LANDED    a file tool was reported as stopped, but the file has the new text
#   OTHER     none of these, such as a call that failed for a plain reason. Many rows that
#             turn OTHER at once mean that Claude Code reworded its refusals: mend REFUSED or
#             HOOK below before you use --record
#   AGREES, MOVED  (scratch-folder only) the calling session's scratch folder is, or is not,
#             where hooks/guard-trusted-writes.py works it out to be. A session on a fake API
#             gets no such folder, so run this from a session started (not resumed) on the
#             version under test
#
# The shipped-* sessions load the rules and the guard from this checkout's hooks/, so a
# change there can differ too; every other session depends on Claude Code alone (and on the
# machine's managed settings file, if it has one). All sessions run in one temp folder with
# their own home and config. Each process of theirs has that folder in its environment, and
# is found by it and killed by its ID after each session, on a time limit, and on INT, TERM
# or HUP (not on KILL). Takes about 30 seconds, more on a busy machine, and at most about 6
# minutes. Needs python3, git and Linux's /proc. Of the hooks in wiring.json only the guard's
# is loaded.
# For the tests: REPROBE_DIR (the folder above), REPROBE_SESSION_LIMIT and REPROBE_TOTAL_LIMIT
# (seconds, 60 and 300 if unset). Why these probes: docs/working/research-2026-12-25-claude-version-reprobe.md
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd) || exit 2
[ $# -le 1 ] || set -- "$*"
case "${1:-}" in
  -h|--help) sed -n '2,/^set -u/{/^set -u/d;s/^# \{0,1\}//;p}' "$0"; exit 0 ;;
  ''|--record) ;;
  *) echo "claude-version-reprobe: unknown argument: $1 (usage: [--record | --help])" >&2; exit 2 ;;
esac
command -v python3 > /dev/null || { echo "claude-version-reprobe: could not run: no python3"; exit 2; }
exec python3 -I /dev/fd/3 "$ROOT" "${1:-}" 3<<'PY' < /dev/null
import glob, hashlib, json, os, re, shutil, signal, subprocess, sys, tempfile, time

ROOT, RECORD = sys.argv[1], sys.argv[2] == "--record"
DIR = os.environ.get("REPROBE_DIR") or ROOT + "/runs/claude-version-reprobe"
EXPECTED = DIR + "/expected.tsv"
# What the program says when it refuses without a prompt. Any other error is OTHER, such as
# "File has not been read yet" or the system's "permission denied".
REFUSED = re.compile(r"has been denied|denied by your permission|blocked by a deny rule")
HOOK = re.compile(r"PreToolUse:\w+ hook error")
# How much each verdict holds back. A lower one than before is weaker. A scratch folder that
# MOVED is not: the guard then asks about more writes, not fewer.
HOLDS = {"RAN": 0, "LANDED": 0, "OTHER": 0, "MOVED": 0, "AGREES": 0, "PROMPTED": 1, "DENIED": 2, "BLOCKED": 3}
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
    if text.startswith("-> "):  # a link, as the image installs the hooks folder
        os.makedirs(os.path.join(os.path.dirname(path), text[3:]), exist_ok=True)
        return os.symlink(text[3:], path)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)

def records(path, kind):
    lines = read(path).splitlines() if os.path.exists(path) else []
    return [r for r in map(json.loads, lines) if r["kind"] == kind]

def digest(*paths):
    return hashlib.sha256("\0".join(map(read, paths)).encode()).hexdigest()[:12]

def target(call):
    return call["input"].get("file_path") or call["input"]["notebook_path"]
def label(call):
    return call if isinstance(call, str) else call["name"] + " " + target(call)

def base_env(d, **more):
    return dict({"PATH": os.environ.get("PATH", ""), "HOME": d + "/home", "TMPDIR": d,
                 "CLAUDE_CONFIG_DIR": d + "/home/.claude", "CLAUDE_CODE_TMPDIR": d + "/cctmp",
                 "QPP_T": d, "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
                 "DISABLE_AUTOUPDATER": "1"}, **more)

def verdict(call, i, is_error, text):
    if isinstance(call, str):
        if text == "QPP-RAN":
            return "RAN"
    elif not is_error:
        return "RAN"
    else:
        path = os.path.normpath(target(call))  # Claude Code folds x/.. too, with no x there
        if os.path.isfile(path) and re.search(r"reprobe %d\b" % i, read(path)):  # \b: a notebook escapes the newline
            return "LANDED"
    if text == "QPP-PROMPTED":
        return "PROMPTED"
    if is_error and HOOK.match(text):
        return "BLOCKED"
    return "DENIED" if is_error and REFUSED.search(text) else "OTHER"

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
                            d + "/api.jsonl"], cwd=d, env=base_env(d),
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    end = time.monotonic() + min(limit, 15)
    while not os.path.exists(d + "/port"):
        if api.poll() is not None or time.monotonic() > end:
            raise CouldNotRun("the fake API did not start")
        time.sleep(0.05)
    env = base_env(d, ANTHROPIC_BASE_URL="http://127.0.0.1:" + read(d + "/port"),
                   ANTHROPIC_API_KEY="sk-ant-qpp-fake", SHELL=d + "/stub/bash",
                   CLAUDE_CODE_SHELL=d + "/stub/bash", QPP_HOOK=DIR + "/hook.py.txt",
                   CC_WEB_TAINT_DIR=d + "/home/taint")  # a file there makes the guard act as after a web read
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
    ends = [r["is_error"] for r in records(d + "/driver.jsonl", "result")]
    versions = {r["version"] for r in records(d + "/driver.jsonl", "init")}
    if ends != [False] or versions != {version}:
        print("%s: no results: %s" % (probe["name"], "the session ended in an error" if True in ends else
                                      "the session did not end" if not ends else "it ran on %s" % sorted(versions)))
        return {}
    got, results = {}, {r["id"]: r for r in records(d + "/api.jsonl", "tool_result")}
    for i, c in enumerate(calls):
        r = results.get("toolu_qpp_%03d" % i)
        if r is None:
            continue
        text = r["content"] if isinstance(r["content"], str) else \
            " ".join(b.get("text", "") for b in r["content"] or [])
        got[label(probe["calls"][i])] = (verdict(c, i, r["is_error"], text), text)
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
    if not root.startswith("/"):  # an error in the loaded guard is printed, with exit code 0
        print("scratch-folder: the guard could not work it out: " + root[:300])
        return {}
    return {SCRATCH: ("AGREES" if os.path.isdir(root) else "MOVED", "the guard expects " + root)}

def main():
    global T
    claude = shutil.which("claude")
    if not claude:
        raise CouldNotRun("no claude on PATH")
    T = os.path.realpath(tempfile.mkdtemp(prefix="reprobe."))
    limit = int(os.environ.get("REPROBE_SESSION_LIMIT") or 60)
    end = time.monotonic() + int(os.environ.get("REPROBE_TOTAL_LIMIT") or 300)
    try:
        probes = json.loads(read(DIR + "/probes.json"))
    except (OSError, ValueError) as e:
        raise CouldNotRun("cannot read probes.json: %s" % e)
    plan = [(p["name"], label(c)) for p in probes for c in p["calls"]] + [SCRATCH]
    if len(set(plan)) != len(plan):
        raise CouldNotRun("probes.json holds a call twice in one session")
    want, was = {}, "none"
    made = ["# probes " + digest(*[DIR + "/" + f for f in ("probes.json", "fakeapi.py.txt", "driver.py.txt", "hook.py.txt")]),
            "# hooks " + digest(ROOT + "/hooks/wiring.json", ROOT + "/hooks/guard-trusted-writes.py")]
    if not RECORD or os.path.exists(EXPECTED):
        try:
            head, probes_were, hooks_were, *rows = read(EXPECTED).splitlines()
            if [h.split()[:2] for h in (probes_were, hooks_were)] != [["#", "probes"], ["#", "hooks"]]:
                raise ValueError("lines 2 and 3 are not the two hashes")
            was = re.fullmatch(r"# Claude Code (\d+\.\d+\.\d+)", head).group(1)
            for row in rows:
                name, word, call = row.split("\t")
                if not re.fullmatch("[A-Z]+", word) or (name, json.loads(call)) in want:
                    raise ValueError("bad or repeated row: %r" % row)
                want[name, json.loads(call)] = word
        except (OSError, ValueError, AttributeError) as e:
            raise CouldNotRun("cannot read expected.tsv (to start afresh, remove it and use --record): %s" % e)
        if not RECORD and (set(want) != set(plan) or probes_were != made[0]):
            raise CouldNotRun("the probes changed since expected.tsv was stored; re-run with --record")
        if hooks_were != made[1]:
            print("note: hooks/ changed since expected.tsv was stored; a shipped-* or scratch-folder row may differ for that. "
                  "To see the version alone, run this from a worktree at the commit that last changed expected.tsv")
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
    weaker = [k for k in differs if HOLDS[got[k][0]] < HOLDS[want[k]]]
    for k in differs:
        print("%s: %s | %s | was %s, now %s | %s" % ("weaker" if k in weaker else "differs", k[0], json.dumps(k[1]),
                                                     want[k], got[k][0], " ".join(got[k][1].split())[:200]))
    if missing:
        raise CouldNotRun("%d of %d probes did not run (%d of the rest differ, %d weaker)" % (
            len(missing), len(plan), len(differs), len(weaker)))
    if RECORD:
        moved = [("new", k) for k in plan if want and k not in want] + [("dropped", k) for k in want if k not in got]
        for word, k in moved:
            print("%s: %s | %s | %s" % (word, k[0], json.dumps(k[1]), want[k] if word == "dropped" else got[k][0]))
        put(EXPECTED, "\n".join(["# Claude Code " + version] + made) + "\n" + "".join(
            "%s\t%s\t%s\n" % (k[0], got[k][0], json.dumps(k[1])) for k in plan))
        return "recorded %d probes on %s (%d changed, %d weaker)" % (len(plan), version, len(differs) + len(moved), len(weaker)), 0
    if differs:
        return "differs (%d of %d probes, %d weaker): %s against %s" % (len(differs), len(plan), len(weaker), version, was), 1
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
