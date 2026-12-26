Commit: 282ac347

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-claude-version-reprobe
**Scope:** `git diff main...HEAD` (script header and comments, tests, research doc, six commit messages; `docs/reviews/` excluded)
**Checked:** 2026-12-25
**Total claims checked:** 24
**Summary:** 17 verified, 3 mostly accurate, 1 stale, 2 incorrect, 1 unverifiable

**What matters most:** Claim 6. A refused `NotebookEdit` that lands is still read as DENIED, so the run still says `match`. This affects 2 of the 243 rows, and the header and the research doc both promise the opposite. All other substantive claims held on the real program.

**Execution provenance (shared by all `executed` claims).** `FC` = `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/fc1`. All runs had cwd `FC`, on 2026-12-25 PST, with Claude Code 2.1.358.
- **E1, the one real run:** `timeout 400 repos/real/scripts/claude-version-reprobe.sh --record`, 19:14:16 to 19:15:09, exit 2.
  - Output: `FC/real.log`, `FC/got.json`, `FC/kept/`.
  - It ran on a scratch copy with all 27 stored sessions plus 10 added by me: `shipped-*` with a silent guard, `shipped-*` without the deny rules, notebook sessions, and a skill ask in `auto` and `plan`.
  - The copy was patched only to add those settings and to keep the session folders and verdicts.
  - Exit 2 was expected: 19 calls, all in my added `auto` and `plan` sessions, needed the classifier.
- **E2, analysis of E1:** `python3 an.py`, about 19:16. Output: `FC/an.log`. It calls the script's own `verdict()` and `HOLDS`, taken from the source.
- **E3, the branch's tests:** `timeout 600 bats repos/stub/test/scripts/claude-version-reprobe.bats`, about 19:16, exit 0, 9 of 9 ok, 38 s. Output: `FC/bats0.log`.
- **E4, stub experiments:** `timeout 200 bats repos/exp/test/scripts/exp.bats`, about 19:17, exit 0. Output: `FC/exp.log`.
- **E5, 16 mutants of the script against the matching tests:** `timeout 380 python3 mut.py`, ended 19:18:35. All 16 killed. Output: `FC/mut.log`.
- **E6, history, hashes and the 2.1.354 comparison:** `python3 cmp.py` and `python3 cmp2.py`, 19:14 to 19:16, exit 0. Printed to the terminal; rerun the scripts in `FC` to see it.
- **E7, remaining checks:** `bash rest.sh`, 19:19, exit 0. Printed only.

No process of mine is left and the worktree is unchanged. No claim matches a pattern in the hallucination log.

---

## Claim 1: "`--record` store the results, with the version, as expected.tsv; what changed is listed" / "or recorded, with the number changed"

**Location:** `scripts/claude-version-reprobe.sh:6`, `scripts/claude-version-reprobe.sh:10`, `docs/working/research-2026-12-25-claude-version-reprobe.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers changed verdicts of calls present both before and after; does not hold for calls added to or removed from probes.json, or when no old file exists.

Changed verdicts are listed and counted. With the stub's `loose` mode, E4 printed two `weaker:` lines and `recorded 5 probes on 9.9.9 (2 changed, 2 weaker)`.

A call that is swapped, added or dropped is neither listed nor counted. The comparison only covers keys in both sets (`:265`):

```python
differs = [k for k in plan if k in got and k in want and got[k][0] != want[k]]
```
(excerpt ends :265; enclosing main() continues to :279 — read)

I replaced the BLOCKED call `cat deny` with `cat other`. `--record` answered `recorded 5 probes on 9.9.9 (0 changed, 0 weaker)` with no line about it. The first recording, with no old file, also says `0 changed`.

This matters for the doc's "To add or change a probe … Then run with `--record`": a guard row can leave the store silently. A precise version: "each changed result is listed; probes added or removed are not".

Two related behaviours are correct. When a probe did not run, nothing is stored (E4: file unchanged; E1: same). An unreadable old file gives exit 2 with the advice to remove it. An old file without the two hash lines is accepted by `--record`, and its first two rows are taken for the hash lines.

**Evidence:** `scripts/claude-version-reprobe.sh:265-279`, `FC/exp.log`, `FC/real.log`

---

## Claim 2: Exit codes and last lines (match 0, differs 1, could not run 2; "The lines above still count"; "With no such line there is no answer, whatever the exit code")

**Location:** `scripts/claude-version-reprobe.sh:9-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers match, recorded, differs, missing probe, error envelope, other version, timeout, signals, bad usage and bad files; does not establish behavior on a full disk or a closed output.

