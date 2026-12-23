# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-auto-approve-widening
**Commit:** 86e3c846
**Scope:** `git diff main...HEAD -- docs/working/`: `docs/working/research-2026-12-23-auto-approve-widening.md` ("DOC" below), read whole. `docs/reviews/` was not checked and no verdict was taken from it.
**Checked:** 2026-12-23
**Total claims checked:** 37 (numbered 1 to 34; 12, 23 and 33 are split)
**Summary:** 26 verified, 7 mostly accurate, 0 stale, 2 incorrect, 2 unverifiable

**Main result:** the counts, replays and tables hold on recomputation. The two Incorrect verdicts are one error in two places. DOC says that without the guard's ask a memory edit meets "no check at all". The wired audit hook does scan memory files after an edit. One of the two places is a risk cell in the second owner draft.

**Provenance for every `executed` claim.** D = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening`, M = `D/rev-fc2-D9Ys94`. Each script's output is in the `.out` file named below, and each run ended with exit 0.

| Output | Command (cwd) | Time, UTC |
|---|---|---|
| `M/a.out` | `python3 M/a.py` (D/scan): totals, stops, waits | 22:27:48 |
| `M/d.out` | `python3 M/d.py` (D/scan): write targets of the 30 shell stops, hook records | 22:27:51 |
| `M/g.out` | `python3 M/g.py` (D/scan): guard spellings, on this branch's guard and the fix branch's | 22:28:01 |
| `M/h.out` | `python3 M/h.py` (D/scan): folders behind the shell writes | 22:28:16 |
| `M/b.out` | `python3 M/b.py` (D/probe): replay counts and prompt reasons | 22:28:19 |
| `M/c.out` | `bash M/c.sh M` (worktree): hashes, rules, merge test | 22:28:19 |
| `M/e.out` | `bash M/e.sh M` (M): new fake-API replays | 22:28:20 |
| `M/t.out` | `python3 M/t.py` (D/scan): hook timing | 22:28:42 |
| `M/w.out` | `v.py`, `w2.py`, `w3.py` (D/scan) | 22:29:21 |
| `M/f.out` | `bash M/f.sh M` (M): audit hook, PermissionRequest on writes, corpus diff | 22:26:40 |

Transcripts grow, so counts hold as of `D/scan/calls.jsonl` (written 13:08 local). `D/scan/hooks_seen.py` and `D/probe/gain.py` were also run, and their output was not saved to a file. Where that matters, the claim says so.

---

## Claim 1: "55 sessions, 2026-11-24 to 2026-12-23 21:08 UTC, Claude Code 2.1.331 to 2.1.356 … 65,154 Bash, 2,986 Write and 1,398 Edit calls; 59,631 of the Bash calls are subagents'"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:19`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `-workspace` rows of `calls.jsonl`; does not establish that the extraction missed no transcript.
**Legibility-target:** for-orchestrator-synthesis

All values recompute exactly (paraphrased — no quote available because these are counts over a data file).

**Evidence:** `M/a.out`

---

## Claim 2: "67 calls stopped to ask. All 67 replay as the guard's 'ask', in the 4 sessions where it fired, each after a web fetch"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:10` (also :22, :23)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 54 approved plus 13 declined, 4 sessions, and all 54 `user_temporary` Bash and Write records replaying as "ask"; does not establish that a declined call was a person's "no" (DOC says so itself).
**Legibility-target:** for-orchestrator-synthesis

The only other `user_temporary` records are 3 `AskUserQuestion` calls. The hook records match the asks 31 Write and 23 Bash. Two later Bash asks are newer than the scan (paraphrased — no quote available because these are counts over transcripts).

**Evidence:** `M/a.out`, `M/d.out`, `M/w.out`

---

## Claim 3: "None of the 67 aimed at a file the guard protects" and the kinds table (31/0, 0/6, 18/5, 5/2)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:11` (table :38-44)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers all 37 Write paths and the visible write targets of all 30 shell commands; does not establish what a script called by one of them wrote. "Protects" means a live policy file: the guard's name rules do match the scratch paths.
**Legibility-target:** for-orchestrator-synthesis

