# Research: one command that re-probes a new Claude Code version

- **Goal**: One command tells the dev cycle whether a new Claude Code version still handles this repo's permission rules and write guard as last measured.
- **Problem framing**: What the repo believes about its guards goes stale with every update, and each re-check has cost a build loop. Considered and discarded: "read the changelog and re-run only what it names" (2.1.355 to 2.1.357 list only "Bug fixes and reliability improvements", which rules nothing out).
- **Project state**: this branch delivers the script, its tests and the stored results for 2.1.358 · the step left over from the 2.1.354 re-run · not blocked (cite: docs/working/briefs/2026-12-25-claude-version-reprobe.md)
- **Task status**: complete

## Summary

1. `scripts/claude-version-reprobe.sh` runs 27 sessions with 245 tool calls, and one check of the calling session's scratch folder, in about 30 seconds. It uses no model, quota or login. [observed]
2. **Nothing differs from 2.1.354 on 2.1.358** in the 149 calls both runs share, so no guard is weaker there. The other 97 rows are new, so 2.1.358 is their first measurement. [observed]
3. **One old result was right for the wrong reason.** The 2.1.354 table counts a `NotebookEdit` in the re-test's P7 block as refused by the `Edit` rule. Claude Code had in fact said "File has not been read yet". The new probe reads the notebook first, and the rule does refuse it. The Edit-deny harness had already shown this with a read first, so nothing that was built on it changes.
4. A headless session on the fake API gets no scratch folder, so that one row looks at the session that runs the script. It counts only when that session is on the version under test.

## What exists

- `runs/probe-rerun-2-1-354-2026-12-22/`: harness, tools and 564 expected verdicts. Re-running it takes an agent: files come from three places, and paths are edited by hand. [observed]
- `runs/edit-deny-probe-2026-12-15/harness/`: `fakeapi.py` and `driver.py`, the same as the re-test's. Copied here unchanged. [observed]
- `hooks/guard-trusted-writes.py`: `_scratch_roots` works out the scratch folder from the session id. [observed]
- `scripts/cc-mod-check.sh`: run at each image build and before each session start, it checks that planted mods are refused. [observed: its header]

## Which probes are kept, and why

The test is whether this repo relies on the answer today.

| Kept | What it shows | Calls |
|---|---|---|
| P0 | The stub shell is what runs. If not, nothing else is issued | 1 |
| P1 (five of eight) | A Bash deny rule beats a hook's ask and allow; an ask prompts | 5 |
| P2, silent hook | Quote and backslash spellings of a denied command | 9 |
| P3, no hook | Which shell constructs an allow rule does not cover | 8 |
| P4d (three of four) | An `Edit` deny binds the Write tool, also when a hook asks | 3 |
| P5, P6, P7 | `Edit` and `Read` denies against shell spellings, `..`, `//`, `Edit`, `NotebookEdit` | 41 |
| P8, hook asks | An `Edit` deny on a shell write while a hook asks | 9 |
| P9, no hook; P10, `//` deny | Writers and spellings of a denied path; `//` is the form of the shipped rules below the config folder | 75 |
| `mode-*` (new) | In each of the six modes: does a hook's deny hold, a deny rule, and a hook's ask. In `default` and `plan` a write is asked about without a hook too, and in `dontAsk` it is refused, so there the ask row says nothing about the hook; P1 shows the ask for `default`. The hook is a stand-in, so the guard's code plays no part | 40 |
| `shipped-*` (new) | The rules and guard of `hooks/wiring.json` against their own targets, with the hooks folder a link as in the image, in `acceptEdits`, `auto` and `bypassPermissions`. Five rows in each depend on the guard: three it refuses before a rule does, and a `Write` and an `Edit` of a project's instruction file, which no rule covers | 54 |
| `scratch-folder` (new) | The session's scratch folder is where the guard expects it | 1 |

`mode-bypassPermissions` holds one of the two additions to the version watch: the ask on a skill file still does nothing there (RAN), and on a root instruction file it holds (PROMPTED). In that mode the guard now refuses where it would have asked, so the row that matters more is the hook's deny, which holds. `shipped-bypassPermissions` shows the guard itself doing it.

