Commit: d5079cdb

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (claude-workflows)
**Scope:** branch feat/first-open-host-tool at d5079cdb, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md, docs/working/research-2026-12-04-first-open-check-build.md, docs/working/research-2026-12-09-first-open-host-tool.md) plus the branch's commit messages (`git log refs/heads/main..HEAD --no-merges`)
**Checked:** 2026-12-09
**Total claims checked:** 35
**Summary:** 24 verified, 7 mostly accurate, 1 stale, 2 incorrect, 1 unverifiable

Replicate 1 of 3 (final confirming pass). Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`); no claim below matches a logged pattern (the logged count-claim patterns were checked against every count claim here: all counts hold).

Execution provenance: all executed runs below ran on 2026-12-09 between 22:31Z and 22:39Z; working files and captured output live in `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/fc1/` (abbreviated `$FC1` below). Runs:

| Run | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 300 bats test/cc-first-open.bats` | worktree | 0 (25/25 ok) | 22:31:48 | `$FC1/bats-head.txt` |
| E2 | same tests, tool replaced by `git show 90b2e60d:devcontainer-config/cc-first-open.sh` | `$FC1/old` | 1 (not ok 9, 10, 12, 14, 25) | 22:32:18 | `$FC1/bats-old-tool.txt` |
| E3 | `timeout 120 bats probe-case.bats` (case variants, ordinary checkout, interpreter-script shapes) | `$FC1` | 0 | 22:33:40 | `$FC1/probe-case-out.txt` |
| E4 | facc8648's `test/cc-first-open.bats` against main's devcontainer-config (no tool sourcing) | `$FC1/pre` | 1 (24/24 not ok) | 22:35:16 | `$FC1/bats-facc-tests-on-main.txt` |
| E5 | HEAD tests against HEAD tool with the fall-through arm's `FO_NCONF=$((FO_NCONF + 1));` removed (mutation) | `$FC1/mut` | 0 (25/25 ok) | 22:35:28 | `$FC1/bats-mut-fallthrough.txt` |
| E6 | `timeout 120 bats probe-nconf.bats` (what else counts; `$CLAUDE_PROJECT_DIR` spellings; `node node`) | `$FC1` | 0 | 22:37:02 | `$FC1/probe-nconf-out.txt` |
| E7 | `scripts/confine-tests.sh --probe`; `scripts/hermeticity-lint --root .` | worktree | 3; 0 | 22:37:35 | `$FC1/confine-probe.txt`, `$FC1/hermeticity.txt` |
| E8 | `timeout 60 bats probe-old-mcp.bats` (`.MCP.json` alone, 90b2e60d tool vs HEAD tool) | `$FC1` | 0 | 22:38:47 | `$FC1/probe-old-mcp-out.txt` |

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every tracked file at d5079cdb outside the tool, its tests and docs (launcher, install.sh PAYLOAD, cc-verify.sh, hooks, other tests, the bless's host_tool_files list); does not establish anything about installed copies on the owner's host.

`rg -n 'cc-first-open|fo_launch|fo_trust|FO_CLAUDE' --hidden -g '!docs/**' .`, filtered to drop the tool and `test/cc-first-open.bats`, returned no lines (paraphrased — no quote available because the claim covers absence of code (no matching grep results)). So `devcontainer-config/cc-isolated.sh`, `install.sh` (PAYLOAD), `cc-verify.sh`, `hooks/live-verify-gate.sh` and every other test leave the tool unnamed, and the bless (which hashes `host_tool_files()`) does not hash it.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`; repo-wide grep (no hits)

---

## Claim 2: "The second unit ... makes it a host tool (decision log row 71): installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing. Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md."

**Location:** `devcontainer-config/cc-first-open.sh:4-6`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that row 71 is the host-tool decision, that both design docs exist in docs/working/ and the first has a §5, and that facc8648's wiring does those three things; does not establish the second unit will be built that way.

`docs/decisions/log.md` row 71 reads "Host-only tools are their own trust category ... The bless hashes them into `host-tools.sha256` ... Each entry point checks the host tools it executes before sourcing them (`verify_host_tools` ...)". Both files exist; the 2026-12-03 doc has `## 5. The check, as one unit` (line 67). At facc8648, `cc-isolated.sh:752-756` reads `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then ... source "$CC_ISOLATED_DIR/cc-first-open.sh"`, and facc8648's `install.sh` PAYLOAD gains `cc-first-open.sh`.

**Evidence:** `docs/decisions/log.md:94`, `docs/working/research-2026-12-03-foreign-repo-first-open-check.md:67`, `git show facc8648:devcontainer-config/cc-isolated.sh` lines 752-756, `git diff 22e0d3bb facc8648 -- devcontainer-config/install.sh`

---

## Claim 3: "Settings are on when the checkout holds no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude (plain instruction files do not count)"

**Location:** `devcontainer-config/cc-first-open.sh:14-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `FO_NCONF` increment in `fo_scan`/`fo_linked` and the `FO_NCONF = 0` test in `fo_check`; does not establish which of these Claude Code itself loads.

`fo_check` turns settings on only when `FO_NCONF` is 0: `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi` (`cc-first-open.sh:313`). The increments are: a non-regular, non-directory match `FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)")` (`:253`), the settings/.mcp.json arm (`:258`), the skills/agents/commands/workflows/`.claude`-link arm (`:266`), `fo_linked` for a linked instruction file (`:217`), and the fall-through arm (`:282`). Three of these are outside the header's list:

- `:253` counts a device, FIFO or socket at **any** walked name, including advisory ones: E6 shows `.gitattributes` as a link to `/dev/null` gives `NCONF=1 BAD=1 STATE=off` with `BAD: .gitattributes (not a regular file)`, and a FIFO `.envrc` the same.
- `:217` counts a linked instruction file anywhere, not only under `.claude`: E6 "root CLAUDE.md is an in-checkout link: NCONF=1 BAD=0 STATE=off". The parenthetical "plain instruction files do not count" covers this only if "plain" is read as "not a link".
- `:282` counts any case variant the any-case walk matched (`.MCP.json`, `.Claude/...`; E3).

All three extra cases fail closed (settings stay off), so the conclusion "on only when nothing configurable is present" holds; the list is incomplete. Precise version: "... or link under .claude, a linked instruction file, a case variant of those names, or a walked path that is not a regular file".

**Evidence:** `devcontainer-config/cc-first-open.sh:217`, `:253`, `:258`, `:266`, `:282`, `:313`; E3 `$FC1/probe-case-out.txt`; E6 `$FC1/probe-nconf-out.txt`

---

## Claim 4: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tool's external function calls and where those are defined; does not establish that no other external command (jq, find, timeout, sha256sum) must be present.

`scan_vis() {` is defined at `devcontainer-config/cc-exit-scan.sh:1069`; `projects_dir() {` at `devcontainer-config/cc-isolated.sh:85`. The tool calls `printf '%s\n' "$s" | scan_vis` (`cc-first-open.sh:47`), `"$FO_JQ" . "$FO_WS/$f" 2>/dev/null | scan_vis` (`:336`), `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }` (`:305`) and `mkdir -p -- "$(projects_dir)"` (`:390`). No other undefined shell function is called (paraphrased — no quote available because the claim covers absence: every other `fo_*` name called is defined in the file).

**Evidence:** `devcontainer-config/cc-first-open.sh:47`, `:305`, `:336`, `:390`; `devcontainer-config/cc-exit-scan.sh:1069`; `devcontainer-config/cc-isolated.sh:85`

---

## Claim 5: "FO_MAX_READ ... # size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:25`
**Type:** Configuration / Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every read of a checkout file in `fo_scan` (walked files, then named scripts through `fo_rec`) and the screen's re-read of settings files already bounded; does not establish anything about a file that grows between the size check and the read (TOCTOU).

Every walked regular file is size-checked before any arm reads it: `elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then FO_ERR="$p is larger than FO_MAX_READ ($FO_MAX_READ)"; break; fi` (`:254-255`). Named scripts, which the walk does not match, are read only by `fo_rec`, which checks first: `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ] || { FO_ERR=...; return 1; }` (`:191`) before `sha256sum < "$r"` (`:192`). `fo_target` only resolves (`readlink -f`, `[ -f ]`, `:67-69`) and the install list only tests `[ -e ]` (`:289`). E1 case 15 ("a matched file over FO_MAX_READ is never read whole") passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:67-69`, `:191-192`, `:254-255`, `:289`; E1 `$FC1/bats-head.txt`

---

## Claim 6: "FO_TIMEOUT ... # seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two `timeout "$FO_TIMEOUT" find` walks, the `FO_END` deadline and every `fo_due` checkpoint; does not establish that a single slow read (one jq, awk, grep or sha256sum) is interrupted mid-file (it is not: checks sit between units).

Each walk runs under its own `timeout "$FO_TIMEOUT" find` (`:229`, `:238`). The read deadline is `FO_END=$((SECONDS + FO_TIMEOUT))` (`:247`), checked per file (`! fo_due || break`, `:250`), per record inside one settings/.mcp.json file (`! fo_due || break; case "$k" in`, `:166`), per named script (`for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done`, `:286`) and once at the end (`:291`). `fo_screen` (`:321-339`) calls no `fo_due`. E1 cases 12 and 13 (per file, last file, per record, per named script) pass; E2 shows case 12 fails on 90b2e60d's tool (the last-file overrun).

**Evidence:** `devcontainer-config/cc-first-open.sh:166`, `:229`, `:238`, `:247`, `:250`, `:286`, `:291`, `:321-339`; E1 `$FC1/bats-head.txt`; E2 `$FC1/bats-old-tool.txt`

---

## Claim 7: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none)."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_prog` for both callers (`fo_cmd` and the `.mcp.json` ARGV path); does not establish what an acknowledged script itself runs.

