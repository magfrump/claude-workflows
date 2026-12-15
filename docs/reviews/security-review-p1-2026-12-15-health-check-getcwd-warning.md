Commit: 49977f32

# Security Review: test/health-check-getcwd-warning (loop pass 1)

**Scope:** `git diff 09be70c8..49977f32`: seven bats `teardown()`s gain `cd /` before their `rm -rf`, plus a new research doc. 774f3759 (placeholder fill in the research doc) was read for context only.
**Date:** 2026-12-15
**Based on:** docs/reviews/code-fact-check-report-p1-2026-12-15-health-check-getcwd-warning.md (Stage 1, k=1: no Incorrect or Stale claims; four Mostly Accurate claims, all wording in the research doc)
**Threat model:** S1 and H1 from `docs/constraints.md` on main, as pasted in the brief. A hostile branch author is out of scope. The diff does not touch `docs/constraints.md`.

## Trust Boundary Map

```
B1:          [operator env TMPDIR]           → [mktemp -d in setup()]                   → [TEST_TMPDIR / T] → [teardown: cd / ; rm -rf "$VAR"]
B2:          [inherited env TEST_TMPDIR]     → [setup() fails before its assignment]    → [teardown: chmod -R / cd / ; rm -rf "$TEST_TMPDIR"]
B3 (new):    [teardown leaves cwd = /]       → [bats 1.8.2 bats_exit_trap, same process] → [rm -f "$BATS_OUT" via first rm on PATH (Claude Code rm guard, a /bin/sh script)]
B4:          [research doc text]             → [none: not executed or sourced]           → [human / agent readers]
```

Input-source classification:

```
S1: TMPDIR (process env)                   — deploy-time (operator shell)  — trusted for the location of temp dirs; a relative
                                                                               value is reachable as an honest slip
S2: mktemp -d output (TEST_TMPDIR / T)     — request-time, derived from S1 — trusted toward rm/chmod sinks when S1 is absolute
                                                                               (always absolute under the shells checked)
S3: inherited TEST_TMPDIR (process env)    — deploy-time (operator shell)  — UNTRUSTED toward rm/chmod sinks: the suite never set it
S4: literal "/" (cd target)                — code-constant                 — trusted (all sinks)
S5: BATS_OUT (bats, from BATS_TMPDIR=S1)   — request-time, derived from S1 — trusted toward rm when absolute
S6: PATH `rm` (Claude Code rm guard)       — harness-provided, outside repo — trusted; this diff neither reads nor writes it
```

What enters from outside: TMPDIR, plus any inherited variable named `TEST_TMPDIR` or `T`, which reach `rm -rf` through each teardown. The diff changes no operand and no setup. It changes only the cwd that every later relative path resolves against: from wherever the test left the process (often the dir about to be deleted) to `/`. It also changes the cwd for bats' own post-teardown `rm` (B3). It assumes the `rm` operands are absolute. For mktemp output under an absolute TMPDIR, that assumption holds.

## Findings

#### Pre-existing: cc-isolated-functions' teardown deletes an inherited `TEST_TMPDIR` when setup fails before assigning it

**Severity:** Medium
**Location:** `test/cc-isolated-functions.bats:21-32` (setup, read up to the assignment; the rest of setup is 33-66) and `test/cc-isolated-functions.bats:68-76` (teardown, whole unit)
**Boundary:** B2
**Move:** #3 (error path), #2 (implicit assumption that the variable was set by setup)
**Confidence:** Low (needs an operator shell that exports `TEST_TMPDIR` and a setup failure before line 32; not introduced or widened by this diff)
**Legibility-target:** for-author

