# Security Review — feat/guard-refuse-by-mode, pass 1

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-2026-12-24-guard-refuse-by-mode`. The whole of `hooks/guard-trusted-writes.py` was read from line 100 on, plus the header hunks in the diff.
**Date:** 2026-12-24
**Based on:** `docs/reviews/code-fact-check-report-2026-12-24-guard-refuse-by-mode.md` (verdicts used, not redone)

Commit: 1f45a2ba

**Result:** nothing at Low or above; two Informational findings. No input I tried gets a weaker answer than on the old guard.

## Trust Boundary Map

```
B1: [Claude Code hook input: tool, path, command, mode, session id] → [main(): classify, then soft_gate] → [ask / deny / no output]
B2 (new): [permission_mode] → [mode in ASK_MODES] → [ask, or deny]
B3: [web-taint mark on disk] → [taint_state()] → [gate acts, or no opinion]
B4 (changed): [path, mode, OS error text] → [reason string] → [a model, where an ask's reader was the owner]
```

| Source | Mutability | Trust by consequence |
|---|---|---|
| S1: `permission_mode` | request-time, set by Claude Code | Trusted to name the mode. Any unmodelled value is refused. Cleaned and cut to 40 characters before it enters the text |
| S2: `file_path`, `command` | request-time, chosen by the model, possibly steered by web text | UNTRUSTED for the write decision. The command never enters the reason; the path's last segment does |
| S3: taint mark and its fetch log | runtime-mutable | Untrusted as text. The new denies leave the log out. An unreadable mark counts as marked |
| S4: `ASK_MODES` and the texts | code-constant | trusted |

The diff adds one decision input, the mode, and lets it do only one thing: turn an ask into a deny. The remaining trust is that Claude Code honours an ask in the five listed modes. That is measured for `default`, `acceptEdits` and `dontAsk`, and openly unproven for `auto` and `plan`.

## Findings

#### 1. The new file-tool refusal carries the file name uncleaned, next to a mode that is cleaned

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:939` (`name` is built just above, in `main`; used in `soft_gate`, the `if not bash:` branch)
**Boundary:** B4
**Move:** #2 (implicit sanitization)
**Confidence:** High on the behavior; High that it is not exploitable as it stands
**Executed:** yes
**Legibility-target:** for-author

Evidence:
> `soft_gate(sid, mode, f"this write targets a trusted-policy file ({name})",`

A path ending in `x\ny\x1b[31m.md` puts the raw newline and escape into the deny reason. The mode in the same sentence goes through `_clean(mode, 40)`. The reader of the deny is the model that wrote the path, so no text crosses to a new party. JSON encoding keeps the output well formed, and the decision stays `deny`. The older hard refusals and the ask already include `name` the same way.

**Recommendation:** No change is needed to land. If the author wants it consistent, clean only inside the new deny branch: `_clean(what, 300)`. Cleaning `name` in `main` would also change the ask's bytes in the five listed modes, which the brief forbids.

#### 2. The older subagent row in the tool map still sends a real change to Edit or Write with no mode condition

**Severity:** Informational
**Location:** `guides/sandbox-tool-map.md:44`
**Boundary:** B2
**Move:** #5
**Confidence:** High
**Executed:** the guard's answers, yes; the row was read
**Legibility-target:** for-author

Evidence:
> "For a real change use Edit or Write, which can still ask, or leave it and report it"

This is fact-check Claim 19. Its security consequence is nil. In `bypassPermissions` the Edit or Write is refused, so following the row costs one extra refusal and lands nothing.

**Recommendation:** Add "(in the modes where the guard asks; otherwise see the next row)".

## Answers to the questions asked

- **Weaker answer than before, in any mode: none found.** I ran 2,688 payloads through both guards. They covered 19 mode values, 8 session-id forms, main and subagent callers, 9 paths and 5 commands, sampled one in three from the full product.
  - 0 were weaker.
  - 0 differed in the five listed modes, on exit code and full output.
  - All 399 old asks off the list became denies.
- **A soft call that ends with an ask or silence off the list: none found.** In `soft_gate`, the only return without an answer is `if not (err or tainted): return`. Every path past it with an unlisted mode reaches `emit("deny", …)`, which exits. The own-scratch pass still comes first, as intended.
- **Does the refusal text lead to a landed write? No.**
  - Off the list, the file text and the soft Bash text both say to leave the file and not to use another tool or a script.
  - Only `default` and `acceptEdits` are named as ways forward, and the text gives that choice to the owner.
  - The advice to put prose in a scratch file still works: the Write and `git commit -F` get no answer.
  - The hard Bash text still names Edit or Write, but with the condition. In a marked session both are refused off the list, so a wrong guess fails closed.
- **Caller-controlled text in the reason:**
  - The command never appears in it.
  - The mode is stripped and cut. A steering sentence sent as the mode was truncated at 40 characters, and Claude Code sets that field, not the model.
  - Braces in the mode, path or command are harmless, because `.format` runs on a constant and does not parse its values again.
- **When the new code fails:** it denies. I tried a mark folder that is a file, a looping mark link, a name too long, a mode nested 900 and 20,000 deep, and ASCII-only output. Each gave `deny`.

Declined rows in `docs/reviews/override-log.md` (TODO(N2), TODO(A8), NotebookEdit, the `agent_id` assumption) are not changed by this diff and are not filed again. The row on uncaught exceptions describes older code; the present file already denies on them.

## Untested bypass candidates

- **The classifier approves in `auto` or `plan` while the hook asks.** It needs a login. This is Q-538 (the owner's terminal check on whether the question survives in `auto`), out of scope here.
- **A subagent given its mode by the Agent tool's launch argument.** The pre-mortem lists it as family 14. I did not run it.
- **A later release that drops the ask in a listed mode.** Nothing here could notice it (family 13).

A session moved from `bypassPermissions` to `plan` looked like a fourth candidate, since `plan` is listed. It was already tried: `docs/reviews/security-review-2026-12-24-guard-ask-by-mode.md:129` and `:145` record that the hook got the new mode and that no policy write landed. I did not repeat it.

## Endorsement Claims

The choice of the five names in `ASK_MODES` is not endorsed, because of the candidates above.

- **Claim:** For the sampled payloads, the new guard's decision is at least as strict as the old one's, and equal in output in the five listed modes.
  **Location:** `hooks/guard-trusted-writes.py:357-397`
  **Evidence:** executed
  **Verified:** the 2,688-payload comparison above; `guard-old.py` is byte-equal to `main`'s copy.
  **Not verified:** the two thirds of the product not sampled; the installed image's copy.
  **route: code-fact-check** (Claim 23 already covers the listed modes)
- **Claim:** An unlisted, missing or non-string mode gives `deny` for each soft call tried in a marked or unreadable session.
  **Location:** `hooks/guard-trusted-writes.py:366-388`
  **Evidence:** executed
  **Verified:** 14 such values, including near-spellings (`auto` with a leading space, a zero-width character or a full-width letter), `["default"]`, `{"default":1}` and a 100,000-character name.
  **Not verified:** that Claude Code obeys the deny, which rests on the study and the author's live run (fact-check Claim 7: no saved output).
  **route: code-fact-check**
- **Claim:** Hard-tier decisions are made before `soft_gate` is called, and the mode reaches only one sentence of the hard Bash text.
  **Location:** `hooks/guard-trusted-writes.py:851-943`
  **Evidence:** read-static
  **Verified:** the branch order in `main`.
  **Not verified:** the deny rules in the installed settings, which do the blocking for hard Edit and Write.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds no exec, fetch, deserialization or path construction. The one new `.format` template is a constant.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | File name uncleaned in the new refusal | Informational | B4 | `hooks/guard-trusted-writes.py:939` | High |
| 2 | Subagent row lacks the mode condition | Informational | B2 | `guides/sandbox-tool-map.md:44` | High |

## Overall Assessment

The change narrows access. The mode can only turn an ask into a deny, the list names the modes that ask, and an unmodelled value is refused, which fits H2. Neither finding blocks the merge. The most important open point is outside the diff: if Q-538 shows the ask is lost in `auto`, that mode must come off the list. Otherwise: no findings above Informational within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

**Success criterion:** a security review structured per the security-reviewer skill, returned in full.

**Answered:** all five questions, with probes. My script is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/sec-p1/probe.py`. Its first run is void: I passed a relative guard path. The numbers above are from the second run. I changed nothing in the worktree, and no process of mine was left in the background.

**Out of scope:** refusing by folder, what counts as soft or as a shell write, the matcher, Q-538, and a deliberately hostile session (S1). I did not run the live Claude Code probe.

**Escalate:** nothing needs the owner before this lands. Fact-check Claim 7 (no saved output behind the live-check table) matters here too, since "Claude Code obeys the deny" rests on it. Saving that output would close it.
