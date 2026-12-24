Commit: 3dd981f9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-pass-scratch-files
**Scope:** `git diff main...HEAD` (guard, tests, README, three guides, plan, pre-mortem, research doc) plus the four commit messages. `docs/reviews/` was not read, as instructed, so the hallucination-pattern log was not consulted.
**Checked:** 2026-12-24
**Total claims checked:** 33
**Summary:** 27 verified, 3 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable

**Bottom line:** no claim about what the guard decides is wrong. Both faults that need a fix are in the research doc's "Checks" section, where pass 1's edits left the text behind. Neither changes the guard.

**Execution provenance.** All runs were on 2026-12-24. Outputs are under `F` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/f3/`. `old_guard.py` is `git show main:hooks/guard-trusted-writes.py`; `new_guard.py` is a copy of HEAD's hook.

| Ref | Command | cwd | Exit | Start (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `bats test/hooks/guard-scratch-pass.bats` | worktree | 0 | 21:52:43 | `F/bats-new.out` |
| E2 | the same tests beside main's guard | `F/oldtree` | 1 (expected) | after E1 | `F/bats-old.out` |
| E3 | `python3 replay.py F/old_guard.py F/new_guard.py` (2 workers) | F | 0 | 21:52:27 to 22:03:50 | `F/replay.out` |
| E4 | `python3 probe/live4.py <guard> <mode>`: old and new guard in `bypassPermissions` and `acceptEdits`; old guard in `default`, `dontAsk`, `auto` | F | 0 each | from 21:53:28 | `F/live.out`, `F/live2.out` |
| E5 | `python3 edge.py` (both guards on about 45 paths and commands) | F | 0 | 21:54:50 | `F/edge.out` |
| E6 | `python3 formula.py` (scratchpad paths recorded in transcripts) | F | 0 | after E5 | `F/formula.out` |
| E7 | `python3 binstr.py` (strings in the 2.1.358 program) | F | 0 | about 21:58 | `F/binstr.out` |
| E8 | `python3 probe/live5.py new_guard.py bypassPermissions` (`..` and `//` paths) | F | 0 | see file | `F/live5.out` |
| E9 | `python3 bench.py` (60 runs of each guard) and `python3 res.py` | F | bench 0; `res.py` stopped with a traceback at its last step, after printing the lines used here | about 21:57 | console only, not saved |

E3 and E6 read transcripts that grow over time, so their totals are true as of the run.

---

## Claim 1: "`Edit` and `Write` in the session's own scratch folders pass, except in a git worktree there"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers plain and worktree paths; does not establish the other kept asks (links out, hard links, `..`, unreadable), which this one-line summary leaves out.

`if tier == "soft" and not _in_own_scratch(fp, data):` (`hooks/guard-trusted-writes.py:881`). Plain path: old ask, new none. Worktree: ask in both.

**Evidence:** `hooks/guard-trusted-writes.py:881`, `F/edge.out`, `F/bats-new.out`

## Claim 2: "do not ask, whatever the file's name, unless it is in a git worktree checked out there; a link that leaves the folder, or a file the guard cannot check, asks too … if a Claude Code release moves them, the asks come back"

