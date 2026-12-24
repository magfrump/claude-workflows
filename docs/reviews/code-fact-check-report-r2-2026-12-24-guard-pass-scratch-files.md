Commit: 3dd981f9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-pass-scratch-files
**Scope:** `git diff main...HEAD` (comments, docstrings, guides, working docs, test titles, 4 commit messages); `docs/reviews/` not read, as instructed, so the hallucination-pattern log was not consulted
**Checked:** 2026-12-24
**Total claims checked:** 32
**Summary:** 26 verified, 4 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

**Execution provenance.** All runs were on 2026-12-24 UTC. Outputs are in `F2` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/f2/`. `old` is main's guard and `new` is HEAD's; both were compared byte for byte.

| Key | Command (cwd F2 unless said) | Exit | Time | Output |
|---|---|---|---|---|
| X1 | `bats new/test/hooks/guard-scratch-pass.bats` | 0 | ~21:53 | `F2/bats-new.log` |
| X2 | `bats old/test/hooks/guard-scratch-pass.bats` | 1 (expected) | ~21:53 | `F2/bats-old.log` |
| X3 | `python3 rp/replay.py old/hooks/guard-trusted-writes.py new/hooks/guard-trusted-writes.py` (2 workers) | 0 | 21:52 to 22:03 | `F2/replay.log` |
| X4 | cwd `F2/pr`: `python3 live4.py <guard> <mode>`; old in 5 modes, new in `acceptEdits` and `bypassPermissions` | 0 each | from 21:53 | `F2/live-<guard>-<mode>.log`, `.hook.log` |
| X5 | `python3 edge.py` (own old/new probes) | 0 | 21:56 | `F2/edge.log` |
| X6 | `python3 edge2.py` | exit code not captured; all 4 cases printed | 21:57 | `F2/edge2.log` |
| X7 | `python3 scan2.py` (Claude Code's own `scratchpadDirectory` records) | exit code not captured; output complete | ~21:55 | `F2/scan2.log` |
| X8 | cwd `F2/pr`: `python3 live5.py` (new guard, a `..` path) | exit code not captured; claude rc 0 | ~21:57 | `F2/live5.log`; the hook log was only printed |

X3 and X7 read transcripts that keep growing, so their totals are true as of the run.

---

## Claim 1: "`Edit` and `Write` in the session's own scratch folders pass, except in a git worktree there"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft names in both folders and a worktree there; does not establish that Claude Code itself allows the write, or the link and hard-link exceptions the line omits.

`if tier == "soft" and not _in_own_scratch(fp, data):` (`hooks/guard-trusted-writes.py:881`).

**Evidence:** `hooks/guard-trusted-writes.py:881`, X1, X5

## Claim 2: "Each failing case prints the wanted and the actual answer, and the path or the caller"

**Location:** `docs/working/plan-2026-12-24-guard-pass-scratch-files.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8 failures seen on the old guard and the Bash case by reading; does not establish output for a setup failure.

Example line: `want '0 none', got '0 ask' (Write, agent '') for: …/scratchpad/CLAUDE.md`.

**Evidence:** X2, `test/hooks/guard-scratch-pass.bats:65-78`

## Claim 3: "Threat model, from constraint S1: the guard defends against honest slips and against web text that steers an agent, not against a deliberately hostile session"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:7`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what S1 says; does not establish that the threat model is the wrong one.

S1 says only "Gates defend against honest slips by a same-uid loop, not a deliberately hostile one" (`docs/constraints.md:15`). The "web text" half comes from the guard's own purpose line: "stop untrusted content ingested this session from reaching TRUSTED-POLICY files" (`hooks/guard-trusted-writes.py:5-6`). Precise version: "from constraint S1 and the guard's stated purpose".

**Evidence:** `docs/constraints.md:15`, `hooks/guard-trusted-writes.py:5-6`

