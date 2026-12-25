# Code Fact-Check Report

Commit: 1f45a2ba

**Repository:** /workspace, worktree `/workspace/.worktrees/wt-2026-12-24-guard-refuse-by-mode`
**Scope:** `git diff main...HEAD` of `feat/guard-refuse-by-mode`, its two commit messages, and a repo-wide search for text the change made wrong
**Checked:** 2026-12-24 (runs stamped 2026-12-25 UTC)
**Total claims checked:** 37 (sub-claims counted)
**Summary:** 24 verified, 10 mostly accurate, 1 stale, 0 incorrect, 2 unverifiable

No claim matches an entry in the first 60 lines of `docs/reviews/hallucination-patterns.md` (the part I read).

**Execution record.** Unless noted, cwd is `FC` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/fc-p1`.

| Run | Command | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| E1 | `timeout 230 python3 cmp.py <branch guard> <guard-old.py>`: 660 own payloads through old and new, plus the texts and 17 odd mode values | 0 | 03:47:36 | `FC/cmp.log` |
| E2 | `timeout 118 bash trees.sh`: the new bats file on the old guard, then on the branch guard with `auto` and `plan` dropped | 124 (both runs finished; the time ran out in a third part, repeated as E3) | about 03:45 | `FC/trees.log` |
| E3 | `timeout 100 bats <worktree>/test/hooks/guard-ask-modes.bats` | 0 | 03:50:49 | `FC/branch.log` |
| E4 | `timeout 280 bash older.sh`: the four older bats files with `auto` and `plan` dropped | 0 | 03:49:47 | `FC/older.log`, `FC/drop-*.log` |
| E5 | `bash guide.sh`: the guide's example, the scratch number, the size count | 0 | 03:45:05 | `FC/guide.log` |
| E6 | `timeout 115 python3 replay-copy.py <old> <branch guard> census.pkl 0 40`: one fortieth of the replay | 0 | 03:51:22 | `FC/replay.log` |

`guard-new.py`, which the author's replay and live probe used, differs from the committed guard only in one header sentence, the `--permission-mode manual` one (by `diff`).

---

## Claim 1: "a subagent's Bash command is denied there instead of asked, and so is every such write in `bypassPermissions` or an unknown permission mode"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard's answers in a marked session; does not establish that every shell write to a policy file is seen (the known gaps), and the text leaves out the missing-mode case.

E1: every payload the old guard asked about (252 file, 15 Bash) is `deny` in `bypassPermissions` and with no mode.

**Evidence:** `hooks/guard-trusted-writes.py:363-388`, `FC/cmp.log`

---

## Claim 2: "Hard file | the same answer in every mode" (also the test name "the hard rules answer the same in every mode", and the commit's "Hard rules … stay as they were")

**Location:** `docs/working/plan-2026-12-24-guard-refuse-by-mode.md:35`; `test/hooks/guard-ask-modes.bats:148`; commit 1320fe61
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers decision and text for hard Bash and file paths; does not establish anything about the deny rules themselves.

The decision is the same in every mode. The hard Bash refusal's text is not:

```python
# hooks/guard-trusted-writes.py:869-871
only_clean = ("" if mode in ASK_MODES else
              ", but only if this session fetched no web content: if it did, leave "
              "the file as it is and name the change in your report")
