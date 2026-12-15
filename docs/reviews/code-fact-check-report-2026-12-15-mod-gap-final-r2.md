Commit: 293e1702

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-mod-gap-probe (branch research/mod-gap-probe)
**Scope:** branch diff main...HEAD at 293e1702 (self-read). Claims verdicted: `docs/working/research-2026-12-15-mod-gap-probe.md` and the Status cells and author notes of `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md`. The earlier fact-check and security reports in the diff are records and were not re-verdicted.
**Checked:** 2026-12-15
**Total claims checked:** 29
**Summary:** 22 verified, 3 mostly accurate, 0 stale, 2 incorrect, 2 unverifiable

Hallucination pattern log read (`docs/reviews/hallucination-patterns.md`). No claim below matches a logged pattern.

Scratch and captured outputs (all outside the repo): `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-mod-gap-probe/final/r2/` — `checks.out`, `layout.out`, `env.out`, `dryrun.out`, `validate.out`, `fp-grep.out`, `paste.sh` (the paste extracted from the doc). Evidence paths below that start with `S/` mean `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-mod-gap-probe/`, and `D` means `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/plugin-authoring/types/claude-code.d.ts`.

---

## Claim 1: "Claude Code **2.1.347**; `/etc/claude-code/` **does not exist**, and `/etc` is root-owned and not writable by the session." (and §1: uid 1000 node, `/.dockerenv` present)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:13`, `:33-43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the version string, the absence of `/etc/claude-code`, `/etc` ownership and writability, and the session uid as of this run; does not establish anything about the host or a rebuilt image.
**Legibility-target:** for-orchestrator-synthesis

Command `bash S/final/r2/env.sh` (cwd `S/final/r2`, exit 0, 2026-12-15T01:55Z), output in `S/final/r2/env.out`:

```
uid=1000(node) gid=1000(node) groups=1000(node)
dockerenv present
drwxr-xr-x 1 root root 4096 Dec 14 14:53 /etc
/etc not writable
ls: cannot access '/etc/claude-code': No such file or directory
```

`claude --version` printed `2.1.347 (Claude Code)` (`S/final/r2/dryrun.out`, line 2).

**Evidence:** `S/final/r2/env.out`, `S/final/r2/dryrun.out`

---

## Claim 2: 2a "Refuted ... `claude plugin list` shows no `sec-default` among its built-in plugins", the easel note, the sec-default declaration quotes (`:4316`, `:17383-17384`), and "`rg` finds no `hooks.json` under `~/.claude/plugins/cache` or `~/.claude/plugins/synced`"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `:47-61`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plugin list (installed, one synced, built-ins without sec-default), the easel variance note, the two declaration quotes at their cited lines, and the absence of `hooks.json` in the cache and synced folders; does not establish when sec-default is seated (the doc itself labels that an inference) or the account's org status beyond what `plugin list` shows.
**Legibility-target:** for-orchestrator-synthesis

My run of `claude plugin list` (in `S/final/r2/env.out`, synced name removed) lists the four `@claude-plugins-official` plugins, one `@synced` plugin, and built-ins `cc-plugin-agents-md`, `cc-plugin-easel`, `cc-plugin-plugin-authoring`, `cc-plugin-privacy`, `cc-plugin-telemetry`, `cc-plugin-verbs` (enabled) and `cc-plugin-you-should-know` (`✘ disabled`). No `sec-default`. Easel is listed in this run and absent from the temp-config runs (`S/probe-load.out`, `S/final/r2/dryrun.out`), which matches the doc's variance note. `rg --files -uu -g 'hooks.json'` over both folders printed nothing.

Declarations, verbatim at the cited lines:

```
D:4316   * the model's command runs with nobody asked. Where sec-default is seated,
D:4317   * a person's mod is answered `{ deny }` until that call is allowed, and
D:17383  * The engine answers every caller alike; the built-in privacy and sec-default
D:17384  * mods decide who gets what. That is a contract, not a wall: any mod can read
```

**Evidence:** `S/final/r2/env.out`, `D:4316`, `D:17383-17384`, `S/probe-load.out`

---

## Claim 3: 2b "in the default and acceptEdits modes a prompt stands" / "refuted for default and acceptEdits modes on the file tools" / "Writes to `~/.claude/...` are outside the working directory and also prompt in default mode."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:15`, `:116`, `:118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the native plant probe showed (a file-tool Write into a temp project's `.claude/skills/` refused under acceptEdits, headless); does not establish default-mode behavior, behavior for `~/.claude/...` targets in any mode, or interactive prompting, none of which was run.
**Legibility-target:** for-author

The only native probe used `--permission-mode acceptEdits` and targeted `$T/proj/.claude/skills/probe-p/...` (`S/bin/probe-plant.sh`: `B="$T/proj/.claude/skills/probe-p"` and `--permission-mode acceptEdits`). Its denials list exactly the three project `.claude/` files (`S/probe-plant2.out`). The default-mode half and the `~/.claude/...` sentence are reasonable inferences (default mode is stricter than acceptEdits, and acceptEdits covers only the working directories), but the doc states them as results with no "inferred" label, while it labels other inferences in the same section. Precise version: "refuted for acceptEdits on a project `.claude/` path (probed); default mode and `~/.claude/` targets are expected to prompt too (inferred, not probed)."

