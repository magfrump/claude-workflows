Commit: e0a384c2

# Security Review: test/health-check-getcwd-warning (final confirming pass)

**Scope:** `git diff 09be70c8..e0a384c2 -- test docs/working`. Seven bats `teardown()`s gain `cd /` before their `rm -rf`. cc-isolated-functions.bats's `setup()` now starts with `TEST_TMPDIR=` (9756087e). A new research doc is added. The branch's `docs/reviews/` files are review output and were read for context only.
**Date:** 2026-12-15
**Based on:** docs/reviews/code-fact-check-report-final-2026-12-15-health-check-getcwd-warning.md (Stage 1, k=3: 0 Incorrect; one Stale and one Mostly Accurate claim in the research doc, both fixed at e0a384c2; the empty-operand and inherited-`TEST_TMPDIR` canary behavior was verified by execution)
**Threat model:** S1 and H1 from `docs/constraints.md` on main, as pasted in the brief. A hostile branch author is out of scope. The diff does not touch `docs/constraints.md`.

## Trust Boundary Map

```
B1:          [operator env TMPDIR]           → [mktemp -d in setup()]                         → [TEST_TMPDIR / T] → [teardown: cd / ; rm -rf "$VAR"]
B2 (moved):  [inherited env TEST_TMPDIR]     → [setup() line 1: TEST_TMPDIR= (cc-isolated)]   → [teardown: chmod -R ; cd / ; rm -rf "$TEST_TMPDIR"]
B3:          [teardown leaves cwd = /]       → [bats 1.8.2 bats_exit_trap, same process]      → [rm -f "$BATS_OUT" via first rm on PATH]
B4:          [research doc text]             → [none: not executed or sourced]                → [human / agent readers]
```

Input-source classification:

```
S1: TMPDIR (caller environment)          — deploy-time (per run) — trusted for path construction when absolute;
                                                                    a relative value is an honest-slip input (Finding 1)
S2: $(mktemp -d) result in setup()       — request-time (per test) — trusted for the rm -rf / chmod -R sinks:
                                                                    a fresh dir under S1, never "/" or a glob
S3: inherited TEST_TMPDIR / T            — deploy-time (caller env) — UNTRUSTED for rm -rf / chmod -R sinks
                                                                    (a caller may export it for its own use)
S4: research doc prose                   — code-constant           — trusted for no sink; reaches no interpreter
S5: bats internals (BATS_OUT, BATS_RUN_TMPDIR) — derived from S1    — same class as S1
```

What enters from outside is the caller's environment: TMPDIR (S1), which shapes the temp paths, and possibly an exported `TEST_TMPDIR` or `T` (S3). The diff changes the cwd that relative paths resolve against during teardown and bats' exit trap (B3), and it now clears S3 before any fallible step in the one suite that read it late (B2). It assumes `mktemp -d` returns an absolute path, which holds whenever TMPDIR is absolute.

## Findings

#### 1. Relative TMPDIR: after `cd /`, teardown and bats resolve relative paths against `/`, so cleanup misses and a failing test's captured output is lost; it never widens

**Severity:** Informational
**Location:** the `cd /` line in all seven teardowns: `test/auto-approve-allowed-commands.bats:37`, `test/cc-isolated-functions.bats:77`, `test/cc-push.bats:50`, `test/cc-verify.bats:86`, `test/generate-reports-web-grant.bats:75`, `test/generate-reports.bats:48`, `test/hooks/guard-trusted-writes.bats:49`
**Boundary:** B1, B3
**Move:** #2 (implicit "operand is absolute" assumption), #3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

Evidence (diff, identical in each teardown apart from the variable name):
```
+  cd /
   rm -rf "$TEST_TMPDIR"
```
Executed probe in the scratchpad (not in the repo): `TMPDIR=reltmp mktemp -d` printed `reltmp/tmp.lcapohyRRT`, a relative path. A bats file with `teardown() { cd /; rm -rf "$T"; }`, one passing test and one failing test (`echo boom; false`), was run under `TMPDIR=reltmp`:
```
ok 1 passes
not ok 2 fails
# (in test file p.bats, line 4)
/usr/libexec/bats-core/bats-exec-test: line 114: reltmp/bats-run-3deJz4/bats.431168.out: No such file or directory
#   `@test "fails" { echo boom; false; }' failed
rc=1
```
Both temp dirs stayed behind (`tmp.NSG6zKakEY`, `tmp.ZqvG2UszW0`). The failing test's own output line (`boom`) was lost. The verdict was kept: `not ok 2`, exit 1. Under an absolute TMPDIR the same file printed `# boom` and left nothing behind. With a relative TMPDIR, `rm -rf reltmp/tmp.X` and bats' `rm -f "$BATS_OUT"` aim at `/reltmp/...`, which does not exist. So the change removes less than before, never more. The pass-1 review recorded the leak. This pass adds that the failure verdict survives, so the change fails closed, but a failing test's diagnostic output is dropped. That happened before only in tests that `cd`ed. It now happens in every test of the seven suites. The health check runs with an absolute TMPDIR, so this is a robustness note, not a reachable security property.

