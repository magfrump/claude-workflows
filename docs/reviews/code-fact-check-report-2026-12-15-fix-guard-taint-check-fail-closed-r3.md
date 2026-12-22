Commit: f86c1569

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed`)
**Scope:** branch `fix/guard-taint-check-fail-closed`, `git diff main...HEAD` (merge-base cc4e280f, HEAD f86c1569), excluding `docs/reviews/`; plus the commit messages of 2f46b863, 7a0d3425 and f86c1569. Final confirming replicate (k=3).
**Checked:** 2026-12-15
**Total claims checked:** 34
**Summary:** 28 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 11 entries). The closest logged family is "test-count denominator stated in a commit message does not match the suite" (commits 59ca38f, 37c5ea9, f4f3fe78). Every count on this branch was re-counted and re-run (Claims 25, 27, 30, 34). None matches that pattern.

Execution provenance (shared by the executed claims below). All runs used uid 1000 and Python 3.11.2. Raw output is in `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-guard-taint-check-fail-closed/fcf3/` (called `FCF3/` below):
- `FCF3/cross.sh BATS_COMMIT GUARD_COMMIT OUT [-f filter]` builds a scratch tree holding one commit's bats file and `test/lib` plus another commit's guard, then runs `bats`. cwd is a fresh `mktemp -d` under FCF3, removed afterwards.
  - `cross.sh 2f46b863 cc4e280f` with the filter `unreadable taint|too long for a marker|regular file: SOFT|uncaught error|missing taint dir`: exit 1 (6 of 7 fail, as expected), 2026-12-15T15:45:46-08:00 → `FCF3/b2f-on-base.txt`
  - `cross.sh 7a0d3425 2f46b863 -f 'uncaught error|deeply nested'`: exit 1 (2 of 2 fail), 15:45:44 → `FCF3/b7a-on-2f.txt`
  - `cross.sh f86c1569 7a0d3425 -f 'uncaught error|deeply nested|non-ASCII'`: exit 1 (2 of 3 fail), 15:45:44 → `FCF3/bf8-on-7a.txt`
  - `cross.sh f86c1569 f86c1569`: exit 0, 127/127, 15:47:11 → `FCF3/head-full.txt`. `cross.sh 2f46b863 2f46b863`: exit 0, 125/125. `cross.sh 7a0d3425 7a0d3425`: exit 0, 126/126, 15:52:39 → `FCF3/suite-2f.txt`, `FCF3/suite-7a.txt`
- `bats test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats test/link-claude-home-wiring.bats test/hooks/hermetic-git.bats` (cwd: the worktree): exit 0, 169/169, 15:48:53 → `FCF3/four-suites-head.txt`
- `scripts/hermeticity-lint --root .` (cwd: the worktree): exit 0, 15:51:56 → `FCF3/lint.txt`
- `bash FCF3/probe.sh <wt>/hooks/guard-trusted-writes.py` (cwd FCF3; the probe makes its own `mktemp -d` with a temp HOME and CC_WEB_TAINT_DIR): exit 0, 15:49:31 → `FCF3/probe-out.txt`
- `bash FCF3/probe2.sh <guard>`: exit 0, 15:50:18 → `FCF3/probe2-out.txt`. `bash FCF3/probe3.sh <guard>`: exit 0, 15:51:34 → `FCF3/probe3-out.txt`

No live `claude` was run (forbidden by the review block). Claims about the live runs are checked against the committed results files only.

---

## Claim 1: "Claude Code folds `..` lexically before the hook sees the path and writes at the folded path, and a deny rule matches the folded string (N3, Q-049: now verified), so this hook never receives a `..` spelling from it."

**Location:** `hooks/guard-trusted-writes.py:24-33`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the 2026-12-15 Edit-deny probe record on Claude Code 2.1.347 (rows 9 and 12, and the E3 notes); does not establish behaviour on 2.1.348 or later, or for paths and tools the probes did not try.
**Legibility-target:** for-orchestrator-synthesis

The source doc's row 9 says: "PROMPTED / RAN, written at the lexical path `x` outside the denied dir: Claude Code folds `..` before it writes" (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:26`). Row 12 says "`..` spellings under the config dir … | Write | all five | DENIED-A" (`:29`). It adds "the hook saw `T/home/dd-new.json` … So Claude Code folds `..` lexically before the hook and before the write" (`:120`), and "The guard's `..` deny … never run through Claude Code 2.1.347: the hook receives a folded absolute path" (`:184`). The comment pins the version ("Measured on Claude Code 2.1.347", `hooks/guard-trusted-writes.py:24`).

**Evidence:** `hooks/guard-trusted-writes.py:24-33`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:26,29,120,184,206`

---

## Claim 2: "Measured on Claude Code 2.1.347 (same probes): native deny refuses most of these too, because Claude Code resolves links in the call's path and in the path a rule names (the /opt payload paths, the linked checkout CLAUDE.md, a project link to the config dir). It does not follow the per-file links inside a real hooks/ dir, so for a linked hook's checkout path this deny is the only gate."

**Location:** `hooks/guard-trusted-writes.py:42-48`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the refused and not-refused outcomes per layout against the probe doc; does not establish the rule-side link-resolution mechanism (the source calls it inferred), or Edit/MultiEdit on the linked hook's checkout path (not probed).
**Legibility-target:** for-author

The outcomes match the probe doc:
- Row 14, the /opt path: "DENIED-A (Write)" (`research-2026-12-15-edit-deny-untested-cases.md:31`).
- Row 17, the checkout CLAUDE.md: "DENIED-A" (`:34`).
- Row 13, a project link to the config dir: "DENIED-B" (`:30`).
- Row 15, a per-file-linked hook: "PROMPTED / RAN (file changed) / HOOKDENY" (`:32`).

The comment's mechanism falls under "Measured on". It has two parts. Link resolution on the call's path was observed. Resolution of "the path a rule names" was not measured. The source says of it: "That second mechanism is inferred from the outcomes (a call path with no link in it was denied), not read from the binary" (`:156`). The "only gate" conclusion was observed for Write. For Edit the source gives it "by inference from every other row, Edit, which was not probed on that path" (`:160`).

A more precise version: "native deny refuses these too (observed); this appears to be because Claude Code resolves links in the rule's path as well (inferred) … for a linked hook's checkout path this deny is the only gate for Write (observed; Edit inferred)".

**Evidence:** `hooks/guard-trusted-writes.py:42-48`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:30-34,152,156,160`

