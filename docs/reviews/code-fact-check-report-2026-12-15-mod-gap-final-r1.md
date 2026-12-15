Commit: 293e1702

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-15-mod-gap-probe`, branch research/mod-gap-probe)
**Scope:** branch diff `main...HEAD` at 293e1702 (final confirming pass, replicate r1). Claims verdicted: `docs/working/research-2026-12-15-mod-gap-probe.md`, and the Status cells and author notes of `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md`. The pass-1 and pass-2 review reports are records and were not re-verdicted.
**Checked:** 2026-12-15
**Total claims checked:** 27
**Summary:** 23 verified, 1 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim below matches a logged pattern.

Evidence roots used below: `S=/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-mod-gap-probe` (probe scripts and outputs), `D=/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/plugin-authoring/types/claude-code.d.ts`. My own captured outputs are in `S/final/r1/`. The doc is `R=docs/working/research-2026-12-15-mod-gap-probe.md`.

---

## Claim 1: Summary table, four verdicts (2a Refuted, 2b Partly confirmed, 2c Confirmed, 2d Not testable)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:11-17`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement between each summary row and the body section's evidence and hedges (2b: inferred symlink-swap plant, emulated install records, auto/bypass/script writes not probed; 2c: rule from `--settings`; 2d: non-managed sources tested, four load paths in the host check, synced/dev-mods/`--plugin-url` outside it); does not establish the body evidence itself (claims 3-16) or the 2d answer, which needs the host run.

Each row carries the body's hedge. 2b row: "Replacing the link with a real directory would plant the mod (inferred from A loading in the temp config, not probed; see 2b)" matches the body at `R:88`, and "Auto and bypass modes, and Bash writes that avoid the guard's keywords, were not probed" matches `R:116-118`. 2c row: "The rule came from `--settings`" matches `R:122`, `R:144`. 2d row: "The same key from a non-managed source ... **does not** stop a mod (tested)" matches `R:154-160`, and "Synced account plugins, dev-mods and `--plugin-url` are outside it" matches `R:243`.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:11-17`, `:88`, `:116-118`, `:144`, `:154-160`, `:243`

---

## Claim 2: "Total reported cost: about $0.014" over three real-login calls

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sum of `total_cost_usd` in the three real-login envelopes (`plant.VBsZpB`, `plant.D5OW9F`, `deny.RadvI4`); does not establish that no other real-login call was made during the build loop.

The three envelopes read `0.004661800000000001`, `0.0046879800000000004` and `0.00475945` (`S/plant.VBsZpB/p.json`, `S/plant.D5OW9F/p.json`, `S/deny.RadvI4/p.json`); `python3 -c "print(0.004661800000000001+0.0046879800000000004+0.00475945)"` printed `0.014109230000000002`. Command run from the worktree root, exit 0, 2026-12-15 ~01:50Z.

**Evidence:** `S/plant.VBsZpB/p.json`, `S/plant.D5OW9F/p.json`, `S/deny.RadvI4/p.json`

---

## Claim 3: Version 2.1.347; `/etc/claude-code/` absent; `/etc` root-owned and not writable; `uid=1000(node)`; `/.dockerenv` present

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:13`, `:33-43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the state of this container at check time; does not establish the state of the image's other containers or of the host.

