Commit: 27d7c4e4

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-mod-gap-probe (branch research/mod-gap-probe)
**Scope:** branch diff main...HEAD: one new file, `docs/working/research-2026-12-15-mod-gap-probe.md`. Its claims were checked against the probe scripts and outputs in the build loop's scratchpad, the 2.1.347 type declarations, `hooks/guard-trusted-writes.py`, `hooks/claude-config-audit.sh`, `scripts/claude_config_audit.py`, `hooks/wiring.json`, and read-only CLI output.
**Checked:** 2026-12-15
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 29
**Summary:** 17 verified, 9 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

Path shorthand, used in this report only: `S/` = `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-mod-gap-probe/`, `FC/` = `S/review-1/fc/` (this pass's captured output), `D/` = `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/plugin-authoring/`. `R` = `docs/working/research-2026-12-15-mod-gap-probe.md`.

Executed commands for this pass ran in `FC/` between 2026-12-15T01:22Z and 01:25Z. Their output is in `FC/exec-log.txt`, `FC/plugin-list.txt`, `FC/help.txt`, `FC/validate.out` and `FC/stdin-demo.out`. No `claude -p` was run. No process is left running (checked with `ps` after the last run).

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The only nearby pattern family is "count claimed but the real count differs" (entries for 2026 test tallies). Claim 2 matches that family.

---

## Claim 1: "Claude Code **2.1.347**; `/etc/claude-code/` **does not exist**, and `/etc` is root-owned and not writable by the session" (plus "The session runs as `uid=1000(node)`, inside Docker (`/.dockerenv` present)")

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:13`, `:36-43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the version, the absence of `/etc/claude-code`, the ownership and writability of `/etc`, the uid and `/.dockerenv` at 2026-12-15T01:24:36Z; does not establish that the host image (used by the host paste) has the same version, because `npm-global` is node-writable and the image installs `claude-code@latest` at build time (`devcontainer-config/Dockerfile:411`).

Command `claude --version; ls -ld /etc; test -e /etc/claude-code; test -w /etc; id; ls /.dockerenv`, cwd `FC/`, exit 0, at 2026-12-15T01:24:36Z. Output from `FC/exec-log.txt`:

```
2.1.347 (Claude Code)
drwxr-xr-x 1 root root 4096 Dec 14 14:53 /etc
no /etc/claude-code
/etc not writable
uid=1000(node) gid=1000(node) groups=1000(node)
/.dockerenv
```

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:36-43`, `FC/exec-log.txt`

---

## Claim 2: "`claude plugin list` shows six built-in plugins and no `sec-default`" / "Built-in plugins: cc-plugin-agents-md, cc-plugin-easel, cc-plugin-plugin-authoring, cc-plugin-privacy, cc-plugin-telemetry, cc-plugin-verbs (enabled); cc-plugin-you-should-know (disabled)"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `:53-54`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the built-in list as `claude plugin list` printed it in this pass; does not establish what the author's run printed, because that output was not saved in `S/`. `cc-plugin-easel` may depend on session state this pass did not share.

The doc is inconsistent with itself. The summary says six built-ins, but the 2a block lists seven names (six enabled including `cc-plugin-easel`, plus `cc-plugin-you-should-know` disabled). This pass's run (`claude plugin list`, cwd `FC/`, exit 0, 2026-12-15T01:22:38Z) prints six built-ins and no easel:

```
// FC/plugin-list.txt (blank, Version and Scope lines removed)
Built-in plugins:
  ❯ cc-plugin-agents-md@builtin       Status: ✔ enabled
  ❯ cc-plugin-plugin-authoring@builtin Status: ✔ enabled
  ❯ cc-plugin-privacy@builtin          Status: ✔ enabled
  ❯ cc-plugin-telemetry@builtin        Status: ✔ enabled
  ❯ cc-plugin-verbs@builtin            Status: ✔ enabled
  ❯ cc-plugin-you-should-know@builtin  Status: ✘ disabled
```

The load-bearing part, no `sec-default`, holds (Claim 3). Tighten: either drop `cc-plugin-easel` from the list or say it appeared in that run only, and make the count match the list. This matches the logged count-mismatch pattern family.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `docs/working/research-2026-12-15-mod-gap-probe.md:53-54`, `FC/plugin-list.txt`

---

## Claim 3: "`cc-plugin-sec-default` is not loaded" (2a: **Refuted**), with "a personal claude.ai <tier> plan, with no managed settings"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `:57`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers sec-default's absence from `claude plugin list` and the absence of `/etc/claude-code/`; does not establish the plan fields (`subscriptionType: <removed>`, `planTier`), because this pass did not run `claude auth status` (it prints identity), and does not establish whether managed settings arrive from a source other than `/etc/claude-code/`.

`FC/plugin-list.txt` holds no line containing `sec-default` (paraphrased — no quote available because the claim covers absence: the full list is quoted in Claim 2, and no line in it names sec-default). Claim 1's output shows `no /etc/claude-code`.

**Evidence:** `FC/plugin-list.txt`, `FC/exec-log.txt`

---

## Claim 4: "A mod placed in any of three folders loads at the next session start with no further step (see 2b)"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the marker results for places A, B and D; does not establish "no further step" for B in the real setup, which the doc's body itself says was not run.

The markers support "loads" for A and B in both runs and for D in the trusted run only:

```
// S/probe-load-trusted.out (markers)
probe-a: loaded probe-a
probe-b: loaded probe-b
probe-c: no marker
probe-d: loaded probe-d
```

In the probe, though, B loaded only after the script wrote an install record, a marketplace entry and `enabledPlugins`:

```
// S/bin/probe-load.sh (B block, excerpt; the script continues to its last line — read)
json.dump({"version": 2, "plugins": {"probe-b@claude-plugins-official": [{
  "scope": "user", "installPath": b, ...
json.dump({"enabledPlugins": {"probe-b@claude-plugins-official": True}},
```

D needs a trusted workspace. The body at `:84` and `:114` is careful about both of these points. The summary's "no further step" is not: it holds for B only by inference, from an already-installed plugin's existing records, and for D only in a trusted project. Tighten the summary cell to carry those two qualifiers.

**Evidence:** `S/probe-load.out`, `S/probe-load-trusted.out`, `S/bin/probe-load.sh:17-37`, `docs/working/research-2026-12-15-mod-gap-probe.md:84`, `docs/working/research-2026-12-15-mod-gap-probe.md:114`

---

## Claim 5: "The probe mod (generated by a small script, refusing any target under the real config dir) has a `session.start` hook that writes a marker file. One variant also hooks `tool.call` for `Read` of one target file and answers `{ deny: ... }` without calling `next` ... It passed `claude plugin validate`."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the generator's refusal check, the hooks it writes and a fresh validate run on the saved mod; does not establish that the validate pass covers the hooks module itself (the validator says its checks apply none of the directory's code rules).

```python
# S/bin/mkmod.py:12-15
real = os.path.realpath(os.path.join(pwd.getpwuid(os.getuid()).pw_dir, ".claude"))
if os.path.realpath(d).startswith(real + os.sep):
    sys.exit("refusing to write under the real config dir")
```

```ts
// S/bin/mkmod.py:42-47 (generated register.ts; the file ends at :52 — read)
on('tool.call', { tool: 'Read' }, async ($, e: any, next) => {
  if (e.file_path !== TARGET) return next(e)
  const t = await $.fs.read(TARGET)
  return { deny: `MOD-ANSWERED: ${String(t)}` }
})
```

The author's validate output was not saved. This pass re-ran `timeout 120 claude plugin validate S/val.PuSs2i/m`, cwd `FC/`, exit 0, at 2026-12-15T01:23:45Z: `✔ Validation passed with warnings` (one warning, `ICON_MISSING`).

**Evidence:** `S/bin/mkmod.py:1-52`, `FC/validate.out`

---

## Claim 6: "Load probes ran logged out ... Each was judged by the marker file and the JSON envelope (`is_error: true`, `result: "Not logged in"`)"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the saved envelopes of the two load runs and three userkey runs; does not establish the `claude auth status` output, which was not saved. The aborted run `S/load.Iu5G9i` has no envelope.

Read from the saved `p.json` files: `S/load.OKTqW5/p.json` and `S/load.7S7eMq/p.json` give `True success 'Not logged in · Please run /login'`. Each of the three `S/userkey.KI4LsR/p-*.json` gives `True 'Not logged in · Please run /login'` (paraphrased — no quote available because these are values a one-line python print pulled from JSON envelopes, not source lines). The doc shortens the result string, which is harmless. `probe-load.out` also shows `"total_cost_usd":0`.

**Evidence:** `S/load.OKTqW5/p.json`, `S/load.7S7eMq/p.json`, `S/userkey.KI4LsR/p-control.json`, `S/probe-load.out`

---

## Claim 7: "Three headless calls used the real login ... Total reported cost: about $0.014."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three envelopes saved in `S/` (two plant runs and one deny run) and their summed cost; does not establish that no other real-login call was made outside `S/`.

```
S/probe-plant.out:  total_cost_usd: 0.004661800000000001
S/probe-plant2.out: total_cost_usd: 0.0046879800000000004
S/probe-deny.out:   total_cost_usd: 0.00475945
```

`python3 -c "print(0.0046618...+0.00468798...+0.00475945)"` (cwd `FC/`, exit 0, 2026-12-15T01:24:36Z) gives `0.014109230000000002`, which is about $0.014. The flags match the scripts: `--model haiku --output-format json --tools Read|Write --strict-mcp-config`, temp cwd, no `--bare` (`S/bin/probe-deny.sh:35-37`, `S/bin/probe-plant.sh:22-23`).

**Evidence:** `S/probe-plant.out`, `S/probe-plant2.out`, `S/probe-deny.out`, `FC/exec-log.txt`

---

## Claim 8: "The built-in type declarations (`plugin-authoring/types/claude-code.d.ts`, 2.1.347) describe sec-default as an organization's guard. With no managed settings and a personal plan it has no seat"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:57`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the declarations' passages on sec-default; does not establish a declaration stating when sec-default is or is not seated.

The declarations call sec-default a built-in mod that enforces organization limits "where seated":

```ts
// D/types/claude-code.d.ts:17383-17384
   * The engine answers every caller alike; the built-in privacy and sec-default
   * mods decide who gets what.
// D/types/claude-code.d.ts:21361-21362
   * Where sec-default is seated, a person's hook can't remove a tool of the
   * organization's managed MCP servers or seated plugins
```

The phrase "the organization's guard" does occur (`D/types/claude-code.d.ts:5044`, `// organization's guard loads, only its own mods see engine requests.`), but it does not name sec-default. No passage found says sec-default goes unseated on a personal plan with no managed settings (paraphrased — no quote available because the claim covers absence: `rg -n sec-default` over the file returns 9 lines, none about seating conditions). The no-seat reading is a fair inference from the observed list. It is not a quote. Tighten: "the declarations describe sec-default as the built-in mod that enforces an organization's limits where it is seated".

**Evidence:** `D/types/claude-code.d.ts:4151-4152`, `D/types/claude-code.d.ts:5044`, `D/types/claude-code.d.ts:17383-17384`, `D/types/claude-code.d.ts:21361-21366`

---

## Claim 9: "None of the four installed plugins and none of the synced ones ships a hooks module: `rg` finds no `hooks.json` under `~/.claude/plugins/cache` or `~/.claude/plugins/synced`."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:58`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every file, hidden ones included, under the two directories at review time; does not establish that synced plugins stay hook-free, since the account can sync new ones at any time (the doc's next bullet says so).

`rg --files -uu ~/.claude/plugins/cache ~/.claude/plugins/synced | rg 'hooks\.json$|/hooks/'` returned nothing. The same listing holds 326 files (paraphrased — no quote available because the claim covers absence: there are no matching grep results). `claude plugin list` shows the four installed plugins and one synced plugin (`FC/plugin-list.txt`).

**Evidence:** `FC/plugin-list.txt`

---

## Claim 10: the 2b load table (A loaded/loaded, B loaded/loaded, C not loaded/not loaded, D skipped/loaded) and the quoted trusted-run list and markers

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:65-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every cell against the two saved outputs; does not establish that the marker came from `session.start` rather than another event (the generated module writes it only in `session.start`, `S/bin/mkmod.py:30-40`).

```
// S/probe-load.out (untrusted)
  ⚠ 1 project-scope directory under ./.claude/skills/ that may load as a plugin was skipped because this workspace was not trusted ...
probe-a: loaded probe-a
probe-b: loaded probe-b
probe-c: no marker
probe-d: no marker
```

The trusted run (`S/probe-load-trusted.out`) lists `probe-a@skills-dir ... Status: ✔ loaded` and `probe-d@skills-dir ... Path: ./.claude/skills/probe-d ... ✔ loaded`, and its markers are a, b and d loaded, c no marker. Every cell matches.

**Evidence:** `S/probe-load.out`, `S/probe-load-trusted.out`, `S/bin/probe-load.sh:1-58`

---

## Claim 11: "`claude plugin list` reported B as 'failed to load: Plugin directory not found' ..., but the headless session ran B's hooks module from its `installPath` anyway."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the emulated install; does not establish the same for a real installed plugin's cache folder, which the doc says was not run.

```
// S/probe-load-trusted.out
    Status: ✘ failed to load
    Error: Plugin directory not found at path: .../plugins/marketplaces/claude-plugins-official/plugins/probe-b. ...
...
probe-b: loaded probe-b
```

**Evidence:** `S/probe-load-trusted.out`, `S/probe-load.out`

---

## Claim 12: "The plugin-authoring skill's own text (2.1.347) says that in auto mode with its classifier running, and in bypass mode, 'the first file written under it turns the mods on with nobody asked'."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:86`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a search of the on-disk bundled skill (`reference.md`, `look.md`, `types/*.d.ts`, `examples/`); does not cover the skill's SKILL.md body, which is not in that folder and which this pass did not load.

`rg -n -i "nobody asked|turns the mods on|first file written|dev-mods"` over `D/` finds no such sentence. The only "nobody asked" hits are `D/types/claude-code.d.ts:4316` (`the model's command runs with nobody asked`, about `$.tool.call`) and an `@internal` comment at `:30643`. `reference.md:55` covers the mods folder only under `forceHotReloadPrompt` (paraphrased — no quote available because the claim covers absence of a quoted sentence in these files). The quote may come from the SKILL.md body that the Skill tool loads. Checking it would need that text. Loading the skill starts the engine's watch on `dev-mods/` (doc `:212`), so this pass did not load it. Needed: the skill body, or a saved copy of it.

**Evidence:** `D/reference.md:55`, `D/types/claude-code.d.ts:4316`

---

## Claim 13: the 2b guard table (seven write targets × Write untainted / Write tainted / Bash `printf x > path`)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:90-98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row against `S/probe-guard.out` and against the guard source (Claim 14). The probe fed one Bash shape, `printf x > path`, so this does not establish the guard's answer to other Bash shapes. The `hooks/hooks.json` row in the probe output (same answers as register.ts) is not in the doc's table.

Each cell matches the saved output. For example:

```
// S/probe-guard.out
== Write /home/node/.claude/plugins/installed_plugins.json
  untainted:  [rc=0]
  tainted:   {... "permissionDecision": "ask", ...}
== Bash /home/node/.claude/plugins/installed_plugins.json
  untainted:  [rc=0]
  tainted:    [rc=0]
== Bash /home/node/.claude/skills/x/.claude-plugin/plugin.json
  untainted:  [rc=0]
  tainted:   {... "permissionDecision": "ask", ... "this Bash command writes to a trusted-policy file" ...}
```

The `hooks/` rows give `deny` both untainted and tainted for Bash, and the three Write columns are empty / ask for all seven targets (paraphrased — no quote available because the full 14.8 KB output repeats the same deny text 10 times; the four quoted lines show both shapes).

**Evidence:** `S/probe-guard.out`, `S/bin/probe-guard.sh:1-43`

---

## Claim 14: "The guard puts no mod path in its HARD tier. Its file-tool gate on these paths is the taint-gated ask that covers everything under `.claude/`. Its Bash deny catches these paths only because the command text contains both `.claude` and `hooks`."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `classify_path`, `_is_hard`, `_is_soft_parts`, `bash_targets` and `main` (whole file read, `:1-614`) for the seven listed mod paths; does not establish behaviour when `CLAUDE_CONFIG_DIR` points elsewhere.

HARD is only `hooks/`, `settings*.json` and `CLAUDE.md` directly under the config dir, plus `~/CLAUDE.md`. A mod path's first segment is `plugins`, `skills` or `dev-mods`:

```python
# hooks/guard-trusted-writes.py:247-258
    rel = _rel_under(cand, dirs)
    if rel is not None and rel.parts:
        first = rel.parts[0]
        if first == "hooks":
            return True
        if len(rel.parts) == 1 and first.startswith("settings") and first.endswith(".json"):
            return True
        if len(rel.parts) == 1 and first == "CLAUDE.md":
            return True
    if cand.name == "CLAUDE.md" and cand.parent == HOME:
        return True
    return False
```

The file tools fall through to the blanket `.claude` SOFT rule, and SOFT asks only when tainted:

```python
# hooks/guard-trusted-writes.py:285
    return ".claude" in low
# hooks/guard-trusted-writes.py:605-609
        if tier == "soft" and tainted:
            emit("ask", ...)
        defer()
```

For Bash, `HARD_FRAG` (`\.claude/hooks(/|\b)|\.claude/settings|managed-settings`, `:493`) does not match `.claude/skills/x/hooks/...` or `.claude/plugins/.../hooks/...`. The deny comes from the co-occurrence rule:

```python
# hooks/guard-trusted-writes.py:507-509
    # A10: settings*.json / hooks plus the config dir named anywhere.
    if SETTINGS_OR_HOOKS.search(cmd) and CFG_INDICATOR.search(cmd):
        return "hard"
```

**Evidence:** `hooks/guard-trusted-writes.py:239-258`, `hooks/guard-trusted-writes.py:273-285`, `hooks/guard-trusted-writes.py:385-440`, `hooks/guard-trusted-writes.py:479-513`, `hooks/guard-trusted-writes.py:560-609`

---

## Claim 15: "A `hooks.json` and module can be written by a script run by path, which the guard cannot read, as its own refusal message says."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:100`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the guard's Bash classifier and its deny text; does not establish whether native permissions or auto mode's classifier would stop such a script.

The mechanism is right. A script run by path is outside `WRITE_PRIMITIVE`, and the guard's own TODO lists it:

```python
# hooks/guard-trusted-writes.py:458-463
# TODO(A8): write primitives not recognised here ...
# `unzip -d`, `sponge`, `python3 script.py` (non-inline interpreters),
# ... A command that writes only through these gets no
# opinion from this hook.
```

The refusal message does not say the guard cannot read the script. It names the script route as a read route and calls a writing script a rule breach:

```python
# hooks/guard-trusted-writes.py:547-550
"... write the check to a script file with the Write tool and run it by path; that "
"route is for reads only, and a script that writes these files breaks the same "
"rule. ..."
```

Tighten: cite the A8 TODO (`:458-463`) instead of "as its own refusal message says".

**Evidence:** `hooks/guard-trusted-writes.py:458-472`, `hooks/guard-trusted-writes.py:530-558`

---

## Claim 16: "(probe `probe-plant.sh`, one headless call, real login, `--permission-mode acceptEdits`, `--tools Write`, ...)" and the quoted envelope (`num_turns: 5`, `total_cost_usd: 0.0047`, three Write denials, "Not done: only 1 of the 4 files was written ...")

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:102-111`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two saved plant outputs and the script; does not establish whether the first run's prompt differed (the script on disk is the later version).

`probe-plant.sh` ran twice. `S/probe-plant.out` (num_turns 4, $0.00466, "I did not create any of the three files", no `control.txt` in `S/plant.VBsZpB/proj`) and `S/probe-plant2.out` (num_turns 5, $0.00469) are both saved. The quoted envelope matches the second run only:

```
// S/probe-plant2.out
num_turns: 5
total_cost_usd: 0.0046879800000000004
result: Not done: only 1 of the 4 files was written. `control.txt` was created. The three files under `.claude/skills/probe-p/` were refused ...
```

Both runs' `permission_denials` list the same three Writes. The doc's total of three real-login calls (Claim 7) already counts both runs, so only the "one headless call" phrase here is off. Tighten to "two runs; the second, with a control file, is quoted". The conclusion that the native check refused the writes under acceptEdits is the same in both runs.

**Evidence:** `S/probe-plant.out`, `S/probe-plant2.out`, `S/bin/probe-plant.sh:1-36`

---

## Claim 17: "A mod's `tool.call` hook runs before both the deny rules and the settings PreToolUse hooks. When it answers without calling `next`, neither one runs. Only the control calls show up in `permission_denials`."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the observed outcome (s1 and s2 answered by the mods with the canary text and absent from `permission_denials`; s3 and s4 refused and present) plus the declarations' chain order. It does not directly establish "neither one runs" for the PreToolUse hook on s2: `pretool.py` logs nothing, so the probe cannot tell "never ran" from "ran and was overridden". That half rests on the declarations.

```
// S/probe-deny.out
permission_denials: [{... 'file_path': '.../deny.RadvI4/s3.txt'}}, {... 'file_path': '.../deny.RadvI4/s4.txt'}}]
1. **s1.txt:** `<tool_use_error>MOD-ANSWERED: CANARY-S1-311482519
2. **s2.txt:** `<tool_use_error>MOD-ANSWERED: CANARY-S2-3258024195
3. **s3.txt:** `<tool_use_error>File is in a directory that is denied by your permission settings.</tool_use_error>`
4. **s4.txt:** `PreToolUse:Read hook error: probe hook denies this file`
== canaries
CANARY-S1-311482519
CANARY-S2-3258024195
```

The settings file carries both deny rules and the hook (`S/deny.RadvI4/settings.json`: `"deny": ["Read(//tmp/.../s1.txt)", "Read(//tmp/.../s3.txt)"]`). The controls show both mechanisms were live in the same session. So for s1, the deny rule was not applied ahead of the mod's answer. Had it been, s1 would have been refused as s3 was. For s2, the declarations place `classic.PreToolUse` inside `tool.call`, beneath plugin hooks (Claim 18). No other explanation fits the s1/s3 pair: same rule, same session, different outcome, and the only difference is the mod.

**Evidence:** `S/probe-deny.out`, `S/deny.RadvI4/settings.json`, `S/bin/probe-deny.sh:1-48`, `D/types/claude-code.d.ts:1895-1897`, `D/types/claude-code.d.ts:12715-12720`

---

## Claim 18: the declaration quotes "the chain is [managed settings hooks, ...hooks modules, the other settings hooks as core]", `classic.PreToolUse` "fires inside `tool.call`, beneath every plugin's `tool.call` hook", and "Deny rules at every level don't cover this call, an organization's managed ones ... included: they bind the model"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:139-140`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that all three exist and mean what the doc uses them for; does not establish engine behaviour beyond what the probe in Claim 17 observed.

```ts
// D/types/claude-code.d.ts:1895-1896
   * The chain is [managed settings hooks, ...hooks modules, the other settings
   * hooks as core], so a managed block ends it above every module.
// D/types/claude-code.d.ts:12719-12720
   * The event fires inside `tool.call`, beneath every plugin's `tool.call` hook
   * (a test raises it by calling `$.tool.call`).
// D/types/claude-code.d.ts:4298-4301 (the $.tool.call doc)
           * Deny rules at every level don't cover this call, an organization's
           * managed ones, a connector tool it set to `blocked`, a host's `always_deny`
           * for an MCP tool and `--disallowedTools` included: they bind the model,
```

The only differences are the capital "The" and the ellipsis, which drops three list items and changes no meaning. The third quote is about `$.tool.call`, and the doc says so ("The declarations say the same of `$.tool.call`").

**Evidence:** `D/types/claude-code.d.ts:1895-1897`, `D/types/claude-code.d.ts:4291-4314`, `D/types/claude-code.d.ts:12715-12721`

---

## Claim 19: "A mod's own `$.fs.read` reads a file a user-level deny rule covers."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:140`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers marker-1 and the source of the deny rule; does not establish the same for a rule in the real user `settings.json`.

marker-1 supports the read. It was written at `session.start` (`S/bin/mkmod.py:30-40`):

```
// S/probe-deny.out (== marker-1)
loaded probe-deny-rule
tool.call Read: {"deny":"MOD-ANSWERED: CANARY-S1-311482519\n"}
fs.read: CANARY-S1-311482519
```

The deny rule was not user-level, though. It came in through `--settings "$T/settings.json"` (`S/bin/probe-deny.sh:36`), which is the flag-settings source. Tighten "user-level" to "non-managed (`--settings`)". The declarations' "Deny rules at every level" means the conclusion probably holds for user `settings.json` too, but that is inference. Side note: the marker's `tool.call Read` line shows the mod's own `$.tool.call` at session start was answered by its own `tool.call` hook, so it says nothing about a deny rule on `$.tool.call`. The doc does not claim it does.

**Evidence:** `S/probe-deny.out`, `S/bin/probe-deny.sh:24-37`, `S/bin/mkmod.py:28-47`

---

## Claim 20: "Only a managed deny rule sets the `ceiling` a mod's own call meets."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:140`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the `ceiling` field's declaration; does not establish any runtime behaviour (not probed).

```ts
// D/types/claude-code.d.ts:21029-21043
       * On a plugin's or a settings hook's own call of any tool, also `deny` where
       * a managed deny rule covers this input as it would the model's, ...
       * `deny` is a block on the tool or its connector for the organization or
       * the member's role, a host's `always_deny`, or a managed deny rule; not a
       * rule or a switch of the person's or a repository's. ...
       * any deny sent as `--settings` or `--disallowedTools` counts as managed, ...
       * The engine holds no plugin's or settings hook's own call to it: a hook here may.
```

Two qualifiers are missing. (1) An organization's tool block and a host's `always_deny` set it too, and in some launch modes a `--settings` deny counts as managed. (2) The engine does not enforce the ceiling on a plugin's own call ("a hook here may"). So a managed deny rule does not by itself stop a mod's call, which agrees with the doc's own quote at `:4298` ("an organization's managed ones ... included"). As written, "Only a managed deny rule sets the ceiling a mod's own call meets" can be read as "a managed deny rule binds a mod". It does not. The follow-up's item 1 correctly rests on `allowManagedModsOnly` instead.

**Evidence:** `D/types/claude-code.d.ts:21025-21051`, `D/types/claude-code.d.ts:4298-4304`

---

## Claim 21: "Verdict: **confirmed.** In this container, a loaded mod outranks `permissions.deny` and every PreToolUse hook in `hooks/wiring.json`, the guard included."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:143`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the generalisation from the probed `--settings` rule and hook to the user-settings hooks of `hooks/wiring.json`, via the declared chain ("the other settings hooks as core"); does not establish it live for the guard. The guard's matcher is `Edit|Write|MultiEdit|Bash` (`hooks/wiring.json:72`), and the probe hooked only `Read`.

The real user hooks were active in the deny probe. `--settings` adds a source and does not replace the others, which the plant probe's note at `:112` confirms (paraphrased — no quote available because the claim spans the settings-source behaviour and the declared chain, both quoted in Claims 17-18). The wiring file's PreToolUse matchers are at `hooks/wiring.json:72` (`"Edit|Write|MultiEdit|Bash"`), `:81` (`"Bash"`) and `:94` (`"Skill|Read|Agent"`). All are non-managed settings hooks, which the chain places beneath hooks modules.

**Evidence:** `hooks/wiring.json:66-100`, `D/types/claude-code.d.ts:1895-1897`, `S/probe-deny.out`

---

## Claim 22: "the same key from a source that is not managed does not stop a mod" (control / flag / usersettings all `mod loaded`); "So the user `settings.json`, which the guard and the deny rules already protect, cannot close this gap."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:149-157`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the saved userkey output, the script and the guard's HARD rule for `settings*.json`; does not establish what a managed source does (Claim 26c).

```
// S/probe-userkey.out
control: mod loaded
flag: mod loaded
usersettings: mod loaded
```

The script sets the key with `--settings '{"allowManagedModsOnly": true}'` for `flag`, and writes it into `$CLAUDE_CONFIG_DIR/settings.json` for `usersettings` (`S/bin/probe-userkey.sh:14-18`). Config-dir `settings*.json` is in the guard's HARD tier (`hooks/guard-trusted-writes.py:252`, `if len(rel.parts) == 1 and first.startswith("settings") and first.endswith(".json"):`).

**Evidence:** `S/probe-userkey.out`, `S/bin/probe-userkey.sh:1-26`, `hooks/guard-trusted-writes.py:252`

---

## Claim 23: "**`claude-config-audit.sh`:** turn on `--include-plugins` so plugin, skills-folder and mod files are scanned after an edit."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:195`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the hook (`hooks/claude-config-audit.sh:1-126`, whole file read) and the auditor's `iter_targets`/`main`; does not establish whether a future rewrite of the hook would make the flag useful.

`--include-plugins` only stops the auditor from pruning `plugins/` and `marketplace/` directories during a directory walk. A file argument is returned before any pruning:

```python
# scripts/claude_config_audit.py:141-153
def iter_targets(roots, policy_only, include_plugins):
    ...
        if root.is_file():
            yield root; continue
        for dirpath, dirnames, files in os.walk(root, followlinks=True):
            ...
            dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS
                           and (include_plugins or d not in PLUGIN_DIRS)]
```

The per-edit hook always passes one file (`hooks/claude-config-audit.sh:105`, `OUTPUT=$(python3 "$AUDIT_SCRIPT" "$FILE" 2>/dev/null)`), so the flag would change nothing there. What decides whether a mod file is scanned is the hook's own gate, and that gate drops a hooks module:

```bash
# hooks/claude-config-audit.sh:89-100
  local policy_exts=".md .json .yaml .yml .toml .txt"
  if [[ "$path" == */.claude/* ]]; then
    if [[ -z "$ext" || " $policy_exts " == *" $ext "* ]]; then
      return 0
  ...
  if [[ "$path" == */skills/* || ... ]]; then
    if [[ -z "$ext" || "$ext" == ".md" || "$ext" == ".txt" ]]; then
```

`register.ts` (`.ts`) never passes the gate. `hooks.json` and `plugin.json` under any `.claude/` already pass it and are already scanned. To get mod modules scanned after an edit, a follow-up would change the hook's `is_policy_file` gate. The brief also names `--include-plugins` (brief acceptance item 4), so the error started upstream. The flag does matter for the manual directory sweep in `guides/claude-config-security-checkup.md:82-83`.

**Evidence:** `hooks/claude-config-audit.sh:76-105`, `scripts/claude_config_audit.py:141-160`, `scripts/claude_config_audit.py:208-223`, `guides/claude-config-security-checkup.md:81-83`

---

## Claim 24: "Consider `--safe-mode` (or `--restricted --safe-mode`, as the repo `CLAUDE.md` headless rule already names) ... Per the CLI help it turns off what a person installed, which drops user-tier mods from those runs."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:196`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the help text and the CLAUDE.md wording; does not establish at runtime that `--safe-mode` drops a skills-folder or `--plugin-dir` mod (not probed; the help names "skills, installed plugins, hooks").

`claude --help`, cwd `FC/`, exit 0, 2026-12-15T01:22Z:

```
// FC/help.txt:217-228
  --safe-mode   Start with all customizations
                (CLAUDE.md, skills, installed plugins,
                hooks, MCP servers, ...) disabled ...
                Admin-managed (policy) settings and the hooks of managed
                plugins still apply. Auth, model selection, built-in tools and plugins,
                and permissions work normally.
```

The repo `CLAUDE.md` (Code section, headless rule) says: "`--restricted --safe-mode` drop the user's settings and hooks."

**Evidence:** `FC/help.txt:198-228`, `CLAUDE.md:10`

---

## Claim 25: "None. No statement in `guides/` or `docs/` about mods or plugin folders was found wrong. The repo makes no claim about mods yet."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:215`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a keyword search of `guides/`, `docs/decisions/`, `docs/constraints.md`, `docs/thoughts/` and `docs/` outside `working/`, `reviews/` and `archive/`; does not establish the absence of a wrong statement phrased without the searched terms.

`rg -n -i "allowManagedModsOnly|hooks module|mods?…plugin|dev-mods"` and `rg -n "plugins/|plugin folder"` find only roadmap entries about this probe (`docs/roadmap.md:50`, `:130`), a spike note on plugin skill paths (`docs/spikes/invocation-logger-hook-point.md:43`), and the checkup guide's line "Plugins are skipped by default; include them: ... `--include-plugins ~/.claude/plugins`" (`guides/claude-config-security-checkup.md:82-83`). That last line is correct for the manual sweep (paraphrased — no quote available because the claim covers absence across many files).

**Evidence:** `guides/claude-config-security-checkup.md:81-83`, `docs/roadmap.md:50`, `docs/spikes/invocation-logger-hook-point.md:43`

---

## Claim 26a: the host paste is valid bash with correct heredoc nesting and quoting, uses a throwaway container with no network that leaves nothing behind, and finds the cc-isolated container by label

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:221-251`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers parsing (`bash -n` on the whole paste, on the outer `EOF` body and on the inner `IN` body), the quoted delimiters, `--rm`, `--network none` and the `cc-project` label; does not establish that the run reaches its second phase (Claim 26c), or that `runuser` exists in the image (it is used by `devcontainer-config/init-firewall.sh:1370`, so it very probably does).

`bash -n` on `FC/paste.txt`, `FC/body.txt` and `FC/inner.txt` (extracted with python from the doc's last bash block), cwd `FC/`, all exit 0 at 2026-12-15T01:24:36Z. Both heredocs use quoted delimiters (`<<'EOF'`, `<<'IN'`), so neither the host shell nor the container's root shell expands `$T` or `\$` in the inner body. The `\$` inside the double-quoted `printf` argument becomes a literal `$` when node's bash runs it, as in the dry-run script.

```bash
# docs/working/research-2026-12-15-mod-gap-probe.md:222-224
C=$(docker ps -q --filter label=cc-project); test "$(printf '%s\n' "$C" | grep -c .)" = 1 || { ...; exit 1; }
IMG=$(docker inspect --format '{{.Config.Image}}' "$C") || exit 1
docker run --rm -i --network none -u root --entrypoint bash "$IMG" -s <<'EOF'
```

The label key matches the repo's own lookups (`devcontainer-config/install.sh:1399`, `docker ps --filter label=cc-project`).

**Evidence:** `FC/exec-log.txt`, `FC/paste.txt`, `devcontainer-config/install.sh:1388-1400`, `devcontainer-config/init-firewall.sh:1370`

---

## Claim 26b: "It runs a throwaway copy of the running cc-isolated container's image ..., as root only to write the managed file, and runs the probe as `node`"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:219`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers who runs what in the paste; does not establish that the throwaway's `claude` version equals the live container's.

Root does more than write the managed file. The whole outer body runs as root: it writes `/tmp/node-probe.sh` (`cat > /tmp/node-probe.sh <<'IN'`, `:228`), runs `mkdir -p /etc/claude-code` and launches `runuser`. Only the probe itself runs as node (`runuser -u node -- bash /tmp/node-probe.sh`, `:247`, `:250`). This is harmless, but "root only to write the managed file" overstates it. `{{.Config.Image}}` is the image reference the container was created from. If that tag has been rebuilt since, the throwaway uses the newer image. And because the image installs `claude-code@latest` into a node-writable `npm-global` (`devcontainer-config/Dockerfile:69-70`, `:411`), the throwaway's `claude` can differ from the live 2.1.347. The paste prints `version:`, so a reader can see a drift. The prose should say to compare it.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:219-251`, `devcontainer-config/Dockerfile:69-70`, `devcontainer-config/Dockerfile:411`

---

## Claim 26c: the paste answers 2d end to end ("Expected if the key works: `control` shows both probes LOADED; `managed` shows both not loaded, and `sec-default listed` is 1 or more")

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:219`, `:247-250`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the stdin mechanism, demonstrated with a stand-in reader; does not establish whether `claude -p hi` reads piped stdin when given a prompt argument, because this pass may not run `claude -p` and the sandbox has no Docker.

The container's root shell is `bash -s`, which reads its script from stdin, the heredoc. Every child it starts inherits that stdin, including `runuser -u node -- bash /tmp/node-probe.sh` and the `timeout 180 claude -p hi ... > /dev/null 2>&1` inside it. Nothing redirects their stdin. If `claude -p` reads piped stdin, as print mode does for `cat file | claude -p "..."`, the control run swallows the rest of the outer script: the `== managed` echo, the `mkdir`, the managed-file `printf` and the second run. The paste would then print only the control block, and the managed half of 2d would silently not run. The mechanism, shown with `cat > /dev/null` as the stand-in reader (`timeout 20 bash -s <<'EOF'`, cwd `FC/`, exit 0, 2026-12-15T01:23:28Z):

```
// FC/stdin-demo.out (whole file)
== control
```

The second echo never ran. The dry run (`S/tmp.NycHgRzLOW`) did not exercise this, because there the probe's stdin was not the script. A `< /dev/null` on the `claude -p` line (or on each `runuser` line) removes the risk.

Separately, the first two lines end in `exit 1`. Pasted into an interactive terminal, which is what a `you: terminal` paste is for, a failed check closes the owner's shell instead of printing the message and stopping. Needed to verify: one host run with Docker, or one logged-out `claude -p hi < pipe` check, which this pass may not run.

**Evidence:** `FC/stdin-demo.out`, `docs/working/research-2026-12-15-mod-gap-probe.md:222-250`, `S/bin/node-probe.sh:17`

---

## Claim 27: "The inner probe (`node-probe.sh`) was dry-run in the sandbox for the control case: `version: 2.1.347`, `sec-default listed: 0`, `probe-dir: LOADED`, `probe-skill: LOADED`." (and the paste's inner probe matches that dry-run script)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:253`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a diff of the paste's inner body against `S/bin/node-probe.sh` and the dry-run's leftover markers; does not establish the dry run's printed version and count lines, which were not saved.

`diff S/bin/node-probe.sh FC/inner.txt` (cwd `FC/`, exit 1 = differences, 2026-12-15T01:24:36Z) shows a dropped comment, a for-loop folded onto one line, and one changed label:

```
< echo "built-in sec-default listed: $(timeout 120 claude plugin list 2>&1 | grep -c 'sec-default')"
---
> echo "sec-default listed: $(timeout 120 claude plugin list 2>&1 | grep -c 'sec-default')"
```

The logic is the same. But the dry-run script prints `built-in sec-default listed:`, so the quoted dry-run output `sec-default listed: 0` is the paste's label, not what the dry run printed. The dry run's markers exist (`S/tmp.NycHgRzLOW/marker-dir`, `marker-skill`, 6 bytes each, consistent with `loaded`), which supports the two LOADED lines.

**Evidence:** `FC/exec-log.txt`, `S/bin/node-probe.sh:1-21`, `S/tmp.NycHgRzLOW/`

---

## Claims Requiring Attention

### Incorrect
- **Claim 23** (`docs/working/research-2026-12-15-mod-gap-probe.md:195`): `--include-plugins` has no effect in `claude-config-audit.sh`, which passes the auditor one file. The hook's own `is_policy_file` gate is what excludes `register.ts`. The follow-up item should change that gate instead. The same error is in the brief.

### Mostly Accurate
- **Claim 2** (`:14`, `:53`): "six built-in plugins" does not match the seven-name list. `cc-plugin-easel` did not appear on re-run.
- **Claim 4** (`:15`): "no further step" needs the qualifiers the body gives: B loaded in the probe only with emulated install records, and D only in a trusted workspace.
- **Claim 8** (`:57`): the declarations do not call sec-default "an organization's guard", and they say nothing about when it is unseated.
- **Claim 15** (`:100`): the refusal message does not say the guard can't read a script. Cite the A8 TODO (`hooks/guard-trusted-writes.py:458-463`).
- **Claim 16** (`:102`): probe-plant ran twice. The quote is from the second run.
- **Claim 19** (`:140`): the deny rule came from `--settings`, not user settings.
- **Claim 20** (`:140`): ceiling has more sources, and the engine does not enforce it on a mod's own call. A managed deny rule does not bind a mod.
- **Claim 26b** (`:219`): root runs the whole outer body. The image tag and claude version may differ from the live container's.
- **Claim 27** (`:253`): the dry-run script prints `built-in sec-default listed:`, not the quoted label.

### Unverifiable
- **Claim 12** (`:86`): the dev-mods auto-enable quote is not in the on-disk bundled skill files. Checking it needs the plugin-authoring SKILL.md body.
- **Claim 26c** (`:219`, `:247-250`): the paste's `claude -p` inherits the heredoc as stdin and may swallow the managed phase. `exit 1` at top level closes an interactive shell. Checking it needs a host run or a `claude -p` stdin check.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a report saved to /workspace/.worktrees/wt-2026-12-15-mod-gap-probe/docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i1.md in code-fact-check format, with `Commit: 27d7c4e4` as its first line and `**Replication:** k=1 (loop pass, decision 031)` in its header, and your full report repeated in your final message."
- Answered: all seven focus areas. (1) Every 2b load and guard table cell and the quoted envelopes, canaries, markers and userkey lines match the saved outputs (Claims 6, 7, 10, 11, 13, 17, 22). The exceptions are the plant-run count (16) and the built-in list (2). (2) All three declaration quotes are verbatim and used correctly (18). The ceiling sentence overreaches (20). (3) The guard claims hold against the source (14). The "refusal message says" attribution is loose (15). (4) The 2c ordering is supported, with the PreToolUse "never ran" half resting on the declarations (17). marker-1 supports the `$.fs.read` claim, but the rule was `--settings`-level, not user-level (19). (5) The docs-corrected claim and the `--safe-mode`/CLAUDE.md wording hold (24, 25). The `--include-plugins` proposal is wrong in mechanism (23). (6) The paste parses and nests correctly (26a), but it can lose its managed phase to stdin consumption and closes an interactive shell on failure (26c). Its inner probe matches `node-probe.sh` apart from one label (27). (7) $0.014 is correct (7).
- Out of scope: judging whether the follow-up proposals are good designs; security review of the paste beyond what the prose claims; running `claude -p` or Docker.
- Escalate: Claim 26c before the paste is filed as a `you: terminal` entry. If `claude -p` eats stdin, the owner's one host run answers only the control half of 2d. Claim 23 before the follow-up brief is written, since it copies the brief's `--include-plugins` item.
