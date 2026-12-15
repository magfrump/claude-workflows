Commit: 27d7c4e4

# Security Review — research/mod-gap-probe

**Scope:** `git diff main...HEAD` (one new file, `docs/working/research-2026-12-15-mod-gap-probe.md`), plus the context it relies on: `devcontainer-config/Dockerfile`, `devcontainer-config/link-claude-home.sh`, `hooks/guard-trusted-writes.py`, `scripts/claude_config_audit.py`, and the live layout of `~/.claude` in this container
**Date:** 2026-12-14
**Based on:** `docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i1.md` (Stage 1, k=1)
**Threat model:** `git show main:docs/constraints.md` H1 and S1, as pasted in the brief. A deliberately hostile branch or loop is out of scope. An honest slip and an injection chain that starts from outside text stay in scope.

## Trust Boundary Map

```
B1: [research doc on an agent-written branch]  → [owner reads the host paste] → [owner's host shell, docker access (root-equivalent)]
B2: [host docker daemon]                       → [docker run --rm --network none -u root, no mounts] → [throwaway container, root]
B3: [outer heredoc on bash -s stdin]           → [child processes inherit stdin: runuser → bash → claude] → [which probe phases run]
B4: [node-writable mod folders: plugins/cache, skills-dir, project .claude/skills, dev-mods] → [Claude Code plugin loader] → [tool.call chain above permissions.deny and PreToolUse]
B5: [session writes: file tool / Bash / script run by path / symlink swap] → [native permission check + guard-trusted-writes.py] → [mod folders and linked payload dirs (B4)]
B6: [claude.ai account, any device]            → [plugin sync] → [~/.claude/plugins/synced/ (B4)]
B7: [doc text: auth status, plugin list]       → [git commit, origin remote] → [anyone who can read the repo]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Host paste text in the research doc | branch-time (agent-written) | UNTRUSTED for host exec until the owner reads it. It is short and quoted, so the owner can read it in full. |
| S2 | `docker ps` / `docker inspect {{.Config.Image}}` output | runtime-mutable (a rebuild moves the tag) | Trusted for picking the container. Not trusted to name the build that is running. |
| S3 | Inner heredoc bodies (`EOF`, `IN`) | code-constant (quoted delimiters) | Trusted for content. Its **stdin position** is the problem (B3). |
| S4 | Files in node-writable mod folders | runtime-mutable (any same-uid write) | UNTRUSTED for code exec. Per 2c it runs above the deny rules and hooks. |
| S5 | Account-synced plugins | external (outside the container's control) | UNTRUSTED for code exec. Nothing in the container gates it. |
| S6 | `claude auth status` / `claude plugin list` output | runtime | Sensitive for the publish sink (B7). |

The doc changes no code. It hands the owner a host command (B1→B2→B3) and proposes the follow-up defenses for B4–B6. The review asks three things. Is the paste safe to run, and does it measure what it says? Does the doc disclose anything it should not (B7)? Do the proposals cover the plant paths that exist in the real container (B5)?

## Findings

#### 1. The host paste's `claude` calls read the rest of the script from stdin, so the managed half is silently skipped

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:224`, `:242-243`, `:246-249`
**Boundary:** B3
**Move:** 3 (error path), 11 (does the check actually run)
**Confidence:** High on the mechanism, Medium on `claude` reading stdin here (documented `cat x | claude -p` behaviour, but this reviewer was not allowed to run `claude -p`)
**Legibility-target:** for-author

**Evidence:**
```
224: docker run --rm -i --network none -u root --entrypoint bash "$IMG" -s <<'EOF'
242: echo "sec-default listed: $(timeout 120 claude plugin list 2>&1 | grep -c 'sec-default')"
243: timeout 180 claude -p hi --output-format json --tools "" --strict-mcp-config --plugin-dir "$T/m" > /dev/null 2>&1
246: echo "== control (no managed file)"; runuser -u node -- bash /tmp/node-probe.sh
247: mkdir -p /etc/claude-code || exit 1
248: printf '{"allowManagedModsOnly": true}\n' > /etc/claude-code/managed-settings.json || exit 1
249: echo "== managed (allowManagedModsOnly)"; runuser -u node -- bash /tmp/node-probe.sh
```

