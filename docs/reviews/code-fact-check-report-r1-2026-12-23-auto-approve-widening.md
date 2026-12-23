# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-auto-approve-widening
**Commit:** 648858c6
**Scope:** `git diff main...HEAD -- docs/working/`: one new file, `docs/working/research-2026-12-23-auto-approve-widening.md` (333 lines, read whole). Files under `docs/reviews/` on this branch were not checked or used for verdicts. One exception: I read `perf2.md` in the scratch folder while looking for the source of a timing range, and it is a critic's output.
**Checked:** 2026-12-23
**Total claims checked:** 33
**Summary:** 27 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

**Provenance for every "executed" claim.**
- My folder is `R=/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc3-VA4fZz`.
- Commands were `python3 X.py` in cwd `R`, exit 0, 2026-12-23 22:51 to 22:52 UTC, with output in `R/X.out`:
  - `a`: counts and waits
  - `b`: judges, rejections and stored probe results
  - `c`: scratch worktrees
  - `e`: prompt reasons and the wiring merge
  - `g`: guard spellings, and the 67 replayed on three guards
  - `h`: folders on disk, and what the guard's pattern matched
- The one new binary run is in `R/p`: `cf.py main-old-proj` and `cf.py hookacc`, exit 0, Claude Code 2.1.357 on the fake API, about 22:45 UTC. Results are in `R/p/res/`.
- Stored author results are in `D/probe/res/`, where D is the evidence folder. I re-tallied them; I did not re-run them, apart from `hookacc`.
- "Doc" below means the research document. Statements about counts are paraphrased — no quote available because they come from tallying 65,154 transcript rows.
- `hallucination-patterns.md` exists on the branch. I did not compare claims against it.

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

---

## Claim 5a: the kinds table: 31 (31/0), 6 (0/6), 23 (18/5), 7 (5/2)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:40-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers counts and splits; does not establish that a "declined" call was a real "no".

A pattern finds 6 of the 7 fixture commands (5 approved). The seventh is a declined `cp -r cl cl2` copy, which gives 7 (5/2) and 23 (18/5).

**Evidence:** `R/a.out`, `R/h.out`, `D/scan/v.py`

---

## Claim 5b: "Shell command that writes something and only mentions a skill or instruction file | 23"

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

---

## Claim 6: who, how long, where, and "What did not stop to ask"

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

---

## Claim 7: the other repositories' table and "5 of its 9 asks were on `CLAUDE.md` or memory files, all approved"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:53-59`, `:191`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the feedback files; does not establish the original events.

`docs/working/feedback/belegarth-herald.md` F-007 lists "`CLAUDE.md` three times, two memory files" and "All 9 were approved". F-003 and F-011 give 2 + 1 declined or interrupted shell commands. The philosophy file gives "about 937" eligible writes. A search of the behemoth file found no reported stop.

**Evidence:** `docs/working/feedback/belegarth-herald.md:94-125`, `:207-225`, `:265-277`, `docs/working/feedback/philosophy-research.md:153-175`

---

## Claim 8: "It approved 8 of 65,154 commands: six `branch -d` and two `show` … all 8 run. The installed hook is the one from before the narrowing (05245c92b)"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 8 commands with this project's rules on 2.1.357 in default mode; does not establish the classifier's view of them.

I re-ran them with no hook: 8 of 8 RAN. The installed hook's hash equals the extracted 05245c92b copy.

**Evidence:** `R/a.out`, `R/p/res/cf-hookacc.json`

---

## Claim 9: the by-shape table and "45 … 30 are native, 13 are not, and 2 … The narrowing took 5 of the 13"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:69-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored corpus comparison and the 600-command column; does not establish behaviour for shapes outside the corpus.

The 13 split as 5 under a prefix rule, 2 `$'…'`, 2 closed descriptors, 1 expansion, 1 heredoc, 1 `cd /tmp; ls` and 1 two-line. The old and new hooks agree on all 400 (323 prompt with each). `6818d351` is dated 2026-07-09.

**Evidence:** `D/probe/res/compare.out`, `D/probe/res/compare-all.out`, `R/b.out`

---

## Claim 10: the "other wired hooks" table

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:87-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers jobs and counts; does not establish that each hook works in every case.