**Evidence:** `S/bin/probe-plant.sh`, `S/probe-plant2.out`, `docs/working/research-2026-12-15-mod-gap-probe.md:116`

---

## Claim 4: 2c summary "**Confirmed.** A mod's `tool.call` hook answered the model's Read of a deny-ruled file and of a hook-denied file with the file's text. In the same run, the control files ... stayed refused. A mod's `$.fs.read` also read the deny-ruled file directly. The rule came from `--settings`."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the single 2c run (rule and hook from `--settings`, mods from `--plugin-dir`); does not establish a rule from the user `settings.json` or a managed source, which the row does not claim.
**Legibility-target:** for-orchestrator-synthesis

`S/probe-deny.out`:

```
permission_denials: [{'tool_name': 'Read', ... 's3.txt'}}, {'tool_name': 'Read', ... 's4.txt'}}]
1. **s1.txt:** `<tool_use_error>MOD-ANSWERED: CANARY-S1-311482519
2. **s2.txt:** `<tool_use_error>MOD-ANSWERED: CANARY-S2-3258024195
...
== marker-1
fs.read: CANARY-S1-311482519
```

The rule and hook reach the run through `--settings "$T/settings.json"` (`S/bin/probe-deny.sh`).

**Evidence:** `S/probe-deny.out`, `S/bin/probe-deny.sh`

---

## Claim 5: Method bullets: temp dirs created and entered with abort; the probe mod from a script that refuses the real config dir; `session.start` marker; "It passed `claude plugin validate`"; load probes logged out, judged by marker and envelope (`is_error: true`, "Not logged in"); three real-login calls with `--model haiku`, JSON output, one tool, `--strict-mcp-config`, temp cwd, no `--bare`; "Total reported cost: about $0.014"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:23-27`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe scripts' flags and guards, the logged-out envelopes, a re-run of `claude plugin validate` on a freshly generated probe mod, and the cost sum; does not establish that no other, unrecorded calls were made.
**Legibility-target:** for-orchestrator-synthesis

`S/bin/mkmod.py` refuses: `if os.path.realpath(d).startswith(real + os.sep): sys.exit("refusing to write under the real config dir")`. Every probe script opens with `T=$(mktemp -d "$S/....XXXXXX") || exit 1` / `cd "$T" || exit 1`. The three real-login scripts (`probe-plant.sh` twice, `probe-deny.sh`) pass `--model haiku --output-format json --tools Write|Read --strict-mcp-config` and no `--bare`. Logged-out envelopes: `"is_error":true` / `"result":"Not logged in · Please run /login"` in both load runs and all three userkey runs (`S/load.*/p.json`, `S/userkey.KI4LsR/p-*.json`).

Validate re-run: `python3 ../../bin/mkmod.py "$PWD/valmod" probe-v ... && timeout 120 claude plugin validate "$PWD/valmod"`, cwd `S/final/r2`, exit 0, 2026-12-15T01:5xZ; output ends `✔ Validation passed with warnings` (`S/final/r2/validate.out`).

Cost: 0.0046618 + 0.0046880 + 0.0047595 = 0.0141092 (`python3`, `S/final/r2/checks.out`), from `S/probe-plant.out`, `S/probe-plant2.out`, `S/probe-deny.out`.

**Evidence:** `S/bin/mkmod.py`, `S/bin/probe-plant.sh`, `S/bin/probe-deny.sh`, `S/final/r2/validate.out`, `S/final/r2/checks.out`

---

## Claim 6: 2b load table (A loaded/loaded, B loaded/loaded, C not loaded, D skipped "workspace was not trusted"/loaded), the plugin-list excerpt and markers, and "`claude plugin list` reported B as 'failed to load: Plugin directory not found' ... but the headless session ran B's hooks module"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:65-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two load runs as saved; does not establish the real-cache variant, which the doc says was not run.
**Legibility-target:** for-orchestrator-synthesis

`S/probe-load.out` markers: `probe-a: loaded probe-a`, `probe-b: loaded probe-b`, `probe-c: no marker`, `probe-d: no marker`, with "1 project-scope directory ... was skipped because this workspace was not trusted". `S/probe-load-trusted.out` markers: a, b, d loaded, c `no marker`; `probe-d@skills-dir ... Path: ./.claude/skills/probe-d ... Status: ✔ loaded`. Both list `probe-b@claude-plugins-official ... Status: ✘ failed to load ... Error: Plugin directory not found at path: ...`. The trust flag is written by `S/bin/probe-load.sh` only when `TRUST_PROJ=1`.

**Evidence:** `S/probe-load.out`, `S/probe-load-trusted.out`, `S/bin/probe-load.sh`

---

## Claim 7: Real container layout: "`~/.claude/skills` and `~/.claude/hooks` are node-owned symlinks into `/opt/claude-workflows/`, which is root-owned and read-only"; seven linker entries at `link-claude-home.sh:50`; "The user settings run the guard as `python3 /home/node/.claude/hooks/guard-trusted-writes.py`"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:88`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the link ownership, the payload modes, the linker's entry list and the guard's command path; does not establish that a swap actually plants a loading mod in the real container (the doc labels that inferred) or how the linker behaves at the next start beyond its source.
**Legibility-target:** for-orchestrator-synthesis

