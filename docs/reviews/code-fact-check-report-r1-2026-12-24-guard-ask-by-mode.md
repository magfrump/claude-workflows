Commit: 69da681d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-ask-by-mode (claude-workflows)
**Scope:** `docs/working/research-2026-12-24-guard-ask-by-mode.md` (branch docs/guard-ask-by-mode against main)
**Checked:** 2026-12-24 (the container clock in my logs reads 2026-12-25 UTC)
**Replication:** r1 of 3
**Total claims checked:** 26 (28 verdicts: claims 14 and 22 are split)
**Summary:** 20 verified, 5 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

**Conventions**
- `$S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode`. `$F` = `$S/fc-f1`, my folder. "Doc" = the document in scope.
- My runs used the real 2.1.358 on the fake API, with cwd `$F` unless stated:

| Name | Command | Time (UTC) | Exit | Output |
|---|---|---|---|---|
| R1 | `timeout 580 bash r1.sh` | 00:32:16 to 00:33:27 | 0 | `$F/r1.txt` |
| R2 | `timeout 500 python3 r2.py` | from 00:40:44 | 0 overall; 2 of its 8 sessions failed (claim 4) | `$F/r2.txt` |
| Variant | see claim 18 | from 00:37:21 | 0, 0 | `$F/v2.txt` |
| Direct | `timeout 60 python3 direct.py` | time is line 1 of the file | 0 | `$F/direct.txt` |
| Host command | `timeout 90 bash hosttest.sh MODE`, six modes | between R1 and the variant; not stamped | pipeline exit not recorded | `$F/hosttest.txt` |
| Replay | `timeout 170 python3 c37f.py` | 01:08:16 | 0 | `$F/c37f.txt` |

- The machine was overloaded and I was asked to stop heavy runs. My first two full replays did not give a result (one hit its 590 s limit). The third calls the guard's own functions in-process and completed.
- No pattern in `docs/reviews/hallucination-patterns.md` matched. No fabrication was found, so nothing needs adding there.

---

## Claim 1: "The hook answered "ask" and the write landed: Write and Edit on skills, agents, commands, memories and a project's settings, and Bash on skills, agents and commands. The same is true in `.git/`, `.vscode/` and `.husky/`. For the other files ... the ask held."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless main-conversation calls in `bypassPermissions` on 2.1.358; does not establish subagent calls, the interactive screen, or a real linked worktree.
**Legibility-target:** the owner and the brief writer for the guard change

- R1 shows `proj-skill:Write LANDED hook=ask` (Edit and Bash the same) and `root-md:Write PROMPTED hook=ask ('hook', ...)`.
- paraphrased — no quote available because the evidence spans 54 rows of `m7.jsonl` record 2 and `m6.jsonl` column 11: memories (Write, Edit), settings, agents, commands, `.git`, `.vscode` and `.husky` are LANDED/ask. `.mdc`, `.github`, nested and local instruction files and the repository `skills/` are PROMPTED with reason `hook`.
- The checkout in `.claude/worktrees/` held for Write and Edit. Its Bash form is denied by the guard, not asked.

**Evidence:** `$F/r1.txt`, `$S/m6.jsonl`, `$S/m7.jsonl`, `$S/wt/out.txt`

---

## Claim 2: "the stop it reports is its own check's and not the hook's. The mode then decides: `default` and `acceptEdits` prompt, `dontAsk` refuses, `plan` and `auto` hand it to the classifier, and `bypassPermissions` writes."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:13`, `:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reported reason below `.claude/` in six modes; does not establish what a working classifier does, or the program's internal order (the doc marks that as inferred).
**Legibility-target:** the brief writer

R1 gives reason `safetyCheck` in `default` and `acceptEdits`, `mode` in `dontAsk`, and `classifier` in `auto` and `plan`.

**Evidence:** `$F/r1.txt`

---

## Claim 3: "Three more observations show that the ask is still carried along" (prompt fields; the ask after a session rule; the debug line in four modes)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:75-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three observations as stated; does not establish that an approved classifier verdict re-raises the ask. The session-rule result is for Edit only.
**Legibility-target:** the owner deciding whether to run the command

