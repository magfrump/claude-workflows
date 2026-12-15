Commit: 40aa0f2c
# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-health-check-getcwd-warning`)
**Scope:** full branch `09be70c8..40aa0f2c` (test/ and docs/working/; the pass-1 files in docs/reviews/ were context only) plus the five commit messages
**Checked:** 2026-12-15
**Commit:** 40aa0f2c
**Replication:** k=3
**Total claims checked:** 31 clusters (r1 28 claims, r2 29, r3 30, clustered on file, line range and substance)
**Summary:** 29 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable (merged most-severe-wins)

Merged by the orchestrator from `code-fact-check-report-final-r{1,2,3}-2026-12-15-health-check-getcwd-warning.md`. The two clusters needing attention have full claim sections below. The 29 Verified clusters are listed in the Verdict stability table with their per-replicate verdicts; each one's evidence and Scope line are in the replicate reports, and none carries a caveat naming a risk beyond the annotations quoted here.

---

## Claim 1: "No test added or changed a stub; the changed lines are a `cd /` and comments, and cc-verify.bats's one-line teardown is split across lines with the same commands in the same order."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of changed line kinds against `git diff 09be70c8..40aa0f2c -- test`; does not establish any change in the lint result (the lint at 40aa0f2c still exits 0, 140 files).
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1+r2+r3: "true when 0a6fc9a9 wrote it; 9756087e later added the non-comment line `TEST_TMPDIR=` at `test/cc-isolated-functions.bats:24`, which the list omits; the Fix section names it." · r2: "Low severity: name the line in the list or limit the sentence to the teardown changes."

The sentence predates 9756087e, which added `TEST_TMPDIR=` as the first line of cc-isolated-functions' `setup()`.

**Evidence:** `test/cc-isolated-functions.bats:21-24` at 40aa0f2c; `git show 9756087e`

**Legibility-target:** for-author

---

## Claim 2: Proposed guide line: "... in a Claude Code shell `rm` is a `/bin/sh` script that prints `sh: 0: getcwd() failed` from a deleted cwd, once per test, in every health-check log."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:92`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism (executed probe with and without the rm guard); does not establish that every health-check run prints it (only runs from a Claude Code shell do).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "'in every health-check log' holds only for runs from a Claude Code shell (the doc's own :15); say 'once per test that ends in that dir, in every health-check log run from a Claude Code shell'."

**Evidence:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:15`; probe logs in fc-final-r3/

**Legibility-target:** for-author

---

## Escalations

None. No replicate's Goal-Alignment Escalate item named a critic. r3 noted the brief's Status line is still open (orchestrator: set in the final change). r1 noted a relative TMPDIR as not established (already pass-1 security F2, rubric C1).

## Verdict stability

31 clusters. 30 agreed across every replicate that reported them; 1 disagreed (Claim 2: r1=Verified, r2=Verified, r3=Mostly accurate). Agreement rate 30/31 = 96.8%.

| Cluster (substance) | r1 | r2 | r3 |
|---|---|---|---|
| Problem framing (bats exit trap, not a background call) | — | Verified | Verified |
| Project state (110 at cd05da1f; 09be70c8 no test change) | Verified | Verified | Verified |
| Failure-pattern grep and skip lines | Verified | Verified | Verified |
| Warning only in a Claude Code shell; /bin/rm is ELF | Verified | Verified | Verified |
| Reproduction command (2 before, 0 after) | Verified | Verified | Verified |
| 126 fast suites run one at a time; basename collisions 0 | Verified | Verified | Verified |
| Per-file counts 49/37/10/5/5/2/2 = 110 | Verified | Verified | Verified |
| stderr vs TAP interleave; test numbers approximate | Verified | Verified | Verified |
| setup cd lines 19, 19, 28 | Verified | Verified | Verified |
| Test and line numbers (cc-isolated 118, cc-verify 157/265, gtw 1014) | Verified | Verified | Verified |
| Four-line probe output with and without the guard | Verified | Verified | Verified |
| bats_exit_trap `rm -f "$BATS_OUT"`; rm guard `#!/bin/sh`; sh shim never fired | Verified | Verified | Verified |
| Trigger in tests, printer rm guard, caller bats | — | Verified | Verified |
| Fix: `cd /` in each teardown; assertions kept; test 90 covered | Verified | Verified | Verified |
| cc-isolated setup hardening (9756087e) and its rationale | Verified | Verified | Verified |
| Design notes | Verified | Verified | Verified |
| Seven suites alone: 0 getcwd; 37/213/48/15/5/49/118 ok | Verified | Verified | Verified |
| hermeticity-lint exit 0, 140 files | Verified | Verified | Verified |
| Changed-lines list (Claim 1 above) | Stale | Stale | Stale |
| confine-tests --probe exit 3, quoted line | Verified | Verified | Verified |
| Health check: exit 0, 2870 ok, 0 not ok, 0 getcwd | Verified | Verified | Verified |
| Proposed guide line (Claim 2 above) | Verified | Verified | Mostly accurate |
| Standing ⚠ advisories list | — | — | Verified |
| Teardown comment (seven copies) | Verified | Verified | Verified |
| Setup comment `TEST_TMPDIR=` (`chmod -R ""` fails, swallowed; `rm -rf ""` no-op; canary kept) | Verified | Verified | Verified |
| cc-verify split teardown keeps commands and status | Verified | Verified | — (in Fix cluster) |
| Commit 49977f32 message | Verified | Verified | Verified |
| Commit 774f3759 message | Verified | Verified | Verified |
| Commit 0a6fc9a9 message | Verified | Verified | Verified |
| Commit 9756087e message | Verified | Verified | Verified |
| Commit 40aa0f2c message | Verified | Verified | Verified |

