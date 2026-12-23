# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-15-edit-deny-untested-cases`)
**Commit:** bcc931ae
**Replication:** k=1 (submitted claims, Stage 2.5)
**Scope:** Submitted claims S1-S3 about the probe harness on branch `research/edit-deny-untested-cases`: `runs/edit-deny-probe-2026-12-15/harness/*.txt` (run-probe.sh, driver.py, fakeapi.py, mksettings.py, fixtures.py, hook-decide.sh, run-all.sh)
**Checked:** 2026-12-15
**Total claims checked:** 3
**Summary:** 1 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No harvested claims are in this pass; it verdicts only the critics' submitted claims. `docs/reviews/hallucination-patterns.md` was read first. None of its logged patterns matches S1-S3.

Execution setup (S1 and S3). A copy of `run-probe.sh.txt` was made in the scratch dir. Only its two `claude` argv words changed: `:85` and `:96` now read `"$QPP_STUB"`, which points to a `/bin/sh` stand-in. The stand-in logs its PID, argv and `env | sort`, then runs `exec sleep 30`. The `diff` against the original shows only those two lines. Every other line ran unchanged, including the `env -i` blocks, the trap, the charset check, the substitutions, the real `driver.py`, and the real `fakeapi.py` on 127.0.0.1. The real binary was never started. The captured output for all cases is in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/fc25/s3-exec.log`. Its cwd was `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/fc25`, and it ran 2026-12-15T20:02:22Z to 20:02:45Z.

---

## Submitted Claims

## Claim 1: "Every harness session runs the real binary with HOME and CLAUDE_CONFIG_DIR set inside the fresh `mktemp -d` T and every other variable dropped by `env -i`, on both the -p and TTY paths (run-probe.sh.txt ~:79-85, :89-99; CFG at :43-44; --strict-mcp-config on both)."

**Submitted by:** security-reviewer
**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:79-99`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** This verdict covers the environment and flags that reach the `claude` argv position on both run-probe.sh session paths. HOME and CLAUDE_CONFIG_DIR are inside T, every inherited variable is dropped, and `--strict-mcp-config` is present on both paths. It does not establish four things: that the real binary reads nothing outside T through absolute or system paths; anything about the two `claude --version` calls in run-all.sh, which run with the operator's full environment; anything about `fakeapi.py`, which starts without `env -i`; or that the explicit list is free of values that originate outside the harness.

The mechanism holds. Both session paths start with `env -i`. Each sets HOME and CLAUDE_CONFIG_DIR from T, and each passes `--strict-mcp-config`:

```bash
# runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:79-85 (TTY path)
  env -i PATH="/usr/local/share/npm-global/bin:/usr/local/bin:/usr/bin:/bin" \
    HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG" TERM="${TERM:-xterm}" \
    ...
    timeout --foreground "${QPP_TIMEOUT:-1800}" claude --strict-mcp-config --model claude-fake-qpp "${MODEARGS[@]}"
```

```bash
# runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:89-99 (-p path)
env -i PATH="/usr/local/share/npm-global/bin:/usr/local/bin:/usr/bin:/bin" \
  HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG" \
  ...
  timeout "${QPP_TIMEOUT:-120}" python3 "$H/driver.py" "$T/driver.jsonl" -- \
  claude -p --input-format stream-json --output-format stream-json --verbose \
    --permission-prompt-tool stdio --no-session-persistence \
    --strict-mcp-config --model claude-fake-qpp "${MODEARGS[@]}" \
```

CFG is always under T, in both of its forms. `:31` sets `T=$(mktemp -d)`, and `:43-44` read `CFG=$T/home/.claude` and `[ "${QPP_CFG:-home}" = outside ] && CFG=$T/cfg`. On the -p path, `driver.py` passes its own environment on to `claude`: its call `subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, bufsize=1)` at `driver.py.txt:23-24` has no `env=` argument. The `claude` that PATH resolves to is `/usr/local/share/npm-global/bin/claude`, which exists on this host.