**Location:** `guides/bare-host-hook-wiring.md:203-208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers links to SOFT files, unreadable folders and unmatched folders; does not establish "asks" for a link to a global hook or CLAUDE.md, which is denied, as the guard's header says.

Tests 13, 16, 21 and 22 pass. A path outside the computed folder reaches `return False` (`hooks/guard-trusted-writes.py:690`), so the ask stays.

**Evidence:** `hooks/guard-trusted-writes.py:680-692`, `F/bats-new.out`, `F/edge.out`

## Claim 3: "Neither is asked about an Edit or Write in the session's own scratch folders, unless the file is in a git worktree checked out there (conditions: the guard's header, "Scratch")"

**Location:** `guides/cc-isolated-usage.md:207-209`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main thread and a subagent; the remaining conditions are left to the header it points at.

Test 1 runs `for tool in Write Edit MultiEdit` and `for agent in '' a123` (excerpt of `expect_all()`; whole function read) and passes.

**Evidence:** `test/hooks/guard-scratch-pass.bats:70-78`, `F/bats-new.out`

## Claim 4: "a command that names such a path can be refused again, and outside the scratchpad the Write can ask too"

**Location:** `guides/sandbox-tool-map.md:44`; the same advice in `hooks/guard-trusted-writes.py:320-324` (SUBAGENT_BASH)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "can", for a subagent; does not establish that every listed name is refused. A path below a bare `skills/` folder (no `.claude`) is not, and `git commit -F <scratch>/AGENTS.md` with no write in the command is not.

As a subagent:
- `cp <scratch>/AGENTS.md`, a redirect to `*.mdc`, and `cp` below `.claude/skills`: deny.
- Write of `AGENTS.md` outside scratch: ask.
- Following the advice (Write `msg.txt` in scratch, then `git commit -F` it): no opinion on either step.

**Evidence:** `hooks/guard-trusted-writes.py:756-775`, `F/edge.out`

## Claim 5: Header "Scratch" paragraph: which paths get no opinion, which keep the ask, and "HARD is decided first"

**Location:** `hooks/guard-trusted-writes.py:92-102`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the job folder, another session's folder, the rest of `jobs/`, absolute and `..` paths, links and hard links; does not establish safety against a link swapped in after the check.

`if not written.is_absolute() or ".." in written.parts:` (`:671`) and `if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:` (`:676`). Both hard tiers exit before `:881`. A scratch link to global hooks is denied by both guards.

**Evidence:** `hooks/guard-trusted-writes.py:622-692`, `:844-884`, `F/edge.out`, `F/bats-new.out`

## Claim 6: "a `.git` that is not a real directory … that one included. A FULL CLONE in scratch … is NOT caught, and neither is a scratch folder that CLAUDE_CODE_TMPDIR puts inside a worktree"

**Location:** `hooks/guard-trusted-writes.py:100-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers real `git worktree add` checkouts, a clone, and a scratch folder placed inside a worktree; does not establish behavior for a bare repository.

`if d == root: return False` (`:662-663`) stops the search at the scratch folder. The clone and the scratch-inside-a-worktree cases both went from ask to none.

**Evidence:** `hooks/guard-trusted-writes.py:650-664`, `F/edge.out`

## Claim 7: "Anything that cannot be read keeps the ask" / "Any error is False: the ask stays (H2)"

**Location:** `hooks/guard-trusted-writes.py:104-106`, `:668`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers errors raised inside `_in_own_scratch` and its helpers; an unmarked session still gets no ask, as before.

`except Exception: return False` (`:691-692`) wraps the whole body, including the lazy `hashlib` import. The caller then runs `soft_gate`. The permission-denied, loop, pipe and file-as-folder cases all ask.

**Evidence:** `hooks/guard-trusted-writes.py:666-692`, `F/bats-new.out` (21, 22)

## Claim 8: "The file tools still ask, in a subagent too, outside the scratch folders above"