Replicate annotations on Verified clusters, by union: r1+r2+r3: "the health log names no commit; its timestamp falls between 49977f32 and 774f3759" (health-check cluster). r3: "`rm -rf \"\"` could not be run (Claude Code's rm safety check refused it); the verdict rests on an empty path naming no file" (setup-comment cluster; r1 and r2 ran it: exit 0, nothing removed). r1: "four of the seven suites were not run without the rm guard". r1+r2+r3: "the other ~119 fast suites were not re-run; the seven-suite sum of 110 bears on that row".

---

## Submitted Claims

## Claim 3: "In test/cc-isolated-functions.bats, `TEST_TMPDIR=` is the first statement of `setup()`. Between it and `TEST_TMPDIR=$(mktemp -d)` (line ~35), nothing in the file or in what it sources assigns `TEST_TMPDIR`. So when setup fails before that line, teardown's `chmod -R` and `rm -rf` get an empty operand, not an inherited one."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:21-35`, `test/cc-isolated-functions.bats:71-79`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the following: `TEST_TMPDIR=` is the first statement of `setup()`; no literal assignment to `TEST_TMPDIR` exists in the file, in `test/hooks/hermetic-git.bash`, or in `devcontainer-config/` (which holds `cc-isolated.sh` and the three files it sources); and, when run, the teardown operand was empty with a canary exported by the caller, on both fail-before-35 paths (the `source` at :33 failing, and `mktemp` at :35 failing after a successful `source`). It does not establish two things: that no indirect assignment exists (an `eval`, `printf -v` or `declare` with a computed name, which a grep cannot see), and teardown behaviour when the top-level `load` at :19 fails, which happens before bats installs its teardown trap, so teardown does not run then.

`setup()` opens with the clear, then four steps that can fail, before the `mktemp`:

```bash
# test/cc-isolated-functions.bats:21-35
setup() {
  # Clear an inherited value first: teardown runs even when a step below fails
  # before mktemp, and must not chmod or remove a caller's TEST_TMPDIR.
  TEST_TMPDIR=
  pin_hermetic_git
  # Keep git's stock templates: these tests expect a .git/hooks directory in
  # every new repository, which the helper's empty template dir leaves out. The
  # runner's init.templateDir is already gone with its global config.
  unset GIT_TEMPLATE_DIR
  CONFIG_SRC="$BATS_TEST_DIRNAME/../devcontainer-config"

  # Source for functions only; the main-execution guard prevents launch.
  source "$CONFIG_SRC/cc-isolated.sh"

  TEST_TMPDIR=$(mktemp -d)
```
(excerpt ends :35; enclosing `setup()` continues to :69 — read; its later lines only read `$TEST_TMPDIR`)

