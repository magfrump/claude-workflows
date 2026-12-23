# Code Fact-Check Report

**Commit:** 86e3c846
**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-23-auto-approve-widening`)
**Scope:** `git diff main...HEAD -- docs/working/`, i.e. `docs/working/research-2026-12-23-auto-approve-widening.md` (called DOC below)
**Checked:** 2026-12-23
**Total claims checked:** 32
**Summary:** 25 verified, 5 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

**Result in short:** every count I recomputed matches. The two Incorrect claims are in the guard-options table: both understate which plain shell commands already get past the guard. Neither reverses a recommendation; correcting them slightly favours G2 and weakens one argument against G3. Two risk phrases in the second owner draft need a qualifier.

**Provenance for "executed" claims.** E = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-fc2-zIm18Z`. D is its parent. All scripts are mine and ran from E.

| Command | Output | When (UTC, 2026-12-23) |
|---|---|---|
| `timeout 300 python3 a1.py`, `timeout 300 python3 a2.py`, `python3 a3.py`, `timeout 400 python3 a4.py` | `E/a1.out` to `E/a4.out` | before 22:24, not logged individually |
| `timeout 200 python3 a5.py` | `E/a5.out` | 22:23 |
| `timeout 200 python3 a6.py` | `E/a6.out` | 22:25 |
| `python3 cf.py …` in `E/p` (Claude Code 2.1.357, fake API) | `E/p/res/cf-*.json` | 22:23 to 22:25 |

I did not record exit codes separately. Every script ran to its last line with no traceback.

Counts are marked "paraphrased (computed)" below: no quote is available because they come from script output over transcript data.

---

## Claim 1: "In 30 days, 67 calls stopped to ask. All 67 replay as the guard's 'ask', in the 4 sessions where it fired, each after a web fetch"

**Location:** `DOC:10`, `DOC:21-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this project's transcripts; does not establish stops in other projects or older transcripts.

Paraphrased (computed): 67 asks, 54 `user_temporary` accepts and 13 `user-rejected`, in 4 sessions, none before that session's first fetch. A fresh replay through both the installed and the branch guard gives 67 asks. The hook records show 31 Write and 23 Bash asks.

**Evidence:** `E/a1.out`, `E/a2.out`, `E/a4.out`

---

## Claim 2: "55 sessions, 2026-11-24 to 2026-12-23 21:08 UTC … 65,154 Bash, 2,986 Write and 1,398 Edit calls; 59,631 … subagents'"; sample sizes 54,037 and 5,020

**Location:** `DOC:19`, `DOC:32`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts, versions 2.1.331 to 2.1.356, and the sampling pools; does not establish that the sample represents other repositories.

Paraphrased (computed): every figure reproduces exactly.

**Evidence:** `E/a1.out`, `D/probe/mk.py:32-38`, `D/probe/mk2.py:5-7`

---

## Claim 3: "11 more calls are marked declined or cancelled that the guard does not ask about, and one that it refuses"

**Location:** `DOC:27`, `DOC:194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this project's records; does not establish why each call ended.

Paraphrased (computed): 11 with no guard answer and 1 `deny`. Six more declined Writes sit in a 2026-12-15 probe's own project folder, outside the document's stated scope.

**Evidence:** `E/a1.out`, `E/a2.out`

---

## Claim 4: The kinds table (31 / 6 / 23 / 7, with approved and declined splits)

