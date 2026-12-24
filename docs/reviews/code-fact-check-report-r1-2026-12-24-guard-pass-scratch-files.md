Commit: 3dd981f9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-pass-scratch-files
**Scope:** `git diff main...HEAD` (branch feat/guard-pass-scratch-files) and the four commit messages. `docs/reviews/` was not used as evidence, except one grep of `hallucination-patterns.md`, which the skill requires; no claim matches a logged pattern.
**Checked:** 2026-12-24
**Total claims checked:** 31
**Summary:** 24 verified, 4 mostly accurate, 1 stale, 0 incorrect, 2 unverifiable

No claim about what the guard decides was found false. One sentence in the research doc is stale: line 71, on how the tests are run.

**Provenance.** Every `executed` verdict names one of these runs. cwd was `F1` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/f1` (R3 and R4 ran in `F1/p`). `old.py` is `main:hooks/guard-trusted-writes.py`, byte-identical to `../old_guard.py`. `new.py` is HEAD's hook. The logs are in scratch, not in the repo, because the rules forbid repo writes. Machine load was 42 to 62.

| Run | Command | Exit | UTC | Output |
|---|---|---|---|---|
| R1 | `python3 edge.py` (about 50 inputs through old and new guard) | 0 | about 21:55 | `F1/edge.out` |
| R2 | `bats tree-{old,new}/test/hooks/guard-scratch-pass.bats` | piped through grep, so not captured; per-test lines are | about 21:55 | `F1/bats.out` |
| R3 | `python3 live4.py ../{old,new}.py {bypassPermissions,acceptEdits}` | claude rc 0 | 21:54 | `F1/live.out` |
| R4 | the same with the old guard, modes `default`, `dontAsk`, `auto` | claude rc 0, 0, 1 | about 21:55 | `F1/live-b.out` |
| R5 | `python3 replay.py ../old_guard.py new.py` | 0 | 21:52 to 21:59 | `F1/replay.out` |
| R6 | `python3 recs.py` (scratchpad paths recorded in the transcripts) | not captured | about 21:55 | `F1/recs.out` |
| R7 | `python3 more.py`; live run with an environment-logging hook in `F1/p2`; `dumps.py ../probe` | not captured | 21:58 | `F1/p2/live/env.log`; the rest is quoted below and was not saved to a file |

R5 and R6 read live transcripts, so their totals grow with time.

---

## Claim 1: "`Edit` and `Write` in the session's own scratch folders pass, except in a git worktree there"
**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pass and the worktree exception; does not establish that the worktree is the only exception, and it is not.

R1: own scratch `old=ask new=none`; link to skills and hard link `old=ask new=ask`. The code also refuses to pass these: `if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:` (`hooks/guard-trusted-writes.py:676`, excerpt; rest of the function read). Precise version: add "or through a link that leaves them". The error is on the safe side.
**Evidence:** `hooks/guard-trusted-writes.py:666-692`, `F1/edge.out`

## Claim 2: Plan: failure-mode guards, test table, "the change writes no file, setting or marker"
**Location:** `docs/working/plan-2026-12-24-guard-pass-scratch-files.md:32-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every test-table row having a passing case, and the new code making no write call; does not cover the plan's size and context-cost estimates.

R2: all 24 cases are `ok` on the new guard. The new functions only `lstat`, `realpath` and hash (paraphrased — no quote available because the claim is an absence of write calls).
**Evidence:** `test/hooks/guard-scratch-pass.bats:85-280`, `F1/bats.out`

## Claim 3: Pre-mortem families 1, 2, 3, 4, 5, 8, 9 "Yes"
**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:11-15,18-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one or more concrete inputs per family; does not establish completeness of the list, or macOS or case-insensitive filesystems.

- **Links and hard links (1, 3):** ask.
- **`claude-<uid>`, `s` or `<N>` being a link (2):** ask. A linked config dir passes, as the row says.
- **`..`, relative path, doubled slash (4):** `..` and relative paths ask; `//./` gives `new=none`.
- **Worktree, directly and through a link in or out (5):** ask.
- **Look-alike folder (8):** ask.
- **Link to the global hooks folder (9):** `old=deny new=deny`.

**Evidence:** `F1/edge.out`, `F1/bats.out` (cases 9, 13-20, 23)

## Claim 4: Family 6: a full clone, or a scratch folder that `CLAUDE_CODE_TMPDIR` puts inside a worktree, is not caught, and the header says so
**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both gaps and the header text; does not establish that review catches such a change.