**Recommendation:** None for this merge. If relative-TMPDIR robustness ever matters, make TMPDIR absolute in the runner before it calls bats (`scripts/run-tests.sh`), rather than in each teardown.

## Untested bypass candidates

Move #11 is engaged for the one guardrail the branch adds: `TEST_TMPDIR=` at the start of cc-isolated-functions.bats's `setup()`. Bypass candidates were enumerated and each was tested or traced (see Endorsement Claims). These neighbours were not exercised:

- bats' retry path (`rm -r "$BATS_TEST_TMPDIR"`, bats-exec-test, inside `bats_teardown_trap`) after a teardown `cd /` under a relative TMPDIR: no suite here sets `BATS_TEST_RETRIES`, and it was not run. By the same reasoning as Finding 1 it would miss, not widen.
- The seven real suites under a shell where `rm` is `/bin/rm`: not re-run in this pass. The research doc reports the per-file runs and the health check.

## Endorsement Claims

- **Claim:** In cc-isolated-functions.bats, `TEST_TMPDIR=` is the first statement of `setup()`. Between it and `TEST_TMPDIR=$(mktemp -d)` at line 35, nothing in the file or in what it sources assigns `TEST_TMPDIR`. So when setup fails before line 35, teardown's `chmod -R` and `rm -rf` get an empty operand, not an inherited one.
  **Location:** `test/cc-isolated-functions.bats:21-35, 71-79`
  **Evidence:** executed (Stage-1 fact-check canary) + read-static
  **Verified:** read the whole `setup()` and `teardown()`. Grepped `devcontainer-config/cc-isolated.sh` and `test/hooks/hermetic-git.bash` for `TEST_TMPDIR`: no hits. The fact-check executed a canary `TEST_TMPDIR` through a failed setup: it survives at 9756087e and was deleted before. It also showed `rm -rf ""` exits 0 and removes nothing, and `chmod -R u+rwx ""` exits 1, which `|| true` swallows.
  **Not verified:** a setup killed by a signal between lines 24 and 35. Traced only: the variable is empty there, so the result is the same as a failed setup.
  **route: code-fact-check**

- **Claim:** A failure in file-level code before `setup()` (a failed `load`, or any failing top-level statement) does not run `teardown()`, so an inherited `TEST_TMPDIR` is not removed on that path either.
  **Location:** `test/cc-isolated-functions.bats:19` (`load hooks/hermetic-git`); `test/hooks/guard-trusted-writes.bats:23-24` (two `load`s)
  **Evidence:** executed
  **Verified:** two probe files under bats 1.8.2, each with this suite's setup and teardown shape and an exported canary `TEST_TMPDIR`, one with `load does-not-exist` and one with a top-level `false`. Both reported `not ok 1 setup_file failed` and the canary file survived (`canary: keep`).
  **Not verified:** the same path with the real `load` targets failing. Their failure modes (missing file, error while sourcing) match the two that were probed.

- **Claim:** In the other six suites, the `rm -rf` operand is first assigned from `$(mktemp -d)` before any statement that can fail, and no test body reassigns it. An inherited `T` or `TEST_TMPDIR` is therefore overwritten (by an empty value if mktemp fails) before teardown can see it.
  **Location:** assignments at `test/auto-approve-allowed-commands.bats:10`, `test/cc-push.bats:16` (after a plain assignment at :15), `test/cc-verify.bats:10` (after a plain assignment at :9), `test/generate-reports-web-grant.bats:13`, `test/generate-reports.bats:10`, `test/hooks/guard-trusted-writes.bats:32`
  **Evidence:** read-static
  **Verified:** read every `setup()` and `teardown()` in full at e0a384c2. Grepped all seven files for `TEST_TMPDIR=`, `T=`, `setup_file` and `teardown_file`: the only assignments are those listed, and no file defines `setup_file` or `teardown_file`.
  **Not verified:** helpers that `test/lib/hermetic-env.bash` or `test/hooks/hermetic-git.bash` might themselves source. Those two files were grepped for `T=` and `TEST_TMPDIR` assignments, and neither assigns either variable. Their own `source` targets were not followed.
  **route: code-fact-check**

- **Claim:** The diff touches no enforcement or host-tool file, so no `Live-verified:` trailer is due. No gate, reviewer or bound gains logic sourced from agent-writable config (H1).
  **Location:** `hooks/live-verify-gate.sh:116` (the `enforcement` regex); `git diff --stat 09be70c8..e0a384c2`
  **Evidence:** read-static
  **Verified:** outside `docs/reviews/`, the changed paths are seven `test/**/*.bats` files and one `docs/working/` file. None matches `^devcontainer-config/(...)`.
  **Not verified:** the host-tools regex after line 116 (not read; no changed path is under `devcontainer-config/`).

