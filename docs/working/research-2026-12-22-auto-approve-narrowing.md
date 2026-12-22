# Research and plan: narrow the auto-approve hook to what Claude Code would approve

**Goal**: Stop `hooks/auto-approve-allowed-commands.sh` from approving three things Claude Code's own matching would not, and correct its out-of-date comments, without adding any approval.
**Problem framing**: The hook is a second reader of the user's allow rules, and in three places it reads them more widely than Claude Code does. Considered and discarded: "the hook misses deny rules" (it leaves those to Claude Code on purpose, and a hook `allow` does not override a deny rule).
**Project state**: narrows one hook · standalone (Q-475, the open owner question on keeping, retiring or redesigning the hook, says this goes ahead whatever the answer) · not blocked (cite: docs/working/briefs/2026-12-22-auto-approve-narrowing.md)
**Task status**: complete (implemented, tested, checked against the real binary)

Everything here was measured on **Claude Code 2.1.354** in the container on 2026-12-21, against a fake Messages API, with a stub shell and `HOME` in a temp dir: no model, no quota, no network. `S` in outputs is the run's scratch directory and `@T@` a probe's temp dir. Files named without a path are in `runs/auto-approve-narrowing-2026-12-22/`.

## What exists

- `load_rules` → `read_settings_rules` → `settings_files` collect allow rules from the global settings file and the project's two (`settings.json`, shared; `settings.local.json`, the user's own). `is_command_allowed` matches each extracted command against them. `refuses_construct` runs `SHAPE_FILTER` over the parsed command and refuses any shape not on its list. [observed]
- The answer is `allow` or nothing. Nothing means Claude Code decides. [observed]

## Reproductions (on the unmodified hook, 48f27327)

Written as bats cases first; each failed on the unmodified hook because it answered `allow`:

| Case | Command and rule | Old hook | Claude Code alone |
|---|---|---|---|
| P4b, project rules in an untrusted workspace | `touch x`, project rule `Bash(touch:*)`, no trust record | `allow` | prompts |
| P4a, a path under a prefix | `bats test/foo.bats`, rule `Bash(bats test:*)` | `allow` | prompts |
| Write target | `cp a ${HOME}/.qpp/t`, rule `Bash(cp:*)`, deny `Edit(~/.qpp/**)` | `allow` | prompts |

## P4b: where trust is recorded, and whose rules count

Method: `trust-matrix.sh.txt` starts one session per case with no hook and an allow rule in each settings file, and sees which rule Claude Code uses (`trust-matrix.out.txt`). [observed, all rows]

| Question | Answer on 2.1.354 |
|---|---|
| Which file | `.claude.json` in `CLAUDE_CONFIG_DIR`, or in `HOME` when that is unset. If the config dir holds an older `.config.json`, that file is read instead, even when it is `{}` |
| Which key | `projects[KEY].hasTrustDialogAccepted`. KEY is the main checkout's root, also for a subfolder or a linked worktree; a submodule's own root; the folder itself outside a repository; the bare directory for a worktree of a bare repository. Always the real path, no trailing slash |
| Which value | Exactly `true`. `"true"`, `1` and `false` are untrusted |
| Trusted parent folder | Does not count |
| `settings.json`, untrusted | Ignored |
| `settings.local.json`, untrusted | **Still used**, unless git tracks it (or has it staged) or a symlink leads to it. So "untrusted" does not mean "ignore both files" |
| Started in a subfolder | Uses the subfolder's `settings.json`, not the root's; uses the root's `settings.local.json` |
| Session moves (`cd`, `EnterWorktree`) | `CLAUDE_PROJECT_DIR` keeps naming the starting folder while the hook's own directory changes |

The hook now follows this table. Anything it cannot tell counts as untrusted. It knowingly approves less than Claude Code would in two cases: a worktree of a bare repository, and local rules in an untrusted folder outside a repository.

## P4a

The expected answers come from the re-test's corpus, re-run on 2.1.354 with the same five counts as on 2.1.347 and 2.1.348 (`compare.out.txt`): Claude Code prompts for `bats test/foo.bats`, `python3 tools/skills/foo/bar.py` and `scripts/tools/x.sh`. The hook's `prefix/` form is gone.

## Write targets

`writes-before.txt` compares each command with no hook, with a hook that always answers `allow`, and with the old hook. Three groups [observed]:

- **Claude Code resolves the target and denies**, whatever the hook says: literal paths, `~/`, `../`, `cd ~ && …`, and, new since 2.1.348's report, plain `$HOME` for `cp`, `mv`, `sed -i` and `tee`.
- **Claude Code cannot resolve it and prompts; a hook `allow` made it run**: `${HOME}`, any other variable, globs, `~+`, `~-`, `~user`, `$'…'`, `$"…"`, and `cd` to any of these or to `-`. This is the group to close.
- **Claude Code runs it with no hook at all**: an allow-listed `install` or `ln -sf` onto an `Edit`-denied path, literal or `$HOME`. The hook cannot close this.

