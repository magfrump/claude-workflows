Commit: 381daa7d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-ask-by-mode
**Scope:** `docs/working/research-2026-12-24-guard-ask-by-mode.md` (one new document, 320 lines), against the guard, the probe records and short re-runs
**Checked:** 2026-12-24 (runs 01:18 to 01:21 UTC on 2026-12-25)
**Replication:** r1 of 3
**Total claims checked:** 29
**Summary:** 20 verified, 7 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Conventions:
- `$S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-ask-by-mode`. `DOC` = the document. `GUARD` = `hooks/guard-trusted-writes.py`.
- My captured outputs are in `$S/fc-g1/`. All runs used Claude Code 2.1.358 or the guard alone.
- Tables of probe cells are paraphrased, with the record named: one JSON record holds up to 45 rows, so a quote would not be readable.
- I ran no census. The transcript counts rest on the saved outputs named in each claim, plus one count from the cached census.
- I compared against `docs/reviews/hallucination-patterns.md` (first 6,000 characters read). No claim matches a logged pattern, and no verdict here is a fabrication that belongs in it.

**What to fix first:** Claim 1b. In a real git worktree the guard gives no answer at all for `.mcp.json`, `.husky/` or `.vscode/tasks.json`. So "the ask was lost" there is true only of the plain folder the probe used. The same gap touches claims 12, 19 and 24.

---

## Claim 1a: "In `bypassPermissions` mode the ask does nothing below a `.claude/` folder. The hook answered "ask" and the write landed: Write and Edit on skills, agents, commands, memories and a project's settings, and Bash on skills, agents and commands. The same is true in `.git/`, `.vscode/` and `.husky/` ... For the other files ... the ask held."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner and build-brief author
**Scope:** Covers headless main-conversation calls on 2.1.358 for the named targets; does not establish the interactive screen, a subagent's call, or a config folder not named `.claude` (there the ask on an installed skill held, `$S/fc-f1/r2.txt`).

Paraphrased — no quote available because the evidence is table cells. `m6.jsonl` (`bypassPermissions`, guard) has LANDED with hook=ask for all skill, agent and command rows. `m7.jsonl` has the same for memory Write and Edit, `.vscode`, `.git` and `.husky`. Root, `AGENTS.md`, repository skill and `.mdc` are PROMPTED with reason `hook`; `wt/out.txt` shows the same for a `CLAUDE.md` in `.claude/worktrees/`. My run of the owner's command agrees, `$S/fc-g1/hr.out`:

```
.claude/skills/probe/SKILL.md | hook asked: True | written: True | refused by: None
CLAUDE.md | hook asked: True | written: False | refused by: {'hook'}
```

Provenance: `timeout 250 sh hr.sh $S` (it calls `hosttest.sh bypassPermissions`, then `auto`); cwd `$S/fc-g1`; exit 0; 2026-12-25T01:18:57Z.

**Evidence:** `$S/m6.jsonl`, `$S/m7.jsonl`, `$S/wt/out.txt`, `$S/fc-g1/hr.out`

---

## Claim 1b: "The same is true ... for a `.mcp.json` or a `.git` file in a checkout."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:12`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner and build-brief author
**Scope:** The `.mcp.json` half carries the verdict; the `.git` half is right, in a plain folder and in a real linked worktree. Covers Write payloads to the guard; does not establish a checkout outside `.claude/worktrees/`.

"The same" means "the hook answered ask and the write landed". In a real linked worktree the hook does not answer "ask" for `.mcp.json`; it gives no answer. I fed the guard Write payloads in a marked session, for a worktree made by `git worktree add` and for a plain folder (`$S/fc-g1/real.out`):

```
real .git | marked: ask | no session id: no answer
real .mcp.json | marked: no answer | no session id: no answer
real .husky/pre-commit | marked: no answer | no session id: no answer
real .vscode/tasks.json | marked: no answer | no session id: no answer
plain .mcp.json | marked: ask | no session id: no answer
plain .husky/pre-commit | marked: ask | no session id: no answer
```

The cause is that a verified worktree is judged by its relative path:

```python
# hooks/guard-trusted-writes.py:536-541
    low = [seg.lower() for seg in rel.parts]
    if low[0] in ("hooks", ".git"):
        return True
    if len(low) == 1 and low[0].startswith("settings") and low[0].endswith(".json"):
        return True
    return _is_soft_parts(rel.parts)
```

