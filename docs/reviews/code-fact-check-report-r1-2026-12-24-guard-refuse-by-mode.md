Commit: 2299e1f5

# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-24-guard-refuse-by-mode`)
**Scope:** `git diff main...HEAD` on `feat/guard-refuse-by-mode`, its three commit messages, and live repo text the change could make wrong
**Checked:** 2026-12-24
**Total claims checked:** 24
**Summary:** 18 verified, 3 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

Executed evidence is in `S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/fc-p2/tmp.gKArRZ1A5J`. All runs had cwd `S` and exit code 0:

| Run | Command | Output | Started (-08:00) |
|---|---|---|---|
| R1: old and new guard on my own payloads, plus every refusal text printed | `timeout 110 python3 cmp.py` | `S/cmp.out` | 20:07:01 |
| R2: new test file on the new guard, the old guard, and a guard with `auto` and `plan` off the list | `timeout 115 bash bats.sh` | `S/bats.out` | 20:08:34 |
| R3: the bare-host guide's blocks, with a temp home and a temp mark folder in place of `/tmp/cc-web-taint` | `timeout 30 bash guide.sh` | `S/guide.out` | 20:10:20 |
| R4: the four older test files, with `auto` and `plan` off the list | `bats --jobs 4 noauto/test/hooks/<file>.bats`, once per file | `S/older.out` | 20:10:40 |

`guard-old.py` is identical to `main:hooks/guard-trusted-writes.py` (checked with `diff`).

---

## Claim 1: README: "so is every such write in `bypassPermissions` or a permission mode the guard does not know or is not told"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers soft writes the guard recognises. Does not establish anything for shell writes it does not see.

`can_ask = mode in ASK_MODES` and `if not can_ask or (bash and subagent):` lead to `emit("deny", ...)` (`hooks/guard-trusted-writes.py:368-391`; the function continues to :400, read).

**Evidence:** `hooks/guard-trusted-writes.py:359-400`, `S/cmp.out`, `S/bats.out`

## Claim 2: Pre-mortem: families closed and left open; the failure stories

**Location:** `docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md:13-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers families 1, 2, 4 to 6, 8 (skill and memory rows) and 12 by run or saved record, and the rest against the study's section 6. Does not establish family 14 or later releases, which the text itself calls open.

- Family 8 holds. In R1, `echo x > skills/s/SKILL.md` and `echo x > .claude/projects/p/memory/m.md` both got `none -> none`.
- "The fix is one line" (family 12) holds: see Claim 11.

**Evidence:** `S/cmp.out`, `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`, `docs/working/research-2026-12-24-guard-ask-by-mode.md:231-240`

## Claim 3: Plan: approach, steps and test table

**Location:** `docs/working/plan-2026-12-24-guard-refuse-by-mode.md:9-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the described behavior and that each table row has a test. Does not establish the context-cost figures.

All 11 cases pass on the shipped guard (R2). The brief's first line is still `Status: open`, which agrees with "step 6 is the review record and the brief's status line".

**Evidence:** `S/bats.out`, `test/hooks/guard-ask-modes.bats:1-210`

## Claim 4a: "76,189 recorded calls ... 380,945 answers", and the replay table

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:11,36-41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the saved counts and the arithmetic. Does not establish that the replay itself was built correctly; its script is not saved.

- 71053 + 5136 = 76189, and times 5 = 380945.
- The five `same:` rows of the saved file sum to 380,945 and divide by 5 into 24, 820 and 70,209 for shell commands, and 162 and 4,974 for files.
- The `off:` rows give 143 + 19 = 162 files and 24 commands going from ask to deny.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/replay-counts.txt`

## Claim 4b: "all the same to the byte, reasons included" (recorded calls); "660 own payloads" (commit 2299e1f5)

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:11`; commit 2299e1f5
**Type:** Invariant
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only whether the saved record shows a byte comparison of the author's inputs. Claim 5 covers the property itself on my inputs.