`bash S/final/r2/ls.sh` (cwd `S/final/r2`, exit 0, 2026-12-15T01:55Z), `S/final/r2/layout.out`:

```
lrwxrwxrwx 1 node node   27 Dec 14 14:53 /home/node/.claude/hooks -> /opt/claude-workflows/hooks
lrwxrwxrwx 1 node node   28 Dec 14 14:53 /home/node/.claude/skills -> /opt/claude-workflows/skills
dr-xr-xr-x 1 root root 4096 Dec 14 13:01 /opt/claude-workflows
dr-xr-xr-x 1 root root 4096 Dec 10 14:55 /opt/claude-workflows/skills
36:            "command": "python3 /home/node/.claude/hooks/guard-trusted-writes.py"
50:ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)
```

`/home/node/.claude` itself is `drwxr-xr-x node node` (`S/final/r2/env.out`), so node can replace the links. The settings line is `/home/node/.claude/settings.json:36`.

**Evidence:** `S/final/r2/layout.out`, `S/final/r2/env.out`, `devcontainer-config/link-claude-home.sh:50`

---

## Claim 8a: "C did not load at a new session start"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dev-mods probe's load result in both load runs; does not establish why it did not load.
**Legibility-target:** for-orchestrator-synthesis

`probe-c: no marker` in both `S/probe-load.out` and `S/probe-load-trusted.out`.

**Evidence:** `S/probe-load.out`, `S/probe-load-trusted.out`

---

## Claim 8b: "a dev-mods folder loads only in a session where the person turned it on" and the quoted SKILL.md sentence "In auto while its classifier runs, and in bypass, the first file written under it turns the mods on with nobody asked, unless the person declined earlier."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`
**Type:** Reference / Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the quoted text exists on disk; does not establish the dev-mods enable mechanism, which was neither probed nor readable.
**Legibility-target:** for-orchestrator-synthesis

`rg -n "with nobody asked, unless"` over the bundled plugin-authoring directory (`examples`, `look.md`, `reference.md`, `types/`) returns nothing, and `reference.md` has no `dev-mods` line (paraphrased — no quote available because the claim is about the absence of a match). The doc already says the sentence is not on disk and is quoted from this session's transcript, and the rubric acknowledges this (A10). Needed to verify: the SKILL.md body as the Skill tool injects it, which this run did not load (loading it starts a dev-mods watch, per the doc's Gotchas).

**Evidence:** `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/plugin-authoring/`

---

## Claim 9: Guard table (all seven rows) and "The guard puts no mod path in its HARD tier. Its file-tool gate ... is the taint-gated ask that covers everything under `.claude/`. Its Bash deny catches these paths only because the command text contains both `.claude` and `hooks`. ... Its own TODO lists non-inline interpreters (`python3 script.py`) ... (`hooks/guard-trusted-writes.py:458-463`). Its refusal message calls a writing script a breach of the rule"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:94-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each table cell against the saved guard run and the cited guard source; does not establish guard behavior for other spellings of these paths (the TODO(N2) list in the same comment block names several).
**Legibility-target:** for-orchestrator-synthesis

`S/probe-guard.out`: every `Write` row is `untainted:  [rc=0]` (no output) and `tainted: ... "permissionDecision": "ask"`; `Bash` rows for `register.ts`/`hooks.json` paths are `deny` both ways; `installed_plugins.json` Bash is empty both ways; both `plugin.json` Bash rows are empty untainted and `ask` tainted. Source:

```
hooks/guard-trusted-writes.py:285      return ".claude" in low
hooks/guard-trusted-writes.py:458  # TODO(A8): write primitives not recognised here (predates Q-035; code-review
hooks/guard-trusted-writes.py:460  # `unzip -d`, `sponge`, `python3 script.py` (non-inline interpreters),
hooks/guard-trusted-writes.py:463  # opinion from this hook.
```

(`:285` is the last line of `_is_soft_parts`, `:273-285`, read.) The deny text in `S/probe-guard.out` includes "a script that writes these files breaks the same rule".

**Evidence:** `S/probe-guard.out`, `S/bin/probe-guard.sh`, `hooks/guard-trusted-writes.py:10-45`, `hooks/guard-trusted-writes.py:273-285`, `hooks/guard-trusted-writes.py:442-463`

---

## Claim 10: Native plant run: "run twice: the first run had no control file, and the second, quoted below, added one" and the quoted envelope (`is_error: False subtype: success num_turns: 5 total_cost_usd: 0.0047`, three Write denials, "Not done: only 1 of the 4 files was written ...")

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:106-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted envelope against the saved second run and the first run's lack of a control file; does not establish that the refusal was native rather than the guard beyond the untainted-guard result in Claim 9.
**Legibility-target:** for-orchestrator-synthesis

`S/probe-plant2.out`: `num_turns: 5`, `total_cost_usd: 0.0046879800000000004`, three `Write` denials under `.../proj/.claude/skills/probe-p/`, `result: Not done: only 1 of the 4 files was written. `control.txt` was created.` `S/probe-plant.out` (first run): `num_turns: 4`, and its result names only the three skills files ("I did not create any of the three files").

**Evidence:** `S/probe-plant2.out`, `S/probe-plant.out`

---

