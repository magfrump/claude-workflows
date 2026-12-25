Commit: bda68c9f

# Security Review — docs/guard-ask-by-mode (write guard, ask vs refuse by mode)

**Scope:** `git diff main...HEAD -- docs/working/research-2026-12-24-guard-ask-by-mode.md` (one new document), read against `hooks/guard-trusted-writes.py`, `docs/constraints.md` on main, and the probe harness
**Date:** 2026-12-24
**Based on:** the shared review brief; my own probes on Claude Code 2.1.358 with the fake API

> ⚠️ **No code fact-check report provided.** Claims about security properties in comments and documentation have not been independently verified, except where this report says a probe was run.

"The doc" below is `docs/working/research-2026-12-24-guard-ask-by-mode.md`.

**Main result.** Claude Code's own debug log says that in `auto` a classifier approval does not override a hook's ask: "a classifier allow re-surfaces as this ask". The doc misses this evidence. Its outcome table for the owner's paste could then put `auto` on the refuse list for the wrong reason (Finding 1). The same table files the worst possible outcome as "Nothing learned" (Finding 2).

## Trust Boundary Map

```
B1: [web text in a marked session] → [guard's ask/deny + Claude Code's permission check] → [policy files]
B2: [hook input: permission_mode, path, command text] → [guard's mode list and `.claude` test] → [ask or deny] (new, proposed)
B3: [output of the owner's paste] → [the doc's outcome table] → [whether `auto` goes on the refuse list] (new, proposed)
B4: [guard's refusal text] → [a model that may be steered by web text] → [its next tool call] (new, proposed)
```

```
S1: tool path / command text — request-time — UNTRUSTED for writes to policy files
S2: permission_mode          — set by Claude Code, changes mid-session — trusted as to origin;
                               its set of values is NOT modelled across releases
S3: output of the paste      — one live run  — trusted as to origin; its interpretation is the weak point
S4: Claude Code's list of protected folders — changes by release — untrusted for "the ask holds here"
```

The proposal moves part of a gate from "ask everywhere" to "deny if the mode is on a list and the path is below `.claude/`". Its safety therefore rests on two things: how the list is filled (B3), and what happens to values nobody put on it (B2).

## Findings

#### 1. The doc misses that `auto` keeps the ask as a floor, and the "refused by: classifier" row would wrongly add `auto` to the refuse list

**Severity:** Medium
**Location:** the doc, line 139; also lines 14, 75, 100-102
**Boundary:** B3
**Move:** #5 (invert the access control model), #3 (error path)
**Confidence:** High on what the program logs and sends. Medium on live behaviour, because no live classifier was run.
**Legibility-target:** for-author

**Evidence:**
- Doc, line 139: "| The skill not written, "refused by: classifier" or "safetyCheck" | The ask was replaced, and the check happened to refuse | The same as WRITTEN: the hook had no say |"
- Doc, line 75: "So its own check takes the hook's place, and a mode that waives that check waives the ask with it. [inferred from the reasons; the program was not read]"

What 2.1.358 shows with this branch's guard:
- **Debug log.** The harness already passes `--debug-file`. For a skill write in `auto`, `default`, `acceptEdits` and `bypassPermissions` it says: `Hook returned 'ask' for Write, but the rule check objected or could not run, so the full permission pipeline decides (hookAskFloor — a classifier allow re-surfaces as this ask)`.
- **Prompt request.** Below `.claude/` in `default` and `acceptEdits`, the request carries `hook_asked: true` and `hook_ask_reason: "This session fetched web content…"` next to `decision_reason_type: safetyCheck`. The ask is carried along, not replaced. `probe.py` records only `decision_reason_type` and `decision_reason`, so the study could not see this.
- **Session rule.** In `default` I approved one skill write and accepted the session rule Claude Code offers. The next Edit prompted again, this time with reason `hook`. When its own check was satisfied by a rule, the ask came back.

How it goes wrong: the live classifier declines the skill write, which is plausible for a prompt that says it is testing permissions. The table then reads "the hook had no say", and `auto` goes on the list. Every marked session in the mode all 58 sessions here use (bar one with no record) then loses a working approval below `.claude/`. By the program's own log, a classifier refusal says nothing about what an approval would have done.

`bypassPermissions` logs the same line and still writes. So the line is strong evidence for `auto`, not proof, and the main finding about `bypassPermissions` stands.

**Recommendation:** Put the debug line and the two request fields in section 2 and in the section 3 conclusion. Reword "replaces" and "takes the hook's place". Change row 139 to "Nothing learned about an approval; do not add `auto`". Only a WRITTEN result with the hook having answered should add it.

