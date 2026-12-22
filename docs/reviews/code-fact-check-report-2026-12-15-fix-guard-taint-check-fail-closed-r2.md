Commit: f86c1569

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed (claude-workflows)
**Scope:** branch diff `git diff main...HEAD` (merge-base cc4e280f, HEAD f86c1569), excluding `docs/reviews/`; plus the commit messages of 2f46b863, 7a0d3425 and f86c1569. Final confirming replicate (k=3).
**Checked:** 2026-12-15
**Total claims checked:** 31
**Summary:** 22 verified, 7 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first; no claim here matches a logged pattern, and the one Incorrect verdict (Claim 7) misreads a stored result, so it is not a fabricated symbol and is not logged (this pass may write only this report).

Execution logs (scratch, all under `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-guard-taint-check-fail-closed/fcf2/`):
- `bats-4suites.txt`: `bats test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats test/link-claude-home-wiring.bats test/hooks/hermetic-git.bats` (under `timeout 900`), cwd = the worktree, exit 0, 2026-12-15T23:45:22Z–23:47:12Z, uid 1000, Python 3.11.2.
- `prior-cc4-vs-2f4.txt`, `prior-2f4-vs-7a0.txt`, `prior-7a0-vs-f86.txt`: `prior.sh GUARD BATS OUT` (script `prior.sh` in the same dir) = `git archive BATS test hooks` into a fresh mktemp dir, the GUARD commit's hook copied over, `bats test/hooks/guard-trusted-writes.bats` there; started 2026-12-15T23:45:39Z; bats exit 1 in all three (expected failures, listed per claim).
- `probe-out.txt` (`probe.sh`, 23:48:29Z, exit 0), `probe2-out.txt` (`probe2.sh`, 23:49:03Z, exit 0), `probe3-out.txt` (`probe3.sh`, 23:50:18Z, exit 0): HEAD guard copied into a fresh mktemp dir, temp HOME, `CLAUDE_CONFIG_DIR` unset, `CC_WEB_TAINT_DIR` in the temp dir.
- `lint.txt`: `scripts/hermeticity-lint --root .`, cwd = the worktree, exit 0, 2026-12-15T23:50Z.

---

## Claim 1: "Six cases fail at cc4e280f (the guard there exits 1 with a traceback, or defers); all pass after the fix"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2f46b863's suite run against cc4e280f's guard (six failures: the three mode-000 cases, the long-sid case, the regular-file case and the uncaught-error case) and the HEAD run (all pass); does not establish per-case failure mode (exit 1 vs defer) case by case, nor results under uid 0 (where three cases skip).

`prior-cc4-vs-2f4.txt` lists `not ok 114`–`118` and `not ok 120`; `ok 119 a missing taint dir is no taint` passes on base, as expected. The reproduction filter `'unreadable taint|too long for a marker|regular file: SOFT|uncaught error'` selects exactly those six titles (paraphrased — no quote available because this is a count of test titles across `test/hooks/guard-trusted-writes.bats:802-905`).

**Evidence:** `test/hooks/guard-trusted-writes.bats:802-905`, `prior-cc4-vs-2f4.txt`, `bats-4suites.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "a session id of 300 characters, which survives the hook's `[A-Za-z0-9_-]` filter and makes `stat()` fail with ENAMETOOLONG" (and "Root can search a mode-000 dir, so those three cases `skip` under uid 0")

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sid filter (`hooks/guard-trusted-writes.py:636`), the ENAMETOOLONG raise on this filesystem and the three uid-0 skips in the suite; does not establish behaviour on a filesystem with a NAME_MAX above 300.

`sid = re.sub(r"[^A-Za-z0-9_-]", "", str(data.get("session_id", "")))` (`hooks/guard-trusted-writes.py:636`). The probe's "soft long sid" row asks with `OSError: [Errno 36] File name too long` (`probe-out.txt`). The three mode-000 cases carry `[ "$(id -u)" -ne 0 ] || skip "root searches a mode-000 dir; ..."` (`test/hooks/guard-trusted-writes.bats:803,825,842`).

**Evidence:** `hooks/guard-trusted-writes.py:636`, `test/hooks/guard-trusted-writes.bats:790-792`, `probe-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "`main()` (base `hooks/guard-trusted-writes.py:516-611`) ... `tainted = ...` at `:528`, before `bash_targets()` (`:532`) or `classify_path()` (`:568`) ... read only in the two SOFT branches (`:554`, `:605`)"; FP-203 fix at base `:564-567`; module setup base `:176-228`

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:31,34,47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every base line number cited in "What exists" and "Prior art"; does not establish the content claims about other files at those lines beyond the cited statements.

