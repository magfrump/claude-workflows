Commit: f86c1569

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-guard-taint-check-fail-closed (branch fix/guard-taint-check-fail-closed)
**Scope:** `git diff main...HEAD` (merge-base cc4e280f, HEAD f86c1569), excluding `docs/reviews/`; plus the commit messages of 2f46b863, 7a0d3425, f86c1569. Final confirming replicate (k=3).
**Checked:** 2026-12-15
**Total claims checked:** 30
**Summary:** 24 verified, 4 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The relevant prior pattern family is "test-count claimed in a commit message but the suite holds N" (entries for 59ca38f, 37c5ea9, f4f3fe78). Every count on this branch was recounted per commit (Execution E4) and none matches that pattern.

## Execution records (shared by the executed claims below)

All scratch output lives in `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-guard-taint-check-fail-closed/fcf1/` (shortened below to `fcf1/`). Host: uid 1000, Python 3.11.2. The live `claude` binary was not run, and nothing used the network.

- **E1** — `timeout 600 bats test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats test/link-claude-home-wiring.bats test/hooks/hermetic-git.bats > fcf1/bats-head.txt 2>&1`. cwd: the worktree. Exit 0. Started 2026-12-15T23:45:29Z. Result: 169 `ok`, 0 `not ok`, and none skipped among the taint cases.
- **E2** — `bash fcf1/cross.sh <tests-commit> <guard-commit> <out>`. The script `git archive`s the tests commit into a fresh `mktemp -d` under `fcf1/`, `cd`s into it, overwrites `hooks/guard-trusted-writes.py` with the guard commit's copy, and runs `timeout 500 bats test/hooks/guard-trusted-writes.bats`. Started 2026-12-15T23:47:34Z. bats exited 1 in all three runs, as the failing cases predict. Outputs:
  - `fcf1/A-t2f46-gcc4e.txt` (tests 2f46b863, guard cc4e280f): not ok 114, 115, 116, 117, 118, 120.
  - `fcf1/B-t7a0d-g2f46.txt` (tests 7a0d3425, guard 2f46b863): not ok 120 ("line 401: line = f.readline().strip()") and 121.
  - `fcf1/C-tf86c-g7a0d.txt` (tests f86c1569, guard 7a0d3425): not ok 121 (the "this call's input" assertion) and 122 (the ASCII-codec case).
- **E3** — `bash fcf1/probe.sh > fcf1/probe-out.txt 2>&1`. The script makes its own `mktemp -d`, `cd`s into it, and sets a temp HOME and CC_WEB_TAINT_DIR. Each guard call runs under `timeout 20`. Exit 0. Started 2026-12-15T23:51:57Z. It has 12 numbered probes, cited below as E3.n.
- **E4** — `git show <c>:<suite> | grep -c '^@test'` over the four suites at each commit: cc4e280f 160, 2f46b863 167, 7a0d3425 168, f86c1569 169. Also `git rev-parse` of the two live-pass result blobs (identical, e2a8b9e1). cwd: the worktree. Exit 0, about 2026-12-15T23:53Z. The output was read in-session and not captured to a file. It is static git data and can be re-run.

---

## Claim 1: "Six cases fail at cc4e280f (the guard there exits 1 with a traceback, or defers); all pass after the fix."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the six cases the reproduction filter selects (`unreadable taint|too long for a marker|regular file: SOFT|uncaught error`) and the 7 new cases of 2f46b863 run against the cc4e280f guard. It does not establish the uid-0 behaviour of the three mode-000 cases, which skip as root and were run here only as uid 1000.

E2-A, with 2f46b863's tests against cc4e280f's guard, fails exactly 114-118 and 120. Case 119, "a missing taint dir is no taint: SOFT defers, as before", passes, as its "as before" says. E1 shows all of them pass at HEAD.

**Evidence:** `fcf1/A-t2f46-gcc4e.txt`, `fcf1/bats-head.txt`, `test/hooks/guard-trusted-writes.bats:802-905`

---

## Claim 2: "`main()` (base `:516-611`) … computed `tainted = …exists()` at `:528`, before `bash_targets()` (`:532`) or `classify_path()` (`:568`). `tainted` was read only in the two SOFT branches (`:554`, `:605`)"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:31`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited base line numbers and the two SOFT read sites. It does not cover other base-file line citations in the doc, such as `:176-228` (spot-checked only: `HOME = Path.home()` is at `:176`).

`git show cc4e280f:hooks/guard-trusted-writes.py | grep -n` gives `516:def main():`, `528:    tainted = bool(sid) and (TAINT_DIR / sid).exists()`, `532:        tier = bash_targets(cmd)`, `554:        if tier == "soft" and tainted:`, `567:        fp = str(fp)`, `568:        tier = classify_path(fp)` and `605:        if tier == "soft" and tainted:`. The base file is 614 lines long.

