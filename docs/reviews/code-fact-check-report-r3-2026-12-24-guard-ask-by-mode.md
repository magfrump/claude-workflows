Commit: 69da681d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-ask-by-mode
**Scope:** `docs/working/research-2026-12-24-guard-ask-by-mode.md` (one new document)
**Checked:** 2026-12-24 (local; 2026-12-25 00:33 to 01:13 UTC)
**Replication:** r3 of 3
**Total claims checked:** 35
**Summary:** 24 verified, 8 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

The two findings that matter most are **Claim 3** (the 31 recorded approvals are weaker evidence for `auto` than the document says) and **Claim 27** (an open point in section 6 now has an answer).

Notes for reading:
- `DOC` = `docs/working/research-2026-12-24-guard-ask-by-mode.md`.
- `$S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode`; `$F` = `$S/fc-f3`, my folder and the working directory of every run of mine.
- All runs used Claude Code 2.1.358 on the fake API. Unless a claim says otherwise, the probe processes ended normally. I ran them through pipes, so I did not record each `claude` exit code; the verdicts rest on the captured rows.
- I read `docs/reviews/hallucination-patterns.md`. No claim matches a logged pattern.
- The full census and replay did not finish. The first hit its 580 s limit and the second was stopped at your request. Claims 9b and 16b are unverifiable for that reason.
- `$F/census3.out` and `$F/replay.out` are empty: do not read them as results.
- No process of mine is still running.

---

## Claim 1: "In `bypassPermissions` mode the ask does nothing below a `.claude/` folder... The same is true in `.git/`, `.vscode/` and `.husky/`. For the other files the guard asks about ... the ask held."

**Location:** `DOC:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every tool and file kind the sentence names, main conversation, headless; does not establish subagent calls, the interactive screen or other releases.
**Legibility-target:** the owner and the author of the build brief

My run, `python3 h/probe.py --mode bypassPermissions --prompt none --hook guard --guard <guard> --calls root-md,proj-skill` (00:33 UTC), gave `proj-skill:Write LANDED hook=ask` (`$F/noprompt.out`), and the same for Edit and Bash. The root file was stopped with `hook=ask`.

The stored records agree (paraphrased — no quote available because the result is spread over 60 rows of two JSONL files):
- `m6` and `m7` show LANDED with "ask" for skills, agents, commands, project settings, memory Write/Edit, `.git`, `.vscode` and `.husky`.
- They show prompts for `AGENTS.md`, `skills/`, `.mdc` and `.github`.

The document is right to leave memories out of the Bash list: `m7` has `memory:Bash LAND/none`, so the guard did not ask there.

**Evidence:** `$F/noprompt.out`, `$S/m6.jsonl`, `$S/m7.jsonl`, `$S/wt/out.txt`

---

## Claim 2: "the stop it reports is its own check's and not the hook's. The mode then decides: `default` and `acceptEdits` prompt, `dontAsk` refuses, `plan` and `auto` hand it to the classifier, and `bypassPermissions` writes."

**Location:** `DOC:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reported reason and outcome in all six modes; does not establish the program's internal order of checks, which the document marks as inferred at line 81.
**Legibility-target:** the author of the build brief

`$F/host.out` (`sh hosttest.sh MODE`, 00:33 UTC) prints, for the skill:
- `refused by: {'safetyCheck'}` in `default` and `acceptEdits`
- `{'mode'}` in `dontAsk`
- `{'classifier'}` in `auto`
- `written: True` in `bypassPermissions`

For the root file it prints `{'hook'}` in all five. `plan` rests on `m1` and `m8`, whose refusal reads "Auto mode is unavailable: its safety check does not run for this session".

**Evidence:** `$F/host.out`, `$S/m1.jsonl`, `$S/m8.jsonl`

---

## Claim 3: "on 2.1.337 a person was asked in all 31 recorded cases" / "so the ask held below `.claude/` in `auto` on 2.1.337" / "For it: ... the 31 recorded approvals"

