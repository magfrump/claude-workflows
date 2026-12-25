# API Consistency Review: feat/guard-refuse-by-mode

Commit: 1f45a2ba

**Scope:** `git diff main...HEAD`: the contract of `hooks/guard-trusted-writes.py` (input fields, decisions, reason texts, `ASK_MODES`) and the guides that document it
**Date:** 2026-12-24
**Based on:** `docs/reviews/code-fact-check-report-2026-12-24-guard-refuse-by-mode.md` (verdicts used, not re-filed). This review is by reading; I ran no probe of my own.

### Baseline Conventions

- **Output:** JSON only for `ask` or `deny`, through `emit()`; "no opinion" is exit 0 with no output. An uncaught error gives a deny.
- **Input fields:** read by Claude Code's own snake_case names with `data.get(...)`. A missing `agent_id` means "ask".
- **Refusal texts:** say why, say nothing ran or can be edited, then give a way on that works for that cause. `_deny_uncaught` picks its remedy by cause, and says when a retry will not help.
- **Outside text in a reason** goes through `_clean()` with a length cap.
- **Module constants** are UPPER_SNAKE; some helpers carry a leading underscore.
- **Docs:** the header holds the full rule. `guides/bare-host-hook-wiring.md` lists the gaps, and the shorter guides and README summarise.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `permission_mode` | input field read | `session_id`, `tool_name`, `agent_id` | `hooks/guard-trusted-writes.py:846-890` | Consistent: Claude Code's own field name, read the same way |
| `ASK_MODES` | constant | `TAINT_DIR`, `GLOBAL_DIRS`, `SOFT_FRAG` | `hooks/guard-trusted-writes.py:244`, `:422`, `:807` | Consistent; it says which side of the rule it lists |
| `NO_ASK_END` | constant (text) | `SUBAGENT_BASH` (now `BASH_DENY`) | `hooks/guard-trusted-writes.py` on main | Consistent |
| `BASH_DENY` | constant (text), renamed | `SUBAGENT_BASH` | same | Consistent; the leftover old name in the header is fact-check Claim 21 |
| `mode`, `bash`, `subagent` | internal parameters of `soft_gate` | `sid`, `what`, `review`, `subagent_bash` | `hooks/guard-trusted-writes.py:357` | Consistent; both call sites in `main` updated |

### Findings

#### 1. When the call names no mode, the refusal points to a way on that may not work

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:333-336`, used with the cause built in `soft_gate` (`:357-397`)
**Move:** 4 (error consistency)
**Confidence:** High that the text is the same for both causes; Medium on impact, since Claude Code sends the field today
**Legibility-target:** for-author

Evidence:
```python
"make it with another tool or a script. The owner can make it by hand, or have it made "
"in `default` or `acceptEdits` mode, where the guard can ask.")
```
and
```python
"With no permission mode named in this call"
```

Every refusal off the list ends with the same advice. For `bypassPermissions` it is right. When the field is missing, the session may already be in `default`, and the call did not say so. If a release stops sending the field, switching modes changes nothing and the owner gets the same refusal again. The same holds if a release renames `default`. The branch's own research doc names both cases as signs of a mistake, with `ASK_MODES` as the fix.

The hook's older convention is to fit the remedy to the cause. `_deny_uncaught` says "if every call is refused this way, the guard itself needs fixing, outside Claude". The new text gives the owner no such hint.

**Recommendation:** Add one sentence to `NO_ASK_END`, so it covers both the missing and the renamed case: "If this comes up in one of those two modes, the guard's list of modes (`ASK_MODES`) needs fixing, outside Claude." The five listed modes do not use this text, so their answers stay the same to the byte.

#### 2. The three short descriptions leave out the "no mode named" case

**Severity:** Informational
**Location:** `README.md:160`, `guides/cc-isolated-usage.md:207-209`, `guides/sandbox-tool-map.md:45`
**Move:** 3 (documentation of the contract) and 8 (absent field)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- `README.md:160`: "in `bypassPermissions` or an unknown permission mode"
- `guides/cc-isolated-usage.md:208`: "`bypassPermissions` mode, or one the guard does not know"
- `guides/sandbox-tool-map.md:45`: "(or a mode the guard does not know)"
- Against `guides/bare-host-hook-wiring.md:207`: "In any other mode, or when the hook's input names none, it refuses"

The header and the bare-host guide state the full rule. The other three can be read as covering a missing mode, but do not say so. The impact is small: only someone feeding the guard a hand-made payload meets this case, and the guide for that job has it right.

**Recommendation:** Optional. If these lines are edited for the fact-check's fixes anyway, write "or one the guard does not know or is not told". Otherwise leave them.

### What Looks Good

- **Decisions and output shape are consistent.** The new refusals use the same `emit("deny", …)` envelope, and "no opinion" stays silent.
- **Backward compatible where it matters.** The five listed modes answer as before to the byte (fact-check Claim 23). A payload without the field changes from ask to deny. That is intended, documented in the bare-host guide, and the guard tests that expect an ask now name a mode.
- **Absent field:** missing, null, empty and non-string values all get one answer, deny. This differs from a missing `agent_id`, which means "ask", but both choices are commented and this one follows H2.
- **Refusal wording matches its older sibling:** "refused and nothing ran" / "refused and nothing changed", "Don't retry it", "leave the file as it is, go on with the rest, and name the change in your report". The unreadable-mark sentence is shared by all of them.
- **The shared Bash text keeps each reader's advice true.** Off the list it no longer sends the write to Edit or Write.
- **Outside text is cleaned.** The mode's name goes through `_clean(mode, 40)`, like the fetch targets and error text.
- **The guide's example** now names a mode and still shows "ask".
- **Issue #39344 wording** agrees across the header, code comments, tests and the bare-host guide.
- **Pagination, HTTP status, idempotency and versioning moves:** not applicable. The hook has no version scheme, and none is needed here.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Refusal for a missing or renamed mode points to a way on that may not work | Minor | `hooks/guard-trusted-writes.py:333-336` | High (text), Medium (impact) |
| 2 | Three short descriptions omit the "no mode named" case | Informational | `README.md:160`, `guides/cc-isolated-usage.md:207-209`, `guides/sandbox-tool-map.md:45` | High |

### Overall Assessment

The change is consistent with the hook's contract and with the repo's guides. It adds one input field, read as the others are, and no new decision type. It reuses the older refusal's structure. Nothing is Breaking or Inconsistent. Finding 1 is worth a one-sentence fix, because that refusal is the only signal the owner would get if a Claude Code release changed the field. Finding 2 is optional.

## Goal-Alignment Note

**Success criterion:** a review structured per the api-consistency-reviewer skill, returned in full.

**Answered:** input fields, decisions, reason texts, the modes constant and the guides, each judged against the hook's older texts and sibling docs. Declined rows for this file in `docs/reviews/override-log.md` were checked and none is filed again.

**Out of scope:** the fact-check's own items (Claims 13b, 15b, 18a, 19, 21, 22a, 26 and the rest) stand as reported there. Q-538, the matcher and `hooks/wiring.json` were not judged.

**Escalate:** no blocker. One note for the tech-debt critic or the orchestrator: override-log row 1218 (2026-12-23, `soft_gate`'s `subagent_bash` flag) was deferred until "a second caller needs the refusal", with the advice to "pass the refusal's text in place of the flag". This diff arguably meets that trigger and replaces the one flag with two (`bash`, `subagent`). It is internal structure, not public surface, so I did not file it. The row should get a fresh disposition.