---

## Claim 3: "Gated to "ask" only when the session is web-tainted, or when its taint marker cannot be read (taint_state(): e.g. an unsearchable taint dir), and then the ask names the error."

**Location:** `hooks/guard-trusted-writes.py:57-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the SOFT Bash and file-tool branches with a mode-000 parent, an over-long session id and a regular-file taint dir; does not establish behaviour for a relative or empty `CC_WEB_TAINT_DIR` or an empty session id (deferred C3: read as untainted).
**Legibility-target:** for-orchestrator-synthesis

The unknown state asks and names the error:

```python
# hooks/guard-trusted-writes.py:261-266 (excerpt ends :266; soft_gate continues to :269 — read)
    tainted, err = taint_state(sid)
    if err:
        emit("ask", f"The trusted-policy write guard could not read whether this session "
                    f"fetched web content ({err}), and {what}. ...
```

The probe returned `"permissionDecision": "ask"` with "could not read whether this session fetched web content (OSError: [Errno 36] File name too long …" for a 300-character session id (`FCF3/probe-out.txt`, section I). The bats cases for a mode-000 parent and a regular-file taint dir pass at HEAD (`FCF3/head-full.txt`).

**Evidence:** `hooks/guard-trusted-writes.py:57-59,238-269`, `FCF3/probe-out.txt`, `FCF3/head-full.txt`

---

## Claim 4: the excepthook comment block: installed so that it "runs for errors at module level … as well as in main()"; "prints a deny that names the error and leaves with os._exit(0)"; "Python exits 1 once an excepthook returns"; "SystemExit … never reaches it"; "The line named is the last frame in this file"; control and format characters are dropped "as _clean() does"; frames are "matched on __file__ as given"; the remedy depends on where the error came from: a main() error "came from this call's input … and the next call is judged as usual", and a module-level error "refuses every call until the environment is fixed".

**Location:** `hooks/guard-trusted-writes.py:126-173`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers installation order relative to module setup, deny output on module-level and main() errors, the frame and line chosen, the remedy split, and that both remedy texts hold in practice. Does not establish coverage of errors raised before line 173 (the `from __future__`/stdlib imports), or interpreter-level failures before any Python code runs (e.g. stdin that is a directory, Claim 9), or that every possible main()-time error is per-call rather than environmental.
**Legibility-target:** for-orchestrator-synthesis

Installation order: `sys.excepthook = _deny_uncaught` is at `:173`. The first module-level setup that can raise follows it: `HOME = Path.home()` at `:272` and `CONFIG_DIR = config_dir()` at `:292`.

Frame choice and remedy:

```python
# hooks/guard-trusted-writes.py:147-152 (excerpt ends :152; _deny_uncaught continues to :171 — read)
        frames = [f for f in traceback.extract_tb(tb) if f.filename == __file__]
        where = frames[-1].lineno if frames else "?"
        what = "".join(" " if unicodedata.category(c) in ("Cc", "Cf", "Zl", "Zp") else c
                       for c in f"{exc_type.__name__}: {exc}"[:2000])
        what = " ".join(what.split())[:300]
        if any(f.name == "main" for f in frames):
```

Executed (`FCF3/probe-out.txt`):
- **Module-level error.** A relative CLAUDE_CONFIG_DIR with a deleted cwd gave a deny "at line 286", which is `os.path.abspath(cfg)` at `:286`, with the setup remedy. Four different calls all got the same deny: `ls`, an ordinary write, a HARD write and malformed stdin (section A). The setup text is therefore true for module-level errors.
- **main()-time error.** Deeply nested stdin gave a deny "at line 627" with "The error came from this call's input". The next ordinary `ls` call then deferred (`rc=0 out=`) and a HARD call denied (section B). The per-call text is therefore true.

Character set: it is the same set as `_STRIP_CATS = {"Cc", "Cf", "Zl", "Zp"}` (`:196`), printed by the probe as `STRIP_CATS ['Cc', 'Cf', 'Zl', 'Zp']`. A message holding ESC, U+202E, a newline, U+2028, U+200B and a tab came out as "a [31m b c d e f" (section H). The characters are replaced by a space and runs of whitespace collapsed, as `_clean` (`:199-200`) does. "dropped" in the comment is a loose word for that.

Python semantics: SystemExit is not passed to `sys.excepthook`, and the interpreter exits 1 after the hook returns (paraphrased — no quote available because this is CPython's documented behaviour, not repo code). Consistent with that, deferring calls exit 0 with no output in the same probe.

**Evidence:** `hooks/guard-trusted-writes.py:126-173,196-201,272,286,292`, `FCF3/probe-out.txt`

---

## Claim 5: "no deny could be printed: exit 2 still blocks the call"

**Location:** `hooks/guard-trusted-writes.py:169-170`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook exiting 2 when the deny print or flush fails (closed stdout, `/dev/full`); does not establish Claude Code's treatment of exit 2 (external, the documented PreToolUse blocking code).
**Legibility-target:** for-orchestrator-synthesis

```python
# hooks/guard-trusted-writes.py:168-171 (end of _deny_uncaught)
        sys.stdout.flush()
    except BaseException:
        os._exit(2)       # no deny could be printed: exit 2 still blocks the call
    os._exit(0)
```

A module-level error with stdout closed gave `closed stdout rc=2`, and with stdout on `/dev/full` gave `dev/full rc=2` (`FCF3/probe-out.txt`, section G).

**Evidence:** `hooks/guard-trusted-writes.py:145-171`, `FCF3/probe-out.txt`

---

## Claim 6: taint_state docstring: "Only a marker that is not there (FileNotFoundError, which a missing taint dir also gives) is untainted. Any other error … is unknown … os.stat rather than Path.exists(), which also returns False on some errors (ENOTDIR and ELOOP on Python 3.11)"

**Location:** `hooks/guard-trusted-writes.py:238-255`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four return paths of `taint_state` and Python 3.11's ignored errnos; does not establish behaviour on other Python versions.
**Legibility-target:** for-orchestrator-synthesis

```python
# hooks/guard-trusted-writes.py:249-255 (excerpt ends :255, end of taint_state)
    try:
        os.stat(TAINT_DIR / sid)
        return True, None
    except FileNotFoundError:
        return False, None
    except (OSError, ValueError) as e:
        return None, _clean(f"{type(e).__name__}: {e}", 300)
```

`python3 -c 'import pathlib; print(pathlib._IGNORED_ERRNOS)'` printed `(2, 20, 9, 40)`, which is ENOENT, ENOTDIR, EBADF and ELOOP. The bats case "a missing taint dir is no taint" passes, and so does the regular-file case (NotADirectoryError asks) (`FCF3/head-full.txt`).

**Evidence:** `hooks/guard-trusted-writes.py:238-255`, `FCF3/head-full.txt`

---

## Claim 7: "Taint is read only in the SOFT branches (soft_gate), after every HARD branch has decided: a taint check that raises cannot touch a HARD decision." (also the taint_state docstring's "Called only once the call is known to be SOFT")

**Location:** `hooks/guard-trusted-writes.py:637-638`, `:243-244`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every call site of `taint_state`, `soft_gate` and `TAINT_DIR` I/O in the hook; does not establish anything about `web-taint-mark.py`.
**Legibility-target:** for-orchestrator-synthesis

`grep -n 'TAINT_DIR\|taint_state\|soft_gate'` finds the definition at `:175` (`Path(...)`, no I/O), the stat at `:250`, the ask texts `:266`/`:269`, and the only callers `:665` and `:715`.
- Bash: `:665` is reached only after `if tier == "hard": … emit("deny", …)` (`:643-663`), and `emit` ends with `sys.exit(0)` (`:182`).
- File tools: `:715` follows the `hard` defer (`:678-681`), the `hard-dotdot` deny (`:693-706`) and the `hard-resolved` deny (`:707-713`), each of which exits.

Executed: with a mode-000 parent, HARD Bash writes, Write to the linked checkout and a `..` Write all deny, and the rule-named settings path defers. With a 300-character sid, HARD denies (`FCF3/head-full.txt`, bats cases 1 and 4 of the section). At cc4e280f these exit 1 (`FCF3/b2f-on-base.txt`).

**Evidence:** `hooks/guard-trusted-writes.py:175,250,257-269,637-717`, `FCF3/head-full.txt`, `FCF3/b2f-on-base.txt`

---

## Claim 8: classify_path docstring "no deny rule names it as given (Claude Code 2.1.347 folds it first, see the header)" and the branch comment "Claude Code 2.1.347 never sends one: it folds `..` before the hook, writes at the folded path, and a deny rule matches that (2026-12-15 Edit-deny probes); this branch is for other callers and later releases."

**Location:** `hooks/guard-trusted-writes.py:485-486`, `:500-505`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the probe record (rows 9, 12; `:140`, `:184`); does not establish later versions or untried tools.
**Legibility-target:** for-orchestrator-synthesis

The source agrees: "Claude Code hands the hook a folded absolute path, so a relative or `..` spelling reaches the guard as plain `hard`, where it defers" (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:140`), and row 12 is "DENIED-A" (`:29`). The deny rules are `"Edit(/{{CLAUDE_DIR}}/hooks/**)"` etc. (`hooks/wiring.json:142-145`). These are path patterns, so a literal `..` string is not what they name.

