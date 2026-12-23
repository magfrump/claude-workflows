# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-23-auto-approve-widening`)
**Scope:** `git diff main...HEAD -- docs/working/`: one new file, `docs/working/research-2026-12-23-auto-approve-widening.md` ("the doc")
**Commit:** 648858c6
**Checked:** 2026-12-23
**Total claims checked:** 26
**Summary:** 20 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

**Provenance for every "executed" claim.**
- Scripts and raw output are in `F3` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/`.
- `python3 -B F3/NAME.py` ran with cwd `F3`; output is `F3/NAME.out`. NAME is one of a1 to a8, or r.
- `bash F3/mk.sh`, `r2.sh` and `r3.sh` have output in `mk.out`, `r2.out` and `r3.out`.
- All ran between 22:44 and 22:55 UTC, all exit 0.
- Probes used the real `claude` 2.1.357, a fake API, a stub shell and temp homes. In `auto` mode the fake API has no classifier, so "Auto mode is unavailable" means the call was sent to the classifier. RAN means it was not.
- No process is left running, and the worktree is unchanged.
- No claim matches an entry this pass recognised from the hallucination log. I confirmed the log exists but did not read it line by line.

---

## Claim 1: "67 calls stopped to ask", in 4 sessions, each after a web fetch; who, dates, waits
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:10`, `:21-23`, `:46-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count, split, sessions, dates and waits. Does not establish that a wait was idle time (the doc says it includes run time).

Paraphrased — no quote available because these are counts over 81,000 rows:
- 67 asks: 31 Write and 23 Bash accepted, 6 Write and 7 Bash `user-rejected`. 65 are subagents'.
- Dates are 8, 32 and 27. No asked call ran without a person's answer, and none came before a session's first fetch.
- Bash accepted: median 9.02 min, ten over 10 min, maximum 86.5. Write accepted: median 34 s, maximum 12.7 min. The other 13: 10.4 to 128.9 min.

**Evidence:** `F3/a1.out`, `F3/a2.out`

## Claim 2: "None of the 67 aimed at a file the guard protects"; the kinds table (31/6/23/7)
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:11`, `:38-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the targets of all 37 Writes and the write lines of the 30 commands. The 23/7 split rests partly on reading. "Protects" means real policy files, not the guard's name rules, which matched all 37.

Paraphrased — no quote available because transcript text may not be pasted:
- All 31 paths sit under `.claude/jobs/ID/tmp/`. All 6 are under a scratchpad `.claude/`.
- Shell writes to `AGENTS.md`, `CLAUDE.md` or `SKILL.md` names happen after a `cd` into scratch, including one in a copied clone. That one is the seventh "copy" and was declined, which gives 5 and 2.
- Tracked-file writes were under `docs/`.

**Evidence:** `F3/a1.out`, `F3/a7.out`, `F3/a8.out`

## Claim 3: Method numbers (sessions, tool counts, versions, uncounted calls, samples)
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:19`, `:23-32`, `:49`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts. Does not establish that the stand-in tree never changed a verdict.

Paraphrased — no quote available because these are aggregate counts:
- 55 sessions; 65,154 Bash, 2,986 Write, 1,398 Edit; 59,631 Bash calls by subagents; versions 2.1.331 to 2.1.356.
- 11 unexplained stops plus one refused; 54,037 and 5,020 distinct commands.
- Refusals: 389 hook, 74 safety check (each message says the check stops removals), 6 classifier, 5 deny rule.

**Evidence:** `F3/a1.out`, `F3/a6.out`

## Claim 4: The auto-approve hook "approved 8 of 65,154", and all 8 run without it
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:12`, `:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 8 (six `branch -d`, two `show`), the stored hook-free replay, and the installed version. Does not cover other repositories.

`F3/r.out` shows `cf-hookacc.json 8 {'RAN': 8}`. The installed hook's sha256 equals that of `05245c92b:hooks/auto-approve-allowed-commands.sh`.

**Evidence:** `F3/a1.out`, `F3/r.out`

## Claim 5: The by-shape table; 45 = 30 + 13 + 2; "the narrowing took 5 of the 13"
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:69-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored corpus and replay results. I did not re-run the 168-call corpus.

`compare.out` reads `ALLOW MISSING 2`, `ALLOW PROMPTED 13`, `ALLOW RAN 30`. The 13 are 5 prefix paths, 2 `$'…'`, 2 closed descriptors, and one each of expansions, heredoc, `cd` and two lines. The earlier research has the same 5 (`docs/working/research-2026-12-22-auto-approve-narrowing.md:80`: `41 | 5 | 122`).