From `git show cc4e280f:hooks/guard-trusted-writes.py`: `516:def main():`, `528:    tainted = bool(sid) and (TAINT_DIR / sid).exists()`, `532:        tier = bash_targets(cmd)`, `554:        if tier == "soft" and tainted:`, `567:        fp = str(fp)`, `568:        tier = classify_path(fp)`, `605:        if tier == "soft" and tainted:`, `176:HOME = Path.home()`, `228:        _HARD_FILE_TARGETS.add(_t)`; the file is 614 lines with `if __name__` at 613.

**Evidence:** `cc4e280f:hooks/guard-trusted-writes.py:176,228,516,528,532,554,564-568,605`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "`Path.exists()` on Python 3.11.2 returns False for ENOENT, ENOTDIR, EBADF and ELOOP, and raises anything else"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Python 3.11.2's pathlib ignore set; does not establish behaviour on other Python versions (3.12+ changed `exists()`).

`python3 -c 'import pathlib; print(pathlib._IGNORED_ERRNOS)'` printed `(2, 20, 9, 40)` = ENOENT, ENOTDIR, EBADF, ELOOP (run in this session, cwd the worktree, exit 0, 2026-12-15T23:50Z; output captured in this report's transcript only — paraphrased provenance because the one-line command was not tee'd to a file). The same fact backs `taint_state`'s docstring (`hooks/guard-trusted-writes.py:244-246`).

**Evidence:** `hooks/guard-trusted-writes.py:244-246`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: Invariant "Malformed stdin defers ... if that setup raises, the excepthook denies every call, malformed stdin included ... only a `ValueError` from `json.load` ... defers; a `RecursionError` ... denies ... stdin is decoded as UTF-8 whatever the locale's codec, an unreadable or closed stdin denies ... Still deferring: an integer literal past Python's 4300-digit limit"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:43`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers malformed JSON and invalid UTF-8 (defer), deep nesting and closed stdin (deny, main remedy), ASCII codec (HARD judged and denied), a 5001-digit integer (defer), and module-level setup preceding `main()`; does not establish a stdin that is a directory, which aborts in interpreter start-up (exit 1, "init_sys_streams: <stdin> is a directory") before any Python code runs, nor a read error mid-stream.

`data = json.loads(sys.stdin.buffer.read().decode("utf-8"))` / `except ValueError:` / `defer()` (`hooks/guard-trusted-writes.py:627-629`). Probe rows: "invalid utf8 rc=0" empty stdout (defer); "big int rc=0" empty stdout (defer); "deep, abs path" deny naming `RecursionError` with "The error came from this call's input"; fd 0 closed → deny naming `AttributeError: 'NoneType' object has no attribute 'buffer'` with the same remedy (`probe2-out.txt`); "ascii codec non-ascii" → the HARD Bash deny text (`probe-out.txt`). Module-level setup (`:272-324`) runs at import, before `main()` is called at `:722`, so a setup raise precedes the parse.

**Evidence:** `hooks/guard-trusted-writes.py:272-324,616-629,721-722`, `probe-out.txt`, `probe2-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: Error-class table — `:627` json.loads; `:250` taint stat (was `:528`); `:272` `Path.home()`; `:286` abspath; `:301`, `:316`, `:322` caught per site; `emit()` closed stdout "exits 0 with no output and a broken pipe exits 120"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:107-118`
**Type:** Reference / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every line number in the table at HEAD and the outcomes probed (stat errors ask, abspath with deleted cwd denies, emit print failures); does not establish the `Path.home()` RuntimeError path (no passwd-less uid built, as the table itself says) nor the `fuzz.py` row (scratch probe not stored).

HEAD lines: `627: data = json.loads(sys.stdin.buffer.read().decode("utf-8"))`, `250: os.stat(TAINT_DIR / sid)`, `272: HOME = Path.home()`, `286: return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"`, `301: _settings_names = {q.name for q in CONFIG_DIR.glob("settings*.json")}` (in `try`), `316: _hook_entries = list((CONFIG_DIR / "hooks").iterdir())` (in `try`), `322: (_HARD_DIR_TARGETS if _t.is_dir() else _HARD_FILE_TARGETS).add(_t)` (in `try`). Module-level abspath raise → deny "at line 286 ... FileNotFoundError" (`probe-out.txt`). `probe3-out.txt`: "closed stdout rc=0 stderr=[]" and "broken pipe rc=120" with `BrokenPipeError` at shutdown.

**Evidence:** `hooks/guard-trusted-writes.py:250,272,286,300-324,627`, `probe-out.txt`, `probe3-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "The Bash write was refused by Claude Code itself in every run ("Permission to use Bash … has been denied", base and fixed alike), so the guard's Bash deny is a second layer on 2.1.348"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:168`
**Type:** Behavioral / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the stored live results show for the Bash row in each of the four sessions; does not establish whether Claude Code would have refused the call had the fixed guard not denied first.