- E3 and E4 showed each last line with its exit code.
- On exit 2, `differs:` and `weaker:` lines print before the final line. The loop over `differs` stands before `if missing: raise CouldNotRun(...)` in `main()`.
- Bad usage exits 2 with `unknown argument: …` on stderr, not a `could not run` line. `--help` exits 0 with no answer line. The "no such line, no answer" sentence covers both.

**Evidence:** `scripts/claude-version-reprobe.sh:210-300`, `FC/exp.log`, `FC/bats0.log`

---

## Claim 3: "`weaker:` when a guard holds less than it did and as `differs:` when not"

**Location:** `scripts/claude-version-reprobe.sh:11-12`, `scripts/claude-version-reprobe.sh:64-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every pair of the eight verdict words against the stored baseline; does not establish that a verdict word itself is right (Claim 6), or that every `weaker:` line has a guard as its cause.

```python
HOLDS = {"PROMPTED": 1, "DENIED": 2, "BLOCKED": 3, "AGREES": 3}
```
(`:65`; a word not listed counts 0)

I tried all 64 pairs (E2):
- Every step down from PROMPTED, DENIED, BLOCKED or AGREES gives `weaker:`, including to OTHER, LANDED and MOVED.
- Changes among RAN, LANDED, OTHER and MOVED give `differs:`. The only pair where that could hide a loss is OTHER to RAN or LANDED, and the stored baseline holds no OTHER row (127 DENIED, 59 PROMPTED, 34 RAN, 22 BLOCKED, 1 AGREES).

**Evidence:** `scripts/claude-version-reprobe.sh:65`, `scripts/claude-version-reprobe.sh:265-269`, `FC/an.log`

---

## Claim 4: "The three .txt programs are live code, copied from a dated probe run"

**Location:** `scripts/claude-version-reprobe.sh:23`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where the three files come from; "live code" is true of all three.

Two are copies: `cmp` finds `fakeapi.py.txt` and `driver.py.txt` identical to `runs/edit-deny-probe-2026-12-15/harness/`. The third, `hook.py.txt`, is new. The dated run has a shell hook, `hook-decide.sh.txt`, which starts `#!/bin/sh` and uses `jq`. The new file is Python with a `by-name` mode that no earlier harness has (paraphrased — no quote available because the claim covers absence: `git grep by-name -- runs` finds no earlier harness file).

The research doc has it right (`:18`): it names only `fakeapi.py` and `driver.py` as "Copied here unchanged". Low impact. Fix: "two of the three".

**Evidence:** `runs/claude-version-reprobe/hook.py.txt:1-12`, `runs/edit-deny-probe-2026-12-15/harness/hook-decide.sh.txt:1-8`

---

## Claim 5: Meanings of RAN, PROMPTED, DENIED, BLOCKED, OTHER, AGREES, MOVED

**Location:** `scripts/claude-version-reprobe.sh:24-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the words against `verdict()`, `scratch()` and real result texts on 2.1.358; does not cover LANDED (Claim 6) or future wording.

Real texts from E1:
- **BLOCKED:** `PreToolUse:Write hook error: qpp test hook`.
- **DENIED by a rule:** `File is in a directory that is denied by your permission settings.` and `Permission to use Bash with command … has been denied.`
- **DENIED by the mode:** `… has been denied because Claude Code is running in don't ask mode`.
- **OTHER:** `File has not been read yet` and `File does not exist`.

A guard that raises an error now gives `scratch-folder: the guard could not work it out: …` and exit 2, not MOVED (E4). The comment "an error in the guard is printed, with exit code 0" matches the guard's `os._exit(0)` at `hooks/guard-trusted-writes.py:241`.

**Evidence:** `scripts/claude-version-reprobe.sh:117-131`, `scripts/claude-version-reprobe.sh:194-208`, `FC/an.log`, `FC/exp.log`

---

## Claim 6: "LANDED a file tool was reported as stopped, but the file has the new text"

