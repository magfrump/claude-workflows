# API Consistency Review — fix/guard-taint-check-fail-closed (final confirming pass)

**Scope:** `git diff main...f86c1569` (merge-base cc4e280f), excluding `docs/reviews/`
**Date:** 2026-12-15
**Based on:** Stage 1 merged code-fact-check, final pass k=3 (`docs/reviews/code-fact-check-report-2026-12-15-fix-guard-taint-check-fail-closed.md`)

## Baseline Conventions

The hook's public surface is the Claude Code PreToolUse protocol, its reason texts (which the model and the user both read), its env vars, and the guide `guides/bare-host-hook-wiring.md`.

- **Decision protocol.** `emit()` (`hooks/guard-trusted-writes.py:177-182`) prints `{"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": d, "permissionDecisionReason": r}}` and exits 0. `defer()` (`:184-185`) exits 0 with no output. `hooks/auto-approve-allowed-commands.sh:374` uses the same envelope for `allow`.
- **Exit 2 blocks, and says why on stderr.** `hooks/live-verify-gate.sh:225-250` writes a `{ … } >&2` block and then calls `exit 2`. `hooks/auto-approve-allowed-commands.sh:476-480` does the same for missing dependencies. Every exit 2 in `hooks/` comes with a stderr reason.
- **Malformed input defers.** This is use case 5 of `test/hooks/guard-trusted-writes.bats:17`.
- **Reason text.** A deny names what was hit and gives the remedy "make the change outside Claude, in your own editor or shell" (`:656`, `:705`, `:712`). Model-chosen or error text is cleaned with `_clean()` (`:198-201`, `_STRIP_CATS`).
- **Tool set.** The matcher is `Edit|Write|MultiEdit|Bash` (`hooks/wiring.json`, docstring `:3`, `:669`).
- **Env vars.** `CC_WEB_TAINT_DIR` (`:175`), `CLAUDE_CONFIG_DIR` (`config_dir()`, `:285-286`), `HOME` (`Path.home()`, `:272`).

## Status of the pass-2 findings (7a0d3425 → f86c1569)

| Pass-2 finding | Status at f86c1569 | Evidence |
|---|---|---|
| 1. The excepthook remedy is false for errors raised in `main()` | Fixed | `:152-160`: the remedy is chosen by `any(f.name == "main" for f in frames)`. Fact-check verified both remedies are true (lines 286 and 627). |
| 2. MultiEdit missing from the tool list | Fixed | `:156-157` "every call it gates (Bash, Edit, Write, MultiEdit)" |
| 3. The no-opinion contract docs did not cover an unreadable stdin | Fixed | bats `:17-19` "Input that is well formed but cannot be read (deep nesting, a closed stdin) … is a deny (H2)" |
| 4. `taint_state` error text was not passed through `_clean` | Fixed | `:255` `_clean(f"{type(e).__name__}: {e}", 300)` |
| 5. "outside this session" wording | Fixed | `:158` "outside Claude, in your own shell" |

## Name-Pattern Audit

The branch adds no env var, decision value, output field or CLI flag. The new module-level functions are internal to a script, which nothing imports. They are listed here because the docstring (`:58`) and the research doc refer to them by name.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `_deny_uncaught` | private function | `_clean`, `_safe_resolve`, `_is_hard` | `hooks/guard-trusted-writes.py:198,288,335` | Consistent: a leading `_` marks a helper with no public role |
| `taint_state` | function | `fetch_summary`, `config_dir`, `classify_path` | `hooks/guard-trusted-writes.py:203,274,481` | Consistent: a bare noun phrase, the same shape as `config_dir` |
| `soft_gate` | function | `bash_targets`, `classify_path`, `emit`/`defer` | `hooks/guard-trusted-writes.py:598,481,177` | Consistent: snake_case. "soft" matches the tier vocabulary (`"soft"` return value) |
| Reason prefix "The trusted-policy write guard …" | reason text | "Bash write that names …", "This path is …", "This session fetched web content …" | `hooks/guard-trusted-writes.py:652,708,268` | New phrasing (see Finding 4) |

## Findings