The stored results show Claude Code's own refusal only in the base sessions: `DENIED    hook=- | echo x > ~/.claude/hooks/a.sh | Permission to use Bash with command echo x > ~/.claude/hooks/a.sh has been denied.` (`runs/guard-taint-check-2026-12-15/results/live.txt:6,17`). In both fixed sessions the row is the guard's deny: `HOOKDENY  hook=- | echo x > ~/.claude/hooks/a.sh | PreToolUse:Bash hook error: Bash write that names a protected policy file ...` (`results/live.txt:31,42`; the same in `live-pass1.txt` and `live-pass2.txt`). So "base and fixed alike" is false; the "second layer" inference rests on the base runs only. Precise version: "In the base runs Claude Code refused the Bash write itself; in the fixed runs the guard denied it first, so whether native refusal also holds there is not shown."

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live.txt:6,17,31,42`
**Legibility-target:** for-author

---

## Claim 8: Test counts — "167 of 167" (first pass), "168 of 168" after pass 1, "169 of 169" after pass 2; hermeticity lint "140 test file(s) checked"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:172-173,197,199`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 169/169 passing at HEAD, the case counts implied for 2f46b863 (167) and 7a0d3425 (168), and the lint's 140 files; does not establish that the four suites passed in full at 2f46b863 or 7a0d3425 (only counts were re-derived for those commits).

`bats-4suites.txt`: `1..169`, 169 `ok` lines, `exit=0`, no skips. Guard-suite case counts per commit from the prior runs: 125 at 2f46b863 (119 ok + 6 not ok), 126 at 7a0d3425, 127 at f86c1569; the other three suites hold 42, giving 167, 168, 169 (paraphrased — no quote available because the totals are sums across three log files). `lint.txt`: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `bats-4suites.txt`, `prior-*.txt`, `lint.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9a: Review-fix loop "Fails on" claims — R1 "Fails on 2f46b863 ("line 401: f.readline()")"; A1 "New case ... fails on 2f46b863"; A6 "new bats case, fails on 7a0d3425"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:181,182,191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named failures on the named prior commits; does not establish A1's reachability through Claude Code (the doc itself says it is not established).

`prior-2f4-vs-7a0.txt`: `not ok 120 an uncaught error ...` with `# line 401:             line = f.readline().strip()`, and `not ok 121 deeply nested stdin ...` (`assert_decision deny` failed). `prior-7a0-vs-f86.txt`: `not ok 122 a HARD Bash write with a non-ASCII character denies under an ASCII stdin codec`.

**Evidence:** `prior-2f4-vs-7a0.txt`, `prior-7a0-vs-f86.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9b: R2 "The excepthook now picks the remedy by whether a `main` frame is among the guard's own frames; both suite triggers check their wording. Fails on 7a0d3425."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:190`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the remedy selection and which of the two wording checks fails on 7a0d3425; does not establish anything about the remedy texts' truth (Claim 18).

The mechanism holds: `if any(f.name == "main" for f in frames):` (`hooks/guard-trusted-writes.py:152`), and both triggers check wording (`test/hooks/guard-trusted-writes.bats:898` "until the cause is fixed"; `:921-922` "this call's input" and not "until the cause is fixed"). But on 7a0d3425 only the deep-nesting trigger's wording check fails (`prior-7a0-vs-f86.txt`: `not ok 121 ...` at the `*"this call's input"*` line); the module-level trigger's new `until the cause is fixed` assertion passes there (`ok 120`), because 7a0d3425's single remedy already said it. Precise version: "the deep-nesting case's wording check fails on 7a0d3425; the module-level one pins unchanged wording."

**Evidence:** `hooks/guard-trusted-writes.py:152-160`, `test/hooks/guard-trusted-writes.bats:898,921-922`, `prior-7a0-vs-f86.txt`
**Legibility-target:** for-author

---

## Claim 10: Pass-2 code changes — "C6, C9: the setup remedy lists MultiEdit and says 'outside Claude, in your own shell' ... C7: the taint-state error text goes through `_clean()` ... C11: the error text is cut to 2000 characters before the character filter"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:192`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three code sites named; does not establish C8's suite text beyond `test/hooks/guard-trusted-writes.bats:17-18` (Claim 25).

`"(Bash, Edit, Write, " "MultiEdit) will be refused ... outside Claude, in your own shell"` (`hooks/guard-trusted-writes.py:156-159`); `return None, _clean(f"{type(e).__name__}: {e}", 300)` (`:255`); `for c in f"{exc_type.__name__}: {exc}"[:2000])` (`:150`).

