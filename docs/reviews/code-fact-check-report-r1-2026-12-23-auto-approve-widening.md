# Code Fact-Check Report

**Commit:** 86e3c846
**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-23-auto-approve-widening`)
**Scope:** `git diff main...HEAD -- docs/working/`, one new file: `docs/working/research-2026-12-23-auto-approve-widening.md` (called DOC below). `docs/reviews/` on this branch was excluded as briefed. A grep for hook timings printed some lines of this branch's performance review; no verdict here rests on them.
**Checked:** 2026-12-23
**Total claims checked:** 33
**Summary:** 29 verified, 2 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

**Provenance for every `executed` claim**
- D = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening`. M = `D/rev-fc2-cONrAn`.
- `python3 M/n1.py`, `M/n2.py`, `M/n3.py` recount the stops, waits, denials, write judges and hook records from `D/scan`. Each exited 0 at 2026-12-23T22:24Z, output in `M/n1.out` to `M/n3.out`. The scripts change into `D/scan`.
- `python3 M/n4.py` replays the 67 stops and 21 spellings through the branch guard, replays the 67 through the `fix/loops-stuck-on-approval` guard, and times the hooks. Run at 22:24:47Z to a complete final output in `M/n4.out`. It was piped, so its own exit code was not captured. An earlier run printed the same guard answers, then exited 1 on a scripting error in the timing part.
- Probe counts were recomputed at about 22:20Z by a read-only inline `python3` in `D/probe`, plus `python3 gain.py` there. I did not save that output; the inputs are the stored files `D/probe/res/cf-*.json`. I did not re-run the Claude Code binary, so those verdicts rest on the stored runs.
- Hallucination-pattern log read. No claim matches a logged pattern.

---

## Claim 1: "In 30 days, 67 calls stopped to ask. All 67 replay as the guard's 'ask', in the 4 sessions where it fired, each after a web fetch"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this project's transcripts and the guard's replayed answers; does not establish anything for prompts older than 30 days or for other repositories.
**Legibility-target:** for-orchestrator-synthesis

`n1.out` gives 67 asks: 54 with `source=user_temporary` and accepted, 13 `user-rejected`, across 4 sessions. `n2.out` prints `asks after first fetch 67`. The only other `user_temporary` records are 3 `AskUserQuestion` calls, which DOC:229 excludes.

**Evidence:** `M/n1.out`, `M/n2.out`

---

## Claim 2: "None of the 67 aimed at a file the guard protects. 37 were scratch files ... 30 were shell commands that wrote scratch files, a commit message or a tracked file under `docs/`, or wrote nothing"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 37 paths in full and pattern-extracted write targets of the 30 commands; does not establish the effect of scripts those commands ran.
**Legibility-target:** for-orchestrator-synthesis

31 paths match `/.claude/jobs/ID/tmp/` and 6 are `.claude/` fixtures under a scratchpad. The policy-named shell targets are scratch fixtures or copies. The one tracked-file write is a `sed -i` on `docs/failure-patterns.md`.

**Evidence:** `M/n1.out`, `M/n2.out`, `M/n3.out`

---

## Claim 3: "It approved 8 of 65,154 shell commands, and Claude Code runs all 8 without it"; six `branch -d`, two `show`; the installed hook is 05245c92b

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:12, 65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the records and the stored no-hook default-mode replay; does not establish what the auto-mode classifier would have said to the 8.
**Legibility-target:** for-orchestrator-synthesis

There are 8 `source=hook, decision=accept` Bash records, 6 `branch -d` and 2 `show`. `cf-hookacc.json` is 8 of 8 RAN. `cmp` of the installed hook against `git show 05245c92b:` found no difference.

**Evidence:** `M/n1.out`, `M/n2.out`, `D/probe/res/cf-hookacc.json`

---

## Claim 4: What lifts an "ask": the three-row table, `bypassPermissions` included, and the `PermissionRequest` row

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:13, 105-111, 135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three harmless commands on the main thread of 2.1.357 in stored runs; does not establish a subagent's prompt (DOC says so), or that a narrow `PermissionRequest` hook would work.
**Legibility-target:** for-orchestrator-synthesis