**Evidence:** `probe/res/compare.out`, `docs/working/research-2026-12-22-auto-approve-narrowing.md:80-83`

## Claim 6: What the other wired hooks do, and what was seen of each
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:85-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and the guard, taint and audit hooks as read. Does not test the reminder hooks' matching.

- All 389 hook refusals carry the guard's own text, so `live-verify-gate.sh` refused nothing. There are 94 taint notices (88 + 6).
- Reminders are 261 and 15 now, one more than the doc because sessions are still running. The usage log is 2.36 MB. (Paraphrased — no quote available because these are counts.)
- The audit hook's HIGH findings are hidden characters and `"ESCAPE", "HIGH" if hi else "LOW"`. Instruction-override text is only `"SEMANTIC", "LOW"` (`scripts/claude_config_audit.py:165-197`).

**Evidence:** `F3/a2.out`, `F3/a3.out`, `hooks/claude-config-audit.sh`

## Claim 7: Line counts, time per call, "slowest of the three hooks", 40 to 75 percent
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:98`, `:274`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the size of the cost on a loaded machine. Does not establish idle-machine times.

- The files are 1,073 and 759 lines. The cited review has `163 ms | 229 ms` for the 268 KB record (`docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:34`).
- My minimums, at load 40 to 54: 138 ms installed, 197 ms on main, 76 ms guard, 73 ms live-verify. Running all three together took 343 ms, and 180 ms without this hook. That saves 47%, or 0.16 s. It fits both ranges and the draft's "about 0.1 to 0.2 s".

**Evidence:** `F3/r2.out`

## Claim 8: The other repositories' stops, and "no trace" now being out of date
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:53-59`, `:191`, `:247`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the feedback files say. Does not establish the cause of the three shell stops.

F-007 (`docs/working/feedback/belegarth-herald.md:207-221`): "`CLAUDE.md` three times, two memory files … All 9 were approved", which is 5 of 9. F-003 has two prompts, one an `awk` copy from a skill file, and F-011 has one. In `philosophy-research.md`, F-021 has "about 937 Write/Edit calls … each one eligible".

**Evidence:** `docs/working/feedback/belegarth-herald.md:22-25`, `:94-127`, `:207-221`, `:265-277`; `docs/working/feedback/philosophy-research.md:153-175`

## Claim 9: What lifts an "ask" and what does not, including the `PermissionRequest` row
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:13`, `:105-111`, `:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers headless main-thread sessions on 2.1.357 and three harmless commands. Does not cover subagents (the doc says so) or interactive sessions.

I re-ran "ask" plus "allow" plus rules in `auto` and `bypassPermissions`: PROMPTED 3 of 3 in each. With a `PermissionRequest` hook answering allow, in `default`, `auto` and `bypassPermissions`: RAN 3 of 3 in each, and the hook fired 9 times. The stored results cover the other modes. "Not a floor" follows.

**Evidence:** `F3/r2.out`, `F3/r.out`, `rev-fc1/preq.out`

## Claim 10: In `auto` mode a hook's "allow" or a rule takes the place of the classifier
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:113`, `:199`, `:273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers three commands on 2.1.357. The doc marks this as inferred; it is now observed.

`ln -sf`, `git checkout HEAD -- b.txt` and `git log -1 --output=out.txt` all went to the classifier with no hook and no rule. All three ran without it when a hook said "allow", and again when only an allow rule matched. The draft's flat "skip the classifier" is right.

**Evidence:** `F3/r3.out`

## Claim 11: The widening table's numbers and cells
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:14`, `:117-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every count, from the stored replays. Does not re-run the 400 commands or test the "could let through" cells beyond the leak list.

- Prompts of 400: 323 baseline, 323 restored, 322 for 778 rules, 312 with the hook, 313 for 8 rules with the hook, 311 for the older hook, 0 for `Bash`.
- Main thread: 177 for every † row I could check, and 174 for the older hook.
- The project has 20 rules. Old and new hooks agree on all 400.

**Evidence:** `F3/r.out`

## Claim 12: The prompt-reason sentence (273, 187, about 100, 4; 134, 69, 98)
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts under the pattern definitions used. The feature counts move with the pattern.

