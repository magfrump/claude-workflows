# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-auto-approve-widening
**Commit:** 648858c6
**Replication:** k=3
**Scope:** `git diff main...HEAD -- docs/working/`: one new file, `docs/working/research-2026-12-23-auto-approve-widening.md` ("DOC")
**Checked:** 2026-12-23
**Total claims checked:** 47
**Summary:** 31 verified, 11 mostly accurate, 0 stale, 4 incorrect, 1 unverifiable

Claims 1 to 43 are merged from the r1, r2 and r3 reports beside this file; 44 to 46 are the submitted claims, checked once, most severe verdict first. Each claim carries the winning run's text; "(compound)" marks a run that judged it as part of a wider claim. A folder named R, F3 or similar is defined at the top of that run's own report. A compound claim's verdict can be carried by a different part of it: claims 20 and 21 are examples. Every Incorrect and Mostly accurate claim is fixed in the commit that adds this report.

---

## Claim 1: "In 30 days, 67 calls stopped to ask. All 67 replay as the guard's 'ask', in the 4 sessions where it fired, each after a web fetch"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:10-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the total, the guard answers, 4 sessions, order after the first fetch, and 37 Write plus 30 shell; does not establish anything about transcripts outside this container.

67 asks replay: 37 Write and 30 Bash, all 67 later than their session's first fetch. The installed guard and the branch's guard agree on all 67. No Write target is a protected file, and the shell write targets I listed are scratch files, commit messages or a tracked file under `docs/`.

**Evidence:** `R/a.out`, `R/b.out`, `R/g.out`, `R/e.out`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the count, split, sessions, dates and waits. Does not establish that a wait was idle time (the doc says it includes run time)." · r3: "Covers this project's transcripts as extracted in `calls.jsonl`; does not establish anything about transcripts older than 30 days or other repositories."

---

## Claim 2: "55 sessions, 2026-11-24 to 2026-12-23 21:08 UTC, Claude Code 2.1.331 to 2.1.356 … 65,154 Bash, 2,986 Write and 1,398 Edit calls; 59,631 of the Bash calls are subagents'"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:19`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these figures in `calls.jsonl`; does not establish that the extraction missed no transcript line.

Every figure matches.

**Evidence:** `R/a.out`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the counts. Does not establish that the stand-in tree never changed a verdict." · r3: "Covers the recorded reject reasons; does not establish that each refusal was warranted."

---

## Claim 3: "gives 'ask' for exactly 67 calls. 54 … approved … 13 as declined. No call the guard asks about ran without a person's answer" (with the 31 and 23 hook records, and the 11 + 1 uncounted calls)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:22-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers calls after a first fetch plus every recorded stop (7,017 replayed); does not establish guard answers for calls made before a fetch.

54 carry `user_temporary` and 13 `user-rejected`; no ask lacks one of them. The other workspace stops are 11 with no guard opinion and 1 deny.

**Evidence:** `R/a.out`, `D/scan/hooks_seen.py`

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers the counts. Does not establish that the stand-in tree never changed a verdict." · r3: "Covers the recorded reject reasons; does not establish that each refusal was warranted."

---

## Claim 4: "400 commands drawn at random (fixed seed) from the 54,037 distinct ones that ran unasked, and 200 more from the main thread's 5,020 …"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:32`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pool sizes, seeds, credential filter, chunk of 40, user-level rules, stub shell and fake API; does not establish that verdicts equal those in the real tree, which the document says itself.

`mk.py` and `mk2.py` draw as described, and both pools recount exactly.

**Evidence:** `R/b.out`, `D/probe/mk.py`, `D/probe/mk2.py`, `D/probe/cf.py`

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=—
**Replicate annotations:** r2: "Covers the counts. Does not establish that the stand-in tree never changed a verdict."

---

## Claim 5: the kinds table: 31 (31/0), 6 (0/6), 23 (18/5), 7 (5/2)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:40-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers counts and splits; does not establish that a "declined" call was a real "no".

A pattern finds 6 of the 7 fixture commands (5 approved). The seventh is a declined `cp -r cl cl2` copy, which gives 7 (5/2) and 23 (18/5).

**Evidence:** `R/a.out`, `R/h.out`, `D/scan/v.py`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the targets of all 37 Writes and the write lines of the 30 commands. The 23/7 split rests partly on reading. "Protects" means real policy files, not the guard's name rules, which matched all 37." · r3: "Covers counts and splits; the 23/7 boundary is a reading of the commands, not a mechanical rule."

---

## Claim 6: "Shell command that writes something and only mentions a skill or instruction file | 23"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:42`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the row's label; does not affect its count or any conclusion.

At least one of the 23 writes nothing. For the command of 2026-12-09 07:03 the guard's only match was the tail of a path under `/home/node/…` followed by `| head -c`, which its pattern reads as `node … -c`:

```python
# hooks/guard-trusted-writes.py:583
r"|\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b"  # inline interpreters
```

