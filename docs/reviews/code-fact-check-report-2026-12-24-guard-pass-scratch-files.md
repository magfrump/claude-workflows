Commit: 0c8fab13

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-pass-scratch-files (feat/guard-pass-scratch-files)
**Scope:** `git diff main...HEAD` (9 files) and the two commit messages
**Checked:** 2026-12-24
**Total claims checked:** 37
**Summary:** 24 verified, 10 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

Nothing found contradicts what the guard's code does. The two Incorrect verdicts are one table cell in the pre-mortem and one test title. Every "Yes" in the pre-mortem's "Covered?" column held when I ran the hook, except part of the stated reason for family 4.

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`. Neither Incorrect verdict is a fabricated symbol or API, so the log needs no entry. (I changed nothing in the repository.)

**Provenance for `executed` claims.** `FC` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/fc1`. Times are UTC on 2026-12-24. `new_guard.py` is a copy of the hook at HEAD, and `main_guard.py` is `git show main:hooks/guard-trusted-writes.py`.

| ID | Command | cwd | Exit | Time | Output |
|---|---|---|---|---|---|
| E1 | `python3 probe.py new_guard.py` (about 75 edge cases through the real hook, temp HOME) | FC | 0 | about 21:36 | `FC/probe-new.out` |
| E2 | `bats test/hooks/guard-scratch-pass.bats` | worktree | 0 | 21:33 | `FC/bats-new.out` |
| E3 | the same suite against main's guard | `FC/oldtree` | 124 (my 110 s limit, after case 21) | about 21:34 | `FC/bats-old.out` |
| E3b | cases 22 to 24 of the same | `FC/oldtree` | 0 | about 21:40 | `FC/bats-old2.out` |
| E4 | `python3 replay.py old_guard.py new_guard.py` | FC | 0 | 21:31 to 21:36 | `FC/replay.out` |
| E5 | `python3 formula.py` (all `scratchpadDirectory` records) | FC | 0 | 21:33 | `FC/formula.out` |
| E6 | `live4.py` with old and new guard, `acceptEdits` and `bypassPermissions` | `FC/live` | 0 | 21:36 | `FC/live.out` |
| E7 | `live4.py` with the old guard, `default`, `dontAsk`, `auto` | `FC/live` | 0 | 21:37 | `FC/live-modes.out` |
| E8 | `python3 bin2.py` (search of the 2.1.358 binary) | any | 0 | about 21:42 | `FC/bin2.out` |

E4 and E5 read transcripts that keep growing, so their totals are true only as of those times.

---

## Claim 1: "`Edit` and `Write` in the session's own scratch folders pass"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers plain files in both folders; does not establish the exceptions, which the sentence leaves out.

The exceptions are files in a worktree, links out, hard links and unreadable folders. They still ask: `if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1: return False` (`hooks/guard-trusted-writes.py:671-672`, excerpt; `_in_own_scratch` continues to :687, read). A precise version adds "unless in a git worktree checked out there".

**Evidence:** `hooks/guard-trusted-writes.py:661-687`, `FC/probe-new.out`

---

## Claim 2: "Each failing case prints the wanted and actual answer, the tool, the caller and the path."

**Location:** `docs/working/plan-2026-12-24-guard-pass-scratch-files.md:30`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 23 cases that use `expect`; does not hold for the Bash case.

`expect` prints `want '$1', got '$got' ($tool, agent '$agent') for: $2`. The last case compares with a bare `[ "$(jq -r '.hookSpecificOutput.permissionDecision' <<<"$output")" = "$want" ]`, which prints none of these.

**Evidence:** `test/hooks/guard-scratch-pass.bats:62-71`, `test/hooks/guard-scratch-pass.bats:258-269`

---

## Claim 3: "Task status: complete"

**Location:** `docs/working/plan-2026-12-24-guard-pass-scratch-files.md:5`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers steps 1 to 4; does not hold for step 5.