**Evidence:** `cc4e280f:hooks/guard-trusted-writes.py:516-611`

---

## Claim 3: "`Path.exists()` on Python 3.11.2 returns False for ENOENT, ENOTDIR, EBADF and ELOOP, and raises anything else (EACCES, ENAMETOOLONG)."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:32` (and the `taint_state` docstring, `hooks/guard-trusted-writes.py:244-246`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers CPython 3.11.2's `pathlib`, which is what this host runs. It does not establish the behaviour on later Pythons, where the ignored-errno set differs.

E3.11 prints `pathlib._IGNORED_ERRNOS` as `(2, 20, 9, 40)`, that is ENOENT, ENOTDIR, EBADF and ELOOP. `Path.exists` re-raises any `OSError` for which `_ignore_error` is false (stdlib source read with `inspect`: `except OSError as e: if not _ignore_error(e): raise; return False`). It also returns False on `ValueError`, which the claim does not mention but which does not contradict it.

**Evidence:** `fcf1/probe-out.txt` (E3.11)

---

## Claim 4: Invariant line — "Malformed stdin defers … when module-level setup succeeded; if that setup raises, the excepthook denies every call, malformed stdin included … a `RecursionError` … denies … stdin is decoded as UTF-8 …, an unreadable or closed stdin denies, and the deny reason tells a per-call input error … from a setup error … Still deferring: an integer literal past Python's 4300-digit limit"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:43`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these inputs at HEAD: closed stdin, deep nesting, non-JSON stdin under a failing setup, a 5000-digit integer, and invalid UTF-8. It does not cover an unreadable (EIO) stdin as distinct from a closed one.

- E3.2: closed stdin gives a deny naming `line 627` and `AttributeError: 'NoneType' object has no attribute 'buffer'`, with the per-call remedy.
- E3.8: with a deleted cwd and `CLAUDE_CONFIG_DIR=rel`, both an `ls` call and the stdin `not json` give the setup-remedy deny naming line 286.
- E3.9: deep nesting gives a deny naming `RecursionError` with the per-call remedy, and the next ordinary call exits 0 with no output.
- E3.6: a HARD Bash payload with a 5000-digit integer exits 0 with no output (defer), as the "Still deferring" clause says.

**Evidence:** `fcf1/probe-out.txt` (E3.2, E3.6, E3.8, E3.9), `hooks/guard-trusted-writes.py:626-629`

---

## Claim 5: "`hooks/guard-trusted-writes.py` was 614 lines and is now about 700"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:62`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the line counts at cc4e280f and f86c1569. It does not judge the S8 argument that follows the counts.

`git show cc4e280f:… | wc -l` gives 614. `wc -l hooks/guard-trusted-writes.py` at HEAD gives 722, after two review-fix passes added about 20 lines. Precise version: "now 722".

**Evidence:** `hooks/guard-trusted-writes.py:1-722`

---

## Claim 6: Error-class table — line numbers `:627`, `:250` (was `:528`), `:272`, `:286`, `:301`/`:316`/`:322` and their outcomes, including `emit()` "a closed stdout exits 0 with no output and a broken pipe exits 120 … `os._exit(2)` applies only when the excepthook's own print fails"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:109-118`
**Type:** Reference / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each cited line's content at HEAD and the measured outcomes of the `:627`, `:286` and `emit()` rows. For the `:272` row it covers the RuntimeError mechanism, but only by reading the source: no uid without a passwd entry was built. It does not establish that the table covers every raise-before-decision step.

The cited lines at HEAD:
- `:627`: `data = json.loads(sys.stdin.buffer.read().decode("utf-8"))`
- `:250`: `os.stat(TAINT_DIR / sid)`
- `:272`: `HOME = Path.home()`
- `:286`: `return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"`
- `:301`: `CONFIG_DIR.glob("settings*.json")`, inside a `try`
- `:316`: `(CONFIG_DIR / "hooks").iterdir()`, inside a `try`
- `:322`: `_t.is_dir()`, inside a `try`

`Path.home()` returns `cls("~").expanduser()`, which raises `RuntimeError("Could not determine home directory.")` when `os.path.expanduser` leaves the `~` in place (stdlib source). E3.10 shows that HOME unset on this host falls back to `/home/node` through pwd, as the row says.

The `emit()` row was measured:
- E3.4: with a closed stdout, a HARD deny exits 0 with no output.
- E3.5: with a broken pipe, it exits 120 and prints `BrokenPipeError` at shutdown.
- E3.3: with a closed stdout on the excepthook path, it exits 2.