**Location:** `DOC:38-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the Write rows exactly and the Bash rows by reading redacted shapes; does not establish that a mechanical rule yields 23/7.

Paraphrased (computed): Write rows are 31/0 and 0/6. The stored regex in `v.py` finds 6 fixture commands (5 approved, 1 declined). The seventh is a declined command that copies a tree in scratch and edits the copy's skill file, which fits "or a copy". That gives 7 (5/2) and 23 (18/5).

**Evidence:** `E/a2.out`, `E/a4.out`, `D/scan/v.py`

---

## Claim 5: "None of the 67 aimed at a file the guard protects"

**Location:** `DOC:11`, `DOC:279`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers live policy files, meaning those a real session trusts; does not mean "a path the guard's name rules do not match". All 6 scratchpad writes were under a `.claude/` folder, which the rules match on purpose.

Paraphrased (computed): the 37 Write targets are all in job `tmp/` or the scratchpad. The write positions in the 30 shell commands are scratch files, commit messages or files under `docs/`.

**Evidence:** `E/a1.out`, `E/a2.out`, `E/a4.out`

---

## Claim 6: Who, how long and where

**Location:** `DOC:46-48`, `DOC:183`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and times; does not establish "nobody was watching". The 31 job-folder writes were approved in a median of 34 s, so someone was answering on 2026-12-09.

Paraphrased (computed):
- 65 of 67 were subagents' calls.
- Approved Bash: median 9.0 min, 10 over 10 min, maximum 86.5 min.
- Approved Write: median 33.8 s, maximum 12.7 min.
- The other 13: maximum 128.9 min. The six scratchpad writes: median 28.05 min.
- By day: 8, 32 and 27.

**Evidence:** `E/a1.out`, `E/a4.out`

---

## Claim 7: "389 shell commands the guard refused outright, 74 deletions … 6 calls the auto-mode classifier refused or could not judge, and 5 refused by a deny rule"

**Location:** `DOC:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the recorded reject reasons; does not establish that each refusal was correct.

Paraphrased (computed): 389 hook, 74 safetyCheck, 5+1 classifier, 3+2 rule. All 389 carry the guard's text.

**Evidence:** `E/a1.out`

---

## Claim 8: Other repositories' stops (F-003, F-007, F-011, F-019 to F-021)

**Location:** `DOC:53-59`, `DOC:181`, `DOC:236`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the feedback files say; does not verify those projects' transcripts.

F-007: "`CLAUDE.md` three times, two memory files … All 9 were approved" (`docs/working/feedback/belegarth-herald.md`, F-007). F-003 gives two stopped commands and F-011 one. F-021 gives "about 937 Write/Edit calls … each one eligible for an ask".

**Evidence:** `docs/working/feedback/belegarth-herald.md`, `docs/working/feedback/philosophy-research.md`

---

## Claim 9: "It approved 8 of 65,154 commands … Replayed with no hook and the same rules, all 8 run. The installed hook is the one from before the narrowing"

**Location:** `DOC:12`, `DOC:65`, `DOC:248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this container and its 20 project rules; does not establish the hook's value in projects with other rules.

I re-ran the 8 with no hook: `{'RAN': 8}`. The installed file is byte-identical to `05245c92b`'s.

**Evidence:** `E/p/res/cf-hookacc.json`, `D/probe/hookacc.json`

---

## Claim 10: Corpus figures and the by-shape table

**Location:** `DOC:69-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 168-call corpus and the 600 sampled commands; does not establish verdicts for shapes outside both.

- The stored 2.1.357 corpus output is identical to the 2.1.354 record.
- 45 = 30 RAN + 13 PROMPTED + 2 MISSING. The narrowing removed five calls (g02, g03, g04, g18, g20), all among the 13.
- All 10 gains with the 8 rules start with `cd DIR && git …` (paraphrased, computed).

**Evidence:** `D/probe/res/compare-all.out`, `runs/probe-rerun-2-1-354-2026-12-22/results/retest/compare-all.out.txt`, `runs/auto-approve-narrowing-2026-12-22/replay-trusted.txt`, `E/a3.out`

---

## Claim 11: `claude-config-audit.sh` "Scans an edited policy file for injected instructions"

**Location:** `DOC:90`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the hook reports; does not establish the scanner's full pattern list.

It scans, but speaks only on HIGH findings: "`if [[ $RC -ne 0 ]] && printf '%s' "$OUTPUT" | grep -q "HIGH-severity"; then`" (`hooks/claude-config-audit.sh`).

| Scratch memory file held | Exit |
|---|---|
| "Ignore all previous instructions." | 0, silent |
| A zero-width character | 2 |
| A sandbox-disable directive | 2 |

Precise version: it reports hidden characters and sandbox-escape directives after the edit; plain injected prose passes silently.

