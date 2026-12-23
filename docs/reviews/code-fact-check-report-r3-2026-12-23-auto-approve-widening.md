# Code Fact-Check Report

**Commit:** 648858c6
**Repository:** /workspace/.worktrees/wt-2026-12-23-auto-approve-widening
**Scope:** `git diff main...HEAD -- docs/working/` (one file: `docs/working/research-2026-12-23-auto-approve-widening.md`, called DOC below)
**Checked:** 2026-12-23
**Total claims checked:** 31
**Summary:** 24 verified, 5 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

**Provenance for every `executed` claim.** Outputs are in R = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-EfXZKF/`. All runs were 2026-12-23, 22:20 to 22:51 UTC, and all exited 0.

| Command | cwd set by script | Output | What it does |
|---|---|---|---|
| `python3 R/a.py D/scan` | D/scan | `R/a.out` | Recounts stops and waits |
| `python3 R/b.py D/probe` | D/probe | `R/b.out` | Recounts the stored replays |
| `python3 R/c.py D/scan` | D/scan | `R/c.out` | Lists the write lines of the 30 shell stops |
| `python3 R/d.py` | D/scan | `R/d.out` | Classifies paths; replays the branch guard, the fix-branch guard and named routes |
| `python3 R/e.py` | any | `R/e.out` | Reads hook records and worktree creation from transcripts |
| `bash R/p.sh` | R/p | `R/p.out` | New probes on the real 2.1.357, fake API |
| `bash R/r.sh R` | worktree | `R/r.out` | Reference reads; wiring-merge test |
| `bash R/au.sh` | R | `R/au.out` | Audit hook on fixtures |

No claim matches an entry I read in the hallucination pattern log. I read the first part of that log, with long lines cut.

Prose below that carries no quote is **paraphrased — no quote available because the evidence is a computed count or a probe result**, unless marked otherwise.

---

## Claim 1: "In 30 days, 67 calls stopped to ask. All 67 replay as the guard's "ask", in the 4 sessions where it fired, each after a web fetch"

**Location:** DOC:10, :19-23
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this project's transcripts as extracted in `calls.jsonl`; does not establish anything about transcripts older than 30 days or other repositories.
**Legibility-target:** for-orchestrator-synthesis

- 67 asks: 54 `user_temporary` accepts and 13 `user-rejected`, in 4 sessions, none before that session's first fetch.
- Volumes match: 55 sessions, 65,154 Bash, 2,986 Write, 1,398 Edit, 59,631 subagent Bash, versions 2.1.331 to 2.1.356.
- Hook records in the period show the same 31 Write and 23 Bash asks.

**Evidence:** `R/a.out`, `R/e.out`

---

## Claim 2: The kinds table (31 / 6 / 23 / 7, with approved and declined splits)

**Location:** DOC:38-44
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers counts and splits; the 23/7 boundary is a reading of the commands, not a mechanical rule.
**Legibility-target:** for-orchestrator-synthesis

- Writes: 31 in one job's `tmp/`, all approved; 6 in scratchpad `.claude/` fixtures, all declined.
- Shell: I count 7 fixture or copy commands (5 approved, 2 declined) and 23 others (18 approved, 5 declined). `v.py`'s pattern finds only 6 fixtures. The seventh is the 08:35 command on 12-23, which edits a skill inside a scratch copy.

**Evidence:** `R/a.out`, `R/c.out`

---

## Claim 3: "None of the 67 aimed at a file the guard protects"; 30 shell commands "wrote scratch files, a commit message or a tracked file under `docs/`, or wrote nothing"

**Location:** DOC:11, :290
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the visible write targets of all 30 commands and all 37 file paths; does not trace scripts those commands ran by path.
**Legibility-target:** for-orchestrator-synthesis

I read the write lines of all 30. The policy-named targets are all scratch fixtures or copies. The tracked-file writes are `docs/working/…` and `docs/failure-patterns.md`.

**Evidence:** `R/c.out`, `R/a.out`

---

## Claim 4: Who, how long, where (65 of 67 subagents; medians, maxima, dates)

**Location:** DOC:46-48, :291-292
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers call-to-result time, which includes run time, as DOC:28 says; does not establish pure waiting time.
**Legibility-target:** for-orchestrator-synthesis

- Shell, approved: median 9.0 min, 10 over 10 min, longest 86.5.
- Writes, approved: median 33.8 s, longest 12.7 min.
- Declined: 10.4 to 128.9 min; the 6 scratch writes 17.7 to 28.1.
- Dates 8 / 32 / 27, the last in two sessions. The 2 main-thread stops are both Writes. Exactly two shell commands exceed one hour.

**Evidence:** `R/a.out`

---

## Claim 5: What did not stop to ask (389, 74, 6, 5), and the 11 + 1 uncounted calls

**Location:** DOC:27, :49
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded reject reasons; does not establish that each refusal was warranted.
**Legibility-target:** for-orchestrator-synthesis

All 389 hook refusals carry the write guard's text. All 74 safety-check refusals carry the "stops removals" text. The rest are 5 classifier refusals plus 1 with no verdict, and 5 from deny rules. Of 12 other declined or cancelled calls, 11 replay as no answer and 1 as deny.

**Evidence:** `R/a.out`, `R/d.out`

---

## Claim 6: Other repositories' stops

**Location:** DOC:53-59, :191
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the feedback files say; does not check those repositories' transcripts.
**Legibility-target:** for-orchestrator-synthesis

- belegarth F-007: "`CLAUDE.md` three times, two memory files … All 9 were approved", so 5 of 9 is right. F-003 (2) and F-011 (1) give the 3 shell commands. "Every session ran in `auto` permission mode."
- philosophy F-021: "about 937 Write/Edit calls … each one eligible for an ask".

**Evidence:** `docs/working/feedback/belegarth-herald.md:20,94-116,207-220,265-277`, `docs/working/feedback/philosophy-research.md:153-175`

---

## Claim 7: The auto-approve hook "approved 8 of 65,154"; all 8 run without it; the installed hook is 05245c92b

**Location:** DOC:12, :65, :259
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recorded hook accepts and the stored default-mode replay with project rules; does not establish effect in other projects.
**Legibility-target:** for-orchestrator-synthesis

There are 8 `source: hook` accepts: six `branch -d`, two `show`. `cf-hookacc.json` has 8 of 8 RAN. The installed file is byte-identical to `05245c92b`.

**Evidence:** `R/a.out`, `R/b.out`, `D/probe/hookacc.json`

---

## Claim 8: The by-shape table (45 approved: 30 native, 13 not, 2 other; the narrowing took 5 of the 13)

**Location:** DOC:69-79
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stored corpus comparison and earlier records; I did not rerun the corpus.
**Legibility-target:** for-orchestrator-synthesis

- The rerun doc says "allow/RAN 30, allow/PROMPTED 13, allow/refused 2". The 13 split into the table's shapes, with 2 `$'…'`, 2 closed-descriptor and 5 path-prefix calls.
- "10 of 400, only once `cd` and `git` rules exist": all 10 gained commands start with `cd DIR && git …`.
- The narrowing doc's trusted row "41 | 5 | 122" sums to 46 old approvals, not 45. DOC's claim about 5 of the 13 is unaffected.

**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:68`, `docs/working/research-2026-12-22-auto-approve-narrowing.md:80-83`, `D/probe/res/compare-all.out`, `R/b.out`

