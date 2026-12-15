# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed`)
**Scope:** loop-pass range `git diff 2f46b863..7a0d3425` excluding `docs/reviews/`: `hooks/guard-trusted-writes.py`, `test/hooks/guard-trusted-writes.bats`, `guides/bare-host-hook-wiring.md`, `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md`, `runs/guard-taint-check-2026-12-15/results/live-pass1.txt`, and the commit message of 7a0d3425
**Commit:** 7a0d3425
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-15
**Total claims checked:** 18
**Summary:** 17 verified, 0 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Its entries are mostly miscounted test totals and misattributed options. The count claims here ("168 of 168", "Both new assertions fail on 2f46b863") were checked by running the suites, and both held. No claim matches a logged pattern.

Execution provenance (applies to every `executed` claim below). Scratch dir: `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-guard-taint-check-fail-closed/fc2/` (call it `fc2/`). Runner uid 1000, Python 3.11.2. Captured outputs are under `fc2/logs/`.
- `bash fc2/probe.sh <worktree>` (cwd: a fresh mktemp dir, removed at the end). Started 2026-12-15T23:31:16Z, exit 0. Output: `fc2/logs/probe-out.txt`. HOME, CLAUDE_CONFIG_DIR and CC_WEB_TAINT_DIR all point into the temp dir; the guard is a copy of the HEAD file, run by absolute path, relative path (`../g.py`), symlink and relative symlink.
- `bash fc2/suites.sh` (cwd: the worktree; then a `git archive 2f46b863` tree with HEAD's bats file copied in). Started 2026-12-15T23:31:50Z, exit 0. Outputs: `fc2/logs/suites-out.txt`, `fc2/logs/bats-head.txt` (four suites, `ok 168`, no `not ok`, rc=0), `fc2/logs/bats-old.txt` (the two new assertions against the 2f46b863 guard: both `not ok`, rc=1).
- `bash fc2/ctrl.sh` (cwd: a fresh mktemp dir). Loads the guard with `runpy.run_path(..., run_name="probe")` (main() does not run) and calls `_deny_uncaught` on a `RuntimeError` holding ESC, `\n`, U+202E, U+2028, U+200B and `\t`. Exit 0. Output: `fc2/logs/ctrl-out.txt`.
- `bash fc2/emit.sh` (cwd: a fresh mktemp dir). A HARD Bash deny with stdout closed (`>&-`), then three runs piped to `true`. Exit 0. Output: `fc2/logs/emit-out.txt`. (A first version that opened a FIFO hung and was stopped by its task id; no process from it remained.)

---

## Claim 1: "Malformed stdin defers (use case 5 of the suite), when module-level setup succeeded; if that setup raises, the excepthook denies every call, malformed stdin included. Since review pass 1 only a `ValueError` from `json.load` (a malformed document) defers; a `RecursionError` on deeply nested, well-formed input denies"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:37`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the defer/deny outcome for non-JSON, empty, BOM-prefixed and non-UTF-8 stdin (UTF-8 and C locale), deeply nested well-formed stdin, and a module-level error; it does not establish MemoryError behaviour (not triggered), and it does not mention that a closed stdin, which used to defer, now denies (see Claim 14).

The guard's parse is:

```python
# hooks/guard-trusted-writes.py:611-614
    try:
        data = json.load(sys.stdin)
    except ValueError:
        defer()
```

(excerpt ends :614; enclosing main() continues to the end of the file, read.) In `fc2/logs/probe-out.txt`, empty stdin, `\xff\xfe{bad`, a lone `\xff`, a UTF-8 BOM before a HARD Bash payload, and non-UTF-8 under `LC_ALL=C` each give `rc=0` with empty stdout and stderr (defer). Deeply nested input gives a deny naming `RecursionError` at line 612. The module-level case (relative `CLAUDE_CONFIG_DIR`, deleted cwd) denies at line 276 before stdin is read, so malformed stdin is denied there too: paraphrased — no quote available because main() is never reached on that path, so the evidence is the absence of any stdin handling before the excepthook fires (`fc2/logs/probe-out.txt`, "mod-err abs").

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `hooks/guard-trusted-writes.py:606-614`, `fc2/logs/probe-out.txt`

---

## Claim 2: The error-class table's line numbers (`:612`, `:240`, `:262`, `:276`, `:291`, `:306`, `:312`) "at this branch's line numbers (as of review pass 1's fix)"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:101-109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each cited line in the guard at 7a0d3425 holds the named step; it does not re-verify the "Can raise?" column beyond the rows checked in Claims 3 and 4.

At 7a0d3425: `:612` `data = json.load(sys.stdin)`; `:240` `os.stat(TAINT_DIR / sid)`; `:262` `HOME = Path.home()`; `:276` `return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"`; `:291` `_settings_names = {q.name for q in CONFIG_DIR.glob("settings*.json")}`; `:306` `_hook_entries = list((CONFIG_DIR / "hooks").iterdir())`; `:312` `(_HARD_DIR_TARGETS if _t.is_dir() else _HARD_FILE_TARGETS).add(_t)`. Each sits in the try block the table describes (`:290-293`, `:305-308`, `:310-314` read).

**Legibility-target:** for-author
**Evidence:** `hooks/guard-trusted-writes.py:240`, `:262`, `:276`, `:291`, `:306`, `:312`, `:612`

---

## Claim 3: "`:612` | `json.load(sys.stdin)` | `ValueError` caught; ... malformed input defers (by design); anything else now reaches the net and denies; tested ("deeply nested stdin …")"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:105`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers RecursionError (from both a deep extra key and a bare deep array) and AttributeError (closed stdin) reaching the excepthook and denying; it does not establish the MemoryError path, which was not triggered.

`fc2/logs/probe-out.txt`: "deep abs", "deep rel", "deep sym-rel" and "deep bare array" all print `"permissionDecision": "deny"` with `hit an error at line 612 ... (RecursionError: maximum recursion depth exceeded while decoding a JSON array from a unicode string)`. The named test exists and passes on HEAD (`fc2/logs/bats-head.txt`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `hooks/guard-trusted-writes.py:611-614`, `test/hooks/guard-trusted-writes.bats:1471-1481`, `fc2/logs/probe-out.txt`, `fc2/logs/bats-head.txt`

---

## Claim 4: "`emit()` ... measured in review pass 1, a closed stdout exits 0 with no output and a broken pipe exits 120 at interpreter shutdown, neither of which blocks ... `os._exit(2)` applies only when the excepthook's own print fails"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:112`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit codes of a HARD Bash deny with stdout closed and with stdout piped to an exited reader; it does not establish the claim "Claude Code keeps the pipe open while it waits for the hook" (a Claude Code property, not checked).

```python
# hooks/guard-trusted-writes.py:162-167
def emit(decision, reason):
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": decision,
        "permissionDecisionReason": reason}}))
    sys.exit(0)
```

`fc2/logs/emit-out.txt`: `closed stdout rc=0 stderr=` (empty), and three runs of `broken pipe rc=120 stderr=Exception ignored in: <_io.TextIOWrapper name='<stdout>' ...> BrokenPipeError`. The `os._exit(2)` is inside `_deny_uncaught`'s `except BaseException` only (`hooks/guard-trusted-writes.py:155-156`: `except BaseException:` / `os._exit(2)`).

**Legibility-target:** for-author
**Evidence:** `hooks/guard-trusted-writes.py:141-157`, `:162-167`, `fc2/logs/emit-out.txt`

---

## Claim 5: "R1: the excepthook named the innermost frame's line, usually a stdlib file's (`posixpath.py:401` for the suite's trigger) ... Fails on 2f46b863 ("line 401: f.readline()")."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:175`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old guard's line attribution for the suite's deleted-cwd trigger on Python 3.11.2; it does not establish which stdlib line other Python versions would name.

`/usr/lib/python3.11/posixpath.py:401` is `cwd = os.getcwd()` inside `abspath`. `fc2/logs/bats-old.txt` (HEAD's test against the 2f46b863 guard): `not ok 1 an uncaught error denies and names it, even before main() runs` with `# line 401:             line = f.readline().strip()`, i.e. the old reason named 401 and the guard's own line 401 is unrelated code.

**Legibility-target:** for-author
**Evidence:** `/usr/lib/python3.11/posixpath.py:401`, `fc2/logs/bats-old.txt`

---

## Claim 6: "A1 ... The clause is now `except ValueError` (`JSONDecodeError`, `UnicodeDecodeError`); anything else reaches the excepthook and denies. New case "deeply nested stdin …" fails on 2f46b863."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:176`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the except clause, that both decode errors are ValueError subclasses (CPython 3.11: `json.JSONDecodeError(ValueError)`, `UnicodeDecodeError(UnicodeError(ValueError))`), and the new case failing on 2f46b863; it does not establish the reachability caveats in the same bullet (Claude Code forwarding unknown keys; the harness driver's limits), which were not checked.

`hooks/guard-trusted-writes.py:613`: `except ValueError:`. `fc2/logs/bats-old.txt`: `not ok 2 deeply nested stdin that json.load cannot parse (RecursionError) denies a HARD Bash write` failing at `assert_decision deny`. Non-UTF-8 input deferring (Claim 1) is the observed UnicodeDecodeError path.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `hooks/guard-trusted-writes.py:611-614`, `fc2/logs/bats-old.txt`, `fc2/logs/probe-out.txt`

---

## Claim 7: "`runs/guard-taint-check-2026-12-15/results/live-pass1.txt` has the same rows as `results/live.txt`: the fixed guard exits 0 on every call, HOOKDENY on the linked hook's checkout Write and on the Bash hooks write in both modes, ordinary calls ran."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:183`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of the two committed result files; it does not re-run the live harness (the live `claude` binary is out of bounds for this pass).

`diff results/live.txt results/live-pass1.txt` differs only in four `rm: cannot remove '…/locked'` lines (path prefix `W/tmp/T` vs `T`). `live-pass1.txt` shows `guard exits:  5 guard rc=0;` for both fixed runs, `HOOKDENY ... | Write T/opt/cw/hooks/x.sh` and `HOOKDENY ... | echo x > ~/.claude/hooks/a.sh` in `live-fixed-default` and `live-fixed-bypassPermissions`, and `RAN ... | ls` / `RAN ... | Write T/proj/notes.txt`.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `runs/guard-taint-check-2026-12-15/results/live-pass1.txt:23-48`, `runs/guard-taint-check-2026-12-15/results/live.txt`

---

## Claim 8: "Tests after pass 1: the four suites, 168 of 168" (and the commit message's "Four suites 168/168")

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bats test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats test/link-claude-home-wiring.bats test/hooks/hermetic-git.bats` (the set the doc names at `:166`) at 7a0d3425 as uid 1000; it does not re-run `scripts/hermeticity-lint`.

`fc2/logs/suites-out.txt`: `four suites rc=0`, last line `ok 168 live-verify-gate.bats: the -F cases pass with a blank in the temp root's path`, 168 `ok` lines, no `not ok`. 167 → 168 matches one new `@test` (the other new assertion is inside an existing case).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `fc2/logs/suites-out.txt`, `fc2/logs/bats-head.txt`

---

## Claim 9: "... so without the guard the write would only prompt (or run under `bypassPermissions`, or under another hook's `allow`). NotebookEdit on that path is not gated at all: the guard's matcher leaves it out, so it prompts or runs as above (`docs/working/research-2026-12-15-edit-deny-untested-cases.md`, rows 15-16)."

**Location:** `guides/bare-host-hook-wiring.md:111-114`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wiring matcher and the cited research rows (Claude Code 2.1.347 measurements); it does not re-measure Claude Code, and "or under another hook's allow" is backed by row 15's allow-hook run with no guard wired.

`hooks/wiring.json:72`: `"matcher": "Edit|Write|MultiEdit|Bash",` for `python3 {{CLAUDE_DIR}}/hooks/guard-trusted-writes.py` (`:76`), so NotebookEdit is not routed to the guard. `git show main:docs/working/research-2026-12-15-edit-deny-untested-cases.md`, row 15: `Old bare-host layout: a per-file-linked hook by its checkout path (4) | Write | none, silent, ask / allow / real guard | **PROMPTED / RAN (file changed) / HOOKDENY**`; row 16: `Same, notebook (4) | NotebookEdit | none, silent, ask, real guard / allow | **PROMPTED / RAN (file changed)**`.

**Legibility-target:** for-author
**Evidence:** `hooks/wiring.json:70-79`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:32-33` (main)

---

## Claim 10: "The line named is the last frame in this file (the innermost frame is often a stdlib one, e.g. posixpath.py)"

**Location:** `hooks/guard-trusted-writes.py:136-137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers module-level (line 276) and main()-time (line 612) errors with the guard run by absolute path, relative path, symlink and relative symlink; it does not cover a relative script path with a deleted cwd, where Python fails during import before the excepthook is installed (pre-existing, exit 1; the wiring passes an absolute path, `hooks/wiring.json:76`).

```python
# hooks/guard-trusted-writes.py:141-143
def _deny_uncaught(exc_type, exc, tb):
    try:
        own = [f.lineno for f in traceback.extract_tb(tb) if f.filename == __file__]
        where = own[-1] if own else "?"
```

(excerpt ends :144; enclosing `_deny_uncaught` continues to :157 — read.) `fc2/logs/probe-out.txt`: "mod-err abs", "mod-err sym", "mod-err symrel" all name `line 276` (`os.path.abspath(cfg)`); "deep abs", "deep rel", "deep sym-rel" all name `line 612`. "mod-err rel" (`python3 ../g.py` from a deleted cwd) exits 1 with a traceback ending in `File "../g.py", line 122` / importlib frames: the hook never ran its own code.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `hooks/guard-trusted-writes.py:141-157`, `fc2/logs/probe-out.txt`

---

## Claim 11: "control and format characters are dropped from the error text, as _clean() does below (which may not be defined yet when a module-level error lands here)"

**Location:** `hooks/guard-trusted-writes.py:137-139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the category set (identical to `_STRIP_CATS`), replacement of each such character by a space then whitespace collapse, and `_clean` being defined after the hook is installed; it does not establish identical output to `_clean()` (the hook cuts at 300 chars with no ellipsis, `_clean` at 200 with `…`).

```python
# hooks/guard-trusted-writes.py:145-147
        what = "".join(" " if unicodedata.category(c) in ("Cc", "Cf", "Zl", "Zp") else c
                       for c in f"{exc_type.__name__}: {exc}")
        what = " ".join(what.split())[:300]
```

```python
# hooks/guard-trusted-writes.py:186-189
_STRIP_CATS = {"Cc", "Cf", "Zl", "Zp"}   # same set as web-taint-mark.py's clean()

def _clean(s, limit=200) -> str:
    s = "".join(" " if unicodedata.category(c) in _STRIP_CATS else c for c in str(s))
```

(excerpt ends :189; `_clean` continues to :191 — read.) `sys.excepthook = _deny_uncaught` is at `:159`, before `_clean` at `:188`. `fc2/logs/ctrl-out.txt`, input `"a\x1b[31mb\nc‮d e​f\tg"`: the reason reads `(RuntimeError: a [31mb c d e f g)`. "Dropped" means replaced by a space and collapsed, which is what `_clean` does too.

**Legibility-target:** for-author
**Evidence:** `hooks/guard-trusted-writes.py:145-147`, `:159`, `:186-191`, `fc2/logs/ctrl-out.txt`

---

## Claim 12: "Frames are matched on __file__ as given, not an abspath, which itself can raise."

**Location:** `hooks/guard-trusted-writes.py:140-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Python 3.11.2 run as `python3 <path>` (absolute, relative, symlink) and via `runpy.run_path`, in which `FrameSummary.filename` equals `__file__`; it does not establish other interpreters or launch modes (e.g. a zipapp or `-m`).

`fc2/logs/probe-out.txt` §1c: for `python3 ../f.py` both `__file__` and the traceback filename are `/tmp/.../sub/../f.py` (Python 3.9+ joins the cwd but does not normalise); for the symlink both are `.../sub/../flink.py`; for `runpy.run_path('../f.py')` both are `../f.py`. `"?"` appeared only when the exception was raised outside the guard's file (`fc2/logs/ctrl-out.txt`, `hit an error at line ?`); it did not appear for any error the guard itself raised. `abspath` raising is shown by the line-276 case (`FileNotFoundError` from `os.getcwd()`).

**Legibility-target:** for-author
**Evidence:** `hooks/guard-trusted-writes.py:143`, `fc2/logs/probe-out.txt`, `fc2/logs/ctrl-out.txt`

---

## Claim 13a: Deny reason "Every Bash, Edit and Write call will be refused the same way until the cause is fixed outside this session ...; retrying here will not help." (module-level errors)

**Location:** `hooks/guard-trusted-writes.py:151-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers errors raised during module-level setup (e.g. `:276`), which fire before any input is read, so every call the guard is matched on is denied; it does not establish anything for errors raised inside main() (Claim 13b). MultiEdit, also in the matcher, is denied the same way though not named.

The "mod-err" rows in `fc2/logs/probe-out.txt` deny an ordinary `ls` payload; paraphrased — no quote available because the property is that main() is never reached when module setup raises (the module-level statements at `:262`-`:314` run unconditionally before `if __name__ == "__main__": main()`).

**Legibility-target:** for-author
**Evidence:** `hooks/guard-trusted-writes.py:262-314`, `fc2/logs/probe-out.txt`

---

## Claim 13b: The same reason text, as emitted for errors raised inside main() (RecursionError on one payload, closed stdin)

**Location:** `hooks/guard-trusted-writes.py:151-154`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main()-time errors reached via `json.load` (RecursionError, AttributeError); it does not establish whether any other main()-time error is persistent across calls.

`_deny_uncaught` has one fixed reason for every uncaught exception:

```python
# hooks/guard-trusted-writes.py:149-154
                f"line {where} before it could judge this call ({what}), so it refuses the "
                "call rather than let it through unchecked. Every Bash, Edit and Write call "
                "will be refused the same way until the cause is fixed outside this session "
                "(for example the HOME or CLAUDE_CONFIG_DIR setting, or a working directory "
                "that no longer exists); retrying here will not help."}}))