`bash -s` reads its script from the heredoc on stdin. Every child it starts (`runuser`, then the inner `bash`, then `claude`) inherits that same stdin. When stdin is not a TTY, `claude -p` reads it as extra prompt input, and that input is the unread rest of the outer script: lines 247–249. A stand-in run in the scratch dir confirmed the mechanism, using `bash -s <<'EOF'` with a child that runs `cat >/dev/null`. The line after the child never ran, and the exit code was 0. With `< /dev/null` on the child, it did run. The paste therefore prints only the control block, exits 0, and never writes the managed file. 2d, the one host check the follow-up's main defense depends on, comes back unanswered. Nothing in the output says the second phase was dropped. The only sign is a missing `== managed` header. Nothing leaks: the container has no network, and the probe is logged out.

**Recommendation:** Put `exec </dev/null` as the first line of `node-probe.sh`, or append `</dev/null` to both `runuser` lines. Print an explicit `== done` line last, so a truncated run is visible.

#### 2. The proposals miss the symlink-swap plant path, and place A does not match the real container

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:15`, `:67`, `:191`, `:194`
**Boundary:** B5, B4
**Move:** 5 (invert the access model), 11
**Confidence:** High (live `ls -la ~/.claude` plus a read of `link-claude-home.sh`)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
doc:67   | A. `$CLAUDE_CONFIG_DIR/skills/<name>/` (a skills folder holding `.claude-plugin/plugin.json` and `hooks/`) | loaded | loaded |
doc:191  Those families include a mod planted by a Bash or script write, a synced account plugin, a plugin cache rewrite, the project skills folder, and the dev-mods auto-enable.
live:    lrwxrwxrwx 1 node node 28 Dec 14 14:53 skills -> /opt/claude-workflows/skills
live:    dr-xr-xr-x 1 root root 4096 Dec 10 14:55 /opt/claude-workflows/skills
link-claude-home.sh:59-61
  elif [ -e "$target" ]; then
    echo "link-claude-home: $target exists and is not a symlink — leaving it alone." >&2
```

The probe ran place A under a temp config, where `skills/` was a real directory. In the real container, `~/.claude/skills` is a symlink to the root-owned, mode-0555 payload. A plain write to `~/.claude/skills/x/hooks/` fails with EACCES in every permission mode, so "no further step" (line 15) does not hold there. The plant path that does exist is a different one. `~/.claude` is owned by `node`, so a same-uid session can remove the symlink and create a real `skills/` directory. `link-claude-home.sh` then leaves that directory alone at every later start. That one step plants a mod that survives restarts, and it also shadows every critic skill in the payload. That second effect is the exact H1 concern the script's own header (lines 25–27) was written to prevent. The guard's Bash HARD regex covers only `.claude/hooks`, `.claude/settings` and `managed-settings` (`guard-trusted-writes.py:493`), so an `rm`/`mv` of `~/.claude/skills` is at most a taint-gated ask. A script run by path gets past the guard entirely. The same swap applies to the `hooks` symlink, which is outside this diff (see Untested bypass candidates). Item 2's HARD rule for `skills/<name>/hooks/` does not cover replacing the link itself.

**Recommendation:** Correct row A and the 2b verdict for the real layout. Add "swap a linked payload symlink (`skills`, `hooks`, `scripts`, `CLAUDE.md`) for a real directory" to the bypass families at line 191. In the follow-up, have `link-claude-home.sh` treat a non-symlink at a payload name as an error that is restored or reported, not "leaving it alone", and test it under the pre-mortem.

#### 3. The host check tests 2 of the 4 confirmed load paths, so item 1's sufficiency would be inferred, not shown

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:193`, `:237-238`, `:243-244`
**Boundary:** B4, B6
**Move:** 11 (enumerate bypasses for the proposed guardrail)
**Confidence:** Medium. Whether `allowManagedModsOnly` binds every loader is unknown; that unknown is the reason for this finding.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
193: 1. **Bake a root-owned `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true` into the image.** This is the only control the engine documents that binds a mod.
237: mk "$T/m" probe-dir "$T/marker-dir"
238: mk "$CLAUDE_CONFIG_DIR/skills/probe-skill" probe-skill "$T/marker-skill"
244: for k in dir skill; do if test -e "$T/marker-$k"; then echo "probe-$k: LOADED"; else echo "probe-$k: not loaded"; fi; done
```