Step 5 is "Review through pr-prep; close the brief." The review is running now, and the brief at HEAD still reads `Status: open`. The brief's criterion 11 closes it in the merging change, so this is an open item, not a defect.

**Evidence:** `docs/working/plan-2026-12-24-guard-pass-scratch-files.md:19`, `docs/working/briefs/2026-12-24-guard-pass-scratch-files.md:1`

---

## Claim 4: Families 1, 2 and 3 are covered (links to a skill, a linked scratch folder, a second hard link)

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:11-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file, folder, chained and dangling links, a link at each of 4 parts of the scratchpad path and 3 of the job path, and a hard link; does not cover a link swapped in between check and write.

All of these asked (E1). With the temp folder or config dir itself a link, both spellings passed, as row 2 says. The code is `if real_root not in real.parents: continue` (`hooks/guard-trusted-writes.py:679-680`, excerpt; function continues to :687, read).

**Evidence:** `FC/probe-new.out`, `hooks/guard-trusted-writes.py:661-687`

---

## Claim 5: "`..`, a relative path, doubled slashes | Yes: refused, or no match"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:14`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doubled-slash part, which carries the verdict; the `..` and relative-path parts are right.

- A leading `//tmp/...` asks (no match), and so do `..` and a relative path.
- An interior doubled slash is neither refused nor unmatched. `<tmp>/claude-1000//s//<N>/scratchpad/CLAUDE.md` got no opinion. So did `/./` and a trailing slash.
- The cause is `written = Path(os.path.expanduser(fp))` (`:665`), where pathlib folds the doubled slash before matching.

There is no bypass: the folded path is the same file, and it is in the folder. The precise cell is "`..` and relative: refused; doubled slashes: folded, then judged as the same path".

**Evidence:** `FC/probe-new.out` ("fam4" lines), `hooks/guard-trusted-writes.py:665`

---

## Claim 6: Family 5 is covered (worktree in scratch, directly or by a link in or out)

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers real `git worktree add` checkouts, links to a worktree or its subfolder, chained links, a link out, a worktree of a clone and a clone nested in a worktree; does not cover a worktree passed through only in the middle of a link chain.

All asked (E1). The one variant that passes is `scratch/l3 -> wt/out -> ../plain`. It writes in the plain folder, not the worktree, so the pass is correct. The code is `return not (_under_worktree(written, root) or _under_worktree(real, real_root))` (`:683-684`).

**Evidence:** `FC/probe-new.out`, `hooks/guard-trusted-writes.py:647-687`

---

## Claim 7: Families 6 to 9 (full clone not caught; other sessions and jobs, look-alikes and hard paths covered)

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a clone and a bare repository (both pass), another number, uid, case, temp folder and job, and links to hooks, settings and both global instruction files; does not establish which `CLAUDE_JOB_DIR` a nested session inherits.

Look-alikes and other folders asked, and hard targets were denied (E1). A hooks entry that links into the job's `tmp` was also denied. Hard answers come first in `main`; the new call is `if tier == "soft" and not _in_own_scratch(fp, data):` (`:876`).

**Evidence:** `FC/probe-new.out`, `hooks/guard-trusted-writes.py:822-881`

---

## Claim 8: "The file would have to be written first, into a folder git then refuses to use because it is not empty"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git worktree add` plain, `--force`, `--force --force` and `--no-checkout`, and `git worktree move`; does not cover a hand-written `.git` file.

Every `add` ended `rc 128 ... already exists`. `move` onto the folder nested the worktree inside it (`['CLAUDE.md', 'mv']`), so the earlier file stayed outside the worktree.

**Evidence:** `FC/probe-new.out` ("fam13" lines)

---

## Claim 9: Family 14 is bounded (`CLAUDE_JOB_DIR` and `CLAUDE_CODE_TMPDIR` set by project settings)

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bound itself; does not establish that the ask on the settings file stops the write in `bypassPermissions` mode, and a changed variable can still name another real job.