## Claim 4: Pre-mortem "Covered?" column, rows 1 to 12, 14 and 15, and the closing sentence

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:11-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows 1 to 9 by run and rows 10 to 12, 14 and 15 by reading; does not establish that the list of families is complete, or that Claude Code loads planted files (row 10).

- **Rows 1 to 9:** each behaves as stated. `claude-<uid>` as a link asks, while a linked temp or config dir passes. A doubled slash passes. A clone passes, and so does a scratch folder that `CLAUDE_CODE_TMPDIR` puts inside a worktree.
- **Row 7:** the "may inherit that job" caveat fits the saved probe, where a hand-set `CLAUDE_JOB_DIR` reached a child session's hooks.
- **Row 14:** `if job.parent in [d / "jobs" for d in GLOBAL_DIRS]:` (`hooks/guard-trusted-writes.py:646`). A write to project settings in `bypassPermissions` mode did land despite the ask.

**Evidence:** `hooks/guard-trusted-writes.py:622-692`, X1, X4, X5

## Claim 5: "The file would have to be written first, into a folder git then refuses to use because it is not empty"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git worktree add`, plain and `--force`; does not establish `git worktree move` or a hand-made `.git` file.

Both forms exited 128 with "already exists".

**Evidence:** X5

## Claim 6: "All 37 recorded file stops now pass, and nothing else changed", with the replay table

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:11`, `:74-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this project's transcripts with the job folder supplied for two sessions; does not establish what links or worktrees in deleted scratch folders would have done, as the doc says.

- 120 calls go from ask to no opinion (54 in job `tmp`, 66 in the scratchpad), and 108 still ask.
- The stops are 31 and 6.
- No shell command changed.
- Totals have grown since the doc: 4,941 file calls (doc 4,859), 59,154 commands (58,560), 277 soft (268). All the figures about change match.

**Evidence:** X3

## Claim 7: The table "What the hook is given"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:25-32`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number rule, record counts, version boundary, saved hook inputs and program text; does not establish that the scratchpad follows `CLAUDE_CODE_TMPDIR` (the doc marks that inferred) or the "3 live sessions" history.

- **New layout:** 1,693 records match. 4 records from 1 session, of kind `bg`, do not.
- **Old layout:** 1,254 records, all from 2.1.331 to 2.1.335. The new layout starts at 2.1.336.
- **2.1.358 program text:** "`claude/<project>/<session id>/scratchpad or claude/s/<12 digits>/scratchpad`".
- **Saved dumps:** the subagent call has the parent's `session_id`. The `--bg` hooks have `CLAUDE_JOB_DIR` = `…/cfg/jobs/<id>`. No field or variable holds the scratchpad path.

**Evidence:** X7, `…/2026-12-24-guard-pass-scratch-files/probe/{a,bg,bg2}/dump.jsonl`

## Claim 8: "6 of the 10 job folders here have none"; "five of the versions in these records use the old one"; "It has changed once in the records here, at 2.1.336"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:54-62`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this machine's job folders and transcripts today; does not establish the rule on other hosts.

A listing shows 10 job folders, 4 with `state.json` (paraphrased — no quote available because the claim is about directory layout).

**Evidence:** X7

## Claim 9: "A path with `..` … Claude Code folds `..` before the hook sees it"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:62-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one Write on 2.1.358; does not establish Edit or relative paths.

A Write to `scratchpad/a/../CLAUDE.md` reached the hook as `scratchpad/CLAUDE.md`.

**Evidence:** X8

## Claim 10a: "24 cases. On the old guard the 7 "passes" cases and the pass half of the worktree case fail; the 16 others pin what must not change"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pass and fail on both guards; does not establish that each case would catch every regression.

Old guard: cases 1 to 7 and 18 fail, 16 pass. New guard: 24 of 24 pass.

**Evidence:** X1, X2

## Claim 10b: "Each path is tried with Write, Edit and MultiEdit, from the main conversation and from a subagent"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which helper each case calls; does not suggest the guard differs by tool (X5 shows all six combinations pass on a scratchpad path).

