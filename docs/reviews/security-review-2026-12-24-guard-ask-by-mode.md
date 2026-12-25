Commit: 69da681d

# Security Review: docs/guard-ask-by-mode

**Scope:** `docs/working/research-2026-12-24-guard-ask-by-mode.md`, read whole, against `hooks/guard-trusted-writes.py`, `guard-variant2.py`, `hostcheck.sh` and the probe records
**Date:** 2026-12-24

> ⚠️ **No code fact-check report provided.** Claims about security properties in comments and documentation have not been independently verified.

Threat model: `docs/constraints.md` as in the `/workspace` checkout on main. H2 (fail closed, nothing present but inert) is a hard constraint. S1 puts hostile branches out of scope. Honest slips and injection from fetched text stay in scope.

My probes are `sec-f/run.sh` and `sec-f/run2.sh`, using a modified copy of `probe2.py`, on Claude Code 2.1.358 with the fake API. No real policy file was touched, and no probe process is left running.

## Trust Boundary Map

```
B1: [web text → model's Write/Edit path]       → [guard: soft + mode + path test]      → [policy or executable config file]
B2: [web text → model's Bash command text]     → [guard: regex on text + mode]         → [policy file]
B3: [permission_mode in hook input]            → [asking list]                         → [ask or deny]
B4: [guard's "ask"]                            → [Claude Code's own check / classifier] → [stop or write]
B5: [RESULT line of the owner's command]       → [doc's "Then" column]                 → [contents of the asking list]
```

| Source | Mutability | Trust |
|---|---|---|
| S1: tool path or command text | request-time | UNTRUSTED for file writes |
| S2: `permission_mode` | request-time, set by Claude Code | Trusted as a label. Not proof that an ask holds |
| S3: asking list | code constant | Trusted only as far as each mode was measured |
| S4: owner command's `RESULT` | one run | Trusted for the mode it ran in, not for others |

The proposal swaps an ask for a deny when S2 is off the list and S1 is below `.claude/`. It assumes two things: that "`.claude` not followed by `worktrees`" matches the area where asks are lost, and that a result for `auto` speaks only about `auto`. Neither holds.

## Findings

#### 1. The `worktrees` exemption leaves asks that are still lost, including on a checkout's `.git`

**Severity:** Medium
**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:85`, `:175`, `:190`, `:224`, `:238`; `hooks/guard-trusted-writes.py:529-541`
**Boundary:** B1, B4
**Move:** #11 (bypasses), #5 (invert the model)
**Confidence:** High (executed)
**Legibility-target:** the author of the build brief, who will copy criterion 1 and the "families it leaves" list.

**Evidence, quoted:**
- Criterion 1 (line 224) refuses only when the path "has a `.claude` folder (any case) that is not followed by `worktrees`".
- Line 190: "a second `.claude` further down counts again". No other protected folder counts again.
- Line 175 says option 2 "Passes below `.claude/`".
- Line 238 describes the leftover only as "Policy-named files in the other folders Claude Code protects (`.git/`, `.vscode/`, `.husky/`)".
- The guard treats a worktree's root `.git` as soft on purpose. Lines 531-533: "`.git` redirects git's hooks".

**What goes wrong.** Claude Code protects `.git`, `.husky`, `.vscode` and `.mcp.json` inside `.claude/worktrees/<name>/` too. The guard asks there, and in `bypassPermissions` the ask is lost. I ran `guard-variant2.py` in `bypassPermissions`:

| Target | Guard | Result |
|---|---|---|
| `.claude/worktrees/w3/.git` in a **real** linked worktree (`git worktree add` succeeded), Write | ask | **LANDED** |
| `.claude/worktrees/w/.husky/pre-commit` (plain folder), Write and Edit | ask | **LANDED** |
| `.claude/worktrees/w/.vscode/tasks.json` (plain folder), Write and Edit | ask | **LANDED** |
| `.claude/worktrees/w/.mcp.json` (plain folder), Write and Edit | ask | **LANDED** |

- With no hook, in `acceptEdits`, the three plain-folder paths and a plain-folder `.git` file were all stopped by `safetyCheck`. So these are Claude Code's protected paths.
- An injected session that rewrites a worktree's `.git` points the next `git` command there at a git directory, config and hooks of its choosing, which means code execution.
- These are neither "policy-named" files nor outside `.claude/`. The brief would therefore ship this gap without naming it, and criterion 6's header would be wrong.
- `.mcp.json` shows that the protected set also includes single files, which the document does not say.

**Recommendation:** After `worktrees`, count `.git`, `.vscode`, `.husky` and `.mcp.json` again, as `.claude` already is. Add a real worktree's `.git` to criterion 7's tests and criterion 8's live check. If it is left open instead, say so in line 175, in the leftover list and in the header.

#### 2. `LOST BELOW .claude/` takes `auto` off the list but leaves `plan`, which uses the same check

**Severity:** Medium
**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:160`, `:184`, `:222`
**Boundary:** B5, B3
**Move:** #5, #3 (the unhappy outcome)
**Confidence:** High that the check is shared (records). Medium that `plan` would lose the ask, since no approval has been seen there.
**Legibility-target:** the owner reading the `RESULT` table, and whoever makes the "one-word change".