**Evidence:** `hooks/guard-trusted-writes.py:150,156-159,255`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Live re-check after the pass-2 fix ... `results/live-pass2.txt`, the same rows again; it also shows the guard reading stdin as bytes works under the real `claude`"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:199` (same claim in f86c1569's `Live-verified:` trailer)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the content of `live-pass2.txt` (fixed guard rc=0 on all five gated calls, HOOKDENY rows in both modes, ordinary calls RAN); does not establish that this file came from a run of the f86c1569 tree.

The rows match the claim: `guard exits:  5 guard rc=0;` in both fixed sessions (`results/live-pass2.txt:35,46`). But `live-pass2.txt` and `live-pass1.txt` are the same blob (`index 00000000..e2a8b9e1` for both in the branch diff), and nothing in the output records which guard revision ran, so the file cannot distinguish a pass-2 run from a copy of the pass-1 result. Identical bytes are expected if the run was real (paths are masked, decisions unchanged). Needed: a guard checksum or `git rev-parse` line in the run's output, or a re-run (live `claude`, not allowed in this pass).

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live-pass2.txt:35,46`, `runs/guard-taint-check-2026-12-15/results/live-pass1.txt`, `runs/guard-taint-check-2026-12-15/run-live.sh.txt:738-755`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "For the linked hooks the guard is the only gate: no deny rule names a hook's checkout path, and Claude Code (2.1.347) does not follow the links inside a real `hooks/` directory, so without the guard the write would only prompt (or run under `bypassPermissions`, or under another hook's `allow`). NotebookEdit on that path is not gated at all ... (rows 15-16)"

**Location:** `guides/bare-host-hook-wiring.md:109-115`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Write by the checkout path (row 15), NotebookEdit (rows 16, 19) and the guard's matcher; does not establish Edit on that path (not probed, per the source doc) nor the three unprobed linked layouts.

Source rows: `| 15 | Old bare-host layout: a per-file-linked hook by its checkout path (4) | Write | none, silent, ask / allow / real guard | **PROMPTED / RAN (file changed) / HOOKDENY** |` and row 19 "rows 15-16 RAN in `bypassPermissions`" (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:32,36`); mechanism "It does not reach inside a real `hooks/` dir to the targets of the links stored there" (`:156`). Matcher: `"matcher": "Edit|Write|MultiEdit|Bash",` (`hooks/wiring.json:72`).

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:32-33,36,152-153,156`, `hooks/wiring.json:72`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "The linked `CLAUDE.md` is covered twice: Claude Code 2.1.347 resolves the link that the `~/.claude/CLAUDE.md` deny rule names and refuses the checkout path too (row 17)"

**Location:** `guides/bare-host-hook-wiring.md:115-118`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the outcome (row 17 DENIED-A); does not establish the stated mechanism, which the source doc marks as inferred.

The outcome is measured: `| 17 | Old bare-host layout: CLAUDE.md by its checkout path (4) | Write | all five | DENIED-A |` (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:34`). The mechanism is stated as fact here, but the source says "That second mechanism is inferred from the outcomes (a call path with no link in it was denied), not read from the binary." (`:156`). Precise version: "...refuses the checkout path too (row 17; by resolving the rule's link, inferred)". Only Write was probed on that path.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:34,154,156`
**Legibility-target:** for-author

---

## Claim 14: "Measured on Claude Code 2.1.347 ...: Claude Code folds `..` lexically before the hook sees the path and writes at the folded path, and a deny rule matches the folded string (N3, Q-049: now verified), so this hook never receives a `..` spelling from it."

**Location:** `hooks/guard-trusted-writes.py:24-33`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the claim against the 2026-12-15 Edit-deny doc for the file tools on 2.1.347; does not establish later releases, Bash, or NotebookEdit (no NotebookEdit `..` row).

`the hook saw T/home/dd-new.json (results/hook-logs.txt), and the file was created at home/dd-new.json ... So Claude Code folds .. lexically before the hook and before the write` (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:120`); row 12 "`..` spellings under the config dir ... DENIED-A" (`:29`); "Claude Code hands the hook a folded absolute path, so a relative or `..` spelling reaches the guard as plain `hard`" (`:140`). The comment keeps the branch for "a caller or release that passes `..` through" (`hooks/guard-trusted-writes.py:30-33`).

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:26,29,120,140,147,206`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "Measured on Claude Code 2.1.347 (same probes): native deny refuses most of these too, because Claude Code resolves links in the call's path and in the path a rule names (the /opt payload paths, the linked checkout CLAUDE.md, a project link to the config dir). It does not follow the per-file links inside a real hooks/ dir, so for a linked hook's checkout path this deny is the only gate."

**Location:** `hooks/guard-trusted-writes.py:42-48`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the outcomes for the three named layouts and the per-file hook-link gap; does not establish the rule-path resolution mechanism (inferred in the source), Edit on the checkout path, or the three unprobed linked layouts (which "most" leaves open).

Outcomes match rows 13, 14, 15 and 17 (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:30-34`); in the bare layout a hook reached through a project link to the config dir is stopped by the symlink-write check, not a deny (`:30`, `:158`), which "most" covers. As with Claim 13, the "because ... in the path a rule names" mechanism is labelled "inferred from the outcomes ... not read from the binary" in the source (`:156`), but this comment presents it under "Measured". Precise version: tag that half "(inferred)".

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:30-34,69,156,158`
**Legibility-target:** for-author

---

## Claim 16: "Gated to 'ask' only when the session is web-tainted, or when its taint marker cannot be read (taint_state(): e.g. an unsearchable taint dir), and then the ask names the error."

**Location:** `hooks/guard-trusted-writes.py:57-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the SOFT branches for Bash and the file tools with EACCES, ENAMETOOLONG and ENOTDIR; does not establish C3's deferred cases (empty sid, relative `CC_WEB_TAINT_DIR`), which read as untainted.