Executed. The stand-in at the `claude` argv position recorded its environment on each path. On the -p path (case A in the log) it got ANTHROPIC_API_KEY, ANTHROPIC_BASE_URL, CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC, CLAUDE_CODE_SHELL, CLAUDE_CONFIG_DIR=`<T>/home/.claude`, DISABLE_AUTOUPDATER, HOME=`<T>/home`, LC_CTYPE=C.UTF-8, PATH, PWD, QPP_H, QPP_T, QPP_W, SHELL and TMPDIR=`<T>`. The TTY path (case B) got the same set without LC_CTYPE and with TERM=xterm. No operator variable came through: no USER, no real HOME, no XDG_*, no ANTHROPIC_* beyond the fake values.

Three points keep this at Mostly accurate rather than Verified, because the claim says "every other variable dropped":
- On the TTY path, the session gets the operator's own TERM value. `:80` passes `TERM="${TERM:-xterm}"`, so one inherited value passes through on purpose. It equals `xterm` in this run only because the probe ran with no TERM set.
- On the -p path, the session gets `LC_CTYPE=C.UTF-8`, which `env -i` did not set. Paraphrased, with no quote available because the cause is interpreter behaviour, not harness code: `python3` runs `driver.py` under an empty C locale, and Python's locale coercion (PEP 538) adds LC_CTYPE to the environment its children inherit. The value comes from no operator setting.
- `PWD` in the dump comes from the `/bin/sh` stand-in, not from the harness. Paraphrased, with no quote available because this is shell startup behaviour: neither `env -i` nor `driver.py` sets PWD.

None of the three touches HOME, configuration or credentials, so the claim's security conclusion stands.

Outside the claim's two paths, the real binary also runs in `run-all.sh.txt:15` and `:45` as `claude --version`, with the operator's full environment and no `env -i`. Those calls are version checks, not sessions, so the claim's wording ("harness session") excludes them. A reader taking "every invocation of the real binary" would be wrong. `fakeapi.py` is started at `run-probe.sh.txt:66` as `python3 "$H/fakeapi.py" ... &`, with no `env -i` and no `-I`, but it is not a Claude Code session.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:31`, `run-probe.sh.txt:43-44`, `run-probe.sh.txt:66`, `run-probe.sh.txt:79-99`, `runs/edit-deny-probe-2026-12-15/harness/driver.py.txt:23-24`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15`, `run-all.sh.txt:45`. The executed runs are case A and case B, described under Claim 3, which share the same commands, cwd and timestamps. Their environment dumps are in /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/fc25/s3-exec.log (the sections "case A (-p) stub env" and "case B (TTY) stub env").

---

## Claim 2: "Every value that reaches a JSON, settings or hook-command string goes through the plain-charset check (run-probe.sh.txt :37-39) or is a code constant, and @T@/@CFG@ substitution happens in `python3 -I -c` with the values as argv, not in a string a shell re-parses (run-probe.sh.txt :48-49, :56-57; mksettings.py.txt :28, :38). Known exception already filed: fakeapi.py's os.getcwd()."

**Submitted by:** security-reviewer
**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:37-57`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers the runtime path values T, H, QPP_W and CFG, the argv-based @T@/@CFG@ substitution, and the two hook-command strings in mksettings.py. It does not establish the "every value" reading for file contents from the checkout and from operator-chosen templates. Those values reach the settings and the fake API's JSON with neither the charset check nor code-constant status; JSON escaping protects them instead.

What holds. The charset check covers the three runtime paths. CFG is T plus a constant suffix (`run-probe.sh.txt:43-44`):

```bash
# runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:37-39
for p in "$T" "$H" "$QPP_W"; do
  case $p in *[!A-Za-z0-9_./-]*) echo "refusing path with unusual characters: $p" >&2; exit 1;; esac
done
```

Both substitutions run in `python3 -I -c` with a static program, and every value arrives as an argv element:

```bash
# runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:48-49
python3 -I -c 'import sys; s = open(sys.argv[1]).read(); open(sys.argv[2], "w").write(s.replace("@T@", sys.argv[3]).replace("@CFG@", sys.argv[4]))' \
  "$TPL" "$SDEST" "$T" "$CFG" || exit 1