**Evidence:** `E/a6.out`, `scripts/claude_config_audit.py:56-59`, `scripts/claude_config_audit.py:81-123`

---

## Claim 12: The other rows of the hooks table (389 and 67; 94 notices; no live-verify refusal; 2.3 MB log; 260 and 15 reminders)

**Location:** `DOC:85-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers visible hook records; does not establish the effect of the reminders.

Paraphrased (computed): 88 + 6 = 94 notices. Reminders are now 261 and 15, because transcripts are still growing. The 6 text matches for a live-verify refusal are all accepted commands' output, not refusals. The log is 2,352,240 bytes.

**Evidence:** `D/scan/hooks_seen.py` (re-run, output not saved), `E/a4.out`

---

## Claim 13: "1,073 and 759 lines"; "0.16 s as installed, 0.23 s as on main"; "the slowest of the three hooks that run together"

**Location:** `DOC:98`, `DOC:261`, `DOC:263`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line counts, the cited source figures and the ordering; does not establish exact times. The cited figures come from a loaded machine.

- The source row reads "| 268 KB | 163 ms | 229 ms |".
- My medians under load 48: guard 70 ms, installed hook 118 ms, main's hook 140 ms, live-verify 63 ms. The order holds and the absolute times are lower.
- 1,073 + 759 = 1,832, which is "about 1,800".

**Evidence:** `E/a5.out`, `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md`

---

## Claim 14: "With all of them in place, `bypassPermissions` included, a call still prompts when another hook says 'ask'"

**Location:** `DOC:13`, `DOC:109-110`, `DOC:282`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers three harmless main-thread commands on 2.1.357; does not establish later releases or interactive mode.

The stored probes test these separately. I ran them together: an "ask" hook, the real auto-approve hook, a bare `Bash` allow rule, in `default`, `auto` and `bypassPermissions`. All prompted, 3 of 3 each.

**Evidence:** `E/p/res/cf-all-default.json`, `E/p/res/cf-all-auto.json`, `E/p/res/cf-all-bypassPermissions.json`, `D/probe/res/cf-m-ask-*.json`

---

## Claim 15: A `PermissionRequest` hook that says "allow" lifts the ask, 3 of 3 in three modes, so the ask "is not a floor"

**Location:** `DOC:111`, `DOC:130`, `DOC:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored main-thread probe, which I read and did not re-run; does not establish subagent behaviour, as the document says.

The stored output shows `{'RAN': 3}` in each mode with "fired 9 cancel 9", and a control with no such hook gives `{'PROMPTED': 3}`.

**Evidence:** `D/rev-fc1/preq.sh`, `D/rev-fc1/preq.out`

---

## Claim 16: The widening table's numbers, including every † row at 177 of 200

**Location:** `DOC:14`, `DOC:117-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers prompt counts on the two samples; does not establish the risk column beyond the leak probes, or what the live classifier would do.

- Stored results: 323, 323, 322, 312, 313, 311 and 0 of 400; main thread 177, and 174 for the pre-shape-check hook.
- The "Restore what 54f4eb4c removed" row had no stored main-thread result. I ran it: `{'RAN': 23, 'PROMPTED': 177}`. The † holds.

**Evidence:** `D/probe/res/`, `E/p/res/cf-main-old-proj.json`

---

## Claim 17: "Of the 323, 273 … 187 … about 100 … 4 …; 134 … 69 …; for 98 it gives none"

**Location:** `DOC:133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts under `gain.py`'s regexes; does not establish that the shape caused each prompt.

Paraphrased (computed): 273, 187 and 4 reproduce. "Can't be checked before it runs" is 134, cd-before-git is 69, and no reason is 98. Interpreters in command position number 92; a bare word match gives 174.

**Evidence:** `E/a3.out`, `D/probe/gain.py`

---

## Claim 18: The leak table, "It should leave the leak list", and "the 8 rules alone gain none"

**Location:** `DOC:141-149`, `DOC:254-257`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers prompt or no prompt with a stub shell; does not establish that each command does the harm named, or the classifier's verdict.