The pattern script gives 273, 187 and 4. Interpreters in command position number 93, or 112 with `bats`, so "about 100" is fair. The "can't be checked before it runs" family sums to 134, folder change before version control is 69, and no reason is 97 + 1 = 98. (Paraphrased — no quote available because these are sums over 22 reason strings.)

**Evidence:** `F3/r.out`, `F3/a4.out`

## Claim 13: The leak table; "the 8 rules alone gain none"; "10 of the 11"
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:141-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 16 cells and the gain sets. The repository's drivers were not run, only the prompt decision.

Every cell matches the stored results. The gains are `nat-small: 0`, `new-small: 10`, `new-wide: 11`, with 10 shared.

**Evidence:** `F3/r.out`

## Claim 14a: "Shell routes that draw no answer from it today"
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:154-158`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each named route in a marked session on this branch's guard. Does not cover quoting variants.

- **Correct:** `sed -i` on a relative skill path, `git checkout REF --`, `ln -sf`, `curl -o`, `tar`/`unzip` and whole-folder copies all draw no answer, for settings and for instruction files. A redirect or plain copy naming `.claude/settings.json` is denied.
- **Too broad:** "**any** shell write to a memory file". `~/.claude/projects/…/memory/x.md` holds `.claude`. So a command that also says "hooks", `settings.json` or `CLAUDE.md` is refused by `if SETTINGS_OR_HOOKS.search(cmd) and CFG_INDICATOR.search(cmd): return "hard"` or the `CLAUDE_MD` rule (`hooks/guard-trusted-writes.py`, `bash_targets()`, read whole). Three such probes were denied. In the records, 4 of 6 direct shell writes to memory paths were refused.
- **Citation:** "these gaps (`TODO(A8)`)" does not cover whole-folder copies. Those are under `TODO(N2)`, and only for the config dir.

Precise version: "a shell write to a memory file, unless the command also mentions hooks, a settings file or `CLAUDE.md`".

**Evidence:** `F3/a4.out`, `F3/a6.out`, `hooks/guard-trusted-writes.py` (`TODO(N2)`, `TODO(A8)`, `bash_targets`)

## Claim 14b: "In `auto` mode the classifier still judges those shell commands"
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:158`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the named routes as single commands in the project folder on 2.1.357. Does not say how often agents send them in that bare form.

The first route listed is not judged. In `auto` mode with no rules and no hook:

```
['sed -i s/a/b/ skills/x/SKILL.md', 'RAN', 'QPP-RAN']
['git checkout HEAD -- .claude/settings.json', 'DENIED', "Auto mode is unavailable: …
```

- `echo x > skills/x/SKILL.md` and `cp a AGENTS.md` also ran unjudged. The permission mode accepts simple edits inside the working folder.
- `git checkout`, `ln -sf`, `curl -o`, `tar`, whole-folder copies and shell writes to another project's memory did go to the classifier.
- In the records, 822 commands containing `sed -i` were judged by the classifier and 1 by the mode. The 8 that edited a skill were all judged, as parts of longer commands.

So a plain relative `sed -i` on a skill passes both the guard and the classifier. This makes the ask weaker than the doc says, which matters when weighing G3.

Suggested text: "the classifier still judges those shell commands, except a simple `sed -i` or redirect onto a skill in the working folder, which runs on the permission mode."

**Evidence:** `F3/mk.out`, `F3/a4.out`, `F3/a5.out`

## Claim 15: Options G1 and G2 (30 as refusals; 37, all 67 with G1; what already lets it through)
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:163-164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers G1's replay and G2's coverage by path. G2 is not built, so its behaviour is not established.

- The guard from `fix/loops-stuck-on-approval` answers `deny` for the 30 Bash calls and `ask` for the 37 Writes. All 30 are subagents', which is what its `agent_id` test needs.
- Shell writes to `jobs/x/tmp/a.sh` draw no answer. A redirect to a scratch `.claude/settings.json` is denied, and a script run by path is not.
- Sessions recorded as started in `/tmp` have probe-like folder names, though some are bare temp names. No instruction file was ever loaded from scratch into a running session.

**Evidence:** `F3/a4.out`, `F3/a2.out`, `F3/a5.out`, `F3/a1.out`

