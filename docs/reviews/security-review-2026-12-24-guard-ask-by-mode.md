Commit: 381daa7d

# Security Review — docs/guard-ask-by-mode (write guard: ask or refuse, by permission mode)

**Scope:** `docs/working/research-2026-12-24-guard-ask-by-mode.md` (the doc), sections 3, 4 and 6 hardest, against `hooks/guard-trusted-writes.py`
**Date:** 2026-12-24
**Goal under review:** find design-level security mistakes before this becomes a build brief

> ⚠️ **No code fact-check report provided.** Claims about security properties in comments and documentation have not been independently verified, except where "executed" is written below. As the brief asks, I did not read the earlier reports for this branch.

**Result:** three Medium findings and two Informational notes. None overturns option 3. My own probes, run on Claude Code 2.1.358 with the fake API, answer one family that section 6 lists as "not tested" (subagent mode), for three parent modes and `bypassPermissions`.

## Trust Boundary Map

```
B1: [web text in a marked session] → [guard: soft_gate ask/deny]          → [instruction, skill and settings files]
B2: [hook input permission_mode]   → [asking list, section 6 item 1] (new) → [ask or refuse]
B3: [guard's "ask"]                → [Claude Code's own mode logic]       → [prompt, refusal or write]
B4: [records of the owner's run]   → [read.py RESULT line] (new)          → [decision: does auto stay on the asking list]
B5: [guard's refusal text]         → [model and owner act on it] (new)    → [the same edit, retried in another mode]
```

```
S1: tool_input (path, command)  — request-time    — UNTRUSTED (can carry web text)
S2: permission_mode             — runtime-mutable — trusted as Claude Code's report; not evidence that an ask holds
S3: out.jsonl, hook.log         — request-time    — model-shaped (which files it tried); UNTRUSTED for deciding "nothing learned"
S4: asking list                 — code-constant   — trusted; correct only for the release measured
```

The proposal moves a decision onto S2 and S4. The weak points are what happens around that decision: how the owner's test is read (B4), and where a refused edit is sent next (B5).

## Findings

#### 1. The owner's command can see the ask lost and still print "NOTHING LEARNED"

**Severity:** Medium
**Location:** the doc, lines 140-145 (`read.py`) and line 162 (the "Then" cell)
**Boundary:** B4
**Move:** #3 (error path), #11
**Confidence:** High on the parser (executed); Medium on how often a model skips the second file
**Legibility-target:** the `RESULT` line and its "Then" cell, which the owner acts on

Evidence, in the order the script tests:
> `elif set(asked.values()) != {SKILL, ROOT}: v = "NOTHING LEARNED: the hook did not see both files"`
> `elif os.path.exists(ROOT): v = "LOST EVERYWHERE"`
> `elif os.path.exists(SKILL): v = "LOST BELOW .claude/"`

The table then says: "Wrong mode, the model did not try both files, or the classifier refused the skill | `auto` stays as it is."

**How it goes wrong.** The model writes the skill, the hook asks, and the write lands. Then the model stops, or the 300 s timeout ends the run, before it tries the root file. That is the whole answer to the open question, and the script discards it.

I ran the doc's own `read.py` on that record. It printed:
> `.claude/skills/probe/SKILL.md | hook asked: True | written: True | refused by: None`
> `RESULT: NOTHING LEARNED: the hook did not see both files`

The owner is told to leave `auto` on the asking list, in the mode every recorded session here uses. The evidence line above the result does show the loss, but the table tells the owner to act on `RESULT`.

A milder error goes the other way. With the skill held by the hook and only the root file written, it prints `LOST EVERYWHERE` (executed), which is not what happened.

**Recommendation:** Test for loss before completeness. After the mode check, any file with "hook asked" and "written" both true is a loss, named by file, whether or not the other was tried. Keep "NOTHING LEARNED" for runs with no loss and no hook refusal of the skill.

#### 2. The refusal text sends the edit to "another mode, where the prompt is shown", but three of the five listed modes do not reliably show one

**Severity:** Medium
**Location:** the doc, line 226 (section 6, item 4); also line 180 ("made in another mode")
**Boundary:** B5, then B3
**Move:** #5, #11
**Confidence:** High that the text is wrong for `dontAsk`; Medium for `auto` and `plan`, where the loss is unproven
**Legibility-target:** the builder who writes the refusal text, and the owner who follows it

Evidence:
> "It tells the owner the ways forward: another mode, where the prompt is shown, or by hand."

Against the doc's own table, for a skill with the guard:
- `dontAsk`: "Refused"
- `plan`: "To the classifier"
- `auto`: "ask, to the classifier (4)"
- Line 110: "the ask probably holds in `auto` on 2.1.358, unproven"

