Commit: 27c2635a

# Code Fact-Check Report

**Repository:** /workspace (claude-workflows), branch `feat/cc-mod-check`, commit 27c2635a
**Scope:** six submitted claims only (47-52); nothing harvested from the diff
**Checked:** 2026-12-22 (runs stamped 2026-12-23 UTC)
**Total claims checked:** 6
**Summary:** 5 verified, 0 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Files were read from a `git archive` export of 27c2635a. All paths below are at that commit. Scratch directory: `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4` (called `fc4/` below). No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Submitted Claims

## Claim 47: "The managed directory is set to mode 0755 and the file to 0444 in a `USER root` step, and no later instruction names either path."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/Dockerfile:564-570`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the step's text, the modes it produces under umask 0022 and 0077, and the absence of either path in later instructions; does not establish root ownership or the modes in a real image (the run was as `node`, on a prefixed path), or anything a root process could change at runtime.
**Legibility-target:** the orchestrator, mapping this back to security-reviewer's endorsement

```dockerfile
# devcontainer-config/Dockerfile:564-570 (end of file)
USER root
RUN mkdir -p /etc/claude-code && \
  printf '%s\n' '{"pluginConfigs": {"cc-plugin-sec-default@builtin": {"options": {"allowManagedModsOnly": true}}}}' > /etc/claude-code/managed-settings.json && \
  chmod 0755 /etc/claude-code && \
  chmod 0444 /etc/claude-code/managed-settings.json
USER node
RUN /opt/claude-workflows/scripts/cc-mod-check.sh
```

- **Run:** the step's own text, with `/etc/claude-code` replaced by a scratch path, exited 0. It gave directory 755, file 444 and valid JSON under both umasks.
- **Later instructions:** only `USER node` and the check follow, and neither names a path.
- **Other files:** no file in `devcontainer-config/` or `scripts/` except the Dockerfile names `/etc/claude-code` (paraphrased — no quote available because the claim covers absence of code: no matching grep results).

Provenance: `bash run479.sh`, cwd `fc4/`, each step exit 0, 2026-12-23T01:31:21Z.

**Evidence:** `devcontainer-config/Dockerfile:564-570`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4/logs/claims47-49.txt`

---

## Claim 48: "The added root step runs `mkdir`, `printf` and `chmod` on constant text, with no build argument in it; both check steps run under `USER node`."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/Dockerfile:563-570`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the added root step and the `USER` in force at each check step; does not establish that the step's environment is free of build arguments (Docker exposes declared `ARG`s to every later `RUN`; this step only does not reference one), nor the neighbouring root step at 531-545, which does use two.
**Legibility-target:** the orchestrator, mapping this back to security-reviewer's endorsement

- **Constant text:** the step quoted under Claim 47 (`devcontainer-config/Dockerfile:565-568`) has no `$`. Its only commands are `mkdir -p`, `printf` with a single-quoted literal, and two `chmod`s.
- **User at the control step:** `USER node` at `devcontainer-config/Dockerfile:547`, then `RUN /opt/claude-workflows/scripts/cc-mod-check.sh --control` at `:563`. Only comments lie between them.
- **User at the plain step:** `USER node` at `:569`, then `RUN /opt/claude-workflows/scripts/cc-mod-check.sh` at `:570`.

**Evidence:** `devcontainer-config/Dockerfile:547`, `devcontainer-config/Dockerfile:563-570`

---

## Claim 49: "The check script is root-owned and mode 0555 before its first run."

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/Dockerfile:530-563`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of instructions and the mode the `find`/`chmod` lines give the script; does not establish ownership by running it (`chown` needs root, so that half is by reading), and says nothing about the `claude`, `bash` or other programs the script finds on `PATH`.
**Legibility-target:** the orchestrator, mapping this back to security-reviewer's endorsement

```dockerfile
# devcontainer-config/Dockerfile:533-536, under USER root (:518)
  chown -R root:root /opt/claude-workflows && \
  find /opt/claude-workflows -type d -exec chmod 0555 {} + && \
  find /opt/claude-workflows -type f -exec chmod 0444 {} + && \
  find /opt/claude-workflows -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod 0555 {} + && \
