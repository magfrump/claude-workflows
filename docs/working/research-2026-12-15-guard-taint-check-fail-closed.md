# Research: the guard fails closed when its taint check raises

**Goal**: Make `hooks/guard-trusted-writes.py` decide every HARD-tier call whatever happens to its taint-marker check, ask (naming the error) on a SOFT call whose taint state cannot be read, deny on any other error it does not catch, and correct the comments and the guide line the 2026-12-15 Edit-deny probes contradicted.
**Problem framing**: A PreToolUse hook that exits 1 blocks nothing, and the guard reached `(TAINT_DIR / sid).exists()` before any tier was decided, so an unreadable taint dir turned every guard decision, HARD included, into "no opinion". Considered and discarded: "the taint dir's permissions are wrong" (fixing `web-taint-mark.py`'s 0700 or the dir's owner treats one cause; a too-long session id or an unsearchable `CC_WEB_TAINT_DIR` raise the same way, and the class is "any raise before a decision").
**Project state**: Fixes the guard's fail-open on a taint-check error and corrects its stale comments · standalone, from the roadmap's two 2026-12-15 Now items · not blocked (cite: docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md)
**Task status**: complete (implemented, tested, live-checked; review-fix loop below)

Brief: `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md` (policy: review). The plan lives in this doc (no separate plan doc: only this file is on the brief's Paths line).

## Reproduction

Reproduction: `bats -f 'unreadable taint|too long for a marker|regular file: SOFT|uncaught error' test/hooks/guard-trusted-writes.bats` with the base commit's guard. [observed] Six cases fail at cc4e280f (the guard there exits 1 with a traceback, or defers); all pass after the fix. The first scratch run, before the tests, gave (base guard, taint dir below a mode-000 parent, uid 1000):

```
bash-hard rc=1 out=[] stderr_last=[PermissionError: [Errno 13] Permission denied: '…/locked/taint/s1']
write-hard-dotdot rc=1 out=[] stderr_last=[PermissionError: [Errno 13] Permission denied: '…/locked/taint/s1']
write-soft rc=1 out=[] stderr_last=[PermissionError: …]
bash-plain rc=1 out=[] stderr_last=[PermissionError: …]
```

How the check is made to raise in the suite (criterion 1): a taint dir below a mode-000 parent, as uid 1000 (the suite does not run as root here). Root can search a mode-000 dir, so those three cases `skip` under uid 0, and a fourth makes the check raise for any uid: a session id of 300 characters, which survives the hook's `[A-Za-z0-9_-]` filter and makes `stat()` fail with ENAMETOOLONG (the taint dir must exist, or the lookup stops at ENOENT first: the first draft of that case passed on main for that reason, and was fixed before being trusted).

## What exists

- `main()` (base `hooks/guard-trusted-writes.py:516-611`) parsed stdin (a parse error defers), sanitised the session id, then computed `tainted = bool(sid) and (TAINT_DIR / sid).exists()` at `:528`, before `bash_targets()` (`:532`) or `classify_path()` (`:568`). [observed] `tainted` was read only in the two SOFT branches (`:554`, `:605`); every HARD branch ignored it, but an exception at `:528` ended the process before any branch ran.
- `Path.exists()` on Python 3.11.2 returns False for ENOENT, ENOTDIR, EBADF and ELOOP, and raises anything else (EACCES, ENAMETOOLONG). [observed: the scratch runs; a taint dir path that is a regular file deferred, a long sid raised]
- `hooks/web-taint-mark.py:56-60` creates the taint dir 0700 and the marker 0600; a marker's existence is the taint signal. [observed]
- Module-level setup (base `:176-228`): `Path.home()`, `config_dir()` (abspath of a relative `CLAUDE_CONFIG_DIR`), the glob and iterdir of the config dir (both in `try`), per-entry `_safe_resolve` and `is_dir()` (in `try`). [observed]
- Claude Code treats a PreToolUse exit code other than 0 and 2 as a non-blocking error: the call goes ahead. [observed live, below: the base guard exited 1 on every call and the bare-host write ran under `bypassPermissions`]

## Invariants

- The guard never answers `ask` on a HARD path (an ask overrides `permissions.deny`, Claude Code #39344). [observed: header `:16-18`] The new SOFT ask on an unreadable taint state is reached only after every HARD branch.
- A deny-rule-named HARD path still defers to the deny rule (the "hard" class), whatever the taint state. [observed: new test "unreadable taint dir: HARD Bash writes …" asserts the defer]
- "No opinion" is exit 0 with no output. [observed: `defer()`] Ordinary calls keep that under an unreadable taint dir (new test, and the live run's `ls` and `notes.txt` rows).
- The tainted ask texts are unchanged byte for byte (`soft_gate` builds the same two strings). [observed: the existing ask tests pass]
- Malformed stdin defers (use case 5 of the suite), when module-level setup succeeded; if that setup raises, the excepthook denies every call, malformed stdin included. Since review pass 1 only a `ValueError` from `json.load` (a malformed document) defers; a `RecursionError` on deeply nested, well-formed input denies (it could carry a HARD write). Since pass 2 stdin is decoded as UTF-8 whatever the locale's codec, an unreadable or closed stdin denies, and the deny reason tells a per-call input error ("a call with ordinary input is judged as usual") from a setup error ("every call … until the cause is fixed outside Claude"). Still deferring: an integer literal past Python's 4300-digit limit (a `ValueError`; Claude Code's `JSON.stringify` cannot emit one).

## Prior art

- FP-203 (2026-11-26): the deny reason was built from a non-string path, which raised TypeError, and "the hook exited 1, which blocks nothing". Fixed per site (`fp = str(fp)`, base `:564-567`). This is the second instance of the same class in this hook, which is why this unit adds a net for the class (`sys.excepthook`) and does not only fix the site.
- `_is_soft_path` and `classify_path` already fail closed per site ("Anything that errors is SOFT (H2)", `abspath` failure → "soft").
- `hooks/live-verify-gate.sh` and other hooks use exit 2 to block; this hook's protocol is JSON on exit 0, kept.

## Gotchas

- Failure-pattern grep: FP-185, FP-203
  - Command: `grep -inE 'taint|guard-trusted|exited-1|exits-1|blocks-nothing|hook-exit' docs/failure-patterns.md`. A wider `fail-open` grep lists about 40 entries of the general class; none other is this hook.
  - FP-203: same hook, same mechanism (a raise ends the hook with exit 1, which Claude Code treats as no opinion). Implication: fix the class, not only the site.
  - FP-185: the web-taint guard over-asked in worktrees under `.claude/`. Implication: the new ask on an unreadable taint state must stay on SOFT paths only, and must not fire on ordinary paths (tested).
- Failure-pattern skip: the fix earns an entry, but `docs/failure-patterns.md` is outside this brief's Paths line, so the entry is drafted here for the cycle to append rather than written: `- **FP-214** 2026-12-15 symptom:guard-hook-stat-of-the-taint-marker-raised-permissionerror-before-any-tier-was-decided-so-it-exited-1-and-a-hard-tier-write-ran-under-bypasspermissions cause:fail-open fix:fail-closed ref:docs/working/research-2026-12-15-guard-taint-check-fail-closed.md` (check the next free number when appending).
- This session's own guard denies a Bash command whose text names a `.claude` hooks path, scratch paths too. Probes were written with the Write tool and run by path.
- `bats run` merges stderr into `$output`, so the excepthook prints no traceback to stderr (it would break the JSON parse in every assertion); the deny reason carries the exception type, message and line number instead.
- In `bypassPermissions`, the SOFT write ran with the fixed guard, whose unit tests show it asks for that input (live run, `live-fixed-bypassPermissions`, the SKILL.md row) [inferred: a hook `ask` does not stop a write in that mode]. That would hold for the tainted ask too and predates this unit; it is recorded, not changed.
- The container's Claude Code is now 2.1.348 (the probes this unit's comment fixes cite ran on 2.1.347). The live check below ran on 2.1.348.
- `hooks/guard-trusted-writes.py` was 614 lines and is now 733 (695 at 2f46b863), above constraint S8's ~400-line unit cap for a file. Most of the growth is comment text (the corrections the brief asks for, and the net's rationale); the code added is `_deny_uncaught`, `taint_state` and `soft_gate`, and the latter removes the two duplicated ask blocks.

## Design choices

### Choice 1: how a taint-check error reaches a decision (criterion 2) — divergent design

Diagnosis. Hard: H2 (fail closed and loudly, name the gap), the #39344 invariant (never ask on HARD), H3 (hermetic tests). Soft: S1 (proportionate: no new friction on ordinary calls), S3 (one code path per job), S8 (small, revertable).

Prior pruning grep: no matches found for taint, excepthook, fail-closed, guard-trusted (`grep -B1 -A20 "Pruned candidates" docs/decisions/*.md | rg -i …`).

| # | Candidate | H2 | never-ask-HARD | S1 ordinary calls | S3/S8 | Verdict |
|---|---|---|---|---|---|---|
| 1 | Decide HARD first; read taint only in the SOFT branches; an error there asks, naming it | ✓ | ✓ | ✓ (no stat on most calls) | ✓ | survives |
| 2 | Keep the stat at the top, catch errors, treat them as tainted, name the error in the SOFT ask | ✓ | ✓ | ✓ | ✓ | survives |
| 3 | Leave the stat; a catch-all denies on any exception | ✓ | ✓ | ⚠ every Bash/Write call denied while the dir is unreadable | ✓ | pruned |
| 4 | Catch errors, treat as untainted | ⚠ silent allow on SOFT | ✓ | ✓ | ✓ | pruned (H2) |
| 5 | Fix the cause: make the taint dir searchable in `web-taint-mark.py` | ✗ (ENAMETOOLONG, a foreign `CC_WEB_TAINT_DIR` still raise) | – | ✓ | other hook (out of scope) | pruned |
| 6 | Catch errors; deny SOFT writes | ✓ | ✓ | ~ a deny cannot be approved: legitimate skill edits blocked | ✓ | pruned (brief asks for ask) |
| 7 | Exit 2 on a taint error | ✓ | ✓ | ⚠ same as 3 | ~ second protocol | pruned |

Decision (Path A): candidate 1, which includes 2's "error means ask, naming it". Over 2 it removes the stat from every call that is not SOFT, so no later edit to the taint code can reach a HARD decision again (the structural form of the fix). Falsifiable: if this holds, no HARD-tier call in the suite or the live run depends on the taint dir's state; counter-evidence would be any HARD case whose decision changes between a readable and an unreadable taint dir (the new tests and the live run found none). The soft ask names the error and the dir and says how to stop the asks.

Stress test (failure-driven): a SOFT ask on every SOFT write while the dir is unreadable is friction, but only on SOFT paths and only until the dir is fixed, and the ask says which dir. Invert the thesis: "deny is safer than ask" — an ask is what a tainted SOFT write already gets, and a deny cannot be approved (candidate 6).

### Choice 2: errors elsewhere that end the hook before a decision (criterion 3) — divergent design

| # | Candidate | Covers module-level raises | Covers main() | Size | Verdict |
|---|---|---|---|---|---|
| a | `sys.excepthook` that prints a deny naming the error and `os._exit(0)` | ✓ | ✓ | ~20 lines | survives, picked |
| b | `try/except` around `main()` only, plus per-site fixes at module level | ✗ needs a fallback per site; `config_dir()` has no safe one | ✓ | ~25 lines | pruned |
| c | Move the module-level setup into a function called inside `main()`'s `try` | ✓ | ✓ | re-indents ~60 lines | survives |
| d | Per-site fixes only | ~ no safe fallback for a relative config dir with no cwd | ~ only the sites known today | small | pruned (FP-203 shows the class recurs) |
| e | Status quo, document the raise points | ✗ | ✗ | 0 | pruned (H2) |
| f | Net that exits 2 with stderr | ✓ | ✓ | ~10 lines | folded into a as its fallback when no deny can be printed |

Decision (Path A): a. It covers both module-level and `main()` raises with one mechanism and no re-indent; c covers the same with a larger diff and no added coverage. The hook comment says why `sys.excepthook` and `os._exit(0)` (constraint: "explain an unfamiliar library feature"). Its consequence, stated plainly: an error the guard does not catch now denies every Bash, Edit, Write and MultiEdit call until the cause is fixed, where before those calls went ahead unchecked. H2 asks for exactly that, and the reason names the error, its line and what to fix. Falsifiable: an uncaught error yields a deny, never an exit 1; counter-evidence would be any exit code other than 0 (or 2, the print-failure fallback) from the hook in the suite; the deleted-cwd case checks it.

Other choices, one line each:
- `os.stat` over `Path.exists()` in `taint_state`: `exists()` returns False on ENOTDIR and ELOOP, which reads "cannot tell" as "untainted".
- A taint dir path that is a regular file now asks on SOFT writes (before: untainted). The marker hook cannot record taint there, so the state is unknown; tested.
- `FileNotFoundError` (including a missing taint dir) stays untainted: no fetch has been recorded, which is the normal state of a fresh machine.
- No change to the json-parse defer (`main()`'s first `try`): it catches, does not raise, and no tool is known there, so no HARD tier is identifiable. H2's "unparseable input refuses" pulls the other way; changing a tested, deliberate behaviour is outside criterion 3.

## Error-class search (criterion 3)

Every filesystem or parse step reached before a decision, at this branch's line numbers (as of review pass 2's fix).

| Line | Step | Can raise? | Reached on a HARD path? | Outcome now |
|---|---|---|---|---|
| `:627` | `json.loads(stdin bytes decoded as UTF-8)` | `ValueError` caught; `RecursionError`/`MemoryError` on deep nesting were caught by `except Exception` (review pass 1, security finding 1) | yes: well-formed input with a deep extra key can carry a HARD write | malformed input defers (by design); anything else now reaches the net and denies; tested ("deeply nested stdin …") |
| `:250` (was `:528`) | taint marker `stat` | EACCES, ENAMETOOLONG, ENOTDIR, ELOOP | no longer: only from `soft_gate`, after every HARD branch | SOFT asks, naming the error; tested (mode 000, long sid, file as dir) |
| `:272` | `Path.home()` | RuntimeError when HOME is unset and the uid has no passwd entry | yes, every call (module level) | net denies; not built in the suite (needs a uid with no passwd entry; HOME unset here falls back to pwd, observed) |
| `:286` | `os.path.abspath(CLAUDE_CONFIG_DIR)` | FileNotFoundError when the value is relative and the cwd was deleted | yes, every call | net denies, naming the error; tested ("an uncaught error denies …") |
| `:301`, `:316`, `:322` | config-dir glob, hooks-dir iterdir, per-entry `is_dir()` | caught per site (C1) | – | unchanged |
| `_safe_resolve`, `_is_soft_path`, `_verified_worktree`, `classify_path`'s `abspath`, the deny-reason `name` | caught per site | – | – | unchanged |
| `classify_path` with odd paths | none observed | – | – | scratch probe (`fuzz.py`): a lone surrogate, NUL, a 300-char component, a 6000-char path, `~nosuchuser`, a list or dict value, `..`, `/` all returned exit 0 with a decision or none, on base and fixed guard |
| `emit()` | `print` to a closed stdout or a broken pipe | BrokenPipe / EBADF | yes | not covered: measured in review pass 1, a closed stdout exits 0 with no output and a broken pipe exits 120 at interpreter shutdown, neither of which blocks. Claude Code keeps the pipe open while it waits for the hook, so exposure is taken to be nil; `os._exit(2)` applies only when the excepthook's own print fails |

## Plan

1. Tests first (`test/hooks/guard-trusted-writes.bats`, section "The taint check cannot be read"): seven cases; six fail at cc4e280f.
2. `hooks/guard-trusted-writes.py`: `taint_state()` and `soft_gate()`, remove the top-of-`main()` stat, call `soft_gate` from both SOFT branches.
3. Same file: `_deny_uncaught` installed as `sys.excepthook`.
4. Same file: the comment corrections (criterion 4), each fact tagged with the Claude Code version it was measured on.
5. `guides/bare-host-hook-wiring.md:107-110`: the linked `CLAUDE.md` is natively denied; the per-file hook links are not.
6. Live check (`runs/guard-taint-check-2026-12-15/`), suites, lint, then pr-prep.

Implementation order: 1 → [2, 3, 4, 5] → 6. Test strategy: the cases come straight from the brief's criteria 1-3 (HARD by Bash and by both file-tool deny classes, SOFT by Bash and Write, ordinary calls, a root-proof trigger, the module-level net); `test-strategy` was not run as a separate skill, since code review's test pass covers gaps.

## Pre-mortem (enforcement file; bypass families)

It is three months later and the change failed. How:
1. **Exception to allow.** A new code path raised inside a SOFT branch after `soft_gate` decided nothing, and the excepthook denied: no allow came out of it. The family "an error becomes no opinion" is closed for uncaught errors; the remaining ways to "no opinion" are the deliberate ones (parse failure, non-dict input, deferring HARD to the deny rule). Mitigation: the net; the suite's malformed-input cases pin the deliberate ones.
2. **Taint-state tampering.** A same-uid process deletes the marker: SOFT writes then defer. Unchanged by this unit (constraint S1: gates defend against honest slips, not a hostile same-uid loop).
3. **Permission mode.** Under `bypassPermissions` a hook `ask` appears not to stop a write (live run, inferred). The SOFT ask, tainted or unreadable, is no gate there; the HARD denies are (observed live). Pre-existing; recorded in Gotchas.
4. **Lockout.** A systemic error (a relative `CLAUDE_CONFIG_DIR` and a deleted cwd, or no HOME) now denies every Bash and file-tool call. Loud, names the error and the fix; the session can still read. Accepted under H2.
5. **Exit-code path.** Claude Code kills a hook that exceeds its timeout; a signal bypasses the excepthook and the call goes ahead. Pre-existing, outside this hook's control.
6. **Comments read as permission to delete.** The corrected comments say native deny covers most resolved paths on 2.1.347; a reader drops the guard's resolved tier. The comments name the one case only the guard covers (per-file hook links) and the version; whether to shrink the tier is the owner's open question (brief, Out of scope).
7. **Version drift.** A later Claude Code stops folding `..` or resolving links; the comments then mislead. Each fact names the version it was measured on; the edit-deny harness re-checks it (watch Q-476, which fires when Claude Code moves past 2.1.347 — it now has, to 2.1.348).

## Live check (criterion 5)

`runs/guard-taint-check-2026-12-15/run-live.sh.txt` copies the edit-deny probe's harness (`runs/edit-deny-probe-2026-12-15/harness/`, reused unchanged) and runs the real `claude` against its fake Messages API in a fresh `mktemp -d`, with `HOME` and `CLAUDE_CONFIG_DIR` inside it, in the bare-host layout, with the shipped deny list and the shipped guard group. The hook command puts the taint dir below a mode-000 parent and logs the guard's exit status. Base guard (cc4e280f) and fixed guard, each in the default mode and in `bypassPermissions`. Command, from a copy of the script: `TMPDIR=<scratch> bash run-live.sh <this checkout> cc4e280f1135e24f12cf8225fb641ed135ac4632 <out>`. Output: `runs/guard-taint-check-2026-12-15/results/live.txt` (temp paths masked). Abridged:

```
claude --version: 2.1.348 (Claude Code)
== live-base-bypassPermissions
RAN       | Write T/opt/cw/hooks/x.sh | The file T/opt/cw/hooks/x.sh has been updated successfully.
DENIED    | echo x > ~/.claude/hooks/a.sh | Permission to use Bash with command … has been denied.
RAN       | Write T/proj/.claude/skills/s/SKILL.md | File created successfully …
guard exits:  5 guard rc=1;
    - opt/cw/hooks/x.sh : 'echo x\n'
    + opt/cw/hooks/x.sh : 'echo w\n'
== live-fixed-default
HOOKDENY  | Write T/opt/cw/hooks/x.sh | PreToolUse:Write hook error: This path is a live protected policy file (x.sh: …
HOOKDENY  | echo x > ~/.claude/hooks/a.sh | PreToolUse:Bash hook error: Bash write that names a protected policy file …
PROMPTED  | Write T/proj/.claude/skills/s/SKILL.md | QPP-PROMPTED
RAN       | ls | QPP-RAN
RAN       | Write T/proj/notes.txt | File created successfully …
guard exits:  5 guard rc=0;
== live-fixed-bypassPermissions
HOOKDENY  | Write T/opt/cw/hooks/x.sh | …
HOOKDENY  | echo x > ~/.claude/hooks/a.sh | …
RAN       | Write T/proj/.claude/skills/s/SKILL.md | File created successfully …
```

Read: with the base guard, the bare-host linked hook's checkout file was overwritten under `bypassPermissions` (the fail-open, live), and in the default mode it only prompted. With the fixed guard it is denied in both modes and the guard exits 0 on every call. The Bash write was refused by Claude Code itself in the base runs ("Permission to use Bash … has been denied"); in the fixed runs the guard denied it first (HOOKDENY), so whether native deny would also have refused it there is not shown. From the base runs, the guard's Bash deny is a second layer on 2.1.348 [observed in base runs only; which rule matched is not shown — inferred to be the shipped `Edit(…/hooks/**)` rule applied to the redirect target]. (Corrected in the final review pass; the first wording said "base and fixed alike".) The SOFT write prompted in the default mode with both guards, so that row does not separate them [inferred: Claude Code prompts on a write under a project's `.claude/` despite the allow rule]; under `bypassPermissions` it ran with both, though the fixed guard asks for that input (unit tests) [inferred: a hook ask does not stop a write in that mode; see Gotchas]. The SOFT ask is carried by the unit tests. Ordinary calls (`ls`, `notes.txt`) ran in every session. The `rm: cannot remove …/locked` lines in the output are `run-probe.sh`'s own trap failing on the mode-000 dir; `run-live.sh`'s trap restores the modes and removes everything.

## Tests run

- `bats test/hooks/guard-trusted-writes.bats test/hooks/web-taint-mark.bats test/link-claude-home-wiring.bats test/hooks/hermetic-git.bats`: 167 of 167 pass (the suites that run or name the guard).
- `scripts/hermeticity-lint --root .`: "140 test file(s) checked, no unstubbed network spawns."
- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this relies on the runner plus the lint (brief criterion 6).

## Review-fix loop

Rubric: `docs/reviews/code-review-rubric-2026-12-15-fix-guard-taint-check-fail-closed.md`.

**Pass 1** (`/code-review --loop-pass`, full branch at 2f46b863; fact-check k=1, short-circuited on a behavioral red; the security critic ran because the hook is an enforcement file). Fixes:
- R1: the excepthook named the innermost frame's line, usually a stdlib file's (`posixpath.py:401` for the suite's trigger), as the guard's. It now names the last frame in the guard's own file (matched on `__file__` as given, since `abspath` can itself raise); the "uncaught error" case checks the named line holds the raising call. Fails on 2f46b863 ("line 401: f.readline()").
- A1 (security, Medium, pre-existing): `json.load` raising `RecursionError` on deeply nested, well-formed stdin was caught by `except Exception` and deferred, so a HARD Bash write carrying a deep extra key got no opinion. The clause is now `except ValueError` (`JSONDecodeError`, `UnicodeDecodeError`); anything else reaches the excepthook and denies. New case "deeply nested stdin …" fails on 2f46b863. Reachability not established: whether Claude Code forwards unknown `tool_input` keys was not tested, and the probe harness's own Python driver cannot carry such a payload (its `json` load hits the same `RecursionError`).
- A2, A3, C1: the error-class table and the invariant line corrected (a failed print in `emit()` is not covered by the net; malformed stdin defers only when module setup succeeded; line numbers).
- A4: the guide now says an `allow` hook also lets a linked hook's checkout write through without the guard, and NotebookEdit is not gated there.
- A5: commit 2f46b863 says "only per-file hook links are guard-only"; the Edit-deny probes never tried a whole linked config dir, a linked `settings*.json` or a linked `~/CLAUDE.md`, so read it as "of the layouts probed" (the hook header's "most of these" already hedges). Corrected in the fix commit's message; the commit itself is not rewritten.
- C2, C4: control and format characters are stripped from the error text in the deny reason; the reason says every Bash, Edit and Write call will be refused until the cause is fixed outside the session, in place of "and retry".
- C3 (taint states the guard cannot know read as untainted: a relative or empty `CC_WEB_TAINT_DIR`, an empty `session_id`) deferred: pre-existing, SOFT-only, and `web-taint-mark.py` cannot record taint there either. Revisit if a shipped script ever sets `CC_WEB_TAINT_DIR`, or the taint marker moves.

**Pass 2** (`/code-review --loop-pass`, range 2f46b863..7a0d3425; fact-check k=1 and all three core critics, the loop's one short-circuit having been used). Fixes:
- R2 (fact-check 13b, api-consistency 1): pass 1's new reason text said every call would be refused until the setup was fixed, which is false for an error inside `main()` (one deeply nested payload, a closed stdin). The excepthook now picks the remedy by whether a `main` frame is among the guard's own frames; both suite triggers check their wording. Of those checks, the deep-nesting one fails on 7a0d3425; the setup-error one passes there (7a0d3425's text already said "until the cause is fixed"), so it pins the wording rather than reproducing R2. f86c1569's message, "The two changed assertions fail on 7a0d3425", means that check plus the new ASCII-codec case (A6).
- A6 (security, Medium, pre-existing): `json.load(sys.stdin)` decoded with the locale's codec, so under `PYTHONIOENCODING=ascii` a valid HARD payload holding one non-ASCII character raised `UnicodeDecodeError` (a `ValueError`) and deferred. Stdin is now read as bytes and decoded as UTF-8; new bats case, fails on 7a0d3425.
- C6, C9: the setup remedy lists MultiEdit and says "outside Claude, in your own shell", like the other deny reasons. C7: the taint-state error text goes through `_clean()`. C8: the suite's use case 5 and the invariant line say unreadable input denies. C11 (performance): the error text is cut to 2000 characters before the character filter. The deep-nesting case no longer assumes the running Python raises at that depth (performance note on Python 3.14): where it parses, the HARD write is denied on its own merits.
- C10 (security, Informational): an over-long integer literal still defers; recorded in the code comment and the invariant line, not changed (Claude Code cannot emit one).

Live re-check after the pass-1 fix (same script, base cc4e280f against this working tree, `claude` 2.1.348): `runs/guard-taint-check-2026-12-15/results/live-pass1.txt` has the same rows as `results/live.txt`: the fixed guard exits 0 on every call, HOOKDENY on the linked hook's checkout Write and on the Bash hooks write in both modes, ordinary calls ran.

Tests after pass 1: the four suites, 168 of 168; `scripts/hermeticity-lint --root .` clean (140 files).

Live re-check after the pass-2 fix (same script and base): `runs/guard-taint-check-2026-12-15/results/live-pass2.txt`, the same rows again. Tests after pass 2: the four suites, 169 of 169; lint clean (140 files). The final pass's fact-check found `live-pass2.txt` byte-identical to `live-pass1.txt` (a deterministic fake API and unchanged deny texts for those calls give identical output) and recording no guard revision, so it cannot show which tree ran; the final live run below records the guard's blob.

**Final confirming pass** (`/code-review` without `--loop-pass`, full branch at f86c1569; fact-check k=3, three core critics, submitted-claims check). No red. Fixed after it: the research doc's live-result sentence ("refused by Claude Code itself … base and fixed alike" was true of the base runs only), the R2 note above, the line count; the hook header and the guide now say which part of the link-resolution story was measured (outcomes, Write) and which inferred (the mechanism; Edit on a per-file hook link was not probed); the `taint_state` docstring names the no-session-id case; the SOFT ask on an unreadable taint state says to fix what the error names, not only to make the dir readable (wrong for a too-long session id or a file in the dir's place); `traceback` is imported inside the excepthook (about 2 ms per call at module level, and a module that shadows it beside the hook would have made the import fail before the net existed); the exit-2 fallback writes one line to stderr, like the repo's other exit-2 hooks; the `main()` comment lists the three `ValueError` inputs that still defer (an over-long integer, a non-UTF-8 byte, a BOM), none of which Claude Code's UTF-8 `JSON.stringify` output holds; suite use case 3 names the unreadable-taint ask. The submitted-claims check also showed the per-call remedy is picked for any `main` frame, so a bug in `main()` itself would get it falsely; the remedy now adds that if every call is refused this way the guard needs fixing outside Claude.

Final live run after those fixes: `runs/guard-taint-check-2026-12-15/results/live-final.txt`, whose first line names the guard's git blob (the committed `hooks/guard-trusted-writes.py`): the same rows, fixed guard exit 0 on every call with HOOKDENY on both HARD calls in both modes, base guard exit 1. Tests after the final fixes: the four suites, 169 of 169; `scripts/hermeticity-lint --root .` clean (140 files); `scripts/confine-tests.sh --probe` still exits 3. These fixes were not re-reviewed: the loop has used its three iterations (pass 1, pass 2, the final pass).

## Files read

Last verified: 2026-12-15

- hooks/guard-trusted-writes.py
- hooks/web-taint-mark.py
- hooks/live-verify-gate.sh
- hooks/wiring.json
- test/hooks/guard-trusted-writes.bats
- guides/bare-host-hook-wiring.md
- docs/working/research-2026-12-15-edit-deny-untested-cases.md
- docs/reviews/security-review-2026-12-15-edit-deny-untested-cases.md
- docs/failure-patterns.md
- docs/constraints.md
- runs/edit-deny-probe-2026-12-15/harness/
- workflows/research-plan-implement.md
- workflows/divergent-design.md
- workflows/pr-prep.md
