Commit: f5788ccc

# API Consistency Review — research/mod-gap-design (the `cc-mod-check` surface)

**Scope:** `git diff main...HEAD`, limited to the interface the design defines: the `cc-mod-check` sketch, the Dockerfile sketch, and build units 1 and 2
**Date:** 2026-12-21
**Based on:** merged fact-check results in `critic-shared.md` (three replicates). Its launch-mode false-pass finding is not repeated here.

DOC = `docs/working/research-2026-12-22-mod-gap-design.md`. SKETCH = `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`. I ran the sketch against a stub `claude` in my scratch directory. No Docker or real `devcontainer` CLI was available.

## Baseline Conventions

- **Unknown arguments.**
  - `scripts/run-tests.sh`, `confine-tests.sh` and `test-run-report.sh` refuse them, as do `build-loop.sh`, `dev-cycle.sh` and the host tools.
  - `confine-tests.sh`, `test-run-report.sh` and the host tools exit 2. `dev-cycle.sh` and `skill-usage-report.sh` exit 1.
  - Most print their header block on `-h|--help`.
- **Exit codes.**
  - Log row 58, for host tools: 0 success, 1 error or declined, 2 bad usage, with tool-specific codes from 3 up.
  - `cc-verify.sh`: 1 is an error, 3 is "the check failed".
  - `confine-tests.sh`: 3 is "no usable primitive".
- **Environment variables.** Documented in the header. `health-check.sh` marks test-only seams as such.
- **`probe_boundary` checks.**
  - Each runs through `devcontainer exec "${dc[@]}"`.
  - Each is silent on success and prints `PROBE FAIL (<label>): …` on stderr.
  - Each adds to `failures`, and calls `rebuild_hint` where a recreate is the fix.
  - One final pass line names every check. The same list is in `guides/cc-isolated-usage.md`.
- **File homes.** `cc-*` files are in `devcontainer-config/`. No `cc-*` file is in `scripts/`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `scripts/cc-mod-check.sh` | command | `cc-verify.sh`, `cc-push.sh`, `cc-first-open.sh`; in `scripts/`: `health-check.sh` | `devcontainer-config/cc-*.sh`, `scripts/*.sh` | Slight deviation: first `cc-` file in `scripts/` (finding 5) |
| `--control` | flag | `--probe`, `--no-loopback`, `--check` | `scripts/confine-tests.sh:64-65`, `devcontainer-config/cc-verify.sh:5` | Consistent long-flag shape; the meaning is new and the header explains it |
| `CC_MOD_CHECK_TIMEOUT` | env var | `CC_VERIFY_ROOT`, `FO_TIMEOUT`, `HEALTH_CHECK_JOBS` | `devcontainer-config/cc-verify.sh:27`, `cc-first-open.sh:18`, `scripts/health-check.sh` | Name consistent; undocumented in the header (finding 1) |
| exits 0 / 1 / 3 | exit codes | 0/1/2/3 | `cc-verify.sh:19-21`, `confine-tests.sh:27`, log row 58 | No 2; 1 is overloaded (findings 1 and 2) |
| `cc-mod-check: …` | message prefix | `confine-tests: unknown flag` | `scripts/confine-tests.sh:75` | Consistent |
| `/etc/claude-code/managed-settings.json` | config path | `/etc/cc-egress-profile`, `/etc/cc-config-hash` | `devcontainer-config/Dockerfile:532-535` | Name fixed by Claude Code; root-owned and 0444 matches its neighbours |
| `PROBE FAIL (…)` label for the mod check | message label | `(firewall)`, `(config identity)`, `(image provenance)` | `devcontainer-config/cc-isolated.sh:629-728` | DOC does not name one (finding 3) |

## Findings

#### 1. A mistyped flag, `--help` or an extra argument silently runs the other mode and can exit 0

**Severity:** Inconsistent
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:13`
**Move:** Verify error consistency
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:
```
want=refused; [ "${1:-}" = --control ] && want=loaded
```

With a stub `claude` that finishes and loads nothing:

| Arguments | Output | Exit |
|---|---|---|
| `--control` | "loaded only 0 of 2" | 1 |
| `--contrl` | "refused both planted mods" | 0 |
| `--help` | "refused both planted mods" | 0 |
| `x --control` | "refused both planted mods" | 0 |

The two modes want opposite results, so a wrong argument turns a failing control into a pass. The control is the step that proves the probe mod is not a dud. Sibling scripts refuse unknown arguments (`scripts/confine-tests.sh:74-77` exits 2).

`CC_MOD_CHECK_TIMEOUT` is also missing from the usage block. A junk value exits 3 with a message blaming `claude plugin validate`.

**Recommendation:** In unit 1:
- Parse with a `case`: no argument, `--control`, `-h|--help` (print the header), and anything else or a second argument to exit 2 with usage.
- Add exit 2 and the environment variable, marked as a test seam, to the header.
- Add bats cases for each. DOC:242 covers only "every exit in the check table", which has no usage row.

#### 2. Exit 1 means "a mod loaded" here, but its caller will also see 1 for ordinary errors

**Severity:** Inconsistent
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:8-9`; DOC:179-181, DOC:249
**Move:** Trace the consumer contract
**Confidence:** High on the convention clash; Medium on the `devcontainer exec` status, which I did not run
**Legibility-target:** for-author

