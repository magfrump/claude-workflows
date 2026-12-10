Commit: d5079cdb

# API Consistency Review: feat/first-open-host-tool (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at d5079cdb (`devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, two research docs, one failure-pattern line)
**Date:** 2026-12-09
**Based on:** Stage 1 code-fact-check (three replicates, merged in the critic brief); prior api-consistency report `docs/reviews/api-consistency-review-2026-12-09-first-open-host-tool-p1.md`; override-log rows dated 2026-12-07 and 2026-12-09

## Baseline Conventions

- **Function names in sourced host tools** carry a per-file prefix: `gitdir_*` in `devcontainer-config/cc-gitdir.sh`, `scan_*` and `_snap_*` in `devcontainer-config/cc-exit-scan.sh`. `fo_*` follows that pattern.
- **Per-project records** live in `projects_dir` as `<project-id>.<kind>`: `<pid>.profile` (`devcontainer-config/cc-isolated.sh:404`, `:483`). `<pid>.first-open` (`cc-first-open.sh:305`) follows it.
- **Launcher flags** are kebab-case long options (`--bless`, `--list`, `cc-isolated.sh:793`). `--trust-config`, which the screen prints, matches them.
- **Env overrides** in sibling tools use a `CC_` prefix (`CC_VERIFY_ROOT`, `CC_EGRESS_DIR`). The tool's `FO_*` knobs do not. This was declined twice already (override-log C1 of 2026-12-07, C4 of 2026-12-09) and is not raised again.
- **Refusal reporting**: each unacknowledgeable item goes to `FO_BAD` as `<label-or-path> (<reason>)`. The reason is a short lower-case clause that the owner reads on the screen. That reason text is the tool's consumer-facing error vocabulary, and moves #3 and #4 below judge the diff against it.

## Name-Pattern Audit

This pass adds no new public names relative to the pass-1 audit (`...-p1.md`). The pass-1 fixes (d33c68a1, eb704fa3) changed matching and added reason strings, not names. The rows below cover the surface the owner and the second unit will consume.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `fo_launch`, `fo_trust`, `fo_check` | function | `gitdir_valid`, `scan_git_dirs`, `scan_vis` | `devcontainer-config/cc-gitdir.sh`, `devcontainer-config/cc-exit-scan.sh` | Consistent: a per-file prefix and a verb |
| `FO_CLAUDE` | global (read by launcher) | `HOST_TOOLS_ERR` | `devcontainer-config/cc-isolated.sh` | Consistent: upper-case global |
| `FO_MAX_*`, `FO_TIMEOUT`, `FO_JQ` | env knob | `CC_VERIFY_ROOT`, `CC_EGRESS_DIR`, `CC_FIREWALL_LOCK_WAIT` | `devcontainer-config/{cc-verify,init-firewall}.sh` | Inconsistent, declined twice (override-log C1 2026-12-07, C4 2026-12-09); not re-raised |
| `<pid>.first-open` | record file | `<pid>.profile` | `devcontainer-config/cc-isolated.sh:404` | Consistent |
| `--trust-config DIGEST [REPO]` | CLI flag (printed here, parsed in unit 2) | `--bless`, `--list` | `devcontainer-config/cc-isolated.sh:793` | Consistent form. The four-names issue is acknowledged (A11) |
| `cc-first-open-v1` | digest version tag | none | none (searched `devcontainer-config/*.sh` for a versioned digest prefix) | New convention, reasonable |
| Reason strings added in pass 1: `(another case of a settings file name: not modelled)`, `(matched by the walk, not modelled: another case of a configuration name?)` | error text | `(not a regular file)`, `(a link or path leaving the checkout)`, `(front matter names hooks or mcpServers)` | `devcontainer-config/cc-first-open.sh:189-190`, `:269` | Inconsistent: one condition, two phrasings, and a third outcome with no refusal (F1) |

## Findings

#### F1. One condition, a case variant of a configuration name, gets three outcomes. The proposed fail-closed fix would also refuse acknowledgeable links

**Severity:** Inconsistent
**Location:** `devcontainer-config/cc-first-open.sh:265-271` (the generic `.claude` arm), `:267`, `:282`
**Move:** #4 (error consistency), #3 (consumer contract)
**Confidence:** High (probed)

Precedent: one reason clause per refusal condition, used in `devcontainer-config/cc-first-open.sh:189-190,269,253` (`(not a regular file)`, `(a link or path leaving the checkout)`, `(not a regular file)` for both devices and non-files)