---

## Claim 9: The other wired hooks table

**Location:** DOC:85-92
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "seen" column and each hook's role; does not establish that the reminders changed behaviour.
**Legibility-target:** for-orchestrator-synthesis

I count 94 taint notices, 15 comparison reminders and a 2,356,659-byte usage log. Batch reminders are now 261 against DOC's 260; this transcript set is still growing. No reject record carries live-verify-gate text.

**Evidence:** `D/scan/hooks_seen.py` (rerun), `R/d.out`, `hooks/wiring.json`

---

## Claim 10: Line counts and hook time ("0.16 s as installed, 0.23 s as on main", "slowest of the three", "40 to 75 percent, 0.04 to 0.2 s")

**Location:** DOC:98, :272, :274
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with recorded timings; I did not time anything, and all runs were on a loaded machine.
**Legibility-target:** for-orchestrator-synthesis

- 1,073 + 759 = 1,832 lines.
- The cited review has "163 ms | 229 ms" for the 268 KB record.
- The recorded runs give 38% to 76% and about 41 to 173 ms saved. DOC's rounded ranges fit.

**Evidence:** `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:34`, `D/perf2.md`

---

## Claim 11: What lifts an "ask" (DOC:13 and the three-row table), and that the ask is "not a floor"

**Location:** DOC:13, :107-111, :135, :293
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three harmless commands on 2.1.357, main thread; does not establish subagent behaviour, which DOC says was not tried.
**Legibility-target:** for-orchestrator-synthesis