## Design choices

**How to decide "cannot resolve the target"** (divergent design, 5 options; **Path A**, one dominates):

| Option | Hard constraints | Note |
|---|---|---|
| (1) Refuse only `$HOME` and `${HOME}` | Fails H2 (fail closed on unmodelled input): `$D`, globs and `~+` stay open | Smallest |
| **(2) Refuse any argument that is not literal text, for the listed writers and a `cd` beside them** | Passes | No per-command option parsing; matches Claude Code's prompts in every row probed |
| (3) Find the target argument per command (`-t DIR`, last word, …) | Fails H2: `$X` can expand to `-t DIR`, so no position is safe | Fewer prompts for a variable source |
| (4) Expand `$HOME` in the hook and match the deny pattern | Passes | A second implementation of Claude Code's path matching (S3, reuse before adding) |
| (5) Refuse a variable in any command | Passes | New prompts for reads, which the brief calls a defect |

(2) costs no prompt Claude Code would not raise itself: `cp *.txt out/` and `cp $S a.txt` prompt natively too.

One-line choices:
- `settings.local.json` in an untrusted workspace: follow Claude Code (use it when git does not track it) rather than drop it, since a repository under a trusted parent folder may never get its own trust record, and its "don't ask again" rules live there.
- Project folder: rules count only for the session's own project, because the criterion is "only when Claude Code would". Reading the starting folder's file instead of the current one would add approvals, which the brief rules out.
- `Edit` denies are looked for in every settings file the hook reads, trusted or not, because Claude Code applies an untrusted project's deny rules.
- The hook has no deny check of its own since Q-092 (the unit that removed it), so the brief's "keep the hook's own deny check" was read as: keep the split-word refusal and never emit `ask`.

## Cost: the 168-call corpus, old hook against new

`replay.py.txt` feeds each recorded call to both hooks with the settings its test had. One call's test used a relative config dir, which the replay does not reproduce; it is still compared old against new.

| Workspace | Old allow, new allow | Old allow, new silent | Old silent, new silent |
|---|---|---|---|
| Trusted (`replay-trusted.txt`) | 41 | 5 | 122 |
| Not trusted (`replay-untrusted.txt`) | 36 | 10 | 122 |

- Trusted: the 5 are all P4a: `bats test/foo.bats` (two rule sets), `bats test/foo.bats | head -5`, `python3 tools/skills/foo/bar.py`, `scripts/tools/x.sh`.
- Not trusted: the same 5, plus 5 P4b calls whose only allow rule is the project's: `ls -la` (two rule sets), `cat notes.txt`, `ls -la` + newline + `ls /tmp`, and the `curl` line of the deny-rule test.
- No call is a write-target case; the corpus has none. No unexplained change, and nothing went from silent to allow.

Time per approved call: the new hook adds a trust lookup (one `jq`, one `git`), only when the project has a settings file. The machine was loaded (load average 19), so the measured difference, +11 and +69 ms in the two rounds of `timing.out.txt`, is only a rough size.

## Invariants

- The hook's stdout is empty or exactly the `allow` decision (bats case). [observed]
- A malformed settings file means nothing is approved, an untrusted project's file included. [observed]
- `parse_commands` still lists what the hook refuses. [observed]

## Prior art

- The re-test's harness (`docs/working/research-2026-12-15-permission-premises-retest.md`, Appendices A and B), rebuilt with that run's `extract.py`.

## Gotchas

- Failure-pattern grep: FP-016, FP-073
  - Command: `grep -inE 'auto-approve|permission|allow.?rule|trust|deny' docs/failure-patterns.md`. FP-016 (a test made a live model call): every probe uses the fake API. FP-073 (a guard deferred to deny rules that were never wired): why the live check below runs the real binary, not only the hook.
- Failure-pattern skip: the cause (a hook's copy of Claude Code's rules drifting from the original) was found by a planned re-test and is specific to this hook, whose header now states it with versions; no reusable debugging signature.
- `EnterWorktree` and `cd` change the hook's directory but not `CLAUDE_PROJECT_DIR`.
- This repo's write guard refuses a shell command that names a settings path, even a scratch one, so the probe scripts were written with the file tools. They write only inside their own temp dir.

## Plan (as carried out)

1. bats cases that fail on the unmodified hook. 2. Trust lookup and per-file use. 3. Prefix rule. 4. Write targets. 5. Header corrections. 6. Corpus replay and live check. Order: `1 → [2, 3, 4] → 5 → 6`. Size: under the 400-line cap, one hook and its test file.

### Pre-mortem: bypass families

The hook shipped and something still got approved that Claude Code would have asked about. How:

