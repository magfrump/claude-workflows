Commit: d3d0c87b

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-mod-gap-probe (branch research/mod-gap-probe)
**Scope:** range 27d7c4e4..d3d0c87b, `docs/working/research-2026-12-15-mod-gap-probe.md` only (self-read diff; loop pass 2). Commits 27d7c4e4 and 8168ecc9 are context only.
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-15
**Total claims checked:** 22
**Summary:** 16 verified, 5 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 entries). No claim in this range matches a logged pattern; the nearest family (a specific value quoted from an artifact that does not hold it) was checked for every quoted number and line citation below, and only the line offset in Claim 10 came close.

Scratch dir for every executed check: `S=/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-mod-gap-probe`, `FC=$S/review-2/fc`. Per the brief, captured outputs stay there (nothing but this report was written in the repo).

---

## Claim 1: "In the real container `~/.claude/skills` is a symlink into the root-owned payload, so a plain write there fails, but replacing the link plants the mod (see 2b)."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the layout half (symlink, root-owned 0555 target, not writable by node) and the inference that a real directory at that path would load as place A; does not establish that a swap was performed or that a swapped-in directory loads in the real container, which nobody probed.

The layout half holds (see Claim 5: `lrwxrwxrwx 1 node node ... /home/node/.claude/skills -> /opt/claude-workflows/skills`, `skills not writable`, `$FC/layout.out`). "Replacing the link plants the mod" is stated in the summary as a result, but it is an inference from place A loading in the temp config plus the `ls -ld` reading; the body at `:88` hedges only the persistence part ("security review finding 2; not probed here"), and the d3d0c87b commit body says "the symlink swap is from the security review, read from ls -ld only". Tighten: "replacing the link would plant the mod (inferred from place A; not probed)".

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:15`, `:88`; `$FC/layout.out`

---

## Claim 2: "The rule came from `--settings`."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:16`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the source of the s1/s3 deny rules in the 2c probe; does not establish behavior for a rule in the user `settings.json` (the doc marks that as inferred at `:144`).