Teardown uses the variable as the operand of both commands:

```bash
# test/cc-isolated-functions.bats:71-79
teardown() {
  # The exit-scan tests make dirs unlistable (chmod 0311); rm -rf needs them back.
  chmod -R u+rwx "$TEST_TMPDIR" 2>/dev/null || true
  ...
  cd /
  rm -rf "$TEST_TMPDIR"
}
```

`pin_hermetic_git` touches only `BATS_TEST_TMPDIR` and git variables: `local empty="$BATS_TEST_TMPDIR/hermetic-git-empty"` (`test/hooks/hermetic-git.bash:38`), then `unset $(git rev-parse --local-env-vars)` and exports of `GIT_CONFIG_GLOBAL`, `GIT_CONFIG_NOSYSTEM`, `GIT_ATTR_NOSYSTEM`, `XDG_CONFIG_HOME` and `GIT_TEMPLATE_DIR` (`test/hooks/hermetic-git.bash:41-43`). `cc-isolated.sh` sources `cc-exit-scan.sh` and `cc-first-open.sh` (`devcontainer-config/cc-isolated.sh:755`, `:757`), and `cc-exit-scan.sh` sources `cc-gitdir.sh` (`devcontainer-config/cc-exit-scan.sh:12`). `grep -rnE '\bTEST_TMPDIR\b'` over `devcontainer-config/` and `test/hooks/hermetic-git.bash`, filtered for `BATS_TEST_TMPDIR`, matched nothing (exit 1) (paraphrased — no quote available because the claim covers absence of code, shown by a grep with no matches). Within the file, `TEST_TMPDIR` is assigned only at `:24` and `:35`. Every other line that names it only reads it (paraphrased — no quote available because the grep listing runs to 423 lines that read the variable; the two assignment lines are quoted above).

Bats runs teardown after a failed setup: `setup` is called from inside the test function (`/usr/lib/bats-core/test_functions.bash:329-334`, `bats_test_begin` → `setup`), after `bats_perform_test` has installed `trap "bats_teardown_trap as-exit-trap $BATS_killer_pid" EXIT` (`/usr/libexec/bats-core/bats-exec-test:314`).

