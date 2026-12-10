Commit: 3b73e745

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-09-first-open-host-tool)
**Scope:** branch feat/first-open-host-tool at 3b73e745 vs main (`git diff refs/heads/main...HEAD -- . ':!docs/reviews'`), plus rubric rows A17, A18, C17, C19, C21 and commit 3b73e745's message; replicate 2 of 3, pass 6 (final confirming pass)
**Checked:** 2026-12-09 (probes ran 2026-12-10T02:20-02:27Z)
**Total claims checked:** 46
**Summary:** 39 verified, 5 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 entries). Every count claim below (test tallies, line counts, file counts) was re-measured rather than read, per the "test tally from a combined count" entries; none matched a logged pattern.

Captured output for every executed claim is under `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc2/logs/` (named per claim; the probe scripts are beside it in `fc2/`). Line numbers are those of the files at 3b73e745 (the shared block's diff line minus 26 for `cc-first-open.sh`).

Execution summary (cwd in brackets; all exit 0 unless stated):
- `timeout 600 bats test/cc-first-open.bats` [worktree] at 02:19Z: `1..25`, all ok, exit 0 → `logs/bats-default.txt`
- the same under `env -u LC_ALL -u LANG -u LC_CTYPE` plus each of `LC_ALL=C`, `LC_ALL=C.UTF-8`, `LANG=C.UTF-8` [worktree] at 02:22:37Z: `1..25` and no `not ok` line in each → `logs/bats-locales.txt` (the per-run status was lost to the calling zsh's `PIPESTATUS`; the plan line and the absence of `not ok` are the evidence)
- `locale-probe.sh` (PATH shims for find, grep, awk, jq, timeout, tr that log `LC_ALL`/`LANG`, then `fo_launch` on a checkout with a hook, run under `env -i` with LANG only and with LC_ALL set but not exported) [fc2/probe1] at 02:20:20Z → `logs/locale-probe2.txt` (an earlier run without an exported PATH, `logs/locale-probe.txt`, logged no find because `timeout` searched the default PATH)
- `header-probe.sh` (26 one-file checkouts through `fo_check`) [fc2/probe2] at 02:21:16Z → `logs/header-probe.txt`
- `scripts/hermeticity-lint --root .` [worktree] at 02:22:06Z → `logs/hermeticity-lint.txt`; `scripts/confine-tests.sh --probe` exit 3 → `logs/confine-probe.txt`
- `fo_check /workspace` read-only, record dir in scratch [fc2/probe3] at 02:22:28Z, /workspace at 08a8cd08 → `logs/owner-scan.txt`
- the walk's find expression alone on /workspace under `LC_ALL=C` and `LC_ALL=C.UTF-8`, twice each [/workspace] at 02:26:13Z → `logs/walk-timing.txt`
- `misc-probe.sh` (fo_cmd shapes, front-matter tags, a fo_rec record) [fc2/probe5] at 02:26:36Z → `logs/misc-probe.txt`
- `fo_check` on a lone `.MCP.json` with 90b2e60d's tool and HEAD's [fc2/probe4] → `logs/fp210.txt`
- `source_lines_ok` extracted from `cc-verify.sh`, run on `cc-first-open.sh` → `logs/source-lines.txt` (`rc=0`)

---

## Claim 1: "to be sourced by cc-isolated.sh from the directory it is installed in; not run on its own. It defines functions and defaults."

**Location:** `devcontainer-config/cc-first-open.sh:1-2`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the file's top level holds only `FO_*` default assignments and function definitions; does not establish that cc-isolated.sh sources it (it does not yet: Claim 2).

The top level is assignments such as `FO_MAX_DEPTH="${FO_MAX_DEPTH:-40}"` (`cc-first-open.sh:22`) and `FO_CLAUDE=(--setting-sources user)` (`:40`) and `name() {` blocks to `:397` (paraphrased — no quote available because the claim covers the absence of any top-level command across the whole file; read in full).

**Evidence:** `devcontainer-config/cc-first-open.sh:1-397`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every non-docs file on main and on the branch; does not establish anything about the test suite, which sources the tool by design (`test/cc-first-open.bats:28`, `:235`, `:268`), nor about other branches.

`git grep -n -e cc-first-open -e fo_launch -e FO_CLAUDE -e fo_trust refs/heads/main -- ':!docs'` prints nothing. On the branch the only non-docs hits are the tool itself and `test/cc-first-open.bats`. Main's PAYLOAD is `PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)` (`devcontainer-config/install.sh:121`), and `host_tool_files()` lists `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh` (`devcontainer-config/cc-isolated.sh:212-216`). The branch changes neither file (`git diff --name-only refs/heads/main...HEAD`).

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:212-217`, `test/cc-first-open.bats:28`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "The second unit (Q-435 [3]; research doc §9) makes it a host tool (decision log row 71): installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing."

**Location:** `devcontainer-config/cc-first-open.sh:3-5`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wiring as built at facc8648 and decision log row 71's existence; does not establish what the second unit will build.

At facc8648 PAYLOAD gains `cc-first-open.sh`, `host_tool_files()` gains `echo "cc-first-open.sh"` (which the bless hashes), and the launcher runs `verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh` before `source "$CC_ISOLATED_DIR/cc-first-open.sh"` (`git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh`). `docs/decisions/log.md:94` is row 71, "Host-only tools are their own trust category".

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/`, `docs/decisions/log.md:94`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "Off: claude starts with `--setting-sources user`, which drops the project's settings files (...), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and in every subagent it starts (probed on Claude Code 2.1.336 ...)"

**Location:** `devcontainer-config/cc-first-open.sh:10-14`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the tool sets `FO_CLAUDE=(--setting-sources user)` when off; does not establish Claude Code's handling of the flag, which needs a live Claude Code session.

The code side holds: `FO_CLAUDE=(--setting-sources user)` (`cc-first-open.sh:347`) and it is emptied only under `if [ "$FO_STATE" = on ]` (`:349-350`). What Claude Code drops under the flag rests on the 12-04 research doc's §1 probe table (paraphrased — no quote available because the behaviour is Claude Code's, outside this repository; no probe was rerun).

**Evidence:** `devcontainer-config/cc-first-open.sh:347-350`, `docs/working/research-2026-12-04-first-open-check-build.md` §1
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5a: "Settings are on when fo_scan counts nothing (its walk and case arms are the list: settings files, .mcp.json, skills, subagents, commands and workflows in any case or spelling, links under .claude, linked instruction files ... all count)"

**Location:** `devcontainer-config/cc-first-open.sh:14-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named kind as a lone file through `fo_check`, and that on requires `FO_NCONF = 0`; does not establish that the list is complete (the sentence says the arms are the list: `.claude/AGENTS.md`, `.claude/CLAUDE.local.md`, a worktree's `CLAUDE.md` under `.claude/`, and non-ASCII names under `.claude/` outside its rules count too), nor which names Claude Code loads on a case-insensitive filesystem.

`fo_check` sets on only through `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi` (`cc-first-open.sh:314`) or an acknowledged digest (`:318`). The walk matches `-ipath '*/.claude/settings.json'`, the four directories by `-ipath`, links by `\( -iname .claude -o -ipath '*/.claude/*' \) -type l`, `-iname '.mcp.j*on'` and `-ipath '*/.claude/*[! -~]*'` (`:229-233`); every arm that receives them adds to `FO_NCONF` (`:258`, `:266`, `:283`; `fo_linked` at `:217`). The probe (`logs/header-probe.txt`, exit 0) gives `state=off nconf=1` for `.claude/settings.json`, `.mcp.json`, `.Mcp.Json`, `.CLAUDE/settings.json`, `.claude/commands/c.md`, `.claude/AGENTS/a.md`, `.claude/workflows/w.js`, `link .claude -> dir` and `CLAUDE.md link in checkout`; test 15 covers `.Claude/skills/`, `ſkills`, `Workflows`, `.mcp.jſon` (`logs/bats-default.txt`, ok 15).

**Evidence:** `devcontainer-config/cc-first-open.sh:224-292`, `:308-320`, `logs/header-probe.txt`, `logs/bats-default.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5b: "... and non-regular files all count"

**Location:** `devcontainer-config/cc-first-open.sh:16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers walked paths that exist and are neither a regular file nor a directory (devices, FIFOs, sockets, links to them); does not establish counting for a dangling link at an advisory name, which is not counted.

The test is `if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then FO_NCONF=$((FO_NCONF + 1))` (`cc-first-open.sh:252-253`, excerpt ends :253; enclosing loop continues to :285 — read). `-e` is false for a dangling link, so a dangling `.envrc` or `.gitattributes` falls to its advisory arm uncounted: the probe prints `dangling .envrc link state=on nconf=0` and `dangling .gitattributes link state=on nconf=0`, while `fifo .gitattributes` and `fifo .claude/skills/f` give `state=off nconf=1 bad=1` (`logs/header-probe.txt`). A dangling link at a configuration name (`CLAUDE.md`, under `.claude/`) is counted through its own arm. Precise version: "existing non-regular files the walk reaches count". Low stakes: the uncounted cases are advisory names Claude Code does not load.

**Evidence:** `devcontainer-config/cc-first-open.sh:252-255`, `logs/header-probe.txt`
**Legibility-target:** for-author

---

## Claim 6: "instruction files (unless linked, or under .claude outside its rules) and imports that may leave the checkout are listed, not gated."

**Location:** `devcontainer-config/cc-first-open.sh:19`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how each instruction-file name is routed by fo_scan's case arms; does not establish whether gating `.claude/CLAUDE.md` would be the better design.

The exception "under .claude outside its rules" takes in `.claude/CLAUDE.md`, yet that file shares the rules arm and is listed, not counted:

```bash
# devcontainer-config/cc-first-open.sh:264
      */.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p" ;;
```

The probe prints `.claude/CLAUDE.md state=on nconf=0 bad=0 instr=1` beside `.claude/AGENTS.md state=off nconf=1` and `.claude/CLAUDE.local.md state=off nconf=1` (`logs/header-probe.txt`). So `.claude/CLAUDE.md`, the most common instruction file under `.claude/`, is listed and not gated, against the clause; a reader trusting it would expect that file to keep settings off. The clause entered in this pass's fix (`git diff 1fd5b8e8 3b73e745`: `(unless linked)` became `(unless linked, or under .claude outside its rules)`); pass 4's reading of the earlier text named "its rules and CLAUDE.md". Precise version: "unless linked, or under .claude other than its rules and its own CLAUDE.md". Two near misses the clause does not claim either way: `.claude/Rules/r.md` and `.claude/claude.md` are neither walked nor listed (`instr=0`), because `-path '*/.claude/rules/*'` and `-name CLAUDE.md` match case-sensitively (`:232-233`).

**Evidence:** `devcontainer-config/cc-first-open.sh:232-233`, `:264-273`, `logs/header-probe.txt`
**Legibility-target:** for-author

---

## Claim 7: FO_* default comments: "directory levels the walk reads", "matching files", "size of one settings or .mcp.json file", "size of any checkout file the check reads", "seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:22-27`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each variable's every use in the file; does not establish that the 60 s and 64 MiB values suit a large checkout.

`find . -maxdepth "$FO_MAX_DEPTH"` and the depth walk `find . -mindepth "$((FO_MAX_DEPTH + 1))"` (`:229`, `:238`); `[ "$(tr -cd '\0' < "$list" | wc -c)" -gt "$FO_MAX_FILES" ]` (`:242`); `-gt "$FO_MAX_BYTES"` in `fo_jq` (`:122`); `FO_MAX_READ` at each walked file (`:254`) and in `fo_rec` (`:191`); `timeout "$FO_TIMEOUT"` on both walks, then `FO_END=$((SECONDS + FO_TIMEOUT))` (`:247`) checked by `fo_due` per walked file (`:250`), per record (`:166`), per named script (`:287`) and once more (`:292`); `fo_screen` (`:322-340`) calls no `fo_due`. Tests 11-14 and 16 pass (`logs/bats-default.txt`).

**Evidence:** `devcontainer-config/cc-first-open.sh:22-27`, `:122`, `:191`, `:229-247`, `:287-292`, `logs/bats-default.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "Project env keys that may be acknowledged ... Padded with spaces for whole-word matching."

**Location:** `devcontainer-config/cc-first-open.sh:29-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that env keys are matched whole-word against FO_ENV_OK; does not establish the semantic claim that none of the listed keys changes what a command resolves to (Claude Code and tool semantics).

`def on($list; $w): $list | split(" ") | any(.==$w);` with `select(on($envok; .) | not)` for settings `env` and MCP `env` (`:128`, `:142`, `:153`): exact-word comparison. Test 7 refuses `PATH` and `NODE_OPTIONS` and accepts `BASH_DEFAULT_TIMEOUT_MS`.

**Evidence:** `devcontainer-config/cc-first-open.sh:128-144`, `:147-156`, `test/cc-first-open.bats:97-116`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "Anything not here, in FO_HELPERS, or one of hooks, statusLine, env, enabledPlugins and extraKnownMarketplaces is unmodelled."

**Location:** `devcontainer-config/cc-first-open.sh:33-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the settings jq program's key dispatch; does not establish that every FO_INERT key is inert in Claude Code.

The chain ends `else ["BAD","settings key "+$k+" (not on the reviewed list)",""] end end'` (`:144`) after the `on($inert; $k)`, `hooks`, `statusLine`, `on($helpers; $k)`, `env` and plugin arms (`:130-143`).

**Evidence:** `devcontainer-config/cc-first-open.sh:128-144`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "FO_CLAUDE=(--setting-sources user) # narrowed until fo_launch widens it"

**Location:** `devcontainer-config/cc-first-open.sh:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tool's own assignments to FO_CLAUDE; does not establish what a caller does with it.

The only other assignments are in `fo_launch`: `FO_CLAUDE=(--setting-sources user)` then `FO_CLAUDE=()` under `FO_STATE = on` (`:347-350`). Test 2 passes (`logs/bats-default.txt`, ok 2).

**Evidence:** `devcontainer-config/cc-first-open.sh:40`, `:346-369`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "fo_vis STRING: one visible line. Backslash, newline and CR are escaped first ...; scan_vis then turns other non-printing bytes into '?'."

**Location:** `devcontainer-config/cc-first-open.sh:42-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_vis and scan_vis; does not establish that every printed value passes through fo_vis (`fo_screen`'s jq print goes through `scan_vis` alone, `:337`).

`s="${s//\\/\\\\}"; s="${s//$'\n'/\\n}"; s="${s//$'\r'/\\r}"` (`:46`), then `scan_vis`, which is `LC_ALL=C tr -c '[:print:]\n' '?'` (`devcontainer-config/cc-exit-scan.sh:1069-1071`). Test 24 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:44-48`, `devcontainer-config/cc-exit-scan.sh:1069-1071`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "fo_target ROOT TOKEN: set FO_T to the checkout-relative path of the regular file TOKEN names, resolved from ROOT ...; return 1 when it is not one inside the checkout. @R stands for $CLAUDE_PROJECT_DIR, /workspace/ for the container's mount point."

**Location:** `devcontainer-config/cc-first-open.sh:55-58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four case arms and the resolution checks; does not establish that $CLAUDE_PROJECT_DIR equals ROOT for a nested settings file in Claude Code.

`@R/*) p="${1:+$1/}${t#@R/}"`, `/workspace/*) p="${t#/workspace/}"`, `/*|@*|-*|'') return 1`, then `readlink -f`, `case "$r" in "$FO_WSR"/*)`, `[ -f "$r" ] || return 1`, `FO_T="${r#"$FO_WSR"/}"` (`:59-71`). The misc probe resolves `$CLAUDE_PROJECT_DIR/x/y.sh` to `x/y.sh` (`logs/misc-probe.txt`).

**Evidence:** `devcontainer-config/cc-first-open.sh:59-71`, `logs/misc-probe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none). Everything else is in FO_BAD."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_prog's two acceptance branches; does not establish what an acknowledged script itself runs (stated residual).

`if [[ "${1:-}" == */* ]] && fo_target ...; elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; else FO_BAD+=(...)` (`:77-82`). Test 10's `node inspect tools/srv.js` case prints the refusal (`logs/bats-default.txt`, ok 10).

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled ... A literal @ is refused ... and so is a first word holding ="

**Location:** `devcontainer-config/cc-first-open.sh:88-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the spellings named; does not establish every shell construct a hook might use.

Misc probe (`logs/misc-probe.txt`): `"${CLAUDE_PROJECT_DIR}"/x/y.sh` → `(shell syntax the check does not model)`; `"${CLAUDE_PROJECT_DIR}/x/y.sh"`, `$CLAUDE_PROJECT_DIR/x/y.sh` and `bash "$CLAUDE_PROJECT_DIR"/x/y.sh` → `-> x/y.sh`; `sh -c "$CLAUDE_PROJECT_DIR"/x/y.sh` → refused. The `@` and `=` refusals are `:96` and `:100`; test 19 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`, `logs/misc-probe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "only a script anchored at the project root resolves to the file digested."

**Location:** `devcontainer-config/cc-first-open.sh:109-110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that fo_cmd accepts only `@R/` or `/workspace/` scripts; does not establish Claude Code's cwd behaviour for hooks (needs a live session).

`if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then ... return 0; fi` (`:112-114`). Test 9 passes, including `./run.py` and `bash scripts/../run.py` refused.

**Evidence:** `devcontainer-config/cc-first-open.sh:109-115`, `test/cc-first-open.bats:134-155`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "Never a jq `.` followed by a blank after `|`, `(`, `;`, `{` or a word such as if/then/else: cc-verify.sh's source_lines_ok reads it as a dot source."

**Location:** `devcontainer-config/cc-first-open.sh:124-125`
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file as it stands; does not establish that source_lines_ok is applied to it (only once wired).

`source_lines_ok` matches `(^|[\;\&\|\{\(\!\`]|then|do|else|if|elif|...)[[:space:]]*(...)?(source|\.)[[:space:]]` (`devcontainer-config/cc-verify.sh:59`). Running the function on `cc-first-open.sh` returns `rc=0` (`logs/source-lines.txt`).

**Evidence:** `devcontainer-config/cc-verify.sh:43-68`, `logs/source-lines.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "Whole output to a file first, so a jq that fails partway is an error, never a shorter list of records (H2)."

**Location:** `devcontainer-config/cc-first-open.sh:158-159`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the modelling jq call; the per-server ARGV parse refuses on zero arguments (`:173`), not on a nonzero status.

`if ! "$FO_JQ" -j ... > "$recs" 2>/dev/null; then rm -f "$recs"; FO_ERR="jq could not read $f"; return 1; fi` (`:161-164`), and the caller `fo_jq ... || break` (`:261-262`). Test 20 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:160-182`, `logs/bats-default.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "Claude Code expands ${VAR} in .mcp.json command and args: unmodelled."

**Location:** `devcontainer-config/cc-first-open.sh:174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that any `$` or `@` in an MCP argv is refused; does not establish Claude Code's expansion rule.

`if [[ "${a[*]}" == *[\$@]* ]]; then FO_BAD+=(...); continue; fi` (`:175`); test 19's `${X:-evil}` case passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:174-176`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "fo_rec PATH: a digest record — path, executable bit and content hash — for a checkout-relative path that must resolve to a regular file inside the checkout."

**Location:** `devcontainer-config/cc-first-open.sh:184-185`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the record's fields and the resolution checks; does not establish digest stability across hosts.

The record has four fields, the resolved target included: `printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"` (`:195`). A link `x/l.sh -> y.sh` gives `REC: x/l.sh	x/y.sh	-	73cb…` (`logs/misc-probe.txt`). Precise version: "path, resolved target, executable bit and content hash". The resolution checks hold as stated (`:188-190`).

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`, `logs/misc-probe.txt`
**Legibility-target:** for-author

---

## Claim 20: "fo_frontmatter_runs FILE: true when FILE's front matter (between the first two --- lines) names hooks or mcpServers ... as a plain, quoted or tagged key (indented, a blank before the colon, in a flow mapping, CRLF or a byte-order mark). A line that could spell a key some other way ... counts"

**Location:** `devcontainer-config/cc-first-open.sh:199-204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed spellings and tags; does not establish coverage of every YAML spelling (the comment does not claim it).

Test 21's 13 shapes pass; the misc probe finds `!!str hooks: x` and `!<tag:yaml.org,2002:str> mcpServers: x`, and not `hooks:` after the closing `---` (`logs/misc-probe.txt`). The awk `exit` in a rule runs END, whose `exit !found` sets the status consistently (`:206-210`).

**Evidence:** `devcontainer-config/cc-first-open.sh:205-211`, `logs/misc-probe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "fo_linked PATH: an instruction file that is a link counts as configuration, so it is digested and one leaving the checkout cannot be acknowledged."

**Location:** `devcontainer-config/cc-first-open.sh:213-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rules, `.claude/CLAUDE.md`, `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md` arms; does not cover a link at a name the walk does not match.

`[ -L "$FO_WS/$1" ] || return 0; FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true` (`:216-217`). Test 22 passes; the probe gives `CLAUDE.md link in checkout state=off nconf=1` (`logs/header-probe.txt`).

**Evidence:** `devcontainer-config/cc-first-open.sh:215-218`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "fo_due: true, with FO_ERR set, once the check has failed or the reads are past FO_END."

**Location:** `devcontainer-config/cc-first-open.sh:220`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function; FO_END empty means no deadline.

`[ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-...}"; [ -n "$FO_ERR" ]` (`:221`). Tests 12-13 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:221`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "local -x LC_ALL=C # exported: find's folding and ranges, ${p,,}, grep, awk and jq ignore the host's locale"

**Location:** `devcontainer-config/cc-first-open.sh:226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every child fo_scan and the functions it calls start (find through timeout, grep, awk, jq, tr) and bash's own `${p,,}` inside fo_scan; does not extend to children after fo_scan returns: `fo_screen`'s `jq .` and `awk` (`:337-338`) run under the caller's locale, which no comment claims otherwise (`fo_check`'s `sort` carries its own `LC_ALL=C`, `:315`).

With shims logging `LC_ALL`, a `fo_launch` under `env -i LANG=C.UTF-8` logs `find LC_ALL=C` (both walks), `grep`, `awk` (front matter) and `jq LC_ALL=C` (fo_jq), then `jq LC_ALL=<unset>` and `awk LC_ALL=<unset>` from fo_screen. After return, `declare -p LC_ALL` reports `not found` (LANG-only case) and `declare -- LC_ALL="C.UTF-8"` (set, unexported, as before) in the other case. Bash's own folding follows the local: `${x,,}` of `ÉſK` is `Éſk` inside a `local -x LC_ALL=C` function and `éſk` before and after (`logs/locale-probe2.txt`, exit 0 both cases).

**Evidence:** `devcontainer-config/cc-first-open.sh:224-293`, `logs/locale-probe2.txt`, `logs/locale-probe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:251`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers walked paths and named scripts (`fo_target`/`fo_rec` test `-f`); `FO_INSTALL` only tests `-e`, which reads nothing.

`continue` before any arm (`:252-253`); test 17 passes under `timeout 20`.

**Evidence:** `devcontainer-config/cc-first-open.sh:251-255`, `logs/bats-default.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: "@ imports that may resolve outside the checkout: named, never read."

**Location:** `devcontainer-config/cc-first-open.sh:274`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `@~`, `@/` and `@…../` imports, capped at FO_SHOW; an in-checkout import is neither listed nor read.

`grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' ... | head -n "$FO_SHOW" | cut -c1-500` (`:276`), only appended to FO_INSTR. Test 25 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:273-276`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "fo_launch WS PID: called by the launch action before the container starts" / "FO_CLAUDE is read by cc-isolated.sh" / "the launcher calls this left of `||`, where errexit is off."

**Location:** `devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the callers on this branch and at facc8648; not a new finding (rubric A5, acknowledged, with §9's to-do to recheck at wiring).

No caller exists on this branch (Claim 2); the header's "NOT YET WIRED" qualifies these present-tense lines. At facc8648 all three hold: `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` before `devcontainer up`, `claude "${FO_CLAUDE[@]}"`, and `fo_trust "$ws" "$pid" "$fo_digest" || trc=$?` (`git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh`).

**Evidence:** `devcontainer-config/cc-first-open.sh:342-345`, `:390`, facc8648 `devcontainer-config/cc-isolated.sh:926-927`, `:974-979`
**Legibility-target:** for-author

---

## Claim 27: "it starts narrowed, and only a completed check widens it."

**Location:** `devcontainer-config/cc-first-open.sh:343-344`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_launch and fo_check; on also requires FO_BAD empty when FO_NCONF > 0, and every FO_BAD entry comes with a count.

`FO_STATE=on` is set only after `[ -z "$FO_ERR" ] || return 0` (`:313-318`). Every `FO_BAD+=` in fo_scan sits on a counted path (`:253`, `:266-268`, `:283`, fo_linked, fo_jq after `:258`), so on with `FO_NCONF = 0` never carries a refusal. Tests 1, 11, 20 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:308-320`, `:346-354`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude)."

**Location:** `devcontainer-config/cc-first-open.sh:352`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers truth of the printed line when FO_NCONF is 0 (each named kind would have counted); it names fewer kinds than are absent (rubric C21, won't-fix).

Printed only in the `FO_DIGEST` empty branch, which follows `FO_NCONF = 0` (`:314`, `:351-352`). Test 1 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:351-352`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: "fo_trust WS PID DIGEST: record an acknowledgement, only of the digest the checkout has now and only when everything in it is modelled."

**Location:** `devcontainer-config/cc-first-open.sh:371-372`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal order and the write path; does not establish protection against a concurrent writer between the check and the `mv`.

Recomputes with `fo_check`, refuses on FO_ERR, on any FO_BAD and on `"$3" != "$FO_DIGEST"`, then writes via `mktemp` and `mv -f` with each step checked (`:375-397`). Tests 4, 5, 7 and 18 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:373-397`, `logs/bats-default.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: FP-210 "config-file-name-matched-case-sensitively-so-a-variant-such-as-.MCP.json-read-as-no-configuration-and-settings-went-on-while-a-case-insensitive-filesystem-loads-it cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-12-09-first-open-host-tool.md"

**Location:** `docs/failure-patterns.md:352`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the before/after behaviour, the cause/fix vocabulary and the ref; does not establish that Claude Code loads `.MCP.json` on a case-insensitive filesystem.

90b2e60d's tool on a lone `.MCP.json` gives `state=on nconf=0`; HEAD's gives `state=off nconf=1 bad=1` (`logs/fp210.txt`). `guard-misses-subject` and `fail-closed` are defined vocabulary (`docs/failure-patterns.md:61`, `:88`); the ref file exists and records R1.

**Evidence:** `docs/failure-patterns.md:61`, `:88`, `:352`, `logs/fp210.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: Rubric A17: the pass-4 pin was not exported, so find, grep, awk and jq followed the host's locale; "a UTF-8 walk is about twice as slow"; Fixed: `local -x LC_ALL=C`

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:39`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pre-fix line, the fix, and the walk's relative speed on this sandbox; does not establish the dotless-i failure (no tr_TR locale; marked inferred) or the reviewer's exact seconds.

1fd5b8e8 had `local list err rc p d deep LC_ALL=C` (`git show 1fd5b8e8:devcontainer-config/cc-first-open.sh:226`); HEAD has `local -x` (Claim 23). The walk alone on /workspace: `LC_ALL=C` 1477 ms and 835 ms, `LC_ALL=C.UTF-8` 3950 ms and 3918 ms, 204 matches each (`logs/walk-timing.txt`): at least twice as slow.

**Evidence:** `devcontainer-config/cc-first-open.sh:226`, `logs/walk-timing.txt`, `logs/locale-probe2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 32: Rubric A18: "Fixed (pass-5 fix): the header names the walk and arms as the list; the instruction clause names the exception."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:40`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row's finding (verified: `.claude/AGENTS.md` and `.claude/CLAUDE.local.md` counted, `.claude/rules/café.md` not, `logs/header-probe.txt`) and its fix status.

The finding holds and the first half of the fix holds (Claim 5a). The exception the clause names, "under .claude outside its rules", also covers `.claude/CLAUDE.md`, which is listed, not counted (Claim 6). Precise version: "the instruction clause names the exception, except `.claude/CLAUDE.md`".

**Evidence:** `devcontainer-config/cc-first-open.sh:19`, `:264`, `logs/header-probe.txt`
**Legibility-target:** for-author

---

## Claim 33: Rubric C17: "one lead, 'another case or spelling of a configuration name'; the generic arm adds the non-ASCII clause, so two texts remain"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two FO_BAD texts for case and spelling variants; does not cover other refusal texts.

`(another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)` (`cc-first-open.sh:268`) and `(another case or spelling of a configuration name: not modelled)` (`:283`).

**Evidence:** `devcontainer-config/cc-first-open.sh:268`, `:283`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 34: Rubric C19: "`fo_scan` pinned `LC_ALL=C`, but not exported until the pass-5 fix (A17)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the locale part of the row; the §9 bullet half is Claim 36.

bee9faa8 has no `LC_ALL` in fo_scan; 1fd5b8e8 adds the unexported local; 3b73e745 exports it (`git show <rev>:devcontainer-config/cc-first-open.sh | rg LC_ALL`).

**Evidence:** `devcontainer-config/cc-first-open.sh:226`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: Rubric C21: "The printed 'on' line names fewer kinds than the header; `python3 run.py "$CLAUDE_PROJECT_DIR"/x` gets the allowlist reason; ... test 12 is load-sensitive"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the on-line comparison and the python3 reason; does not establish load sensitivity of test 12 (it passed in all four runs here).

The probe prints `python3 run.py "$CLAUDE_PROJECT_DIR"/x (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)` (`logs/misc-probe.txt`); the on line (`:352`) omits linked instruction files and non-regular files the header names.

**Evidence:** `devcontainer-config/cc-first-open.sh:112-114`, `:352`, `logs/misc-probe.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 36: 12-04 doc §9 "What the second unit wires (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`)": cc-isolated.sh (+19 / -8) with the listed items; install.sh PAYLOAD; the hook's `host_tools` and header list; the three test files; the guide section and refusal row; "facc8648 adds no `--trust-config` case"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-175`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against the facc8648 diff; does not establish that the list is all the second unit will need.

`git diff --numstat 22e0d3bb facc8648` gives `19 8 devcontainer-config/cc-isolated.sh`, `1 1 install.sh`, `3 3 hooks/live-verify-gate.sh`, `45 7 test/cc-isolated-functions.bats`, `1 1` each for `test/cc-verify.bats` and `test/install-host.bats`, `90 5 guides/cc-isolated-usage.md`. The cc-isolated.sh diff holds every listed item: `host_tool_files`, both `verify_host_tools` calls, the source after `cc-exit-scan.sh`, usage, `--trust-config` parsing and dispatch to `fo_trust`, `fo_launch` (facc8648 `:927`) before `devcontainer up` (`:974`, `:979`), `claude "${FO_CLAUDE[@]}"`, "acknowledge" in the refusal, `compgen -G "$pd/*.profile"`. The guide has `## Project settings: the first-open check` (`:223`) and the refusal row naming the three tools (`:1170`). `rg -c trust-config` over the cc-isolated-functions diff is 0.

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/`, facc8648 `guides/cc-isolated-usage.md:223`, `:1170`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 37: "`scripts/confine-tests.sh --probe` exit 3: 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.' So the gate is `bats` plus `scripts/hermeticity-lint --root .` (passes, 140 files)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at 02:22Z; does not establish confinement on a host.

`confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, `exit 3`; `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`, exit 0 (cwd worktree).

**Evidence:** `logs/confine-probe.txt`, `logs/hermeticity-lint.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 38: "`test/cc-first-open.bats` (24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 90b2e60d and d33c68a1 (`grep -c '^@test'`: 24, 25) and the pass at HEAD; the 90b2e60d pass itself was not rerun.

HEAD: `1..25`, all ok, exit 0 (`logs/bats-default.txt`, 02:19Z, cwd worktree).

**Evidence:** `logs/bats-default.txt`, `test/cc-first-open.bats`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 39: "Size: 791 changed code lines against main at 90b2e60d (399, 392); 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep step 1a's numstat count against the merge base; does not include docs.

Step 1a's command at HEAD: `397 0 devcontainer-config/cc-first-open.sh`, `403 0 test/cc-first-open.bats`, total `800`. Against b716675e: 90b2e60d `399`/`392`, d33c68a1 `396`/`404`.

**Evidence:** `git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ...`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 40: "the owner's checkout scans as before (34 counted, none refused)" / "still scans as 34 counted, none refused"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:53`, `:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers /workspace at 08a8cd08 at 02:22Z (time-varying input: the owner's checkout); does not establish the count at earlier passes.

`state=off nconf=34 bad=0 err= secs=4` (`logs/owner-scan.txt`, cwd fc2/probe3, exit 0).

**Evidence:** `logs/owner-scan.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 41: Pass-4 bullet: "`fo_scan` runs with `LC_ALL=C`, so the byte ranges and `${p,,}` do not depend on the host's locale; the suite passes under `C` and `C.UTF-8`."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD; at 1fd5b8e8 it held for bash's own ranges and `${p,,}` but not find's (the pass-5 bullet, `:69`, records that correction).

Claim 23's probe and the three-locale bats run (`logs/bats-locales.txt`).

**Evidence:** `logs/locale-probe2.txt`, `logs/bats-locales.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 42: Pass-5 bullet: "The pass-4 locale pin was not exported (`local LC_ALL=C`) ... Now `local -x LC_ALL=C`. On a UTF-8 host this also halves the walk's time (performance: 5.0-5.8 s to 3.4 s on the owner's checkout under bfs)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:69`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the before/after code and the direction and rough size of the speed-up on the walk alone; does not reproduce the reviewer's whole-check seconds, nor the dotless-i inference.

As Claims 31 and 34; the walk alone ran 2.7-4.7 times faster under `LC_ALL=C` here (`logs/walk-timing.txt`).

**Evidence:** `devcontainer-config/cc-first-open.sh:226`, `logs/walk-timing.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 43: "it now points at the walk and case arms as the list and names what counts without claiming the list is complete. The instruction-file clause names the exception."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:70`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 32.

The first sentence holds (Claim 5a); the exception named overreaches to `.claude/CLAUDE.md` (Claim 6).

**Evidence:** `devcontainer-config/cc-first-open.sh:19`, `:264`, `logs/header-probe.txt`
**Legibility-target:** for-author

---

## Claim 44: "Two refusal texts remain, sharing their lead (rubric C17 said one); the record is corrected."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:71`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** As Claim 33.

See Claim 33 (`cc-first-open.sh:268`, `:283`).

**Evidence:** `devcontainer-config/cc-first-open.sh:268`, `:283`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:64`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 45: Commit 3b73e745: "a find shim logs LC_ALL=C under a LANG-only environment, and the caller's LC_ALL is unset again after the call"; "25 cases pass under LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8 alone; the owner's checkout still scans as 34 counted, none refused"; "Size: 800 code lines against main"

**Location:** `git log -1 3b73e745` (commit message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated measurement, reproduced; does not establish behaviour under GNU find (this sandbox's find is bfs 4.1.1).

`find LC_ALL=C LANG=C.UTF-8` and `declare: LC_ALL: not found` after the call (`logs/locale-probe2.txt`); `1..25` with no `not ok` under each locale (`logs/bats-locales.txt`); `nconf=34 bad=0` (`logs/owner-scan.txt`); `800` (Claim 39).

**Evidence:** `logs/locale-probe2.txt`, `logs/bats-locales.txt`, `logs/owner-scan.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 6** (`devcontainer-config/cc-first-open.sh:19`): "under .claude outside its rules" includes `.claude/CLAUDE.md`, which shares the rules arm (`:264`) and is listed, not counted (probe: `state=on nconf=0`). Say "other than its rules and its own CLAUDE.md". Introduced in 3b73e745.

### Stale
- none

### Mostly Accurate
- **Claim 5b** (`devcontainer-config/cc-first-open.sh:16`): "non-regular files all count": a dangling link at an advisory name (`.envrc`, `.gitattributes`) is not counted (`-e` false); "existing non-regular files the walk reaches".
- **Claim 19** (`devcontainer-config/cc-first-open.sh:184`): the fo_rec record also holds the resolved target path (`:195`).
- **Claim 26** (`devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`): present-tense caller comments have no caller on this branch; true at facc8648; rubric A5, already acknowledged.
- **Claim 32** (`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:40`): A18's "the instruction clause names the exception" carries Claim 6's overreach.
- **Claim 43** (`docs/working/research-2026-12-09-first-open-host-tool.md:70`): same as Claim 32.

### Unverifiable
- **Claim 4** (`devcontainer-config/cc-first-open.sh:10-14`): what `--setting-sources user` drops in Claude Code needs a live Claude Code session (the 12-04 §1 probe is the record).

No Incorrect verdict is a fabricated symbol, API or option, so nothing was added to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below, in the code-fact-check skill's schema, with every claim tagged with Legibility-target and a Goal-Alignment Note at the end.
- Answered: yes; all eight named claim groups checked, mostly by execution (shimmed locale probe, 26-fixture header probe, bats under four environments, lint and confine probe, owner-checkout scan, walk timing, facc8648 diff).
- Out of scope: Claude Code's own loading behaviour (Claim 4, and the residues of Claims 15 and 18); the 12-04 doc's §1-§8 history; the docs/reviews records other than the five rubric rows.
- Escalate: Claim 6, a one-line header fix (`devcontainer-config/cc-first-open.sh:19`), echoed by rubric A18 and the 12-09 doc's pass-5 bullet (Claims 32, 43). No code defect found; the locale pin (claim group 1) holds in full.
- Decisions I made: kept fo_screen's unpinned jq/awk as a Scope residue of Claim 23, not a finding, since no comment claims them pinned and their output does not depend on locale-sensitive matching; gave the A5 caller comments Mostly accurate as earlier passes did, not a new finding; treated a dangling link as outside "non-regular file" only to the extent of Mostly accurate, since the affected names are advisory.