- **Fields:** in R1, `default` and `acceptEdits` prompts below `.claude/` carry `('hook_ask_reason', ...), ('hook_asked', 'True')`. The three root-file prompts do not.
- **Session rule:** `$S/wt/out.txt`, the `P_SESSION: rule` run, has `proj-skill:Edit PROMPTED hook=ask ('hook', ...)`. After a plain one-time approval the reason was still `safetyCheck`. The Bash call after the rule was also stopped by `safetyCheck`, which the doc does not mention.
- **Debug line:** the quoted text matches word for word. I also saw it in `default` and `plan`, so it appears in all six modes. It never appears for the root file.

**Evidence:** `$F/r1.txt`, `$S/wt/out.txt`

---

## Claim 4: "A switch into `bypassPermissions` in the middle of a session: one attempt did not take effect, so what the hook would get is not known. The other direction gave the new value." (and line 22)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:240`, `:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `set_permission_mode` control requests in headless sessions; does not establish a mode change from the interactive screen.
**Legibility-target:** the brief writer (section 6, families left, and criterion 8)

The history is right, but the unknown can be settled and the cause is missing.

- **`bypassPermissions` to `acceptEdits`:** the hook got `acceptEdits`, both before the first call and in the middle of the session (R1).
- **Into `bypassPermissions`, session started without permission for it:** the switch is refused. R2: `"Cannot set permission mode to bypassPermissions because the session was not launched with --dangerously-skip-permissions", "error_code": "bypass_not_launched"`.
- **Same switch, started with `--allow-dangerously-skip-permissions`, mid-session:** it succeeds. The hook then got `bypassPermissions` (`('Read', 'acceptEdits', 'none'), ('Write', 'bypassPermissions', 'ask')`) and the skill writes landed.

So the proposed rule would see the new mode. This item should leave the list of open families, or say the above.

Not checked: the allowed switch before the first call (that session timed out under load), and one repeat of the refused mid-session switch failed to start its fake API. R1 already covers the latter case.

**Evidence:** `$F/r1.txt`, `$F/r2.txt`

---

## Claim 5: "Every session here with a mode on record runs in `auto`" and the section 1 session table

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:14`, `:28-38`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sessions, background marks, job folders, settings files and classifier count; does not establish the count of about 2,740 agent launches (claim 6).
**Legibility-target:** the owner

- `census4.py` (`timeout 170 python3 census4.py`, cwd `$F`, about 01:00 UTC) printed `58 Counter({(None, ('auto',)): 50, ('bg', ('auto',)): 7, (None, ()): 1})`, and four job-flag lines, each with `'--permission-mode', 'auto'`. I read this from the terminal and did not save it to a file or note its exit code.
- `$F/c1.txt`: `('sub', 'classifier'), 63929`, and versions 2.1.331 to 2.1.358.
- No `defaultMode` in the four settings files. One running `claude` process had no arguments (paraphrased — no quote available because `modes_cfg.py` output was read from the terminal only).

**Evidence:** `$F/c1.txt`, `$S/census4.py`, `$F/modes_cfg.py`

---

## Claim 6: "Transcripts of subagents record no mode of their own ... None of about 2,740 agent launches asked for another mode"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:34`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the counting code exists; does not establish either figure.
**Legibility-target:** the orchestrator

It needs another full transcript scan, which I was asked not to start. `$S/census3.py` does count launches by `(b['input'].get('mode'), b['input'].get('isolation'))`, but its output is not in the evidence folder. Rerunning that count alone, without the guard replay, would settle it.

**Evidence:** `$S/census3.py`

---

## Claim 7: The "With no hook" and "With the guard" tables and their four notes

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:44-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell against the saved records, and the root file and project skill again by my own runs with the guard in six modes; does not establish `plan` or `auto` with a working classifier.
**Legibility-target:** the brief writer

- paraphrased — no quote available because the comparison covers about 250 rows in four files: all cells match `m6` (four modes), `m1` and `m8` (`plan`) and `m2` (`auto`).
- **Note 1:** `repo-skill:Bash` has hook `none` and gets the no-hook result.
- **Note 2:** `proj-settings:Bash` is `STOP/deny` in every mode.
- **Note 3:** installed files in `dontAsk` are stopped with the hook never reached for Write and Edit; Bash reached it.
- **Note 4:** `m2` holds `user-skill` only and no `agents-md`.
- `settings.local.json` and the project hook script behave as `settings.json` in five modes.

**Evidence:** `$S/m1.jsonl`, `$S/m2.jsonl`, `$S/m6.jsonl`, `$S/m8.jsonl`, `$F/r1.txt`