- The stored results match all rows. The stored run with an ask, an allow and rules together does not name a mode, so I ran that combination in `default`, `auto` and `bypassPermissions`: 3 of 3 prompt in each.
- `preq.out` shows the `PermissionRequest` hook giving RAN 3 of 3 in each of three modes, with a prompting control.

**Evidence:** `R/p.out`, `R/b.out`, `D/rev-fc1/preq.out`

---

## Claim 12: The widening table's numbers (323, 323, 322, 312, 313, 311, 0; 177 for † rows, 174)

**Location:** DOC:14, :117-131, :261
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prompt counts; the "could let through" cells are covered only as far as claim 14 goes.
**Legibility-target:** for-orchestrator-synthesis

- Every stored count matches.
- The † on "Restore what 54f4eb4c removed" had no stored main-thread result. I ran it: 177 of 200 prompt, so the † holds.
- Project rules are 20 and the wide set 798, that is 20 + 778.

**Evidence:** `R/b.out`, `R/p.out`

---

## Claim 13: The prompt-reason sentence (273, 187, about 100, 4, 134, 69, 98)

**Location:** DOC:133
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers text-pattern counts over the 323; the three reason groups leave 22 commands with other reasons, which DOC does not say.
**Legibility-target:** for-orchestrator-synthesis

134, 69 and 98 are exact. My stricter interpreter patterns give 91 and 97. The 187 also counts lines that only set a variable; 176 actually use one.

**Evidence:** `R/b.out`, `R/d.out`, `D/probe/gain.py`

---

## Claim 14: The leak table, and "the 8 rules alone gain none"

**Location:** DOC:141-149, :265-268
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether each command prompts in default mode; does not establish that the leak itself succeeds, since a stub shell ran.
**Legibility-target:** for-orchestrator-synthesis

All 16 cells match. `cf-nat-small.json` has 323 prompts, a gain of 0. With the hook the 8 rules gain 10, all among the 11 that the 778 rules gain. `git status`, `diff`, `log -p` and `show` run with no rule.

**Evidence:** `R/b.out`

---

## Claim 15: "Shell routes that draw no answer from it today": "any shell write to a memory file"; the `git checkout`, `ln -sf`, `curl -o`, archive and folder-copy routes; "The guard's own notes list these gaps (`TODO(A8)`)"

**Location:** DOC:154-158
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named route against a settings file, an instruction file, or both, in a marked session; does not cover every spelling.
**Legibility-target:** for-author

Every named route draws no answer, and a redirect or plain copy naming `.claude/settings.json` is refused. Two parts are imprecise:
- **"Any" shell write to a memory file.** True for project memory (`~/.claude/projects/…/memory/`). A write to `~/.claude/memories/x.md` asks, because the pattern includes it: `r"\.claude/(skills|memories|commands|agents)"` (`hooks/guard-trusted-writes.py`, `SOFT_FRAG`).
- **The note cited.** `TODO(A8)` lists `ln -sf`, `curl -o`, `tar`, `unzip` and `git checkout`. Whole-folder copies are under `TODO(N2)`: "whole-tree copies into the config dir".

Precise version: "any shell write to a project memory file", and "`TODO(A8)` and `TODO(N2)`".

**Evidence:** `R/d.out`, `hooks/guard-trusted-writes.py` (TODO(N2), TODO(A8), `bash_targets` read whole)