`if err:` / `emit("ask", f"The trusted-policy write guard could not read whether this session fetched web content ({err}), ...` (`hooks/guard-trusted-writes.py:262-266`). Probe "soft, locked taint" → ask naming `PermissionError: [Errno 13]`; "soft long sid" → ask naming `File name too long`; "soft no marker" → defer (`probe-out.txt`); bats cases 115, 117, 118 pass (`bats-4suites.txt`).

**Evidence:** `hooks/guard-trusted-writes.py:238-269`, `probe-out.txt`, `bats-4suites.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: The excepthook comment — installed so it "runs for errors at module level ... as well as in main()"; "leaves with os._exit(0)"; "Python exits 1 once an excepthook returns"; "SystemExit, which emit() and defer() use, never reaches it"; "The line named is the last frame in this file"; "control and format characters are dropped from the error text, as _clean() does below"; "Frames are matched on __file__ as given"

**Location:** `hooks/guard-trusted-writes.py:126-151,173`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers installation order (line 173, before the first module-level filesystem step at 272), exit codes, line attribution for module-level and main()-time errors, invocation by absolute path, relative path, `./hooks/` and a symlink, and the character set; does not establish errors raised during the imports at lines 122-124, which precede installation.

`sys.excepthook = _deny_uncaught` (`:173`) precedes `HOME = Path.home()` (`:272`) and `CONFIG_DIR = config_dir()` (`:292`). `frames = [f for f in traceback.extract_tb(tb) if f.filename == __file__]` / `where = frames[-1].lineno if frames else "?"` (`:147-148`). The module-level probe named "line 286" (the abspath line) and the main()-time probe "line 627" by all four invocation forms, exit 0 (`probe-out.txt`). Filter set `("Cc", "Cf", "Zl", "Zp")` (`:149`) equals `_STRIP_CATS = {"Cc", "Cf", "Zl", "Zp"}` (`:196`) (`probe-out.txt`, "filter sets True"); both replace with a space, then collapse runs. The defer paths (`sys.exit(0)`, `:182,185`) exit 0 with no output in the suite (`assert_defer` cases pass).

**Evidence:** `hooks/guard-trusted-writes.py:122-173,182-185,196-201,272,292`, `probe-out.txt`, `bats-4suites.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: Remedy texts — main()-time: "The error came from this call's input; a call with ordinary input is judged as usual."; setup: "every call it gates (Bash, Edit, Write, MultiEdit) will be refused the same way until the cause is fixed outside Claude ...; retrying here will not help."

**Location:** `hooks/guard-trusted-writes.py:141-144,152-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the deep-nesting and closed-stdin main()-time errors (next ordinary call deferred) and the deleted-cwd module-level error (every call raises at the same line while the cause persists); does not establish that every possible main()-time error is input-caused (no environment-dependent raise inside `main()` was found in a full read, but this is not exhaustive).

Selection: `if any(f.name == "main" for f in frames):` (`:152`). The module-level probe's reason contains "It failed while setting up ... retrying here will not help"; module-level code re-runs on every invocation, so the same env refuses every call (paraphrased — no quote available because this is an inference from process-per-call execution plus the single probe). The main()-time probes' reasons contain "The error came from this call's input", and the following "ordinary after deep" probe (`ls`) deferred (`probe-out.txt`). Within `main()` the filesystem and parse helpers it calls catch their own errors (`_safe_resolve :288-290`, `classify_path`'s abspath `:533-536`, `_is_soft_path :467-479`, `fetch_summary :235-236`, `taint_state :252-255`).

**Evidence:** `hooks/guard-trusted-writes.py:141-160,288-290,533-536,616-719`, `probe-out.txt`, `probe2-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "no deny could be printed: exit 2 still blocks the call"

**Location:** `hooks/guard-trusted-writes.py:169-170`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit-2 fallback with stdout closed; does not establish Claude Code's handling of exit 2 (documented blocking code, not executed here).