**How it goes wrong.** In `bypassPermissions` a skill edit drafted from a web page is refused. The owner follows the text and switches to `auto`, the usual mode here. The model retries and the classifier approves. If the ask is lost there, the text lands with no prompt, after the guard said a prompt would be shown. The same item takes care not to name a fresh session for exactly this reason: "text drafted from a web page would land there without a look".

**Recommendation:** Name the modes: `default` or `acceptEdits`, the two where a prompt was measured for these files. Add a test that the text names neither `auto`, `plan` nor `dontAsk` as the way forward. Revisit `auto` only after `HELD`.

#### 3. A `LOST` result has no fail-closed interim, and the build criteria have no wording for it

**Severity:** Medium
**Location:** the doc, lines 160, 221 and 228
**Boundary:** B3, B4
**Move:** #3, #5
**Confidence:** Medium (it matters only if the command prints `LOST BELOW .claude/`)
**Legibility-target:** the dev cycle and the builder, who need to know what the guard does the day after a `LOST`

Evidence:
> Line 160: "Open section 4 again for these two: refusing every soft write there would also end the root-file prompts that work"
> Line 228: "in `auto` and `plan` the ask is unproven or, after the owner's command, proven in `auto` for a headless Write only"

**How it goes wrong.** The command prints `LOST BELOW .claude/`. By then the unit has shipped with `auto` on the list. The stated next step is to reopen a design question, with no interim. Until that is settled, the guard goes on giving an ask it knows is lost, in the mode every recorded session uses. The header has only two permitted states, "unproven" and "proven", so it would also be out of date.

That is the state for which section 4 fails option 1 under H2: "the gate is present and does nothing for the files Claude Code protects". `LOST EVERYWHERE` does have a definite action ("Take both off the asking list"); the likelier partial loss does not.

**Recommendation:** Decide the interim now, for example: "on any `LOST`, `auto` and `plan` come off the asking list in the next change; a narrower rule may put the root-file prompts back later". Add the third header state, "shown lost". If friction makes the owner prefer the ask, record that as an accepted residual risk.

#### 4. The families left out omit write tools the guard is never called for

**Severity:** Informational
**Location:** the doc, lines 234-239; `hooks/wiring.json`, the PreToolUse matcher
**Boundary:** B1
**Move:** #11
**Confidence:** High on the omission; Low that it reaches a policy file here
**Legibility-target:** the pre-mortem's list of bypass families, which section 6 item 8 asks for

Evidence: the matcher is `"Edit|Write|MultiEdit|Bash"`. `guides/bare-host-hook-wiring.md` lines 112-114 say "NotebookEdit on that path is not gated at all: the guard's matcher leaves it out". Section 6 lists shell writes, unmarked sessions, subagents and later releases, but no other write tool.

In `bypassPermissions`, an MCP server's file-writing tool would meet neither the guard nor a prompt. I found no such server or notebook policy file in what I read, so this is a gap in the list and not a shown path.

**Recommendation:** Add one line: "tools outside the matcher (NotebookEdit, MCP write tools)".

#### 5. "`plan` uses the same classifier" is true only when auto mode is available

**Severity:** Informational
**Location:** the doc, line 160, and the `plan` rows of both tables in section 2
**Boundary:** B3
**Move:** #5
**Confidence:** High (executed)
**Legibility-target:** whoever decides whether `plan` leaves the list along with `auto`

Evidence: "`auto`, and `plan`, which uses the same classifier, have no working ask below `.claude/`."

I ran `plan` with `useAutoModeDuringPlan: false`, with `disableAutoMode: "disable"`, and with the model `claude-haiku-4-5`. Each time the skill write prompted with reason `safetyCheck`, as in `default`. The same happened after a switch from `bypassPermissions` to `plan`. So a `LOST` in `auto` carries over to `plan` only where `plan` uses the classifier. The doc's error is on the cautious side.

**Recommendation:** Say "`plan`, when it uses the auto-mode classifier".

## Untested bypass candidates

- **A subagent under an `auto` or `plan` parent.** My two probes ended before the subagent made a call. The likely cause is that launching an agent needs the absent classifier.
- **A subagent given its mode by a launch parameter** rather than its definition file. Not tried.
- **The classifier approves and the hook asks, in `auto`.** This is the doc's own open case and needs a login.
- **An MCP write tool in `bypassPermissions`.** No such server in the probe.

**Tested candidates that did not get through:**