Most cases call `expect`, described as "a Write from the main thread" (`test/hooks/guard-scratch-pass.bats:62`). Only four cases use the full grid (`expect_all`): the scratchpad names, the job `tmp` names, another session's folder, and `state.json`. Commit 1ae34828 made this change ("run the full tool and caller grid only where it can differ") and the research sentence was not updated.

**Evidence:** `test/hooks/guard-scratch-pass.bats:62-78`, commit 1ae34828

## Claim 11a: Live run: in `acceptEdits` the old guard refuses the session's scratchpad and the new one does not (Claude Code then does); other places are still refused; in `bypassPermissions` the scratchpad writes stop with old and land with new

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless Write calls from the main thread with a fake API; does not establish interactive prompts, or the guard as the installed hook.

In `acceptEdits`, own scratch goes from `hook:PreToolUse` (old) to `workingDir` (new). Another session's scratchpad and the project instruction file stay `hook:PreToolUse` in both.

**Evidence:** X4

## Claim 11b: "For the job folder this run shows nothing: Claude Code's own check on `.claude` paths refuses it first in that mode"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium (the run is clear; which mode "that mode" means is the only doubt)
**Verification mode:** executed
**Scope:** Covers the reason given for the job folder; does not refute the conclusion that the run gives no evidence for the job folder.

The sentence directly follows the one about `bypassPermissions`, so "that mode" reads as that one. There nothing refuses the job write: it is **written** with both guards (`own job tmp | {'decision': 'accept', 'reasonType': 'mode'}`), even though the old guard answered "ask". The `safetyCheck` refusal happens in `acceptEdits`. As written, the sentence also contradicts the doc's own line 109. Precise version: "in `acceptEdits` Claude Code's own check refuses it; in `bypassPermissions` it lands with either guard".

**Evidence:** X4 (`F2/live-old-bypassPermissions.log`, `F2/live-new-bypassPermissions.log`, `F2/live-old-acceptEdits.log`)

## Claim 12: "the guard's ask does not always hold below a `.claude/` folder", with the per-mode results

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:13`, `:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless Write in five modes; does not establish interactive behavior or `auto` with a working classifier.

- **`bypassPermissions`, old guard:** the hook answered "ask", yet the installed skill, project settings and job `tmp` were written. The project instruction file was stopped.
- **`acceptEdits`, `default`, `dontAsk`:** all stopped.
- **`auto`:** refusals below `.claude/` were `classifier:auto-mode:unavailable`, except the job's `state.json`. That one is refused by Claude Code's `safetyCheck` in every mode, `bypassPermissions` included.
- **Earlier finding:** it was measured on "three harmless commands" on 2.1.357, as the doc says.

**Evidence:** X4, `docs/working/research-2026-12-23-auto-approve-widening.md:104-111`

## Claim 13: Prior-failure summaries (FP-034, FP-185, FP-193, FP-214) and the references to G2, "Repeating the count" and the version watch

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:91-111`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and gist; does not establish the full history behind each entry.

FP-214, for example: "raised-permissionerror-before-any-tier-was-decided-so-it-exited-1-and-a-hard-tier-write-ran" (`docs/failure-patterns.md:357`).

**Evidence:** `docs/failure-patterns.md:177`, `:328`, `:336`, `:357`; `docs/working/research-2026-12-23-auto-approve-widening.md:165`, `:239`; `docs/working/watching.md:551`

## Claim 14: "do not ask, whatever the file's name, unless it is in a git worktree checked out there; a link that leaves the folder, or a file the guard cannot check, asks too"

**Location:** `guides/bare-host-hook-wiring.md:203-208`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers links out of both folders; does not affect the rest of the bullet (worktree, full clone, "the asks come back"), which holds.

Two link cases do not ask:
- A link to a global hook or the global instruction file is **denied**.
- A link in the scratchpad with an ordinary name, leading to an ordinary file, gets **no opinion**, as before this branch.

Precise version: "a policy-like path that leaves the folder by a link asks as before (a link to a global hook is still denied)".

**Evidence:** X5, X6, `hooks/guard-trusted-writes.py:560-619`

## Claim 15: "Neither is asked about an Edit or Write in the session's own scratch folders, unless the file is in a git worktree checked out there (conditions: the guard's header, "Scratch")"

**Location:** `guides/cc-isolated-usage.md:207-210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main thread and subagent; the link and hard-link exceptions are only in the header it points to.