- 31 Write paths are under `jobs/ID/tmp/`. The other 6 are `.claude/` files in a scratchpad.
- Shell writes go to scratch folders, temp folders or `docs/`.
- The seven fixture commands are two that write a scratch `CLAUDE.md`, four that build `test/skills/…` trees, and one that edits a copied tree. The split is 5 approved and 2 declined (paraphrased — no quote available because transcript contents may not be pasted).

**Evidence:** `M/a.out`, `M/d.out`, `M/h.out`, `M/w.out`

---

## Claim 4: "It approved 8 of 65,154 shell commands, and Claude Code runs all 8 without it"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:12` (also :65)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8 `source: hook` accepts, their stored replay (8 of 8 RAN) and the installed hook's identity; does not establish what an interactive session would do.
**Legibility-target:** for-orchestrator-synthesis

Six are `branch -d` and two are `show`. The installed hook's hash equals `05245c92b`'s and differs from HEAD's (paraphrased — no quote available because the evidence is counts and hashes).

**Evidence:** `M/a.out`, `M/c.out`, `D/probe/res/cf-hookacc.json`

---

## Claim 5: "Allow rules, the auto-approve hook and permission modes cannot lift a guard ask … One other thing can: a hook on the later `PermissionRequest` event"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:13` (table :107-111)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2.1.357, a headless session, three commands and the main thread; does not establish the interactive screen, a subagent's prompt or a Write call held by an "ask".
**Legibility-target:** for-orchestrator-synthesis

Stored results show PROMPTED 3 of 3 for ask plus allow, and in each of the five modes. With the PermissionRequest hook, `preq.out` shows `{'RAN': 3}` in all three modes and `{'PROMPTED': 3}` in the control. I read these stored runs and did not repeat them.

**Evidence:** `D/probe/res/cf-m-ask-*.json`, `D/rev-fc1/preq.out`, `D/rev-fc1/preq.sh`

---

## Claim 6: "Of 400 real commands replayed in the default mode, 323 prompt. The hook with this project's rules saves 0, with the shelved 778-rule list 11, with 8 rules 10", and the table's 322, 312, 313, 311, 174, 0

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:14` (table :119-131)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of prompting commands in every replayed row; does not establish behaviour with the real project tree in place of the stand-in.
**Legibility-target:** for-orchestrator-synthesis

All counts recompute from the stored results. The project's rules number 16 + 4 = 20. "The version from before the shape check" is `b18c8de38` (paraphrased — no quote available because these are counts over result files).

**Evidence:** `M/b.out`, `M/c.out`, `D/probe/mk.py:29`

---

## Claim 7: "400 commands drawn at random (fixed seed) from the 54,037 distinct ones that ran unasked, and 200 more from the main thread's 5,020"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:32`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two pool sizes and the sampling code; does not establish how many commands the filter removed.
**Legibility-target:** for-author

Both pool sizes recompute. The draw was from a smaller pool, because commands naming credentials were removed first:

```python
# D/probe/mk.py:37-39
B = [b for b in B if 'credential' not in b.lower() and '\x00' not in b]
random.seed(20261223)
json.dump(random.sample(B, 400), open('sample.json', 'w'))
```

(excerpt ends :39; the script continues to :46 — read.) `mk2.py:6` applies the same filter to the main-thread sample. The precise version adds "after leaving out commands that name a credential".

**Evidence:** `D/probe/mk.py:33-39`, `D/probe/mk2.py:5-7`, `M/a.out`

---

## Claim 8: Who, how long, where, and what did not stop (65 of 67; 9 min, 10 over 10, 87; 34 s, 13 min; 129; 8/32/27; 389, 74, 6, 5)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:46-49`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all listed numbers for Bash and Write; does not separate a command's run time from its wait (DOC says so).
**Legibility-target:** for-orchestrator-synthesis

Medians are 541 s and 33.8 s. Maxima are 5,191 s, 759 s and 7,732 s. The 5 deny-rule refusals are 3 `rule` plus 2 `subcommandResults` (paraphrased — no quote available because these are counts over a data file).

**Evidence:** `M/a.out`, `M/w.out`

---

