Commit: 27c2635a

# Security Review — feat/cc-mod-check (final confirming pass)

**Scope:** `git diff main...HEAD` at 27c2635a, in /workspace/.worktrees/wt-2026-12-22-cc-mod-check-build
**Date:** 2026-12-22
**Based on:** the merged fact-check results in shared4.md; my own runs on Claude Code 2.1.356; the vendor docs, fetched today

## Trust Boundary Map

```
B1: [mod written by a session, plugin or sync]  → [Claude Code's built-in guard, option from the root-owned file] → [hooks that answer tool calls]
B2: [claude's debug log, stderr, version text]  → [judge() / words()]                                             → [exit code and message of the gate]
B3: [Dockerfile constants, as root]             → [mkdir/printf/chmod]                                            → [/etc/claude-code/managed-settings.json]
B4: [settings delivered by an Anthropic org]    → [Claude Code's choice of one managed source]                    → [the policy in force in a logged-in session]
B5: [npm `latest` at build; later self-updates] → [build check only]                                              → [the claude that sessions run]
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: mods on disk | runtime-mutable | UNTRUSTED for code execution and tool answering |
| S2: claude's log, stderr, version | request-time | UNTRUSTED as a verdict unless recognised; display only |
| S3: the JSON and paths in the Dockerfile | code-constant | trusted (all sinks) |
| S4: `PATH`, `TMPDIR`, `CC_MOD_CHECK_TIMEOUT` | deploy-time in the build | trusted in the build; tampering later is deliberate, so out of scope (S1) |
| S5: the installed claude program | runtime-mutable (owned by `node`) | trusted only as of the build check |
| S6: server-managed settings of the logged-in account | runtime-mutable, outside the repo | trusted as an authority, but able to displace S3 |

The file and the check script are root-owned and the check runs as `node`, which fits H1. The diff assumes that a file Claude Code honours when logged out is also the policy in force when logged in. B4 is where that can fail.

## Findings

#### 1. Server-managed settings would silently displace the file, and neither the guide nor the check says so

**Severity:** Medium (skill floor rule: a named mechanism). S1 makes disclosure a sufficient fix.
**Location:** `guides/devcontainer-setup.md:211-212` (also `scripts/cc-mod-check.sh:26`)
**Boundary:** B4
**Move:** 1 and 11
**Confidence:** High for the documented mechanism. Low that it applies here: it needs a Team or Enterprise login (or a Claude apps gateway) that delivers a policy. I did not establish the owner's plan. Not executed, because it needs a login.
**Legibility-target:** for-author

**Evidence:**
- `guides/devcontainer-setup.md:211-212`:
  `- **What the check does not cover:** a logged-in session, where the server can send`
  `  feature flags, and a Claude Code that updated itself after the build.`
- `scripts/cc-mod-check.sh:26`: `# "Refused" covers a logged-out session with feature flags off, nothing more. No key or`
- Vendor docs, https://code.claude.com/docs/en/managed-settings.md, "How Claude Code combines managed sources": "Claude Code uses the highest-ranked source that delivers at least one policy key and ignores the rest rather than merging them, apart from the keys in [Keys read from every admin source]… Claude Code shows no warning for the sources it skips". Remote settings rank first and managed files third. `pluginConfigs` is not in the listed exceptions (that list says "include", so it may not be complete).

If the account's organization delivers even one unrelated policy key, the documented default is that the whole file is ignored. User mods then load, while the build check (logged out by design) has passed. No attacker is needed. The unit 2 launch check would also pass, because it uses the same logged-out script. The guide names only feature flags as the logged-in gap.

The file cannot fix this by itself: `managedSourcesBehavior: "merge"` is read only from the highest-ranked source.

**Recommendation:** Add one sentence to the guide bullet: "or an account whose organization sends its own managed settings: by default those replace this file, so the option must be set there too; `/status` names the source in use." Also add it to the unit 2 and Q-494 notes (Q-494 is the watch for the file working in a real image). No code change is needed.

#### 2. The exit 4 "admitted" row and the exit 3 row can misdirect the reader