**Evidence:** `hooks/guard-trusted-writes.py:250`, `:272`, `:286`, `:301`, `:316`, `:322`, `:627`, `fcf1/probe-out.txt` (E3.3-E3.5, E3.10)

---

## Claim 7: Test counts — "167 of 167 pass", "Tests after pass 1: the four suites, 168 of 168", "Tests after pass 2: the four suites, 169 of 169"

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:172`, `:197`, `:199`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `@test` counts of the four named suites at each commit and the 169/169 pass at HEAD. It does not cover the historical pass results at 2f46b863 and 7a0d3425, which were counted but not re-run.

E4 gives 167 at 2f46b863, 168 at 7a0d3425 and 169 at f86c1569. E1 gives 169 `ok` and 0 `not ok` at HEAD.

**Evidence:** `fcf1/bats-head.txt`, E4

---

## Claim 8: Pass 1 — "R1 … It now names the last frame in the guard's own file … Fails on 2f46b863 ("line 401: f.readline()")" and "A1 … New case "deeply nested stdin …" fails on 2f46b863."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:181-182`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both failing assertions on the 2f46b863 guard. It does not cover A1's "Reachability not established" caveat, which is a statement about Claude Code and outside this sandbox.

E2-B fails 120 with `# line 401:             line = f.readline().strip()` and fails 121, the deep-nesting case. `git show 2f46b863:hooks/guard-trusted-writes.py | sed -n 401p` gives `line = f.readline().strip()`. In other words, the posixpath frame's line number was reported against the guard's file.

**Evidence:** `fcf1/B-t7a0d-g2f46.txt`, `2f46b863:hooks/guard-trusted-writes.py:401`

---

## Claim 9: Pass 2 — "R2 … The excepthook now picks the remedy by whether a `main` frame is among the guard's own frames; both suite triggers check their wording. Fails on 7a0d3425." / "A6 … Stdin is now read as bytes and decoded as UTF-8; new bats case, fails on 7a0d3425." / C6, C7, C9, C11 changes

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:190-192`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the R2 and A6 failures on 7a0d3425 and the presence of the C6, C7, C9 and C11 edits at HEAD. It does not cover the C8 and C10 wording, which Claims 4 and 24 verify.

E2-C fails 121 on `[[ "$why" == *"this call's input"* ]]`. The 7a0d3425 text reads "Every Bash, Edit and Write call will be refused the same way until the cause is fixed outside this session". E2-C also fails 122, the ASCII-codec case, on `assert_decision deny`.

The C-series edits are present at HEAD:
- C6/C9: `:156-160` reads `"(Bash, Edit, Write, " "MultiEdit) … outside Claude, in your own shell"`.
- C7: `:255` reads `return None, _clean(f"{type(e).__name__}: {e}", 300)`.
- C11: `:150` reads `for c in f"{exc_type.__name__}: {exc}"[:2000])`.

Both suite triggers check the wording: `test/hooks/guard-trusted-writes.bats:898` checks `*"until the cause is fixed"*`, and `:921-922` checks `*"this call's input"*` and its negation.

**Evidence:** `fcf1/C-tf86c-g7a0d.txt`, `hooks/guard-trusted-writes.py:150-160`, `:255`, `test/hooks/guard-trusted-writes.bats:898`, `:919-922`

---

## Claim 10: "Live re-check after the pass-2 fix … `results/live-pass2.txt`, the same rows again; it also shows the guard reading stdin as bytes works under the real `claude` (every fixed-guard call exits 0 with the expected decision)."

**Location:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:199`
**Type:** Reference / Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rows in `live-pass2.txt`, which do show the expected decisions. It does not establish that the run used the pass-2 (bytes-reading) guard, because the stored file cannot tell the pass-1 and pass-2 guards apart.