There are 88 + 6 = 94 fetch notices. All 389 hook refusals carry the guard's text, so none came from `live-verify-gate.sh`. No audit finding is on record. The usage log is 2.36 MB. The batch reminder count is 261 now against 260 in the document, because the transcripts are still growing.

**Evidence:** `R/b.out`, `R/e.out`, `D/scan/hooks_seen.py`, `hooks/wiring.json`

---

## Claim 11: "(1,073 and 759 lines) … 0.16 s as installed, 0.23 s as on main … slowest of the three hooks … fell by 40 to 75 percent, 0.04 to 0.2 s, in timings on a loaded machine"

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

---

## Claim 12: what lifts an "ask" and what does not, the `PermissionRequest` row, and "not a floor"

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

---

## Claim 13: the widening table's numbers and cells

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:117-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 323, 323, 322, 312, 313, 311, 0, the 177 and 174 of 200, and the leak cells; does not establish the `auto` row, which was not replayed.

All default-mode totals match the stored results. The author's results hold no main-thread run for the † row "Restore what 54f4eb4c removed". I ran it, and it gives 177 of 200, as stated.

**Evidence:** `D/probe/res/cf-*.json`, `R/p/res/cf-main-old-proj.json`

---

## Claim 14: "273 hold a line that changes or sets a folder, 187 use a variable, about 100 run an interpreter, and 4 are single simple commands … 134 … 69 … 98"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts under the author's patterns; does not account for the other 22 prompts, which have assorted reasons.

134, 69 and 98 are exact, as are 273, 187 and 4. "About 100" is a judgment: the author's word search gives 174, and mine at command position gives 91.

**Evidence:** `R/e.out`, `R/b.out`, `D/probe/gain.py`

---

## Claim 15: the leak table and "they gain 10 of the 11 commands the 778 rules gain, and the 8 rules alone gain none"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:141-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every cell in default mode; does not establish what a command would do once run (stub shell), nor the classifier's view.

All 16 cells match. The 8 rules alone leave 323, with the hook 313, and the 778 rules with the hook 312. The leak list matches watch Q-098.

**Evidence:** `D/probe/res/cf-leak-*.json`, `D/probe/res/cf-nat-small.json`, `docs/working/watching.md:78`

---

## Claim 16a: "any shell write to a memory file" draws no answer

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

---

## Claim 16b: `git checkout REF -- FILE`, `ln -sf`, `curl -o`, unpacking, or copying a whole folder draw no answer; "A redirect or a plain copy that names a settings file is refused"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:156-158`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each named route onto a project's `.claude/` settings and onto `CLAUDE.md` or `AGENTS.md`, in a marked session; does not establish what the classifier then does.

Every named route gave no answer on both the installed and the branch guard. `cp` and `>` onto `.claude/settings.json` gave deny. `cp` or `>` onto `AGENTS.md` still asks.

**Evidence:** `R/g.out`

---

## Claim 16c: "The guard's own notes list these gaps (`TODO(A8)`)"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:156`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which note holds which gap; does not affect whether the gaps exist.

`TODO(A8)` lists "`ln -sf`, `curl -o`, `wget -O`, `tar -C` / `tar -x`, `unzip -d`" and "`git checkout` / `git restore`" (`hooks/guard-trusted-writes.py:570-575`). Whole-folder copies are in the other note, `TODO(N2)`: "whole-tree copies into the config dir" (`:566`), and only for the config dir, not a project. Precise: "(`TODO(A8)`; `TODO(N2)` for folder copies into the config dir)".

**Evidence:** `hooks/guard-trusted-writes.py:555-575`

---

## Claim 17: options G0 to G4: 0; 30 as refusals; 37, and 67 with G1; 67; 67 as refusals, with their risk cells

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:160-166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and the fix branch's behaviour; does not establish an implementation of G2, G3 or G4, which do not exist.

The fix branch's guard, given an `agent_id`, answers deny for all 30 shell commands and still asks for all 37 writes. All 30 came from subagents, so G1 reaches each one. The sessions recorded under scratch folders have probe-style names. That they are all this repository's own probes is inferred from those names.

**Evidence:** `R/g.out`, `R/a.out`, `fix/loops-stuck-on-approval:hooks/guard-trusted-writes.py`

---

## Claim 18: "What still looks at a write once the guard is silent" (23, 24, 88 = 57 + 31, 14) and the sentences after it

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

---