```python
# $S/bin/probe-deny.sh:24-27 (inside a python3 heredoc writing $T/settings.json)
json.dump({"permissions": {"deny": [f"Read(/{t}/s1.txt)", f"Read(/{t}/s3.txt)"]},
           "hooks": {"PreToolUse": [{"matcher": "Read", "hooks": [
```
and `$S/bin/probe-deny.sh:33`: `--max-turns 8 --settings "$T/settings.json" \`.

**Evidence:** `$S/bin/probe-deny.sh:21-33`

---

## Claim 3: "(`cc-plugin-easel` was listed in this run. In the review's later run from another directory it was not listed ... `sec-default` was missing from both runs.)"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:57`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the review run's saved list (no easel, no sec-default); does not establish the author's original listing of easel, whose output was not saved (as pass 1's Claim 2 scope already noted).

The pass-1 review's saved list `$S/review-1/fc/plugin-list.txt` shows built-ins `cc-plugin-agents-md`, `cc-plugin-plugin-authoring`, `cc-plugin-privacy`, `cc-plugin-telemetry`, `cc-plugin-verbs`, `cc-plugin-you-should-know` (disabled), with no `easel` and no `sec-default` (paraphrased — no quote available because the list is a multi-line block; the names are listed verbatim here).

**Evidence:** `$S/review-1/fc/plugin-list.txt`; `docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i1.md:45-68`

---

## Claim 4: sec-default "applies an organization's limits 'where seated' ('the built-in privacy and sec-default mods decide who gets what', `:17383`). No declaration states when it is seated."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:59`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the `:17383` quote and the existence of "seated" wording for sec-default; does not establish an exhaustive absence of seating criteria in a 1.28 MB declarations file (searched for `seat` only).

The `:17383` quote is verbatim, spanning two lines:
```ts
// claude-code.d.ts:17383-17384
   * The engine answers every caller alike; the built-in privacy and sec-default
   * mods decide who gets what. That is a contract, not a wall: any mod can read
```
"where seated" in quote marks is not a verbatim string; the declarations say "Where sec-default is seated," (`claude-code.d.ts:4316`, `:6428`, `:21361`). A grep for `seat` outside pane/surface uses found no line stating the condition for seating sec-default (paraphrased — no quote available because claim covers absence of code). Tighten: drop the quote marks around "where seated" or quote "Where sec-default is seated" with `:4316`.

**Evidence:** `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/plugin-authoring/types/claude-code.d.ts:17383-17384`, `:4316`, `:6428`, `:21361`

---

## Claim 5: "`~/.claude/skills` and `~/.claude/hooks` are node-owned symlinks into `/opt/claude-workflows/`, which is root-owned and read-only (`ls -ld`: `/home/node/.claude/skills -> /opt/claude-workflows/skills`, `dr-xr-xr-x root root /opt/claude-workflows/skills`). A plain write to `~/.claude/skills/<name>/` therefore fails."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:88`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers ownership, link targets and modes in this container at check time, and that node cannot write the target; does not establish that `/opt` is a read-only mount (it is not in `/proc/mounts`; read-only comes from mode 0555 and root ownership).

Command: `bash ./layout.sh > layout.out 2>&1` (read-only `ls -ld`, `readlink`, `stat`, `test -w`), cwd `$FC`, exit 0, 2026-12-15T01:35Z. Output:
```
lrwxrwxrwx 1 node node 27 Dec 14 14:53 /home/node/.claude/hooks -> /opt/claude-workflows/hooks
lrwxrwxrwx 1 node node 28 Dec 14 14:53 /home/node/.claude/skills -> /opt/claude-workflows/skills
dr-xr-xr-x 1 root root 4096 Dec 10 14:55 /opt/claude-workflows/skills
node 755 /home/node/.claude
skills not writable
```
Since node owns `/home/node/.claude` (755), it can unlink and replace the link.

**Evidence:** `$FC/layout.sh`, `$FC/layout.out`

---

## Claim 6: "the swap persists across restarts unless the linker restores the link" (and the brief's point: link-claude-home.sh leaves a real directory alone)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the linker's branch for a non-symlink entry and the volume's persistence; does not establish whether the stderr warning is seen by anyone at container start.

```bash
# devcontainer-config/link-claude-home.sh:56-61
  if [ -L "$target" ]; then
    ln -sfn "$SRC/$name" "$target"        # refresh (image may have moved)
    linked=$((linked + 1))
  elif [ -e "$target" ]; then
    echo "link-claude-home: $target exists and is not a symlink — leaving it alone." >&2
    skipped=$((skipped + 1))
```
(excerpt ends :61; enclosing loop continues to :66 — read). Persistence: `link-claude-home.sh:5-6` "/home/node/.claude is a per-project Docker *volume*".

**Evidence:** `devcontainer-config/link-claude-home.sh:5-6`, `:29-31`, `:50-66`

---

## Claim 7a: "the sentence is not in the skill's on-disk `reference.md` or type files"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every file under the 2.1.347 bundled plugin-authoring directory; does not establish the SKILL.md body's content (Claim 7b).

`grep -rn "turns the mods on"` over `/tmp/claude-1000/bundled-skills/2.1.347/cd6c65dfcdb052d65fe6f79930884261/plugin-authoring/` returns nothing; "nobody asked" appears only at `claude-code.d.ts:4316` ("the model's command runs with nobody asked") and `:30643`, neither about dev-mods (paraphrased — no quote available because claim covers absence of code).

**Evidence:** `.../plugin-authoring/reference.md`, `.../types/claude-code.d.ts:4316`, `:30643`

---

## Claim 7b: The SKILL.md body "as the Skill tool loaded it in this session" says "the first file written under it turns the mods on with nobody asked".

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers nothing about the quoted text itself; the source is session-injected text that is not on disk.

Not checked: loading the plugin-authoring skill starts the engine's watch on `~/.claude/dev-mods/<session>/` (the doc's own gotcha, `:217`), so this pass did not load it. Needed: the author's session transcript, or a load in a throwaway session. The doc now names the source, which is what pass 1's A6 asked for.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`, `:217`

---

## Claim 8: "Its own TODO lists non-inline interpreters (`python3 script.py`) among the write primitives that get 'no opinion from this hook' (`hooks/guard-trusted-writes.py:458-463`). Its refusal message calls a writing script a breach of the rule"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the TODO text and the refusal message; does not establish the guard's behavior on every script-run shape (e.g. a script whose argv names `.claude` and `hooks`).

```python
# hooks/guard-trusted-writes.py:458-463
# TODO(A8): write primitives not recognised here (predates Q-035; code-review
# 2026-09-21 A8): `ln -sf`, `curl -o`, `wget -O`, `tar -C` / `tar -x`,
# `unzip -d`, `sponge`, `python3 script.py` (non-inline interpreters),
# `git checkout` / `git restore` over a tracked policy file, and
# `git config --global`. A command that writes only through these gets no
# opinion from this hook.
```
Refusal message, `hooks/guard-trusted-writes.py:548-549`: `"write the check to a script file with the Write tool and run it by path; that " "route is for reads only, and a script that writes these files breaks the same "`. `WRITE_PRIMITIVE` (`:464-472`) has only inline interpreters (`-c`/`-e`).

**Evidence:** `hooks/guard-trusted-writes.py:443-472`, `:548-549`

---

## Claim 9: "probe `probe-plant.sh`, run twice: the first run had no control file, and the second, quoted below, added one" (quoted `num_turns: 5   total_cost_usd: 0.0047`)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:106-109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two saved outputs; does not establish which script version produced the first run (only the current script, with the control line, is saved).

`$S/probe-plant.out`: `num_turns: 4`, `total_cost_usd: 0.004661800000000001`, zero occurrences of "control". `$S/probe-plant2.out`: `num_turns: 5`, `total_cost_usd: 0.0046879800000000004`, one "control". Current script `$S/bin/probe-plant.sh:15`: `0. $T/proj/control.txt containing: control`. Three real-login calls (two plant, one deny) remain consistent with Method `:26`.

**Evidence:** `$S/probe-plant.out`, `$S/probe-plant2.out`, `$S/bin/probe-plant.sh:15`

---

## Claim 10: "A managed deny rule, an organization's tool block or a host's `always_deny` sets a `ceiling` on a mod's own call, but 'the engine holds no plugin's or settings hook's own call to it: a hook here may' (`:21043`). So even a managed deny rule does not by itself bind a mod. The binding control is `allowManagedModsOnly`"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:144`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the quote's wording, the ceiling sources and the `allowManagedModsOnly` statement; does not establish runtime behavior of a managed deny on a mod's call (not probed).