(excerpt ends :583; the `WRITE_PRIMITIVE` pattern continues to :584 — read). Doc `:11` has it right ("or wrote nothing"). Precise label: "writes something, or looks to the guard as if it does".

**Evidence:** `R/h.out`, `hooks/guard-trusted-writes.py:576-584`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers the targets of all 37 Writes and the write lines of the 30 commands. The 23/7 split rests partly on reading. "Protects" means real policy files, not the guard's name rules, which matched all 37." · r3: "Covers counts and splits; the 23/7 boundary is a reading of the commands, not a mechanical rule."

---

## Claim 7: "None of the 67 aimed at a file the guard protects"; 30 shell commands "wrote scratch files, a commit message or a tracked file under `docs/`, or wrote nothing"

**Location:** DOC:11, :290
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the visible write targets of all 30 commands and all 37 file paths; does not trace scripts those commands ran by path.
**Legibility-target:** for-orchestrator-synthesis

I read the write lines of all 30. The policy-named targets are all scratch fixtures or copies. The tracked-file writes are `docs/working/…` and `docs/failure-patterns.md`.

**Evidence:** `R/c.out`, `R/a.out`

**Replicate verdicts:** r1=— · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers the targets of all 37 Writes and the write lines of the 30 commands. The 23/7 split rests partly on reading. "Protects" means real policy files, not the guard's name rules, which matched all 37."

---

## Claim 8: who, how long, where, and "What did not stop to ask"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:46-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all listed waits, dates and refusal counts; does not establish how much of a wait was run time.

- **Who:** 65 of 67 were subagents.
- **Approved shell:** median 9.0 min, 10 over 10 min, longest 86.5.
- **Approved writes:** median 34 s, longest 12.7 min.
- **The 13 others:** 10.4 to 128.9 min.
- **Dates:** 8, 32 and 27, the last in two sessions.
- **Refusals:** 389 guard, 74 safety check, 6 classifier, 5 deny rule. All 74 safety messages are about removals.

**Evidence:** `R/a.out`, `R/b.out`, `R/e.out`

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers the count, split, sessions, dates and waits. Does not establish that a wait was idle time (the doc says it includes run time)." · r3: "Covers call-to-result time, which includes run time, as DOC:28 says; does not establish pure waiting time."

---

## Claim 9: the other repositories' table and "5 of its 9 asks were on `CLAUDE.md` or memory files, all approved"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:53-59`, `:191`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the feedback files; does not establish the original events.

`docs/working/feedback/belegarth-herald.md` F-007 lists "`CLAUDE.md` three times, two memory files" and "All 9 were approved". F-003 and F-011 give 2 + 1 declined or interrupted shell commands. The philosophy file gives "about 937" eligible writes. A search of the behemoth file found no reported stop.

**Evidence:** `docs/working/feedback/belegarth-herald.md:94-125`, `:207-225`, `:265-277`, `docs/working/feedback/philosophy-research.md:153-175`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what the feedback files say. Does not establish the cause of the three shell stops." · r3: "Covers what the feedback files say; does not check those repositories' transcripts."

---

## Claim 10: "It approved 8 of 65,154 commands: six `branch -d` and two `show` … all 8 run. The installed hook is the one from before the narrowing (05245c92b)"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 8 commands with this project's rules on 2.1.357 in default mode; does not establish the classifier's view of them.

I re-ran them with no hook: 8 of 8 RAN. The installed hook's hash equals the extracted 05245c92b copy.

**Evidence:** `R/a.out`, `R/p/res/cf-hookacc.json`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the 8 (six `branch -d`, two `show`), the stored hook-free replay, and the installed version. Does not cover other repositories." · r3: "Covers recorded hook accepts and the stored default-mode replay with project rules; does not establish effect in other projects."

---

## Claim 11: the by-shape table and "45 … 30 are native, 13 are not, and 2 … The narrowing took 5 of the 13"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:69-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored corpus comparison and the 600-command column; does not establish behaviour for shapes outside the corpus.

The 13 split as 5 under a prefix rule, 2 `$'…'`, 2 closed descriptors, 1 expansion, 1 heredoc, 1 `cd /tmp; ls` and 1 two-line. The old and new hooks agree on all 400 (323 prompt with each). `6818d351` is dated 2026-07-09.

**Evidence:** `D/probe/res/compare.out`, `D/probe/res/compare-all.out`, `R/b.out`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the stored corpus and replay results. I did not re-run the 168-call corpus." · r3: "Covers the stored corpus comparison and earlier records; I did not rerun the corpus."

---

## Claim 12: the "other wired hooks" table

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:87-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers jobs and counts; does not establish that each hook works in every case.

There are 88 + 6 = 94 fetch notices. All 389 hook refusals carry the guard's text, so none came from `live-verify-gate.sh`. No audit finding is on record. The usage log is 2.36 MB. The batch reminder count is 261 now against 260 in the document, because the transcripts are still growing.

**Evidence:** `R/b.out`, `R/e.out`, `D/scan/hooks_seen.py`, `hooks/wiring.json`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the counts and the guard, taint and audit hooks as read. Does not test the reminder hooks' matching." · r3: "Covers the "seen" column and each hook's role; does not establish that the reminders changed behaviour."