## Claim 19: "It leaves 6 of the 37: the ones that were never approved, held for a median of 28 minutes"; job state above `tmp/`; "the guard has no such input today"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:193-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 6, their median, all 31 under `jobs/ID/tmp/`, and the fields the guard reads; does not establish what Claude Code keeps in each job folder.

The median is 28.05 minutes, range 17.7 to 28.1. `main()` reads only `tool_name`, `tool_input` and `session_id` (paraphrased — no quote available because the reads are spread over `hooks/guard-trusted-writes.py:645-683`).

**Evidence:** `R/a.out`, `hooks/guard-trusted-writes.py:628-732`

---

## Claim 20: "the cycle now holds those back in any session that has fetched a page, and G2 does not change that"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:191`, `:302`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers current practice; does not establish a written rule in the skill, where it is still only a roadmap Idea.

The cycle record says "edits a skill file, held as step 6 says" (`docs/working/cycles/cycle-2026-12-23.md:182`). The roadmap adds that "the owner's `/clear` was enough" to end such a hold (`docs/roadmap.md:520`), which the draft does not mention. It makes option [2]'s added benefit smaller than the draft suggests.

**Evidence:** `docs/roadmap.md:517-520`, `docs/working/cycles/cycle-2026-12-23.md:182`

---

## Claim 21a: "this repository has merged at least two branches that were checked out in a scratchpad (3ae0a0524, d14102f63)"; the `.git` file sign

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:195`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both merges, their scratchpad checkouts, and the sign in a real test worktree; does not establish the unbuilt check.

Both are merge commits, and the transcripts show `git worktree add` into a scratchpad for each branch. A real worktree has a regular `.git` file. The guard asks there today for policy-named files. An ordinary file in a scratchpad worktree gets no opinion; under `jobs/ID/tmp/` every file asks.

**Evidence:** `R/c.out`, `R/g.out`

---

## Claim 21b: "The recorded folders are gone, so it is not confirmed that none of the 37 was in a worktree"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:195`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the 37 recorded paths on disk now; does not establish whether the 6 scratchpad fixtures sat in a worktree.

31 of the 37 are not gone. All the job-folder files still exist under `~/.claude/jobs/…/tmp/`, and no folder above any of them holds a `.git` entry, so as the folders stand none was in a worktree. Only the 6 scratchpad fixtures are gone. (Paraphrased — no quote available because the claim is about directory layout.) The error understates the evidence for G2: its "37" is confirmed for 31 and open for 6. Suggested text: "The 31 job-folder files are still there and none is in a worktree; the 6 scratchpad folders are gone, so that is not confirmed for them."

**Evidence:** `R/h.out`, `R/e.out`

---

## Claim 22: the undo table

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:208-217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the merge program's effect on hook entries and allow rules; does not establish the image release steps.

Running `wiring-merge.jq` through wire, retire and revert gave 1, 0 and 1 entries for the hook, with no hand edit. An allow rule that the wiring stopped carrying stayed in the settings.

**Evidence:** `R/e.out`, `hooks/lib/wiring-merge.jq`

---

## Claim 23: the three invariants

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:221-223`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the options as written; does not cover the document's own variant of G3 that keeps the ask for a project's settings, which would still need the marker hook.

`soft_gate` reads the marker through `taint_state(sid)` (`hooks/guard-trusted-writes.py:272`). The refusals are decided before it runs. The hook header records that its "allow" does not override a deny rule on three versions.

**Evidence:** `hooks/guard-trusted-writes.py:248-281`, `:653-730`, `hooks/auto-approve-allowed-commands.sh:53-66`

---

## Claim 24: "Its 23 shell asks and 2 writes are replay answers, some from before the session's first fetch; 20 and 1 really asked"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:227`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers session 2d0ab6ea; does not re-check the other document's further claims.

The branch document reports 23 and "two Write asks". This session has 21 real stops: 20 shell and 1 write.

**Evidence:** `R/a.out`, `fix/loops-stuck-on-approval:docs/working/research-2026-12-23-loops-stuck-on-approval.md:33`, `:189`

---

