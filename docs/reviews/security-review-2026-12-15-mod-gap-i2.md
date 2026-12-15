Commit: d3d0c87b

# Security Review — research/mod-gap-probe, loop pass 2 (27d7c4e4..d3d0c87b)

**Scope:** `git diff 27d7c4e4..d3d0c87b -- docs/working/research-2026-12-15-mod-gap-probe.md`. Context read: pass-1 report `docs/reviews/security-review-2026-12-15-mod-gap.md`, the rubric, `devcontainer-config/{Dockerfile,link-claude-home.sh,devcontainer.json}`, `hooks/claude-config-audit.sh`, `scripts/claude_config_audit.py`, the 2.1.347 type declarations (`plugin-authoring/types/claude-code.d.ts`), `claude --help`, and the live ownership of the Claude Code install
**Date:** 2026-12-14
**Based on:** `docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i2.md` (pass 2, k=1: 16 verified, 5 mostly accurate, 1 unverifiable, 0 incorrect)
**Threat model:** `main:docs/constraints.md` H1 and S1. A deliberately hostile branch or loop is out of scope. An honest slip, an injection chain that starts from outside text, and any breach of H1 stay in scope.

## Trust Boundary Map

```
B1: [research doc on an agent-written branch]   → [owner reads the host paste]                       → [owner's host shell, docker access (root-equivalent)]
B2: [host docker daemon]                        → [docker run --rm --network none -u root, no mounts] → [throwaway container, root]
B3: [outer heredoc on bash -s stdin]            → [exec </dev/null in probe; </dev/null on runuser]  → [which probe phases run]
B4: [node-writable mod folders and launch flags] → [Claude Code plugin loader]                       → [tool.call chain above permissions.deny and PreToolUse]
B5: [session writes: file tool / Bash / script / symlink swap / a mod's own $.fs] → [native permission check + guard-trusted-writes.py] → [mod folders, payload links (B4)]
B6: [claude.ai account, any device]             → [plugin sync]                                       → [~/.claude/plugins/synced/ (B4)]
B8 (new): [node-owned Claude Code install, /usr/local/share/npm-global/...] → [PATH resolves `claude`] → [the engine that reads managed settings and enforces deny rules, hooks and allowManagedModsOnly]
B9 (new): [probe output text]                   → [owner reads counts and markers]                    → [2d verdict, which decides follow-up item 1]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Host paste text (doc :229-274) | branch-time (agent-written) | UNTRUSTED for host exec until the owner reads it. Short and quoted, so readable in full. |
| S2 | `docker ps` / `docker inspect {{.Image}}` | runtime | Trusted for choosing the container and its image ID. |
| S3 | Inner heredoc bodies (`EOF`, `IN`) | code-constant (quoted delimiters) | Trusted for content. Stdin position fixed this pass (B3). |
| S4 | Files in node-writable mod folders; `--plugin-dir` / `--plugin-url` argv | runtime-mutable (same uid) | UNTRUSTED for code exec (runs above deny rules and hooks per 2c). |
| S5 | Account-synced plugins | external | UNTRUSTED for code exec. |
| S6 | The Claude Code binary and package under npm-global (owner `node`) | runtime-mutable (same uid; also the auto-updater) | UNTRUSTED as gate logic under H1: it is the engine that would enforce item 1. |
| S7 | `claude plugin list` / marker files in the probe | runtime (in the throwaway container) | Trusted as raw data; NOT sufficient for the inferences the doc draws (see Findings 3, 4). |

The doc still changes no code. This range rewrites the host paste (B1-B3, B9) and adds follow-up items and bypass families (B4-B6). The new boundary B8 is pre-existing: the engine that every proposed control relies on is itself writable by the uid it is meant to bind.

## Findings

#### 1. Follow-up item 5 (managed hooks "above a planted mod") is contradicted by the declarations the doc itself quotes

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:202`, against `:143-144`
**Boundary:** B4
**Move:** 5 (invert the access model), 11
**Confidence:** High that the doc is internally inconsistent; Medium on engine behaviour (declarations, not probed)
**Legibility-target:** for-author