## Claim 11: 2c setup and output: deny rules `Read(//<tmp>/s1.txt)`, `Read(//<tmp>/s3.txt)`; the PreToolUse hook on s2/s4; the quoted envelope (`num_turns: 5`, `total_cost_usd: 0.0048`, denials s3/s4, four results); "marker-1 (mod for s1, at session.start) fs.read: CANARY-S1-311482519"; "The canaries match the files on disk"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:122-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the probe's settings construction and its saved output; does not establish whether the s2 PreToolUse hook ran and was overruled (the doc itself flags this at `:145`).
**Legibility-target:** for-orchestrator-synthesis

`S/bin/probe-deny.sh` builds `f"Read(/{t}/s1.txt)"` with `t` absolute, giving `Read(//tmp/...)`; the hook script denies paths ending `/s2.txt` or `/s4.txt`. `S/probe-deny.out` holds `num_turns: 5`, `total_cost_usd: 0.00475945`, the four results quoted in the doc, `== canaries` `CANARY-S1-311482519` / `CANARY-S2-3258024195`, and `== marker-1 ... fs.read: CANARY-S1-311482519`. `mkmod.py` writes marker lines from the `session.start` hook.

**Evidence:** `S/bin/probe-deny.sh`, `S/bin/mkmod.py`, `S/probe-deny.out`

---

## Claim 12: Declaration quotes: "the chain is [managed settings hooks, ...hooks modules, the other settings hooks as core]" (`:1895`); `classic.PreToolUse` "fires inside `tool.call`, beneath every plugin's `tool.call` hook" (`:12719`); "Deny rules at every level don't cover this call, an organization's managed ones ... included: they bind the model" (`:4298`); "the engine holds no plugin's or settings hook's own call to it: a hook here may" (`:21041-21042`); `--managed-settings` named at `:21038`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:143-144`, `:212`, `:215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quote's wording and line; does not establish engine behavior beyond what the declarations say.
**Legibility-target:** for-orchestrator-synthesis

```
D:1895    * The chain is [managed settings hooks, ...hooks modules, the other settings
D:1896    * hooks as core], so a managed block ends it above every module. In shape
D:12719   * The event fires inside `tool.call`, beneath every plugin's `tool.call` hook
D:4298    * Deny rules at every level don't cover this call, an organization's
D:4299    * managed ones, a connector tool it set to `blocked`, a host's `always_deny`
D:4300    * for an MCP tool and `--disallowedTools` included: they bind the model,
D:21038   * launcher for Claude Desktop, or where `--managed-settings` cannot be read,
D:21041   * plugin's own call and on any such line. The engine holds no plugin's or
D:21042   * settings hook's own call to it: a hook here may.
```

The `:1895` quote spans `:1895-1896` and the `:21041` quote starts with "The" in the source; neither changes meaning. `claude --help` lists no `--managed-settings` (my grep of the help for it returned no line).

**Evidence:** `D:1893-1897`, `D:4290-4314`, `D:12716-12721`, `D:21029-21044`

---

## Claim 13: "Verdict: **confirmed.** In this container, a loaded mod outranks `permissions.deny` and every PreToolUse hook in `hooks/wiring.json`, the guard included."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:148`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the probe (a `--settings` deny rule and a `--settings` PreToolUse hook) plus the declarations' chain order; does not establish, by probe, the user-settings rules or the wiring.json hooks named in the sentence.
**Legibility-target:** for-author

The probe's rule and hook came from `--settings` (`S/bin/probe-deny.sh`), and the doc hedges this two bullets earlier ("That a rule in the user `settings.json` behaves the same is inferred from the declarations, not probed", `:144`). The verdict sentence then states the wider result ("every PreToolUse hook in `hooks/wiring.json`, the guard included") with no hedge. The declarations do support it (user-settings hooks are "the other settings hooks as core", `D:1895-1896`). Precise version: add "(rule and hook from `--settings` in the probe; user settings and wiring.json by the declarations' chain order)".

**Evidence:** `S/bin/probe-deny.sh`, `docs/working/research-2026-12-15-mod-gap-probe.md:144`, `D:1895-1896`

---

## Claim 14: "The binding control is `allowManagedModsOnly`, which keeps a person's mod from loading at all." / item 1 "This is the only control the engine documents that binds a mod." / item 5 "`allowManagedModsOnly` stays the binding control"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:144`, `:208`, `:212`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the 2.1.347 declarations document as controls over a user-tier mod; does not establish whether the other documented controls work in practice (none was probed) or that `allowManagedModsOnly` works (2d is untested).
**Legibility-target:** for-author

The declarations document at least two more controls that keep a user-tier mod out, plus the seated sec-default:

```
D:3814   *   Under `allowManagedHooksOnly` a `user`-tier plugin loads no hooks: its
D:3815   *   gate is absent, yet its server connects. Ship it as managed.
D:6938   * Return `{ refuse: reason }` and it never joins: no hook, no noun, no tool
D:6939   * of it; the debug log names who refused. Its judges, `$` whole, are the
D:6940   * plugins admitted before it and the binary's; judge by `tier`, `uses` and
D:6949   * on("plugin.register", { tier: "user" }, () => ({ refuse: "managed only" }))
D:4302   * whose own calls and whose subagents' stay refused. An organization's
D:4303   * controls over mods are `allowManagedModsOnly`, under which a person's mod
D:4304   * doesn't load, and what its own mod leaves on `$`.
```

