Commit: 3b73e745

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-2026-12-09-first-open-host-tool, branch feat/first-open-host-tool)
**Scope:** full branch diff `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 3b73e745 (cc-first-open.sh, test/cc-first-open.bats, FP-210, both research docs), plus the rubric rows A17, A18, C17, C19 and C21 and commit 3b73e745's message. Pass 6, replicate 3 of 3.
**Checked:** 2026-12-09 (runs at 2026-12-10T02:18Z-02:25Z UTC)
**Total claims checked:** 49
**Summary:** 37 verified, 8 mostly accurate, 0 stale, 0 incorrect, 4 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim here matches a logged pattern, and no claim names a symbol, flag or API that does not exist.

## Execution log

All outputs are in `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc3/logs/`. Main was at 3967c19f. bash 5.2.15, find is bfs 4.1.1, locales available: C, C.utf8, POSIX.

- E1: `timeout 600 bats test/cc-first-open.bats` (cwd: the worktree), 2026-12-10T02:18:57Z, exit 0, 25/25 ok. Output: `bats-default.txt`.
- E2: the same run under `env LC_ALL=C`, `env LC_ALL=C.UTF-8` and `env -u LC_ALL LANG=C.UTF-8`, 2026-12-10T02:22:05Z, exit 0 each, 25/25 each. Outputs: `bats-lcall-c.txt`, `bats-lcall-cutf8.txt`, `bats-lang-cutf8.txt`.
- E3: locale shim probe `env -u LC_ALL LANG=C.UTF-8 timeout 60 bash lp/run.txt "$PWD/lp"` (cwd: fc3), 2026-12-10T02:20:01Z, exit 0. Wrapper shims for find, grep, awk, jq, sort and sha256sum log `LC_ALL` for each call during `fo_launch` on a fixture with a skill, a settings file and an AGENTS.md import. Output: `locale-shim.txt`.
- E4: bash `local -x` semantics `env -u LC_ALL LANG=C.UTF-8 timeout 10 bash probe-locale.txt` (and with `LC_ALL=C.UTF-8` exported, and set but not exported), plus `p5-local-noexport.txt` for plain `local`. Run at about 02:19Z, exit 0. The output is quoted in Claims 23 and 45; it was not saved to a file.
- E5: header fixtures `env -u LC_ALL LANG=C.UTF-8 timeout 60 bash run.txt "$PWD"` (cwd: fc3/p2), 2026-12-10T02:21:00Z, exit 0. The six fixtures: `.claude/CLAUDE.md` and `.claude/rules/r.md` with out-of-checkout imports; `.claude/AGENTS.md`; `.claude/Rules/x.md`; `.claude/w/CLAUDE.md`; an unwalked FIFO; a FIFO named AGENTS.md. Output: `p2-header.txt`.
- E6: owner's checkout `fo_check /workspace` (read-only, record dir in scratch), under `LANG=C.UTF-8` alone and under `LC_ALL=C`, 2026-12-10T02:21:33Z, exit 0 each. Outputs: `p3-workspace-lang-utf8.txt`, `p3-workspace-lcall-c.txt`.
- E7: `timeout 300 scripts/hermeticity-lint --root .` exit 0, and `timeout 60 scripts/confine-tests.sh --probe` exit 3 (cwd: the worktree), 2026-12-10T02:21:46Z. Outputs: `hermeticity.txt`, `confine-probe.txt`.
- E8: the `source_lines_ok` regex from cc-verify.sh:59, applied to every line of cc-first-open.sh, plus `jq -R 'split(" ")'` on a padded list. `timeout 30 bash p4-dotsource.txt`, 2026-12-10T02:24:51Z, exit 0. Output: `p4-dotsource.txt`.

No probe process is left running: every probe ran in the foreground under `timeout`.

---

## Claim 1: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main at 3967c19f: no reference to the tool, `fo_launch`, `FO_CLAUDE` or `fo_trust` outside docs, and an install PAYLOAD that is an explicit list without the tool. It does not establish anything about branches other than main.
**Legibility-target:** for-orchestrator-synthesis

`git grep -n 'cc-first-open\|fo_launch\|FO_CLAUDE\|fo_trust' refs/heads/main -- . ':!docs'` printed nothing. Main's PAYLOAD is an explicit array: `PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)` (main `devcontainer-config/install.sh:121`). Main's `host_tool_files()` lists only the four existing tools (main `devcontainer-config/cc-isolated.sh:212-217`). The only `source` in main's launcher is `source "$CC_ISOLATED_DIR/cc-exit-scan.sh"` (main `cc-isolated.sh:750`). On the branch, the tool is sourced only by `test/cc-first-open.bats:28`, `:235` and `:268`.

**Evidence:** main `devcontainer-config/install.sh:121`, main `devcontainer-config/cc-isolated.sh:212-217,749-750`, `test/cc-first-open.bats:28,235,268`

---

## Claim 2: "it reads the checkout with plain file reads, find and jq (no git, no project code)"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commands fo_scan, fo_jq, fo_rec and fo_screen spawn: find, jq, grep, awk, stat, readlink, sha256sum, wc, tr and head, all reading only. It does not establish that "plain file reads" names every reader: grep, awk and sha256sum also read.
**Legibility-target:** for-orchestrator-synthesis

The suite shims `for t in git npm python3 claude curl gh wget devcontainer` (`test/cc-first-open.bats:19`), and teardown fails the case if any shim ran (`:34-38`). All 25 cases passed (E1, E2). A read of every function from fo_vis to fo_trust found no exec of a checkout file (paraphrased — no quote available because the claim covers the absence of code across the whole file).

**Evidence:** `devcontainer-config/cc-first-open.sh:44-397`, `test/cc-first-open.bats:19-38`, `bats-default.txt`

---

## Claim 3: "Off: claude starts with `--setting-sources user`, which drops the project's settings files (hooks, env, helpers, status line, permission rules), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and in every subagent it starts (probed on Claude Code 2.1.336 ...)"

**Location:** `devcontainer-config/cc-first-open.sh:10-14`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the claim matches the 12-04 doc's §1 probe table. It does not establish Claude Code's behaviour: no `claude` binary was run, and the probe did not exercise helpers, the status line or permission rules.
**Legibility-target:** for-orchestrator-synthesis

The 12-04 doc's §1 table records hooks, `env`, `.mcp.json`, CLAUDE.md and rules, skills and subagents dropped under the flag, including in Agent-tool subagents (`docs/working/research-2026-12-04-first-open-check-build.md:30-35`). Helpers, the status line and permission rules rest on the cited documentation ("reads neither the project's settings files", `:21`). Verifying this needs Claude Code itself, which this review did not run.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:17-37`