- Six odd `CLAUDE_JOB_DIR` values passed nothing.
- Set to another job's folder, that job's `tmp` passes, which the word "bounded" allows.
- A project's `settings.json` and `settings.local.json` both ask.
- Claim 21 shows that ask does not stop the write in `bypassPermissions`. This row does not mention that.

**Evidence:** `FC/probe-new.out` ("fam14" lines), `FC/live.out`, `hooks/guard-trusted-writes.py:642-644`

---

## Claim 10: "No family is uncovered beyond what the brief or the owner accepted (6, 10) or what the guard never covered (12)."

**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:27`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sentence against its own table; does not judge the acceptances.

Row 13 also reads "**No.**" and is missing from the list. Its reason holds (Claim 8), so the sentence should name it.

**Evidence:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:23`, `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:27`

---

## Claim 11: The replay's numbers and tables

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:11`, `docs/working/research-2026-12-24-guard-pass-scratch-files.md:72-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed calls, the stops and the unchanged shell commands; does not cover past links or worktrees in folders now gone (the doc says so).

| | Doc | My rerun (more transcripts) |
|---|---|---|
| File writes | 4,859 | 4,884 |
| Unchanged | 4,631 none, 108 ask | 4,656 none, 108 ask |
| Changed | 120 (54 job, 66 scratchpad) | 120 (54, 66) |
| Real stops | 37 (31, 6) | 37 (31, 6) |
| Shell commands | 58,560, 0 changed | 58,789, 0 changed |
| Soft shell commands | 268 | 270, all ask/ask and deny/deny |

The doc's sums agree, and the growth is only in unchanged rows. `replay.py` cuts the soft list at 300, which was not reached.

**Evidence:** `FC/replay.out`

---

## Claim 12: "about 1,650 records match, 1 does not (a resumed background session, which would keep its ask)"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:28`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the formula against every recorded path since 2.1.336; does not establish which session id that one session's hooks received.

- The formula is right: 1,664 records match over 37 sessions. All 3 folders in `/tmp/claude-1000/s/` match a transcript's session id.
- The exception is one *session* (34c110b8, on 2.1.337), not one record. I count 4 records in its own transcript and 3 in its subagents'.
- Its folder, 138577515640, is the number of session d04d895b. That is the `sessionId` its three subagent records carry.
- So "would keep its ask" holds only if the hook is given 34c110b8. Given d04d895b, the formula matches and the write passes.

**Evidence:** `FC/formula.out`

---

## Claim 13: The layout up to 2.1.335, and "The 2.1.358 program still names both forms"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:29`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this project's records and the binary's text; does not establish that 2.1.358 ever creates the old folder.

There are 1,254 old-form records, all from 2.1.331 to 2.1.335, and the new form starts at 2.1.336. The binary holds `claude/<project>/<session id>/scratchpad or claude/s/<12 digits>/scratchpad`.

**Evidence:** `FC/formula.out`, `FC/bin2.out`

---

## Claim 14: A subagent's hook call carries the parent's `session_id`, and a background session's hooks get `CLAUDE_JOB_DIR`

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:27`, `docs/working/research-2026-12-24-guard-pass-scratch-files.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the author's saved probe output, which I read and did not rerun; does not cover a session started from inside a job.

- `probe/a/dump.jsonl`: the call with `"agent_id": "a5df489288acc0c45"` has the parent's `eab3fa3c-...` as its session id.
- `probe/bg/dump.jsonl`: `CLAUDE_JOB_DIR` is `.../cfg/jobs/969bb11c`, and `bg.sh` does not set it.

**Evidence:** `FC/../probe/a/dump.jsonl`, `FC/../probe/bg/dump.jsonl`, `FC/../probe/bg.sh`

---

## Claim 15: "`CLAUDE_CODE_TMPDIR` replaces `/tmp`, and reaches the hook ... that the scratchpad moves with it is inferred"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:30`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the variable reaching the hook, the other temp folder moving, and the inference being labelled; does not establish where the scratchpad goes.