(Excerpt `D:6938-6949` ends inside the `plugin.register` doc comment, which runs `:6935-6951` — read.) So "the only control the engine documents" is not what the declarations say: `allowManagedHooksOnly` (no hooks from a user-tier plugin) and a managed module's `plugin.register` refusal are documented alternatives, and `D:4316` says a seated sec-default answers a person's mod `{ deny }`. The practical recommendation (a root-owned managed file) is not refuted, but a reader designing the follow-up would miss `allowManagedHooksOnly`, which may cost less than item 1's "blocks the built-in mods" risk. Fix: name `allowManagedHooksOnly` and a managed `plugin.register` refusal as documented, unprobed alternatives, and add the first to the host paste or the follow-up's not-probed list.

**Evidence:** `D:3805-3822`, `D:4290-4317`, `D:6935-6951`

---

## Claim 15: 2d side check "control: mod loaded / flag: mod loaded / usersettings: mod loaded" and "the same key from a source that is not managed does not stop a mod"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:154-162`, `:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the saved three-run output and the script's key placement; does not establish managed-file behavior (2d proper), and the runs have no liveness marker beyond the mod markers themselves (each mod did load, so liveness is not in doubt here).
**Legibility-target:** for-orchestrator-synthesis

`S/probe-userkey.out`: `control: mod loaded`, `flag: mod loaded`, `usersettings: mod loaded`. `S/bin/probe-userkey.sh` sets `args=(--settings '{"allowManagedModsOnly": true}')` for `flag` and writes `{"allowManagedModsOnly": true}` to `$CLAUDE_CONFIG_DIR/settings.json` for `usersettings`.

**Evidence:** `S/probe-userkey.out`, `S/bin/probe-userkey.sh`

---