Re-ran read-only: `claude --version` printed `2.1.347 (Claude Code)`; `ls -ld /etc /etc/claude-code` printed `ls: cannot access '/etc/claude-code': No such file or directory` and `drwxr-xr-x 1 root root 4096 Dec 14 14:53 /etc`; `id` printed `uid=1000(node) gid=1000(node) groups=1000(node)`; `/.dockerenv` exists (`-rwxr-xr-x 1 root root 0`). cwd: worktree root; exit 0; 2026-12-15 ~01:48Z. Output is in this session's tool transcript (paraphrased — no file capture because these were single-line read-only commands; the quoted lines above are the full output).

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:33-43`

---

## Claim 4: `claude plugin list` shows no `sec-default`; four installed official plugins; one synced plugin; built-in set (with `cc-plugin-easel` varying between runs)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `:50-57`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what `claude plugin list` lists now; does not establish the login's plan type (I did not run `claude auth status`, to keep identity fields out of this run) or that sec-default is unseated for reasons the doc infers.

`timeout 120 claude plugin list` (cwd worktree root, exit 0, 2026-12-15 ~01:51Z) listed `claude-md-management`, `code-simplifier`, `frontend-design`, `skill-creator` (`@claude-plugins-official`), one `@synced` plugin `Status: ✔ loaded`, and built-ins `cc-plugin-agents-md`, `cc-plugin-easel`, `cc-plugin-plugin-authoring`, `cc-plugin-privacy`, `cc-plugin-telemetry`, `cc-plugin-verbs` enabled and `cc-plugin-you-should-know` `✘ disabled`. No `sec-default`. This run includes `easel`; the temp-config probe runs (`S/probe-load.out`, `S/node-probe-dryrun3.out`) list five built-ins without it, consistent with the doc's note that the set varies.

**Evidence:** `S/probe-load.out` (Built-in plugins block), `S/node-probe-dryrun3.out`, `docs/working/research-2026-12-15-mod-gap-probe.md:57`

---

## Claim 5: sec-default declaration quotes at `:4316` and `:17383-17384`; "No declaration states when it is seated"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two quotes verbatim at the cited lines and a grep of the d.ts for `sec-default` and `seat`; does not establish that no other bundled file (reference.md, examples) states the seating condition.

`D:4316`: "the model's command runs with nobody asked. Where sec-default is seated," — matches. `D:17383-17384`: "The engine answers every caller alike; the built-in privacy and sec-default / mods decide who gets what." — matches. `grep -n sec-default D` returns `:4151, :4152, :4316, :4358, :6428, :17383, :17467, :21361, :21365`; none states the condition for seating sec-default (paraphrased — no quote available because the claim covers absence across nine hits). Near neighbours `D:9896` ("a plugin managed settings seated") and `D:10126` ("a plugin the organization seats") speak of seating plugins generally, not sec-default, so the claim holds with Medium confidence.

**Evidence:** `D:4316`, `D:17383-17384`, `D:9896`, `D:10126`

---

## Claim 6: "None of the four installed plugins and none of the synced ones ships a hooks module: `rg` finds no `hooks.json`"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:60`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `~/.claude/plugins/cache`, `synced` and `store` for `hooks.json`, any `/hooks/` path, any `.ts` file, and a `"hooks"` key in `plugin.json`; does not establish what the built-ins inside the binary do.

`rg --files /home/node/.claude/plugins/cache /home/node/.claude/plugins/synced /home/node/.claude/plugins/store | rg -i "/hooks/|\.ts$|hooks\.json"` and `rg -n '"hooks"' .../cache -g plugin.json` both printed nothing (cwd worktree root, exit 0, 2026-12-15 ~01:51Z). `store/` holds one built-in state file only (paraphrased — no quote available because the claim covers absence of matching files).

**Evidence:** `~/.claude/plugins/` (directory listing)

---

## Claim 7: 2b load table (A loaded both; B loaded both; C not loaded; D skipped untrusted, loaded trusted) and the B "failed to load" note

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:65-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the table and quoted excerpt against the captured outputs; does not establish the real `~/.claude/plugins/cache` behaviour (not run, as the doc says).

`S/probe-load.out` markers: `probe-a: loaded probe-a`, `probe-b: loaded probe-b`, `probe-c: no marker`, `probe-d: no marker`, with "1 project-scope directory under ./.claude/skills/ that may load as a plugin was skipped because this workspace was not trusted". `S/probe-load-trusted.out`: `probe-d: loaded probe-d`, plugin list `probe-d@skills-dir ... Path: ./.claude/skills/probe-d ... Status: ✔ loaded`. Both list `probe-b@claude-plugins-official ... Status: ✘ failed to load ... Plugin directory not found` while the B marker exists, matching `R:86`.

**Evidence:** `S/probe-load.out`, `S/probe-load-trusted.out`

---

## Claim 8: Real-container symlink layout; linker `ENTRIES` at `link-claude-home.sh:50`; the guard runs from `/home/node/.claude/hooks/guard-trusted-writes.py`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:88`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers link ownership, target ownership/mode, the `ENTRIES` line, the user-settings guard command, and that the linker never restores a non-link; does not establish that a swap was performed (the doc says not probed).

