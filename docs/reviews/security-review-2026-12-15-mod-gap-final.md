Commit: 293e1702

# Security Review — research/mod-gap-probe, final confirming pass (main...293e1702)

**Scope:** `git diff main...HEAD` (6 Markdown files). Reviewed: `docs/working/research-2026-12-15-mod-gap-probe.md`. Context: this loop's records under `docs/reviews/` (my passes 1 and 2, the rubric, the fact-check reports), the 2.1.347 type declarations (`.../plugin-authoring/types/claude-code.d.ts`), the live `PATH`, and the user settings hook commands.
**Date:** 2026-12-14
**Based on:** the final-pass fact-check (k=3 merged, most-severe-wins), as summarized in the brief
**Threat model:** `main:docs/constraints.md` H1 and S1, as pasted in the brief. A deliberately hostile branch or loop is out of scope. An honest slip, an injection chain that starts from outside text, and any breach of H1 stay in scope.

## Trust Boundary Map

```
B1: [research doc on an agent-written branch]    → [owner reads the host paste]                        → [owner's host shell, docker access (root-equivalent)]
B2: [host docker daemon]                         → [docker run --rm --network none -u root, no mounts]  → [throwaway container, root]
B3: [outer heredoc on bash -s stdin]             → [exec </dev/null in probe; </dev/null on runuser]   → [which probe phases run]
B4: [node-writable mod folders and launch flags] → [Claude Code plugin loader]                          → [tool.call chain above permissions.deny and PreToolUse]
B5: [session writes: file tool / Bash / script / symlink swap / a mod's $.fs] → [native permission check + guard] → [mod folders, payload links (B4)]
B6: [claude.ai account]                          → [plugin sync]                                        → [~/.claude/plugins/synced/ (B4)]
B7: [probe output with account fields]           → [author's redaction]                                 → [committed docs and review records]
B8: [node-owned engine install and node-owned PATH dirs] → [PATH resolves `claude`, `python3`]          → [engine that enforces managed settings; interpreter that runs the guard]
B9: [probe output text]                          → [owner reads markers and status lines]               → [2d verdict, which decides follow-up item 1]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Host paste text (doc :246-292) | branch-time (agent-written) | UNTRUSTED for host exec until the owner reads it. Short, quoted delimiters, readable in full. |
| S2 | `docker ps` / `docker inspect {{.Image}}` | runtime | Trusted for picking the container and its image ID. |
| S3 | Inner heredoc bodies (`EOF`, `IN`) | code-constant (quoted delimiters) | Trusted for content. |
| S4 | Files in node-writable mod folders; `--plugin-dir` / `--plugin-url` argv | runtime-mutable (same uid) | UNTRUSTED for code exec (runs above deny rules and hooks per 2c). |
| S5 | Account-synced plugins | external | UNTRUSTED for code exec. |
| S6 | Engine install under `/usr/local/share/npm-global` and node-owned dirs earlier on `PATH` | runtime-mutable (same uid) | UNTRUSTED as gate logic under H1. |
| S7 | `claude auth status` fields | runtime | Sensitive for disclosure sinks (committed docs). |
| S8 | `claude plugin list` output and marker files in the probe | runtime (throwaway container) | Trusted as raw data; sufficient for the 2d inference now that liveness and envelope print. |

The doc changes no code. Its security weight is in the host paste (B1-B3, B9) and in the follow-up design (B4-B8) that a later unit will build and pre-mortem.

## Earlier findings: status

| Pass / # | Finding | Status at 293e1702 | Where |
|---|---|---|---|
| P1 F1 | `claude` reads stdin, managed phase skipped | Fixed. Re-executed this pass (below). | :253, :286, :289 |
| P1 F2 | Symlink-swap plant path | Fixed; widened to all seven `ENTRIES`. | :88, :198 |
| P1 F3 | Host check covered 2 of 4 load paths | Fixed (four paths); uncovered paths named. | :17, :241, :243, :264-268 |
| P1 F4 | `--include-plugins` would not scan mods | Fixed. | :210 |
| P1 F5 | Managed hooks as an alternative | Superseded by P2 F1; fixed. | :212 |
| P1 F6 | Plan tier, plugin name, recipe | **Partly.** Plugin name gone (zero hits in the diff for any synced plugin or org folder name). Plan tier remains, see Finding 3. | :14, :49 |
| P1 F7 | `exit 1` closes terminal; image ID | Fixed (subshell, `{{.Image}}`). | :246-248, :292 |
| P2 F1 | Item 5 contradicted the declarations | Fixed: item 5 is now defence in depth, names the `/opt/...` path. | :212 |
| P2 F2 | Node-owned engine install unlisted | Fixed in the families list and item 1, but the proposed remedy is incomplete, see Finding 1. | :204, :206, :208 |
| P2 F3 | sec-default "listed" vs "seated" | Fixed: built-ins print with status lines; expected line asks for `Status: ✔ enabled`. | :243, :278 |
| P2 F4 | No liveness signal in the managed phase | Fixed: envelope, rc and a settings `SessionStart` liveness marker print; `--version` under `timeout 30`. | :274, :277, :279-281 |
| P2 F5 | Restore and scan run behind the mod | Fixed. | :209, :210 |
| P2 F6 | Uncovered load paths, `--plugin-url`, `scripts` link | Fixed. | :17, :198, :202, :243 |
| P2 F7 | `--safe-mode` drops the repo's hooks | Fixed. | :211 |

## Findings

#### 1. Item 1's "install Claude Code root-owned" does not root the engine: node-owned directories come first on `PATH`, and the hook commands resolve `python3` the same way

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:204`, `:206`, `:208`, `:212`
**Boundary:** B8, B4
**Move:** 1 (trust boundaries), 11 (bypasses for a guardrail)
**Confidence:** High on the `PATH` order and ownership (executed in this container); Medium on how often an honest slip lands a binary there
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
doc:208  So the follow-up should also install Claude Code root-owned (or `chown -R root` the prefix), pin its version, and turn off the auto-updater.
doc:212  The second needs the command to name the payload path `/opt/claude-workflows/hooks/...`, not the `/home/node/.claude/hooks/...` path, which resolves through the node-owned link.
executed: echo "$PATH" | tr ':' '\n' (ownership via stat), in order:
  node:node 700 /home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999
  node:node 755 /home/node/.elan/bin
  root:root 755 /opt/cargo/bin ... /usr/bin ...
  node:node 755 /usr/local/share/npm-global/bin