`probe/bg2/dump.jsonl` shows the variable, and `CLAUDE_CODE_CHILD_NOTES_DIR` under the new folder. No probe recorded a `scratchpadDirectory`. See Claims 20 and 30.

**Evidence:** `FC/../probe/bg2/dump.jsonl`

---

## Claim 16: "The hook is not told the scratchpad path directly | No such field or variable in the saved input"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers all input fields and the saved variables; does not rule out a variable whose name lacks `CLAUDE` and `TMP`.

`dump.py` keeps only variables where `"CLAUDE" in k or "TMP" in k or k in("HOME","PWD")`.

**Evidence:** `FC/../probe/dump.py`, `FC/../probe/a/dump.jsonl`

---

## Claim 17: The invariants (hard first, Bash never reaches the new code, unreadable keeps the ask, a tool call sets none of the inputs)

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:34-41`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `main`'s order and the probed errors; does not cover changes to the refusal's wording, which did change for subagents.

The Bash branch ends in `defer()`, which is `sys.exit(0)`. `_in_own_scratch` has one caller, `:876`. An unsearchable folder, a loop, a NUL byte, an over-long name and a lone surrogate all asked.

**Evidence:** `hooks/guard-trusted-writes.py:788-881`, `FC/probe-new.out`, `FC/replay.out`

---

## Claim 18: "6 of the 10 job folders here have none", "five of the versions in these records use the old one", "changed once ... at 2.1.336"

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:54-62`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this machine's folders and records today; does not cover other projects.

Ten job folders exist, and `state.json` is in four (paraphrased — no quote available because the claim is about directory layout). The old form appears in 2.1.331 to 2.1.335, five versions.

**Evidence:** `FC/formula.out`, `/home/node/.claude/jobs/`

---

## Claim 19: "24 cases. On the old guard the 7 "passes" cases and the pass half of the worktree case fail; the 16 others pin what must not change."

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pass and fail on both guards; does not establish that each title matches its body (Claim 34).

On the new guard `1..24` are all ok (E2). On main's guard, cases 1 to 7 and 18 fail and the rest pass (E3, E3b). Case 18 fails at `expect '0 none' "$JOBTMP/d/setup.sh"`, the pass half.

**Evidence:** `FC/bats-new.out`, `FC/bats-old.out`, `FC/bats-old2.out`

---

## Claim 20: "With the new one the hook no longer refuses them, and another session's scratchpad and a project's `CLAUDE.md` still are."

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's part in `acceptEdits`; does not establish that a scratch write lands in that mode.

The sentence is true. It leaves out that Claude Code itself still refused both own-scratch writes in that run: `own scratch, instruction-file name | {'decision': 'reject', 'reasonCode': 'workingDir'}`. The doc states the same limit for the job folder but not for the scratchpad.

A `bypassPermissions` run gives the stronger result the doc could cite. Both own-scratch writes are `stopped` with the old guard and `written` with the new.

**Evidence:** `FC/live.out`

---

## Claim 21: The ask does not hold below `.claude/` in `bypassPermissions`; it held in `acceptEdits`, `default` and `dontAsk`; `auto` recorded the classifier

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:13`, `docs/working/research-2026-12-24-guard-pass-scratch-files.md:109`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headless 2.1.358 with a fake API; does not cover interactive sessions or `auto` with a working classifier.

- `bypassPermissions`: the hook answered ask, yet the installed skill, project settings and job `tmp` were `written`. The project's `CLAUDE.md` was `stopped`.
- The three other modes stopped all of them.
- `auto` recorded `classifier:auto-mode:unavailable`.
- A job's `state.json` was stopped even in `bypassPermissions`, by Claude Code's own `safetyCheck`.

**Evidence:** `FC/live.out`, `FC/live-modes.out`

---

## Claim 22: "The earlier finding that a hook's ask prompts in every mode (2.1.357) was measured on shell commands only."

**Location:** `docs/working/research-2026-12-24-guard-pass-scratch-files.md:109`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a search for the source; does not say the finding is wrong.

The sentence cites no document. A search of the working docs dated 2026-12-20 to 24, the questions archive and the roadmap found no statement of it (paraphrased — no quote available because the claim covers absence of matching grep results). A link to the source would settle it.

**Evidence:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md:189`