`cf-m-ask-allow` and all five `cf-m-ask-MODE` files are 3 of 3 PROMPTED. `preq.out` shows 3 of 3 RAN in `default`, `auto` and `bypassPermissions`, `fired 9 cancel 9`, and a no-hook control of 3 PROMPTED. "Not a floor" follows from that.

**Evidence:** `D/probe/res/cf-m-ask-*.json`, `D/rev-fc1/preq.sh`, `D/rev-fc1/preq.out`

---

## Claim 5: "Of 400 real commands replayed in the default mode, 323 prompt. The hook with this project's rules saves 0, with the shelved 778-rule list 11, with 8 rules 10"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixed-seed sample against the stand-in tree; does not establish the saving in another repository.
**Legibility-target:** for-orchestrator-synthesis

Prompts are 323 for `nat-proj` and `new-proj`, 312 for `new-wide`, and 313 for `new-small`. No command was lost in any variant.

**Evidence:** `D/probe/res/cf-nat-proj.json`, `cf-new-proj.json`, `cf-new-wide.json`, `cf-new-small.json`

---

## Claim 6: Period and record counts: 55 sessions, dates, versions, 65,154 / 2,986 / 1,398 calls, 59,631 by subagents, 54,037 and 5,020 distinct commands

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:19, 32`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `calls.jsonl` as extracted; does not establish that the extraction missed no transcript.
**Legibility-target:** for-orchestrator-synthesis

Every figure recomputes exactly. The first call is 2026-11-24T00:04Z, the last 2026-12-23T21:08Z, on versions 2.1.331 to 2.1.356.

**Evidence:** `M/n1.out`, `M/n2.out`, `D/scan/ext.py`, `D/probe/mk.py`, `D/probe/mk2.py`

---

## Claim 7: 54 approved and 13 declined; hook records show 31 Write and 23 Bash; 11 more declined calls the guard does not ask about, and one it refuses

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:21-27, 193`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts; does not establish why each of the 12 other calls ended.
**Legibility-target:** for-orchestrator-synthesis

`n3.out` finds 31 and 23 `hook_success` records carrying "ask" on the asked calls. `v.py` prints `other stops Counter({'-': 11, 'deny': 1})`.

**Evidence:** `M/n1.out`, `M/n3.out`, `D/scan/v.py`

---

## Claim 8: The kinds table (31/6/23/7, with 31/0, 0/6, 18/5, 5/2)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:38-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the Write rows exactly and the 23/7 shell split by reading each command's policy-name lines; does not establish a mechanical rule for that split.
**Legibility-target:** for-orchestrator-synthesis

The Write rows are exact. `v.py`'s own pattern finds 6 fixture commands, 5 of them approved. The seventh is a declined command that copies a tree (`cp -r cl cl2`) and works on the skill file in the copy, which fits the row's "or a copy".

**Evidence:** `M/n1.out`, `M/n2.out`, `M/n3.out`, `D/scan/v.py`

---

## Claim 9: Who, how long, where (65 of 67 subagents; medians 9 min and 34 s; 10 over 10 min; maxima 87, 13 and 129 min; dates 8/32/27)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:46-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers elapsed time between call and result; does not separate waiting from running (DOC:28 says so).
**Legibility-target:** for-orchestrator-synthesis

Approved shell commands: median 9.02 min, maximum 86.5, 10 over 10 min. Approved writes: median 0.563 min, maximum 12.65. Longest declined: 128.9 min. Both main-thread asks were Writes, so all 30 shell asks were subagents'.

**Evidence:** `M/n1.out`

---

## Claim 10: "389 shell commands the guard refused outright, 74 deletions ..., 6 calls the auto-mode classifier refused or could not judge, and 5 refused by a deny rule"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Bash calls in this project; does not cover 6 Read/Glob denials in throwaway probe projects.
**Legibility-target:** for-orchestrator-synthesis