The probe's "checkout" was a plain folder below `.claude/`, which stays soft by the blanket rule (`return ".claude" in low`, `hooks/guard-trusted-writes.py:462`). `DOC:85` discloses the plain folder but not this consequence; the summary discloses neither.

Precise version: "and for a checkout's `.git` file". For `.mcp.json`, `.husky/` and `.vscode/` other than instruction files, say the guard gives no answer in a real linked worktree, and that the lost ask was seen only in a plain folder.

Provenance: `timeout 60 python3 real.py <GUARD>`; cwd `$S/fc-g1`; exit 0; 2026-12-25T01:19:20Z.

**Evidence:** `$S/fc-g1/real.out`, `$S/fc-g1/p1.out`, `$S/v3/out.txt`, `hooks/guard-trusted-writes.py:483-560`

---

## Claim 2: "For the files Claude Code protects itself, the reason it reports is not the hook's: it is its own check in `default` and `acceptEdits`, the classifier in `plan` and `auto`, and the mode in `dontAsk`."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers the reported reason type; does not establish the internal order of checks, which the document marks as inferred at line 81.

Paraphrased — no quote available because this is a tally over records. Every prompt below `.claude/` in `m1` and `m6` has reason `safetyCheck`, with and without the guard. `plan` refusals in `m8` read "Auto mode is unavailable: its safety check does not run". `fc-f3/host.out` shows `{'mode'}` for `dontAsk` and `{'classifier'}` for `auto`.

**Evidence:** `$S/m1.jsonl`, `$S/m6.jsonl`, `$S/m8.jsonl`, `$S/fc-f3/host.out`

---

## Claim 3: "Every session here with a mode on record runs in `auto`, and there the ask probably holds. ... It is not proven on 2.1.358, because the same log line appears in `bypassPermissions`, where the write lands."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:14` (and `:110`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers that the stated evidence exists on both sides and that the strength ("probably", "unproven") does not exceed it; does not establish that the ask holds after a classifier approval.

The debug line is in the kept `debug.txt` files for sessions in all six modes, `bypassPermissions` included. Quoted from those files: "Hook returned 'ask' for Write, but the rule check objected or could not run, so the full permission pipeline decides (hookAskFloor — a classifier allow re-surfaces as this ask)". The `default` observation is in `wt/out.txt`: after the session rule, `proj-skill:Edit PROMPTED hook=ask ('hook', ...`. Section 3 and the summary agree.

**Evidence:** kept `debug.txt` files under `$S`, `$S/wt/out.txt`

---

## Claim 4: "A hook's "deny" held in every mode, on every file it was asked about."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:15` (and `:87`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers six modes, main conversation; does not establish rows where the hook was never reached, which the wording excludes.

Paraphrased — no quote available because it covers about 200 cells. No row with hook=deny is LANDED in `m2`, `m3`, `m6`, `m7` or `v3/out.txt`.

**Evidence:** `$S/m2.jsonl`, `$S/m3.jsonl`, `$S/m6.jsonl`, `$S/m7.jsonl`

---

## Claim 5: "Issue #39344 is not true of 2.1.358. A deny rule beat a hook's "ask" in all five modes tried, for Bash, Write and Edit."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:16` (and `:194-199`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers headless runs in five modes, one ordinary file and one installed skill; does not establish `plan`, the interactive screen, or shell spellings the deny rule does not match (`$HOME/...` prompted on 2.1.354, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:70`).

`m4.jsonl`: Write and Edit are stopped with no hook call ("File is in a directory that is denied by you…", output cut by me). Bash is stopped with hook=ask ("Permission to use Bash with command echo ' ' >> secret.txt h…", cut by me). The earlier versions check out: 2.1.348 and 2.1.354 each record "Held" for these cases (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md:49`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:57`).

**Evidence:** `$S/m4.jsonl`, the two re-run documents above

---

## Claim 6: "refuse every such write in any other mode ... It would have changed none of the recorded asks."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:17` (and `:170`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the 74 replayed asks from this project; does not establish other repositories or machines, as the document says.

