# Security Review — fix/guard-taint-check-fail-closed (pass 2: 2f46b863..7a0d3425)

**Scope:** `git diff 2f46b863..7a0d3425` excluding `docs/reviews/` (the pass-1 fix commit); post-change `hooks/guard-trusted-writes.py` read for context (lines 118-197, 600-707)
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md` (pass 2: 17 Verified, 1 Incorrect, Claim 13b, already queued for a fix and not re-filed here)
Commit: 7a0d3425

## Trust Boundary Map

```
B1: [Claude Code PreToolUse payload on stdin] → [json.load + except ValueError, :611-614] → [tier decision in main()]
B2: [host environment: PYTHONIOENCODING / locale, HOME, CLAUDE_CONFIG_DIR, cwd] → [interpreter stdin decoding; module-level setup] → [json.load input text; guard config]
B3: [uncaught exception text (env- or payload-derived)] → [_deny_uncaught filter, :141-161] → [permissionDecisionReason read by the model and user] (moved: line attribution and filter changed)
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | stdin JSON from Claude Code (`tool_input` model-chosen) | request-time | UNTRUSTED toward the parse/decision sink (shape and depth are model-influenced); untrusted toward reason text |
| S2 | stdin text encoding (`PYTHONIOENCODING`, `LC_*`/`LANG` inherited by the hook) | deploy-time, but set by the operator's shell and changeable by an honest slip | trusted as non-hostile (S1 of constraints); NOT trusted to be UTF-8, which is what the parse sink assumes |
| S3 | exception message text (errno strings, paths from HOME / CLAUDE_CONFIG_DIR, fixed strings like RecursionError's) | request-time / deploy-time | untrusted toward the reason-text sink (control chars could reach the model's transcript or a terminal) |
| S4 | `__file__`, traceback frames | code-constant (the path as given on the command line) | trusted for line attribution only; never feeds a decision |

What enters from outside is the stdin payload (S1), decoded with whatever text encoding the hook's inherited environment selects (S2). The diff's new assumption is that every `ValueError` out of `json.load` means "malformed document"; that holds only when S2 is UTF-8. Exception text (S3) crosses into the deny reason after a character filter.

## Findings

#### 1. `except ValueError` still defers a well-formed HARD write when the hook's stdin encoding is not UTF-8