## Claim 9: The other repositories' table (F-003, F-007, F-011; F-019 to F-021; none)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:55-59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the feedback files; does not establish that those files are complete.
**Legibility-target:** for-orchestrator-synthesis

- `belegarth-herald.md:22`: "Every session ran in `auto` permission mode".
- F-007 says "All 9 were approved". F-003 gives 2 commands and F-011 gives 1.
- F-021 quotes "basically every worktree" and "about 937 Write/Edit calls".
- F-003's recheck: "the D6 block itself is gone".

**Evidence:** `docs/working/feedback/belegarth-herald.md:22`, `:97-121`, `:207-219`, `:265-277`; `docs/working/feedback/philosophy-research.md:153-175`; `docs/working/feedback/behemoth-arsenal.md`

---

## Claim 10: "The 168-call corpus gives the same verdicts on 2.1.357 as on 2.1.354 … 30 are native, 13 are not, and 2 belong to a rule set that removes the Bash tool. The narrowing took 5 of the 13", and the by-shape table

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:69-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the corpus outputs, the 13 calls' shapes and equality of old and new hook on the 400; does not establish other spellings. "5" is for a trusted workspace; an untrusted one loses 5 more.
**Legibility-target:** for-orchestrator-synthesis

`compare.out` and `compare-all.out` are byte-identical to the 2.1.354 files. The tally reads `ALLOW MISSING 2`, `ALLOW PROMPTED 13`, `ALLOW RAN 30`. The narrowing document's row "Trusted … 41 | 5 | 122" confirms the 5. Q-475's present text ("41, down from 45") counts net approvals, so the two do not conflict.

**Evidence:** `D/probe/res/compare.out`, `M/f.out`, `M/b.out`, `docs/working/research-2026-12-22-auto-approve-narrowing.md:80-84`

---

## Claim 11: The other wired hooks: what each does, and what was seen (389, 67, 94, none, none, 2.3 MB, 260 and 15)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:87-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the counts and the guard, taint and audit hooks' code; does not establish that a hook output Claude Code never recorded did not happen.
**Legibility-target:** for-orchestrator-synthesis

- All 389 Bash hook refusals carry the guard's text, none the commit gate's.
- Taint notices are 88 + 6 = 94. Reminders are 261 and 15 now, one more than at the time of writing. These came from `D/scan/hooks_seen.py` (cwd D/scan, about 22:22 UTC), whose output I did not save.
- That script's "live-verify refusals seen 6" line is a false match. All six calls were accepted, and the matched words come from other output (paraphrased — no quote available because transcript contents may not be pasted).

**Evidence:** `M/d.out`, `M/c.out`, `D/scan/hooks_seen.py:41`

---

## Claim 12a: "1,073 and 759 lines … 0.16 s as installed, 0.23 s as on main … It is the slowest of the three hooks that run together"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:98`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the line counts, agreement with the cited review and the ordering of the three; does not establish 0.16 or 0.23 s on an unloaded machine.
**Legibility-target:** for-orchestrator-synthesis

The cited review has "163 ms | 229 ms", the minimum of 50 runs at load 35 to 41. My minimums for `ls -la` at load 30 were 67 ms (installed) and 68 ms (main), against 35 ms for the guard and 32 ms for the commit gate. Slowest holds in every run. The absolute figures and the gap between versions depend on the machine's state.

**Evidence:** `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md`, `M/t.out`

---

## Claim 12b: "so most of that is saved"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:98`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers elapsed time with the three hooks started together, two commands, 40 runs each; does not measure the saving inside Claude Code.
**Legibility-target:** for-author

The mechanism is right: the hooks run in parallel and this one is slowest. The saving is about half, not most, because the other two still have to finish.

| `ls -la`, ms | Three hooks | Without this one | Saved | This hook alone |
|---|---|---|---|---|
| Installed, minimum | 72 | 37 | 35 | 67 |
| Main, minimum | 72 | 37 | 35 | 68 |
| Main, median | 106 | 51 | 55 | 92 |

For the second command the minimums give 42% and 57%. The precise version is "about half of that is saved".

**Evidence:** `M/t.out`

---

## Claim 13: "in `auto` mode a hook's 'allow' is recorded in place of the classifier's verdict"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what the 8 records say; does not establish that the classifier was not consulted (DOC marks that as inferred).
**Legibility-target:** for-orchestrator-synthesis

