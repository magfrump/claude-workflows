# API Consistency Review — fix/guard-taint-check-fail-closed (pass 2)

**Scope:** `git diff 2f46b863..7a0d3425` (pass-1 fix commit), excluding `docs/reviews/`; context: rest of branch (`git log main..HEAD`: 2f46b863, 7a0d3425)
**Date:** 2026-12-15
**Based on:** Stage 1 code-fact-check, pass 2 (17 Verified, 1 Incorrect: 13b)

## Baseline Conventions

The hook's public surface is the Claude Code PreToolUse protocol plus its reason texts and env vars. Conventions observed in `hooks/`:

- **Decision protocol.** `hooks/guard-trusted-writes.py` `emit()` (`:167-172`) prints `{"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": <d>, "permissionDecisionReason": <r>}}` and exits 0; `defer()` (`:174-175`) exits 0 with no output. `hooks/auto-approve-allowed-commands.sh:374` uses the same envelope for `allow`. `hooks/live-verify-gate.sh:41-47` uses exit 2 to block and exit 0 for "no opinion". The other hooks (`web-taint-mark.py`, `log-usage*.sh`) are non-blocking and exit 0 on every internal error (`web-taint-mark.py:47-61`). This guard is the one hook that fails closed (`hooks/wiring.json:30`).
- **Malformed input.** The bats header (`test/hooks/guard-trusted-writes.bats:17`) makes "Malformed or non-object input is a silent exit 0, never a traceback" a use case. `live-verify-gate.sh:47` also exits 0 on malformed input.
- **Reason text.** Deny reasons name what was hit and give a remedy phrased as "make the change outside Claude, in your own editor or shell, and review it there" (`:641`, `:690`, `:697`). Model-chosen or error text placed into a reason is cleaned with `_clean()` (`:188-191`, using the `_STRIP_CATS` set `{"Cc","Cf","Zl","Zp"}`, shared with `web-taint-mark.py`'s `clean()`).
- **Tool set.** Matcher `Edit|Write|MultiEdit|Bash` (`hooks/wiring.json:72`, module docstring `:3`, branch at `:654`).
- **Env vars.** `CC_WEB_TAINT_DIR` (`:165`), `CLAUDE_CONFIG_DIR` (`config_dir()`), `HOME` (`Path.home()`, `:262`). The fix commit does not change any of them.

## Name-Pattern Audit

The fix commit adds no new public names: no env var, no decision value, no output field, no CLI flag. `_deny_uncaught` already existed (it came in 2f46b863). The new locals `own`, `where` and `what` are private. The commit does change two public things. One is a reason text (the excepthook deny). The other is a protocol outcome: non-`ValueError` stdin errors used to defer and now deny. Both are reviewed under Findings, not in a name table.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| _(none: no new public names)_ | — | — | none — searched the diff's `+` lines in `hooks/guard-trusted-writes.py`, `test/hooks/guard-trusted-writes.bats`, `guides/bare-host-hook-wiring.md` | No new public names |

## Findings

#### 1. Excepthook deny reason promises a persistent refusal and a config remedy that are wrong for payload-caused errors, including this commit's new deep-nesting deny

**Severity:** Inconsistent
**Location:** `hooks/guard-trusted-writes.py:152-157` (reason text), interacting with `:612-614` (new `except ValueError`)
**Move:** 3 (consumer contract / documentation drift), 4 (error consistency)
**Confidence:** High (matches fact-check 13b, Incorrect)
**Legibility-target:** the model reading the deny (decides whether to retry, stop, or ask the user) and the user reading the transcript

Evidence (verbatim):
```
"call rather than let it through unchecked. Every Bash, Edit and Write call "
"will be refused the same way until the cause is fixed outside this session "
"(for example the HOME or CLAUDE_CONFIG_DIR setting, or a working directory "
"that no longer exists); retrying here will not help."
```
That wording is true only for module-level setup errors (`Path.home()`, `config_dir()`'s `abspath`, `:262`/`:276`). This commit sends a new class of error to the same hook: per-call errors raised in `main()`, such as `RecursionError` from one deeply nested payload (the new bats case at `test/hooks/guard-trusted-writes.bats:1465-1475`) or an `OSError` from a closed stdin. For these, the next ordinary call succeeds and HOME and CLAUDE_CONFIG_DIR are irrelevant. The fix commit's own new test triggers the false claim: it asserts `*"RecursionError"*` and gets a reason that tells the model the session is broken until the user edits HOME outside it. Every other reason in this hook describes the call in hand ("This path … so Claude's file tools cannot edit it", `:690`). Only this one makes a claim about future calls, so it is the only one that can be wrong in this way. A model that trusts it may stop work or escalate to the user for no reason.

**Recommendation:** Choose the wording by where the error was raised, or limit the claim to what holds in both cases. For example: an error in module-level setup (the excepthook can tell from the guard frames in the traceback: is `main` among them?) keeps the "every call … fix outside" text. An error in `main()` says this call was refused because its input could not be judged. The caller says this is already being fixed. The re-review should check the new text against both triggers in the suite ("an uncaught error denies …", "deeply nested stdin …").

#### 2. Excepthook reason names "Bash, Edit and Write" but the hook also gates MultiEdit

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:154`
**Move:** 7 (asymmetry with the matcher)
**Confidence:** High

Evidence: the reason says `"Every Bash, Edit and Write call "`. The hook's matcher is `"matcher": "Edit|Write|MultiEdit|Bash"` (`hooks/wiring.json:72`, docstring `:3`). `main()` handles `if tool in ("Edit", "Write", "MultiEdit"):` (`:654`). A module-level error denies MultiEdit calls too, so the list is incomplete. The effect is small: a reader who sees a MultiEdit refused can infer the rest. It does make the reason's tool list disagree with the hook's own declared surface.

**Recommendation:** Add MultiEdit, or say "every file-edit and Bash call this guard checks". Whatever wording Finding 1 settles on should not hard-code a tool list that can drift from `wiring.json`.

#### 3. Stdin read failures other than a malformed document now deny where they deferred; the no-opinion contract docs still say only "malformed input defers"

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:607-614`; `test/hooks/guard-trusted-writes.bats:17`; `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:37`
**Move:** 3 (subtle breaking change: altered error semantics), 6 (versioning impact)
**Confidence:** High (fact-check: "closed stdin now denies (was defer)" Verified)

Evidence: `-    except Exception:` became `+    except ValueError:`. Before this commit, every stdin read or parse failure gave exit 0 with no output. Now only `JSONDecodeError`/`UnicodeDecodeError` do, and `RecursionError`, `MemoryError` and `OSError` (closed or unreadable stdin) give a JSON deny. This deliberately narrows access, in line with H2, and Claude Code always pipes a well-formed object, so no real consumer is affected. The cost is that the stated contract is now less precise than the behaviour. The bats header use case 5 ("Malformed or non-object input is a silent exit 0") and the research doc's invariant line cover the `ValueError` case and deep nesting, but not "unreadable stdin denies". A hook runner or test harness that feeds the guard a closed stdin (some wrappers do `</dev/null`, but that is EOF, which is a `JSONDecodeError` and still defers; a closed fd 0 is the case that changed) will see a deny where it saw a defer.

**Recommendation:** Add one clause to the bats header use case 5 (and optionally the module docstring's "Decisions:" paragraph): "anything else stdin parsing raises (deep nesting, an unreadable stdin) denies". No code change is needed.

#### 4. Control-character stripping is now applied to the excepthook's error text but not to `soft_gate`'s taint-error text, its nearest sibling

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:145-147` (new) vs `:244-245` (`taint_state`, sibling commit 2f46b863, context)
**Move:** 4 (error consistency), 7 (asymmetry)
**Confidence:** Medium

Evidence. Excepthook (new):
```
what = "".join(" " if unicodedata.category(c) in ("Cc", "Cf", "Zl", "Zp") else c
               for c in f"{exc_type.__name__}: {exc}")
what = " ".join(what.split())[:300]
```
`taint_state`:
```
return None, " ".join(f"{type(e).__name__}: {e}".split())[:300]
```
Both put an exception string, which can include a path, into a permission reason. After C2 only one of them drops `Cf` characters (bidi overrides, zero-width characters) and `Zl`/`Zp`. In `taint_state` the path is `TAINT_DIR / sid`. `sid` is filtered to `[A-Za-z0-9_-]`, but `TAINT_DIR` comes from `CC_WEB_TAINT_DIR` unfiltered, so the exposure is limited to an operator-set env var. Under S1 (honest slips, not a hostile author) that is low risk. The two sanitizers also format differently from `_clean()`: `_clean` truncates with `…` at 200, and these two cut silently at 300. The new block also inlines the category set rather than reusing `_STRIP_CATS`. The comment explains why (`_clean`/`_STRIP_CATS` may not be defined yet when a module-level error fires), and that reasoning holds.

**Recommendation:** Pass `taint_state`'s error string through `_clean(..., 300)`. Both are defined by the time `soft_gate` runs. Then the guard's error-text paths share one rule. Optional, and fine to defer with C3.

#### 5. Remedy wording "outside this session" differs from the hook's established "outside Claude, in your own editor or shell"

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:155`
**Move:** 4 (tone/consistency of error messages)
**Confidence:** Medium

Evidence: new text `"until the cause is fixed outside this session"`. The three sibling deny reasons say `"make the change outside Claude, in your own editor or shell"` (`:641`, `:690`, `:697`). The meanings differ a little: the siblings mean "edit the file yourself", while this one means "fix the environment Claude Code was started with". So the different wording is defensible. If Finding 1 is reworded anyway, reusing "outside Claude" would keep one phrase for "the user acts outside the agent".

**Recommendation:** Consider "fix it outside Claude (for example …) and restart the session" while rewording for Finding 1. Optional.

## What Looks Good

- **Protocol envelope unchanged and consistent.** The excepthook deny uses the same `hookSpecificOutput` / `hookEventName` / `permissionDecision` / `permissionDecisionReason` shape as `emit()` (`:167-172`) and `auto-approve-allowed-commands.sh:374`, exits 0 so Claude Code reads it, and falls back to exit 2, the documented blocking code `live-verify-gate.sh` also uses.
- **Line attribution (R1).** The reason now names a line in the guard itself. The test reads that line back from `$GUARD` and checks that it holds `os.path.abspath(cfg)`, so the reason's "at line N" stays honest as the file changes.
- **Malformed-input defer preserved.** `ValueError` still covers `JSONDecodeError` and `UnicodeDecodeError`, so use case 5 ("non-JSON stdin defers", bats `:1479`) keeps its contract. The narrowing only affects inputs a real Claude Code never sends.
- **Env-var surface untouched.** `CC_WEB_TAINT_DIR`, `CLAUDE_CONFIG_DIR` and `HOME` keep their meaning and defaults. C3 is correctly left deferred, not half-changed.
- **Guide correction (A4).** `guides/bare-host-hook-wiring.md` now names the two other ways past the guard for a linked hook's checkout path (another hook's `allow`, NotebookEdit outside the matcher) and links the probe rows. That keeps the consumer-facing description of the gate's coverage aligned with `wiring.json`'s matcher.
- **No new deny/ask texts for SOFT/HARD tiers.** The tainted ask strings stay byte-identical, as the research doc's invariant says.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Excepthook reason claims persistent refusal + config remedy; false for main()-time errors incl. new RecursionError deny | Inconsistent | `hooks/guard-trusted-writes.py:152-157` | High |
| 2 | Reason lists Bash, Edit, Write; matcher also has MultiEdit | Minor | `hooks/guard-trusted-writes.py:154` | High |
| 4 | Cf/Zl/Zp stripping in excepthook text but not in `taint_state` error text | Minor | `hooks/guard-trusted-writes.py:145-147` vs `:244-245` | Medium |
| 3 | Non-ValueError stdin failures now deny (was defer); contract docs not updated | Informational | `hooks/guard-trusted-writes.py:607-614`, bats `:17` | High |
| 5 | "outside this session" vs established "outside Claude, in your own editor or shell" | Informational | `hooks/guard-trusted-writes.py:155` | Medium |

## Overall Assessment

The fix commit is consistent with the hook's protocol conventions. It reuses the deny envelope, keeps the defer signal for malformed input, adds no env vars, and narrows rather than widens access when stdin cannot be parsed, as H2 requires. The one real contract problem is the excepthook's reason text (Finding 1, already identified as fact-check 13b and being fixed). This commit routes per-call payload errors into a message written for permanent setup failures, so the model is told the session is broken when only that one call was. Finding 2 belongs in the same rewording. Findings 3-5 are small and can be fixed in place: a doc clause, one `_clean()` call, and optional phrasing. Nothing here needs a broader survey of conventions, and no existing consumer (Claude Code piping a well-formed object) is affected by the protocol change.

## Goal-Alignment Note

The goal is a merge-ready review of `fix/guard-taint-check-fail-closed`. This pass's surface changes serve that goal: fail closed on uncaught errors, a deny reason the model can act on. Finding 1 is the only one that bears on merge readiness, because a deny reason that misdescribes its own scope defeats the "names what went unenforced" half of H2 for the very case the commit adds. Findings 2-5 do not block the merge.