## Claim 25: references: log rows, Q-IDs, FP-IDs, and the files that name the hook

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:200`, `:232-247`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers rows 23, 53 and 64, Q-098, Q-475 and Q-506, FP-016, FP-185 and FP-214, and the five named files; does not claim a full list of mentions in `docs/` or `archive/`.

All exist and say what is claimed. Outside `docs/`, `runs/` and `archive/`, the search finds no other file that names this hook, apart from the hook, its test and a passing phrase in the guard.

**Evidence:** `docs/decisions/log.md:46`, `:76`, `:87`, `docs/working/watching.md:78`, `docs/working/questions-archive.md:17018`, `docs/failure-patterns.md:158`, `:327`, `:356`

---

## Claim 26: the Q-475 draft

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:251-278`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every number and the three leaks; does not establish that the classifier is skipped, which the body marks as inferred while the draft states it flatly.

8 of 65,154, 323, 0, 10, "about 1,800 lines" (1,832) and the undo costs all match. The third leak is right as worded. Plain `git status` runs with no rule, but `cd` to another folder followed by git prompts today.

**Evidence:** `R/a.out`, `R/b.out`, `R/e.out`, `D/probe/res/cf-leak-*.json`

---

## Claim 27a: the numbers in the write-guard draft

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:290-293`, `:299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 67, 30, two over an hour, 37, 6 at 18 to 28 minutes, 31 with half within 34 s and the longest after 13 min, and the dates; does not establish who saw which prompt.

All match. The 6 fall on 2026-12-04 (5) and 2026-12-23 (1), and the 31 on 2026-12-09.

**Evidence:** `R/a.out`

---

## Claim 27b: "[1] … The guard no longer asks in those two folders"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:297`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the draft against G2 as defined in the body; does not affect the 37 or 67 counts.

G2 is limited to "Write and Edit" (doc `:164`). A shell command that writes in those folders and names a policy file would still ask on the main thread, or be refused in a subagent after the Q-506 fix. Precise: "The guard no longer asks about Write and Edit calls in those two folders".

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:163-164`, `hooks/guard-trusted-writes.py:653-680`

---

## Claim 27c: "[2] … changing a memory or a skill with nothing to stop it first"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:298`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the risk cell in `auto` mode; does not establish what the classifier would decide.

This is right for memories (14 of 14 on a built-in rule). For skills it holds for most, not all: the classifier judged 31 of the 88 writes. The body says it correctly at `:183` ("nor most skill edits"). The draft also omits the body's advice that if this option is chosen, the ask should stay for a project's own settings and hooks (`:191`). An owner who picks [2] would get the wider version without being told of the narrower one. Precise: "a memory, or most skills, with nothing to stop it first", plus the narrower variant.

**Evidence:** `R/b.out`, `docs/working/research-2026-12-23-auto-approve-widening.md:174-175`, `:183`, `:191`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21b** (`docs/working/research-2026-12-23-auto-approve-widening.md:195`): 31 of the 37 recorded files still exist and none is in a worktree; only the 6 scratchpad folders are gone.

### Stale
- None.

### Mostly Accurate
- **Claim 5b** (`:42`): at least one of the 23 commands writes nothing; adjust the row label.
- **Claim 16a** (`:155`): "any shell write to a memory file" is too wide; text that also names `CLAUDE.md` or "hooks" is denied.
- **Claim 16c** (`:156`): folder copies are in `TODO(N2)`, for the config dir only, not in `TODO(A8)`.
- **Claim 27b** (`:297`): option [1] covers Write and Edit only; say so.
- **Claim 27c** (`:298`): "nothing to stop it" holds for memories and most skill edits, not all; the draft also leaves out the body's narrower form of this option.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a complete fact-check report of the document, so that its owner drafts can be relied on.
- **Answered:** yes. Every number in both drafts matches the data, and no finding changes either recommendation. Before the drafts go out, fix 27b and 27c in the write-guard draft. The Q-475 draft needs no correction. The one incorrect statement (21b) is in the body and understates the support for G2.
- **Out of scope:** whether the recommendations are wise, the classifier's real verdicts (they need a live model), subagent behaviour of a `PermissionRequest` hook, idle-machine timing, and the files under `docs/reviews/`.
- **Escalate:** nothing needs the owner. For the author's judgment: draft line `:302` could say that `/clear` already ends the hold on skill-editing builds (`docs/roadmap.md:520`), since that lowers what option [2] adds.
- **Side effects:** nothing in the repo changed, and no process I started is still running. My scratch files are in `R`. An early `mktemp` call may also have left an empty sibling folder.