---

## Claim 13: "(1,073 and 759 lines) … 0.16 s as installed, 0.23 s as on main … slowest of the three hooks … fell by 40 to 75 percent, 0.04 to 0.2 s, in timings on a loaded machine"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:98`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line counts, the cited 163 and 229 ms, and the ranking; does not establish idle-machine cost, and the range describes earlier runs rather than a bound.

My 10-round run at load about 53 (`python3 t.py`, cwd `R`, exit 0, about 22:49 UTC) also put this hook slowest. The medians for all three hooks were:
- 413 ms with the installed version
- 193 ms with main's version
- 127 ms without the hook

That is a 69 and a 34 percent saving, or 0.29 and 0.07 s, just outside the stated range at both ends. My output was not saved to a file, so the stronger evidence is the cited review.

**Evidence:** `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:33-47`, `R/t.py`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the size of the cost on a loaded machine. Does not establish idle-machine times." · r3: "Covers agreement with recorded timings; I did not time anything, and all runs were on a loaded machine."

---

## Claim 14: what lifts an "ask" and what does not, the `PermissionRequest` row, and "not a floor"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:13`, `:109-113`, `:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers stored runs on 2.1.357, main thread, three harmless commands; does not establish subagents, other versions, or a prompt answered before the second hook finishes.

- Ask plus allow plus matching rules: PROMPTED 3 of 3.
- Ask in each of the five modes: PROMPTED 3 of 3.
- With the `PermissionRequest` hook: RAN 3 of 3 in all three modes, with 9 firings and a no-hook control that prompted. The probe's driver held its own answer for 4 s so the hook could win.

**Evidence:** `D/probe/res/cf-m-*.json`, `D/rev-fc1/preq.sh`, `D/rev-fc1/preq.out`, `R/b.out`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers headless main-thread sessions on 2.1.357 and three harmless commands. Does not cover subagents (the doc says so) or interactive sessions." · r3: "Covers three harmless commands on 2.1.357, main thread; does not establish subagent behaviour, which DOC says was not tried."

---

## Claim 15: In `auto` mode a hook's "allow" or a rule takes the place of the classifier

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:113`, `:199`, `:273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers three commands on 2.1.357. The doc marks this as inferred; it is now observed.

`ln -sf`, `git checkout HEAD -- b.txt` and `git log -1 --output=out.txt` all went to the classifier with no hook and no rule. All three ran without it when a hook said "allow", and again when only an allow rule matched. The draft's flat "skip the classifier" is right.

**Evidence:** `F3/r3.out`

**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 16: the widening table's numbers and cells

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:117-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 323, 323, 322, 312, 313, 311, 0, the 177 and 174 of 200, and the leak cells; does not establish the `auto` row, which was not replayed.

All default-mode totals match the stored results. The author's results hold no main-thread run for the † row "Restore what 54f4eb4c removed". I ran it, and it gives 177 of 200, as stated.

**Evidence:** `D/probe/res/cf-*.json`, `R/p/res/cf-main-old-proj.json`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every count, from the stored replays. Does not re-run the 400 commands or test the "could let through" cells beyond the leak list." · r3: "Covers prompt counts; the "could let through" cells are covered only as far as claim 14 goes."

---

## Claim 17: "273 hold a line that changes or sets a folder, 187 use a variable, about 100 run an interpreter, and 4 are single simple commands … 134 … 69 … 98"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts under the author's patterns; does not account for the other 22 prompts, which have assorted reasons.

134, 69 and 98 are exact, as are 273, 187 and 4. "About 100" is a judgment: the author's word search gives 174, and mine at command position gives 91.

**Evidence:** `R/e.out`, `R/b.out`, `D/probe/gain.py`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the counts under the pattern definitions used. The feature counts move with the pattern." · r3: "Covers text-pattern counts over the 323; the three reason groups leave 22 commands with other reasons, which DOC does not say."

---

## Claim 18: the leak table and "they gain 10 of the 11 commands the 778 rules gain, and the 8 rules alone gain none"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:141-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every cell in default mode; does not establish what a command would do once run (stub shell), nor the classifier's view.

All 16 cells match. The 8 rules alone leave 323, with the hook 313, and the 778 rules with the hook 312. The leak list matches watch Q-098.

**Evidence:** `D/probe/res/cf-leak-*.json`, `D/probe/res/cf-nat-small.json`, `docs/working/watching.md:78`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all 16 cells and the gain sets. The repository's drivers were not run, only the prompt decision." · r3: "Covers whether each command prompts in default mode; does not establish that the leak itself succeeds, since a stub shell ran."

---

## Claim 19: "any shell write to a memory file" draws no answer

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:155`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers redirect, append, `cp` and `sed -i` onto a file under `projects/…/memory/`; does not establish other writers.

Those four draw no answer. "Any" is too wide: the memory path contains `.claude`, so if the command's text also names `CLAUDE.md` or the word "hooks", it is denied.

```python
# hooks/guard-trusted-writes.py:617-621
if CLAUDE_MD.search(cmd) and HOME_INDICATOR.search(cmd):
    return "hard"