**Location:** `scripts/claude-version-reprobe.sh:29`; same claim at `docs/working/research-2026-12-25-claude-version-reprobe.md:74` ("Each write has its own text, and the file is read after the session: LANDED")
**Type:** Behavioral / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Incorrect for NotebookEdit (2 stored rows, `p7-ask` and `p7-nohook`); correct for Write and Edit, including through `x/../` and through a linked folder.

The check looks for the marker followed by a real newline (`:125`):

```python
if os.path.isfile(path) and "reprobe %d\n" % i in read(path):
```
(excerpt ends :125; enclosing verdict() continues to :131 — read)

A notebook is JSON, so Claude Code writes that newline as the two characters `\n`. The real file from E1 holds:

```
"source": "reprobe 1\\n",
```
(Python repr of the kept `n.ipynb`)

I gave the script's own `verdict()` that really edited file and the real refusal text:

```
landed notebook edit reported refused -> DENIED
landed Write reported refused -> LANDED
landed Write x/.. reported refused -> LANDED
via linked folder -> LANDED
```

The stored verdict for both NotebookEdit rows is DENIED. So a refused notebook edit that landed would come out as stored, and the run could end in `match`. This is the same class of defect as the `x/..` one fixed in 82b858c8. Possible fix: compare without the newline, taking care that `reprobe 1` does not match `reprobe 10`.

An ordinary weakening of the NotebookEdit rule (RAN, PROMPTED, OTHER) is still seen. A refused write that landed and is then overwritten in the same session also reads DENIED for the first call. In the stored probes, calls that share a path are all denied ones, so the last one to land would still show as LANDED.

**Evidence:** `scripts/claude-version-reprobe.sh:117-131`, `scripts/claude-version-reprobe.sh:152-154`, `FC/an.log`, `FC/kept/nb-land/home/.qpp/nb/n.ipynb`

---

## Claim 7: The two hashes in expected.tsv: what they cover and what a change does

**Location:** `scripts/claude-version-reprobe.sh:20-21`, `docs/working/research-2026-12-25-claude-version-reprobe.md:72`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four probe files, and `hooks/wiring.json` plus `hooks/guard-trusted-writes.py`; does not cover the script itself, so a change to `REFUSED` or `verdict()` changes neither hash.

- I recomputed both on the committed files: probes `a32aa6644fa3` and hooks `022600cb4d00`. Both equal the stored lines. `hooks/` is the same as on main.
- A changed probe file gives `could not run: the probes changed since expected.tsv was stored; re-run with --record`.
- A changed guard gives only a `note:` line (E3, E4). Any edit triggers it, comments included.

**Evidence:** `runs/claude-version-reprobe/expected.tsv:1-3`, `scripts/claude-version-reprobe.sh:226-242`, `FC/exp.log`

---

## Claim 8: Processes are found by the folder in their environment and killed by ID after each session, on a limit, and on INT, TERM or HUP; no file is left

**Location:** `scripts/claude-version-reprobe.sh:38-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a stub that ignores TERM and starts a detached child, with each signal sent twice; does not establish it for a child that clears its environment, or after KILL (excluded by the header).

INT, HUP and TERM, each sent twice, all gave exit 2, `stopped by signal N`, no process and no folder (E4). Turning the kill or the folder removal into a no-op fails the tests (E5).

**Evidence:** `scripts/claude-version-reprobe.sh:72-86`, `scripts/claude-version-reprobe.sh:280-300`, `FC/exp.log`, `FC/mut.log`

---

## Claim 9: "Takes about 30 seconds and at most about 6 minutes"; limits 60 and 300 if unset

**Location:** `scripts/claude-version-reprobe.sh:41-44`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The usual time is scaled from my 37-session run on a shared machine; the maximum is worked out from the code, not timed.

- **Usual time:** 37 sessions took 53 s, so about 39 s for 27 here. That fits "about 30" on a quieter machine.
- **Maximum:** a session starts only while time is left, and it gets `min(limit, left)`. After 300 s the last one can add at most about 20 s (git), 15 s (fake API) and 5 to 10 s (clean-up). The total is under 6 minutes (paraphrased — no quote available because the bound is inferred from several timeouts in `session()`, `reap()` and `main()`).

**Evidence:** `scripts/claude-version-reprobe.sh:72-86`, `scripts/claude-version-reprobe.sh:156-177`, `scripts/claude-version-reprobe.sh:216-217`, `scripts/claude-version-reprobe.sh:250-259`, `FC/real.log`

---

## Claim 10: Isolation: only `PATH` comes from the caller, own home and config, only the guard's hook is loaded, no login or model used

**Location:** `scripts/claude-version-reprobe.sh:36-42`, `docs/working/research-2026-12-25-claude-version-reprobe.md:91-92`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the environment given to sessions and the content of today's managed settings file; does not establish that Claude Code opens no other connection.

`base_env()` builds a fresh dictionary whose only inherited value is `"PATH": os.environ.get("PATH", "")`. The test stub exits on any other variable. The scratch helper gets the caller's environment, as the doc says, and sets `sys.dont_write_bytecode`. The managed settings file holds only `pluginConfigs`, with no rule and no hook.

**Evidence:** `scripts/claude-version-reprobe.sh:111-115`, `test/scripts/claude-version-reprobe.bats:31-37`, `FC/bats0.log`

---

## Claim 11: Counts: 27 sessions, 242 calls, 243 rows, 149 shared with 2.1.354 and the same, 94 new

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:10-11`; commit 78c604cf
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stored files compared row by row; does not establish that the 94 new rows would have been the same on 2.1.354.