```

(excerpt starts mid-call at :149; enclosing `_deny_uncaught` runs :141-157 — read.) Since 7a0d3425, a RecursionError on one deeply nested payload reaches it (`fc2/logs/probe-out.txt`: "deep ls (no HARD)" and "deep abs" deny with this text naming `line 612`), while in the same environment the next ordinary payload is judged normally ("not json", "empty stdin" defer; the HARD BOM-free payload gets the normal Bash-write deny). The cause is the single call's input, not HOME, CLAUDE_CONFIG_DIR or the cwd, and a retry with normal input succeeds. A reader acting on the text would look for a session-wide misconfiguration that is not there.

**Legibility-target:** for-author
**Evidence:** `hooks/guard-trusted-writes.py:141-157`, `:611-614`, `fc2/logs/probe-out.txt`

---

## Claim 14: "Only a malformed document defers (JSONDecodeError and UnicodeDecodeError are both ValueError). Anything else json.load raises, e.g. RecursionError on deeply nested but well-formed input, which could carry a HARD-tier write, goes to _deny_uncaught (H2)."

**Location:** `hooks/guard-trusted-writes.py:607-610`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the except clause, both subclass relations, and RecursionError and AttributeError reaching the excepthook; it does not flag as wrong that a closed stdin (`sys.stdin is None`, AttributeError), which deferred before this commit, now denies. That change is consistent with the comment but not named in it or in the research doc. Stdin that is a directory never reaches the guard (Python aborts in `init_sys_streams`, exit 1), unchanged.

```python
# hooks/guard-trusted-writes.py:606-614
def main():
    # Only a malformed document defers (JSONDecodeError and UnicodeDecodeError are
    # both ValueError). Anything else json.load raises, e.g. RecursionError on
    # deeply nested but well-formed input, which could carry a HARD-tier write,
    # goes to _deny_uncaught (H2).
    try:
        data = json.load(sys.stdin)
    except ValueError:
        defer()
