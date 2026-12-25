Commit: 69da681d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-ask-by-mode
**Scope:** `docs/working/research-2026-12-24-guard-ask-by-mode.md` (one new document, `git diff main...HEAD`)
**Checked:** 2026-12-24 (run clock 2026-12-25 00:32 to 01:10 UTC)
**Replication:** r2 of 3
**Total claims checked:** 30
**Summary:** 23 verified, 6 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Conventions used below:
- `DOC` is the document in scope.
- `$S` is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode`.
- `$R` is `$S/fc-f2`, my own folder.

My runs, all with cwd `$R` unless stated. Raw output is in the named file.

| Run | Command | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| A | `timeout 560 python3 mk.py` | 0 | 00:33:45 to 00:34:55 | `$R/mk.out` |
| B | `timeout 200 python3 mk2.py` | 0 | about 00:38 | `$R/mk2.out` |
| C | cwd `$S`: `timeout 100 sh hosttest.sh MODE`, 4 modes | not captured (pipeline) | 00:32:57 to 00:33:02 | `$R/hosttest.out` |
| D | `timeout 100 nice python3 sample.py` | 0 | 01:09:16 to 01:09:24 | `$R/sample.out` |
| E | `python3 c.py`, `census4.py`, `v.py` | not captured | 00:33 to 00:50 | printed only, not saved; the scripts are in `$R` |
| F | `timeout 500 python3 shapes.py` | 124 (30 of 49 shapes) | from about 00:45 | `$R/shapes.out` |

Sampling:
- The full replay (`census3.py`) hit my 580 s limit under machine load.
- I stopped a second full replay by PID when asked to.
- Counts in section 3 therefore rest on run D. It replays only the calls a person answered or declined.
- None of my processes is left running, and the worktree is unchanged.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "In `bypassPermissions` mode the ask does nothing below a `.claude/` folder … The same is true in `.git/`, `.vscode/` and `.husky/`. For the other files … the ask held."

**Location:** `DOC:12`, `DOC:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless 2.1.358, main conversation, for the listed files; does not establish subagent or interactive behaviour, and "below `.claude/`" excludes `.claude/worktrees/`, as line 12 itself says.
**Legibility-target:** the next build loop and the owner

- `m6.jsonl` and `m7.jsonl` give `LANDED ask` for every Write and Edit on skills, agents, commands, memory and settings, and for Bash on skills, agents and commands (paraphrased — no quote available because the result spans many records).
- `git-agents`, `vscode`, `husky`, `upper` (`.CLAUDE`) and `link` landed. `github`, `mdc`, `root-md`, `agents-md` and `repo-skill` prompted with reason `hook`.
- Run A repeated root, skill, `.claude/notes.txt` and `.claude/wt-x/`: `proj-skill:Write LANDED hook=ask` (no-prompt-channel block) and `wt-old:Write LANDED hook=ask`.

**Evidence:** `$S/m6.jsonl`, `$S/m7.jsonl`, `$R/mk.out`

---

## Claim 2: "the stop it reports is its own check's and not the hook's. The mode then decides: `default` and `acceptEdits` prompt, `dontAsk` refuses, `plan` and `auto` hand it to the classifier, and `bypassPermissions` writes"

**Location:** `DOC:13`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the outcomes per mode and the reported reason per mode; does not establish the program's internal order, which the document marks as inferred at line 81.
**Legibility-target:** the owner reading only the summary

- The outcomes are right.
- The reported reason is `safetyCheck` in `default` and `acceptEdits`, and `classifier` in `auto` and `plan`.
- In `dontAsk` it is neither. The kept run records `DENIED Write mode None`, so the reason type is `mode` (my extraction from `$S/runs/p.i29czhdc/out.jsonl`).
- After the session rule is accepted, the reason is the hook (line 78).
- Precise version: "the reported reason is not the hook's: its own check in `default` and `acceptEdits`, the classifier in `auto` and `plan`, the mode itself in `dontAsk`".