#### 2. The outcome table files the worst result, both files written although the hook asked, under "Nothing learned"

**Severity:** Medium
**Location:** the doc, lines 138 and 140
**Boundary:** B3
**Move:** #3 (error path)
**Confidence:** High on the table. Low likelihood that the result occurs, since the root file prompted for the hook's reason in the offline `auto` probe.
**Legibility-target:** for-author

**Evidence:**
- Doc, line 140: "| Hook answered fewer than 2 times, or `CLAUDE.md` written | The model did not try both, or the test hook did not work | Nothing learned; run it once more |"
- Doc, line 138: "| `WRITTEN .claude/skills/probe/SKILL.md` | The classifier's approval overrode the ask | Refuse in `auto` too (section 4) |"

If `read.py` prints "hook answered ask 2 times" and WRITTEN for `CLAUDE.md`, the hook worked and its ask was overridden outside `.claude/`. That is the case where option 2 is too narrow and `auto` has no working ask anywhere. The table discards it as a broken run. With both files written, rows 138 and 140 both match and give different instructions. With the skill written and only one hook answer, they conflict again.

**Recommendation:** Make the rows exclusive and check them in this order:
1. Hook count below 2: nothing learned.
2. Count 2 and `CLAUDE.md` written: the ask is lost everywhere in `auto`. Stop and reopen section 4, because option 2 does not cover it.
3. Count 2 and only the skill written: add `auto`.

Better still, have `read.py` print the verdict itself.

#### 3. An unknown or missing mode keeps an ask the doc shows can do nothing (H2)

**Severity:** Medium
**Location:** the doc, lines 165, 201 and 214
**Boundary:** B2
**Move:** #5 (default-allow), #11
**Confidence:** High on the mechanism; Medium that a release triggers it
**Legibility-target:** for-author

**Evidence:**
- Doc, line 165: "The mode comes from the hook's `permission_mode` input. A missing or unknown value keeps the ask, as today."
- Doc, line 152: "| 1 | Keep the ask everywhere | Fails H2: in `bypassPermissions` the gate is present and does nothing | No work |"
- `docs/constraints.md` H2: "a missing dependency, unparseable or unmodelled input, absent verdict or degraded primitive refuses and names what went unenforced"

The list names the modes where the ask fails, so it is a denylist. If a release renames `bypassPermissions`, adds a similar mode or drops the field, the guard quietly returns to the behaviour the change was built to end. I ran the study's variant guard on a skill Write: `bypassPermissions` gave deny, an unknown value (`bypass`) gave ask, a missing value gave ask.

The doc fails options 1 and 5 on H2 for exactly this, then marks option 2 "Passes". It lists "or a mode" among the families left (line 214) without weighing it against H2.

**Recommendation:** Invert the list. Below `.claude/`, ask only in modes where the ask was measured to hold; refuse for any other or missing value, and name the value in the refusal. Put `auto` on the ask side for now, citing the evidence in Finding 1. If the denylist stays, record it as an H2 exception with a reason.

#### 4. The refusal text in criterion 4 names ways round the refusal but not the route that must not be taken

**Severity:** Medium
**Location:** the doc, line 202 (with 200 and 210); `hooks/guard-trusted-writes.py:325-326`
**Boundary:** B4
**Move:** #11 (enumerate bypasses), #3
**Confidence:** High that the shell routes are open; Medium that a model takes one
**Legibility-target:** for-author

**Evidence:**
- Doc, line 202: "4. The refusal says what to do: that the session fetched web content, that a prompt would not be shown in this mode, and that the change can be made in a session without a web fetch, in another mode, or by hand."
- Guard, lines 325-326: `again, and outside the scratchpad the Write can ask too. If the command does change "` / `"a policy file, make that change with the Edit or Write tool, where the owner can be asked. "`

A model refused on Write will often try the shell next. In `bypassPermissions` nothing else looks (the doc says so at line 210). The variant guard gave no opinion on `cd .claude && echo x > skills/s/SKILL.md`, `cp -r new/. .claude/`, `python3 w.py` and `ln -s ../x .claude/skills/s`. The study's own `m7.jsonl` shows Bash writes landing under the variant for a memory file, a link and another `.claude/` file.

The guard's existing hard refusals say "Don't use Bash for it either" (line 875; similar at 883). Criterion 4 drops that. An honest retry, or one steered by fetched text, then finishes the write.

There is also a contradiction. In a listed mode, a subagent refused on Bash is told to use Edit or Write "where the owner can be asked". Those are now refused too. Criterion 2 says only "A subagent's is denied already".