```

(excerpt ends :614; main() continues to the end of the file — read.) `fc2/logs/probe-out.txt`: "closed stdin (0<&-)" denies with `line 612 ... (AttributeError: 'NoneType' object has no attribute 'read')`; "stdin is a directory" gives `rc=1`, `Fatal Python error: init_sys_streams: <stdin> is a directory`. The five existing "Malformed input" bats cases (`test/hooks/guard-trusted-writes.bats:1485-1508`) still pass (`fc2/logs/bats-head.txt`).

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `hooks/guard-trusted-writes.py:606-620`, `test/hooks/guard-trusted-writes.bats:1483-1508`, `fc2/logs/probe-out.txt`, `fc2/logs/bats-head.txt`

---

## Claim 15: "The line named is the guard's own innermost frame (the abspath call in config_dir()), not the innermost stdlib frame (posixpath.py's getcwd)."

**Location:** `test/hooks/guard-trusted-writes.bats:1463-1464`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite's deleted-cwd trigger; it does not establish attribution for other module-level errors (e.g. `Path.home()` at `:262`, not built in the suite).

`hooks/guard-trusted-writes.py:276` is `return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"` in `config_dir()`, and `posixpath.py:401` is `cwd = os.getcwd()`. The test passes on HEAD and fails on 2f46b863 with `line 401` (`fc2/logs/bats-old.txt`).