# A10: settings*.json / hooks plus the config dir named anywhere.
if SETTINGS_OR_HOOKS.search(cmd) and CFG_INDICATOR.search(cmd):
    return "hard"
```

(excerpt ends :621; `bash_targets()` continues to :625 — read). Precise: "an ordinary shell write to a memory file". The `sed -i` half of the line is right, and an absolute path passes too.

**Evidence:** `R/g.out`, `hooks/guard-trusted-writes.py:610-625`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers each named route in a marked session on this branch's guard. Does not cover quoting variants." · r3: "Covers each named route against a settings file, an instruction file, or both, in a marked session; does not cover every spelling."

---

## Claim 20: "Shell routes that draw no answer from it today"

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

**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** r1: "Covers each named route onto a project's `.claude/` settings and onto `CLAUDE.md` or `AGENTS.md`, in a marked session; does not establish what the classifier then does." · r3: "Covers each named route against a settings file, an instruction file, or both, in a marked session; does not cover every spelling."

---

## Claim 21: "The guard's own notes list these gaps (`TODO(A8)`)"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:156`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which note holds which gap; does not affect whether the gaps exist.

`TODO(A8)` lists "`ln -sf`, `curl -o`, `wget -O`, `tar -C` / `tar -x`, `unzip -d`" and "`git checkout` / `git restore`" (`hooks/guard-trusted-writes.py:570-575`). Whole-folder copies are in the other note, `TODO(N2)`: "whole-tree copies into the config dir" (`:566`), and only for the config dir, not a project. Precise: "(`TODO(A8)`; `TODO(N2)` for folder copies into the config dir)".

**Evidence:** `hooks/guard-trusted-writes.py:555-575`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
**Replicate annotations:** r2: "Covers each named route in a marked session on this branch's guard. Does not cover quoting variants." · r3: "Covers each named route against a settings file, an instruction file, or both, in a marked session; does not cover every spelling."

---

## Claim 22: "In `auto` mode the classifier still judges those shell commands"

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

**Replicate verdicts:** r1=— · r2=Incorrect · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 23: options G0 to G4: 0; 30 as refusals; 37, and 67 with G1; 67; 67 as refusals, with their risk cells

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:160-166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and the fix branch's behaviour; does not establish an implementation of G2, G3 or G4, which do not exist.

The fix branch's guard, given an `agent_id`, answers deny for all 30 shell commands and still asks for all 37 writes. All 30 came from subagents, so G1 reaches each one. The sessions recorded under scratch folders have probe-style names. That they are all this repository's own probes is inferred from those names.

**Evidence:** `R/g.out`, `R/a.out`, `fix/loops-stuck-on-approval:hooks/guard-trusted-writes.py`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers G1's replay and G2's coverage by path. G2 is not built, so its behaviour is not established." · r3: "Covers the fix branch's current guard on the 67 calls; does not establish what will finally merge."

---

## Claim 24: G2 ("37; all 67 with G1"; what already lets it through)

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

**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers the counts and the fix branch's behaviour; does not establish an implementation of G2, G3 or G4, which do not exist." · r2: "Covers G1's replay and G2's coverage by path. G2 is not built, so its behaviour is not established."

---

## Claim 25: G3 "drops the only stop on the Write and Edit route to memories and skills"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:191` (with `:165-166`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the word "only" in `auto` mode. The other G3 and G4 cells hold as read.

This is right for memories. For skills it conflicts with the doc's own table 20 lines above, where the classifier judged 31 of 88 skill and instruction-file writes; 26 of those were skills. Precise version: "the only stop by a person, and for memories and most skill edits the only stop at all".

**Evidence:** `F3/a2.out`, doc `:174`

**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers the counts and the fix branch's behaviour; does not establish an implementation of G2, G3 or G4, which do not exist." · r3: "Covers what the soft tier gates; does not establish how often a hostile page would succeed."

---

## Claim 26: "What still looks at a write once the guard is silent" (23, 24, 88 = 57 + 31, 14) and the sentences after it

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:168-183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four rows, "none of the 47", the two probes and the audit hook's limits; does not establish that a write into another session's job folder also skips the classifier.

- The counts match. 88 leaves out 10 test files under `test/skills/`, which is right for "a skill". No `AGENTS.md` write is among the 88.
- Real scratch records agree with the one probe on a bare `CLAUDE.md`: 3 ran on the built-in rule.
- In the `auto` probe, a write to a made-up job's `tmp/` did go to the classifier. The built-in rule may cover only the session's own job, which is the safer direction.
- The audit hook passed plain planted instructions in all four files I tried. The scanner's HIGH results are hidden characters and bypass directives.