executed: type -a claude → claude is /usr/local/share/npm-global/bin/claude
~/.claude/settings.json:36  "command": "python3 /home/node/.claude/hooks/guard-trusted-writes.py"
```

Two node-owned directories precede every root-owned one on `PATH`, and the engine's own directory comes last. Root-owning the npm prefix (item 1) still lets a same-uid `claude` placed in `~/.elan/bin` or the `rm-guard` folder shadow the root-owned engine in every shell that inherits this `PATH`. That copy can ignore `/etc/claude-code/` entirely, so `allowManagedModsOnly` would no longer bind. The same order governs the interpreter in every settings hook command: `python3` is a bare name, so a `python3` in either folder runs instead of `/usr/bin/python3`, and item 5's managed wiring would hand the guard to an interpreter the session can edit even with the script path moved to `/opt/...`. Under H1 this is in scope whoever the writer is. An honest path exists too: toolchain installers write shims into their own `bin` (elan does, by design), and the rm-guard folder is a shim folder by construction. This is pre-existing and outside the diff; the doc's family "a replaced, patched or auto-updated Claude Code install" (:204) touches it, but its remedy (:208) does not cover it.

**Recommendation:** Add "a node-writable directory earlier on `PATH` (`~/.elan/bin`, the rm-guard folder) shadowing `claude` or `python3`" to the families list. In item 1, say the follow-up must launch the engine by absolute root-owned path (or put root-owned dirs first on `PATH` at image level); in item 5, name the interpreter by absolute path (`/usr/bin/python3 /opt/claude-workflows/hooks/...`).

#### 2. Follow-up items omit two controls the declarations name, and the paste tests neither

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:144`, `:208`, `:212`
**Boundary:** B4
**Move:** 5 (invert the access model), 11
**Confidence:** Medium (declarations read; neither probed)
**Legibility-target:** for-author