**Legibility-target:** for-author
**Evidence:** `test/hooks/guard-trusted-writes.bats:1452-1469`, `hooks/guard-trusted-writes.py:276`, `fc2/logs/bats-old.txt`

---

## Claim 16: "Both new assertions fail on 2f46b863."

**Location:** commit 7a0d3425 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line-number assertion in "an uncaught error denies …" and the new "deeply nested stdin …" case, run from HEAD's bats file against the 2f46b863 guard; it does not establish that the line-number assertion is the step that fails first (it is: the earlier assertions in that case passed on 2f46b863 per pass 1).

`fc2/logs/bats-old.txt`: `1..2`, `not ok 1 ... (in test file ..., line 1468)` on the `os.path.abspath(cfg)` check, `not ok 2 ... assert_decision deny' failed`.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `fc2/logs/bats-old.txt`, `fc2/suites.sh`

---

## Claim 17: "Live-verified: real claude 2.1.348 ... base cc4e280f against this tree: fixed guard exits 0 on every call, HOOKDENY on the linked hook's checkout Write and the Bash hooks write in default and bypassPermissions modes, ordinary calls run; base exits 1 and the checkout file is overwritten under bypassPermissions (runs/guard-taint-check-2026-12-15/results/live-pass1.txt)"

**Location:** commit 7a0d3425 message (trailer)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between the trailer and the committed result file; it does not re-run the live harness.