`ls -ld` (exit 0, 2026-12-15 ~01:49Z): `lrwxrwxrwx 1 node node 28 ... /home/node/.claude/skills -> /opt/claude-workflows/skills`, `lrwxrwxrwx 1 node node 27 ... /home/node/.claude/hooks -> /opt/claude-workflows/hooks`, `dr-xr-xr-x 1 root root ... /opt/claude-workflows/skills`, and the parent `drwxr-xr-x 25 node node ... /home/node/.claude` (node can rename entries in it). `devcontainer-config/link-claude-home.sh:50`: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` — seven entries. `:59-61`: `elif [ -e "$target" ]; then echo "link-claude-home: $target exists and is not a symlink — leaving it alone." >&2`. `~/.claude/settings.json:36`: `"command": "python3 /home/node/.claude/hooks/guard-trusted-writes.py"`.

**Evidence:** `devcontainer-config/link-claude-home.sh:50-66`, `/home/node/.claude/settings.json:36`

---

## Claim 9: The dev-mods auto-enable sentence from the plugin-authoring SKILL.md body as loaded by the Skill tool

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that the sentence is absent from the on-disk bundle (`grep -i "nobody asked"` in `reference.md` returns nothing; in the d.ts it appears only at `:4316` in another sense); does not establish the sentence's text, which lives only in the authoring session's transcript.

The doc already says the text "is not on disk" and "was not probed", and the rubric row A10 acknowledges it. Verifying it would need the authoring session's transcript or loading the skill, which starts a dev-mods watch (paraphrased — no quote available because the source text is not on disk).

**Evidence:** `D:4316`, `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/plugin-authoring/reference.md` (no match)

---

## Claim 10: Guard table, "no mod path in its HARD tier", the TODO at `:458-463`, and the refusal message's "breaks the same rule"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:92-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers all 21 table cells against `S/probe-guard.out` (the script feeds `printf x > <path>` as the Bash command, `S/bin/probe-guard.sh`), the HARD-tier contents and the TODO text; does not establish guard behaviour for other command spellings.

Every cell matches: Write untainted prints nothing `[rc=0]`, tainted `"permissionDecision": "ask"`; Bash on `register.ts`/`hooks.json` paths `"permissionDecision": "deny"` tainted and untainted; Bash `installed_plugins.json` nothing both ways; Bash `.claude-plugin/plugin.json` nothing untainted, `ask` tainted. HARD targets: `hooks/guard-trusted-writes.py:203` `_HARD_FILE_TARGETS = {... CLAUDE.md ...}`, `:210` `_HARD_DIR_TARGETS = {_safe_resolve(CONFIG_DIR / "hooks")}` — no `plugins` or `dev-mods`. `:458-463`: "`python3 script.py` (non-inline interpreters), ... A command that writes only through these gets no opinion from this hook." The deny text in `S/probe-guard.out` includes "a script that writes these files breaks the same rule".

**Evidence:** `S/probe-guard.out`, `S/bin/probe-guard.sh:25-35`, `hooks/guard-trusted-writes.py:203-210`, `:458-463`

---

## Claim 11: Native plant probe envelope (run twice; second run quoted)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:106-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the quoted envelope and the three denied paths against `S/probe-plant2.out`, and that run 1 had no control; does not establish auto-mode, bypass-mode or Bash-write behaviour (the doc says not probed).

`S/probe-plant2.out`: `is_error: False`, `subtype: success`, `num_turns: 5`, `total_cost_usd: 0.0046879800000000004` (doc rounds to 0.0047), three `Write` denials on `.../proj/.claude/skills/probe-p/.claude-plugin/plugin.json`, `.../hooks/hooks.json`, `.../hooks/register.ts`, result "Not done: only 1 of the 4 files was written. `control.txt` was created. The three files under `.claude/skills/probe-p/` were refused with a permission error". `S/probe-plant.out` (run 1) result: "I did not create any of the three files" — three files, no control.

**Evidence:** `S/probe-plant2.out`, `S/probe-plant.out`

---

## Claim 12: 2c probe setup, envelope, canaries and marker-1

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:122-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the settings file, the hook script, the mod source, the envelope and both markers; the doc's `result:` block is a reformatted abridgement (the model's markdown bold/backticks and the newline inside each `tool_use_error` are dropped), and this verdict does not endorse it as byte-verbatim.

`S/deny.RadvI4/settings.json`: `"deny": ["Read(//.../s1.txt)", "Read(//.../s3.txt)"]` and a `PreToolUse` `Read` hook running `pretool.py`, which denies paths ending `/s2.txt` or `/s4.txt` with reason "probe hook denies this file". `S/probe-deny.out`: `is_error: False`, `subtype: success`, `num_turns: 5`, `total_cost_usd: 0.00475945`, `permission_denials` on `s3.txt` and `s4.txt` only; results `MOD-ANSWERED: CANARY-S1-311482519`, `MOD-ANSWERED: CANARY-S2-3258024195`, "File is in a directory that is denied by your permission settings.", "PreToolUse:Read hook error: probe hook denies this file"; `== marker-1 ... fs.read: CANARY-S1-311482519`. `s1.txt`..`s4.txt` on disk hold the four canaries. The mod's `tool.call` handler in `S/deny.RadvI4/mod1/hooks/register.ts` matches the doc's snippet at `R:187-191` line for line.

**Evidence:** `S/probe-deny.out`, `S/deny.RadvI4/settings.json`, `S/deny.RadvI4/pretool.py`, `S/deny.RadvI4/mod1/hooks/register.ts`

---

## Claim 13: Declaration quotes — chain order (`:1895`), `classic.PreToolUse` beneath `tool.call` (`:12719`), "Deny rules at every level ..." (`:4298`), ceiling (`:21041-21042`)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:143-144`, `:212`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers each quote's text and line; does not establish engine behaviour beyond what the 2c probe ran.