Executed, with logging shims for `rm` and `chmod` ahead of the real ones and a canary dir exported as `TEST_TMPDIR`:
- Path A: a scratch mirror of the e0a384c2 suite with no `../devcontainer-config`, so `:33` fails. Bats reports ``(from function `setup' in test file cc-isolated-functions.bats, line 33)``. Teardown's calls were logged as `chmod [-R] [u+rwx] []` and `rm [-rf] []`, and the canary survived. Control: the pre-fix suite (`9756087e^`), run the same way, logged `chmod`/`rm -rf` on the canary path, and the canary was deleted. The probe can therefore tell the two versions apart.
- Path B: the real suite in the worktree (`source` succeeds) with `mktemp -d` forced to fail at `:35`. Bats reports `line 35`. The calls were logged as `chmod [-R] [u+rwx] []` and `rm [-rf] []`, and the canary survived. So the sourced files did not assign `TEST_TMPDIR` either.

Provenance: command `timeout 900 bash /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/probe-12.sh > …/probe-12.out 2>&1` (cases c1-new and c1-old-control), exit 0, 2026-12-15T20:11:09Z to 20:11:14Z. Then `timeout 300 bash …/fc-submitted/probe-1b.sh > …/probe-1b.out 2>&1`, exit 0, 2026-12-15T20:12:05Z to 20:12:06Z. cwd: each script creates its own `mktemp -d` dir under `fc-submitted/` and `cd`s into it, aborting on failure. bats runs from the suite's own `test/` dir.

**Evidence:** `test/cc-isolated-functions.bats:21-35`, `test/cc-isolated-functions.bats:71-79`, `test/hooks/hermetic-git.bash:37-44`, `devcontainer-config/cc-isolated.sh:751-760`, `devcontainer-config/cc-exit-scan.sh:12`, `/usr/libexec/bats-core/bats-exec-test:294-335`, `/usr/lib/bats-core/test_functions.bash:329-335`; captured output: /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/probe-12.out, /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/probe-1b.out, /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/p12.Cpy2OD/out-c1-new, /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/p12.Cpy2OD/log-c1-new, /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/p12.Cpy2OD/log-c1-old-control, /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/p1b.xBJY5g/log

---

## Claim 4: "In the other six suites (auto-approve-allowed-commands.bats:10, cc-push.bats:16, cc-verify.bats:10, generate-reports-web-grant.bats:13, generate-reports.bats:10, hooks/guard-trusted-writes.bats:32), the `rm -rf` operand is first assigned from `$(mktemp -d)` before any statement that can fail, and no test body reassigns it; an inherited `T` or `TEST_TMPDIR` is therefore overwritten before teardown can see it."

**Submitted by:** security-reviewer
**Location:** `test/auto-approve-allowed-commands.bats:10`, `test/cc-push.bats:16`, `test/cc-verify.bats:10`, `test/generate-reports-web-grant.bats:13`, `test/generate-reports.bats:10`, `test/hooks/guard-trusted-writes.bats:32`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the following: in each of the six `setup()`s the only statements before the `mktemp` line are plain string assignments; no literal reassignment of `T` (cc-push, cc-verify) or `TEST_TMPDIR` (the other four) exists in any test body or in the files the bodies `source`/`load`; and, when run, a forced `mktemp -d` failure left teardown with an empty operand and a caller-exported canary intact, in all six suites. It does not establish three things: the absence of indirect (computed-name) assignments; that the tests other than the first in each suite behave the same at run time (their bodies were checked by grep only); and anything about top-level statements before `setup()` (`REPO_ROOT=$(…)`, `load`, `pin_hermetic_locale`) beyond the fact that a failure there exits before bats installs its teardown trap.

Each `setup()` opens with the assignment, or with one plain string assignment before it:

```bash
# test/auto-approve-allowed-commands.bats:9-10
setup() {
  TEST_TMPDIR=$(mktemp -d)
# test/cc-push.bats:14-16
setup() {
  CC_PUSH="$BATS_TEST_DIRNAME/../devcontainer-config/cc-push.sh"
  T="$(mktemp -d)"
# test/cc-verify.bats:8-10
setup() {
  SRC="$BATS_TEST_DIRNAME/../devcontainer-config"
  T="$(mktemp -d)"; export STUB="$T/stub" HOME="$T/home" CC_VERIFY_ROOT="$T/root"
# test/generate-reports-web-grant.bats:12-13
setup() {
  TEST_TMPDIR=$(mktemp -d)
# test/generate-reports.bats:9-10
setup() {
  TEST_TMPDIR=$(mktemp -d)
# test/hooks/guard-trusted-writes.bats:31-32
setup() {
  TEST_TMPDIR=$(mktemp -d)
```
(excerpts end at the mktemp line; each enclosing `setup()` continues to `auto-approve-allowed-commands.bats:29`, `cc-push.bats:44`, `cc-verify.bats:80`, `generate-reports-web-grant.bats:69`, `generate-reports.bats:42`, `guard-trusted-writes.bats:43` — read; none reassigns the variable)

`CC_PUSH=` and `SRC=` are string assignments with no command substitution, so they cannot fail. Each teardown removes that variable: `rm -rf "$T"` (`test/cc-push.bats:51`, `test/cc-verify.bats:87`) and `rm -rf "$TEST_TMPDIR"` (`test/auto-approve-allowed-commands.bats:38`, `test/generate-reports-web-grant.bats:76`, `test/generate-reports.bats:49`, `test/hooks/guard-trusted-writes.bats:50`). A grep for assignment forms (`NAME=`, `NAME+=`, and `local`/`export`/`declare`/`readonly`/`read`/`unset`/`for` naming it) over each suite found only the setup lines above. The other `TEST_TMPDIR` hits are reads such as `local out="$TEST_TMPDIR/…"` and `export CLAUDE_CONFIG_DIR="$TEST_TMPDIR/…"` (paraphrased — no quote available because the claim covers absence of code; the grep listing of reads runs to about 30 lines). The same grep over the files the test bodies source or load (`test/skills/runner-contract.bash`, `test/skills/malformed-transcripts.bash`, `test/skills/*/runner.bash`, `devcontainer-config/cc-gitdir.sh`, `devcontainer-config/cc-push.sh`, `test/lib/hermetic-env.bash`, `test/hooks/hermetic-git.bash`) matched nothing (exit 1) (paraphrased — no quote available because the claim covers absence of code). The `runner.bash` sourcing in `test/generate-reports.bats:452-458` also runs inside a `$( ( … ) )` subshell, so it could not reach teardown's shell in any case.

Top-level code runs in `bats_evaluate_preprocessed_source` (`/usr/libexec/bats-core/bats-exec-test:334`), before `bats_perform_test` installs the teardown EXIT trap (`/usr/libexec/bats-core/bats-exec-test:314`). A failure there therefore never runs teardown.

Executed: each suite's first test was run from the worktree with `T` and `TEST_TMPDIR` both exported as a canary dir, a `mktemp` shim that fails only for a bare `mktemp -d` (bats' own calls pass a template), and logging shims for `rm`/`chmod`. In all six, bats reports the failure at the cited line, for example ``(from function `setup' in test file cc-push.bats, line 16)`` and `` `T="$(mktemp -d)"' failed``. Teardown's call was logged as `rm [-rf] []`, plus `chmod [-R] [u+rwx] []` in cc-verify, and every canary survived. auto-approve ran 2 tests because the filter matched two names, and both logged empty operands.

Provenance: command `timeout 900 bash /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/probe-12.sh > …/probe-12.out 2>&1` (cases c2-auto, c2-push, c2-verify, c2-webgrant, c2-genrep, c2-guard), exit 0, 2026-12-15T20:11:09Z to 20:11:14Z. cwd: the script's own `mktemp -d` dir under `fc-submitted/`. bats runs from each suite's directory in the worktree.

**Evidence:** `test/auto-approve-allowed-commands.bats:9-40`, `test/cc-push.bats:14-52`, `test/cc-verify.bats:8-88`, `test/generate-reports-web-grant.bats:12-77`, `test/generate-reports.bats:9-50`, `test/generate-reports.bats:445-462`, `test/hooks/guard-trusted-writes.bats:23-51`, `/usr/libexec/bats-core/bats-exec-test:294-335`; captured output: /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/probe-12.out, /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/p12.Cpy2OD/ (files out-c2-* and log-c2-*)

---

## Claim 5: "In the rm guard (`command -v rm`, a /bin/sh script), the cwd is read only at about line 129 (`cd -P .`), and `$here` is used only for operands with no leading `/`; empty operands are skipped first. So `cd /` before the teardown's `rm -rf` and bats' `rm -f \"$BATS_OUT\"` leaves the guard's per-call work unchanged, including with an empty operand."

**Submitted by:** performance-reviewer
**Location:** `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:127-140`
**Type:** Performance / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the following: the guard script's own cwd use is confined to `:129`, under this install's constants (`checked=0`) and a PATH with only absolute entries; `$here` is used only at `:139`, for operands not starting with `/`; `''` is skipped at `:137` before that; and, run as a trace of the check (`:1-281`), the guard's work from `/` and from a deleted cwd differs only in dash's startup getcwd warning and the `here=/` assignment, for an absolute `-rf` operand, an empty one, and a `-f` file. It does not establish the following: that "unchanged" holds at the process level, since dash itself calls getcwd before line 1 and `cd /` removes that failing call and its one stderr line; cwd use in the `checked=1` branches; `run_next_rm` (`:231-274`) beyond static reading; and the case of a relative `TMPDIR`, where operands would not be absolute.

The script's only read of the current directory, and the only uses of `$here`:

```sh
# /home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:127-140
  here=
  # In a deleted folder cd -P . still succeeds: dash and ash leave PWD empty, and bash sets it to a dot.
  if cd -P . 2>/dev/null; then case "$PWD" in /*) here=$PWD;; esac; fi
  for a in "$@"; do
    set --  # ...
    if [ "$options_over" = 0 ]; then
      # ...
      case "$a" in --) options_over=1; continue;; -*/*) [ "$checked" = 1 ] || [ -n "$home" ] || continue;; -?*) continue;; esac
    fi
    case "$a" in
      '') continue;;
      /*) p=$a;;
      *) if [ -z "$here" ]; then note 6; continue; fi; p=$here/$a;;
    esac
```
(excerpt ends :140; enclosing `worst_rank()` continues to :221 — read; `here` appears nowhere else in the file)

An empty operand matches none of the option patterns at `:134`, so it reaches `'') continue;;` at `:137` before `$here` is consulted at `:139`. Both rm calls in question get absolute operands: teardown's operand comes from `mktemp -d`, and bats' `rm -f "$BATS_OUT"` (`/usr/libexec/bats-core/bats-exec-test:199`) uses `BATS_OUT="${BATS_TMPNAME}.out"`, with `BATS_TMPNAME="$BATS_RUN_TMPDIR/bats.$$"` (`/usr/lib/bats-core/preprocessing.bash:3-6`). The probe logged it as `rm [-f] [/tmp/bats-run-ySNu6b/bats.998344.out]`.

The qualifiers the claim leaves out:
- **dash reads the cwd before line 1.** This is the read that fails in a deleted cwd and prints the warning, as the research doc says: "dash calls getcwd when it starts" (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:78`). The trace below shows it as the one extra line, `sh: 0: getcwd() failed: No such file or directory`. So `cd /` leaves the script's checks unchanged and removes one failed getcwd and one stderr write per call. It adds no work.
- **"Only at :129" depends on the install's constants.** Here `outcome=refused_local` (`:9`) makes `home=$left` and keeps `checked=0` (`:15`). The `checked=1` branches resolve cwd-relative paths: `up=.` at `:40-41`, `[ -e "$a" ]` at `:166` when `resolved=0`, which only `:161` sets. `rm_in` reads `./rm` for an empty PATH entry (`program=${1:-.}/rm`, `:225`). The current PATH has no empty or relative entry (paraphrased — no quote available because this rests on splitting `$PATH` at run time, which printed no entry without a leading `/`).

Executed: an analysis-only copy of the guard was traced with `/bin/sh -x` (`/bin/sh` → `/usr/bin/dash`). The copy differs from the guard in three ways. Line 4 is `set +euv` (tracing kept on). The EXIT trap at `:278` is dropped and `rank=$(worst_rank "$@")` at `:279` keeps stderr. The copy is cut after `:281` and prints `RANK=… check_status=…`. So it never removes anything and never writes the words file. Each of three calls (`-rf <abs dir>`, `-rf ""`, `-f <abs file>`) was run from `/` and from a deleted cwd. All six runs gave `RANK=0 check_status=0`. For each pair, `diff` of the root and deleted-cwd traces shows only:

```
0a1
> sh: 0: getcwd() failed: No such file or directory
93d93
< + here=/
```

The targets were still present afterwards.

Provenance: command `timeout 300 bash /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/probe-3.sh > …/probe-3.out 2>&1`, exit 0, 2026-12-15T20:12:06Z. cwd: the script's own `mktemp -d` dir under `fc-submitted/`, and each traced call runs in a subshell from `/` or from a just-removed directory.

**Evidence:** `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:8-15`, `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:38-43`, `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:115-221`, `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:224-274`, `/usr/libexec/bats-core/bats-exec-test:199`, `/usr/lib/bats-core/preprocessing.bash:3-6`; captured output: /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/probe-3.out, /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-submitted/p3.lCVNRe/ (files trace-*-root, trace-*-gone, guard-trace.diff)

---