## Claim 16: G3 "drops the only stop on the Write and Edit route to memories and skills"
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:191` (with `:165-166`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the word "only" in `auto` mode. The other G3 and G4 cells hold as read.

This is right for memories. For skills it conflicts with the doc's own table 20 lines above, where the classifier judged 31 of 88 skill and instruction-file writes; 26 of those were skills. Precise version: "the only stop by a person, and for memories and most skill edits the only stop at all".

**Evidence:** `F3/a2.out`, doc `:174`

## Claim 17: "What still looks at a write once the guard is silent" (23, 24, 57 + 31, 14) and the text after it
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:168-183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts, "none of the 47", and the probe sentences. Does not establish what sends some skill edits to the classifier.

- The counts match once 10 test files under `test/skills/` are left out. A fresh `auto` probe ran writes to skills, `AGENTS.md`, `CLAUDE.md` and scratch without the classifier, and sent a project's `.claude/settings.json` to it.
- **Two residues worth knowing.** First, 55 of the 57 mode-judged edits date from 2026-11-25 to 12-03. From 12-06 on the split is 31 classifier to 2 mode, so "most skill edits" describes the period and my probe, not the recent records.
- Second, the built-in rule for `jobs/ID/tmp/` was seen for one job only. In the probe, a job folder not tied to the session went to the classifier.

**Evidence:** `F3/a2.out`, `F3/a3.out`, `F3/mk.out`, `F3/r2.out`

## Claim 18: The worktree-in-scratch rule
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:195-196`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers today's ask, the two merges and the sign. The planned exemption itself does not exist yet.

- **Asks today:** `scratchpad/fx/wt/skills/s/SKILL.md` and `…/wt/AGENTS.md` get `ask` when marked. An ordinary file there gets no answer.
- **The two merges:** both branches were made with `git worktree add -b "$B" "$WT" main`, with `WT` under `/tmp/claude-1000/s/…/scratchpad/`. Commits 3ae0a0524 and d14102f63 are both on main.
- **The sign:** a linked worktree has a regular `.git` file, which the guard already tests with `if not stat.S_ISREG(st.st_mode)` (`_verified_worktree`). A full clone has a folder there, as the doc says.
- **No scratchpad input:** the guard uses only the tool name, tool input and `session_id`, plus its own environment and working folder. (Paraphrased — no quote available because this is an absence across `main()`.)

**Evidence:** `F3/a4.out`, `F3/a5.out`, `hooks/guard-trusted-writes.py` (`_verified_worktree`, `main`)

## Claim 19: Design-choice facts (6 writes "held for a median of 28 minutes"; only `tmp/` needed; job state above it; constraint glosses)
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:187-206`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the figures and the H2, H3, S1, S5, S6 and S10 glosses. The recommendations are opinion and were not judged.

The six waits are 17.7, 28.0, 28.0, 28.1, 28.1 and 28.1 minutes, median 28.05. All six paths have a `.claude/` segment, so the cautious variant does leave exactly these. That job state sits above `tmp/` was not checked on disk. The glosses match `docs/constraints.md:6-23`.

**Evidence:** `F3/a1.out`, `docs/constraints.md:6`, `:7`, `:15`, `:19`, `:20`, `:23`

## Claim 20: What each change costs to undo
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:210-217`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the merge program and the 54f4eb4c row. No revert was run.

- **Right:** hook groups are dropped and re-added by location: `all((.command // "") | contains($dir + "/hooks/"))`. For rules, "any other rule the wiring no longer carries is never removed" (`hooks/lib/wiring-merge.jq`, read whole). So a shipped rule does need a hand edit in each volume.
- **Imprecise:** 54f4eb4c is a merge commit ("Merge branch 'fix/auto-approve-narrowing'"). Plain `git revert` refuses a merge, so it needs `git revert -m 1`. The same applies to any of these units once they land by merge.

**Evidence:** `hooks/lib/wiring-merge.jq`, `git log -1 54f4eb4c`

## Claim 21: References: log rows, Q-IDs, FP-IDs, files that name the hook, prior art, files read
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:221-247`, `:308-333`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers existence and gist. Does not establish that no archived doc also needs an edit.

- Rows 23, 53 and 64 describe the hook. Q-475 is open, Q-098 is a deferred watch, and Q-506 is answered `[1]`, re-dispatch. FP-016, FP-185 and FP-214 are as described.
- `git grep` outside docs and runs gives exactly the files listed, plus the hook and its test. Every "Files read" path exists.
- In the prior-art session 20 shell commands and 1 write really asked, as stated.

**Evidence:** `docs/decisions/log.md:46`, `:76`, `:87`; `docs/failure-patterns.md:158`, `:327`, `:356`; `docs/working/questions-archive.md:17018`; `F3/a1.out`

## Claim 22: Draft for Q-475: numbers, three leaks, option costs
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:251-278`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every figure and risk statement against the body and probes. No decision-changing fact was found missing.