I built probe fixtures with this branch's tool sourced as the tests source it. The same condition, a configuration name spelled in another case, reaches the owner in three different ways:
- `.claude/Settings.json` gets `(another case of a settings file name: not modelled)` (`:267`).
- `.MCP.json` and `.Claude/skills/s/SKILL.md` get `(matched by the walk, not modelled: another case of a configuration name?)` (`:282`). That message is phrased as a question.
- `.claude/Workflows/x.js` and `.claude/Skills/s/SKILL.md` get no refusal and no listing. The probe gave `FO_NCONF=2` with `FO_BAD` and `FO_RUN` both empty, so `--trust-config` would accept them. This is the stage-1 gap.

The author's planned fix is "refuse a path below `.claude/` whose first directory is not exactly skills/agents/commands/workflows". That fix shape is too broad. Under that arm the walk also delivers every symlink below any `.claude/` (`-ipath '*/.claude/*' -type l`, `:232`). One such link is `.claude/worktrees/wt/node_modules/.bin/a`, which points inside the checkout. Today the tool digests it and the checkout stays acknowledgeable (probe: no `FO_BAD`). With the proposed fix it would be refused. Research doc §2 says links inside `.claude/worktrees/` are walked on purpose, and the owner's own checkout has `.claude/worktrees/`. Any Claude Code worktree with installed dependencies would therefore make the checkout permanently unacknowledgeable. The same applies to a hook script that is a link under `.claude/hooks/`.

**Recommendation:** Refuse only paths whose lower-cased form matches one of the walked names but whose exact form does not. That is the rule `:267` already applies to settings names, extended to the four directories, so it keeps one reason for one condition. Rewrite `:267` in place (0 lines added; the tool stays at 396):
`if [[ "/${p,,}" =~ /\.claude/(settings(\.local)?\.json$|(skills|agents|commands|workflows)/) && ! "/$p" =~ /\.claude/(skills|agents|commands|workflows)/ ]]; then FO_BAD+=("$p (another case of a configuration name: not modelled)")`
I checked this condition against 11 paths. It refuses `.claude/{Skills,Workflows,Agents}/…`, `sub/.claude/Commands/…`, `.claude/Settings.json`, `.claude/settings.local.JSON` and `.claude/worktrees/wt/.claude/Skills/s/x`. It keeps `.claude/skills/…`, `.claude/workflows/…`, `.claude/hooks/a.sh` and `.claude/worktrees/wt/node_modules/.bin/a`. Optionally reword `:282` to the same clause minus the question mark (0 lines). The new case needs a test (roughly +1 to +2 lines in `test/cc-first-open.bats:917-922`, for example adding `.claude/Workflows/x.js` to that case's `tee` and one `grep`). That brings the unit to about 801 to 802 lines against the ~800 limit unless the test is folded into the existing line.

#### F2. A1 narrowed the `.mcp.json` contract: `node server.js` is now refused with a reason that is false for it, and the contract docs still say it is accepted

**Severity:** Inconsistent
**Location:** `devcontainer-config/cc-first-open.sh:76-86` (`fo_prog`, reason at `:81`); `docs/working/research-2026-12-04-first-open-check-build.md:115`; `devcontainer-config/cc-first-open.sh:113-114` (the hook path's reason for the same shape)
**Move:** #3 (subtle breaking change: narrowed input), #4 (error message accuracy), #7 (asymmetry)
**Confidence:** High (probed)

The probe on `{"command":"node","args":["server.js"]}`, with `server.js` a regular file at the checkout root, gives `MCP server s (.mcp.json): node server.js  (not an in-checkout file, nor a reviewed interpreter running one)`. Both halves of that reason are false here: `server.js` is an in-checkout file, and `node` is a reviewed interpreter. The real cause is A1's new slash rule. `node ./server.js` is acknowledged (`-> server.js`). At 90b2e60d this shape was acknowledged, and research doc 12-04:115 (decision 3) still says "Relative paths stay acknowledgeable for `.mcp.json` stdio servers". The stage-1 fact-check also flagged that line. The hook path treats the same no-slash interpreter script differently: `fo_cmd`'s branch at `:113` prints the actionable anchoring reason. So the same `node server.js` gets an accurate, actionable reason in a hook and a false one in `.mcp.json`. For the owner reading the screen, the `.mcp.json` message gives no way to tell that a two-character change (`./`) would make the server acknowledgeable.

**Recommendation:** In `fo_prog`'s refusal, name the slash rule when an interpreter's argument has no slash. For example, append `(a script word without a slash; write it as ./WORD)` when `[[ "$FO_INTERP" == *" ${1:-} "* && "${2:-}" != */* ]]`. That is about +1 line in the tool (397). Correct research-2026-12-04:115 to "…acknowledgeable for `.mcp.json` stdio servers when the script word holds a slash (`./x.js`)" (0 code lines). If the line cannot be spared, the doc correction alone closes the contract drift, and the reason text stays misleading.

#### F3. Three enumerations of "what counts as project configuration" disagree

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:14-16` (header), `:351` (the printed "on" line), `:325` (the `FO_RUN` group title)
**Move:** #3 (documentation drift)
**Confidence:** High