---

## Claim 4: "Settings are on when fo_scan counts nothing (its walk and case arms are the list: settings files, .mcp.json, skills, subagents, commands and workflows in any case or spelling, links under .claude, linked instruction files and non-regular files all count), or when the owner acknowledged the digest of exactly what it holds now"

**Location:** `devcontainer-config/cc-first-open.sh:14-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named kind against the find expression and case arms, and the on condition in fo_check. Three things are outside it. "Non-regular files" means non-regular files among the walked names: an unwalked FIFO is not counted (E5 ws5). "Any spelling" means the ASCII case folds plus the non-ASCII and `.mcp.j*on` nets: other filesystem foldings are not established. "Counts nothing" also needs a completed check, since FO_ERR (missing jq, say) keeps settings off.
**Legibility-target:** for-orchestrator-synthesis

The find expression takes these names case-insensitively: `-ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*'`. It takes links with `\( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \)`, and other spellings with `-iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*'` (`cc-first-open.sh:230-233`). Each walked path is counted in one of three places:

- the non-regular test `FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)")` (`:252-253`)
- the exact-name arms (`:257-258`, `:265-266`)
- `fo_linked`, and the fall-through `*) FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=(...)` (`:283`)

fo_check turns settings on with `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi` after `[ -z "$FO_ERR" ] || return 0` (`:313-314`), and on a matching record (`:318`). E5 confirmed four cases. A FIFO named AGENTS.md is counted (ws6 `NCONF=1 ... BAD: AGENTS.md (not a regular file)`), an unwalked FIFO is not (ws5 `NCONF=0`), and `.claude/Rules/x.md` is not walked (ws3 `NCONF=0`); Rules is not on the header's list. Case and spelling variants are covered by bats case 14 (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:226-292,309-320`, `p2-header.txt`, `bats-default.txt`

---

## Claim 5: "Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)"

**Location:** `devcontainer-config/cc-first-open.sh:18`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the settings and .mcp.json files ("those files"): unmodelled records go to FO_BAD, and read failures, caps and timeouts set FO_ERR, both printed. It does not cover files counted by the generic `.claude/*` arm (`.claude/AGENTS.md`, `.claude/CLAUDE.local.md`), which are counted and digested but shown in no group (E5 ws2). That is A18's accepted residual and is not re-raised here.
**Legibility-target:** for-orchestrator-synthesis

fo_jq's programs emit `["BAD", ...]` for every unlisted key or shape (`cc-first-open.sh:129-156`). The record loop sends anything not CMD, ARGV or FETCH to `FO_BAD+=("$l ($f)")` (`:178`), and read failures set FO_ERR (`:122-123`, `:163`). fo_launch prints FO_ERR (`:355-357`) or the screen with its "Cannot be acknowledged" group (`:327`, `:360`). Bats cases 7, 10 and 19 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:120-182,329-369`, `p2-header.txt`

---

## Claim 6a: "instruction files (unless linked, or under .claude outside its rules) ... are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers CLAUDE.md, CLAUDE.local.md and AGENTS.md at any depth, `.claude/CLAUDE.md` and `.claude/rules/*`. It does not establish what loads them.
**Legibility-target:** for-author

The rules arm is `*/.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p" ;;` (`cc-first-open.sh:264`). It comes before the generic `*/.claude/*` arm (`:265`), which counts. So `.claude/CLAUDE.md` is listed and not gated, even though it lies "under .claude outside its rules" if "its rules" means `.claude/rules/`. E5 ws1 printed `NCONF=0 ... INSTR: .claude/CLAUDE.md`. `.claude/w/CLAUDE.md` and `.claude/AGENTS.md` are gated (ws4 and ws2: `NCONF=1`). The precise version: "unless linked, or under a .claude/ other than as that .claude/'s CLAUDE.md or rules/".

**Evidence:** `devcontainer-config/cc-first-open.sh:264-277`, `p2-header.txt`

---

## Claim 6b: "... and imports that may leave the checkout are listed, not gated."

**Location:** `devcontainer-config/cc-first-open.sh:19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which instruction files are scanned for `@` imports. It does not establish whether Claude Code honours imports in rules files.
**Legibility-target:** for-author

Imports are grepped only in the `*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md)` arm: `grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p"` (`cc-first-open.sh:273-276`). The rules arm (`:264`) does no grep. So `@` imports in `.claude/CLAUDE.md` and `.claude/rules/*.md` are never listed. In E5 ws1, `.claude/CLAUDE.md` held `@~/secret-a.md` and `.claude/rules/r.md` held `@/etc/secret-b.md`, and FO_INSTR held only the two file names, with no `imports` lines. The screen does not print for ws1 anyway (`NCONF=0`, settings on), but it does print when the same files sit beside any counted configuration. Tighten to "imports in CLAUDE.md, CLAUDE.local.md and AGENTS.md (not .claude/CLAUDE.md or rules) ...", or grep the rules arm too. The 12-04 doc's §2 line "it lists instruction files and `@` imports that may leave the checkout" (`research-2026-12-04-first-open-check-build.md:59`) has the same gap.

**Evidence:** `devcontainer-config/cc-first-open.sh:264,273-276`, `p2-header.txt`

---

## Claim 7: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both functions exist where named and are the only external functions the tool calls. It does not cover external commands.
**Legibility-target:** for-orchestrator-synthesis