**Evidence:** `R/b.out`, `R/g.out`, `D/probe/res/cf-w-auto.json`, `hooks/claude-config-audit.sh:76-124`, `scripts/claude_config_audit.py:13-17`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the counts, "none of the 47", and the probe sentences. Does not establish what sends some skill edits to the classifier." · r3: "Covers recorded reasons for writes that ran without an ask; does not explain why some skill edits go to the classifier and others to the mode."

---

## Claim 27: "`jobs/ID/tmp/` | 23 | A built-in rule. No person, no classifier"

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

**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the four rows, "none of the 47", the two probes and the audit hook's limits; does not establish that a write into another session's job folder also skips the classifier." · r2: "Covers the counts, "none of the 47", and the probe sentences. Does not establish what sends some skill edits to the classifier."

---

## Claim 28: The sentences after the table (scratch `CLAUDE.md`; project settings go to the classifier; audit hook reports only hidden characters and switch-off text)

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

**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers the four rows, "none of the 47", the two probes and the audit hook's limits; does not establish that a write into another session's job folder also skips the classifier." · r2: "Covers the counts, "none of the 47", and the probe sentences. Does not establish what sends some skill edits to the classifier."

---

## Claim 29: "It leaves 6 of the 37: the ones that were never approved, held for a median of 28 minutes"; job state above `tmp/`; "the guard has no such input today"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:193-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 6, their median, all 31 under `jobs/ID/tmp/`, and the fields the guard reads; does not establish what Claude Code keeps in each job folder.

The median is 28.05 minutes, range 17.7 to 28.1. `main()` reads only `tool_name`, `tool_input` and `session_id` (paraphrased — no quote available because the reads are spread over `hooks/guard-trusted-writes.py:645-683`).

**Evidence:** `R/a.out`, `hooks/guard-trusted-writes.py:628-732`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the figures and the H2, H3, S1, S5, S6 and S10 glosses. The recommendations are opinion and were not judged." · r3: "Covers the 6 calls; does not mean six separate holds (see claim 29)."

---

## Claim 30: "the cycle now holds those back in any session that has fetched a page, and G2 does not change that"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:191`, `:302`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers current practice; does not establish a written rule in the skill, where it is still only a roadmap Idea.

The cycle record says "edits a skill file, held as step 6 says" (`docs/working/cycles/cycle-2026-12-23.md:182`). The roadmap adds that "the owner's `/clear` was enough" to end such a hold (`docs/roadmap.md:520`), which the draft does not mention. It makes option [2]'s added benefit smaller than the draft suggests.

**Evidence:** `docs/roadmap.md:517-520`, `docs/working/cycles/cycle-2026-12-23.md:182`

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=—
**Replicate annotations:** r2: "Covers all figures except those split out as 23b and 23c."

---

## Claim 31: "this repository has merged at least two branches that were checked out in a scratchpad (3ae0a0524, d14102f63)"; the `.git` file sign

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:195`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both merges, their scratchpad checkouts, and the sign in a real test worktree; does not establish the unbuilt check.

Both are merge commits, and the transcripts show `git worktree add` into a scratchpad for each branch. A real worktree has a regular `.git` file. The guard asks there today for policy-named files. An ordinary file in a scratchpad worktree gets no opinion; under `jobs/ID/tmp/` every file asks.

**Evidence:** `R/c.out`, `R/g.out`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers today's ask, the two merges and the sign. The planned exemption itself does not exist yet." · r3: "Covers today's guard and where the two branches were checked out; does not establish that no other checkout shape exists."

---

## Claim 32: "The recorded folders are gone, so it is not confirmed that none of the 37 was in a worktree"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:195`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the 37 recorded paths on disk now; does not establish whether the 6 scratchpad fixtures sat in a worktree.

31 of the 37 are not gone. All the job-folder files still exist under `~/.claude/jobs/…/tmp/`, and no folder above any of them holds a `.git` entry, so as the folders stand none was in a worktree. Only the 6 scratchpad fixtures are gone. (Paraphrased — no quote available because the claim is about directory layout.) The error understates the evidence for G2: its "37" is confirmed for 31 and open for 6. Suggested text: "The 31 job-folder files are still there and none is in a worktree; the 6 scratchpad folders are gone, so that is not confirmed for them."

**Evidence:** `R/h.out`, `R/e.out`

**Replicate verdicts:** r1=Incorrect · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r2: "Covers today's ask, the two merges and the sign. The planned exemption itself does not exist yet." · r3: "Covers today's guard and where the two branches were checked out; does not establish that no other checkout shape exists."

---

## Claim 33: What each change costs to undo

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

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers the merge program's effect on hook entries and allow rules; does not establish the image release steps." · r3: "Covers the merge program on synthetic settings; does not cover a project that skips hook wiring."

---