R1: `full clone old=ask new=none`; `TMPDIR inside a worktree old=ask new=none`. Header: "A FULL CLONE in scratch (its `.git` is a directory) is NOT caught, and neither is a scratch folder that CLAUDE_CODE_TMPDIR puts inside a worktree" (`hooks/guard-trusted-writes.py:102-104`).
**Evidence:** `F1/edge.out`, `hooks/guard-trusted-writes.py:102-104`

## Claim 5: Family 7: other sessions, other jobs and the rest of `jobs/` ask; "A session started from a job's shell may inherit that job"
**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the asks, and that a foreground session passes an inherited `CLAUDE_JOB_DIR` on to its hooks; does not establish what a second background session does with an inherited value.

R2 cases 8, 11 and 12 pass. R7: the author's foreground probe `a` shows its hook receiving `'CLAUDE_JOB_DIR': '/x/jobs/abc'`, a value set outside Claude Code.
**Evidence:** `F1/bats.out`, `../probe/a/dump.jsonl`

## Claim 6: Family 13: git "refuses to use" a non-empty folder for a new worktree
**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git worktree add`, with and without `--force`; does not cover a hand-written `.git` file or `git worktree repair`.

R1: both forms exit 128 with `fatal: '…/filled' already exists`.
**Evidence:** `F1/edge.out`

## Claim 7: Families 10, 11, 12, 14, 15 and failure story 4
**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:20-22,24-25,34`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the job bound, the session bound, the Bash path being unchanged and errors ending in an ask; does not establish that a project settings file's environment values reach the hook (not probed).

The job bound: `if job.parent in [d / "jobs" for d in GLOBAL_DIRS]:` (`hooks/guard-trusted-writes.py:646`). The check ends in `except Exception: return False` (`:691-692`), and `sys.excepthook = _deny_uncaught` handles the rest. "This session's number" is the session id itself in the pre-2.1.336 layout.
**Evidence:** `hooks/guard-trusted-writes.py:622-692,881`

## Claim 8: "All 37 recorded file stops now pass, and nothing else changed", and the replay table
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:11,72-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this project's transcripts as of 21:59 UTC, with the job folder supplied by hand for two sessions (the doc says so); does not cover links or worktrees that have since been deleted.

| | Doc | R5 |
|---|---|---|
| File writes | 4,859 | 4,941 |
| Changed, ask to no opinion | 120 (54 job, 66 scratchpad) | 120 (54, 66) |
| Unchanged asks | 108 | 108 |
| Real stops | 37 (31, 6) | 37 (31, 6) |
| Shell commands | 58,560, 0 changed | 59,154, 0 changed |
| Soft shell commands | 268 | 277, all ask (main) or deny (subagent) in both guards |

The totals differ only because the transcripts have grown. "Still ask in a scratch-like place": 0.
**Evidence:** `F1/replay.out`

## Claim 9: Both folders can be worked out from the hook's input; if a release moves them, the asks come back
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:10,12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the computed roots and paths outside them asking; does not establish the behaviour of future releases.

R1 and R2: every scratch-like path that is not a computed root asks. "This session's own job" means the job `CLAUDE_JOB_DIR` names, which can be inherited (Claim 5).
**Evidence:** `hooks/guard-trusted-writes.py:622-648`, `F1/edge.out`

## Claim 10: The folder rule: `s/<N>/scratchpad` since 2.1.336, `<project>/<session id>/scratchpad` before; about 1,650 and 1,250 records; one session does not match
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:28-29,62`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the records in this project (2.1.331 to 2.1.358); does not cover older versions or other platforms.

R6: `{'new-match': 1693, 'old-match': 1254, 'new-MISMATCH': 4}`. New-form versions run from 2.1.336 to 2.1.358. Old-form versions are 2.1.331 to 2.1.335, which is the doc's "five of the versions". The mismatches are one `bg` session, whose folder number belongs to session `d04d895b…`, as the doc says ("another session's number").
**Evidence:** `F1/recs.out`

## Claim 11: "The 2.1.358 program still names both forms"
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:29`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** Covers a text search of the installed `claude.exe` only; does not suggest the claim is false.

My searches for `scratchpad` beside path-like text found no template of either form, and the doc does not say how it was seen. Needed: the author's search string. The docstring's "drop that form once Claude Code no longer names it" (`hooks/guard-trusted-writes.py:630-631`) rests on the same check, so a later reader cannot repeat it either.
**Evidence:** `F1/bin.py` (its output was not saved to a file)