---

## Claim 23: "do not ask, whatever the file's name, unless it is in a git worktree checked out there"

**Location:** `guides/bare-host-hook-wiring.md:203-207`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main rule, the clone sentence and the fail-safe on moved folders; does not hold for links.

A worktree is not the only exception. A link out of scratch, a second hard link and an unreadable folder also ask, and a link to a global hook is denied (E1). The pointer to the header's "Scratch" paragraph covers these.

**Evidence:** `FC/probe-new.out`, `hooks/guard-trusted-writes.py:92-105`

---

## Claim 24: "Neither is asked about an Edit or Write in the session's own scratch folders, unless a git worktree is checked out there"

**Location:** `guides/cc-isolated-usage.md:207-209`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both callers; does not state the condition exactly.

Read literally, one worktree in scratch brings the ask back for every scratch file. The ask is only for files inside the worktree: with `$JOBTMP/d/wt2` checked out, `$JOBTMP/d/setup.sh` still passes (case 18). A precise version is "unless the file is in a git worktree checked out there". `research...md:102` has the same phrase ("unless a worktree is there").

**Evidence:** `test/hooks/guard-scratch-pass.bats:201-216`, `FC/bats-new.out`

---

## Claim 25: "in the session's scratchpad, where the guard does not ask about a Write; under `$TMPDIR` it can, if the file is named ..."

**Location:** `guides/sandbox-tool-map.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a new plain prose file, the case the row advises; does not cover a worktree or link in the scratchpad.

Policy-like names passed in the scratchpad and asked elsewhere under the temp folder (E1, E2). The names and folders listed match `_is_soft_parts` (`:452-465`), except `managed-settings.json`, which the row also left out before.

**Evidence:** `FC/bats-new.out`, `hooks/guard-trusted-writes.py:450-465`

---

## Claim 26: Header, "Scratch": own folders get no opinion, derived from Claude Code's input, others keep the ask, HARD decided first

**Location:** `hooks/guard-trusted-writes.py:92-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sentence up to "still denied"; does not establish that a session cannot change its own environment.

`_scratch_roots(data)` reads `session_id`, `transcript_path`, `CLAUDE_CODE_TMPDIR` and `CLAUDE_JOB_DIR`, and is never given the judged path. Links to hooks, settings and both global `CLAUDE.md` files were denied.

**Evidence:** `hooks/guard-trusted-writes.py:621-645`, `hooks/guard-trusted-writes.py:845-877`, `FC/probe-new.out`

---

## Claim 27: Header, "Scratch": the path conditions, the worktree rule, the uncaught full clone, and "Anything that cannot be read keeps the ask"