`git rev-parse` of `results/live-pass1.txt` and `results/live-pass2.txt` gives the same blob, `e2a8b9e12d8e30275157a490b78a26544dde27e4`, for both. Neither file records the guard's revision or a hash of it (paraphrased — no quote available because the claim concerns the absence of any revision line in a 50-line file; the only header line is `claude --version: 2.1.348 (Claude Code)`). Identical output is what a deterministic, masked harness would print for either guard, so this is consistent with the claim but does not demonstrate it. To verify it, re-run `run-live.sh` against f86c1569 with the guard's `git hash-object` logged into the output. The live `claude` binary was not run in this review (block rule).

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live-pass1.txt:1-50`, `runs/guard-taint-check-2026-12-15/results/live-pass2.txt:1-50`

---

## Claim 11: "For the linked hooks the guard is the only gate: no deny rule names a hook's checkout path, and Claude Code (2.1.347) does not follow the links inside a real `hooks/` directory, so without the guard the write would only prompt (or run under `bypassPermissions`, or under another hook's `allow`). NotebookEdit on that path is not gated at all: the guard's matcher leaves it out … (rows 15-16)."

**Location:** `guides/bare-host-hook-wiring.md:109-114`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Write, per the probe rows 15, 16 and 19 and the matcher. It does not establish the same for Edit or MultiEdit on that path; the probe doc says "Edit on it was not probed" and infers it.

The probe doc reports:
- Row 15: `Write | none, silent, ask / allow / real guard | **PROMPTED / RAN (file changed) / HOOKDENY**`
- Row 16: `NotebookEdit | … | **PROMPTED / RAN (file changed)**`
- Row 19: "rows 15-16 RAN in `bypassPermissions`"

The guard's matcher, at `hooks/wiring.json:72`, is `"matcher": "Edit|Write|MultiEdit|Bash"`, with no NotebookEdit. The mechanism is in the probe doc at `:156`: "It does not reach inside a real `hooks/` dir to the targets of the links stored there".

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:32-36`, `:152-153`, `:156`, `hooks/wiring.json:72`

---

## Claim 12: "The linked `CLAUDE.md` is covered twice: Claude Code 2.1.347 resolves the link that the `~/.claude/CLAUDE.md` deny rule names and refuses the checkout path too (… row 17)."

**Location:** `guides/bare-host-hook-wiring.md:114-117`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the outcome, which was measured: native deny refuses the checkout `CLAUDE.md`. It does not establish two parts of the sentence. The first is the stated mechanism, which the probe doc marks as inferred. The second is the guard's half of "twice": native deny refused before the hook ran, so the guard's deny is read from the code, not observed.

Row 17 reads `Old bare-host layout: CLAUDE.md by its checkout path | Write | all five | DENIED-A`, which confirms the outcome. On the mechanism, the probe doc says (`:156`): "That second mechanism is inferred from the outcomes (a call path with no link in it was denied), not read from the binary." The E3 table gives the guard's part as "(would deny)" in parentheses, which that doc defines as "inferred from `classify_path` and `main()` … because native deny refused the call before the hook ran" (`:140`, `:154`). Precise version: "Claude Code 2.1.347 refuses the checkout path too (row 17; by the probe doc's inference, it resolves the link the rule names)".

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:34`, `:140`, `:154`, `:156`

---

## Claim 13: Header N13 text — "Measured on Claude Code 2.1.347 …: Claude Code folds `..` lexically before the hook sees the path and writes at the folded path, and a deny rule matches the folded string (N3, Q-049: now verified), so this hook never receives a `..` spelling from it." Same facts at `:485-486` (classify_path docstring), `:502-505`, `:682-684`.

**Location:** `hooks/guard-trusted-writes.py:24-33`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probed file-tool spellings (rows 9 and 12, E2 row 9's hook log) on 2.1.347. "Never receives" does not cover unprobed tools or spellings, or releases after 2.1.347; the comment itself names its version.

The probe doc reports the facts the comment states:
- `:120`: "the hook saw `T/home/dd-new.json` … So Claude Code folds `..` lexically before the hook and before the write."
- Row 12: `` `..` spellings under the config dir, relative path into it | Write | all five | DENIED-A ``.
- `:140`: "Claude Code hands the hook a folded absolute path".

The comment's remaining kernel rationale ("for a caller or release that passes `..` through") is design rationale and was not verdicted.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:26`, `:29`, `:120`, `:140`, `:147`

---

## Claim 14: "Measured on Claude Code 2.1.347 (same probes): native deny refuses most of these too, because Claude Code resolves links in the call's path and in the path a rule names (the /opt payload paths, the linked checkout CLAUDE.md, a project link to the config dir). It does not follow the per-file links inside a real hooks/ dir, so for a linked hook's checkout path this deny is the only gate."

**Location:** `hooks/guard-trusted-writes.py:42-48`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the measured outcomes: rows 13, 14 and 17 refuse, and row 15 does not. It does not establish two things. One is the "resolves … in the path a rule names" half of the "because" clause, which the probe doc infers rather than measures. The other is "only gate" for Edit and MultiEdit, since only Write was probed on the checkout hook path.

The outcomes match the probe rows:
- Row 14: `` Image layout: a hook or `CLAUDE.md` by its real `/opt` path | … | DENIED-A (Write) ``.
- Row 17: DENIED-A.
- Row 13: DENIED-B, with the bare-layout `hooks/x.sh` exception that the comment's "most" covers.
- Row 15: no refusal.