**Evidence:**
```
doc:202  5. An alternative to weigh against item 2: the declarations put managed settings hooks above every mod ("the chain is [managed settings hooks, ...hooks modules, ...]"). Wiring the guard and the deny rules from the root-owned managed file would place them above a planted mod, ...
doc:143  ... and `classic.PreToolUse` "fires inside `tool.call`, beneath every plugin's `tool.call` hook".
doc:144  ... So even a managed deny rule does not by itself bind a mod. The binding control is `allowManagedModsOnly`, ...
claude-code.d.ts:1895-1896  The chain is [managed settings hooks, ...hooks modules, the other settings
                            hooks as core], so a managed block ends it above every module.
claude-code.d.ts:12719-12720  The event fires inside `tool.call`, beneath every plugin's `tool.call` hook
live: "command": "python3 /home/node/.claude/hooks/guard-trusted-writes.py"
live: /home/node/.claude/hooks -> /opt/claude-workflows/hooks   (lrwxrwxrwx node node)
```

The "managed first" chain at d.ts:1895 orders hooks within one classic event (`classic.PreToolUse`). That whole event fires inside `tool.call`, below every plugin's `tool.call` hook (d.ts:12719, quoted at doc :143). The 2c probe mod hooks `tool.call` and answers without `next`, so a managed PreToolUse hook would never run, just as the user-settings hook did not. A managed hook would rank above a mod's `classic.PreToolUse` hook only. Item 5's second half, managed deny rules, is refuted by the doc's own :144: a ceiling "the engine holds no plugin's ... own call to", and deny rules "bind the model" only. The "untested" hedge at the end of :202 asks a question the cited declarations already answer. Adopted as written, item 5 would ship a control the 2c mechanism walks past. This finding also corrects my pass-1 finding 5, which recommended this option. A second point: if the guard were rewired from the managed file through the current command path `/home/node/.claude/hooks/...`, its code would still resolve through the node-owned `hooks` link. That link is the symlink-swap family. H1 needs the payload path `/opt/claude-workflows/hooks/...`.

**Recommendation:** Rewrite item 5. Managed hooks and managed deny rules bind the model and a mod's `classic.*` hooks, not a mod's `tool.call` hook or its own `$.fs`/`$.tool.call`. That makes them defence in depth only, and `allowManagedModsOnly` stays the binding control. Any managed wiring should name `/opt/claude-workflows/hooks/...`, not `~/.claude/hooks/...`. Optionally add a managed-PreToolUse-plus-`tool.call`-mod case to the host paste to confirm.

#### 2. Unlisted bypass family: the Claude Code install that enforces item 1 is owned and writable by `node`

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:196`, `:198`, `:60`
**Boundary:** B8, B4
**Move:** 1 (trust boundaries), 5, 11
**Confidence:** High on ownership (executed `ls -ld`); Medium on how the follow-up should weigh it (pre-existing, outside this diff)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
doc:198  1. **Bake a root-owned `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true` into the image.** This is the only control the engine documents that binds a mod.
doc:60   ... So today the only mods running are the built-ins, which ship inside the binary.
Dockerfile:379-383,411  USER node / ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global ... RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}
live: drwxr-xr-x 1 node node ... /usr/local/share/npm-global
live: drwxr-xr-x 4 node node ... /usr/local/share/npm-global/lib/node_modules/@anthropic-ai/claude-code
live: readlink -f $(which claude) → .../@anthropic-ai/claude-code/bin/claude.exe   (dir owned node:node)
```

Item 1 makes the managed file root-owned. The program that reads it and enforces `allowManagedModsOnly`, the deny rules and the hooks chain is installed as `node`, under a node-owned prefix, after `USER node`. So is the copy of the built-in mods "inside the binary". A same-uid write can replace or patch that install, and `PATH` serves it to every later session in the container's lifetime. Under H1 the engine is gate logic: code that bounds a change must run from a copy the change cannot edit. Item 1 therefore rests on a copy the session can edit. A deliberate patch of the binary to skip managed settings needs a hostile loop and is out of scope (S1). But H1 breaches are in scope whoever the attacker is, and one honest path also exists: a session's `npm i -g` or `claude update`, or the default auto-updater (no `DISABLE_AUTOUPDATER` in the Dockerfile or `devcontainer.json`), moves the engine to a version the 2d host check never measured. The pre-existing payload hardening (Dockerfile :523-528) covers `/opt/claude-workflows`, not this prefix. The fact-check report does not touch this.