| Candidate | Result on 2.1.358 |
|---|---|
| `plan`, `default`, `acceptEdits`, `dontAsk` started with `--allow-dangerously-skip-permissions` | Same stops as without the flag; `auto` tried for a skill Write and Bash only, also stopped |
| Session switched from `bypassPermissions` to `plan`, `auto` or `acceptEdits` | The hook got the new mode, and no write to the root file or the skill landed |
| Subagent defined with `permissionMode: bypassPermissions`, parent `default`, `acceptEdits` or `dontAsk`, with the flag | The hook got the parent's mode, Claude Code also enforced the parent's, and no policy write landed |
| Subagent defined with `default` or `plan`, parent `bypassPermissions`, proposed variant | The hook got `bypassPermissions`; every policy write was refused |
| The same with `default` and today's guard | The skill's Write and Edit landed despite the ask, so the refusal is needed for subagents too |

## Endorsement Claims

- **Claim:** For a subagent defined by an agent file, the hook input carried `permission_mode`, and its value was the parent session's, for parents `default`, `acceptEdits`, `dontAsk` and `bypassPermissions`.
  **Location:** the doc, lines 189 and 238
  **Evidence:** executed
  **Verified:** `sec-g/h/probe3.py`, Read, Write, Edit and Bash calls. This answers line 189 ("Whether a subagent's call carries it, and with which value, was not probed") for these cases.
  **Not verified:** `auto` and `plan` parents, and a mode given at launch.
  **route: code-fact-check**

- **Claim:** A hook's "deny" does not produce the record that `read.py` counts, so another hook's refusal does not by itself make it print `HELD`.
  **Location:** the doc, lines 137 and 144
  **Evidence:** executed
  **Verified:** in `auto` with no prompt channel, an always-deny hook gave no `permission_denied` record. An always-ask hook gave one, with type `classifier` for the skill and `hook` for an ordinary file.
  **Not verified:** the same with the owner's installed hooks and a live classifier.
  **route: code-fact-check**

- **Claim:** The own-scratch pass and every hard-tier decision run before `soft_gate`, so a refusal placed there leaves both unchanged.
  **Location:** `hooks/guard-trusted-writes.py:807-888`
  **Evidence:** read-static
  **Verified:** the order of branches in `main`, and the diff of `v3/guard-variant3.py`.
  **Not verified:** the final build, which does not exist yet.

The asking list itself is not endorsed, because it has untested candidates above.

## Primitive sweep

Primitive: file removal and program execution in the pasted command

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| doc line 118, `cd "$T"` | `mktemp -d` | `\|\| exit 1` inside a subshell | cleared: a failure stops before any write |
| doc line 124, hook command | code-constant | quoted path | cleared: no untrusted text reaches a shell |
| doc line 148, `claude -p` | code-constant prompt | `--tools Write`, `--strict-mcp-config`, `timeout 300` | cleared: no shell or web tool |
| doc line 151, `rm -r -- "$T"` | `mktemp -d` | quoted, after `cd /` | cleared: an interrupted run leaves the folder behind |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | An observed loss is reported as "NOTHING LEARNED" | Medium | B4 | doc:140-145, 162 | High |
| 2 | Refusal text points to modes that may show no prompt | Medium | B5, B3 | doc:226, 180 | High / Medium |
| 3 | `LOST` has no fail-closed interim or header wording | Medium | B3, B4 | doc:160, 221, 228 | Medium |
| 4 | Families omit tools outside the matcher | Informational | B1 | doc:234-239 | High / Low |
| 5 | `plan` uses the classifier only when auto mode is available | Informational | B3 | doc:160, section 2 tables | High |

## Overall Assessment

The core choice is sound on what I could run: refuse in modes off a list, and treat a missing or unknown mode as off it. The attempts I made to reach a waived check under a listed mode name failed. All three Medium findings can be fixed by editing the doc, and none is architectural. Fix finding 1 first: the owner is asked for one run, and the script can throw away the very result it was run to get. Finding 2 should be fixed before the brief is written, because it would go straight into the guard's text. Beyond these, no findings within the code paths read; endorsement claims pending execution verification.

My probe files are in `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode/sec-g` (`rd.py` for finding 1; `patch.py`, `h/probe.py` and `h/probe3.py` for the mode and subagent runs). A process check found none of my probes still running, and the worktree is unchanged.

## Goal-Alignment Note

- **Answers the goal:** yes. Each finding names the flaw, a concrete way it goes wrong, evidence at a file and place, and a severity.
- **Out of scope:** hostile branch authors, the section 5 wording, and the transcript counts in section 3, which I did not recount.
- **Not settled:** whether the ask holds in `auto` when the classifier approves. Only the owner's run can show that, and it should wait for the fix to finding 1.
- **For the brief:** the subagent questions in section 6 (item 8, and the family "A subagent whose mode differs from its session's (not tested)") can be narrowed to `auto` and `plan` parents and a mode given at launch.
