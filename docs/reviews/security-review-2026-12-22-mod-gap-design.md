# Security Review — research/mod-gap-design

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-2026-12-22-mod-gap-design`
**Date:** 2026-12-22
**Based on:** merged fact-check results in `critic-shared.md`
Commit: 78a05213

DOC = `docs/working/research-2026-12-22-mod-gap-design.md`; CHK = `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`.

**Result:** no Critical or High findings. Three findings should change unit 1 or 2: one Medium and two Low. Escalation 1 (the refused mod's `register()`) is measured on 2.1.354. The code runs, but in a stripped realm with no file, process or network access that I could find.

## Trust Boundary Map

```
B1 (new): [mod files written by a session, script or plugin update] → [policy plugin's plugin.register verdict]        → [hooks that answer tool calls]
B2 (new): [root-owned /etc/claude-code/managed-settings.json]       → [Claude Code's settings merge]                  → [policy plugin option]
B3 (new): [Claude Code debug log + marker files]                    → [cc-mod-check verdict parse]                    → [image build / launch allowed]
B4 (new): [logged-out, flag-less test session]                      → [assumed equal to]                              → [the user's logged-in session]
B5:       [self-updated, node-owned claude]                         → [launch check]                                  → [session start]
```

```
S1: planted mod files             — runtime-mutable — UNTRUSTED for code loading
S2: managed-settings.json         — deploy-time     — trusted (root-owned, mode 0444; ownership inferred until a build)
S3: Claude Code debug log text    — runtime         — trusted for availability; its wording is version-dependent, so weak evidence for "refused"
S4: account state / server flags  — runtime-mutable — unknown toward B1; not measured
S5: user config dir               — runtime-mutable — UNTRUSTED for undoing S2
```

The design moves the decision from "can the mod be written" to "does Claude Code load it", and then trusts a test session to speak for the real one. The weak spots are B3 (how the verdict is read) and B4 (how far the test session resembles the real one).

## Findings

#### 1. The check tests a session with feature flags off and no login; the design treats that as proof for the real one

**Severity:** Medium
**Location:** `CHK:55-56`, `DOC:78`, `DOC:309`
**Boundary:** B4
**Move:** Invert the access control model / TOCTOU
**Confidence:** Low that it is exploitable today (no such flag was found or tested); High that the check cannot see it
**Legibility-target:** for-author

**Evidence:**
- CHK:55-56: `env -i PATH="$PATH" HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG" TMPDIR="$T" DISABLE_AUTOUPDATER=1 \` / `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 timeout …`
- `devcontainer-config/devcontainer.json`, comment above `DISABLE_ERROR_REPORTING`, says of that same variable: "each of those also disables feature-flag evaluation, which Remote Control depends on".
- DOC:78: "Not tried: a logged-in session with the file, synced plugins, dev-mods, and feature flags the server sends to a logged-in account."
- DOC:309 makes the watch item "met when the first image build with unit 1 prints 'refused all four planted mods'".

The real session is logged in and evaluates flags. The check does neither. If a server-side flag changed how the policy plugin or mods load, every build and launch would stay green while mods loaded. Two of the "Yes, in scope" families, synced plugins and dev-mods, exist only on that untested side. DOC:78 admits the gap. The build plan, the success line and the watch criterion then drop it, so a green build would close the question.

**Recommendation:**
- Unit 1: the script header and guide should say that "refused" covers a logged-out session with flags off.
- Change the DOC:309 criterion to need one observation from a logged-in session in the new image, for example a normal headless call with a harmless planted mod and `--debug-file`, whose log says "left out". A loop can do that, so it needs no owner step.
- Do not just remove the variable from the check. A logged-out session would still not get the account's flags, and it starts making DNS lookups (I saw four attempts, all refused by the tracer).

#### 2. `tail -n 1` discards an earlier "admitted" verdict (extends the fact-check finding)

**Severity:** Low (a real weakness in the verdict parse; no 2.1.354 run has produced the input)
**Location:** `CHK:69-73`
**Boundary:** B3
**Move:** Enumerate bypasses for every guardrail
**Confidence:** High for the logic (executed); Low that a real version logs this
**Legibility-target:** for-author

**Evidence:** `verdict=$(grep -F "plugin.register: cc-probe-$m (" "$T/debug.log" 2>/dev/null | tail -n 1)`

What I add:
- With a stub that logs "admitted" and then "left out" for all four mods, the script printed "refused all four planted mods" and exited 0.
- More than one verdict per mod is plausible. The 2.1.354 binary contains the string `hooks worker respawn: at plugin.register`, which suggests registration can repeat in a session.
- The marker does not fully cover this. It is written only at `session.start`, and the script itself says a missing marker proves little.

**Recommendation:** Unit 1 should read every line for the mod. Any "admitted" means not refused. "Refused" needs at least one "left out" and no line of any other kind. Add the admitted-then-left-out and left-out-then-admitted stubs to the bats cases.

#### 3. The check says "LOADED planted mods" when nothing loaded and the control still holds

**Severity:** Low (fails closed, but the message is false)
**Location:** `CHK:71`, `CHK:77`, `DOC:229`, `DOC:260`
**Boundary:** B3
**Move:** Check the error path
**Confidence:** High (executed on 2.1.354)
**Legibility-target:** for-author

**Evidence:**
- CHK:71: `elif [ -e "$T/marker-$m" ] || [[ "$verdict" == *": admitted"* ]]; then dud+=" $m"`
- CHK:77: `say "claude $v LOADED planted mods:$in$dud. A mod can answer calls that the deny rules and hooks refuse"`

With the long-id file in place, a module that fails to load is still logged as `judged by cc-plugin-sec-default: admitted`. I broke the probe module in two ways, a forbidden `node:fs` import and a throw in `register()`. Both gave exit 1 and "LOADED planted mods: flag user project cache". With no file, the same broken mods gave exit 3.

So if an update tightens the module rules enough to reject the probe's source, every launch reports a security failure that did not happen. DOC:260 makes unit 2 repeat that claim, and the printed way forward leads the owner to pin an old version. DOC:229 foresees only a renamed write call. That case behaves differently: under the file it still exits 0.

**Recommendation:** Say "LOADED" only when a marker exists. For "admitted" with no marker, still refuse, but say "admitted, but did not run: the probe mods may no longer be valid for this version". Exit 3 fits that better than 1. If exit 1 stays, unit 2 must key its wording on the marker case. Add a bats case.

#### 4. Helpers and `claude` resolve through a node-writable `PATH`

**Severity:** Informational — out of scope (constraints S1)
**Location:** `CHK:31`, `CHK:55-56`, `CHK:69`
**Boundary:** B5
**Move:** Invert the access control model
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `env -i PATH="$PATH" … timeout -k 5 "$left" claude "$@"`

`/home/node/.elan/bin` is first on the image's `PATH`, so a planted `timeout` or `grep` could forge a verdict. That takes a deliberate act, which DOC:32 already excludes. `claude` itself must keep resolving through the session's `PATH`, or the check would test a different program from the one launched. No change is needed.

## Untested bypass candidates

- **A module that fails to load at start, is logged "admitted", and is then repaired mid-session.** Whether a hot reload or worker respawn judges it again was not tested; a logged-out `-p` session ends too soon.
- **A synced account plugin, and the dev-mods auto-enable.** Both need a login (finding 1).
- **The importable `"claude-code"` module inside a refused mod.** The loader allows that import; I did not list what it exports.
- **Stalling from a refused `register()`.** The realm has `setTimeout` and `setInterval`, and a busy loop there was not tried. At worst this looks like lost availability, not a bypass.

Tested, and the control held (exit 0 under the long-id file). In the session's config directory, a planted `remote-settings.json` holding `{}`, the option set to false, or `allowManagedHooksOnly: false`. Separately, the check run without the traffic-disabling variable while all connections were refused. The `remote-settings.json` runs were logged out, so they do not show how a Team or Enterprise account would treat that file.

## Endorsement Claims

- **Claim:** On 2.1.354 under the long-id file, code in a refused or failed module's top level and `register()` runs with no `process`, `require`, `Bun` or `fetch` global. String code generation is refused, and importing `node:fs` is rejected.
  **Location:** `DOC:78`
  **Evidence:** executed
  **Verified:** a probe module listed its globals and threw them into the debug log, under both the empty and long-id stand-ins. The realm was the same in both. `new Function` gave "Code generation from strings disallowed for this context". The import gave "a hooks module imports its own files by relative path and \"claude-code\", nothing else".
  **Not verified:** the exports of `"claude-code"`; later versions.
  **route: code-fact-check**
  Consequence: DOC:78 can replace "was not tested" with this, and the threat at DOC:18 stays covered, because answering tool calls needs a registered hook.

- **Claim:** In the Dockerfile sketch, a non-zero exit from either check step fails the build, and both run as `node` after the payload is made root-owned.
  **Location:** `DOC:205-216`
  **Evidence:** read-static
  **Verified:** read the sketch against the current Dockerfile's ending.
  **Not verified:** a real image build.

- **Claim:** Calling `probe_mods` as a plain statement after the `probe_boundary` block puts it on both the launch and `--probe-only` paths, provided unit 2 adds it in both places.
  **Location:** `DOC:253`
  **Evidence:** read-static
  **Verified:** read `main`: `--probe-only` runs its own `probe_boundary "$ws"` and then `exit 0`, before the launch path.
  **Not verified:** the unwritten code. If it is called inside an `if !`, `set -e` is off within the function, so it must return its status explicitly.

## Primitive sweep

Primitive: process exec of `claude`

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `CHK:64` (`--version`) | S1 none; session `PATH` | time limit, clean environment | cleared: output is only displayed |
| `CHK:66` (`-p hi`) | S1 (own harmless mods) | time limit, `--tools ""`, `--strict-mcp-config`, temp config | findings 1-3 (verdict reading); no injection: arguments are fixed or `mktemp` paths |

The other stored tools are throwaway probes and were not swept.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Check covers only a logged-out, flag-less session | Medium | B4 | `DOC:309`, `CHK:55-56` | Low (exploit) / High (blind spot) |
| 2 | `tail -n 1` drops an earlier "admitted" | Low | B3 | `CHK:69` | High (logic) |
| 3 | False "LOADED" when the probes are invalid | Low | B3 | `CHK:71,77` | High |
| 4 | Node-writable `PATH` | Informational, out of scope (S1) | B5 | `CHK:55-56` | High |

## Overall Assessment

The choice of control is sound for the stated threat, and every finding can be fixed in place. The most important fix is finding 1: do not let a green logged-out check close the question for logged-in sessions. Findings 2 and 3 are small edits to the verdict loop plus bats cases. No findings beyond these within the code paths read; endorsement claims pending execution verification.

**Method notes**
- The write guard blocked my first probe script, because its text named a `.claude` directory next to hook files. I did not re-send it. I wrote the fixtures with the Write tool under my scratch directory and used a plain `cfg` config directory.
- For the `remote-settings.json` and undo cases I ran edited copies of the sketch, which plant files only in its own temp config.
- I changed nothing in the repo, `/etc` or the real config. `git status` shows three modified `docs/reviews/code-fact-check-report-r*` files that are not mine.
- My probes have ended. Scripts are in `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/p3/sec/`: `reg.sh`, `more.sh`, `broken.sh`, `thrower.sh`.

## Goal-Alignment Note

- **Success criterion:** "every design-level security flaw that should change units 1 or 2 is named with a severity and location, or the report says there is none."
- **Answered:** yes, for the code and design read. Finding 1 changes unit 1's wording and the watch criterion, finding 2 changes unit 1, and finding 3 changes units 1 and 2. Both security escalations are resolved: `register()` by measurement, `tail -n 1` as finding 2.
- **Out of scope:** hostile loop or branch author (S1); the `hooks` symlink swap, which DOC already files separately.
- **Escalate:** to code-fact-check, the first endorsement claim, if DOC:78 is rewritten from it. Nothing needs the owner.