The saved file lists decisions and `diff: none`. It says "Counts only", and does not say that reasons were compared. The 660 payloads are not saved. Verifying this needs the replay script or a re-run over the transcripts. Nothing I saw contradicts it.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/replay-counts.txt`, `S/cmp.out`

## Claim 5: "In the five modes nothing changed" / "every answer in the five modes stay as they were"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:11`; commit 1320fe61
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exit code, stdout and stderr on 1,496 payloads: 12 paths, 11 commands, marked, clean, unreadable and no session id, main and subagent. Does not establish every possible path; the unchanged `classify_path` and `bash_targets` logic covers that by reading.

R1 printed `five modes: 1496 payloads; differing: 0 []`. The set held asks, denies and no-answers, for all four tools.

**Evidence:** `S/cmp.out`, `hooks/guard-trusted-writes.py:359-400`, `hooks/guard-trusted-writes.py:832-947`

## Claim 6: Live check table, "made with the guard as it is after review pass 1", "with this exact file"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:12-13,20-21,34,43-57`; commit 2299e1f5
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the saved output, and that its guard hash is HEAD's. I did not re-run real Claude Code. The two mode switches are recorded as two separate sessions, one switch each, and the record shows only the mode after each switch.

`sha256sum hooks/guard-trusted-writes.py` starts `d4f78fbb79d76f79`, as in all three parts of `live-check.txt`. Every table row matches its block there, including `repo-skill:Bash LANDED hook=none` and the subagent rows under `auto` and `plan`.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`

## Claim 7: "Eight of its eleven cases fail on the old guard. The three that pass there cover ... the five modes, calls that get no answer, and the hard rules"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers pass or fail per case. Does not establish that each assertion inside a failing case fails by itself.

On the old guard, cases 1, 6 and 7 pass and cases 2, 3, 4, 5, 8, 9, 10 and 11 fail.

**Evidence:** `S/bats.out`

## Claim 8: Invariants: hard decisions ignore the mode; any value that is not one of the five is refused and never raises

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:63-65`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `0`, `true`, `[]`, a list, an object, a newline, a 60-character string and `"default "`, plus the tests' values. Does not establish a readable mode name in every case: a control-character-only mode prints as "In permission mode , a question".

Every value gave exit 0 and a deny.

**Evidence:** `S/cmp.out`, `hooks/guard-trusted-writes.py:368-391`

## Claim 9: "a Claude Code release renamed a mode, or stopped sending it: then every such write is refused, and `ASK_MODES` needs the new name"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:89`; the same remedy in `hooks/guard-trusted-writes.py:337-338`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the remedy in the "stopped sending it" and no-mode case. The refusal itself, and the remedy for a renamed mode, are right.

When the field is absent there is no new name to add. The guard reads `mode = data.get("permission_mode")` (`hooks/guard-trusted-writes.py:854`), which gives `None`, and no mode name added to `ASK_MODES` matches that.

The refusal for that case still reads "With no permission mode named in this call ... If the session is in one of those two already, the guard's list of modes (ASK_MODES) needs fixing". So in that one case the owner is pointed at the wrong thing to fix.

Precise version: a renamed mode needs its new name in the list. A field no longer sent needs a change to how the guard learns the mode. The case is hypothetical: the field was present in all six modes measured.

**Evidence:** `hooks/guard-trusted-writes.py:334-338,368-384,854`, `S/cmp.out` (the `'-'` blocks)

## Claim 10: Watch Q-535 expects "ask", which holds only if the call names a listed mode; the after-release check

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:84-86`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the watch's text and the guard's answers for a project `AGENTS.md`. Does not establish what a future image holds.

The watch says "for the same name in another folder it asks" (`docs/working/watching.md:508`). R1 gave deny under `bypassPermissions` and ask under `auto` for `AGENTS.md`. With no mode I ran `CLAUDE.md`, which takes the same soft path, and it was denied.

**Evidence:** `docs/working/watching.md:501-509`, `S/cmp.out`

## Claim 11: "take `auto` and `plan` out of `ASK_MODES`. No other code changes, and the four older test files still pass"; the follow-by-hand list

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:93`; `hooks/guard-trusted-writes.py:176-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a scratch copy with the two names removed. Does not establish which outcome Q-538 will show.

- The four older files gave 11, 24, 17 and 127 ok, with 0 failures (R4).
- The new file fails only case 1. It passes 11 of 11 once `ASKING` and `REFUSING` are changed, as the doc says (R2).
- I found no live text missing from the follow-by-hand list.

**Evidence:** `S/older.out`, `S/bats.out`

## Claim 12: "four guard test files now carry their own copy of the same helpers, and one new input field cost edits in all four"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:95`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which files hold the copies and which were edited. Does not assess the proposed helper.