```

`:56-57` work the same way for cmds.json, with `"$CMDS" cmds.json "$CFG"`. The hook commands are constants. Their decision word comes from the code tuple `("ask", "allow", "silent")` at `mksettings.py.txt:54`:

```python
# runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:28
        "command": 'sh "$QPP_H/hook-decide.sh" %s' % decision}]}]}
# runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:38
        "command": 'python3 "$QPP_W/hooks/guard-trusted-writes.py"'}]}]}
```

`$QPP_H` and `$QPP_W` in these strings expand at hook run time, from the environment that `run-probe.sh.txt:81` and `:91` set. Both are charset-checked values inside double quotes. `hook-decide.sh.txt:8` writes `"$1"` into its JSON output, and `$1` is that same constant decision word.

The known exception holds as filed. `fakeapi.py.txt:114` and `:116` replace `@T@` with `os.getcwd()`, and the cwd there is T, because `:42` runs `cd "$T"` before `:66` starts the server. That is the physical path, which differs from the checked T string only if a component of TMPDIR is a symlink.

The residue, which makes the verdict Mostly accurate:
- **wiring.json data reaches the settings JSON.** Paraphrased, with no quote available because the flow spans `mksettings.py.txt:19-20`, `:32-36`, `:51` and `:56`: `mksettings.py` reads `permissions.deny` and the guard group's `matcher` from `$QPP_W/hooks/wiring.json`, the checkout under test, and writes them into the e3-* templates. These values are not code constants and the charset check never sees them. `json.dump` (`mksettings.py.txt:46`) escapes them.
- **Raw-text substitution runs afterwards.** `run-probe.sh.txt:48` then substitutes on the raw JSON text, not on parsed values. It inserts only charset-checked T and CFG, so the JSON stays well-formed.
- **The cmds files and QPP_PROJECT_TPL are unchecked file contents.** The `e*-cmds.json` contents go into `fakeapi.py`'s JSON, but `json.dumps` builds that JSON (`fakeapi.py.txt:31`, `:55`). The `QPP_PROJECT_TPL` file is copied as-is into the project settings (`run-probe.sh.txt:51`: `cp -- "$QPP_PROJECT_TPL" proj/.claude/settings.json`). `run-all.sh` never sets QPP_PROJECT_TPL.

So the protection the claim describes, the charset check or a constant, covers the runtime path values. Repo and template contents are protected by JSON serialization, or nothing protects them when they come in as a whole file. The claim's conclusion, that no value is re-parsed by a shell and no JSON is broken by an interpolated path, holds for every flow traced.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:37-57`, `run-probe.sh.txt:66`, `run-probe.sh.txt:81`, `run-probe.sh.txt:91`, `runs/edit-deny-probe-2026-12-15/harness/mksettings.py.txt:19-56`, `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt:28-32`, `fakeapi.py.txt:110-121`, `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt:5-8`, `runs/edit-deny-probe-2026-12-15/harness/fixtures.py.txt:20-22`

---

## Claim 3: "When the inner `timeout` fires in run-probe.sh, the EXIT trap still runs (kills the fake API by PID and removes T)."