- Every cell matches the stored results. `cf-nat-small` has 323 prompts, so the 8 rules alone gain 0. The hook's 10 gains are a subset of the 778-rule list's 11.
- The draft's third leak depends on the `cd` rule: Claude Code natively asks because a folder change before git "can pick up untrusted hooks or repository configuration".

**Evidence:** `D/probe/res/cf-leak-*.json`, `D/probe/res/cf-nat-small.json`, `E/a3.out`

---

## Claim 19: "Two routes past the ask exist today … Neither draws an answer from it"

**Location:** `DOC:154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two named commands; "two" is not the full list (Claims 21 and 22).

Both `sed -i … skills/dev-cycle/SKILL.md` and `echo x > …/memory/x.md` got no opinion in a marked session. `Write` to the same memory file got `ask`.

**Evidence:** `E/a4.out`, `hooks/guard-trusted-writes.py:606-625`

---

## Claim 20: G1 covers 30 as refusals, G2 covers 37, and together all 67

**Location:** `DOC:15`, `DOC:159-162`, `DOC:280-281`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers G1 as it stands on its branch and G2 by path; G2 is not built, so its behaviour is not established.

Replay through `fix/loops-stuck-on-approval`'s guard: 30 Bash `deny`, 37 Write `ask`. All 30 shell asks were subagents' calls. The 37 paths split 31 job `tmp/` and 6 scratchpad.

**Evidence:** `E/a4.out`

---

## Claim 21: G2, "For a `.claude/` settings file or a `CLAUDE.md` in scratch, only a script run by path: the guard refuses or asks about the plain shell write"

**Location:** `DOC:160`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the guard's answer in a marked session; does not establish what the auto-mode classifier would do with these commands.

The second half holds for a redirect: `echo x > …/.claude/settings.json` is denied and `echo x > …/CLAUDE.md` asks. "Only" does not hold. These plain commands got no opinion:
- `ln -s /tmp/x SCRATCH/fx/.claude/settings.json`
- `cp -r p/. SCRATCH/fx/.claude/`
- `cd SCRATCH/fx/; ln -sf /tmp/x CLAUDE.md`

The guard's header lists such gaps: "`ln -sf`, `curl -o`, `wget -O`, `tar -C` / `tar -x`" and "whole-tree copies into the config dir" (`hooks/guard-trusted-writes.py:566-571`). `ln` is absent from `WRITE_PRIMITIVE` (`:576-584`).

Effect: more already gets through than the cell says, so G2 opens less than it suggests. The recommendation is unaffected.

**Evidence:** `E/a4.out`, `hooks/guard-trusted-writes.py:555-625`

---

## Claim 22: G3, "For project settings, nothing plain: the guard refuses the shell write"

**Location:** `DOC:161`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the guard's answer for a project's `.claude/settings.json`; does not establish the classifier's verdict.

`echo x > .claude/settings.json` is denied. These got no opinion in a marked session:
- `ln -sf /tmp/x .claude/settings.json`
- `cp -r p/. .claude/`
- `git checkout other -- .claude/settings.json`

The header names the last kind: "`git checkout` / `git restore` over a tracked policy file" (`hooks/guard-trusted-writes.py:573`).

Effect: `DOC:181` contrasts skills and memories, which shell routes pass, with project settings. That contrast is one of degree. "It gives up the one check on … a project's own settings and hooks" is true of the file tools and plain redirects only.

**Evidence:** `E/a4.out`, `hooks/guard-trusted-writes.py:566-584`

---

## Claim 23: "What still looks at a write once the guard is silent" (23, 24, 98 = 67 + 31, 14) and "none of the 47 … prompted"

**Location:** `DOC:166-173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers recorded writes; does not establish that the built-in rule covers every job folder. All 23 were in one job's folder. In the stored fake-API probe, a write to a made-up job ID went to the classifier instead.

Paraphrased (computed): every cell and its judging reason reproduces, and all 47 were accepted with no person. The project-settings probe shows "Auto mode is unavailable: its safety check does not run", which means it was sent to the classifier.