`scan_vis() { LC_ALL=C tr -c '[:print:]\n' '?'; }` is at `devcontainer-config/cc-exit-scan.sh:1069-1071`, and `projects_dir() {` is at main `cc-isolated.sh:85`. The tool calls them at `cc-first-open.sh:47,306,337,391`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069-1071`, main `devcontainer-config/cc-isolated.sh:85`

---

## Claim 8: FO_MAX_DEPTH "directory levels the walk reads"; FO_MAX_FILES "matching files"; FO_MAX_BYTES "size of one settings or .mcp.json file"; FO_MAX_READ "size of any checkout file the check reads"; FO_TIMEOUT "seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:22-27`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cap at its use site and each named checkpoint. It does not establish that a single slow grep, awk or sha256sum inside one file is interrupted: the comment's "checked per" correctly does not claim that.
**Legibility-target:** for-orchestrator-synthesis

The caps are used as follows:

- Depth: `find . -maxdepth "$FO_MAX_DEPTH"`, with a separate `-mindepth "$((FO_MAX_DEPTH + 1))"` walk erroring on anything deeper (`:229`, `:238-241`).
- Files: `[ "$(tr -cd '\0' < "$list" | wc -c)" -gt "$FO_MAX_FILES" ]` (`:242`).
- Bytes: `wc -c` against FO_MAX_BYTES in fo_jq (`:122`).
- Read: `stat -L -c %s` against FO_MAX_READ for each walked regular file (`:254-255`), and `stat -c %s` in fo_rec for named scripts (`:191`).
- Timeout: `timeout "$FO_TIMEOUT"` on both walks, and `FO_END=$((SECONDS + FO_TIMEOUT))` checked by `fo_due` per walked file (`:250`), per record (`:166`), per named script (`:287`) and once at the end (`:292`). fo_screen has no fo_due.

Bats cases 10-13 and 15 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:22-27,120-123,186-197,226-292`, `bats-default.txt`

---

## Claim 9: "Padded with spaces for whole-word matching."

**Location:** `devcontainer-config/cc-first-open.sh:31`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how FO_ENV_OK (and the same-shaped FO_INERT and FO_HELPERS) are matched. It does not establish whether the env names listed change what a command resolves to, which is Claude Code behaviour.
**Legibility-target:** for-author

FO_ENV_OK is used only as `--arg envok "$FO_ENV_OK"` to jq (`cc-first-open.sh:161`), where `def on($list; $w): $list | split(" ") | any(.==$w);` (`:128`) matches whole words because of `split`, not because of the padding. The padding adds empty entries: `' a b ' | split(" ")` gives `["", "a", "b", ""]` (E8). So an empty-string key matches the list: an `env` key `""`, or a settings key `""`, which is then treated as inert. Neither runs anything, so this fails safe. The precise version: "split on spaces for whole-word matching (the padding is harmless)". Only FO_INTERP is matched in bash with `*" $x "*` (`:79`, `:111`), where the padding does matter.

**Evidence:** `devcontainer-config/cc-first-open.sh:29-38,128,147,161`, `p4-dotsource.txt`

---

## Claim 10: "Settings keys that run nothing. Anything not here, in FO_HELPERS, or one of hooks, statusLine, env, enabledPlugins and extraKnownMarketplaces is unmodelled."

**Location:** `devcontainer-config/cc-first-open.sh:33-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the jq settings program's dispatch. It does not establish that each FO_INERT key runs nothing in Claude Code.
**Legibility-target:** for-orchestrator-synthesis