**Location:** `hooks/guard-trusted-writes.py:153-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers SOFT paths in a marked session; not the `.claude/` worktree exemption, which the header describes separately.

A subagent's Write of `AGENTS.md` outside scratch: ask in both guards.

**Evidence:** `F/edge.out`

## Claim 9: `_scratch_roots`: the folder is `<tmp>/claude-<uid>/s/<N>/scratchpad`, N from sha256 of the session id; the older form before 2.1.336

**Location:** `hooks/guard-trusted-writes.py:626-631`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers versions 2.1.331 to 2.1.358 in this project's records; does not establish other platforms or later releases.

Records of 2.1.336 and later use the new form; 2.1.331 to 2.1.335 use the old one. The live session `f719b991…` gives 408617057420, the folder it really uses.

**Evidence:** `hooks/guard-trusted-writes.py:634-648`, `F/formula.out`

## Claim 10: "`base` may be reached through a link …; nothing in `rest` may be one"; "<tmp> is /tmp, or CLAUDE_CODE_TMPDIR when set (inferred …)"; "hooks get CLAUDE_JOB_DIR, its own job folder"

**Location:** `hooks/guard-trusted-writes.py:623-624`, `:631-633`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the link rule and the author's saved background-session dumps, which I read but did not re-run; whether the scratchpad itself moves with CLAUDE_CODE_TMPDIR stays an inference, as the text says.

`real_root = Path(os.path.realpath(base)) / rest` (`:683`) resolves only `base`. Tests 6 and 16 pass. In both dumps CLAUDE_JOB_DIR ends in the first 8 characters of that session's id.

**Evidence:** `hooks/guard-trusted-writes.py:680-690`, `F/bats-new.out`, `F/../probe/bg/dump.jsonl`, `F/../probe/bg2/dump.jsonl`

## Claim 11: `_under_worktree` docstring

**Location:** `hooks/guard-trusted-writes.py:651-655`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regular-file, link and real-directory cases, the walk's end, and the contrast with `_verified_worktree`; a submodule's `.git` file also counts as a worktree.

Only `FileNotFoundError` is caught (`:660`); the caller catches the rest. `_verified_worktree` returns `None` on doubt, which keeps SOFT.

**Evidence:** `hooks/guard-trusted-writes.py:650-664`, `:481-525`, `F/bats-new.out` (18-20)

## Claim 12: Test titles and file comments match what the tests assert

**Location:** `test/hooks/guard-scratch-pass.bats:1-280`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 24 titles, the comments on `expect` and `expect_all`, and both "recorded pair" ids; does not establish that every asking case is tried with Edit, MultiEdit or a subagent (most are Write from the main thread only).

24 of 24 pass. Both recorded pairs match the formula (408617057420 and 197459234517).

**Evidence:** `F/bats-new.out`, `F/formula.out`

## Claim 13: Plan: "Each failing case prints the wanted and the actual answer, and the path or the caller"; the test table; the failure-mode table

**Location:** `docs/working/plan-2026-12-24-guard-pass-scratch-files.md:30-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helpers' messages and each table row's matching test; not the context-cost estimates.

The old-guard run prints, for example, `want '0 none', got '0 ask' (Write, agent '') for: …`.

**Evidence:** `F/bats-old.out`, `test/hooks/guard-scratch-pass.bats:62-78`

## Claim 14: Pre-mortem "Covered?" column, rows 1-3, 5-12, 14, 15

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:11-25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each row says the guard does; rows 10, 12 and 15 are stated as not covered, and I did not try the swap race in row 12.

- Row 10: a skill linked into scratch asks by its skill path and gets no opinion by its scratch path.
- Row 11: `cp` over a skill is ask, or deny for a subagent, in both guards.
- Row 14: in `bypassPermissions` the write to the project settings landed despite the ask.

**Evidence:** `F/edge.out`, `F/live.out`, `F/bats-new.out`

## Claim 15: "Doubled slashes are folded, then judged as the same path"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:14`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers inner and leading doubled slashes, given to the hook directly and through Claude Code 2.1.358.

Inner doubled slashes fold and pass. A path that starts with `//` is not folded by the hook and keeps its ask, which is the safe side. Real Claude Code folds it before the hook sees it, so users will not meet this. Precise version: "inner doubled slashes are folded; a leading `//` asks if a caller passes it through".

**Evidence:** `hooks/guard-trusted-writes.py:670-690`, `F/edge.out`, `F/live5.out`

## Claim 16: Row 13: "a folder git then refuses to use because it is not empty"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git worktree add` plain, with `--force`, `-f -f` and `--no-checkout`; not `git worktree move`.

All four exit 128 with "already exists".

**Evidence:** `F/edge.out`