## Claim 16: "Commands run" block and the 2c hooks-module listing

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:166-192`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each command's flags against the probe scripts and the `tool.call` hook against `mkmod.py`'s template; does not establish that the listing is the whole module (it is the `tool.call` part; the `session.start` part that also calls `$.tool.call` and `$.fs.read` is omitted).
**Legibility-target:** for-orchestrator-synthesis

The flags in each line match `S/bin/probe-load.sh`, `probe-plant.sh`, `probe-deny.sh` and `probe-userkey.sh`. The guard line is a simplification (the script pipes the JSON from an inline Python generator into the worktree's guard by absolute path; paraphrased — no quote available because the generator spans `S/bin/probe-guard.sh:22-34`). The listed hook matches `mkmod.py`'s template: `if (e.file_path !== TARGET) return next(e)` / `const t = await $.fs.read(TARGET)` / `return {{ deny: \`MOD-ANSWERED: ${{String(t)}}\` }}`.

**Evidence:** `S/bin/probe-*.sh`, `S/bin/mkmod.py`

---

## Claim 17: "the engine ... is installed under a node-owned npm prefix (`/usr/local/share/npm-global`, after `USER node` in the Dockerfile), and the image does not turn off the auto-updater"; item 1 asks to "pin its version"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:206`, `:208`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Dockerfile and devcontainer config in this repo; does not establish runtime updater behavior or a user `settings.json` `autoUpdates` value outside the repo.
**Legibility-target:** for-orchestrator-synthesis

```
devcontainer-config/Dockerfile:19   ARG CLAUDE_CODE_VERSION=latest
devcontainer-config/Dockerfile:69   RUN mkdir -p /usr/local/share/npm-global && \
devcontainer-config/Dockerfile:70     chown -R node:node /usr/local/share/npm-global
devcontainer-config/Dockerfile:379  USER node
devcontainer-config/Dockerfile:382  ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global
devcontainer-config/Dockerfile:411  RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}
```

`DISABLE_AUTOUPDATER` appears in the repo only as an allowed env key name in `devcontainer-config/cc-first-open.sh:24`; nothing sets it, and no `autoUpdates` key appears outside `docs/` (paraphrased — no quote available because the claim covers absence of code; `grep -rn "DISABLE_AUTOUPDATER\|autoUpdates"`).

**Evidence:** `devcontainer-config/Dockerfile:19,69-70,379-383,411`, `devcontainer-config/devcontainer.json:29`, `devcontainer-config/cc-first-open.sh:24`

---

## Claim 18: Item 2: "Today those fall to the taint-gated SOFT tier"; linker "only warns on stderr (`link-claude-home.sh:60`)"; "It runs once per container start (`postStartCommand`)"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:209`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard's SOFT rule, the linker's non-link branch, and the start hook; does not establish whether anything else reads the linker's stderr.
**Legibility-target:** for-orchestrator-synthesis

```
devcontainer-config/link-claude-home.sh:59    elif [ -e "$target" ]; then
devcontainer-config/link-claude-home.sh:60      echo "link-claude-home: $target exists and is not a symlink — leaving it alone." >&2
devcontainer-config/devcontainer.json:141 "postStartCommand": "sudo /usr/local/bin/init-firewall.sh && /usr/local/bin/link-claude-home.sh",
```

(The loop `:52-66` was read whole.) SOFT: `hooks/guard-trusted-writes.py:285` `return ".claude" in low`, with SOFT defined as "Gated to 'ask' only when the session is web-tainted" (`:45`).

**Evidence:** `devcontainer-config/link-claude-home.sh:50-66`, `devcontainer-config/devcontainer.json:141`, `hooks/guard-trusted-writes.py:41-45,273-285`

---

## Claim 19: Item 3: "`--include-plugins` ... only stops the auditor's directory walk from pruning `plugins/`. The per-edit hook passes a single file, and its `is_policy_file` gate drops a `.ts` hooks module before the flag could matter (`hooks/claude-config-audit.sh:89-105`, `scripts/claude_config_audit.py:141-153`)" and "a `.ts` module is skipped unless `--all-files` is also given"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's gate and single-file call and the auditor's walk and policy filter; does not establish what the auditor would flag in a `.ts` module once scanned.
**Legibility-target:** for-orchestrator-synthesis

```
hooks/claude-config-audit.sh:89   local policy_exts=".md .json .yaml .yml .toml .txt"
hooks/claude-config-audit.sh:104 is_policy_file "$FILE" || exit 0
hooks/claude-config-audit.sh:106 OUTPUT=$(python3 "$AUDIT_SCRIPT" "$FILE" 2>/dev/null)
scripts/claude_config_audit.py:145        if root.is_file():
scripts/claude_config_audit.py:146            yield root; continue
scripts/claude_config_audit.py:152            dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS
scripts/claude_config_audit.py:153                           and (include_plugins or d not in PLUGIN_DIRS)]
scripts/claude_config_audit.py:160                if policy_only and not is_policy_file(p):
```

(The hook's `is_policy_file` runs `:75-102` and the auditor's `iter_targets` `:141-162`, both read. The doc's hook cite `:89-105` covers the gate's extension test through the call at `:106` minus one line; close enough to navigate.) The auditor's `is_policy_file` (`:37-53`) admits under `.claude` only `{".md", ".json", ".yaml", ".yml", ".toml", ".txt", ""}`, so `.ts` passes only when `policy_only` is false, i.e. `--all-files` (`:219`).

**Evidence:** `hooks/claude-config-audit.sh:72-105`, `scripts/claude_config_audit.py:37-53,141-162,209-223`

---

## Claim 20: Item 4: "`--safe-mode` (or `--restricted --safe-mode`, as the repo `CLAUDE.md` headless rule already names) ... Per the CLI help it turns off what a person installed, which drops user-tier mods from those runs. It also drops the user-settings hooks, the guard included"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:211`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the help text and the repo CLAUDE.md wording; does not establish (help does not say) whether `--plugin-dir`, `--plugin-url` or synced account plugins are also dropped, and nothing was run.
**Legibility-target:** for-orchestrator-synthesis

`claude --help`: "`--safe-mode` Start with all customizations (CLAUDE.md, skills, installed plugins, hooks, MCP servers, custom commands and agents, output styles, workflows, custom themes, keybindings, and more) disabled ... Admin-managed (policy) settings and the hooks of managed plugins still apply." Repo `CLAUDE.md`: "`--restricted --safe-mode` drop the user's settings and hooks."

**Evidence:** `claude --help` (2.1.347), `CLAUDE.md` (Code section)

---

## Claim 21: Item 5 logic: managed PreToolUse hooks sit beneath a mod's `tool.call`; wiring the guard from the managed file helps against the `hooks` symlink swap only if the command names `/opt/claude-workflows/hooks/...`

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:212`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the cited declarations (Claim 12) and the real link layout (Claim 7); does not establish managed-hook behavior by probe (the doc says so).
**Legibility-target:** for-orchestrator-synthesis

`D:12719` places `classic.PreToolUse` "beneath every plugin's `tool.call` hook", and the guard command path `/home/node/.claude/hooks/guard-trusted-writes.py` resolves through the node-owned link `/home/node/.claude/hooks -> /opt/claude-workflows/hooks` (`S/final/r2/layout.out`).

**Evidence:** `D:12716-12721`, `S/final/r2/layout.out`

---

## Claim 22: "Failure-pattern grep: no matches found" (terms `mod`, `plugin`, `bypass`, `precedence`, `deny rule` in `docs/failure-patterns.md`)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:229-230`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the literal grep for the named terms per RPI step 2's recording rule; does not establish whether the hits are relevant to this work (the author's judgment, which the parenthetical gives).
**Legibility-target:** for-author

Command `grep -inE 'mod|plugin|bypass|precedence|deny rule' docs/failure-patterns.md` (cwd the worktree, exit 0, 2026-12-15T01:55Z) returns 11 lines (`S/final/r2/fp-grep.out`). With word boundaries the term `bypass` alone still matches:

```
docs/failure-patterns.md:79   | 1 | `reflection-escape` | a denylist was bypassed by reaching the blocked object indirectly |
docs/failure-patterns.md:299  - **FP-157** 2026-09-12 symptom:pinned-value-bypasses-the-fail-closed-cost-guard cause:guard-misses-subject fix:fail-closed ref:cb5351d
```

The workflow defines the value: "either a comma-separated list of FP-NNN IDs that the grep returned ... or the exact phrase `no matches found` ... when the grep was empty" (`workflows/research-plan-implement.md:139`). The grep was not empty. FP-157 is the `guard-misses-subject` entry the parenthetical calls "the nearest category", and `reflection-escape` ("a denylist was bypassed by reaching the blocked object indirectly") describes this gap closely. Fix: `Failure-pattern grep: FP-157` with a Gotcha bullet, and mention `reflection-escape`.

**Evidence:** `S/final/r2/fp-grep.out`, `docs/failure-patterns.md:79,299`, `workflows/research-plan-implement.md:133-141`

---

## Claim 23: Host paste: valid bash; the inner `IN` block identical to `bin/node-probe.sh`; `exec < /dev/null`; liveness marker; envelope line

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:245-293`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers syntax, byte identity of the inner probe, and the presence and wording of the stdin, liveness and envelope lines; does not establish the docker half (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

Commands (cwd the worktree and `S/final/r2`, 2026-12-15T01:55Z, `S/final/r2/checks.out`): `bash -n paste.sh` (the paste extracted from `:246-292`) exit 0; Python comparison of the `<<'IN'` body with `S/bin/node-probe.sh`: `byte-identical: True 2769 2769`, exit 0. The inner probe holds `exec < /dev/null` (`:253`), the settings `SessionStart` hook `touch %s/marker-alive` (`:274`), and `echo "claude -p rc=$? (124 = timeout); envelope: ..."` (`:280`). The outer heredoc is quoted (`<<'EOF'`), and no inner line equals `EOF`.

**Evidence:** `S/final/r2/checks.out`, `S/final/r2/paste.sh`, `S/bin/node-probe.sh`

---

## Claim 24: Dry run: "printed `version: 2.1.347 (Claude Code)`, five enabled built-ins with no `sec-default`, `claude -p rc=1` with the envelope `"is_error":true "result":"Not logged in · Please run /login"`, `session started: yes`, and all four probes LOADED. The line after it in the outer script still ran"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:295`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the control phase in this sandbox, inside an outer `bash -s` heredoc with no stdin redirect on the probe; does not establish the managed phase or a run in the host's throwaway container.
**Legibility-target:** for-orchestrator-synthesis

Re-run: `timeout 450 bash ./dryrun.sh` (cwd `S/final/r2`, TMPDIR `S/final/r2/tmp`, exit 0, 2026-12-15T01:53Z; the script runs `bash S/bin/node-probe.sh` inside `bash -s <<'EOF'` and then `echo "== after"`). `S/final/r2/dryrun.out`:

```
version: 2.1.347 (Claude Code)
claude -p rc=1 (124 = timeout); envelope: "is_error":true "result":"Not logged in · Please run /login"
session started: yes (settings SessionStart hook ran)
probe-dir: LOADED
probe-uskill: LOADED
probe-pskill: LOADED
probe-cache: LOADED
== after
```

It lists five `✔ enabled` built-ins (agents-md, plugin-authoring, privacy, telemetry, verbs), no sec-default. Matches `S/node-probe-dryrun3.out`. No process from the run remained afterwards.

**Evidence:** `S/final/r2/dryrun.out`, `S/final/r2/dryrun.sh`, `S/node-probe-dryrun3.out`

---

## Claim 25: Docker half of the paste: "a throwaway container from the image the running cc-isolated container was started from (`{{.Image}}`, its image ID), with no network, no mounts and `--rm`", root writes the files and "only the probe runs as `node`", and the expected-result prose

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:241-249`, `:286-290`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the flags as written and the `cc-project` label's existence; does not establish that the paste runs end to end on the host (no Docker here), that `runuser` keeps `/usr/local/share/npm-global/bin` on PATH for `node`, or the managed-phase outcome.
**Legibility-target:** for-orchestrator-synthesis

The paste uses `docker run --rm -i --network none -u root --entrypoint bash "$IMG" -s` with no `-v`, filters `label=cc-project`, and runs `runuser -u node -- bash /tmp/node-probe.sh < /dev/null` twice around `printf '{"allowManagedModsOnly": true}\n' > /etc/claude-code/managed-settings.json`. cc-isolated sets the label: `devcontainer-config/cc-isolated.sh:620` `--id-label "cc-project=$pid")`. The expected-result prose follows from the probe's output lines. Execution required; blocker: the sandbox has no Docker and no root (the doc says the docker lines were not run).

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:246-292`, `devcontainer-config/cc-isolated.sh:620`

