# Research and plan: the mod check at each launch (unit 2)

- **Goal**: Build unit 2 of the mod-gap design: every cc-isolated launch runs the image's own mod check and refuses to start Claude Code when a planted mod loads or the check cannot tell.
- **Problem framing**: The image build proves the control on one Claude Code version, and the container then updates that version by itself, so the proof has to be repeated on the version about to run. Considered and discarded: "stop the updates", which changes the owner's choice of `latest` (Q-455 [3], the answer that the image tracks the newest Claude Code).
- **Project state**: delivers unit 2, the last unit of the mod-gap design · follows unit 1, merged at f54d2405 · not blocked (cite: docs/working/research-2026-12-22-mod-gap-design.md)
- **Task status**: complete (built, tested and reviewed; the host check below is owed)

## What exists

- `devcontainer-config/cc-isolated.sh`: `main` starts the container, runs `probe_boundary`, and on a failure re-runs `init-firewall.sh` and probes once more. `probe_boundary` used to end by writing the receipt (`record_verified_live`) and printing the "passed" and "Recorded" lines. `--probe-only` calls it on a branch of its own. [observed]
- `/opt/claude-workflows/scripts/cc-mod-check.sh`: root-owned in the image. Exit 0 all planted mods refused, 2 usage, 3 a mod loaded, 4 cannot tell; its finding goes to stderr and its success line to stdout. [observed]
- `devcontainer exec` runs as `remoteUser`, which is `node`, and starts `claude` the same way, so the check and the session find the same `claude` on `PATH`. [observed in `devcontainer.json`; the shared `PATH` is inferred]
- `scan_vis` (in `cc-exit-scan.sh`, sourced by the launcher): replaces control and non-ASCII bytes with `?`. [observed]

## Plan

Approach: `probe_mods` runs the check and refuses on any non-zero status; `finish_probe` calls it, writes the receipt, and prints the two lines. `main` calls `finish_probe` after its last `probe_boundary`, on both paths.

Steps: 1 launcher; 2 tests; 3 guides; 4 review. Order: `1 → [2, 3] → 4`. The test list is the brief's criterion 5, so `test-strategy` was not run again.

**Pre-mortem**: the design doc's "Pre-mortem" section, four stories. This unit carries the mitigation of story 2 (an update moves the option, and every recreated container updates itself into the same refusal): the message names the edit that stops the updates. Story 3 (the check goes quiet) is handled in the script; here any status but 0 refuses.

