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
| Which key | `projects[KEY].hasTrustDialogAccepted`. KEY is the main checkout's root, also for a subfolder or a linked worktree; a submodule's own root; the folder itself outside a repository; the bare directory for a worktree of a bare repository (its parent folder if it is named `.git`). Always the real path, no trailing slash |
| Which value | Exactly `true`. `"true"`, `1` and `false` are untrusted |
| Trusted parent folder | Does not count |
| `settings.json`, untrusted | Ignored |
| `settings.local.json`, untrusted | **Still used**, unless git tracks it (or has it staged) or a symlink leads to it. So "untrusted" does not mean "ignore both files" |
| Started in a subfolder | Uses the subfolder's `settings.json`, not the root's; uses both folders' `settings.local.json`. A linked worktree likewise uses its own and the main checkout's |
| Session moves (`cd`, `EnterWorktree`) | `CLAUDE_PROJECT_DIR` keeps naming the starting folder while the hook's own directory changes |

The hook follows this table for trust, with two differences. It finds the key from the `.git` entries above the session's folder, not by asking git, because a repository can hold files that change git's answer (see the pre-mortem). And it approves less than Claude Code in the cases the hook's header lists under PROJECT RULES NEED TRUST. For a worktree of a bare repository in a folder named `.git` it takes that folder's parent as the key, and so does Claude Code (`trust-matrix-2.out.txt`).

## P4a

The expected answers come from the re-test's corpus, re-run on 2.1.354 with the same five counts as on 2.1.347 and 2.1.348 (`compare.out.txt`): Claude Code prompts for `bats test/foo.bats`, `python3 tools/skills/foo/bar.py` and `scripts/tools/x.sh`. The hook's `prefix/` form is gone.

## Write targets

`writes-before.txt` compares each command with no hook, with a hook that always answers `allow`, and with the old hook. Three groups [observed; for `cd`, only `-`, `${HOME}`, `~+` and `$'…'` were probed]:

- **Claude Code resolves the target and denies**, whatever the hook says: literal paths, `~/`, `../`, `cd ~ && …`, and plain `$HOME` for `cp`, `mv`, `sed -i` and `tee` (first measured here: the 2.1.348 report had no hook-free rows for them).
- **Claude Code cannot resolve it and prompts; a hook `allow` made it run**: `${HOME}`, any other variable, globs, `~+`, `~-`, `~user`, `$'…'`, `$"…"`, and `cd` to any of these or to `-`. This is the group to close.
- **Claude Code runs it with no hook at all**: an allow-listed `install` or `ln -sf` onto an `Edit`-denied path, literal or `$HOME`. The hook cannot close this.

## Design choices

**How to decide "cannot resolve the target"** (divergent design, 5 options; **Path A**, one dominates):

| Option | Hard constraints | Note |
|---|---|---|
| (1) Refuse only `$HOME` and `${HOME}` | Fails H2 (fail closed on unmodelled input): `$D`, globs and `~+` stay open | Smallest |
| **(2) Refuse any argument that is not literal text, for the listed writers and a `cd` beside them** | Passes | No per-command option parsing; matches Claude Code's prompts in every write row probed |
| (3) Find the target argument per command (`-t DIR`, last word, …) | Fails H2: `$X` can expand to `-t DIR`, so no position is safe | Fewer prompts for a variable source |
| (4) Expand `$HOME` in the hook and match the deny pattern | Passes | A second implementation of Claude Code's path matching (S3, reuse before adding) |
| (5) Refuse a variable in any command | Passes | New prompts for reads, which the brief calls a defect |

(2) costs no prompt Claude Code would not raise itself: `cp *.txt out/` and `cp $S a.txt` prompt natively too.

One-line choices:
- `settings.local.json` in an untrusted workspace: not used, although Claude Code uses one that git does not track. The first version asked git, and review found ways for a clone's tracked file to look untracked. The cost: in an untrusted workspace the hook no longer helps with the user's own local rules; Claude Code still applies them itself.
- Project folder: rules count only for the session's own project, because the criterion is "only when Claude Code would". Reading the starting folder's file instead of the current one would add approvals, which the brief rules out. So a session that moves to another worktree gets no project rules from the hook, where the old hook used the new folder's.
- `Edit` denies are looked for in every settings file the hook reads, trusted or not, because Claude Code applies an untrusted project's deny rules. The session's starting folder, its repository root and its main checkout are searched too, so a worktree or a moved session does not lose the deny.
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

Time per call, approved or not: one more `jq` when the project has a settings file, to read the trust record. It costs one `jq` start (about 23 ms here) plus reading that file, which grows with it (about 11 ms more at 321 KB). The last review pass measured the whole call at 163 ms before and 229 ms after, minimum of 50 on a loaded machine, with a record of 268 KB (`docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md`).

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

1. bats cases that fail on the unmodified hook. 2. Trust lookup and per-file use. 3. Prefix rule. 4. Write targets. 5. Header corrections. 6. Corpus replay and live check. Order: `1 → [2, 3, 4] → 5 → 6`. Size: 390 changed code lines before review, one hook and its test file; about 550 after it.

### Pre-mortem: bypass families

The hook shipped and something still got approved that Claude Code would have asked about. How:

