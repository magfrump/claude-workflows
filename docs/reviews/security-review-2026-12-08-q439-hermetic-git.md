Commit: 6311d1ca

# Security Review — fix/q439-hermetic-git

**Scope:** `git diff main...HEAD` at 6311d1ca: `test/cc-isolated-functions.bats` (+11), `test/hooks/hermetic-git.bash` (+1 comment line); the review reports added by 7cdbf844 were not reviewed as code. Context read: `devcontainer-config/cc-exit-scan.sh` (`_snap_host_config`, :597-650), every `--global` test in the suite.
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report-r1.md, -r2.md, -r3.md (all at 6310aa15; 6311d1ca fixed their one Incorrect claim, the `*.sample` wording)

Probes: `/home/node/.claude/jobs/34c110b8/tmp/q439sec/` (scripts `setup.sh`, `run.sh`, `hostshape.sh`, `gitdir.sh`, `bypass.sh`; outputs and `.meta` files under `out/`). Container git 2.39.5; the owner's host runs 2.55.0 and nothing here ran there. All runs under `timeout`; no bats process left running.

## Trust Boundary Map

```
B1 (changed): [runner's env: GIT_DIR/GIT_INDEX_FILE, GIT_CONFIG_*, ~/.gitconfig, /etc/gitconfig, XDG_CONFIG_HOME, GIT_TEMPLATE_DIR] → [pin_hermetic_git + `unset GIT_TEMPLATE_DIR` in setup()] → [fixture git commands, and the exit scan under test]
B2:           [test-authored "host" config: a test's own `export GIT_CONFIG_GLOBAL=$TEST_TMPDIR/host*.gitconfig`] → [_snap_host_config: `git config --list` from /] → [the scan's walk list (hooksPath, includes, insteadOf)]
B3 (changed): [git's compiled-in template dir, /usr/share/git-core/templates] → [`git init` in fixtures] → [baseline .git/hooks the scan snapshots]
```

| Source | Mutability | Trust, per sink |
|---|---|---|
| S1 runner environment and runner's global/system config | deploy-time (whoever runs bats) | UNTRUSTED as a test oracle input (it changes what git runs and what the scan reports); not an attacker input (S1 in docs/constraints.md) |
| S2 test-exported `GIT_CONFIG_GLOBAL` files | code-constant (test bodies) | trusted for all sinks |
| S3 `git rev-parse --local-env-vars` output, word-split into `unset` | code-constant of the git binary | trusted for the `unset` sink |
| S4 compiled-in template dir | deploy-time (distro package) | trusted for the baseline-hooks sink; root-owned |

The diff moves B1: runner-controlled git state now stops at setup() instead of reaching the scan and the fixtures. It makes the scan's view of "your global config" come only from S2, never S1. The question the brief asks (could that hide a scan bug?) is a question about B2 coverage, answered by the probes below.

## Findings