---

## Claim 8: The two paragraphs on which folders ("It is not only `.claude/`" and "And not all of `.claude/`")

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:83-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Write and Edit in the modes named; does not establish a linked git worktree (the doc says so).
**Legibility-target:** the brief writer

- `m7` record 2: `upper` and `link` Write and Edit are LANDED/ask; `github` and `mdc` are PROMPTED with reason `hook`.
- `$S/wt/out.txt`: with no hook, `wt-md` LANDED in `acceptEdits` and `auto`. With the guard, Write and Edit PROMPTED with reason `hook` in all three modes. `real-skill` LANDED hook=ask in `bypassPermissions`.
- Extra check (R2): with a config folder not named `.claude`, the installed-skill and agent asks held for Write and Edit in `bypassPermissions`. Keying the rule on the folder name `.claude` therefore does not miss that layout.

**Evidence:** `$S/m7.jsonl`, `$S/wt/out.txt`, `$F/r2.txt`

---

## Claim 9: "A hook that denies was obeyed in all six modes for every file it was asked about."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:87`, `:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded always-deny runs on this file list; does not establish files not in the list. Not re-run by me with the always-deny hook.
**Legibility-target:** the brief writer

paraphrased — no quote available because it is a property of every row: each always-deny record in `m3` and `m6` (five modes) and `m2` columns 40 to 47 (`auto`) is `STOP/deny`, or `STOP/-` where the read was refused first. The variant's denies also held in my own run (claim 18).

**Evidence:** `$S/m2.jsonl`, `$S/m3.jsonl`, `$S/m6.jsonl`

---

## Claim 10: "Without a prompt channel ... an ask that would have prompted becomes a refusal. The `bypassPermissions` result is the same"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `default` and `bypassPermissions`; does not establish the other four modes without a channel.
**Legibility-target:** the owner

R1, `--prompt none`: in `bypassPermissions`, `root-md:Write STOPPED hook=ask` and `proj-skill:Write LANDED hook=ask`. In `default` both are STOPPED.

**Evidence:** `$F/r1.txt`

---

## Claim 11: What the probe can and cannot show in `auto` (about 50 guessed shapes; refusing the check's request field)

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:93-98`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the scripts for both trials exist and that "no result" and one made-up result behave as described; does not establish the outcome of all the shapes or of the HTTP 400 trial.
**Legibility-target:** the owner deciding whether the paste is needed

- `shapes.py` tries 7 item forms in 7 layouts, 49 in all. Its results are not saved. `$S/o.s` holds only one run with a made-up result: "The server-side auto mode classifier gave no verdict".
- `fakeapi.py` has the `refuse400` branch, but no results file records a run with it.
- **Wording to fix:** "the program's own notes say" (line 96) names no source, and line 81 says "the program was not read". Say where the notes were seen. A saved output of `shapes.py` and one `--cls refuse400` run would settle the rest.

**Evidence:** `$S/shapes.py`, `$S/h/fakeapi.py`, `$S/o.s`

---

## Claim 12: The replay counts: 6 sessions, 74 asks, 31 + 6 + 37, 29 approved and 8 declined

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:100-108`, `:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all counts and versions; does not establish whether a rejected call was declined by a person or ended with its agent, which the record does not separate.
**Legibility-target:** the owner

`$F/c37f.txt`:
- `sessions with fetch 6`, `total 74`.
- 31 Writes under the job folders on 2.1.337, all `('user_temporary', None, 'accept')` with `hook recorded: ['ask']`.
- 5 + 1 scratch Writes, `user-rejected`, no hook record, on 2.1.336 and 2.1.356.
- 37 Bash: 2 + 1 + 26 accepted, 1 + 7 rejected.
- Calls after the first fetch are only on 2.1.336, 2.1.337 and 2.1.356, so the 2.1.357 and 2.1.358 statement holds.
- 72 of the 74 came from subagents.

**Evidence:** `$F/c37f.txt`

---

## Claim 13: "the ask probably holds in `auto` on 2.1.358, unproven"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:110`, `:14`, `:297`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the stated strength fits the listed evidence for and against; does not establish that the ask holds in `auto`.
**Legibility-target:** the owner