All 389 hook rejections carry the guard's text, so none is `live-verify-gate.sh`'s. All 74 safety-check results carry the removal message. The classifier count is 5 plus 1, and the deny-rule count is 3 plus 2.

**Evidence:** `M/n1.out`, `M/n3.out`, `M/n4.out`

---

## Claim 11: The other-repositories table and the sentences after it

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:51-59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the feedback files; does not establish those files' own counts.
**Legibility-target:** for-orchestrator-synthesis

F-007: "Count 9 prompts in 2 sessions" and "All 9 were approved" (`belegarth-herald.md:207-220`). F-003 and F-011 give 2 + 1 shell prompts, each declined or interrupted. F-021: "about 937 Write/Edit calls ... each one eligible for an ask" (`philosophy-research.md:174`).

**Evidence:** `docs/working/feedback/belegarth-herald.md:22-25, 94-125, 207-220, 265-277`, `docs/working/feedback/philosophy-research.md:153-175`

---

## Claim 12: The by-shape section: 168-call corpus, 45 approved = 30 native + 13 not + 2; the narrowing took 5 of the 13; the shape rows

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:67-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stored 2.1.357 corpus run; does not separately re-compare it call for call with the 2.1.354 results.
**Legibility-target:** for-orchestrator-synthesis

`compare-all.out` has 30 ALLOW/RAN, 13 ALLOW/PROMPTED, 2 ALLOW/MISSING, 97 SILENT/PROMPTED and 26 SILENT/RAN, which is 168. The 13 split into 5 path-rule calls and 8 matching the other rows. `old-proj` and `new-proj` are identical on all 400.

**Evidence:** `D/probe/res/compare-all.out`, `D/probe/res/compare.out`, `docs/working/research-2026-12-22-auto-approve-narrowing.md` (Cost section)

---

## Claim 13: The other wired hooks and their counts (94 notices, 260 and 15 reminders, 2.3 MB log, no trailer refusal)

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:81-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and each hook's stated job from its header; does not establish that the logs or reminders are useful.
**Legibility-target:** for-orchestrator-synthesis

`n2.out` gives 94, 260 and 15. The usage log is 2,352,240 bytes, written the same day. No rejection came from the trailer gate (claim 10).

**Evidence:** `M/n2.out`, `M/n4.out`, `hooks/wiring.json`, `hooks/live-verify-gate.sh`, `hooks/claude-config-audit.sh`

---

## Claim 14: Removal candidate row: 1,073 and 759 lines; 0.16 s installed, 0.23 s on main; "the slowest of the three hooks that run together"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:98`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the cited figures and the ordering; does not establish the exact saving, since every timing was taken on a loaded machine.
**Legibility-target:** for-orchestrator-synthesis

`wc -l` gives 1073 and 759. The cited review's 268 KB row reads 163 ms old and 229 ms new. In my run, at load about 45, both versions were slower (minimum 345 and 152 ms) than the guard (59) and the gate (56). I do not use my absolute numbers.

**Evidence:** `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:34`, `M/n4.out`

---

## Claim 15: "in `auto` mode a hook's 'allow' is recorded in place of the classifier's verdict"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what is recorded for the 8 calls; does not establish that the classifier was not consulted (DOC marks that as inferred).
**Legibility-target:** for-orchestrator-synthesis

The 8 records have source and reason type `hook`; 64,162 others are `config` / `classifier`.

**Evidence:** `M/n1.out`

---

## Claim 16: The widening table's numbers and cells

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:115-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count and the leak cells backed by the stored leak runs; does not establish the live classifier's answers, or `bypassPermissions` on the 400 (DOC says "expected").
**Legibility-target:** for-orchestrator-synthesis

Prompts: 323, 323, 322, 312, 313, 311 and 0. Main thread: 177 for every † row and 174 for the older hook. Rule files hold 20, 798 (20 + 778), 28 and 1 rules. `touch` with no rule ran under `bypassPermissions`.

**Evidence:** `D/probe/res/cf-*.json`, `D/probe/rules/*.json`