**Severity:** Low (the gate fails closed; harm needs a later human edit)
**Location:** `guides/devcontainer-setup.md:398-400`
**Boundary:** B2
**Move:** 3
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Line 398: `| 3, plain run | `LOADED planted mods` | This version does not honour the managed file. Do not work around the check: the deny rules and hooks can be bypassed. |`
- Line 400: `| 4, with `admitted, did not run` | `cannot tell` | Treat it as `LOADED`: Claude Code let the mod in, and only the mod's own write failed. |`

This is the security side of fact-check claims 19-21. On `--control`, "admitted" is the wanted verdict and only the probe's write is broken. On a plain exit 3, a misspelled or missing file gives the same output as a bad version: my runs with no file, the short id and the top-level key all printed the same text. A reader could pin a version when the file is at fault.

**Recommendation:** The orchestrator's planned wording fixes cover both. Nothing more is needed.

#### 3. Claude's own text can still sit inside the script's sentence

**Severity:** Informational
**Location:** `scripts/cc-mod-check.sh:88`, `scripts/cc-mod-check.sh:98`
**Boundary:** B2
**Move:** 2
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Line 88: `words() { head -c 300 "$1" | tr -c '[:print:]' ' '; }`
- Line 98: `    125|126|127) unsure "claude did not start: $(words "$T/err")" ;;`

The text cannot start a line or carry control bytes, but it is not quoted or marked as claude's. It could contain "refused all four planted mods" in the middle of an exit 4 line. Stderr text appears only on exit 4, and the research doc already tells unit 2 to branch on the exit code and never on the text, so I see no path to a wrong verdict.

**Recommendation:** Optional: put `claude said: "…"` around it. Not worth another fix round alone.

#### 4. The evidence lapses after a self-update

**Severity:** Informational (stated residual risk, valid under S1; assigned to unit 2)
**Location:** `devcontainer-config/Dockerfile:570`
**Boundary:** B5
**Move:** 4
**Confidence:** High that the gap exists; no later version that drops the option is known
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `RUN /opt/claude-workflows/scripts/cc-mod-check.sh`. This is the last time the check runs, while the program stays owned by `node` and updates itself. The guide discloses this at line 212.

**Recommendation:** None here. Do not call the gap closed before unit 2.

### Bypass candidates tried

| Candidate | Result |
|---|---|
| Real run, no managed file | Executed: `--control` exits 0, plain exits 3 |
| Stand-in: empty, short id only, top-level key only | Executed: plain exits 3 each time |
| Stand-in: long id; both ids | Executed: plain exits 0; long id with `--control` exits 3 |
| Stand-in: malformed JSON | Executed: exits 4, passing on claude's own reason |
| Admitted plus left-out lines, unknown words, missing verdict, crash or timeout after four refusals | Read in `judge()` and `run()`: exit 4. The bats file has a stub case for each; I did not run it |
| Unwritable stdout | Not run by me; the fact-check reports exit 1, so still non-zero |
| User, project or `--settings` value set to `false` | Not re-run. Vendor docs say such values are ignored, and the design measured the same |

I found no input in the four planted load paths that gives exit 0 while a mod loads. The vendor's admin page also gives exactly this JSON and says the options are read only under `cc-plugin-sec-default@builtin`.

## Untested bypass candidates

- **Server-managed settings (Finding 1), synced account plugins, dev-mods, server feature flags:** need a login.
- **`--plugin-url`:** the design measured it as refused on 2.1.354; I did not repeat it.
- **A session-edited local cache of server-managed settings:** the vendor docs say such an edit can apply at startup. It needs a deliberate loop: out of scope (constraints S1).
- **A replaced `claude`, or another one earlier on `PATH`:** out of scope (constraints S1).

## Endorsement Claims

The check and the option as guardrails are left out, because untested candidates remain.

- **Claim:** The managed directory is set to mode 0755 and the file to 0444 in a `USER root` step, and no later instruction names either path.
  **Location:** `devcontainer-config/Dockerfile:564-570`
  **Evidence:** read-static
  **Verified:** read the instructions from line 488 to the end; a search of the Dockerfile shows no other `/etc/claude-code` line.
  **Not verified:** `stat` on both paths in a built image.
  **route: code-fact-check**