**Evidence, quoted:**
- Line 160: "Take `auto` off the asking list: refuse there too".
- Line 222: "a result of `LOST BELOW .claude/` takes it off with a one-word change".
- Line 184 justifies both modes together: "`plan` and `auto` are on the asking list although they were seen only without a classifier".
- In `m8.jsonl`, mode `plan`, a skill Write is stopped with the auto-mode text: "Auto mode is unavailable: its safety check does not run for this session, so Write was not run".

**What goes wrong.** The owner runs the command and gets `LOST BELOW .claude/`, meaning a classifier approval overrides the hook's ask. The table's action removes `auto` only. `plan` sends the same writes to the same classifier, so an approval there would presumably drop the ask in the same way. The guard would go on answering "ask" in a mode whose supporting evidence had just been refuted. That is H2's "present-but-inert" gate, reached by following the document's own instructions.

**Recommendation:** Make the action "take `auto` **and `plan`** off the list" in lines 160 and 222, and in the header text of criterion 6. State that `HELD` says nothing measured about `plan`.

#### 3. A Bash write through a link does get an ask, and it is lost; the document says it gets no answer

**Severity:** Medium
**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:191`, `:225`, `:237`; `hooks/guard-trusted-writes.py:760-762`
**Boundary:** B2, B4
**Move:** #11
**Confidence:** High (executed)
**Legibility-target:** the pre-mortem author, who takes the bypass families from this list.

**Evidence, quoted:**
- Line 237, families left: "A shell write to a memory file or through a link, which gets no answer today."
- Criterion 2 covers only a command that "names `.claude/` not followed by `worktrees/`".

**What goes wrong.** `SOFT_FRAG` matches a bare `AGENTS.md`, `CLAUDE.local.md` or `.mdc` name anywhere. With `lnk` linked to `.claude/skills`, the command `echo ' ' >> lnk/s/AGENTS.md` under the variant in `bypassPermissions` got **hook=ask** and **LANDED**. This is the defect the proposal exists to remove (asked, then written). It is recorded as a silent gap in detection rather than a lost ask, so no test or header line would cover it.

For contrast, `cd .claude && echo ' ' >> AGENTS.md` also has no `.claude/` in its text and also got "ask", but there the prompt appeared and held. The failing shape is therefore the link, not every command that lacks the slash.

**Recommendation:** Split line 237 into two entries: memory files (no answer), and a policy name reached through a link (asked, then written). To close the second, refuse every soft main-thread Bash command in a mode off the list. That drops the `.claude/` text test, at the cost of some root-file prompts that work today. Otherwise name it in the header.

#### 4. The refusal text sends the owner to a session with no gate

**Severity:** Low
**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:227`, `:239`
**Boundary:** B1
**Move:** #2 (assumed sanitization)
**Confidence:** Medium
**Legibility-target:** the owner reading a refusal or an agent's report.

**Evidence, quoted:**
- Criterion 4 offers "a session without a web fetch, another mode, or by hand", and has the model "name the change in its report".
- Line 239 lists "A session that fetched nothing" as a family left open.

**What goes wrong.** The change was drafted by a session that read web text. If the owner passes that report to a fresh `bypassPermissions` session, that session has no mark. The guard gives no answer, and the possibly injected text lands with no review. The first remedy listed is therefore the one that removes the check. It needs an owner action, hence Low.

**Recommendation:** List "another mode, where you will be asked" and "by hand" first. Drop the fresh-session route, or add "after reading the change yourself".

#### 5. `auto` stays trusted while unproven, and nothing forces the question to close