Evidence:
```
# Exit: 0 as expected; 1 the opposite; 3 cannot tell (no session, one that
# did not finish, dud mod).
```
Nearest `cc-` neighbour, `devcontainer-config/cc-verify.sh:19-21`:
```
# EXIT STATUS (decision log row 58): 0 the check passed and teardown was clean;
# 1 an error, a refusal, a declined prompt or an incomplete teardown; 2 bad
# usage; 3 the check failed.
```

The two `cc-` checks give 1 and 3 roughly opposite meanings. `confine-tests.sh` does use 3 for "cannot do the job", so the sketch is not alone.

The practical risk is in unit 2, which has separate "mod loaded", "cannot tell" and "script missing" cases. A stopped container or a `devcontainer` error can plausibly return 1 as well. A launcher that maps 1 to "a planted mod loaded" would then report a security failure that did not happen. A missing script gives 126 or 127, which the table does not list.

**Recommendation:**
- Keep 0/1/3, and say in the header that they differ from `cc-verify`'s.
- In `probe_boundary`, refuse on any non-zero status and relay the script's own message as the reason, as the other checks do.
- Say "mod loaded" only when the script's `LOADED` line is present. Treat every other failure as "could not be checked".

#### 3. Unit 2's file list leaves out parts of the `probe_boundary` contract

**Severity:** Inconsistent
**Location:** DOC:244-249
**Move:** Trace the consumer contract (documentation and test drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
| `devcontainer-config/cc-isolated.sh` | one check in `probe_boundary`, about 8 lines, after the firewall one |
| `test/cc-isolated-functions.bats` | pass; mod loaded; cannot tell; script missing. The last three refuse and print the way forward |
```

An eighth check also touches these places, none of which DOC mentions:

- **The pass line** (`cc-isolated.sh:740`) names all seven checks: `Boundary self-probe passed (canary invisible · … · firewall complete)`.
- **The operator guide**, `guides/cc-isolated-usage.md`:
  - Line 91 says "seven checks" and line 1032 says "unless all seven pass", followed by a list.
  - Its troubleshooting table has `PROBE FAIL` entries.
  - Unit 1 edits only `guides/devcontainer-setup.md`, whose "Reading a failure" list (354-358) also needs the new label.
- **The test stub** `smart_devcontainer_stub` ends in `*) exit 0 ;;` (`cc-isolated-functions.bats:1373`). Existing tests will therefore pass whether or not the launcher calls the right path.
- **Success output.** The sketch prints a success line on stdout, and DOC:132 expects it at every launch. The other checks are silent on success.

**Recommendation:**
- Add `guides/cc-isolated-usage.md` and the pass line to unit 2.
- Fix the label now, for example `PROBE FAIL (mods)`.
- Capture the script's combined output and print it only on failure. Put "planted mods refused" in the pass line, and change DOC:132's observable to match.
- Give the stub its own arm, and assert the full `/opt/claude-workflows/scripts/cc-mod-check.sh` path in `$DC_LOG`. DOC never states that path for unit 2, and `~/.claude/scripts` would be a link `node` can replace.
- The stub arm does not collide with Q-487. That branch's hunks in this file are at lines 920-940, and the stub is at 1352.

#### 4. The refusal names two remedies without a usable spelling for either

**Severity:** Minor
**Location:** DOC:169
**Move:** Verify error consistency
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
If auto-update brings the bad version back, the owner can turn auto-update off or set a version until it is fixed. The message should name both.
```

Existing `PROBE FAIL` messages and `rebuild_hint` give commands to paste. "Turn auto-update off" and "set a version" are not commands. The version is the build argument `CLAUDE_CODE_VERSION` (`devcontainer-config/devcontainer.json:29`). No auto-update switch exists in `devcontainer-config/` or the guides. Either change alters blessed config, so it needs a re-bless and a recreate.