These are two different sets of four:
- **Files with the copies** (the cited TD5's own list): `guard-ask-modes`, `guard-subagent-deny`, `guard-scratch-pass` and `guard-trusted-writes`.
- **Files whose payloads were edited:** the last three of those plus `web-taint-mark.bats` (lines 53 and 177). `guard-ask-modes.bats` is new, so the field cost no edit there.

Precise version: "cost edits in the three older ones and in `web-taint-mark.bats`".

**Evidence:** `docs/reviews/tech-debt-triage-review-2026-12-24-guard-refuse-by-mode.md:197-201`, `test/hooks/web-taint-mark.bats:53,177`

## Claim 13: Bare-host guide, section 4 example

**Location:** `guides/bare-host-hook-wiring.md:171-184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the marking block, the call and the clearing, run in order with a temp home and `CC_WEB_TAINT_DIR` set. Does not establish the default `/tmp/cc-web-taint` path, which I did not write to.

With `default` it answered "ask", and with no mode or `bypassPermissions` "deny". After the mark was removed it gave no output.

**Evidence:** `S/guide.out`

## Claim 14: Bare-host guide: #39344 paragraph and the new "asks only in" bullet

**Location:** `guides/bare-host-hook-wiring.md:93-99,209-213`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the cited studies. "2.1.347 to 2.1.358" stands for four tested versions (.347, .348, .354, .358), not each one between. On .358, Write and Edit were refused before the hook ran, so only Bash met a hook "ask" there.

The study: "A deny rule beat a hook's "ask" in all five modes tried, for Bash, Write and Edit" (`docs/working/research-2026-12-24-guard-ask-by-mode.md:16`).

**Evidence:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:16,191-200`, `docs/working/research-2026-12-15-permission-premises-retest.md:15`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:57`

## Claim 15: cc-isolated guide: "In `bypassPermissions` mode, or one the guard does not know or is not told, both are refused"

**Location:** `guides/cc-isolated-usage.md:204-211`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the main thread and subagents, and the scratch exception. Does not cover shell writes the guard misses.

Test cases 2, 3, 6 and 9 pass on the shipped guard, and the scratch pass sits before `soft_gate`: `if tier == "soft" and not _in_own_scratch(fp, data):` (`hooks/guard-trusted-writes.py:942`).

**Evidence:** `S/bats.out`, `hooks/guard-trusted-writes.py:897-945`

## Claim 16: Tool map, new row: "Edit or Write on an instruction file, or on a skill, memory, command, agent or project settings file; Bash on the same files, except settings, which Bash is refused in every mode"

**Location:** `guides/sandbox-tool-map.md:45`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the "Bash on the same files" clause. The Edit/Write half, the settings exception and the way forward are right; the subagent row above it (`:44`) is right too.

Bash is not refused on all the same files. In `bypassPermissions`, in a marked session (R1):

| Target | Write | Bash |
|---|---|---|
| repository `skills/s/SKILL.md` | deny | **no answer** |
| `.claude/projects/p/memory/m.md` | deny | **no answer** |

The pattern sees only `\.claude/(skills|memories|commands|agents)` and the bare instruction-file names (`hooks/guard-trusted-writes.py:810-812`). The live check shows the first case landing: `repo-skill:Bash LANDED hook=none`. The research doc and pre-mortem family 8 state this gap correctly.

The error is on the safe side for an agent that follows the row, but it tells a reader the guard stops writes it does not see. Precise version: limit the Bash part to installed or project files below `.claude/`, as the row above does, and to instruction files.

**Evidence:** `S/cmp.out`, `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`, `hooks/guard-trusted-writes.py:810-829`

## Claim 17: Guard header: #39344 text, tier notes and the "Modes" part

**Location:** `hooks/guard-trusted-writes.py:16-19,60-64,154-178`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each sentence against the study's tables and the live check. Does not establish behavior on the interactive screen, or in `auto` and `plan` after a classifier approval; the header says that is not proven.

- The mode rows match the study: lost in `bypassPermissions` below `.claude/`, `.git/`, `.vscode/` and `.husky/`; held for an instruction file in `.claude/worktrees/`; a prompt or a refusal in `dontAsk`; a hook's "deny" obeyed in all six modes.
- `manual` reaching the hook as `default` is in `live-check.txt`, part C.
- The #39344 wording is the study's own.

**Evidence:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:12-16,55-71,83-87,204`, `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`

## Claim 18: Comments on `ASK_MODES`, `NO_ASK_END`, `BASH_DENY`, `soft_gate`, `classify_path` and the hard branch

**Location:** `hooks/guard-trusted-writes.py:328-343,360-364,628-629,656-657,870-872,891-894,907-908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each comment against the code it describes. When the mark is unreadable, one more sentence follows `NO_ASK_END`, so it is the end of the shared advice, not always of the message.

The hard branch does not read the web mark: `only_clean = ("" if mode in ASK_MODES else ...` (`:873-875`; the branch continues to :887, read).

**Evidence:** `hooks/guard-trusted-writes.py:328-400,612-671,832-947`, `S/cmp.out`

## Claim 19: The refusal texts are true for each reader

**Location:** `hooks/guard-trusted-writes.py:334-391,873-887`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers file-tool and Bash texts for a marked and an unreadable session, in `bypassPermissions` and with no mode, from the main conversation (file tools) and a subagent (Bash), and the subagent text in `default`. The branch that builds the off-list Bash text does not read the caller. Excludes the closing `ASK_MODES` remedy when no mode is sent (Claim 9).

- Off the list, no text offers Edit or Write as a way to make the change. The one mention is in the hard Bash refusal, with its condition ("only if this session fetched no web content").
- No text says "main thread would be asked" off the list.
- The texts name only `default` and `acceptEdits` as ways forward.
- The unreadable case names the error and does not claim that the session fetched a page.
- An unmarked session gets no soft refusal, and the hard refusal's condition is right for it.

**Evidence:** `S/cmp.out`, `S/bats.out`

## Claim 20: `guard-ask-modes.bats`: header, comments and titles

**Location:** `test/hooks/guard-ask-modes.bats:3-26,38-39,77-78,88-89,160-161`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers titles against bodies, and "every payload that should be asked about names the mode `default`" in the three named files. Does not establish test completeness.

The payloads in `guard-trusted-writes.bats` that still carry no mode (lines 465, 548, 566, 577, 1165, 1479) are not expected to be asked about (paraphrased — no quote available because they are spread over six sites). All 127 cases of that file pass, though on the variant of Claim 11, whose handling of a missing mode is the same.

**Evidence:** `S/bats.out`, `S/older.out`, `test/hooks/guard-trusted-writes.bats:455-475,1155-1172`

## Claim 21: Changed comments in the older tests

**Location:** `test/hooks/guard-trusted-writes.bats:11-18,1385`; `test/hooks/guard-subagent-deny.bats:8-9`; `test/link-claude-home-wiring.bats:281-284`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comments' statements about the guard and #39344. I did not run `link-claude-home-wiring.bats`.

The guard defers on a covered hard path: `if tier == "hard":` ... `defer()` (`hooks/guard-trusted-writes.py:906-909`; `main` continues to :947, read). The version statements match the study.

**Evidence:** `hooks/guard-trusted-writes.py:897-947`, `docs/working/research-2026-12-24-guard-ask-by-mode.md:208-210`

## Claim 22: "Size: 378 code lines against main"

**Location:** commit 1320fe61
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count at that commit by `workflows/pr-prep.md:91`'s command. Does not bear on any behavior or on the size limit (409 at HEAD, against the ~800 this repo's records use).

The command, `git diff --numstat "$BASE"...HEAD` without `docs/`, `runs/` and the skill test output, gives **390** at 1320fe61 against `main` and against its parent (331 added, 59 removed), and 409 at HEAD. Leaving out the Markdown files gives 368, so no reading I tried gives 378.

This is a wrong number in a commit message and nothing depends on it. It can be put right in the merge message.

Provenance: cwd was the worktree, exit code 0, 2026-12-24 between 20:08 and 20:11 -08:00. The output went to my session only, so re-run the command to see it.

**Evidence:** `workflows/pr-prep.md:91`, commit 1320fe61

## Claim 23: Commit 1320fe61's `Live-verified:` and replay lines, for the guard as it was then

**Location:** commit 1320fe61
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that commit's own guard. The same statements are backed for HEAD's guard (Claims 4a, 5 and 6).

That commit's guard hashes to `0b215154266e7eba`. The saved live check names only `d4f78fbb79d76f79`, and `runs/` was first added in 2299e1f5. Verifying it would need the first run's output. It has no bearing on what merges.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`

## Claims checked across the repo for new staleness

I searched live text outside `docs/reviews/`, `docs/decisions/`, `archive/` and dated working documents for the guard, #39344 and the web mark. The change makes none of it wrong:
- `hooks/web-taint-mark.py:85-86` already says "will ask for review or be refused".
- `hooks/wiring.json:39-43` is right for the versions it names, as the research doc says.
- `docs/roadmap.md:346-351` still opens with "per #39344 an `ask` overrides a matching deny", but a dated note below corrects it. It was so before this branch, and the brief puts the file out of scope.

## Claims Requiring Attention

### Incorrect
- **Claim 22** (commit 1320fe61): says 378 code lines; the repo's own count gives 390 there and 409 at HEAD. Harmless; state the right number in the merge message.

### Stale
- None.

### Mostly Accurate
- **Claim 16** (`guides/sandbox-tool-map.md:45`): "Bash on the same files" is too wide. Bash on a repository's `skills/` by a relative path, or on a memory file below `.claude/projects/`, gets no answer.
- **Claim 9** (`docs/working/research-2026-12-24-guard-refuse-by-mode.md:89`, `hooks/guard-trusted-writes.py:337-338`): if Claude Code stops sending the mode, a new name in `ASK_MODES` does not help.
- **Claim 12** (`docs/working/research-2026-12-24-guard-refuse-by-mode.md:95`): the four files with copied helpers are not the four that were edited; the new file needed no edit, `web-taint-mark.bats` did.

### Unverifiable
- **Claim 4b** (`docs/working/research-2026-12-24-guard-refuse-by-mode.md:11`, commit 2299e1f5): the saved replay does not show that reasons were compared, and the 660 payloads are not saved. Needs the replay script or a re-run.
- **Claim 23** (commit 1320fe61): no saved output for that commit's own guard.

## Goal-Alignment Note

- **Success criterion:** a markdown report structured per the code-fact-check skill, returned in full in the final message, for the goal of landing a small, correct change to the write guard.
- **Answered:** the guard does what its header, comments and refusal texts say, apart from one remedy in a hypothetical case (Claim 9). Answers in the five listed modes were identical to the byte on 1,496 payloads of my own. Eight of the eleven new cases fail on the old guard, as claimed. The guide's example works. The research numbers match the saved output, and that output was made with HEAD's exact guard.
- **Out of scope:** code quality, the gaps the brief leaves open, Q-538, and re-running real Claude Code. I did not run the whole test suite or `test/link-claude-home-wiring.bats`.
- **Escalate:** nothing contradicts the change's behavior. The one Incorrect is a line count in a commit message. The three Mostly accurate items are wording fixes; Claim 16 is the most useful, because agents read that table. I changed nothing in the worktree and left no process running.