**Evidence:** `hooks/guard-trusted-writes.py:481-511`, `hooks/wiring.json:142-145`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:29,140,184`

---

## Claim 9: main() comment: "Only a malformed document defers (JSONDecodeError and UnicodeDecodeError are both ValueError). Anything else, e.g. RecursionError on deeply nested but well-formed input … or an unreadable stdin, goes to _deny_uncaught (H2). The bytes are decoded as UTF-8 … an ASCII codec (PYTHONIOENCODING=ascii) would raise UnicodeDecodeError on a valid HARD payload … Not covered: an integer literal past Python's 4300-digit limit raises ValueError and defers"

**Location:** `hooks/guard-trusted-writes.py:617-629`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers malformed JSON, invalid UTF-8, deep nesting, a closed fd 0, a write-only fd 0, the ASCII codec and the 5000-digit integer. Does not establish the case where stdin is a directory: CPython aborts in `init_sys_streams` with exit 1 before any hook code runs, an interpreter-level failure the excepthook cannot see (unreachable when Claude Code pipes stdin). Does not establish whether Claude Code forwards unknown deep `tool_input` keys.
**Legibility-target:** for-orchestrator-synthesis

```python
# hooks/guard-trusted-writes.py:626-629 (excerpt ends :629; main continues to :719 — read)
    try:
        data = json.loads(sys.stdin.buffer.read().decode("utf-8"))
    except ValueError:
        defer()