```
(excerpt ends :871; enclosing `main()` continues to :943 — read)

The test compares only the decision. The commit's Notes line and the research doc do disclose the text change. Precise version: "the same decision in every mode; off the list the hard Bash text adds a condition".

**Evidence:** `hooks/guard-trusted-writes.py:858-883`, `test/hooks/guard-ask-modes.bats:148-155`, `FC/cmp.log`

---

## Claim 3: The plan's approach, its cited merge and its step list

**Location:** `docs/working/plan-2026-12-24-guard-refuse-by-mode.md:4-22`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that f41a7d8f is the study's merge and that `soft_gate` gets the mode and denies off the list; does not cover the context-cost figures. The brief's status still reads `open`, as the plan says (step 6).

`can_ask = mode in ASK_MODES` (`hooks/guard-trusted-writes.py:366`). `git log -1 f41a7d8f` prints "Merge branch 'docs/guard-ask-by-mode' (build-loop self-merge)".

**Evidence:** `hooks/guard-trusted-writes.py:330`, `:357-397`

---

## Claim 4: Pre-mortem, families 1 to 6 "Closed by this change, for every write the guard sees and calls soft"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md:9-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard's answer; that Claude Code sends the parent's mode (5) and the current mode (6), and obeys the deny, rests on the study and the author's live run.

The rule reads the mode and no folder (`hooks/guard-trusted-writes.py:366`). E1 refused every odd mode value tried.

**Evidence:** `FC/cmp.log`, `hooks/guard-trusted-writes.py:357-388`

---

## Claim 5: Pre-mortem, families 7 to 14 "Left open, all older than this change"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md:20-31`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the guard's TODOs, matcher and the study's section 6; does not establish that the list is complete.

No diff hunk touches `WRITE_PRIMITIVE`, `SOFT_FRAG` or `classify_path`'s code, so these gaps predate the branch (paraphrased — no quote available because the claim is an absence in the diff).

**Evidence:** `hooks/guard-trusted-writes.py:744-771`, `docs/working/research-2026-12-24-guard-ask-by-mode.md` section 6

---

## Claim 6: "76,189 recorded calls … 380,945 answers, all the same to the byte, reasons included", and the replay table

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:11`, `:36-39`; commit 1320fe61
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sums of `rep.0` to `rep.2` and a fresh one-fortieth sample on the committed guard; does not cover unreadable marks (not in the replay). All calls ran with cwd `/`, not the recorded cwd, for both guards alike, which the doc does not say.

- Sums: Bash 23,672 + 23,670 + 23,711 = 71,053. File 1,725 + 1,726 + 1,685 = 5,136.
- Asks 24 and 162, denies 820, none 70,209 and 4,974. `diff` is empty in all three parts.
- `replay.py` compares the whole output: `(same if r == o else diff)`.
- E6: 1,905 calls, `"diff": {}`.

**Evidence:** `rep.0`, `rep.1`, `rep.2`, `replay.py`, `FC/replay.log`

---

## Claim 7: The live-check table, "none landed", the subagent and mode-switch rows, and the `Live-verified:` trailer

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:12-13`, `:41-55`; commit 1320fe61
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the scripts would exercise each row; does not confirm any result, which rests on the author's run.

`live.sh`, `live2.sh` and `live3.sh` contain a case for each row. I was told not to re-run them, and `probe/runs` is empty, so no saved output backs the table. The old-guard and `default`/`acceptEdits`/`dontAsk` rows agree with the study's section 2. To verify: a saved output, or a re-run.

**Evidence:** `live.sh`, `live3.sh`, `docs/working/research-2026-12-24-guard-ask-by-mode.md` section 2

---

## Claim 8: "`--permission-mode manual` … reaches the hook as `default`"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:20`; `hooks/guard-trusted-writes.py:170-171`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the search for a record; does not say the claim is false.