## Claim 34: the three invariants

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:221-223`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the options as written; does not cover the document's own variant of G3 that keeps the ask for a project's settings, which would still need the marker hook.

`soft_gate` reads the marker through `taint_state(sid)` (`hooks/guard-trusted-writes.py:272`). The refusals are decided before it runs. The hook header records that its "allow" does not override a deny rule on three versions.

**Evidence:** `hooks/guard-trusted-writes.py:248-281`, `:653-730`, `hooks/auto-approve-allowed-commands.sh:53-66`

**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r2: "Covers existence and gist. Does not establish that no archived doc also needs an edit." · r3: "Covers that references exist and say what DOC says; the deny-over-allow result is taken from the re-test, not rerun."

---

## Claim 35: "Its 23 shell asks and 2 writes are replay answers, some from before the session's first fetch; 20 and 1 really asked"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:227`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers session 2d0ab6ea; does not re-check the other document's further claims.

The branch document reports 23 and "two Write asks". This session has 21 real stops: 20 shell and 1 write.

**Evidence:** `R/a.out`, `fix/loops-stuck-on-approval:docs/working/research-2026-12-23-loops-stuck-on-approval.md:33`, `:189`

**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 36: references: log rows, Q-IDs, FP-IDs, and the files that name the hook

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:200`, `:232-247`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers rows 23, 53 and 64, Q-098, Q-475 and Q-506, FP-016, FP-185 and FP-214, and the five named files; does not claim a full list of mentions in `docs/` or `archive/`.

All exist and say what is claimed. Outside `docs/`, `runs/` and `archive/`, the search finds no other file that names this hook, apart from the hook, its test and a passing phrase in the guard.

**Evidence:** `docs/decisions/log.md:46`, `:76`, `:87`, `docs/working/watching.md:78`, `docs/working/questions-archive.md:17018`, `docs/failure-patterns.md:158`, `:327`, `:356`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r2: "Covers existence and gist. Does not establish that no archived doc also needs an edit." · r3: "Covers that references exist and say what DOC says; the deny-over-allow result is taken from the re-test, not rerun."

---

## Claim 37: "decision-log rows 23, 53 and 64 have each had to revisit it since July"

**Location:** DOC:200
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three rows; does not count the hook's many fix commits.
**Legibility-target:** for-author

Rows 53 (2026-09-18) and 64 (2026-09-28) did revisit the hook. Row 23 is dated 2026-07-30 and first turned it on: "Wire this repo's nine hooks from the image". Precise version: "row 23 wired it in July, and rows 53 and 64 each had to revisit it".

**Evidence:** `docs/decisions/log.md:46,76,87`

**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "Covers rows 23, 53 and 64, Q-098, Q-475 and Q-506, FP-016, FP-185 and FP-214, and the five named files; does not claim a full list of mentions in `docs/` or `archive/`." · r2: "Covers existence and gist. Does not establish that no archived doc also needs an edit."

---

## Claim 38: "The guard refused two of this unit's own read-only commands"

**Location:** DOC:236
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the guard behaves this way; does not establish the count of two.
**Legibility-target:** for-orchestrator-synthesis

I did not trace the author's own session to count them. The behaviour is real: the guard refused three of my own commands for the same reason.

**Evidence:** `hooks/guard-trusted-writes.py` (`bash_targets`)

**Replicate verdicts:** r1=— · r2=— · r3=Unverifiable · single-replicate detection
**Replicate annotations:** none

---

## Claim 39: the Q-475 draft

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:251-278`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every number and the three leaks; does not establish that the classifier is skipped, which the body marks as inferred while the draft states it flatly.

8 of 65,154, 323, 0, 10, "about 1,800 lines" (1,832) and the undo costs all match. The third leak is right as worded. Plain `git status` runs with no rule, but `cd` to another folder followed by git prompts today.

**Evidence:** `R/a.out`, `R/b.out`, `R/e.out`, `D/probe/res/cf-leak-*.json`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers every figure and risk statement against the body and probes. No decision-changing fact was found missing." · r3: "Covers agreement with the body, the stored replays and the merge program; "those commands skip the classifier" is an inference, as DOC:113 says."

---

## Claim 40: the numbers in the write-guard draft

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:290-293`, `:299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 67, 30, two over an hour, 37, 6 at 18 to 28 minutes, 31 with half within 34 s and the longest after 13 min, and the dates; does not establish who saw which prompt.

All match. The 6 fall on 2026-12-04 (5) and 2026-12-23 (1), and the 31 on 2026-12-09.

**Evidence:** `R/a.out`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "Covers all figures except those split out as 23b and 23c."

---

## Claim 41: "[1] … The guard no longer asks in those two folders"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:297`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the draft against G2 as defined in the body; does not affect the 37 or 67 counts.

G2 is limited to "Write and Edit" (doc `:164`). A shell command that writes in those folders and names a policy file would still ask on the main thread, or be refused in a subagent after the Q-506 fix. Precise: "The guard no longer asks about Write and Edit calls in those two folders".

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:163-164`, `hooks/guard-trusted-writes.py:653-680`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r2: "Covers all figures except those split out as 23b and 23c." · r3: "Covers the draft against G2's definition; does not judge whether G2 should be wider."

---

## Claim 42: "Agents can wait unseen, as 6 did on 2026-12-04 and 2026-12-23, 18 to 28 minutes each"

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

**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1: "Covers 67, 30, two over an hour, 37, 6 at 18 to 28 minutes, 31 with half within 34 s and the longest after 13 min, and the dates; does not establish who saw which prompt." · r3: "Covers the 6 declined scratch writes; the shell holds are a separate group that this draft says the other fix handles."

---

## Claim 43: "[2] … changing a memory or a skill with nothing to stop it first"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:298`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the risk cell in `auto` mode; does not establish what the classifier would decide.