| Family | Closed by | What is left |
|---|---|---|
| Trust record spoofed or misread: other shape, two documents, `"true"`, a parent key, an older `.config.json` | Exact `true` at the exact key, one document, the older file wins; bats cases | A process that can write the config dir can set trust, for Claude Code as well |
| Wrong workspace: worktree, subfolder, session moved to another repository | Key from the starting folder; both roots must match | A worktree of a repository whose git folder is not named `.git` is treated as untrusted |
| The repository ships its own `settings.local.json` | It needs trust like the shared file; git is not asked | None known |
| git answers for another repository: a clone's folder that looks like a repository and names a trusted neighbour (reproduced through a real `git clone`), `GIT_DIR`, a git that refuses to answer | The key comes from `.git` entries, which a clone cannot contain; a worktree counts only if the main checkout lists it too | None known |
| Prefix rule | Word boundary only | `Bash(touch)` with no `:*` is exact for Claude Code and a prefix for the hook (`exact-rule.out.txt`): a fourth over-approval, below |
| Write target hidden in a variable, glob, tilde form, `$'…'`, or a preceding `cd` | Any non-literal argument | Writers not listed (`dd`, `rsync`, `truncate`, `rm`, …); a `sed` that gets `-i` from an expansion, or writes with its `w` command; a symlink inside the project |
| The deny rule sits where the hook does not look | All three files are scanned, and those of the starting folder, its repository root and the main checkout; if those folders are unknown, a deny is assumed | Managed settings and `--settings`; a deny under another tool name (`Write(...)`, `Read(...)`), whose effect on Bash writes was not measured |
| The hook fails and approves | Any error leaves no rules, or refuses; a settings folder it cannot search counts as an error | None known |

## Live check

`live-check.sh.txt` runs the real binary on 2.1.354 with this hook wired; output in `live-check.out.txt`. `touch a 1>&-` is the liveness command: Claude Code alone prompts for it, so RAN means the hook approved.

| Session | `touch a 1>&-` (shared rule) | `mkdir b 1>&-` (local rule) |
|---|---|---|
| Trusted, no hook | PROMPTED | PROMPTED |
| Trusted | RAN | RAN |
| Untrusted | PROMPTED | PROMPTED |
| Untrusted, local file tracked | PROMPTED | PROMPTED |
| Only the parent trusted | PROMPTED | PROMPTED |
| Worktree, main checkout trusted | RAN | PROMPTED (the hook reads the worktree's local file, as before) |
| Worktree, only its own path trusted | PROMPTED | PROMPTED |

`bats test/foo.bats` under `Bash(bats test:*)`: PROMPTED (was RAN). All 57 write-target rows now match what Claude Code answers with no hook, except `sed -n 1p $HOME/…`, a read the hook still approves.

The re-test's own probes P0 to P7 gave the same verdicts on 2.1.354 as on 2.1.348 (`run-all.txt`). That is the basis for the versions named in the hook's header: 2.1.347 from the re-test, 2.1.348 from its re-run, 2.1.354 from here.

## For the dev cycle

- **`Bash(X)` with no `:*` is a fourth over-approval, not fixed here** (outside the brief's three cases). On 2.1.354 Claude Code runs `touch` but prompts for `touch x` under `Bash(touch)`; the hook approves both.
- **A hook `allow` skips an `Edit(...)` ask rule, not fixed here** (also outside the three cases; the hook has never read `ask` rules). With `ask: ["Edit(~/.qpp/**)"]` and `Bash(cp:*)` allowed, Claude Code 2.1.354 prompts for `cp a.txt ~/.qpp/settings.json`; with the hook it runs, literal path included (`ask-edit.out.txt`). A `Bash(...)` ask rule does hold against a hook `allow` (probe P4c, "ask rule against hook allow", in `run-all.txt`).
- **`install` and `ln -sf` run onto an `Edit`-denied path with no hook at all**, literal path included, when an allow rule covers them. Narrowing this hook closes nothing there. The guard hook (`hooks/guard-trusted-writes.py`) refuses `install` on the shipped paths but, per the 2.1.348 re-run, not `ln -sf`.
- **2.1.354 resolves plain `$HOME` for `cp`, `mv`, `sed -i` and `tee`**, which the 2.1.348 report could not say (no hook-free rows); `${HOME}` still prompts. The parallel re-run brief should find the same.
- **Guide line now wrong:** `guides/bare-host-hook-wiring.md:210`, "it does not read deny rules": it now reads whether an `Edit` deny exists, only to approve less. That list of shapes (`:202-208`) also lacks trust and write targets. `README.md:163` is still right as a summary, but its two conditions (every part matches an allowed prefix, only safe shapes) are no longer enough for an approval.
- **`hooks/wiring.json:48-49` is now wrong the same way**: "that hook does not read deny rules" should say Bash deny rules. Its point (the credentials backstop is Claude Code's alone) still holds.
- **Q-475's text is out of date**: it says the hook has 917 lines and two over-approvals. It is about 1,070 lines now, three are closed here, and the two bullets above are open.
- **Version watch**: Q-492 in `docs/working/watching.md` (re-run the permission probes when Claude Code moves past 2.1.354) should also name `trust-matrix.sh.txt` and `live-check.sh.txt` in `runs/auto-approve-narrowing-2026-12-22/`, because the hook now copies Claude Code's trust lookup.
- **Not measured**: whether Claude Code prompts for `rm`, `touch` or `mkdir` with an unresolvable target under an `Edit(...)` deny. The hook still approves those three when they are allow-listed.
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