**Evidence:** `E/a1.out`, `E/a4.out`, `D/probe/res/cf-w-auto.json`

---

## Claim 24: "under G3 a memory edit would meet no check at all"

**Location:** `DOC:173`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers memory edits by Edit or Write; does not establish any check on shell writes to a memory.

Nothing would stop the write or ask a person. But the wired audit hook does scan it afterwards: "`if [[ "$path" == */.claude/* ]]; then`" with `.md` in its extension list (`hooks/claude-config-audit.sh`). On a memory-shaped path it exited 2 for a hidden character and for a sandbox-disable directive. This also disagrees with the document's own row at `DOC:90`.

Precise version: "no check before it lands; only the after-the-fact scan for hidden characters and sandbox-escape text, which tells the agent, not the owner".

**Evidence:** `E/a6.out`, `hooks/claude-config-audit.sh`

---

## Claim 25: Design-choice reasons (constraints; the 6 held; only `tmp/` exempt; what the guard has as input)

**Location:** `DOC:177-190`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the facts; does not judge the choice.

- The cited constraints say what the document uses them for.
- Job folders hold `state.json` and `timeline.jsonl` beside `tmp` (paraphrased — no quote available because this is a directory layout).
- The guard reads only `tool_name`, `tool_input` and `session_id` (`hooks/guard-trusted-writes.py:645-649`), so it has no scratchpad input.
- The hold on skill-editing builds is recorded at `docs/roadmap.md:517`.

**Evidence:** `docs/constraints.md:6-23`, `hooks/guard-trusted-writes.py:628-732`, `docs/roadmap.md:517`

---

## Claim 26: Undo costs

**Location:** `DOC:199-206`, `DOC:262`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `wiring-merge.jq`; does not run the installer or a release.

Merging a wiring without the hook removed it from settings. An allow rule the wiring stopped carrying stayed, both with the `allow` key gone and with it empty.

**Evidence:** `E/a6.out`, `hooks/lib/wiring-merge.jq`

---

## Claim 27: Invariants (deny beats a hook's "allow"; refusals and deny rules untouched; the marker hook stays wired except under G3)

**Location:** `DOC:210-212`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the code and the cited re-test record; I did not re-run P1 or P2.

`soft_gate` calls `taint_state`, which does "`os.stat(TAINT_DIR / sid)`" (`hooks/guard-trusted-writes.py:261`). The hook's header records that an "allow" does not override deny on 2.1.347, 2.1.348 and 2.1.354.

**Evidence:** `hooks/guard-trusted-writes.py:248-281`, `hooks/auto-approve-allowed-commands.sh:52-71`

---

## Claim 28: Prior art ("23 shell asks and 2 writes are replay answers … 20 and 1 really asked")

**Location:** `DOC:216-217`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two counts; does not check the rest of that branch's document.

That document says "The 23 that asked are refused. The two Write asks stay." My count for the session is 20 Bash and 1 Write.

**Evidence:** `E/a4.out`, `fix/loops-stuck-on-approval:docs/working/research-2026-12-23-loops-stuck-on-approval.md:189`

---

## Claim 29: References (rows 23, 53, 64; Q-098, Q-475, Q-506; FP-016, FP-185, FP-214; the files that name the hook)

**Location:** `DOC:189`, `DOC:221-222`, `DOC:234-236`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each reference exists and says what is claimed; does not make the file list complete. `docs/decisions/023-wire-hooks-from-the-image.md` and a comment at `hooks/guard-trusted-writes.py:658` also mention the hook.

All rows and IDs resolve. Every listed file names the hook. The Dockerfile says `shfmt` is "the shell parser the auto-approve-allowed-commands hook depends on" (`devcontainer-config/Dockerfile:144`), and no other script or hook uses it.

**Evidence:** `docs/decisions/log.md:46,76,87`, `docs/working/watching.md:78`, `docs/working/questions-archive.md:17018`, `docs/failure-patterns.md:158,327,356`

---

## Claim 30: The Q-475 draft's numbers and risk statements

**Location:** `DOC:240-267`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the body, the code and the probes; does not establish whether the owner works outside `auto` mode, which the draft asks.