---

## Claim 17: "Of the 323, 273 hold a line that changes or sets a folder, 187 use a variable, about 100 run an interpreter, and 4 are single simple commands"; reasons 134, 69, 98

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the counts under `gain.py`'s patterns; does not establish exact semantics. 187 is "sets or uses" (176 use one), and "about 100" is a hand reading.
**Legibility-target:** for-orchestrator-synthesis

273, 187 and 4 recompute exactly. An interpreter word appears in 174 commands, and at a command position in at least 89, so "about 100" is fair. Reasons: 134 contain "can't be checked before it runs", 69 name the folder change before version control, and 98 are empty.

**Evidence:** `D/probe/gain.py`, `D/probe/res/cf-nat-proj.json`

---

## Claim 18: The Q-098 leak table and "the third row needs no widening at all"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:137-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prompt or no prompt in default mode; does not establish the leaks themselves, since a stub shell ran.
**Legibility-target:** for-orchestrator-synthesis

All 16 cells match the four stored leak runs. `git status`, `git diff`, `git log -p` and `git show` RAN with no rules.

**Evidence:** `D/probe/res/cf-leak-none.json`, `cf-leak-small-new.json`, `cf-leak-wide.json`, `cf-leak-wide-new.json`

---

## Claim 19: "together they gain 10 of the 11 commands the 778 rules gain, and the 8 rules alone gain none"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 400-command sample; does not establish the gain elsewhere. The 11 is the 778 rules with the hook (alone they gain 1).
**Legibility-target:** for-orchestrator-synthesis

`cf-nat-small` prompts 323, a gain of 0. The 10 gained by `new-small` are all among the 11 gained by `new-wide`, and each is `cd DIR && git ...`.

**Evidence:** `D/probe/res/cf-nat-small.json`, `cf-new-small.json`, `cf-new-wide.json`

---

## Claim 20: Two routes past the ask exist today: `sed -i` on `skills/NAME/SKILL.md` by relative path, and a shell write to a memory file

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers those two spellings in a marked session; does not establish that they are the only routes. Claims 22b and 23 list others.
**Legibility-target:** for-orchestrator-synthesis

Both get no answer from the branch guard. `SOFT_FRAG` needs `\.claude/(skills|memories|commands|agents)` or a policy file name (`hooks/guard-trusted-writes.py`), and neither spelling has one.

**Evidence:** `M/n4.out`, `hooks/guard-trusted-writes.py` (`SOFT_FRAG`, `bash_targets`)

---