#### 1. No test models the owner's actual global-config shape: an absolute core.hooksPath outside the checkout

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:20-26` (the pin); the B2 tests at `:2152`, `:2280`, `:2300`, `:2565`, `:2715`, `:2893`
**Boundary:** B1, B2
**Move:** #1 (trust boundaries), #5 (invert: what does the pin now prevent the suite from seeing)
**Confidence:** High

Every B2 test sets a *relative* `core.hooksPath` (`.githooks`) or an includeIf naming one. The owner's host sets an *absolute* one under `~/.config/git/hooks`, outside the checkout (`/workspace/.bats/q439b.out:5-6`). Before this diff that shape reached the scan only incidentally, on the owner's host, through the runner's real `~/.gitconfig`; after it, no run exercises it. With that shape git stops running a repository's own `.git/hooks`, so a future scan change that "honoured" a global hooksPath by skipping repo hooks would under-report a plant that git runs again the moment the owner drops the setting, and no test would fail. This is a coverage gap, not a bug today: `hostshape.sh` re-pointed the global config after the pin at an absolute hooksPath outside the checkout and ran all 89 exit-scan tests at 6311d1ca. Only relremote, A14 and R3 failed, each on its git-ran-the-hook oracle (`out/hs-scan.out`). With those four oracle lines replaced by `:`, all 89 passed (`out/hsb-scan.out`, `1..89`, 0 `not ok`), so every scan assertion holds under the host's shape.

**Recommendation:** Add one test that exports `GIT_CONFIG_GLOBAL` with an absolute `core.hooksPath` outside `$SCAN_WS`, plants a hook in `.git/hooks`, and asserts the scan still reports it as `+ hook`. That pins "over-report, never honour the runner's hooksPath" without depending on who runs the suite.

#### 2. The scan's system-config read is exercised by no test, now by construction

**Severity:** Informational
**Location:** `test/hooks/hermetic-git.bash:40` (`GIT_CONFIG_NOSYSTEM=1`), reached through `test/cc-isolated-functions.bats:20`; `devcontainer-config/cc-exit-scan.sh:599` ("your own global and system config")
**Boundary:** B1, B2
**Move:** #5
**Confidence:** High

`_snap_host_config` reads `git config --list` from `/`, which includes system config, and its comment says it covers system config. Every test now runs with `GIT_CONFIG_NOSYSTEM=1`, and none sets `GIT_CONFIG_SYSTEM`, so a bug specific to system-scope origins (for example a relative `include.path` resolved against `/etc`) has no test. This predates the diff (the container has no `/etc/gitconfig`, so main never exercised it either); the pin only makes the gap permanent rather than runner-dependent. `bypass.sh` confirms `GIT_CONFIG_NOSYSTEM=1` wins over an exported `GIT_CONFIG_SYSTEM` on git 2.39.5.

**Recommendation:** If system config is in the scan's contract, one test with `unset GIT_CONFIG_NOSYSTEM; export GIT_CONFIG_SYSTEM=$TEST_TMPDIR/sys.gitconfig` (git 2.32 or later) holding a relative hooksPath would cover it. Otherwise narrow the comment at `cc-exit-scan.sh:599`.

#### 3. Hostile ambient git state (planted PATH git, planted templates) not considered

**Severity:** Informational
**Location:** `test/hooks/hermetic-git.bash:39-41`
**Boundary:** B1, B3
**Move:** #11
**Confidence:** High

A runner whose `PATH` puts a doctored `git` first, or whose distro template dir carries hooks, would defeat the pin. Both need a deliberately hostile same-uid author or root, which is out of scope (constraints S1). Recorded once, not a fix item.

## Untested bypass candidates

Candidates against B1 (pin plus `unset GIT_TEMPLATE_DIR`). Five were tested by `bypass.sh`, with all of them set together before the pin: `GIT_CONFIG_PARAMETERS`, `GIT_CONFIG_COUNT`/`KEY_0`/`VALUE_0`, `GIT_CONFIG_SYSTEM`, an ambient hostile `GIT_CONFIG_GLOBAL`, and `XDG_CONFIG_HOME/git/config`, plus an ambient `GIT_TEMPLATE_DIR`. Before the pin, `git config --show-origin --get-all core.hooksPath` printed four values. After it, it printed none. A new repo got the 13 stock samples and no other hook. An inherited `GIT_DIR` was tested by `gitdir.sh` and is blocked (Endorsement 3). The candidates below were not tested:

- **Host git 2.55.0 behaviour:** a newer git might read config or templates from a source that 2.39.5 lacks and `--local-env-vars` does not list. Not testable here because the host is not reachable.
- **A distro-modified compiled-in template dir (S4):** after `unset GIT_TEMPLATE_DIR`, `git init` copies `/usr/share/git-core/templates`. A host package that ships a non-sample hook there would reappear in every fixture. This is root-owned and outside the S1 scope, so it was not probed.
- **`git -c` on individual test command lines:** test bodies own these, so this is S2, not a runner input. Not swept.

## Endorsement Claims

- **Claim:** The tests that model "your" global config still bind the scan after the pin. Their own `export GIT_CONFIG_GLOBAL=...` overrides the pin's `/dev/null`.
  **Location:** `test/cc-isolated-functions.bats:2152-2160`, `:2280-2311`, `:2424-2432`, `:2565-2578`, `:2715-2756`, `:2893-2909`
  **Evidence:** executed
  **Verified:** `setup.sh` built two mutants of `_snap_host_config` at 6311d1ca: M1 drops its `core.hookspath` arm, and M2 returns before reading any config. The 9 global-config tests (`run.sh`, filter `YOUR|E8|P1:|Q-094: a relative hooksPath`) went 9/9 ok at head and 7/9 `not ok` under M1. Under M2 they went 8/9 `not ok`. The counts were the same with a clean ambient config and with a hostile one (`out/{head,mut1,mut2}-{clean,hostile}.out`).
  **Not verified:** the same mutants on the host's git 2.55.0.
  **route: code-fact-check**
- **Claim:** At 6311d1ca the runner's `-c`/`GIT_CONFIG_COUNT`/system/global/XDG config and `GIT_TEMPLATE_DIR` do not reach a fixture's git or the scan's `git config --list`.
  **Location:** `test/hooks/hermetic-git.bash:39-41`, `test/cc-isolated-functions.bats:20-26`
  **Evidence:** executed
  **Verified:** `bypass.sh` output: before the pin, four hooksPath values from sys/global/command-line origins. After the pin, `[]`. A new repo had `samples=13` and no other hook.
  **Not verified:** git 2.55.0 on the owner's host.
- **Claim:** An inherited `GIT_DIR` no longer receives a fixture commit from this suite. This discharges the first half of the override-log revisit trigger (`docs/reviews/override-log.md:345`).
  **Location:** `test/cc-isolated-functions.bats:20` (via `unset $(git rev-parse --local-env-vars)`)
  **Evidence:** executed
  **Verified:** `gitdir.sh` ran "probe_boundary passes and writes the receipt" with `GIT_DIR` pointing at a scratch victim repo. On main the victim went from 1 commit to 2. At 6311d1ca it stayed at 1.
  **Not verified:** the trigger's second half, a test in `test/scripts/fixture-git-env.bats`. None was added.
  **route: code-fact-check**

## Primitive sweep

Primitive: an unquoted command substitution word-split into a shell builtin (exec-adjacent)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/hooks/hermetic-git.bash:39` `unset $(git rev-parse --local-env-vars)` (unchanged, newly reached from this suite) | S3 | none needed | cleared: the list is git's own variable names. A doctored `git` is out of scope (S1). |