**Location:** `hooks/guard-trusted-writes.py:97-105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every stated condition; does not cover repositories above the scratch folder, which the search does not reach.

- A `.git` that is a file, link, dangling link or pipe asks. One that is a directory passes, at the scratch folder itself too.
- "as written" accepts two spellings: the temp folder or config dir as set, and its resolved form (`for root in (base / rest, real_root):`, `:681`).
- A `.git` file one folder above the scratchpad has no effect, which matches "that one included".

**Evidence:** `FC/probe-new.out`, `hooks/guard-trusted-writes.py:647-687`

---

## Claim 28: "Keep that file in this session's scratchpad, not named CLAUDE.md, ...: anywhere else a Write to such a path can ask too."

**Location:** `hooks/guard-trusted-writes.py:318-322`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether following the advice works; does not hold literally for the job's own `tmp`.

The advice works: a plain name in the scratchpad never asks. "Anywhere else" is slightly too wide, since this job's own `tmp` does not ask either. The name rule is also stricter than the guard now needs in the scratchpad.

**Evidence:** `FC/bats-new.out` (case 3), `FC/probe-new.out`

---

## Claim 29: "`base` may be reached through a link (macOS's /tmp); nothing in `rest` may be one."

**Location:** `hooks/guard-trusted-writes.py:622-623`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a link at every component of `rest` in the new layout and the job folder; the old layout was read, not run.

Seven placements all asked. A linked base passed by both spellings. The function resolves only the base: `real_root = Path(os.path.realpath(base)) / rest` (`:678`).

**Evidence:** `FC/probe-new.out` ("fam2" lines), `hooks/guard-trusted-writes.py:675-685`

---

## Claim 30: "Measured on Claude Code 2.1.358 ...: the scratch folder is <tmp>/claude-<uid>/s/<N>/scratchpad ... <tmp> is CLAUDE_CODE_TMPDIR, or /tmp."

**Location:** `hooks/guard-trusted-writes.py:625-631`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the formula, the old layout, the version boundary, the project folder and `CLAUDE_JOB_DIR`; does not establish the `CLAUDE_CODE_TMPDIR` part.

Everything matches the records (Claims 12 to 14) except that the docstring puts `<tmp> is CLAUDE_CODE_TMPDIR` under "Measured". The research doc says it is inferred (`:30`).

The live run gives weak evidence the other way. With the variable set, Claude Code refused the computed folder with `workingDir`, not as its own scratchpad. The scratchpad feature may simply be off in those probes, since none recorded a `scratchpadDirectory`. If the inference is wrong the asks stay, so it fails safe. Adding "(inferred)" would fix it.

**Evidence:** `FC/formula.out`, `FC/live.out`, `docs/working/research-2026-12-24-guard-pass-scratch-files.md:30`

---

## Claim 31: `_under_worktree` docstring

**Location:** `hooks/guard-trusted-writes.py:648-650`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both the return value and the errors; does not cover a repository above `root`.

The loop catches only `FileNotFoundError`. A `PermissionError` or `NotADirectoryError` goes up to `_in_own_scratch`, which returns False. A path that never meets `root` returns True.

**Evidence:** `hooks/guard-trusted-writes.py:647-659`, `FC/probe-new.out`

---

## Claim 32: "Called only for a SOFT path. Any error is False: the ask stays (H2)."

**Location:** `hooks/guard-trusted-writes.py:662-663`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `Exception`; the ask itself still depends on the session being marked or its marker unreadable.

The whole body is inside `try: ... except Exception: return False`. `realpath` hides an unreadable folder, but the next `os.lstat(real)` raises on it, so it asked. The observer is the user, through `soft_gate`. A new file, not only an existing plain one, also returns True, as the inline comment says.

**Evidence:** `hooks/guard-trusted-writes.py:661-687`, `hooks/guard-trusted-writes.py:876`, `FC/probe-new.out`

---

## Claim 33: "A real session id and the scratch folder number Claude Code 2.1.358 gave it: a recorded pair"

**Location:** `test/hooks/guard-scratch-pass.bats:17-20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the main pair and the "other session" pair; does not make them independent of the formula, which fits both.

The folder `/tmp/claude-1000/s/408617057420` exists and is session f719b991's. 197459234517 is session 8006093c's.

**Evidence:** `FC/formula.out` (last lines)

---

## Claim 34: "a session id that is empty or holds odd characters passes nothing"

**Location:** `test/hooks/guard-scratch-pass.bats:139`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "empty" half, which carries the verdict; the "odd characters" half is tested and true.

The body sets only `SESSION="$SID/../x"`. No case sends an empty id. If one did, `expect '0 ask'` would fail: with an empty id the guard gives no opinion on any soft path, a real skill included, because `taint_state` begins `if not sid: return False, None`. Main does the same, so the behaviour is not new. Drop "empty or" from the title, or add a case with the true answer.