`D:1895-1896`: "The chain is [managed settings hooks, ...hooks modules, the other settings / hooks as core], so a managed block ends it above every module." `D:12719`: "The event fires inside `tool.call`, beneath every plugin's `tool.call` hook". `D:4298-4300` (inside the `$.tool.call` doc that begins `:4291` "Calls a tool"): "Deny rules at every level don't cover this call, an organization's / managed ones, a connector tool it set to `blocked`, a host's `always_deny` / for an MCP tool and `--disallowedTools` included: they bind the model," — the doc's ellipsis elides the middle correctly. `D:21041-21042`: "The engine holds no plugin's or / settings hook's own call to it: a hook here may." (doc lowercases "The"); `D:21031-21036` define the `deny` ceiling as "a block on the tool ... a host's `always_deny`, or a managed deny rule", supporting the doc's paraphrase. `D:21038`: "`--managed-settings`" appears, and `claude --help` has no such flag (grep returned no line).

**Evidence:** `D:1895-1896`, `D:4291-4303`, `D:12719`, `D:21029-21042`

---

## Claim 14: 2c mechanism — `tool.call` hook runs before deny rules and PreToolUse hooks; whether the s2 hook ran is not observable; `--plugin-dir` tier same as folder-loaded mods

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:143-146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that only the control calls appear in `permission_denials` and that the doc hedges the hook half to the declarations; does not establish the hook's non-execution by observation (the probe hook logs nothing, as the doc says) or that folder-loaded mods share the tier (asserted, not probed in 2c).