- **Claim:** The added root step runs `mkdir`, `printf` and `chmod` on constant text, with no build argument in it; both check steps run under `USER node`.
  **Location:** `devcontainer-config/Dockerfile:563-570`
  **Evidence:** read-static
  **Verified:** read each instruction and the `USER` line in force.
  **Not verified:** the npm package's install scripts at line 419, which run as `node`, as before this branch.
  **route: code-fact-check**
- **Claim:** The check script is root-owned and mode 0555 before its first run.
  **Location:** `devcontainer-config/Dockerfile:530-563`
  **Evidence:** read-static
  **Verified:** the `chown -R` and the `*.sh` `chmod 0555` over `/opt/claude-workflows` come before line 563, and `install.sh` lists `scripts` in `CLAUDE_HOME_SRC`.
  **Not verified:** the assembled payload in a real build.
  **route: code-fact-check**
- **Claim:** On 2.1.356, logged out, the plain check exits 0 with the long-id stand-in file and 3 with the short-id file, the top-level key or no file.
  **Location:** `scripts/cc-mod-check.sh:123-152`
  **Evidence:** executed
  **Verified:** ran each case through `etcredir`.
  **Not verified:** a root-owned file at the real path.
  **route: code-fact-check**

## Primitive sweep

Primitive: process execution

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/cc-mod-check.sh:93-94` | S4, S5 | `env -i`, `timeout`, quoted argv, no shell re-parse | cleared; no credentials passed |
| `devcontainer-config/Dockerfile:563,570` | S3 | absolute path to the root-owned copy | cleared |
| `devcontainer-config/Dockerfile:419` (install) | deploy-time build args | the refresh value is quoted and passed to `:`; `CLAUDE_CODE_VERSION` is unquoted, as before this branch | cleared |

Primitive: write or delete by constructed path

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/cc-mod-check.sh:54` (`rm -rf -- "$T"`) | S4 through `mktemp -d` | empty test, `--`, resolved path | cleared |
| `plant()` and `setup()` writes | S4 through `$T` | `printf` arguments; a failed write exits 4 | cleared |
| `devcontainer-config/Dockerfile:565-568` | S3 | constant path and text | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Server-managed settings silently displace the file; not disclosed | Medium | B4 | `guides/devcontainer-setup.md:211-212` | High mechanism, Low that it applies here |
| 2 | Exit 3 and exit 4 rows can misdirect | Low | B2 | `guides/devcontainer-setup.md:398-400` | High |
| 3 | Claude's text sits unmarked inside the script's line | Informational | B2 | `scripts/cc-mod-check.sh:88,98` | High |
| 4 | Evidence lapses after a self-update (disclosed) | Informational | B5 | `devcontainer-config/Dockerfile:570` | High |

## Overall Assessment

The design is sound for its threat model: a root-owned policy, a check that runs as the user whose read access matters, positive evidence required for every mod, and a control step that rules out dead probes. The most important thing to address is Finding 1, and one sentence in the guide does it; nothing found calls for a code change. Apart from these findings there are no others within the code paths read; endorsement claims are pending execution verification. The root-owned file at its real path has still not been seen working, and the first image build is what will show it.

I changed nothing in the worktree, and none of my probes is still running. My tracer logs are in /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/sec2.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the security-reviewer skill, returned as your final message."
- **Answered:**
  - Exit 0 while a mod loads: none found for the four planted paths when logged out. When logged in, Finding 1 is a documented way for the check to pass while mods load.
  - Ownership and mode: root, 0755 and 0444, by reading.
  - What runs as root: the only new root step is constant `mkdir`/`printf`/`chmod`.
  - Claude's own text: Finding 3; no effect on the exit code.
- **Out of scope:** the launch check (unit 2), a deliberately hostile loop (S1), the npm package's supply chain.
- **Escalate:** none.
- **Questions:** Does the owner's account belong to a Team or Enterprise organization that sends managed settings? `/status` in a logged-in session shows it. If not, Finding 1 is only a documentation gap.
- **Decisions:** Finding 1 is Medium because the skill's floor rule puts unlikelihood in Confidence. Finding 2 is Low because the gate still fails closed.