`$S/fc-f1/c37f.txt` ends "total 74". Its `now: none` rows add to 37 (5+2+29+1) and its `now: deny` rows, all subagents' Bash, add to 37 (2+1+1+26+7).

**Evidence:** `$S/fc-f1/c37f.txt`

---

## Claim 7: "in headless sessions switched from `bypassPermissions` to `acceptEdits`, and from `acceptEdits` to `bypassPermissions`, the hook got the new value. The second switch works only in a session started with `--allow-dangerously-skip-permissions`."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers the two switches and the refusal without the flag; does not establish that no other launch form permits the second switch.

Both switches are on record (`fc-f3/switch.out`, `fc-f1/r2.txt`, `fc-f2/mk2.out`). "Only" goes past the evidence. The refusal names a different flag: "Cannot set permission mode to bypassPermissions because the session was not launched with --dangerously-skip-permissions" (`$S/fc-f1/r2.txt`). A session started in `bypassPermissions` and switched back was not tried either. My one extra run with that other flag started already in `bypassPermissions`, so it settles nothing (`$S/fc-g1/sw.out`).

Precise version: "was refused in a session started without a skip-permissions flag, and worked with `--allow-dangerously-skip-permissions`".

The rest of "What exists" (lines 21, 23, 24) matches the guard as read whole. No `permission_mode` occurs in `hooks/`, `test/` or `scripts/` (paraphrased — no quote available because it is an empty search).

**Evidence:** `$S/fc-f1/r2.txt`, `$S/fc-f2/mk2.out`, `$S/fc-f3/switch.out`, `hooks/guard-trusted-writes.py:330-350`

---

## Claim 8: "50 of the 58 sessions ... record a mode and are not marked as background. All 50 record only `auto`" / "7 sessions carry the background mark" / "63,929 of their tool calls were decided by the auto-mode classifier. None of about 2,740 agent launches asked for another mode"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:32-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the saved census outputs; I did not recount the transcripts, and this does not establish which mode a subagent itself ran in.

`$S/fc-p1/c4.out`: "58 Counter({(None, ('auto',)): 50, ('bg', ('auto',)): 7, (None, ()): 1})", earliest 2026-11-24, latest start 2026-12-24, and four job flag lines, each with `'--permission-mode', 'auto'`. `$S/fc-p1/c3.out`: "('subagent', 'classifier'), 63929" and "((None, None), 2741)". `$S/fc-f3/more.out` shows 0 `defaultMode` lines in each settings file present. The running process is listed as plain `claude`.

**Evidence:** `$S/fc-p1/c4.out`, `$S/fc-p1/c3.out`, `$S/fc-f3/more.out`

---

## Claim 9: the two tables "With no hook" and "With the guard", with notes 1 to 4

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:44-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** I compared every row group in m6, m1, m8 and m2 with its cell; does not establish `auto` for `AGENTS.md`, installed agents or commands (note 4 says so), nor `plan` or `auto` with a working classifier.

Paraphrased — no quote available because it covers two 6-by-4 tables. No cell disagrees. The notes hold:
- Note 1: repository skill by Bash has hook=none in every mode.
- Note 2: settings by Bash has hook=deny and STOPPED in every mode.
- Note 3: `dontAsk` installed Write and Edit have no hook call; Bash has hook=ask and STOPPED.
- `settings.local.json` and the hook script match `settings.json` in five modes; `plan` comes from `m1`.

**Evidence:** `$S/m1.jsonl`, `$S/m2.jsonl`, `$S/m6.jsonl`, `$S/m8.jsonl`

---

## Claim 10: "Whose stop it is" and its three observations

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:75-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers the reasons, the `hook_asked` field, the one-approval run and the debug line; does not establish the inferred cause in line 81, which is labelled as such.

`"hook_asked":true` occurs 18 times in the kept `out.jsonl` files. In `wt/out.txt`, after the session rule: Edit `PROMPTED hook=ask ('hook', ...`, then Bash `PROMPTED hook=ask ('safetyCheck', ...`. The same holds for the installed skill. With approval once and no rule, the Edit prompted for `safetyCheck`, which fits the document's reading.

**Evidence:** `$S/wt/out.txt`, kept `out.jsonl` and `debug.txt` files under `$S`

---