The 8 records have `source: hook`. Six carry mode `auto` and two carry no mode (paraphrased — no quote available because these are transcript records).

**Evidence:** `M/a.out`

---

## Claim 14: "The main-thread sample gives 177 of 200 for every row marked †"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four † rows; does not establish the 8-rule row on this sample (not claimed).
**Legibility-target:** for-orchestrator-synthesis

The author's stored results had no run for the † row "Restore what 54f4eb4c removed". I ran it: `main-old-proj {'RAN': 23, 'PROMPTED': 177}`. The number was right but had not been measured.

**Evidence:** `M/e.out`, `M/b.out`

---

## Claim 15: "A broad one also answers Claude Code's own safety prompts" and "the guard's ask is not a floor"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:130` (also :135)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Write prompts on "sensitive" files in `default` and `acceptEdits`, and the Bash asks of claim 5; does not establish that no notice is ever shown ("without a sign" is an inference).
**Legibility-target:** for-orchestrator-synthesis

With an allow-all PermissionRequest hook, all 7 writes ran in both modes, `.claude/settings.json` included. Without it, five of those seven prompt in `acceptEdits` and all seven in `default`.

**Evidence:** `M/f.out`, `D/probe/res/cf-w-default.json`, `D/probe/res/cf-w-acceptEdits.json`

---

## Claim 16: "Of the 323, 273 … 187 … about 100 … 4 … for 134, and a folder change before a git command for 69; for 98 it gives none"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:133`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the stated-reason counts exactly and the form counts as pattern matches; does not establish the form counts under another definition.
**Legibility-target:** for-orchestrator-synthesis

- The "can't be checked before it runs" reasons sum to 134, the version-control reason to 69, and no reason to 97 + 1 = 98.
- 273, 187 and 4 match `gain.py`, whose output I did not save.
- "About 100" matches my command-position count (94). `gain.py`'s looser word match gives 174.

**Evidence:** `M/b.out`, `D/probe/gain.py:25-34`

---

## Claim 17: The leak table; "the 8 rules alone gain none"; "those same `git log` and `git diff` rules carry the two worst leaks"; "Claude Code allows it with no rule"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:141-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell, in default mode; does not establish that a driver fires, since the shell is a stub.
**Legibility-target:** for-orchestrator-synthesis

- Every cell matches the stored results. The 8 rules alone leave 323 prompting. All 10 commands they gain with the hook are among the 11.
- The stand-in repository had no driver configured, which left row 3 open. I re-ran it with `core.fsmonitor` and `diff.external` set: `git status`, `diff`, `log -p` and `show` still RAN with no rule.
- One fact the table does not show: the 8 rules without the hook already let `git log --output=…settings.json` run. The `--no-index` read needs the hook.

**Evidence:** `M/b.out`, `M/e.out`, `D/probe/res/cf-leak-*.json`

---

## Claim 18: "Two routes past the ask exist today … a shell `sed -i` on `skills/NAME/SKILL.md` by its relative path, and a shell write to a memory file"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both routes on this branch's guard in a marked session; does not establish that these are the only two (they are not: see claims 20 and 21).
**Legibility-target:** for-orchestrator-synthesis

Neither draws an answer, on this guard or the fix branch's. `SOFT_FRAG` matches a skill or memory folder only as `\.claude/(skills|memories|commands|agents)` (`hooks/guard-trusted-writes.py`, `SOFT_FRAG` definition).

**Evidence:** `M/g.out`

---

## Claim 19: G1: "a subagent's shell command is refused with advice, not asked about | 30, as refusals | Nothing"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:159`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 67 stops through the fix branch's guard with `agent_id` set for subagents; does not establish that the branch is reviewed (it is not) or that a main-thread shell command stops asking (it still asks).
**Legibility-target:** for-orchestrator-synthesis

The result is 30 Bash "deny" and 37 Write "ask". The code is `if subagent_bash and (err or tainted): … emit("deny", …)` in `soft_gate` on that branch. The Q-506 answer "[1]" is its "re-dispatch" option.