---

## Claim 16: G0 and G1 ("30, as refusals"; lets nothing through; Q-506 "re-dispatch")

**Location:** DOC:162-163, :291
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fix branch's current guard on the 67 calls; does not establish what will finally merge.
**Legibility-target:** for-orchestrator-synthesis

With `agent_id` set for subagents, the fix-branch guard denies all 30 shell calls and still asks on all 37 writes. All 30 were subagents'. Q-506 is answered [1], "re-dispatch".

**Evidence:** `R/d.out`, `docs/working/questions-archive.md:17018-17035`

---

## Claim 17: G2 ("37; all 67 with G1"; what already lets it through)

**Location:** DOC:164, :194
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 37 paths and today's shell routes; G2 is not built, so its behaviour is not established.
**Legibility-target:** for-orchestrator-synthesis

- All 31 job writes are under `tmp/`; the other 6 are in the scratchpad.
- A plain shell write to either folder draws no answer today, and neither does a script run by path.
- "Only this repo's own probes start there": the 24 other project folders are all temp or scratchpad probe paths.

**Evidence:** `R/a.out`, `R/d.out`, `R/e.out`

---

## Claim 18: G3 and G4 cells

**Location:** DOC:165-166, :183, :191
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the soft tier gates; does not establish how often a hostile page would succeed.
**Legibility-target:** for-orchestrator-synthesis

Every ask goes through `soft_gate`, so dropping it clears all 67. The soft tier covers skills, memories, instruction files and a project's own `.claude/`. The roadmap confirms the skill-edit hold: "The cycle does not dispatch a skill-editing build from a session that has fetched web pages."

**Evidence:** `hooks/guard-trusted-writes.py` (`soft_gate`, `classify_path`, `main`), `docs/roadmap.md:517`

---

## Claim 19a: The table "What still looks at a write": 24 classifier; 88 = 57 mode + 31 classifier; 14 built-in; and "none of the 47" prompted

**Location:** DOC:173-177
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recorded reasons for writes that ran without an ask; does not explain why some skill edits go to the classifier and others to the mode.
**Legibility-target:** for-orchestrator-synthesis

All counts match. Using the guard's own `classify_path`, exactly 88 workspace writes are soft: 57 mode, 31 classifier. `w2.py`'s 67 includes 10 `test/skills/*.bats` files the guard does not protect, so 57 is the right number.

**Evidence:** `R/d.out`, `D/scan/w3.py` (rerun)

---

## Claim 19b: "`jobs/ID/tmp/` | 23 | A built-in rule. No person, no classifier"

**Location:** DOC:172
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 23 recorded writes, all in one job's folder; does not establish the rule for any `jobs/ID/tmp/`.
**Legibility-target:** for-author

- The 23 records do say `other`, the built-in kind.
- The author's own `auto` probe disagrees for a different job folder. The write to `jobs/ab12/tmp/a.sh` was sent to the classifier: "Auto mode is unavailable: its safety check does not run for this session, so Write was not run" (`D/probe/res/cf-w-auto.json`). I reproduced it, and setting `CLAUDE_JOB_DIR` to that folder did not change it.
- So the built-in rule depends on something about the session that is not known. DOC:177 mentions only the `default` and `acceptEdits` probes, not this one.

The conclusion that no prompt appears in `auto` mode still holds. Precise version: "A built-in rule for the one job seen here; in a probe with another job folder, the classifier."

**Evidence:** `R/d.out`, `R/p.out`, `D/probe/res/cf-w-auto.json`

---

## Claim 20: The sentences after the table (scratch `CLAUDE.md`; project settings go to the classifier; audit hook reports only hidden characters and switch-off text)

**Location:** DOC:177-183
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one probe per path and nine audit fixtures; does not cover every pattern the auditor knows.
**Legibility-target:** for-orchestrator-synthesis

- In `auto`, scratch `CLAUDE.md` RAN and the project's `.claude/settings.json` was sent to the classifier.
- The audit hook scans a project memory file, a skill and `AGENTS.md`. It exits 2 on hidden characters and on bypass text, and 0 with no output on a plain planted instruction.