All six tool and caller combinations go from ask to no opinion.

**Evidence:** X5

## Claim 16: "not below a folder named `.claude`, `skills`, `memories`, `commands` or `agents`: a command that names such a path can be refused again, and outside the scratchpad the Write can ask too"

**Location:** `guides/sandbox-tool-map.md:44`, `hooks/guard-trusted-writes.py:320-324`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reasons given for the name limits; following the advice is safe either way, and `git commit -F <scratchpad file>` gets no opinion.

- **Second half:** true. Outside scratch, `AGENTS.md` and an extensionless file under `skills/` ask, and `notes.md` does not.
- **First half:** true for the instruction-file names, `*.mdc` and `.claude`. It is not true for a plain `skills`, `memories`, `commands` or `agents` folder. The Bash rule matches those only below `.claude`: `r"\.claude/(skills|memories|commands|agents)"` (`hooks/guard-trusted-writes.py:757`). A subagent command that writes and names `scratchpad/skills/x/SKILL.md` or `scratchpad/agents/a.txt` got no opinion.

So inside the scratchpad neither reason applies to those four folder names.

**Evidence:** X5, `hooks/guard-trusted-writes.py:756-775`

## Claim 17: "a SOFT path in this session's own scratch folder, or in the `tmp/` of the job folder that CLAUDE_JOB_DIR names … gets no opinion … never from the path it judges; another session's folder and the rest of `jobs/` keep the ask"

**Location:** `hooks/guard-trusted-writes.py:92-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which folders pass and where they come from; does not establish that `CLAUDE_JOB_DIR` is always this session's own job (it can be inherited).

`_scratch_roots(data)` reads only `session_id`, `transcript_path` and two environment variables (`hooks/guard-trusted-writes.py:634-648`).

**Evidence:** X1, X5

## Claim 18: "HARD is decided first, so a link from scratch to a hook is still denied. The path must be absolute, hold no `..`, and be inside the folder both as written and with links resolved, and an existing file must be a regular one with one name"

**Location:** `hooks/guard-trusted-writes.py:96-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed condition; does not cover a link swapped in after the check.

`if not written.is_absolute() or ".." in written.parts:` (`:671`); `if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:` (`:676`).

**Evidence:** `hooks/guard-trusted-writes.py:666-692`, X1, X5

## Claim 19: "a `.git` that is not a real directory, in a folder between the file and the scratch folder, that one included. A FULL CLONE in scratch … is NOT caught, and neither is a scratch folder that CLAUDE_CODE_TMPDIR puts inside a worktree"

**Location:** `hooks/guard-trusted-writes.py:100-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers real and hand-made `.git` files, a linked `.git`, a clone, and scratch inside a worktree; does not cover submodules in a clone.

Both stated gaps reproduce as "no opinion". A clone inside a worktree in scratch still asks.

**Evidence:** X1, X5

## Claim 20: "Anything that cannot be read keeps the ask, and so does a Claude Code release that moves or renames these folders"

**Location:** `hooks/guard-trusted-writes.py:104-106`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unsearchable folders, link loops, a file used as a folder, and an unreadable taint marker; does not mean the file's own contents are read (an existing mode-000 file passes, judged by `lstat` alone).

`except Exception: return False` (`:691-692`) leaves the call to `soft_gate`. A path that matches neither rule also returns False (`:690`).

**Evidence:** X1, X5, X6

## Claim 21: "The file tools still ask, in a subagent too, outside the scratch folders above"

**Location:** `hooks/guard-trusted-writes.py:153-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers soft paths in a marked session; does not establish that the ask stops the write in every permission mode (Claim 12).