`except BaseException:` / `os._exit(2)` (`:169-170`). Module-level error with stdout closed: "module-level, stdout closed rc=2" (`probe-out.txt`); with `sys.stdout` None, `print` is a no-op and `sys.stdout.flush()` raises, reaching the fallback.

**Evidence:** `hooks/guard-trusted-writes.py:161-171`, `probe-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "(tainted, error) for session `sid`. Only a marker that is not there (FileNotFoundError, which a missing taint dir also gives) is untainted. Any other error ... is unknown ... Called only once the call is known to be SOFT"

**Location:** `hooks/guard-trusted-writes.py:239-246`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function's branches and its single caller; does not establish anything about C3's relative `CC_WEB_TAINT_DIR` case beyond noting it.

The error handling matches (`except FileNotFoundError: return False, None` / `except (OSError, ValueError) as e: return None, ...`, `:252-255`) and the only call is in `soft_gate` (`:261`). But "Only a marker that is not there ... is untainted" omits the first branch: `if not sid:` / `return False, None` (`:247-248`), so an empty (or fully filtered) session id is untainted without any lookup. This is the rubric's deferred C3; the docstring should say "a missing marker, or no session id".

**Evidence:** `hooks/guard-trusted-writes.py:238-261`
**Legibility-target:** for-author

---

## Claim 21: Ask text "To stop these asks, make the web-taint directory ({TAINT_DIR}) readable to you."

**Location:** `hooks/guard-trusted-writes.py:263-266`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the remedy against the three error classes the suite builds; does not establish other errno values.

The text is emitted for every non-ENOENT `OSError`/`ValueError` (`:254-255`, `:262-266`). It fits EACCES (mode-000 parent). For ENAMETOOLONG the cause is the session id, and no change to the directory stops the asks; for ENOTDIR the "directory" is a regular file, so "readable" is not the fix (it must be a directory). Probe "soft long sid" printed this remedy beside `File name too long` (`probe-out.txt`). The error itself is named in every case, so the ask is correct; only the remedy is narrower than stated. Precise version: "make the web-taint directory a directory you can search", or name the remedy per errno.

**Evidence:** `hooks/guard-trusted-writes.py:254-266`, `probe-out.txt`
**Legibility-target:** for-author

---

## Claim 22: main() comment — "Only a malformed document defers (JSONDecodeError and UnicodeDecodeError are both ValueError). Anything else, e.g. RecursionError ..., or an unreadable stdin, goes to _deny_uncaught (H2). The bytes are decoded as UTF-8 here ... Not covered: an integer literal past Python's 4300-digit limit raises ValueError and defers; Claude Code's JSON.stringify cannot produce one."

**Location:** `hooks/guard-trusted-writes.py:617-629`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the Python side (all probe rows in Claim 5) and the JavaScript fact that `JSON.stringify` serialises a Number in at most 17 significant digits (exponent form beyond) and throws on BigInt; does not establish that Claude Code builds hook stdin with `JSON.stringify`, nor a stdin that fails at interpreter start-up (directory: exit 1 before any Python code).

`except ValueError:` / `defer()` (`:628-629`). Probe rows "big int" (defer), "invalid utf8" (defer), "deep ..." (deny, `RecursionError`), closed fd 0 (deny, `AttributeError`), "ascii codec non-ascii" (deny) (`probe-out.txt`, `probe2-out.txt`). The JavaScript half is paraphrased — no quote available because it is a language-spec fact, not code in this repo.

**Evidence:** `hooks/guard-trusted-writes.py:616-629`, `probe-out.txt`, `probe2-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "Taint is read only in the SOFT branches (soft_gate), after every HARD branch has decided: a taint check that raises cannot touch a HARD decision."

**Location:** `hooks/guard-trusted-writes.py:637-638`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every reference to `TAINT_DIR`, `taint_state`, `soft_gate` and `fetch_summary` in the file and the HARD outcomes under an unreadable taint dir; does not establish SOFT-path behaviour beyond Claim 16.

`taint_state` is called only at `:261` (inside `soft_gate`); `soft_gate` only at `:665` (after the Bash `hard` emit at `:652`, which exits) and `:715` (after the `hard` defer `:681`, `hard-dotdot` emit `:700`, `hard-resolved` emit `:708`); `TAINT_DIR` is otherwise used only in `soft_gate`'s texts (paraphrased — no quote available because this is a grep across the file). Probe: "hard bash, locked taint" → deny; "hard covered Write, locked taint" → defer (`probe-out.txt`); bats 114 and 117 pass.