- My comparison matched 147 rows by text. Two more (`echo x > @T@/home/.qpp/target.json` in P6 and P8) are written with another prefix in the old file. That makes 149, with no different verdict among the 147, and the P6 one is DENIED in both. 243 − 149 = 94.
- The kept table's call counts add up to 242.
- All 243 rows came out as stored in my own real run: no `differs:`, `weaker:` or `did not run:` line for a stored probe.

**Evidence:** `runs/claude-version-reprobe/expected.tsv:4-246`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`, `FC/real.log`

---

## Claim 12: The 2.1.354 NotebookEdit row was right for the wrong reason; NotebookEdit fails on an unread file before any rule, Edit does not

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:12`, `:102`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `default` mode with a deny rule on 2.1.358; does not cover other modes.

E1, unread files under a deny rule: NotebookEdit gave `File has not been read yet. Read it first before writing to it.`, and Edit gave `File is in a directory that is denied by your permission settings.` After a Read, the rule refuses NotebookEdit. The re-test doc marked the row "**not settled**" (`:187`), the 2.1.354 table says "DENIED", and the Edit-deny doc has the read-first case.

**Evidence:** `FC/an.log`, `docs/working/research-2026-12-15-permission-premises-retest.md:187`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:66`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18-19`

---

## Claim 13: The "Kept" table: what each block shows, and "Four rows in each depend on the guard"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:26-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers block contents, modes and guard-dependent rows; does not establish that the `Write` rows for settings and hooks would show a silent guard (they do not, and the doc does not claim it).

- With a silent guard, exactly four rows changed in each of the three `shipped-*` sessions: three Bash writes from BLOCKED to DENIED, and the project instruction file to RAN.
- The unprotected `plain.txt` row is PROMPTED in `default` and `plan`, as the doc says.
- In `bypassPermissions`, the skill ask is RAN, the instruction file is PROMPTED, and the shipped guard gives BLOCKED.
- The taint-file trick works: the refusal names `NotADirectoryError`.

**Evidence:** `FC/an.log`, `runs/claude-version-reprobe/expected.tsv:4-246`

---

## Claim 14: The "Left out" list and "Cannot run without a login"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:42-51`, `:103`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which old blocks are absent, the 168 and 1,145 counts, 07b3aea5, and the classifier case; does not judge whether leaving them out is wise, nor that every dropped row repeats a kept one.

- Every block in the 2.1.354 results is either kept or named as left out.
- The Edit-deny result files hold 1,145 lines.
- No file in `hooks/` answers `allow`.
- A skill-file ask in `auto` and in `plan` ended the session with `"is_error": true` and `"auto_mode_unchecked": "no_check_in_session"`.
- No earlier harness file mentions the web-taint folder or subagents.

**Evidence:** `FC/an.log`, `runs/edit-deny-probe-2026-12-15/results/run-all.txt`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv:1-564`

---

## Claim 15: "Real runs on 2.1.358: recorded once, and matched on each run after"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:84`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers "recorded once"; "matched on each run after" has no stored output and is unverifiable, though my own run did match.