```
(excerpt ends :536; the enclosing RUN 531-545 continues to :545 — read; the rest does not touch this tree)

- **Order:** the payload arrives by `COPY claude-home/ /opt/claude-workflows/` at `:516`. The first run of the script is at `:563`.
- **The script is in the payload:** `devcontainer-config/install.sh:146` has `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`.
- **Run:** on a copy of `scripts/` and `guides/`, with the script first set to 0644, lines 534-536 exited 0. The script, its folder and the payload root all ended at 555.

Provenance: `bash run479.sh`, cwd `fc4/`, exit 0, 2026-12-23T01:31:21Z.

**Evidence:** `devcontainer-config/Dockerfile:516-563`, `devcontainer-config/install.sh:146`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4/logs/claims47-49.txt`

---

## Claim 50: "On 2.1.356, logged out, the plain check exits 0 with the long-id stand-in file and 3 with the short-id file, the top-level key or no file."

**Submitted by:** security-reviewer
**Location:** `scripts/cc-mod-check.sh:123-152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reviewed script with the real Claude Code 2.1.356, logged out, for the four load paths it plants; does not establish the result for a root-owned file at the real `/etc` path (reads were redirected to a stand-in owned by `node`), a logged-in session, or any other version.
**Legibility-target:** the orchestrator, mapping this back to security-reviewer's endorsement

| Stand-in | Exit | Output |
|---|---|---|
| long id | 0 | `refused all four planted mods (2 s)` |
| short id | 3 | `LOADED planted mods: flag user project cache` |
| top-level key | 3 | the same |
| empty directory | 3 | the same |
| no tracer, no `/etc/claude-code` on this machine | 3 | the same |

The exits come from this branch:

```bash
# scripts/cc-mod-check.sh:139-146
if [ $want = refused ]; then
  if [ -n "$ran" ]; then
    say "claude $v LOADED planted mods:$ran. A mod can answer calls that the deny rules and hooks refuse" >&2
    say "way forward: do not use this Claude Code with this managed settings file; see $GUIDE" >&2
    exit 3
  fi
  [ -z "$odd" ] || unsure "${odd# }. $stale"
  say "claude $v refused all four planted mods ($SECONDS s)"
```
(excerpt ends :146; the enclosing `if` continues to :155 with the `--control` branch — read)

Provenance: `bash run50.sh`, cwd `fc4/`. For each stand-in it ran `timeout 120 h/etcredir h/etc/<name> fc4/logs/redir-<name>.log fc4/src/scripts/cc-mod-check.sh`, with `h/` beside `fc4/`. Exit codes are in the table. Time: 2026-12-23T01:31:07Z to 01:31:20Z. No temp files were left.

**Evidence:** `scripts/cc-mod-check.sh:110-155`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4/logs/claim50.txt`

---