Section 2b confirmed four plant paths that load. The paste exercises `--plugin-dir` and the user skills folder only. It does not cover B (an installed plugin's `installPath` under `plugins/cache`, which loaded even though `plugin list` reported it as failed), D (project `.claude/skills` in a trusted workspace), synced account plugins (B6), or dev-mods. If the engine applies `allowManagedModsOnly` per loader, a "both not loaded" result would be read as closing a gap that is still open through the cache path. 2b names the cache path as the most practical plant. One host run should answer all of them.

**Recommendation:** Add a B-style probe to the paste (install record, `enabledPlugins` and `installPath`, as in `probe-load.sh`) and a D-style probe (trusted project in the temp `.claude.json`). Record synced plugins and dev-mods as untested in the 2d verdict.

#### 4. Follow-up item 3 (`--include-plugins`) would not scan mod files

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:195`
**Boundary:** B4
**Move:** 2 (assumed check)
**Confidence:** High (fact-check claim 23, Incorrect; `scripts/claude_config_audit.py:37` read)
**Legibility-target:** for-author

**Evidence:**
```
doc:195  3. **`claude-config-audit.sh`:** turn on `--include-plugins` so plugin, skills-folder and mod files are scanned after an edit.
scripts/claude_config_audit.py:37  def is_policy_file(p: Path) -> bool:
```

The per-edit hook passes one file, and `is_policy_file` drops `.ts` hooks modules and `hooks.json` before `--include-plugins` matters. As written, the item adds a detection layer that would never fire. It is a detection gap, not a bypass of an existing control.

**Recommendation:** Rewrite item 3 to widen `is_policy_file` (or add a mod-file predicate) for `hooks/hooks.json`, `hooks/*.ts` and `.claude-plugin/plugin.json`. Or replace it with a session-start scan of every mod folder, including a non-symlink `skills/`.

#### 5. Missing alternative: managed hooks and deny rules sit above mods, and the doc's claim that user settings are protected is weaker than stated

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:139`, `:157`, `:193-196`
**Boundary:** B4
**Move:** 5
**Confidence:** Medium (taken from the doc's own quote of the type declarations; not probed)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
139: ... "the chain is [managed settings hooks, ...hooks modules, the other settings hooks as core]" ...
157: So the user `settings.json`, which the guard and the deny rules already protect, cannot close this gap.
live: -rw-r--r-- 1 node node 5828 Dec 14 14:53 settings.json
```

By the doc's own quote, managed-settings hooks run before every mod's `tool.call` hook. So wiring `guard-trusted-writes.py` and the deny rules from the root-owned managed file puts them above a planted mod, and also out of reach of a same-uid write. That matches H1 more closely than the node-owned `settings.json`. The "already protect" at line 157 holds against the model's tool calls only. 2c shows a loaded mod gets past both. Item 4 (`--safe-mode`) covers headless review calls only, not interactive sessions.

**Recommendation:** List "move the hook wiring and deny rules into the managed file" as an option next to item 1, and have the host check confirm the order (managed hook, then mod). Qualify line 157.

#### 6. The doc names the account's plan tier, a personal synced plugin, and a working bypass recipe in a repo that has a GitHub remote

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:49`, `:52`, `:181-186`
**Boundary:** B7
**Move:** 6 (follow the secrets), 7 (what is serialized out)
**Confidence:** Low. It depends on whether `origin` (`github.com/magfrump/claude-workflows`) is or becomes public, which was not checked because the sandbox has no egress.
**Legibility-target:** for-author

**Evidence:**
```
49: "authMethod": "claude.ai", "subscriptionType": "<removed>", "planTier": "<removed>"
52: Synced from claude.ai: <personal-plugin>@synced  (~/.claude/plugins/synced/<org>_<id>/<personal-plugin>~g2)
182: on('tool.call', { tool: 'Read' }, async ($, e: any, next) => {
```

Email, org and account IDs are redacted (`<org>_<id>`, "identity fields removed"), and no secret appears. What remains is the plan tier, the name of a personal account plugin, and a ready recipe for an unfixed gap in this setup. None of it is a credential. In a private, solo repo (the memory rule says never push) this is fine. If the repo is public, it tells readers which bypass is still open until the follow-up lands.

**Recommendation:** Drop `planTier` and `subscriptionType` (line 25's "personal <tier> plan" is enough), and write the synced plugin as `<plugin>@synced`. Keep the recipe if the repo stays private.

#### 7. Host-paste ergonomics: `exit 1` closes the owner's terminal, and `{{.Config.Image}}` can name a rebuilt image

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:222-223`
**Boundary:** B1, B2
**Move:** 3
**Confidence:** High (fact-check claims 26b, 26c)
**Legibility-target:** for-author

**Evidence:**
```
222: C=$(docker ps -q --filter label=cc-project); test "$(printf '%s\n' "$C" | grep -c .)" = 1 || { echo "need exactly one running cc-isolated container"; exit 1; }
223: IMG=$(docker inspect --format '{{.Config.Image}}' "$C") || exit 1
```

Pasted into an interactive shell, `exit 1` closes the owner's terminal. That is the likely outcome whenever two cc-isolated projects are running. `.Config.Image` is the tag as given when the container was created. After an `install.sh` rebuild, that tag points to a newer image than the one running, so 2d would be answered for a different build. It is not a host-safety problem: the container has no mounts, no added capabilities and no network.

**Recommendation:** Wrap the host part in `( ... )` or use `if ...; then ...; fi` with no `exit`. Use `{{.Image}}` (the image ID), and print `claude --version` next to the live container's version.

## Untested bypass candidates

- **Swap the `~/.claude/hooks` symlink for a real directory** (B5). `settings.json` runs hooks as `bash /home/node/.claude/hooks/...`. The swap is written as a script run by path, which the guard's Bash text match cannot see. This predates the diff and is outside it, but it is the same family as Finding 2 and touches H1. Not tested: the review must not write under the real `~/.claude`.
- **Install through marketplace config:** write `known_marketplaces.json` / `installed_plugins.json`, or a project `.claude/settings.json` with `enabledPlugins` and `extraKnownMarketplaces`. The doc's guard table shows `installed_plugins.json` gets no opinion even for Bash. Not tested: needs a live loader run.
- **Plant in auto mode:** the classifier decides file-tool writes to `~/.claude/plugins/cache/...` (the doc lists this as not probed). This is the realistic in-scope path for an injection chain from outside text. Not tested: needs `claude -p`.
- **`--plugin-dir` passed in repo-built headless argv** (`scripts/lite-review.py`, `test/skills/generate-reports.bash`): would `allowManagedModsOnly` block a flag-loaded mod? The paste tests this case (Finding 1 aside). Not executed here.
- **Synced account plugins** (B6) under `allowManagedModsOnly`. Not in the paste.
- **A managed-settings path override through the environment**, if the engine honours one: a same-uid launcher could point it at a node-owned file. Not checked against 2.1.347.

## Endorsement Claims

- **Claim:** The host paste's `docker run` passes no `-v`/`--mount`, `--privileged`, `--cap-add`, `--pid`/`--ipc host` or network other than `none`, and `--rm` removes the container.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:224`
  **Evidence:** read-static
  **Verified:** read line 224. `rg VOLUME devcontainer-config/Dockerfile` finds no `VOLUME`, so the run creates no anonymous volumes and does not mount the `~/.claude` volume or its credentials.
  **Not verified:** what the owner's Docker daemon adds by default (`daemon.json` default runtimes or userns), and the image's `devcontainer.metadata` labels, which plain `docker run` should ignore. Not run on a host.
  **route: code-fact-check**
- **Claim:** Both heredoc delimiters are quoted (`<<'EOF'`, `<<'IN'`), so the host shell expands nothing inside them. Only lines 222–224 run in the host shell.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:222-226`
  **Evidence:** read-static (fact-check 26a ran `bash -n` on all three bodies)
  **Verified:** delimiter quoting and the fact-check's parse results.
  **Not verified:** the paste's behaviour when run end to end on a host.
- **Claim:** The doc redacts the email, org ID and account ID from the `auth status` and synced-plugin output.
  **Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:48-52`
  **Evidence:** read-static
  **Verified:** lines 48–52 and a read of the whole doc.
  **Not verified:** the scratch probe outputs, which stay outside the repo and were not read.

## Primitive sweep

Primitive: process exec / file write in the host paste (S1, S3)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:222` `docker ps -q --filter label=cc-project` | S2 | count must equal 1 | Finding 7 (`exit 1`) |
| `:223` `docker inspect {{.Config.Image}}` | S2 | `|| exit 1` | Finding 7 (rebuilt tag) |
| `:224` `docker run ... -u root ... bash -s` | S3 | `--rm --network none`, no mounts | cleared: no host-side reach (Endorsement 1) |
| `:226` `cat > /tmp/node-probe.sh` (root, in container) | S3 | throwaway fs | cleared: removed with the container |
| `:232-235` `mkdir`/`printf` into `$T` (node) | S3 | `mktemp -d`, `cd` abort | cleared: temp paths, code-constant text |
| `:242` `claude plugin list` | S3 | `timeout 120` | Finding 1 (may read stdin) |
| `:243` `claude -p ... --plugin-dir` | S3 | `timeout 180`, logged out, no network | Finding 1 (reads stdin) |
| `:246`, `:249` `runuser -u node -- bash` | S3 | none on stdin | Finding 1 |
| `:247-248` `mkdir`/`printf` into `/etc/claude-code` (root) | S3 | `|| exit 1` | cleared for safety; never reached in practice (Finding 1) |

Probe-script exec in the "Commands run" block (`:161-177`) is a record of past runs and is not run by anyone. Not swept as live call sites.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `claude` reads stdin, so the managed phase is skipped | Medium | B3 | `research…:224,243,246-249` | High (mechanism) / Medium |
| 2 | Symlink-swap plant path missed; place A wrong for the real layout | Medium | B5, B4 | `research…:15,67,191,194` | High |
| 3 | Host check covers 2 of 4 load paths | Medium | B4, B6 | `research…:193,237-244` | Medium |
| 4 | `--include-plugins` item would not scan mods | Low | B4 | `research…:195` | High |
| 6 | Plan tier, synced plugin name, recipe in a repo with a remote | Low | B7 | `research…:49,52,181-186` | Low |
| 7 | `exit 1` closes the terminal; `.Config.Image` can name a rebuilt image | Low | B1, B2 | `research…:222-223` | High |
| 5 | Managed hooks/deny as an alternative; "already protect" overstated | Informational | B4 | `research…:139,157,193-196` | Medium |

## Overall Assessment

The doc changes no enforcement code. Its core finding (2c: a loaded mod outranks `permissions.deny` and every PreToolUse hook) is well evidenced and matches the fact-check. The host paste is safe for the host: no mounts, no network, `--rm`, quoted heredocs. But as written it very probably fails to measure what it is for. `claude` inherits the heredoc as stdin and consumes the managed phase, so the owner's one terminal run would answer only the control half (Finding 1). Fix that with `</dev/null` before filing it as a `you: terminal` entry. That is the single most important change. The proposals are directionally sound (a root-owned managed file is the only H1-consistent control), but they are incomplete in ways the follow-up's pre-mortem must carry. The real container's `skills` and `hooks` are node-owned symlinks into the root-owned payload, and swapping one is a plant path that survives restarts and is missing from the bypass families (Finding 2). The host check should also cover the plugin-cache and project-skills load paths (Finding 3). Everything here is fixable in place in the doc. No HALT pattern matched. No findings within the code paths read rise above Medium. The endorsement claims are pending execution verification.

## Goal-Alignment Note

- Success criterion (restated verbatim): "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-mod-gap-probe/docs/reviews/security-review-2026-12-15-mod-gap.md with `Commit: 27d7c4e4` as its first line, structured per the security-reviewer skill, with the full report repeated in your final message."
- Answered: whether the host paste is safe to run on the host (yes: no mounts, no network, `--rm`, nothing left behind) and whether it works (no: Finding 1, with Finding 7 as smaller fixes). Disclosure: identity fields are redacted, and the plan tier, the plugin name and the recipe remain (Finding 6). Soundness of the proposed follow-ups: the symlink-swap family is missing (Finding 2), host coverage of the load paths is partial (Finding 3), item 3 is ineffective (Finding 4), and managed-hook wiring is an alternative (Finding 5). The bypass families the brief named (Bash/script writes, synced plugins, cache rewrites) are dispositioned above or under Untested bypass candidates.
- Out of scope: a deliberately hostile branch or loop (S1). Findings 2 and 3 are framed for an honest slip or an injection chain from outside text, not a hostile author. Any rerun of `claude -p` (forbidden by the brief). Any write under the real `~/.claude`.
- Escalate: (a) Finding 1 should be fixed before the paste becomes a `you: terminal` entry, or the owner's run answers half of 2d. (b) The swap of the `~/.claude/hooks` symlink (Untested bypass candidates) may be an H1 gap that predates this diff. The orchestrator should consider filing it for the follow-up's pre-mortem or as its own roadmap item. (c) Whether `origin` is public decides Finding 6's weight.