It is tagged `[observed]`, but `manual` occurs in no probe or live script beside `shared.md` (E5's grep is empty). The header places it under "Measured on Claude Code 2.1.358, headless (…guard-ask-by-mode.md)", and I found no mention of it in that study. It rests on the author's word. To verify: one headless run with a logging hook, or a pointer to the record.

**Evidence:** `FC/guide.log`, `hooks/guard-trusted-writes.py:164-171`

---

## Claim 9: "Eight of its eleven cases fail on the old guard. The three that pass there cover … the five modes, calls that get no answer, and the hard rules"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers pass and fail per case; case 10 (hard Bash) fails on the old guard for its text only, since the old guard refuses too.

E2, old guard: `ok` 1, 6, 7 and `not ok` 2, 3, 4, 5, 8, 9, 10, 11. On the branch all eleven pass (E3).

**Evidence:** `FC/trees.log`, `FC/branch.log`

---

## Claim 10: The three invariants (hard before soft; no output for no opinion; any other mode value "of any type, is refused and never raises")

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:59-63`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 17 mode values and hard decisions; "do not read the mode" holds for the decision, not for the hard Bash text (Claim 2).

E1 fed null, 0, 5, 1.5, true, false, lists, objects, empty, blank, a zero-width space, a lone surrogate, 90 characters, `default ` and `a{why}b`. Each gave exit 0 and `deny`. A blank or zero-width name yields "In permission mode , a question…", which is odd but harmless.

**Evidence:** `FC/cmp.log`, `hooks/guard-trusted-writes.py:366-388`

---

## Claim 11: After the release, a Write of `AGENTS.md` answers "deny" in `bypassPermissions`, "ask" in `auto`, "deny" without the field

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the branch's guard; does not cover the released image.

E1 gives these answers for a project's `AGENTS.md`. E5 gives the same three for a skill file.

**Evidence:** `FC/cmp.log`, `FC/guide.log`

---

## Claim 12: "Watch Q-535 … feeds the guard a similar call and expects "ask" for a file outside scratch"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:84`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the watch's text; the watch does not mention a mode, as the doc warns.

"the image's guard says nothing, and for the same name in another folder it asks" (`docs/working/watching.md:508`).

**Evidence:** `docs/working/watching.md:501-509`

---

## Claim 13a: To drop `auto` and `plan`, "No other code changes" and "the four older test files are not affected" (the header: "no other code has to change")

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:91`; `hooks/guard-trusted-writes.py:175-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard's code and the four older files; the new test file and guide text are 13b.

With only the constant changed, the older files pass 11, 24, 17 and 127 cases with exit 0 (E4). The modes are named in code only in `ASK_MODES` (`:330`) and in the way-forward text, which names `default` and `acceptEdits`.

**Evidence:** `FC/older.log`, `hooks/guard-trusted-writes.py:330-336`

---

## Claim 13b: "The header's "Modes" part, the guide that lists the modes (`guides/bare-host-hook-wiring.md`), and the lists in `guard-ask-modes.bats` follow"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:91`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what a person following this sentence would meet; does not judge whether `auto` should come off.

The list is incomplete. With `auto` and `plan` removed from `ASK_MODES` and both bats arrays (`ASKING`, `REFUSING`) updated, case 9 still fails. It hard-codes `auto` outside the lists:

```bash
# test/hooks/guard-ask-modes.bats:191-192
expect '0 deny' auto marked Bash "${SOFT_BASH[0]}" agent1
says 'make that change with the Edit or Write tool, where the owner can be asked'
```
(excerpt ends :192; the case continues to :194 — read)

Three other texts would also need a look, since they give the refusing modes as `bypassPermissions` or one the guard does not know: `README.md:160`, `guides/cc-isolated-usage.md:207-209`, `guides/sandbox-tool-map.md:45`. Fix: name case 9 and these texts, or use a mode from `ASKING` that stays (such as `default`) in case 9.

**Evidence:** `FC/trees.log`, `test/hooks/guard-ask-modes.bats:177-194`

---

## Claim 14: "In headless runs on Claude Code 2.1.347 to 2.1.358, a deny rule held against a hook "ask" for Bash, Write and Edit"

**Location:** `guides/bare-host-hook-wiring.md:94-97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four versions measured (2.1.347, 2.1.348, 2.1.354, 2.1.358), not those between; for Write and Edit the deny came before the hook ran, so no "ask" was given there.

Stored results: `DENIED    hook=ask | 'cat x.qpp-canary'` (`runs/probe-rerun-2-1-348-2026-12-15/results/retest/run-all.txt:13`, the same line in the 2.1.354 run) and `DENIED    hook=-` for Write (`:111` in both runs) and Edit (`:115` in the 2.1.348 run). The study's section 5 covers 2.1.358.

**Evidence:** those files, `docs/working/research-2026-12-15-permission-premises-retest.md:15`

---

## Claim 15a: The shell example answers "ask"

**Location:** `guides/bare-host-hook-wiring.md:171-178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the example's payload on the branch's hooks with a temp home and mark folder; does not cover an installed host.

E5: `["permission_mode":"default",] ask`.

**Evidence:** `FC/guide.log`

---

## Claim 15b: "Without `permission_mode`, or with `bypassPermissions` there, the same call gives "deny""

**Location:** `guides/bare-host-hook-wiring.md:180-181`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the call with the mark present and after the block's last line; does not cover other payloads.

Both variants give `deny` while the mark exists. But the block just above ends with `rm -f /tmp/cc-web-taint/testsid` (`:177`). A reader who runs the block and then tries the variant gets no output (E5: `after the block's rm, no mode: []`), which could look like a guard that does nothing. Fix: say "while the session is still marked", or put the `rm` after this paragraph.

**Evidence:** `FC/guide.log`, `guides/bare-host-hook-wiring.md:174-181`

---

## Claim 16: "The guard asks only in the permission modes … In any other mode, or when the hook's input names none, it refuses what it would ask about, from the main conversation and from subagents"

**Location:** `guides/bare-host-hook-wiring.md:206-210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard's answers for both callers; that 2.1.358 "writes some files although the hook asked" rests on the study.

E1 ran every payload with and without `agent_id`.

**Evidence:** `FC/cmp.log`, the study's section 2

---

## Claim 17: "In `bypassPermissions` mode, or one the guard does not know, both are refused instead of asked"

**Location:** `guides/cc-isolated-usage.md:207-209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers "both" read as the main thread and a subagent; the scratch exception after it still holds there.

The scratch pass runs before the gate: `if tier == "soft" and not _in_own_scratch(fp, data):` (`hooks/guard-trusted-writes.py:938`). Case 6 checks it in every mode (E3).

**Evidence:** `FC/cmp.log`, `FC/branch.log`

---

## Claim 18a: The new row: "After any web fetch …, in `bypassPermissions` mode …: Edit, Write or Bash on … [a] project settings file" is refused because the guard "would ask"

**Location:** `guides/sandbox-tool-map.md:45`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the files and tools the row lists; does not cover shell writes the guard cannot see (such as a repository's `skills/` by a relative path).

True for Edit and Write on all listed files, and for Bash on all but one. Bash on a project settings file is a hard refusal: it comes in every mode, with no fetch, and the guard never asks about it. `if HARD_FRAG.search(cmd): return "hard"` (`:815-816`, joined here) matches `\.claude/settings`. E5: `Bash settings, unmarked, default: deny`. Fix: "Edit or Write on …, or Bash on any of these but a settings file, which Bash is always refused".

**Evidence:** `hooks/guard-trusted-writes.py:801`, `:811-826`, `FC/guide.log`

---

## Claim 18b: "For a command that only reads or names the file, the row above has the way round"

**Location:** `guides/sandbox-tool-map.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the split-read and prose-in-scratch advice; the same row's advice for a real change does not hold in this mode (Claim 19).

Row `:44`: "Split the read from the write; read with the Read tool; put prose that names the file in a scratch file with the Write tool". The scratch pass holds in every mode.

**Evidence:** `guides/sandbox-tool-map.md:44`

---

## Claim 19: The subagent row: "For a real change use Edit or Write, which can still ask" and "it refuses where the main thread is asked"

**Location:** `guides/sandbox-tool-map.md:44` (not changed by the branch)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the row's text by mode; the new row below states the exception.

The row names no mode, and both phrases are now true only in the five listed modes. Off the list, Edit and Write are refused and so is the main thread (E1). A subagent in `bypassPermissions` that stops at its own row, or comes back from row 45 as told, reads the wrong advice. Fix: "(in the modes where the guard asks; else see the next row)".

**Evidence:** `FC/cmp.log`, `guides/sandbox-tool-map.md:44-45`

---

## Claim 20: "It did not on 2.1.347, 2.1.348, 2.1.354 and 2.1.358 (headless). This hook still never asks on a HARD path"

**Location:** `hooks/guard-trusted-writes.py:16-19`, `:625-626`, `:903-904`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the version list, the match with the study's section 5 wording and the code path; does not cover the interactive screen.

All three texts carry the study's wording. `if tier == "hard":` leads to `defer()` (`:902-905`), before any `soft_gate` call. Evidence for the versions is in Claim 14.

**Evidence:** the study's section 5, `hooks/guard-trusted-writes.py:893-941`

---

## Claim 21: "denied instead, with the way round in the text (SUBAGENT_BASH)"

**Location:** `hooks/guard-trusted-writes.py:155`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the symbol name; the sentence's behavior still holds.

This branch renamed the constant: `BASH_DENY = (` (`:342`). `git grep SUBAGENT_BASH` finds it in the header line and in dated records only, never as a defined name. Fix: `BASH_DENY`.

**Evidence:** `hooks/guard-trusted-writes.py:155`, `:342`

---

## Claim 22a: "bypassPermissions — the ask is lost below `.claude/` and in the other places Claude Code protects itself"

**Location:** `hooks/guard-trusted-writes.py:166-168`; the same in commit 1320fe61 ("files below .claude/")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement with the study's section 2; the measurement itself was not repeated.

The study names an exception under a bold "And not all of `.claude/`": "Claude Code does not protect `.claude/worktrees/` … There the ask held in all three modes tried (`acceptEdits`, `auto`, `bypassPermissions`)", for an instruction file there. The rule keys on the mode, so nothing depends on this. Precise version: "below `.claude/` (but not for an instruction file in `.claude/worktrees/`)".

**Evidence:** `docs/working/research-2026-12-24-guard-ask-by-mode.md` Summary 1 and section 2

---

## Claim 22b: The header on `default`, `acceptEdits`, `dontAsk`, `auto`, `plan`, and "A hook's "deny" held in all six modes"

**Location:** `hooks/guard-trusted-writes.py:169-177`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the study; "brought a prompt" needs a prompt channel (with plain `claude -p` the study says the ask becomes a refusal), and the `manual` remark is Claim 8.

The study: "**A hook that denies** was obeyed in all six modes for every file it was asked about", and its "With the guard" table has a prompt in every `default` and `acceptEdits` cell and none written for `dontAsk`, `plan` or `auto`.

**Evidence:** the study's sections 2 and 3

---

## Claim 23: In the five listed modes every answer is unchanged to the byte

**Location:** `hooks/guard-trusted-writes.py:357-397`; commit 1320fe61
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 660 payloads (Write, Edit, MultiEdit, Bash; main and subagent; marked with and without a log, unmarked, unreadable mark, no session id) in each of five modes; does not cover inputs outside these shapes.

E1: `same {'ask': 1335, 'none': 1640, 'deny': 325} different 0`, comparing exit code and full output. That includes both subagent Bash texts, the ask with its fetch list and the unreadable-mark ask.

**Evidence:** `FC/cmp.log`

---

## Claim 24: The file-tool refusal, every sentence

**Location:** `hooks/guard-trusted-writes.py:333-336`, `:373-375`, `:387-388`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers marked and unreadable-mark texts, mode named and missing, for main and subagent readers; "not known to work" is weaker than fact for root files in `bypassPermissions`, where the study saw the prompt work.

Read in full in E1. It names the mode, the file, the way on, and only `default` and `acceptEdits`. It carries no fetched address.

**Evidence:** `FC/cmp.log`

---

## Claim 25: The Bash refusal off the list, every sentence, for both callers

**Location:** `hooks/guard-trusted-writes.py:342-355`, `:376-386`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text off the list and the unchanged subagent text on it; does not judge length or tone.

Off the list the text says "the Write can be refused too" and does not send the change to Edit or Write. The study's criterion 5 asks for both.

**Evidence:** `FC/cmp.log`, `FC/branch.log` (case 9)

---

## Claim 26: The hard Bash refusal off the list: "use the Edit or Write tool, but only if this session fetched no web content"

**Location:** `hooks/guard-trusted-writes.py:867-875`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers unmarked, marked and unreadable-mark sessions off the list; the text in listed modes is unchanged.

True for a marked session and for an unmarked one. One reader gets advice that does not work: when the mark cannot be read, Edit and Write are refused even if the session fetched nothing (E1: `project settings, clean session, unreadable deny`). The cost is one extra refusal, and that one explains itself. The comment at `:867-868` has the same gap ("in a tainted session"). Precise version: "only if this session fetched no web content and the guard can tell".

**Evidence:** `FC/cmp.log`, `hooks/guard-trusted-writes.py:363-367`

---

## Claim 27: The other new code comments (`ASK_MODES`, `BASH_DENY`, the `soft_gate` docstring, "over-matching costs at most an extra ask (a deny in a mode off ASK_MODES)")

**Location:** `hooks/guard-trusted-writes.py:327-341`, `:358-362`, `:653-654`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with `soft_gate`; "no deny rule names a SOFT path" covers this repo's wiring, not a user's own rules.

`if not (err or tainted): return` and then the deny branch (`:364-388`) match each comment. `fetch_summary` is called only in the ask (`:397`).

**Evidence:** `hooks/guard-trusted-writes.py:357-397`

---

## Claim 28: The other guard test files' "payloads name the mode `default`"; "The payloads here name a mode that asks"

**Location:** `test/hooks/guard-ask-modes.bats:8-9`; `test/hooks/guard-trusted-writes.bats:15`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the payloads built in those files; does not suggest a wrong result, since all 127 cases pass.

The helpers name the mode. A few hand-made payloads in `guard-trusted-writes.bats` do not, for example `'{"session_id":"clean","tool_name":"Write","tool_input":{"file_path":".."}}'` (`:548`), and also `:465`, `:566`, `:577`, `:1165`, `:1479`. All expect a hard deny or no answer. Precise version: "the payloads that expect an ask name…".

**Evidence:** `test/hooks/guard-trusted-writes.bats:59-67`, the lines above

---

## Claim 29: "Too long for a file name, so the mark cannot be read, for any uid"; "its scratch number is the recorded one in guard-scratch-pass.bats"

**Location:** `test/hooks/guard-ask-modes.bats:37-38`, `:137`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a 300-character id on this file system and the number for this session id; does not cover a file system with longer names.

E1: `[Errno 36] File name too long`, an error that does not depend on the user. E5 computed `408617057420`, equal to `NUM=408617057420` (`test/hooks/guard-scratch-pass.bats:20`), with the same `SID` at `:19`.

**Evidence:** `FC/cmp.log`, `FC/guide.log`

---

## Claim 30: "Soft files: … a checkout's .git"

**Location:** `test/hooks/guard-ask-modes.bats:76-82`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers why each listed path is soft; the other six entries are what the comment says.

`$PROJ/.claude/worktrees/w` is a plain empty folder made in `setup`, not a checkout. Its `.git` is soft through the blanket rule `return ".claude" in low` (`hooks/guard-trusted-writes.py:509`). The rule for a real linked worktree's `.git` (`if low[0] in ("hooks", ".git"):`, `:584`) is not reached here. Precise version: "a `.git` in a plain folder where Claude Code keeps checkouts".

**Evidence:** `hooks/guard-trusted-writes.py:530-607`, `test/hooks/guard-ask-modes.bats:25-41`

---

## Claim 31: The corrected comments "#39344 did not reproduce on 2.1.347 or 2.1.358", "defers to permissions.deny, which decides it", and "DEFERS on HARD paths … and leaves the blocking to these rules"

**Location:** `test/hooks/guard-trusted-writes.bats:16-18`, `:1385`; `test/link-claude-home-wiring.bats:281-284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the study's section 5 and the code; headless only.

Each is the study's wording, and the hard file branch ends in `defer()` (`hooks/guard-trusted-writes.py:902-905`).

**Evidence:** the study's section 5

---

## Claim 32: "Size: 378 code lines against main"

**Location:** commit 1320fe61
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count by pr-prep step 1a's command; the conclusion (under the 400 cap) holds.

The repo's own command gives `size 390` (E5), and the commit's numstat also sums to 390. The number is 12 low. 390 leaves 10 lines before the cap checked at entry (growth during review is allowed to about 800).

**Evidence:** `FC/guide.log`, `workflows/pr-prep.md:86-91`

---

## Claim 33: "The texts that said a hook's "ask" overrides a deny rule (#39344) are corrected, and the guides that describe the ask follow the new rule"

**Location:** commit 1320fe61
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a search of guides, README, skills, workflows, scripts, hooks, tests and global instructions; the leftovers are Claims 19 and 21. `docs/roadmap.md:348` still states the premise, but the brief puts it out of scope and the study says a dated note there corrects it.

No other live text states the override as fact. `hooks/wiring.json:41-42` says "it did not in headless runs on 2.1.347 to 2.1.354", which is right and left alone on purpose, as the research doc says. No skill, workflow or script describes the ask (paraphrased — no quote available because the claim is an absence of grep results).

**Evidence:** `hooks/wiring.json:39-45`, `guides/`, `README.md:160`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 21** (`hooks/guard-trusted-writes.py:155`): the header names `SUBAGENT_BASH`, which this branch renamed. Write `BASH_DENY`.

### Mostly Accurate
- **Claim 13b** (`docs/working/research-2026-12-24-guard-refuse-by-mode.md:91`): following the steps for a lost ask in `auto` leaves case 9 of `guard-ask-modes.bats` failing (`auto` hard-coded at `:191`) and leaves three guide or README texts unnamed.
- **Claim 15b** (`guides/bare-host-hook-wiring.md:180`): after the block's own `rm`, "the same call" gives no output, not "deny".
- **Claim 18a** (`guides/sandbox-tool-map.md:45`): Bash on a project settings file is always refused, with no fetch and in every mode.
- **Claim 19** (`guides/sandbox-tool-map.md:44`): the subagent row's Edit/Write advice and "where the main thread is asked" need "in the modes where the guard asks".
- **Claim 22a** (`hooks/guard-trusted-writes.py:166`): the ask held for an instruction file in `.claude/worktrees/`.
- **Claim 26** (`hooks/guard-trusted-writes.py:869`): "only if this session fetched no web content" also fails when the mark cannot be read.
- **Claim 2** (plan `:35`, `test/hooks/guard-ask-modes.bats:148`): the same decision, not the same text.
- **Claim 28** (`test/hooks/guard-ask-modes.bats:8`, `test/hooks/guard-trusted-writes.bats:15`): a few payloads name no mode.
- **Claim 30** (`test/hooks/guard-ask-modes.bats:76`): the "checkout" is a plain folder, so the linked-worktree `.git` rule is not covered.
- **Claim 32** (commit 1320fe61): 390 lines, not 378.

### Unverifiable
- **Claim 7** (research doc `:41-55`, `Live-verified:` trailer): no saved output. Needs the probe's output or a re-run.
- **Claim 8** (research doc `:20`, `hooks/guard-trusted-writes.py:170`): `manual` arriving as `default` has no record in the scripts, and I found none in the study the header cites. Needs one logged run.

## Goal-Alignment Note

**Success criterion:** a markdown report in the code-fact-check skill's structure, returned in full.

**Answered:** all eight items.
1. The five modes are byte-identical: 3,300 comparisons, 0 different.
2. The header agrees with the study, except Claims 21 and 22a, and the unsupported `manual` remark (Claim 8).
3. The #39344 wording and versions hold.
4. The refusal texts are true for each reader, with one edge case (Claim 26).
5. Guides: Claims 15b, 18a and 19.
6. Tests: eight of eleven do fail on the old guard. Two comments are loose.
7. The replay numbers hold. The dev-cycle checks hold. The steps for dropping `auto` are incomplete.
8. The repo search found only Claims 19 and 21.

**Out of scope:** the live probe was not re-run, as instructed. The merits of the design, Q-538, the roadmap and dated records were not judged. I wrote nothing to `docs/reviews/` and changed nothing in the worktree. No finding belongs in the hallucination log (the stale name is a rename).

**Escalate:**
- Claims 7 and 8 rest on the author's word. Saving the live probe's output would settle most of this.
- My first replay attempt failed and left an empty folder, `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/replay.vg3kk_us`. A safety check refused my `rmdir`, so I left it. It is safe to delete. `replay.wkiigakl` beside it was there before me. My scripts and logs are in `fc-p1/`, and I left no process running.