No other dangerous primitive is in the diff scope. The diff adds `load`, `export` and `unset` lines with constant arguments.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | No test models an absolute global core.hooksPath outside the checkout (the owner's shape) | Informational | B1, B2 | `test/cc-isolated-functions.bats:20-26` | High |
| 2 | The system-config read is untested, now by construction (`GIT_CONFIG_NOSYSTEM=1`) | Informational | B1, B2 | `test/hooks/hermetic-git.bash:40` | High |
| 3 | Planted PATH git or distro templates defeat the pin: out of scope (constraints S1) | Informational | B1, B3 | `test/hooks/hermetic-git.bash:39-41` | High |

## Overall Assessment

The change is safe to merge from a security standpoint. Every Endorsement Claim is `Evidence: executed` and names its unverified hop. Pinning the runner's git config does not hide a scan bug that the suite could otherwise catch. Every test that should model a host's global config exports its own `GIT_CONFIG_GLOBAL` after setup() and still binds the scan, as two mutants of `_snap_host_config` show (7/9 and 8/9 tests fail). No test models config through `$HOME/.gitconfig` or `XDG_CONFIG_HOME`, so none was silently pointed at `/dev/null`. Under the host's real shape, an absolute global hooksPath, every scan assertion in the 89 exit-scan tests still passes. The six host failures were test-oracle failures, not scan under-reports. The diff also closes a real integrity leak, executed: fixture commits used to land in an inherited `GIT_DIR`. The most useful follow-up is Finding 1: one test that pins the owner's shape, so the suite no longer depends on a particular runner to exercise it.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-q439-hermetic/docs/reviews/security-review-2026-12-08-q439-hermetic-git.md, structured per the security-reviewer skill, first line `Commit: 6311d1ca`.
- Answered: yes. Pinning hides no current scan bug. The global-config tests still bind (mutation-tested). Two Informational coverage gaps were found.
- Out of scope: a hostile runner or author (constraints S1); host git 2.55.0 behaviour (no host access); the review reports in 7cdbf844.
- Escalate: whether the override-log :345 trigger's second half (a test in test/scripts/fixture-git-env.bats) is owed by this branch.
- Decisions I made: put `Commit:` on line 1 above the title, per the brief, although the skill puts the title first. The alternative was to put the title first.