The owner meets three descriptions of what makes a checkout "have configuration":
- The header says "settings file, .mcp.json, skill, subagent, command, workflow or link under .claude".
- The launch line says "no settings file, .mcp.json, skill, subagent, command or workflow" and omits links (stage-1 fact-check).
- The header omits the other conditions that count since R1: non-regular files (`:253`) and the fall-through arm's case variants (`:282`).

A line printed to the owner that names the criteria for "settings on without asking" is part of the tool's user contract, and the header is its reference description.

**Recommendation:** Add "or link under .claude" to `:351` and ", a device, or a configuration name in another case" to the header sentence. Both edits are in place (0 lines if the wrapped header line absorbs the words, else +1 header line).

#### F4. `fo_screen`'s signature comment names an argument it does not take

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:321-322`, call site `:359`
**Move:** #3 (documentation drift)
**Confidence:** High

`# fo_screen WS PID:` documents two parameters, but the function reads only `$1`, and its one caller passes only `"$1"` (`:359`). Every other `fo_*` comment lists exactly what the function reads (`fo_check WS PID`, `fo_trust WS PID DIGEST`). The second unit will wire against these comments.

**Recommendation:** Change the comment to `# fo_screen WS:` (0 lines).

#### F5. Instruction names stay case-exact while configuration names are now any-case

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:232-233` (`-path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md'`, `-name CLAUDE.md`), `:264`, `:272`
**Move:** #7 (asymmetry)
**Confidence:** High (probed for `.claude/Rules/r.md`: settings on, `FO_INSTR` empty)

R1 made the walk case-insensitive for names that gate settings. Instruction names (`rules/`, `CLAUDE.md`, `AGENTS.md`) stay case-exact, so on a case-insensitive filesystem `.claude/Rules/r.md` or `claude.md` would load once settings are on but never appears in "Loads as instructions". Instruction files are listed, not gated (header `:19`), so the digest is not affected. Only the screen's advisory listing is incomplete. Making these names any-case would move them into the generic arm and change what counts, which costs more than it buys at the file cap.

**Recommendation:** None for this unit. If the header is touched for F3, the tool could note that instruction names are matched in their exact case (0 lines).

## What Looks Good

- The R1 fix keeps one gate for every walked oddity. Any path the walk matches but no arm models now increments `FO_NCONF` and lands in `FO_BAD` (`:282`), so a new walk predicate without its arm fails closed, not open.
- The A6 fix gives a hook and a status line the same reason for the same shape (`:113-114`). The test at `test/cc-first-open.bats:836-857` pins both reasons, including the non-path words that pass 1 found mis-labelled.
- `fo_*` names, `<pid>.first-open` and the printed `--trust-config` form all follow sibling conventions (audit above).
- Reason strings stay short, lower-case and parenthesised, so the screen reads uniformly. F1 is the one place where they diverge.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Case variant of a config name: three outcomes, and the proposed fix would refuse in-checkout links under `.claude/worktrees` and `.claude/hooks` | Inconsistent | `devcontainer-config/cc-first-open.sh:265-271`, `:282` | High |
| F2 | `.mcp.json` `node server.js` newly refused, with a false reason; doc still says it is accepted | Inconsistent | `devcontainer-config/cc-first-open.sh:76-86`; `docs/working/research-2026-12-04-first-open-check-build.md:115` | High |
| F3 | Header, "on" line and run-group title enumerate configuration differently | Minor | `devcontainer-config/cc-first-open.sh:14-16`, `:351` | High |
| F4 | `fo_screen WS PID` comment, function takes WS only | Minor | `devcontainer-config/cc-first-open.sh:321` | High |
| F5 | Instruction names case-exact, config names any-case | Informational | `devcontainer-config/cc-first-open.sh:232-233` | High |

## Overall Assessment

The tool's public surface (function prefix, record name, printed flag) is consistent with its siblings, and the pass-1 fixes held for the cases they target. Two consistency issues matter before merge, and both can be fixed in place:
- **F1** changes what the author is about to write. The fail-closed rule should mirror the existing settings-name rule at `:267` (lower-cased match, exact-case mismatch) and not refuse by first directory. Otherwise the fix makes any checkout with a Claude Code worktree holding links unacknowledgeable. The recommended rewrite adds no lines to the tool.
- **F2** is a narrowing that A1 introduced without updating the documented contract, and it surfaces to the owner as a false reason.

F3 and F4 are text-only. No finding needs the author to re-survey conventions. With the second unit not yet wired, there are no consumers yet, so the impact is on the owner's first screens and on the second unit's wiring.