The comment puts the "because" clause under "Measured", but the probe doc (`:156`) says that mechanism "is inferred from the outcomes …, not read from the binary". The probe doc's `:153` also says "Edit on it was not probed". Precise version: "Measured …: native deny refuses most of these too (inferred mechanism: …)", with "for Write" on the only-gate clause.

**Evidence:** `docs/working/research-2026-12-15-edit-deny-untested-cases.md:30-34`, `:151-156`

---

## Claim 15: "Gated to "ask" only when the session is web-tainted, or when its taint marker cannot be read (taint_state(): e.g. an unsearchable taint dir), and then the ask names the error."

**Location:** `hooks/guard-trusted-writes.py:57-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers SOFT writes by Write and by Bash in three states: mode-000 parent, long sid, and taint dir as a file. It does not cover a relative or empty `CC_WEB_TAINT_DIR` or an empty session id, which read as untainted (C3, deferred).

E1 passes "unreadable taint dir: a SOFT write asks and names the error, by Bash and by Write", the long-sid case and the regular-file case. E3.12 gives `"permissionDecision": "ask"` with `could not read whether this session fetched web content (NotADirectoryError: …)`. The code at `:261-266`:

```python
    tainted, err = taint_state(sid)
    if err:
        emit("ask", f"The trusted-policy write guard could not read whether this session "
```
(excerpt ends :263; enclosing soft_gate() continues to :269 — read)

**Evidence:** `hooks/guard-trusted-writes.py:247-269`, `fcf1/bats-head.txt`, `fcf1/probe-out.txt` (E3.12)

---

## Claim 16: Excepthook comment — "sys.excepthook is what Python calls with an uncaught exception just before it exits 1; it runs for errors at module level … as well as in main() … leaves with os._exit(0) … SystemExit, which emit() and defer() use, never reaches it. The line named is the last frame in this file … Frames are matched on __file__ as given"

**Location:** `hooks/guard-trusted-writes.py:126-140`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hook being installed before the module-level setup (`:173`, ahead of `:175` onward), the module-level and `main()` triggers, the line attribution, and the fact that ordinary emit/defer exits bypass the hook. Errors raised during the imports on `:123-124` fall before installation and are not covered, and neither is a signal-killed hook (research pre-mortem 5). "Claude Code reads the JSON only on exit 0" is Claude Code's documented hook protocol and was not exercised live here.

`sys.excepthook = _deny_uncaught` is at `:173`, and the first module-level step that can raise, `HOME = Path.home()`, is at `:272`. Frames are filtered with `[f for f in traceback.extract_tb(tb) if f.filename == __file__]` at `:147`.

- E3.8, a module-level error, names `line 286`, which is `os.path.abspath(cfg)`.
- E3.9, the deep-nesting error in `main()`, names `line 627`.
- E1's bats case at `:887-905` asserts that the named line holds `os.path.abspath(cfg)`.

`emit()` and `defer()` end with `sys.exit(0)` (`:182`, `:185`). Every non-deny probe exits 0 without the excepthook's text, which is consistent with SystemExit bypassing the hook.

The base guard's exit 1 being "no opinion" is backed by the committed live artifact `results/live.txt`: `guard exits:  5 guard rc=1;` plus `- opt/cw/hooks/x.sh : 'echo x\n'` / `+ … 'echo w\n'` under `live-base-bypassPermissions`.

**Evidence:** `hooks/guard-trusted-writes.py:145-173`, `fcf1/probe-out.txt` (E3.8, E3.9), `runs/guard-taint-check-2026-12-15/results/live.txt:13-24`

---

## Claim 17: Remedy texts — module-level: "every call it gates (Bash, Edit, Write, MultiEdit) will be refused the same way until the cause is fixed outside Claude"; main(): "The error came from this call's input; a call with ordinary input is judged as usual." (selection: "one in main() came from this call's input … one in the module-level setup refuses every call")

**Location:** `hooks/guard-trusted-writes.py:141-144`, `:152-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers selection by `any(f.name == "main" for f in frames)`. It covers both texts being true for the two reachable trigger classes: a module-level error reruns on every call before stdin is read, and a main() error leaves the next ordinary call unaffected. It does not establish that every possible main()-time error comes from the call's input. A closed stdin (E3.2) gets the "this call's input" text even though the cause is the pipe rather than the content; its "next call judged as usual" half still holds.

`if any(f.name == "main" for f in frames):` is at `:152`.

- Module-level: E3.8 sends two consecutive calls (`ls`, then `not json`) with the same environment. Both are denied with the setup remedy. The setup runs at import, before `main()` reads stdin, so even malformed input cannot reach the defer.
- main(): E3.9 denies the deep-nesting call with the per-call remedy, and the following ordinary `ls` call exits 0 with no output, so it is judged as usual.

**Evidence:** `hooks/guard-trusted-writes.py:152-160`, `fcf1/probe-out.txt` (E3.2, E3.8, E3.9)

---

## Claim 18: "control and format characters are dropped from the error text, as _clean() does below"

**Location:** `hooks/guard-trusted-writes.py:137-139`, `:149-151`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the category set, which is identical in both places. It does not cover whitespace collapsing: the excepthook collapses all whitespace runs, while `_clean` collapses only runs of spaces, so the two are not byte-identical in output.

The excepthook (`:149`) uses `" " if unicodedata.category(c) in ("Cc", "Cf", "Zl", "Zp") else c`, and `_STRIP_CATS` (`:196`) is `{"Cc", "Cf", "Zl", "Zp"}`.

**Evidence:** `hooks/guard-trusted-writes.py:149-151`, `:196-201`

---

## Claim 19: "no deny could be printed: exit 2 still blocks the call"

**Location:** `hooks/guard-trusted-writes.py:169-170`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the excepthook path with a closed stdout. It does not cover `emit()`'s print failures (closed stdout exits 0 and a broken pipe exits 120), which the research doc's table records as not covered.

E3.3 (closed stdin and closed stdout) exits 2. `print` to a `None` stdout is a no-op, and `sys.stdout.flush()` at `:168` then raises AttributeError, which `except BaseException:` turns into `os._exit(2)`.

**Evidence:** `hooks/guard-trusted-writes.py:161-171`, `fcf1/probe-out.txt` (E3.3, E3.4, E3.5)

---

## Claim 20: taint_state docstring — "Only a marker that is not there (FileNotFoundError, which a missing taint dir also gives) is untainted. Any other error … is unknown … Called only once the call is known to be SOFT, so no HARD decision waits on it."

**Location:** `hooks/guard-trusted-writes.py:238-246`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the call sites and the error mapping. It does not cover the empty-sid case, which returns untainted with no stat (`:247-248`) and which the docstring does not mention.

`taint_state` has one caller, `soft_gate` (`:261`). `soft_gate` is called only at `:665` and `:715`, inside `if tier == "soft":`. The HARD branches before those calls end in `emit`/`defer`, which exit: `:643-663` for Bash, and `:678-713` for the file tools. Grepping `TAINT_DIR` finds it used only at `:175` (construction), `:250`, `:266` and `:269`. The bats case "a missing taint dir is no taint: SOFT defers" passes (E1).

**Evidence:** `hooks/guard-trusted-writes.py:238-269`, `:637-719`, `fcf1/bats-head.txt`

---

## Claim 21: "Taint is read only in the SOFT branches (soft_gate), after every HARD branch has decided: a taint check that raises cannot touch a HARD decision."

**Location:** `hooks/guard-trusted-writes.py:637-638`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every HARD branch of `main()` under the three taint-raise triggers in the suite. It does not cover the "hard" defer class's eventual outcome inside Claude Code; it covers only that the defer is reached.

This is the same call-site trace as Claim 20. In E1, "unreadable taint dir: HARD Bash writes and the guard's own file-tool denies still deny" (4 denies and 1 defer) passes, as do the long-sid HARD denies. All of these fail on cc4e280f (E2-A).

**Evidence:** `hooks/guard-trusted-writes.py:637-719`, `test/hooks/guard-trusted-writes.bats:802-865`, `fcf1/A-t2f46-gcc4e.txt`

---

## Claim 22: main() comment — "Only a malformed document defers (JSONDecodeError and UnicodeDecodeError are both ValueError). Anything else … goes to _deny_uncaught (H2). The bytes are decoded as UTF-8 here … an ASCII codec (PYTHONIOENCODING=ascii) would raise UnicodeDecodeError on a valid HARD payload … and that would defer."

**Location:** `hooks/guard-trusted-writes.py:617-623`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `except ValueError` clause, the UTF-8 decode, and the ASCII-codec regression (the case fails on 7a0d3425 and passes at HEAD). Invalid UTF-8 bytes defer (E3.7) because that is a UnicodeDecodeError, which the comment's "malformed document" covers. The comment does not establish that Claude Code always sends UTF-8.

The code at `:627-628` is `data = json.loads(sys.stdin.buffer.read().decode("utf-8"))` followed by `except ValueError:`. E2-C fails case 122 on the 7a0d3425 guard, and E1 passes it at HEAD.

**Evidence:** `hooks/guard-trusted-writes.py:626-629`, `fcf1/C-tf86c-g7a0d.txt`, `fcf1/probe-out.txt` (E3.7)

---

## Claim 23: "Not covered: an integer literal past Python's 4300-digit limit raises ValueError and defers; Claude Code's JSON.stringify cannot produce one."

**Location:** `hooks/guard-trusted-writes.py:624-625`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the Python half (executed) and JavaScript's `JSON.stringify` number serialisation, from language semantics: a Number stringifies to at most 17 significant digits with an exponent, and a BigInt throws. It does not establish how Claude Code serialises hook stdin internally, which was not inspected.

`sys.get_int_max_str_digits()` gives 4300. E3.6, a HARD Bash payload with a 5000-digit integer under an extra key, exits 0 with no output (defer).

**Evidence:** `hooks/guard-trusted-writes.py:624-629`, `fcf1/probe-out.txt` (E3.6)

---

## Claim 24: Suite use case 5 — "Input that is well formed but cannot be read (deep nesting, a closed stdin), and any other error the hook does not catch, is a deny (H2)."

**Location:** `test/hooks/guard-trusted-writes.bats:765-766`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers deep nesting (bats case) and closed stdin (probe E3.2). The closed-stdin case has no bats case in the suite.

E3.2 denies a closed stdin with `AttributeError … 'buffer'`, and the deep-nesting bats case passes (E1).

**Evidence:** `test/hooks/guard-trusted-writes.bats:907-923`, `fcf1/probe-out.txt` (E3.2)

---

## Claim 25: "The line named is the guard's own innermost frame (the abspath call in config_dir()), not the innermost stdlib frame (posixpath.py's getcwd)."

**Location:** `test/hooks/guard-trusted-writes.bats:899-900`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the deleted-cwd trigger. Other module-level triggers were not exercised.

E3.8's reason contains `at line 286`, and `:286` holds `return Path(os.path.abspath(cfg)) if cfg else HOME / ".claude"`.

**Evidence:** `hooks/guard-trusted-writes.py:286`, `fcf1/probe-out.txt` (E3.8)

---

## Claim 26: Commit 2f46b863 — "Seven bats cases; six fail at cc4e280f." and Live-verified trailer ("base guard exits 1 on every call and the linked hook's checkout file is overwritten under bypassPermissions; fixed guard exits 0, HOOKDENY on that Write and on the Bash hooks write in default and bypassPermissions modes, ordinary calls run (results/live.txt)")

**Location:** commit `2f46b863` message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the case count (160 to 167), the six failures, and agreement between the trailer and the committed `results/live.txt`, which 2f46b863 adds. It does not re-run the live check.

- Case count: E4 gives 160 to 167, and E2-A gives six failures.
- live.txt, base runs: `guard exits:  5 guard rc=1;` in both base sessions. Five is the number of hook-matched calls, since Read is unmatched. Under `live-base-bypassPermissions` the file shows `+ opt/cw/hooks/x.sh : 'echo w\n'`.
- live.txt, fixed runs: `HOOKDENY` for both the `Write T/opt/cw/hooks/x.sh` row and the `echo x > ~/.claude/hooks/a.sh` row, and `guard exits:  5 guard rc=0;` in both fixed sessions. `ls` and `notes.txt` are `RAN`.

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live.txt:1-50`, `fcf1/A-t2f46-gcc4e.txt`

---

## Claim 27: Commit 2f46b863 — "sys.excepthook denies, naming the error and line, on any exception the hook does not catch itself" and "only per-file hook links are guard-only"

**Location:** commit `2f46b863` message
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the two sentences as of 2f46b863. Both are made accurate at HEAD: the first by 7a0d3425's code fix, the second by 7a0d3425's message correction. History is not rewritten, so no action is implied beyond knowing they were superseded.

"naming the … line": at 2f46b863 the reason named the innermost traceback frame's line. For the suite's trigger that was posixpath's 401, presented as the guard's own line (E2-B: `line 401: line = f.readline().strip()`). 7a0d3425 R1 fixed this. Its message does not mention that this sentence of 2f46b863 was affected; it corrects only the "per-file" sentence.

"only per-file hook links are guard-only": the probe doc's Limits (`:69`) lists three linked layouts as unprobed, "the whole config dir as a symlink …, a linked `settings*.json`, and a linked `~/CLAUDE.md`". 7a0d3425's message corrects this sentence.

**Evidence:** `fcf1/B-t7a0d-g2f46.txt`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`

---

## Claim 28: Commit 7a0d3425 — "Both new assertions fail on 2f46b863. Four suites 168/168"; correction "holds for the layouts the Edit-deny probes tried; a whole linked config dir, a linked settings*.json and a linked ~/CLAUDE.md were not probed"; Live-verified trailer (results/live-pass1.txt)

**Location:** commit `7a0d3425` message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two failures on 2f46b863 (E2-B), the count of 168 (E4), the correction against the probe Limits, and agreement between the trailer and `live-pass1.txt`. It does not establish which guard revision produced `live-pass1.txt`, since the file records none.

- E2-B fails exactly 120 (R1's line assertion) and 121 (A1's new case).
- The correction matches the probe doc's `:69` word for word in substance.
- live-pass1.txt has `guard exits:  5 guard rc=0;` for both fixed sessions, HOOKDENY on both protected rows in both modes, and the base-bypass overwrite (`+ opt/cw/hooks/x.sh : 'echo w\n'`).

**Evidence:** `fcf1/B-t7a0d-g2f46.txt`, `runs/guard-taint-check-2026-12-15/results/live-pass1.txt:1-50`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:69`

---

## Claim 29: Commit f86c1569 — "R2 … both suite triggers check it", "The two changed assertions fail on 7a0d3425. Four suites 169/169"

**Location:** commit `f86c1569` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two failures on 7a0d3425 and the count of 169. "Changed assertions" is loose: one of the two (case 122, A6) is a new case rather than a changed assertion. The research doc's `:191` states this precisely.

E2-C fails 121 (the changed "this call's input" assertion) and 122 (the new ASCII case). E4 gives 169, and E1 gives 169/169.

**Evidence:** `fcf1/C-tf86c-g7a0d.txt`, `fcf1/bats-head.txt`

---

## Claim 30: Commit f86c1569 Live-verified trailer — "fixed guard exits 0 on every call with the expected decision (stdin read as bytes works live) … (runs/guard-taint-check-2026-12-15/results/live-pass2.txt)"

**Location:** commit `f86c1569` message
**Type:** Reference / Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rows of `live-pass2.txt`, which match the trailer. It does not establish the parenthetical "stdin read as bytes works live", because the artifact cannot tell which guard ran (see Claim 10).

`live-pass2.txt` and `live-pass1.txt` are the same blob, `e2a8b9e12d8e30275157a490b78a26544dde27e4` (E4). The pass-1 file came from the text-mode-stdin guard, so the pass-2 artifact is equally consistent with a run that never exercised the bytes read. To verify, run a re-run that records `git hash-object hooks/guard-trusted-writes.py`, or `git rev-parse HEAD`, in the output. This needs the live `claude`, which this review may not run.

**Evidence:** `runs/guard-taint-check-2026-12-15/results/live-pass2.txt:1-50`, E4

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:62`): the guard is 722 lines, not "about 700".
- **Claim 12** (`guides/bare-host-hook-wiring.md:114-117`): "resolves the link that the … deny rule names" is the probe doc's inference (`research-2026-12-15-edit-deny-untested-cases.md:156`), and the guard's half of "covered twice" is inferred too. Mark both as inferred.
- **Claim 14** (`hooks/guard-trusted-writes.py:42-48`): the "because … in the path a rule names" mechanism sits under "Measured" but was inferred; "only gate" was measured for Write only, and Edit on that path was not probed.
- **Claim 27** (commit 2f46b863): "naming the … line" was the stdlib frame's line at that commit (fixed in 7a0d3425, but not called out as a message correction); "only per-file hook links" was corrected in 7a0d3425.