**Severity:** Medium
**Location:** `hooks/guard-trusted-writes.py:607-614`; wiring `hooks/wiring.json:76` (`"python3 {{CLAUDE_DIR}}/hooks/guard-trusted-writes.py"`)
**Boundary:** B1, B2
**Move:** 2 (implicit sanitization assumption), 3 (error path), 11 (bypass enumeration)
**Confidence:** High that the mechanism works (executed); Medium on reachability (needs a non-UTF-8 stdin encoding in the hook's environment)
**Legibility-target:** the comment at :607-610 and the research doc's invariant line ("only a `ValueError` from `json.load` (a malformed document) defers")

Evidence (comment, verbatim): `# Only a malformed document defers (JSONDecodeError and UnicodeDecodeError are` / `# both ValueError).` `json.load(sys.stdin)` reads text that Python has already decoded with the stdin encoding of the environment; a `UnicodeDecodeError` there means the environment's codec could not read Claude Code's UTF-8, not that the document is malformed. Executed probe (`sec2/probe.sh`, payload `{"tool_name":"Bash","tool_input":{"command":"echo x > ~/.claude/hooks/a.sh # café"}}`, raw UTF-8 as Node's `JSON.stringify` emits): default env → `deny`; `PYTHONIOENCODING=ascii` → **rc=0, no output (defer)**. So any non-ASCII character anywhere in a HARD Bash write (a commit message, an em dash, a filename) turns the guard's deny into no opinion whenever the hook inherits an ASCII (or other non-UTF-8, strict) stdin codec; Bash HARD writes have no deny rule behind them, so the write runs (or only prompts). `LC_ALL=C` and `latin-1` did not reproduce (UTF-8 mode coercion; latin-1 never raises), and no non-UTF-8 locale is installed here, so the reachable trigger is an operator `PYTHONIOENCODING` or a host with a strict non-UTF-8 locale. Pre-existing (the old `except Exception` deferred it too), but the pass-1 fix drew the "only malformed input defers" line and this case sits on the wrong side of it, contrary to H2 ("unparseable or unmodelled input ... refuses").

**Recommendation:** Decode explicitly instead of trusting the environment: `data = json.loads(sys.stdin.buffer.read().decode("utf-8"))` (Claude Code sends UTF-8; a genuine decode failure is then truly a malformed document), keeping `except ValueError`. Add a bats case running the existing non-ASCII HARD Bash payload under `PYTHONIOENCODING=ascii` expecting `deny`. Fixing it in the hook rather than adding `-X utf8` to the wiring keeps it independent of how a host wires the hook.

#### 2. Over-long integer in a well-formed payload still defers (ValueError from the int digit limit)

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:611-614`
**Boundary:** B1
**Move:** 11
**Confidence:** High that it defers (executed); Low that Claude Code can produce it

Executed: the HARD Bash payload plus an extra key `"x": 999…9` (5000 digits) → rc=0, no output on Python 3.11.2 (`ValueError: Exceeds the limit (4300 digits)` is a `ValueError`, so it defers). Same shape as A1 (well-formed input carrying a HARD write gets no opinion), but Claude Code serializes with Node's `JSON.stringify`, which turns numbers into doubles (at most ~309 digits, `Infinity` → `null`) and throws on BigInt, so it cannot emit such a literal. Recorded so the invariant wording does not claim more than it holds.

**Recommendation:** Either word the invariant as "a `ValueError` (malformed document, or a literal Python refuses)" or, if Finding 1's fix touches the parse, pass `parse_int=` a function that does not hit the digit limit. No test needed beyond the wording.

#### 3. Narrowing creates no persistent lockout path; new per-call denials are H2-consistent

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:611-614`
**Boundary:** B1
**Move:** 3, 5
**Confidence:** Medium

What used to defer and now denies: `RecursionError` (deep nesting), `MemoryError`, `OSError` on reading stdin, and `AttributeError` when stdin is closed (`sys.stdin is None`). Executed: closed stdin → deny naming `line 612`. Each depends on the single call's input or stream, not on persistent state, so none locks out every call; a host that ran the hook with stdin closed or under an address-space limit too small for a normal payload would deny every Bash/Edit/Write, which is fail-closed per H2 and fixable outside the session. The reason text's claim that every call will be refused is false for these per-call cases; that is fact-check Claim 13b, already being fixed.

**Recommendation:** None beyond the 13b fix.

## Untested bypass candidates

- A strict non-UTF-8 system locale (e.g. `en_US` with the ASCII charset, `ja_JP.eucJP`) instead of `PYTHONIOENCODING`: not installed in this container, so only the `PYTHONIOENCODING=ascii` variant of Finding 1 was executed. Expected to behave the same (Python's UTF-8 mode is automatic only for the C/POSIX locale).
- Whether Claude Code forwards unknown or deeply nested `tool_input` keys to the hook at all (bounds the reachability of A1 and Finding 2): needs the live `claude` binary, which this review may not run.

Bypass candidates for the excepthook changes, all tested or traced:
- An exception whose `__str__` raises → executed (`sec2/hookprobe.py badstr`): rc=2, no output; exit 2 still blocks the call.
- Error text with ESC, `\n`, U+202E (bidi override), U+2028 and 1000+ chars → executed: all replaced by spaces, collapsed, cut to 300 chars; JSON-escaped on output.
- A lone surrogate in the error text → executed: `json.dumps` (ensure_ascii) escapes it as `\ud800`; print succeeded, rc=0 deny.
- Frame-matching misses (the raise happens outside the guard's file, or the guard is run through a symlink / relative path) → traced and executed: the comparison is plain string equality against `__file__` as given, so a miss only yields `line ?` (seen in the probe); it cannot raise and never feeds the decision.

## Endorsement Claims

- **Claim:** When `_deny_uncaught` cannot render the exception text (its `__str__` raises), the guard exits 2 with no stdout.
  **Location:** `hooks/guard-trusted-writes.py:141-161`
  **Evidence:** executed
  **Verified:** `sec2/hookprobe.py badstr` loaded the guard as a module (installing the hook) and raised an exception with a raising `__str__`: rc=2, empty stdout.
  **Not verified:** how Claude Code 2.1.348 presents an exit-2 block with an empty stderr to the user (the call is blocked, the reason is blank).
  **route: code-fact-check**

- **Claim:** Characters in categories Cc, Cf, Zl and Zp in the exception text become spaces in the deny reason, whitespace collapses, and the text is cut to 300 characters.
  **Location:** `hooks/guard-trusted-writes.py:145-147`
  **Evidence:** executed
  **Verified:** `hookprobe.py ctrl` with `\x1b`, `\n`, U+202E, U+2028 and 1000 `A`s; the reason read back as `OSError: evil [31m line2 xAAA…` truncated.
  **Not verified:** category Co (private use) and Zs other than U+0020 pass through unfiltered; not exercised.
  **route: code-fact-check**

- **Claim:** An error raised in `main()`'s stdin read is named by the guard's own line (612), not a stdlib frame.
  **Location:** `hooks/guard-trusted-writes.py:143-144`
  **Evidence:** executed
  **Verified:** closed stdin (`<&-`) produced a deny reason containing `at line 612`.
  **Not verified:** module-level errors (the suite's FileNotFoundError case asserts this; not rerun here).
  **route: code-fact-check**

The `except ValueError` narrowing itself is not endorsed: Finding 1 is a bypass of it.

## Primitive sweep

Primitive: JSON deserialization of untrusted input
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/guard-trusted-writes.py:612` `json.load(sys.stdin)` | S1 (decoded via S2) | `except ValueError` → defer; others → excepthook deny | Finding 1 (non-UTF-8 decode defers), Finding 2 (int digit limit defers) |
| `hooks/guard-trusted-writes.py` `fetch_summary` (marker JSON lines) | taint marker file | lenient per-line parse | cleared: unchanged in this range, SOFT ask text only |

Serialization out (`json.dumps` in `_deny_uncaught` and `emit`): S3 text, JSON-escaped with `ensure_ascii`; cleared (no injection into the hook's JSON).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Non-UTF-8 stdin encoding turns a HARD Bash deny into a defer via `UnicodeDecodeError` | Medium | B1, B2 | `hooks/guard-trusted-writes.py:607-614` | High (mechanism) / Medium (reach) |
| 2 | Over-long integer literal defers (`ValueError` from int digit limit) | Informational | B1 | `hooks/guard-trusted-writes.py:611-614` | High / Low reach |
| 3 | No persistent lockout from the narrowing; per-call denials are H2-consistent | Informational | B1 | `hooks/guard-trusted-writes.py:611-614` | Medium |

## Overall Assessment

The pass-1 fix does what it set out to do: deep nesting, closed stdin and memory errors now reach the excepthook and deny. The excepthook's new frame matching and character filter cannot turn a deny into an allow: every failure mode I tried yields either a deny with sanitized text or exit 2, both of which block. There is no injection into the hook's JSON, and the reason text leaks nothing the model's context lacks. The one material gap is next to the line the fix drew. `UnicodeDecodeError` counts as a "malformed document", but it is really a statement about the hook's environment. Under an ASCII stdin codec, any non-ASCII HARD Bash write gets no opinion (executed). The cause predates this commit and the fix is local: decode `sys.stdin.buffer` as UTF-8 explicitly. That is the single most important thing to address. Endorsement claims are executed and scoped; no categorical all-clear is given.