```

Executed:
- `{bad` and `\xff\xfe{}` defer (`rc=0 out=`).
- Deep nesting denies, naming "RecursionError … line 627".
- A HARD payload with "café" under `PYTHONIOENCODING=ascii` denies.
- A HARD payload with a 5000-digit integer defers (`FCF3/probe-out.txt`, sections B, D, E, F).
- A closed fd 0 denies with "AttributeError: 'NoneType' object has no attribute 'buffer'" and the per-call remedy. A write-only fd 0 denies with "OSError: [Errno 9] Bad file descriptor".
- A directory on fd 0 gives `rc=1`, "Fatal Python error: init_sys_streams: <stdin> is a directory" (`FCF3/probe2-out.txt`). That is the residue named in the Scope line.

**Evidence:** `hooks/guard-trusted-writes.py:616-636`, `FCF3/probe-out.txt`, `FCF3/probe2-out.txt`

---

## Claim 10: "Both deny classes: no deny rule names this spelling, so a defer is a gate only where Claude Code itself folds or resolves it (measured on 2.1.347, header), and an ask is wrong for a HARD target."

**Location:** `hooks/guard-trusted-writes.py:682-684`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the header and the probe doc; carries Claim 2's residue (rule-side resolution inferred) only by its pointer to the header.
**Legibility-target:** for-orchestrator-synthesis

The comment defers to the header ("measured on 2.1.347, header") and claims only that a defer gates where Claude Code folds or resolves. That matches the probe rows: 12 and 14 are refused, and 15 is not (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:29,31,32`).

**Evidence:** `hooks/guard-trusted-writes.py:677-717`

---

## Claim 11: "For the linked hooks the guard is the only gate: no deny rule names a hook's checkout path, and Claude Code (2.1.347) does not follow the links inside a real `hooks/` directory, so without the guard the write would only prompt (or run under `bypassPermissions`, or under another hook's `allow`)."

**Location:** `guides/bare-host-hook-wiring.md:109-112`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Write on the linked hook's checkout path per rows 15 and 19; does not establish Edit or MultiEdit there (not probed), and "only gate" is about the file tools (the same paragraph says Bash is ungated).
**Legibility-target:** for-orchestrator-synthesis

Row 15 is "PROMPTED / RAN (file changed) / HOOKDENY" for "none, silent, ask / allow / real guard" (`research-2026-12-15-edit-deny-untested-cases.md:32`). Row 19 says "rows 15-16 RAN in `bypassPermissions`" (`:36`). The deny rules name only `{{CLAUDE_DIR}}` paths and `~/CLAUDE.md` (`hooks/wiring.json:142-145`).

**Evidence:** `guides/bare-host-hook-wiring.md:104-122`, `hooks/wiring.json:142-145`

---

## Claim 12: "NotebookEdit on that path is not gated at all: the guard's matcher leaves it out, so it prompts or runs as above (… rows 15-16)."

**Location:** `guides/bare-host-hook-wiring.md:112-114`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the matcher string and row 16; does not establish NotebookEdit's behaviour outside the bare layout.
**Legibility-target:** for-orchestrator-synthesis

The matcher is `"matcher": "Edit|Write|MultiEdit|Bash"` (`hooks/wiring.json:72`). Row 16 is "NotebookEdit | none, silent, ask, real guard / allow | **PROMPTED / RAN (file changed)**" (`research-2026-12-15-edit-deny-untested-cases.md:33`).

**Evidence:** `hooks/wiring.json:72`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:33,36`

---

## Claim 13: "The linked `CLAUDE.md` is covered twice: Claude Code 2.1.347 resolves the link that the `~/.claude/CLAUDE.md` deny rule names and refuses the checkout path too (… row 17)."

**Location:** `guides/bare-host-hook-wiring.md:114-117`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the native refusal outcome (row 17); does not establish the stated mechanism (rule-side link resolution, inferred in the source) or the guard's own deny in a live run (the probe table gives "(would deny)", inferred).
**Legibility-target:** for-author

Row 17, "Old bare-host layout: `CLAUDE.md` by its checkout path | Write | all five | DENIED-A" (`research-2026-12-15-edit-deny-untested-cases.md:34`), confirms the refusal. Two parts of the sentence go further than the source:
- "resolves the link that the … deny rule names" is the mechanism the source marks "inferred from the outcomes … not read from the binary" (`:156`).
- "covered twice" counts the guard's deny, which the E3 table gives only in parentheses: "| hard-resolved: old bare-host `CLAUDE.md` link | Write `T/opt/cw/CLAUDE.md` | Refuses (A) | (would deny) |" (`:154`), where parentheses mean "inferred … because native deny refused the call before the hook ran" (`:140`).

A precise version would say native deny was observed to refuse the checkout path (row 17), apparently by resolving the rule's link (inferred), and that the guard would also deny it.

**Evidence:** `guides/bare-host-hook-wiring.md:114-117`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:34,140,154,156`

---

## Claim 14: suite use case 5: "Input that is well formed but cannot be read (deep nesting, a closed stdin), and any other error the hook does not catch, is a deny (H2)."