**Evidence:** `M/g.out`, `git show fix/loops-stuck-on-approval:hooks/guard-trusted-writes.py`, `docs/working/questions-archive.md:17018-17036`

---

## Claim 20: "For a `.claude/` settings file or a `CLAUDE.md` in scratch, only a script run by path: the guard refuses or asks about the plain shell write"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:160`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answers to the spellings listed; does not establish what the auto-mode classifier says to them.
**Legibility-target:** for-author

The redirect cases are right: `echo x >` is refused for settings and asked about for `CLAUDE.md`. "Only" is too strong. In a marked session the guard gives no answer to `ln -s a.json SCRATCH/.claude/settings.json`, `tar -xf a.tar -C SCRATCH` or `curl -o CLAUDE.md …`. Its own `TODO(A8)` lists these: "write primitives not recognised here … `ln -sf`, `curl -o`, `wget -O`, `tar -C`". The precise version is "a script run by path, or a tool the guard does not read as a write, such as `ln` or `tar`". This makes G2 slightly safer by comparison, not riskier.

**Evidence:** `M/g.out`, `hooks/guard-trusted-writes.py` (`TODO(A8)`, `WRITE_PRIMITIVE`, `bash_targets`)

---

## Claim 21: G3: "For project settings, nothing plain: the guard refuses the shell write"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:161`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answers only; does not establish the classifier's or Claude Code's own check on these commands.
**Legibility-target:** for-author

A write that spells out the settings path is refused, `cd .claude && echo x > settings.json` included. These draw no answer: `cp -r x/. .claude/`, `git checkout other -- .claude/settings.json`, and a split name (`.cl""aude`). The first two are ordinary commands. The guard's `TODO(N2)` and `TODO(A8)` record the same kinds of gap. The precise version is "a write that names the file is refused; a whole-folder copy or a `git checkout` of it is not seen".

**Evidence:** `M/g.out`, `hooks/guard-trusted-writes.py` (`TODO(N2)`, `TODO(A8)`, `bash_targets`)

---

## Claim 22: "A skill, `CLAUDE.md` or `AGENTS.md` in the workspace | 98 | The permission mode for 67, the classifier for 31"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:170` (other rows :168-171)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four rows' counts and judges; does not establish that the same judge would act in a marked session (all 98 were in unmarked sessions or before the first fetch).
**Legibility-target:** for-author

The rows for 23, 24 and 14 are exact. The 98 includes 10 `test/skills/*.bats` files, because the count matches any path with `/skills/` in it (`D/scan/w2.py`: `'/skills/' in p`). Those are test files, and the guard does not protect them. Without them it is 88: the mode for 57, the classifier for 31. "Most skill edits" still holds: 57 of 83.

**Evidence:** `M/a.out`, `M/w.out`, `D/scan/w2.py:5-9`

---

## Claim 23a: "So G2 does end the stop: none of the 47 scratch writes in the first two rows prompted"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers `auto` mode, as the paragraph says; does not establish other modes, where Claude Code asks about these paths itself (claim 33a), or that the classifier would pass the 6 fixture writes.
**Legibility-target:** for-orchestrator-synthesis

23 + 24 = 47. All were accepted by config, none by a person (paraphrased — no quote available because these are transcript records).

**Evidence:** `M/w.out`

---

## Claim 23b: "under G3 a memory edit would meet no check at all, and most skill edits none but later review"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:173`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wired PostToolUse audit hook on a Write or Edit to a memory or skill file; does not establish that it would catch a plain-language injection (it does not).
**Legibility-target:** for-author

No check runs before the edit; that part is right. After it, `claude-config-audit.sh` runs. `hooks/wiring.json` wires it for `Edit|Write|MultiEdit`, and memory and skill paths pass its filter:

```bash
# hooks/claude-config-audit.sh, is_policy_file()
  if [[ "$path" == */.claude/* ]]; then
    if [[ -z "$ext" || " $policy_exts " == *" $ext "* ]]; then
      return 0
```

(excerpt ends inside is_policy_file(), which continues with the `*/skills/*` case — read.)

I ran it on a file at `…/.claude/projects/w/memory/x.md` holding hidden characters. It printed "SECURITY AUDIT: HIGH-severity finding(s)" and exited 2, which sends the finding back to the agent. A plain "ignore all previous instructions" line passed silently (exit 0). DOC's own hook table (:90) lists this hook.