## Claim 12: Subagent carries the parent's `session_id`; background hooks get `CLAUDE_JOB_DIR`; `CLAUDE_CODE_TMPDIR` reaches the hook; the scratchpad path is not handed over
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:27,30-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2.1.358 with one session of each kind; does not establish that the scratchpad itself moves with `CLAUDE_CODE_TMPDIR` (the doc marks that as inferred).

The author's dumps show the same `session_id` with and without `agent_id`. The `--bg` run set no `CLAUDE_JOB_DIR`, yet its hook got `…/cfg/jobs/969bb11c`. The author's dump kept only selected variables, so I logged all of them (R7): `"scratch_in_env_values": []`, `"scratch_in_input": false`.
**Evidence:** `F1/p2/live/env.log`, `../probe/{a,bg,bg2}/dump.jsonl`

## Claim 13: Invariants: hard first, only on soft, Bash never reaches the new code
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:38-40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `main`'s control flow and replayed calls; does not cover the "unreadable" invariant (Claim 14).

`if tier == "soft" and not _in_own_scratch(fp, data):` (`hooks/guard-trusted-writes.py:881`) is the only call site. The Bash branch ends in `defer()` before it.
**Evidence:** `hooks/guard-trusted-writes.py:881`, `F1/replay.out`

## Claim 14: "Anything that cannot be read keeps the ask"
**Location:** `hooks/guard-trusted-writes.py:104-105`; also `docs/working/research-2026-12-24-guard-pass-scratch-files.md:41` and commit 0c8fab13
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unsearchable folders, loops, pipes and directories (all ask); does not hold for an existing regular file with no read permission.

R1: `existing mode-000 regular file old=ask new=none`. The check uses `lstat`, never a read. Precise version: "anything whose place or kind cannot be checked". The bare-host guide's "a file the guard cannot check" is already right.
**Evidence:** `hooks/guard-trusted-writes.py:674-679`, `F1/edge.out`

## Claim 15: Design-table facts: 6 of 10 job folders have no `state.json`; the 37 stops were all in the session's own folder; the rule changed once, at 2.1.336
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:49-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts; does not judge the option ranking.

A listing of `~/.claude/jobs` shows 10 folders and 4 `state.json` files (paraphrased — no quote available because the claim is about directory layout). The rest is from R5 and R6.
**Evidence:** `F1/replay.out`, `F1/recs.out`

## Claim 16a: "24 cases. On the old guard the 7 'passes' cases and the pass half of the worktree case fail; the 16 others pin what must not change"
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pass and fail per case on both guards; does not cover the sentence after it (16b).

R2, old guard: `not ok` on 1-7 and 18, `ok` on the other 16. New guard: 24 `ok`. Case 18 fails at `$JOBTMP/d/setup.sh`, which is its pass half.
**Evidence:** `F1/bats.out`

## Claim 16b: "Each path is tried with Write, Edit and MultiEdit, from the main conversation and from a subagent."
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which helper each case calls; does not suggest a coverage hole, since both folders do get the full grid.

True at 0c8fab13, where `expect` itself looped over the tools and callers. Commit 1ae34828 changed it to `# expect WANT PATH: a Write from the main thread.` with `got=$(decide Write "$2")`. Only `expect_all` runs the grid now, and it is called in four cases: current scratchpad, job `tmp`, another session's folder, `state.json`. Fix: "The two folders, and one neighbour of each, are tried with …; the other paths with a Write from the main conversation."
**Evidence:** `test/hooks/guard-scratch-pass.bats` (`expect`, `expect_all`)

## Claim 17: Real Claude Code runs: `acceptEdits` and `bypassPermissions`, old against new
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ten target paths, main thread, Write only; does not cover the job folder's pass, as the doc says.

R3 reproduces it. In `acceptEdits`, own scratch goes from `hook:PreToolUse` to `workingDir`, while another session's scratch and the project instruction file stay `hook:PreToolUse`. The job folder is refused by `safetyCheck` in both. In `bypassPermissions`, own scratch goes from `stopped` to `written`.
**Evidence:** `F1/live.out`

## Claim 18: On 2.1.358 the ask does not stop writes below `.claude/` in `bypassPermissions`; the other modes stop them; in `auto` the refusals are the classifier's
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:13,109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill, the project settings file and the job `tmp` file the doc names; does not cover every path below `.claude/`: a job's `state.json` was stopped in all five modes by Claude Code's own `safetyCheck`.