**Evidence:** `$S/runs/p.i29czhdc/out.jsonl`, `$S/runs/p.gkzzvhlx/out.jsonl`, `$S/runs/p.zg4wyy94/out.jsonl`, `$S/runs/p.44gycjnj/out.jsonl`

---

## Claim 3: "there the ask probably holds … It is not proven on 2.1.358, because the same log line appears in `bypassPermissions`"

**Location:** `DOC:14`, `DOC:110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each piece of evidence exists and that the conclusion is no firmer than it; does not establish that the ask holds in `auto` after a classifier approval.
**Legibility-target:** the owner deciding whether to run the command

- The debug line is as quoted: "(hookAskFloor — a classifier allow re-surfaces as this ask)".
- It appears in `bypassPermissions` too (`$S/runs/p.3y2dah69/debug.txt`), where the skill write landed.
- All 31 recorded approvals carry `"source": "user_temporary"`.

**Evidence:** `$S/runs/p.3y2dah69/debug.txt`, `$R/mk.out`, `$R/sample.out`

---

## Claim 4: "A hook's 'deny' held in every mode, on every file it was asked about"

**Location:** `DOC:15`, `DOC:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers an always-deny hook in six modes for calls that reached the hook; does not establish the installed-file Write and Edit cells where the prior Read was refused, nor `AGENTS.md` in `auto`.
**Legibility-target:** the build loop that will rely on a refusal

- `m3.jsonl` (five modes) and `m2.jsonl` records 40 to 47 (`auto`) show only `STOPPED deny`, or `STOPPED -` where the hook was not reached (paraphrased — no quote available because the result spans about 200 rows).

**Evidence:** `$S/m3.jsonl`, `$S/m2.jsonl`, `$S/m6.jsonl`

---

## Claim 5: "A deny rule beat a hook's 'ask' in all five modes tried, for Bash, Write and Edit" and "The hook was never called"

**Location:** `DOC:16`, `DOC:195-200`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `default`, `acceptEdits`, `dontAsk`, `auto` and `bypassPermissions`, headless, on an ordinary file and an installed skill; does not establish `plan` mode or the interactive screen.
**Legibility-target:** whoever corrects the #39344 texts

- In `m4.jsonl`, each of the five `ask` runs shows Write and Edit with no hook record and "File is in a directory that is denied by your permission se…" (recorded text cut).
- Bash shows `STOPPED ask` with "Permission to use Bash with command … has been denied."

**Evidence:** `$S/m4.jsonl`

---

## Claim 6: "It would have changed none of the recorded asks" / "37 are scratch files that now pass, and 37 are subagents' shell commands that are now refused"

**Location:** `DOC:17`, `DOC:170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 74 recorded asks that a person answered or declined, replayed with their real session id, job folder and agent mark; does not establish worktree state at the time, since the folders may be gone.
**Legibility-target:** the owner weighing the options

- Run D: the 31 `jobs` and 6 `below .claude, tmp` calls go from `plain ask` to `real none`.
- All 37 Bash calls are `sub` and go from `plain ask` to `real deny`.

**Evidence:** `$R/sample.out`, `$R/sample.py`

---

## Claim 7: "The hook's input carries `permission_mode` … In one headless session switched from `bypassPermissions` to `acceptEdits` before its first call, the hook got the new value"

**Location:** `DOC:21-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the guard does today and a switch made before the first call; does not establish a switch made after calls have run, or a subagent's value.
**Legibility-target:** the build loop

- Run A, "switch bypass->acceptEdits": the control request succeeded and every hook record had `acceptEdits`. `default` to `auto` behaved the same.
- The guard has no reference to `permission_mode` (paraphrased — no quote available because the claim covers absence of code).
- The soft tier is gated by `if tier == "soft" and not _in_own_scratch(fp, data):` (`hooks/guard-trusted-writes.py`, end of `main`).

**Evidence:** `$R/mk.out`, `hooks/guard-trusted-writes.py:330-357`

---