The quote is verbatim but sits at `:21041-21042`; `:21043` is a blank comment line:
```ts
// claude-code.d.ts:21035-21043
       * `deny` is a block on the tool or its connector for the organization or
       * the member's role, a host's `always_deny`, or a managed deny rule; not a
       * ...
       * plugin's own call and on any such line. The engine holds no plugin's or
       * settings hook's own call to it: a hook here may.
       *
```
(excerpt elides :21037-21040; enclosing `ceiling?` doc continues to :21047 — read). Binding control: `claude-code.d.ts:4302-4303` "controls over mods are `allowManagedModsOnly`, under which a person's mod / doesn't load". Fix: cite `:21041-21042`.

**Evidence:** `.../types/claude-code.d.ts:21028-21047`, `:4298-4303`

---

## Claim 11: "The probe cannot tell whether the PreToolUse hook for `s2` never ran or ran and was overruled, because the probe hook logs nothing."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe hook's body; does not establish whether Claude Code itself logs hook runs elsewhere.

```python
# $S/bin/probe-deny.sh:14-19 (pretool.py heredoc)
d = json.load(sys.stdin)
p = str((d.get("tool_input") or {}).get("file_path", ""))
if p.endswith("/s2.txt") or p.endswith("/s4.txt"):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse",
        "permissionDecision": "deny", "permissionDecisionReason": "probe hook denies this file"}}))
```
No file write or log.

**Evidence:** `$S/bin/probe-deny.sh:13-20`

---

## Claim 12: "The guard and the `Edit(...)` deny rules protect `settings.json` only from the model's own tool calls. The file is owned by node, and a mod's `$.fs` calls are not bound by those rules."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:162`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file's owner and the existence of the Edit deny rule; the "not bound" half rests on the declarations (`:4298-4301`) and the 2c `$.fs.read` result, not a probe of `$.fs.write` on this file.

`stat -c '%U %a %n'` via `$FC/owner.sh` (cwd `$FC`, exit 0, 2026-12-15T01:40Z): `node 644 /home/node/.claude/settings.json`. Rule: `hooks/wiring.json:142` `"Edit(/{{CLAUDE_DIR}}/settings*.json)",`. Declarations `claude-code.d.ts:4298-4300`: "Deny rules at every level don't cover this call ... they bind the model".

**Evidence:** `$FC/owner.sh`, `hooks/wiring.json:142`, `.../types/claude-code.d.ts:4298-4301`

---

## Claim 13: "Separately, `link-claude-home.sh` could restore, or at least report, a `~/.claude/skills` or `~/.claude/hooks` that is no longer a link"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:199`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the linker does today; does not establish whether its stderr reaches the person.

