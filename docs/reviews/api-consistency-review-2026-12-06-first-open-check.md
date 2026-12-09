Commit: 6f46d46a

# API Consistency Review — feat/first-open-check (review-fix loop pass 2)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (10 files changed), public surface only: the `--trust-config` action and usage text, the `projects/<id>.first-open` record, the launch's printed lines, the `FO_*` env knobs, the host-tool lists, and the guide section.
**Date:** 2026-12-06
**Based on:** the Stage-1 code-fact-check (k=1, pass 2, at 6f46d46a), Claims Requiring Attention (`fc-summary.md` in the review scratch directory)

## Baseline Conventions

- **Action flags** (`devcontainer-config/cc-isolated.sh:8-26`, `main()` at `:794-830`): bare verb or noun flags (`--bless`, `--register`, `--probe-only`, `--list`) set `action`. One trailing optional workspace is written `[WS]` in the header and `[REPO]` in the guide table (`guides/cc-isolated-usage.md:25-33`). A flag that takes a value (`--profile`) checks it at parse time: a missing value, a `#…` value (a pasted note) or a `-…` value (a swallowed flag) exits 2 *with the usage text* (`:806-817`, `arg_usage_error` at `:775-781`).
- **A flag's word reappears in its output and its state.** `--register … --profile X` writes `projects/<id>.profile`, and `--list` prints "registered projects"/"EGRESS". `--bless` leads to "blessed config", "re-bless" and `bless_cmd`. In this launcher "config" means the boundary devcontainer config ("blessed config", `--override-config`, `config_dir`, "Boundary config").
- **Exit status** (`:33-47`): 0 success, 1 error, 2 bad usage.
- **Host state** lives under `config_dir()/projects/`, and before this branch that directory held only `*.profile` files. Those files are hashed into the bless (`enforcement_files`, `:136-161`) and listed by `--list` (`list_projects`, `:549-560`). install.sh never clobbers the directory (`install.sh:581-583`).
- **Env knobs** have a `CC_`/`CLAUDE_DEVC_` prefix that maps onto an unprefixed internal variable: `FIREWALL_LOCK_WAIT="${CC_FIREWALL_LOCK_WAIT:-600}"` (`init-firewall.sh:449`), `ROOT="${CC_VERIFY_ROOT:-…}"` (`cc-verify.sh:27`), `CC_PUSH_CLONES_DIR` (`cc-push.sh:471`, documented in `guides/cc-isolated-usage.md:317`), `CLAUDE_DEVC_CONFIG_DIR`.
- **Printed hints** give the exact command, with the workspace passed through `printf %q`, on stdout: `NOTE: … To grant that: cc-isolated --register $(printf %q "$ws") --profile …` (`:895-897`), and `rebuild_hint` (`:590`).
- **Host-tool lists** appear in `host_tool_files()`, install.sh `PAYLOAD`, the live-verify-gate `host_tools` regex, tests, and prose in the guides, README and gate header.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--trust-config DIGEST [WS]` | CLI action flag | `--bless`, `--register`, `--probe-only [WS]` | `devcontainer-config/cc-isolated.sh:8-26,797-802` | Inconsistent. Its verb is "trust", but every printed line and the guide say "acknowledge". "config" already means the boundary config. The neighbours' word reappears in their output and state (F2). |
| `DIGEST` value of `--trust-config` | CLI parameter | `--profile VALUE` | `cc-isolated.sh:803-817` | Inconsistent. It is checked late and exits 2 without the usage text, where `--profile` is checked at parse time with usage (F4). |
| `[WS]` / `[REPO]` placeholder | usage text | `--probe-only [WS]` (header), `--probe-only [REPO]` (guide) | `cc-isolated.sh:17`, `guides/cc-isolated-usage.md:29` | Consistent. |
| `projects/<project-id>.first-open` | host state file | `projects/<project-id>.profile` | `cc-isolated.sh:408,487,555-556` | Inconsistent. The suffix is named for the check, while `.profile` is named for its flag. It is the first non-`.profile` file in `projects/`, and `--list` breaks on it (F1, F2). |
| `projects/.first-open.XXXXXX` | temp file | none, because `register_project` writes in place | `cc-isolated.sh:486-487` | New pattern (atomic write). Fine. |
| `Project settings: on (…)` / `Project settings: OFF …` | printed status line | `NOTE: … unregistered`, `Boundary self-probe passed (…)`, `cc-push: CHANGED` | `cc-isolated.sh:739,895,546` | Consistent. Upper case marks the alarming state, as `CHANGED`/`BOUNDARY` do. |
| `Digest: <64hex>`, the `cc-isolated --trust-config <digest> <%q ws>` hint | printed hint | the `--register` hint, `rebuild_hint` | `cc-isolated.sh:897,590` | Consistent: an exact command with the workspace `%q`-quoted, on stdout. |
| `FO_MAX_DEPTH`, `FO_MAX_FILES`, `FO_MAX_BYTES`, `FO_TIMEOUT`, `FO_JQ` | env knobs | `CC_FIREWALL_LOCK_WAIT`, `CC_VERIFY_ROOT`, `CC_PUSH_CLONES_DIR`, `CLAUDE_DEVC_CONFIG_DIR` | `init-firewall.sh:45-46,448-449,673`, `cc-verify.sh:27`, `cc-push.sh:471` | Inconsistent. They have no `CC_` prefix and share their names with internal variables. They are undocumented, yet the error lines print them (F3). |
| `cc-first-open.sh` | host-tool file | `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-verify.sh` | `devcontainer-config/cc-*.sh` | Consistent `cc-<noun>.sh` name, appended at the end of each machine list. Several prose lists are not updated (F5). |
| `fo_*` functions, `FO_*` globals | sourced-library namespace | `scan_*` (cc-exit-scan.sh), `gitdir_*` (cc-gitdir.sh) | `devcontainer-config/cc-exit-scan.sh`, `cc-gitdir.sh` | Consistent: a short per-library prefix. |

## Findings

#### F1. `cc-isolated --list` prints an error and a garbage `*` row when `projects/` holds only `.first-open` records

**Severity:** Inconsistent
**Location:** `devcontainer-config/cc-isolated.sh:549-560` (`list_projects`, unchanged), triggered by `devcontainer-config/cc-first-open.sh:282,365-368`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** the owner running `--list` on the host. The output must say either "No projects registered" or list real rows, and never a shell error.

Evidence (verbatim, `list_projects`):
```
  if [ ! -d "$pd" ] || [ -z "$(ls -A "$pd" 2>/dev/null)" ]; then
    echo "No projects registered (all run with the base egress profile)."
    return 0
  fi
  printf '%-14s  %s\n' "PROJECT-ID" "EGRESS (base + …)"
  for f in "$pd"/*.profile; do
    pid="$(basename "$f" .profile)"
    printf '%-14s  %s\n' "$pid" "$(tr -d '[:space:]' < "$f")"
  done
```
Reproduced against the branch's `cc-isolated.sh --list`, with `CLAUDE_DEVC_CONFIG_DIR` pointed at a scratch dir whose `projects/` held one `0123456789ab.first-open` file:
```
PROJECT-ID      EGRESS (base + …)
…/cc-isolated.sh: line 557: …/cfg/projects/*.profile: No such file or directory
*               
```
Before this branch, `projects/` held only `.profile` files, so "non-empty" meant "has a profile". The branch is the first to write a second kind of file there. The common case is an unregistered checkout whose settings the owner acknowledged, and in that case it produces this output in place of "No projects registered". `--list` also never shows which projects carry an acknowledgement, so the new state has a writer (`--trust-config`) but no reader in the listing action.

**Recommendation:** in `list_projects`, test for a `*.profile` match, not a non-empty directory, or skip unmatched globs as `enforcement_files` does (`[ ! -e "$f" ] ||`). Optionally add an "acknowledged" column read from `<id>.first-open`. Add a `--list` test with only a `.first-open` present.

#### F2. One concept, four names: `--trust-config`, "acknowledge", "Project settings", `.first-open`

**Severity:** Inconsistent
**Location:** `devcontainer-config/cc-isolated.sh:22-24,802-803`; `devcontainer-config/cc-first-open.sh:282,327,342-343,369-370`; `guides/cc-isolated-usage.md:30,224,254-263`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** the owner reading the launch screen, who must recognise the printed command, the record file and the guide section as the same thing without a lookup.

Precedent: a flag's word recurs in its output and its state file. `--register … --profile` writes `projects/<id>.profile`, and `--list` heads its rows with "registered" and "EGRESS"; `--bless` leads to "blessed config"/"re-bless" (`devcontainer-config/cc-isolated.sh:408,487,549-560,8-21`). In this launcher "config" means the boundary devcontainer config (`config_dir`, "blessed config", `--override-config`, `cc-isolated.sh:84-86,618,923`).

Evidence (verbatim): the flag is `--trust-config) … action="trust"`. The screen and guide say `To turn them on from the next launch, after reading the above:`, `Acknowledged $FO_DIGEST for …`, `**Acknowledging.** After reading the screen, run the command it printed` and `Changed since your last acknowledgement of this checkout.` The record is `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }`. The status line reads `Project settings: OFF for this session`.

A reader looking for "acknowledge" in `--help` finds nothing, and a reader who sees `--trust-config` in a pasted command can read it as trusting the *blessed* config, which is the existing meaning of "config" here. Every other action's word recurs in what it prints and writes.

**Recommendation:** pick one word and use it in the flag, the screen and the file suffix, for example `--acknowledge DIGEST [WS]` writing `<id>.acknowledged`, or keep `--trust-config` and say "trust" on the screen. Avoid bare "config" in the flag, since it names a different object here.

#### F3. The `FO_*` env knobs break the `CC_`-prefix knob convention and are undocumented, though their names are printed

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:20-24`; printed at `:113,220-227`; `guides/cc-isolated-usage.md:280-283`
**Move:** 2 (naming), 3 (documentation)
**Confidence:** High
**Legibility-target:** the owner who sees `check incomplete: more than FO_MAX_FILES (5000) matching files` and needs to know whether, and how, to raise it.

Precedent: `<INTERNAL>="${CC_<INTERNAL>:-default}"` used in `devcontainer-config/init-firewall.sh:45-46,448-449,624-625,668-673`, `devcontainer-config/cc-verify.sh:27`, `devcontainer-config/cc-push.sh:471` (and `CLAUDE_DEVC_CONFIG_DIR`, `cc-isolated.sh:85`).

Evidence (verbatim):
```
FO_MAX_DEPTH="${FO_MAX_DEPTH:-40}"      # directory levels the walk reads
FO_MAX_FILES="${FO_MAX_FILES:-5000}"    # matching files
FO_MAX_BYTES="${FO_MAX_BYTES:-1048576}" # size of one settings or .mcp.json file
FO_TIMEOUT="${FO_TIMEOUT:-60}"          # seconds for each walk
FO_JQ="${FO_JQ:-jq}"
```
The guide states only fixed values ("more than 5,000 matching files, deeper than 40 levels, either walk over 60 s"), but the launch's own error lines name the knobs (`FO_ERR="more than FO_MAX_FILES ($FO_MAX_FILES) matching files"`). The knob names are unprefixed and the same as the internal variables, unlike every other host knob, and they sit in the same `FO_` namespace as internal state (`FO_STATE`, `FO_DIGEST`). The only users found are tests (`test/cc-first-open.bats:175-179,212`).

**Recommendation:** either rename them to `CC_FIRST_OPEN_MAX_FILES` and the like, mapped onto the internal `FO_*`, and list them in the guide's "What turns settings off again" paragraph, or, if they are test-only seams, say so in the code comment and keep their names out of the printed lines.

#### F4. The `--trust-config` value is validated late, and its bad-usage exit prints no usage text

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:802-803,887`; `devcontainer-config/cc-first-open.sh:351`
**Move:** 4 (error consistency)
**Confidence:** High
**Legibility-target:** an owner who mistypes or partly pastes the printed command.

Precedent: a value-taking flag refuses a missing, `#…` or `-…` value at parse time through `arg_usage_error`/`pasted_note_error`, which print `usage >&2` and exit 2 (`devcontainer-config/cc-isolated.sh:775-788,803-817`).

Evidence (verbatim):
```
      --trust-config) [ $# -ge 2 ] || arg_usage_error "--trust-config needs the digest a launch printed."
                    action="trust"; fo_digest="$2"; shift 2 ;;
```
```
  [[ "$3" =~ ^[0-9a-f]{64}$ ]] || { echo "ERROR: --trust-config needs the 64-hex digest the launch printed." >&2; return 2; }
```
The missing-value case matches the precedent. A wrong value does not: `cc-isolated --trust-config --bless` or `--trust-config ~/repo` (digest omitted) swallows the next word. The run then passes the host-tool gate, the devcontainer-CLI check and `resolve_workspace` before it fails, and it exits 2 without the usage text that every other exit 2 prints. `--trust-config '#'` is not reported as a pasted note, as `--profile '#'` is.

**Recommendation:** validate `^[0-9a-f]{64}$` (and the `#`/`-` cases) in the `--trust-config` parse arm through `arg_usage_error`, so the exit-2 contract and its output match `--profile`. `fo_trust` can keep its check as a backstop.

#### F5. The prose lists of host tools and of what the launcher checks were not updated for `cc-first-open.sh`

**Severity:** Minor
**Location:** `hooks/live-verify-gate.sh:23`; `guides/cc-isolated-usage.md:4,1051,1162`; `guides/devcontainer-setup.md:296-306`; `devcontainer-config/cc-isolated.sh:845` (message text)
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** a maintainer committing a change to `cc-first-open.sh`, who must learn from the gate header and guide that it needs `Host-tool-tested:`; an owner decoding the host-tool-check error.

Precedent: the host tools are enumerated in prose wherever the machine lists are, in `hooks/live-verify-gate.sh:23`, `guides/cc-isolated-usage.md:1051` and `guides/devcontainer-setup.md:296-306`.

Evidence (verbatim):
- `hooks/live-verify-gate.sh:23`: `# HOST TOOLS (decision log row 71). cc-exit-scan.sh, cc-gitdir.sh, cc-push.sh, cc-verify.sh`. The regex in the same file, at `:124`, now includes `cc-first-open\.sh`.
- `guides/cc-isolated-usage.md:1051`: ``(`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`) carry `Host-tool-tested:` ``
- `guides/cc-isolated-usage.md:1162`: ``A host tool (`cc-exit-scan.sh` or `cc-gitdir.sh`) changed since the last bless``. The launcher now also checks `cc-first-open.sh` (`cc-isolated.sh:752`).
- `guides/devcontainer-setup.md:305`: ``The launcher checks `cc-exit-scan.sh` and `cc-gitdir.sh`.``
- `guides/cc-isolated-usage.md:4` (the freshness `Relevant paths:` field) does not list `devcontainer-config/cc-first-open.sh`, although the guide now documents it.
- `cc-isolated.sh:845`: `refusing to launch, probe or register`. The same gate now also refuses `--trust-config`.

The machine lists (install `PAYLOAD`, `host_tool_files`, the gate regex, the bats pins) are all updated and consistently append the new file at the end. Only the human-facing lists lag. The fact-check's Claim 36 already notes older drift of this kind.

**Recommendation:** add `cc-first-open.sh` to each prose list and to `Relevant paths:`, and add "or acknowledge" to the refusal message, or reword it as "refusing every action but --bless and --list".

#### F6. Printed lines and guide text claim more than the code does (carried from the fact-check)

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:328`; `guides/cc-isolated-usage.md:233-235,269-272,82-84`
**Move:** 3 (documentation drift; builds on the fact-check verdicts, not re-verified)
**Confidence:** Medium (resting on the fact-check)
**Legibility-target:** the owner deciding whether to acknowledge, who relies on the screen and the guide being exact about what is and is not modelled.

Evidence (verbatim):
- On line: `echo "Project settings: on (the checkout holds no .claude/ configuration or .mcp.json)."`. Fact-check Claim 9 (Mostly Accurate) finds the line printed for a checkout that does hold `.claude/rules/` or `.claude/CLAUDE.md`.
- Guide: `or a front-matter `hooks:`/`mcpServers:` key in a skill or subagent, in any YAML spelling, that the check does not model`. Fact-check Claim 7 (Incorrect) finds `"hooks":`, a quoted key continued across lines, and `? hooks` missed.
- Guide: `run in an empty temp directory, which holds no project settings to load`. Fact-check Claim 25b (Incorrect).
- Guide step 3, "Then the **first-open check**…". Fact-check Claim 26: the check runs before the not-verified note and the baseline.

These are consumer-contract statements, on the screen the owner reads before acknowledging and in the guide that defines the action.

**Recommendation:** narrow the on line to "no project configuration that runs (only instruction files)". Narrow "any YAML spelling", or refuse front matter that cannot be parsed. Correct the headless sentence and the step-3 order, as the fact-check's fixes propose.

#### F7. Acknowledgement records sit beside boundary-hashed `.profile` files under a different integrity contract, and nothing says so

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:282,365-368`; `devcontainer-config/cc-isolated.sh:140-161`; `devcontainer-config/install.sh:581-583`; `guides/devcontainer-setup.md:292`
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** a maintainer reasoning about which host-state files the bless protects.

Evidence (verbatim): `cc-isolated.sh:141-144`: `The per-project .profile files are included deliberately: … a profile file appearing by any other route is caught at the next launch.` `install.sh:581`: `# projects/ holds per-project egress registrations and is host-owned state`. A `<id>.first-open` written by any host process is honoured with no bless involvement (`fo_check`, `cc-first-open.sh:293-294`).

Leaving the acknowledgement out of the bless is defensible, since it is per-checkout owner state and not boundary config. But the directory's two documented descriptions now cover only one of its two kinds of file, and a reader who knows that `projects/*` is checked against the bless will assume the same of `.first-open`.

**Recommendation:** add one line to the `enforcement_files` comment and to `install.sh:581` naming `*.first-open` as deliberately unhashed owner state, and say why.

## What Looks Good

- The action fits the launcher's shape: it sets `action`, takes the same single optional workspace (`[WS]` in the header, `[REPO]` in the guide, matching `--probe-only`), and has a row in the guide's command table and a header entry in the established two-line format.
- Exit codes follow the documented 0/1/2 contract: a bad digest gives 2, an incomplete check, a refusal or a stale digest gives 1, and "Nothing to acknowledge" gives 0. Errors go to stderr with an `ERROR:` prefix and "Nothing recorded." Success goes to stdout.
- The printed acknowledge command follows the `--register` hint and `rebuild_hint` pattern: the exact command, with the workspace `printf %q`-quoted, ready to paste.
- The record write is safer than its sibling `register_project` (mktemp plus `mv -f`), it reuses `projects_dir()`/`project_id`, and the withdrawal command it prints is `%q`-quoted.
- The host-tool machine lists are updated in lockstep (install `PAYLOAD`, `host_tool_files`, the gate regex, the bats pins in `cc-isolated-functions.bats`, `install-host.bats` and `cc-verify.bats`), each appending at the end, so the order-pinned tests read naturally.
- Every string taken from the checkout goes through `fo_vis`/`scan_vis`, which reuses the exit scan's escaping convention rather than adding a new one.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `--list` errors and prints a `*` row when `projects/` holds only `.first-open` files; acknowledgements are never listed | Inconsistent | `cc-isolated.sh:549-560` | High |
| 2 | One concept named `--trust-config` / "acknowledge" / "Project settings" / `.first-open`; "config" collides with the blessed config | Inconsistent | `cc-isolated.sh:802`, `cc-first-open.sh:282,342-370` | Medium |
| 3 | `FO_*` env knobs lack the `CC_` prefix, are undocumented and are printed in errors | Minor | `cc-first-open.sh:20-24` | High |
| 4 | The digest is validated late; its exit 2 prints no usage, unlike `--profile` | Minor | `cc-isolated.sh:802-803`, `cc-first-open.sh:351` | High |
| 5 | Prose host-tool lists, the refusal message and `Relevant paths:` omit `cc-first-open.sh` | Minor | `live-verify-gate.sh:23`, `cc-isolated-usage.md:4,1051,1162`, `devcontainer-setup.md:305` | High |
| 6 | The on line and guide overstate coverage (fact-check Claims 7, 9, 25b, 26) | Minor | `cc-first-open.sh:328`, `cc-isolated-usage.md:233-235,269-272` | Medium |
| 7 | `.first-open` is unhashed beside hashed `.profile`; the `projects/` descriptions don't say so | Informational | `cc-isolated.sh:140-161`, `install.sh:581` | Medium |

## Overall Assessment

The new action mostly follows cc-isolated's conventions: its usage-text shape, its exit codes, its stderr error style, the paste-ready printed command and the host-tool machine lists all match their siblings. The one real contract regression is F1. Writing a second kind of file into `projects/` breaks `--list`, an existing action, for the most common acknowledged-but-unregistered checkout. It is a two-line fix plus a test. F2 is the main naming issue: the flag, the screen, the record and the guide use four words for one thing, and "config" collides with the launcher's established meaning. Renaming is cheapest now, before any owner has `.first-open` files or the command in shell history. F3 to F7 are documentation and convention fixes that can be made in place. None suggests the author skipped the surrounding conventions.

## Goal-Alignment Note

The PR's goal is that a foreign checkout's project configuration does not load until the owner has read and acknowledged exactly what it holds, recorded outside the checkout. This review touches that goal at two points. F2 and F6 bear on whether the owner understands what they are acknowledging: the screen, the command and the guide should use one vocabulary and claim only what is modelled. F1 bears on whether the owner can see the acknowledgement state afterwards. None of the findings weakens the fail-closed default, the digest re-check at acknowledgement time, or where the record is stored. Security properties of the matcher (front-matter spellings, `@` imports) belong to the fact-check and security lanes and are only cross-referenced here (F6).