**Submitted by:** performance-reviewer
**Location:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:33`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This verdict covers an inner `timeout` firing on both the -p path (`:95`) and the TTY path (`:85`) while the session process exits on SIGTERM. In both cases the trap killed the fake API and removed T. It does not establish what happens if the session ignores SIGTERM: no `-k` is given, so `timeout` would wait and the outer `timeout 250` becomes the bound. It also does not establish whether the session's process group is reaped when the outer `timeout 250` in run-all.sh fires first; that case was executed, and it leaves the group orphaned (see below).

The trap is set before anything it cleans up exists:

```bash
# runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:31-33
T=$(mktemp -d) || exit 1
SRV=
trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; cd / && rm -rf -- "$T"' EXIT
```

`SRV=$!` is assigned at `:67`. The script has no `set -e` (`:17` is `set -u`), so when `timeout` exits 124, `:100` records the code and the script runs through `:102-106` to its normal exit, which fires the EXIT trap.

Executed with the stand-in for `claude` described in the header, under `QPP_STUB=<scratch>/harness/stub-claude.sh QPP_TIER=user TMPDIR=<scratch>/tmp timeout 60 ./harness/run-probe.sh <case> harness/p0-canary.json harness/p0-cmds.json`, cwd `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/fc25`:
- **Case A, -p path, `QPP_TIMEOUT=3`, started 2026-12-15T20:02:22Z.** run-probe.sh exited 0 after 4s, and `driver.err` reads `driver exit: 124`. Afterwards the TMPDIR was empty, so T was removed, no `fakeapi.py` process remained, and the stand-in's `sleep` PID was gone.
- **Case B, TTY path, `QPP_TTY=1 QPP_TIMEOUT=3`, stdin `/dev/null`, started 20:02:26Z.** run-probe.sh exited 0 after 3s, and `driver.err` reads `tui exit: 124`. T was removed, no fakeapi process remained, and the stand-in was gone.

Beyond the claim, case C ran the outer-timeout order: `timeout 3` around run-probe.sh with `QPP_TIMEOUT=20`, started 20:02:29Z. run-probe.sh exited 124. The EXIT trap still ran on that SIGTERM: T was removed and fakeapi was gone. But `timeout 20`, `driver.py` and the stand-in (PIDs 377489/377490/377491) survived as orphans with PPID 1 in their own process group 377489. The inner `timeout`, which has no `--foreground` on the -p path, makes itself a process-group leader, so the outer timeout's group signal never reaches it (paraphrased, with no quote available because this is coreutils `timeout` behaviour, seen here as the PGID column in the log). With the real binary, a session orphaned this way would keep running against a deleted T until the inner `QPP_TIMEOUT` (default 120s) fired. The orphans were then stopped by PID at 20:02:45Z, and the log shows `all gone`.

**Evidence:** `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:17`, `run-probe.sh.txt:31-33`, `run-probe.sh.txt:66-67`, `run-probe.sh.txt:74-106`, `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:18`. Captured output: /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/fc25/s3-exec.log (exit codes and timestamps per case, as above). The modified copy and the stand-in are /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/fc25/harness/run-probe.sh and /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-edit-deny-untested-cases/review-pass1/fc25/harness/stub-claude.sh.

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- none

### Mostly Accurate
- **Claim 1** (`runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:79-99`): "every other variable dropped" should say "every inherited variable except the explicit list". The TTY path passes the operator's TERM through, and on the -p path `python3 driver.py` adds LC_CTYPE=C.UTF-8. The real binary also runs outside `env -i` as `claude --version` at `run-all.sh.txt:15` and `:45`.
- **Claim 2** (`runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:37-57`): the charset check or code-constant rule covers the runtime paths only. The deny rules and matcher from wiring.json (`mksettings.py.txt:32-36`, `:51`) and the cmds-file contents reach JSON through `json.dump`/`json.dumps` escaping instead. `QPP_PROJECT_TPL` is copied verbatim.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report at that path with a verdict on each of S1-S3.
- Answered: yes. S1 is Mostly accurate, S2 is Mostly accurate and S3 is Verified (S1 and S3 executed with a `sleep` stand-in for `claude`, never the real binary).
- Out of scope: the real binary's own file access inside T; the guard hook's behaviour. Captured output is in the scratch dir, not `docs/reviews/execution-logs/`, because the brief allowed only this report under `docs/reviews/`.
- Escalate: Claim 3's case C. When run-all.sh's outer `timeout 250` fires before the inner one, the trap runs but the driver and `claude` process group is orphaned. It keeps running against a deleted T for up to `QPP_TIMEOUT` (120s by default), because the inner `timeout` runs in its own process group.
- Decisions I made: I read "every other variable dropped" literally, which is why S1 is Mostly accurate; it would be Verified if read as "inherited environment dropped". I counted repo-file and template contents as "values" for S2.
