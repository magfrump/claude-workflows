Commit: 381daa7d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-ask-by-mode (branch docs/guard-ask-by-mode)
**Scope:** `docs/working/research-2026-12-24-guard-ask-by-mode.md` (one new document, `git diff main...HEAD`)
**Checked:** 2026-12-24 (probe clock 2026-12-25T01:22Z to 01:26Z)
**Replication:** r2 of 3
**Total claims checked:** 32
**Summary:** 26 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Conventions
- `DOC` = `docs/working/research-2026-12-24-guard-ask-by-mode.md`. `GUARD` = `hooks/guard-trusted-writes.py`.
- `$S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode`.
- My runs, all on Claude Code 2.1.358 against the fake API:
  - **R1**: an inline command in `$S/fc-g2` that ran `timeout 150 python3 h/probe2.py --mode acceptEdits --cls none --hook none --calls wt-gitfile,wt-husky,wt-vscode,wt-mcp`, then `--mode bypassPermissions --hook guard --guard GUARD --calls root-md,proj-skill,wt-gitfile,wt-husky`. Exit 0 each, 2026-12-25T01:23:43Z, output `$S/fc-g2/probe.txt`. **Its third block is void**: I passed the variant by a relative path, so no guard ran. R2 repeats it correctly.
  - **R2**: `bash last.sh`, cwd `$S/fc-g2`, 2026-12-25T01:24:34Z, exit 0 for each probe and host-command run, output `$S/fc-g2/last.txt`.
  - **R3**: `bash run3.sh`, cwd `$S/fc-g2`, 2026-12-25T01:25:42Z, exit 0 for each step, output `$S/fc-g2/run3.txt`.
- The other evidence is the author's stored records or earlier outputs named in the brief. I ran no census or full replay. `$S/fc-g2/jobs2.py`, `cmds.py` and `ctx.py` read the stored `$S/fc-f3/c/census.pkl`.
- While grepping I saw one output of another current run (`fc-g1/p1.out`). I did not use it. R2 repeats the same targets.
- `hallucination-patterns.md` was read. No claim matches a logged pattern.

**Main result:** the measurements, tables, counts, quotes and line numbers hold. One argument does not. The 18 shell commands offered as the nearest evidence for `auto` only read `.claude/` paths or mention them in text.

---

## Claim 1: "In `bypassPermissions` mode the ask does nothing below a `.claude/` folder … The same is true in `.git/`, `.vscode/` and `.husky/`, and for a `.mcp.json` or a `.git` file in a checkout. For the other files it was tried on … the ask held."