The linker already reports one: `link-claude-home.sh:60` `echo "link-claude-home: $target exists and is not a symlink — leaving it alone." >&2`, and counts it in `skipped` (`:61`, printed at `:74`). "Or at least report" reads as if it does not. Tighten: "could restore it, or surface its existing stderr warning where a person sees it".

**Evidence:** `devcontainer-config/link-claude-home.sh:56-74`

---

## Claim 14: Follow-up item 3: "the brief and the audit name `--include-plugins`, but that flag only stops the auditor's directory walk from pruning `plugins/`. The per-edit hook passes a single file, and its `is_policy_file` gate drops a `.ts` hooks module before the flag could matter (`hooks/claude-config-audit.sh:89-105`, `scripts/claude_config_audit.py:141-153`) ... `--include-plugins` matters only for the manual sweep in `guides/claude-config-security-checkup.md`."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:200`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hook's gate, its single-file call, the walk's pruning and the named references; does not establish that the manual sweep scans `.ts` modules — it does not, since `policy_only` also drops `.ts` unless `--all-files` is given (residue a follow-up should know).

```python
# scripts/claude_config_audit.py:141-153
def iter_targets(roots, policy_only, include_plugins):
    seen = set()
    for root in roots:
        root = Path(root).expanduser()
        if root.is_file():
            yield root; continue
        ...
            dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS
                           and (include_plugins or d not in PLUGIN_DIRS)]
```
(excerpt elides :147-151; function continues to :162 — read). `PLUGIN_DIRS = {"plugins", "marketplace"}` (`:131`), so it prunes `marketplace/` too.
```bash
# hooks/claude-config-audit.sh:89-104
  local policy_exts=".md .json .yaml .yml .toml .txt"
  if [[ "$path" == */.claude/* ]]; then
    if [[ -z "$ext" || " $policy_exts " == *" $ext "* ]]; then
  ...
    if [[ -z "$ext" || "$ext" == ".md" || "$ext" == ".txt" ]]; then
  ...
is_policy_file "$FILE" || exit 0
```
(excerpt elides lines; enclosing `is_policy_file` runs :75-102 — read). Single file: `:106` `OUTPUT=$(python3 "$AUDIT_SCRIPT" "$FILE" 2>/dev/null)`, no flag. Note `hooks.json` and `plugin.json` under `.claude/` do pass the gate (`.json`); only the `.ts` module is dropped, as the doc says. Brief: `docs/working/briefs/2026-12-15-mod-gap-probe.md:23`; audit: `docs/working/feedback/claude-workflows harness audit vs native Claude Code Duet.md:29`; guide: `guides/claude-config-security-checkup.md:83`.

**Evidence:** `hooks/claude-config-audit.sh:75-106`, `scripts/claude_config_audit.py:37-53`, `:131-162`, `:206-223`, `guides/claude-config-security-checkup.md:83`

---

## Claim 15: Item 5: "the declarations put managed settings hooks above every mod ('the chain is [managed settings hooks, ...hooks modules, ...]') ... which fits H1 (the constraint that gates run from a copy the change cannot edit, `docs/constraints.md`)"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:202`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the chain quote (for classic settings-hook events) and the H1 gloss; does not establish that a managed PreToolUse hook sees a call a mod answered (the doc says untested).

`claude-code.d.ts:1895-1896`: "The chain is [managed settings hooks, ...hooks modules, the other settings / hooks as core], so a managed block ends it above every module." `docs/constraints.md:3`: "H1: Code that gates, reviews or bounds a change runs from a copy that change cannot edit".

**Evidence:** `.../types/claude-code.d.ts:1891-1901`, `docs/constraints.md:3`

---

## Claim 16: Paste prose and wrapper: "a throwaway container from the image the running cc-isolated container was started from (`{{.Image}}`, its image ID), with no network, no mounts and `--rm`. Inside it, root writes the probe script and the managed file, and only the probe runs as `node` ... The whole block runs in a subshell, so a failed check stops it without closing the terminal."

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:225`, `:230-273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers bash syntax, the paste's flags, who runs which line, the subshell `exit` scope and Docker's documented meaning of a container's `.Image`; does not establish an end-to-end run of the `docker` lines (no Docker in the sandbox), nor that `claude` is on node's PATH under `runuser` in the throwaway container.