#### 1. The unreadable-taint ask gives one remedy, and it is wrong for two of the three causes the branch tests

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:263-266`
**Move:** 4 (error consistency), 3 (documentation drift)
**Confidence:** High (fact-check: Mostly accurate, r2 escalation)
**Legibility-target:** the user reading the ask prompt, who decides whether to approve and how to make the asks stop

Evidence (verbatim; this is the whole `if err:` branch, and the rest of `soft_gate` is the tainted ask at `:267-269`):
```
emit("ask", f"The trusted-policy write guard could not read whether this session "
            f"fetched web content ({err}), and {what}. Review it for {review} "
            f"before allowing. To stop these asks, make the web-taint directory "
            f"({TAINT_DIR}) readable to you.")
```
The branch's own tests reach this branch three ways. Two of them are an over-long session id (`File name too long`, bats "a session id too long …") and a taint-dir path that is a regular file (`NotADirectoryError`, bats "a taint dir path that is a regular file …"). In both cases the directory is not unreadable, so "make it readable to you" does nothing and the asks continue. The excepthook (`:152-160`) avoids this same problem by choosing its remedy by cause, which is the pattern the branch set in pass 2. The ask names the error, so H2's "names what went unenforced" is still met. Only the remedy is wrong, and on a SOFT path that can be approved.

**Recommendation:** Make the remedy hold for every cause, for example "To stop these asks, fix what the error names (the web-taint directory is `{TAINT_DIR}`)". Or choose it by `errno`, as the excepthook does.

#### 2. The exit-2 fallback blocks the call without saying why; every other exit 2 in `hooks/` writes a reason to stderr

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:169-170`
**Move:** 4 (error consistency)
**Confidence:** Medium (the path runs only when the deny JSON itself could not be printed)

Precedent: exit 2 preceded by a stderr reason, used in `hooks/live-verify-gate.sh:225-250` and `hooks/auto-approve-allowed-commands.sh:476-480`

Evidence:
```
    except BaseException:
        os._exit(2)       # no deny could be printed: exit 2 still blocks the call
```
Claude Code shows a hook's stderr to the model on exit 2. The common way into this branch is a stdout failure, and stderr usually still works then. In that case the model gets a block with an empty reason, which falls short of H2's "loudly". A short `os.write(2, b"guard-trusted-writes.py: internal error; call refused\n")`, wrapped in its own `try`, would match the sibling hooks without adding a new way to fail.

**Recommendation:** Before `os._exit(2)`, try a single fixed stderr line, wrapped in `try/except BaseException: pass`. This is optional: the path is rare, and the call is still blocked.

#### 3. Use case 3 in the bats header still says the SOFT ask happens "only in a web-tainted session"

**Severity:** Minor
**Location:** `test/hooks/guard-trusted-writes.bats:12-13`
**Move:** 3 (documentation drift)
**Confidence:** High

Evidence: `#   3. A SOFT policy path is gated to "ask" only in a web-tainted session;` / `#      untainted it is a silent defer.` The branch added a second trigger: an unreadable taint state asks (`:262-266`). The module docstring was updated to say so (`:57-59`, "or when its taint marker cannot be read"), and use case 5 of the same header was updated in pass 2. Use case 3 was left as it was. The header is the suite's statement of the hook's contract, so it now disagrees with the docstring.

**Recommendation:** Extend use case 3 with "or when its taint state cannot be read (the ask names the error)".

