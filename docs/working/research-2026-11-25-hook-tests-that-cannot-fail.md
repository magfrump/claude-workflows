# Research: three hook tests that pass without testing what they claim

- **Goal**: Fix the defects in `test/hooks/` that let a case pass, or fail, for a reason other than the one it names, and show for each fix that the case can now fail; tests only, no hook changed.
- **Problem framing**: The suites take part of their answer from whoever runs them (the caller's git settings, where the temp root sits, what its path looks like), and a clean machine cannot show that. Considered and discarded: "three separate slips to patch one by one", which would have fixed the pipe and the skip and left every other suite that builds a repository reading the same caller settings.
- **Project state**: test-only fixes to five files under `test/hooks/` · standalone (follows the live-verify hook's test brief, merged 42e61464) · not blocked (cite: docs/working/briefs/2026-11-25-hook-tests-that-cannot-fail.md)
- **Task status**: complete (two review passes, every finding fixed or recorded; the final gate passed)

Brief: `docs/working/briefs/2026-11-25-hook-tests-that-cannot-fail.md`, read at main 8bb91b9a. Branch `test/hook-tests-that-cannot-fail`, dispatched at 7280404f. This is the second dispatch; the first left no commit.

## Answer

All three items are real, and each is fixed in the tests. No hook is changed, and no case had to be rewritten to assert a hook gap: every corrected case passes against the hooks as they are.

| Brief item | What was wrong | Fix | Does the case pass now? |
|---|---|---|---|
| 1. `log-usage.bats`, two "outside a git repo" cases | `GIT_CEILING_DIRECTORIES` was set for `skill_input`, the left side of the pipe; the hook never got it | the assignment now prefixes `bash "$HOOK"` | yes, also with the temp root inside a checkout, where both failed before |
| 2. `live-verify-gate.bats`, the wiring case | `skip` when `hooks/wiring.json` is missing | a missing `hooks/wiring.json` fails; so does a missing `jq`; the `settings.json` skip stays | yes; with the file removed it fails and says why |
| 3a. the live-verify suite reads the caller's git settings | no pin of any kind | `pin_hermetic_git` (new, `test/hooks/hermetic-git.bash`) in `setup()` | yes under a hostile global config, system config, template directory, global ignore and attributes files, and an inherited `GIT_DIR` |
| 3b. two `-F` cases fail with a blank in the temp root's path | the command held the temp root's absolute path | the commands name the file as `../msg` | yes with a blank in the path |

The sweep of the other suites found the caller's-git-settings fault in two more: `guard-trusted-writes.bats` and `log-usage.bats`. Both are fixed with the same one call. With an inherited `GIT_DIR` the three suites together wrote 40 commits and two refs into the repository that variable named (section 3). No other suite under `test/hooks/` has either fault.

A new suite, `test/hooks/hermetic-git.bats` (6 cases, 6 to 8 seconds here on a loaded machine), re-runs a few cases of the three suites under a hostile caller environment. It is there because a clean machine cannot tell a suite that reads the caller's settings from one that does not: without it, removing any of these fixes leaves every suite green. Its first case is a control: it shows that each hostile setting, let through by itself, still does its harm, so the other cases cannot go quiet if a setting stops biting.

One thing is still true and is not a regression: with a blank in the temp root's path, nine cases of the live-verify suite fail by design. They are the "commit made from outside the repository" cases, whose fixture refuses a path that is not one word and says so. The brief asked for the `-F` cases only (section 4).

## 1. Item 1: the ceiling that never reached the hook

`test/hooks/log-usage.bats` lines 162 and 183 (at 7280404f) ran

    (cd "$dir/not-a-repo" && GIT_CEILING_DIRECTORIES="$dir" skill_input "spike" | bash "$HOOK")

A variable assignment in front of a command applies to that command only, and here that command is `skill_input`, a shell function that prints JSON. The hook is the other side of the pipe [observed: `FOO=bar f | bash -c 'echo ${FOO-unset}'` prints `unset`, the previous loop's probe].

What each case asserts:

- "project falls back to the directory name outside a git repo": the logged `project` is `not-a-repo`, the directory's own name. The hook takes that branch when `git rev-parse --show-toplevel` fails (`hooks/lib/usage-common.sh` lines 59 to 63).
- "branch is unknown outside a git repo": the logged `branch` is `unknown`. The hook takes that branch when `git branch --show-current` fails (lines 70 to 74).

Before the fix the two cases did test those branches whenever the temp root was outside every checkout, which is the usual case (`/tmp`). With the temp root inside a checkout they tested the enclosing checkout and failed. So the fault was a result that depends on where the temp root is, not a case that could never fail.

Reproduction (at 7280404f, from the repository's top): `d=$(mktemp -d) && git init -q -b encl "$d/enclosing" && git -C "$d/enclosing" -c user.name=p -c user.email=p@example.invalid commit -q --allow-empty -m p && mkdir "$d/enclosing/tmp" && TMPDIR="$d/enclosing/tmp" bats -f 'outside a git repo' test/hooks/log-usage.bats; rm -rf "$d"`

Observed before the fix, in a run of every suite under that setting (probe A in section 3; the one-liner prints the same two cases as `not ok 1` and `not ok 2`):

    not ok 209 project falls back to the directory name outside a git repo
    #   `[ "$(head -1 "$TEST_LOG" | jq -r '.project')" = "not-a-repo" ]' failed
    not ok 211 branch is unknown outside a git repo
    #   `[ "$(head -1 "$TEST_LOG" | jq -r '.branch')" = "unknown" ]' failed

After the fix both pass there, and in the plain environment. Expected against observed for the hook: no difference, so there is no finding about the hook and no fix brief to propose for it.

The form of the fix is a one-line choice with two options (move the assignment to the right side of the pipe, or `export` it inside the subshell); the first is the smaller change and reads as what was meant.

## 2. Item 2: the wiring case and its three skips

The case "the gate is wired into the live settings.json" opened with three skips. What was done with each:

| Guard | Before | Now | Why, against H2 (the constraint that a gate fails closed and loudly: `docs/constraints.md`) |
|---|---|---|---|
| `hooks/wiring.json` missing | skip | fail, naming the path | The file is this repo's. The repo rule (`CLAUDE.md`, Tests; decision record 023, `docs/decisions/023-wire-hooks-from-the-image.md`, amendment A) is that a missing repo file is a failure. |
| `jq` missing | skip | fail, naming `jq` | Changed. Without `jq` the hook itself exits 0 on every commit (`hooks/live-verify-gate.sh` line 56), which is the "installed and inert" state this case exists to catch, so a skip hid exactly that. It costs nothing: with no `jq`, the 33 cases that expect a refusal are red already (34 of the 45 with this one), in part because the suite's own `payload` helper needs `jq` too [observed]. |
| `settings.json` missing | skip | skip (left) | Left. The live settings file is the machine's, not the repo's. A checkout with no Claude config (a host, a run with its own `HOME`) has nothing to compare, and failing there would make the suite depend on host state, against H3 (every change verifiable in the sandbox without the host). The health check's own wiring check (`scripts/health-check.sh` line 635) warns in the same situation, so the two agree. |

The `settings.json` choice had a third option, "fail only inside a wired container". It needs a reliable sign that the machine is one, which nothing under `test/hooks/` has; noted under "For the dev cycle".

## 3. Item 3a: the caller's git settings

### What reads them

Three suites under `test/hooks/` build a repository or run a hook that calls git: `live-verify-gate.bats` (every case, through `setup()`), `guard-trusted-writes.bats` (its worktree cases, through `worktree_layout`), and `log-usage.bats` (the hook asks git for the project and branch; one case builds a repository). None pinned anything. The other four suites run no git command and their hooks run none that the cases read (`log-usage-post.bats` runs the same preamble but asserts nothing about project or branch).

### Probes, before and after

Each probe ran every suite under `test/hooks/` with one hostile setting. "Before" is 7280404f (242 cases); "after" is this branch (248 cases, re-run after the first review pass's fixes; the second pass's fixes touched only the hostile-run suite, which was then re-run by itself under all seven settings and passed each time).

| Probe | The caller's setting | Before: failed | After: failed |
|---|---|---|---|
| A | temp root inside a checkout | 2 (log-usage) | 0 |
| B | global config with `core.hooksPath` naming a pre-commit hook that refuses | 84: 45 live-verify (all), 38 guard, 1 log-usage | 0; the hook never ran |
| C | a blank in the temp root's path | 11: 2 `-F` cases, 9 by the fixture's guard | 9, the guard's (section 4) |
| D | inherited `GIT_DIR` and `GIT_INDEX_FILE` naming a victim repository | 82, and the victim went from 1 commit and 1 ref to 41 commits and 3 refs | 0; victim unchanged |
| E | global ignore (`*.orig`, `*.bak`) and attributes (`*.txt -diff`) files under `XDG_CONFIG_HOME` | 6 live-verify | 0 |
| F | `GIT_TEMPLATE_DIR` with the same refusing hook | 84; the hook ran 84 times | 0; never ran |
| G | system config (`GIT_CONFIG_SYSTEM`) with the same hooks path | 84; the hook ran 84 times | 0; never ran |

Probe D is the one that does harm: a run of these suites from a git hook, where git sets `GIT_DIR`, commits fixture content into the real repository. `test/scripts/fixture-git-env.bats` already guards the dev-cycle and build-loop suites against that; the hook suites had no such guard.

Probe E is why the two lines the other suites use are not enough here. The global ignore and attributes files are not config: git finds them under `XDG_CONFIG_HOME` or `~/.config`, so `GIT_CONFIG_GLOBAL=/dev/null` does not hide them. A global `*.orig` ignore is common, and it makes `git add devcontainer-config/cc-push.sh.orig` refuse; a global `*.txt -diff` turns a comment-only diff into "Binary files differ", which the hook rightly gates.

### Design choice 1: how to pin the git environment

Prior pruning grep: matches in `docs/decisions/017-polyglot-test-hermeticity.md` only, and its pruned candidates are about detecting network tools, a different question; none carried or revived.

Candidates (step 1):

0. What the repo did before for this: two lines inline, `unset $(git rev-parse --local-env-vars)` and `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`test/lib/build-loop-fixtures.bash`, `test/scripts/dev-cycle.bats`, `test/scripts/fixture-git-env.bats` and thirteen more files; eight of the sixteen have both lines, the rest only the second).
1. Do nothing.
2. Candidate 0's two lines plus the three settings probes E and F need, inline in each of the three suites.
3. A `pin_hermetic_git` function in `test/lib/hermetic-env.bash`, beside `pin_hermetic_locale`.
4. The same function in a new file under `test/hooks/`, loaded by the three suites.
5. A `HOME` of the fixture's own for every test.
6. Run every hook under `env -i` with an allowlist.
7. `-c` overrides on every fixture git command (what the live-verify suite half did, with `-c commit.gpgsign=false`).
8. Unset every `GIT_*` variable (`compgen -e GIT_`), then set the pins.
9. Local config in each fixture repository that overrides the known keys.
10. A `git` shim on `PATH` that sets the environment (the pattern the network stubs use).
11. Run the suites only confined (`scripts/confine-tests.sh`), with no home at all.

Health check: 0, 2, 3, 4 and 8 cluster on "pin through the environment"; 5, 6, 10 and 11 move a different lever (what the process can see), and 7 and 9 move a third (per-command and per-repository overrides), so the field is not anchored on one.

Constraints (step 2):

- C1, hard: the brief's `Paths: test/hooks/`. success: the gate's path lines for this branch name only `test/hooks/` files, this doc, the review rubric and the brief's status line.
- C2, hard: the brief's criterion 4, no global or system git config and no other variable of the caller's that changes a git command the suite runs. success: probes B, D, E, F and G give 0 failures, the victim is unchanged and the caller's hook never ran.
- C3, hard (repo H3): verifiable in the sandbox with hermetic tests. success: `bats test/hooks/` passes with new cases for the change and `scripts/hermeticity-lint --root .` passes.
- C4, hard (repo H2): nothing present but inert. success: removing any pin, or the call from any suite, turns a case red (the mutation table in section 5).
- C5, soft (repo S3): one source of truth per rule, reuse before adding.
- C6, soft (repo S8): small, bash only, one `git revert` undoes it.
- C7, soft: the wiring case keeps reading the real `settings.json` under the caller's `CLAUDE_CONFIG_DIR` or `HOME`.

Match (step 3): ✓ addresses, ~ partial, ✗ does not, ⚠ makes worse.

| # | Candidate | C1 | C2 | C3 | C4 | C5 | C6 | C7 |
|---|---|---|---|---|---|---|---|---|
| 0 | prior two lines, inline | ✓ | ✗ (E and F fail) | ✓ | ✓ | ~ | ✓ | ✓ |
| 1 | do nothing | ✓ | ✗ | ✓ | ✗ | ✓ | ✓ | ✓ |
| 2 | five settings, inline ×3 | ✓ | ✓ | ✓ | ✓ | ✗ (three copies) | ✓ | ✓ |
| 3 | function in `test/lib/` | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 4 | function in `test/hooks/` | ✓ | ✓ | ✓ | ✓ | ~ (one copy here; `test/lib/` keeps its own two lines) | ✓ | ✓ |
| 5 | fixture `HOME` | ✓ | ✗ (system config, `GIT_DIR`, a set `XDG_CONFIG_HOME`) | ✓ | ~ | ~ | ✓ | ⚠ |
| 6 | `env -i` | ✓ | ~ (fixture commands still read everything) | ✓ | ~ | ✗ | ~ | ⚠ |
| 7 | `-c` on every command | ✓ | ✗ (cannot reach the hook's own git calls) | ✓ | ~ | ✗ | ✗ | ✓ |
| 8 | unset all `GIT_*`, then pin | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ |
| 9 | local config per repository | ✓ | ✗ (`git init` reads the template before any local config exists) | ✓ | ~ | ✗ | ~ | ✓ |
| 10 | `git` shim | ✓ | ✓ | ✓ | ~ | ✗ (a second mechanism for one job) | ~ | ✓ |
| 11 | confined only | ✓ | ✗ (`confine-tests.sh --probe` exits 3 here) | ✗ | ✗ | ✓ | ✓ | ⚠ |

Survivors: 4, 2, 8.

```
┌─ DECISION: keep the caller's git settings out of the three hook suites ─┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes        │
└──────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                    effort        risk    coverage     key downside
  ───  ──────────────────────────  ────────────  ──────  ───────────  ─────────────────────────────
   4 ★ function in test/hooks/     ● ~40 lines   ● low   ● 4/4 hard   ◐ a second helper home (mitig.)
   8   unset all GIT_*, then pin   ● ~40 lines   ◐ med   ● 4/4 hard   ◐ drops GIT_EXEC_PATH too
   2   five settings inline ×3     ◐ ~45 lines   ◐ med   ● 4/4 hard   ○ three copies to keep in step

╭─ [4] function in test/hooks/   ★ recommended ───────────────────────────╮
│ effort    ~40 lines (one new file, one call in each of three suites)     │
│ coverage  4/4 hard · 2/3 soft                                            │
│ hypothesis  If chosen, probes B, D, E, F and G give 0 failures on this   │
│             branch; counter-evidence = any of them fails, or removing a  │
│             pin leaves hermetic-git.bats green.                          │
│ stress-tests applied                                                     │
│   · Boring alternative → candidate 0 is simpler and fails probes E and F │
│   · Invert the thesis → inline (2) avoids a new file, but its three      │
│     copies are the S3 violation; kept 4                                  │
│   · Revealed preferences → test/scripts/ restates two lines in three     │
│     places and they have already drifted from what probe E needs         │
│ key downside  a helper beside test/lib/ and not in it; the file says why │
│               and the move is proposed under "For the dev cycle"         │
╰──────────────────────────────────────────────────────────────────────────╯

▶ recommend [4] function in test/hooks/ · confidence 85% · runner-up [8], axis = an explicit list against a blanket rule
```

Decision (Path A, one option dominates): candidate 4. Candidate 8 covers variables nobody has listed, but it also drops `GIT_EXEC_PATH`, which a machine with a relocated git needs, and its rule is harder to read than five named settings each tied to a probe. Candidate 2 is the same settings in three copies. Pruned: [0] fails probes E and F. [1] is the fault. [3] is outside the brief's paths; proposed for later. [5] breaks the wiring case's read of the real settings wherever `CLAUDE_CONFIG_DIR` is unset, [6] and [11] everywhere, and 5 and 11 miss part of C2. [7] [9] cannot reach the hook's own git calls or `git init`. [10] a second mechanism for one job.

What the pin leaves alone, and why: `HOME` (the wiring case reads the real settings under it, and with the two config pins and `XDG_CONFIG_HOME` set git reads nothing else from it); the author and committer identity variables (they change who a fixture commit is by, not what any case sees); `PATH` (which git runs is the caller's to choose); `GIT_EXTERNAL_DIFF` (it changes only what a `git diff` prints: the live-verify hook refuses it by flag, and the one fixture diff, in the control case, passes the same flag).

Whether to add a permanent suite for this was a second, smaller choice: scratch mutations only, a static check that each git-using suite calls the pin, or nested hostile runs. A static check shows the call is there, not that it works, and the brief's own complaint is a green line that cannot go red. So: nested hostile runs, `test/hooks/hermetic-git.bats`.

## 4. Item 3b: a blank in the temp root's path

The hook finds a `-F FILE` or `--file=FILE` argument with a pattern that reads up to the first blank (`hooks/live-verify-gate.sh` line 173) and strips one pair of quotes afterwards. So a path with a blank is cut short whether or not it is quoted, the file is not read, and a commit whose message file has the trailer is refused. That is the hook failing closed; it is also a wrong refusal, noted under "For the dev cycle".

Three cases handed the hook `$TEST_TMPDIR/msg`. With a blank in the temp root's path (probe C, before):

    not ok 141 reads the trailer from a -F message file
    #   `[ "$status" -eq 0 ]' failed
    ok 142 blocks when the -F message file lacks the trailer
    not ok 159 a host-tool commit needs Host-tool-tested, and Live-verified alone does not do

Case 142 passed there for the wrong reason: the hook blocked because it read no file, not because the file lacked the trailer.

### Design choice 2: how the `-F` cases name their file

Prior pruning grep: no matches found for [blank, whitespace in path, message file].

Candidates: (1) leave the absolute path; (2) name the file `../msg`, relative to the hook's working directory, with the file where it was; (3) write the file inside the fixture repository and name it `msg`; (4) quote the absolute path in the command; (5) fail these cases on a blank with the fixture's one-word guard; (6) skip them on a blank; (7) put the file under a fixed path with no blank; (8) a symlink from such a path; (9) candidate 2 plus a new always-run case that pins the wrong refusal for a quoted path with a blank; (10) change the hook to read quoted paths.

Constraints: C1 hard, `Paths: test/hooks/` and no change under `hooks/` (success: `git diff 8bb91b9a -- hooks/` is empty). C2 hard, the brief's criterion 4: the `-F` cases pass with a blank in the temp root's path (success: probe C shows no `-F` case failing; the blank-in-the-path case of `hermetic-git.bats` passes). C3 hard, repo H2 and the skip rule: no skip (success: no new `skip` in the diff). C4 soft: the cases keep testing what they name, a trailer read from a file. C5 soft, repo S8: small.

| # | Candidate | C1 | C2 | C3 | C4 | C5 |
|---|---|---|---|---|---|---|
| 1 | absolute path | ✓ | ✗ | ✓ | ✓ | ✓ |
| 2 | `../msg` | ✓ | ✓ | ✓ | ✓ | ✓ |
| 3 | `msg` inside the repository | ✓ | ✓ | ✓ | ~ (an untracked file in every such fixture) | ✓ |
| 4 | quoted absolute path | ✓ | ✗ (the hook cuts it at the blank) | ✓ | ✓ | ✓ |
| 5 | fail on a blank | ✓ | ✗ | ✓ | ✓ | ✓ |
| 6 | skip on a blank | ✓ | ✗ | ✗ | ✗ | ✓ |
| 7 | fixed blank-free path | ✓ | ✓ | ✓ | ✓ | ⚠ (a shared path outside the test's temp dir) |
| 8 | symlink from one | ✓ | ✓ | ✓ | ✓ | ⚠ |
| 9 | `../msg` plus a pin of the wrong refusal | ✓ | ✓ | ✓ | ✓ | ~ (a new known-gap case nobody asked for) |
| 10 | change the hook | ✗ | ✓ | ✓ | ✓ | ✗ |

Survivors: 2, 3, 9.

```
┌─ DECISION: how the -F cases name their message file ────────────────────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes        │
└──────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                    effort        risk    coverage     key downside
  ───  ──────────────────────────  ────────────  ──────  ───────────  ─────────────────────────────
   2 ★ ../msg                      ● ~10 lines   ● low   ● 3/3 hard   ◐ absolute form no longer run
   9   ../msg plus a pinned gap    ◐ ~30 lines   ◐ med   ● 3/3 hard   ◐ scope: a new gap to decide
   3   msg inside the repository   ● ~10 lines   ● low   ● 3/3 hard   ◐ changes every such fixture

╭─ [2] ../msg   ★ recommended ────────────────────────────────────────────╮
│ effort    ~10 lines (one variable and its comment, four commands)        │
│ coverage  3/3 hard · 2/2 soft                                            │
│ hypothesis  If chosen, probe C shows no -F case failing on this branch;  │
│             counter-evidence = a -F case fails with a blank in the path, │
│             or still passes with the hook's -F read removed.             │
│ stress-tests applied                                                     │
│   · Invert the thesis → the absolute form is what a session usually      │
│     writes; but the hook's reader (line 172) treats both alike, so no    │
│     code path is lost                                                    │
│   · Boring alternative → 2 is the boring one                             │
│ key downside  no case runs an absolute -F path any more; none can when   │
│               the temp root holds a blank                                │
╰──────────────────────────────────────────────────────────────────────────╯

▶ recommend [2] ../msg · confidence 85% · runner-up [9], axis = smallest change against pinning a known hook limit
```

Decision (Path A): candidate 2. Pruned: [1] [4] [5] fail the criterion. [6] a skip. [7] [8] a shared fixed path. [10] changes the hook. [3] the same result with a changed fixture. [9] adds a known-gap case outside the brief; the limit is recorded here and under "For the dev cycle" instead.

### What still fails with a blank in the path

Probe C after the fix: 9 failures, all from `one_word_tmp_root`, the guard the previous brief gave the nine "commit made from outside the repository" cases. Its message:

    # fixture: the temp root '.../C/tmp root/tmp.SuWvDhppiG' holds whitespace; these cases need a path that is one word

That guard is a reviewed decision of the previous brief and not a `-F` case, so it is left. One way to retire it is under "For the dev cycle".

## 5. Each fix can fail: mutations

Each mutation was made in a scratch copy of `hooks/`, `test/hooks/` and what they read, and the copy removed afterwards (`scratch copies removed: yes`). "Input" mutates the suite or its files; "hook" mutates the hook. A quoted `not ok 1` comes from a run filtered to that one case.

| # | Mutation | What ran | Result |
|---|---|---|---|
| M1a | input: the ceiling moved back to the left of the pipe | `hermetic-git.bats`, the temp-root-in-a-checkout case | `not ok 1 log-usage.bats: the outside-a-repo cases pass with the temp root inside a checkout`, inner `not ok 1 project falls back to the directory name outside a git repo` |
| M1b | hook: `PROJECT=""` and `BRANCH=""` in the two fallbacks of `hooks/lib/usage-common.sh` | the two cases, plain environment | `not ok 1 project falls back …` at `[ "$(…jq -r '.project')" = "not-a-repo" ]`; `not ok 2 branch is unknown …` at `[ "$(…jq -r '.branch')" = "unknown" ]` |
| M2a | input: `hooks/wiring.json` removed | the wiring case | `not ok 1 the gate is wired into the live settings.json` with `hooks/wiring.json not found at …/hooks/wiring.json: nothing to compare the live settings against`. The suite at 7280404f, same removal: `ok 1 … # skip hooks/wiring.json not found — nothing to compare against` |
| M2b | input: no `jq` on `PATH` | the wiring case | `not ok 1 …` with `jq not installed: cannot read wiring.json or settings.json, and the hook lets every commit through`. The whole suite there: 11 pass, 34 fail |
| M3a-1 | input: `pin_hermetic_git` removed from `live-verify-gate.bats` | `hermetic-git.bats` | the case `live-verify-gate.bats passes under a caller's git config, …` fails, and no other |
| M3a-2 | input: the same, from `guard-trusted-writes.bats` | `hermetic-git.bats` | the case `guard-trusted-writes.bats: a worktree case passes under the same settings …` fails, and no other |
| M3a-3 | input: the same, from `log-usage.bats` | `hermetic-git.bats` | the case `log-usage.bats: the project and branch cases pass under the same settings …` fails, and no other |
| M3a-4 | helper: no `unset` of git's repository variables | `hermetic-git.bats` | the three hostile-run cases fail; the guard one with `the caller's repository changed:` and the fixture's `init` commit listed in the victim |
| M3a-5 | helper: no `GIT_CONFIG_GLOBAL` | `hermetic-git.bats` | the three hostile-run cases fail |
| M3a-6 | helper: no `GIT_CONFIG_NOSYSTEM` | `hermetic-git.bats` | the three hostile-run cases fail |
| M3a-7 | helper: no `XDG_CONFIG_HOME` | `hermetic-git.bats` | the live-verify hostile-run case fails (inner `not ok 1 a comment-only edit to an egress list passes without a trailer` and `not ok 2 a stray sibling …`) |
| M3a-8 | helper: no `GIT_TEMPLATE_DIR` | `hermetic-git.bats` | the three hostile-run cases fail |
| M3a-9 | helper: no `GIT_ATTR_NOSYSTEM` | `hermetic-git.bats` | nothing fails. A system attributes file cannot be faked without root, so this one pin has no case; the suite's header says so |
| M3b-1 | input: the `-F` cases name the absolute path again | `hermetic-git.bats`, the blank-in-the-path case | `not ok 1 live-verify-gate.bats: the -F cases pass with a blank in the temp root's path`, inner `not ok 1 reads the trailer from a -F message file` |
| M3b-2 | hook: the `-F` file is never read | the three `-F` cases, plain environment | all three fail: `not ok 1 reads the trailer from a -F message file`, `not ok 2 blocks when the -F message file lacks the trailer` (at its control, added in the review) and `not ok 3 a host-tool commit needs Host-tool-tested, …` |
| M5 | input: one inner case the log-usage hostile-run case selects now calls `skip` | `hermetic-git.bats`, that case | `not ok 1 log-usage.bats: the project and branch cases pass under the same settings …` (bats counts a skipped case as passed; `inner` refuses it) |
| M6a | input: the hostile ignore file no longer names `*.orig` | `hermetic-git.bats`, the control | `not ok 1 control: each hostile setting, let through alone, still does its harm` |
| M6b | input: the hostile pre-commit hook exits 0 | `hermetic-git.bats`, the control | the same case fails |
| M7 | input: the pin removed from `log-usage.bats`, the caller's `TMPDIR` an empty directory | `hermetic-git.bats`, the log-usage hostile-run case | the case fails, and nothing but bats' own run directory is left in that `TMPDIR` (before the review fix a failing inner case left its `mktemp -d` directory there) |
| M8 | input: `GIT_DIR` and `GIT_INDEX_FILE` dropped from the control's stray-commit line, the caller's `TMPDIR` inside a checkout | `hermetic-git.bats`, the control | the case fails with `fatal: not a git repository (or any of the parent directories): .git`, and the enclosing checkout still has its 1 commit (without the ceiling on that line the stray commit landed there, as the second pass's security critic showed) |
| M9 | none: the unmutated control under a caller's `GIT_EXTERNAL_DIFF` naming a script that prints `EXT` | `hermetic-git.bats`, the control | passes (before `--no-ext-diff` was added to its diff it failed with `the global attributes file did not make a.txt binary: EXT`, the second pass's fact-check) |

## 6. The same two faults in the other suites

| Suite | Caller's git settings | Blank in the temp root's path |
|---|---|---|
| `batch-feedback-routing-reminder.bats` | runs no git | passes (probe C) |
| `claude-config-audit.bats` | runs no git | passes |
| `guard-trusted-writes.bats` | **fault**: `worktree_layout` runs `git init`, `commit` and `worktree add` with no pin, and several cases add worktrees of their own; 38 cases fail under probe B, 37 under D. **Fixed**: one call in `setup()` | passes |
| `log-usage.bats` | **fault**: the detached-checkout case commits with no pin (fails under B, F, G), and the hook's own git calls follow an inherited `GIT_DIR` (the branch case fails under D). **Fixed**: one call in `setup()` | passes |
| `log-usage-post.bats` | its hook runs the same two git calls, but no case reads project or branch; passes under every probe. Left | passes |
| `web-taint-mark.bats` | runs no git | passes |

The other two faults the brief names were looked for too: no other `VAR=value function | command` line in `test/hooks/`, and the only other `skip` calls are two in `guard-trusted-writes.bats` on `id -u` being 0 (root reads a mode-000 file), which is about the environment.

## For the dev cycle

Nothing here blocks this branch. Each is a proposal for the cycle to weigh, with paths outside this brief's.

- **Move the git pin into `test/lib/`.** `pin_hermetic_git` sits in `test/hooks/hermetic-git.bash` only because this brief was held to `test/hooks/`. Its natural home is `test/lib/hermetic-env.bash`, beside `pin_hermetic_locale`. Sixteen files under `test/` outside `test/hooks/` restate its two config settings inline, half of them with the `unset` too (`test/lib/build-loop-fixtures.bash`, `test/scripts/dev-cycle.bats`, `test/scripts/fixture-git-env.bats`, `test/merge-safety.bats` and others: `rg -l 'GIT_CONFIG_GLOBAL=/dev/null' test`), and none sets the other three as a pin (`XDG_CONFIG_HOME`, `GIT_TEMPLATE_DIR`, `GIT_ATTR_NOSYSTEM`; `test/scripts/build-loop-orchestrator.bats` names the last only in the environment it expects of a script it tests) [observed by grep; whether any of them fails without those three was not probed]. An earlier review already deferred this same helper, under this name, to that file: the 2026-10-06 row for branch `feat/build-loop-u2a1`, architecture note C16, in `docs/reviews/override-log.md` (the log of review findings that were declined or postponed). Paths: `test/lib/ test/hooks/ test/scripts/`. Check first with this doc's probes E and F against `test/scripts/build-loop-read.bats`; if both pass there, the motive is only the single source.
- **Suites outside `test/hooks/` were not swept.** Any suite elsewhere under `test/` that builds a repository without the pin has probe D's fault (commits into an inherited `GIT_DIR`).
- **Failure-pattern entries.** This branch has no `fix(...)` commit, and `docs/failure-patterns.md` is the cycle's to edit. Two shapes seen here that a later grep would want: an environment assignment in front of the left side of a pipe never reaches the right side; `GIT_CONFIG_GLOBAL=/dev/null` does not hide the global ignore and attributes files, which follow `XDG_CONFIG_HOME`.
- **The hook's `-F` reader stops at the first blank** (`hooks/live-verify-gate.sh` line 173), quoted or not, so `git commit -F "/a path/msg"` is refused although its message has the trailer, and the refusal tells the author to add a trailer that is already there. It fails closed. If the open question about what the hook should see (Q-379, the owner's) leads to a hook brief, this belongs in it, with a case for a quoted path. The same pattern does not match `-Fpath` with nothing between the flag and the path [inferred from the pattern; not run].
- **In these suites the hook's own git calls now see no global config at all**, because the pin reaches the hook too. No case relied on one (the cases about diff drivers set repository-local config, which the pin leaves alone). A later case for "a session's global diff setting cannot make a real change read as comment-only" must set `GIT_CONFIG_GLOBAL` on that case's own command, which wins over the pin.
- **The nine outside-the-repository cases still refuse a temp root with a blank.** They could name the repository as `../repo` (REPO, NOREPO and OTHER are siblings, so the word is the same from all three) and drop `one_word_tmp_root`. That changes cases of the previous brief, so it is not done here.
- **The wiring case skips when there is no `settings.json` at all**, and the health check only warns there. In a container whose settings file failed to appear, that is the most complete uninstall and it reads as a skip. A case that fails "inside a wired container" needs a reliable sign of one.
- **The live-verify suite's `fast` tag**: unchanged, as the brief says. The suite took about 16 seconds for 45 cases here, on a loaded machine.

## Research notes

### What exists

- `test/hooks/log-usage.bats` (302 lines at dispatch): pipes a JSON payload into `hooks/log-usage.sh` and reads the JSONL it appends to `$USAGE_LOG_FILE`. `hooks/log-usage.sh` sources `hooks/lib/usage-common.sh`, whose `init_usage_hook` sets `PROJECT` and `BRANCH` from two git calls.
- `test/hooks/live-verify-gate.bats` (665 lines, 45 cases): `setup()` builds one repository with `make_repo` and `cd`s into it; each case feeds `hooks/live-verify-gate.sh` a payload on stdin. The hook lists the staged files, decides which trailers the commit needs, and looks for them in the command text and in any `-F` file.
- `test/lib/hermetic-env.bash`: `pin_hermetic_locale`, loaded by four of the seven hook suites.
- `hooks/wiring.json`: the wiring merged into the live `settings.json`.

### Invariants

- No file under `hooks/` changes [observed: `git diff 7280404f -- hooks/` is empty].
- Every case that passed before passes now in the plain environment: 242 before, 242 plus the 6 new ones after.
- The wiring case still reads, and never writes, the real `settings.json` under the caller's `HOME` or `CLAUDE_CONFIG_DIR`; the pin leaves both alone.
- `scripts/hermeticity-lint --root .` stays green; no suite gains a network tool.

### Prior art

- `test/lib/build-loop-fixtures.bash` (`bl_setup`) and `test/scripts/fixture-git-env.bats`: the two-line pin and the nested-run test of it. `hermetic-git.bats` follows the second's shape (a victim repository, an inner `bats -f`, a check that exactly the wanted number of cases ran).
- `test/hooks/live-verify-gate.bats`, `hook_from`: the previous brief's correct binding of `GIT_CEILING_DIRECTORIES` (in front of `run`), which item 1's fix mirrors.
- The same suite's `KNOWN GAP` section: the convention for a case that asserts a gap. Not needed here, since no corrected case failed.

### Gotchas

Failure-pattern grep: FP-065, FP-173

- FP-065 (a hard-coded artifact path made a suite skip instead of fail) is item 2's shape: a guard that turns a missing input into a skip. Its fix was to arm the assertion, as here.
- FP-173 (an output-file variable inherited by a nested runner overwrote the caller's count) is probe D's shape: an inherited variable sending writes to the caller's state. `hermetic-git.bats` runs nested `bats`, so it passes its hostile values with `env` on the inner command only.
- The grep was `grep -inE 'log-usage|live-verify|ceiling|skip-not-fail|suite-skip|inherited|git-dir|global-git|gitconfig|hookspath|env-prefix|pipeline-left|temp-root|path-with-(a-)?(space|blank)|blank-in|space-in|wiring\.json|caller.s-(env|config)' docs/failure-patterns.md`. It also matched FP-124 and FP-190 on a keyword alone; neither bears on this.
- bats' `-f` passes when its pattern matches nothing (`1..0`), and bats counts a skipped case as passed, so `inner` checks the count of cases and refuses `# skip` as well as checking the status.
- `pin_hermetic_git` must run before the suite's first git command and uses `BATS_TEST_TMPDIR`, so it is called in `setup()`, not at file level.
- With `GIT_TEMPLATE_DIR` naming an empty directory, fixture repositories have no sample hooks, `info/exclude` or `description`; no case reads them.
- A Bash command whose text names the Claude settings file beside a home path is refused by this repo's own guard hook; the suite edits were made with the edit tool for that reason.

### Plan (as carried out)

The plan is folded in here, as the previous loop on this suite did, since one session did the research and the change. Steps, in order:

1. Reproduce each item on the dispatch commit with probes A to G (section 3) and the wiring-file removal. Done before any edit.
2. Add `test/hooks/hermetic-git.bash`; call it from the three suites' `setup()`. About 40 lines.
3. Item 1: move the two assignments. Item 2: the two guards. Item 3b: `MSG_ARG` and four commands. About 30 lines in two files.
4. Add `test/hooks/hermetic-git.bats`, 5 cases, about 110 lines (the review added a sixth, the control).
5. Re-run the probes; run the mutations (section 5); remove the scratch copies.
6. This doc; then the review loop; the brief's status line changes in the branch's last change.

Implementation order: `1 → 2 → 3 → 4 → 5 → 6` (each step reads the one before).

Size: about 200 changed lines under `test/hooks/` at the first commit, 247 after the first review pass's fixes and 263 after the second's, under the 400-line cap for a review unit; `guard-trusted-writes.bats`, already 1,266 lines, grows by 5.

Test specification: the brief's criteria 2 to 5 list the cases, so the test-strategy skill was not run; the tables in sections 3 and 5 are the specification, and each row of section 5 names what the failure shows.

Failure modes considered:

| Failure | Guard |
|---|---|
| A pin is removed, or a suite stops calling it, and every suite stays green | `hermetic-git.bats`, the three hostile-run cases (mutations M3a-1 to M3a-8) |
| A hostile setting stops biting (a git change, a fixture slip), and the hostile-run cases pass on nothing | the control case (M6a, M6b) |
| A filter in `hermetic-git.bats` stops matching after a case is renamed, and the case passes on zero inner cases | `inner` checks the `1..N` plan line (a count of 0 fails) and refuses a skipped case (M5) |
| The hostile settings of an inner run leak into this suite's own fixtures | they are passed with `env` on the inner command only; `setup()` pins first |
| The pin hides the real `settings.json` from the wiring case | the pin leaves `HOME` and `CLAUDE_CONFIG_DIR` alone; the wiring case ran (not skipped) in every run here |

Pre-mortem: not triggered (no enforcement file or hook changes, under 500 lines, no trust boundary: test fixtures only). Architecture review: not triggered (one directory).

Estimated context cost: research about 60k, implementation about 30k, review about 60k. Actual context cost (post-implementation): research about 90k (the probes and the workflow docs), implementation about 25k; review about 1.6 million tokens in the reviewers' own runs (nine agent runs: one fact-check and two critics in the first pass; three fact-check replicates, two critics and the endorsement check in the second), and this session's own work on briefs, fixes and the rubric on top, which was not metered.

## Rollback

Revert this branch's merge commit on `main`. Nothing is installed from `test/hooks/`, and no hook, script, config or data changes, so nothing else needs undoing.

## Verification

- `bats test/hooks/`: 248 of 248 pass, none skipped (242 before, plus 6; 247 at the first commit, before the control case).
- Probes A to G after the change: the table in section 3.
- `shellcheck -x -e SC1091 -s bash -S warning` (the health check's flags) on the five touched files: clean.
- The brief's criterion 6 (`scripts/run-tests.sh`, the hermeticity lint, the health check, `scripts/confine-tests.sh --probe`): recorded under "Final gate" below once run on the reviewed tip.

## Review record

The rubric is `docs/reviews/code-review-rubric-2026-11-25-hook-tests-that-cannot-fail.md`; it holds every finding and what was done with it.

- **Before the loop** (pr-prep's environment scan): the branch has no `fix(...)` commit, so the failure-pattern advisory raised nothing; the two shapes worth an entry are under "For the dev cycle". pr-prep's fallback pre-mortem counts every changed line, 600 at that point, of which 401 were this doc; the code change was 199 lines of test fixtures with no hook or enforcement file, so no pre-mortem was run.
- **Iteration 1 of 3** (a loop pass, full scope at 67cbfe8c): one fact-check run (opus), then the security and performance critics (opus) in parallel. The API-consistency critic was gated off (no public surface), and the tech-debt critic's line-count trigger was set aside for the same reason as the pre-mortem's. 47 claims checked: 37 verified, 9 mostly accurate, 1 unverifiable (four probe counts the checker did not re-run), none incorrect. Critics: security 5 informational, performance 1 low and 1 informational. No red, and nothing that weakens what a suite proves about its hook. Fixed in db8ec47e: the nine wordings, and six advisory findings, three of which were more ways for a case to pass on nothing (`inner` accepted a skipped inner case; the hostile settings had no control showing they still bite; one older `-F` case passed whether or not the hook opened the file). The fix-drift check over db8ec47e raised five "unverified claim" notes; each was checked against the file it cites, and one led to a wording fix (which of the sixteen files have both pin lines).
- **Iteration 2 of 3** (the full pass at f84d4744): three fact-check replicates on one brief, then the security and performance critics, then a fact-check of the seven positive claims the critics submitted. No red, and again nothing that weakens what a suite proves about its hook. The replicates checked 66, 34 and 69 claims and rated none incorrect. Merged, two doc lines were stale (case numbers from before the control case was added) and three wordings loose: the control's name and comment, what an inherited `GIT_INDEX_FILE` does, and "fixtures stay out of the caller's settings", which one replicate disproved for `GIT_EXTERNAL_DIFF` by running it. The security critic found one thing worth more than wording (Low): if an edit dropped `GIT_DIR` from the control's stray-commit line while the temp root sat inside a checkout, the stray commit would land in that checkout before the case failed. Six of the seven submitted claims were verified by execution; the seventh (why the suite's `slow` tag fits) holds by the kind of test, not by per-case time on an idle machine. Fixed in the commit after f84d4744: the stray-commit line has a ceiling (M8), the control's diff passes `--no-ext-diff` (M9), its ignore check names its cause, the suite pins its locale, and the wordings and case numbers are corrected.
- **How the loop ended.** Two iterations of the three allowed. After the second pass's fixes no red or amber row is open (three amber rows record commit-message wordings, which no commit can edit), so the loop's exit condition holds and no third pass was run. Those last fixes were checked by re-running every mutation in section 5 and by the fix-drift check, not by another reviewer pass. The fix-drift check over 974fb263 raised nothing.

## Final gate

Run at 974fb263 with the rubric's second-pass update in the working tree (the brief's criterion 6). The commit that adds this section changes only this doc, the rubric and the brief's status line.

- `scripts/run-tests.sh` over the eight suites under `test/hooks/`: exit 0, 248 of 248, none skipped.
- `scripts/hermeticity-lint --root .`: "hermeticity-lint: 154 test file(s) checked, no unstubbed network spawns."
- `scripts/health-check.sh`: exit 0, "All checks passed." Its test gate ran 2,538 fast and 427 slow cases with no failure; the 10 skipped cases are all in suites outside `test/hooks/`, and the wiring case ran. Its warnings (two report-dependent suites not run, skills lacking fixtures, stale-doc notes) are about files this branch does not touch.
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So, as the brief says for that case, the suites were run with `scripts/run-tests.sh` and the lint is the hermeticity check.

## Files read

Last verified: 2026-11-25
test/hooks/
test/lib/hermetic-env.bash
test/lib/build-loop-fixtures.bash
test/scripts/fixture-git-env.bats
hooks/log-usage.sh
hooks/lib/usage-common.sh
hooks/live-verify-gate.sh
hooks/wiring.json
scripts/health-check.sh
scripts/run-tests.sh
scripts/build-loop.sh
scripts/hermeticity/adapters/bash.json
docs/working/briefs/2026-11-25-hook-tests-that-cannot-fail.md
docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md
docs/decisions/023-wire-hooks-from-the-image.md
docs/constraints.md
docs/failure-patterns.md
CLAUDE.md
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md