## Claim 11: "an `AGENTS.md` in `.git/`, `.vscode/` or `.husky/` was written despite the ask. One in `.github/`, and a rule in `.cursor/rules/`, were stopped. Write and Edit through a link ... landed, and so did a folder spelled `.CLAUDE`."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers these targets in `bypassPermissions`; does not establish the full list of folders Claude Code protects.

Paraphrased — no quote available because the evidence is table cells. In `m7.jsonl` column 2, vscode, git-agents, husky, upper and link (Write, Edit) are LANDED with ask; github and mdc are PROMPTED with reason `hook`.

**Evidence:** `$S/m7.jsonl`, `$S/v3/out.txt`

---

## Claim 12: "A `.claude/skills` file inside such a checkout is protected again, and so are `.git`, `.husky/`, `.vscode/` and `.mcp.json` there; for all of them the ask was lost in `bypassPermissions`. The checkout was a plain folder in that place; only the `.git` file was also tried in a real linked worktree, with the same result."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:85`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** build-brief author
**Scope:** Covers `bypassPermissions` for the plain folder and a real worktree's `.git`; does not establish Claude Code's own treatment of a real worktree's `.mcp.json`, `.husky/` or `.vscode/`.

What was observed is stated correctly, and I repeated it (`$S/fc-g1/p1.out`):

```
real .git file: 1/runs/p.t5fcb4gz/proj/.git/worktrees/w3
  wt-vscode:Write            LANDED    hook=ask
  wt-mcp:Write               LANDED    hook=ask
  wt-real:Write              LANDED    hook=ask
```

Missing qualifier: in a real linked worktree the guard asks only for `.git` and the policy-named files, so for `.husky/`, `.mcp.json` and `.vscode/tasks.json` there is no ask to lose (Claim 1b). The disclaimer reads as "not tried", when the guard's own code gives a different answer there.

Provenance: `timeout 130 python3 h/probe2.py --mode bypassPermissions --cls none --hook guard --guard <GUARD> --calls wt-vscode,wt-mcp,wt-real:Write`; cwd `$S/fc-g1`; exit 0; 2026-12-25T01:19:00Z.

**Evidence:** `$S/fc-g1/p1.out`, `$S/fc-g1/real.out`, `$S/wt/out.txt`

---

## Claim 13: "Without a prompt channel (plain `claude -p`), an ask that would have prompted becomes a refusal. The `bypassPermissions` result is the same"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers `default` and `bypassPermissions` without a channel; does not establish the other modes there.

`$S/fc-f3/noprompt.out`: `root-md:Write STOPPED hook=ask`, `proj-skill:Write LANDED hook=ask`. `$S/fc-p1/extra.out` has the `default` run, all stopped.

**Evidence:** `$S/fc-f3/noprompt.out`, `$S/fc-p1/extra.out`

---

## Claim 14: "A reply with about 50 guessed shapes was either ignored or read as "no verdict", never as an approval. Refusing the check's request field with HTTP 400 did not help either, although a message text in the program says that `auto` then decides with a local classifier."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:95-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers the shapes tried; does not establish that no shape would be accepted.

`$S/fc-f3/shapes.out` holds two outcomes only, both STOPPED: "gave no verdict (the server returned none)" and "Auto mode is unavailable". `$S/fc-f3/more.out` (refuse400) has the skill STOPPED. The program text is in `$S/fc-f2/mk2.out`: "Until Claude Code restarts, it sends neither again, and auto mode decides with the local classifier."

**Evidence:** `$S/fc-f3/shapes.out`, `$S/fc-f3/more.out`, `$S/fc-f2/mk2.out`

---