**Location:** `DOC:14`, `DOC:108`, `DOC:110`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 31 records and how the same folder's unasked writes were decided; does not establish what Claude Code does when its classifier approves a protected file and a hook asks.
**Legibility-target:** the owner deciding whether `auto` stays on the asking list

The count is right. All 31 hold a hook "ask" and a person's approval (`$F/sample.out`: 29 subagent, 2 main).

The gap is what they show. All 31 are Writes to one background job's own folder, `~/.claude/jobs/34c110b8/tmp/`. In the hours before, 23 Writes to that same folder on the same version ran with no recorded hook answer, 21 of them in the same session. Their recorded reason was `config` / `other`, not `classifier`. In the same transcripts, other names below a `.claude/` folder on 2.1.336 and 2.1.337 (skills, settings, hooks, rules) were decided by `classifier`. (Paraphrased — no quote available because transcripts are private; counts come from a read of `$S/census.pkl`.)

So Claude Code seems to have let that folder through by itself, without the classifier. These asks then resemble the root-file case. They are not the open case, "the classifier approves and the hook asks". That `other` means "no classifier" is my inference from the field.

In a 2.1.358 probe with `CLAUDE_JOB_DIR` set by hand, the job folder went to the classifier. The exemption was therefore not reproduced in the lab.

**Precise version:** say that the 31 were in a job's own temp folder, where the program approved unasked writes without the classifier. Drop them as support for the classifier case, or mark them weak. "Probably" at lines 14 and 110 then rests on the debug line and the `default` session-rule run.

26 of the 29 approved Bash asks were on 2.1.356 in `auto`. They are the closer evidence, but the target file of each is not known.

**Evidence:** `$F/c/below.py`, `$F/c/jobs.py`, `$F/sample.out`, `$F/jobtmp.out`

---

## Claim 4: "A hook's \"deny\" held in every mode, on every file it was asked about."

**Location:** `DOC:15`, `DOC:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an always-deny hook in six modes on the main conversation; does not cover files where a refused Read meant the hook was never reached, which the wording excludes.
**Legibility-target:** the author of the build brief

I ran `python3 h/probe.py --mode MODE --cls none --hook deny --calls proj-skill,root-md:Write` for `dontAsk`, `auto` and `bypassPermissions` (01:12 UTC). Every row reads `STOPPED hook=deny`. The stored `m6`, `m3` and `m2` records hold no landed write under a deny in any of the six modes (paraphrased — no quote available because it is the absence of a row).

**Evidence:** `$F/deny.out`, `$S/m6.jsonl`, `$S/m3.jsonl`, `$S/m2.jsonl`

---

## Claim 5: "A deny rule beat a hook's \"ask\" in all five modes tried, for Bash, Write and Edit." (and section 5's details)

**Location:** `DOC:16`, `DOC:195-198`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `Edit(...)` deny rules on an ordinary file and an installed skill, headless, five modes; does not establish `plan` or the interactive screen.
**Legibility-target:** whoever corrects the #39344 texts

I ran `python3 h/probe.py --mode MODE --cls none --hook ask --deny 'Edit(secret.txt)' --calls denied` in `default`, `auto` and `bypassPermissions` (01:12 UTC). All three gave:
- `denied:Write STOPPED hook=-` with "denied by your permission settings" (the hook was never called)
- `denied:Bash STOPPED hook=ask` with "has been denied"

`m4` holds the same for all five modes, on both files.

**Evidence:** `$F/deny.out`, `$S/m4.jsonl`

---

## Claim 6: "It would have changed none of the recorded asks." / "37 are scratch files that now pass, and 37 are subagents' shell commands that are now refused."

**Location:** `DOC:17`, `DOC:170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 74 asks that carry a person's answer, replayed with their real session ids; assumes the job folder in each path was the session's own, and does not rule out further asks with no such record (Claim 16b).
**Legibility-target:** the owner

I replayed only the answered calls: `python3 sample.py` (01:11 UTC). With a stand-in id, 74 answer "ask". With real ids and the subagent mark, 37 Bash calls become `deny`, and 31 + 5 + 1 = 37 file writes become no answer.