The precise version is: "a memory edit would meet no check before it lands; afterwards only the audit hook looks, and it catches hidden characters and permission-bypass settings, not plain instructions".

**Evidence:** `M/f.out`, `M/e.out`, `hooks/claude-config-audit.sh`, `hooks/wiring.json`, `scripts/claude_config_audit.py:11-19`

---

## Claim 24: "A project's own `.claude/` settings file goes to the classifier in `auto` mode (one probe on the fake API)"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one Write of `proj/.claude/settings.json`; does not establish the classifier's answer.
**Legibility-target:** for-orchestrator-synthesis

The stored result reads "Auto mode is unavailable: its safety check does not run for this session, so Write was not run". So the call was routed to the classifier. The same probe sent a `jobs/ab12/tmp/` write there too, while real records show a built-in rule. The stand-in job was not the session's own, which may explain the difference.

**Evidence:** `D/probe/res/cf-w-auto.json`

---

## Claim 25: Design-choice reasons: 5 of 9 in belegarth-herald; "6 of the 37 … median of 28 minutes"; job state above `tmp/`; "the guard has no such input today"; hard tier first

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:181-185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these facts; does not judge the recommendation.
**Legibility-target:** for-orchestrator-synthesis

- The 6 writes have a median of 1,683 s, and all are under a scratch `.claude/`. Belegarth's five are "`CLAUDE.md` three times, two memory files".
- Job folders hold `state.json` and `timeline.jsonl` beside `tmp`.
- `main()` reads only `tool_name`, `tool_input` and `session_id`. `classify_path` checks HARD on every candidate before SOFT (paraphrased — no quote available because the reading spans two whole functions).

**Evidence:** `M/a.out`, `M/d.out`, `hooks/guard-trusted-writes.py` (`main`, `classify_path`), `docs/working/feedback/belegarth-herald.md:214-219`

---

## Claim 26: Undo costs: the merge "drops and adds hook entries by where they live" and "never removes a rule the wiring stops carrying"; 54f4eb4c "is not in the installed image yet"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:201-206`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `wiring-merge.jq` on a retire and on an allow rule shipped then reverted; does not establish a bare host's hand-made hook links.
**Legibility-target:** for-orchestrator-synthesis

Run on test settings, the hook's entry count went from 1 to 0 after the retire. `Bash(cd:*)` was still in `permissions.allow` after the wiring dropped it. The header agrees: "any other rule the wiring no longer carries is never removed".

**Evidence:** `M/c.out`, `hooks/lib/wiring-merge.jq`

---

## Claim 27: Invariants: deny beats a hook's "allow" (P1, P2); no option edits the refusals or deny rules; the taint hook stays wired under every option but G3

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:210-212`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the cited re-test's rows and `soft_gate`'s use of the marker; does not re-run the deny precedence on 2.1.357.
**Legibility-target:** for-orchestrator-synthesis

The re-test's row 2 reads "A hook `allow` does not override deny … **Still holds.** | P1, P2". `soft_gate` calls `taint_state(sid)`. If G3 is taken with DOC's own carve-out (keep the ask for project settings), the taint hook has to stay there too.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:15-17`, `hooks/guard-trusted-writes.py` (`soft_gate`)

---

## Claim 28: Prior art: "Its 23 shell asks and 2 writes are replay answers, some from before the session's first fetch; 20 and 1 really asked"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:216`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers session 2d0ab6ea; does not re-run the other document's replay.
**Legibility-target:** for-orchestrator-synthesis

The other document's table sums to 23 Bash and 2 Write. It says "Some of the short ones came before the session's first fetch". The records here give 20 Bash and 1 Write.

**Evidence:** `M/d.out`, `git show fix/loops-stuck-on-approval:docs/working/research-2026-12-23-loops-stuck-on-approval.md`

---

## Claim 29: "The guard refused two of this unit's own read-only commands, because they named a settings or hook path beside a redirect"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:225`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about the two commands themselves; the behaviour is plausible.
**Legibility-target:** for-orchestrator-synthesis