**Bypass families** (from the design's threat table), and what this check does about each:

- A mod planted by a script write, a symlink swapped for a real directory, a plugin cache rewrite or new install record, the project skills folder, `--plugin-dir` or `--plugin-url`: refused by the image's settings file. This check shows, on the version about to run, that four load paths (`--plugin-dir`, user skills, project skills, plugin cache) are still refused.
- A Claude Code that updates itself: this unit, from the next launch on. An update during a session is not checked until then.
- A synced account plugin, the dev-mods auto-enable, and settings an organization sends to the account: seen only when logged in. The check runs logged out, so it does not cover them.
- A replaced or patched Claude Code, or another `claude` or `python3` earlier on `PATH`: deliberate, out of scope in the design. A mod arriving by merge: refused like a project skill.
- Ways past the launcher's own step: the script missing or not executable (refused, tested), a wrong path or an added argument (tested), a passing line with a failing status (tested), a session started by `devcontainer exec` without the launcher (not covered, as for every other launch check).

**Failure modes and their guards**: the refusal re-runs the firewall script (kept out of `probe_boundary`; tested); the receipt is written before the check (tested); the script's 3 or 4 leaks out as the launcher's status, where they describe the exit scan (tested, always 1).

## Choices

None had three viable options, so divergent design was not run.

- *A refusal for any reason prints the same way forward.* The brief asks for the rebuild command and the update edit on each refusal. Only a missing script gets an extra instruction, `install.sh` first.
- *The script's lines are not indented.* Its verdict lines already start with `cc-mod-check:`.
- *A receipt that cannot be written now stops a launch.* Before, the launch path called `probe_boundary` inside an `if`, where a failed write went unnoticed and "Recorded" was printed anyway. `finish_probe` refuses and names the file.
- *The receipt holds the hash that was probed,* not the manifest's hash at the time of writing. The check widened the time in which a re-bless in another terminal could mark an unprobed config as verified (review pass 1, tested).
- *The guide's time-limit advice gains the launch.* `CC_MOD_CHECK_TIMEOUT` on the two `RUN` lines does not reach the launch check; `containerEnv` does.
- *Size.* `cc-isolated.sh` grows by about 35 lines, against the 25 estimated: three are the printed edit that stops the updates, and review added the receipt error and the advice to try the script's own way forward before a recreate.

## Invariants

- `probe_boundary` alone decides whether `init-firewall.sh` is re-run. [observed: tested]
- Claude's own exit status and the exit scan's 3 and 4 are unchanged. [observed: `main` after the check is untouched]
- The owner's choice of `latest` stands. [observed: no version or updater setting changed]

## Prior art

The other checks in `probe_boundary`: behavioural, refusing, with `rebuild_hint` as the way forward.

## Gotchas

- Failure-pattern grep: FP-117, FP-162, FP-201 (see Prior failures section)
- Failure-pattern skip: any fix commits here mend this unit's own review findings before it merges; none is a shipped bug
- bats `run` replaces `$output`, so an assert helper that uses `run ! grep` breaks its caller's later checks.
- `scan_vis` turns each byte of `—` into `?`, so text that goes through it is ASCII.

### Checks run

- `scripts/run-tests.sh` on the launcher's and the script's test files, and on the five other files that read the launcher: all pass. `scripts/hermeticity-lint --root .` passes.
- `scripts/confine-tests.sh --probe` exits 3 here, with this first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

### Prior failures

- **FP-117** (three exit states collapsed, unchecked published as detected): only exit 3 is worded as "a mod loaded".
- **FP-162** (a probe that could never pass): the pass case runs on both paths, and the host run below is what shows it on a real image.
- **FP-201** (a bare command failing with 3 taken for the function's own 3): the status is captured with `|| rc=$?`, and the launcher's own refusal is always 1.

## For the dev cycle

- **One owner entry to file after the merge (`Needs: you: terminal`).** It is the live check this unit's commit owes (`Live-verified: no`). It needs an image that holds f54d2405 and a launcher that holds this merge, so run it after the release that carries both is installed with `devcontainer-config/install.sh`. On the host:

  ```bash
  cc-isolated --probe-only ~/path/to/any/repo; echo "exit $?"
  ```

  Expected near the end, in this order, with another version and hash:

  ```
  Checking that Claude Code refuses mods (this can take about 65 seconds, or your CC_MOD_CHECK_TIMEOUT plus 5) …
  cc-mod-check: claude 2.1.356 refused all four planted mods (1 s)
  Boundary self-probe and mod check passed (canary invisible · … · firewall complete · mods refused).
  Recorded config 0123456789abcdef as verified live in /home/you/.config/claude-devcontainer/verified-live.sha256.
  exit 0
  ```

  A `PROBE FAIL (mods)` line and `exit 1` mean that it refused; the lines after it say what to do. The seconds in the second line are the script's own time, without what `devcontainer exec` adds: 5 or more would refute the design's guess that the check adds under 5 seconds to a launch.
- **Until that release, nothing changes on the host.**
- **Still wanted, and out of this unit's reach:** `scripts/cc-mod-check.sh` on the gate-code and enforcement lists (already a roadmap item), and the "WHERE THIS RUNS" part of its header, which names only the image build and now needs the launcher too; the comment at `devcontainer-config/Dockerfile:496` likewise names only the self-probe.

## Files read

Last verified: 2026-12-23

docs/working/briefs/2026-12-23-mod-check-at-launch.md
docs/working/research-2026-12-22-mod-gap-design.md
docs/working/research-2026-12-22-cc-mod-check-build.md
scripts/cc-mod-check.sh
devcontainer-config/cc-isolated.sh
devcontainer-config/cc-exit-scan.sh
devcontainer-config/devcontainer.json
devcontainer-config/Dockerfile
hooks/live-verify-gate.sh
guides/cc-isolated-usage.md
guides/devcontainer-setup.md
docs/failure-patterns.md
test/cc-isolated-functions.bats