## Claim 17: "All 37 recorded file stops now pass, and nothing else changed."

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:11`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the summary sentence; its own next sentence gives the right figure.

The 37 pass (31 and 6), but 120 answers changed, 83 more than the 37. All 120 are in the two folders. Precise version: "nothing outside the two folders changed".

**Evidence:** `F/replay.out`

## Claim 18: Table "What the hook is given"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:25-32`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the one mismatching session, both forms in the 2.1.358 program and the saved hook inputs; not whether that session's hooks got its own id, which the text leaves open.

- New form: 1,690 environment records match (the doc says about 1,650; transcripts have grown). The 7 that do not are all from session 34c110b8, whose folder carries session d04d895b's number.
- Old form: 1,254 records.
- The program holds `claude/<project>/<session id>/scratchpad or claude/s/<12 digits>/scratchpad`.
- A subagent's saved input carries the parent's `session_id`.

**Evidence:** `F/formula.out`, `F/binstr.out`, `F/../probe/a/dump.jsonl`

## Claim 19: "An agent's tool call can set none of these: they come from the Claude Code process, not from the call"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:34`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the call's own input, since only `session_id`, `transcript_path` and the environment are read; does not establish that a session cannot influence the environment through a settings file it writes, which pre-mortem row 14 states as a bounded risk.

`data.get("session_id")`, `os.environ.get("CLAUDE_CODE_TMPDIR")`, `data.get("transcript_path")` and `os.environ.get("CLAUDE_JOB_DIR")` are the only inputs (excerpts of `_scratch_roots`, `:622-648`; whole function read).

**Evidence:** `hooks/guard-trusted-writes.py:622-648`

