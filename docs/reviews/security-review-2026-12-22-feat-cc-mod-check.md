Commit: c819b753

# Security Review — feat/cc-mod-check

**Scope:** `git diff main...HEAD` at c819b753 (full branch)
**Date:** 2026-12-22
**Based on:** the fact-check results in shared2.md, and docs/working/research-2026-12-22-mod-gap-design.md (context)

No HALT pattern matched. I found no in-scope way for the build check to exit 0 while one of its four planted mods loads. There are three findings: one Low and two Informational.

### Trust Boundary Map

```
B1 (new): [session-written plugin/skill files] → [Claude Code policy plugin, set by the /etc file] → [tool-call handling ahead of deny rules and hooks]
B2 (new): [claude's debug log + marker files] → [judge() and the verdict block] → [exit code → image exists or not]
B3 (new): [Dockerfile literal, written as root] → [root-owned /etc/claude-code] → [policy read by claude running as node]
B4: [npm registry, `latest`] → [build check] → [claude in the image] → [later self-update, unchecked]
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: planted or session-written mods | runtime-mutable | UNTRUSTED for code execution and tool answering |
| S2: claude's debug log, stderr and version text | build/run-time | Untrusted as a verdict unless recognised. Displayed only, never executed |
| S3: managed JSON literal in the Dockerfile | code-constant | Trusted (blessed config) |
| S4: `PATH`, `TMPDIR`, `CC_MOD_CHECK_TIMEOUT` | deploy-time in the build, session-mutable later | Trusted in the build. A session changing `PATH` is deliberate, so out of scope (S1) |
| S5: installed claude program | node-writable, self-updating | Checked at build only |

Mods enter from outside, and the root-owned file is what keeps them from being honoured. The check turns Claude Code's own log into a gate verdict. The gate's logic sits in the root-owned `/opt/claude-workflows` payload, which fits H1.

### Findings

#### 1. The guide says the control "may still hold" on an exit 4 where it probably does not

**Severity:** Low
**Location:** `guides/devcontainer-setup.md:400`
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** High (wording); Low (chance of it happening)
**Legibility-target:** for-author

**Evidence:**
- `guides/devcontainer-setup.md:400`: `| 4 | `cannot tell` | No verdict: Claude Code did not start, ran out of time, or logs in words the script does not know. The control may still hold, but nothing shows it. |`
- `scripts/cc-mod-check.sh:127`: `admitted) odd+=" $m(admitted, did not run)" ;;`

In a plain run, exit 4 also covers "admitted, did not run": Claude Code accepted the mod, but its marker write failed (for example, `$.fs.write` was renamed). In that case the managed file is not being honoured. The row tells the owner the opposite, and lines 423-424 then point to editing `judge()`. An owner in a hurry could loosen the check on a version that accepts mods. The gate itself still fails closed. This is the security side of fact-check claim 18b.

I rated it Low, below the skill's Medium floor, because the code violates no property. Harm needs a later human edit.

**Recommendation:** Add to the row: "If the line says `admitted, did not run`, treat it as exit 3: the mod was accepted, and only the probe's write failed."

#### 2. The build verdict stops applying once Claude Code updates itself

**Severity:** Informational (stated residual risk, valid under S1; assigned to unit 2)
**Location:** `devcontainer-config/Dockerfile:569`, `guides/devcontainer-setup.md:211-212`
**Boundary:** B4
**Move:** 4 (check-to-use gap)
**Confidence:** High that the gap exists. No version that drops the option is known.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `Dockerfile:569`: `RUN /opt/claude-workflows/scripts/cc-mod-check.sh`
- Guide 211-212: `- **What the check does not cover:** a logged-in session, where the server can send` / `  feature flags, and a Claude Code that updated itself after the build.`

The file persists across updates. What lapses is the evidence that the running version honours it. The branch discloses this.

**Recommendation:** No change here. Until unit 2 lands, do not describe the gap as fully closed.

#### 3. Some load paths and the logged-in state are not exercised

**Severity:** Informational
**Location:** `scripts/cc-mod-check.sh:119`, `scripts/cc-mod-check.sh:26-27`
**Boundary:** B1
**Move:** 11 (bypass enumeration)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Line 119: `for m in flag user project cache; do`
- Lines 26-27 (numbering of the script file): `# "Refused" covers a logged-out session with feature flags off, nothing more. No key or` / `# login is passed on, so no request reaches a model.`

`--plugin-url`, synced account plugins and dev-mods are not planted. The design measured `--plugin-url` as refused on 2.1.354. The other two are inferred. The script header and the guide both state the logged-out limit, and the success line says only "all four planted mods", so nothing is overclaimed. Q-494 (the watch for the file working in a real image) already requires a logged-in observation.

**Recommendation:** Keep Q-494 open until that logged-in observation is made.

### Bypass candidates for the check and the file