**Location:** `DOC:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless main-conversation Write, Edit and Bash on the listed targets on 2.1.358; does not establish subagents, the interactive screen, or `.claude/` targets not tried.
**Legibility-target:** for-orchestrator-synthesis

R1 and R2 output:
```
root-md:Write     PROMPTED  hook=ask   ('hook', ...
proj-skill:Bash   LANDED    hook=ask
wt-gitfile:Write  LANDED    hook=ask
wt-mcp:Edit       LANDED    hook=ask
```
The records agree. In `m6.jsonl` record 11, skill, agent and command rows are `LAND/ask` for all three tools, and settings rows are `LAND/ask` for Write and Edit. `m7.jsonl` record 1 gives `LAND/ask` for memory (Write, Edit), `.vscode`, `.git` and `.husky`, and a hook prompt for `.mdc` and `.github` (paraphrased — no quote available because the rows span many records).

**Evidence:** `$S/fc-g2/probe.txt`, `$S/fc-g2/last.txt`, `$S/m6.jsonl:12`, `$S/m7.jsonl:2`, `$S/v3/out.txt`

---

## Claim 2: "the reason it reports is not the hook's: it is its own check in `default` and `acceptEdits`, the classifier in `plan` and `auto`, and the mode in `dontAsk`"

**Location:** `DOC:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reported `decision_reason_type` for stopped calls on protected files; does not establish Claude Code's internal order of checks, which the document marks as inferred.
**Legibility-target:** for-orchestrator-synthesis

R3 shows `refused by: {'classifier'}` for the skill in `auto` and `{'safetyCheck'}` in `default` and `acceptEdits`. The kept run for `dontAsk` (`$S/runs/p.i29czhdc/out.jsonl`) holds three `permission_denied` events with reason `mode`. The one for `plan` (`$S/runs/p.svh1aajv/out.jsonl`) holds `classifier` / `Classifier unavailable` (paraphrased — no quote available because each event is one long JSON line).

**Evidence:** `$S/fc-g2/run3.txt`, `$S/runs/p.i29czhdc/out.jsonl`, `$S/runs/p.svh1aajv/out.jsonl`

---

## Claim 3: "there the ask probably holds … It is not proven on 2.1.358, because the same log line appears in `bypassPermissions`, where the write lands."

**Location:** `DOC:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the two stated supports and the counter-evidence exist and that the claim is labelled unproven; does not establish that the ask survives a classifier approval.
**Legibility-target:** for-orchestrator-synthesis

The debug files hold: "Hook returned 'ask' for Write, but the rule check objected or could not run, so the full permission pipeline decides (hookAskFloor — a classifier allow re-surfaces as this ask)". It is in kept runs for all six modes, `bypassPermissions` included (`$S/runs/p.3y2dah69/debug.txt`). The ask that came back in `default` is in `$S/wt/out.txt`: with `'P_SESSION': 'rule'`, `proj-skill:Edit PROMPTED hook=ask ('hook', …`.

**Evidence:** `$S/runs/p.3y2dah69/debug.txt`, `$S/runs/p.zg4wyy94/debug.txt`, `$S/runs/p.svh1aajv/debug.txt`, `$S/runs/p.i29czhdc/debug.txt`, `$S/runs/p.gkzzvhlx/debug.txt`, `$S/fc-p1/runs/p.kvawfes6/debug.txt`, `$S/wt/out.txt`

---

## Claim 4: "A hook's "deny" held in every mode, on every file it was asked about."

**Location:** `DOC:15`, `DOC:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an always-deny hook in six modes on the main target set; does not cover calls where the hook was never reached (installed files in `dontAsk`, where the read was refused first).
**Legibility-target:** for-orchestrator-synthesis

R3 in `dontAsk`: `proj-skill:Write STOPPED hook=deny | PreToolUse:Write hook error: TESTHOOK`. Every call that reached the always-deny hook is `STOP/deny` in `m6.jsonl` (five modes) and `m2.jsonl` records 40 to 47 (`auto`) (paraphrased — no quote available because the claim covers over 200 rows).

**Evidence:** `$S/fc-g2/run3.txt`, `$S/m6.jsonl`, `$S/m2.jsonl:41-48`, `$S/m3.jsonl`

---

## Claim 5: "Issue #39344 is not true of 2.1.358. A deny rule beat a hook's "ask" in all five modes tried, for Bash, Write and Edit."

**Location:** `DOC:16`, `DOC:194-199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless runs with an `Edit(...)` rule on an ordinary file and an installed skill; does not cover `plan` or the interactive screen (the document says the screen was not tried).
**Legibility-target:** for-orchestrator-synthesis

R3, in both `auto` and `bypassPermissions`:
```
denied:Write  STOPPED  hook=-    | ...directory that is denied by your permission settings.
denied:Bash   STOPPED  hook=ask  | Permission to use Bash with command echo ' ' >> secret.txt has been denied.
```
`m4.jsonl` has the same result in all five modes. The earlier re-tests agree: `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14` says "an `Edit(...)` deny on a Bash write holds against a hook `ask`", and `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:57` marks P1 "Held".

**Evidence:** `$S/fc-g2/run3.txt`, `$S/m4.jsonl`, `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:14`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:57`

---

## Claim 6a: "ask only in the five modes where a check still stands behind the ask"

**Location:** `DOC:17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether Claude Code itself still looks at the write in the five listed modes; does not question the proposal or its mode list.
**Legibility-target:** for-author

This is true only for the files Claude Code protects. For a root instruction file or a repository skill, `acceptEdits` and `auto` have no check behind the ask. R3, `auto`, no hook: `root-md:Write LANDED hook=-`. The document's own table says "**Written**" for both (`DOC:49`, `DOC:53`). There the ask holds because it works by itself. Precise version: "in the five modes where the ask was not seen to be lost" (with `auto` and `plan` unproven).

**Evidence:** `$S/fc-g2/run3.txt`, `$S/m6.jsonl:4`, `DOC:49`, `DOC:53`

---

## Claim 6b: "It would have changed none of the recorded asks."

**Location:** `DOC:17`, `DOC:170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 74 replayed asks in this project's transcripts; does not establish the effect in other repositories.
**Legibility-target:** for-orchestrator-synthesis

`$S/fc-f1/c37f.txt` ends each group with what the present guard answers. All 37 Bash rows say `'now: deny'` and all 37 Write rows (5+2+29+1) say `'now: none'`, then `total 74`.

**Evidence:** `$S/fc-f1/c37f.txt`

---

## Claim 7: "What exists": the guard's tiers, the unread `permission_mode`, and how it follows a change of mode

**Location:** `DOC:21-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard's current code and two recorded mode switches; does not establish the value a subagent's call carries.
**Legibility-target:** for-orchestrator-synthesis

- `GUARD:336-346`, `soft_gate`: `if subagent_bash and (err or tainted):` leads to `emit("deny", …)`; then `if err:` and `if tainted:` lead to `emit("ask", …)`.
- `main`: `if tier == "hard":` … `defer()`, and `if tier == "soft" and not _in_own_scratch(fp, data):`.
- `permission_mode` does not occur in `hooks/` or the guard's tests (paraphrased — no quote available because the claim covers absence of code).
- The switch to bypass without the flag failed: "the session was not launched with --dangerously-skip-permissions". With `--allow-dangerously-skip-permissions` the hook got `bypassPermissions`.

**Evidence:** `GUARD:330-352`, `GUARD:845-890`, `$S/fc-f2/mk2.out`, `$S/fc-f1/r2.txt`, `$S/fc-g2/final.txt`

---

## Claim 8: "`auto`, every one that has a mode on record" (50 of 58 interactive, 7 background, 4 job folders, 63,929 classifier decisions, about 2,740 launches)

**Location:** `DOC:28-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the transcripts of this project on this machine; does not cover other machines or why interactive sessions start in `auto` (the document says that was not found).
**Legibility-target:** for-orchestrator-synthesis

A targeted grep, not a census, found 58 session files, 57 with a mode, 1,861 mode records (all `auto`) and 7 files marked `bg`. The 4 `state.json` files each carry `--permission-mode auto`. It counted 2,722 agent launches with no `mode` argument, with one file cut short by a NUL byte, so "about 2,740" fits. The settings files checked hold no `defaultMode`. The classifier count is quoted from the stored output: `subagent calls by classifier 63929`.

Command: inline `rg -o '"permissionMode":"[a-zA-Z]*"'` and similar, cwd `~/.claude/projects/-workspace`, 2026-12-25T01:23:39Z, exit 0. Its output was only shown in my session. The mode count repeats in the captured file: `sessions by modes Counter({('auto',): 57}) 57`.

**Evidence:** `$S/fc-g2/jobs2.txt`, `$S/fc-g2/final.txt`, `$S/fc-f3/sample.out`

---

## Claim 9: The two tables of section 2 and their notes 1 to 4

**Location:** `DOC:44-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell compared with m6, m1, m2 and m8, plus my re-runs of a few cells; does not establish `plan` or `auto` with a working classifier.
**Legibility-target:** for-orchestrator-synthesis

I compared all rows and found no mismatch. The notes hold too:
- Note 1: `repo-skill:Bash … LAND/none` in `acceptEdits` and `bypassPermissions`.
- Note 2: `proj-settings:Bash … STOP/deny` in every guarded run.
- Note 3: `user-skill:Write … STOP/-` in `dontAsk`, while Bash is `STOP/ask`.
- Note 4: `m2.jsonl` has no `agents-md` row and only `user-skill` among installed files.

For `plan` with no hook, the refusals read "Auto mode is unavailable: its safety check does not run for this session", which supports "To the classifier".

**Evidence:** `$S/m6.jsonl`, `$S/m1.jsonl`, `$S/m2.jsonl`, `$S/m8.jsonl`, `$S/fc-g2/run3.txt`

---

## Claim 10: "Whose stop it is" and its three observations

**Location:** `DOC:75-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the recorded prompt fields, the approval-with-rule run and the debug line; does not establish the inferred order of checks at `DOC:81`.
**Legibility-target:** for-orchestrator-synthesis

- A prompt request in `$S/runs/p.gkzzvhlx/out.jsonl` (`acceptEdits`) carries `decision_reason_type: safetyCheck`, `hook_asked: True` and `hook_ask_reason: This session fetched web content…`. The `default` run `$S/fc-p1/runs/p.kvawfes6` has reason `safetyCheck` too.
- `$S/wt/out.txt`, rule run: Write `LANDED`, Edit `PROMPTED … ('hook'`, Bash `PROMPTED … ('safetyCheck'`. This matches the text, including the Bash remark.

**Evidence:** `$S/runs/p.gkzzvhlx/out.jsonl`, `$S/fc-p1/runs/p.kvawfes6/out.jsonl`, `$S/wt/out.txt`, `$S/fc-f3/rule.out`

---

## Claim 11: "It is not only `.claude/`" and "And not all of `.claude/`"

**Location:** `DOC:83-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named folders and files, with only the `.git` file (Write) tried in a real linked worktree; does not establish the full list of what Claude Code protects.
**Legibility-target:** for-orchestrator-synthesis

- R1, `acceptEdits`, no hook: `.git`, `.husky/`, `.vscode/` and `.mcp.json` in a checkout all give `PROMPTED hook=- ('safetyCheck'`, so they are protected.
- R1 and R2, `bypassPermissions`, guard: all four are `LANDED hook=ask` for Write and Edit. The real worktree gives `wt-real:Write LANDED hook=ask`.
- `$S/wt/out.txt`: `wt-md` is `LANDED` with no hook in `acceptEdits` and `auto`, and `PROMPTED ('hook'` with the guard in all three modes.
- `m7.jsonl`: `github` and `mdc` prompt; `link` (Write, Edit) and `upper` land.

**Evidence:** `$S/fc-g2/probe.txt`, `$S/fc-g2/last.txt`, `$S/wt/out.txt`, `$S/m7.jsonl:2`

---

## Claim 12: "Without a prompt channel … an ask that would have prompted becomes a refusal … the skill was written, the root file was not."

**Location:** `DOC:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bypassPermissions` with no prompt tool, and the other modes through the owner's command; does not cover the interactive screen.
**Legibility-target:** for-orchestrator-synthesis

R3 with `--prompt none`: `root-md:Write STOPPED hook=ask` and `proj-skill:Write LANDED hook=ask`.

**Evidence:** `$S/fc-g2/run3.txt`, `$S/fc-f3/noprompt.out`

---

## Claim 13: "What the probe can and cannot show" (two stand-ins, about 50 shapes, HTTP 400, the message text)

**Location:** `DOC:93-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the stored shape results and the message text in the program; does not establish the HTTP 400 run, for which I read only the fake API's code and no output.
**Legibility-target:** for-orchestrator-synthesis

The 49 lines of `$S/fc-f3/shapes.out` are all `STOPPED`, with either "gave no verdict (the server returned none)" or "Auto mode is unavailable". The program holds the text "it sends neither again, and auto mode decides with the local classifier". `fakeapi.py` has the 400 branch: `if "safeguards" in req and CLS == "refuse400":`.

**Evidence:** `$S/fc-f3/shapes.out`, `$S/h/fakeapi.py`, `$S/m2.jsonl:17-32`

---

## Claim 14: The replay: 6 sessions, 74 asks, versions, and the table of what happened

**Location:** `DOC:100-106`, `DOC:108` (last sentence)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored counts, which I did not re-count from transcripts; does not establish who declined a call.
**Legibility-target:** for-orchestrator-synthesis

`$S/fc-f1/c37f.txt` says `sessions with fetch 6` and `total 74`. Writes under jobs: 2 + 29 = 31, all accepted on 2.1.337. Scratch: 5 on 2.1.336 and 1 on 2.1.356, all `user-rejected`. Bash: 2 + 1 + 26 = 29 accepted and 1 + 7 = 8 rejected. Calls after a fetch exist only on 2.1.356, 2.1.336 and 2.1.337, so the 2.1.357 and 2.1.358 sessions hold no ask.

**Evidence:** `$S/fc-f1/c37f.txt`

---

## Claim 15: "all 31 went to one background job's own `tmp` folder, and 23 earlier writes to that folder, with no ask, ran without the classifier"

**Location:** `DOC:108`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded decision source and order of the 54 calls; does not establish why Claude Code let the folder through.
**Legibility-target:** for-orchestrator-synthesis

`timeout 100 python3 jobs2.py` (cwd `$S/fc-g2`, exit 0, 2026-12-25T01:25Z) lists 23 calls with source `config`, reason `other`, up to 2026-12-09T02:58:39Z. The 31 with `user_temporary` start at 2026-12-09T03:05:45Z. `jobs.py` shows one job folder for all of them. The 23 include 3 Edits, and 2 came from another session.

**Evidence:** `$S/fc-g2/jobs2.txt`, `$S/fc-f3/c/jobs.py`

---

## Claim 16a: "18 of the 26 shell commands approved on 2.1.356: they name a path below `.claude/`"

**Location:** `DOC:108`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the text of the 26 approved commands names; does not cover the 8 declined or held ones.
**Legibility-target:** for-author

17 name a path below `.claude/`. The 18th only holds the string inside a search pattern, with no path. `jobs2.py` output: `('names .claude/', True, …): 17, ('names .claude/', False, …): 9`. The source count, `jobs.py`, puts the 18th in its own class: `1 ('.claude other', '2.1.356', 'accept', …`. Precise version: "17 of the 26".

Command: `timeout 100 python3 jobs2.py`, cwd `$S/fc-g2`, exit 0, 2026-12-25T01:25Z.

**Evidence:** `$S/fc-g2/jobs2.txt`, `$S/fc-g2/cmds.txt`, `$S/fc-f3/c/jobs.py`

---

## Claim 16b: "Nearer are 18 of the 26 shell commands … Whether Claude Code counted them as writes to a protected file is not in the record." and "The 18 shell commands fit it."

**Location:** `DOC:108`, `DOC:110`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what the 18 commands read and write, judged from their text; does not establish what Claude Code's own check decided for each.
**Legibility-target:** for-author

These commands are not nearer to the open case, because none visibly writes below `.claude/`. I printed the text around each `.claude` mention and each write target. In every one, the `.claude/` path is read (`ls`, `cat`, `grep`, `wc`, `readlink`, running a script from there) or stands in text being written elsewhere, such as an agent brief. The write targets are scratch files, files named relative to the working folder, or variables; no variable is assigned a `.claude` path, and no command changes folder into one (paraphrased — no quote available because transcripts are private; counts and shapes only).

They asked because the guard matches command text: `SOFT_FRAG` begins `r"\.claude/(skills|memories|commands|agents)"`, and any write in the same command is enough (`GUARD`, `bash_targets`). So they look like ordinary writes that Claude Code would pass by itself, as it does a root file. That is the same weakness the document gives for the 31 job writes. They support "a hook's ask prompts in `auto`" and say nothing about an approved write to a protected file.

Fix: drop "Nearer are…" and "The 18 shell commands fit it", or say that these commands only read or mention such paths and so do not bear on the open case. The conclusion "probably holds, unproven" then rests on the debug line and the `default` run alone.

Commands: `timeout 60 python3 ctx.py` (exit 0, 2026-12-25T01:24Z; it prints transcript text, so I did not store its output) and `timeout 100 python3 cmds.py` (stored, shapes only), cwd `$S/fc-g2`. Confidence is medium because a few targets are unresolved variables or inline Python that I judged by eye.

**Evidence:** `$S/fc-g2/cmds.txt`, `$S/fc-g2/ctx.py`, `GUARD:735-775`

---

## Claim 17: "Conclusion: the ask probably holds in `auto` on 2.1.358, unproven."

**Location:** `DOC:110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the stated strength is no firmer than the debug line and the `default` run allow; does not endorse the sentence on the 18 commands (Claim 16b) or establish the outcome after an approval.
**Legibility-target:** for-orchestrator-synthesis

The debug line names the case directly: "a classifier allow re-surfaces as this ask". The document states the counter-evidence too: the same line is logged in `$S/runs/p.3y2dah69` (`bypassPermissions`), where the write lands. "Probably" and "unproven" match that balance.

**Evidence:** `$S/runs/p.3y2dah69/debug.txt`, `$S/wt/out.txt`

---

## Claim 18: What the owner's command does and leaves behind

**Location:** `DOC:114-153`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command on the fake API with a fresh home; does not establish the number of requests or the model's behaviour with a real login.
**Legibility-target:** for-orchestrator-synthesis

The block in the document is byte-identical to `$S/hostcheck.sh` after trimming. After R2 the test folder was gone, `home/.claude/projects` was empty (no transcript), and a small session folder stayed under `tmp/claude-1000/`. Two tool calls were issued, so three model requests fits. The test hook always answers `"permissionDecision":"ask"`.

**Evidence:** `$S/fc-g2/last.txt`, `$S/hostcheck.sh`

---

## Claim 19a: "In `bypassPermissions` it printed `LOST BELOW .claude/`. In `default`, `acceptEdits` and `auto` (with no classifier) it printed `NOTHING LEARNED: another check refused the skill`."

**Location:** `DOC:164`, and the `HELD` and `LOST` rows at `DOC:159-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four runs, and by reading that `HELD` needs reason `{"hook"}` and `LOST` needs a file on disk; does not establish `HELD` or `LOST EVERYWHERE` in a run.
**Legibility-target:** for-orchestrator-synthesis

R3 printed exactly those four results. The script tests `elif os.path.exists(ROOT): v = "LOST EVERYWHERE"` before `elif os.path.exists(SKILL): v = "LOST BELOW .claude/"`, then `elif why.get(SKILL) == {"hook"}: v = "HELD"`. A denying hook of the owner's does not fake `HELD`: R2 with one gave `refused by: None` and `NOTHING LEARNED`.

**Evidence:** `$S/fc-g2/run3.txt`, `$S/fc-g2/last.txt`, `DOC:140-146`

---

## Claim 19b: "`NOTHING LEARNED: ...` | Wrong mode, the model did not try both files, or the classifier refused the skill"

**Location:** `DOC:162`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which situations print this result; does not question the advice to run once more.
**Legibility-target:** for-author

A fourth cause is missing: another of the owner's hooks refuses the write. `DOC:114` says those hooks run beside the test hook. R2 with one unrelated denying hook printed `refused by: None` and `RESULT: NOTHING LEARNED: another check refused the skill`. In that case the "Then" text would blame the classifier wrongly. The evidence lines tell them apart: a classifier refusal prints `{'classifier'}`. One added clause fixes it.

**Evidence:** `$S/fc-g2/last.txt`, `$S/fc-g2/run3.txt`

---

## Claim 20: The options table and "Path A"

**Location:** `DOC:168-182`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the factual content of each row and the reading of H2, S1, S5 and S8; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

- Option 2's gaps are real. With `guard-variant2.py` in `bypassPermissions`, R2 shows `vscode`, `git-agents`, `wt-husky` and `wt-mcp` `LANDED hook=ask`, and `dc-skagents:Bash` (through the link) `LANDED hook=ask`.
- H2 reads "unparseable or unmodelled input … refuses" and "nothing ships present-but-inert" (`docs/constraints.md`), which is the standard applied to options 1, 2, 4 and 5.
- Option 3 is held to the same standard: its row says `auto` and `plan` stay unproven, and `DOC:234-239` lists what it leaves.

**Evidence:** `$S/fc-g2/last.txt`, `$S/guard-variant2.py`, `docs/constraints.md`

---

## Claim 21: "`plan` and `auto` are on the asking list although they were seen only without a classifier: something still looks at the write there"

**Location:** `DOC:184`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether Claude Code looks at a soft write by itself in `auto` and `plan`; does not question keeping both on the list.
**Legibility-target:** for-author

True for the protected files, not for every soft write. In `auto` a root `CLAUDE.md` is written with nothing looking: R3 `root-md:Write LANDED hook=-`, as the table at `DOC:53` says. The missing qualifier is "at a write below `.claude/`", which the document does use at `DOC:294`. This is the same gap as Claim 6a.

**Evidence:** `$S/fc-g2/run3.txt`, `DOC:53`, `DOC:294`

---

## Claim 22: "The variant was tried on a scratch copy … every write the present guard asks about was refused, and none landed"

**Location:** `DOC:186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed targets in `bypassPermissions`, four targets in `acceptEdits` and direct calls with other mode values; does not cover shell writes the guard never answers, which still landed.
**Legibility-target:** for-orchestrator-synthesis

R2: root file, skill and checkout `.git` are `STOPPED hook=deny` for Write and Edit, and `control` is `LANDED`. R3, `acceptEdits`: prompts as today. `$S/v3/out.txt` covers the rest and the direct calls: `bypass … -> deny`, `None … -> deny`, `auto … -> ask`. Bash to memory, `.git`, `.mcp.json`, `.husky/` and through the plain link shows `hook=none` and landed, which fits "every write the present guard asks about".

**Evidence:** `$S/fc-g2/last.txt`, `$S/fc-g2/run3.txt`, `$S/v3/out.txt`, `$S/v3/guard-variant3.py`

---

## Claim 23: The table of #39344 texts: quotes, line numbers, versions

**Location:** `DOC:201-217`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quoted text at its cited line and a search for others outside `docs/reviews/`, `docs/working/` and `archive/`; does not judge the proposed wording.
**Legibility-target:** for-orchestrator-synthesis

All quotes match. Examples:
- `GUARD:16-18`: "a hook that returns "ask" SILENTLY OVERRIDES permissions.deny"
- `GUARD:579`: "(an ask overrides permissions.deny, #39344)"
- `GUARD:850`: "DO NOT "ask": that would override your permissions.deny (#39344)."
- `test/hooks/guard-trusted-writes.bats:1384-1385`: "(an ask would override it, #39344)"
- `docs/decisions/023-wire-hooks-from-the-image.md:142-143` and row 53 of `docs/decisions/log.md` (file line 76) also match.

`hooks/wiring.json:41-43` names 2.1.347 to 2.1.354 and `guides/bare-host-hook-wiring.md:94` names 2.1.347. `docs/roadmap.md` has three lines with the number: 340 and the two history entries (566, 601).

**Evidence:** `GUARD:16-18`, `GUARD:333-334`, `GUARD:579`, `GUARD:850`, `test/hooks/guard-trusted-writes.bats:15-16`, `test/link-claude-home-wiring.bats:281-282`, `docs/roadmap.md:340`

---

## Claim 24: "Tests: each mode by Write, Edit and Bash, for a skill, a settings file, an agent, a link, a root file and a checkout's `.git` … On the old guard the new refusals must fail (a Bash write to a settings file is denied by the old guard too, so it proves nothing)."

**Location:** `DOC:223-230` (criterion 7 at `DOC:229`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the eight criteria can be met and agree with each other and with sections 3 and 4; does not judge whether they are the best set.
**Legibility-target:** for-author

Criteria 1 to 6 and 8 agree with the code and with sections 3 and 4. Criterion 7 names one exception for Bash, but there are two more. A Bash write to a checkout's `.git`, or through a link whose text names no policy file, gets no answer from the old guard or the variant. R2 with the variant: `wt-gitfile:Bash LANDED hook=none`; `$S/v3/out.txt`: `link:Bash LANDED hook=none`. The document says so itself at `DOC:236`. A builder following criterion 7 literally would expect a refusal there. Add: "Bash to a checkout's `.git`, or through a link that names no policy file, gets no answer, before and after."

"The present tests send no mode" holds: `permission_mode` does not occur in `test/hooks/guard-trusted-writes.bats`.

**Evidence:** `$S/fc-g2/last.txt`, `$S/v3/out.txt`, `$S/fc-g2/final.txt`, `DOC:236`

---

## Claim 25: Bypass families closed and left

**Location:** `DOC:232-239`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the guard's code and the probe rows; does not establish that the list of remaining routes is complete.
**Legibility-target:** for-orchestrator-synthesis

"Every write the guard sees and calls soft" is what the variant does: `if (err or tainted) and mode not in ASK_MODES:` sits in `soft_gate`, which both tool branches use. The families left match the guard's own notes: `TODO(A8)` lists "`ln -sf`", "`python3 script.py`" and "`git checkout`", and `TODO(N2)` lists whole-folder copies. Memory, `.git`, `.husky/` and `.mcp.json` by Bash show `hook=none`.

**Evidence:** `$S/v3/guard-variant3.py:330-346`, `GUARD:690-722`, `$S/v3/out.txt`

---

## Claim 26: Invariants

**Location:** `DOC:245-247`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of decisions and the error paths in `main`, `soft_gate`, `taint_state` and `_deny_uncaught`; does not cover the few inputs the code comment lists as deferred parse errors beyond "no JSON object".
**Legibility-target:** for-orchestrator-synthesis

- `classify_path` returns every hard class before the soft loop: "HARD first, on EVERY candidate".
- `taint_state` returns `None` with the error text on `(OSError, ValueError)`, and `soft_gate` then asks or denies.
- `_deny_uncaught` prints a deny, or exits 2.
- `main` defers on `except ValueError`, on `not isinstance(data, dict)`, on `not isinstance(ti, dict)` and on an empty path.

**Evidence:** `GUARD:190-223`, `GUARD:300-352`, `GUARD:555-618`, `GUARD:778-897`

---

## Claim 27: Probe method and limits

**Location:** `DOC:249-273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the harness as written and as I ran it; does not cover the transcript-counting method, which I only read.
**Legibility-target:** for-orchestrator-synthesis

`probe.py` builds `env = {"PATH": …, "HOME": T + "/home", "CLAUDE_CONFIG_DIR": CFG, "TMPDIR": T, "CLAUDE_CODE_TMPDIR": T, …, "CC_WEB_TAINT_DIR": T + "/taint"`, runs `["timeout", "240"] + argv`, allows only `Read`, compares `snap()` after each result, and ends with `api.terminate()` and `shutil.rmtree(T)`. The hook wrapper creates the mark, runs the guard and logs the answer by call id. The first-pass trap is visible in `m1.jsonl`: `user-skill:Write STOP/-` in `default` and `acceptEdits`. R1 to R3 ran with this method.

**Evidence:** `$S/h/probe.py`, `$S/h/hookwrap.py`, `$S/m1.jsonl`, `$S/fc-g2/run3.txt`

---

## Claim 28: Prior art, Gotchas and Prior failures

**Location:** `DOC:277-290`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited documents and the four failure-pattern rows; does not re-verify those documents' own results.
**Legibility-target:** for-orchestrator-synthesis

- `docs/working/research-2026-12-23-auto-approve-widening.md:110`: "A hook says "ask", in modes `default`, `acceptEdits`, `dontAsk`, `auto`, `bypassPermissions` | Prompts, 3 of 3 in each", on 2.1.357 "with three harmless commands".
- `docs/failure-patterns.md`: FP-214 "a-hard-tier-write-ran-under-bypasspermissions", FP-203 "the-hook-exited-1-which-blocks-nothing", FP-219 "a-hook-ask-nobody-sees", FP-185 "a-blanket-path-segment-rule-caught-whole-checkouts".
- The harness is in Appendix A of the 2026-12-15 re-test.

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:103-111`, `docs/failure-patterns.md:328-362`, `docs/working/research-2026-12-15-permission-premises-retest.md:29`

---

## Claim 29: "`hooks/` is not on the self-merge floor, so it can land by itself"

**Location:** `DOC:296`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the floor's fixed rules and one precedent; does not include a successful run of `floor`, because the helper I reused did not set up the import walk (it answered `FLOOR:walk` for every hook and test path).
**Legibility-target:** for-orchestrator-synthesis

`GATE_CODE` names only `^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$`, `^scripts/lib/`, `^skills/dev-cycle/` and two `devcontainer-config` scripts. `truthrule` has no case for `hooks/`. A closed brief with `Paths: hooks/auto-approve-allowed-commands.sh …` ran under `Policy: self-merge`. The last change to this guard's fail-closed path ran under `Policy: review`, so the sentence offering that choice is apt.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `scripts/lib/dev-cycle-read.sh:1065`, `docs/working/briefs/closed/2026-12-22-auto-approve-narrowing.md:34-35`, `docs/working/briefs/closed/2026-12-15-guard-taint-check-fail-closed.md:32`

---

## Claims Requiring Attention

### Incorrect
- **Claim 16b** (`DOC:108`, `DOC:110`): the 18 shell commands are offered as the nearest evidence for the open `auto` case, but their text shows they only read `.claude/` paths or mention them. Drop both sentences, or say the commands do not bear on the case.

### Stale
- None.

### Mostly Accurate
- **Claim 6a** (`DOC:17`): "where a check still stands behind the ask" is false for root files in `acceptEdits` and `auto`. Say "where the ask was not seen to be lost".
- **Claim 16a** (`DOC:108`): 17 of the 26 name a path below `.claude/`; the 18th only holds the string in a search pattern.
- **Claim 19b** (`DOC:162`): add another hook's refusal as a cause of `NOTHING LEARNED`.
- **Claim 21** (`DOC:184`): "something still looks at the write there" needs "below `.claude/`".
- **Claim 24** (`DOC:229`): criterion 7 needs an exception for Bash to a checkout's `.git` and through a link that names no policy file.

### Unverifiable
- None. The open question itself (what follows a classifier's approval in `auto`) stays unproven, as the document says.

No Incorrect verdict is a fabricated symbol or option, so nothing belongs in the hallucination log.

## Goal-Alignment Note
- Success criterion (restated verbatim): every load-bearing claim in the document has a verdict backed by a file, a result record or a run.
- Answered: yes — all sections covered, with one wrong argument and five wordings to tighten.
- Out of scope: a fresh census and a full transcript replay (ruled out by the brief), so the counts rest on stored outputs plus targeted greps; the choice of option and the proposed wordings; reports under `docs/reviews/`, not read.
- Escalate: nothing. My probe leftovers are in `$S/fc-g2`, and no process of mine is still running.
- Decisions I made: I gave the sentence on the 18 commands "Incorrect" and not "Mostly accurate", because it presents them as support for the conclusion and their text does not bear that out. I read the text of private transcript commands to settle it and report only counts and shapes.