**Recommendation:** Add "replace, patch or auto-update the node-owned Claude Code install (and its built-in mods)" to the bypass families at :196. Note in item 1 that its strength is bounded by the engine's ownership. In the follow-up, install Claude Code root-owned (or `chown -R root` the prefix after install), pin it, and disable the auto-updater. Pre-existing: file it for the follow-up's pre-mortem, not as a blocker for this doc.

#### 3. The paste's sec-default count measures "listed", not "seated", and prints nothing about the built-ins item 1 says it checks

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:227`, `:261`, `:198`
**Boundary:** B9
**Move:** 2 (assumed check), 11
**Confidence:** High (executed `claude plugin list` under a temp config; format read)
**Legibility-target:** for-author

**Evidence:**
```
doc:261  echo "sec-default listed: $(timeout 120 claude plugin list 2>&1 | grep -c 'sec-default')"
doc:227  Under `== managed` all four show not loaded, and `sec-default listed` is 1 or more.
doc:198  Whether it also seats `cc-plugin-sec-default` and blocks the built-in mods the harness relies on (plugin-authoring and the others) is what the host check below finds out first.
executed (temp config):
  Built-in plugins:
    ❯ cc-plugin-agents-md@builtin
      Status: ✔ enabled
doc:53   cc-plugin-telemetry, cc-plugin-verbs (enabled); cc-plugin-you-should-know (disabled)
```

`plugin list` puts the name and the status on separate lines, and it lists disabled built-ins (`you-should-know (disabled)`). A `sec-default` that is present but disabled under the managed file therefore counts 1, and the doc's expected-result line reads that as "seated". The paste also throws away every other built-in's status, so it cannot answer the half of :198 that asks whether `allowManagedModsOnly` also turns off plugin-authoring, privacy and the rest. Item 1 needs that answer to know its cost. The probe would get both answers wrong without any error.

**Recommendation:** Print the `Built-in plugins:` block with its status lines in both phases (for example `claude plugin list 2>&1 | sed -n '/^Built-in plugins:/,$p'`). Change the expected line to "sec-default listed with Status enabled".

#### 4. A managed-phase "not loaded" cannot be told apart from a session that never started

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:260-265`, `:227`
**Boundary:** B9, B3
**Move:** 3 (error path)
**Confidence:** Medium on the gap in the output (read-static); Low that the managed file would actually stop the session early
**Legibility-target:** for-author

**Evidence:**
```
doc:260  echo "version: $(claude --version)"
doc:262  timeout 180 claude -p hi --output-format json --tools "" --strict-mcp-config --plugin-dir "$T/m" > /dev/null 2>&1
doc:263-265  for k in dir uskill pskill cache; do ... echo "probe-$k: not loaded"; fi
doc:227  Expected if the key works: ... Under `== managed` all four show not loaded
```

The only managed-phase signal is the absence of four markers. The JSON envelope and the exit status are discarded (`> /dev/null 2>&1`). So "the key blocked the mods" reads the same as "the managed file made `claude` fail or exit before `session.start`", or as a `timeout` kill. In the control phase, the session ran `session.start` before the logged-out API failure (doc :25). Nothing shows the managed phase got that far. The headers and `== done` (the pass-1 fix) prove only that the shell went on, not that `claude` did. A false "key works" would send item 1 out as closing the gap. Smaller points: `claude --version` at :260 has no `timeout`, unlike the other calls. A Ctrl-C from the owner reaches a container whose PID 1 is `bash` (`--entrypoint bash`). That process ignores SIGINT without a handler, so the container runs on until the `timeout`s end it (at most about 5 minutes a phase), and `--rm` then removes it. Nothing is left on the host.

**Recommendation:** Keep the envelope. Print `is_error` and `result` from `claude -p`, and its exit code (124 means timeout). Add a non-mod liveness marker, for example a classic `SessionStart` command hook in the temp user `settings.json` that touches `$T/marker-alive`. The managed run's verdict counts only when that marker is present, or when the envelope says "Not logged in". Wrap `claude --version` in `timeout 30`.