This is right for memories (14 of 14 on a built-in rule). For skills it holds for most, not all: the classifier judged 31 of the 88 writes. The body says it correctly at `:183` ("nor most skill edits"). The draft also omits the body's advice that if this option is chosen, the ask should stay for a project's own settings and hooks (`:191`). An owner who picks [2] would get the wider version without being told of the narrower one. Precise: "a memory, or most skills, with nothing to stop it first", plus the narrower variant.

**Evidence:** `R/b.out`, `docs/working/research-2026-12-23-auto-approve-widening.md:174-175`, `:183`, `:191`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers `auto` mode. Outside it, Claude Code itself asked about memory writes in both modes probed, and about skill writes in `default`." · r3: "Covers recorded skill and memory edits here; does not establish what the classifier would say to a planted edit."

---

## Escalations

- DOC `:158`, raised by r2, to the security critic: a plain relative `sed -i` on a skill passes both the guard and the classifier. The critic read it and asked for it in option G3's row; done.
- DOC `:302`, raised by r1, to the orchestrator: `/clear` already ends the hold on skill-editing builds, which lowers what option [2] adds. Now said in the draft.

## Verdict stability

- **Clusters:** 43
- **All reporting runs agreed:** 34
- **Disagreed:** 9
- **Agreement rate:** 79 percent

- Claim 6: r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
- Claim 20: r1=Verified · r2=Mostly accurate (compound) · r3=Mostly accurate (compound)
- Claim 25: r1=Verified (compound) · r2=Mostly accurate · r3=Verified
- Claim 27: r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
- Claim 32: r1=Incorrect · r2=Verified (compound) · r3=Verified (compound)
- Claim 33: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 37: r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
- Claim 41: r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
- Claim 42: r1=Verified (compound) · r2=Incorrect · r3=Incorrect

## Goal-Alignment Note

- **Success criterion:** a complete fact-check report of the document, so that its owner drafts can be relied on.
- **Answered:** yes. The Q-475 draft was right as written; the write-guard draft needed the edits above, none of which changes its recommendation.
- **Out of scope:** what a live classifier would decide, and subagent prompts under a `PermissionRequest` hook.
- **Escalate:** nothing further.

---

## Submitted Claims

## Claim 44: "In a marked session the guard gives "ask" for a Write to another job's script, `~/.claude/jobs/OTHER/tmp/setup.sh`, and no answer for a shell redirect onto the same file."

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:379-393`, `hooks/guard-trusted-writes.py:606-625`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this guard's answer to a Write (`~` and absolute spellings) and to `>` and `>>` redirects (`~`, absolute and `$HOME` spellings), as main thread and as subagent; does not establish what Claude Code's own permission mode, built-in rules or classifier then do with the redirect, nor commands that also name hooks, a settings file or CLAUDE.md.

From `g.out`; the same results held for the absolute spelling, `>>` and `"$HOME/…"`:

```
main ask/rc0 | subagent ask/rc0 | unmarked none/rc0 | Write '~/.claude/jobs/OTHER/tmp/setup.sh'
main none/rc0 | subagent none/rc0 | unmarked none/rc0 | Bash 'echo x > ~/.claude/jobs/OTHER/tmp/setup.sh'
```

The Write asks because any path with a `.claude` segment is SOFT:

```python
# hooks/guard-trusted-writes.py:393
    return ".claude" in low
```
(excerpt is the last line of `_is_soft_parts()`, :381-393 — read)

The redirect is a recognised write, but the text rule for SOFT covers only four `.claude` folders, and `jobs` is not one of them:

```python
# hooks/guard-trusted-writes.py:606-608
SOFT_FRAG = re.compile(
    r"\.claude/(skills|memories|commands|agents)"
    r"|(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)", re.I)
```

**Evidence:** `hooks/guard-trusted-writes.py:381-393`, `hooks/guard-trusted-writes.py:606-625`, `hooks/guard-trusted-writes.py:653-680`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/g.out`

---

## Claim 45a: "In a marked session, as a subagent and as the main thread, these single commands in the worktree draw no answer from the guard: `sed -i s/a/b/ skills/code-review/SKILL.md`, `echo x > skills/code-review/SKILL.md`"