`if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then : elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then : else FO_BAD+=(...); return 0; fi` (`:78-83`, excerpt; function continues to `:86` — read: on success it appends to `FO_RUN` and `FO_NAMED`). E3: `.mcp.json` servers `node t/x.js` and `node ./x.js` are listed as `-> t/x.js` and `-> x.js`; `node x.js` is `BAD ... (not an in-checkout file, nor a reviewed interpreter running one)`. E1 case 10's `node inspect tools/srv.js` assertion passes and fails on 90b2e60d's tool (E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`; E1, E2, E3 `$FC1/probe-case-out.txt`

---

## Claim 8: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare) and plain or wholly double-quoted words are modelled"

**Location:** `devcontainer-config/cc-first-open.sh:89-90`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three substitutions and the per-word filter in `fo_cmd`; does not establish how Claude Code expands the variable.

The substitutions are `c="${c//\"\$CLAUDE_PROJECT_DIR\"/@R}"; c="${c//\$\{CLAUDE_PROJECT_DIR\}/@R}"; c="${c//\$CLAUDE_PROJECT_DIR/@R}"` (`:97`). The three named spellings are modelled, and a wholly double-quoted word holding the bare form (`"$CLAUDE_PROJECT_DIR/x.sh"`) is too (E6: `NCONF=1 BAD=0`). The spelling that is both quoted and braced, `"${CLAUDE_PROJECT_DIR}"/x.sh`, becomes `"@R"/x.sh`, which the word filter `[[ "$t" =~ [^A-Za-z0-9@._/+:,%=-] ]]` (`:103`) rejects: E6 prints `BAD: hook Stop (.claude/settings.json): "${CLAUDE_PROJECT_DIR}"/x.sh (shell syntax the check does not model)`. Fails closed; precise version: "quoted, braced or bare, but not quoted and braced together".

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`; E6 `$FC1/probe-nconf-out.txt`

---

## Claim 9: The anchoring reason goes to a relative path or an interpreter's script; the rest get the allowlist reason (the `t=` line and the condition after it)

**Location:** `devcontainer-config/cc-first-open.sh:109-114`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which FO_BAD reason each unanchored command gets ("only for a path with a slash or an interpreter's script"); does not establish the converse for degenerate shapes: `node node` (an interpreter whose script word is a bare interpreter name) gets the allowlist reason.

`t="${out[0]}"; [[ "$t" == */* || "$FO_INTERP" != *" $t "* ]] || t="${out[1]:-}"` (`:111`) picks the first word, or an interpreter's next word; the anchoring reason needs `[[ -n "$t" && "$t" != [-/@]* && "$t" != *://* && ( "$t" == */* || "$t" != "${out[0]}" ) ]]` (`:113`), so a bare non-interpreter word (`run.py`, `npx`, `echo`) and an option (`-e`) get the allowlist reason. E1 case 9 (`python3 run.py`, `./run.py`, `bash scripts/../run.py` anchoring; `run.py`, `npx some-tool`, `node -e 1`, `npx ./x.js`, URL, absolute path: allowlist) passes and fails on 90b2e60d's tool (E2: "wrong reason: npx some-tool"). Edge: E6 `node node` → `(not an in-checkout file, nor a reviewed interpreter running one)`, because `t == out[0]`.

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`; E1, E2, E6

---

## Claim 10: "an instruction file that is a link counts as configuration, so it is digested and one leaving the checkout cannot be acknowledged."

**Location:** `devcontainer-config/cc-first-open.sh:213-214`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_linked` and `fo_rec`'s escape check for links; does not establish what the linked file's content imports.

`[ -L "$FO_WS/$1" ] || return 0; FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true` (`:216-217`), and `fo_rec` records `FO_BAD+=("$1 (a link or path leaving the checkout)")` when `readlink -f` leaves `$FO_WSR` (`:189`). E1 case 22 passes; E6 shows an in-checkout root `CLAUDE.md` link counts (`NCONF=1 BAD=0`).

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `:215-218`; E1, E6

---

## Claim 11: "(another case of a settings file name: not modelled)" and "(matched by the walk, not modelled: another case of a configuration name?)" — when each is printed

**Location:** `devcontainer-config/cc-first-open.sh:267`, `:282`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which walked paths reach each message on a case-sensitive filesystem; does not establish behaviour on a case-insensitive one (not available here).

The walk matches with `-ipath`/`-iname` (`:229-235`) while the `case "/$p" in` arms (`:256-283`) are case-sensitive. A settings-name variant under an exact-case `.claude/` reaches the `*/.claude/*` arm, whose first test is `if [[ "/${p,,}" =~ /\.claude/settings(\.local)?\.json$ ]]; then FO_BAD+=("$p (another case of a settings file name: not modelled)")` (`:267`); an exact-case `settings.json` never gets there because the first arm (`:257`) takes it. A variant in the directory or `.mcp.json` name falls through to `:282`. E3: `.claude/settings.JSON` → the settings message; `.Claude/settings.json` and `.MCP.json` → the fall-through message. The fall-through is reached only by case variants: every exact-case walk predicate has its own arm (paraphrased — no quote available because the argument pairs each of the 20 find predicates at `:230-234` with the arm that takes it), and E3's ordinary checkout (settings, settings.local.json in a subdirectory, .mcp.json, a skill, rules, CLAUDE.md, CLAUDE.local.md, AGENTS.md, .gitattributes, .lfsconfig, .envrc, .vscode/tasks.json, .devcontainer, a .git inside `.claude/worktrees`) gives `NCONF=4 BAD=0`: no fall-through and no new refusal.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `:256-283`; E3 `$FC1/probe-case-out.txt`

---

## Claim 12: A2 caps: at most FO_SHOW matches per file kept, each cut to 500 bytes (the three greps)

**Location:** `devcontainer-config/cc-first-open.sh:274-279`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the import grep of instruction files, the .gitattributes grep and the .gitmodules/.lfsconfig grep; does not establish a cap on how much of the file grep reads (bounded by FO_MAX_READ, Claim 5), and the .gitmodules cap has no test.

`grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500` (`:275`), `grep -m "$FO_SHOW" -E '(^|[[:space:]])(-diff|binary)([[:space:]]|$)' ... | cut -c1-500` (`:277`), `grep -m "$FO_SHOW" -iE '^[[:space:]]*url[[:space:]]*=' ... | cut -c1-500` (`:279`). E1 case 25 checks 24 instruction entries (2 files + 2 + 20 imports), 20 `FO_HIDE` entries and a ≤520-byte entry (path prefix + 500); it fails on 90b2e60d's tool (E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:272-279`; `test/cc-first-open.bats:401-403`; E1, E2

---

## Claim 13: "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:291`
**Type:** Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the final deadline check and its observer (`fo_check`'s `[ -z "$FO_ERR" ] || return 0`, then `fo_launch`'s "check incomplete" line); does not establish detection of an overrun in the install-list loop after it (that loop only stats).

`fo_due` sets `FO_ERR` when `SECONDS` is past `FO_END` (`:221`); after the final call, `fo_check` returns early (`[ -z "$FO_ERR" ] || return 0`, `:312`) and `fo_launch` prints `Project settings: OFF for this session (check incomplete: ...)` (`:354-355`). E1 case 12's second half (the only settings file slow, so no later checkpoint) passes; it fails on 90b2e60d's tool, which ended `fo_scan` with `return 0` (E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:221`, `:286-291`, `:309-319`, `:354-357`; E1, E2

---

## Claim 14a: "Each step checked: ..." (fo_trust's write sequence)

**Location:** `devcontainer-config/cc-first-open.sh:389-392`
**Type:** Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mkdir/mktemp/printf/mv chain and its "Nothing recorded" path; does not establish atomicity across filesystems.

`if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp ...)" && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write ... Nothing recorded." >&2; return 1; fi` (`:390-393`). E1 case 18 calls it left of `||` with a read-only projects dir and passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:370-396`; E1

---

## Claim 14b: present-tense caller comments: "the launcher calls this left of `||`" (fo_trust), "called by the launch action before the container starts" (fo_launch), "FO_CLAUDE is read by cc-isolated.sh"

**Location:** `devcontainer-config/cc-first-open.sh:389`, `:341`, `:344`
**Type:** Architectural
**Verdict:** Stale
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the callers on main at d5079cdb and on facc8648; does not re-raise rubric A5 (acknowledged, override-log row 2026-12-09) and does not establish the second unit's wiring.

On facc8648 all three hold: `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` (cc-isolated.sh:887), `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` (:927, before `devcontainer up`), `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}" || rc=$?` (:1018). On this branch nothing calls them (Claim 1's grep). The header's line 3 says so, and research doc §9's last bullet lists these three comments for the second unit to re-check, so a reader of the whole file is not misled; one reading a function alone is.

**Evidence:** `devcontainer-config/cc-first-open.sh:3`, `:341`, `:344`, `:389`; `git show facc8648:devcontainer-config/cc-isolated.sh` lines 887, 927, 1018; `docs/working/research-2026-12-04-first-open-check-build.md:173`

---

## Claim 15: "Project settings: on (no settings file, .mcp.json, skill, subagent, command or workflow)."

**Location:** `devcontainer-config/cc-first-open.sh:351`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the owner-facing on-line against what keeps `FO_NCONF` at 0; does not establish wording preferences.

The line prints whenever `FO_STATE=on` with no digest, i.e. `FO_NCONF` was 0 (`:313`). Besides the six named kinds, a link under `.claude`, a linked instruction file, a non-regular walked path and a case variant also turn the line off (Claim 3; E3 "link under .claude: NCONF=1", E6). The header (`:15-16`) was extended with "or link under .claude"; this printed line was not. True whenever printed (nothing on the list is present); incomplete as a description of the condition.

**Evidence:** `devcontainer-config/cc-first-open.sh:313`, `:346-352`; E3, E6

---

## Claim 16a: FP-210: "config-file-name-matched-case-sensitively-so-a-variant-such-as-.MCP.json-read-as-no-configuration-and-settings-went-on"

**Location:** `docs/failure-patterns.md:352`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 90b2e60d's tool and HEAD's on a checkout holding only `.MCP.json`; does not establish the second half (Claim 16b).

E8: 90b2e60d's tool gives `NCONF=0 BAD=0 STATE=on`; HEAD's gives `NCONF=1 BAD=1 STATE=off`. The entry's `ref:` file exists.

**Evidence:** `docs/failure-patterns.md:352`; E8 `$FC1/probe-old-mcp-out.txt`

---

## Claim 16b: FP-210: "...while-a-case-insensitive-filesystem-loads-it"

**Location:** `docs/failure-patterns.md:352`
**Type:** Behavioral
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the author's own note; does not establish Claude Code's loader behaviour on any filesystem.

d33c68a1's message says so itself: "Notes: R1's premise (a case-insensitive filesystem loading a variant) is inferred, not run". Verifying it needs Claude Code on a case-insensitive filesystem (macOS default APFS, or a casefold ext4 directory), which this sandbox does not offer.

**Evidence:** `docs/failure-patterns.md:352`; `git show d33c68a1` (Notes line)

---

## Claim 17: "devcontainer-config/cc-isolated.sh (+19 / -8 against its merge base after the pass-3 fixes)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:65`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the numstat against 22e0d3bb, which `git merge-base refs/heads/main facc8648` returns; does not establish the line count of the second unit's eventual diff.

`git diff --numstat 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh` prints `19	8`.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:65`; numstat output

---

## Claim 18: "Relative paths stay acknowledgeable for `.mcp.json` stdio servers, which start once from the project root."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `.mcp.json` ARGV handling through `fo_prog` at HEAD; does not establish Claude Code's working directory for stdio servers.

Since d33c68a1 a relative path is acknowledgeable only with a slash: `[[ "${2:-}" == */* ]]` (`cc-first-open.sh:79`). E3: `node t/x.js` and `node ./x.js` are acknowledged; `node x.js` (the same root file) is refused with the allowlist reason. Fails closed; precise version: "Relative paths that contain a slash stay acknowledgeable ...". (A bare command word without a slash was already refused before d33c68a1.)

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:115`; `devcontainer-config/cc-first-open.sh:78-79`; E3

---

## Claim 19: §9 "Inert on main": nothing sources or runs it ... the bless does not hash it ... tests source cc-isolated.sh ... then the tool; the cases are otherwise as at facc8648, except the device-link case's `bash -c`

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:161`
**Type:** Architectural / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the inert claims (Claim 1's grep) and the test-file diff facc8648→90b2e60d; does not establish later test changes beyond "added cases" (25 at d33c68a1).

`git diff facc8648 90b2e60d -- test/cc-first-open.bats` changes only the header comment, adds `source "$CONFIG_SRC/cc-first-open.sh"` in setup, and changes the device-link case to `timeout 20 bash -c 'source "$1/cc-isolated.sh" && source "$1/cc-first-open.sh" && fo_launch "$2" pid123'`. E4 confirms the cases need the direct source on main.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:161`; `test/cc-first-open.bats:22-28`, `:269`; E4 `$FC1/bats-facc-tests-on-main.txt`

---

## Claim 20: §9 "What the second unit wires" (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`)

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-174`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against the diff (cc-isolated.sh, install.sh, hook, three test files, guide); does not establish that the list is all the second unit will need beyond facc8648.

The cc-isolated.sh diff adds `echo "cc-first-open.sh"` to the host list, `cc-first-open.sh` to both `verify_host_tools` calls (`--list` at :531 and launch at :752), `source "$CC_ISOLATED_DIR/cc-first-open.sh"` right after `source "$CC_ISOLATED_DIR/cc-exit-scan.sh"`, the usage lines `#   cc-isolated --trust-config DIGEST [WS]`, the `--trust-config)` parse arm, the `fo_trust` dispatch, `fo_launch` before `devcontainer up`, `claude "${FO_CLAUDE[@]}"`, the refusal text `refusing to launch, probe, register or acknowledge`, and `! compgen -G "$pd/*.profile"`. install.sh's PAYLOAD gains `cc-first-open.sh`; the hook's `host_tools` regex and header list gain it; `test/cc-verify.bats` copies it; `test/install-host.bats` lists it; `test/cc-isolated-functions.bats` adds the stub file, the five-name host pins, the `--list` refusal and `.first-open`-only cases, and launch cases; the guide adds "## Project settings: the first-open check".

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/cc-isolated-functions.bats test/cc-verify.bats test/install-host.bats guides/cc-isolated-usage.md`

---

## Claim 21: Failure-pattern grep "matched FP-029, 072, 073, 075, 118, 119, 120, 132, 144, 157, 164, 170, 178, 202, 205"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:8`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep at 90b2e60d's failure-patterns.md (before FP-210 was added); does not establish the relevance judgments.

Running the quoted pipeline on `git show 90b2e60d:docs/failure-patterns.md` returns exactly `FP-029 FP-072 FP-073 FP-075 FP-118 FP-119 FP-120 FP-132 FP-144 FP-157 FP-164 FP-170 FP-178 FP-202 FP-205`.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:8`; command run in the worktree (exit 0, 22:36Z; output quoted above in full)

---

## Claim 22: "tool (398 lines), its tests (388) ... the old branch's 13 rows ... all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`) ... `test/hooks/live-verify-gate.bats:396` pins"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:12-14`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sizes at facc8648, the override rows in 4d48214a, the 24-failure run and the pin's line; does not establish the hook pin's strength.

`git show facc8648:` sizes are 398 and 388; 4d48214a adds 13 `+|` rows to override-log.md and removes none; `git log 22e0d3bb..refs/heads/main -- hooks/live-verify-gate.sh` is empty. E4: 24 `not ok`, 23 `fo_launch: command not found`, and `not ok 2 FO_CLAUDE starts narrowed ...` on `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]`. `test/hooks/live-verify-gate.bats:396` is `@test "the hook's host_tools regex names exactly host_tool_files, no more" {`.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:12-14`; `test/hooks/live-verify-gate.bats:396`; E4

---

## Claim 23: Verification: confine-tests probe exit 3; hermeticity-lint passes, 140 files; "24 pass at 90b2e60d; 25 after the pass-1 fixes"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24-25`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe, the lint and this file's case count at HEAD; does not establish that the neighbour suites pass (not re-run here).

E7: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, exit 3; `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`, exit 0. `@test` counts: 24 at 90b2e60d, 25 at d33c68a1; E1 25/25 ok.

**Evidence:** E7 `$FC1/confine-probe.txt`, `$FC1/hermeticity.txt`; E1

---

## Claim 24: "Size: 791 changed code lines against main at 90b2e60d (cc-first-open.sh 399, test/cc-first-open.bats 392); 800 after the pass-1 fixes (396 and 404)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two code files' numstat (all other changed paths are docs); does not establish pr-prep step 1a's exclusion list beyond docs.

`git diff --numstat refs/heads/main...90b2e60d -- devcontainer-config test` prints `399 0` and `392 0`; at HEAD `396 0` and `404 0`.

**Evidence:** numstat outputs; `wc -l` 396/404 at HEAD

---

## Claim 25: "The trigger's condition holds (over 500 lines, no `docs/working/pre-mortem-*.md`)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`
**Type:** Reference
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 1c's script in `~/.claude/workflows/pr-prep.md` against this tree; does not assess the decision not to rerun.

Step 1c's check is `PREMORTEM_EXISTS=$(find docs/working -maxdepth 1 -name 'pre-mortem-*.md' -type f 2>/dev/null | head -1)`; `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` exists (added 2026-11-25, present at 90b2e60d), so the script as written would not fire. The prose ("no ... artifact exists for the branch") does fire, since that file belongs to another branch. Precise version: "no branch-scoped `docs/working/pre-mortem-*.md`". The over-500 half holds (diff total 8129 with docs/reviews).

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`; `~/.claude/workflows/pr-prep.md` step 1c; `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`

---

## Claim 26: "The walk now matches those names in any case; a variant counts as configuration and cannot be acknowledged; the walk's fall-through arm counts too"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:42`
**Type:** Behavioral
**Verdict:** Incorrect
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers variants in the subdirectory name below an exact-case `.claude/` (`Skills`, `AGENTS`, `Workflows`, `Commands`); the variants in the directory, settings or `.mcp.json` name are unacknowledgeable as stated (Claim 11).

The walk matches `-ipath '*/.claude/skills/*'`, `agents`, `commands`, `workflows` in any case (`:230-231`), but the case arm that takes `.claude/Workflows/w.js` is the generic `*/.claude/*` one (`:265`), whose tests are case-sensitive except the settings-name one: `elif [[ "/$p" == */.claude/workflows/* ]]; then FO_RUN+=(...)` (`:268`), then front matter and `!\`` (`:269-270`). None adds to `FO_BAD`. E3: `.claude/Workflows/w.js`, `.claude/Skills/s/SKILL.md` and `.claude/AGENTS/a.md` each give `NCONF=1 BAD=0 RUN=0 REC=1`: counted and digested, but acknowledgeable, and the workflow variant is not listed as "workflow script, runs when workflows are on" (the exact-case `.claude/workflows/w.js` is, E3). On a filesystem where Claude Code loads `.claude/Workflows/` as workflows, the owner would acknowledge a workflow script the screen does not name as one. Fix to the claim (or the code): "a variant of the `.claude` directory, a settings file or `.mcp.json` cannot be acknowledged; a variant subdirectory below `.claude/` is digested like its exact-case name, without the workflow label".

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `:265-271`; E3 `$FC1/probe-case-out.txt` (cases 1-4)

---

## Claim 27: A1, A2, A6 and C1 bullets of pass 1

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:43-45`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet's behaviour at HEAD (Claims 7, 9, 12, 13); does not re-verdict the A3-A7 doc corrections individually.

A1 = Claim 7, A2 = Claim 12, C1 = Claim 13, A6 = Claim 9; each passes at HEAD (E1) and its case fails on 90b2e60d's tool (E2: cases 10, 25, 12, 9).

**Evidence:** E1, E2

---

## Claim 28: "Each fix has a test that fails on 90b2e60d's tool"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-fix failing cases (E2) and one mutation of R1's fall-through part (E5); does not establish cover for every sub-change (the .gitmodules cap is also untested).

E2: cases 9 (A6), 10 (A1), 12 (C1), 14 (R1), 25 (A2) fail on 90b2e60d's tool, so each fix ID has a failing case. But R1's named sub-fix "the walk's fall-through arm counts too" — the change that makes a lone `.MCP.json` keep settings off (E8) — has none: with `FO_NCONF=$((FO_NCONF + 1));` removed from `:282`, all 25 cases pass (E5), because case 14's fixture also holds `.claude/Settings.json`, which counts through `:266`. Precise version: "each fix ID has a failing case; the fall-through counting is not pinned on its own".

**Evidence:** `devcontainer-config/cc-first-open.sh:282`; `test/cc-first-open.bats:243-248`; E2, E5 `$FC1/bats-mut-fallthrough.txt`, E8

---

## Claim 29: Test header: "not yet wired: tests source cc-isolated.sh (scan_vis, projects_dir), then the tool."

**Location:** `test/cc-first-open.bats:3-4`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers setup's source order; does not establish the shims' strictness.

`source "$CONFIG_SRC/cc-isolated.sh"` then `source "$CONFIG_SRC/cc-first-open.sh"` (`test/cc-first-open.bats:24-28`).

**Evidence:** `test/cc-first-open.bats:3-4`, `:24-28`

---

## Claim 30: Test name "a configuration name in another case is walked and cannot be acknowledged"

**Location:** `test/cc-first-open.bats:243`
**Type:** Behavioral
**Verdict:** Incorrect
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the name's general claim; the case's own three fixtures (`.Claude/skills/...`, `.MCP.json`, `.claude/Settings.json`) are unacknowledgeable as asserted.

Same evidence as Claim 26: `.claude/Skills/...`, `.claude/AGENTS/...` and `.claude/Workflows/...` are walked but acknowledgeable (E3). The name generalises from fixtures that do not include a variant subdirectory below an exact-case `.claude/`.

**Evidence:** `test/cc-first-open.bats:243-248`; E3

---

## Claim 31: d33c68a1: "Each fix has a case that fails against 90b2e60d's tool; 25 cases pass. Size: 800 code lines against main"

**Location:** commit d33c68a1 message
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three sentences; the R1 bullet's examples (".MCP.json, Settings.json, a .Claude directory ... cannot be acknowledged") are true for those examples (Claim 11), the broader reading is Claim 26.

25 cases pass (E1) and Size 800 holds (396 + 404 at d33c68a1). "Each fix has a case" carries the same gap as Claim 28: the R1 bullet's "and the walk's fall-through arm counts too" has no failing case (E5).

**Evidence:** `git log -1 d33c68a1`; E1, E2, E5

---

## Claim 32: 90b2e60d / 4d48214a messages: "the 24 cases are otherwise unchanged and pass ... (399 lines)"; "files copied unchanged"; "override-log rows are appended after main's newer rows; nothing else in that file changes"

**Location:** commit 90b2e60d and 4d48214a messages
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte equality with facc8648 of every file 4d48214a adds except override-log.md, and that file's diff; does not re-run 90b2e60d's suite (24 at that commit per the research doc).

Every path 4d48214a touches except `docs/reviews/override-log.md` equals facc8648's (`git diff --quiet facc8648 4d48214a -- <f>` succeeds for each); override-log gains 13 rows and loses none. 90b2e60d's tool is 399 lines and its test diff is setup plus the device-link `bash -c` (Claim 19).

**Evidence:** `git diff --name-only 4d48214a~1 4d48214a`; per-file `git diff --quiet` results

---

## Claim 33: eb704fa3: "The pass-1 fix shortened the second research doc's name to a fragment that is not a path ... Size: 800"

**Location:** commit eb704fa3 message
**Type:** Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header line before and after; does not establish the lite review's other output.

d33c68a1's header read `# Design: docs/working/research-2026-12-03-foreign-repo-first-open-check.md §5, -12-04-first-open-check-build.md.`; HEAD's reads `# Design, in docs/working/: research-2026-12-03-foreign-repo-first-open-check.md §5, research-2026-12-04-first-open-check-build.md.` (`cc-first-open.sh:6`), both of which exist. Size is unchanged at 800.

**Evidence:** `git diff 90b2e60d d33c68a1 -- devcontainer-config/cc-first-open.sh`; `devcontainer-config/cc-first-open.sh:6`

---

## Claims Requiring Attention

### Incorrect
- **Claim 26** (`docs/working/research-2026-12-09-first-open-host-tool.md:42`): "a variant counts as configuration and cannot be acknowledged" is false for subdirectory variants below an exact-case `.claude/` (`.claude/Workflows/`, `Skills/`, `AGENTS/`): counted and digested but acknowledgeable, and a `Workflows` script is not labelled as a workflow. Narrow the claim, or make the `*/.claude/*` arm refuse a name whose lowercase form differs from its own (fails closed).
- **Claim 30** (`test/cc-first-open.bats:243`): the test name makes the same general claim; its fixtures omit a subdirectory variant.

### Stale
- **Claim 14b** (`devcontainer-config/cc-first-open.sh:341`, `:344`, `:389`): the present-tense caller comments are true of facc8648's wiring, not of main; disclosed by the header and listed in §9 (rubric A5, acknowledged).

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-first-open.sh:14-16`): the "settings on" list omits non-regular walked paths at any name (a `/dev/null` link `.gitattributes`), linked instruction files outside `.claude`, and case variants; all fail closed.
- **Claim 8** (`devcontainer-config/cc-first-open.sh:89-90`): `"${CLAUDE_PROJECT_DIR}"` (quoted and braced together) is not modelled.
- **Claim 15** (`devcontainer-config/cc-first-open.sh:351`): the printed on-line omits "link under .claude" (and the other counters) that the header now names.
- **Claim 18** (`docs/working/research-2026-12-04-first-open-check-build.md:115`): since A1, only relative `.mcp.json` script paths with a slash are acknowledgeable (`node x.js` is refused).
- **Claim 25** (`docs/working/research-2026-12-09-first-open-host-tool.md:30`): a `docs/working/pre-mortem-*.md` exists (another branch's), so step 1c's script as written would not fire; say "no branch-scoped".
- **Claim 28** (`docs/working/research-2026-12-09-first-open-host-tool.md:47`) and **Claim 31** (commit d33c68a1): R1's fall-through counting has no failing case; removing it leaves 25/25 green (E5).

### Unverifiable
- **Claim 16b** (`docs/failure-patterns.md:352`): that Claude Code loads a case variant on a case-insensitive filesystem needs a run on one (macOS APFS or a casefold directory).

## Escalations

- `devcontainer-config/cc-first-open.sh:265-270` — **security-reviewer**: R1's fix leaves subdirectory case variants under an exact-case `.claude/` (`.claude/Workflows/x.js`, `.claude/Skills/...`, `.claude/Agents/...`) acknowledgeable, and a `Workflows` script never appears in the "Runs as a command" group, so on a case-insensitive filesystem an acknowledged digest can cover a workflow script the screen did not name as one (E3). Not covered by the 2026-12-09 override rows as far as their titles show (the "screen does not name every digested file" row concerns skills without a shell line, not the R1 variant path); assess whether R1 is complete. A fail-closed fix that refuses any `*/.claude/*` path whose subdirectory differs from its lowercase form is about one line in the 396-line tool.
- `test/cc-first-open.bats:243-248` — **orchestrator / test-strategy**: no case pins R1's fall-through `FO_NCONF` increment on its own (E5 mutation survives); a lone `.MCP.json` fixture would (E8 shows the behaviour differs).

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved at the output path below, structured per the code-fact-check skill, with `Commit: d5079cdb` as its first line.
- Answered: yes — all ten brief items checked; 35 claim sections (33 numbers, two split), 23 with executed evidence.
- Out of scope: docs/reviews copies (context only); the neighbour suites (cc-isolated-functions, live-verify-gate, install-host) were not re-run since this branch does not change them; Claude Code's own case handling (no case-insensitive filesystem here).
- Escalate: the R1 subdirectory-variant gap (security-reviewer) and the unpinned fall-through increment (orchestrator), as in Escalations.
- Decisions I made: rated the caller comments Stale (true at facc8648, false on main) rather than Incorrect, given the header and A5; did not update hallucination-patterns.md (no fabricated symbol, and the brief forbids tracked edits beyond this report).
