Commit: 2299e1f5

# API Consistency Review: feat/guard-refuse-by-mode (confirming pass)

**Scope:** `git diff main...HEAD`, full branch: the contract of `hooks/guard-trusted-writes.py` (input fields, decisions, reason texts, `ASK_MODES`) and the guides that document it
**Date:** 2026-12-24
**Based on:** the two Stage 1 fact-check reports of this commit (`hold/r1.md`, `hold/r2.md`). Their verdicts are used, not re-filed. I reviewed by reading and ran no probe of the guard.

### Baseline Conventions

- **Decisions:** JSON through `emit()`, only for `ask` or `deny`. "No opinion" is exit 0 with no output. An uncaught error denies.
- **Input fields:** Claude Code's own snake_case names, read with `data.get(...)`.
- **Refusal texts:** say why, say that nothing ran or changed, then give a way on. `_deny_uncaught` fits its remedy to the cause and sends guard faults "outside Claude".
- **Outside text in a reason:** passes through `_clean()` with a length cap where it is a log target, an error or, now, the mode. File names are the known exception (override-log row 1255).
- **Constants:** UPPER_SNAKE. Private tuning values carry a leading underscore.
- **Docs:** the header holds the full rule, and `guides/bare-host-hook-wiring.md` lists accepted gaps. README, `cc-isolated-usage.md` and `sandbox-tool-map.md` summarise.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `permission_mode` | input field read | `session_id`, `tool_name`, `agent_id` | `hooks/guard-trusted-writes.py:832-895` | Consistent. It is Claude Code's own name. No other hook here reads it, so no sibling reading can disagree |
| `ASK_MODES` | constant | `TAINT_DIR`, `GLOBAL_DIRS`, `SOFT_FRAG` | `hooks/guard-trusted-writes.py:245`, `:425`, `:810` | Consistent. The name says which side of the rule it lists |
| `NO_ASK_END` | constant (text) | `SUBAGENT_BASH` | the same file on main | Consistent |
| `BASH_DENY` | constant (text), renamed from `SUBAGENT_BASH` | `SUBAGENT_BASH` | the same file on main | Consistent. No old name is left in live code (fact-check r2, Claim 16) |
| `mode`, `bash`, `subagent` | parameters of `soft_gate` | `sid`, `what`, `review` | `hooks/guard-trusted-writes.py:359` | Consistent. Internal, and both callers are updated |

### Findings

#### 1. "both are refused" in the cc-isolated guide can be read as "Edit and Write"

**Severity:** Informational
**Location:** `guides/cc-isolated-usage.md:207-209`
**Move:** 3 (documentation of the contract)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
> `its Edit or Write still asks. In`
> `` `bypassPermissions` mode, or one the guard does not know or is not told, both are refused instead of ``
> `asked, because a question can be lost there. Neither`

"Both" is meant as the main thread and a subagent. The nearest pair before it is "its Edit or Write", a subagent's two file tools. Read that way, the sentence says nothing about the main thread, which is the case this branch changes most. The "Neither" that follows used to sit right after the main thread/subagent contrast, and now depends on the same unclear pair. The bare-host guide names the callers outright: "from the main conversation and from subagents" (its gaps bullet, from `:209`).

**Recommendation:** Write "In `bypassPermissions` mode, or one the guard does not know or is not told, the main thread and subagents are both refused instead of asked, because a question can be lost there."

#### 2. The new tool-map row leaves out the scratch-folder exception

**Severity:** Informational
**Location:** `guides/sandbox-tool-map.md:45`
**Move:** 3 (documentation of the contract) and 7 (asymmetry between sibling docs)
**Confidence:** High that it is missing; Low on impact
**Legibility-target:** for-author

Evidence:
> `Edit or Write on an instruction file, or on a skill, memory, command, agent or project settings file`

with the way on given as:
> `Leave the file, go on, and name the change in your report.`

The guard passes an Edit or Write in the session's own scratch folders in every mode (`if tier == "soft" and not _in_own_scratch(fp, data):`, `hooks/guard-trusted-writes.py:942`). README, `cc-isolated-usage.md` and the bare-host guide all state that exception; this row does not. An agent that needs a fixture `CLAUDE.md` in its scratchpad would read the row as "give up". The error is on the safe side.

**Recommendation:** Optional. Add "(outside the session's own scratch folders)" after "Edit or Write". It fits in the same edit as the fact-check's fix to this row's "Bash on the same files" (r1, Claim 16).

### Pass 1 items, checked and not filed again

- **Finding 1** (no hint when the listed mode's name is wrong): the added sentence in `NO_ASK_END` is right for a renamed mode and follows the "outside Claude" wording of `_deny_uncaught`. It is only partly right when the field is missing altogether, which fact-check r1 (Claim 9) records. It still sends the owner to the right part of the guard, so I do not call the fix wrong.
- **Finding 2** (no-mode case missing from three summaries): fixed in all three with one shared phrase, "does not know or is not told".

### What Looks Good

- **Input fields: consistent.** One new field, read like the others. Missing, null, empty and non-string values all get the same refusal.
- **Decisions: consistent.** No new decision type and the same envelope. Answers in the five listed modes match main to the byte on both fact-checkers' own payloads.
- **Compatibility:** a payload with no mode changes from ask to deny. That is intended, documented in the bare-host guide, and reflected in the older tests' payloads.
- **Reason texts: consistent.** The new refusals reuse the older one's order and phrases ("so the command is refused and nothing ran", "Don't retry it", "name the change in your report"). The unreadable-mark sentence is shared. The two modes named as the way on are both in `ASK_MODES`, and a comment ties the two places together.
- **Hard Bash refusal: consistent.** Its added clause appears only off the list, and it uses the same "leave the file as it is and name the change in your report" advice.
- **Header and bare-host guide: consistent** with each other and with the constant. The five modes are listed the same way, and both say `auto` and `plan` are not proven.
- **Sibling hook:** `web-taint-mark.py` already says such writes "will ask for review or be refused", which stays true.
- **Not applicable:** pagination, HTTP status, idempotency and versioning. The hook has no version scheme.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "both are refused" has an unclear antecedent | Informational | `guides/cc-isolated-usage.md:207-209` | Medium |
| 2 | Tool-map row omits the scratch-folder exception | Informational | `guides/sandbox-tool-map.md:45` | High (text), Low (impact) |

### Overall Assessment

The change is consistent with the hook's contract, its older texts and the repo's guides. Nothing is Breaking, Inconsistent or Minor. Both findings are optional one-phrase edits to guide prose, and neither touches the hook. The pass 1 fixes hold.

## Goal-Alignment Note

- **Success criterion:** a review structured per the api-consistency-reviewer skill, returned in full, for the goal of landing a small, correct change to the write guard.
- **Answered:** the input fields, decisions, reason texts, modes constant and guides, each judged against the hook's older texts, the other hooks and the sibling guides. Pass 1's two fixes were checked. I searched the override log for rows on this file and filed none of the declined findings again.
- **Out of scope:** the fact-checks' own items, Q-538, the matcher and `hooks/wiring.json`, and internal structure (tech debt).
- **Escalate:** nothing blocks the merge from this critic. I changed nothing in the worktree and started no background process.