A subagent's Write to `AGENTS.md` outside scratch asks; `subagent_bash` is passed only from the Bash branch (`:828-833`).

**Evidence:** X5

## Claim 22: "`base` may be reached through a link (macOS's /tmp); nothing in `rest` may be one"

**Location:** `hooks/guard-trusted-writes.py:623-624`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a linked temp dir, config dir, `claude-<uid>`, `scratchpad` and `tmp`; not run on macOS.

`real_root = Path(os.path.realpath(base)) / rest` (`:683`) resolves only `base`.

**Evidence:** X1, X5

## Claim 23: The folder rule in the `_scratch_roots` docstring (number, old layout, `<project>` "also names the transcript's folder", `<tmp>`, `CLAUDE_JOB_DIR`)

**Location:** `hooks/guard-trusted-writes.py:626-633`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the default `/tmp` and this project's records; the `CLAUDE_CODE_TMPDIR` part is marked inferred, and the evidence supports exactly that (another folder, `CLAUDE_CODE_CHILD_NOTES_DIR`, moved).

The code matches: `int.from_bytes(hashlib.sha256(sid.encode()).digest()[:8], "big") % 10**12` (`:638`). All 1,254 old-layout records have `<project>` = `-workspace`, the transcript folder's name.

**Evidence:** X7, `…/probe/bg2/dump.jsonl`

## Claim 24: `_under_worktree` docstring

**Location:** `hooks/guard-trusted-writes.py:651-655`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the walk, the error contract and the contrast with `_verified_worktree`; does not establish use outside its one caller.

Only `except FileNotFoundError` is caught (`:660`); other errors reach the caller's `except Exception` (`:691`). `_verified_worktree` returns None on any error, which keeps the blanket rule (`:524-525`).

**Evidence:** `hooks/guard-trusted-writes.py:481-525`, `:650-692`, X1

## Claim 25: `_in_own_scratch` docstring and inline comments ("Called only for a SOFT path. Any error is False"; "still a link here: a loop"; "only a SOFT write needs it")

**Location:** `hooks/guard-trusted-writes.py:637`, `:667-679`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the single call site and error handling; it also runs for soft paths in unmarked sessions.

The only call is `if tier == "soft" and not _in_own_scratch(fp, data):` (`:881`).

**Evidence:** `hooks/guard-trusted-writes.py:881`, X1

## Claim 26: Test comment "A real session id and the scratch folder number Claude Code 2.1.358 gave it: a recorded pair", and the second pair

**Location:** `test/hooks/guard-scratch-pass.bats:17-20`, `:112`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both pairs appear in Claude Code's own records; the exact version per session was not isolated.

`f719b991…` has 47 records with 408617057420, and `8006093c…` has 118 with 197459234517 (paraphrased — no quote available because the figures are counts over transcript records).

**Evidence:** `F2/scan3.py` (reads transcripts; its output was printed, not saved)

## Claim 27: Titles of the other 23 tests against their assertions

**Location:** `test/hooks/guard-scratch-pass.bats:85-280`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers title against assertion; does not establish full tool and caller coverage (Claim 10b).

Each title's outcome is what the case asserts, and "judged as before" holds, since the Bash case passes on both guards.

**Evidence:** X1, X2

## Claim 28: "a CLAUDE_JOB_DIR that is unset or not a job of the config dir passes nothing"

**Location:** `test/hooks/guard-scratch-pass.bats:163`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word "unset"; the other values in the list match the title.