R3, old guard: `written installed skill`, `written project settings`, `written own job tmp`, `stopped project instruction file`. R4: all stopped in `default`, `dontAsk` and `auto`; in `auto` with `classifier:auto-mode:unavailable`. This older gap is real and reproducible.
**Evidence:** `F1/live.out`, `F1/live-b.out`

## Claim 19: References: files read, FP-034/185/193/214, option G2, "Repeating the count", the table of modes, constraints H1-H3, S1, S3, S8
**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:47,86-98,102,109,115 onward`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and matching gloss; does not re-verify the older documents' own findings.

All 15 files exist, the four FP entries match their glosses, and the sections exist (paraphrased — no quote available because this spans many files).
**Evidence:** `docs/failure-patterns.md:177,328,336,357`, `docs/working/research-2026-12-23-auto-approve-widening.md:110,165,239`

## Claim 20: Bare-host guide's bullet on scratch files
**Location:** `guides/bare-host-hook-wiring.md:203-208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated condition; one residue: a link that leads to a global hook or `CLAUDE.md` is denied, not asked.

R1 and R2 as in Claims 3 and 4.
**Evidence:** `F1/edge.out`, `F1/bats.out`

## Claim 21: "Neither is asked about an Edit or Write in the session's own scratch folders, unless the file is in a git worktree checked out there (conditions: the guard's header, 'Scratch')"
**Location:** `guides/cc-isolated-usage.md:207-209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main thread and subagent; the remaining conditions are left to the header, which has them.

R2 cases 1 and 3 run both callers.
**Evidence:** `F1/bats.out`, `hooks/guard-trusted-writes.py:92-106`

## Claim 22: Advice to subagents: a scratchpad file not named … and "not below a folder named .claude, skills, memories, commands or agents: a command that names such a path can be refused again, and outside the scratchpad the Write can ask too"
**Location:** `hooks/guard-trusted-writes.py:320-324`, `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git commit -F <path> > log` from a subagent for eight path shapes; following the advice is always safe.

R1, subagent, new guard:

| Path given to `-F` | Answer |
|---|---|
| `scratchpad/msg.txt` (the advice followed) | none |
| `AGENTS.md`, `x.mdc`, `.claude/skills/m.md` | deny |
| `skills/m.md`, `agents/m.md`, `.claude/m.txt` | none |

The refusal reason does not apply to a bare `skills`, `memories`, `commands` or `agents` folder. The pattern needs the pair: `\.claude/(skills|memories|commands|agents)`. For those folders only the second reason (outside the scratchpad) holds. The advice is stricter than needed, not wrong to follow.
**Evidence:** `F1/edge.out`, `hooks/guard-trusted-writes.py` (`SOFT_FRAG`)

## Claim 23: Header "Scratch" paragraph (all but "cannot be read")
**Location:** `hooks/guard-trusted-writes.py:92-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file tools only, the two folders, hard first, `..`, relative paths, links, one name, `.git` search and stated gaps; does not mention a config dir that itself sits inside a worktree (the same shape as the stated `CLAUDE_CODE_TMPDIR` gap).

R1 and R2 confirm each condition. "Never from the path it judges" holds: `def _scratch_roots(data):` does not take the path and reads only `session_id`, `transcript_path` and two environment variables.
**Evidence:** `hooks/guard-trusted-writes.py:622-692`, `F1/edge.out`