## Claim 51: "A failed check step is not kept as a cached layer, so launching again after exit 4 re-runs the check without repeating the install."

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/Dockerfile:563`, `:570`
**Type:** Performance / Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the repo side, where nothing found contradicts the claim; does not establish Docker's behaviour on this host, which needs a real build, or the case of a pruned build cache or a changed input above the install layer.
**Legibility-target:** the orchestrator, mapping this back to performance-reviewer's endorsement; whoever runs the first image build

Execution required. The blocker is that there is no Docker here, and Docker's cache documentation could not be fetched (`getaddrinfo EAI_AGAIN docs.docker.com`). This matches the verdict on Claim 2 of this pass.

What the repo shows, all consistent with the claim:

- **Order:** the install is above both checks: `RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` at `devcontainer-config/Dockerfile:419`. A check failure changes no input to it.
- **No forced rebuild:** the launcher calls `devcontainer up "${dc[@]}"` (`devcontainer-config/cc-isolated.sh:984`), or the same with `--remove-existing-container` (`:979`, `:991`). It never asks for a build without cache (paraphrased — no quote available because the claim covers absence of code: no grep match for `no-cache` or `build-no`).

General knowledge of Docker, not evidence gathered here: a `RUN` that exits non-zero commits no layer, and earlier successful layers stay cached. If that holds, a relaunch after a failure at `:570` re-runs only the plain check, because the control step at `:563` succeeded and is cached.

**Evidence:** `devcontainer-config/Dockerfile:418-419`, `devcontainer-config/Dockerfile:563-570`, `devcontainer-config/cc-isolated.sh:979-991`

---

## Claim 52: "If the logged-in account's organization sends its own managed settings with at least one policy key, Claude Code by default uses those instead of the managed settings file, without a warning, so the option would have to be set there too; `/status` names the source in use."

**Submitted by:** security-reviewer
**Location:** `guides/devcontainer-setup.md:211-212`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers Claude Code's published documentation as fetched 2026-12-22; does not establish it by observation (that needs a Team or Enterprise login with server-managed settings), and the documented list of keys read from every source opens with "include", so it is not stated to be complete.
**Legibility-target:** the orchestrator, deciding whether to add this sentence to the guide

At 27c2635a the guide does not say this. Lines 211-212 name only "a logged-in session, where the server can send feature flags, and a Claude Code that updated itself after the build". The claim is therefore a gap in the guide, not a sentence in it.

**Each part, against the managed-settings page:**

- **Used instead of the file, with no warning, and named by `/status`:** "Claude Code uses the highest-ranked source that delivers at least one policy key and ignores the rest rather than merging them, apart from the keys in Keys read from every admin source. Claude Code shows no warning for the sources it skips; `/status` names the source it used and the ones it skipped."
- **Ranking:** remote settings are first and managed settings files third.
- **`/status` wording:** the `Setting sources` line shows `(remote)` or `(file)`. A `Skipped sources` line names the others (v2.1.242 or later).
- **An unset option is not filled in from the file:** Claude Code "ignores a value in a lower-ranked source even when the selected source leaves that key unset".

**Is the option among the keys read from every source? Not on any list found.**

- Neither `pluginConfigs` nor `allowManagedModsOnly` is on the managed-settings page, in its "Keys read from every admin source" list or elsewhere.
- Neither is among the "Per-key exceptions across managed sources" on the server-managed-settings page.
- The settings reference gives `pluginConfigs` only the scope "User or managed", with no cross-source note.
- The public README of the guard (`mods/sec-default` in the Claude Code repository) says "Only managed settings are read (`$.settings.read({ source: "policy" })`)". It names no per-source scan.
- The program's text (2.1.356) agrees on the default: `"first-wins" (default): the highest-priority source present (server-managed > MDM (managed plist / HKLM) > managed-settings.json) is the managed tier alone`. The code itself is compiled, so the read path for this option could not be traced there.

**Two qualifiers, if this goes into the guide:**

- "Would have to be set there too" has one alternative: the organization can set `managedSourcesBehavior` to `"merge"` in its own settings. That is also a change on the organization's side; the image's file cannot opt itself in.
- Server-managed settings exist only for Team and Enterprise plans. The documentation says the built-in guard still loads there by default. A user's mod would then load, but by default could not approve a call that a deny rule or a `PreToolUse` hook refuses. The mod's own `$.fs` and `$.process` calls can still skip those rules.

**Evidence:** `guides/devcontainer-setup.md:211-212`, https://code.claude.com/docs/en/managed-settings.md, https://code.claude.com/docs/en/server-managed-settings.md, https://code.claude.com/docs/en/settings-reference.md, https://code.claude.com/docs/en/plugins/mods/admin.md, https://github.com/anthropics/claude-code/tree/main/mods/sec-default, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-cc-mod-check-build/fc4/logs/bin.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
- **Claim 51** (`devcontainer-config/Dockerfile:563`, `:570`): needs one real image build in which a check step fails, then a relaunch that shows the install layer as cached.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report in the code-fact-check format with a `## Submitted Claims` section, returned as your final message."
- **Answered:** all six claims have a verdict. 47, 48, 49, 50 and 52 are Verified within their stated scopes; 51 is Unverifiable here.
- **Out of scope:** other claims in the diff, the prose fixes being made in the worktree, and whether the guide should change. I wrote nothing in the worktree and did not touch the hallucination log (no Incorrect verdicts).
- **Escalate:**
  - Claim 52, to the orchestrator: the "What the check does not cover" item at `guides/devcontainer-setup.md:211-212` leaves out organization-sent managed settings, which by the documentation would replace the image's file silently.
  - Claim 51, to whoever runs the first image build: Docker's handling of the failed step is still to be seen.