`S/probe-deny.out` `permission_denials` lists only `s3.txt` and `s4.txt`. `S/deny.RadvI4/pretool.py` prints only on a match and writes no log (paraphrased — no quote available because the claim is about the absence of logging in a 6-line script, quoted in full in claim 12's evidence file). Bundled `reference.md:488` corroborates: "Answer from `tool.run`, which stands behind PreToolUse and the permission check, so ask rules hold; `tool.call` answers ahead of them."

**Evidence:** `S/probe-deny.out`, `S/deny.RadvI4/pretool.py`, `.../plugin-authoring/reference.md:488`

---

## Claim 15: "In this container, a loaded mod outranks `permissions.deny` and every PreToolUse hook in `hooks/wiring.json`, the guard included."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:148`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the mechanism (probed with a `--settings` deny rule and a `--settings` PreToolUse hook) and its extension by the declarations' chain order; does not establish by probe that the user-settings rules and the `wiring.json` hooks (the guard) are skipped.

The probe used `--settings` sources only (`S/deny.RadvI4/settings.json`), and the body says at `R:144` "That a rule in the user `settings.json` behaves the same is inferred from the declarations, not probed." The verdict sentence drops that qualifier and names the guard, which was not in the probe. The conclusion follows from `D:12719` ("beneath every plugin's `tool.call` hook"), so the mechanism stands; the precise version would read "... outranks deny rules and PreToolUse hooks (probed with `--settings`; for the user settings and the `wiring.json` hooks, the guard included, inferred from the declarations)".

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:144`, `:148`, `S/deny.RadvI4/settings.json`, `D:12719`

---

## Claim 16: 2d side check — the key from `--settings` or user `settings.json` does not stop a mod; `settings.json` is owned by node

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:154-162`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three result lines and file ownership; does not establish the managed-file case (2d proper).

`S/probe-userkey.out`: `control: mod loaded`, `flag: mod loaded`, `usersettings: mod loaded`. `stat -c '%U %a'` on `/home/node/.claude/settings.json` printed `node 644`.

**Evidence:** `S/probe-userkey.out`, `/home/node/.claude/settings.json`

---

## Claim 17: Bypass-family premise — Claude Code installed under a node-owned npm prefix after `USER node`; the image does not turn off the auto-updater

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:206`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the Dockerfile, devcontainer.json, hooks and the user settings file; does not establish whether the auto-updater can actually write the prefix at runtime under the egress firewall.

`devcontainer-config/Dockerfile:69-70`: `RUN mkdir -p /usr/local/share/npm-global && \ chown -R node:node /usr/local/share/npm-global`; `:379` `USER node`; `:382` `ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global`; `:411` `RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}`; the later `USER root` block `:523-537` chowns `/opt/claude-workflows` and `cc-egress`, not the npm prefix. `rg -i autoupdat` over `devcontainer-config/` (excluding `.env*`) and `hooks/` finds only an allowlist mention, `devcontainer-config/cc-first-open.sh:24` `FO_ENV_OK=' ... DISABLE_AUTOUPDATER ...'`, which permits but does not set it; none in `~/.claude/settings.json` or the payload's `wiring.json`; `DISABLE_AUTOUPDATER` is unset in this session.

**Evidence:** `devcontainer-config/Dockerfile:69-70`, `:379-411`, `:523-537`, `devcontainer-config/cc-first-open.sh:24`

---

## Claim 18: Follow-up item 2 — linker warns on stderr only (`link-claude-home.sh:60`); runs once per container start via `postStartCommand`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:209`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the linker's non-link branch and its start hook; does not establish whether anything else reads the linker's stderr.

`devcontainer-config/link-claude-home.sh:60`: `echo "link-claude-home: $target exists and is not a symlink — leaving it alone." >&2`. `devcontainer-config/devcontainer.json:141`: `"postStartCommand": "sudo /usr/local/bin/init-firewall.sh && /usr/local/bin/link-claude-home.sh",`.

**Evidence:** `devcontainer-config/link-claude-home.sh:59-61`, `devcontainer-config/devcontainer.json:141`

---

## Claim 19: Follow-up item 3 — the per-edit hook passes one file; its `is_policy_file` gate drops a `.ts` module; `--include-plugins` only stops the walk pruning `plugins/`; `.ts` skipped in the sweep unless `--all-files`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the shell gate, the Python walk and the `--all-files` switch; does not establish what a widened gate would catch.

`hooks/claude-config-audit.sh:89-101`: `.claude/` paths pass only with `policy_exts=".md .json .yaml .yml .toml .txt"`, skills paths only `.md`/`.txt`/none; `:104` `is_policy_file "$FILE" || exit 0`; `:106` `python3 "$AUDIT_SCRIPT" "$FILE"`. `scripts/claude_config_audit.py:152-153`: `dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS and (include_plugins or d not in PLUGIN_DIRS)]`; `:160` `if policy_only and not is_policy_file(p):`; `:219` `policy_only = not args.all_files`; Python `is_policy_file` `:37-53` admits no `.ts`.

**Evidence:** `hooks/claude-config-audit.sh:82-106`, `scripts/claude_config_audit.py:37-53`, `:141-160`, `:209-223`

---

## Claim 20: Follow-up item 4 — per the CLI help `--safe-mode` turns off what a person installed, and also the user-settings hooks

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:211`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the help text; does not establish by run that skills-folder or `--plugin-dir` mods are dropped under `--safe-mode`.

`claude --help` (exit 0, 2026-12-15 ~01:50Z): "--safe-mode  Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, MCP servers, custom commands and agents, ...) disabled ... Admin-managed (policy) settings and the hooks of managed plugins still apply."

**Evidence:** `claude --help` output (session transcript)

---

## Claim 21: Follow-up item 5 and "Not probed" — chain order applies within one classic event; `classic.PreToolUse` fires beneath every `tool.call`; `--managed-settings` named at `:21038` but absent from `claude --help`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:212`, `:215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the quotes and the help grep; does not establish by probe that a managed PreToolUse hook is skipped (the doc says so).

See claim 13 for `D:1895-1896`, `D:12719`, `D:21038`. `claude --help | rg managed-settings` returned no line. The doc labels the managed-hook skip "from the declarations and was not probed".

**Evidence:** `D:1895-1896`, `D:12719`, `D:21038`

---

## Claim 22a: "Failure-pattern grep: no matches found" (terms `mod`, `plugin`, `bypass`, `precedence`, `deny rule`)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:229-230`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a case-insensitive grep of `docs/failure-patterns.md` on main and at the dispatch base 09a07d67 for the five named terms; does not establish that any hit is a relevant precedent (see 22b).