## Claim 20: The four "Invariants" and the "What exists" bullets

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:15-19`, `:36-41`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of checks, Bash returning first, and unchanged answers elsewhere in the replay and tests; not paths absent from both.

The Bash branch ends in `defer()` (`:834`) before the file-tool branch starts (`:836`).

**Evidence:** `hooks/guard-trusted-writes.py:803-884`, `F/replay.out`

## Claim 21: Option-table facts: "6 of the 10 job folders here have none"; "changed once in the records here, at 2.1.336"; "five of the versions in these records use the old one"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:54`, `:58`, `:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this machine's records and job folders at the time of the run.

10 folders, 6 without `state.json`. Old-form versions: 2.1.331 to 2.1.335.

**Evidence:** `F/formula.out`

## Claim 22: "Claude Code folds `..` before the hook sees it, so this costs nothing"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Write on 2.1.358; not Edit, and not relative paths.

A Write to `<scratch>/a/../AGENTS.md` reached the hook as `<scratch>/AGENTS.md`.

**Evidence:** `F/live5.out` (the path itself was read from the probe's hook log)

## Claim 23a: "24 cases. On the old guard the 7 "passes" cases and the pass half of the worktree case fail; the 16 others pin what must not change."

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which cases fail on main's guard and why.

Cases 1-7 and 18 fail, each with "want '0 none', got '0 ask'". The other 16 pass.

**Evidence:** `F/bats-old.out`

## Claim 23b: "Each path is tried with Write, Edit and MultiEdit, from the main conversation and from a subagent."

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the helper each test calls; does not suggest the guard differs by tool or caller.

This was true at 0c8fab13. Commit 1ae34828 narrowed it and says so ("run the full tool and caller grid only where it can differ"), but this sentence stayed. Now `expect` is `got=$(decide Write "$2")` (`:65`), and only `expect_all` runs the grid. It covers the scratchpad and job-`tmp` pass cases, another session's scratchpad, and the job's `state.json`.

Suggested text: "The main pass cases and two ask cases are tried with …; the rest with Write from the main conversation."

**Evidence:** `test/hooks/guard-scratch-pass.bats:62-78`, commit 1ae34828

## Claim 24: Replay table

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:74-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed counts exactly and the totals as a snapshot; does not cover links or worktrees that no longer exist, as the doc says.

| | Doc | My run, about 30 minutes later |
|---|---|---|
| File writes | 4,859 | 4,941 |
| Ask to none | 120 (54 and 66) | 120 (54 and 66) |
| Real stops | 37 (31 and 6) | 37 (31 and 6) |
| Still ask | 108 | 108 |
| Shell commands | 58,560, 0 changed | 59,154, 0 changed |
| Of these, asked about | 268, 0 changed | 277, 0 changed |

The doc's arithmetic holds: 4,631 + 108 = 4,739, and 4,739 + 120 = 4,859.

**Evidence:** `F/replay.out`

## Claim 25a: Real Claude Code run: refusals in `acceptEdits`; scratch writes "stopped with the old guard and land with the new" in `bypassPermissions`

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless 2.1.358 with a fake API; not an interactive session or the installed hook.

In `acceptEdits`, own-scratch rejections go from `hook:PreToolUse` to `workingDir`. Another session's scratchpad and the project's CLAUDE.md stay `hook:PreToolUse`. In `bypassPermissions`, own scratch goes from stopped to written.

**Evidence:** `F/live.out`

## Claim 25b: "For the job folder this run shows nothing: Claude Code's own check on `.claude` paths refuses it first in that mode."

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the reason as it now reads. The conclusion (the run shows nothing about the job folder) holds in both modes; confidence is medium because "that mode" could be stretched back to `acceptEdits`.

Pass 1 inserted a sentence about `bypassPermissions` just before this one, so "that mode" now points at `bypassPermissions`. There nothing refuses the job folder: "own job tmp" is written with the old guard and with the new, because the hook's ask does not hold. That also contradicts the doc's own line 109. The refusal by `safetyCheck` is true only in `acceptEdits`.

Suggested text: "For the job folder neither mode shows anything: in `acceptEdits` Claude Code's own check on `.claude` paths refuses it first, and in `bypassPermissions` it is written with either guard."

**Evidence:** `F/live.out`, `docs/working/research-2026-12-24-guard-pass-scratch-files.md:109`

## Claim 26: The guard's ask does not hold below `.claude/` in `bypassPermissions`; stopped in `acceptEdits`, `default` and `dontAsk`; `auto` refusals are the classifier's

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:13`, `:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named targets, headless; a job's `state.json` was stopped in every mode, by Claude Code's own safety check.

Skill, project settings and job `tmp` were written although the hook answered ask. In `auto` they show `classifier:auto-mode:unavailable`.

**Evidence:** `F/live.out`, `F/live2.out`

## Claim 27: Cross-references: G2, "Repeating the count", the table of modes, the version watch, FP-034/185/193/214, H1-H3, S1, S3, S8, "Files read"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:46`, `:86-98`, `:102`, `:109-131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and matching subject; does not re-verify the cited studies' own results. I tested existence for the less common "Files read" entries only.

Paraphrased — no quote available because the claim spans many files. Each anchor exists and matches its use. The version watch is Q-492 in `docs/working/watching.md`, which does hold checks to repeat.

**Evidence:** `docs/working/research-2026-12-23-auto-approve-widening.md:105-111`, `:165`, `:239`, `docs/working/watching.md:342-355`, `docs/failure-patterns.md:177`, `:328`, `:336`, `:357`

## Claim 28: Commit 0c8fab13: behavior summary and replay figures

**Location:** commit 0c8fab13
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message and its Live-verified trailer as reproduced on HEAD, whose decision code is the same; not a run of the installed hook, which the trailer itself disclaims.

**Evidence:** `F/replay.out`, `F/live.out`

## Claim 29: Commit 1ae34828: "No change to what the guard decides"; "same results as in the commit that added the check"

**Location:** commit 1ae34828
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook diff 0c8fab13..1ae34828 and my live run; the refusal's wording did change, as the message says.

Paraphrased — no quote available because the claim is about absence: the hook diff touches only the header, two docstrings and the SUBAGENT_BASH string.

**Evidence:** `hooks/guard-trusted-writes.py:92-106`, `:310-326`, `:626-655`, `F/live.out`

## Claim 30: Commit 1ae34828: "The header, two docstrings, the subagent refusal, the README and three guides now give the same limits"

**Location:** commit 1ae34828
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement between the texts; I found no contradiction among them.

The texts agree but do not all give the same limits. The full-clone gap is in the header and `guides/bare-host-hook-wiring.md:206`, not in the README, `cc-isolated-usage.md` or `sandbox-tool-map.md`. `cc-isolated-usage.md` points to the header. No edit is needed unless the message is being rewritten anyway.

**Evidence:** `README.md:160`, `guides/bare-host-hook-wiring.md:203-208`, `guides/cc-isolated-usage.md:207-209`, `guides/sandbox-tool-map.md:44`

## Claim 31: Commit 1ae34828: "the 4 to 8 ms a soft write costs in an unmarked session"

**Location:** commit 1ae34828
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers CPU time for one scratchpad path under heavy load (load average about 48); not wall time on an idle machine.

Median CPU 53.2 ms with the old guard and 61.1 ms with the new (+7.9); minimum 46.5 and 51.7 (+5.2).

**Evidence:** `F/bench.py` (console output only, figures copied above)

## Claim 32: Commit 1ae34828: "Review pass 1 found nothing red; its reports are included"

**Location:** commit 1ae34828
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that six review files for this branch were added; "nothing red" was not checked.

My brief forbids reading `docs/reviews/`. Someone needs to read the pass 1 rubric to settle it.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-24-guard-pass-scratch-files.md` (not opened)