## Claim 21: G1: "a subagent's shell command is refused with advice, not asked about", 30 as refusals; owner answered re-dispatch in Q-506

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:159`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unmerged branch's guard on the 67 inputs with `agent_id` set for subagents; does not establish that the branch lands as it is.
**Legibility-target:** for-orchestrator-synthesis

The fix guard gives 30 Bash `deny` and 37 Write `ask`. `docs/working/questions-archive.md:17018-17020` records Q-506 answered [1], re-dispatch.

**Evidence:** `M/n4.out`, `docs/working/questions-archive.md:17018-17036`

---

## Claim 22a: G2 covers "37; all 67 with G1"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:160` (also `:15`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded paths; does not establish that an implementation can recognise "this session's scratchpad" (DOC:185 leaves that open).
**Legibility-target:** for-orchestrator-synthesis

All 37 paths are under a session scratchpad (6) or `jobs/ID/tmp/` (31). The other 30 are G1's.

**Evidence:** `M/n1.out`, `M/n4.out`

---

## Claim 22b: "For a `.claude/` settings file or a `CLAUDE.md` in scratch, only a script run by path"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:160`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's silence on named shell spellings in a marked session; does not establish how the auto-mode classifier judges them.
**Legibility-target:** for-author

The second half is right: `echo x > SCRATCH/.claude/settings.json` is denied, and `echo x > SCRATCH/CLAUDE.md` asks. "Only a script" is not. In a marked session the guard gave no answer to any of these, with SCRATCH a scratch folder:

- `ln -sf /tmp/p.json SCRATCH/.claude/settings.json`
- `ln -s a SCRATCH/CLAUDE.md`
- `wget -O SCRATCH/CLAUDE.md u`
- `tar -xf p.tar -C SCRATCH`
- `git clone x SCRATCH`
- `cp -r tmpl/. SCRATCH/`

The guard's own note lists most of the gap: "write primitives not recognised here ... `ln -sf`, `curl -o`, `wget -O`, `tar -C` / `tar -x`, `unzip -d`, `sponge`, `python3 script.py` (non-inline interpreters), `git checkout` / `git restore` over a tracked policy file" (`hooks/guard-trusted-writes.py`, `TODO(A8)` above `WRITE_PRIMITIVE`; excerpt ends inside that comment, rest read).

The error understates what is already possible, so correcting it strengthens G2.

**Evidence:** `M/n4.out`, `hooks/guard-trusted-writes.py` (`TODO(N2)`, `TODO(A8)`, `WRITE_PRIMITIVE`, `bash_targets`)

---

## Claim 23: G3: "For project settings, nothing plain: the guard refuses the shell write"; and G3 "gives up the one check on memory files and on a project's own settings and hooks"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:161, 181`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answers to plain shell commands that replace a project's settings file; does not establish the classifier's verdict on them, or that Claude Code would run them outside `auto` mode.
**Legibility-target:** for-author

A redirect or a `cp` onto `.claude/settings.json` is denied. These plain commands, run from the project root in a marked session, draw no answer:

- `git checkout other -- .claude/settings.json`
- `git restore --source=x .claude/settings.json`
- `ln -sf /tmp/p.json .claude/settings.json`
- `curl -so .claude/settings.json URL`
- `git log -1 --format=%B --output=.claude/settings.json`
- `tar -xf p.tar -C .claude`
- `cp -r tmpl/. .`

The cause is the first test in `bash_targets`: `has_write = bool(WRITE_PRIMITIVE.search(cmd))`, then `if not has_write: return None` (`hooks/guard-trusted-writes.py`; excerpt ends inside `bash_targets`, rest read). These tools are not in that pattern, or the command names no policy file.

"The one check" at `:181` fails twice. DOC:154 already records a silent shell write to a memory file. DOC:173 says a project settings edit goes to the classifier in `auto` mode.

This matters because G3 is described as the honest rival, and this difference is one of the two reasons given for rejecting it. The Write and Edit ask is still a real gate on the file-tool route, and G1 plus G2 still remove every recorded stop, so the recommendation can stand on that first reason. Suggested wording for the cell: "a redirect or copy is refused; `git checkout`, `ln -sf`, `curl -o` and an unpacked archive are not seen by the guard".

**Evidence:** `M/n4.out`, `hooks/guard-trusted-writes.py` (`bash_targets`, `WRITE_PRIMITIVE`, `TODO(A8)`)

---

## Claim 24: "A skill, `CLAUDE.md` or `AGENTS.md` in the workspace | 98 | The permission mode for 67, the classifier for 31"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:170`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row's count and label; does not affect the other three rows, which recompute exactly.
**Legibility-target:** for-author

98 = 67 + 31 recomputes, but 10 of the 67 are not what the label says. They are `.bats` files under `test/skills/`, caught because the counting script tests `'/skills/' in p` (`D/scan/w2.py`, function `k`). The guard would not ask about them: `_is_soft_parts` requires `suffix in (".md", ".txt", "")` for a `skills` segment.

The precise row is **88: the permission mode for 57, the classifier for 31** (83 `.md` files under `skills/` and 5 `CLAUDE.md`). The conclusion holds: 57 of 83 skill edits passed on the mode alone.

**Evidence:** `M/n2.out` (`pol` lines), `D/scan/w2.py`, `hooks/guard-trusted-writes.py` (`_is_soft_parts`)

---

## Claim 25: The other rows (23, 24, 14) and the sentences after: "none of the 47 ... prompted", "a memory edit would meet no check at all", project settings go to the classifier

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:164-173`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers writes in `auto` mode, in the job folder these sessions used; does not establish another job's `tmp/`, or a `CLAUDE.md` or `AGENTS.md` or `skills/` file in scratch outside a `.claude/` folder.
**Legibility-target:** for-orchestrator-synthesis

Counts are exact: 23 and 14 by reason type `other`, 24 by `classifier`. In `cf-w-auto.json` the project settings write reached the classifier, which the fake API cannot answer.

Two residues bear on G2:
- In that same probe a write to `jobs/ab12/tmp/a.sh`, not the session's own job, also went to the classifier. "A built-in rule" was seen only for real sessions' job folders.
- The table has no row for a `CLAUDE.md` in scratch. The probe's ran with no classifier, and 4 of 5 recorded policy-named scratch writes outside `.claude/` passed on a built-in rule. Under G2 such a file meets no check.

**Evidence:** `M/n1.out`, `D/probe/res/cf-w-auto.json`, `D/scan/w3.py`

---

## Claim 26: Design-choice facts: 6 of 37 left by the cautious variant, "held for a median of 28 minutes"; job state above `tmp/`; the guard has no scratchpad input today; belegarth's 5 of 9

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:181-185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these supporting facts; does not cover the "one check" wording at `:181` (claim 23).
**Legibility-target:** for-orchestrator-synthesis

The six were held 17.7 to 28.1 minutes, median 28.05, none approved. A job folder holds `state.json` and `timeline.jsonl` beside `tmp`. `main()` reads only `tool_name`, `tool_input` and `session_id`. F-007 lists `CLAUDE.md` three times and two memory files.

**Evidence:** `M/n1.out`, `hooks/guard-trusted-writes.py` (`main`), `docs/working/feedback/belegarth-herald.md:214-217`

---

## Claim 27: The undo-cost table

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:199-206`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge program's treatment of hook entries and allow rules; does not establish a run of it with the hook removed.
**Legibility-target:** for-orchestrator-synthesis

A hook group is dropped when every command `contains($dir + "/hooks/")`, for each event the wiring still carries, and `PreToolUse` stays. For permissions, "any other rule the wiring no longer carries is never removed" (`hooks/lib/wiring-merge.jq`).

**Evidence:** `hooks/lib/wiring-merge.jq`, `hooks/wiring.json`

---

## Claim 28: Invariants: deny beats a hook's "allow"; outright refusals untouched; `web-taint-mark.py` stays wired under every option but G3

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:210-212`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the re-test's table and the guard's code; does not re-run P1 or P2 on 2.1.357.
**Legibility-target:** for-orchestrator-synthesis

The re-test row reads "A hook `allow` does not override deny ... **Still holds.** | P1, P2". `soft_gate` calls `taint_state`, which stats the marker that `web-taint-mark.py` creates.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:35`, `hooks/guard-trusted-writes.py` (`taint_state`, `soft_gate`)

---

## Claim 29: References: log rows 23, 53, 64 and 88; Q-098; FP-016, FP-185, FP-214; the stuck-loop research's 23 and 2 against 20 and 1; the files that name the hook; the feedback file's "no trace"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:189, 216, 221-222, 234-236, 296-321`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and content of each reference; does not re-count the "20 and 1" beyond the per-session totals.
**Legibility-target:** for-orchestrator-synthesis

All resolve and say what DOC says. Rows 23, 53 and 64 date from 2026-07-30, 2026-09-18 and 2026-09-28. Session `2d0ab6ea` has 21 asks, one of them a Write. The five files listed as naming the hook do; `hooks/guard-trusted-writes.py` also mentions "any auto-approve hook" in one comment.

**Evidence:** `docs/decisions/log.md:46, 76, 87, 111`, `docs/working/watching.md:78-95`, `docs/failure-patterns.md:158, 327, 356`, `docs/working/feedback/belegarth-herald.md:22-25, 277`

---

## Claim 30: The Q-475 draft: every number, the three leaks, the costs and "If it's wrong" cells

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:240-267`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the body, the stored runs and the merge program; does not establish the classifier's present answer to the three leak commands (DOC:150 says unmeasured).
**Legibility-target:** for-orchestrator-synthesis

8 of 65,154, 323 of 400, 0 and 10, about 1,800 lines (1,832) and about 0.2 s all match. The leak commands prompt with no rules and run with the eight rules and the hook. [2]'s hand edit follows from the merge program.

**Evidence:** `M/n1.out`, `D/probe/res/cf-leak-small-new.json`, `cf-new-small.json`, `hooks/lib/wiring-merge.jq`

---

## Claim 31a: The write-guard draft's numbers and its options [1] and [3]

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:271-286, 288-294`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, waits, dates and the [1] and [3] cells; does not establish "only this repo's own test probes start there" beyond the absence of a counter-example.
**Legibility-target:** for-orchestrator-synthesis

67, 30 and 37 (6 + 31) match. Two shell commands were held over an hour (86.5 and 128.9 min). Scratch writes stopped on all three dates named in [3].

**Evidence:** `M/n1.out`, `M/n4.out`

---

## Claim 31b: Option [2]: "A web page could steer an agent into changing a memory with no check at all, or a project's own settings and hooks, which run commands before any review"

**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:287`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cell against the body and the guard; does not establish how often the classifier would refuse a planted settings edit.
**Legibility-target:** for-author

Both risks are real, but the cell leaves out three facts that bear on choosing [2]:
- In `auto` mode, which these sessions use, a project settings write still goes to the classifier (DOC:173, `cf-w-auto.json`). "Before any review" is true only of a person's review.
- Shell routes already pass the guard with no ask for memories and skills (DOC:154), and for project settings (claim 23). So part of the risk exists today, and the draft does not say so.
- [2] also drops the ask on skills, `CLAUDE.md` and `AGENTS.md`. The body's G3 row names skills and `AGENTS.md`; the cell names neither.

The first two make [2] look worse than it is, and the third makes it look narrower than it is. A more precise cell: "A web page could steer an agent into changing a memory with no check at all, a skill or instruction file with only later review, or a project's own settings and hooks, which only the auto-mode classifier would judge before they run. Some shell commands can already do this today without an ask."

**Evidence:** `D/probe/res/cf-w-auto.json`, `M/n1.out`, `M/n4.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 22b** (`DOC:160`): "only a script run by path" is wrong. `ln -s`, `wget -O`, `tar -x`, `git clone` and `cp -r` into scratch also draw no answer from the guard. The correction favours G2.
- **Claim 23** (`DOC:161, 181`): "nothing plain" lets a project settings change through, and "the one check", are wrong. `git checkout -- .claude/settings.json`, `git restore`, `ln -sf`, `curl -o` and `git log --output=` pass the guard silently. Reword the G3 cell and the reason against G3.

### Stale
- None.

### Mostly Accurate
- **Claim 24** (`DOC:170`): 98 (67 + 31) includes 10 `test/skills/*.bats` files. The labelled group is 88 (57 + 31).
- **Claim 31b** (`DOC:287`): option [2]'s risk cell omits the classifier on project settings, the shell routes open today, and that skills and instruction files lose their ask too.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion restated:** a complete fact-check report of the document, so that its owner drafts can be relied on.
- **Answered:** yes, for all nine weighted areas. The Q-475 draft can be relied on as written. The write-guard draft's numbers and its recommended option hold; its option [2] cell needs claim 31b's fix, and the body's case against G3 needs claim 23's. Neither changes which option the evidence favours, because G1 plus G2 still remove all 67 recorded stops.
- **Out of scope:** whether G2 is the right policy; the files under `docs/reviews/`; the live auto-mode classifier's answers; a fresh run of the Claude Code binary (stored results were used).
- **Escalate:** nothing needs the owner before the fixes. For the author: consider adding to the G2 row that a `CLAUDE.md` in scratch would meet no check at all, not even the classifier (claim 25). No repo file was changed, and no process I started is still running.