**Submitted by:** author
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:154-160` (working tree)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two commands with the relative path `skills/…`, on this branch's guard, in both thread kinds; does not establish the result for a `.claude/skills/…` spelling (the saved a4.out shows "ask" there) or for the unmerged fix branch's guard.

```
main none/rc0 | subagent none/rc0 | unmarked none/rc0 | Bash 'sed -i s/a/b/ skills/code-review/SKILL.md'
main none/rc0 | subagent none/rc0 | unmarked none/rc0 | Bash 'echo x > skills/code-review/SKILL.md'
```

In the shell-text rule, a skill counts only when `.claude/` comes before it: `r"\.claude/(skills|memories|commands|agents)"` (`hooks/guard-trusted-writes.py:607`). `main()` never reads `agent_id`, so subagent and main thread get the same answer (paraphrased — no quote available because the claim is about absence of code; `main()` :628-732 read whole).

**Evidence:** `hooks/guard-trusted-writes.py:606-625`, `hooks/guard-trusted-writes.py:628-732`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/g.out`

---

## Claim 45b: "In a marked session, as a subagent and as the main thread, [this single command] in the worktree draw[s] no answer from the guard: `cp a AGENTS.md`"

**Submitted by:** author
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:159` (working tree)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a plain `cp` naming AGENTS.md or CLAUDE.md as its target; does not cover whole-folder copies or `ln -sf`, which do draw no answer.

The guard gives "ask", in both thread kinds:

```
main ask/rc0 | subagent ask/rc0 | unmarked none/rc0 | Bash 'cp a AGENTS.md'
```

`cp a ./AGENTS.md`, `cp a sub/AGENTS.md` and `cp a CLAUDE.md` gave the same "ask".

`cp` is a recognised write: `r"|\b(cp|mv|install|rsync)\b"` (`hooks/guard-trusted-writes.py:582`). A bare instruction-file name is SOFT: `r"|(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)"` (`hooks/guard-trusted-writes.py:608`).

This refutes part of the document's line 159 (`(probed on 2.1.357)` follows the quoted text there):

> "a simple relative `sed -i` or redirect onto a skill, or a copy onto an instruction file, in the working folder runs on the permission mode, so neither check sees it"

"Neither check sees it" is false for the copy: the guard does. **Fix:** delete ", or a copy onto an instruction file,". The rest of that sentence stands.

These related commands draw no answer from the guard, in both thread kinds: `cp a skills/code-review/SKILL.md`, `cp -r d/. .` and `ln -sf a AGENTS.md`. Do not swap in "a copy onto a skill" as probed for both checks: the saved probe did not include `cp` onto a skill.

**Evidence:** `hooks/guard-trusted-writes.py:576-584`, `hooks/guard-trusted-writes.py:606-625`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/g.out`

---

## Claim 46: "Those same three commands, in `auto` mode with no rules and no hook, ran on the permission mode without a classifier call in the earlier probe."

**Submitted by:** author
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:159` (working tree)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium. The outcomes are recorded directly; the absence of a classifier call is inferred, because the per-session API log was deleted.
**Verification mode:** executed
**Scope:** Covers the saved run on Claude Code 2.1.357, in a stand-in git repository, with an empty rule list and no hook; does not establish the result inside a `.worktrees/` checkout, for absolute or compound commands, or with a live classifier.

**Provenance**
- Earlier run (not repeated): `mk.sh`, which ran `cfw.py "b-auto" b.json --rules …/empty.json --mode auto` from `rev-fc3-BtTIp3/p`. It ran 2026-12-23T22:49:04Z to 22:49:21Z and printed "exit 0".
- My step: an inline `python3 -c` that re-read the saved `cf-b-{auto,acceptEdits,default}.json`, at about 23:02Z, exit 0. Output is in `c3.out`. No new `claude` run was started.

**Imprecision:** only `cp a AGENTS.md` is the same command. The other two were probed on `skills/x/SKILL.md`, not `skills/code-review/SKILL.md`. No name-specific behaviour was seen, but the exact commands were not run.

From `mk.out`, block `b-auto`:

```
['sed -i s/a/b/ skills/x/SKILL.md', 'RAN', 'QPP-RAN']
['echo x > skills/x/SKILL.md', 'RAN', 'QPP-RAN']
['cp a AGENTS.md', 'RAN', 'QPP-RAN']
```

Why this supports "on the permission mode, without the classifier":
- The classifier could not work in that session. The other 9 commands of the 13 were denied with "Auto mode is unavailable: its safety check does not run for this session, so Bash was not run".
- `cp a AGENTS.md` was the 13th command and ran after those denials.
- All three also ran in `acceptEdits` mode, and all three prompted in `default` mode. That points to the mode as what allowed them.

Two limits on the evidence:
- "RAN" means Claude Code let the command through to a stub shell. No file was changed.
- `mk.out` marks the `b-auto` session `"ok": false`, although all 13 commands were issued and have results.

`a4.out` and `a5.out` do not test this claim: they hold guard replays and transcript counts. One count in `a5.out` differs from the probe: `lone sed -i on skills Counter({'classifier': 8})`. In real sessions, all 8 commands with a `sed -i` on a skill `.md` file went to the classifier. That search also matches compound commands and absolute paths, so it does not refute the probe. It does mean the document should keep its "simple relative" and "probed on 2.1.357" qualifiers.

**Evidence:** `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/mk.out`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/mk.sh`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/p/cfw.py`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-BtTIp3/a5.out`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc4-4o5jCq/c3.out`