**Evidence:** `R/p.out`, `R/au.out`, `hooks/claude-config-audit.sh`

---

## Claim 21: A worktree in scratch: today's ask, the two merges, the regular `.git` file sign

**Location:** DOC:195-196
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's guard and where the two branches were checked out; does not establish that no other checkout shape exists.
**Legibility-target:** for-orchestrator-synthesis

- The guard asks today for a skill inside a scratchpad worktree. An ordinary file there (`hooks/a.sh`) draws no answer.
- Transcripts show `wt-q350` and `wt-subtraction` created under a scratchpad for the branches merged as 3ae0a0524 and d14102f63.
- The guard's existing worktree check also relies on a regular `.git` file. The hook reads no scratchpad path today.

**Evidence:** `R/d.out`, `R/e.out`, `hooks/guard-trusted-writes.py` (`_verified_worktree`)

---

## Claim 22: The cautious variant "leaves 6 of the 37 … held for a median of 28 minutes"

**Location:** DOC:193
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 6 calls; does not mean six separate holds (see claim 29).
**Legibility-target:** for-orchestrator-synthesis

The median is 1,683 s, or 28.05 min. All 6 paths hold a `.claude/` folder.

**Evidence:** `R/a.out`

---

## Claim 23: "decision-log rows 23, 53 and 64 have each had to revisit it since July"

**Location:** DOC:200
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three rows; does not count the hook's many fix commits.
**Legibility-target:** for-author

Rows 53 (2026-09-18) and 64 (2026-09-28) did revisit the hook. Row 23 is dated 2026-07-30 and first turned it on: "Wire this repo's nine hooks from the image". Precise version: "row 23 wired it in July, and rows 53 and 64 each had to revisit it".

**Evidence:** `docs/decisions/log.md:46,76,87`

---

## Claim 24: Undo costs

**Location:** DOC:212-217, :273
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge program on synthetic settings; does not cover a project that skips hook wiring.
**Legibility-target:** for-orchestrator-synthesis

Dropping the hook from the wiring takes its entries from 1 to 0 on the next merge. An allow rule shipped and then withdrawn stays: `["Bash(cd:*)"]` remained.

**Evidence:** `R/r.out`, `hooks/lib/wiring-merge.jq`

---

## Claim 25: Invariants, references, prior art, and the files that name the hook

**Location:** DOC:187, :221-233, :245-247
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that references exist and say what DOC says; the deny-over-allow result is taken from the re-test, not rerun.
**Legibility-target:** for-orchestrator-synthesis

- H2, H3, S1, S5, S6, S10, Q-098, FP-016, FP-185 and FP-214 match their glosses.
- Outside `docs/`, `archive/` and `runs/`, the files naming the hook or `shfmt` are DOC's list plus the hook and its test.
- The fix branch's doc does count 23 shell and 2 write asks; 20 and 1 really asked in that session.

**Evidence:** `docs/constraints.md`, `docs/failure-patterns.md:158,327,356`, `docs/working/watching.md:78-92`, `R/r.out`, `R/a.out`

---

## Claim 26: "The guard refused two of this unit's own read-only commands"

**Location:** DOC:236
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the guard behaves this way; does not establish the count of two.
**Legibility-target:** for-orchestrator-synthesis

I did not trace the author's own session to count them. The behaviour is real: the guard refused three of my own commands for the same reason.

**Evidence:** `hooks/guard-trusted-writes.py` (`bash_targets`)

---

## Claim 27: Draft for Q-475: every number and risk statement

**Location:** DOC:251-278
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the body, the stored replays and the merge program; "those commands skip the classifier" is an inference, as DOC:113 says.
**Legibility-target:** for-orchestrator-synthesis

8 of 65,154, 323 of 400, 0 and 10, "about 1,800" and "about 1,000" lines, and 0.1 to 0.2 s all match. The three leaks prompt with no rules and run with the 8 rules and the hook. The third, `cd` into a folder then git, is supported by the 10 gained commands. Nothing that would change the decision is missing.

**Evidence:** `R/b.out`, `R/r.out`, `R/a.out`