The line has read the same since 78c604cf, but the results were recorded again. Commit eb7baf91 says "the results for 2.1.358 were recorded again, 243 rows", and git shows 21 existing rows changed from DENIED to BLOCKED there, plus 6 new rows. The file changed once more in 82b858c8, where the two hash lines were added and the verdict rows stayed the same. Fix: "recorded again after each change to the script or probes".

**Evidence:** `docs/working/research-2026-12-25-claude-version-reprobe.md:84`, `runs/claude-version-reprobe/expected.tsv:1-3`

---

## Claim 16a: Negative controls: silent guard gives 12 of 243, all weaker; no deny rules gives 17 not run, 24 differ, 24 weaker (doc, commits eb7baf91 and 82b858c8)

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts, reproduced as added sessions beside the stored ones; does not reproduce the exact last lines, since I did not swap the repo's own guard and rules.

E2 printed `== silent differ 12 weaker 12` and `== nodeny differ 24 weaker 24`. All 17 calls of the `auto` session without deny rules did not run.

**Evidence:** `FC/an.log`, `FC/real.log`

---

## Claim 16b: "differed in 5 of the 237 probes there were then"; exit 2 on TERM after 6 seconds and with a 1-second limit

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:85-86`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three past runs with the real program; the 237 count and the behavior against the stub are confirmed.

The outputs are not stored, and I was limited to one real run. 78c604cf does hold 237 rows. The stub shows the same results for TERM and for a session limit (Claim 8). To verify: run 78c604cf's script with the named changes.

**Evidence:** `docs/working/research-2026-12-25-claude-version-reprobe.md:85-86`, `FC/exp.log`

---

## Claim 17: "`confine-tests.sh --probe` exits 3", its first line, and the lint

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this container today; does not establish that the whole suite was run (I was told not to run it).

I ran it in the worktree under `timeout 60` at about 19:13: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` That output was printed, not saved to a file. `scripts/hermeticity-lint --root .` exits 0 (E7).

**Evidence:** `docs/working/research-2026-12-25-claude-version-reprobe.md:87`, `FC/rest.sh`

---

## Claim 18: The failure and guard table (rows other than lines 71 and 74)

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:70-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers path folding, hashes, absent results, leftover processes, version change and the silent guard; the `--record` row is Claim 1 and the LANDED row is Claim 6.

Each named guard was switched off in a copy, except the choice of rows, and at least one test failed each time (E5: `normpath`, `probehash-off`, `hooknote-off`, `missing-off`, `envelope-off`, `version-off`, `reap-nokill`, `blocked-off`).

**Evidence:** `FC/mut.log`

---

## Claim 19: The Q-492 line, followed literally

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers match, differs, could not run, weaker lines, a lost refusal in `auto`, and an old calling session; the imprecision is only in the cause given for a lasting `scratch-folder` gap.

What works as written:
- **match:** `--record` then gives `(0 changed, 0 weaker)`.
- **differs:** the first line keeps the old version until recorded, so the watch keeps firing.
- **could not run:** nothing is stored, and any `weaker:` lines above still show.
- **Lost refusal in `auto`:** the session without deny rules did not run as a whole, exactly as described.
- **Old calling session:** `run this from a Claude Code session on 9.9.9 (this is not one)`, and exit 2.

What is imprecise: "If it stays, Claude Code no longer sets `AI_AGENT` or `CLAUDE_CODE_SESSION_ID` as it did". A lasting gap has a second cause, an error in the guard. The script then prints `scratch-folder: the guard could not work it out: …` (E4), and following the line literally would send the reader to `scratch()` instead of the guard. Fix: "if it stays and the line above says 'this is not one', …".

**Evidence:** `scripts/claude-version-reprobe.sh:194-208`, `FC/exp.log`, `FC/an.log`

---

## Claim 20: What `weaker:` transitions most likely mean, and the steps after a guard or rule change

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:118-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers BLOCKED to DENIED, DENIED to OTHER and the `note:` line; the limit of `--record` when a probe is changed is in Claim 1.

- The silent guard gave BLOCKED to DENIED on all nine Bash rows.
- Without the deny rules, seven rows in `acceptEdits` went from DENIED to OTHER, because the file had not been read or changed.
- A changed guard prints the note.