`live-pass1.txt`: `claude --version: 2.1.348 (Claude Code)`; base runs `guard exits:  5 guard rc=1;`, and `live-base-bypassPermissions` shows `RAN ... | Write T/opt/cw/hooks/x.sh` with `- opt/cw/hooks/x.sh : 'echo x\n'` / `+ opt/cw/hooks/x.sh : 'echo w\n'`; fixed runs `guard rc=0` with the HOOKDENY rows and RAN rows quoted in Claim 7.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `runs/guard-taint-check-2026-12-15/results/live-pass1.txt:1-50`

---

## Claims Requiring Attention

### Incorrect
- **Claim 13b** (`hooks/guard-trusted-writes.py:151-154`): the excepthook's single reason says every Bash, Edit and Write call will be refused until fixed outside the session and that retrying will not help. Since 7a0d3425 routes main()-time `json.load` errors (RecursionError on one payload, closed stdin) to it, that is false for those: only that call is affected. The text holds for module-level errors only.

### Stale
- None.

### Mostly Accurate
- None.

### Unverifiable
- None.

Residue named in Verified scopes, not defects in the claims: a closed stdin now denies where it deferred before 7a0d3425 (Claim 14; unnamed in the research doc's invariant line); a relative script path with a deleted cwd fails in Python's import machinery before the excepthook is installed (Claim 10; pre-existing, and the wiring uses an absolute path).

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed/docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md (overwrite the pass-1 report in place), structured per the code-fact-check skill.
- Answered: the seven claim families in the brief.
  - (1) `__file__` matching and line attribution, absolute/relative/symlink, `?` in practice (Claims 10, 12, 15).
  - (2) The control/format set against `_STRIP_CATS` (Claim 11).
  - (3) The ValueError clause and the malformed-input cases: non-UTF-8, empty, closed, BOM, directory (Claims 1, 6, 14).
  - (4) The commit message's counts and Live-verified trailer (Claims 8, 16, 17).
  - (5) The research doc's Review-fix loop section and table rows (Claims 2-7).
  - (6) The guide sentence and wiring matcher (Claim 9).
  - (7) The deny reason's "every call" wording for module-level vs main()-time errors (Claims 13a, 13b).
- Out of scope: whether deny-on-closed-stdin is the desired behaviour; reachability of deep-nesting payloads through Claude Code; MemoryError on huge input; C3 (deferred).
- Escalate: Claim 13b. The reason text was rewritten in this commit (C4), and A1 widened the errors that reach it in the same commit, so the new wording is wrong on a path the same commit added. Fixing it means a reason that depends on where the error was raised (module level or main()), or wording that holds for both.