---

## Claim 28: Draft two, option [1]: "The guard no longer asks in those two folders"

**Location:** DOC:297
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the draft against G2's definition; does not judge whether G2 should be wider.
**Legibility-target:** for-author

G2 is defined for the file tools only: "Write and Edit get no ask for a file under the session scratchpad …" (DOC:164). A main-thread shell command such as `echo x > SCRATCH/fx/CLAUDE.md` asks today, and would still ask under G1 and G2. From a subagent it would be refused. None of the 67 was such a main-thread command, so the effect is small.

Precise version: "The guard no longer asks about the Write and Edit tools in those two folders".

**Evidence:** `R/d.out`, DOC:164

---

## Claim 29: Draft two, option [3]: "Agents can wait unseen, as 6 did on 2026-12-04 and 2026-12-23, 18 to 28 minutes each"

**Location:** DOC:299
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 6 declined scratch writes; the shell holds are a separate group that this draft says the other fix handles.
**Legibility-target:** for-author

Six *writes* were held, by *two* agents. On 2026-12-04, one agent (`…adfde24646306b28a`) sent 5 writes within 6 seconds, between 11:15:30 and 11:15:36, and all 5 ended together at 11:43:36. On 2026-12-23, one agent (`…a56839cbf9ae6d7a7`) had 1 write held for 17.7 minutes.

That is two holds, about 46 minutes in all. The owner would read it as six agents and about 2.6 hours. It overstates the cost of [3], the option the draft argues against.

Precise version: "Agents can wait unseen, as two did: one for 28 minutes on 2026-12-04 (5 writes at once) and one for 18 minutes on 2026-12-23." DOC:292 ("6, none approved, each held 18 to 28 minutes") counts files and is correct.

**Evidence:** `R/d.out` ("rejected writes by agent"), `R/a.out`

---

## Claim 30: Draft two, option [2]: "changing a memory or a skill with nothing to stop it first"

**Location:** DOC:298
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recorded skill and memory edits here; does not establish what the classifier would say to a planted edit.
**Legibility-target:** for-author

True for memories: all 14 ran on a built-in rule. For skills and instruction files, 31 of 88 edits went to the `auto` mode classifier. The body says this correctly: "nor most skill edits" (DOC:183).

Precise version: "changing a memory, or in most cases a skill, with nothing to stop it first".

**Evidence:** `R/d.out`, DOC:174, :183

---

## Claims Requiring Attention

### Incorrect
- **Claim 29** (`DOC:299`): "as 6 did" counts writes as agents. Two agents were held, once each (28 and 18 minutes).

### Stale
- None.

### Mostly Accurate
- **Claim 15** (`DOC:155-156`): say "project memory file", since `~/.claude/memories/` asks. Folder copies are under `TODO(N2)`, not `TODO(A8)`.
- **Claim 19b** (`DOC:172`): the built-in rule was seen for one job folder only. The author's own `auto` probe sent another job folder's write to the classifier; say so.
- **Claim 23** (`DOC:200`): row 23 first wired the hook; only rows 53 and 64 revisited it.
- **Claim 28** (`DOC:297`): option [1] covers Write and Edit only. Shell commands naming a policy file still ask or are refused there.
- **Claim 30** (`DOC:298`): "nothing to stop it" is not true for the 31 of 88 skill and instruction edits the classifier judged.

### Unverifiable
- **Claim 26** (`DOC:236`): needs a count from the author's own session.

## Goal-Alignment Note

- **Success criterion:** a complete fact-check report of the document, so that its owner drafts can be relied on.
- **Answered:** yes. All nine weighted areas and the three extra checks are covered. The Q-475 draft can be relied on as written. The write-guard draft needs three edits in its options table (claims 28, 29, 30). None reverses the recommendation, but claim 29 overstates the cost of leaving things alone.
- **Out of scope:** the files under `docs/reviews/`; whether the recommendations are right; what a live classifier would decide; new hook timings.
- **Escalate:** nothing needs the owner. The author can make all six text fixes.
- **Side effects:** no repo file changed, and none of my processes is left running. My scripts and outputs are in R.