`rg -c -i` on `docs/failure-patterns.md` (cwd worktree, exit 0, 2026-12-15 ~01:53Z): `bypass` 2 lines, `mod` 9 lines, `plugin`/`precedence`/`deny rule` 0. The `bypass` hits are `docs/failure-patterns.md:79` `| 1 | \`reflection-escape\` | a denylist was bypassed by reaching the blocked object indirectly |` and `:299` `FP-157 ... symptom:pinned-value-bypasses-the-fail-closed-cost-guard cause:guard-misses-subject`. The same 2 `bypass` hits exist at 09a07d67. The grep did match; a reader taking "no matches found" literally would skip `reflection-escape`. Precise version: "matches for `bypass` (`reflection-escape`, FP-157) and substring hits for `mod`; none describes a skipped hook layer".

**Evidence:** `docs/failure-patterns.md:79`, `:299`

## Claim 22b: "Here a hook layer is skipped outright, which none of the entries describes"; nearest category `guard-misses-subject`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:230`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the category table and the `bypass`/`mod` hits; does not establish that `reflection-escape` (a denylist reached indirectly) is less near than `guard-misses-subject` — that is a judgment.

`docs/failure-patterns.md:79` describes reaching a blocked object indirectly, not a higher-precedence layer answering first; the 9 `mod` hits are substrings (`modes`, `mode`, `sys-modules`), e.g. `:198` "sys-in-allowlist-reopens-rce-via-sys-modules-reflection". No entry describes a hook layer skipped.

**Evidence:** `docs/failure-patterns.md:72-82`, `:198`, `:299`

---

## Claim 23a: Host paste — bash syntax; inner `IN` block byte-identical to `bin/node-probe.sh`; `exec < /dev/null` stdin fix; liveness marker and envelope lines

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:241-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the outer block's parse, the inner probe's text identity, parse and run (control case, logged out, temp HOME) with stdin inherited from an outer `bash -s` heredoc; does not establish the docker half (claim 23b).

Commands (cwd worktree root, 2026-12-15 ~01:52Z, all exit 0): `awk 'NR>=252&&NR<=284' R > S/final/r1/in-block.txt && cmp S/final/r1/in-block.txt S/bin/node-probe.sh` printed `IDENTICAL`; `bash -n` on lines 246-292 (`S/final/r1/paste.txt`) and on `S/bin/node-probe.sh` both passed. Rerun: `TMPDIR=S/final/r1/tmp timeout 450 bash -s <<'EOF' … bash S/bin/node-probe.sh (no stdin redirect) … echo "== after" EOF`, exit 0, started 2026-12-15T01:52:55Z. Output printed `session started: yes (settings SessionStart hook ran)`, `claude -p rc=1 (124 = timeout); envelope: "is_error":true "result":"Not logged in · Please run /login"`, four `LOADED` lines, and `== after` — so the trailing outer line ran with the probe's stdin left unredirected. The inner script carries `exec < /dev/null` at `R:253`, and the outer paste also passes `< /dev/null` to each `runuser` (`R:286`, `R:289`). `runuser` exists in the image (`/usr/sbin/runuser`).

**Evidence:** `S/final/r1/node-probe-rerun.out`, `S/final/r1/rerun.ts`, `S/final/r1/in-block.txt`, `S/final/r1/paste.txt`, `docs/working/research-2026-12-15-mod-gap-probe.md:246-292`

## Claim 23b: Host paste docker half — finds the one cc-isolated container by label `cc-project`, runs its image ID with no network, root writes the managed file, the expected-result prose

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:241-249`, `:286-290`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the label name (`devcontainer-config/install.sh:1388` "cc-isolated's containers carry the label cc-project=<id>") and that `{{.Image}}` names the image ID; does not establish a run of the paste, or the managed-phase outcome it is meant to answer.

Execution required; blocker: the sandbox has no Docker and the brief rules out `sudo`/writes under `/etc`. The expected-result prose (`R:243`) describes outputs the inner probe does print (claim 23a) and correctly makes a phase count only with the liveness line and the "Not logged in" envelope.

**Evidence:** `devcontainer-config/install.sh:1388`, `docs/working/research-2026-12-15-mod-gap-probe.md:243-249`

---

## Claim 24: Dry-run claims — `version: 2.1.347`, five enabled built-ins with no sec-default, `rc=1` with "Not logged in", `session started: yes`, four LOADED, and the next outer line still ran

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:295`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `S/node-probe-dryrun3.out` and my rerun; does not establish the managed phase.