## Claim 33: Commit 79739d54: both folders are "given by Claude Code, so any job's folder need not pass"

**Location:** commit 79739d54
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's treatment of another job's `tmp` when CLAUDE_JOB_DIR names this one.

The hook answers ask for another job's `tmp` and gives no opinion on this job's.

**Evidence:** `F/live.out`, `F/bats-new.out` (11, 12)

---

## Claims Requiring Attention

### Incorrect
- **Claim 25b** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`): "in that mode" now reads as `bypassPermissions`, where the job-folder write lands with either guard. Name `acceptEdits`.
  - Severity: Minor (doc only) · Confidence: Medium · Legibility-target: for-author
  - Evidence: "For the job folder this run shows nothing: Claude Code's own check on `.claude` paths refuses it first in that mode."

### Stale
- **Claim 23b** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`): the full tool and caller grid now runs on only some paths, since 1ae34828.
  - Severity: Minor (overstates test coverage) · Confidence: High · Legibility-target: for-author
  - Evidence: "Each path is tried with Write, Edit and MultiEdit, from the main conversation and from a subagent."

### Mostly Accurate
- **Claim 17** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:11`): say "nothing outside the two folders changed"; 120 answers changed, not 37.
  - Severity: Minor · Confidence: High · Legibility-target: for-author
  - Evidence: "**All 37 recorded file stops now pass, and nothing else changed.**"
- **Claim 15** (`docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:14`): a leading `//` is not folded by the hook; it asks, which is safe.
  - Severity: Informational · Confidence: High · Legibility-target: for-author
  - Evidence: "Doubled slashes are folded, then judged as the same path"
- **Claim 30** (commit 1ae34828): the texts agree, but not all state the full-clone gap.
  - Severity: Informational · Confidence: Medium · Legibility-target: for-orchestrator-synthesis
  - Evidence: "now give the same limits"

### Unverifiable
- **Claim 32** (commit 1ae34828): "found nothing red" needs a reader who may open the pass 1 rubric.
  - Severity: Informational · Confidence: High · Legibility-target: for-orchestrator-synthesis
  - Evidence: "Review pass 1 found nothing red; its reports are included."

No Incorrect verdict is an invented symbol or API, so nothing belongs in the hallucination-pattern log.

The repository was not changed, and no process of mine is still running.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the code-fact-check format, returned as the final message, with a verdict for every load-bearing claim.
- Answered: yes
- Out of scope: the contents of `docs/reviews/`; re-running the background-session probes (I read their saved dumps)
- Escalate: nothing