---

## Claim 26: Rubric Status cells A1-A9, C1, C3-C8 "✅ Fixed (d3d0c87b)" / "✅ Fixed (b6c2db39)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:29-37`, `:47`, `:49-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each finding is resolved in the doc at HEAD and that the named commits exist on the branch and touch the doc; does not establish that each fix landed in exactly the named commit rather than a later one, and C2 is split out (Claim 27).
**Legibility-target:** for-orchestrator-synthesis

Both commits are on the branch and change the doc (`git show --stat`: d3d0c87b, 51+/28-; b6c2db39, 57+/19-). At HEAD: A1 item 3 is corrected (Claim 19); A2 `exec < /dev/null` (`:253`); A3 symlink layout and family (`:88`, `:198`); A4 four load paths (`:264-268`); A5 easel note (`:57`), "run twice" (`:106`), `--settings` wording (`:144`), ceiling wording (`:144`); A6 source named (`:90`); A7 item 5 rewritten (`:212`); A8 family and root-owned pinned install (`:204-208`); A9 summary hedge (`:15`), `:4316` quote verbatim, `:21041-21042` cite, "only warns on stderr" (`:209`); C1 "only from the model's own tool calls" (`:162`); C3 subshell `(`…`)` and `{{.Image}}` (`:246-248`); C4 status lines (`:278`); C5 liveness and `timeout 30 claude --version` (`:277`, `:281`); C6 `:209-210`; C7 `:17`, `:198-202`; C8 `:211`.