Evidence (setup, excerpt ending inside the unit at the assignment):
```
setup() {
  pin_hermetic_git
  ...
  unset GIT_TEMPLATE_DIR
  CONFIG_SRC="$BATS_TEST_DIRNAME/../devcontainer-config"

  # Source for functions only; the main-execution guard prevents launch.
  source "$CONFIG_SRC/cc-isolated.sh"

  TEST_TMPDIR=$(mktemp -d)
```
Evidence (teardown, whole unit, after this diff):
```
teardown() {
  # The exit-scan tests make dirs unlistable (chmod 0311); rm -rf needs them back.
  chmod -R u+rwx "$TEST_TMPDIR" 2>/dev/null || true
  # Leave the dir before removing it: ...
  cd /
  rm -rf "$TEST_TMPDIR"
}
```
bats 1.8.2 runs `teardown` after a failed `setup`, in the test process, which inherits the caller's environment. An executed probe (`setup() { false; TEST_TMPDIR=fresh; }`, run with `TEST_TMPDIR=/inherited/value` exported) logged `teardown ran: TEST_TMPDIR=/inherited/value`. In this suite, two setup steps can fail before line 32: `pin_hermetic_git` (`mkdir -p ... || return 1`) and `source cc-isolated.sh`. An honest slip such as a syntax error in cc-isolated.sh is enough to fail the second. If the operator's shell exports `TEST_TMPDIR` (a generic name), teardown then runs `chmod -R u+rwx` and `rm -rf` on whatever it names. This diff does not create the hazard and does not widen it. For an absolute inherited value the same path is removed before and after `cd /`. For a relative one, `/` is not writable by uid 1000 (checked), so a path resolved against `/` removes less than one resolved against the bats cwd. In the other six suites, the `mktemp -d` assignment is the first statement that can fail, so an inherited value is always overwritten (by `""` if mktemp fails).

**Recommendation:** Separate from this PR: make `TEST_TMPDIR=` (or `unset TEST_TMPDIR`) the first line of this suite's `setup()`, or move the `mktemp -d` above `pin_hermetic_git`. That way teardown only ever sees a value this suite set. Not a blocker for this merge.

#### Relative TMPDIR: after `cd /`, teardown and bats resolve relative paths against `/`, so cleanup misses rather than widens

**Severity:** Informational
**Location:** the `cd /` line in all seven teardowns: `test/auto-approve-allowed-commands.bats:37`, `test/cc-isolated-functions.bats:74`, `test/cc-push.bats:50`, `test/cc-verify.bats:86`, `test/generate-reports-web-grant.bats:75`, `test/generate-reports.bats:48`, `test/hooks/guard-trusted-writes.bats:49`
**Boundary:** B1, B3
**Move:** #2 (implicit "operand is absolute" assumption), #3
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

Evidence (diff, identical in each teardown):
```
+  cd /
   rm -rf "$TEST_TMPDIR"
```
Executed probe (scratch, outside the repo): `TMPDIR=rel mktemp -d` printed `rel/tmp.rI22iBLRhe`, a relative path. A four-line bats file with `teardown() { cd /; rm -rf "$T"; }` was run under `TMPDIR=rel`. Both tests' temp dirs were left behind (`LEFT (rel to probe dir) rel/tmp.264MYbgrKN`, `... rel/tmp.W94NjM7irA`). The test that `cd`s into `$T` also failed with `bats-exec-test: line 99: rel/bats-run-KqoRGg/bats.3883681.out: No such file or directory`, which happens without the `cd /`: bats does not support a relative TMPDIR for any test that changes directory. Under an absolute TMPDIR, the same probe removed both dirs (`gone /tmp/tmp.gFcFvk8q4A`, `gone /tmp/tmp.u4kc1mbGoR`). So with a relative TMPDIR, `cd /` makes `rm -rf rel/tmp.X` and bats' `rm -f "$BATS_OUT"` aim at `/rel/...`. That path does not exist and cannot be created by uid 1000 (`/ not writable`), so nothing extra is removed. The cost is a leaked temp dir for tests that never `cd`ed, which were cleaned up before this change. The empty-operand case is unaffected by cwd: an empty pathname resolves to ENOENT without consulting the cwd.

**Recommendation:** None needed for merge. If relative-TMPDIR robustness ever matters, the general fix is in bats or the runner (make TMPDIR absolute before invoking bats), not in these teardowns.

## Untested bypass candidates

Move #11 is not formally engaged: the diff adds no guardrail, matcher or filter. These are the operand and cwd variants the brief asked about that were not executed:

- `rm -rf ""` (setup's `mktemp -d` fails, so the variable is set to empty): a direct probe was refused by Claude Code's rm safety check and was not retried another way. The disposition rests on kernel path semantics (an empty pathname is ENOENT and is never joined to the cwd) and on reading that each suite assigns the variable from `$(mktemp -d)`, so the value is never `/` or a glob.
- `cd /` diverted by a shell function named `cd` or by CDPATH: not executed. Read-static: an absolute operand ignores CDPATH. No `cd`, `rm` or `chmod` function is defined in the files these suites source (`devcontainer-config/cc-isolated.sh`, `test/hooks/hermetic-git.bash`, `test/lib/hermetic-env.bash`, grep).
- The seven real suites under a shell where `rm` is `/bin/rm` (no rm guard): not run here. The research doc reports host behavior; this review did not re-run it.

## Endorsement Claims

- **Claim:** In each of the seven teardowns, the `rm -rf` operand is the same variable as before the diff, and every suite assigns it only from `$(mktemp -d)` in `setup()`. No test body reassigns or unsets it.
  **Location:** the seven `teardown()`s listed above; assignments at `auto-approve-allowed-commands.bats:10`, `cc-isolated-functions.bats:32`, `cc-push.bats:16`, `cc-verify.bats:10`, `generate-reports-web-grant.bats:13`, `generate-reports.bats:10`, `hooks/guard-trusted-writes.bats:32`
  **Evidence:** read-static
  **Verified:** read every setup and teardown in full; grepped all seven files for `TEST_TMPDIR=`, `T=`, `unset`/`local` of either, `TMPDIR=`, `setup_file`/`teardown_file`. The only hits were the seven setup assignments and the seven `teardown()` definitions.
  **Not verified:** files these suites `load` or `source` setting `T` (only `TEST_TMPDIR`, `cd`, `rm` and `chmod` were grepped in cc-isolated.sh, hermetic-git.bash and hermetic-env.bash).
  **route: code-fact-check**

- **Claim:** Under an absolute TMPDIR, `cd /` before `rm -rf "$T"` removes the mktemp dir both for a test that `cd`ed into it and for one that did not, and leaves nothing behind.
  **Location:** probe mirroring the teardown shape at `test/cc-push.bats:46-52`
  **Evidence:** executed
  **Verified:** four-line bats probe under bats 1.8.2 in this container: `ok 1`, `ok 2`, both dirs gone, no getcwd line.
  **Not verified:** the seven real suites run end to end by this reviewer (the research doc reports those runs).

- **Claim:** auto-approve-allowed-commands' teardown assertion still reads the marker before the `cd` and still ends with `[ "$ran" -eq 0 ]`, so its return status keeps the same source.
  **Location:** `test/auto-approve-allowed-commands.bats:31-40`
  **Evidence:** read-static
  **Verified:** read the whole teardown. `[ -e "$TEST_TMPDIR/curl.ran" ] && ran=1` uses an absolute path and comes before `cd /`. The last command is unchanged.
  **Not verified:** a run where the curl stub fires, which would show the teardown still failing the test after the change.
  **route: code-fact-check**

- **Claim:** The cc-verify teardown reformat (one line to several) keeps its control flow under bats' `set -eET`. A failing `chmod -R u+rwx "$T" 2>/dev/null` stopped teardown before `rm` in the `;` form and still does.
  **Location:** `test/cc-verify.bats:81-88`; `/usr/libexec/bats-core/bats-exec-test:2` (`set -eET`), `:99` (`teardown >>"$BATS_OUT" 2>&1 || bats_teardown_trap_status="$?"`)
  **Evidence:** read-static
  **Verified:** old and new teardown text; bats' `set -eET` line and how it calls teardown.
  **Not verified:** whether `|| ...` at the call site turns off errexit inside the function in this bash version. If it does, both forms behave the same way, so the claim of equivalence holds either way; the absolute behavior was not executed.

- **Claim:** The diff touches no enforcement or host-tool file, so no `Live-verified:` trailer is due, and no gate, reviewer or bound gains logic sourced from agent-writable config (H1).
  **Location:** `hooks/live-verify-gate.sh:116` (the `enforcement` regex); `git diff --stat 09be70c8..49977f32`
  **Evidence:** read-static
  **Verified:** the changed paths are seven `test/**/*.bats` files and one `docs/working/` file. None matches the `^devcontainer-config/(...)` enforcement regex.
  **Not verified:** the host-tools regex that follows line 116 in live-verify-gate.sh (not read; the changed paths are not under `devcontainer-config/`).

## Primitive sweep

Primitive: recursive or variable-path deletion and permission change (`rm -rf`, `rm -f`, `rm -r`, `chmod -R`) whose relative resolution depends on the cwd this diff changes.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/auto-approve-allowed-commands.bats:38` `rm -rf "$TEST_TMPDIR"` | S2 | mktemp-assigned at setup line 10, first statement | cleared: absolute operand, same set removed |
| `test/cc-isolated-functions.bats:75` `rm -rf "$TEST_TMPDIR"` | S2, S3 | none against an inherited value | Finding 1 (pre-existing, B2); `cd /` does not widen it |
| `test/cc-isolated-functions.bats:70` `chmod -R u+rwx "$TEST_TMPDIR"` | S2, S3 | none against an inherited value | Finding 1; runs before `cd /`, unchanged by this diff |
| `test/cc-push.bats:51` `rm -rf "$T"` | S2 | mktemp-assigned at setup line 16, first statement that can fail | cleared |
| `test/cc-verify.bats:87` `rm -rf "$T"` | S2 | mktemp-assigned at setup line 10 | cleared |
| `test/cc-verify.bats:82` `chmod -R u+rwx "$T" 2>/dev/null` | S2 | same | cleared: before `cd /`, same errexit behavior |
| `test/generate-reports-web-grant.bats:76` `rm -rf "$TEST_TMPDIR"` | S2 | mktemp-assigned at setup line 13, first statement | cleared |
| `test/generate-reports.bats:49` `rm -rf "$TEST_TMPDIR"` | S2 | mktemp-assigned at setup line 10, first statement | cleared |
| `test/hooks/guard-trusted-writes.bats:50` `rm -rf "$TEST_TMPDIR"` | S2 | mktemp-assigned at setup line 32, first statement | cleared |
| bats `bats-exec-test` `rm -f "$BATS_OUT"` (bats_exit_trap) | S5 | absolute when TMPDIR is absolute | cleared; with a relative TMPDIR it misses (Finding 2), never widens |
| bats `bats-exec-test` `rm -r "$BATS_TEST_TMPDIR"` (retry path) | S5 | same | cleared, same reasoning; retry path not exercised |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Pre-existing: teardown deletes an inherited `TEST_TMPDIR` after setup fails before assigning it (cc-isolated-functions only; not introduced or widened by this diff) | Medium | B2 | `test/cc-isolated-functions.bats:21-32, 68-76` | Low |
| 2 | Relative TMPDIR: `cd /` makes cleanup miss (leak), never widen | Informational | B1, B3 | the seven `cd /` lines | High |

## Overall Assessment

On the brief's questions: within the code paths read, `cd /` cannot widen what any of the seven teardowns removes. Every operand is the same variable as before, assigned from `mktemp -d`. An empty operand never resolves against the cwd. A relative operand now resolves against `/`, which uid 1000 cannot write, so it removes less than before (Finding 2, executed). No teardown's return status or assertion changed. The auto-approve marker is read through an absolute path before the `cd`, and the reformatted cc-verify teardown keeps its `set -e` flow. Test 90 in guard-trusted-writes, which deletes its own cwd on purpose, still runs its body before teardown and is only left by teardown's `cd /`. The one Medium is pre-existing and is not introduced or widened by this diff: cc-isolated-functions can delete an inherited `TEST_TMPDIR` when its setup fails early. It is fixable in place with one line and is worth a separate small change, not a hold on this merge. The diff touches no enforcement file and no gating logic (H1). No findings introduced by the diff within the code paths read; endorsement claims marked `route: code-fact-check` are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security review saved to docs/reviews/security-review-p1-2026-12-15-health-check-getcwd-warning.md in that worktree, first line `Commit: 49977f32`, structured per the security-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note; and the review also returned in your final message.
- Answered: yes. Covered: cd-before-rm widening (empty, unset, relative), teardown status and assertions, and tests that relied on their cwd during teardown.
- Out of scope: research doc wording (fact-check's domain); a hostile branch author (S1).
- Escalate: Finding 1 as a separate one-line hardening of cc-isolated-functions' setup; not a merge blocker.
- Decisions I made: rated the pre-existing Finding 1 Medium under the floor rule (honest-slip mechanism, reachable) with Low confidence, rather than Informational as "outside the diff". Its teardown sits in a changed hunk, which is why it was reviewed at all.