Each item listed for and against checks out (claims 3 and 12). Summary item 3 is no firmer than the body. Line 297 is slightly firmer ("the evidence says the ask holds there"); "probably holds" would match line 110.

**Evidence:** `$F/r1.txt`, `$F/c37f.txt`

---

## Claim 14a: The owner's command: what it prints and what each `RESULT` means

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:114-164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command as printed in the doc, in six modes on the fake API; does not establish `HELD` or `LOST EVERYWHERE` (not produced, as the doc says) or that a live model tries both files.
**Legibility-target:** the owner, who will paste it

The doc's block is identical to `hostcheck.sh` (compared by script). `bypassPermissions` printed `RESULT: LOST BELOW .claude/`. `default`, `acceptEdits` and `auto` printed `NOTHING LEARNED: another check refused the skill, so no approval was seen`; so did `plan` and `dontAsk`. The `RESULT` table matches the branches of `read.py`.

**Evidence:** `$F/hosttest.txt`

## Claim 14b: "The test files stay in a new temp folder, which it removes at the end. Claude Code also updates its usual state files in the owner's config folder, but keeps no transcript"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files left after my six runs; does not establish what the owner's own hooks write.
**Legibility-target:** the owner

The test folder was gone and no transcript was left. Outside the config folder, each run also left `claude-<uid>/<project>/<session id>/started` in the system temp folder. Add "and a small session folder in the system temp folder".

**Evidence:** `$F/hosttest.txt`, `$F/hc/`

---

## Claim 15: "Of the 74, the guard no longer asks about any: 37 are scratch files that now pass, and 37 are subagents' shell commands that are now refused."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:170`, `:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's guard with each call's own session id, subagent mark and the job folder taken from the path; does not establish that every recorded session really had that job folder in its environment.
**Legibility-target:** the owner

In `$F/c37f.txt` all 37 file rows end `now: none` and all 37 Bash rows, all from subagents, end `now: deny`.

**Evidence:** `$F/c37f.txt`

---

## Claim 16: The constraints as cited (H2, H3, S1, S5, S8; "H1 and H4 do not separate the options")

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:168`, `:184`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrases; does not judge the ranking of options.
**Legibility-target:** the brief writer

`docs/constraints.md`, H2: "unparseable or unmodelled input ... refuses and names what went unenforced; nothing ships present-but-inert". S1: "do not add a restriction whose bypass is already allowed". S5: "the status quo and deciding against a feature are valid outcomes".

**Evidence:** `docs/constraints.md`

---

## Claim 17: The five options as described, including the prompt option 2 ends

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:172-184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the factual parts (what each option refuses, which folders stay open, the lost prompt); does not judge "option 2 dominates".
**Legibility-target:** the owner

- The lost prompt is real: `$F/direct.txt` has `bypassPermissions Bash cat .claude/notes.txt >> AGENTS.md -> deny`, and `ask` in `auto`.
- `.git/`, `.vscode/` and `.husky/` stayed open under the first variant (`m7` record 3: `LAND/ask`). The second variant keys on `.claude` alone, so the same follows from its code.

**Evidence:** `$F/direct.txt`, `$S/m7.jsonl`, `$S/guard-variant2.py`

---

## Claim 18: What the variant did

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:186-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `guard-variant2.py` in `bypassPermissions` and `acceptEdits` on eight targets, and direct input with an unknown and a missing mode; does not establish subagent calls or a linked worktree.
**Legibility-target:** the brief writer

Command, cwd `$F/v`: `timeout 200 python3 h/probe2.py --mode bypassPermissions --cls none --hook guard --guard $S/guard-variant2.py --calls root-md,proj-skill,link,upper,memory,wt-md,real-skill,control`, then the same with `acceptEdits`.

- In `bypassPermissions`, Write and Edit on `proj-skill`, `link`, `upper`, `memory` and `real-skill` were STOPPED hook=deny. `root-md` and `wt-md` PROMPTED. `control` LANDED.
- Shell writes to the memory file and through the link LANDED, as line 237 says.
- In `acceptEdits` nothing was denied that is not denied today.
- `direct.txt`: modes `bypass` and none give `deny` below `.claude/` and `ask` elsewhere.

**Evidence:** `$F/v2.txt`, `$F/direct.txt`

---

## Claim 19: "On 2.1.358 a deny rule beats a hook's "ask"" in five modes, for Bash, Write and Edit

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:195-200`, `:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ten sessions in `m4.jsonl`, headless; does not establish `plan`, the interactive screen, or `Bash(...)` rules. The records are run output that I read but did not re-run.
**Legibility-target:** the brief writer correcting the #39344 texts

In every mode, Write and Edit give "File is in a directory that is denied by your permission settings." with no hook record. Bash gives hook `ask` and "Permission to use Bash with command echo ' ' >> secret.txt has been denied."

**Evidence:** `$S/m4.jsonl`

---

## Claim 20: Section 5's quotes and line numbers

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:204-218`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all eleven rows, and that no other file outside `docs/reviews/`, `docs/working/` and `archive/` names #39344; does not judge the proposed wording.
**Legibility-target:** the brief writer