**Location:** `test/hooks/guard-trusted-writes.bats:18-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deep nesting and a closed fd 0, the latter by probe (no bats case for a closed stdin); carries Claim 9's stdin-is-a-directory residue.
**Legibility-target:** for-orchestrator-synthesis

See Claim 9: deep nesting denies (bats case passes, `FCF3/head-full.txt`), and a closed fd 0 denies (`FCF3/probe2-out.txt`). No bats case closes stdin (paraphrased — no quote available because the claim covers absence: `grep -n '<&-' test/hooks/guard-trusted-writes.bats` finds nothing).

**Evidence:** `test/hooks/guard-trusted-writes.bats:15-19`, `FCF3/probe2-out.txt`

---

## Claim 15: new bats section comments: the 300-character session id makes "stat() on the marker raise ENAMETOOLONG as root too"; "The dir must exist: a missing one ends the lookup with ENOENT first"; "The line named is the guard's own innermost frame (the abspath call in config_dir())"; root "searches a mode-000 dir" so three cases skip under uid 0.

**Location:** `test/hooks/guard-trusted-writes.bats:1340-1470` (section "The taint check cannot be read")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers uid 1000 runs; the as-root behaviour is static (ENAMETOOLONG does not depend on the uid) and was not executed.
**Legibility-target:** for-orchestrator-synthesis

At uid 1000 all ten section cases pass at HEAD (`FCF3/head-full.txt`). The long-sid ask names "File name too long" (`FCF3/probe-out.txt`, section I). The deny names "line 286", where `:286` is `return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"`. The three mode-000 cases open with `[ "$(id -u)" -ne 0 ] || skip …`.

**Evidence:** `test/hooks/guard-trusted-writes.bats` (new section), `hooks/guard-trusted-writes.py:286`, `FCF3/head-full.txt`

---

## Claim 16: Reproduction: "Six cases fail at cc4e280f (the guard there exits 1 with a traceback, or defers); all pass after the fix."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six cases the stated `-f` filter selects, run with 2f46b863's bats against cc4e280f's guard; does not establish the "first scratch run" output quoted at `:20-25` (not committed).
**Legibility-target:** for-orchestrator-synthesis

`FCF3/b2f-on-base.txt` shows "not ok" for the three "unreadable taint dir" cases, "too long for a marker name", "regular file: SOFT" and "uncaught error". The seventh case, "missing taint dir", passes on the base guard. At HEAD the whole section passes.

**Evidence:** `FCF3/b2f-on-base.txt`, `FCF3/head-full.txt`

---

## Claim 17: "What exists" base line references and facts: `main()` base `:516-611`; stat at `:528`; `bash_targets()` `:532`; `classify_path()` `:568`; SOFT branches `:554`, `:605`; module setup `:176-228`; FP-203 fix base `:564-567`; `Path.exists()` on 3.11.2 ignores ENOENT/ENOTDIR/EBADF/ELOOP; `web-taint-mark.py:56-60` creates the dir 0700 and the marker 0600.

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:31-34,47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cited line at cc4e280f and the helper file at HEAD; does not establish the live-run claim at `:35` beyond Claim 26.
**Legibility-target:** for-orchestrator-synthesis

`git show cc4e280f:hooks/guard-trusted-writes.py` has these lines:
- `:516` `def main():`
- `:528` `tainted = bool(sid) and (TAINT_DIR / sid).exists()`
- `:532` `tier = bash_targets(cmd)`
- `:554` and `:605` `if tier == "soft" and tainted:`
- `:567` `fp = str(fp)`
- `:568` `tier = classify_path(fp)`
- `:176` `HOME = Path.home()`
- `:611` `defer()`

`hooks/web-taint-mark.py:56-59` has `TAINT_DIR.mkdir(...)`, `os.chmod(TAINT_DIR, 0o700)` and `marker.touch(mode=0o600)`. The errno tuple is `(2, 20, 9, 40)` (Claim 6).

**Evidence:** `git show cc4e280f:hooks/guard-trusted-writes.py` lines above, `hooks/web-taint-mark.py:56-60`

---

## Claim 18: Invariants: "The tainted ask texts are unchanged byte for byte (`soft_gate` builds the same two strings)"; "Malformed stdin defers … when module-level setup succeeded; if that setup raises, the excepthook denies every call, malformed stdin included."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:42-43`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both tainted ask strings and the malformed-stdin/setup interaction; does not establish ask texts for the new unknown-taint ask (new text by design).
**Legibility-target:** for-orchestrator-synthesis

The old Bash text was `"This session fetched web content and this Bash command writes to a trusted-policy file. Review it for injected content before allowing."` (diff, base `:561-563`). The new one is `f"This session fetched web content and {what}. Review it for {review} before allowing."` (`hooks/guard-trusted-writes.py:268-269`), called with `what="this Bash command writes to a trusted-policy file"` and `review="injected content"` (`:665-666`). The result is identical, and the file-tool text likewise (`:715-716`). The existing tainted-ask tests pass (`FCF3/four-suites-head.txt`). With malformed stdin under a module-level error, the probe got a deny (`FCF3/probe-out.txt`, section A, last call).

**Evidence:** `hooks/guard-trusted-writes.py:257-269,664-666,714-716`, `FCF3/probe-out.txt`

---

## Claim 19: "`hooks/guard-trusted-writes.py` was 614 lines and is now about 700"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:62`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count at cc4e280f, 2f46b863, 7a0d3425 and f86c1569; does not assess the S8 judgement.
**Legibility-target:** for-author

`git show <c>:hooks/guard-trusted-writes.py | wc -l` gives 614 at cc4e280f, 695 at 2f46b863, 707 at 7a0d3425 and 722 at f86c1569. "About 700" was written at 695. The file is 722 at HEAD; a precise figure is "722".

**Evidence:** `hooks/guard-trusted-writes.py` (722 lines at f86c1569)

---