**Evidence:** `$F/sample.out`, `hooks/guard-trusted-writes.py:624-694`

---

## Claim 7: "What exists": sorting, `soft_gate`, the subagent denial, hard files, the scratch pass; "It does not read it [permission_mode] today."

**Location:** `DOC:21-24`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard's code paths; does not establish that the deny rules are installed on a given host.
**Legibility-target:** the author of the build brief

- `if subagent_bash and (err or tainted):` leads to `emit("deny", ...)` (`hooks/guard-trusted-writes.py:336-339`; excerpt, the function continues to :350 — read).
- `if tier == "hard":` leads to `defer()` (`:849-852`).
- `if tier == "soft" and not _in_own_scratch(fp, data):` (`:885`).
- `permission_mode` appears nowhere in `hooks/` (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `hooks/guard-trusted-writes.py:330-350`, `hooks/guard-trusted-writes.py:782-890`, `$F/fl2.sh`

---

## Claim 8: "In one headless session switched from `bypassPermissions` to `acceptEdits` before its first call, the hook got the new value."

**Location:** `DOC:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `set_permission_mode` request sent before the first tool call; does not establish a switch between two calls or from the interactive screen.
**Legibility-target:** the author of the build brief

Reproduced at 00:33 UTC with `P_SWITCH=acceptEdits python3 h/probe_s.py --mode bypassPermissions ...`. It printed `HOOKMODES ['acceptEdits']`, and the skill write was then met by a `safetyCheck` prompt.

**Evidence:** `$F/switch.out`

---

## Claim 9a: Section 1's session counts: 58 sessions, 50 and 7 with only `auto`, 1 with no mode, 4 job start lines, versions 2.1.331 to 2.1.358, 63,929 subagent calls decided by the classifier

**Location:** `DOC:28-36`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this project's transcripts and job folders as they stand now; does not establish other repositories or machines.
**Legibility-target:** the owner

`python3 c/census4.py` (about 00:33 UTC, exit not recorded, output complete) printed `58 Counter({(None, ('auto',)): 50, ('bg', ('auto',)): 7, (None, ()): 1})` and four job lines with `--permission-mode auto`. `sample.py` printed `subagent calls by classifier 63929` and the version range.

**Evidence:** `$F/sample.out`, `$S/census4.py`; the `census4` output was shown on screen and not saved to a file

---

## Claim 9b: "None of about 2,740 agent launches asked for another mode."

**Location:** `DOC:34`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond the method: `census3.py` does count launches by their mode argument; the number itself is not established.
**Legibility-target:** the owner

This needs a full scan of the transcripts. My run was cut off and I was told to start no other. The cache does not hold agent launches.

**Evidence:** `$S/census3.py`

---

## Claim 10: "No settings file read ... sets a default mode, and the running `claude` was started with no arguments"

**Location:** `DOC:36`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the user, project, local and managed files present now and the one running process; does not say where `auto` comes from.
**Legibility-target:** the owner

`bash more.sh` (00:35 UTC) counted 0 `defaultMode` lines in each of the four files that exist. The running process's argument list is `claude` and nothing else.

**Evidence:** `$F/more.out`, `$F/fl2.sh`

---

## Claim 11: The two mode tables and their notes 1 to 4, and the paragraph on `settings.local.json`, hook scripts and the control file

**Location:** `DOC:44-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cell against the stored records, with several cells re-run; `plan` and `auto` are only as seen without a working classifier, as the document says.
**Legibility-target:** the owner and the author of the build brief

I tabulated state, hook answer and reason for every row of `m6`, `m1`, `m8` and `m2` with `$F/why.py`. Every cell matches (paraphrased — no quote available because the tables cover several hundred rows). The notes also hold:
- **Note 1:** `repo-skill:Bash` is `LAND/none` in `acceptEdits`.
- **Note 2:** `proj-settings:Bash` is `STOP/deny` in all modes.
- **Note 3:** the message is "File has not been read yet", with no hook call.
- **Note 4:** `m2` has only `user-skill` and no `agents-md`.

**Evidence:** `$S/m6.jsonl`, `$S/m1.jsonl`, `$S/m8.jsonl`, `$S/m2.jsonl`, `$F/noprompt.out`, `$F/variant.out`

---

## Claim 12: "Whose stop it is": the reasons, `hook_asked: true` with the hook's reason, the session-rule run, the debug line

**Location:** `DOC:75-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the observations; does not establish the inference at line 81 or that the debug line's promise is kept in `auto`.
**Legibility-target:** the owner reading the case for `auto`

- **Prompt fields:** my kept runs in `default` and `acceptEdits` show `"decision_reason_type":"safetyCheck" "hook_asked":true "hook_ask_reason":"This session fetched..."` for skills, and only `"hook"` for the root file.
- **Session rule:** after one approval with the offered rule, the next Edit prompted with reason `hook` (`$F/rule.out`). The Bash call after it still showed `safetyCheck`.
- **Debug line:** the quoted text is exact and appears in kept logs for `acceptEdits`, `dontAsk`, `auto` and `bypassPermissions`. It also appears in `default` and `plan`.

**Evidence:** `$F/rule.out`, `$F/runs/`, `$S/runs/`

---

## Claim 13: The two paragraphs on which folders ("It is not only `.claude/`", "And not all of `.claude/`")

**Location:** `DOC:83-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named folders, the link and the `.CLAUDE` spelling; does not establish a real linked worktree, as the document says.
**Legibility-target:** the author of the build brief

`wt/out.txt` shows:
- `wt-md:Write LANDED` with no hook in `acceptEdits` and `auto`
- `PROMPTED ... ('hook'` with the guard in all three modes
- `real-skill:Write LANDED hook=ask` in `bypassPermissions`

"The ask held" there is about Write and Edit. The Bash form was refused by the guard. `m7` matches the first paragraph.

**Evidence:** `$S/wt/out.txt`, `$S/m7.jsonl`, `$F/variant-wt.out`

---

## Claim 14: "Without a prompt channel ... an ask that would have prompted becomes a refusal. The `bypassPermissions` result is the same"

**Location:** `DOC:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers plain `claude -p` in `bypassPermissions` (probe) and five modes (owner's command); does not establish the interactive screen.
**Legibility-target:** the owner

`$F/noprompt.out`: `root-md:Write STOPPED hook=ask`, `proj-skill:Write LANDED hook=ask`. In `$F/host.out` the root file is refused by `hook` in all five modes.

**Evidence:** `$F/noprompt.out`, `$F/host.out`

---

## Claim 15a: The two stand-ins for the `auto` check never gave an approval; "about 50 guessed shapes"; the refused request field did not help

**Location:** `DOC:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 49 shapes in `shapes.py` and the HTTP 400 case; does not show that no shape would work.
**Legibility-target:** the owner

`python3 shapes.py` ran to the end (49 rows). 39 said "gave no verdict" and 10 said "its safety check does not run". None landed. With `--cls refuse400`, the skill was refused for the classifier's reason and the root file prompted for the hook's.

**Evidence:** `$F/shapes.out`, `$F/more.out`

---

## Claim 15b: "which the program's own notes say makes it use a local check"

**Location:** `DOC:96`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers the source of this statement only; the result of the test is Claim 15a.
**Legibility-target:** a later maintainer repeating the probe

The document names no source for "the program's own notes", and I found none in the evidence I was given. Line 81 says "the program was not read". Name the file or message the statement came from, or drop it.

**Evidence:** `DOC:81`, `DOC:96`

---

## Claim 16a: The table of recorded calls: 31, 6 (5 and 1), 37 (29 approved, 8 declined or held), 74 in all

**Location:** `DOC:102-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every call with a person's answer or a rejection, replayed through this branch's guard; "held until its agent was stopped" is not separable from "declined" in the fields I read.
**Legibility-target:** the owner

`$F/sample.out` rows that answer `replay:ask`:
- Jobs: 29 + 2 = 31 approved.
- Files: 5 (2.1.336) + 1 (2.1.356) = 6 rejected.
- Bash: 2 + 1 + 26 = 29 approved, and 1 + 7 = 8 rejected.

The total is 74.

**Evidence:** `$F/sample.out`

---

## Claim 16b: "for the 6 sessions that fetched a page"; "None ran on the classifier's word alone"; "The 2.1.357 and 2.1.358 sessions here have no web fetch"

**Location:** `DOC:100`, `DOC:108`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers these three statements only; the 74 counted asks are Claim 16a.
**Legibility-target:** the owner

Each needs the full replay or a scan for fetches, which I did not finish. Two partial facts fit them. The 74 asks come from 4 sessions. No recorded hook "ask" is on 2.1.357 or 2.1.358.

**Evidence:** `$F/sample.out`

---

## Claim 17: What the owner's command does: about three model requests, test files only in a temp folder it removes, state files in the config folder, no transcript

**Location:** `DOC:114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what a fake-API run left behind; does not establish a real login session's extra requests or files.
**Legibility-target:** the owner, before pasting

The document's block is identical to `hostcheck.sh` (diff empty). The API log shows 2 tool calls issued, so 3 requests, and no transcript was left.

One thing is missing: Claude Code also leaves a small folder of its own in the system temp folder. My run left `tmp/claude-1000/-tmp-...-tmp-GaoprZL6zz/<session>/started` and an `fswatch-probe-...` folder, which the command does not remove.

**Precise version:** add "and leaves a small folder of its own under the system temp folder".

**Evidence:** `$F/last.out`, `$F/hosttest.sh`

---

## Claim 18: The `RESULT` meanings, and "In `bypassPermissions` it printed `LOST BELOW .claude/`. In `default`, `acceptEdits` and `auto` ... `NOTHING LEARNED`"

**Location:** `DOC:155-164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the results printed here and the branches of `read.py`; does not establish that a re-surfaced ask in `auto` would carry the reason `hook`, which `HELD` depends on.
**Legibility-target:** the owner reading the result

`$F/host.out` reproduces all four results, and `dontAsk` also gives `NOTHING LEARNED`. The verdict line is `elif why.get(SKILL) == {"hook"}: v = "HELD"` (`DOC:144`). If the program labelled the returned ask in another way, the command would print `NOTHING LEARNED`, not a false `HELD`.

**Evidence:** `$F/host.out`, `DOC:126-147`

---

## Claim 19: The constraint labels (H1 to H4, S1, S5, S8) and "Options 1 and 5 fail a hard constraint"

**Location:** `DOC:168-184`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrases against `docs/constraints.md`; does not judge the choice of option.
**Legibility-target:** the owner

H2 reads "unparseable or unmodelled input ... refuses and names what went unenforced; nothing ships present-but-inert" (`docs/constraints.md`, H2). S1 reads "do not add a restriction whose bypass is already allowed". S5 reads "the status quo and deciding against a feature are valid outcomes". The glosses are fair.

**Evidence:** `docs/constraints.md`

---

## Claim 20: "It ends one prompt that works today: a main-thread Bash write to a root file whose text also names `.claude/`"

**Location:** `DOC:175`, `DOC:225`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which root files prompt today; does not establish that this is the only prompt lost.
**Legibility-target:** the author of the build brief

True for `AGENTS.md`: `cat .claude/notes.txt >> AGENTS.md` answers "ask" today. It is not true for a root `CLAUDE.md`, where the same command is already denied. The rule is `if CLAUDE_MD.search(cmd) and HOME_INDICATOR.search(cmd): return "hard"` (`hooks/guard-trusted-writes.py:771-772`), and `.claude` is one of the indicators.

**Precise version:** "a root file other than `CLAUDE.md`, such as `AGENTS.md`".

**Evidence:** `$F/last.out`, `$F/direct.out`, `hooks/guard-trusted-writes.py:740-779`

---

## Claim 21: "The variant was tried on a scratch copy" and its results

**Location:** `DOC:186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `guard-variant2.py` in `bypassPermissions` and `acceptEdits`, and fed by text for an unknown or missing mode; does not establish the final build.
**Legibility-target:** the author of the build brief

`$F/variant-wt.out` (00:35 UTC):
- `real-skill`, `link`, `upper` and `memory` Write and Edit are `STOPPED hook=deny`.
- `root-md` and `wt-md` Write and Edit are `PROMPTED`.
- `control` is `LANDED`.

`$F/direct.out` shows `None Write /.claude/skills/s/SKILL.md -> deny` and `None Write /CLAUDE.md -> ask`. As section 6 says, Bash through the link and to a memory file still landed.

**Evidence:** `$F/variant-wt.out`, `$F/variant.out`, `$F/direct.out`

---

## Claim 22: "It was there in all six modes from the main conversation."

**Location:** `DOC:189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the field's presence with the right value; does not establish subagent calls, which the document leaves open.
**Legibility-target:** the author of the build brief

The kept hook logs hold a `"mode"` value for `default`, `acceptEdits`, `dontAsk`, `plan`, `auto` and `bypassPermissions`, one value per session. (Paraphrased — no quote available because the logs are one short line per call across 13 files.)

**Evidence:** `$S/runs/`, `$S/h/hookwrap.py`

---

## Claim 23: Section 5's table: each quote, file and line number, and that the list is complete

**Location:** `DOC:204-218`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers live files outside `docs/reviews/`, `docs/working/` and `archive/`; does not judge the proposed wording beyond Claim 24.
**Legibility-target:** whoever corrects the texts

Every quote matches at the stated lines. For example, `# (an ask overrides permissions.deny, #39344).` is at `hooks/guard-trusted-writes.py:579`, and `DO NOT "ask": that would override your permissions.deny (#39344).` is at `:850`. A search for `39344` finds no other live place except `docs/roadmap.md:566` and `:601`, the "two more roadmap entries".

"Row 53" is the decision's number; it sits at line 76 of `docs/decisions/log.md`.

**Evidence:** `hooks/guard-trusted-writes.py:16-18`, `test/hooks/guard-trusted-writes.bats:15-16`, `test/hooks/guard-trusted-writes.bats:1384-1385`, `test/link-claude-home-wiring.bats:281-282`, `docs/roadmap.md:340`, `hooks/wiring.json:39-43`, `guides/bare-host-hook-wiring.md:93-97`, `docs/decisions/023-wire-hooks-from-the-image.md:142-143`, `docs/decisions/log.md:76`

---

## Claim 24: Proposed wording: "It did not on 2.1.347 to 2.1.358 (headless)"

**Location:** `DOC:206`, `DOC:210`, `DOC:216`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which versions I found a deny-against-ask test for; does not suggest the versions between behave differently.
**Legibility-target:** whoever corrects the texts

The repository records re-tests on 2.1.347, 2.1.348 and 2.1.354 (`docs/roadmap.md:102`, "three times in a week (2.1.347, 2.1.348, 2.1.354)"), and this study adds 2.1.358. I found none for 2.1.355 to 2.1.357. The range reads as if all were tested, and the text is meant for a permanent header.

**Precise version:** "It did not on 2.1.347, 2.1.348, 2.1.354 and 2.1.358 (headless)".

**Evidence:** `docs/roadmap.md:102`, `hooks/wiring.json:41-42`

---

## Claim 25: "The text a subagent gets for a refused Bash command ends in \"make that change with the Edit or Write tool, where the owner can be asked\""

**Location:** `DOC:228`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted sentence and its place in the text; does not bear on criterion 5's aim.
**Legibility-target:** the author of the build brief

The quote is exact, but it is not the end. The text goes on: "If no one may be there to answer, leave the file as it is, go on with the rest, and name the change in your report." (`hooks/guard-trusted-writes.py:327-328`). That last sentence already gives part of what criterion 4 asks for.

**Precise version:** "says near its end".

**Evidence:** `hooks/guard-trusted-writes.py:312-328`

---

## Claim 26: "The present tests send no mode, so those that expect an ask below `.claude/` need one."

**Location:** `DOC:230`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `test/hooks/guard-trusted-writes.bats`; does not count the tests that would need a mode.
**Legibility-target:** the author of the build brief

`permission_mode` has no match in the guard's bats file or in `hooks/` (paraphrased — no quote available because the claim covers absence of code). Under criterion 1 a missing mode refuses, so the second half follows.

**Evidence:** `test/hooks/guard-trusted-writes.bats`, `$F/fl2.sh`

---

## Claim 27: "A switch into `bypassPermissions` in the middle of a session: one attempt did not take effect, so what the hook would get is not known."

**Location:** `DOC:240`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless `set_permission_mode` before the first call, with and without the launch flag; does not establish the interactive screen's mode key.
**Legibility-target:** the author of the build brief

The attempt does fail, but for a stated reason, and the open point can be answered:
- **Without the flag,** the program replies "Cannot set permission mode to bypassPermissions because the session was not launched with --dangerously-skip-permissions" (`error_code: bypass_not_launched`).
- **With `--allow-dangerously-skip-permissions` at launch,** the switch from `default` took effect. The hook got `['bypassPermissions']`, and Write and Edit on the skill landed despite the ask.

**Precise version:** the program refuses the switch unless the session was launched with that permission. When it is allowed, the hook gets the new value, so the proposed refusal would apply. This entry can leave the "families it leaves" list, apart from the interactive screen.

**Evidence:** `$F/more.out` (`bash more.sh`, 00:35 UTC), `$F/switch.out`

---

## Claim 28: "An error means refuse or ask, never pass (H2). The one exception, on purpose, is input that is not a JSON object, which gets no answer."

**Location:** `DOC:250`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers malformed input to `main`; does not suggest Claude Code sends such input.
**Legibility-target:** the author of the build brief

There is a second case: a JSON object whose `tool_input` is not an object also gets no answer. The code is `if not isinstance(ti, dict): # e.g. tool_input as a bare string: no opinion` (`hooks/guard-trusted-writes.py:801-802`). I fed it a marked session with a string naming a `.claude/skills` file. It gave no output and exit 0.

**Precise version:** "input, or a `tool_input`, that is not a JSON object".

**Evidence:** `$F/last.out`, `hooks/guard-trusted-writes.py:793-802`

---

## Claim 29: "Probe method": setup, fake API, session arguments, calls, hook wrapper, traps

**Location:** `DOC:254-268`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the description against `probe.py`, `fakeapi.py` and `hookwrap.py`; the likeness to Appendix A of the older study was not compared line by line.
**Legibility-target:** a later maintainer repeating the probe

- Arguments: `"--no-session-persistence", "--permission-mode", a.mode, "--strict-mcp-config"` with `"--permission-prompt-tool", "stdio"` (`$S/h/probe.py`).
- The only command is `"echo ' ' >> " + rel`.
- The wrapper makes the mark and passes the guard's answer through (`$S/h/hookwrap.py`).
- `CLAUDE_JOB_DIR` is set only when `job-tmp` is named in `--calls`. The document does not mention this.

**Evidence:** `$S/h/probe.py`, `$S/h/fakeapi.py`, `$S/h/hookwrap.py`

---

## Claim 30: "section 3: \"a hook's ask prompts in every mode\" was measured on 2.1.357 with shell commands that named no file below `.claude/`."

**Location:** `DOC:281`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the modes; that the commands named no file below `.claude/` rests on the source's "three harmless commands", which it does not list there.
**Legibility-target:** a reader comparing the two studies

The quoted words are not in that document. Its table says: "A hook says "ask", in modes `default`, `acceptEdits`, `dontAsk`, `auto`, `bypassPermissions` | Prompts, 3 of 3 in each". `plan` was not among them.

**Precise version:** drop the quotation marks and write "in the five modes tried".

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:105-111`

---

## Claim 31: The four failure-pattern references (FP-185, FP-203, FP-214, FP-219)

**Location:** `DOC:286-293`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the summaries against the log lines; does not judge the analogy to this case.
**Legibility-target:** the author of the build brief

For example, FP-214 reads "...so-it-exited-1-and-a-hard-tier-write-ran-under-bypasspermissions" (`docs/failure-patterns.md:357`), which matches "once under `bypassPermissions`". FP-185 is the worktree over-blocking, and FP-219 is the unseen asks to background agents.

**Evidence:** `docs/failure-patterns.md:328`, `docs/failure-patterns.md:346`, `docs/failure-patterns.md:357`, `docs/failure-patterns.md:362`

---

## Claim 32: "`hooks/` is not on the self-merge floor, so it can land by itself"

**Location:** `DOC:299`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the floor's path rules for `hooks/guard-trusted-writes.py` and the two bats files; does not establish that a given build passes the rest of the gate.
**Legibility-target:** the owner and the dev cycle

`GATE_CODE='^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|...'` (`scripts/lib/dev-cycle-read.sh:1065`) does not name `hooks/`, and neither do the record, review or working-doc rules (`:1009-1019`, `:1096-1112` — read). Closed self-merge briefs list `hooks/` paths, such as `2026-12-22-auto-approve-narrowing.md`.

My direct call to the `floor` function refused with `walk`. I called it without its normal caller's setup, so I do not count that as a result. Confidence is medium for that reason.

The same function does refuse `docs/working/watching.md` (`FLOOR:cycle`), so line 303 is right too.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1056-1112`, `docs/working/briefs/closed/2026-12-22-auto-approve-narrowing.md`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`DOC:14`, `DOC:108`, `DOC:110`): the 31 approvals were in a job's own temp folder, where unasked writes were approved without the classifier. Do not count them as support for the classifier case, or mark them weak.
- **Claim 27** (`DOC:240`): the switch is refused unless the session was launched with the bypass permission. When allowed, the hook gets `bypassPermissions`.
- **Claim 20** (`DOC:175`, `DOC:225`): "a root file" should exclude `CLAUDE.md`, whose case is already denied.
- **Claim 24** (`DOC:206`, `DOC:210`, `DOC:216`): name the tested versions, not a range.
- **Claim 17** (`DOC:114`): the command also leaves a small folder in the system temp folder.
- **Claim 25** (`DOC:228`): the quoted sentence is near the end of the text, not its end.
- **Claim 28** (`DOC:250`): a non-object `tool_input` is a second exception.
- **Claim 30** (`DOC:281`): not a verbatim quote, and five modes, not every mode.