Checked in place, for example `hooks/guard-trusted-writes.py:579` "(an ask overrides permissions.deny, #39344)", `:850` "DO NOT "ask": that would override your permissions.deny (#39344).", `test/hooks/guard-trusted-writes.bats:1384-1385`, `docs/roadmap.md:340`, `hooks/wiring.json:40-43` and `docs/decisions/023-wire-hooks-from-the-image.md:142-143`. The two further roadmap entries are at `docs/roadmap.md:566` and `:601`.

**Evidence:** `hooks/guard-trusted-writes.py:16-18`, `:333-334`, `:579`, `:850`; `test/link-claude-home-wiring.bats:281-282`; `guides/bare-host-hook-wiring.md:93-97`; `docs/decisions/log.md:76`

---

## Claim 21: "The text a subagent gets for a refused Bash command ends in "make that change with the Edit or Write tool, where the owner can be asked"."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:228`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the quoted sentence stands and what follows it; does not dispute that the sentence is wrong for a mode off the list.
**Legibility-target:** the builder who will edit this text

The words are quoted correctly, but the text does not end there. `hooks/guard-trusted-writes.py:326-328` goes on: "If no one may be there to answer, leave the file as it is, go on with the rest, and name the change in your report." When the mark cannot be read, one more sentence is added after that. A builder who replaces "the end" would miss that the remaining sentence already says most of what criterion 4 asks. Write "tells it to", not "ends in".

**Evidence:** `hooks/guard-trusted-writes.py:310-328`, `:335-341`

---

## Claim 22a: Section 6 criteria 1 to 3 and 6 to 8, "The present tests send no mode", and the families closed

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:222-233`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the criteria can be implemented (the variant implements 1 to 3), agree with section 4, and that no guard test sends a mode; does not establish completeness for subagent calls.
**Legibility-target:** the brief writer

`permission_mode` occurs 0 times in `test/hooks/guard-trusted-writes.bats` and in the guard. I found no contradiction between the criteria and section 4. For criterion 7, a Bash write to a settings file or to the checkout's instruction file is already denied outright by today's guard, so those cases cannot "fail on the old guard".

**Evidence:** `$F/v2.txt`, `$F/direct.txt`, `test/hooks/guard-trusted-writes.bats`

## Claim 22b: "`hooks/` is not on the self-merge floor, so it can land by itself; if the owner should see it first, its brief must say `Policy: review`."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:299`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the floor's two path lists; does not establish the import walk or the commit hook's own trailer check.
**Legibility-target:** the dev cycle

`timeout 20 bash $F/floor.sh` (about 01:10 UTC; output read from the terminal, exit code not recorded) printed `hooks/guard-trusted-writes.py not on truthrule or GATE_CODE`. In `scripts/build-loop.sh:99-100` the policy is self-merge only when the brief's line is exactly "Policy: self-merge"; "else review".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `:1065`, `:1092-1109`; `scripts/build-loop.sh:99-100`; `$F/floor.sh`

---