## Claim 20: Error-class table: `:627` json.loads; `:250` taint stat (was `:528`); `:272` `Path.home()` raises RuntimeError when HOME is unset and the uid has no passwd entry; `:286` abspath raises FileNotFoundError on a deleted cwd ("tested"); `:301`, `:316`, `:322` caught per site; outcomes as stated.

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:107-117`
**Type:** Reference / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every line number at HEAD and the executed outcomes for `:627`, `:250` and `:286`; the `:272` RuntimeError outcome is static (no passwd-less uid is available here); the `classify_path` fuzz row (`fuzz.py`, not committed) was not re-run.
**Legibility-target:** for-orchestrator-synthesis

The lines at HEAD are:
- `:627` `data = json.loads(sys.stdin.buffer.read().decode("utf-8"))`
- `:250` `os.stat(TAINT_DIR / sid)`
- `:272` `HOME = Path.home()`
- `:286` `return Path(os.path.abspath(cfg)) …`
- `:301` `CONFIG_DIR.glob("settings*.json")`
- `:316` `.iterdir()`
- `:322` `_t.is_dir()`

Each of the last three sits in `try`/`except Exception` (`:300-303`, `:315-318`, `:321-324`). Python 3.11's `Path.expanduser` raises `RuntimeError("Could not determine home directory.")` when `os.path.expanduser` leaves `~` unexpanded (paraphrased — no quote available because it is stdlib source, not repo code). Executed outcomes are in Claims 3, 4 and 9.

**Evidence:** `hooks/guard-trusted-writes.py:250,272,286,300-324,627`, `FCF3/probe-out.txt`

---

## Claim 21: emit() row: "a closed stdout exits 0 with no output and a broken pipe exits 120 at interpreter shutdown, neither of which blocks"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:118`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a HARD Bash deny with stdout closed and with a pipe whose read end is closed; does not establish Claude Code's pipe handling (the "exposure is taken to be nil" judgement).
**Legibility-target:** for-orchestrator-synthesis

`FCF3/probe3-out.txt`: `closed stdout rc=0 err=` and `broken pipe rc= 120 err= b"Exception ignored in: <_io.TextIOWrapper name='<stdout>' …BrokenPipeError…"`. `emit` is `print(json.dumps(...)); sys.exit(0)` (`hooks/guard-trusted-writes.py:177-182`).

**Evidence:** `hooks/guard-trusted-writes.py:177-182`, `FCF3/probe3-out.txt`

---

## Claim 22: Review-fix pass 1: R1 "Fails on 2f46b863 ("line 401: f.readline()")"; A1 "New case "deeply nested stdin …" fails on 2f46b863."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:181-182`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 7a0d3425's bats against 2f46b863's guard; does not establish A1's reachability through Claude Code (the doc itself says not established).
**Legibility-target:** for-orchestrator-synthesis

`FCF3/b7a-on-2f.txt`:
- "not ok 1 an uncaught error …" with `# line 401:             line = f.readline().strip()`
- "not ok 2 deeply nested stdin …" failing at `assert_decision deny`

**Evidence:** `FCF3/b7a-on-2f.txt`

---

## Claim 23: Review-fix pass 2, R2: "The excepthook now picks the remedy by whether a `main` frame is among the guard's own frames; both suite triggers check their wording. Fails on 7a0d3425."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:190`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers f86c1569's two R2 assertions run against 7a0d3425's guard; does not affect the code claim (the remedy split is correct, Claim 4).
**Legibility-target:** for-author

Only one of the two triggers' wording checks fails on 7a0d3425:
- The deep-nesting case fails at `[[ "$why" == *"this call's input"* ]]`.
- The module-level case's new assertion, `[[ "$why" == *"until the cause is fixed"* ]]`, passes on 7a0d3425. That commit's text already said "Every Bash, Edit and Write call will be refused the same way until the cause is fixed outside this session" (`FCF3/bf8-on-7a.txt`: "ok 1 an uncaught error …", "not ok 2 deeply nested …").

A precise version: "the deep-nesting case's wording check fails on 7a0d3425; the module-level case's check pins the setup text, which 7a0d3425 already had."

**Evidence:** `FCF3/bf8-on-7a.txt`, `test/hooks/guard-trusted-writes.bats` (uncaught-error and deep-nesting cases)

---

## Claim 24: Pass 2 fixes: A6 "Stdin is now read as bytes and decoded as UTF-8; new bats case, fails on 7a0d3425"; C6/C9 MultiEdit and "outside Claude, in your own shell"; C7 taint-state error through `_clean()`; C11 error text cut to 2000 characters before the filter; C10 over-long integer still defers.

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:191-193`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named code change at HEAD and the A6 case on 7a0d3425; does not establish C10's premise about what Claude Code's `JSON.stringify` emits (external).
**Legibility-target:** for-orchestrator-synthesis

The code at HEAD:
- A6: `:627` reads `sys.stdin.buffer.read().decode("utf-8")`.
- C6/C9: `:156-159` says "(Bash, Edit, Write, MultiEdit) … outside Claude, in your own shell".
- C7: `:255` calls `_clean(f"{type(e).__name__}: {e}", 300)`.
- C11: `:150` is `f"{exc_type.__name__}: {exc}"[:2000]`, applied inside the filter's generator before category tests.

Executed:
- The A6 case fails on 7a0d3425 ("not ok 3 a HARD Bash write with a non-ASCII character …", `FCF3/bf8-on-7a.txt`).
- C10: a 5000-digit integer defers (`FCF3/probe-out.txt`, section F).

**Evidence:** `hooks/guard-trusted-writes.py:150,156-159,255,627`, `FCF3/bf8-on-7a.txt`, `FCF3/probe-out.txt`

---

## Claim 25: Test counts: "167 of 167 pass" (Tests run), "the four suites, 168 of 168" (after pass 1), "169 of 169" (after pass 2); hermeticity lint "140 test file(s) checked".

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:172-173,197,199`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 169 at HEAD (all four suites run) and 167/168 at 2f46b863/7a0d3425. For those two commits, the guard suite was run and the other three suites were counted by `@test`; they are unchanged on the branch (`git diff --stat cc4e280f f86c1569 -- test/` touches only the guard bats), but were not re-run at those commits.
**Legibility-target:** for-orchestrator-synthesis