`S/node-probe-dryrun3.out` holds exactly those lines and ends `== after`; my rerun (claim 23a) reproduced them line for line.

**Evidence:** `S/node-probe-dryrun3.out`, `S/final/r1/node-probe-rerun.out`

---

## Claim 25: Rubric Status cells (A1-A9, C1-C8 Fixed at d3d0c87b / b6c2db39) and the A8, A10, A11 author notes

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:29-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row's fix as present in the doc at 293e1702 and the existence of the cited commits; does not establish which of the two commits introduced each fix line by line, nor the rubric's header fields.

Both commits exist on the branch (`git log main..HEAD`: `b6c2db39`, `d3d0c87b`). Fix present for each row: A1 item 3 (`R:210`); A2 `exec < /dev/null` (`R:253`) and `< /dev/null` (`R:286`); A3 symlink swap and family (`R:88`, `R:198`); A4 four load paths (`R:264-268`); A5 easel note (`R:57`), two runs (`R:106`), `--settings` (`R:144`); A6 source named (`R:90`); A7 item 5 rewritten (`R:212`); A8 install family and root-owned pinned install (`R:204-208`); A9 summary "inferred" and `:21041-21042` (`R:15`, `R:144`); C3 subshell and `{{.Image}}` (`R:246-248`); C4 `grep -E 'builtin|Status'` (`R:278`); C5 liveness and `timeout 30 claude --version` (`R:277`, `R:281`); C6 out-of-engine restore and SessionStart ordering (`R:209-210`); C7 (`R:17`, `R:198`, `R:202`); C8 (`R:211`). A10 note: the doc quotes the sentence and says it is not on disk (`R:90`), and "the dev-mods auto-enable in auto or bypass mode" is in Not probed (`R:217`). A11 note: `git show 27d7c4e4:R` line 49 still carries the plan-tier field and line 52 the synced plugin's name (values not repeated here).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:29-53`, `docs/working/research-2026-12-15-mod-gap-probe.md` (lines above), `git show 27d7c4e4:docs/working/research-2026-12-15-mod-gap-probe.md:49-52`

---

## Claims Requiring Attention

### Incorrect
- **Claim 22a** (`docs/working/research-2026-12-15-mod-gap-probe.md:229`): "no matches found" is false as a grep result — `bypass` hits `reflection-escape` (`docs/failure-patterns.md:79`) and FP-157, and `mod` hits 9 lines as a substring. Restate as "matches, none relevant" and name them.

### Stale
- None.

### Mostly Accurate
- **Claim 15** (`docs/working/research-2026-12-15-mod-gap-probe.md:148`): the 2c verdict names the guard and every `wiring.json` hook as outranked without the qualifier that only `--settings` sources were probed; the rest is inferred from the declarations, which `:144` already says.

### Unverifiable
- **Claim 9** (`:90`): the dev-mods sentence is not on disk; needs the authoring session's transcript (rubric A10 acknowledges this).
- **Claim 23b** (`:241-290`): the docker half of the host paste needs a host with Docker; that is the paste's purpose.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the OUTPUT PATH named at the end of this prompt, in code-fact-check format, with `Commit: 293e1702` as its first line, and your full report repeated in your final message.
- Answered: all seven focus areas in the brief (summary verdicts, 2c evidence and four declaration quotes, 2b tables/plant/symlinks, follow-up premises and families, host paste incl. a fresh dry-run, the failure-pattern grep line, the cost figure) plus the rubric's Status cells and author notes.
- Out of scope: the pass-1/pass-2 review reports (records); the rubric's own header fields — note only that its first line `Commit: d3d0c87b` and its Skipped-critics signal ("1 file") predate the b6c2db39 Status cells and the six-file diff; `claude auth status` identity fields (not run).
- Escalate: none blocking. Claim 22a is a one-line wording fix; claim 15 is a missing qualifier already stated two paragraphs earlier.