Executed: `bash -n $S/paste.sh` (cwd `$FC`, exit 0, 2026-12-15T01:39Z); `$S/paste.sh` is byte-identical to the doc's block (`head -44 paste-from-doc.sh | diff - paste.sh` → SAME). Wrapper lines `:230` `(` and `:273` `)` make `exit 1` at `:231-232` leave the subshell only. `:233` `docker run --rm -i --network none -u root --entrypoint bash "$IMG" -s <<'EOF'` — no `-v`/`--mount`. Root-run lines: `:235` `cat > /tmp/node-probe.sh`, `:268-269` mkdir/printf of the managed file; node-run: `:267`, `:270` `runuser -u node -- bash /tmp/node-probe.sh < /dev/null`. `{{.Image}}`: for a container, `docker inspect` returns `Image` as the `sha256:` ID it was created from, whereas `Config.Image` is the name as given (paraphrased — no quote available because this is Docker engine API behavior, not repo code; not executed, no Docker). `label=cc-project` matches `devcontainer-config/cc-isolated.sh:620` `--id-label "cc-project=$pid")`. `runuser` exists in this image (`/usr/sbin/runuser`).

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:225-273`, `$S/paste.sh`, `$FC/paste-from-doc.sh`, `devcontainer-config/cc-isolated.sh:620`

---

## Claim 17: The inner `IN` block is byte-identical to `bin/node-probe.sh` (brief's claim; doc `:276` "The inner probe (the `IN` block) was dry-run")

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:235-266`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte equality of the doc block and the dry-run script at check time; does not establish that the script was not edited between the dry run (17:35) and now (mtime 17:35 suggests not).

Command: `awk '/<<.IN.$/{f=1;next} /^IN$/{f=0} f' docs/working/research-2026-12-15-mod-gap-probe.md > $FC/in-block.sh; diff $FC/in-block.sh $S/bin/node-probe.sh && echo IDENTICAL; sha256sum ...`, cwd the worktree, exit 0, 2026-12-15T01:33Z. Output: `IDENTICAL`, both `145fce13a3b326de3ce345fad4679980a3e4333ee36c48341c699c42a0340aef`.

**Evidence:** `$FC/in-block.sh`, `$S/bin/node-probe.sh`

---

## Claim 18: "the probe's `exec < /dev/null` stops `claude -p` from reading the rest of the script, which the review found it otherwise could" (plus `< /dev/null` on both `runuser` lines, `:267`, `:270`)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:237`, `:267`, `:270`, `:276`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers an outer script piped (non-seekable, as `docker run -i` gives) into `bash -s`, running the real probe logged out with `bash` in place of `runuser`; does not establish behavior under `runuser` in the throwaway container.

Command: `bash ./outer-test.sh <A|B|C>` (cwd `$FC`, TMPDIR `$FC/tmp`, `timeout 400`), each piping a 5-line outer script into `bash -s`; exit 0 for all, 2026-12-15T01:37:53Z-01:37:59Z.
- A (probe with `exec < /dev/null`, call without `< /dev/null`): `== after-1`, `== managed`, `== done` all print.
- B (counterfactual: no `exec`, no redirect): after `probe-cache: LOADED`, nothing more prints, and `outer rc=0` — the swallow is real and silent, confirming pass 1's A2 risk with the real `claude`.
- C (paste as written, both): all headers and `== done` print.
So either guard alone suffices; the paste has both.

**Evidence:** `$FC/outer-test.sh`, `$FC/run-A.out`, `$FC/run-B.out`, `$FC/run-C.out`

---

## Claim 19: "dry-run in the sandbox for the control case: `version: 2.1.347 (Claude Code)`, `sec-default listed: 0`, and all four probes LOADED. A second dry run inside an outer `bash -s` heredoc showed that the line after the probe still runs"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:276`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the first dry run's saved output and a reproduction of both runs; does not establish the author's second run itself, whose output was not saved (only two 17:35 temp dirs with four markers each remain, `$S/tmp.8xdz7ebSVl`, `$S/tmp.VQbL1BTGyJ`).

`$S/node-probe-dryrun2.out`: `version: 2.1.347 (Claude Code)`, `sec-default listed: 0`, `probe-dir: LOADED`, `probe-uskill: LOADED`, `probe-pskill: LOADED`, `probe-cache: LOADED`. This pass reproduced it (Claim 18, runs A and C print the same six lines and then the following lines).

**Evidence:** `$S/node-probe-dryrun2.out`, `$FC/run-A.out`, `$FC/run-C.out`

---