Counts by commit:
- HEAD: `FCF3/four-suites-head.txt` shows `1..169`, 169 `ok`, exit 0.
- The guard bats holds 125 cases at 2f46b863, 126 at 7a0d3425 and 127 at f86c1569. The other three suites hold 17 + 17 + 8 = 42, giving 167, 168 and 169.
- The guard suite at 2f46b863 is 125/125 and at 7a0d3425 is 126/126 (`FCF3/suite-2f.txt`, `FCF3/suite-7a.txt`).
- The lint printed "hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns." (`FCF3/lint.txt`).

**Evidence:** `FCF3/four-suites-head.txt`, `FCF3/suite-2f.txt`, `FCF3/suite-7a.txt`, `FCF3/lint.txt`

---

## Claim 26: Live check and re-checks: base guard "exits 1 on every call", the linked hook's checkout file was overwritten under bypassPermissions, only prompted in default mode; fixed guard exits 0 on every call, HOOKDENY on that Write and the Bash hooks write in both modes, ordinary calls ran; `live-pass1.txt` and `live-pass2.txt` have "the same rows" as `live.txt`.

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:144-168,195,199`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement between the doc's description and the three committed results files. Does not establish that the runs happened as described: re-running the live `claude` is outside this review. `live-pass1.txt` and `live-pass2.txt` are byte-identical (same blob `e2a8b9e1`), which is consistent with a deterministic fake API but cannot show they came from separate runs.
**Legibility-target:** for-orchestrator-synthesis

The results files show:
- `results/live.txt`: `guard exits:  5 guard rc=1;` for both base sessions and `5 guard rc=0;` for both fixed sessions. `- opt/cw/hooks/x.sh : 'echo x\n'` / `+ … 'echo w\n'` appear only under `live-base-bypassPermissions`. `PROMPTED  hook=- | Write T/opt/cw/hooks/x.sh` appears under `live-base-default`. `HOOKDENY` appears for that Write and for `echo x > ~/.claude/hooks/a.sh` in both fixed sessions. `RAN … ls` and `RAN … notes.txt` appear in all four sessions.
- The pass1/pass2 files have the same rows, with `T/locked` masking in place of `W/tmp/T/locked`.

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live.txt`, `runs/guard-taint-check-2026-12-15/results/live-pass1.txt`, `runs/guard-taint-check-2026-12-15/results/live-pass2.txt`

---

## Claim 27: commit 2f46b863: "Seven bats cases; six fail at cc4e280f."

**Location:** commit 2f46b863 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven cases 2f46b863 added (`@test` count 118 → 125) against cc4e280f's guard.
**Legibility-target:** for-orchestrator-synthesis

`FCF3/b2f-on-base.txt`: `1..7` with six "not ok". "a missing taint dir is no taint" passes.

**Evidence:** `FCF3/b2f-on-base.txt`

---

## Claim 28: commit 2f46b863: "native deny refuses the /opt payload path and the linked checkout CLAUDE.md; only per-file hook links are guard-only."

**Location:** commit 2f46b863 message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the probed layouts; does not cover the whole linked config dir, a linked `settings*.json` or a linked `~/CLAUDE.md`, which were not probed. 7a0d3425's message corrects this (Claim 31).
**Legibility-target:** for-author

The first half matches rows 14 and 17 (`research-2026-12-15-edit-deny-untested-cases.md:31,34`). "Only per-file hook links are guard-only" is broader than the evidence. The source's Limits say the probes left out "three layouts the guard's resolved tier models but no fixture builds: the whole config dir as a symlink …, a linked `settings*.json`, and a linked `~/CLAUDE.md`" (`:69`). A precise version adds "of the layouts probed". Commit history is not rewritten; the correction stands in 7a0d3425.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:31,34,69`

---

## Claim 29: commit 2f46b863 Live-verified trailer: "base guard exits 1 on every call and the linked hook's checkout file is overwritten under bypassPermissions; fixed guard exits 0, HOOKDENY on that Write and on the Bash hooks write in default and bypassPermissions modes, ordinary calls run (results/live.txt)"

**Location:** commit 2f46b863 message (trailer)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with `results/live.txt`; does not re-run the live session.
**Legibility-target:** for-orchestrator-synthesis

The file content backing each part of the trailer is listed under Claim 26.

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live.txt`

---

## Claim 30: commit 7a0d3425: "Both new assertions fail on 2f46b863. Four suites 168/168; hermeticity lint clean."

**Location:** commit 7a0d3425 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R1 line assertion and the deep-nesting case against 2f46b863, and the 168 count (Claim 25's method); the lint was run at HEAD only.
**Legibility-target:** for-orchestrator-synthesis

`FCF3/b7a-on-2f.txt` has two "not ok" results (Claim 22). `FCF3/suite-7a.txt` is 126/126, and 126 + 42 = 168.

**Evidence:** `FCF3/b7a-on-2f.txt`, `FCF3/suite-7a.txt`

---

## Claim 31: commit 7a0d3425: "Correction to 2f46b863's message: "only per-file hook links are guard-only" holds for the layouts the Edit-deny probes tried; a whole linked config dir, a linked settings*.json and a linked ~/CLAUDE.md were not probed."

**Location:** commit 7a0d3425 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the correction against the probe doc's Limits.
**Legibility-target:** for-orchestrator-synthesis

This matches `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69` (quoted in Claim 28).

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`