The case exports an **empty** value (`for d in "" …; do export CLAUDE_JOB_DIR="$d"`) and never unsets it. The hook treats both alike (`os.environ.get("CLAUDE_JOB_DIR") or "."`, `:645`), and a run with it really unset also asks. Precise title: "empty".

**Evidence:** X6, `hooks/guard-trusted-writes.py:645`

## Claim 29: Commit 79739d54 ("both given by Claude Code, so any job's folder need not pass")

**Location:** commit 79739d54
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism; not the merit of the design choice.

See Claims 17 and 23.

**Evidence:** X5, X7

## Claim 30: Commit 0c8fab13 (behavior, replay numbers, `Live-verified` trailer)

**Location:** commit 0c8fab13
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the results as reproduced at HEAD; does not establish the commit's own runs.

The replay and the live results reproduce (Claims 6 and 11a).

**Evidence:** X3, X4

## Claims Requiring Attention

### Incorrect
- **Claim 11b** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`): "refuses it first in that mode" reads as `bypassPermissions`, where the job write lands with both guards. Name `acceptEdits`, and say that in `bypassPermissions` it lands either way.

### Stale
- **Claim 10b** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`): only four cases still run the full tool and caller grid since 1ae34828; the rest use a main-thread Write.

### Mostly Accurate
- **Claim 3** (`docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:7`): S1 does not mention web text; credit the guard's purpose line too.
- **Claim 14** (`guides/bare-host-hook-wiring.md:203-208`): some links out of the folder are denied or get no opinion, not asked.
- **Claim 16** (`guides/sandbox-tool-map.md:44`, `hooks/guard-trusted-writes.py:320-324`): a command naming a plain `skills`, `memories`, `commands` or `agents` folder in the scratchpad is not refused; only one below `.claude` is.
- **Claim 28** (`test/hooks/guard-scratch-pass.bats:163`): the case tests an empty value, not an unset one.

### Unverifiable
- None among the numbered claims.

## Findings in the shared format

| Claim | Severity | Location | Evidence, verbatim | Confidence | Legibility-target |
|---|---|---|---|---|---|
| 11b | Medium (wrong reason in a doc; guard unaffected) | `docs/working/research-2026-12-24-guard-pass-scratch-files.md:82` | "Claude Code's own check on `.claude` paths refuses it first in that mode" | Medium | for-author |
| 10b | Low | `docs/working/research-2026-12-24-guard-pass-scratch-files.md:71` | "Each path is tried with Write, Edit and MultiEdit" | High | for-author |
| 16 | Low | `hooks/guard-trusted-writes.py:322-323` | "a command that names such a path can be refused " / "again" | High | for-author |
| 14 | Low | `guides/bare-host-hook-wiring.md:203-208` | "a link that leaves the folder, or a file the guard cannot" / "check, asks too" | High | for-author |
| 3 | Low | `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:7` | "Threat model, from constraint S1" | High | for-author |
| 28 | Low | `test/hooks/guard-scratch-pass.bats:163` | "a CLAUDE_JOB_DIR that is unset" | High | for-author |

**Note on numbering:** 30 claim numbers, with 10 and 11 split in two, give 32 verdicts.

**Not given a numbered verdict:**
- Commit 1ae34828: "No change to what the guard decides" holds. Its hook diff touches only the header, docstrings and refusal text. "4 to 8 ms" was not measured.
- Commit 3dd981f9: adds one comma, as it says.
- The plan's line-count and context-cost estimates.

No fabricated symbols or APIs were found, so nothing needs adding to the hallucination log. My probes have stopped, and the worktree is clean.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the code-fact-check format, returned as the final message, with a verdict for every load-bearing claim.
- Answered: yes
- Out of scope: `docs/reviews/`, code quality, interactive prompts, `auto` mode with a working classifier
- Escalate: nothing. All six findings are wording fixes; no claim about what the guard allows or stops in its header, docstrings or replay table was refuted. Fixing Claim 16 edits a string in the hook, so that commit needs its `Live-verified:` trailer.