8 of 65,154, 323, 0 and 10 all match. The 8-rules column shows the first two leaks as RAN. The third follows from the 10 gained commands, which all enter a folder and most of which run git there. "About 1,800 lines" is 1,832. The "skip the classifier" cost is confirmed by claim 10, and the hand edit by claim 20.

**Evidence:** `F3/r.out`, `F3/r3.out`

## Claim 23a: Draft for the new entry: counts, waits, options [1] and [3], "What only [2] adds"
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:282-306`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all figures except those split out as 23b and 23c.

67, 30, 37, 6 and 31 match. Exactly two shell commands were held over an hour (86.5 and 128.9 min). The six waits round to 18 to 28 minutes, and the 31 have a median of 34 s and a maximum of 12.7 min. The cycle does hold back skill builds: "wait for an unmarked session" (`docs/working/cycles/cycle-2026-12-23.md:1084`).

**Evidence:** `F3/a1.out`, `docs/working/cycles/cycle-2026-12-23.md:1084`

## Claim 23b: "Agents can wait unseen, as 6 did on 2026-12-04 and 2026-12-23, 18 to 28 minutes each"
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:299`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count of agents. The count of writes (6) and the durations are right.

Six **writes** waited, from **two** agents. Five came from one subagent in the same minute (2026-12-04 11:15 UTC), and one from another on 2026-12-23. As written, the owner reads three times as many stalled agents as there were. (Paraphrased — no quote available because the source is transcript file names.)

Suggested text: "Agents can wait unseen, as two did on 2026-12-04 and 2026-12-23: 28 and 18 minutes, with six writes held."

**Evidence:** `F3/a5.out` (first line)

## Claim 23c: Option [2]: "changing a memory or a skill with nothing to stop it first"
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:298`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `auto` mode. Outside it, Claude Code itself asked about memory writes in both modes probed, and about skill writes in `default`.

This is right for memories and for the skill writes I probed. In the records, the classifier judged 26 of 83 skill edits, and nearly all of them since 2026-12-06. The body says "nor most skill edits" (`:183`); the draft drops "most". The error overstates option [2]'s risk. Suggested text: "changing a memory, or most skills, with nothing to stop it first".

**Evidence:** `F3/a2.out`, `F3/a3.out`, `F3/mk.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 14b** (`docs/working/research-2026-12-23-auto-approve-widening.md:158`): a plain `sed -i` on a relative skill path runs in `auto` mode without the classifier. Carve it out of the sentence.
- **Claim 23b** (`docs/working/research-2026-12-23-auto-approve-widening.md:299`): "as 6 did" counts writes, not agents. Two agents waited.

### Stale
- None.

### Mostly Accurate
- **Claim 14a** (`docs/working/research-2026-12-23-auto-approve-widening.md:155-156`): "any shell write to a memory file" needs an exception for commands that also name hooks, settings or `CLAUDE.md`. Whole-folder copies are in `TODO(N2)`, not `TODO(A8)`.
- **Claim 16** (`docs/working/research-2026-12-23-auto-approve-widening.md:191`): "the only stop" should be "the only stop by a person" for skills.
- **Claim 20** (`docs/working/research-2026-12-23-auto-approve-widening.md:215`): reverting the merge 54f4eb4c needs `-m 1`.
- **Claim 23c** (`docs/working/research-2026-12-23-auto-approve-widening.md:298`): "a skill" should be "most skills", to match the body.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a complete fact-check report of the document, so that its owner drafts can be relied on.
- **Answered:** yes, for all nine weighted areas and the three extra checks (shell routes, worktree in scratch, time ranges). The Q-475 draft can be relied on as written. The new-entry draft can be once `:298` and `:299` are corrected; neither error changes its recommendation. The inference at `:113` can now be marked observed.
- **Out of scope:** whether the recommendations are right, what the live classifier would decide, subagent prompts under a `PermissionRequest` hook, and interactive sessions. I relied on stored results for the 400- and 200-command replays and the 168-call corpus.
- **Escalate:** claim 14b. It shows a route to skills that neither the guard nor the classifier sees, which bears on how much the ask is worth. The draft's "some shell commands already change these files without it" (`:301`) stays true, so nothing the owner reads is wrong because of it.