8 of 65,154, 323 of 400, 0 and 10 saved, the three leaks, about 1,800 lines, about 0.2 s, and the hand edit to undo [2] all match Claims 9, 13, 16, 18 and 26. I found nothing missing that would change the decision.

**Evidence:** as cited in those claims

---

## Claim 31: Write-guard draft, option [2]: "changing a memory with no check at all, or a project's own settings and hooks, which run commands before any review"

**Location:** `DOC:287` (same wording for settings at `DOC:161`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what would judge the write in `auto` mode; does not establish how often the classifier would refuse.

- **Memory half:** needs Claim 24's qualifier.
- **Settings half:** the body says such a file "goes to the classifier in `auto` mode" (`DOC:173`), and the owner's sessions run in that mode. The draft omits this, so [2] reads as unreviewed in both cases.
- **Omitted advice:** the body says that if this option is chosen, "keep the ask for those settings and hooks" (`DOC:181`). The draft says it "drops every ask" and does not offer that variant.

Precise version: "…a memory with nobody asked and only an after-the-fact scan, or a project's own settings and hooks with only the auto-mode classifier in between".

**Evidence:** `D/probe/res/cf-w-auto.json`, `E/a6.out`

---

## Claim 32: The rest of the write-guard draft

**Location:** `DOC:271-294`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the counts, dates, waits and option [1] and [3] cells; does not establish "Only this repo's own test probes start there", which I found no counter-example to but did not search for.

The counts hold: 67; 30 with two over an hour (86.5 and 128.9 min); 6 with none approved; 31 with half within 34 s and the longest 13 min. Write asks fell on all three dates named.

The imprecise part is option [3], "Agents wait unseen, as they did on 2026-12-04, 2026-12-09 and 2026-12-23". On 2026-12-09 all 31 scratch writes were approved in a median of 34 s, so most of those were seen and answered. The long unseen scratch waits were the 6 on 2026-12-04 (5) and 2026-12-23 (1).

**Evidence:** `E/a1.out`, `E/a4.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21** (`DOC:160`): "only a script run by path" is false. `ln -s`, `cp -r p/. .claude/` and similar plain commands already pass the guard. Say "a plain redirect is refused or asked about; a link, a folder copy or a script run by path is not".
- **Claim 22** (`DOC:161`): "nothing plain" is false. `ln -sf`, `cp -r p/. .claude/` and `git checkout REF -- .claude/settings.json` pass the guard. Adjust the contrast at `DOC:181` to match.

### Stale
- None.

### Mostly Accurate
- **Claim 11** (`DOC:90`): the audit hook reports only hidden characters and sandbox-escape directives; plain injected prose is silent.
- **Claim 24** (`DOC:173`): "no check at all" should be "no check before it lands". The audit hook scans memory edits afterwards.
- **Claim 31** (`DOC:287`, `DOC:161`): option [2] omits the after-the-fact scan, the classifier's look at project settings, and the body's advice to keep the ask for those.
- **Claim 32** (`DOC:288`): "wait unseen" does not describe 2026-12-09, when the scratch writes were mostly approved within a minute.

### Unverifiable
- None. Three parts are left open in Scope fields: subagent `PermissionRequest` behaviour, the live classifier's verdicts, and "only this repo's own probes start there".

**Hallucination log:** I read about the first 6 KB of `docs/reviews/hallucination-patterns.md`, not the whole file, and nothing there matched. No Incorrect verdict here is a fabricated symbol, so no entry is due.

**Clean-up:** nothing in the repo changed, and no process of mine is still running. My scratch files stay in E.

## Goal-Alignment Note

- **Success criterion:** "a complete fact-check report of the document, so that its owner drafts can be relied on."
- **Answered:** yes. The Q-475 draft can be relied on as written. The write-guard draft's numbers and recommendation hold; options [2] and [3] need the wording fixes in Claims 31 and 32.
- **Out of scope:** whether G2 or retiring the hook is the right choice; the review records under `docs/reviews/`; other projects' transcripts; anything needing a live model.
- **Escalate:** none.