**Severity:** Low
**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:110`, `:182`, `:222`, `:297`
**Boundary:** B3, B4
**Move:** #5
**Confidence:** Medium
**Legibility-target:** the dev cycle that turns this into a brief.

**Evidence, quoted:**
- Line 182: "a mode the guard does not know is refused and not trusted".
- Line 110, on `auto`: "probably holds … unproven", with "`bypassPermissions` logs the same line and writes" counted against it.
- Line 222: the build "need not wait for the owner's command".

**What goes wrong.** Every session with a mode on record runs in `auto`. If the ask is lost there, the unit ships, the item reads as closed, and the one mode in use is unchanged. The document discloses the doubt, and the classifier still looks at the write, so this is a sequencing risk and not a shown hole.

**Recommendation:** Keep the plan, but have the brief file the owner's command as its own open entry, whose closing condition is a `HELD` or `LOST` line. `NOTHING LEARNED` must leave it open.

## Untested bypass candidates

- **A subagent whose own mode is `bypassPermissions` under an `auto` parent.** If the hook receives the parent's mode, the guard asks and the ask may be lost. The document lists it at line 241, but criterion 8 asks only for "a subagent's Write". The harness has no subagent call. Add a differing mode to the live check.
- **A mid-session switch into `bypassPermissions`** (document line 240). Not tried by me.
- **A real classifier approval in `auto` or `plan`.** It needs a login.

## Endorsement Claims

- **Claim:** In `bypassPermissions`, the variant denied Write and Edit to `.claude/AGENTS.md` and `.claude/skills/s/AGENTS.md`, where the present guard's ask was followed by a write.
  **Location:** `guard-variant2.py`, `_below_claude`
  **Evidence:** executed
  **Verified:** both guards run on the same targets.
  **Not verified:** the same calls from a subagent.
  **route: code-fact-check**
- **Claim:** The `worktrees` exemption did not lose the ask for instruction files. `.claude/worktrees/CLAUDE.md`, `.claude/Worktrees/w/CLAUDE.md` and `.claude/worktrees/skills/s/SKILL.md` still prompted for Write and Edit in `bypassPermissions`.
  **Location:** document line 190
  **Evidence:** executed
  **Verified:** three paths, Write and Edit.
  **Not verified:** a shell write to `.claude/worktrees/skills/s/SKILL.md`, which gets no answer from the guard and landed.
- **Claim:** A second user hook that denies Write did not make the owner's command print `HELD`. It printed `NOTHING LEARNED` in `auto`, `default` and `bypassPermissions`.
  **Location:** `hostcheck.sh`; document lines 116-153
  **Evidence:** executed (fake API)
  **Verified:** the denied calls gave no `permission_denied` record, so `refused by` was `None`.
  **Not verified:** which reason type Claude Code records after a real classifier approval. If it is not `hook`, a held ask prints `NOTHING LEARNED`, which errs on the safe side.
- **Claim:** With the config folder named `cc` instead of `.claude`, the ask on installed skills and agents still prompted for Write and Edit in `bypassPermissions`, so the `.claude` name test did not miss them.
  **Location:** document line 224
  **Evidence:** executed
  **Verified:** one skill and one agent.
  **Not verified:** the Bash form, which got no answer and landed, and memory files there, which got no answer for any tool.

## Primitive sweep

Primitive: write to a protected path whose ask is lost in `bypassPermissions` (variant guard)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| Write/Edit below `.claude/`, not in `worktrees/` | S1 | deny | cleared for the paths run |
| Write/Edit to `.claude/worktrees/<n>/{.git,.husky,.vscode,.mcp.json}` | S1 | ask, lost | Finding 1 |
| Write/Edit to instruction files in `.claude/worktrees/` | S1 | ask, held | cleared for the paths run |
| Bash naming `.claude/` | S1 | deny | not re-run; author's `direct.py` covers it |
| Bash through a link, policy name in the text | S1 | ask, lost | Finding 3 |
| Bash writes the guard does not recognise | S1 | none | already named, line 236 |
| `hostcheck.sh`: `rm -r -- "$T"` | fixed `mktemp` path | `cd` or exit first | cleared: the removal target is quoted and made by the script |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | `worktrees` exemption leaves lost asks, including `.git` | Medium | B1, B4 | doc:224, 175, 238 | High |
| 2 | `LOST` result removes `auto` but not `plan` | Medium | B5, B3 | doc:160, 222 | High / Medium |
| 3 | Bash through a link is asked and lost, listed as "no answer" | Medium | B2, B4 | doc:237, 225 | High |
| 4 | Refusal text points to an unguarded session | Low | B1 | doc:227 | Medium |
| 5 | `auto` trusted while unproven, no forcing step | Low | B3, B4 | doc:222, 297 | Medium |

## Overall Assessment

The direction is sound: a hook's deny held wherever I saw it given, and listing the modes that ask fails closed for unknown ones. The weak part is the path test. It copies one of Claude Code's protected names instead of the set, so the build would still ship asks that do nothing. All five findings can be fixed in the text of sections 3, 4 and 6; none needs a different option. Finding 1 matters most, because a worktree's `.git` leads to code execution and the guard already singles it out. I make no all-clear: beyond these findings, endorsement claims cover only the paths run.

## Goal-Alignment Note

- **Request understood as:** find design-level security mistakes in the proposal before it becomes a build brief, looking hardest at sections 3, 4 and 6 against the guard.
- **Answered:** five findings, each with the flaw, a concrete failure, quoted evidence and a severity. Findings 1 and 3 were reproduced on 2.1.358. Finding 2 rests on the author's own `plan` record.
- **Out of scope, not reviewed:** transcript counts, the #39344 wording table, and the statement that `hooks/` is off the self-merge floor.
- **Still open:** what a real classifier approval does, and subagents with their own mode. Neither can be settled with this harness.