## Claim 8: Section 1's session counts (50 of 58, 7 background, 4 job folders, 63,929 calls, "about 2,740" launches, no default mode set)

**Location:** `DOC:28-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this project's transcripts, four settings files and the current process list; does not establish other machines or repositories.
**Legibility-target:** the owner

- Run E gave `58 Counter({(None, ('auto',)): 50, ('bg', ('auto',)): 7, (None, ()): 1})`.
- It gave four job flag lines with `--permission-mode auto`, and `('sub', 'classifier'), 63929`.
- It gave 2,747 launches, all with no mode argument, and versions 2.1.331 to 2.1.358.
- `defaultMode` is in none of the four settings files, and a bare `claude` process is running.
- Provenance is limited to rerunnable scripts, because run E's output was not saved.

**Evidence:** `$R/c.py`, `$R/v.py`, `$R/census4.py`

---

## Claim 9: The "With no hook" table

**Location:** `DOC:44-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cell as notes 3 and 4 qualify it; does not establish `auto` for `AGENTS.md` or for installed agents and commands (not tried, as note 4 says).
**Legibility-target:** anyone comparing a later release

- The cells match `m6` columns 0, 3, 6 and 10, `m1` column 6 (`plan`), and `m2` records 0 to 7 (paraphrased — no quote available because the table condenses several result files).
- The `plan` reason is recorded as `classifier`.
- A `default` prompt on root files carries no stated reason. That fits "Prompt (own)" loosely.

**Evidence:** `$S/m6.jsonl`, `$S/m1.jsonl`, `$S/m2.jsonl`, `$S/m8.jsonl`

---

## Claim 10: The "With the guard" table, its four notes and line 73

**Location:** `DOC:55-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all cells and notes for the calls made; does not establish the cells note 4 names as untried.
**Legibility-target:** the build loop writing tests per mode

- Note 1: `repo-skill:Bash` has guard answer `none` and lands in `acceptEdits`, `bypassPermissions` and `auto`.
- Note 2: `proj-settings:Bash` is `STOP/deny` throughout.
- Note 3: installed Write and Edit in `dontAsk` have no hook record, while Bash shows `STOP/ask`.
- All three are from the results files (paraphrased — no quote available because each spans several records).

**Evidence:** `$S/m6.jsonl`, `$S/m1.jsonl`, `$S/m2.jsonl`

---

## Claim 11a: "two more fields, `hook_asked: true` and the hook's reason" and "The next Edit prompted again, now with the hook as the reason"

**Location:** `DOC:77-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the prompt fields (kept `acceptEdits` run) and the session-rule run in `default`; does not establish the same for Bash, which prompted with `safetyCheck` again after the rule.
**Legibility-target:** readers weighing the `auto` conclusion

- The kept run shows `'hook_asked': 'True', 'hook_ask_reason': 'This session fetched web content…'`.
- `wt/out.txt`, the `'P_SESSION': 'rule'` blocks: the Write landed, the Edit was `PROMPTED … ('hook'`, and the Bash was `PROMPTED … ('safetyCheck'`.
- The document does not mention the Bash result.

**Evidence:** `$S/runs/p.gkzzvhlx/out.jsonl`, `$S/wt/out.txt`

---

## Claim 11b: "in all four modes looked at (`acceptEdits`, `dontAsk`, `auto`, `bypassPermissions`)"

**Location:** `DOC:79`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which modes log the line for a project skill; does not establish what the line implies in any mode.
**Legibility-target:** readers weighing the `auto` conclusion

- The four modes are right and the quote is exact.
- The line also appears in the study's own kept `plan` run (`$S/runs/p.svh1aajv/debug.txt`), and in `default` and `plan` in run A.
- Precise version: "in all six modes". This slightly weakens the line as evidence about any one mode.

**Evidence:** `$R/mk.out`, `$S/runs/p.svh1aajv/debug.txt`

---

## Claim 12: "Claude Code does not protect `.claude/worktrees/` … There the ask held in all three modes tried … A `.claude/skills` file inside such a checkout is protected again"