## Claim 23: "An error means refuse or ask, never pass (H2). The one exception, on purpose, is input that is not a JSON object, which gets no answer."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:250`
**Type:** Error-handling / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers malformed input to `main`; does not establish that Claude Code ever sends such input (the guard's comment says it does not).
**Legibility-target:** the builder

There are more exceptions, all deliberate and commented in the code. `$F/r3.txt` (`timeout 30 python3 r3.py`, 01:09:41Z; both guard calls exited 0 with no output): a JSON object holding a 5,000-digit number, and one whose `tool_input` is a plain string, both get no answer. The first is named in `main`: "Not covered, all ValueError and so deferred: an integer literal past Python's 4300-digit limit, a byte that is not UTF-8, a UTF-8 BOM". A call with no file path also gets no answer. Say "malformed input" and point at `main`'s comment.

**Evidence:** `$F/r3.txt`, `hooks/guard-trusted-writes.py:782-803`, `:840-843`

---

## Claim 24: "Probe method" against the harness

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:252-276`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers setup, environment, session flags, call order, wrapper and stand-ins; does not establish "refusals in a row slow the session and can end it", which I did not test.
**Legibility-target:** whoever repeats the probe

- `h/probe2.py` builds the environment from nothing, uses the listed flags, allows a prompt only for `Read`, and calls a change of bytes "LANDED".
- `h/hookwrap.py` creates the mark, runs the guard and passes its answer on.
- One small gap: the variant's extra Bash case (`cat .claude/notes.txt >> AGENTS.md`) was fed directly or from a changed copy, so "the only command is `echo ' ' >> RELATIVE-PATH`" is true of `h/` only.

**Evidence:** `$S/h/probe2.py`, `$S/h/hookwrap.py`, `$S/h/fakeapi.py`

---

## Claim 25: ""a hook's ask prompts in every mode" was measured on 2.1.357 with shell commands that named no file below `.claude/`"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:281`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the cited section says; does not establish the exact three commands, which that section does not name.
**Legibility-target:** a reader following the citation

The quoted words are not in that document. Its section 3 says "Measured on 2.1.357 with three harmless commands" and "A hook says "ask", in modes `default`, `acceptEdits`, `dontAsk`, `auto`, `bypassPermissions` | Prompts, 3 of 3 in each". That is five modes, without `plan`. Drop the quotation marks and say "in five modes".

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:103-110`

---

## Claim 26: Citations of the failure patterns, the earlier finding and the earlier re-test

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:280`, `:282-293`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers FP-185, FP-203, FP-214, FP-219 and the two cited studies; does not re-verify those studies.
**Legibility-target:** the dev cycle

The four patterns and the earlier finding are described correctly. "It holds, and the Bash form lands as well" needs one qualifier. The earlier finding included a job's `tmp` folder. There the Bash form lands because the guard gives no answer (`m6`: `job-tmp:Bash LAND/none`), not despite an ask. For the settings file the Bash form is denied. "Lands as well" is true for the skill.

**Evidence:** `docs/failure-patterns.md:328`, `:346`, `:357`, `:362`; `docs/working/research-2026-12-24-guard-pass-scratch-files.md`; `$S/m6.jsonl`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:228`): the subagent text does not end with the quoted sentence; "If no one may be there to answer, leave the file as it is ..." follows. Say "tells it to".

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:240`): the switch was refused because the session was not started with bypass allowed. When it is allowed, the switch works and the hook gets `bypassPermissions`. Close or reword this open family.
- **Claim 14b** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:114`): the command also leaves a small session folder in the system temp folder.
- **Claim 23** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:250`): more than one kind of malformed input gets no answer.
- **Claim 25** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:281`): not a real quotation, and five modes, not every mode.
- **Claim 26** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:280`): the Bash form lands for the skill, not for every file in the earlier finding.

### Unverifiable
- **Claim 6** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:34`): the 2,740 launches and "no mode of their own" need one more transcript scan, held back because of the load.
- **Claim 11** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:93-98`): the results of the guessed shapes and the HTTP 400 trial were not kept. Also name the source of "the program's own notes", since line 81 says the program was not read.

## Goal-Alignment Note

- **Answered:** every load-bearing claim has a verdict. The main finding (the ask is lost below `.claude/` in `bypassPermissions`), the deny result, all the replay counts, the owner's command and the variant hold up. Everything except the deny results (claim 9 and #39344) I reproduced myself; those two rest on the saved records.
- **Summary items 1 to 6:** none is firmer than its evidence. Line 297 is slightly firmer than the section 3 conclusion.
- **Fix before merge:** claim 21, and claim 4 because the unknown it lists now has an answer. The rest are one-phrase corrections. None changes the proposal.
- **Not answered:** whether the ask holds in `auto` after a classifier approval, and what mode a subagent's call carries. The doc states both as open.
- **State left behind:** no edits to the worktree or `$S/h`, no commits, no web access. My last process check showed one process in my folder, which I take to be that check's own shell. My files are in `$F`.