The settings program tests `on($inert; $k)`, `"hooks"`, `"statusLine"`, `on($helpers; $k)`, `"env"`, and `"enabledPlugins" or "extraKnownMarketplaces"`, in that order. Anything else falls to `else ["BAD","settings key "+$k+" (not on the reviewed list)",""]` (`cc-first-open.sh:128-144`). Bats case 7 (`futureKey`) passes (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:126-144`

---

## Claim 11: "FO_CLAUDE=(--setting-sources user) # narrowed until fo_launch widens it"

**Location:** `devcontainer-config/cc-first-open.sh:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the source-time value and fo_launch's paths. It does not cover a caller that changes FO_CLAUDE itself.
**Legibility-target:** for-orchestrator-synthesis

fo_launch resets the array with `FO_CLAUDE=(--setting-sources user)` (`:347`) and empties it only under `if [ "$FO_STATE" = on ]; then FO_CLAUDE=()` (`:349-350`). Bats case 2 passes (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:40,346-369`

---

## Claim 12: "Backslash, newline and CR are escaped first, so a value from the checkout cannot start a line of its own; scan_vis then turns other non-printing bytes into '?'."

**Location:** `devcontainer-config/cc-first-open.sh:42-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_vis and scan_vis. It does not cover fo_screen's jq print, which goes through scan_vis without fo_vis: there jq's own escaping keeps newlines out of string values.
**Legibility-target:** for-orchestrator-synthesis

The body is `s="${s//\\/\\\\}"; s="${s//$'\n'/\\n}"; s="${s//$'\r'/\\r}"; printf '%s\n' "$s" | scan_vis` (`:45-47`), and scan_vis is `LC_ALL=C tr -c '[:print:]\n' '?'` (`cc-exit-scan.sh:1070`). Bats case 24 passes (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:44-48`, `devcontainer-config/cc-exit-scan.sh:1069-1071`

---

## Claim 13: "fo_target ROOT TOKEN: set FO_T to the checkout-relative path of the regular file TOKEN names, resolved from ROOT ...; return 1 when it is not one inside the checkout. @R stands for $CLAUDE_PROJECT_DIR, /workspace/ for the container's mount point."

**Location:** `devcontainer-config/cc-first-open.sh:55-58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function. `@R/` resolves against ROOT (the settings file's root) and `/workspace/` against the checkout root. The claim does not establish that Claude Code's `$CLAUDE_PROJECT_DIR` equals ROOT for a nested `sub/.claude/settings.json`.
**Legibility-target:** for-orchestrator-synthesis

The function maps `@R/*) p="${1:+$1/}${t#@R/}"`, `/workspace/*) p="${t#/workspace/}"`, `/*|@*|-*|'') return 1` and `*) p="${1:+$1/}$t"`. It then runs `readlink -f`, `case "$r" in "$FO_WSR"/*) ;; *) return 1 ;; esac`, `[ -f "$r" ] || return 1`, and sets `FO_T="${r#"$FO_WSR"/}"` (`:59-71`).

**Evidence:** `devcontainer-config/cc-first-open.sh:55-71`

---

## Claim 14: "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none). Everything else is in FO_BAD."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_prog. fo_cmd applies a stricter anchoring rule before calling it (Claim 15).
**Legibility-target:** for-orchestrator-synthesis

The body is `if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then : elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then : else FO_BAD+=(...)` (`:78-83`). Bats case 10's `node inspect tools/srv.js` line passes (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`, `test/cc-first-open.bats:195-196`

---

## Claim 15: "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled: other shell syntax (a variable, quoting inside a word, sh -c, a pipe, a newline) is unacknowledgeable. A literal @ is refused before @R stands in ... and so is a first word holding =, which the shell runs as an assignment."

**Location:** `devcontainer-config/cc-first-open.sh:88-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named spelling, traced through fo_cmd. It does not establish that Claude Code runs these strings under a POSIX shell.
**Legibility-target:** for-orchestrator-synthesis

The `@` refusal comes first (`:96`). Then come three substitutions (`:97`) and the line test (`:98`), the first-word `=` refusal (`:100`), the strip of a wholly-quoted word (`:102`) and the character class `[^A-Za-z0-9@._/+:,%=-]` (`:103`). The spellings trace as follows:

- `"${CLAUDE_PROJECT_DIR}"/x` becomes `"@R"/x`, whose `"` fails the class, so it is refused as stated.
- `sh -c "./x.sh"` yields the script position `-c`, which takes the allowlist refusal (`:111-114`).
- `$CLAUDE_PROJECT_DIRX/y` becomes `@RX/y`, refused because it starts with `@`.

Bats cases 8, 9 and 18 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`, `bats-default.txt`

---

## Claim 16: "Claude Code runs these in the session's current directory, which a cd moves: only a script anchored at the project root resolves to the file digested."

**Location:** `devcontainer-config/cc-first-open.sh:109-110`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the code's side: only `@R/` or `/workspace/` script positions reach fo_prog (`:112`). Claude Code's hook working directory is not established.
**Legibility-target:** for-orchestrator-synthesis

The code refuses any other script position: `if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then ... return 0; fi` (`:112-114`). The Claude Code behaviour needs a live session to verify, and none was run.

**Evidence:** `devcontainer-config/cc-first-open.sh:109-115`

---

## Claim 17: "Never a jq `.` followed by a blank after `|`, `(`, `;`, `{` or a word such as if/then/else: cc-verify.sh's source_lines_ok reads it as a dot source."

**Location:** `devcontainer-config/cc-first-open.sh:124-125`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every non-comment line of the file against source_lines_ok's regex. It does not establish that source_lines_ok will be run on this file, which happens only once it is wired.
**Legibility-target:** for-orchestrator-synthesis

source_lines_ok's regex is `(^|[\;\&\|\{\(\!\`]|then|do|else|if|elif|while|until|time)[[:space:]]*(builtin[[:space:]]+|command[[:space:]]+|\\)?(source|\.)[[:space:]]` (`cc-verify.sh:59`). E8 applied it to all 397 lines and got no hit. The regex also lists `&`, `!` and a backtick, which the comment's "such as" covers.

**Evidence:** `devcontainer-config/cc-verify.sh:43-65`, `p4-dotsource.txt`

---

## Claim 18: "Whole output to a file first, so a jq that fails partway is an error, never a shorter list of records (H2)." and "Claude Code expands ${VAR} in .mcp.json command and args: unmodelled."

**Location:** `devcontainer-config/cc-first-open.sh:158-159,174`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the jq status check and the `$`/`@` refusal for command and args. It does not establish Claude Code's expansion rules, or cover `url` and `headers`, which are not inspected.
**Legibility-target:** for-orchestrator-synthesis

The code is `if ! "$FO_JQ" -j ... > "$recs" 2>/dev/null; then rm -f "$recs"; FO_ERR="jq could not read $f"; return 1; fi` (`:161-164`), and `if [[ "${a[*]}" == *[\$@]* ]]; then FO_BAD+=(...)` (`:175`). Bats cases 18 and 19 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:158-181`

---

## Claim 19: "fo_rec PATH: a digest record — path, executable bit and content hash — for a checkout-relative path that must resolve to a regular file inside the checkout."

**Location:** `devcontainer-config/cc-first-open.sh:184-185`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record's fields and its checks. It does not cover the digest's sort and hash in fo_check.
**Legibility-target:** for-author

The record has four fields, not three: `printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"` (`:195`). It also holds the link's resolved target, which is what makes retargeting a link change the digest. The checks (`:189-191`) match the comment. Tighten to "path, resolved target, executable bit and content hash".

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`

---

## Claim 20: "fo_frontmatter_runs FILE: true when FILE's front matter (between the first two --- lines) names hooks or mcpServers ... as a plain, quoted or tagged key (indented, a blank before the colon, in a flow mapping, CRLF or a byte-order mark). A line that could spell a key some other way (a backslash escape; an explicit-key, alias, anchor or directive mark where a key starts) counts as naming them"

**Location:** `devcontainer-config/cc-first-open.sh:199-204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the awk program for each listed spelling, under the exported `LC_ALL=C` (the BOM is matched as bytes). It does not claim to cover every YAML spelling.
**Legibility-target:** for-orchestrator-synthesis

The awk program strips `\r` and the BOM, stops at the first `---`, matches `(^|[ \t{,?])["']?(hooks|mcpServers)["']?[ \t]*:`, and also matches `/\\/ || /(^|[{,])[ \t]*(-[ \t]+)*[?*&%]/` (`:206-210`). Its `END { exit !found }` gives the right status on every path. Bats case 20 runs 13 fixtures and passes under all three locale settings (E1, E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:205-211`, `test/cc-first-open.bats:326-340`

---

## Claim 21: "fo_linked PATH: an instruction file that is a link counts as configuration, so it is digested and one leaving the checkout cannot be acknowledged."

**Location:** `devcontainer-config/cc-first-open.sh:213-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the instruction and rules arms that call fo_linked. Instruction names under a generic `.claude/*` path are counted by that arm instead.
**Legibility-target:** for-orchestrator-synthesis

The body is `[ -L "$FO_WS/$1" ] || return 0; FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true` (`:216-217`), and fo_rec adds `(a link or path leaving the checkout)` to FO_BAD (`:189`). Bats case 21 passes (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:186-218`

---

## Claim 22: "fo_due: true, with FO_ERR set, once the check has failed or the reads are past FO_END."

**Location:** `devcontainer-config/cc-first-open.sh:220`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function. With FO_END empty (before the walk), the check is never due.
**Legibility-target:** for-orchestrator-synthesis

The body is `[ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-...}"; [ -n "$FO_ERR" ];` (`:221`). Bats cases 12 and 13 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:221`

---

## Claim 23: "local -x LC_ALL=C # exported: find's folding and ranges, ${p,,}, grep, awk and jq ignore the host's locale"

**Location:** `devcontainer-config/cc-first-open.sh:226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every child spawned while fo_scan is on the stack, including those in fo_jq, fo_rec, fo_frontmatter_runs and the `$(...)` and `<(...)` subshells, and bash's own `${p,,}` and `[[ == ]]` ranges. It does not cover children spawned after fo_scan returns. Those are fo_check's sha256sum (sort carries its own `LC_ALL=C`), and fo_screen's `jq .` and awk (its jq print then goes through scan_vis, which pins C itself). No comment claims those are pinned.
**Legibility-target:** for-orchestrator-synthesis

In E3, under a LANG-only environment, every find, grep, awk, jq and sha256sum call during fo_scan logged `LC_ALL=C`. After it returned, fo_check's sha256sum, fo_screen's awk and jq logged `LC_ALL=unset`, sort logged `LC_ALL=C` (explicit at `:315`), and the caller's `LC_ALL` was `unset`. E4 showed bash's own case mapping inside the function: `in f: É` under C, against `before: é` and `after: é` under C.UTF-8. It also showed a caller's exported `LC_ALL=C.UTF-8` restored and still exported after the call, and a caller's unexported value left unexported.

**Evidence:** `devcontainer-config/cc-first-open.sh:224-293,309-340`, `locale-shim.txt`

---

## Claim 24: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:251`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers walked paths, named scripts (fo_rec's `[ -f ]`) and command targets (fo_target's `[ -f ]`). The FO_INSTALL names are tested with `-e` only, which reads nothing.
**Legibility-target:** for-orchestrator-synthesis

The test is `if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then ... continue` (`:252-253`). Bats case 16 passes under `timeout 20` (E1), and E5 ws6 (a FIFO named AGENTS.md) finished.

**Evidence:** `devcontainer-config/cc-first-open.sh:250-255,190,70`, `p2-header.txt`

---

## Claim 25: "@ imports that may resolve outside the checkout: named, never read."

**Location:** `devcontainer-config/cc-first-open.sh:274`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the CLAUDE.md, CLAUDE.local.md and AGENTS.md arm only (see Claim 6b for the rules arm). It does not establish that the regex catches every import that resolves outside, such as an in-checkout link.
**Legibility-target:** for-orchestrator-synthesis

The import grep reads only the instruction file, and `head -n "$FO_SHOW" | cut -c1-500` caps the output (`:275-276`). Bats case 25 passes (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:273-276`

---

## Claim 26: "fo_launch WS PID: called by the launch action before the container starts", "FO_CLAUDE is read by cc-isolated.sh", "the launcher calls this left of `||`, where errexit is off"

**Location:** `devcontainer-config/cc-first-open.sh:342,345,390`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** These describe the wiring at facc8648, which the second unit lands. On main nothing calls them (Claim 1). The header's "NOT YET WIRED" (`:3`) qualifies them, as rubric A5 accepted.
**Legibility-target:** for-author

At facc8648 the wiring is `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` (`cc-isolated.sh:927`, before `devcontainer up` at `:974-986`), `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"`, and `fo_trust "$ws" "$pid" "$fo_digest" || trc=$?` (`git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh`). The write steps' own checks are verified by bats case 17 (E1). §9 of the 12-04 doc lists re-checking these comments as a second-unit task.

**Evidence:** `devcontainer-config/cc-first-open.sh:342-397`, facc8648 `devcontainer-config/cc-isolated.sh:926-927`

---

## Claim 27: "fo_trust WS PID DIGEST: record an acknowledgement, only of the digest the checkout has now and only when everything in it is modelled."

**Location:** `devcontainer-config/cc-first-open.sh:371-372`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recompute and the refusals. It does not cover a checkout that changes between fo_check and the `mv`, which is a narrow window.
**Legibility-target:** for-orchestrator-synthesis

The function runs `fo_check "$1" "$2"` again (`:376`) and refuses on FO_ERR (`:377`), on any FO_BAD (`:379-383`) and on `"$3" != "$FO_DIGEST"` (`:384-388`). Bats cases 4, 5 and 7 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:373-397`

---

## Claim 28: FP-210: "config-file-name-matched-case-sensitively-so-a-variant-such-as-.MCP.json-read-as-no-configuration-and-settings-went-on-while-a-case-insensitive-filesystem-loads-it cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-12-09-first-open-host-tool.md"

**Location:** `docs/failure-patterns.md:352`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pre-fix walk's case-sensitive match, the vocabulary tokens and the ref. It does not establish that Claude Code on a case-insensitive filesystem loads `.MCP.json`, which follows from the filesystem's semantics.
**Legibility-target:** for-orchestrator-synthesis

The walk at 90b2e60d used case-sensitive `-path '*/.claude/settings.json' ...` and `-name` tests (90b2e60d `cc-first-open.sh:233-236`). `guard-misses-subject` and `fail-closed` are in the vocabulary tables (`docs/failure-patterns.md:61,88`), and the ref file exists on the branch.

**Evidence:** `docs/failure-patterns.md:19,61,88,352`, 90b2e60d `devcontainer-config/cc-first-open.sh:233-236`

---

## Claim 29: Rubric A17: "The pass-4 pin `local LC_ALL=C` is not exported: the walk's `find` ..., `grep`, `awk` and `jq` follow the host's locale unless the caller exported `LC_ALL` ... Fixed (pass-5 fix): `local -x LC_ALL=C`"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism and the fix. The dotless-i and "twice as slow" clauses are inferences and measurements this review did not reproduce: there is no tr_TR locale here.
**Legibility-target:** for-orchestrator-synthesis

1fd5b8e8 had `local list err rc p d deep LC_ALL=C` (1fd5b8e8 `cc-first-open.sh:226`). E4's `p5-local-noexport.txt` showed `child sees: none` under LANG only, and `child sees: C` when the caller had exported LC_ALL, which matches "unless the caller exported". The fix is in place (Claim 23).

**Evidence:** 1fd5b8e8 `devcontainer-config/cc-first-open.sh:226`, `devcontainer-config/cc-first-open.sh:226`, `locale-shim.txt`

---

## Claim 30: Rubric A18: "Fixed (pass-5 fix): the header names the walk and arms as the list; the instruction clause names the exception."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:40`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header text at 3b73e745 against the arms.
**Legibility-target:** for-author

The list part is fixed (Claim 4). The exception the instruction clause names, "under .claude outside its rules", also takes in `.claude/CLAUDE.md`, which is listed and not gated (Claim 6a). The clause also still says imports are listed without the rules-arm exception (Claim 6b).

**Evidence:** `devcontainer-config/cc-first-open.sh:14-19,264-277`

---

## Claim 31: Rubric C17: "one lead ...; the generic arm adds the non-ASCII clause, so two texts remain"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two FO_BAD texts for case and spelling variants.
**Legibility-target:** for-orchestrator-synthesis

The two texts are `(another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)` (`cc-first-open.sh:268`) and `(another case or spelling of a configuration name: not modelled)` (`:283`).

**Evidence:** `devcontainer-config/cc-first-open.sh:268,283`

---

## Claim 32: Rubric C19: "`fo_scan` pinned `LC_ALL=C`, but not exported until the pass-5 fix (A17)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two revisions' lines. The §9 bullet is checked in Claim 37.
**Legibility-target:** for-orchestrator-synthesis

The pin is `local ... LC_ALL=C` at 1fd5b8e8 and `local -x LC_ALL=C` at 3b73e745 (`:226` in each).

**Evidence:** 1fd5b8e8 and 3b73e745 `devcontainer-config/cc-first-open.sh:226`

---

## Claim 33: Rubric C21: "The printed "on" line names fewer kinds than the header; `python3 run.py "$CLAUDE_PROJECT_DIR"/x` gets the allowlist reason; ..."

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two code-checkable clauses. The "load-sensitive test 12" clause is not checked; all runs here passed.
**Legibility-target:** for-orchestrator-synthesis

The on line reads `no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude` (`:352`). It does not name linked instruction files, non-regular files or other spellings. For `python3 run.py @R/x`, the script position is `run.py` and `out[2]` is `@R/x`, so the anchoring condition `"${out[2]:-}" != @R/*` is false and the else branch gives the allowlist reason (`:111-114`).

**Evidence:** `devcontainer-config/cc-first-open.sh:111-114,352`

---

## Claim 34: "The launch says which case applied ("no settings file, .mcp.json, skill, subagent, command or workflow")."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:49`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted text against the printed line.
**Legibility-target:** for-author

The printed line ends `... command, workflow or link under .claude)` (`cc-first-open.sh:352`). The quote predates the links clause, and this doc is imported history.

**Evidence:** `devcontainer-config/cc-first-open.sh:352`

---

## Claim 35: "Branch `feat/first-open-host-tool`, from main at b716675e, brings over from facc8648 only `devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, this doc, the review records it cites ... and the override-log rows"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:159`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit 4d48214a's file list.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 4d48214a` lists the tool (398), the bats file (388), the 12-04 research doc, 16 `docs/reviews` 2026-12-04 and 2026-12-06 files, and `override-log.md | 13 +`. Nothing else is listed (paraphrased — no quote available because the claim is about a commit's file list, not a code snippet).

**Evidence:** commit 4d48214a

---

## Claim 36: "**Inert on main.** Nothing sources or runs `cc-first-open.sh`: `cc-isolated.sh` does not source it, `install.sh`'s PAYLOAD does not ship it, the bless does not hash it, and no `claude` gets `FO_CLAUDE`."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:161`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence as Claim 1. The bless hashes `host_tool_files()`, which on main does not list the tool.
**Legibility-target:** for-orchestrator-synthesis

See Claim 1: main `cc-isolated.sh:212-217` and main `install.sh:121`.

**Evidence:** main `devcontainer-config/cc-isolated.sh:212-217`, main `devcontainer-config/install.sh:121`

---

## Claim 37: §9 "What the second unit wires" (cc-isolated.sh +19/-8 with its eight listed changes; install.sh PAYLOAD; the hook's `host_tools` and header; the three test files; "facc8648 adds no `--trust-config` case")

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-175`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed edits against `git diff 22e0d3bb facc8648`. It does not cover the guide section's content.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat` gave `19 8 devcontainer-config/cc-isolated.sh`, `1 1 ... install.sh` and `3 3 hooks/live-verify-gate.sh`. The diff shows each listed edit:

- `echo "cc-first-open.sh"` in `host_tool_files()`
- `verify_host_tools ... cc-first-open.sh` in both the `--list` and launch calls
- `source "$CC_ISOLATED_DIR/cc-first-open.sh"` after cc-exit-scan.sh
- `--trust-config` in usage, parsing and `fo_trust` dispatch
- `fo_launch` at facc8648 `:927`, before `devcontainer up` at `:974`
- `claude "${FO_CLAUDE[@]}"` on the exec
- `register or acknowledge` in the refusal text
- `compgen -G "$pd/*.profile"` in `--list`

The test diff touches `cc-isolated-functions.bats`, `cc-verify.bats` and `install-host.bats`, and `rg trust` over the `cc-isolated-functions.bats` diff found no `--trust-config` case.

**Evidence:** facc8648 `devcontainer-config/cc-isolated.sh:926-927,974`, `git diff 22e0d3bb facc8648` (command output inline in this review session)

---

## Claim 38: "At facc8648 the old branch's own diff ... is the tool (398 lines), its tests (388) ... Main has not touched `hooks/live-verify-gate.sh` since 22e0d3bb; ... the old branch's 13 rows"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts and main's history at 3967c19f.
**Legibility-target:** for-orchestrator-synthesis

The diff stat shows `cc-first-open.sh | 398`, `test/cc-first-open.bats | 388` and `override-log.md | 13 +`. `git log 22e0d3bb..refs/heads/main -- hooks/live-verify-gate.sh` is empty (paraphrased — no quote available because these are git command outputs, not file content).

**Evidence:** `git diff --stat 22e0d3bb facc8648`

---

## Claim 39: "all 24 cases failed until setup sourced the tool directly (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:13`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the plausibility: facc8648's setup reached the tool only through cc-isolated.sh, which on main does not source it. The 23/1 split was not reproduced.
**Legibility-target:** for-orchestrator-synthesis

Reproducing this needs facc8648's bats file run against main's cc-isolated.sh in a temporary worktree, which this pass did not do.

**Evidence:** `test/cc-first-open.bats:22-28`

---

## Claim 40: "`test/hooks/live-verify-gate.bats:396` pins the hook's `host_tools` regex to `cc-isolated.sh`'s `host_tool_files()` in both directions."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line and the case's stated intent.
**Legibility-target:** for-orchestrator-synthesis

The case at `test/hooks/live-verify-gate.bats:396` (same line on main) is `@test "the hook's host_tools regex names exactly host_tool_files, no more" {`. Its comment says it covers "the direction the per-entry test above cannot see".

**Evidence:** `test/hooks/live-verify-gate.bats:396-400`

---

## Claim 41: "`scripts/confine-tests.sh --probe` exit 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the gate is `bats` plus `scripts/hermeticity-lint --root .` (passes, 140 files)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at 2026-12-10T02:21Z.
**Legibility-target:** for-orchestrator-synthesis

E7: the probe exited 3 with that first line, and the lint printed `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` with exit 0.

**Evidence:** `confine-probe.txt`, `hermeticity.txt`

---

## Claim 42: "Suites: `test/cc-first-open.bats` (24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes) ... Size: 791 ... at 90b2e60d (399, 392); 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:25-26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `@test` counts and `wc -l` at each revision, and the 25 passing at 3b73e745. Passes at earlier revisions were not re-run.
**Legibility-target:** for-orchestrator-synthesis

Lines and `@test` counts by revision:

| Revision | Tool lines | Bats lines | `@test` count |
|---|---|---|---|
| 90b2e60d | 399 | 392 | 24 |
| d33c68a1 | 396 | 404 | 25 |
| 1fd5b8e8 | 397 | 403 | 25 |
| 3b73e745 | 397 | 403 | 25 |

At 3b73e745, 25 cases pass (E1).

**Evidence:** `git show <rev>:...` line counts (command output inline in this review session), `bats-default.txt`

---

## Claim 43: "the owner's checkout scans as before (34 counted, none refused)" (repeated for passes 3 and 5, and in commit 3b73e745)

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:53,57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `/workspace` at main 3967c19f (branch main, untracked files present) at 2026-12-10T02:21Z. The checkout changes over time.
**Legibility-target:** for-orchestrator-synthesis

E6 printed `NCONF=34 STATE=off BAD=0 REC=34 ERR=` under both `LANG=C.UTF-8` alone and `LC_ALL=C`, with the same digest `45d3a6dd...` both times.

**Evidence:** `p3-workspace-lang-utf8.txt`, `p3-workspace-lcall-c.txt`

---

## Claim 44: Pass-4 bullet: "`fo_scan` runs with `LC_ALL=C`, so the byte ranges and `${p,,}` do not depend on the host's locale; the suite passes under `C` and `C.UTF-8`."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:63`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bullet as a record of the pass-4 fix (1fd5b8e8) and of the current code.
**Legibility-target:** for-author

At 1fd5b8e8, `${p,,}` and bash's own ranges were pinned. find's `[! -~]` byte range was not, when the caller had not exported LC_ALL (E4: `child sees: none`). The bullet is true of the code at 3b73e745 (Claim 23), and the pass-5 bullet at `:69` says "the pass-4 bullet above ... overstated it", so the record is self-correcting. It would read cleaner with "(exported since the pass-5 fix)".

**Evidence:** 1fd5b8e8 `devcontainer-config/cc-first-open.sh:226`, `docs/working/research-2026-12-09-first-open-host-tool.md:69`

---

## Claim 45: Pass-5 bullet 1: "The pass-4 locale pin was not exported (`local LC_ALL=C`), so the walk's `find` (its case folding and `[! -~]` range), `grep`, `awk` and `jq` still followed the host's locale when the caller had not exported `LC_ALL`; ... Now `local -x LC_ALL=C`."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism, including the "when the caller had not exported" qualifier.
**Legibility-target:** for-orchestrator-synthesis

E4 showed that a plain `local LC_ALL=C` reaches children only when the caller had exported LC_ALL, which is bash 5.2's inherited export attribute. E3 showed the current pin reaching every child of fo_scan.

**Evidence:** `locale-shim.txt`, 1fd5b8e8 and 3b73e745 `devcontainer-config/cc-first-open.sh:226`

---

## Claim 46: "On a UTF-8 host this also halves the walk's time (performance: 5.0-5.8 s to 3.4 s on the owner's checkout under bfs). Under a dotless-i locale the old walk might have missed `.claude/SKILLS/` (inferred; no such locale here)."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:69`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** Covers only that find here is bfs and that no tr_TR locale exists. The timing ratio was not measured to this precision.
**Legibility-target:** for-orchestrator-synthesis

`find --version` printed `bfs 4.1.1`, and `locale -a` printed `C`, `C.utf8` and `POSIX`. E6 took about 5 s and 4 s whole-second `SECONDS` for the whole fo_check, with the pin in place both times. That measures neither the old walk nor the walk alone, and the load average was about 7-10. A controlled timing of the 1fd5b8e8 walk against the 3b73e745 walk on a quiet host is needed, and the doc attributes the figure to the performance reviewer.

**Evidence:** `p3-workspace-lang-utf8.txt`, `p3-workspace-lcall-c.txt`

---

## Claim 47: Pass-5 bullets 2 and 3: "`.claude/AGENTS.md` is counted; `.claude/rules/café.md` is not" and "Two refusal texts remain, sharing their lead"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:70-71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arm order and the texts.
**Legibility-target:** for-orchestrator-synthesis

E5 ws2 printed `.claude/AGENTS.md` as `NCONF=1`. `.claude/rules/café.md` matches the rules arm `*/.claude/rules/*` (`cc-first-open.sh:264`) before the counting arm (`:265`). The two texts are quoted in Claim 31.

**Evidence:** `devcontainer-config/cc-first-open.sh:264-283`, `p2-header.txt`

---

## Claim 48: Commit 3b73e745: "a find shim logs LC_ALL=C under a LANG-only environment, and the caller's LC_ALL is unset again after the call ... 25 cases pass under LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8 alone ... Size: 800 code lines against main"

**Location:** commit 3b73e745 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three statements as reproduced here. No bats case pins the export (`rg LC_ALL test/cc-first-open.bats` finds nothing), so a regression to plain `local` would pass the suite.
**Legibility-target:** for-orchestrator-synthesis

E3 logged `find LC_ALL=C` and then `=== after; caller LC_ALL=unset`. E2 passed 25/25 under each of the three settings, and 397 + 403 = 800 (Claim 42).

**Evidence:** `locale-shim.txt`, `bats-lcall-c.txt`, `bats-lcall-cutf8.txt`, `bats-lang-cutf8.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 6a** (`devcontainer-config/cc-first-open.sh:19`): "under .claude outside its rules" also takes in `.claude/CLAUDE.md`, which is listed and not gated. Say "other than a .claude/'s CLAUDE.md or rules/".
- **Claim 6b** (`devcontainer-config/cc-first-open.sh:19`, also `research-2026-12-04-first-open-check-build.md:59`): out-of-checkout `@` imports are listed only for CLAUDE.md, CLAUDE.local.md and AGENTS.md. Imports in `.claude/CLAUDE.md` and `.claude/rules/*` are never shown (E5). Qualify the text, or grep the rules arm too.
- **Claim 9** (`devcontainer-config/cc-first-open.sh:31`): jq's `split(" ")` gives the whole-word matching, not the padding. The padding adds `""` entries, so an empty key counts as listed, which fails safe.
- **Claim 19** (`devcontainer-config/cc-first-open.sh:184-185`): the record has four fields. Add "resolved target".
- **Claim 26** (`devcontainer-config/cc-first-open.sh:342,345,390`): the present-tense caller comments describe facc8648's wiring, not main. This is accepted under rubric A5 and qualified by the header.
- **Claim 30** (`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:40`): A18's "the instruction clause names the exception" holds only loosely (Claims 6a and 6b).
- **Claim 34** (`docs/working/research-2026-12-04-first-open-check-build.md:49`): the quoted on line lacks "or link under .claude".
- **Claim 44** (`docs/working/research-2026-12-09-first-open-host-tool.md:63`): the pass-4 bullet overstates what 1fd5b8e8 pinned. The pass-5 bullet corrects it, and the bullet is true of the current code.

### Unverifiable
- **Claim 3** (`devcontainer-config/cc-first-open.sh:10-14`): what `--setting-sources user` drops needs a live Claude Code run.
- **Claim 16** (`devcontainer-config/cc-first-open.sh:109-110`): Claude Code's hook working directory needs a live session.
- **Claim 39** (`docs/working/research-2026-12-09-first-open-host-tool.md:13`): the 23/1 failure split needs facc8648's bats file run against main.
- **Claim 46** (`docs/working/research-2026-12-09-first-open-host-tool.md:69`): the halving and the dotless-i miss need a controlled timing and a tr_TR locale.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below, in the code-fact-check skill's schema, with every claim tagged with Legibility-target and a Goal-Alignment Note at the end.
- Answered: yes. All eight claim groups in the brief were checked, most by execution: the suite under three locale settings, a locale shim on every child process, bash `local -x` semantics, six header fixtures, a read-only scan of the owner's checkout, the lint and confine probe, and the facc8648 wiring diff.
- Out of scope: Claude Code's own loading behaviour (Claims 3, 16); 12-04 doc §1-§8 beyond the lines named (except §2's import sentence, which shares Claim 6b's gap); the copied docs/reviews files from the earlier branch.
- Escalate: Claim 6b. It is the one new finding, and no earlier rubric row or override-log row covers it. `@` imports in `.claude/CLAUDE.md` and `.claude/rules/*.md` are never listed on the screen, while the header says imports that may leave the checkout are listed. It fails toward showing less, but it gates nothing either way. Fix it with a comment change or a grep in the rules arm. Also note that no bats case pins the pass-5 export (Claim 48 scope).
- Decisions I made: Claim 5 is Verified for "those files", meaning settings and .mcp.json. The generic arm's unlisted `.claude/AGENTS.md` is A18's accepted override, and I did not re-raise it. Claim 26 is Mostly accurate, as rubric A5 accepted, because the header's "NOT YET WIRED" qualifies it. Claim 6b is Mostly accurate rather than Incorrect because the listing is advisory and the claim is right for the files it was written for.