#### 5. Follow-up detection and restore (items 2 and 3) run where a planted mod or a swap can get ahead of them

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:199`, `:200`
**Boundary:** B4, B5
**Move:** 4 (TOCTOU), 5
**Confidence:** Medium (chain order from declarations; `postStartCommand` read)
**Legibility-target:** for-author

**Evidence:**
```
doc:199  Separately, `link-claude-home.sh` could restore, or at least report, a `~/.claude/skills` or `~/.claude/hooks` that is no longer a link (the symlink-swap family).
doc:200  The useful change is to widen that gate to hooks modules under a plugin or skills folder, or to scan the mod folders at session start.
devcontainer.json:141  "postStartCommand": "sudo /usr/local/bin/init-firewall.sh && /usr/local/bin/link-claude-home.sh",
link-claude-home.sh:60  echo "link-claude-home: $target exists and is not a symlink — leaving it alone." >&2
claude-code.d.ts:1895-1896  The chain is [managed settings hooks, ...hooks modules, the other settings hooks as core], so a managed block ends it above every module.
```

`link-claude-home.sh` runs once per container start (`postStartCommand`). A link swapped mid-session takes effect at the next Claude Code session start in the same container, before any restore can run. "At least report" already happens at :60, on a stderr nobody reads (fact-check pass 2 also notes this). A "scan at session start" wired as a user-settings `SessionStart` hook sits under every mod's `classic.SessionStart` hook in that chain, so the planted mod it is looking for can end the chain before the scan runs. The per-edit PostToolUse audit also never sees Bash, script, or a mod's own `$.fs` writes. These are detection layers, not the binding control, so the risk is false assurance.

**Recommendation:** State in items 2 and 3 that the restore and the scan must run outside the engine (container start, root-owned) or as a managed hook, and that the restore covers container restarts only. Have the report land somewhere read, such as the health check, not stderr.

#### 6. Coverage residue: load paths and link names still missing from the 2d verdict and the family list

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:17`, `:196`, `:225`
**Boundary:** B4, B6, B5
**Move:** 11
**Confidence:** High (help text and `link-claude-home.sh` read)
**Legibility-target:** for-author

**Evidence:**
```
doc:225  It tests four load paths: `--plugin-dir`, the user skills folder, a trusted project's skills folder and an installed plugin's cache folder.
doc:196  Those families include ... a symlink swap of `~/.claude/skills` (or `~/.claude/hooks`) into a real directory, ... `--plugin-dir` in the repo's own headless calls, and the dev-mods auto-enable.
claude --help:  --plugin-url <url>   Fetch a plugin .zip from a URL for this session only
link-claude-home.sh:50  ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)
egress/base.txt:2  # GitHub's IP ranges are added separately from api.github.com/meta
```

Pass-1 finding 3's fix covers the four probed paths. The 2d summary row (:17) still does not say that synced account plugins and dev-mods are outside the host check. A reader may take "the key works" as covering all paths. `--plugin-url`, a sibling of `--plugin-dir` that loads a zip over the egress-admitted GitHub ranges, is in neither the family list nor the paste. The symlink-swap family names `skills` and `hooks` only. `scripts` is also a node-owned link, and workflows call reviewer helpers through it (`~/.claude/scripts/lite-review.py`, per `link-claude-home.sh:47-49`), which is H1-relevant even though no mod is involved.

**Recommendation:** Add "synced account plugins and dev-mods: not covered by the host check" to the 2d row. Add `--plugin-url` beside `--plugin-dir`, and widen the swap family to every `ENTRIES` name (or at least `scripts`). Optionally add `--plugin-url file://...` or a zip case to the paste, if the engine accepts a local URL.