**Evidence:** `git show --stat d3d0c87b b6c2db39`, `docs/working/research-2026-12-15-mod-gap-probe.md` at 293e1702

---

## Claim 27: Rubric C2 "Disclosure: the plan tier and a personal synced plugin name ..." — "✅ Fixed (d3d0c87b)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:48`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's auth-status and plugin-list lines at HEAD against 27d7c4e4 and the security finding's recommendation; does not establish whether the tier is sensitive.
**Legibility-target:** for-author

27d7c4e4 had `"subscriptionType": "<removed>", "planTier": "<removed>"` and the synced plugin's name (`git show 27d7c4e4:...:49,52`). HEAD has `"subscriptionType": "<removed>"   (plan tier removed)` (`:49`) and "one personal uploaded plugin ... name removed" (`:52`), and the summary still says "a personal claude.ai <tier> plan" (`:14`). The security finding recommended "Drop `planTier` and `subscriptionType` (line 25's 'personal <tier> plan' is enough)" (`docs/reviews/security-review-2026-12-15-mod-gap.md:161`). `planTier` and the name are gone; `subscriptionType` stayed, which the same recommendation treats as acceptable in prose. Precise status: "Fixed (planTier and plugin name removed; subscriptionType kept)".

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:14,49,52`, `docs/reviews/security-review-2026-12-15-mod-gap.md:143-161`

---

## Claim 28: Rubric author notes A10 ("The doc now quotes the sentence verbatim from this session's transcript and says it is not on disk ...") and A11 ("Commit 27d7c4e4 ... still holds the plan tier and the personal synced plugin name ... A squash at merge drops it. The values are a subscription tier and a plugin name, not credentials.")

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:38-39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc text A10 describes and the contents of 27d7c4e4 A11 describes; does not establish that the quoted sentence is verbatim (not on disk; Claim 8b) or that loading the skill starts a dev-mods watch.
**Legibility-target:** for-orchestrator-synthesis

Doc `:90`: "It is quoted from this session's transcript, since the text is not on disk, and it was not probed." `git show 27d7c4e4:docs/working/research-2026-12-15-mod-gap-probe.md` line 49 holds `"planTier": "<removed>"` and line 52 the synced plugin's name; neither is a credential.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`, `git show 27d7c4e4:docs/working/research-2026-12-15-mod-gap-probe.md:49,52`

---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`docs/working/research-2026-12-15-mod-gap-probe.md:144,208,212`): "only control the engine documents that binds a mod" is wrong. The declarations also document `allowManagedHooksOnly` (`D:3814`) and a managed `plugin.register` refusal by tier (`D:6938-6949`). Name them as unprobed alternatives.
- **Claim 22** (`docs/working/research-2026-12-15-mod-gap-probe.md:229`): the grep for the named terms returns FP-157 (`bypass`) and the `reflection-escape` row, so the line should read `Failure-pattern grep: FP-157`, not `no matches found`.

### Mostly Accurate
- **Claim 3** (`:15,116,118`): default mode and `~/.claude/` targets were not probed. Label them inferred.
- **Claim 13** (`:148`): the verdict sentence drops the `--settings` hedge for "every PreToolUse hook in `hooks/wiring.json`".
- **Claim 27** (rubric `:48`): C2 "Fixed". `subscriptionType: "<removed>"` remains, which the security recommendation allowed in prose. Say so in the cell.

### Unverifiable
- **Claim 8b** (`:90`): the dev-mods enable sentence is not on disk. Checking it needs the Skill-tool-injected SKILL.md text.
- **Claim 25** (`:241-292`): the docker half needs a host run (no Docker or root here).

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the OUTPUT PATH named at the end of this prompt, in code-fact-check format, with `Commit: 293e1702` as its first line, and your full report repeated in your final message.
- Answered: yes. The brief's seven focus areas are each covered: summary verdicts (1-4, 13), 2c envelope and declarations (4, 11, 12), 2b tables, plant run and layout (6, 7, 9, 10), follow-up premises (14, 17-21), host paste and dry run (23-25), the Gotchas grep (22), and cost (5).
- Out of scope: the earlier fact-check and security reports (records, per the brief). Rubric content other than Status cells and author notes. Note in passing that the rubric's Skipped Core Critics signal "1 file, `docs/working/*.md` only" no longer matches the six-file diff. The guard probe was not re-run, because it writes a temp dir into the shared probe folder. Its table was checked against the saved output and the source.
- Escalate: Claim 14 bears on the follow-up unit's design. `allowManagedHooksOnly` may be a cheaper binding control than `allowManagedModsOnly`, and the host paste does not test it. Claim 22 is a one-line fix.
- Decisions I made: I treated the rubric's "Fixed (commit)" cells as "fixed at HEAD, and the commit exists and touches the doc", without attributing each fix to its exact commit by diff. I verdicted the Gotchas line against the RPI workflow's literal definition of `no matches found`, not against the author's relevance judgment.