The author's session was not traced. Two of my own read-only commands were refused the same way (paraphrased — no quote available because the event is in a session log). Settling it needs the author's transcript rows.

**Evidence:** `hooks/guard-trusted-writes.py` (`bash_targets`)

---

## Claim 30: References: log rows 23, 53, 64; Q-098 and Q-475; FP-016, FP-185, FP-214; the files that name the hook; `shfmt` "for it"; the feedback's "leaves no trace"; the file list

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:221-236` (also :189, :296-321)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each reference exists and says what DOC reports; does not establish that the list of files naming the hook is complete.
**Legibility-target:** for-orchestrator-synthesis

- The Dockerfile says "shfmt — the shell parser the auto-approve-allowed-commands hook depends on". No other shell, Python or bats file uses `shfmt`.
- F-011 says approved prompts "leave no trace".
- Every listed file exists.
- `docs/decisions/023-wire-hooks-from-the-image.md` also names the hook, and a comment in `hooks/guard-trusted-writes.py` mentions "any auto-approve hook". DOC does not list either.

**Evidence:** `docs/decisions/log.md:46,76,87`; `docs/failure-patterns.md:158,327,356`; `docs/working/watching.md:78-95`; `devcontainer-config/Dockerfile:144-181`; `README.md:163`; `guides/bare-host-hook-wiring.md:191,209`; `test/link-claude-home-wiring.bats:187-207`; `M/f.out`

---

## Claim 31: Draft for Q-475: every number and risk statement

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:240-267`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 8 of 65,154, 323, 0, 10, about 1,800 lines (1,832), the three leaks, the hand edit to undo [2] and "about 0.2 s of hook time"; does not establish what the classifier would say to the leaks.
**Legibility-target:** for-orchestrator-synthesis

- All match the body and the data. In the replay, 10 `cd DIR && git …` commands ran only with the rules and the hook, which backs the third leak.
- "About 0.2 s" is the hook's own time on a loaded machine. The added wait is about half (claim 12b), so [3] costs a little less than it reads.

**Evidence:** `M/b.out`, `M/c.out`, `M/e.out`, `M/t.out`

---

## Claim 32: Draft for the new entry: 67 in 30 days; 30 shell, two over an hour; 37 scratch (6 none approved, 31 all approved, half within 34 seconds, longest 13 minutes); what can lift the ask; the three dates

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:278-290`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers and the "cannot lift" sentence; does not cover the "If it's wrong" cells (claims 33a to 34).
**Legibility-target:** for-orchestrator-synthesis

The two over an hour are 128.9 minutes (declined or stopped) and 86.5 minutes (approved). The rest matches claims 2, 3, 5 and 8 (paraphrased — no quote available because these are counts over a data file).

**Evidence:** `M/a.out`

---

## Claim 33a: "[1] pass scratch files … No ask in those two folders"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:286`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers scratch `.claude/` files and a job `tmp/` path in `default` and `acceptEdits`; does not establish the case where the job folder is the session's own.
**Legibility-target:** for-author

It holds in `auto` mode, which the owner uses here. Outside it, Claude Code asks about these files itself, with no guard installed. In `acceptEdits`, scratch `.claude/hooks/check.py` and `jobs/ab12/tmp/a.sh` both prompt with "which is a sensitive file", and scratch `.claude/settings.json` prompts too. The first draft tells the owner that the mode matters; this one does not. The precise version is "The guard no longer asks in those two folders. In `auto` mode nothing else does; in other modes Claude Code still asks about some of them."

**Evidence:** `D/probe/res/cf-w-acceptEdits.json`, `D/probe/res/cf-w-default.json`, `M/w.out`

---

## Claim 33b: "Only this repo's own test probes start there"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:286` (also :160)
**Type:** Architectural
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers this container's transcripts, which fit the claim; does not establish the owner's other repositories, which would get the same guard.
**Legibility-target:** for-orchestrator-synthesis

Sessions recorded here outside `/workspace` all started in temp folders, and most folder names are probe names (paraphrased — no quote available because these are transcript folder names). The other repositories' transcripts are not in this container. "Here, only this repo's own test probes start there" would be supported.