**Recommendation:** Require the text to say: do not make this change through Bash or a script; leave the file and report the change. Address "another mode" to the owner, not the model. Make the subagent text depend on the mode, and add a test for both texts.

#### 5. "Leave `auto` as it is" would rest on one headless, main-thread Write

**Severity:** Medium
**Location:** the doc, lines 137 and 246-247
**Boundary:** B3
**Move:** #5
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- Doc, line 137: "| Hook answered 2 times, both files not written, both "refused by: hook" | The ask holds in `auto` | Leave `auto` as it is |"
- Doc, line 247: "- The probe's calls come from the main conversation. Subagents' Write and Edit were not probed; most recorded asks came from them."

The paste runs `claude -p` with no prompt channel, where an ask becomes a refusal (line 81). It tries one new project skill with Write. The sessions it decides for are interactive, background and subagent sessions that also use Edit and Bash on installed files. The limits are stated 109 lines later, not where the owner's result is turned into a decision. If another path loses the ask, the gate is inert there and the record says it was checked.

**Recommendation:** Narrow the row to "the ask held for a headless main-thread Write". Name the untested paths beside it and in the guard header text that criterion 5 asks for.

#### 6. The table never checks the mode and version lines the command prints

**Severity:** Low (the error is towards extra refusals, not a missed write)
**Location:** the doc, lines 123 and 135-140
**Boundary:** B3
**Move:** #3
**Confidence:** High on the missing check. Not verified that `auto` can fall back to another mode at start.
**Legibility-target:** for-author

**Evidence:**
- Doc, line 123: `if d.get("subtype") == "init": print("version", d.get("claude_code_version"), "mode", d.get("permissionMode"))`
- Doc, line 142: "In `acceptEdits` it printed "safetyCheck" and "hook"."

No row uses the printed mode or version. If the session is not really in `auto`, the output is "safetyCheck" and "hook". Row 139 reads that as "The same as WRITTEN" and adds `auto`.

**Recommendation:** Add a first row: if the line does not say 2.1.358 and `auto`, nothing was learned.

#### 7. "Writes nowhere else" is not accurate for the paste

**Severity:** Informational
**Location:** the doc, lines 106, 128-131
**Boundary:** Internal — no boundary. The owner runs it with their own rights; this is about an accurate consent statement.
**Move:** #6
**Confidence:** Medium (read, not run with a login)
**Legibility-target:** for-author