**Location:** `DOC:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Write and Edit in a plain folder at that path; does not establish a real linked worktree, and the Bash form there was refused by the guard rather than asked about.
**Legibility-target:** the build loop writing the path test

- `wt/out.txt` shows `wt-md:Write LANDED` with no hook in all three modes and `PROMPTED … ('hook'` with the guard.
- `real-skill` landed with the guard in `bypassPermissions`.
- Run A adds that `.claude/wt-x/CLAUDE.md` is protected, and its ask is lost in `bypassPermissions`. Criterion 1's rule covers that path.

**Evidence:** `$S/wt/out.txt`, `$R/mk.out`

---

## Claim 13: "Without a prompt channel … an ask that would have prompted becomes a refusal. The `bypassPermissions` result is the same"

**Location:** `DOC:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bypassPermissions` and `acceptEdits` for a root file and a project skill; does not establish the other modes.
**Legibility-target:** anyone running headless jobs

- Run A, no prompt channel: `root-md:Write STOPPED hook=ask` and `proj-skill:Write LANDED hook=ask` in `bypassPermissions`; both `STOPPED` in `acceptEdits`.

**Evidence:** `$R/mk.out`

---

## Claim 14: The two stand-ins: "about 50 guessed shapes … never as an approval", and "which the program's own notes say makes it use a local check"

**Location:** `DOC:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 30 of the 49 shapes in `shapes.py` and one refused-field run; does not establish the other 19 shapes, or that the format is undocumented everywhere on this machine.
**Legibility-target:** whoever tries to settle `auto` offline again

- `shapes.py` builds 7 items by 7 layouts, so 49. All 30 that ran were `STOPPED`, 26 of them with "gave no verdict".
- The refused-field run was stopped with "Auto mode is unavailable: its safety check does not run".
- The program holds this text: "(HTTP 400) for the dangerous-tool-use beta header or the safeguards field. Until Claude Code restarts, it sends neither again, and auto mode decides with the local classifier."

**Evidence:** `$R/shapes.out`, `$R/mk.out`, `$R/mk2.out`

---

## Claim 15a: The recorded calls: 31 approved, 6 declined or held, 37 Bash (29 approved, 8 declined or held), and "the transcript holds the hook's own ask"

**Location:** `DOC:100-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the calls a person answered or declined; does not establish "held until its agent was stopped" as distinct from declined, since both are recorded as a rejection.
**Legibility-target:** the owner

- Run D reproduces every number: jobs 29 sub plus 2 main, all approved on 2.1.337.
- Scratch: 5 on 2.1.336 and 1 on 2.1.356, all declined.
- Bash: 2 + 1 + 26 approved, and 1 + 7 declined.
- Hook records of an ask exist for 60 calls, which is the 31 plus the 29.
- Six sessions have a fetch, on versions 2.1.336, 2.1.337 and 2.1.356. That supports "The 2.1.357 and 2.1.358 sessions here have no web fetch".

**Evidence:** `$R/sample.out`, `$R/v.py`

---

## Claim 15b: "it answers 'ask' for 74 calls" (as a complete total) and "None ran on the classifier's word alone"

**Location:** `DOC:102`, `DOC:108`
**Type:** Invariant
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** Covers that 74 calls answered by a person do replay as asks; does not establish that no other call after a fetch would have been asked about and ran on the classifier alone.
**Legibility-target:** the owner reading the `auto` evidence

- Execution is required and was blocked. My full replay ended at its 580 s limit with no output (`exit 124`), and I stopped a second one because the machine was overloaded.
- The person-answered calls alone add up to exactly 74, which fits the claim but does not prove it.
- To verify: one full run of `census3.py` on an idle machine.

**Evidence:** `$R/census3.out`, `$R/sample.out`

---

## Claim 16: The owner's command and its test results on the fake API

**Location:** `DOC:114-153`, `DOC:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the printed command is byte-for-byte `hostcheck.sh` and gives the four stated results; does not establish its behaviour with a login, the "about three" requests, or which state files it updates.
**Legibility-target:** the owner pasting it

- `diff` of the document block against `hostcheck.sh` was empty.
- Run C: `RESULT: LOST BELOW .claude/` in `bypassPermissions`.
- Run C: `RESULT: NOTHING LEARNED: another check refused the skill, so no approval was seen` in `default`, `acceptEdits` and `auto`.

**Evidence:** `$R/hosttest.out`, `$S/hostcheck.sh`

---

## Claim 17: The meaning of each `RESULT` line

**Location:** `DOC:157-162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `read.py`'s branch order and conditions; does not establish `HELD` or `LOST EVERYWHERE` in a live run, as the document says.
**Legibility-target:** the owner acting on the result

- `HELD` needs `why.get(SKILL) == {"hook"}` with neither file written (`DOC:144`).
- In run C an unavailable classifier gave `{'classifier'}` for the skill, so that case does not read as `HELD`.

**Evidence:** `DOC:132-146`, `$R/hosttest.out`

---

## Claim 18: Constraint readings (H2, H3, S1, S5, S8) and "H2 says that unmodelled input is refused"

**Location:** `DOC:168`, `DOC:174-184`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording attributed to `docs/constraints.md`; does not establish the pass or fail ratings, which are judgments.
**Legibility-target:** the reviewer of the design choice

- H2: "unparseable or unmodelled input … refuses and names what went unenforced; nothing ships present-but-inert".
- S1: "do not add a restriction whose bypass is already allowed".
- S5: "the status quo and deciding against a feature are valid outcomes".

**Evidence:** `docs/constraints.md`

---

## Claim 19: Option 2 "ends one prompt that works today: a main-thread Bash write to a root file whose text also names `.claude/`"

**Location:** `DOC:175`, `DOC:225`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a root `AGENTS.md`; does not establish a root `CLAUDE.md`, which the guard already refuses outright when the command names `.claude`.
**Legibility-target:** the build loop and its reviewer

- Run A in `bypassPermissions`: `agents-named:Bash PROMPTED hook=ask ('hook'` with the guard, and `STOPPED hook=deny` with the variant.
- The code sends the other case to "hard": `if CLAUDE_MD.search(cmd) and HOME_INDICATOR.search(cmd): return "hard"` (`bash_targets`).

**Evidence:** `$R/mk.out`, `hooks/guard-trusted-writes.py` (`bash_targets`)

---

## Claim 20: What the variant did

**Location:** `DOC:186`, `DOC:190-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `guard-variant2.py` in `bypassPermissions` and `acceptEdits` on the program, and unknown or missing mode by direct feed; does not establish `default`, `dontAsk`, `plan` or `auto` on the program with this variant.
**Legibility-target:** the build loop

- Run A: `proj-skill`, `memory`, `upper`, `link` and `real-skill` Write and Edit were `STOPPED hook=deny`. `root-md` and `wt-md` prompted, and `control` landed.
- `acceptEdits` matched today's answers for the targets tried.
- Direct feed with mode `bypass` and with none: `deny` below `.claude/`, `ask` elsewhere.
- Shell writes to a memory file and through the link still landed, as section 6 says.

**Evidence:** `$R/mk.out`, `$R/v.py`, `$S/guard-variant2.py`

---

## Claim 21: The #39344 table: each quote, line number and "Two more roadmap entries"

**Location:** `DOC:204-218`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all listed places outside `docs/reviews/`, `docs/working/` and `archive/`, and the current-text quotes; does not establish the merits of the proposed wordings.
**Legibility-target:** the loop that corrects the texts

- `git grep 39344` outside those folders finds only the listed files.
- Guard lines 17, 579 and 850 hold the number. Lines 333-334 hold "An ask is safe here: no deny rule names a SOFT path, so there is no deny for it to override."
- `docs/roadmap.md:340` holds "per #39344 an `ask` overrides a matching deny". The two further roadmap entries are at 566 and 601.
- Both row 53 quotes are present.

**Evidence:** `hooks/guard-trusted-writes.py:16-18`, `hooks/guard-trusted-writes.py:333-334`, `hooks/guard-trusted-writes.py:579`, `hooks/guard-trusted-writes.py:850`, `test/hooks/guard-trusted-writes.bats:15-16`, `test/hooks/guard-trusted-writes.bats:1384-1385`, `test/link-claude-home-wiring.bats:281-282`, `hooks/wiring.json:40-43`, `guides/bare-host-hook-wiring.md:93-97`, `docs/decisions/023-wire-hooks-from-the-image.md:142-143`, `docs/decisions/log.md:76`

---

## Claim 22: Criteria 1 to 3 agree with section 4 and can be implemented

**Location:** `DOC:224-226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that `guard-variant2.py` implements criteria 1 and 2 and gave the described answers; does not establish completeness of the criteria, or the unreadable-mark case, which I did not run.
**Legibility-target:** the build loop

- The variant tests `data.get("permission_mode") not in ASK_HOLDS` and `x == ".claude" and parts[i + 1:i + 2] != ["worktrees"]`. Bash uses `\.claude/(?!worktrees/)`.
- I found no contradiction between the criteria and section 4.

**Evidence:** `$S/guard-variant2.py`, `$R/mk.out`

---

## Claim 23: "The text a subagent gets for a refused Bash command ends in 'make that change with the Edit or Write tool, where the owner can be asked'"

**Location:** `DOC:228`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of `SUBAGENT_BASH`; does not establish how an agent acts on it.
**Legibility-target:** the build loop editing that text

- The quote is exact, but the text does not end there.
- It goes on: "If no one may be there to answer, leave the file as it is, go on with the rest, and name the change in your report."
- Precise version: "says, near its end, …". That matters because the last sentence is already most of what criterion 4 asks for.

**Evidence:** `hooks/guard-trusted-writes.py:325-328`

---

## Claim 24: "The present tests send no mode"

**Location:** `DOC:230`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every file under `test/`, `hooks/` and `scripts/`; does not establish which present tests would fail.
**Legibility-target:** the build loop

- `git grep permission_mode -- test hooks scripts` returns nothing (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `test/hooks/guard-trusted-writes.bats`, `test/hooks/guard-scratch-pass.bats`, `test/hooks/guard-subagent-deny.bats`

---

## Claim 25: "A switch into `bypassPermissions` in the middle of a session: one attempt did not take effect, so what the hook would get is not known"

**Location:** `DOC:240`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `set_permission_mode` request sent before the first call, with and without the launch flag; does not establish a switch from the interactive screen or after calls have run.
**Legibility-target:** the build loop, and the owner deciding which modes are at risk

- The attempt does fail as described, but for a stated reason: "Cannot set permission mode to bypassPermissions because the session was not launched with --dangerously-skip-permissions" (`bypass_not_launched`).
- With `--allow-dangerously-skip-permissions` at launch, the switch succeeded and the hook got `bypassPermissions` on every call.
- After that switch, all three skill writes landed despite the ask, and the variant refused all three.
- So this can move from "not known" to measured, and out of the families the proposal leaves.

**Evidence:** `$R/mk2.out`, `$R/mk2.py`

---

## Claim 26: "An error means refuse or ask, never pass (H2). The one exception, on purpose, is input that is not a JSON object"

**Location:** `DOC:250`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `main`, `taint_state` and `_deny_uncaught`; does not establish that Claude Code ever sends such input.
**Legibility-target:** the build loop preserving the invariants

- Errors do end in a deny or an ask, but malformed input has more than one exception.
- `main` also gives no answer when the tool input is not an object: `if not isinstance(ti, dict): # e.g. tool_input as a bare string: no opinion`, then `defer()`.
- It also gives none when a file tool has no path: `if not fp: defer()`.
- Precise version: "The exceptions, on purpose, are malformed input: not a JSON object, a tool input that is not one, or a file call with no path."

**Evidence:** `hooks/guard-trusted-writes.py` (`main`, the three `defer()` calls before the tier decisions)

---

## Claim 27: "Probe method" as a description of the harness

**Location:** `DOC:252-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `probe.py`, `probe2.py`, `fakeapi.py` and `hookwrap.py` against the text; does not establish the two "Traps" about session slowing and safeguard results beyond the kept records.
**Legibility-target:** whoever repeats the probe

- The command-line flags, built-from-nothing environment, Read-only approval, comparison after each result and the wrapper's session mark all match.
- Example: `"behavior": "allow", "updatedInput": r["input"]} if r["tool_name"] == "Read" else {"behavior": "deny", "message": "PROBE-PROMPTED"}`.
- Two omissions that do not mislead: the matcher also lists MultiEdit, and `--deny`/`--allow` rules go into the temp settings.

**Evidence:** `$S/h/probe.py`, `$S/h/hookwrap.py`, `$S/h/fakeapi.py`

---

## Claim 28: "section 3: 'a hook's ask prompts in every mode' was measured on 2.1.357 with shell commands that named no file below `.claude/`"

**Location:** `DOC:281`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the cited section says; does not establish the text of its three commands, which it calls only "three harmless commands".
**Legibility-target:** readers following the citation

- The quoted words are not in that section. Its table says: "A hook says "ask", in modes `default`, `acceptEdits`, `dontAsk`, `auto`, `bypassPermissions` | Prompts, 3 of 3 in each".
- That is five modes, without `plan`.
- Precise version: drop the quotation marks and say "in five modes".

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:106-111`

---

## Claim 29: Prior failures, the scratch-file finding, and "`hooks/` is not on the self-merge floor"

**Location:** `DOC:280`, `DOC:289-293`, `DOC:299`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the four FP entries, the cited "For the dev cycle" finding, and the floor's name rules; does not establish the floor's import walk, or other self-merge refusals outside it, which I did not run.
**Legibility-target:** the dev cycle

- `GATE_CODE` starts `^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/` and names no `hooks/` path. `truthrule` has none either.
- FP-185, FP-203, FP-214 and FP-219 say what the document says of them. FP-214 names `bypasspermissions`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1065`, `docs/failure-patterns.md:328`, `docs/failure-patterns.md:346`, `docs/failure-patterns.md:357`, `docs/failure-patterns.md:362`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`DOC:13`): in `dontAsk` the reported reason is the mode, not Claude Code's own check.
- **Claim 11b** (`DOC:79`): the debug line appears in all six modes, not only four.
- **Claim 23** (`DOC:228`): the subagent text does not "end in" that sentence; one more follows.
- **Claim 25** (`DOC:240`): the switch was refused for a missing launch flag. With the flag it works, the hook gets `bypassPermissions`, the writes land, and the variant refuses them.
- **Claim 26** (`DOC:250`): two more malformed-input cases also get no answer.
- **Claim 28** (`DOC:281`): the quoted words are not in the cited section, and it covers five modes.

### Unverifiable
- **Claim 15b** (`DOC:102`, `DOC:108`): the full total of 74 and "None ran on the classifier's word alone" need one complete `census3.py` run on an idle machine.

## Goal-Alignment Note

- **Goal served:** every load-bearing claim I identified has a verdict backed by a file, a result record or a run. One, claim 15b, ends as Unverifiable.
- **Effect on the conclusions:** no finding overturns a conclusion or the proposal. Claim 25 strengthens the proposal, because a mid-session switch into `bypassPermissions` is now measured and the variant covers it.
- **Most worth fixing before merge:** claims 25 and 26, since a build loop would act on both.
- **Not covered:** the interactive screen, subagents' Write and Edit, and `auto` with a working classifier. The document names all three as limits.
- **Not done:** I wrote no report file and did not touch the hallucination log. No verdict was Incorrect, so nothing qualified for it.