**Left out:**
- Every `*-realhook` row and the corpus of 168 calls: they test the auto-approve hook, removed at 07b3aea5.
- Rows for a hook that answers `allow` (P2, P3, P4c, P4d, P8, P9), except P1's: no hook here answers `allow` any more. P4a and P4b, whose only point was that hook.
- P1 with a hook's allow and no deny rule, P1's project-tier twins, P8 without a hook or without the deny rule, P9 without the deny, without the allow rules, and with a silent hook, and P10's `~/` form: each repeats a kept row or was a one-time control.
- The mod probes: `scripts/cc-mod-check.sh` covers them.
- The two `cr-*` stand-ins (which code-review skill loads): not about a guard.
- The rest of the Edit-deny harness (more link shapes, three layouts, 1,145 output lines). Much of it is Claude Code's own matching of `Edit` rules, which the guard's tests cannot cover. `shipped-*` keeps its core and one link, the hooks folder; the other shapes are not re-probed.
- The hook that marks a session after a web read, and calls by subagents: never measured by the earlier harnesses either, so there was nothing to keep. A `match` says nothing about them. The first can be probed with a hook on `Read` that writes a marker, if a reason comes up.

**Cannot run without a login, so not included:** whether the ask holds in `auto` or `plan` for a file below `.claude/`. The classifier that decides there runs on the server, and the session ends with an error. The interactive screen is not covered either.

## Choices

No choice had three viable options left after the constraints, so divergent design did not run.
- The scratch row looks at the calling session, since no fake session has the folder. On a session that is older than the installed version it counts as not run: an old session says nothing about the new version (H2: a gate fails closed and says what it did not check).
- Bash wrapper around one Python program: the work is JSON, processes and signals.
- Leftover processes are found by the temp folder in their environment. Process groups were not enough: a child can start its own.
- Only text that names a refusal counts as DENIED. The old harness took any error. The 2026-12-15 re-test noted that for the notebook row, and the 2.1.354 table lost the note.
- A hook's refusal has its own word, BLOCKED. The first review showed why: with the guard taken out, a deny rule refused the same calls, and every row still matched.
- To make the guard ask without a web fetch, each `shipped-*` session has a plain file where the guard's web-taint folder should be. The guard cannot read its marker then, and treats the session as tainted.
- The fake API, driver and test hook live in `runs/claude-version-reprobe/`, beside the probe data they serve.

## Plan (as carried out)

Steps: 1 probe list from the stored inputs · 2 script · 3 tests with a stub `claude` · 4 real run, stored results, comparison with 2.1.354 · 5 review. Order: `[1, 2] → 3 → 4 → 5`. No enforcement file changes, so no pre-mortem.

| Failure to prevent | Guard |
|---|---|
| A refused write to `x/../file` lands unseen, as there is no folder `x` | The path is folded before the file is read, as Claude Code does |
| A weaker guard is recorded as the new normal | `--record` lists what it changes, and counts it in the last line |
| A change to the probes, the guard or the rules is blamed on the version | `expected.tsv` holds a hash of the probe files, which must fit, and one of the guard and the rules, which gives a note |
| A probe that did not run passes for a match | Absent results are listed and exit 2; tests for a skipped call, an error envelope and a hung session |
| A refused write that landed counts as refused | Each write has its own text, and the file is read after the session: LANDED |
| A stopped run leaves processes | Tests with a stub that ignores TERM and starts a detached child |
| The version changes during the run | Each session's own version must be the one printed at the start |
| The repo's guard changes and it looks like a version change | Only `shipped-*` and `scratch-folder` load it, and the header says so |
| The guard goes silent and a deny rule hides it | BLOCKED apart from DENIED, and two rows in each `shipped-*` session that only the guard minds |

**Rollback:** revert this branch's merge commit. Nothing calls the script but the watch line below, and nothing is installed.

## Checks made

- Real runs on 2.1.358: recorded again after each change to the probes or the file's form, and matched on each run after. [observed]
- Negative controls with the real program: a copy of the probes with two deny rules and one hook taken out differed in 5 of the 237 probes there were then (an earlier form of the script; today a changed probe list gives `could not run`). A copy of the repo with a guard that answers nothing gave `differs (15 of 246 probes, 15 weaker)`. A copy without the shipped deny rules gave `could not run: 18 of 246 probes did not run (24 of the rest differ, 24 weaker)`: the 18 are the whole `auto` session. A copy without the one Bash rule on the credentials file gave 2 weaker rows and the same `auto` session. [observed]
- Stopped by TERM after 6 seconds, and run with a 1-second limit per session: both exit 2, with no process or folder left. [observed]
- `scripts/confine-tests.sh --probe` exits 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the tests ran unconfined, with `scripts/run-tests.sh` and the hermeticity lint.

## Invariants

- No real settings, home or login is used: in every session, home, config and temp folders are inside the run's own folder, and only `PATH` is taken from the caller. The helper behind the scratch row does get the caller's environment, since it needs the caller's temp folder. A managed settings file of the machine applies to the sessions too; today's holds no rule or hook. [observed]
- The scratch row only reads: it loads the guard as a module and looks for a folder. [observed]