#### 7. Item 4 (`--safe-mode`) also turns off the repo's own hooks in those runs

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:201`
**Boundary:** B4
**Move:** 5
**Confidence:** High (help text)
**Legibility-target:** for-author

**Evidence:**
```
doc:201  4. Consider `--safe-mode` ... for headless review calls. Per the CLI help it turns off what a person installed, which drops user-tier mods from those runs.
claude --help:  --safe-mode  Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, MCP servers, ...) disabled ... built-in tools and plugins, and permissions work normally.
```

Safe mode drops user-settings hooks, the guard included, along with the mods. For the `--tools ""` or read-only review calls this costs little. It is a trade worth stating, not a defect. Built-in plugins stay on, which ties to Finding 2.

**Recommendation:** Add one clause to item 4 saying it also drops the user-settings hooks, and that it fits only calls whose tool set already makes the guard moot.

## Untested bypass candidates

- **Patch or replace the node-owned Claude Code install** (B8, Finding 2), for example to skip the managed file or to change a built-in mod. Not tested: the brief forbids writes outside the scratch dir, and writing the live binary would affect other sessions.
- **`--managed-settings` override.** d.ts :21038 names a `--managed-settings` flag ("where `--managed-settings` cannot be read") in a Claude Desktop/SSH launcher context. `claude --help` does not list it. If the CLI accepts it, a same-uid launcher could point it at a node-owned file and void item 1. Not tested: it needs the host check's managed baseline to compare against.
- **A mod hooking `classic.SessionStart` to suppress a user-settings scan** (Finding 5). Not tested: no follow-up scan exists yet.
- **`--plugin-url` under `allowManagedModsOnly`** (Finding 6). Not tested: it needs network or a local-URL form, and no host run.
- **Synced account plugins under `allowManagedModsOnly`** (B6). Not tested: it needs a logged-in host run.
- **Managed PreToolUse hook against a `tool.call` mod** (Finding 1). Not tested: it needs a root-owned `/etc` file. The declarations predict that the mod wins.
- **dev-mods auto-enable in auto or bypass mode.** Carried from pass 1. Not tested: it needs `claude -p` with a login.

## Endorsement Claims

- **Claim:** With the probe's own `exec < /dev/null`, the line after the probe runs inside an outer `bash -s` heredoc even when the caller does not redirect stdin, and all four load paths produce markers in the control case on 2.1.347.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:237`, `:263-267`
  **Evidence:** executed
  **Verified:** ran `node-probe.sh` (byte-identical to the doc's `IN` block, `diff` empty) logged out, `CLAUDE_CONFIG_DIR` unset, `TMPDIR` in the scratch dir, `timeout 400`, twice inside `bash -s <<EOF`: once with `< /dev/null`, once without. Both printed four `LOADED` lines and the following `== after-N` lines, and `== done` printed.
  **Not verified:** the same under `runuser -u node` as root inside the real image (no root or Docker here), and the managed phase.
- **Claim:** `exit 1` in the host block now leaves a subshell, not the owner's shell, and `IMG` is the running container's image ID.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:230-232`, `:273`
  **Evidence:** read-static
  **Verified:** `( ... )` wraps lines 231-272. Both `exit 1` sites are inside it. Line 232 uses `{{.Image}}`.
  **Not verified:** the paste run in the owner's interactive shell (zsh or bash) on a host with Docker.
  **route: code-fact-check**
- **Claim:** The `docker run` line passes no mount, no added capability, no host namespace and no network other than `none`, and it uses `--rm`. The pass-1 claim is unchanged by this range.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:233`
  **Evidence:** read-static
  **Verified:** line 233. No `VOLUME` in the Dockerfile (pass 1).
  **Not verified:** daemon-level defaults in the owner's `daemon.json`.
  **route: code-fact-check**
- **Claim:** The root-written `/tmp/node-probe.sh` is readable by `node`, and `runuser` exists in the image.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:235`, `:267`, `:270`
  **Evidence:** read-static, plus a check in this container (same image): `/usr/sbin/runuser` is present and `/tmp` is mode 1777.
  **Not verified:** root's umask in the throwaway container (the default 022 gives a node-readable 0644), and whether `runuser` keeps the npm-global `PATH` entry.

## Primitive sweep

Primitive: process exec / file write in the host paste (S1, S3)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:231` `docker ps -q --filter label=cc-project` | S2 | count = 1, `exit` in subshell | cleared (pass-1 F7 fixed) |
| `:232` `docker inspect {{.Image}}` | S2 | `\|\| exit 1` in subshell | cleared (pass-1 F7 fixed) |
| `:233` `docker run --rm -i --network none -u root --entrypoint bash` | S3 | no mounts, `--rm` | cleared; Ctrl-C note in Finding 4 |
| `:235` `cat > /tmp/node-probe.sh` (root) | S3 | throwaway fs | cleared |
| `:238-258` `mktemp`/`mkdir`/`printf` into `$T` (node) | S3 | `mktemp -d`, `cd` abort | cleared: temp paths, code-constant text; `$T` from mktemp only |
| `:260` `claude --version` | S3 | stdin `/dev/null`; no `timeout` | Finding 4 (minor) |
| `:261` `claude plugin list` | S3 | `timeout 120` | Finding 3 |
| `:262` `claude -p ... --plugin-dir` | S3 | `timeout 180`, logged out, no network, stdin `/dev/null` | cleared for stdin (executed); Finding 4 (output discarded) |
| `:267`, `:270` `runuser -u node -- bash ... < /dev/null` | S3 | stdin redirected | cleared (pass-1 F1 fixed; executed stand-in) |
| `:268-269` `mkdir`/`printf` into `/etc/claude-code` (root) | S3 | `\|\| exit 1` | cleared: now reached, container-local |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Item 5 contradicts the declarations: `classic.PreToolUse` is beneath a mod's `tool.call`; hook path via swappable link | Medium | B4 | `research…:202` vs `:143-144` | High (inconsistency) / Medium |
| 2 | Claude Code install (engine + built-in mods) is node-owned; family unlisted, bounds item 1 | Medium | B8, B4 | `research…:196,198,60` | High (ownership) / Medium |
| 3 | sec-default count is "listed", not "seated"; built-in statuses not printed | Low | B9 | `research…:227,261,198` | High |
| 4 | Managed "not loaded" is indistinguishable from a failed session; `--version` has no timeout | Low | B9, B3 | `research…:260-265,227` | Medium |
| 5 | Restore and session-start scan run where a swap or mod gets ahead of them | Low | B4, B5 | `research…:199,200` | Medium |
| 6 | Synced/dev-mods not in 2d row; `--plugin-url`, `scripts` link missing from families | Low | B4, B6, B5 | `research…:17,196,225` | High |
| 7 | `--safe-mode` also drops the repo's hooks | Informational | B4 | `research…:201` | High |

## Overall Assessment

Pass 1's findings are addressed in substance. The stdin fix works: executed, and robust even without the outer redirect. The subshell, `{{.Image}}`, the four load paths and the disclosure trims are in place. The paste is safe for the host and leaves nothing behind. Two problems remain in what the paste can show. Its sec-default count cannot tell "seated" from "listed but disabled" (Finding 3). Its managed phase has no liveness signal, so a failed session would read as "the key works" (Finding 4). Both are cheap to fix before the owner spends a terminal run. The most important fix is to the follow-up items. Item 5, which I recommended in pass 1, is wrong by the doc's own quoted declarations (Finding 1). And the engine that item 1 trusts is itself node-owned and auto-updating (Finding 2, pre-existing, H1). That family belongs in the follow-up's pre-mortem. Everything is fixable in the doc. No HALT pattern matched. There are no findings within the code paths read beyond the above. Endorsement claims other than the executed one are pending execution verification.

## Goal-Alignment Note

- Success criterion (restated verbatim): "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-mod-gap-probe/docs/reviews/security-review-2026-12-15-mod-gap-i2.md with `Commit: d3d0c87b` as its first line, structured per the security-reviewer skill, with the full report repeated in your final message."
- Answered: Focus 1. The rewritten paste is safe on the host and the stdin fix is correct (executed stand-in, all four paths LOADED, the lines after the probe ran). Subshell, `{{.Image}}` and root-vs-node are checked. No pass-1 finding is left unaddressed, but two new measurement gaps are Findings 3 and 4. Focus 2. The symlink-swap family is sound but incomplete, and its restore runs too late (Findings 5, 6). The config-audit gate rewrite is correct on the flag, but its session-start scan must sit outside the mod chain (Finding 5). Item 5 is unsound (Finding 1). The node-owned engine (Finding 2) and `--plugin-url` (Finding 6) are unlisted families.
- Out of scope: a deliberately hostile patch of the binary, as an attack in itself (S1; kept only as the H1 ownership point). Any `claude -p` with the real login, any Docker or root run, and any write under `~/.claude`, `/etc` or the npm-global prefix.
- Escalate: (a) Finding 2 is a pre-existing H1 gap (the engine and its built-in mods are writable by `node` and auto-update). It should become a follow-up roadmap item or pre-mortem entry, whatever this doc says. (b) Fix Findings 3 and 4 before the paste becomes a `you: terminal` entry, or the owner's single run may give a misleading 2d answer. (c) The `--managed-settings` flag named in d.ts :21038 should be checked on the host alongside 2d.