**Evidence:** `test/hooks/guard-scratch-pass.bats:139-144`, `FC/probe-new.out` ("empty sid" lines)

---

## Claim 35: The other 23 test titles and the file header

**Location:** `test/hooks/guard-scratch-pass.bats:3-9`, `test/hooks/guard-scratch-pass.bats:78-269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each title against its assertions; two cases use a stand-in for the thing named.

- Case 19 ("a worktree checked out as the scratch folder itself") writes a `.git` file by hand. Case 18 uses real `git worktree add`.
- Case 24 checks the decision only, not the message, whose wording this branch changed.

**Evidence:** `test/hooks/guard-scratch-pass.bats:78-269`, `FC/bats-new.out`

---

## Claim 36: Commit 0c8fab13 (behaviour, replay numbers, `Live-verified:`)

**Location:** commit 0c8fab13
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message as worded; does not establish that a scratch write lands in `acceptEdits` (Claim 20).

The replay numbers reproduce (Claim 11). My live run gave the trailer's result: own scratchpad no longer `hook:PreToolUse`, the other two still. The trailer says "the hook stops refusing", which is exact, and it admits the hook was not run as installed.

**Evidence:** `FC/replay.out`, `FC/live.out`

---

## Claim 37: Commit 79739d54 (the chosen design; "the scratchpad's folder rule was measured, not documented")

**Location:** commit 79739d54
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the design as built and the fail-safe; does not check Claude Code's public documentation (no web in this review).

A wrong number asks (E1, "fam8 other number"), so a changed rule brings the asks back.

**Evidence:** `hooks/guard-trusted-writes.py:621-645`, `FC/probe-new.out`

---

## Claims Requiring Attention

All are Severity Low (documentation or test wording) and Legibility-target `for-author`. Confidence is as given in each claim.

### Incorrect
- **Claim 5** (`docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:14`): interior doubled slashes are folded and pass, not "refused, or no match". No bypass.
- **Claim 34** (`test/hooks/guard-scratch-pass.bats:139`): the title says "empty", which no case tests. With an empty id the guard gives no opinion at all.

### Mostly Accurate
- **Claim 30** (`hooks/guard-trusted-writes.py:625-631`): "Measured" covers the `CLAUDE_CODE_TMPDIR` part, which was inferred.
- **Claim 20** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:82`): say that Claude Code itself still refused the scratchpad writes in that run (`workingDir`), or cite a `bypassPermissions` run, where they land.
- **Claim 12** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:28`): one session (7 records) does not match, not one record. Whether it keeps its ask is not known.
- **Claim 24** (`guides/cc-isolated-usage.md:207-209`): should read "unless the file is in a git worktree checked out there".
- **Claim 23** (`guides/bare-host-hook-wiring.md:203-207`): links, hard links and unreadable folders ask too.
- **Claim 1** (`README.md:160`): leaves out the worktree exception.
- **Claim 28** (`hooks/guard-trusted-writes.py:318-322`): "anywhere else" is too wide; the job's own `tmp` does not ask.
- **Claim 10** (`docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:27`): the list of uncovered families leaves out 13.
- **Claim 2** (`docs/working/plan-2026-12-24-guard-pass-scratch-files.md:30`): the Bash case prints no detail on failure.
- **Claim 3** (`docs/working/plan-2026-12-24-guard-pass-scratch-files.md:5`): "complete" while step 5 (review, close the brief) is open.

### Unverifiable
- **Claim 22** (`docs/working/research-2026-12-24-guard-pass-scratch-files.md:109`): the "earlier finding" on 2.1.357 has no citation, and I could not find it.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the code-fact-check format, returned as the final message, with a verdict for every load-bearing claim.
- Answered: yes
- Out of scope: Claude Code's public documentation (no web); the author's two `--bg` probes and the subagent probe were read from saved output, not rerun
- Escalate: nothing. No probe is still running and the worktree is unchanged.
