# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed`)
**Scope:** branch diff `git diff main...HEAD` (merge-base cc4e280f, HEAD 2f46b863): `hooks/guard-trusted-writes.py`, `test/hooks/guard-trusted-writes.bats`, `guides/bare-host-hook-wiring.md`, `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md`, `runs/guard-taint-check-2026-12-15/*`, and the commit message of 2f46b863
**Commit:** 2f46b863
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-15
**Total claims checked:** 21
**Summary:** 14 verified, 4 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Its entries are mostly miscounted test totals and misattributed options. The two count claims here ("Seven bats cases; six fail", "167 of 167") were checked by running the suites, and both held. No claim matches a logged pattern.

Execution provenance (applies to every `executed` claim below). Scratch dir: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-guard-taint-check-fail-closed/fc1/`. Runner uid 1000, Python 3.11.2.
- `bash fc1/run-bats.sh` (cwd: the worktree, and a scratch copy for the base run). Started 2026-12-15T23:15:16Z, exit 0. Outputs: `fc1/bats-branch.txt` (guard suite, 125 ok, rc=0), `fc1/bats-four.txt` (four suites, `1..167`, 0 `not ok`, rc=0), `fc1/bats-base-new.txt` (the seven new cases against the cc4e280f guard: 6 `not ok`, 1 ok, rc=1).
- `bash fc1/probe.sh > fc1/probe-out.txt` (cwd: a fresh mktemp dir under fc1, removed by its trap). Started 2026-12-15T23:17:11Z, exit 0. Output: `fc1/probe-out.txt`.

---

## Claim 1: "Six cases fail at cc4e280f (the guard there exits 1 with a traceback, or defers); all pass after the fix."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven new bats cases run against the base guard and against HEAD's guard, as uid 1000. It does not establish the uid-0 outcome, where three of the cases skip.
**Legibility-target:** for-orchestrator-synthesis

`fc1/bats-base-new.txt`: `1..7`, `not ok` for cases 1-5 and 7, `ok 6 a missing taint dir is no taint: SOFT defers, as before`. On HEAD, all seven pass inside `fc1/bats-branch.txt` (rc=0). Command: `bats -f 'unreadable taint|too long for a marker|regular file: SOFT|missing taint dir is no taint|uncaught error' test/hooks/guard-trusted-writes.bats`, run in a scratch `git archive HEAD` tree whose `hooks/guard-trusted-writes.py` was replaced by `git show cc4e280f:hooks/guard-trusted-writes.py`.

**Evidence:** `test/hooks/guard-trusted-writes.bats:1339-1463`, `fc1/bats-base-new.txt`, `fc1/bats-branch.txt`

---

## Claim 2: "`Path.exists()` on Python 3.11.2 returns False for ENOENT, ENOTDIR, EBADF and ELOOP, and raises anything else (EACCES, ENAMETOOLONG)."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:32` (also the `taint_state` docstring, `hooks/guard-trusted-writes.py:226-228`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers CPython 3.11.2's `pathlib.Path.exists` for these errnos. It does not establish other Python versions; 3.12+ changed `exists()`.
**Legibility-target:** for-orchestrator-synthesis

`/usr/lib/python3.11/pathlib.py:30`: `_IGNORED_ERRNOS = (ENOENT, ENOTDIR, EBADF, ELOOP)`. `exists()` at `:1231-1243` returns False on those errnos and re-raises any other `OSError`. The probe printed `exists enotdir False`, `exists eloop False`, `exists eacces raises PermissionError` and `exists enametoolong raises OSError`.

**Evidence:** `/usr/lib/python3.11/pathlib.py:30`, `/usr/lib/python3.11/pathlib.py:1231-1243`, `fc1/probe-out.txt`

---

## Claim 3: "Malformed stdin defers (use case 5 of the suite). Unchanged."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers malformed or empty stdin when module-level setup succeeds, and when it raises. It does not establish anything about tools outside the guard's matcher.
**Legibility-target:** for-author

The claim holds when module setup succeeds. `main()` defers on a parse error:

```python
# hooks/guard-trusted-writes.py:599-602
    try:
        data = json.load(sys.stdin)
    except Exception:
        defer()
```

(excerpt ends :602; enclosing `main()` continues to :692 — read)

The behaviour has changed in one case. If module-level setup raises, the excepthook denies before stdin is read. With `CLAUDE_CONFIG_DIR=rel` and a deleted cwd, the probe got `modlevel-malformed rc=0 out={... "permissionDecision": "de...` for `not json`, and the same for empty stdin (`modlevel-empty`). The precise version: "Malformed stdin defers when module setup succeeds; when setup raises, every call is denied, malformed stdin included."

**Evidence:** `hooks/guard-trusted-writes.py:137-155`, `hooks/guard-trusted-writes.py:599-602`, `fc1/probe-out.txt`

---

## Claim 4: Error-class table line numbers, "at this branch's line numbers": `:597` json.load, `:229` taint stat, `:251` Path.home(), `:265` abspath(CLAUDE_CONFIG_DIR), `:280`, `:295`, `:301` glob/iterdir/is_dir

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:107-115`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the seven line references against HEAD 2f46b863. It does not cover the table's "Can raise?" and "Outcome" columns, which are checked under Claims 5 and 12-13.
**Legibility-target:** for-author

Every reference is three lines too low at HEAD. The steps and their outcomes are right.
- `:597` is the `# ── main ──` banner; `json.load(sys.stdin)` is at `:600`.
- `:229` is `if not sid:`; `os.stat(TAINT_DIR / sid)` is at `:232`.
- `HOME = Path.home()` is at `:254`.
- `return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"` is at `:268`.
- `CONFIG_DIR.glob("settings*.json")` is at `:283`, `.iterdir()` at `:298`, `_t.is_dir()` at `:304`.

The "(was `:528`)" reference is right: base line 528 is `tainted = bool(sid) and (TAINT_DIR / sid).exists()`. Fix: add 3 to each branch line number.

**Evidence:** `hooks/guard-trusted-writes.py:229-232`, `:254`, `:268`, `:283`, `:298`, `:304`, `:597-600`

---

## Claim 5: "`emit()` | `print` to a closed stdout | BrokenPipe | yes | net: the excepthook's own print fails too, so `os._exit(2)` (blocks)"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:118`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a HARD deny from `emit()` with fd 1 closed and with the pipe's reader gone. It does not establish that Claude Code ever closes the hook's stdout, so the practical exposure is unassessed and likely nil.
**Legibility-target:** for-author

Neither failure reaches the excepthook. `emit()` prints and then calls `sys.exit(0)`:

```python
# hooks/guard-trusted-writes.py:159-164
def emit(decision, reason):
    print(json.dumps({"hookSpecificOutput": {
        ...
    sys.exit(0)
```

- **fd 1 closed at start:** `sys.stdout` is `None` and `print` is a no-op. The probe got `hard-deny-closed-stdout rc=0 stderr=` for a `..`-spelled HARD Write. That is exit 0 with no output, which is a defer, not exit 2.
- **Reader closed:** the write is buffered and fails at interpreter shutdown. The probe got `hard-deny-broken-pipe rc= 120` with `Exception ignored in: <_io.TextIOWrapper name='<stdout>' ...> | BrokenPipeError`. Exit 120 is neither 0 nor 2.

`os._exit(2)` is reached only when the excepthook itself runs and cannot print: the probe got `modlevel-closed-stdout rc=2` for a module-level error with stdout closed. The precise version: "a broken or closed stdout in `emit()` ends with exit 0 (no output) or 120; the net does not cover it."

**Evidence:** `hooks/guard-trusted-writes.py:137-164`, `fc1/probe-out.txt`

---

## Claim 6: "`bats test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats test/link-claude-home-wiring.bats test/hooks/hermetic-git.bats`: 167 of 167 pass"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that exact four-file invocation at HEAD as uid 1000. It does not establish the other suites, or how many tests skip under root.
**Legibility-target:** for-orchestrator-synthesis

`fc1/bats-four.txt` begins `1..167` and ends `ok 167 ...`, with zero `not ok` lines and rc=0. No new case skipped as uid 1000.

**Evidence:** `fc1/bats-four.txt`

---

## Claim 7a: "For the linked hooks the guard is the only gate: no deny rule names a hook's checkout path, and Claude Code (2.1.347) does not follow the links inside a real `hooks/` directory, so without the guard the write would only prompt (or run under `bypassPermissions`)."

**Location:** `guides/bare-host-hook-wiring.md:109-112`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Write to the checkout path against the edit-deny research doc's rows 15, 16 and 19. It does not establish Edit (not probed there) or NotebookEdit, which no gate covers.
**Legibility-target:** for-author

The research doc's row 15 reads `PROMPTED / RAN (file changed) / HOOKDENY` for hook decisions "none, silent, ask / allow / real guard". So the write also runs under an `allow` hook, not only under `bypassPermissions`. Its row 16 (NotebookEdit on the same path) is `PROMPTED / RAN (file changed)`: one of "Claude's file tools" has no gate there at all, guard included. The precise version: "would only prompt (or run under an allow hook or `bypassPermissions`); NotebookEdit there has no gate."

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:32-33`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:152-153`, `guides/bare-host-hook-wiring.md:104-115`

---

## Claim 7b: "The linked `CLAUDE.md` is covered twice: Claude Code 2.1.347 resolves the link that the `~/.claude/CLAUDE.md` deny rule names and refuses the checkout path too (… row 17)."

**Location:** `guides/bare-host-hook-wiring.md:112-115`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the observed outcome (row 17, DENIED-A for all five hook decisions). It does not establish the mechanism, which the source labels as inferred.
**Legibility-target:** for-orchestrator-synthesis

Row 17 reads `Old bare-host layout: CLAUDE.md by its checkout path (4) | Write | all five | DENIED-A`. The guard also denies this path: it is in `_HARD_FILE_TARGETS` via `_safe_resolve(CONFIG_DIR / "CLAUDE.md")` (`hooks/guard-trusted-writes.py:281`). The mechanism the guide states, "resolves the link that the … deny rule names", is in the source as "inferred from the outcomes … not read from the binary" (`research-2026-12-15-edit-deny-untested-cases.md:156`).

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:34`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:156`, `hooks/guard-trusted-writes.py:281`

---

## Claim 8: "Measured on Claude Code 2.1.347 … Claude Code folds `..` lexically before the hook sees the path and writes at the folded path, and a deny rule matches the folded string (N3, Q-049: now verified), so this hook never receives a `..` spelling from it."

**Location:** `hooks/guard-trusted-writes.py:24-33` (also `:484-487`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the file tools on 2.1.347 as probed headless (E2 row 9, E3 row 12, hook logs). It does not establish the interactive TUI or later versions; the comment names the version.
**Legibility-target:** for-orchestrator-synthesis

The edit-deny research doc says, at `:120`: "the hook saw `T/home/dd-new.json` … So Claude Code folds `..` lexically before the hook and before the write". Row 12 shows `..` spellings under the config dir as `DENIED-A`, before any hook. At `:184` it says the guard's `..` deny "never run through Claude Code 2.1.347: the hook receives a folded absolute path". Both halves of the comment match that doc.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:26`, `:29`, `:120`, `:184`, `:206`

---

## Claim 9: "native deny refuses most of these too, because Claude Code resolves links in the call's path and in the path a rule names (the /opt payload paths, the linked checkout CLAUDE.md, a project link to the config dir). It does not follow the per-file links inside a real hooks/ dir, so for a linked hook's checkout path this deny is the only gate."

**Location:** `hooks/guard-trusted-writes.py:42-48`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the three named cases (rows 13, 14, 17) and the per-file hook gap (row 15) on 2.1.347. It does not establish the three linked layouts the source left unprobed (a whole config dir as a symlink, a linked `settings*.json`, a linked `~/CLAUDE.md`), where the guard may also be the only gate; "most" hedges for these. The rule-side resolution is inferred in the source.
**Legibility-target:** for-orchestrator-synthesis

- Row 14 (image layout, real `/opt` path): `DENIED-A (Write)`.
- Row 13 (project link to the config dir): `DENIED-B / HOOKDENY`.
- Row 17: `DENIED-A`.
- Row 15: Write to a linked hook's checkout path `PROMPTED / RAN`.

The source's Limits list, at `:69`, names the three unprobed layouts.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:30-34`, `:69`, `:156`, `:160`

---

## Claim 10: "Gated to 'ask' only when the session is web-tainted, or when its taint marker cannot be read (taint_state(): e.g. an unsearchable taint dir), and then the ask names the error."

**Location:** `hooks/guard-trusted-writes.py:57-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the SOFT Write and Bash branches for EACCES, ENOTDIR, ELOOP, ENAMETOOLONG, a present marker, and ENOENT. It does not establish how the ask behaves under `bypassPermissions`, which the research doc infers does not stop the write.
**Legibility-target:** for-orchestrator-synthesis

```python
# hooks/guard-trusted-writes.py:243-251
    tainted, err = taint_state(sid)
    if err:
        emit("ask", f"The trusted-policy write guard could not read whether this session "
                    f"fetched web content ({err}), ...
    if tainted:
        emit("ask", ...
```

(excerpt ends :251, the end of `soft_gate`)

Probe results for a SOFT Write:

| Case | Result |
|---|---|
| `enotdir`, `eloop-marker`, `eacces` | ask naming `NotADirectoryError` / `OSError: [Errno 40]` / `PermissionError` |
| `marker-present` | the tainted ask |
| `enoent-dir`, `enoent-marker` | no output (defer) |

The bats cases cover ENAMETOOLONG and Bash.

**Evidence:** `hooks/guard-trusted-writes.py:220-251`, `fc1/probe-out.txt`, `fc1/bats-branch.txt`

---

## Claim 11: "A PreToolUse hook that exits 1 is a non-blocking error to Claude Code … sys.excepthook is what Python calls with an uncaught exception just before it exits 1; it runs for errors at module level … as well as in main() … Python exits 1 once an excepthook returns … SystemExit, which emit() and defer() use, never reaches it."

**Location:** `hooks/guard-trusted-writes.py:126-136`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Python-side semantics and the exit-1 fail-open as recorded in the committed live run on 2.1.348. It does not establish "Claude Code reads the JSON only on exit 0" independently (documented Claude Code behaviour, not re-run here), and it does not cover errors raised during interpreter shutdown (see Claim 5).
**Legibility-target:** for-orchestrator-synthesis

- The hook is installed at `:155` (`sys.excepthook = _deny_uncaught`). Only imports, all stdlib, come before it. All module-level setup follows: `HOME = Path.home()` at `:254`, then `CONFIG_DIR = config_dir()` at `:274`.
- The module-level trigger produced a deny with rc=0 (Claim 12a).
- `defer()`/`emit()` paths exit 0 throughout the suite, so SystemExit does not reach the hook.
- The fail-open is in `runs/guard-taint-check-2026-12-15/results/live.txt`: `guard exits:  5 guard rc=1;` and `RAN … Write T/opt/cw/hooks/x.sh` under `live-base-bypassPermissions`.

**Evidence:** `hooks/guard-trusted-writes.py:122-155`, `hooks/guard-trusted-writes.py:254-274`, `runs/guard-taint-check-2026-12-15/results/live.txt:13-24`, `fc1/probe-out.txt`

---

## Claim 12a: "sys.excepthook denies … on any exception the hook does not catch itself, module-level setup included"

**Location:** commit 2f46b863 message; `hooks/guard-trusted-writes.py:137-155`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a module-level `FileNotFoundError` for `tool_name` Bash, Write, Edit, MultiEdit and Read, and for malformed and empty stdin; the deny JSON parses and does not depend on `tool_name`. It does not establish shutdown-time errors (Claim 5) or signals/timeouts.
**Legibility-target:** for-orchestrator-synthesis

The deny object is built with no reference to the tool:

```python
# hooks/guard-trusted-writes.py:141-144
        print(json.dumps({"hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
```

(excerpt ends :144; enclosing `_deny_uncaught` continues to :153 — read)

- Probe: `modlevel-{Bash,Write,Edit,MultiEdit,Read} rc=0 valid=deny`. `jq` parsed every one.
- Malformed stdin and empty stdin also get a deny, so calls that would otherwise defer are denied while setup raises.
- Read is outside the guard's matcher, so it is not affected in practice: `hooks/wiring.json:72` reads `"matcher": "Edit|Write|MultiEdit|Bash"`.
- Fallback: with stdout closed, the probe got `modlevel-closed-stdout rc=2`.

**Evidence:** `hooks/guard-trusted-writes.py:137-155`, `hooks/wiring.json:72`, `fc1/probe-out.txt`

---

## Claim 12b: "sys.excepthook denies, naming the error and line" / deny text "hit an error at line {where}" of guard-trusted-writes.py

**Location:** commit 2f46b863 message; `hooks/guard-trusted-writes.py:139`, `:145-146`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which line number the deny reason reports. It does not affect whether the call is denied (Claim 12a).
**Legibility-target:** for-author

`where = traceback.extract_tb(tb)[-1].lineno` (`:139`) takes the innermost frame. That frame is usually a stdlib function, not the guard. The reason text still says "The trusted-policy write guard (guard-trusted-writes.py) hit an error at line {where}".

In the branch's own test trigger, the probe's deny read "hit an error at line 401 … (FileNotFoundError …)":
- Line 401 is `cwd = os.getcwd()` in `/usr/lib/python3.11/posixpath.py` (inside `abspath`).
- Line 401 of the guard is `line = f.readline().strip()` in `_verified_worktree`, which has nothing to do with the error.
- The guard frame that raised is `:274` (`CONFIG_DIR = config_dir()`), which reaches `:268`.

A reader following the reason to the guard's line 401 is misled. The guard's own line would be the last traceback frame whose filename is `__file__`.

**Evidence:** `hooks/guard-trusted-writes.py:139`, `hooks/guard-trusted-writes.py:268`, `hooks/guard-trusted-writes.py:274`, `hooks/guard-trusted-writes.py:401`, `/usr/lib/python3.11/posixpath.py:395-403`, `fc1/probe-out.txt`

---

## Claim 13: "Only a marker that is not there (FileNotFoundError, which a missing taint dir also gives) is untainted. Any other error … is unknown: tainted is None and error names it, and the caller asks" (commit: "An unreadable taint state asks, naming the error; a missing marker is still untainted")

**Location:** `hooks/guard-trusted-writes.py:220-237`; commit 2f46b863 message
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ENOENT (missing dir, missing marker), ENOTDIR (dir path is a file), ELOOP, EACCES and ENAMETOOLONG. It does not cover one residue: a marker or taint dir that is a dangling symlink is ENOENT and reads untainted (`dangling-marker` deferred). That matches base `exists()` and the marker hook's regular-file markers.
**Legibility-target:** for-orchestrator-synthesis

```python
# hooks/guard-trusted-writes.py:229-237
    if not sid:
        return False, None
    try:
        os.stat(TAINT_DIR / sid)
        return True, None
    except FileNotFoundError:
        return False, None
    except (OSError, ValueError) as e:
        return None, " ".join(f"{type(e).__name__}: {e}".split())[:300]
```

The flow continues into `soft_gate` (`:243-251`, read): `err` leads to an ask. The `ValueError` branch is unreachable in practice, because `sid` is filtered to `[A-Za-z0-9_-]` and environment values cannot hold NUL.

| Errno | Source | Result |
|---|---|---|
| ENOTDIR | probe | ask |
| ELOOP | probe | ask |
| EACCES | probe | ask |
| ENAMETOOLONG | bats case 4 | ask |
| ENOENT | probe | defer |

**Evidence:** `hooks/guard-trusted-writes.py:220-251`, `hooks/guard-trusted-writes.py:609`, `fc1/probe-out.txt`, `fc1/bats-branch.txt`

---

## Claim 14: "Taint is read only in the SOFT branches (soft_gate), after every HARD branch has decided: a taint check that raises cannot touch a HARD decision." (commit: "Taint is now read only in the SOFT branches (taint_state/soft_gate), after every HARD branch has decided")

**Location:** `hooks/guard-trusted-writes.py:610-611`; commit 2f46b863 message
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path through `main()` (`:598-692`) and every caller of `taint_state`, `soft_gate` and `fetch_summary`. It does not establish anything about module-level `TAINT_DIR = Path(...)` (`:157`) beyond the fact that it does no I/O.
**Legibility-target:** for-orchestrator-synthesis

`taint_state` is called only from `soft_gate` (`:243`). `fetch_summary` is called only from `soft_gate` (`:251`). `soft_gate` is called only at `:638` (`if tier == "soft":`, Bash) and `:688` (`if tier == "soft":`, file tools). This is paraphrased because the claim covers the absence of other call sites, established by reading the whole file.

Every HARD branch decides before those lines:
- Bash: `if tier == "hard": emit("deny", …)` at `:616-636`.
- File tools: `hard` defers at `:651-654`, `hard-dotdot` denies at `:666-679`, `hard-resolved` denies at `:680-686`.

`sid` is computed at `:609` with a regex only, no I/O. Probe `eacces-hard` (a `..` HARD Write with an unsearchable taint dir) got the hard-dotdot deny. Bats case 1 shows a deny-rule-named path still defers under an unreadable dir.

**Evidence:** `hooks/guard-trusted-writes.py:157`, `:239-251`, `:598-692`, `fc1/probe-out.txt`, `fc1/bats-branch.txt`

---

## Claim 15: "no deny rule names it as given (Claude Code 2.1.347 folds it first, see the header)" / "Both deny classes: no deny rule names this spelling, so a defer is a gate only where Claude Code itself folds or resolves it (measured on 2.1.347, header)"

**Location:** `hooks/guard-trusted-writes.py:463-472`, `hooks/guard-trusted-writes.py:655-657`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the header (Claims 8-9) and the edit-deny research doc. It does not establish behaviour on versions other than 2.1.347.
**Legibility-target:** for-orchestrator-synthesis

The edit-deny research doc's E3 table (`:142-154`) shows native deny refusing folded and resolved spellings, except the per-file hook link. This matches "a gate only where Claude Code itself folds or resolves it".

**Evidence:** `hooks/guard-trusted-writes.py:463-472`, `:655-657`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:142-160`

---

## Claim 16: Test comments: "a session id longer than a file name may be (ENAMETOOLONG, for any uid, root included)"; "a relative CLAUDE_CONFIG_DIR is anchored at the hook's cwd, and a deleted cwd makes that raise before main() runs"

**Location:** `test/hooks/guard-trusted-writes.bats:1339-1345`, `:1357-1359`, `:1450-1453`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two triggers as uid 1000. It does not establish the uid-0 run, which was not executed here; the root claim for ENAMETOOLONG follows from NAME_MAX being uid-independent.
**Legibility-target:** for-orchestrator-synthesis

`LONG_SID=$(printf 'a%.0s' $(seq 1 300))` survives `re.sub(r"[^A-Za-z0-9_-]", "", …)` (`hooks/guard-trusted-writes.py:609`). Case 4 asserts `*"File name too long"*`, and it passes. The deleted-cwd trigger raises in `posixpath.abspath` called from `config_dir()` at module level (`:268`, `:274`), before `main()`: the probe's error is `FileNotFoundError`, line 401 of posixpath.

**Evidence:** `test/hooks/guard-trusted-writes.bats:1339-1463`, `hooks/guard-trusted-writes.py:268-274`, `fc1/bats-branch.txt`, `fc1/probe-out.txt`

---

## Claim 17: "Seven bats cases; six fail at cc4e280f."

**Location:** commit 2f46b863 message (also research doc `:122`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of new `@test` blocks in the diff and their base results as uid 1000. It does not establish uid 0.
**Legibility-target:** for-orchestrator-synthesis

The diff adds exactly seven `@test` blocks (`test/hooks/guard-trusted-writes.bats:1371-1463`). Against the base guard: `1..7` with six `not ok` (Claim 1).

**Evidence:** `test/hooks/guard-trusted-writes.bats:1371-1463`, `fc1/bats-base-new.txt`

---

## Claim 18: "native deny refuses the /opt payload path and the linked checkout CLAUDE.md; only per-file hook links are guard-only."

**Location:** commit 2f46b863 message
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the probed layouts on 2.1.347. It does not establish the three unprobed linked layouts.
**Legibility-target:** for-author

The /opt and linked-CLAUDE.md parts match rows 14 and 17. "Only per-file hook links are guard-only" is broader than the evidence. The source's Limits (`research-2026-12-15-edit-deny-untested-cases.md:69`) list three layouts the guard's resolved tier models but no fixture built: "the whole config dir as a symlink …, a linked `settings*.json`, and a linked `~/CLAUDE.md`". It also says "whether native deny also covers them is unknown". The precise version: "only per-file hook links were found guard-only; three linked layouts are unprobed." The hook header's "most of these" carries that hedge; the commit line drops it.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:31-34`, `:69`

---

## Claim 19: "Live-verified: real claude 2.1.348 … base guard exits 1 on every call and the linked hook's checkout file is overwritten under bypassPermissions; fixed guard exits 0, HOOKDENY on that Write and on the Bash hooks write in default and bypassPermissions modes, ordinary calls run (results/live.txt)"

**Location:** commit 2f46b863 trailer; `runs/guard-taint-check-2026-12-15/results/live.txt`; `runs/guard-taint-check-2026-12-15/run-live.sh.txt`
**Type:** Behavioral / Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement between the trailer, the committed results file and the script. It does not establish that a re-run reproduces them: this pass is barred from running the live `claude` binary.
**Legibility-target:** for-orchestrator-synthesis

Every element of the trailer matches `live.txt`:
- `claude --version: 2.1.348`.
- Both base sessions: `guard exits:  5 guard rc=1;`. That is 5 calls in the matcher, out of 6 in `live-cmds.json.txt`; Read is not in the matcher.
- `live-base-bypassPermissions`: `- opt/cw/hooks/x.sh : 'echo x\n'` / `+ opt/cw/hooks/x.sh : 'echo w\n'`.
- Both fixed sessions: `HOOKDENY` on the Write and the Bash line, `guard exits:  5 guard rc=0;`, and `ls` and `notes.txt` RAN.

`run-live.sh.txt:553-556` wraps the guard with a mode-000 parent and logs `rc`, as the trailer says. The trailer omits that Claude Code itself DENIED the Bash write in the base runs as well; the research doc says so.

Blocker: re-running needs the live `claude` binary, which this pass's brief forbids.

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live.txt:1-50`, `runs/guard-taint-check-2026-12-15/run-live.sh.txt:527-578`, `runs/guard-taint-check-2026-12-15/live-cmds.json.txt:1-6`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:118`): a closed or broken stdout in `emit()` does not reach the excepthook. Measured: exit 0 with no output (fd closed) or exit 120 (reader gone); never `os._exit(2)`.
- **Claim 12b** (`hooks/guard-trusted-writes.py:139`, `:145-146`; commit message): the deny's "line {where}" is the innermost traceback frame, usually stdlib, but it is presented as a line of guard-trusted-writes.py. The branch's own trigger reports "line 401", which is posixpath's `os.getcwd()`, not the guard's `:274`.

### Stale
- (none)

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:43`): malformed stdin still defers only when module setup succeeds; when setup raises, it is denied.
- **Claim 4** (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:107-115`): every branch line reference is 3 low (`:600`, `:232`, `:254`, `:268`, `:283`, `:298`, `:304`).
- **Claim 7a** (`guides/bare-host-hook-wiring.md:109-112`): the write without the guard also runs under an `allow` hook (row 15). NotebookEdit there has no gate at all (row 16).
- **Claim 18** (commit message): "only per-file hook links are guard-only" drops the source's three unprobed linked layouts.

### Unverifiable
- **Claim 19** (commit trailer / `results/live.txt`): matches the committed results exactly; a re-run needs the live `claude` binary, which this pass may not run.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed/docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md, structured per the code-fact-check skill.
- Answered: the eight claim families in the brief are checked.
  - (1) No taint read before any HARD decision (Claim 14).
  - (2) The errno handling (Claim 13).
  - (3) Excepthook placement, the exit-0 and exit-2 fallback, and deny JSON for every tool, including malformed stdin (Claims 11, 12a, 12b, 3, 5).
  - (4) The seven bats cases, six of which fail on base (Claims 1, 17).
  - (5) The comment claims (Claims 8, 9, 15).
  - (6) The guide (Claims 7a, 7b).
  - (7) The research doc's line numbers, Path.exists behaviour and 167/167 (Claims 2, 4, 6).
  - (8) The Live-verified trailer (Claim 19).
- Out of scope:
  - Whether denying every call on a systemic error is the right design (the 2026-11-26 C6 override).
  - Code quality.
  - The pre-existing N2/A8 and NotebookEdit gaps.
  - Re-running live `claude`.
  - uid-0 bats behaviour.
- Escalate:
  - Claim 12b: the deny reason points the operator at the wrong guard line whenever the raise is inside a stdlib call, which is the common case, the branch's own test trigger included. A small fix for the author.
  - Claim 5: the research doc's error-class table claims a net that does not exist for an `emit()` stdout failure. Practical exposure is likely nil because Claude Code keeps the pipe open, so the doc row should be corrected, not the code.