Pinning alone may also not hold, because the container updates itself after it starts.

**Recommendation:** Have unit 2 print `rebuild_hint`, then point to a short guide entry. That entry should give the exact `devcontainer.json` settings, the re-bless step, and whether a pin also needs auto-update off.

#### 5. The placement works, but its gate status is not stated

**Severity:** Minor
**Location:** DOC:150, DOC:253-255
**Move:** Check naming against the grain; trace the consumer contract
**Confidence:** High on the facts; Medium on the GATE_CODE reading
**Legibility-target:** for-author

Precedent: `cc-` prefix for launcher and container tools used in `devcontainer-config/cc-*.sh`

Evidence:
```
- *Where the check script lives:* `scripts/`, because that folder already reaches the image root-owned. `devcontainer-config/` would mean editing two file lists.
```

The placement reason holds: `install.sh:146` stages `scripts`, and `enforcement_files()` hashes everything under `claude-home`, so the script is part of the blessed config. Three consequences are not recorded:

- **No trailer gate.** `hooks/live-verify-gate.sh:116` matches only `devcontainer-config/` paths. A later edit to `scripts/cc-mod-check.sh` needs no `Live-verified:` trailer, although the script decides whether a launch proceeds. `init-firewall.sh`, the comparable in-container script, does need one.
- **GATE_CODE (escalation 3).** The current pattern covers only the merge gate and dev-cycle code. `confine-tests.sh` and the live-verify hook gate things too and are not in it, so by precedent this script need not be. H1's success line reads more broadly ("a new gate or reviewer path is added to GATE_CODE"). Adding it would edit `scripts/lib/dev-cycle-read.sh`, which the self-merge floor refuses, and would break the literal pinned at `test/scripts/build-loop-orchestrator.bats:640`.
- **Visible outside the container.** `scripts/` is also shared to bare hosts, where there is no managed file. Run there, the script would report "LOADED 2 of 2", which is correct but alarming.

**Recommendation:** Keep the name and location. In DOC's policy paragraph, state that the script is outside GATE_CODE and why, and that edits to it carry no trailer. If a trailer is wanted, extend the `enforcement=` pattern as a separate change, since tests pin it to `enforcement_files()`. In the script header, say it is meant to run inside cc-isolated.

## What Looks Good

- Reusing `probe_boundary` and `rebuild_hint` gives one place that refuses a launch, which fits S3.
- "Cannot tell" has its own non-zero code, as `confine-tests.sh` does, and fits H2.
- Diagnostics go to stderr with the command name as prefix, and they include the Claude Code version.
- The Dockerfile sketch matches the ownership and mode of the existing `/etc/cc-*` files and ends as `USER node`.
- `test/scripts/cc-mod-check.bats` follows the layout for tests of `scripts/`.
- The change is additive. No existing flag, exit code or file changes meaning.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Unknown arguments run the other mode and can exit 0; no exit 2 or `--help` | Inconsistent | SKETCH:13 | High |
| 2 | Exit 1 means "mod loaded" but also covers ordinary errors; opposite to `cc-verify` | Inconsistent | SKETCH:8-9, DOC:249 | High / Medium |
| 3 | Unit 2 omits the pass line, the usage guide, the label and the stub arm | Inconsistent | DOC:244-249 | High |
| 4 | Refusal remedies have no usable spelling | Minor | DOC:169 | High |
| 5 | Script's gate status is unstated; first `cc-` file in `scripts/` | Minor | DOC:150, 253-255 | High / Medium |

## Overall Assessment

The design fits the repo's patterns, and nothing in it breaks an existing consumer. All five findings can be fixed in the design text or while building units 1 and 2. Finding 1 matters most, because a one-character slip in the Dockerfile could turn the control step into a pass. Findings 2 and 3 should be settled before unit 2's brief is written, since they decide what the launcher prints and which files the unit touches.

## Goal-Alignment Note

- **Success criterion:** "an API consistency review structured per the api-consistency-reviewer skill, returned in the final message."
- **Answered:** the command's flag, exit codes, messages and environment variable; its fit with sibling check scripts and `probe_boundary`; file placement for both units; escalation 3 (GATE_CODE), by precedent.
- **Out of scope:** the launch check's false pass, feature-flag evaluation and load-path coverage (escalations 1, 2 and 4, for security-reviewer). Pagination and versioning moves do not apply.
- **Escalate:** whether H1's success line is meant to cover launch gates as well as merge gates. If it is, unit 1 cannot be self-merge as DOC:253 says. The exit status `devcontainer exec` returns for its own failures also needs a check on a host.