### Unverifiable
- **Claim 9b** (`DOC:34`): the 2,740 agent launches need a full transcript scan.
- **Claim 15b** (`DOC:96`): "the program's own notes" has no named source, and line 81 says the program was not read.
- **Claim 16b** (`DOC:100`, `DOC:108`): the 6 fetching sessions, "none ran on the classifier's word alone" and the missing fetches on 2.1.357 and 2.1.358 need the full replay.

No Incorrect verdict names a fabricated symbol, so the hallucination log needs no entry.

## Goal-Alignment Note

**Goal:** verify the document's factual claims so that wrong ones are fixed before it merges, with a verdict backed by a file, a record or a run for each load-bearing claim.

**Met, with three gaps.** The main finding, the mode tables, the deny result, #39344, the variant and the owner's command all hold, and I reproduced most of them. Three supporting statements stay unverifiable (9b, 15b, 16b). None of them carries the proposal.

**What changes the document's message:** only Claim 3. The conclusion "probably holds, unproven" can stay, but one of its three supports is weaker than stated, and Summary item 3 leads with it. The proposal does not depend on it.

**Section 6:** I found no contradiction between its criteria and section 4. Claims 20, 25 and 27 are the corrections a builder would need.

**Left behind:** my scripts, outputs and kept probe runs are in `$F`. I changed nothing in the worktree or in `$S/h`.