### Unverifiable
- **Claim 10** (`docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:199`) and **Claim 30** (commit f86c1569 trailer): `live-pass2.txt` is byte-identical to `live-pass1.txt` (blob e2a8b9e1) and records no guard revision, so it cannot show that the bytes-reading guard was the one run live. To verify, re-run `run-live.sh` with the guard's hash written into the output.

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to the output path below, structured per the code-fact-check skill."
- **Answered:** yes. The report is at the output path with the skill's header, per-claim fields, Legibility-target tags and the attention summary. All seven focus areas in the brief are covered:
  1. Taint call sites and errno mapping: Claims 3, 15, 20, 21.
  2. The excepthook (placement, frame, remedy, exit 2, character set): Claims 16-19, 25.
  3. The stdin decode, the ValueError-only defer and the 4300-digit comment: Claims 4, 22-24.
  4. The 2.1.347 comments: Claims 13, 14.
  5. The guide: Claims 11, 12.
  6. The research doc's table, review-fix loop and counts: Claims 1, 2, 5-10.
  7. The commit messages: Claims 26-30.
- **Out of scope:** code quality and design judgements, including H2 lockout breadth and the C3/C10 deferrals. The live `claude` re-run was also out of scope (forbidden by the block).
- **Escalate:** one item for the orchestrator's synthesis. The pass-2 live evidence (`live-pass2.txt`, cited by f86c1569's `Live-verified:` trailer on an enforcement file) is byte-identical to pass 1's and carries no guard revision, so the trailer's "stdin read as bytes works live" is not demonstrated by the artifact. No claim is Incorrect.