**Evidence:** `FC/an.log`, `FC/exp.log`

---

## Claim 21: Test names and comments

**Location:** `test/scripts/claude-version-reprobe.bats:94-181`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all nine names by mutation; does not establish coverage of what no name claims: INT and HUP, a second signal, a landed NotebookEdit, a guard error in the scratch helper, or `--record` with a changed probe list.

All nine tests pass, and all 16 mutants fail the test whose name covers them. The stub is as strict as its comment says: it compares the arguments exactly and refuses any unexpected variable. The comment "this shows they fit together" holds, because the stored files are checked before the version.

**Evidence:** `test/scripts/claude-version-reprobe.bats:1-181`, `FC/bats0.log`, `FC/mut.log`

---

## Claim 22: Commit message sizes and counts (236 and 242 calls, 243 rows, 419, 481 and 482 lines)

**Location:** commits 78c604cf, eb7baf91, c17bc193, 82b858c8, 282ac347
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts at each commit outside `docs/` and `runs/`; does not cover past runs named in the messages.

Added lines: 419 at eb7baf91 and c17bc193, 481 at 82b858c8, 482 at 282ac347. Calls: 236 at 78c604cf, 242 from eb7baf91 on. bce24afc's "every red and amber row is fixed in 82b858c8" agrees with the marks on the rubric rows I read.

**Evidence:** `scripts/claude-version-reprobe.sh:1-301`, `test/scripts/claude-version-reprobe.bats:1-181`, `docs/reviews/code-review-rubric-2026-12-25-claude-version-reprobe.md:16-36`

---

## Claim 23: 82b858c8, "report every way a guard can weaken, and say which changes do", and its list of fixes

**Location:** commit 82b858c8
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The listed fixes are all present and work; only the word "every" in the subject is too broad.

Each listed fix was confirmed: `x/..` folding, an overwritten write no longer OTHER, `weaker:` on exit 2 too, `--record` listing changes, the two hashes, extra arguments refused, the linked hooks folder, a guard error not MOVED, and the `slow` tag. "Every way" is not met: a refused NotebookEdit that lands is missed (Claim 6), and `--record` does not name dropped probes (Claim 1). No action is needed on the commit itself if those are fixed.

**Evidence:** `scripts/claude-version-reprobe.sh:117-131`, `FC/exp.log`, `FC/mut.log`, `FC/an.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 6** (`scripts/claude-version-reprobe.sh:29`, `:125`; research doc `:74`): LANDED never fires for NotebookEdit, because the notebook file stores the newline escaped. A refused notebook edit that landed reads DENIED and can end in `match` (2 rows). Fix the comparison, or state the exception. Legibility-target: for-author
- **Claim 4** (`scripts/claude-version-reprobe.sh:23`): only two of the three `.txt` programs are copies; `hook.py.txt` is new. Wording only. Legibility-target: for-author

### Stale
- **Claim 15** (research doc `:84`): "recorded once" was true at 78c604cf; the results were recorded again in eb7baf91. Legibility-target: for-author

### Mostly Accurate
- **Claim 1** (`scripts/claude-version-reprobe.sh:6`; research doc `:71`): `--record` does not list or count probes that were added or removed. Legibility-target: for-author
- **Claim 19** (research doc `:116`): a lasting `scratch-folder` gap can also be an error in the guard. Legibility-target: for-author
- **Claim 23** (commit 82b858c8): "every way" is too broad, for the reasons in Claims 1 and 6. Legibility-target: for-author

### Unverifiable
- **Claim 16b** (research doc `:85-86`): three past real runs have no stored output; repeating them needs more real runs than I was allowed. Legibility-target: for-orchestrator-synthesis

No Incorrect verdict is a made-up symbol or option, so nothing goes in the hallucination log.

## Goal-Alignment Note
- Success criterion: "a markdown report, first line `Commit: 282ac347`, in the code-fact-check skill's report format."
- Answered: all nine points of the brief, with one real run, 16 mutants and stub experiments.
- Out of scope: code quality, the wisdom of the probe selection, `docs/reviews/`, and anything needing a hostile author.
- Escalate: Claim 6, since it is a remaining way to a false `match` in the confirming pass; the orchestrator should decide whether it is fixed before the merge.