**Evidence:**
```
doc:208  This is the only control the engine documents that binds a mod.
d.ts:3814-3815  Under `allowManagedHooksOnly` a `user`-tier plugin loads no hooks: its
                gate is absent, yet its server connects. Ship it as managed.
d.ts:4302-4303  controls over mods are `allowManagedModsOnly`, under which a person's mod
                doesn't load, and what its own mod leaves on `$`.
d.ts:6948  on("plugin.register", { tier: "user" }, () => ({ refuse: "managed only" }))
d.ts:6943-6944  @remarks A judge that fails is skipped and the module joins, so give it
                `.catch(($, e, next) => next.called ? next(e) : { refuse: "no" })`.
```

The fact-check already marks :208 incorrect. The security consequence for the follow-up: `allowManagedHooksOnly` is a narrower candidate that stops the 2c mechanism (a mod's `tool.call` lives in its hooks module) while keeping user plugins' MCP servers. But it plausibly also drops the user-settings hooks, the guard included (classic behaviour; the declarations do not say), so it is only safe paired with item 5's managed wiring of the guard. A managed `plugin.register` judge is a third option, and it fails open by default (a thrown judge lets the module join), which the pre-mortem must carry. Without these, item 1's cost analysis ("costs any mod use") compares against no alternative.

**Recommendation:** Reword :208 to "the most direct control"; add `allowManagedHooksOnly` (paired with managed guard wiring) and a managed `plugin.register` judge as alternatives with their trade-offs. Optionally add a third paste phase with `{"allowManagedHooksOnly": true}`; note its liveness marker (a user-settings hook) would then also vanish, so that phase needs a different liveness signal (the envelope's "Not logged in" alone).

#### 3. Plan tier still committed, at :49 under a label saying it was removed, and in this loop's review records

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `:49`; `docs/reviews/security-review-2026-12-15-mod-gap.md:154`, `:161`; `docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i1.md:74`; `docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i2.md:446`
**Boundary:** B7
**Move:** 6 (follow the secrets)
**Confidence:** High (grep, counts only)
**Legibility-target:** for-author

**Evidence (identity value replaced by `<tier>` per the brief; otherwise verbatim):**
```
doc:49  "authMethod": "claude.ai", "subscriptionType": "<tier>"   (plan tier removed)
doc:14  | 2a. ... | **Refuted.** The login is a personal claude.ai <tier> plan, with no managed settings ...
```

Pass-1 finding 6 asked to drop `subscriptionType`. The `planTier` field is gone, but the subscription type that carries the same value stayed, and the trailing "(plan tier removed)" now tells a reader it is not there. The fact-check flags :14 only; :49 is new. The four review records listed above also quote the value, so fixing the doc alone leaves it in the branch (my own pass-1 record is one of them). No secret is involved, and the repo is solo and never pushed, so the impact is a minor disclosure.

**Recommendation:** Drop the `subscriptionType` pair at :49 and the tier word at :14 ("a personal claude.ai plan" carries the 2a argument). Redact the same value in the four records, or accept it explicitly as a records-stay-as-written choice.

#### 4. The "Not probed" list omits inferred claims the follow-up rests on

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:214-218`, against `:19`, `:118`, `:144`, `:148`
**Boundary:** B4, B5
**Move:** 11
**Confidence:** High (doc text read against the probe commands at :166-181)
**Legibility-target:** for-author

**Evidence:**
```
doc:19   Natively it is gated in default and acceptEdits modes, the repo's guard gates it only when a session is web-tainted, and auto mode was not tested.
doc:118  The "without a permission prompt" half is **refuted for default and acceptEdits modes** on the file tools
doc:144  That a rule in the user `settings.json` behaves the same is inferred from the declarations, not probed.
doc:148  a loaded mod outranks `permissions.deny` and every PreToolUse hook in `hooks/wiring.json`, the guard included.
doc:172-173  claude -p "$PROMPT" ... --permission-mode acceptEdits --max-turns 8
doc:214  Not probed, for the follow-up's pre-mortem:
```

A pre-mortem seeded from :214-218 would treat four things as measured that were inferred: default mode (only acceptEdits ran), file-tool writes to `~/.claude/...` targets (only a project `.claude/` ran), a deny rule from the user `settings.json` (only `--settings`), and the guard as wired from `hooks/wiring.json` (only a `--settings` hook). The fact-check flags the first and last as wording; the security point is that item 2's value (narrowing the plant step) depends on the native prompt in default mode holding for `~/.claude/plugins/**`, which nothing measured.

**Recommendation:** Add those four to "Not probed", and soften :19 to "gated in acceptEdits for a project `.claude/` (probed); default mode and `~/.claude` targets inferred".

#### 5. Mod arriving by git checkout or merge is not in the families list

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:197-204`
**Boundary:** B5, B4
**Move:** 11
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
doc:201  - the project skills folder;
.gitignore:39  .claude/
```

A `.claude/skills/<name>/hooks/` committed to a branch reaches a trusted workspace by checkout, merge or worktree creation, with no write a gate sees. `.gitignore:39` keeps an honest slip from committing one, so the remaining route is a deliberately committed (force-added) mod: out of scope (constraints S1). Listed only so the pre-mortem disposes of it rather than rediscovering it.

**Recommendation:** Optionally add "a mod committed under `.claude/` and arriving by checkout or merge (gitignored; hostile only, S1)" to the families.

## Untested bypass candidates

- **`claude` or `python3` shadow in `~/.elan/bin` or the rm-guard folder** (Finding 1). Not tested: writing a shadow binary into a live `PATH` dir would affect other sessions sharing the uid.
- **`allowManagedHooksOnly` and a managed `plugin.register` judge against a `tool.call` mod** (Finding 2). Not tested: needs a root-owned `/etc` file.
- **Default-mode native prompt for file-tool writes into `~/.claude/plugins/**`** (Finding 4). Not tested: needs `claude -p` with the real login, which the brief forbids this pass.
- **`--managed-settings` override** (d.ts :21038), **`--plugin-url`**, **synced plugins**, **dev-mods auto-enable**, **`classic.SessionStart` mod ahead of a scan.** Carried from earlier passes; all five are already in the doc's "Not probed" list (:214-218).
- **Skills folders under an `--add-dir` root, and a nested `claude` with its own `CLAUDE_CONFIG_DIR`** (escapes item 2's path-based rules; item 1's `/etc` file still applies). Not tested: out of this pass's budget; for the pre-mortem.

## Endorsement Claims

- **Claim:** The paste's inner probe (`IN` block, :252-284) on 2.1.347, run logged out inside an outer `bash -s` heredoc, prints all four probes LOADED, `session started: yes`, the "Not logged in" envelope with `rc=1`, the built-ins with status lines and no `sec-default`, and the outer line after it still runs.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:252-284`
  **Evidence:** executed
  **Verified:** extracted the `IN` block from the doc with `awk`; `diff` against `bin/node-probe.sh` was empty. Ran it with `TMPDIR` set to the scratch dir under `timeout 450` inside `bash -s <<'EOF'`; output as claimed, then `== after rc=0`. `ps` afterwards showed no probe process.
  **Not verified:** the same under `runuser -u node` as root inside the throwaway container, and the managed phase. If `runuser` drops the npm-global `PATH` entry, the phase prints an empty version and `session started: NO`, which the read-out text (:243) already says to treat as proving nothing.
- **Claim:** Every fix asked for in passes 1 and 2 is present in the doc text at the lines given in the status table, except pass-1 finding 6 (Finding 3).
  **Location:** see status table
  **Evidence:** read-static
  **Verified:** each cited line read at 293e1702.
  **Not verified:** that the next fix round (fact-check items) does not reopen them.
- **Claim:** The `docker run` line passes no mount, no added capability, no host namespace and `--network none`, with `--rm`; `exit 1` sites are inside the `( ... )` subshell.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:246-249`, `:292`
  **Evidence:** read-static
  **Verified:** lines 246-249 and 292.
  **Not verified:** daemon defaults in the owner's `daemon.json`, and the paste run in the owner's shell.
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec / file write in the host paste (S1, S3)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:247` `docker ps -q --filter label=cc-project` | S2 | count = 1, `exit` in subshell | cleared |
| `:248` `docker inspect {{.Image}}` | S2 | `\|\| exit 1` in subshell | cleared |
| `:249` `docker run --rm -i --network none -u root --entrypoint bash` | S3 | no mounts, `--rm` | cleared |
| `:251` `cat > /tmp/node-probe.sh` (root) | S3 | throwaway fs | cleared |
| `:254-275` `mktemp`/`mkdir`/`printf` into `$T` (node) | S3 | `mktemp -d`, `cd` abort | cleared: `$T` from mktemp only, code-constant text |
| `:277` `claude --version` | S3 | `timeout 30`, stdin `/dev/null` | cleared |
| `:278` `claude plugin list` | S3 | `timeout 120` | cleared (executed) |
| `:279` `claude -p ... --plugin-dir` | S3 | `timeout 180`, logged out, no network, stdin `/dev/null` | cleared (executed) |
| `:286`, `:289` `runuser -u node -- bash ... < /dev/null` | S3 | stdin redirected | cleared (stand-in executed) |
| `:287-288` `mkdir`/`printf` into `/etc/claude-code` (root) | S3 | `\|\| exit 1` | cleared: container-local |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Node-owned dirs precede the engine on `PATH`; hook commands use bare `python3`; item 1/5 remedies miss it | Medium | B8, B4 | `research…:204,206,208,212` | High (order) / Medium |
| 2 | `allowManagedHooksOnly` and a managed `plugin.register` judge (fails open) omitted from items and paste | Low | B4 | `research…:144,208,212` | Medium |
| 3 | Plan tier still at :49 under a "removed" label, at :14, and in four review records | Low | B7 | `research…:14,49`; records | High |
| 4 | "Not probed" omits four inferred claims (default mode, `~/.claude` targets, user `settings.json` deny, wiring.json hook) | Low | B4, B5 | `research…:214-218` vs `:19,118,144,148` | High |
| 5 | Mod by git checkout/merge not in families (gitignored; hostile only) | Informational | B5, B4 | `research…:197-204` | Medium |

## Overall Assessment

Every finding from passes 1 and 2 is addressed except the plan-tier residue (Finding 3), and the host paste is safe to hand to the owner as a `you: terminal` entry: it touches nothing on the host, leaves nothing behind, and its inner probe re-ran clean this pass with the liveness and envelope lines a managed-phase "not loaded" needs. The proposed follow-up (items 1-5, the families list, "Not probed") is sound enough to seed a pre-mortem once three additions land: the `PATH`-shadow family and absolute-path remedies (Finding 1, the most important, an H1 point that predates this unit), the two omitted controls with their trade-offs (Finding 2), and the four inferred claims moved into "Not probed" (Finding 4). All are doc edits. No HALT pattern matched. No findings within the code paths read beyond the above; the non-executed endorsement claims are pending execution verification.

## Goal-Alignment Note

- Success criterion (restated verbatim): "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-mod-gap-probe/docs/reviews/security-review-2026-12-15-mod-gap-final.md with `Commit: 293e1702` as its first line, structured per the security-reviewer skill, with the full report repeated in your final message."
- Answered: every earlier finding checked against the doc (status table; all fixed but pass-1 F6). Fresh look found the `PATH`-shadow gap in item 1 and item 5 (Finding 1), the omitted controls (Finding 2, adding the security trade-offs to the fact-check's point), the plan tier at :49 and in the records (Finding 3), and inferred claims missing from "Not probed" (Finding 4). The follow-up is sound and complete enough for a pre-mortem once Findings 1, 2 and 4 are folded in. The inner probe was re-run logged out and matches the doc.
- Out of scope: a deliberately committed or hostile mod (S1, Finding 5 is Informational). Any `claude -p` with the real login, Docker, root, or writes under `~/.claude`, `/etc` or a `PATH` dir.
- Escalate: Finding 1 is a pre-existing H1 gap in the live container (bare `python3` in the guard's hook command resolves through node-owned dirs first). It should become a roadmap item or a pre-mortem entry for the follow-up, whatever this doc says.