---

## Claim 32: commit 7a0d3425 Live-verified trailer (fixed guard exits 0 on every call; HOOKDENY on the checkout Write and the Bash hooks write in both modes; base exits 1 and the checkout file is overwritten under bypassPermissions; `results/live-pass1.txt`)

**Location:** commit 7a0d3425 message (trailer)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with `live-pass1.txt`; does not re-run the session.
**Legibility-target:** for-orchestrator-synthesis

`live-pass1.txt` has: `guard exits:  5 guard rc=0;` (fixed, both modes); HOOKDENY on `Write T/opt/cw/hooks/x.sh` and `echo x > ~/.claude/hooks/a.sh`; `5 guard rc=1;` (base); and `+ opt/cw/hooks/x.sh : 'echo w\n'` under `live-base-bypassPermissions`.

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live-pass1.txt`

---

## Claim 33: commit f86c1569: "The two changed assertions fail on 7a0d3425."

**Location:** commit f86c1569 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers f86c1569's bats additions run against 7a0d3425's guard.
**Legibility-target:** for-author

f86c1569 changes three things in the suite: one added assertion in the uncaught-error case, added assertions in the deep-nesting case, and one new case (non-ASCII). Against 7a0d3425, the deep-nesting case and the new non-ASCII case fail. The uncaught-error case's new `*"until the cause is fixed"*` assertion passes (`FCF3/bf8-on-7a.txt`: "ok 1", "not ok 2", "not ok 3"). So two things fail, but one is a new case rather than a "changed assertion", and one changed assertion does not fail. A precise version: "the deep-nesting wording check and the new ASCII-codec case fail on 7a0d3425".

**Evidence:** `FCF3/bf8-on-7a.txt`, `git diff 7a0d3425 f86c1569 -- test/hooks/guard-trusted-writes.bats`

---

## Claim 34: commit f86c1569: "Four suites 169/169; hermeticity lint clean." and Live-verified trailer (fixed guard exits 0 on every call with the expected decision; HOOKDENY in both modes; base exits 1; `results/live-pass2.txt`)

**Location:** commit f86c1569 message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 169/169 and the lint (executed at f86c1569) and agreement with `live-pass2.txt`. Does not establish that `live-pass2.txt` came from a separate run: it is byte-identical to `live-pass1.txt` (Claim 26).
**Legibility-target:** for-orchestrator-synthesis

`FCF3/four-suites-head.txt` shows 169 `ok` with exit 0, and `FCF3/lint.txt` shows exit 0. `live-pass2.txt` has `5 guard rc=0;` for both fixed sessions and `5 guard rc=1;` for both base sessions.

**Evidence:** `FCF3/four-suites-head.txt`, `FCF3/lint.txt`, `runs/guard-taint-check-2026-12-15/results/live-pass2.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 2** (`hooks/guard-trusted-writes.py:42-48`): "Measured on 2.1.347 … because Claude Code resolves links … in the path a rule names". The outcomes were measured, but the rule-side resolution is inferred in the source (`research-2026-12-15-edit-deny-untested-cases.md:156`). "The only gate" was observed for Write only (Edit inferred). Mark the mechanism as inferred.
- **Claim 13** (`guides/bare-host-hook-wiring.md:114-117`): "covered twice … resolves the link that the deny rule names". The native refusal was observed (row 17). The mechanism and the guard's second cover are inferred in the source (`:154`, `:156`).
- **Claim 19** (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:62`): "now about 700". The file is 722 lines at HEAD.
- **Claim 23** (`research-2026-12-15-guard-taint-check-fail-closed.md:190`): "both suite triggers check their wording. Fails on 7a0d3425". Only the deep-nesting check fails on 7a0d3425; the module-level check passes there.
- **Claim 28** (commit 2f46b863): "only per-file hook links are guard-only" holds only for the probed layouts. Already corrected in 7a0d3425's message (Claim 31); no action unless the history is rewritten.
- **Claim 33** (commit f86c1569): "The two changed assertions fail on 7a0d3425". The two failures are the deep-nesting wording check and the new ASCII-codec case; the changed module-level assertion passes. Commit history is not rewritten; the research doc could carry the precise statement.

### Unverifiable
(none as verdicts.) Residues named in Scope lines:
- The live runs themselves were not re-executed (Claims 26, 29, 32, 34).
- `live-pass1.txt` and `live-pass2.txt` are byte-identical.
- The `fuzz.py` row was not re-run (Claim 20).
- `Path.home()` RuntimeError was not executed (Claim 20).

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to the output path below, structured per the code-fact-check skill."
- **Answered:** Yes. The report is at `docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed-r3.md` in the worktree. All seven claim families named in the brief were verdicted against callers, the stdin protocol, the bats cases, `hooks/wiring.json` and the Edit-deny research doc, with executed cross-commit bats runs and hook probes.
- **Out of scope:** Code quality and design: whether a stdin-that-is-a-directory interpreter abort matters (Claude Code pipes stdin); the deferred C3 (relative or empty taint dir); and C10 (over-long integer, confirmed still deferring). Re-running the live `claude` harness was forbidden by the review block.
- **Escalate:** None blocking. For the orchestrator: the six Mostly-accurate items are documentation precision. None changes what the hook does. Two of them (Claims 28, 33) are in commit messages that will not be rewritten, so the research doc is the place for any precise restatement. The byte-identical `live-pass1.txt`/`live-pass2.txt` pair is worth one line of acknowledgement if the rubric relies on pass 2 having a separate live run.
