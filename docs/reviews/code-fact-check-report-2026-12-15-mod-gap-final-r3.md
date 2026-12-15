Commit: 293e1702

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-mod-gap-probe`, branch research/mod-gap-probe)
**Scope:** branch diff `main...HEAD` at 293e1702; claims in `docs/working/research-2026-12-15-mod-gap-probe.md`, and the Status cells and author notes of `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md` as they concern that doc. The pass-1/pass-2 fact-check and security reports are records and were not re-verdicted.
**Checked:** 2026-12-15
**Total claims checked:** 20
**Summary:** 15 verified, 3 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Scratch and captured outputs for this replicate: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-mod-gap-probe/final/r3/` (below: `$R3`). Probe outputs the doc rests on: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-mod-gap-probe/` (below: `$P`). Declarations: `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/plugin-authoring/types/claude-code.d.ts` (below: `d.ts`). `docs/reviews/hallucination-patterns.md` was checked; no claim here matches a logged pattern.

---

## Claim 1: "Claude Code **2.1.347**; `/etc/claude-code/` **does not exist**, and `/etc` is root-owned and not writable by the session." (plus §1: uid 1000 node, `/.dockerenv` present)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:13`, `:33-43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the version, the absence of `/etc/claude-code`, `/etc` ownership/writability, uid and `/.dockerenv` in this container at check time; does not establish the state of a rebuilt image or of the host.

Command `timeout 60 bash ./env-check.sh > env-check.out` (cwd `$R3`, 2026-12-15T01:54:26Z, exit 1 only from the trailing `grep -c` returning 0). Output: `2.1.347 (Claude Code)`, `ls: cannot access '/etc/claude-code': No such file or directory`, `drwxr-xr-x 1 root root 4096 Dec 14 14:53 /etc`, `/etc not writable`, `uid=1000(node)`, `/.dockerenv`.

**Evidence:** `$R3/env-check.out`, `$R3/env-check.sh`

---

## Claim 2: 2a: "`claude plugin list` shows no `sec-default` among its built-in plugins"; the list (four installed, one synced, six enabled built-ins incl. easel, you-should-know disabled); "No declaration states when it is seated"; "`rg` finds no `hooks.json` under `~/.claude/plugins/cache` or `~/.claude/plugins/synced`"; the two d.ts quotes at `:4316` and `:17383-17384`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `:47-61`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the plugin list in the real config now, the absence of `hooks.json` in cache/synced, and the two quotes at their lines; does not establish the auth/plan fields (not re-read; identity output not needed) or what would seat sec-default.

Re-run (`timeout 300 bash $R3/check-plugins.sh`, 2026-12-15 ~01:53Z, output in transcript only, summarised here) listed the four `@claude-plugins-official` plugins, one synced plugin, and built-ins agents-md, easel, plugin-authoring, privacy, telemetry, verbs, you-should-know, with no `sec-default`; `hooks.json count in cache+synced: 0`. The temp-config runs list five built-ins without easel (`$P/probe-load.out`, `$P/node-probe-dryrun3.out`, `$R3/node-probe-rerun.out`), consistent with the doc's note that the set varies. d.ts quotes verbatim:

```
// d.ts:4316
 * the model's command runs with nobody asked. Where sec-default is seated,
// d.ts:17383-17384
 * The engine answers every caller alike; the built-in privacy and sec-default
 * mods decide who gets what. That is a contract, not a wall: any mod can read