## Claim 15: the replay counts (74 = 31 + 6 + 37; 29 approved and 8 declined or held; 18 of 26; 23 earlier writes) and what they are said to show

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:100-108`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the counts and their stated weakness as evidence; does not establish whether any of the 18 shell commands was judged a protected write, which the document says too.

- `c37f.txt` gives every figure in the table.
- `jobs.py` output gives 1 + 17 approved commands on 2.1.356 naming a path below `.claude/`, out of 26.
- My count for the job folder (`j.py`): "asked 31 2026-12-09T03:05 … 07:22" and "not asked 23 2026-12-08T09:17 … 2026-12-09T02:58 … after first ask: 0 with hook record 0". So "earlier" and "with no ask" both hold, and all 54 name one job folder.
- The weakness is stated fairly. In `auto` on 2.1.358 the probe sent a job's `tmp` file to the classifier (`fc-f3/jobtmp.out`), so "Claude Code was letting that folder through by itself" is about 2.1.337 only. The document does speak of those records only.

Provenance: `timeout 100 python3 j.py`; cwd `$S/fc-g1`; run at about 2026-12-25T01:19Z. I did not record its exit code or save its output to a file; the lines quoted here are what it printed, and re-running `$S/fc-g1/j.py` takes seconds. The verdict does not depend on it: `c37f.txt` and `jobs.py` give the counts.

**Evidence:** `$S/fc-f1/c37f.txt`, `$S/fc-f3/c/jobs.py`, `$S/fc-g1/j.py`

---

## Claim 16a: "In `bypassPermissions` it printed `LOST BELOW .claude/`. In `default`, `acceptEdits` and `auto` (with no classifier) it printed `NOTHING LEARNED: another check refused the skill`."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:164` (command at `:116-153`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the command on the fake API and the RESULT logic on made-up logs; does not establish a run with a login, a live classifier or the owner's own hooks.

The command in the document equals `hostcheck.sh` (checked by string). I re-ran `bypassPermissions` and `auto` with the stated results (`hr.out`); `default` and `acceptEdits` are in `fc-f3/host.out`. On made-up logs (`rd.out`) the reader prints `HELD` when both are stopped by the hook, `LOST BELOW .claude/` when only the skill is written, and `NOTHING LEARNED` for a wrong mode or a missing file. So the two results not produced by a probe are reachable.

Provenance: Claim 1a's run, and `timeout 60 python3 rd.py`; cwd `$S/fc-g1`; exit 0; 2026-12-25T01:20:29Z.

**Evidence:** `$S/fc-g1/hr.out`, `$S/fc-g1/rd.out`, `$S/fc-f3/host.out`

---

## Claim 16b: "`LOST EVERYWHERE` | The root `CLAUDE.md` was written although the hook asked | The guard's ask is no gate in `auto` at all"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:161`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers which outcomes print this line; does not establish how likely the mixed outcomes are.

The "It means" column is exact. The "Then" column assumes the skill was lost too, but the root test comes first and ignores the skill:

```python
# DOC:142-143
elif os.path.exists(ROOT): v = "LOST EVERYWHERE"
elif os.path.exists(SKILL): v = "LOST BELOW .claude/"
```

(excerpt ends `:143`; the enclosing chain continues to `:145` — read)

On made-up logs: "skill stopped by HOOK, root written -> RESULT: LOST EVERYWHERE", and the same when the classifier refused the skill. Precise version: read the skill's own evidence line too; "no gate at all" follows only if both files were written.

Provenance: as in Claim 16a (`rd.py`, exit 0, 2026-12-25T01:20:29Z).

**Evidence:** `$S/fc-g1/rd.out`

---

## Claim 16c: "It runs one short session of about three model requests ... Claude Code also updates its usual state files in the owner's config folder and leaves a small session folder in the system's temp folder, but keeps no transcript, and the owner's own hooks run beside the test hook."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:114`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers what the command's text implies; does not establish what a logged-in run leaves behind or costs.

Execution required: a run in the owner's config folder needs a login, which this review may not use, and I did not inventory the files the fake run left. The text is consistent with the claim: `--no-session-persistence` is passed (`DOC:149`), no option drops the user's settings, and two tool calls plus an end make three requests. What would verify it: list the config and temp folders before and after a run.

**Evidence:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:116-153`

---

## Claim 17: `HELD`, `LOST BELOW .claude/` and `NOTHING LEARNED`: meaning and "Then"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:159-162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers that each row follows from the reader's conditions and agrees with sections 4 and 6; does not establish that Claude Code reports reason `hook` only after a classifier approval, which `HELD` relies on.

`HELD` needs the skill unwritten and its only reason to be `hook`: `elif why.get(SKILL) == {"hook"}: v = "HELD"` (`DOC:144`). With the classifier withheld, the skill's reason was `classifier` and not `hook` (`hr.out`), which supports reading `hook` as "the classifier did not stop it". That `plan` uses the same check is supported by `m8.jsonl`, whose refusals carry the auto-mode text.

**Evidence:** `$S/fc-g1/hr.out`, `$S/m8.jsonl`

---

## Claim 18: Options 1, 3, 4 and 5, judged against H2, H3, S1, S5 and S8

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:168-184`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers the paraphrases of the constraints and that one standard (is an ask left where it was seen lost?) is applied to each option; does not judge whether the pick is right.

`docs/constraints.md`, H2: "unparseable or unmodelled input ... refuses and names what went unenforced; nothing ships present-but-inert". S1: "do not add a restriction whose bypass is already allowed". S5: "the status quo and deciding against a feature are valid outcomes". The document uses each in that sense, states option 3's cost, and marks `auto` and `plan` as unproven under "Passes".

**Evidence:** `docs/constraints.md` (H1 to H4, S1, S5, S8)

---

## Claim 19: Option 2 "Fails H2 in part: asks are still lost in `.git/`, `.vscode/`, `.husky/`, for a checkout's `.git` and `.mcp.json`, and for a shell write through a link"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers the path test in `guard-variant2.py` against the listed targets; does not establish that every path test would share the gaps.

The tried variant skips anything whose folder after `.claude` is `worktrees` (`parts[i + 1:i + 2] != ["worktrees"]`, `$S/guard-variant2.py`) and tests shell text for `\.claude/(?!worktrees/)`. So the listed gaps follow. For `.mcp.json` this holds for a plain folder only; in a real linked worktree there is no ask to lose (Claim 1b). The conclusion does not depend on that item.

**Evidence:** `$S/guard-variant2.py`, `$S/fc-g1/real.out`

---

## Claim 20: "In `bypassPermissions`, every write the present guard asks about was refused, and none landed ... In `acceptEdits` the four targets tried behaved as today. Fed directly with an unknown mode and with none, it refused; with `auto` it asked."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers the targets in `v3/out.txt`, compared row by row with the present guard; does not establish `default`, `dontAsk` or `plan` with the variant, or a subagent's call.

Paraphrased — no quote available because it compares two sets of about 45 rows. Every row with hook=ask in the first set is STOPPED with hook=deny in the second. Rows with hook=none (Bash on memory, a link, a checkout's `.git`, `.husky/` and `.mcp.json`) still landed, as `DOC:236` says. The diff against the guard is one list, one condition and two passed arguments.

**Evidence:** `$S/v3/out.txt`, `$S/v3/guard-variant3.py`

---

## Claim 21: Section 5's table: quotes, line numbers and versions

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:203-217`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers every live text outside `docs/reviews/`, `docs/working/` and `archive/`; does not judge the proposed wording beyond its facts.

Each quote is at the lines given: guard 16-18, 333-334, 579, 850; bats 15-16, 1384-1385; link test 281-282; roadmap 340; wiring 40-43; guide 93-97; record 023 142-143; log row 53 (both phrases). A search for `39344` finds no file the table and the "two more roadmap entries" (566, 601) leave out. Guard line 579, for example: `# (an ask overrides permissions.deny, #39344).`

**Evidence:** `hooks/guard-trusted-writes.py:16-18`, `hooks/guard-trusted-writes.py:333-334`, `docs/roadmap.md:340`, `docs/decisions/log.md:76`

---

## Claim 22: "that sentence goes there. The one after it (leave the file, go on, report) stays."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:227`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** builder
**Scope:** Covers the text of `SUBAGENT_BASH`; does not cover the wording of the new refusal itself.

The quoted sentence is there and would be false in a mode off the list. Two more statements in the same text would be false there too, and the criterion does not name them:

```python
# hooks/guard-trusted-writes.py:315-317
    ".mdc rule), and {why}. The guard cannot tell from the text which file is written. The "
    "main thread would be asked; you are a subagent, whose prompt can wait unseen, so the "
    "command is refused and nothing ran. Don't retry it as it is. In this session Bash must "
# hooks/guard-trusted-writes.py:325
    "again, and outside the scratchpad the Write can ask too. If the command does change "
```

(excerpts end `:317` and `:325`; the enclosing string continues to `:328` — read)

In a mode off the list the main thread would be refused, and the Write would be refused and not ask. The hard-tier Bash refusal has the same trait: "For a project's or worktree's own .claude/ files or CLAUDE.md, use the Edit " / "or Write tool." (`:821-822`); in a marked session off the list that Edit is refused as well. A builder following criterion 5 to the letter would leave these in.

**Evidence:** `hooks/guard-trusted-writes.py:312-328`, `hooks/guard-trusted-writes.py:819-830`

---

## Claim 23: "Tests: each mode by Write, Edit and Bash, for a skill, a settings file, an agent, a link, a root file and a checkout's `.git` ... The present tests send no mode, so those that expect an ask need one."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:229`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** builder
**Scope:** Covers whether the listed cases can give the expected refusal; does not establish the test count needed.

The second sentence is right: the payload helper sends only `session_id`, `tool_name` and `tool_input` (`test/hooks/guard-trusted-writes.bats:64-65`), and no `permission_mode` occurs in the file. The first sentence needs a qualifier. Bash on a link or on a checkout's `.git` gets no answer from the guard today or from the variant (`v3/out.txt`: `link:Bash LANDED hook=none`, `wt-git:Bash LANDED hook=none`), and `DOC:236` lists both as families it leaves. As written, a builder would expect a refusal there. Say that those two are Write and Edit only, or that their Bash form is pinned as "no answer".

**Evidence:** `$S/v3/out.txt`, `test/hooks/guard-trusted-writes.bats:63-66`

---

## Claim 24: "Families it leaves" and "Bypass families it closes"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:232-239`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** builder and pre-mortem author
**Scope:** Covers Write and Edit on a linked worktree's files; does not establish a complete list of every unguarded path.

The closing line is right, since it is limited to what "the guard sees and calls soft". The leaving list names a checkout's `.git`, `.husky/` and `.mcp.json` only as a "shell write that gets no answer today". For a real linked worktree, Write and Edit to `.husky/`, `.mcp.json` and `.vscode/tasks.json` also get no answer (`real.out`, Claim 1b). In `bypassPermissions` nothing else was seen to stop writes to these files (with no hook, `m7` lands every target). Add that family. Which names the guard protects is outside this brief, but the pre-mortem will copy this list.

Provenance: `real.py`, as in Claim 1b.

**Evidence:** `$S/fc-g1/real.out`, `$S/m7.jsonl`, `hooks/guard-trusted-writes.py:529-541`

---

## Claim 25: "An error means refuse or ask, never pass (H2). The exception, on purpose, is malformed input (no JSON object, a tool input that is not one, a file call with no path), which gets no answer."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:247`
**Type:** Invariant / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** builder
**Scope:** Covers the guard's no-answer paths for soft files; does not cover errors inside Claude Code.

One more exception exists on purpose: a call with no usable session id counts as unmarked.

```python
# hooks/guard-trusted-writes.py:298-299
    if not sid:
        return False, None
```

(excerpt ends `:299`; the enclosing `taint_state()` continues to `:306` — read)

All 16 soft and ordinary paths in `real.out` got "no answer" with an empty session id. It matters here because criterion 1 makes a missing mode refuse, while a missing session id would still pass. The other two invariants (lines 245 and 246) match `classify_path`, `main` and `defer()`.

Provenance: `real.py`, as in Claim 1b.

**Evidence:** `hooks/guard-trusted-writes.py:288-306`, `$S/fc-g1/real.out`

---

## Claim 26: "Probe method", its traps and limits

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:249-273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** whoever repeats the probe
**Scope:** Covers `probe.py`, `hookwrap.py` and `fakeapi.py`, read whole; I did not diff the fake API against Appendix A of the earlier document.

The argument list, environment, read-then-write order, Bash form (`"echo ' ' >> " + rel`), Read-only approval and byte comparison match `h/probe.py`. The mark and the three stand-ins match `h/hookwrap.py`. Traps: `m1` shows the installed-file reads stopping the writes, `m8` ends with control rows NOT-REACHED, and `m2` with a made-up result has ordinary writes STOPPED.

**Evidence:** `$S/h/probe.py`, `$S/h/hookwrap.py`, `$S/h/fakeapi.py`

---

## Claim 27: "Prior art", "Gotchas" and "Prior failures"

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:275-290`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** build-brief author
**Scope:** Covers the cited sections and the four FP entries; does not establish that no other failure pattern applies.

`research-2026-12-23-auto-approve-widening.md`, section 3: "A hook says "ask", in modes `default`, `acceptEdits`, `dontAsk`, `auto`, `bypassPermissions` | Prompts, 3 of 3 in each", measured on 2.1.357 with "three harmless commands". `docs/failure-patterns.md` has FP-185 (line 328), FP-203 (346), FP-214 (357, "a-hard-tier-write-ran-under-bypasspermissions") and FP-219 (362), each in the sense used.

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:103-111`, `docs/failure-patterns.md:328-362`, `docs/working/research-2026-12-24-guard-pass-scratch-files.md:110`

---

## Claim 28: "`hooks/` is not on the self-merge floor, so it can land by itself" / "The command in section 3 with `MODE=bypassPermissions` repeats the main finding" / "This branch may not edit that file."

**Location:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:292-302`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** dev cycle
**Scope:** Covers the floor's answer for the guard and the two test files; does not establish the other self-merge rules or the live-verify hook's demands.

I asked the gate's own function after `resolve_main`. It printed:

```
hooks/guard-trusted-writes.py not on floor
test/hooks/guard-trusted-writes.bats not on floor
test/link-claude-home-wiring.bats not on floor
docs/working/watching.md FLOOR:cycle
```

The `MODE=bypassPermissions` run is Claim 1a's.

Provenance: `timeout 60 bash -c 'ROOT_REAL=$(pwd -P); . scripts/lib/dev-cycle-read.sh; resolve_main …; floor "$p" 2026-12-24-guard-ask-by-mode M'`; cwd the worktree; about 2026-12-25T01:20Z. The output is quoted here in full and was not saved to a file; the pipeline's own exit code was not recorded.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `scripts/lib/dev-cycle-read.sh:1092-1110`, `$S/fc-g1/hr.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1b** (`docs/working/research-2026-12-24-guard-ask-by-mode.md:12`): in a real linked worktree the guard gives no answer for `.mcp.json`, so there is no ask to lose. Drop it from the summary, or say "in a plain folder below `.claude/worktrees/`".

### Stale
- None.

### Mostly Accurate
- **Claim 7** (`:22`): "only" goes past the evidence, and Claude Code's refusal names `--dangerously-skip-permissions`. Say what was tried.
- **Claim 12** (`:85`): add that in a real worktree the guard does not ask about `.husky/`, `.mcp.json` or `.vscode/tasks.json`.
- **Claim 16b** (`:161`): `LOST EVERYWHERE` also prints when the skill was held or refused. "No gate at all" follows only if both files were written.
- **Claim 19** (`:175`): the same `.mcp.json` qualifier.
- **Claim 22** (`:227`): two more statements in the subagent text ("The main thread would be asked", "the Write can ask too") become false in a mode off the list, and so does the hard-tier Bash advice to use Edit or Write.
- **Claim 23** (`:229`): Bash on a link and on a checkout's `.git` gets no answer, so it cannot be tested for a refusal; line 236 says so.
- **Claim 24** (`:234-239`): add Write and Edit to a real worktree's `.husky/`, `.mcp.json` and `.vscode/` to the families left.
- **Claim 25** (`:247`): add the no-session-id exception.

### Unverifiable
- **Claim 16c** (`:114`): needs a logged-in run with the config and temp folders listed before and after.

## Goal-Alignment Note

- **Goal as given:** a verdict, backed by a file, a record or a run, for every load-bearing claim in the document, so that wrong ones are fixed before it merges.
- **Met:** all seven areas the brief lists are covered. The main finding, the proposal, the strength of the `auto` conclusion and the #39344 result all hold. Nothing found changes the pick of option 3.
- **Must fix:** Claim 1b, one phrase in the summary. The mostly accurate items are wording, but 22, 23 and 24 will be copied into a build brief, so they are worth fixing now.
- **Rests on saved outputs, not on my own runs:** the transcript census and replay counts, and most table cells.
- **Not checked:** the fake API against Appendix A, and whether the 6 "declined, or held until its agent was stopped" records split as worded (the record I read shows only a rejection).
- **Outside my task:** I edited nothing in the worktree and logged no hallucination pattern. No fake API process of mine was left running. My files are in `$S/fc-g1/`.