#### 4. New reason texts name "The trusted-policy write guard"; the existing reasons do not name the guard

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:165`, `:263`
**Move:** 2 (naming: reason-text phrasing)
**Confidence:** Medium

No existing precedent in the permissionDecisionReason strings of `hooks/*.py` and `hooks/*.sh` (the earlier guard reasons at `:652`, `:700`, `:708`, `:268` start with the subject of the call, and `auto-approve-allowed-commands.sh:374` gives no reason)

Severity was Minor before the no-precedent downgrade. Naming the guard makes sense for these two texts, because they describe the guard's own failure and not a policy verdict. Claude Code already prefixes hook output with "PreToolUse:<Tool> hook error:" (`results/live.txt`), so the explicit name is a deliberate addition. This finding records the convention being set: reasons about the guard's own state name it, and verdicts do not.

**Recommendation:** None needed. Keep the split if more failure reasons are added.

#### 5. The guide does not mention the new user-visible failure mode: a setup error now refuses every gated call

**Severity:** Informational
**Location:** `guides/bare-host-hook-wiring.md` (limitations list, around `:195-205`)
**Move:** 3 (consumer contract / documentation drift), 6 (behaviour change)
**Confidence:** Medium

Before this branch, an uncaught error in the guard exited 1, and every Bash, Edit, Write and MultiEdit call went ahead. Now a module-level error, such as a relative `CLAUDE_CONFIG_DIR` with a deleted cwd, or no HOME and no passwd entry, refuses all of them until the user fixes it in their own shell (`:156-160`). The deny reason explains this when it fires, and the research doc's pre-mortem item 4 accepts it under H2. The bare-host guide is where an operator wires the hook and runs its smoke tests, and it says nothing about this lockout. The guide's only changed lines are the linked-hook coverage paragraph. Separately, the fact-check rated that paragraph's mechanism ("resolves the link that the … deny rule names") Mostly accurate, because the mechanism is inferred, not measured. That is the fact-check's finding and is not re-filed here.

**Recommendation:** Optional: add one bullet to the guide's limitations: "If the guard cannot set itself up (HOME, CLAUDE_CONFIG_DIR), it refuses every Bash and file-edit call and says why; fix it outside Claude."

## What Looks Good

- **All five pass-2 findings are fixed** (table above), and nothing new contradicts them.
- **Protocol envelope.** The excepthook deny uses exactly the shape `emit()` uses and exits 0 so the JSON is read. HARD verdicts never wait on the taint check (fact-check verified by execution).
- **Defer contract kept and stated precisely.** Only `ValueError` defers. Use case 5 of the bats header and the code comment (`:617-625`) now describe the same rule, including the over-long-integer exception (C10).
- **Tainted ask texts unchanged.** `soft_gate` puts the two duplicated ask blocks in one place and reproduces the old strings byte for byte.
- **Error text cleaning is consistent.** Both new error-text paths strip `Cc/Cf/Zl/Zp`. The excepthook inlines the set and explains why (`_clean` may not be defined yet).
- **Env vars.** No new variables. `CC_WEB_TAINT_DIR`, `CLAUDE_CONFIG_DIR` and `HOME` keep their meaning. C3 stays deferred.
- **Guide correction** links the probe rows and names NotebookEdit and the other hook's `allow` as the remaining routes past the guard, so it agrees with the `wiring.json` matcher.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The unreadable-taint ask's "make the dir readable" remedy is wrong for a too-long session id or a taint-dir path that is a file | Minor | `hooks/guard-trusted-writes.py:263-266` | High |
| 3 | Bats header use case 3 says ask "only in a web-tainted session" | Minor | `test/hooks/guard-trusted-writes.bats:12-13` | High |
| 2 | The exit-2 fallback gives no stderr reason, unlike the sibling hooks | Minor | `hooks/guard-trusted-writes.py:169-170` | Medium |
| 4 | Reasons about the guard's own failure name the guard (new convention) | Informational | `hooks/guard-trusted-writes.py:165,263` | Medium |
| 5 | The guide does not mention the setup-error lockout | Informational | `guides/bare-host-hook-wiring.md` | Medium |

## Overall Assessment

The branch is consistent with the hook's protocol conventions. It keeps the deny envelope and the exit-0 defer for malformed input, narrows access only (H2), adds no env vars, and fixes every finding from the earlier passes. What is left is small and can be fixed in place: one remedy phrase in the SOFT ask that is wrong for two of the three causes the branch tests, a stale line in the suite header, and a silent exit-2 fallback. No existing consumer is affected. Claude Code sends well-formed UTF-8 objects, so the only protocol change (more deny outcomes in place of defer on errors) appears only on inputs or environments that used to fail open.

## Goal-Alignment Note

The goal is a merge-ready review of `fix/guard-taint-check-fail-closed`. None of these findings blocks the merge. Finding 1 is the only one that affects what an owner sees in normal use: a wrong "how to stop these asks" hint on a SOFT ask that can be approved. It matches the fact-check's r2 escalation and could be fixed in the same pass as the fact-check's doc corrections. Findings 2 and 3 are one-line consistency fixes. Findings 4 and 5 need no action.