| Candidate | Result |
|---|---|
| No file; short id only; top-level key only | Executed: plain run exits 3 for each |
| Long id | Executed: plain exits 0, `--control` exits 3 |
| Malformed JSON file | Executed: exits 4 in both modes |
| Policy in a drop-in, no main file | Executed: plain exits 0, `--control` exits 3. Mods really are refused, and a pre-existing policy cannot fake the control |
| Session-like environment: traffic-disabling variable removed, `NODE_OPTIONS` and `DISABLE_ERROR_REPORTING` set as in the container | Executed on an edited scratch copy: exits 3 with no file, 0 with the long id. The refusal does not depend on that variable |
| "Left out" plus "admitted" or unknown words for one mod; missing verdict; crash, kill or timeout after four refusals | Read in `judge()` and `run()`, and covered by the stub tests, which pass: exit 4 |
| Lower-tier settings set the option to false or disable the policy plugin | Design measurement on 2.1.354, not re-run by me: mods stayed out |
| File unreadable to `node` (fails open) | Read: `chmod 0444` and `0755` are set, and the check runs as `node`, so the build would stop |

Every executed run used Claude Code 2.1.356 through `etcredir`, with a stand-in file owned by `node`.

## Untested bypass candidates

- **Synced plugins, dev-mods, server-sent flags:** need a login.
- **A user mod named like the built-in policy plugin:** my probe was blocked by the repo's write guard, because its text named plugin config paths. I did not pursue it. It would take deliberate construction: out of scope (constraints S1).
- **A replaced `claude`, or another one earlier on `PATH`:** not tested; out of scope (constraints S1).

### Endorsement Claims

The check and the managed file are left out of this section, because they have untested bypass candidates.

- **Claim:** The managed file's directory ends as mode 0755 and the file as 0444, both created by root, and no later instruction changes them.
  **Location:** `devcontainer-config/Dockerfile:563-569`
  **Evidence:** read-static
  **Verified:** read the instructions; `USER root` precedes the `RUN`, and only `USER node` and the check follow. No earlier line in the Dockerfile creates `/etc/claude-code`.
  **Not verified:** `stat` on the path in a built image.
  **route: code-fact-check**
- **Claim:** The new root step runs `mkdir`, `printf` and `chmod` on constant text, with no build argument or session input. Both runs of `claude` are under `USER node`.
  **Location:** `devcontainer-config/Dockerfile:562-569`
  **Evidence:** read-static
  **Verified:** read each instruction and its effective user.
  **Not verified:** the npm package's install scripts, which run as `node` at line 36 of the diff hunk's install step, as they did before this branch.
  **route: code-fact-check**
- **Claim:** The check script is made root-owned and mode 0555 before its first use.
  **Location:** `devcontainer-config/Dockerfile:530-562`
  **Evidence:** read-static
  **Verified:** the `chown -R` and `chmod` over `/opt/claude-workflows` precede line 562, and `install.sh:146` stages `scripts` into the payload.
  **Not verified:** the assembled payload in a real build.
  **route: code-fact-check**

### Primitive sweep

Primitive: process execution

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/cc-mod-check.sh:89-90` | S4 `PATH`, S5 | `env -i`, `timeout`, quoted arguments, no shell re-parse | Cleared. No credentials passed; `PATH` tampering is out of scope |
| `devcontainer-config/Dockerfile:562,569` | constant | absolute path to the root-owned copy | Cleared |
| Install `RUN` using `CLAUDE_CODE_REFRESH` | deploy-time argument | quoted, passed to `:` | Cleared |

Primitive: file write or delete by constructed path

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| EXIT trap, `rm -rf -- "$T"` | S4 `TMPDIR` through `mktemp -d` | empty check, `--`, resolved path | Cleared |
| `plant()` and `setup()` writes | S4 through `$T` | values passed as `printf` arguments; failure exits 4 | Cleared. A quote in `TMPDIR` would break the generated files, so mods could not load and the result would be exit 4 or 3 (by reading) |
| `devcontainer-config/Dockerfile:564-567` | S3 | constant path and text | Cleared |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Guide misreads "admitted, did not run" as possibly fine | Low | B2 | `guides/devcontainer-setup.md:400` | High |
| 2 | Verdict lapses after a self-update (disclosed, unit 2) | Informational | B4 | `devcontainer-config/Dockerfile:569` | High |
| 3 | Load paths and login state not exercised (disclosed) | Informational | B1 | `scripts/cc-mod-check.sh:119` | Medium |

### Overall Assessment

No findings block the merge within the code paths read; endorsement claims are pending execution verification. The design is sound: the policy is root-owned, the check runs as the user whose read access matters, and a refusal needs positive evidence for every mod. The control step means a refusal cannot come from broken probes. The most useful fix is one sentence in the guide's exit 4 row. The root-owned file at its real path has not been seen working, and only the first image build can show that. `test/scripts/cc-mod-check.bats` ran to case 21; I viewed only the last four results, all ok. The worktree is unchanged by me, and no probe of mine is still running.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the security-reviewer skill, returned as your final message."
- **Answered:**
  - Exit 0 while a mod loads: none found for the four planted paths. The untested paths are listed above.
  - Ownership and mode: root, 0755 and 0444, by reading.
  - What runs as root: only the constant `mkdir`/`printf`/`chmod` step is new.
- **Out of scope:** the launch-time check (unit 2), a deliberately hostile loop (S1), and the npm package's own supply chain.
- **Escalate:** none.
- **Decisions:** Finding 1 is Low rather than Medium because the gate fails closed and harm needs a later human edit. Findings 2 and 3 are Informational because the branch states them as residual risk.
