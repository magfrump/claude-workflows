# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-23-auto-approve-widening`)
**Commit:** 9c81fdca
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff main...HEAD`: one new file, `docs/working/research-2026-12-23-auto-approve-widening.md` (called "DOC" below)
**Checked:** 2026-12-23
**Total claims checked:** 39 (sub-claims counted separately)
**Summary:** 22 verified, 11 mostly accurate, 0 stale, 4 incorrect, 2 unverifiable

**The finding that matters most:** DOC says no approval can lift a guard ask and only a guard change can. A `PermissionRequest` hook that answers "allow" lifted it in 9 of 9 calls on the same binary and harness (Claims 5 and 38). That is a widening route DOC does not list, and draft entry 2 tells the owner it does not exist.

**Pattern log:** `docs/reviews/hallucination-patterns.md` was read. No claim matches an entry.

**Execution log.** All outputs are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc1/` (called `R/`); its parent is `D/`. Scripts set their own cwd.

| Log | Command | Cwd | Exit | UTC |
|---|---|---|---|---|
| E1 `R/n1.out` | `python3 R/n1.py` | `D/scan` | ran to its last print; code not captured (piped to `tee`) | 22:02:30 |
| E2 `R/n2.out` | `python3 R/n2.py` | caller's; absolute paths | same | 22:02:32 |
| E3 `R/n3.out` | `python3 R/n3.py R/gfix.py x` (both guards on all 67 asks; `gfix.py` is the fix branch's guard) | `D/scan` | same | 22:03:34 |
| E4 `R/n4.out` | `python3 R/n4.py` | `D/scan` | same | 22:05:35 |
| E5 `R/gcheck.out` | `python3 -B gcheck.py` | `D/scan` | same | 22:05:37 |
| E6 `R/probe.out` | `bash R/mkp.sh` (real `claude` 2.1.357, fake API, copied harness) | `R/p` | 0 | 22:05:20 to 22:05:34 |
| E7 `R/preq.out` | `bash R/preq.sh` | `R/p` | same as E1 | 22:06:14 to 22:07:06 |
| E8 `R/last.out` | `bash R/last.sh` | worktree | same as E1 | 22:07:51 |

I did not read the live transcripts under `~/.claude`, because the task said not to touch that folder. Claims resting only on them are Unverifiable. All figures "from E*n*" are paraphrased: no quote available because they are computed totals over scratch data.

---

## Claim 1: "Every permission stop on record here came from the write guard ... 67 calls ... All 67 replay as the guard's 'ask', in the 4 sessions where it fired, each after a web fetch"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 67 calls in the extracted data and their replay; does not establish asks in transcripts older than 30 days or in other repositories.
**Legibility-target:** for-orchestrator-synthesis

67 asks: 54 accepted with `user_temporary`, 13 `user-rejected`. They fall in 4 sessions, and all 67 come after that session's first fetch (E1, E3). I replayed all 67 through this branch's guard too and got 67 asks.

**Evidence:** `R/n1.out`, `R/n3.out`

---

## Claim 2: "None of the 67 aimed at a file the guard protects ... 30 were shell commands that wrote scratch files, a commit message or a research doc, or wrote nothing"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:11`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the targets of all 37 Writes and the write lines of all 30 shell commands; does not establish what scripts those commands launched wrote.
**Legibility-target:** for-author

The headline holds: no live skill, memory or instruction file was a target. All 37 Writes are under `~/.claude/jobs/*/tmp/` (31) or a session scratchpad (6). The list of what the 30 wrote misses two:
- One (2026-12-23T09:40) edits and commits `docs/failure-patterns.md`, a tracked repo file that is none of the listed kinds.
- One (08:35) writes `skills/dev-cycle/SKILL.md` inside a scratch copy.

Precise version: add "or a tracked docs file" and "a scratch copy of a skill".

**Evidence:** `R/n3.out` (commands #20 and #23)

---

## Claim 3: "It approved 8 of 65,154 shell commands, and Claude Code runs all 8 without it"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:12` (also `:65`, `:231`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8 hook-sourced accepts and a no-hook replay with the project's 20 rules; does not establish calls where the hook answered but another source was recorded.
**Legibility-target:** for-orchestrator-synthesis

There are 8 accepts with `source: hook`: six `git -C /workspace branch -d`, two `git -C /workspace show` (E1). My no-hook re-run gave `hookacc-nohook {'RAN': 8}` (`R/probe.out`). The installed hook is byte-identical to 05245c92b (sha256 prefix `8f9464f2bd7e`), so DOC `:65` is also right that 54f4eb4c is not why.

**Evidence:** `R/n1.out`, `R/probe.out`, `/opt/claude-workflows/hooks/auto-approve-allowed-commands.sh`

---

## Claim 4: "An allow rule, a hook that answers 'allow', and every permission mode, bypassPermissions included, still prompt when another hook says 'ask'"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:13` (table at `:107-110`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `PreToolUse` allow hooks, allow rules and all modes on 2.1.357, headless; does not establish `PermissionRequest` hooks, which behave differently (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

DOC's five modes each prompt 3 of 3 (`D/probe/res/cf-m-ask-*.json`). I re-ran ask plus allow and bypass, and added `plan` and `manual`, which DOC does not list. All prompted 3 of 3, so "every mode" holds. Nit: `ls` had no allow rule in that probe; it is natively allowed.

**Evidence:** `R/probe.out`, `D/probe/res/cf-m-ask-allow.json`

---

## Claim 5: "No approval can lift a guard ask ... So of the ways to widen, only a change to the guard removes a stop that happened"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:13` (also `:178`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a user-settings `PermissionRequest` hook on the main thread, headless, in `default`, `auto` and `bypassPermissions`; does not establish an interactive terminal or a background subagent's prompt.
**Legibility-target:** for-author

Claude Code has a second approving hook event, `PermissionRequest`, which fires when a prompt is about to show. With a `PreToolUse` hook answering "ask" and a `PermissionRequest` hook returning `"decision":{"behavior":"allow"}`:

```
slow-preq-default {'RAN': 3} n 3 of 3
slow-preq-auto {'RAN': 3} n 3 of 3
slow-preq-bypassPermissions {'RAN': 3} n 3 of 3
fired 9 cancel 9
slow-nopreq {'PROMPTED': 3} n 3 of 3      (control, no PermissionRequest hook)
```
(`R/preq.out`)

- **Harness trap:** the stock driver denies instantly and wins the race, so the hook fires but the result still reads PROMPTED (`ask-preq` in `R/probe.out`). I made the driver wait 4 seconds before answering.
- **Fix:** limit the claim to allow rules, `PreToolUse` hooks and modes. Either add a `PermissionRequest` hook as a row in the widening table with its risk, or say why it is rejected.

**Evidence:** `R/preq.out`, `R/preq.sh`, `R/p/preq.sh`

---

## Claim 6: "Of 400 real commands replayed in the default mode, 323 prompt. The hook with this project's rules saves 0, with the shelved 778-rule list 11, with 8 rules 10"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored per-command results; does not establish the hook's own share. Of the 11, one comes from the rules alone, so the hook adds 10 in both cases.
**Legibility-target:** for-orchestrator-synthesis

nat-proj 323, new-proj 323, new-wide 312, new-small 313, nat-wide 322 (E2).

**Evidence:** `R/n2.out`

---

## Claim 7a: "55 sessions ... 2.1.331 to 2.1.356 ... 65,154 Bash, 2,986 Write and 1,398 Edit calls; 59,631 of the Bash calls are subagents'"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:19`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-workspace` project rows of `calls.jsonl`; does not establish the extraction's completeness against live transcripts.
**Legibility-target:** for-orchestrator-synthesis

Every figure reproduces exactly (E1).

**Evidence:** `R/n1.out`

---

## Claim 7b: "2026-11-24 to 2026-12-23 21:06 UTC"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:19`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the end time of the data behind the counts; does not affect any count.
**Legibility-target:** for-author

The last call is 21:08:47Z. Only 65,138 Bash calls fall before 21:07, so the 65,154 total needs an end time of 21:08.

**Evidence:** `R/n1.out`, `R/n4.out`

---

## Claim 8: "Replaying the calls made after a session's first web fetch, and every stop ... gives 'ask' for exactly 67 calls. 54 ... approved ... 13 as declined. No call the guard asks about ran without a person's answer"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 7,017 replayed calls; does not establish calls made before a session's first fetch.
**Legibility-target:** for-orchestrator-synthesis

"asks not user answered" is empty (E1). The only other `user_temporary` records are 3 `AskUserQuestion` calls, which DOC says it leaves out.

**Evidence:** `R/n1.out`, `D/scan/guard_replay.py:55-57`

---

## Claim 9: "The transcripts' separate hook records show 31 Write and 23 Bash approvals from the guard, the same 54"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:23`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that 31 + 23 matches the `permissionDecision` split; does not establish what the hook records hold.
**Legibility-target:** for-orchestrator-synthesis

Hook attachment records are not in `calls.jsonl`. Checking needs a run of a `hooks_seen.py`-style scan over the live transcripts.

**Evidence:** `D/scan/ext.py`, `R/n1.out`

---

## Claim 10: "11 more calls are marked declined or cancelled that the guard does not ask about, and one that it refuses. They were commands running when stopped, or calls skipped with a held sibling"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the counts and result texts; does not establish for each `user-rejected` call that it was running rather than cancelled with a sibling.
**Legibility-target:** for-orchestrator-synthesis

11 replay as no answer and 1 as deny. Four carry skip or stop text; the rest carry the generic rejection text with waits of 0.1 to 113 seconds (E3).

**Evidence:** `R/n1.out`, `R/n3.out`

---

## Claim 11: "400 commands drawn at random (fixed seed) from the 54,037 distinct ones that ran unasked, and 200 more from the main thread's 5,020 ... none of the prompt reasons names [a missing file]"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pool sizes, seeds, stub shell, temp HOME, user-tier rules and the text of the reasons given; does not establish that missing files had no effect, because 98 of the 323 prompts carry no reason at all.
**Legibility-target:** for-orchestrator-synthesis

Both pools reproduce (E1). `mk.py` has `random.seed(20261223)`; `mk2.py` has `random.seed(7)`. One undisclosed filter: both scripts drop commands containing "credential".

**Evidence:** `D/probe/mk.py`, `D/probe/mk2.py`, `D/probe/cf.py`, `R/n4.out`

---

## Claim 12: the kinds table (31/6/24/6, approved 31/0/18/5, declined 0/6/6/1)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:40-44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 67 rows and totals; does not establish the redacted examples word for word.
**Legibility-target:** for-author

Both Write rows and all totals are exact. The 24/6 shell split comes from a pattern match in `v.py`, and it misfiles one command. The declined call at 2026-12-23T08:35 copies a clone and writes `skills/dev-cycle/SKILL.md` in it, so it is a policy-named scratch fixture and does not "only mention" a skill file. By the table's own definitions the rows are 23 (18 approved, 5 declined) and 7 (5 approved, 2 declined).

**Evidence:** `D/scan/v.py`, `R/n3.out` (command #20)

---

## Claim 13: who, how long, where, and what did not stop to ask

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:46-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every figure in the four bullets; does not separate waiting from run time, which DOC says itself.
**Legibility-target:** for-orchestrator-synthesis

- **Who:** 65 of 67 are subagent calls; the 2 main-thread asks are Writes.
- **Approved Bash:** median 541 s, 10 over 10 minutes, longest 86.5 minutes.
- **Approved Write:** median 33.8 s, longest 12.65 minutes. Other 13: up to 128.9 minutes.
- **Dates:** 8, 32, and 27 in two sessions.
- **Refusals:** 389 hook, 74 `safetyCheck`, 6 classifier (5 refused, 1 no verdict), 5 deny rule.

**Evidence:** `R/n1.out`

---

## Claim 14: the other-repositories table and the "approval might have prevented" paragraph

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:53-59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the feedback files report and that the path cause is fixed; does not establish that the 9 belegarth asks were on unprotected files. Five of them were on protected ones.
**Legibility-target:** for-orchestrator-synthesis

- **F-007:** "`CLAUDE.md` three times, two memory files, and also `app/build.gradle.kts` ... All 9 were approved" (`docs/working/feedback/belegarth-herald.md:207-221`). DOC's table omits that split, and it bears on Claim 31.
- **F-003 and F-011:** give the 3 shell commands, one an `awk` copy of a skill block that "is gone".
- **F-021:** has "basically every worktree" and "about 937 Write/Edit calls".
- **The fix:** the guard header, "Worktrees (file tools only)", covers both path parts (`hooks/guard-trusted-writes.py:64-90`). Taint shared across agents is not fixed, and DOC does not say it is.

**Evidence:** `docs/working/feedback/belegarth-herald.md:94-125,207-221,265-277`, `docs/working/feedback/philosophy-research.md:153-175`

---

## Claim 15: the by-shape table: "Of the 45 calls approved before the narrowing, 30 are native, 13 are not, and 2 belong to a rule set that removes the Bash tool. The narrowing took 5 of the 13"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:69-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored corpus result and row tallies; does not establish a fresh corpus run by me.
**Legibility-target:** for-orchestrator-synthesis

- The 2.1.357 corpus output is identical to the committed 2.1.354 one (`corpus identical`, `R/last.out`).
- The 13 split as 1 `cd`, 1 two-line, 1 expansion, 2 `$'…'`, 2 descriptors, 1 heredoc and 5 path-under-prefix.
- The 5 removed are named at `docs/working/research-2026-12-22-auto-approve-narrowing.md:83`.
- Old and new hooks give identical rows on all 400 (E4). The 10 gains all start with `cd` (E2).

**Evidence:** `R/last.out`, `R/n4.out`, `D/probe/res/compare-all.out`

---

## Claim 16: "The hook was added on 2026-07-09 because Claude Code could not match piped and compound commands"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:79`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date and recorded reason; does not establish Claude Code's behavior in July.
**Legibility-target:** for-orchestrator-synthesis

`git log --follow` ends at `6818d3515 2026-07-09 feat(hooks): version the auto-approve-allowed-commands hook`. Q-475 in `docs/working/questions.md` gives the same reason.

**Evidence:** `hooks/auto-approve-allowed-commands.sh`, `docs/working/questions.md`

---

## Claim 17a: the other-hooks table: what each hook does, "389 refusals, 67 asks", no live-verify refusal

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:87-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the guard's counts, the absence of a live-verify refusal, and the taint and audit hooks' stated jobs; does not establish the logging or reminder hooks' behavior, which I did not run.
**Legibility-target:** for-orchestrator-synthesis

All 389 hook rejections carry the guard's text and none mentions `Live-verified` (E1, E4). `web-taint-mark.py`'s docstring says "a top-level `systemMessage` is printed", which matches "and shows it".

**Evidence:** `R/n1.out`, `R/n4.out`, `hooks/web-taint-mark.py:1-23`, `hooks/claude-config-audit.sh:1-20`

---

## Claim 17b: "94 notices", "No finding seen", "A 2.3 MB log", "260 and 15 reminders"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:88-92`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only a plausibility check of the 94; does not establish any of the four figures.
**Legibility-target:** for-orchestrator-synthesis

They come from live transcripts and a log under `~/.claude`. The data shows 96 web calls (90 `WebFetch`, 6 `WebSearch`), so 94 is plausible.

**Evidence:** `R/n4.out`

---

## Claim 18: "A hook process of about 0.16 s per shell command goes"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:98`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited review's timings; I did not re-time the hook.
**Legibility-target:** for-author

The cited review gives 163 ms for the old hook, the one in the installed image: "| 268 KB | 163 ms | 229 ms | 181 ms |" (`docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:34`). The version on main, which is what would be deleted, measured 229 ms. Say "0.16 s as installed, 0.23 s as on main". The other figures in that row hold: 1,073 and 759 lines, and 0 of 600.

**Evidence:** `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:33-34,63`, `R/n2.out`

---

## Claim 19: the widening table's default-mode numbers, and "The main-thread sample gives 177 of 200 for every row marked †"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:116-129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number and the leak column against the leak probes; does not establish the "whatever the classifier passes" cells.
**Legibility-target:** for-orchestrator-synthesis

323, 323, 322, 312, 313, 311 (174 of 200) and 0 all reproduce (E2). The author's results hold no main-thread run for the "Restore what 54f4eb4c removed" row. I ran it, and it is true: `main-old-proj {'RAN': 23, 'PROMPTED': 177}`. The restore row's risks match `docs/working/research-2026-12-22-auto-approve-narrowing.md:21-23`. The table lacks a `PermissionRequest` row (Claim 5).

**Evidence:** `R/n2.out`, `R/probe.out`

---

## Claim 20a: "Of the 323, 273 begin by changing or setting a folder"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:131`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the count under several definitions; does not settle which definition was meant.
**Legibility-target:** for-author

273 counts commands with such a line anywhere, because the pattern runs in multi-line mode. Anchored at the start it is 270. 213 literally start with `cd`.

**Evidence:** `D/probe/gain.py`, `R/n2.out`

---

## Claim 20b: "187 use a variable ... and 4 are single simple commands"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both counts, with "use" including setting one; does not establish that the variable caused the prompt.
**Legibility-target:** for-orchestrator-synthesis

Both reproduce (E2).

**Evidence:** `R/n2.out`

---

## Claim 20c: "174 run an interpreter"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:131`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of prompted commands naming an interpreter; about 100 is an upper estimate, since a quoted or searched-for word also counts.
**Legibility-target:** for-author

The counting pattern is `\b(python3?|bash|sh|node)\b` (`D/probe/gain.py`), which also matches the `.sh` in any file name. Of the 174, only 99 hold an interpreter as a word of its own. The other 75 match only a file extension or path; 3 of those run a `.sh` file directly (`R/last.out`). Fix: "about 100 run an interpreter".

**Evidence:** `D/probe/gain.py`, `R/last.out`

---

## Claim 20d: "Claude Code says of most that part of the command cannot be checked before it runs"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:131`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded reason text of all 323 prompts; does not establish the unstated cause of the 98 with no reason.
**Legibility-target:** for-author

134 of 323 (41%) say "can't be checked before it runs"; 142 (44%) say "can't be checked" in any form. 98 give no reason. 69 give a different one: the command changes folder before a version-control command. It is a majority only of the 225 that state a reason. The larger point, that prompts are about form, is not undermined.

**Evidence:** `R/n2.out`, `R/n4.out`

---

## Claim 21: the Q-098 leak table

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:137-143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 16 cells as "prompt or no prompt" under a stub shell; does not establish that each command, once run, does the damage described.
**Legibility-target:** for-orchestrator-synthesis

Every cell matches the stored `cf-leak-*` results. The `git status` row runs with no rules, as DOC says. With the 8 rules and no hook, `git log --output` still runs and `git diff --no-index` asks (`R/probe.out`).

**Evidence:** `D/probe/res/cf-leak-none.json`, `D/probe/res/cf-leak-small-new.json`, `D/probe/res/cf-leak-wide.json`, `D/probe/res/cf-leak-wide-new.json`

---

## Claim 22: "Does a smaller list stand on its own? Yes in effect: 8 rules gain 10 of the 11 commands the 778 gain"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:145`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gain with and without the hook on the 400; does not establish other samples.
**Legibility-target:** for-author

The 10 of 11 needs the hook. The author's own run of the 8 rules without it gains 0 (`cf-nat-small.json`: 323 prompts), and DOC never reports that. Since DOC recommends retiring the hook, say "only with the hook; the 8 rules alone gain 0". `:185` ("useful only with the hook") is consistent with this.

**Evidence:** `R/n2.out` (`nat-proj nat-small gain 0`)

---

## Claim 23: "a shell `sed -i` on `skills/NAME/SKILL.md` by its relative path, and a shell write to a memory file. Neither draws an answer"; "A shell write to the `jobs/` folder draws no answer today"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:150,156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these spellings in a marked session; does not establish others. `sed -i` on `AGENTS.md` does ask.
**Legibility-target:** for-orchestrator-synthesis

`SOFT_FRAG` needs `\.claude/(skills|memories|commands|agents)` or a named instruction file (`hooks/guard-trusted-writes.py:606-608`). A relative `skills/` path and the real `memory/` folder match neither.

**Evidence:** `R/gcheck.out`, `hooks/guard-trusted-writes.py:606-625`

---

## Claim 24: G1: "a subagent's shell command is refused with advice, not asked about | 30, as refusals | Nothing"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fix branch's guard on all 67 asks with `agent_id` set for subagents; does not establish that the unreviewed branch will merge unchanged.
**Legibility-target:** for-orchestrator-synthesis

Fix-branch replay: 30 Bash deny, 37 Write still ask. The branch passes `subagent_bash=bool(data.get("agent_id"))` and emits a deny with the advice text.

**Evidence:** `R/n3.out`, `R/gfix.py`

---

## Claim 25: G2: "37; all 67 with G1"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that all 37 paths lie in the two named folders; does not establish that an implementation can recognise the scratchpad safely.
**Legibility-target:** for-orchestrator-synthesis

31 are under `~/.claude/jobs/<id>/tmp/` and 6 under `/tmp/claude-1000/s/<id>/scratchpad/`.

**Evidence:** `R/n1.out`, `R/n3.out`

---

## Claim 26: G3: "An agent steered by a web page edits a skill, `AGENTS.md` or a memory with nobody asked. Repository files still pass review before they merge; memories do not | The two shell routes above"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:157` (also `:166`, `:267`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which targets lose the guard's ask; does not establish whether Claude Code's own checks or the classifier would stop a project-settings write.
**Legibility-target:** for-author

True for what it names, but it leaves out the most sensitive targets. The ask tier also covers "a PROJECT's own .claude/ (settings*.json, hooks/**; Q-026), and managed-settings.json. No deny rule names these, so deferring would leave them with no gate at all" (`hooks/guard-trusted-writes.py:55-58`).
- **Not covered by "review before they merge":** such a file takes effect in the working tree, and may be untracked.
- **Not covered by the shell routes:** the guard denies a shell write to `.claude/settings.json` (`R/gcheck.out`). G3 would open a route that is closed today.
- **"The ask caught no protected write in 30 days" (`:166`)** holds here. In belegarth-herald, 5 of the 9 asks were on `CLAUDE.md` or memory files (Claim 14).

**Evidence:** `hooks/guard-trusted-writes.py:55-58,379-393`, `R/gcheck.out`

---

## Claim 27: "the cycle now holds those back in any session that has fetched a page"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:166` (also `:270`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded practice; does not establish that anything enforces it.
**Legibility-target:** for-orchestrator-synthesis

"The cycle does not dispatch a skill-editing build from a session that has fetched web pages." (`docs/roadmap.md:517`)

**Evidence:** `docs/roadmap.md:517`

---

## Claim 28: decision-log rows 23, 53, 64 and 88, Q-098, Q-506, constraint glosses, FP-016 and FP-185

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:125,135,155,162,172,205`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited item against its source text; does not establish that the three named failure patterns are the grep's only relevant hits.
**Legibility-target:** for-orchestrator-synthesis

- **Rows:** 23 (wiring, July 30), 53 (accepted gaps) and 64 (shape allowlist) all concern this hook. Row 88 records no sandbox.
- **Questions:** Q-506 is answered `[1]`, re-dispatch. Q-098 is the shelved allow list.
- **Patterns:** FP-016 reads "test-makes-live-llm-call" and FP-185 "cause:overbroad-guard".
- **Constraints:** H2, H3, S1, S5, S6 and S10 match `docs/constraints.md`.

**Evidence:** `docs/decisions/log.md:46,76,87,111`, `docs/failure-patterns.md:158,327`, `docs/constraints.md:6-23`, `docs/working/questions-archive.md`, `docs/working/watching.md`

---

## Claim 29: "a long command looks like a wait, and 12 such calls did"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 12 non-ask stops' recorded waits; does not affect any stop count.
**Legibility-target:** for-author

The 12 are the "11 and one" of `:27`, but they are not all long commands. Some lasted 0.1 to 0.4 seconds, and the longest were calls skipped beside a held one. Say "12 stopped or skipped calls could be mistaken for waits".

**Evidence:** `R/n3.out`

---

## Claim 30: undo costs: "the start-up merge drops and adds hook entries by where they live"; "the merge never removes a rule the wiring stops carrying"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:184-185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge program read whole; I did not run a merge. Does not establish a bare host with hand-wired hooks.
**Legibility-target:** for-orchestrator-synthesis

"A hook group is 'ours' by PROVENANCE: every command in it runs something under $dir/hooks/", and "any other rule the wiring no longer carries is never removed" (`hooks/lib/wiring-merge.jq:19-29`). The code matches: the hooks reduce filters on `contains($dir + "/hooks/")`, and the permissions reduce subtracts only current rules and their legacy forms. `PreToolUse` stays in the wiring after a retirement, so the stale entry is dropped.

**Evidence:** `hooks/lib/wiring-merge.jq:1-79`

---

## Claim 31: invariants: deny beats a hook's "allow"; the guard's asks read the marker `web-taint-mark.py` writes

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:193-195`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited re-test result and `soft_gate`; I did not re-run P1 or P2.
**Legibility-target:** for-orchestrator-synthesis

The re-test's row reads "A hook `allow` does not override deny ... **Still holds.** | P1, P2" (`docs/working/research-2026-12-15-permission-premises-retest.md:16`). `soft_gate` calls `taint_state(sid)`, which stats `TAINT_DIR / sid` (`hooks/guard-trusted-writes.py:248-281`).

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:16`, `hooks/guard-trusted-writes.py:248-281`

---

## Claim 32: "found the same cause for one session (23 shell asks and 2 writes) and built G1"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:199`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers against the fix branch's document and this data; does not dispute the shared cause.
**Legibility-target:** for-author

The 23 and 2 are replay answers that include calls from before the session's first fetch: "Some of the short ones came before the session's first fetch, so they were not asked at the time". By DOC's own count that session really asked 20 shell commands and 1 Write. Say so, or the two documents look inconsistent.

**Evidence:** `R/n4.out`, `fix/loops-stuck-on-approval:docs/working/research-2026-12-23-loops-stuck-on-approval.md:24-34`

---

## Claim 33: "`README.md`, `guides/bare-host-hook-wiring.md`, the comment block in `hooks/wiring.json` and `test/link-claude-home-wiring.bats` name it too"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:218`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files outside `docs/`, `archive/` and `runs/`; does not establish what each needs changed.
**Legibility-target:** for-author

All four do. `devcontainer-config/Dockerfile` is missing: "shfmt — the shell parser the auto-approve-allowed-commands hook depends on" (`:144`). Retiring the hook touches that layer's stated reason.

**Evidence:** `devcontainer-config/Dockerfile:144-163`, `README.md:163`

---

## Claim 34: Q-475 draft, title question: "now that it approves nothing Claude Code does not already run"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:226`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim against actual use and the corpus; does not weigh the recommendation.
**Legibility-target:** for-author

True of the 8 approvals seen in use. As a statement about the hook it is too broad: after the narrowing it still approves 8 corpus calls Claude Code asks about (13 less 5), and 10 of 400 with the eight rules, which the same draft says further down. Precise: "now that everything it approved here in 30 days runs without it".

**Evidence:** `R/n2.out`, `D/probe/res/compare-all.out`

---

## Claim 35: Q-475 draft, remaining numbers and options

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:228-243`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 8 of 65,154, 323, 0, 10, about 1,800 and 1,000 lines, both leaks and the undo cost; does not establish that the classifier is skipped in `auto` mode, which DOC marks as inferred. Option [1]'s "ask again" applies only to projects with `cd` and `git` rules, a qualifier `:98` has and the draft lacks.
**Legibility-target:** for-orchestrator-synthesis

1,073 + 759 = 1,832 lines. Both leak commands run under the 8 rules plus the hook. `auto` is recorded on the main thread of 54 of the 55 sessions (E4).

**Evidence:** `R/n2.out`, `R/n4.out`, `R/probe.out`

---

## Claim 36: write-guard draft, counts: "67 in 30 days, some held for over an hour ... 30 were shell commands ... 37 were scratch files", and the dates in option [3]

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:259-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and that each of the three dates has at least one Write ask that the Q-506 fix would leave; "some" over an hour is exactly 2.
**Legibility-target:** for-orchestrator-synthesis

Write asks by date: 5, 31 and 1. Over an hour: one approved (86.5 minutes) and one not (128.9 minutes), both shell commands.

**Evidence:** `R/n1.out`, `R/n3.out`

---

## Claim 37: write-guard draft, option [1]: "A planted file could mislead a session started inside a scratch folder. None normally is"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:266`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sessions recorded in this data; does not establish that any of them could have loaded a planted file.
**Legibility-target:** for-author

Working sessions do not start there, but probe sessions do. The same data holds 5 transcript projects whose starting folder is inside a session scratchpad (the 2026-12-04 and 2026-12-15 probes), plus others under `/tmp`. Precise: "only this repo's own probe sessions start there".

**Evidence:** `R/n1.out` (the `projects` line)

---

## Claim 38: write-guard draft: "No allow rule, approving hook or permission mode can lift this ask. Only the guard can."

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:262`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 5; listed separately because this text goes to the owner.
**Legibility-target:** for-author

An approving hook can: a `PermissionRequest` hook answering "allow" ran 9 of 9 asked commands (`R/preq.out`). The allow-rule and mode parts hold. Drop "approving hook" and "Only the guard can", or name the exception and why it is not recommended.

**Evidence:** `R/preq.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/working/research-2026-12-23-auto-approve-widening.md:13`, `:178`): a `PermissionRequest` hook lifts a guard ask, 9 of 9. Narrow the claim and add or reject that option.
- **Claim 38** (`:262`): the same false statement, in the owner's entry.
- **Claim 20c** (`:131`): "174 run an interpreter" counts `.sh` file names; the real figure is about 100.
- **Claim 20d** (`:131`): "of most" is 134 of 323 (41%); 98 prompts give no reason.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`:11`): one of the 30 edited and committed `docs/failure-patterns.md`; one wrote a scratch copy of a skill.
- **Claim 7b** (`:19`): the data ends at 21:08 UTC, not 21:06.
- **Claim 12** (`:42-43`): 24 and 6 should be 23 and 7 (approved 18 and 5; declined 5 and 2).
- **Claim 18** (`:98`): 0.16 s is the installed hook; the one on main measured 0.23 s.
- **Claim 20a** (`:131`): 273 have such a line; 270 begin with it.
- **Claim 22** (`:145`): the 8 rules gain 10 only with the hook; alone they gain 0.
- **Claim 26** (`:157`, `:267`): G3 also drops the ask on a project's `.claude/settings*.json` and hooks, which the shell cannot write today.
- **Claim 29** (`:176`): the 12 were not all long commands.
- **Claim 32** (`:199`): 23 and 2 are replay counts; that session really asked 20 and 1.
- **Claim 33** (`:218`): add `devcontainer-config/Dockerfile`.
- **Claim 34** (`:226`): limit to "approved here in 30 days".
- **Claim 37** (`:266`): probe sessions do start in scratch folders.

### Unverifiable
- **Claim 9** (`:23`): needs the transcripts' hook records.
- **Claim 17b** (`:88-92`): 94, 260, 15 and 2.3 MB need live transcripts and the usage log.

## Goal-Alignment Note

- **Success criterion:** a complete fact-check report in the final message, structured per the code-fact-check skill, in service of a document the owner can use to decide which permission hooks to retire or widen.
- **Answered:** all ten areas in the brief. The core measurements (67 stops, 8 of 65,154, the default-mode table, the leak table, G1 and G2) reproduce, most of them by re-running. The retire-the-hook evidence stands. The guard question's evidence stands except the "only the guard can" premise.
- **Out of scope:** whether G2 or retiring the hook is the right choice, how G2 should be built, and whether a `PermissionRequest` hook would be wise.
- **Escalate:**
  1. Fix Claims 5 and 38 before either draft reaches the owner.
  2. Fix Claim 26 as well: option [2] of the guard entry understates what it opens.
  3. My `PermissionRequest` result is headless and main-thread only. Whether it also lifts a background subagent's ask, the case behind 65 of the 67 stops, is untested.
  4. The skill asks for confirmed fabrications to be logged in `docs/reviews/hallucination-patterns.md`. I changed nothing in the repo. Claim 5 is the only candidate, and it is an over-generalisation from an incomplete probe more than an invented symbol.

`git status` in the worktree is clean, and no process I started is still running.