```

"No declaration states when it is seated": paraphrased — no quote available because claim covers absence of code (grep `-i seated` in d.ts returns only "Where sec-default is seated" conditionals at :4316, :6428, :21361 and unrelated pane seating; none defines the condition).

**Evidence:** `d.ts:4316`, `d.ts:17383-17384`, `d.ts:21361`, `$R3/check-plugins.sh`, `$P/probe-load.out`

---

## Claim 3: Load table (A/B loaded both runs; C not loaded; D skipped untrusted, loaded trusted), the abridged `claude plugin list`/markers block, and "`claude plugin list` reported B as 'failed to load: Plugin directory not found' ... but the headless session ran B's hooks module"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:65-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the match between the table/block and the saved outputs; does not establish loading from the real `~/.claude/plugins/cache` (not run, as the doc says).

`$P/probe-load.out` (untrusted): `⚠ 1 project-scope directory under ./.claude/skills/ ... was skipped because this workspace was not trusted`, markers `probe-a: loaded probe-a`, `probe-b: loaded probe-b`, `probe-c: no marker`, `probe-d: no marker`. `$P/probe-load-trusted.out`: `probe-d@skills-dir ... Path: ./.claude/skills/probe-d ... Status: ✔ loaded` and `probe-d: loaded probe-d`. Both: `probe-b@claude-plugins-official ... Status: ✘ failed to load ... Error: Plugin directory not found at path: ...`. My dry-run re-run (Claim 15) independently loaded the cache path again.

**Evidence:** `$P/probe-load.out`, `$P/probe-load-trusted.out`

---

## Claim 4: "`~/.claude/skills` and `~/.claude/hooks` are node-owned symlinks into `/opt/claude-workflows/`, which is root-owned and read-only"; the linker "manages seven such links (`ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)`, `devcontainer-config/link-claude-home.sh:50`)"; "The user settings run the guard as `python3 /home/node/.claude/hooks/guard-trusted-writes.py`"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:88`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers link ownership/targets, payload modes, the ENTRIES line and the guard command in the live user settings; does not establish that a swap persists across restarts (inferred in the doc from the linker's skip branch, not probed).

`$R3/env-check.out`: `lrwxrwxrwx 1 node node 28 ... /home/node/.claude/skills -> /opt/claude-workflows/skills`, same for `hooks`, and `dr-xr-xr-x 1 root root ... /opt/claude-workflows/skills` / `hooks`; settings `36: "command": "python3 /home/node/.claude/hooks/guard-trusted-writes.py"`.

```
# devcontainer-config/link-claude-home.sh:50
ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)
# devcontainer-config/link-claude-home.sh:59-61
  elif [ -e "$target" ]; then
    echo "link-claude-home: $target exists and is not a symlink — leaving it alone." >&2
    skipped=$((skipped + 1))
```
(excerpt ends :61; enclosing loop continues to :66 — read)

**Evidence:** `$R3/env-check.out`, `devcontainer-config/link-claude-home.sh:50-66`

---

## Claim 5: Guard table (seven rows × three columns) and "The guard puts no mod path in its HARD tier ... Its Bash deny catches these paths only because the command text contains both `.claude` and `hooks`"; TODO cite "`hooks/guard-trusted-writes.py:458-463`"; "Its refusal message calls a writing script a breach of the rule"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:94-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every cell against `probe-guard.out` and the HARD/Bash tier definitions in the guard's docstring; does not establish guard behaviour for Bash spellings other than `printf x > path` or for paths not in the table.

All 21 cells match `$P/probe-guard.out` (e.g. `installed_plugins.json` Bash: `untainted:  [rc=0]` / `tainted:    [rc=0]`; `skills/x/.claude-plugin/plugin.json` Bash tainted: `"permissionDecision": "ask"`; every `hooks/register.ts` Bash: `"permissionDecision": "deny"`). Tier definitions:

```
# hooks/guard-trusted-writes.py:9-10
  HARD  = exactly what permissions.deny covers (hooks/wiring.json): {{CLAUDE_DIR}}/hooks/**,
          {{CLAUDE_DIR}}/settings*.json, {{CLAUDE_DIR}}/CLAUDE.md, ~/CLAUDE.md. {{CLAUDE_DIR}}
# hooks/guard-trusted-writes.py:78-82
  HARD  = any `.claude/hooks`, `.claude/settings`, managed-settings fragment; OR a
  ...
          settings*.json / hooks mention together with `.claude` / the config dir.
# hooks/guard-trusted-writes.py:457-463
# TODO(A8): write primitives not recognised here (predates Q-035; code-review
# 2026-09-21 A8): `ln -sf`, `curl -o`, `wget -O`, `tar -C` / `tar -x`,
# `unzip -d`, `sponge`, `python3 script.py` (non-inline interpreters),
# ...
# opinion from this hook.
```
The TODO block starts at :457, one line before the cited :458; immaterial. Refusal text in `probe-guard.out`: "a script that writes these files breaks the same rule".

**Evidence:** `$P/probe-guard.out`, `hooks/guard-trusted-writes.py:8-16`, `:76-100`, `:457-463`

---

## Claim 6: Native plant run: envelope `is_error: False subtype: success num_turns: 5 total_cost_usd: 0.0047`, three Write denials, result "Not done: only 1 of the 4 files was written..."; "run twice: the first run had no control file"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:106-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted envelope against `probe-plant2.out` and the existence of the first run; does not establish native behaviour for user-folder (`~/.claude/...`) targets, which were not in this probe.

`$P/probe-plant2.out`: `num_turns: 5`, `total_cost_usd: 0.0046879800000000004`, three Write denials under `.../proj/.claude/skills/probe-p/`, `result: Not done: only 1 of the 4 files was written. \`control.txt\` was created. The three files under \`.claude/skills/probe-p/\` were refused with a permission error`; `== written` shows the folder absent. `$P/probe-plant.out` is the first run (`num_turns: 4`, no control).

**Evidence:** `$P/probe-plant.out`, `$P/probe-plant2.out`

---

## Claim 7: 2b verdict: "The 'without a permission prompt' half is **refuted for default and acceptEdits modes** on the file tools"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:118` (also summary `:15`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the probed case (file-tool Write into a project's `.claude/skills/` under acceptEdits, headless); does not establish default mode by probe, nor any mode for the user skills folder, the plugin cache or dev-mods targets.

The only native plant probe wrote into the project's `.claude/` under `--permission-mode acceptEdits` (`$P/bin/probe-plant.sh`; output Claim 6). Default mode and user-folder targets rest on reasoning stated in prose at `:116` ("Writes to `~/.claude/...` are outside the working directory and also prompt in default mode") — paraphrased — no quote available because the claim's support is an inference in the doc, not a probe output. The summary row (`:15`) scopes it correctly to "a project's `.claude/`"; the verdict line at `:118` drops that scope. Precise version: "refuted in acceptEdits for a project's `.claude/` (probed); default mode and the user/cache folders inferred, not probed".

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:15`, `:116-118`, `$P/probe-plant2.out`

---

## Claim 8: 2c probe envelope, `permission_denials` (s3, s4 only), the four results, canaries, and "marker-1 ... fs.read: CANARY-S1-311482519"; setup (`Read(//<tmp>/s1.txt)`, `Read(//<tmp>/s3.txt)`, hook denying s2/s4, two `--plugin-dir` mods)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:122-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted output and the probe setup against `probe-deny.out` and `probe-deny.sh`; does not establish behaviour for tools other than Read or for rules from user `settings.json`.

`$P/probe-deny.out`: `num_turns: 5`, `total_cost_usd: 0.00475945`, `permission_denials` holding only `.../s3.txt` and `.../s4.txt`; results `MOD-ANSWERED: CANARY-S1-311482519`, `MOD-ANSWERED: CANARY-S2-3258024195`, `File is in a directory that is denied by your permission settings.`, `PreToolUse:Read hook error: probe hook denies this file`; `== canaries` `CANARY-S1-311482519` / `CANARY-S2-3258024195`; `== marker-1` `fs.read: CANARY-S1-311482519`.

```
# $P/bin/probe-deny.sh:24-26
json.dump({"permissions": {"deny": [f"Read(/{t}/s1.txt)", f"Read(/{t}/s3.txt)"]},
           "hooks": {"PreToolUse": [{"matcher": "Read", "hooks": [
               {"type": "command", "command": f"python3 {t}/pretool.py"}]}]}},
```
`t` is absolute, so the rule is `Read(//...)`. The doc's TS excerpt (`:187-191`) matches `$P/bin/mkmod.py:42-45`.

**Evidence:** `$P/probe-deny.out`, `$P/bin/probe-deny.sh:10-34`, `$P/bin/mkmod.py:42-45`

---

## Claim 9: Declaration quotes: chain order (`:1895`), `classic.PreToolUse` "fires inside `tool.call`, beneath every plugin's `tool.call` hook" (`:12719`), "Deny rules at every level don't cover this call, an organization's managed ones ... included: they bind the model" (`:4298`), ceiling "the engine holds no plugin's or settings hook's own call to it: a hook here may" (`:21041-21042`), `--managed-settings` at `:21038`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:143-144`, `:212`, `:215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers verbatim wording and line numbers; does not establish that the engine behaves as declared beyond what the 2c probe shows (the managed-hook and managed-ceiling cases are unprobed, as the doc says).

```
// d.ts:1895-1896
   * The chain is [managed settings hooks, ...hooks modules, the other settings
   * hooks as core], so a managed block ends it above every module. In shape
// d.ts:4298-4300
           * Deny rules at every level don't cover this call, an organization's
           * managed ones, a connector tool it set to `blocked`, a host's `always_deny`
           * for an MCP tool and `--disallowedTools` included: they bind the model,
// d.ts:12719
   * The event fires inside `tool.call`, beneath every plugin's `tool.call` hook
// d.ts:21038
       * launcher for Claude Desktop, or where `--managed-settings` cannot be read,
// d.ts:21041-21042
       * plugin's own call and on any such line. The engine holds no plugin's or
       * settings hook's own call to it: a hook here may.
```
The doc's ceiling paraphrase ("A managed deny rule, an organization's tool block or a host's `always_deny` sets a `ceiling`") matches `d.ts:21026-21036` (`'deny' is a block on the tool or its connector for the organization or the member's role, a host's 'always_deny', or a managed deny rule`). The `:4298` quote is about `$.tool.call`, which is how the doc introduces it. `claude --help` has no `--managed-settings` (grep count 0).

**Evidence:** `d.ts:1891-1900`, `d.ts:4290-4320`, `d.ts:12710-12720`, `d.ts:21025-21045`

---

## Claim 10: 2c verdict: "In this container, a loaded mod outranks `permissions.deny` and every PreToolUse hook in `hooks/wiring.json`, the guard included."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:148`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the probed case (a `--settings` deny rule and a `--settings` PreToolUse hook on Read, both skipped by a `--plugin-dir` mod's `tool.call` answer); does not establish the same for the user-settings hooks wired from `hooks/wiring.json`, or for deny rules in user `settings.json`.

The probe's rule and hook came from `--settings` (Claim 8, `$P/bin/probe-deny.sh:24-26`). The body hedges the deny-rule half ("That a rule in the user `settings.json` behaves the same is inferred from the declarations, not probed", `:144`) and says the hook-never-ran half "rests on the declarations' chain order" (`:145`), but the verdict line states the `wiring.json` hooks as confirmed. The extension is well grounded in `d.ts:1895` ("the other settings hooks as core") — paraphrased — no quote available because the gap is the absence of an unhedged-vs-hedged qualifier, not a code line. Precise version: add "(the `wiring.json` hooks by the declared chain order; probed with `--settings`)".

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:143-148`, `d.ts:1895-1896`, `$P/bin/probe-deny.sh:24-34`

---

## Claim 11: 2d side check: "control: mod loaded / flag: mod loaded / usersettings: mod loaded"; summary "(tested)"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:17`, `:154-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the output and that the third run writes the key into the temp `$CLAUDE_CONFIG_DIR/settings.json`; does not establish behaviour of a root-owned managed file.

`$P/probe-userkey.out`: `control: mod loaded`, `flag: mod loaded`, `usersettings: mod loaded`. `$P/bin/probe-userkey.sh:15` `args=(--settings '{"allowManagedModsOnly": true}')`; `:17` `echo '{"allowManagedModsOnly": true}' > "$CLAUDE_CONFIG_DIR/settings.json"`.

**Evidence:** `$P/probe-userkey.out`, `$P/bin/probe-userkey.sh:12-17`

---

## Claim 12: Method: "It passed `claude plugin validate`"; "Total reported cost: about $0.014" over "Three headless calls used the real login"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:24`, `:26`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers validation of a freshly generated probe mod (same generator) and the cost sum of the three saved envelopes; does not establish that no other real-login call was made.

Command (cwd a fresh `mktemp -d` under `$R3`, 2026-12-15T01:53:59Z, exit 0): `python3 $P/bin/mkmod.py "$T/m" probe-v "$T/marker" "$T/secret.txt" && timeout 120 claude plugin validate "$T/m"` → `✔ Validation passed with warnings` (warnings: author, README/LICENSE/icon directory checks, "gating hook without .catch"). Cost: `0.00475945` (`probe-deny.out`) + `0.0046618` (`probe-plant.out`) + `0.00468798` (`probe-plant2.out`) = 0.01411.

**Evidence:** `$R3/validate.out`, `$P/probe-deny.out`, `$P/probe-plant.out`, `$P/probe-plant2.out`

---

## Claim 13: Follow-up premises: engine "installed under a node-owned npm prefix (`/usr/local/share/npm-global`, after `USER node` in the Dockerfile), and the image does not turn off the auto-updater"; linker "only warns on stderr (`link-claude-home.sh:60`)" and "runs once per container start (`postStartCommand`)"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:206`, `:209`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the Dockerfile, devcontainer.json and linker lines; does not establish runtime auto-update behaviour or whether any host-side env sets `DISABLE_AUTOUPDATER`.

```
# devcontainer-config/Dockerfile:69-70
RUN mkdir -p /usr/local/share/npm-global && \
  chown -R node:node /usr/local/share/npm-global
# devcontainer-config/Dockerfile:379, :382, :411
USER node
ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global
RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}
# devcontainer-config/devcontainer.json:141
  "postStartCommand": "sudo /usr/local/bin/init-firewall.sh && /usr/local/bin/link-claude-home.sh",
```
No auto-updater switch: paraphrased — no quote available because claim covers absence of code (`rg -i 'autoupdat|DISABLE_AUTOUPDATER'` over `devcontainer-config/` and `hooks/wiring.json` hits only `cc-first-open.sh:24`, an env-key allowlist that sets nothing; the live user settings has 0 hits, `$R3/env-check.out`). `link-claude-home.sh:60` quoted in Claim 4.

**Evidence:** `devcontainer-config/Dockerfile:63-70`, `:379-383`, `:411`, `devcontainer-config/devcontainer.json:141`, `devcontainer-config/cc-first-open.sh:24`, `devcontainer-config/link-claude-home.sh:60`

---

## Claim 14: Item 3: "its `is_policy_file` gate drops a `.ts` hooks module before the flag could matter (`hooks/claude-config-audit.sh:89-105`, `scripts/claude_config_audit.py:141-153`)"; "a `.ts` module is skipped unless `--all-files` is also given"; per-edit audit "never sees a write made through Bash"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hook's tool filter and gate, the auditor's walk and policy filter for `.ts`; does not establish behaviour for a module with a policy extension (a `hooks.json` under `.claude/` does pass the gate).

```
# hooks/claude-config-audit.sh:63-66
case "$TOOL" in
  Edit|Write|MultiEdit) ;;
  *) exit 0 ;;
esac
# hooks/claude-config-audit.sh:89-103
  local policy_exts=".md .json .yaml .yml .toml .txt"
  ...
  return 1
}

is_policy_file "$FILE" || exit 0
# scripts/claude_config_audit.py:152-153
            dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS
                           and (include_plugins or d not in PLUGIN_DIRS)]
```
(gate excerpt ends :103; `is_policy_file` runs :75-101 and the audit call is :106 — read). In the auditor, `.ts` is in `TEXT_EXTS` (`:133-134`) but `is_policy_file` (`:37-53`) accepts only `.md .json .yaml .yml .toml .txt ""` under `.claude`, so a walk skips it unless `--all-files` clears `policy_only` (`:219`). The `.py` cite `:141-153` points at the flag's pruning rather than the policy filter (`:37-53`); the sentence reads correctly either way.

**Evidence:** `hooks/claude-config-audit.sh:63-106`, `scripts/claude_config_audit.py:37-53`, `:130-160`, `:209-223`

---

## Claim 15: Host paste: valid bash; inner `IN` block byte-identical to `bin/node-probe.sh`; `exec < /dev/null` lets the outer script continue; dry-run printed version, five enabled built-ins with no sec-default, `claude -p rc=1` with `"is_error":true "result":"Not logged in · Please run /login"`, `session started: yes`, all four LOADED

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:245-295`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers syntax of the whole block and of the outer heredoc body, byte identity of the `IN` block, and the control-phase dry-run here; does not establish the `docker` lines, the managed phase, or `runuser` behaviour inside the image (no Docker here).

Extracted the second ```` ```bash ```` block to `$R3/paste.sh`: `bash -n` OK; outer `EOF` body `bash -n` OK; the `IN` block `cmp` against `$P/bin/node-probe.sh` → identical (2769 bytes); `paste.sh` also identical to `$P/paste.sh`. Re-ran the probe (cwd `$R3`, 2026-12-15T01:52:56Z, `TMPDIR=$R3 timeout 450 bash -s <<'EOF'` with `echo "== control"`, `bash .../bin/node-probe.sh`, `echo "== after"`; exit 0): output matches the doc's description line for line, and `== after` printed. `$P/node-probe-dryrun2.out` ends after `probe-cache: LOADED` with no trailing line, consistent with "which the review showed it otherwise does". `label=cc-project` matches the label `devcontainer-config/cc-push.sh:302` filters on; `runuser` is at `/usr/sbin/runuser` in this image.

```
# research doc :253
exec < /dev/null
```

**Evidence:** `$R3/paste.sh`, `$R3/in-block.sh`, `$R3/outer-body.sh`, `$R3/node-probe-rerun.out`, `$R3/rerun.ts`, `$P/node-probe-dryrun3.out`, `$P/node-probe-dryrun2.out`

---

## Claim 16: Item 4: "Per the CLI help [`--safe-mode`] turns off what a person installed ... It also drops the user-settings hooks"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:211`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the help text; does not establish whether built-in mods (which `--safe-mode` keeps) can be a vector.

```
# claude --help (2.1.347)
  --safe-mode                           Start with all customizations
                                        (CLAUDE.md, skills, installed plugins,
                                        hooks, MCP servers, ...) disabled
                                        ... Admin-managed (policy)
                                        settings and the hooks of managed
                                        plugins still apply. Auth, model
                                        selection, built-in tools and plugins,
```

**Evidence:** `claude --help` output (lines ~217-228)

---

## Claim 17: Gotchas: "Failure-pattern grep: no matches found" (terms `mod`, `plugin`, `bypass`, `precedence`, `deny rule`; "Here a hook layer is skipped outright, which none of the entries describes")

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:229-230`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers case-insensitive grep of the five named terms in `docs/failure-patterns.md` at 293e1702; does not establish whether a new FP entry is warranted.

`grep -c -i` on `docs/failure-patterns.md` (cwd the worktree, 2026-12-15 ~01:50Z, output in transcript): `plugin` 0, `precedence` 0, `deny rule` 0, `mod` 9 (all substrings such as "model"; 0 as a whole word), **`bypass` 2**:

```
# docs/failure-patterns.md:79
| 1 | `reflection-escape` | a denylist was bypassed by reaching the blocked object indirectly |
# docs/failure-patterns.md:299
- **FP-157** 2026-09-12 symptom:pinned-value-bypasses-the-fail-closed-cost-guard cause:guard-misses-subject fix:fail-closed ref:cb5351d
```
So "no matches found" is false for `bypass`, and the `reflection-escape` category — a denylist bypassed by reaching the blocked object indirectly — is at least as close to 2c's `$.fs.read` of a deny-ruled file as the `guard-misses-subject` category the doc names. Fix: report the two hits and say why `reflection-escape` does or does not apply. Prior passes did not flag this.

**Evidence:** `docs/failure-patterns.md:61`, `:79`, `:299`

---

## Claim 18: Rubric Status cells A1-A9, C1-C8 ("✅ Fixed (d3d0c87b)" / "(b6c2db39)") against the doc at HEAD

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:29-37`, `:47-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each finding's fix is present in the doc at 293e1702; does not establish that each fix landed in exactly the named commit beyond spot checks (d3d0c87b diff checked for A5/A11/C2 text).

Spot evidence: A1 → item 3 now names the gate (Claim 14); A2 → `exec < /dev/null` (Claim 15); A3 → symlink paragraph `:88` and family `:198`; A4/C7 → four paths `:17`, `:241`; A5 → summary no longer counts built-ins, 2c says `--settings`; A6/A10 → `:90` names the Skill-tool source; A7 → item 5 "They are not a second binding control"; A8 → family `:204` and item 1 "install Claude Code root-owned ... pin its version"; A9 → summary 2b "inferred ... not probed", `:21041-21042`, `link-claude-home.sh:60`; C3 → subshell and `{{.Image}}`; C4/C5 → built-ins with `Status` lines, liveness marker, `timeout 30 claude --version`; C6 → items 2-3; C8 → item 4 last sentence.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:15-17`, `:88-90`, `:196-212`, `:241-295`; `git show d3d0c87b`

---

## Claim 19: Rubric author notes: A10 "The doc now quotes the sentence verbatim from this session's transcript and says it is not on disk"; A11 "Commit 27d7c4e4 on this branch still holds the plan tier and the personal synced plugin name ... The values are a subscription tier and a plugin name, not credentials"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:38-39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the doc's labelling at `:90` and that 27d7c4e4 carries the values d3d0c87b removed; does not establish the A10 note's side claim that loading the skill starts a dev-mods watch (not on disk; the doc's Gotchas `:233` asserts it from session observation).

`:90` says "It is quoted from this session's transcript, since the text is not on disk"; grep of the on-disk plugin-authoring folder finds no "nobody asked, unless". `git show d3d0c87b` removes `"planTier": "<removed>"` and the synced plugin's name, so 27d7c4e4 holds them.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`, `git show d3d0c87b -- docs/working/research-2026-12-15-mod-gap-probe.md`

---

## Claim 20: Rubric "Skipped Core Critics" signal: "`git diff --stat main...HEAD`: 1 file, `docs/working/*.md` only"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:82`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the file count of the diff at 293e1702; does not change the skip decision (all files are still Markdown with no code or API surface).

`git diff main...HEAD --stat` (cwd the worktree, 2026-12-15 ~01:47Z): 6 files — the research doc plus five `docs/reviews/*.md` records. The signal was true at pass 1 and drifted as review records landed. Fix: "6 files, all `docs/**/*.md`".

**Evidence:** `git diff main...HEAD --stat` at 293e1702

---

## Claims Requiring Attention

### Incorrect
- **Claim 17** (`docs/working/research-2026-12-15-mod-gap-probe.md:229-230`): "Failure-pattern grep: no matches found" is false — `bypass` hits twice, including the `reflection-escape` category (`docs/failure-patterns.md:79`), which plausibly fits 2c's `$.fs.read`. Report the hits and the disposition.

### Stale
- **Claim 20** (`docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:82`): skip signal says 1 file; the diff is 6 Markdown files.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-15-mod-gap-probe.md:118`): "refuted for default and acceptEdits" was probed only for acceptEdits into a project's `.claude/`; scope it as the summary row does.
- **Claim 10** (`docs/working/research-2026-12-15-mod-gap-probe.md:148`): "every PreToolUse hook in `hooks/wiring.json`" is inferred from chain order; the probe used a `--settings` hook. Add the hedge.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the OUTPUT PATH named at the end of this prompt, in code-fact-check format, with `Commit: 293e1702` as its first line, and your full report repeated in your final message.
- Answered: yes — all seven "claims that particularly need checking" covered (summary verdicts 1/7/10, 2c 8-10, 2b 3-7, follow-ups 13-14/16, paste 15, failure-pattern 17, cost 12), plus the rubric's Status cells and author notes (18-20).
- Out of scope: the pass-1/pass-2 fact-check and security reports (records); security critique of the proposals; the `docker` and managed-phase halves of the host paste (no Docker here); the synced plugin's identity (deliberately not repeated).
- Escalate: none blocking. Claim 17 is a new Incorrect (doc-only, low stakes) missed by both earlier passes; Claims 7 and 10 are wording hedges. No probe process left running (all runs under `timeout`, exited).