## Claim 24: "The file tools still ask, in a subagent too, outside the scratch folders above"
**Location:** `hooks/guard-trusted-writes.py:154-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Write, Edit and MultiEdit from a subagent; does not cover paths judged relative to a verified worktree under `.claude/`, a separate rule.

R2 cases 8 and 11 run `expect_all '0 ask'` with an agent id.
**Evidence:** `F1/bats.out`

## Claim 25: `_scratch_roots` docstring
**Location:** `hooks/guard-trusted-writes.py:623-634`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number formula, both layouts, link rules and the job folder; "once Claude Code no longer names it" depends on Claim 11.

The formula reproduces 1,693 recorded paths (R6). "Nothing in `rest` may be one": links at `claude-<uid>`, `s` and `<N>` all ask (R1).
**Evidence:** `F1/recs.out`, `F1/edge.out`

## Claim 26: `_under_worktree` and `_in_own_scratch` docstrings
**Location:** `hooks/guard-trusted-writes.py:651-656,667-668`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the search range, non-directory `.git`, error propagation and any-error-is-False; does not cover changes made between the check and the write.

Only `except FileNotFoundError: pass` is caught inside `_under_worktree`; other errors reach the caller's `except Exception: return False`. R2 cases 19-22 confirm it.
**Evidence:** `hooks/guard-trusted-writes.py:650-692`, `F1/bats.out`

## Claim 27: Test titles, header and comments, including "a recorded pair, so the test does not repeat the hook's own arithmetic"
**Location:** `test/hooks/guard-scratch-pass.bats:1-280`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each title against its asserts, and both id/number pairs; the "unchanged" titles compare with a fixed expected answer, not with the old guard.

Session `8006093c…`'s own transcript names `/s/197459234517/scratchpad` 943 times. `f719b991…` gives `408617057420`, the number of the live scratch folder this review runs in. All 24 titles match what they assert (paraphrased — no quote available because it spans 24 cases).
**Evidence:** `F1/bats.out`, `F1/recs.out`

## Claim 28: Commit 0c8fab13: behaviour, replay numbers, `Live-verified:` trailer
**Location:** commit 0c8fab13
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message as a whole except "cannot be read" (Claim 14); does not cover the installed hook, which the trailer also says was not run.

See Claims 8 and 17.
**Evidence:** `F1/replay.out`, `F1/live.out`

## Claim 29a: Commit 1ae34828: "No change to what the guard decides"; "same results as in the commit that added the check"
**Location:** commit 1ae34828
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's diff and live results at HEAD; does not cover the statement about review pass 1, whose reports I was told not to read.

The hook diff in that commit touches only comments, docstrings and the `SUBAGENT_BASH` text. R3 at HEAD gives the results the earlier trailer states.
**Evidence:** `git show 1ae34828 -- hooks`, `F1/live.out`

## Claim 29b: Commit 1ae34828: the texts "now give the same limits"
**Location:** commit 1ae34828
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header, README and three guides; the texts do not contradict each other.

The README names only the worktree limit, without a pointer to the rest. `cc-isolated-usage.md` names the same one but points to the header. Commit messages cannot be fixed cheaply; fixing Claim 1 closes the gap.
**Evidence:** `README.md:160`, `guides/cc-isolated-usage.md:207-209`

## Claim 30: Commit 1ae34828: "the 4 to 8 ms a soft write costs in an unmarked session"
**Location:** commit 1ae34828
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** Covers CPU time per hook call on a loaded machine; does not give a clean figure.

R7, CPU ms per call, old then new: 57.8 and 68.8, 59.5 and 67.8, 57.0 and 64.0. That is a difference of 7 to 11 ms at a load above 42: the same order, but it neither confirms nor refutes the range. An idle machine is needed.
**Evidence:** `F1/more.py` (output quoted above)

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 16b** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`): "Each path is tried with Write, Edit and MultiEdit … and from a subagent" stopped being true in 1ae34828. Only four cases run that grid. Severity: low. Legibility-target: for-author.

### Mostly Accurate
- **Claim 1** (`README.md:160`): the worktree is not the only exception; links that leave the folder and hard links also ask. Severity: low. Legibility-target: for-author.
- **Claim 14** (`hooks/guard-trusted-writes.py:104-105`): an existing file with no read permission passes. Say "cannot be checked" instead of "cannot be read". Severity: low. Legibility-target: for-author.
- **Claim 22** (`hooks/guard-trusted-writes.py:320-324`, `guides/sandbox-tool-map.md:44`): a command naming a bare `skills`, `memories`, `commands` or `agents` folder is not refused. Following the advice stays safe. Severity: low. Legibility-target: for-author.
- **Claim 29b** (commit 1ae34828): closed by fixing Claim 1. Severity: low. Legibility-target: for-orchestrator-synthesis.

### Unverifiable
- **Claim 11** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:29`): needs the search that showed both forms in the 2.1.358 program. Severity: low. Legibility-target: for-author.
- **Claim 30** (commit 1ae34828): needs a timing on an idle machine. Severity: low. Legibility-target: for-orchestrator-synthesis.

No fabricated symbol or option was found, so nothing belongs in the hallucination log. I changed and committed nothing in the repository, and my probes have ended.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a report in the code-fact-check format, returned as the final message, with a verdict for every load-bearing claim."
- Answered: yes
- Out of scope: the reports under `docs/reviews/` and commit 1ae34828's statement about them; design rationale and option ranking; the plan's size and cost estimates
- Escalate: nothing blocking. Claim 18 (the guard's ask does not hold below `.claude/` in `bypassPermissions` mode on 2.1.358) reproduced independently; it is older than this branch, and the research doc already files it for the dev cycle.