## Prior art

`scripts/cc-mod-check.sh` has the same shape: a stand-in setup, a real `claude`, an exit code that tells "wrong" from "cannot tell".

## Gotchas

- Failure-pattern grep: FP-097, FP-150, FP-221 (see Prior failures)
- Failure-pattern skip: the fixes are to this branch's own code, found by its review before it landed
- A `NotebookEdit` on an unread file fails before any rule is looked at. An `Edit` does not: the rules come first.
- In `auto` and `plan` a call that needs the classifier makes the whole session end with `is_error: true`.
- The shipped rules for files below the config folder reach the settings with `//` before the path: one slash from the rule, one from `{{CLAUDE_DIR}}`.

### Prior failures

- FP-097 (`--bare` ignores the subscription login): not passed. No login is wanted here either, and an API key stands in.
- FP-150 (a probe ran after its state was gone): why the canary runs first.
- FP-221 (a short limit fails on a loaded machine): why a session gets 60 seconds when it needs one or two.

## For the dev cycle

**The line for watch Q-492** (the entry in `docs/working/watching.md` that asks whether Claude Code has moved past the last measured version):

> **Condition:** `claude --version` differs from the version in the first line of `runs/claude-version-reprobe/expected.tsv`. Then run `scripts/claude-version-reprobe.sh` from a session started, not resumed, on the new version, and act on its last line. File one item for each cause behind the `weaker:` lines, whatever the last line says. `match`: run it again with `--record`; if it ends in `(0 changed, 0 weaker)`, commit the new `expected.tsv`, done; if not, put the old file back with `git checkout` and treat it as `differs`. `differs`: record once the lines are understood. `could not run`: a line `shipped-auto: no results: the session ended in an error` (or any `auto` or `plan` session) can itself be a lost refusal: the call then goes to the classifier, which the session cannot reach. Otherwise fix what it names and run again. If the only `did not run` line is `scratch-folder`, the script was not started from a session on that version: run it again from a new one. If it stays, read the `scratch-folder:` line: it names an error in the guard, or else Claude Code no longer sets `AI_AGENT` or `CLAUDE_CODE_SESSION_ID` as it did, and `scratch()` in the script needs the new form.

What `weaker:` means is the script's to say: the call is held back less than before. A scratch folder that MOVED prints `differs:`: the guard then asks about more writes, until it learns the new place. BLOCKED to DENIED most likely means that the hook no longer answers and a rule still does. DENIED to OTHER can be a lost rule, with the call failing later for a plain reason. Many rows that turn OTHER at once, with a new text of refusal, mean that Claude Code reworded it: update `REFUSED` or `HOOK` in the script, and do not record before that.

This replaces reading the changelog, and both additions of 2026-12-24 (the scratch folder, and the ask in `bypassPermissions`) are part of it.

- **After a change to the guard or to the rules in `hooks/wiring.json`**, a `shipped-*` row may differ for that reason, and the script says so in a `note:` line. If the installed version is not the stored one either, settle the version first, from a worktree at the commit that last changed `expected.tsv`. Run it with `--record` when the change is meant, and check that it lists only the rows you meant to change.
- **To add or change a probe**, edit `probes.json` by hand; it is the source. A new deny rule needs a call in all three `shipped-*` sessions; `--record` alone does not cover it. `@T@` is the session's folder, the settings `"wiring"` load `hooks/`, a file text `-> x` makes a link (before any file below it), and the script supplies the text of every write. Then run with `--record`.
- **What would show this was not worth it:** several versions in a row that match while something about a guard turns out to have changed, or a script that keeps exiting 2 for reasons of its own.
- No open question for the owner.

## Files read

Last verified: 2026-12-25
docs/working/briefs/2026-12-25-claude-version-reprobe.md
docs/working/research-2026-12-22-probe-rerun-2-1-354.md
docs/working/research-2026-12-24-guard-ask-by-mode.md
docs/working/research-2026-12-24-guard-pass-scratch-files.md
docs/working/research-2026-12-15-permission-premises-retest.md
docs/working/watching.md
docs/failure-patterns.md
runs/probe-rerun-2-1-354-2026-12-22/
runs/probe-rerun-2-1-348-2026-12-15/harness/
runs/edit-deny-probe-2026-12-15/harness/
runs/guard-refuse-by-mode-2026-12-24/live-check.txt
hooks/guard-trusted-writes.py
hooks/wiring.json
scripts/cc-mod-check.sh
scripts/confine-tests.sh
test/scripts/cc-mod-check.bats