- **Claim:** The research doc reaches no interpreter, and the path it names (`/home/node/.claude/rm-guard/<id>/rm`) keeps the per-session id as a placeholder.
  **Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:78, 122`
  **Evidence:** read-static
  **Verified:** read the doc's full diff. No script or test sources or executes `docs/working/`.
  **Not verified:** whether any doc-lint step in the health check parses the fenced blocks (not read).

## Primitive sweep

Primitive: recursive or variable-path deletion and permission change (`rm -rf`, `rm -f`, `rm -r`, `chmod -R`) whose operand or cwd the diff affects.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/auto-approve-allowed-commands.bats:38` `rm -rf "$TEST_TMPDIR"` | S2 | mktemp-assigned at setup :10, first statement | cleared |
| `test/cc-isolated-functions.bats:73` `chmod -R u+rwx "$TEST_TMPDIR"` | S2 (S3 cleared at :24) | `TEST_TMPDIR=` at :24 | cleared: pass-1 Finding 1 fixed (9756087e); runs before `cd /` |
| `test/cc-isolated-functions.bats:78` `rm -rf "$TEST_TMPDIR"` | S2 (S3 cleared at :24) | same | cleared, same reason |
| `test/cc-push.bats:51` `rm -rf "$T"` | S2 | mktemp-assigned at :16, first fallible statement | cleared |
| `test/cc-verify.bats:82` `chmod -R u+rwx "$T" 2>/dev/null` | S2 | mktemp-assigned at :10 | cleared: before `cd /`, same errexit flow as the old one-liner |
| `test/cc-verify.bats:87` `rm -rf "$T"` | S2 | same | cleared |
| `test/generate-reports-web-grant.bats:76` `rm -rf "$TEST_TMPDIR"` | S2 | mktemp-assigned at :13, first statement | cleared |
| `test/generate-reports.bats:49` `rm -rf "$TEST_TMPDIR"` | S2 | mktemp-assigned at :10, first statement | cleared |
| `test/hooks/guard-trusted-writes.bats:50` `rm -rf "$TEST_TMPDIR"` | S2 | mktemp-assigned at :32, first statement | cleared |
| bats-exec-test:199 `rm -f "$BATS_OUT"` (bats_exit_trap) | S5 | absolute when TMPDIR is absolute | cleared; misses under a relative TMPDIR (Finding 1), never widens |
| bats-exec-test, retry path `rm -r "$BATS_TEST_TMPDIR"` | S5 | same | cleared by reasoning; not exercised (Untested bypass candidates) |

The other `rm -rf` sites in these seven files (in test bodies, e.g. `test/generate-reports.bats:133`, `test/cc-push.bats:234`) are not in the diff and run before teardown's `cd /`, so this change does not alter them.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Relative TMPDIR: `cd /` makes cleanup miss and drops a failing test's output; the verdict is kept, and the change never widens | Informational | B1, B3 | the seven `cd /` lines | High |

## Overall Assessment

The branch is a narrow, test-only change, and it leaves the security posture unchanged or slightly better. `cd /` before each teardown's `rm -rf` cannot widen what is removed: every operand is still assigned from `mktemp -d`, an empty operand never resolves against the cwd, and a relative one now resolves against `/`, where uid 1000 can create nothing. The pass-1 Medium (cc-isolated-functions could `chmod -R` and `rm -rf` an inherited `TEST_TMPDIR` after an early setup failure) is fixed by `TEST_TMPDIR=` as the first statement of `setup()`. That fix was confirmed by the fact-check canary, and in this pass by probes showing that file-level failures never reach teardown. No enforcement file or gating logic is touched (H1), and no restriction is added (S1). The only finding is an Informational robustness note under a relative TMPDIR, which the health check does not use. No findings that block the merge within the code paths read. Endorsement claims marked `route: code-fact-check` that rest on reading the code are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security review saved to docs/reviews/security-review-final-2026-12-15-health-check-getcwd-warning.md in that worktree, first line `Commit: e0a384c2`, structured per the security-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note; and the review also returned in your final message.
- Answered: yes. Covered: the new `TEST_TMPDIR=` guard (bypass candidates: failure before mktemp, file-level `load` or top-level failure, re-assignment by sourced files, mktemp failure, signal mid-setup), whether `cd /` widens deletion (empty, inherited and relative operands), bats' exit-trap `rm` after the cwd change, and H1/live-verify applicability.
- Out of scope: research doc wording (the fact-check's domain); a hostile branch author or planted config (S1).
- Escalate: nothing. There is no merge blocker.
- Decisions I made: kept the relative-TMPDIR note as Informational rather than at the Medium floor, because it names no mechanism that violates a security property (it fails closed: the verdict is kept and less is removed). Added the executed observation that a failing test's output is lost under a relative TMPDIR, which pass 1 did not record.