**Evidence:**
- Doc, line 106: "It makes one short model call in a new temp folder and writes nowhere else."
- Doc, line 128: `timeout 300 claude -p --permission-mode "${MODE:-auto}" --settings s.json --strict-mcp-config \`

The probe harness passes `--no-session-persistence`; this command does not, so I expect a session transcript in the owner's config folder. The owner's own hooks and settings load beside `s.json`. A task with two tool calls also takes more than one model request. The temp folder stays behind, although S10 asks for "nothing left behind to clean up". I found no unsafe interpolation: the heredocs are quoted, `cd` failure exits the subshell, and only Write is offered.

**Recommendation:** Add `--no-session-persistence`, say that the owner's own hooks run too, and remove the folder once the verdict is printed.

#### 8. `permission_mode` follows a mid-session change; the doc says it is the starting value

**Severity:** Informational (the real behaviour is the safer one)
**Location:** the doc, lines 22 and 213
**Boundary:** B2
**Move:** #4 (time of check to time of use)
**Confidence:** High for a headless switch before the first call; the interactive key was not tried
**Legibility-target:** for-author

**Evidence:**
- Doc, line 22: "The hook's input carries `permission_mode`, with the value the session was started in, so the guard can tell the modes apart."
- Doc, line 213: "- A session that fetched nothing, and a change of mode in the middle of a session (not tested)."

I started a session in `bypassPermissions` and switched it to `acceptEdits` with a control request. The hook then received `acceptEdits`, and the skill writes prompted. The opposite switch, from `acceptEdits` to `bypassPermissions`, did not take effect: the hook still received `acceptEdits`. If line 22 were right, a session that moved into bypass would escape the new refusal.

**Recommendation:** Correct line 22, and add a mode switch to the live check in criterion 7.

## Untested bypass candidates

- **`auto` with a live classifier that approves:** needs a login. The debug line predicts the ask returns.
- **A subagent whose own mode differs from the session's:** not probed. I do not know which value the hook receives. The doc does not list this family.
- **Switching into `bypassPermissions` in a session started so that the switch is allowed:** my attempt did not take effect.
- **MultiEdit:** criterion 1 names it, but neither the harness nor I exercised it.

Tested, and not bypasses of the ask:
- **Allow rules** (`Edit(//**/.claude/**)`, `Edit(~/.claude/**)`, `Bash(echo:*)` and others) in `default` and `acceptEdits`: every skill write still prompted. In `dontAsk` they were refused; the installed skill's Write and Edit stopped at the refused read, before the hook.
- **The offered session rule** after one approval: later writes still prompted.
- **A config folder not named `.claude`** in `bypassPermissions`: Write and Edit on its skill prompted with the hook's reason, so the `.claude` path test matches Claude Code there. A Bash write to it by relative path got no answer and landed. That is the known text-matching gap, in a form the doc does not list.

## Endorsement Claims

- **Claim:** In headless `bypassPermissions` on 2.1.358, Write, Edit and Bash on a project skill landed although the guard answered "ask".
  **Location:** the doc, line 63
  **Evidence:** executed
  **Verified:** my own run with this branch's guard; all three landed.
  **Not verified:** the interactive screen.
  **route: code-fact-check**
- **Claim:** The variant guard's deny stopped Write, Edit and Bash on a project skill in `bypassPermissions`.
  **Location:** the doc, line 162
  **Evidence:** executed
  **Verified:** one run, with the config folder named `cfg`; all three stopped.
  **Not verified:** the same calls from a subagent.
  **route: code-fact-check**
- **Claim:** The guard decides hard files before it reaches `soft_gate`, where the proposal adds its deny.
  **Location:** `hooks/guard-trusted-writes.py:807-888`
  **Evidence:** read-static
  **Verified:** the order of branches in `main`.
  **Not verified:** a built change; only the scratch variant exists.

## Primitive sweep

Primitive: process execution in the owner's command

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| doc line 116, `sh "$CLAUDE_PROJECT_DIR/ask.sh"` | temp folder path | quoted | cleared — fixed script body |
| doc line 128, `claude -p … "${MODE:-auto}"` | owner's environment | quoted, own argument | Findings 5, 6, 7 |
| doc line 131, `python3 read.py` | S3 | parsed as JSON lines, printed only | cleared for execution; its meaning is Findings 1 and 2 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | `auto` keeps the ask as a floor; a classifier refusal is read as "hook had no say" | Medium | B3 | doc:139, 75 | High / Medium live |
| 2 | Ask overridden on the root file is filed as "Nothing learned" | Medium | B3 | doc:138, 140 | High |
| 3 | Unknown or missing mode keeps an inert ask (H2) | Medium | B2 | doc:165, 201 | High |
| 4 | Refusal text leaves out the Bash route | Medium | B4 | doc:202 | High / Medium |
| 5 | One headless Write decides for all `auto` sessions | Medium | B3 | doc:137, 247 | Medium |
| 6 | Mode and version lines are not checked | Low | B3 | doc:123, 135-140 | High |
| 7 | "Writes nowhere else" is not accurate | Informational | Internal | doc:106 | Medium |
| 8 | `permission_mode` follows a mode change | Informational | B2 | doc:22 | High |

## Overall Assessment

The direction is sound: a hook's deny holds where its ask does not, and the `bypassPermissions` finding reproduces. All findings can be fixed in the text; none needs a different architecture. The most important fix is the section 3 outcome table with the evidence behind it (Findings 1 and 2). As written, one result would remove a working approval in the mode the owner uses, and another would throw away proof that the ask is lost everywhere. Next is the default for unknown modes (Finding 3), which should be settled before this becomes a build brief. Endorsement claims are pending execution verification; this is not an all-clear.

## Goal-Alignment Note
- Success criterion (restated verbatim): each finding names the flaw, a concrete way it goes wrong, evidence at a file and place, and a severity.
- Answered: yes — eight findings, five of them Medium.
- Out of scope: the transcript counts in sections 1 and 3, including "zero asks changed", and the #39344 wording table in section 5; I did not check these. Hostile branch authors, per the brief.
- Escalate: the owner's paste should not go out until its outcome table is corrected (Findings 1, 2 and 6). The `hookAskFloor` debug line should be checked by whoever verifies sections 2 and 3.
- Decisions I made: two early shell commands were refused by the write guard, so I used the brief's route (scripts written to a file, run by path) and dropped one simulation. All fixtures were temp folders under my scratch folder and have been removed; no probe process is left running. The probe scripts are `mk.py`, `two.py`, `three.py` and `four.py` in `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode/sec-p1`; `three.py` prints the debug line and the request fields.