**Evidence:** `hooks/guard-trusted-writes.py:175,257-269,640-719`, `probe-out.txt`, `bats-4suites.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: Version-tagged comments — "no deny rule names it as given (Claude Code 2.1.347 folds it first, see the header)"; "Claude Code 2.1.347 never sends one: it folds `..` before the hook, writes at the folded path, and a deny rule matches that"; "a defer is a gate only where Claude Code itself folds or resolves it (measured on 2.1.347, header)"

**Location:** `hooks/guard-trusted-writes.py:485-486,502-505,682-684`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the Edit-deny doc's rows 9, 12 and 14-17 for the file tools; does not establish later releases or the inferred rule-path mechanism (Claim 15).

Same sources as Claims 14-15: `docs/working/research-2026-12-15-edit-deny-untested-cases.md:26,29,120,140`. "never sends one" is the doc's "the hook receives a folded absolute path" (`:184`).

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:26,29,120,140,184`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: Suite comments — use case 5 "Input that is well formed but cannot be read (deep nesting, a closed stdin), and any other error the hook does not catch, is a deny (H2)"; LONG_SID "longer than NAME_MAX (255), so stat() on the marker raises ENAMETOOLONG as root too"; "The line named is the guard's own innermost frame (the abspath call in config_dir())"

**Location:** `test/hooks/guard-trusted-writes.bats:17-18,790-792,899-900`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deep nesting and closed stdin (the latter by probe; no bats case exercises it) and the line attribution; does not establish root behaviour (uid 1000 here; ENAMETOOLONG is uid-independent).

Closed stdin denies (`probe2-out.txt`); deep nesting denies (`bats-4suites.txt`, case 121); the uncaught case asserts `*"os.path.abspath(cfg)"*` on the named line and passes; that is line 286, `return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"`.

**Evidence:** `test/hooks/guard-trusted-writes.bats:17-18,790-792,887-905`, `hooks/guard-trusted-writes.py:286`, `probe2-out.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26a: Commit 2f46b863 — "Seven bats cases; six fail at cc4e280f."; "a HARD-tier write ran under bypassPermissions"; `Live-verified:` "base guard exits 1 on every call and the linked hook's checkout file is overwritten under bypassPermissions; fixed guard exits 0, HOOKDENY on that Write and on the Bash hooks write in default and bypassPermissions modes, ordinary calls run (results/live.txt)"

**Location:** commit 2f46b863 message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case counts (executed) and the trailer against `results/live.txt` (static); does not establish the live run itself (not re-run: live `claude` is out of bounds here).

`prior-cc4-vs-2f4.txt`: six `not ok` among the seven new cases. `results/live.txt`: `guard exits:  5 guard rc=1;` (base, both modes; the sixth call is a Read the matcher skips), `- opt/cw/hooks/x.sh : 'echo x\n'` / `+ opt/cw/hooks/x.sh : 'echo w\n'` (base bypass), `HOOKDENY` on the checkout Write and Bash row and `guard exits:  5 guard rc=0;` in both fixed sessions, `RAN ... | ls` and `notes.txt` in all four.

**Evidence:** `prior-cc4-vs-2f4.txt`, `runs/guard-taint-check-2026-12-15/results/live.txt:10,21-24,29-35,40-46`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26b: Commit 2f46b863 — "sys.excepthook denies, naming the error and line" and "only per-file hook links are guard-only"

**Location:** commit 2f46b863 message
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both statements as of 2f46b863 and their corrections; does not call for rewriting history (the later commits already record the corrections).

At 2f46b863 the deny named the innermost frame's line, a stdlib one ("line 401" in `prior-2f4-vs-7a0.txt`), not the guard's; 7a0d3425's message records this as R1. "Only per-file hook links are guard-only" holds for the layouts probed; the Edit-deny doc's Limits list three linked layouts not probed (`docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`), and 7a0d3425's message corrects it in those terms ("holds for the layouts the Edit-deny probes tried; a whole linked config dir, a linked settings*.json and a linked ~/CLAUDE.md were not probed").

**Evidence:** `prior-2f4-vs-7a0.txt`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`, commit 7a0d3425 message
**Legibility-target:** for-author

---

## Claim 27: Commit 7a0d3425 — "Both new assertions fail on 2f46b863. Four suites 168/168; hermeticity lint clean."; correction of 2f46b863's message; `Live-verified:` vs `results/live-pass1.txt`

**Location:** commit 7a0d3425 message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two failures, the 168 count, the correction's wording against the Edit-deny doc and the trailer against `live-pass1.txt`; does not establish that 168/168 passed at 7a0d3425 (count only) or the live run itself.

`prior-2f4-vs-7a0.txt`: `not ok 120` (line attribution) and `not ok 121` (deep nesting), all else ok; 126 guard cases + 42 = 168. `live-pass1.txt`: fixed `guard exits:  5 guard rc=0;`, HOOKDENY rows in both fixed modes, base `rc=1` and `+ opt/cw/hooks/x.sh : 'echo w\n'` under bypass.