| Family | Closed by | What is left |
|---|---|---|
| Trust record spoofed or misread: other shape, two documents, `"true"`, a parent key, an older `.config.json` | Exact `true` at the exact key, one document, the older file wins; bats cases | A process that can write the config dir can set trust, for Claude Code as well |
| Wrong workspace: worktree, subfolder, session moved to another repository | Key from the starting folder; both roots must match | A worktree of a bare repository is treated as untrusted |
| The repository ships its own `settings.local.json` | git must say it is untracked, no symlink, case-insensitive | None known |
| Repository git config makes `git ls-files` run a program | `core.fsmonitor=false` on that call | The older `git rev-parse` calls read the same config, as before |
| Prefix rule | Word boundary only | `Bash(touch)` with no `:*` is exact for Claude Code and a prefix for the hook (`exact-rule.out.txt`): a fourth over-approval, below |
| Write target hidden in a variable, glob, tilde form, `$'…'`, or a preceding `cd` | Any non-literal argument | Writers not listed (`dd`, `rsync`, `truncate`, `rm`, …); `sed $X` where `$X` holds `-i`; a symlink inside the project |
| The deny rule sits where the hook does not look | All three files are scanned | Managed settings, `--settings`, and a subfolder's own settings file |
| The hook fails and approves | Any error leaves no rules, or refuses | None known |

## Live check

`live-check.sh.txt` runs the real binary on 2.1.354 with this hook wired; output in `live-check.out.txt`. `touch a 1>&-` is the liveness command: Claude Code alone prompts for it, so RAN means the hook approved.

| Session | `touch a 1>&-` (shared rule) | `mkdir b 1>&-` (local rule) |
|---|---|---|
| Trusted, no hook | PROMPTED | PROMPTED |
| Trusted | RAN | RAN |
| Untrusted | PROMPTED | RAN |
| Untrusted, local file tracked | PROMPTED | PROMPTED |
| Only the parent trusted | PROMPTED | RAN |
| Worktree, main checkout trusted | RAN | PROMPTED (the hook reads the worktree's local file, as before) |
| Worktree, only its own path trusted | PROMPTED | PROMPTED |

`bats test/foo.bats` under `Bash(bats test:*)`: PROMPTED (was RAN). All 57 write-target rows now match what Claude Code answers with no hook, except `sed -n 1p $HOME/…`, a read the hook still approves.

The re-test's own probes P0 to P7 gave the same verdicts on 2.1.354 as on 2.1.348 (`run-all.txt`). That is the basis for the versions named in the hook's header: 2.1.347 from the re-test, 2.1.348 from its re-run, 2.1.354 from here.

## For the dev cycle

- **`Bash(X)` with no `:*` is a fourth over-approval, not fixed here** (outside the brief's three cases). On 2.1.354 Claude Code runs `touch` but prompts for `touch x` under `Bash(touch)`; the hook approves both.
- **`install` and `ln -sf` run onto an `Edit`-denied path with no hook at all**, literal path included, when an allow rule covers them. Narrowing this hook closes nothing there. The guard hook (`hooks/guard-trusted-writes.py`) refuses `install` on the shipped paths but, per the 2.1.348 re-run, not `ln -sf`.
- **2.1.354 resolves plain `$HOME` for `cp`, `mv`, `sed -i` and `tee`**, so the parallel re-run brief should find those rows changed from 2.1.348's report; `${HOME}` still prompts.
- **Guide line now wrong:** `guides/bare-host-hook-wiring.md:210`, "it does not read deny rules": it now reads whether an `Edit` deny exists, only to approve less. That list of shapes (`:202-208`) also lacks trust and write targets. `README.md:163` stays true.
- **Proposed note for decision-log row 53** (the row that accepted this hook's coverage gaps): "2026-12-22: on 2.1.354 the hook no longer approves from a project's rules in an untrusted workspace, a path under a prefix, or, when an `Edit` deny exists, a write by `cp`, `mv`, `install`, `ln`, `tee` or `sed -i` with a non-literal argument. A hook `ask` did not override a deny on 2.1.347, 2.1.348 or 2.1.354."

## Tests

`bats test/auto-approve-allowed-commands.bats` and `scripts/hermeticity-lint --root .` pass. `scripts/confine-tests.sh --probe` exits 3 here ("confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."), so the runner plus the lint stand, as the brief allows.

## Files read

Last verified: 2026-12-21
hooks/auto-approve-allowed-commands.sh
test/auto-approve-allowed-commands.bats
docs/working/research-2026-12-15-permission-premises-retest.md
docs/working/research-2026-12-15-probe-rerun-2-1-348.md
docs/working/briefs/2026-12-22-probe-rerun-2-1-354.md
runs/probe-rerun-2-1-348-2026-12-15/
hooks/wiring.json
hooks/live-verify-gate.sh
guides/bare-host-hook-wiring.md
docs/failure-patterns.md
