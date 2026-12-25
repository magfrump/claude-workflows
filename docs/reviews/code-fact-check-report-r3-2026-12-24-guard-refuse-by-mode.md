Commit: 2299e1f5

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-refuse-by-mode (claude-workflows)
**Scope:** branch feat/guard-refuse-by-mode against main (merge base 50039a02), without docs/reviews/; plus live text elsewhere that the change could make wrong
**Checked:** 2026-12-24
**Total claims checked:** 23
**Summary:** 14 verified, 8 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No Incorrect or Stale claim. The guard's behaviour matches its header, texts, tests and guides. The eight Mostly Accurate items are wording. The three most worth fixing are Claims 8, 13 and 16.

**Execution provenance.** Everything ran on 2026-12-24 (times -08:00). Raw output is in `S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/fc-p2/tmp.hyx09fZapF`; nothing was written to the worktree.

| Id | Command | cwd | Exit | Time | Output |
|---|---|---|---|---|---|
| E1 | `timeout 118 python3 S/cmp.py` (old and new guard on my own payloads) | worktree | 0 | 20:16:18 | `S/cmp.out` |
| E2 | `bash S/trees.sh` (the bare-host guide's example, with HOME and the mark folder moved to `S`) | `S` | 0 | 20:18:13 | `S/guide.out` |
| E3 | `timeout 100 bats test/hooks/guard-ask-modes.bats` on a copy holding guard-old.py | `S/old` | 1 | 20:18:13 | `S/old.out` |
| E4 | `timeout 570 bats --jobs 3` on the four older guard/taint files, on a copy with `ASK_MODES` cut to `default`, `acceptEdits`, `dontAsk` | `S/noauto` | 0 | done by 20:20:18 | `S/noauto.out` |
| E5 | `timeout 110 bats test/hooks/guard-ask-modes.bats` | worktree | not captured (piped); 11 of 11 `ok` | 20:15:44 | terminal only, not saved |

`guard-old.py` is byte-identical to `main:hooks/guard-trusted-writes.py` (`cmp`).

**Hallucination log:** no claim matches a logged pattern, and there is nothing to add.

**Independence note.** I did not open any code-fact-check report. Two greps showed me lines of the earlier pass's rubric, override log and tech-debt review. One said the 378 in Claim 22 had already been accepted as immutable. My own count of 390 was made separately.

---

## Claim 1: "It did not on 2.1.347, 2.1.348, 2.1.354 and 2.1.358 (headless). This hook still never asks on a HARD path"

**Location:** `hooks/guard-trusted-writes.py:16-19` (also `:629`, `:907`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four versions against the repo's own records and the two code paths that decide a hard file; does not establish the interactive screen, or the result by a new probe.

The records agree: "Obsolete in a headless run" (`docs/working/research-2026-12-15-permission-premises-retest.md:15`), rows R1, R7 and R14 of the 2.1.348 re-run, R1 and R14 of the 2.1.354 re-run, and section 5 of the study for 2.1.358. In `main`, `if tier == "hard":` leads to `defer()` for the file tools and to `emit("deny", …)` for Bash.

**Evidence:** `hooks/guard-trusted-writes.py:16-19`, `docs/working/research-2026-12-15-permission-premises-retest.md:15`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:49-62`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:57-70`

---

## Claim 2: "Wherever this file says a SOFT write asks, that holds in the modes ASK_MODES names; in any other mode, or when the input names none, the same write is denied"

**Location:** `hooks/guard-trusted-writes.py:162-164` (also `:63-64`, `:328-330`, `soft_gate` docstring)
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Write, Edit, MultiEdit and Bash, marked session, from the main thread, and the Bash case from a subagent; does not establish writes the guard never calls soft.

`can_ask = mode in ASK_MODES` followed by `if not can_ask or (bash and subagent):` leads to `emit("deny", …)` (excerpt from `soft_gate`, which continues to its two asks — read). In E1, every "ask" of the old guard in a marked `bypassPermissions` session became "deny". No other decision changed, and an unmarked session or an empty session id changed nothing.

**Evidence:** `hooks/guard-trusted-writes.py:331`, `:361-400`, `S/cmp.out`

---

## Claim 3: the header's measured table by mode, and "A hook's "deny" held in all six modes"

**Location:** `hooks/guard-trusted-writes.py:164-178`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the study's sections 2 and 3 and with `live-check.txt`; does not establish the measurements themselves, which I did not repeat.

Each row matches the study. That includes the exception for an instruction file in `.claude/worktrees/`, "NOT PROVEN" for `auto` and `plan`, and `manual` arriving as `default` (last block of `live-check.txt`).

**Evidence:** `docs/working/research-2026-12-24-guard-ask-by-mode.md` sections 2-3, `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`

---

## Claim 4: "take both names off ASK_MODES; no other code has to change" / "the four older test files still pass"

**Location:** `hooks/guard-trusted-writes.py:176-177`, `docs/working/research-2026-12-24-guard-refuse-by-mode.md:93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard's code and guard-trusted-writes, guard-subagent-deny, guard-scratch-pass and web-taint-mark; does not establish the new test file, which the doc says must have its lists edited.

E4: 179 of 179 pass with the two names removed. The research doc's list of texts to change by hand matches what my search of live text found.

**Evidence:** `S/noauto.out`, `hooks/guard-trusted-writes.py:331`

---

## Claim 5: "If the session is in one of those two already, the guard's list of modes (ASK_MODES) needs fixing, outside Claude."

**Location:** `hooks/guard-trusted-writes.py:337-338` (`NO_ASK_END`); same idea at `docs/working/research-2026-12-24-guard-refuse-by-mode.md:89`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers both causes that lead to this text; does not establish that either has happened in a real release.

This is right when a mode was renamed. The same sentence is also printed when the call names no mode: E1 shows "With no permission mode named in this call, …" ending in it. In that case the list has no missing name, and what is wrong is that the guard reads `data.get("permission_mode")` and gets nothing. The research doc has the same slip: "renamed a mode, or stopped sending it: … `ASK_MODES` needs the new name", but there is no new name in the second case. Precise version: "the guard no longer recognises the mode (`ASK_MODES`, or how it reads `permission_mode`) and needs fixing".

**Evidence:** `hooks/guard-trusted-writes.py:334-338`, `:376-389`, `S/cmp.out`

---

## Claim 6: the refusal texts, for each reader

**Location:** `hooks/guard-trusted-writes.py:334-389`, `:869-892`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the texts as printed for the main thread and a subagent, a file tool and Bash, marked, unreadable mark and no mode, and the hard Bash text off the list; does not establish the last sentence of `NO_ASK_END`, which is Claim 5.

I printed eight refusals and read each one.
- Off the list, neither Bash reader is told to use Edit or Write or that "the main thread would be asked", and the Write "can be refused too".
- In a listed mode the subagent's text is the old one to the byte.
- With an unreadable mark, both forms name the error.
- The hard Bash text's condition ("only if this session fetched no web content: if it did, or that tool refuses, leave the file") is true for clean, marked and unreadable sessions.

**Evidence:** `S/cmp.out`, `hooks/guard-trusted-writes.py:344-389`

---

## Claim 7: "SOFT stops a write only in a tainted session, so over-matching costs at most an extra ask (a deny in a mode off ASK_MODES)"

**Location:** `hooks/guard-trusted-writes.py:656-657`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers when a soft classification stops a write; does not establish whether case-folding itself is right.

Two cases are missing. A soft write is also stopped when the mark cannot be read: `if not (err or tainted): return`. A subagent's soft Bash command is denied in listed modes too, although this comment sits in the file-tool classifier, so that one is marginal. Precise version: "only in a tainted session, or one whose mark cannot be read". The old wording had the same gap.

**Evidence:** `hooks/guard-trusted-writes.py:656-657`, `:361-367`, `S/cmp.out`

---

## Claim 8: "Edit or Write on an instruction file, or on a skill, memory, command, agent or project settings file; Bash on the same files, except settings, which Bash is refused in every mode"

**Location:** `guides/sandbox-tool-map.md:45`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which files are refused in `bypassPermissions` in a marked session; does not establish the row's advice column beyond agreement with the refusal text.

"Bash on the same files" is too wide, and one file kind is missing. E1 shows:
- **Memory files Claude Code really uses:** Write to `~/.claude/projects/p/memory/MEMORY.md` is denied, but `echo x > ~/.claude/projects/p/memory/MEMORY.md` gets no answer. Only the folder name `.claude/memories` is matched for Bash (`SOFT_FRAG`).
- **A repository's `skills/`:** Write is denied; `echo x > skills/s/SKILL.md` gets no answer, and neither does an absolute path.
- **Project hooks:** Write to a project's `.claude/hooks/h.sh` goes from ask to deny, but the row names only "project settings file". Bash there is refused in every mode, like settings.

Precise version: say "Bash that names an instruction file or an installed skill, memory, command or agent file (below `.claude/`)", as the row above does, and "project settings or hook file".

**Evidence:** `guides/sandbox-tool-map.md:44-45`, `hooks/guard-trusted-writes.py` (`SOFT_FRAG`, `HARD_FRAG`), `S/cmp.out`

---

## Claim 9: bare-host guide: the example asks, "Without `permission_mode`, or with `bypassPermissions` there, the same call gives "deny"", and after clearing the mark "the guard says nothing"

**Location:** `guides/bare-host-hook-wiring.md:171-184`, gaps bullet `:209-213`, version text `:94-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the documented commands with HOME and the mark folder redirected; does not establish a real bare-host install.

E2 printed ask, deny, deny, then nothing after the mark was removed, each with exit 0. The new gaps bullet and "2.1.347 to 2.1.358" agree with the code and the records (Claims 1 and 2).

**Evidence:** `S/guide.out`, `guides/bare-host-hook-wiring.md:171-213`

---

## Claim 10: README line and cc-isolated guide on the new refusal

**Location:** `README.md:160`, `guides/cc-isolated-usage.md:207-211`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers who is asked and who is refused, and the scratch pass; does not establish the rest of either section.

E1 and `guard-ask-modes.bats` cases 2, 3 and 6 show both the main thread and subagents refused, and own-scratch files passed, in every mode tried.

**Evidence:** `S/cmp.out`, `test/hooks/guard-ask-modes.bats`

---

## Claim 11: the pre-mortem's closed families 1 to 5, open families 7 and 9 to 14, and the failure stories

**Location:** `docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md:9-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the families I could feed to the guard, read under the stated limit "every write the guard sees and calls soft"; does not establish families 13 and 14, which are stated as untried. Family 6 is Claim 12 and family 8 is Claim 13.

The link, a non-text mode, an unknown mode and the subagent case are refused (E1, E5). `ln -s` and `.husky/` writes get no answer, as the open list says. Story 3's "the subagent sends `auto`" is in part C of `live-check.txt`.

**Evidence:** `S/cmp.out`, `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`

---

## Claim 12: "Mode switched from `bypassPermissions` to `acceptEdits`, and back the other way | the guard asked after the first switch and refused after the second" / "the subagent's next call carried the new mode" / "A mode switched part-way is followed"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:54-55`, `docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md:18`, commit 1320fe61
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the saved output shows about switches; does not establish that the live run lacked an earlier call, only that the saved record shows none.

The conclusion fits the record and the code, which reads the mode afresh on each call. Two details go further than the record:
- These are two separate sessions with one switch each (`== new, bypass -> acceptEdits` and `== new, acceptEdits -> bypass`), not one session with a "first" and "second" switch.
- In both, `HOOKSAW` lists only the new mode. The two "parent switched … while it runs" blocks likewise show subagent calls only under the new mode. So the saved output does not show a call before the switch, which "part-way" and "next call" imply.

Precise version: "two sessions, one switched each way: calls after the switch carried the new mode". If earlier calls were made and filtered out, one line in `live-check.txt` saying so would settle it.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/live-check.txt` (parts B and C)

---

## Claim 13: "A shell write that gets no answer: to a repository's `skills/` by a relative path, to a memory file, to a checkout's `.git`, `.husky/` or `.mcp.json`"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the listed shell writes in a marked session; does not establish other spellings.

"To a memory file" is true for one place only. `~/.claude/projects/p/memory/MEMORY.md` gets no answer. `.claude/memories/m.md` does get one: ask in the old guard, deny now in `bypassPermissions`. As written, this row also contradicts the tool map (Claim 8), which says Bash on a memory file is refused. Also, `skills/` is missed by an absolute path as well as by a relative one. Precise version: "to a project's memory file (`.claude/projects/*/memory/`)".

**Evidence:** `S/cmp.out`, `hooks/guard-trusted-writes.py` (`SOFT_FRAG`)

---

## Claim 14: "76,189 recorded calls went through the old and the new guard in each of the five: 380,945 answers, all the same to the byte, reasons included", and the replay table

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:11`, `:36-41`; commits 1320fe61 and 2299e1f5
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the arithmetic, the match with `replay-counts.txt`, and byte equality on my own inputs; does not establish that the saved replay compared reasons (the file holds decision counts only), nor that off-list refusal texts are unchanged ("the rest the same" is true of the decision, not the wording).

71,053 + 5,136 = 76,189, and five times that is 380,945, which is also the sum of the `same:` rows. The per-row figures (24, 820, 70,209; 162, 4,974) follow from the counts. In E1, 1,840 payloads gave identical exit code, output and error output from both guards: five modes, four session kinds (marked, clean, unreadable mark, no id), with and without `agent_id`, 46 targets. They split into 400 ask, 220 deny and 1,220 no answer.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/replay-counts.txt`, `S/cmp.out`

---

## Claim 15: the live-check table, "In real Claude Code 2.1.358 the lost writes are gone", and "made with the guard as it is after review pass 1"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:12-13`, `:34`, `:43-57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the table against the saved output and the file's hash; does not establish the runs themselves, and leaves the two switch rows to Claim 12.

The hash in all three parts, `d4f78fbb79d76f79`, is that of `hooks/guard-trusted-writes.py` at HEAD. Every other row of the table matches, including the disclosed gap (`repo-skill:Bash LANDED hook=none`).

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`, `hooks/guard-trusted-writes.py`

---

## Claim 16: "four guard test files now carry their own copy of the same helpers, and one new input field cost edits in all four"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:95`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which files hold the helpers and which were edited for `permission_mode`; does not establish whether a shared helper is worth it.

These are two different sets of four. The helper copies are in guard-ask-modes, guard-subagent-deny, guard-scratch-pass and guard-trusted-writes. The payload edits are in guard-subagent-deny, guard-scratch-pass, guard-trusted-writes and web-taint-mark; guard-ask-modes is new, so it needed no edit (paraphrased — no quote available because the claim is about which files the diff touches). Precise version: "…cost edits in the three older ones and in `web-taint-mark.bats`". This matters to whoever scopes the helper, since `web-taint-mark.bats` would be missed.

**Evidence:** `test/hooks/web-taint-mark.bats:51-53`, `:177`, `test/hooks/guard-ask-modes.bats:49-75`, `test/hooks/guard-subagent-deny.bats:35-51`, `test/hooks/guard-scratch-pass.bats:48-70`, `test/hooks/guard-trusted-writes.bats:59-81`

---

## Claim 17: "Eight of its eleven cases fail on the old guard. The three that pass there cover … the five modes, calls that get no answer, and the hard rules"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all eleven cases on both guards; does not establish that each failing case fails at its first new assertion.

On the new guard 11 of 11 pass (E5). On the old guard cases 1, 6 and 7 pass, and 2 to 5 and 8 to 11 fail (E3).

**Evidence:** `S/old.out`, `test/hooks/guard-ask-modes.bats`

---

## Claim 18: the research doc's remaining statements (one place that asks, invariants, "Any value of the mode that is not one of the five names, of any type, is refused and never raises", what follows by hand, the `wiring.json` note, the Q-535 warning)

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:18-32`, `:63-93`, `:97`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these statements against the code, `hooks/wiring.json:41-42`, `docs/working/watching.md:501-509` and the FP rows; does not establish the after-release check, and leaves `:89` to Claim 5.

`emit("ask", …)` occurs only in `soft_gate`. Tests cover null, a number, a list and an object as the mode. Watch Q-535 does say the guard "asks" for the same name elsewhere, so the warning that a payload without a mode now gets "deny" is correct and needed.

**Evidence:** `hooks/guard-trusted-writes.py:361-400`, `hooks/wiring.json:41-42`, `docs/working/watching.md:508`

---

## Claim 19: the plan's description of the change and its test table

**Location:** `docs/working/plan-2026-12-24-guard-refuse-by-mode.md:9-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the approach line and each test row against the test file; does not establish the context-cost figures, which are estimates.

`soft_gate(sid, mode, …)` denies off `ASK_MODES`, and each row of the test table has a passing case.

**Evidence:** `hooks/guard-trusted-writes.py:361-389`, `test/hooks/guard-ask-modes.bats`

---

## Claim 20: comments and titles in `guard-ask-modes.bats`

**Location:** `test/hooks/guard-ask-modes.bats:1-210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the header, setup comments and titles; does not establish coverage beyond the cases listed.

The scratch number and session id are those of `guard-scratch-pass.bats:19-20`. The 300-character id does give "File name too long". "Every payload that should be asked about names the mode `default`" holds: the older files' payloads with no mode expect a deny or no answer.

**Evidence:** `test/hooks/guard-ask-modes.bats`, `test/hooks/guard-scratch-pass.bats:19-20`, `test/hooks/guard-trusted-writes.bats:465`, `:1165`

---

## Claim 21: corrected comments in the older test files

**Location:** `test/hooks/guard-trusted-writes.bats:11-18`, `:1385`; `test/hooks/guard-subagent-deny.bats:8-9`; `test/link-claude-home-wiring.bats:281-284`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the wording against the guard and the study's section 5; does not establish that no dated record still states the old premise (some do, by design).

All eight rows that section 5 marks for correction carry the proposed meaning. A search for `39344` found no uncorrected statement of the old premise in guides, hooks or tests.

**Evidence:** `hooks/guard-trusted-writes.py:16-19`, `docs/working/research-2026-12-24-guard-ask-by-mode.md` section 5

---

## Claim 22: "Size: 378 code lines against main"

**Location:** commit 1320fe61 (message body)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count at 1320fe61 with `docs/` left out; does not establish the count the author ran.

`git diff --numstat main...1320fe61 -- . ':!docs'` gives 331 added and 59 removed, 390 in all (paraphrased — no quote available because it is a sum over eleven rows). It is still under the 400 limit. A commit message cannot be corrected without rewriting history, so no action is needed. For information, the same count at HEAD, with `runs/` also left out, is 409.

**Evidence:** `git diff --numstat main...1320fe61`, `workflows/pr-prep.md:86-96`

---

## Claim 23: "660 own payloads" gave the same answers in the five modes

**Location:** commit 2299e1f5 (message body)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count only; does not cast doubt on the equality, which Claim 14 confirms on 1,840 other payloads.

No saved output in `runs/guard-refuse-by-mode-2026-12-24/` holds this run (paraphrased — no quote available because the claim concerns an absent record). Its script or output would settle it. The commits' other statements are covered by Claims 2, 12, 14, 15 and 22.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (`hooks/guard-trusted-writes.py:337`, research doc `:89`): when no mode was sent, `ASK_MODES` is not what needs fixing. Editing the guard changes its hash and needs a new `Live-verified:` trailer.
- **Claim 7** (`hooks/guard-trusted-writes.py:656`): add "or one whose mark cannot be read". Same note on the guard's hash.
- **Claim 8** (`guides/sandbox-tool-map.md:45`): "Bash on the same files" is too wide (`projects/*/memory/`, a repository's `skills/`), and project hook files are not named.
- **Claim 12** (research doc `:54-55`, pre-mortem `:18`): two sessions with one switch each; the saved output shows no call before a switch.
- **Claim 13** (pre-mortem `:25`): only `projects/*/memory/` files get no answer; `.claude/memories/` does get one.
- **Claim 16** (research doc `:95`): the edits were in three older guard test files plus `web-taint-mark.bats`, not in the four that hold the helpers.
- **Claim 22** (commit 1320fe61): 390, not 378. Immutable.

That is seven entries for eight locations in the tally's eight; see the correction below.

### Unverifiable
- **Claim 23** (commit 2299e1f5): needs the saved output of the 660-payload run.

**Correction to the header tally.** By the sections above the count is 15 verified, 7 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable (23 in all). Use these figures, not the header's 14 and 8.

## Goal-Alignment Note

- **Success criterion:** a markdown report structured per the code-fact-check skill, returned in full in the final message.
- **Answered:** the guard's header, comments and refusal texts for each reader; byte equality in the five listed modes; the tests' comments and which cases fail on the old guard; the guides and README, with the bare-host example run; the numbers in the research doc, plan and pre-mortem; the commit messages; other live text. I found no live text outside the diff that the change leaves wrong, apart from watch Q-535, which the brief puts out of scope and the research doc already flags.
- **Out of scope:** real Claude Code was not run again, so the live results rest on the saved output. The full test suite was not run. What happens in `auto` stays with Q-538.
- **Escalate:** nothing blocks the landing on factual grounds. Claims 8, 12, 13 and 16 are docs-only fixes. Claims 5 and 7 touch the enforcement file, so the author should weigh a small wording gain against repeating the live check.