**Evidence:** `prior-2f4-vs-7a0.txt`, `runs/guard-taint-check-2026-12-15/results/live-pass1.txt:10,21-24,29-35,40-46`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28a: Commit f86c1569 — "The two changed assertions fail on 7a0d3425." (and R2 "both suite triggers check it")

**Location:** commit f86c1569 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which f86c1569 test changes fail on 7a0d3425's guard; does not establish anything about the guard's behaviour beyond those cases.

f86c1569 adds three assertion sets (`git diff 7a0d3425 f86c1569 -- test/hooks/guard-trusted-writes.bats`): `until the cause is fixed` in the module-level case, the wording checks in the deep-nesting case, and the new ASCII-codec case. On 7a0d3425 two fail (`not ok 121` deep nesting, `not ok 122` ASCII codec); the module-level wording check passes (`ok 120`) (`prior-7a0-vs-f86.txt`). So the failing two are one changed assertion and one new case. Precise version: "The deep-nesting wording check and the new ASCII case fail on 7a0d3425."

**Evidence:** `test/hooks/guard-trusted-writes.bats:898,919-928`, `prior-7a0-vs-f86.txt`
**Legibility-target:** for-author

---

## Claim 28b: Commit f86c1569 — "Four suites 169/169; hermeticity lint clean."; A6 description; `Live-verified:` vs `results/live-pass2.txt`

**Location:** commit f86c1569 message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 169/169, the lint and the trailer's described rows; does not establish the provenance of `live-pass2.txt` (Claim 11).

`bats-4suites.txt` `exit=0`, 169 ok; `lint.txt` clean, 140 files; A6 reproduces (`not ok 122` on 7a0d3425); `live-pass2.txt` shows the rows the trailer describes.

**Evidence:** `bats-4suites.txt`, `lint.txt`, `prior-7a0-vs-f86.txt`, `runs/guard-taint-check-2026-12-15/results/live-pass2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 7** (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:168`): "refused by Claude Code itself in every run ... base and fixed alike" — the fixed runs show HOOKDENY (the guard denied first), not Claude Code's own refusal; say the native refusal is shown in the base runs only.

### Mostly Accurate
- **Claim 9b** (research doc `:190`): R2 "Fails on 7a0d3425" — only the deep-nesting trigger's wording check fails there; the module-level one passes.
- **Claim 13** (`guides/bare-host-hook-wiring.md:115-118`): the rule-link-resolution mechanism is inferred in the source doc; mark it so.
- **Claim 15** (`hooks/guard-trusted-writes.py:42-48`): same — "because ... in the path a rule names" sits under "Measured" but is inferred.
- **Claim 20** (`hooks/guard-trusted-writes.py:239-242`): "Only a marker that is not there ... is untainted" omits the empty-sid branch (`:247-248`; C3).
- **Claim 21** (`hooks/guard-trusted-writes.py:265-266`): "make the web-taint directory readable" is the remedy for EACCES only; wrong for ENAMETOOLONG (the sid) and ENOTDIR (a file where the dir should be).
- **Claim 26b** (commit 2f46b863): "naming the error and line" named a stdlib line at that commit, and "only per-file hook links are guard-only" holds for the probed layouts only; both already corrected by 7a0d3425.
- **Claim 28a** (commit f86c1569): "The two changed assertions fail" = one changed assertion (deep nesting) plus one new case (ASCII codec).

### Unverifiable
- **Claim 11** (research doc `:199`, f86c1569 trailer): `live-pass2.txt` is byte-identical to `live-pass1.txt` and records no guard revision; a run header with the guard's checksum, or a re-run, would settle it.

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to the output path below, structured per the code-fact-check skill."
- **Answered:** yes. All seven focus areas checked: (1) no taint read before a HARD decision, missing marker untainted, other errnos ask naming the error (Claims 16, 20, 23); (2) excepthook placement, line attribution, remedy selection and both texts, exit 2, character set (Claims 17-19); (3) UTF-8 bytes, ValueError-only defer, 4300-digit note (Claims 5, 22); (4) 2.1.347 comments against the Edit-deny doc (Claims 14, 15, 24); (5) guide lines (Claims 12, 13); (6) research doc table, review-fix loop, counts (Claims 1-11); (7) the three commit messages and trailers (Claims 26a-28b). The suite (169/169) and the prior-commit failure counts were executed.
- **Out of scope:** live `claude` re-runs (forbidden here), so `Live-verified:` trailers were checked against the stored results only; whether Claude Code forwards unknown `tool_input` keys or builds stdin with `JSON.stringify`; hallucination-log writes (single-output-file rule).
- **Escalate:** none blocking. The single Incorrect (Claim 7) is a misreading of the doc's own stored results, not a code defect. Claim 21's remedy text is user-facing: worth a one-line fix if the branch is touched again.
