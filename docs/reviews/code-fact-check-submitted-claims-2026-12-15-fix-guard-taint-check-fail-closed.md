Commit: f86c1569

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-15-guard-taint-check-fail-closed, branch fix/guard-taint-check-fail-closed)
**Scope:** Submitted claims 11-15 only (Stage 2.5 endorsement verification), checked against `git archive f86c1569` extracted to the reviewer's scratch dir; no harvested claims
**Checked:** 2026-12-15
**Total claims checked:** 5
**Summary:** 4 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Environment for every executed verdict: CPython 3.11.2, Linux (WSL2), uid 1000 (not root, so a mode-000 dir blocks search), load average 3-5 during the timing runs. Captured outputs live in `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-guard-taint-check-fail-closed/sub/` (called `$S` below). The probe scripts are in the same directory: `probe.py`, `inject.py` with `inject-run.sh`, `bench.py`, `bench2.py` with `memlaunch.py`, and `bench3.py`. The base guard is `git show cc4e280f:hooks/guard-trusted-writes.py`, saved as `$S/base-guard.py.txt`. No match against `docs/reviews/hallucination-patterns.md`: none of its 11 entries is about hook exit codes, excepthooks or stdin parsing.

---

## Submitted Claims

## Claim 11: "The SOFT ask on an unreadable taint state is reached on both SOFT branches, by Bash and by the file tools (Write), naming the error."

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:665`, `hooks/guard-trusted-writes.py:715`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both `soft_gate` call sites (Bash tier "soft" and file-tool tier "soft") under three taint-read errors: PermissionError from a mode-000 parent, ENAMETOOLONG from a 300-char session id, and ENOTDIR from a taint dir path that is a regular file. Each asks on exit 0 and puts the exception's type and message in the reason. It does not establish: ELOOP or other errnos (not run, though the same `except (OSError, ValueError)` handles them); the empty-session-id case, where `taint_state` returns untainted with no read and so no ask (`:247-248`, rubric C3, deferred); a relative or empty `CC_WEB_TAINT_DIR` (C3); MultiEdit/Edit (only Write was run, but all three share the branch at `:669`); or how Claude Code displays the ask.

Both SOFT branches call `soft_gate`, which asks first when `taint_state` returns an error:

```python
# hooks/guard-trusted-writes.py:257-269
def soft_gate(sid: str, what: str, review: str):
    ...
    tainted, err = taint_state(sid)
    if err:
        emit("ask", f"The trusted-policy write guard could not read whether this session "
                    f"fetched web content ({err}), and {what}. ...
```

```python
# hooks/guard-trusted-writes.py:249-255
    try:
        os.stat(TAINT_DIR / sid)
        return True, None
    except FileNotFoundError:
        return False, None
    except (OSError, ValueError) as e:
        return None, _clean(f"{type(e).__name__}: {e}", 300)
```

Call sites: `hooks/guard-trusted-writes.py:664-666` (`if tier == "soft": soft_gate(sid, "this Bash command writes to a trusted-policy file", ...)`, then `defer()` at `:667`) and `hooks/guard-trusted-writes.py:714-717` (`if tier == "soft": soft_gate(sid, f"this write targets a trusted-policy file ({name})", ...)`, then `defer()`). The enclosing `main()` (`:616-719`) was read in full.

Execution: `timeout 300 python3 -I $S/probe.py <tree>/hooks/guard-trusted-writes.py $S/base-guard.py.txt <tmpdir>`, run in a fresh `mktemp -d` under `$S` at 2026-12-16T00:02:05Z UTC, exit 0. Results:
- Bash `echo x > CLAUDE.md` with the parent at mode 000: rc=0, `ask`, reason `could not read ... (PermissionError: [Errno 13] Permission denied: '.../locked/taint/sess1'), and this Bash command writes to a trusted-policy file`.
- Write to `$HOME/proj/.claude/skills/s/SKILL.md` and to `$HOME/proj/CLAUDE.md` with the parent at mode 000: rc=0, `ask`, PermissionError named.
- Bash and Write with a 300-char sid: `ask`, `OSError: [Errno 36] File name too long` named.
- Bash `echo x > AGENTS.md` with the taint dir path a regular file: `ask`, `NotADirectoryError` named.

The extracted tree's bats cases agree: `bats --filter '...' test/hooks/guard-trusted-writes.bats`, cwd `$S/tree`, at 2026-12-16T00:04:19Z, exit 0, 9/9 ok, including "unreadable taint dir: a SOFT write asks and names the error, by Bash and by Write".

**Evidence:** `hooks/guard-trusted-writes.py:238-269`, `hooks/guard-trusted-writes.py:616-719`, `test/hooks/guard-trusted-writes.bats:1391-1442`, `$S/probe-11-13.log`, `$S/bats-subset.log`

---

## Claim 12: "No taint read happens before any HARD branch decides."

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:616-719` (`main()`), `hooks/guard-trusted-writes.py:238-269` (`taint_state` / `soft_gate`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every read of the taint dir or marker: the `os.stat` in `taint_state` and the open in `fetch_summary`. Both are reachable only through `soft_gate`, and `soft_gate` is called only after the HARD branches of both the Bash path and the file-tool path have emitted or deferred. Under an unsearchable taint dir and an over-long sid, every HARD class still decides on exit 0. It does not establish that HARD decisions are free of other filesystem I/O: the module-level config-dir `glob`, the hooks `iterdir`, `resolve()` and the worktree checks all run before or during classification, but they read the config dir or the target path, not the taint state. It also does not cover tools outside the matcher, such as NotebookEdit (out of scope by prior decision).

Static: a grep for `TAINT_DIR|taint_state(|soft_gate(|fetch_summary(` finds only the module-level `TAINT_DIR = Path(os.environ.get("CC_WEB_TAINT_DIR", "/tmp/cc-web-taint"))` (`hooks/guard-trusted-writes.py:175`), which builds a path and does no I/O, plus the definitions, uses inside `soft_gate` (`:261`, `:266`, `:269`) and the two call sites `:665` and `:715`. In `main()` the HARD branches come first: Bash `if tier == "hard": emit("deny", ...)` (`:643-663`) is before `if tier == "soft": soft_gate(...)` (`:664-666`). In the file-tool branch, `if tier == "hard": defer()` (`:678-681`), `if tier == "hard-dotdot": emit("deny", ...)` (`:693-706`) and `if tier == "hard-resolved": emit("deny", ...)` (`:707-713`) all come before `if tier == "soft": soft_gate(...)` (`:714-716`). The comment at `:637-638` says the same. The base guard read taint first: `tainted = bool(sid) and (TAINT_DIR / sid).exists()` (base `cc4e280f:hooks/guard-trusted-writes.py:528`).

Executed (same probe run as Claim 11, 2026-12-16T00:02:05Z, exit 0), with the taint dir's parent at mode 000:
- Bash write to the config dir's `hooks/x.sh`: `deny`, rc=0.
- Bash `echo x > ~/CLAUDE.md`: `deny`, rc=0.
- Write to `<config>/settings.json`: no output, rc=0 (defers to permissions.deny, as designed).
- Write to `<config>/skills/../CLAUDE.md`: `deny` (hard-dotdot).
- Write to the relative `home/.claude/settings.json`: `deny` (hard-resolved).
- The base guard on the same HARD Bash write: rc=1, no output, a PermissionError traceback from `pathlib.stat`. This is the defect being fixed.

With a 300-char sid: HARD Bash `deny` and hard-resolved Write `deny`. Bats case "unreadable taint dir: HARD Bash writes and the guard's own file-tool denies still deny" passed.

**Evidence:** `hooks/guard-trusted-writes.py:175`, `hooks/guard-trusted-writes.py:238-269`, `hooks/guard-trusted-writes.py:637-717`, `$S/base-guard.py.txt:528`, `$S/probe-11-13.log`, `$S/bats-subset.log`

---

## Claim 13: "An error raised inside main() produces a deny on exit 0 that names guard line 627 (the stdin parse) and the per-call remedy."

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:145-173` (`_deny_uncaught`), `hooks/guard-trusted-writes.py:627`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the following. Any uncaught exception that has a `main` frame in this file gives a deny on exit 0 with the per-call remedy text. For the stdin-parse error (RecursionError on deep nesting) the line named is 627. It does not establish that 627 is named for every error in `main()`: the named line is the last frame in this file, so an error raised elsewhere in `main()` names that line instead. Fault injection at `:636` named line 636. A search of nested `session_id`, `command` and `file_path` values found no natural input that raises outside `:627`. It also does not establish the case where the deny cannot be printed (the `os._exit(2)` path, not run).

The precise version is: "an error raised inside main() produces a deny on exit 0 that names the guard line where it was raised (627 for the stdin parse, the only in-main raise found from real input) and the per-call remedy."

The mechanism:

```python
# hooks/guard-trusted-writes.py:147-155
        frames = [f for f in traceback.extract_tb(tb) if f.filename == __file__]
        where = frames[-1].lineno if frames else "?"
        ...
        if any(f.name == "main" for f in frames):
            remedy = ("The error came from this call's input; a call with ordinary input is "
                      "judged as usual.")
(excerpt ends :155; enclosing _deny_uncaught continues to :171 — read: else-branch setup remedy, JSON deny print, flush, os._exit(2) on failure, os._exit(0))
```

```python
# hooks/guard-trusted-writes.py:626-629
    try:
        data = json.loads(sys.stdin.buffer.read().decode("utf-8"))
    except ValueError:
        defer()
```

Executed:
- The bats-shaped payload (a HARD Bash write plus an extra key nested 100000 deep), run by `probe.py` at 2026-12-16T00:02:05Z, exit 0: rc=0, `deny`, reason `hit an error at line 627 before it could judge this call (RecursionError: maximum recursion depth exceeded while decoding a JSON array from a unicode string) ... The error came from this call's input; a call with ordinary input is judged as usual.`
- Search for other in-main raises: nested-list `session_id` at depths 700-2950 (`str()` at `:636`), and nested `command` and `file_path` at depths 900-995. None produced a deny naming a line other than 627.
- Fault injection: `bash $S/inject-run.sh $S`, which runs `python3 -I $S/inject.py <tree>/hooks/guard-trusted-writes.py` with `re.sub` patched to raise RuntimeError, in a fresh `mktemp -d` at 2026-12-16T00:04:13Z, exit 0. Output: `deny`, `hit an error at line 636 ... (RuntimeError: injected fault in re.sub) ... The error came from this call's input`. Line 636 is `sid = re.sub(r"[^A-Za-z0-9_-]", "", str(data.get("session_id", "")))`.

The injection shows two things. The line named follows the raise site, not 627. The per-call remedy ("came from this call's input") is chosen for any error with a `main` frame, including one with no input cause. That wording is the excepthook comment's design (`:140-144`). It is noted here only as a residue of this claim.

**Evidence:** `hooks/guard-trusted-writes.py:126-173`, `hooks/guard-trusted-writes.py:616-636`, `test/hooks/guard-trusted-writes.bats:1474-1490`, `$S/probe-11-13.log`, `$S/inject-13.log`, `$S/bats-subset.log`

---

## Claim 14: "Reading stdin as bytes (sys.stdin.buffer.read().decode("utf-8")) costs no more than the base guard's json.load(sys.stdin) in wall time or peak memory on large Write payloads (~10 MB)."

**Submitted by:** performance-reviewer
**Location:** `hooks/guard-trusted-writes.py:627`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium (wall times are noisy on a loaded host; the isolated, interleaved run is the decisive one)
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parse line by itself, old expression against new, on CPython 3.11.2 with a C.UTF-8 locale. The inputs were ~10 MB Write payloads of three shapes: all ASCII, all 2-byte (é), and ASCII plus one astral character (which forces UCS-4). Stdin came from a file. Peak RSS and parse time are equal within noise. It does not establish: other Python versions or locales; stdin from a pipe (both forms read to EOF, so the difference is not expected to change); or whole-hook wall time. There the new guard ran ~3-5 ms slower than the base guard even on 200-byte payloads, and peak RSS was ~0.5 MiB higher at every size, which points to the rest of the changed module rather than `:627`.

Mechanism: `json.load(fp)` is `json.loads(fp.read())`. On a text stdin, `read()` decodes the whole buffer at once, so both forms hold the bytes and the decoded str at the same time.

Executed:
- `timeout 300 python3 -I $S/bench3.py <tmpdir>`, cwd a fresh `mktemp -d`, 2026-12-16T00:03:50Z, exit 0. It times only the parse line inside the child, with old and new interleaved, 21 reps each. Medians: ASCII old 23.0 ms / new 22.7 ms; 2-byte old 20.9 / new 21.7; emoji old 64.8 / new 63.8.
- Peak RSS: `timeout 550 python3 -I $S/bench2.py <tree guard> <base guard> $S/memlaunch.py <tmpdir>`, 2026-12-16T00:03:24Z, exit 0, 9 reps, each run in a fresh small launcher reading `wait4` rusage. The isolated old and new expressions were equal at every size: ASCII 29.2 / 29.1 MiB, 2-byte 24.1 / 24.1, emoji 89.3 / 89.3, ASCII with one escaped é 39.3 / 39.3. Whole hooks, base / new: ASCII 31.2 / 31.8 MiB and 200-byte 11.4 / 11.9 MiB, the same +0.5 MiB at every size. Wall time for the whole hooks was within ±5 ms with overlapping ranges.
- An earlier `bench.py` run (`$S/bench-14-15.log`) is kept, but its RSS figures are a floor artefact of forking from a large parent and are not used.

**Evidence:** `hooks/guard-trusted-writes.py:627`, `$S/base-guard.py.txt:518`, `$S/bench3-14.log`, `$S/bench2-14-15.log`, `$S/bench-14-15.log`

---

## Claim 15: "The bats case's 100000-deep payload is denied in about the time of an ordinary call (no depth-proportional cost)."

**Submitted by:** performance-reviewer
**Location:** `test/hooks/guard-trusted-writes.bats:1474-1490`, `hooks/guard-trusted-writes.py:627`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the bats case's payload: a HARD Bash write with an extra key nested 100000 deep, about 200 KB. On CPython 3.11.2 with the C JSON scanner, the deny comes back in the time of an ordinary HARD Bash call (25.4 ms median against 29.5 ms). The scanner raises RecursionError near the recursion limit (~1000 levels), so nesting past that adds no parse work. It does not establish constant cost in payload size: the read and UTF-8 decode stay linear in bytes (a 1,000,000-deep 2 MB payload took 34.5 ms and a 5,000,000-deep 10 MB payload 37.3 ms). It also does not cover a Python whose `json` falls back to the pure-Python scanner (`c_make_scanner` is present here), or the 1M and 5M payloads' decisions (stdout was discarded in the timing runs; only the 100000-deep one was checked to deny).

The raise is at the parse line (Claim 13: `RecursionError ... while decoding a JSON array`, line 627), and the `traceback.extract_tb` in `_deny_uncaught` (`hooks/guard-trusted-writes.py:147`) walks only Python frames. Paraphrased, no quote available because the claim is about the absence of per-level Python frames: the C scanner recurses in C, so the traceback has no frame per nesting level. That fits the timings.

Executed (`bench2.py` run above, 2026-12-16T00:03:24Z, exit 0, 9 reps):
- New guard, ordinary HARD Bash payload: 29.5 ms median, 11.9 MiB.
- New guard, deep-100000: 25.4 ms median, 12.2 MiB.
- deep-1000000: 34.5 ms, 15.5 MiB. deep-5000000: 37.3 ms, 30.8 MiB.
- The base guard (which defers on the same input) took 33.8 ms on deep-100000.

The earlier `bench.py` run agreed: deep-100000 24.0 ms against ordinary 28.5 ms. `c_make_scanner available: True`. The deny decision on the 100000-deep payload is in `$S/probe-11-13.log` (rc=0, deny, 0.026 s), and the bats case passed (`$S/bats-subset.log`).

**Evidence:** `test/hooks/guard-trusted-writes.bats:1474-1490`, `hooks/guard-trusted-writes.py:145-171`, `hooks/guard-trusted-writes.py:627`, `$S/bench2-14-15.log`, `$S/bench-14-15.log`, `$S/probe-11-13.log`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 13** (`hooks/guard-trusted-writes.py:147-155`): the deny names the guard line where the error was raised, not always 627. Line 627 is the only in-main raise found from real input; an injected fault at `:636` named 636. The per-call remedy is chosen for any error with a `main` frame, whatever its cause.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed/docs/reviews/code-fact-check-submitted-claims-2026-12-15-fix-guard-taint-check-fail-closed.md with `Commit: f86c1569` at the top, structured per the code-fact-check skill's "Submitted claims" section.
- Answered: yes. All five submitted claims (11-15) were verdicted by execution against the extracted f86c1569 tree.
- Out of scope: harvested claims (not requested); the C3 empty-sid and relative-dir cases (deferred in the rubric); NotebookEdit (prior decision).
- Escalate: nothing blocking. Optional for the author: the per-call remedy text in `_deny_uncaught` is keyed on a `main` frame rather than on an input cause (Claim 13 residue).
- Decisions I made: I kept Claim 13 as one claim at Mostly accurate rather than splitting it, because the deny, exit 0 and remedy parts verify and only the "line 627" qualifier is narrower than the claim states. I judged Claim 14 on the isolated parse-line measurement, because whole-hook timings mix in unrelated module changes. Execution logs stay in the scratch dir, because the brief allowed only this one file to be written in the worktree.