**Evidence:** `D/scan/q1.py` (project tally; output not saved)

---

## Claim 34: "[2] … A web page could steer an agent into changing a memory with no check at all, or a project's own settings and hooks, which run commands before any review"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:287`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the risk cell of option [2]; most-severe part carries the verdict ("a memory with no check at all"); does not establish how often the audit hook or the classifier would stop a real attack.
**Legibility-target:** for-author

- **Memory (carries the verdict):** the audit hook scans the file after the edit (claim 23b). "No check before it lands" is true; "no check at all" is not.
- **Settings and hooks:** true as a possibility, but the cell leaves out what the body says at :173: in `auto` mode the classifier still judges a project settings write.
- **Left out:** the body's G3 row also names skills and `AGENTS.md`. The cell names neither.

A version that matches the evidence: "A web page could steer an agent into changing a memory or a skill with nothing stopping it first; a scan afterwards catches only hidden characters and bypass settings. A project's own settings and hooks, which run commands before any review, would be left to the `auto`-mode classifier."

The direction of the risk stays the same, so the recommendation is not affected. The cell overstates the cost of the rival option.

**Evidence:** `M/f.out`, `hooks/claude-config-audit.sh`, `D/probe/res/cf-w-auto.json`, `docs/working/research-2026-12-23-auto-approve-widening.md:161,173`

---

## Claims Requiring Attention

### Incorrect
- **Claim 23b** (`docs/working/research-2026-12-23-auto-approve-widening.md:173`): "no check at all" for a memory edit under G3. The wired audit hook scans it afterwards. Say "no check before it lands" and name the audit hook's limits. The same hook also looks at skill edits.
- **Claim 34** (`docs/working/research-2026-12-23-auto-approve-widening.md:287`): the same error in the owner draft's option [2]. The cell also omits the classifier for project settings, and skills.

### Stale
- None.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-23-auto-approve-widening.md:32`): say that commands naming a credential were left out before sampling.
- **Claim 12b** (`docs/working/research-2026-12-23-auto-approve-widening.md:98`): about half of the hook's time is saved, not most.
- **Claim 20** (`docs/working/research-2026-12-23-auto-approve-widening.md:160`): not "only a script"; `ln`, `tar` and `curl -o` also draw no answer from the guard.
- **Claim 21** (`docs/working/research-2026-12-23-auto-approve-widening.md:161`): `cp -r x/. .claude/` and `git checkout … -- .claude/settings.json` pass the guard unseen.
- **Claim 22** (`docs/working/research-2026-12-23-auto-approve-widening.md:170`): 88 (57 + 31), not 98 (67 + 31); ten are `test/skills/*.bats` files.
- **Claim 33a** (`docs/working/research-2026-12-23-auto-approve-widening.md:286`): "no ask" holds in `auto` mode; in other modes Claude Code asks about these files itself.

### Unverifiable
- **Claim 29** (`docs/working/research-2026-12-23-auto-approve-widening.md:225`): needs the author's own session records.
- **Claim 33b** (`docs/working/research-2026-12-23-auto-approve-widening.md:286`): needs the owner's other repositories; "here" would make it supportable.

No fabricated symbol or option was found, so nothing is due for `docs/reviews/hallucination-patterns.md`. None of its logged patterns match a claim here.

## Goal-Alignment Note

- **Success criterion:** a complete fact-check report of the document, so that its owner drafts can be relied on.
- **Answered:** all nine weighted areas in the brief. The first draft (Q-475) can be relied on as written. In the second draft the numbers hold. Its option [2] risk cell needs correcting, and its option [1] cell needs the `auto`-mode qualifier. Neither changes which option the evidence favours.
- **Out of scope:** whether the recommendations are right; what the live classifier would answer; the interactive screen; subagent prompts under a `PermissionRequest` hook; the files under `docs/reviews/` on this branch.
- **Escalate:** claim 34 before the second draft is filed, since the owner would weigh option [2] on it.
- **Side effects:** nothing in the repo changed and no process of mine is left running. My `PermissionRequest` probe reused `D/rev-fc1/p/preq.sh`, which appended lines to `D/rev-fc1/p/preq.log`. Do not count firings from that log now; `preq.out` is unchanged.