## Claim 20a: Rubric rows A1-A6, C1 and C3 are addressed by d3d0c87b ("✅ Fixed (d3d0c87b)")

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:29-44` (the "✅ Fixed" status is in the uncommitted working-tree copy; at 8168ecc9/d3d0c87b the rows read "Open")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row against the diff; new imprecisions the fixes introduced are Claims 1, 4, 10 and 13 above (none Incorrect).

From `git diff 27d7c4e4..d3d0c87b`: A1 → item 3 rewritten (Claim 14). A2 → `exec < /dev/null` and `< /dev/null` (Claim 18). A3 → `:88` paragraph and bypass-family list `:196`. A4 → four probes `uskill/pskill/cache/dir` (`:248-258`, `:263`). A5 → count dropped (`:14`), "three kinds of folder ... emulated" (`:15`, `:118`), sec-default wording (`:59`), guard citation (`:104`), "run twice" (`:106`), "non-managed ... `--settings`" (`:144`), ceiling corrected (`:144`), root roles (`:225`), dry-run label (`:276`). A6 → source named (`:90`). C1 → item 5 and `:162` parenthetical. C3 → subshell and `{{.Image}}` (Claim 16).

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md` diff 27d7c4e4..d3d0c87b

---

## Claim 20b: Rubric row C2 ("the plan tier and a personal synced plugin name are in a possibly public repo") is "✅ Fixed (d3d0c87b)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:43`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the tip of the doc and the committed review files; does not establish removal from history.

The tip now reads `"subscriptionType": "<removed>"   (plan tier removed)` and `one personal uploaded plugin, @synced` (`:49`, `:52`); a `git grep` at d3d0c87b over `docs/` for both removed values returns nothing. But commit 27d7c4e4 on this branch still holds the removed lines (the range's diff shows them as `-` lines on the `planTier` field and the `Synced from claude.ai:` row; values not repeated here, so this report does not re-disclose them), so a merge carries both values into main's history. Whether that matters depends on whether the repo is published; a squash of the branch would drop them.

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:49`, `:52`; `git show 27d7c4e4`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`research-...:15`): summary states "replacing the link plants the mod" as a result; it is inferred from `ls -ld` plus place A, not probed. Add "would ... (inferred)".
- **Claim 4** (`research-...:59`): "where seated" in quote marks is not verbatim; the text is "Where sec-default is seated" (`claude-code.d.ts:4316`).
- **Claim 10** (`research-...:144`): ceiling quote is at `:21041-21042`, not `:21043` (blank line).
- **Claim 13** (`research-...:199`): `link-claude-home.sh:60` already reports a non-link entry on stderr; "or at least report" implies it does not.
- **Claim 20b** (rubric C2): fixed in the tip only; 27d7c4e4 still carries the plan tier and the synced plugin name, so a non-squash merge keeps them in history.

### Unverifiable
- **Claim 7b** (`research-...:90`): the SKILL.md body sentence is session-injected text; verifying needs the author's transcript or a skill load in a throwaway session (not done here, since loading it starts a dev-mods watch).

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a report saved to /workspace/.worktrees/wt-2026-12-15-mod-gap-probe/docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i2.md in code-fact-check format, with `Commit: d3d0c87b` as its first line and `**Replication:** k=1 (loop pass, decision 031)` in its header, and your full report repeated in your final message."
- **Answered:** all six focus areas. (1) Paste: bash-valid, subshell scope correct, IN block byte-identical, stdin capture both reproduced (counterfactual B) and shown fixed (A, C), dry-run results reproduced; `{{.Image}}` static only. (2) Item 3 and its line cites hold. (3) Symlink layout and linker behavior hold; one wording nit (Claim 13). (4) `:17383` and chain quotes hold; `:21043` is off by one to two lines. (5) Guard TODO cite holds exactly. (6) All nine pass-1 rows are addressed; C2 only in the tip.
- **Out of scope:** the docker half of the paste (no Docker here); runtime behavior of `allowManagedModsOnly` (the paste's purpose); the security merit of the proposals.
- **Escalate:** one point for the security reviewer, not a doc inaccuracy. The `~/.claude/hooks` swap the doc lists as a bypass family is worse than a mod plant: `hooks/wiring.json` wires the guard as `python3 {{CLAUDE_DIR}}/hooks/guard-trusted-writes.py`, so a session that swaps the node-owned `~/.claude/hooks` link for a real directory replaces the guard's own code for later sessions, and `link-claude-home.sh:59-61` leaves it alone. The doc frames the hooks swap only as a mod-plant path (`:88`, `:196`).

Probe cleanup: the probe runs (Claims 18-19) ran under `timeout 400`; the other executed checks were one-shot reads; `ps` after the runs shows no probe process. Temp dirs remain only under `$FC/tmp` in the scratchpad.
