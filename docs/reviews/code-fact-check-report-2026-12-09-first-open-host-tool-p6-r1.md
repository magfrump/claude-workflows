Commit: 3b73e745
Fact-check runs: 1 (replicate 1 of 3, final confirming pass 6)
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-host-tool (feat/first-open-host-tool)
**Scope:** final confirming pass 6, full branch `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 3b73e745 (devcontainer-config/cc-first-open.sh, test/cc-first-open.bats, docs/failure-patterns.md FP-210, docs/working/research-2026-12-04-first-open-check-build.md §9, docs/working/research-2026-12-09-first-open-host-tool.md), rubric rows A17, A18, C17, C19, C21 of docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md, and commit 3b73e745's message
**Checked:** 2026-12-09 (runs stamped 2026-12-10T02:2xZ UTC)
**Total claims checked:** 50
**Summary:** 41 verified, 5 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read first. No entry concerns this tool. The nearest kind is a claimed tally that proved wrong. So every count was re-derived here by execution, `wc -l` or `git diff --numstat`: 24/25 cases, 23-of-24, 34 counted, 140 files, 800 = 397 + 403, and 13 rows. All of them hold. The one Incorrect (Claim 50) is an environment claim, not a fabricated symbol, so it does not go in the log.

Execution provenance. Every command ran under `timeout`. `F` = `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-first-open-host-tool/fc1`. Probes sourced the worktree's `devcontainer-config/cc-isolated.sh` and then the tool, with `CLAUDE_DEVC_CONFIG_DIR` under `F`. In bash on this machine, `find` resolves to `/usr/bin/find` (GNU findutils 4.9.0), `grep` to GNU grep 3.8 and `awk` to mawk 1.3.4. jq is 1.6, and the only locales are `C`, `C.utf8` and `POSIX`.

| Run | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 600 bats test/cc-first-open.bats` (session env, `LC_ALL=C.UTF-8`) | worktree | 0 (25/25 ok) | 2026-12-10T02:19Z | `F/bats-default.txt` |
| E2 | the same under `env LC_ALL=C`, `env LC_ALL=C.UTF-8`, and `env -u LC_ALL LANG=C.UTF-8` | worktree | 0, 0, 0 (25/25 each) | stamped in each file | `F/bats-LC_ALL_C.txt`, `F/bats-LC_ALL_C_UTF-8.txt`, `F/bats-LANG_C_UTF-8.txt` |
| E3 | `timeout 60 env -u LC_ALL LANG=C.UTF-8 bash ./probe.sh "$PWD"`, then the same with `env LC_ALL=C.UTF-8`. PATH shims for find, grep, awk, jq, sort, sha256sum, tr, timeout, stat, readlink, head, cut and wc log each call's `LC_ALL`; `fo_launch` runs on a hook, skill and CLAUDE.md fixture; `declare -p LC_ALL` before and after | `F/p1` | 0, 0 | 2026-12-10T02:22:17Z | `F/p1/runA.txt`, `F/p1/runA-log.txt`, `F/p1/runB.txt`, `F/p1/runB-log.txt` |
| E4 | `bash p2.txt` under both envs: `${x,,}` of `İÄ` before, inside `f(){ local -x LC_ALL=C; ...}` and after | `F` | 1 (the last line's `declare -p` of an unset var), 0 | 2026-12-10T02:22:32Z | `F/p2-out.txt` |
| E5 | `bash p5.txt`: `f(){ local LC_ALL=C; bash -c 'echo $LC_ALL'; }` under both envs (the pre-fix form) | `F` | 0 | 2026-12-10T02:24:50Z | `F/p5-out.txt` |
| E6 | `timeout 60 env -u LC_ALL LANG=C.UTF-8 bash ./probe.sh "$PWD" f1..f11` (`fo_check` per fixture: `.claude/CLAUDE.md`, `.claude/AGENTS.md`, `.Claude/AGENTS.md`, `.claude/rules/x.md`, `.claude/CLAUDE.local.md`, FIFO `.envrc`, dangling `.mcp.json` link, `.claude/Rules/x.md`, a link to a directory named `.envrc`, a dangling `.gitattributes` link, FIFO `.gitattributes`) | `F/p3` | 0 | 2026-12-10T02:23:42Z | `F/p3/out.txt` |
| E7 | `timeout 300 bash probe.txt "$PWD"` (read-only `fo_check /workspace`; /workspace on main at 530b3b34) | `F/p4` | 0 | 2026-12-10T02:24:23Z | `F/p4/out.txt` |
| E8 | `timeout 120 env -u LC_ALL LANG=C.UTF-8 bash time.txt` on `/workspace`, twice each: 1fd5b8e8's tool vs HEAD's | `F/p4` | 0 | 2026-12-10T02:25:19Z | `F/p4/timing.txt` |
| E9 | `timeout 300 scripts/hermeticity-lint --root .`; `timeout 60 scripts/confine-tests.sh --probe` | worktree | 0; 3 | 2026-12-10T02:24:32Z, 02:24:42Z | `F/lint.txt`, `F/confine.txt` |
| E10 | `fo_cmd "" L <c>` on 10 command strings | `F/p6` | 0 | 2026-12-10T02:27:19Z | `F/p6/out.txt` |
| E11 | `fo_launch` on a lone `.MCP.json` with 90b2e60d's tool and with HEAD's | `F/p7` | 0 | 2026-12-10T02:27:26Z | `F/p7/out.txt` |
| E12 | `git archive 90b2e60d` (tool, launcher, tests), then `timeout 600 bats`; the same for 4d48214a (main's launcher plus facc8648's tool and tests) | `F/hist/t90`, `F/hist/t4d` | 0 (24/24 ok); 1 (24 not ok) | stamped in file | `F/bats-90b2e60d.txt`, `F/bats-4d48214a.txt` |
| E13 | `fo_launch` on an empty checkout with `FO_JQ=/nonexistent/jq`, on a 4-level checkout with `FO_MAX_DEPTH=2`, and on an empty checkout | `F/p8` | 0 | 2026-12-10T02:29:26Z | `F/p8/out.txt` |

All probe processes exited. `ps` before writing showed none left from `F`. Two early E3 attempts had shims that recursed into themselves, because `command -v find` in the session shell names a function. `timeout` killed both (exit 124), and `ps` confirmed nothing was left; they are not evidence. The fixture's `.claude/` files were written with the Write tool, because a Bash write naming them is blocked by a hook.

---

## Claim 1: "to be sourced by cc-isolated.sh from the directory it is installed in; not run on its own. It defines functions and defaults."

**Location:** `devcontainer-config/cc-first-open.sh:1-2`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the file's top level holds only assignments and function definitions, and that facc8648's wiring sources it from `CC_ISOLATED_DIR`. Does not establish the second unit's wiring as it will be built.
**Legibility-target:** for-orchestrator-synthesis

Top-level statements are `FO_*=` defaults (`:22-40`) and `fo_*() {` definitions. Nothing runs at source time (paraphrased — no quote available because the claim covers the absence of top-level commands across 397 lines). At facc8648 the launcher does `source "$CC_ISOLATED_DIR/cc-first-open.sh"` right after `cc-exit-scan.sh` (`git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh`, hunk `@@ -745,9 +749,11 @@`).

**Evidence:** `devcontainer-config/cc-first-open.sh:22-40`, facc8648 `devcontainer-config/cc-isolated.sh:752-756`

---

## Claim 2: "NOT YET WIRED: nothing sources or runs it and install.sh does not ship it."

**Location:** `devcontainer-config/cc-first-open.sh:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main (530b3b34) and the branch's non-doc files outside the tool and its tests. Does not count the tool's own bats file, which sources it; the claim's natural reading is about production code.
**Legibility-target:** for-orchestrator-synthesis

`git grep -n 'cc-first-open\|first-open\|fo_launch\|FO_CLAUDE' refs/heads/main -- devcontainer-config hooks scripts test` hits only `test/questions-doc.bats:30:### Q-001 · first-open-thing`, an unrelated fixture. The same grep at HEAD, outside the tool and its bats file, returns nothing (paraphrased — no quote available because the claim covers absence of code). Main's PAYLOAD:

```bash
# devcontainer-config/install.sh:121 (refs/heads/main)
PAYLOAD=(devcontainer.json Dockerfile init-firewall.sh cc-sni-proxy.py cc-isolated.sh cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh link-claude-home.sh egress claude-home)
```

E12 confirms it from the other side: facc8648's tests fail 24 of 24 against main's launcher (Claim 40).

**Evidence:** `devcontainer-config/install.sh:121` (main), `F/bats-4d48214a.txt`

---

## Claim 3: "The second unit (Q-435 [3]; research doc §9) makes it a host tool (decision log row 71): installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing."

**Location:** `devcontainer-config/cc-first-open.sh:4-5`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the references (Q-435 answered [3], log row 71, §9) and facc8648's wiring as the plan for the second unit. Does not establish that the second unit will be built that way.
**Legibility-target:** for-orchestrator-synthesis

The answers file on main reads `Q-435: [3]`. `docs/decisions/log.md:94` is `| 71 | 2026-10-14 | **Host-only tools are their own trust category ...`. At facc8648, `+  echo "cc-first-open.sh"` is added to `host_tool_files()` (which the bless hashes) and `+PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh ...)`. The launcher's `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then` precedes the `source`.

**Evidence:** `docs/decisions/log.md:94`, `docs/human-author/answers-12-09-26.txt:14`, `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh`

---

## Claim 4: "Off: claude starts with `--setting-sources user`, which drops the project's settings files (...), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and in every subagent it starts (probed on Claude Code 2.1.336 ...)"

**Location:** `devcontainer-config/cc-first-open.sh:9-14`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the 12-04 doc §1 records such a probe (two subagent kinds). Does not establish Claude Code's behaviour, nor "every" subagent kind.
**Legibility-target:** for-orchestrator-synthesis

The 12-04 doc's §1 table records the control run and the flag runs, including "an Agent-tool subagent that `cd`s into the other branch's worktree" and one "with `isolation: worktree`". Confirming it needs a live `claude` run, which this review does not make.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:24-33`

---

## Claim 5: "Settings are on when fo_scan counts nothing (...), or when the owner acknowledged the digest of exactly what it holds now"

**Location:** `devcontainer-config/cc-first-open.sh:14-17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two "on" routes in `fo_check`. Does not establish anything about the launcher. The missing qualifier: the check must also complete.
**Legibility-target:** for-author

`fo_check` refuses before it counts:

```bash
# devcontainer-config/cc-first-open.sh:309-320
fo_check() {
  fo_reset
  if ! command -v "$FO_JQ" >/dev/null 2>&1; then FO_ERR="jq is not installed on the host"; return 0; fi
  fo_scan "$1"
  [ -z "$FO_ERR" ] || return 0
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
  ...
  if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
  return 0
}
```
(excerpt elides `:315-317`, the digest and the FO_BAD return — read)

E13: an empty checkout with no jq prints `Project settings: OFF for this session (check incomplete: jq is not installed on the host).` A config-free checkout deeper than FO_MAX_DEPTH prints `OFF ... deeper than FO_MAX_DEPTH (2 levels)`, while fo_scan counts nothing. So "counts nothing" is necessary but not sufficient. The precise version: "on when the check completes and counts nothing". The next header sentence covers only failures "in those files". The gap fails closed; it is a comment qualifier only.

**Evidence:** `devcontainer-config/cc-first-open.sh:309-320`, `F/p8/out.txt`

---

## Claim 6: "(its walk and case arms are the list: settings files, .mcp.json, skills, subagents, commands and workflows in any case or spelling, links under .claude, linked instruction files and non-regular files all count)"

**Location:** `devcontainer-config/cc-first-open.sh:14-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named kind against the find expression (`:229-235`) and the case arms (`:256-283`). "Non-regular" is read as device, FIFO or socket, the code's own sense (`:251`). Does not establish: the list is not exhaustive and does not claim to be. Not named but also counted: other files under `.claude/` that the generic arm receives (`.claude/AGENTS.md`, `.claude/CLAUDE.local.md`, a non-ASCII name such as `.claude/hooks/café.sh`). A dangling link or a link to a directory under an advisory name (`.gitattributes`, `.envrc`) is not counted (E6 f9, f10). Nor does it establish what a non-ASCII-folding filesystem loads.
**Legibility-target:** for-orchestrator-synthesis

Walk predicates: `-ipath '*/.claude/settings.json' -o -ipath '*/.claude/settings.local.json' -o -ipath '*/.claude/skills/*' -o -ipath '*/.claude/agents/*' -o -ipath '*/.claude/commands/*' -o -ipath '*/.claude/workflows/*'`, `\( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \)`, `-iname '.mcp.j*on' -o -ipath '*/.claude/*[! -~]*'` (`:229-232`). Every arm that receives these increments `FO_NCONF`: the settings arm (`:257-258`), the generic `.claude` arm (`:265-266`) and the fall-through `*)` (`:283`). A linked instruction file is counted by `fo_linked` (`:215-216`). A device, FIFO or socket is counted before the arms (`:252-253`).

E6 results: FIFO `.envrc` gives `nconf=1 BAD: .envrc (not a regular file)`; FIFO `.gitattributes` gives `nconf=1`; a dangling `.mcp.json` link gives `nconf=1 BAD: .mcp.json (not a regular file)`. The case-and-spelling bats case (E1 #14) covers `.Claude/skills`, `Settings.json`, `Workflows`, `ſkills`, `.mcp.jſon` and `.MCP.json`. Case #4 covers a link under `.claude` (acknowledgeable), and case #22 a linked `.claude` (refused).

**Evidence:** `devcontainer-config/cc-first-open.sh:229-235`, `:250-283`, `:213-217`, `F/p3/out.txt`, `F/bats-default.txt`

---

## Claim 7: "Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)"

**Location:** `devcontainer-config/cc-first-open.sh:18-19`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unparseable JSON, unmodelled keys and hook types, caps, timeouts, unreadable paths and jq failure, each named on the OFF line or in "Cannot be acknowledged". Does not establish Claude Code's own reading of the same files.
**Legibility-target:** for-orchestrator-synthesis

An unmodelled value becomes `FO_BAD+=(...)`, printed under "Cannot be acknowledged". `fo_launch` hides the `--trust-config` line when `FO_BAD` is non-empty (`:365`). A read failure sets `FO_ERR`, and `fo_launch` prints `"Project settings: OFF for this session (check incomplete: $(fo_vis "$FO_ERR"))."` (`:356`). Bats cases 7, 11, 12, 13, 14 and 19 exercise these paths, and all pass (E1, E2).

**Evidence:** `devcontainer-config/cc-first-open.sh:346-369`, `test/cc-first-open.bats:67-86`, `:141-155`, `:254-267`, `F/bats-default.txt`

---

## Claim 8: "instruction files (unless linked, or under .claude outside its rules) and imports that may leave the checkout are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the instruction-file arms (`:264`, `:273-276`) and the generic arm (`:265`). Does not establish behaviour on a case-insensitive filesystem.
**Legibility-target:** for-author

The exception is one name too wide. `.claude/CLAUDE.md` sits under `.claude`, outside its rules, yet its arm only lists it:

```bash
# devcontainer-config/cc-first-open.sh:264
      */.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p" ;;
```

E6 results:
- `.claude/CLAUDE.md` alone: `f1: state=on nconf=0`, `INSTR: .claude/CLAUDE.md` (listed, not gated).
- `.claude/AGENTS.md` alone: `f2: state=off nconf=1`, with INSTR empty (gated, not listed).
- `.claude/CLAUDE.local.md` alone: `f5: state=off nconf=1` (gated, not listed).
- `.claude/rules/x.md` alone: `f4: state=on`, listed.
- `.Claude/AGENTS.md` (a case variant of the directory): `f3: state=on`, listed, not gated, unlike the exact-case `.claude/AGENTS.md`.

The precise version: "unless linked, or under .claude other than its rules and its CLAUDE.md". The clause fails closed and the gated names are only counted, so this is a wording gap, not a defect.

**Evidence:** `devcontainer-config/cc-first-open.sh:264-276`, `F/p3/out.txt`

---

## Claim 9: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two external functions the tool calls. Does not establish that no other external name is used.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-exit-scan.sh:1069-1071` is `scan_vis() { LC_ALL=C tr -c '[:print:]\n' '?' }`. `devcontainer-config/cc-isolated.sh:85-87` is `projects_dir() { echo "$(config_dir)/projects" }`. The tool calls `scan_vis` at `:48` and `:337`, and `projects_dir` at `:306` and `:391`.

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069-1071`, `devcontainer-config/cc-isolated.sh:85-87`

---

## Claim 10: FO_MAX_DEPTH "directory levels the walk reads"; FO_MAX_FILES "matching files"; FO_MAX_BYTES "size of one settings or .mcp.json file"; FO_MAX_READ "size of any checkout file the check reads"

**Location:** `devcontainer-config/cc-first-open.sh:22-25`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cap's use site. FO_MAX_READ covers every walked regular file before its arm reads it, and every named script in `fo_rec`. Does not establish anything about the time a capped read takes.
**Legibility-target:** for-orchestrator-synthesis

The caps apply at these sites:
- Depth: `find . -maxdepth "$FO_MAX_DEPTH"` plus a `-mindepth "$((FO_MAX_DEPTH + 1))" -print -quit` check (`:229`, `:238`).
- File count: `[ "$(tr -cd '\0' < "$list" | wc -c)" -gt "$FO_MAX_FILES" ]` (`:242`).
- Settings size: `if [ "$(wc -c < "$FO_WS/$f")" -gt "$FO_MAX_BYTES" ]` in `fo_jq` only (`:122`).
- Read size: `[ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]` before any arm (`:254`), and `[ "$(stat -c %s -- "$r")" -le "$FO_MAX_READ" ]` in `fo_rec` (`:191`).

`FO_INSTALL` entries are only tested with `-e`, never read. Bats #11 and #15 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:122`, `:191`, `:229-243`, `:254-255`, `F/bats-default.txt`

---

## Claim 11: FO_TIMEOUT "seconds for each walk, and for the check's reads after them (checked per file, record and named script; the screen's print is not)"

**Location:** `devcontainer-config/cc-first-open.sh:26-27`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both walks' `timeout`, `FO_END` and the three `fo_due` sites plus the final one. Does not establish that a single slow read is interrupted: the deadline is checked between reads, which is what "checked" says.
**Legibility-target:** for-orchestrator-synthesis

The deadline appears in these places:
- Both walks run under `timeout "$FO_TIMEOUT" find` (`:229`, `:238`).
- `FO_END=$((SECONDS + FO_TIMEOUT))` is set after the walks (`:247`).
- `! fo_due || break` runs per file (`:250`) and per record (`fo_jq` `:166`), and `! fo_due || break; fo_rec "$p"` per named script (`:287`).
- `fo_screen` has no `fo_due` (`:322-340`).

Bats #12 and #13 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:229-292`, `:166`, `F/bats-default.txt`

---

## Claim 12: "Project env keys that may be acknowledged: none of them changes what a command resolves to or loads (...). Padded with spaces for whole-word matching."

**Location:** `devcontainer-config/cc-first-open.sh:29-31`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the whole-word matching and the absence of loader variables (PATH, BASH_ENV, NODE_OPTIONS, LD_PRELOAD, PYTHONPATH, GIT_CONFIG_*) from the list. Does not establish what Claude Code does with each listed key.
**Legibility-target:** for-orchestrator-synthesis

jq matches with `def on($list; $w): $list | split(" ") | any(.==$w);` (`:128`), which is an exact element match. The list holds only timeout, token, telemetry and traffic keys (`:32`). Bats #7 refuses `PATH` and `NODE_OPTIONS` and accepts `BASH_DEFAULT_TIMEOUT_MS`.

**Evidence:** `devcontainer-config/cc-first-open.sh:32`, `:128`, `:141-142`

---

## Claim 13: "Settings keys that run nothing. Anything not here, in FO_HELPERS, or one of hooks, statusLine, env, enabledPlugins and extraKnownMarketplaces is unmodelled."

**Location:** `devcontainer-config/cc-first-open.sh:33-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the jq dispatch, which ends in `["BAD","settings key "+$k+" (not on the reviewed list)",""]`. Does not establish that every FO_INERT key runs nothing in Claude Code.
**Legibility-target:** for-orchestrator-synthesis

The dispatch at `:129-144` is `if on($inert; $k) then empty elif $k == "hooks" ... elif $k == "statusLine" ... elif on($helpers; $k) ... elif $k == "env" ... elif $k == "enabledPlugins" or $k == "extraKnownMarketplaces" then ["FETCH",...] else ["BAD","settings key "+$k+...] end`. Bats #7's `futureKey` is refused.

**Evidence:** `devcontainer-config/cc-first-open.sh:128-144`

---

## Claim 14: FO_CLAUDE "narrowed until fo_launch widens it"

**Location:** `devcontainer-config/cc-first-open.sh:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the source-time default and the only widening assignment. Does not establish that the launcher reads the variable (unwired).
**Legibility-target:** for-orchestrator-synthesis

`FO_CLAUDE=(--setting-sources user)` is set at source time (`:40`) and again at `fo_launch` entry (`:347`). The only widening is `FO_CLAUDE=()` under `if [ "$FO_STATE" = on ]` (`:349-350`). Bats #2 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:40`, `:346-353`

---

## Claim 15: fo_vis "Backslash, newline and CR are escaped first, so a value from the checkout cannot start a line of its own; scan_vis then turns other non-printing bytes into '?'"

**Location:** `devcontainer-config/cc-first-open.sh:42-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_vis` and its callers in `fo_group`, `fo_screen` and `fo_launch`. Does not establish the full-print path (`:337`), which pipes through `scan_vis` only, with a 4-space indent per jq line.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:44-48
fo_vis() {
  local s="$1"
  s="${s//\\/\\\\}"; s="${s//$'\n'/\\n}"; s="${s//$'\r'/\\r}"
  printf '%s\n' "$s" | scan_vis
}
```

Bats #24 (newline in a command and in a file name) passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:44-48`, `test/cc-first-open.bats:369-382`

---

## Claim 16: fo_target "set FO_T to the checkout-relative path of the regular file TOKEN names, resolved from ROOT (...); return 1 when it is not one inside the checkout. @R stands for $CLAUDE_PROJECT_DIR, /workspace/ for the container's mount point."

**Location:** `devcontainer-config/cc-first-open.sh:55-58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four case arms, the `readlink -f` containment and the `-f` test. Note that `@R/` resolves from ROOT, the settings file's directory, while `/workspace/` resolves from the checkout root. Does not establish what `$CLAUDE_PROJECT_DIR` is for a nested settings file at runtime.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-first-open.sh:59-71
fo_target() {
  local t="$2" p r
  case "$t" in
    @R/*) p="${1:+$1/}${t#@R/}" ;;
    /workspace/*) p="${t#/workspace/}" ;;
    /*|@*|-*|'') return 1 ;;
    *) p="${1:+$1/}$t" ;;
  esac
  r="$(readlink -f -- "$FO_WS/$p")" || return 1
  case "$r" in "$FO_WSR"/*) ;; *) return 1 ;; esac
  [ -f "$r" ] || return 1
  FO_T="${r#"$FO_WSR"/}"
}
```

**Evidence:** `devcontainer-config/cc-first-open.sh:59-71`

---

## Claim 17: fo_prog "A command is acknowledgeable only as an in-checkout file (a path with a slash), or a reviewed interpreter whose first argument is one (`node inspect x.js` names none). Everything else is in FO_BAD."

**Location:** `devcontainer-config/cc-first-open.sh:73-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `fo_prog`'s two accept branches and its else branch. Does not establish what an accepted script itself runs (a stated residual).
**Legibility-target:** for-orchestrator-synthesis

The two accept branches: `if [[ "${1:-}" == */* ]] && fo_target "$root" "$1"; then :` and `elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [[ "${2:-}" == */* ]] && fo_target "$root" "$2"; then :`. Anything else gets `FO_BAD+=(...)` and `return 0` (`:76-86`). Bats #10's `node inspect tools/srv.js` is refused with the allowlist text.

**Evidence:** `devcontainer-config/cc-first-open.sh:76-86`, `test/cc-first-open.bats:183-195`

---

## Claim 18: fo_cmd "Only $CLAUDE_PROJECT_DIR (quoted, braced or bare; "${CLAUDE_PROJECT_DIR}"/x is not) and plain or wholly double-quoted words are modelled: other shell syntax (a variable, quoting inside a word, sh -c, a pipe, a newline) is unacknowledgeable. A literal @ is refused before @R stands in ... and so is a first word holding ="

**Location:** `devcontainer-config/cc-first-open.sh:88-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 10 spellings in E10 plus bats #8, #9 and #18. `sh -c` is refused by the allowlist arm, not by the character class; both are "unacknowledgeable". Does not establish anything about shell syntax inside an accepted script.
**Legibility-target:** for-orchestrator-synthesis

E10 output:
- `"${CLAUDE_PROJECT_DIR}"/x` gets `BAD ... (shell syntax the check does not model)`.
- `"${CLAUDE_PROJECT_DIR}/x"`, `"$CLAUDE_PROJECT_DIR"/x`, `${CLAUDE_PROJECT_DIR}/x` and `$CLAUDE_PROJECT_DIR/x` each give `RUN=... -> x`.
- `sh -c ./x` and `sh -c "$CLAUDE_PROJECT_DIR"/x` get `BAD ... (not an in-checkout file named by a path with a slash, ...)`.
- `bash "$CLAUDE_PROJECT_DIR"/x | cat` gets `BAD ... (shell syntax ...)`.
- A tab gets `BAD ... (spans lines)`.

The `@` and `=` refusals are `if [[ "$c" == *@* ]]` (`:96`) and `if [[ "${w[0]:-}" == *=* ]]` (`:100`). Bats #18 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:94-116`, `F/p6/out.txt`

---

## Claim 19: "Claude Code runs these in the session's current directory, which a cd moves: only a script anchored at the project root resolves to the file digested."

**Location:** `devcontainer-config/cc-first-open.sh:109-110`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The code side is verified: only `@R/` or `/workspace/` words reach `fo_prog` (`:112`). Does not establish Claude Code's hook working directory, which needs a live run.
**Legibility-target:** for-orchestrator-synthesis

`if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then ... return 0; fi` (`:112-114`) refuses every other first word or interpreter script. The cwd half is a claim about Claude Code (12-04 doc, decision 3).

**Evidence:** `devcontainer-config/cc-first-open.sh:109-115`

---

## Claim 20: "Never a jq `.` followed by a blank after `|`, `(`, `;`, `{` or a word such as if/then/else: cc-verify.sh's source_lines_ok reads it as a dot source."

**Location:** `devcontainer-config/cc-first-open.sh:124-125`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence and regex of `source_lines_ok`. Does not establish that this file's jq programs pass it (tested by the second unit's `cc-host-tool-sources.bats` once wired).
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/cc-verify.sh:60
      if [[ "$line" =~ (^|[\;\&\|\{\(\!\`]|then|do|else|if|elif|while|until|time)[[:space:]]*(builtin[[:space:]]+|command[[:space:]]+|\\)?(source|\.)[[:space:]] || ...
```
(excerpt from `source_lines_ok` `:50-71` — read)

**Evidence:** `devcontainer-config/cc-verify.sh:43-71`

---

## Claim 21: "Whole output to a file first, so a jq that fails partway is an error, never a shorter list of records (H2)."

**Location:** `devcontainer-config/cc-first-open.sh:158-159`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the modelling jq and the per-server argv jq, which refuses an empty result. Does not establish anything about the screen's `jq .` print.
**Legibility-target:** for-orchestrator-synthesis

`if ! "$FO_JQ" -j ... > "$recs" 2>/dev/null; then rm -f "$recs"; FO_ERR="jq could not read $f"; return 1` (`:161-164`). Bats #19 (a jq that exits 5) passes, with `check incomplete: jq could not read .mcp.json`.

**Evidence:** `devcontainer-config/cc-first-open.sh:158-181`, `test/cc-first-open.bats:310-323`

---

## Claim 22: fo_rec "a digest record — path, executable bit and content hash — for a checkout-relative path that must resolve to a regular file inside the checkout."

**Location:** `devcontainer-config/cc-first-open.sh:184-185`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record's fields and the containment and regular-file checks. Does not establish anything about the digest's sort or framing (`:315`).
**Legibility-target:** for-author

The record has four fields, not three. It also carries the resolved target path:

```bash
# devcontainer-config/cc-first-open.sh:195
  printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"
```

So retargeting a link inside the checkout changes the digest even when the target's content is equal. The precise version: "path, resolved target, executable bit and content hash". "Executable bit" is `[ -x "$r" ]` (executable by the running user). The containment and regular-file checks are as stated (`:188-190`).

**Evidence:** `devcontainer-config/cc-first-open.sh:186-197`

---

## Claim 23: fo_frontmatter_runs "true when FILE's front matter (between the first two --- lines) names hooks or mcpServers ... as a plain, quoted or tagged key (indented, a blank before the colon, in a flow mapping, CRLF or a byte-order mark). A line that could spell a key some other way (...) counts as naming them"

**Location:** `devcontainer-config/cc-first-open.sh:199-204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 13 spellings in bats #20 and its negative case. Does not establish YAML spellings outside those (override-log 2026-12-07 row on CR-only endings and the `--- !!map` opener).
**Legibility-target:** for-orchestrator-synthesis

The awk program (`:206-210`) exits 1 at a non-`---` first line or at the closing `---`, and `END { exit !found }` preserves the result. The key regex is `(^|[ \t{,?])["']?(hooks|mcpServers)["']?[ \t]*:`, and the other-spelling arm is `/\\/ || /(^|[{,])[ \t]*(-[ \t]+)*[?*&%]/`. This awk is a child of fo_scan, so E3 shows it running with `LC_ALL=C`. Bats #20 passes in all four locale runs.

**Evidence:** `devcontainer-config/cc-first-open.sh:205-211`, `test/cc-first-open.bats:325-339`, `F/bats-LANG_C_UTF-8.txt`

---

## Claim 24: fo_linked "an instruction file that is a link counts as configuration, so it is digested and one leaving the checkout cannot be acknowledged."

**Location:** `devcontainer-config/cc-first-open.sh:213-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers links named CLAUDE.md, CLAUDE.local.md and AGENTS.md (exact case) and links under `.claude/rules/` and `.claude/CLAUDE.md`. Does not establish anything about case variants of those names.
**Legibility-target:** for-orchestrator-synthesis

`[ -L "$FO_WS/$1" ] || return 0; FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true` (`:216-217`). `fo_rec` adds `(a link or path leaving the checkout)` to FO_BAD. Bats #21 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:215-218`, `test/cc-first-open.bats:341-353`

---

## Claim 25: `local -x LC_ALL=C  # exported: find's folding and ranges, ${p,,}, grep, awk and jq ignore the host's locale`

**Location:** `devcontainer-config/cc-first-open.sh:226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every child that fo_scan and its callees (`fo_jq`, `fo_rec`, `fo_frontmatter_runs`, `fo_linked`) spawn, bash's own `${p,,}` and `[[ ]]` ranges inside fo_scan, and the caller's LC_ALL being restored after return. Does not establish anything about children spawned after fo_scan returns: `fo_check`'s `sha256sum`/`cut` and `fo_screen`'s `jq .` and `awk` run in the host locale. Its `sort` is pinned separately (`LC_ALL=C sort -u`, `:315`), and `scan_vis` pins its own `tr`. The comment is scoped to fo_scan and claims nothing about those. The `readlink -f` at `:225` runs before the pin, which is harmless for a path resolution.
**Legibility-target:** for-orchestrator-synthesis

E3, run A (`env -u LC_ALL LANG=C.UTF-8`). Every child during fo_scan logged `LC_ALL=C`: `timeout`, both `find`s, `tr`, `wc`, `stat`, `head`, both `grep`s, `cut`, `readlink`, `sha256sum`, the frontmatter `awk`, the two `jq` calls in `fo_jq`, and `sort`. After that, `sha256sum LC_ALL=UNSET`, `cut LC_ALL=UNSET`, `jq LC_ALL=UNSET` and `awk LC_ALL=UNSET` (fo_check's digest and fo_screen's print), then `grep LC_ALL=UNSET`. `declare -p LC_ALL` after return gives `declare: LC_ALL: not found`, so it is unset again. Run B (`LC_ALL=C.UTF-8` exported) gives the same pattern, and after return `declare -x LC_ALL="C.UTF-8"`.

E4: `${x,,}` on `İÄ` gives `69 c3 a4` before, `c4 b0 c3 84` inside `f(){ local -x LC_ALL=C; ...}` (no folding of non-ASCII), and `69 c3 a4` after return. So bash's setlocale follows the local and is restored.

**Evidence:** `devcontainer-config/cc-first-open.sh:224-293`, `F/p1/runA.txt`, `F/p1/runA-log.txt`, `F/p1/runB.txt`, `F/p1/runB-log.txt`, `F/p2-out.txt`

---

## Claim 26: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:251`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers walked paths (the test precedes every arm) and named scripts (`fo_target` and `fo_rec` require `-f`). Does not establish anything about a FIFO the walk does not match, which is never opened anyway.
**Legibility-target:** for-orchestrator-synthesis

`if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue` (`:252-253`). Bats #16 (`/dev/zero` links at `.mcp.json` and `AGENTS.md`, under `timeout 20`) passes. E6 FIFOs at `.envrc` and `.gitattributes` returned promptly with `(not a regular file)`.

**Evidence:** `devcontainer-config/cc-first-open.sh:250-255`, `F/p3/out.txt`

---

## Claim 27: "@ imports that may resolve outside the checkout: named, never read."

**Location:** `devcontainer-config/cc-first-open.sh:274`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the import grep and its caps. Does not establish anything about in-checkout imports (not listed) or what Claude Code resolves.
**Legibility-target:** for-orchestrator-synthesis

`grep -oE '(^|[[:space:]])@(~|/|[^[:space:]]*\.\./)[^[:space:]]*' "$FO_WS/$p" 2>/dev/null | head -n "$FO_SHOW" | cut -c1-500` adds to FO_INSTR only. No read of the target exists (`:275-276`). Bats #25 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:273-276`

---

## Claim 28: "fo_due || true  # an overrun in the last file, record or script is reported too"

**Location:** `devcontainer-config/cc-first-open.sh:292`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the final `fo_due` setting FO_ERR. Does not establish timing precision (bats #12 is load-sensitive, per rubric C21).
**Legibility-target:** for-orchestrator-synthesis

The second half of bats #12 ("the only file: a final check sees the overrun") passes in all four runs.

**Evidence:** `devcontainer-config/cc-first-open.sh:220-221`, `:292`, `test/cc-first-open.bats:213-221`

---

## Claim 29: "fo_launch WS PID: called by the launch action before the container starts"; "FO_CLAUDE is read by cc-isolated.sh"; "the launcher calls this left of `||`, where errexit is off"

**Location:** `devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers facc8648's wiring as the intended callers. Does not establish anything true of main today.
**Legibility-target:** for-orchestrator-synthesis

On main nothing calls `fo_launch` or `fo_trust`, or reads `FO_CLAUDE` (Claim 2). The present tense is qualified only by the header's "NOT YET WIRED". At facc8648 each holds:
- `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` sits at `:927`, before `devcontainer up` at `:974`/`:979`.
- `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"` reads the variable.
- `fo_trust "$ws" "$pid" "$fo_digest" || trc=$?` is the `||` call.

Rubric A5 acknowledged this, and §9's last bullet lists re-checking these comments.

**Evidence:** facc8648 `devcontainer-config/cc-isolated.sh:887`, `:926-927`, `:1018`, `docs/working/research-2026-12-04-first-open-check-build.md:173`

---

## Claim 30: fo_launch "it starts narrowed, and only a completed check widens it"; fo_trust "record an acknowledgement, only of the digest the checkout has now and only when everything in it is modelled"

**Location:** `devcontainer-config/cc-first-open.sh:343-344`, `:371-372`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both functions end to end. Does not establish anything about concurrent edits between fo_trust's recompute and its write (a stated residual).
**Legibility-target:** for-orchestrator-synthesis

`fo_check` sets `FO_STATE=on` only after `[ -z "$FO_ERR" ] || return 0` (`:313-314`). `fo_trust` re-runs `fo_check` and refuses on FO_ERR, on non-empty FO_BAD and on `[ "$3" != "$FO_DIGEST" ]` before writing (`:377-388`). Bats #4, #5, #7 and #17 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:309-320`, `:346-397`

---

## Claim 31: FP-210 "config-file-name-matched-case-sensitively-so-a-variant-such-as-.MCP.json-read-as-no-configuration-and-settings-went-on-while-a-case-insensitive-filesystem-loads-it cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-12-09-first-open-host-tool.md"

**Location:** `docs/failure-patterns.md:352`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symptom on the pre-fix tool, the fixed behaviour, the vocabulary and the ref. Does not establish that Claude Code on a case-insensitive filesystem loads `.MCP.json`.
**Legibility-target:** for-orchestrator-synthesis

E11, lone `.MCP.json`: 90b2e60d's tool prints `Project settings: on (no settings file, .mcp.json, skill, subagent, command or workflow).`, while HEAD's prints `Project settings: OFF for this session`. `guard-misses-subject` is vocabulary row 17 and `fail-closed` is row 25 (`docs/failure-patterns.md:61`, `:88`). The ref file exists and records R1.

**Evidence:** `docs/failure-patterns.md:61`, `:88`, `:352`, `F/p7/out.txt`

---

## Claim 32: Rubric A17 and research doc pass 5: the pass-4 pin `local LC_ALL=C` was not exported, so the walk's find, grep, awk and jq followed the host's locale unless the caller exported LC_ALL; fixed by `local -x LC_ALL=C`

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:39`, `docs/working/research-2026-12-09-first-open-host-tool.md:69`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pre-fix mechanism (including the caller-exported case) and the fix. The timing part is Claim 33 and the dotless-i inference is Claim 44.
**Legibility-target:** for-orchestrator-synthesis

E5, `f(){ local LC_ALL=C; bash -c 'echo $LC_ALL'; }`: with LC_ALL unset the child sees `UNSET`; with `LC_ALL=C.UTF-8` exported it sees `C`. This matches "unless the caller exported LC_ALL". The fix is verified in Claim 25.

**Evidence:** `F/p5-out.txt`, `F/p1/runA-log.txt`, `devcontainer-config/cc-first-open.sh:226`

---

## Claim 33: A17 "a UTF-8 walk is about twice as slow"; research doc "On a UTF-8 host this also halves the walk's time (performance: 5.0-5.8 s to 3.4 s on the owner's checkout under bfs)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:39`, `docs/working/research-2026-12-09-first-open-host-tool.md:69`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a whole-`fo_check` timing on /workspace (main 530b3b34) under GNU find, `LANG=C.UTF-8`, LC_ALL unset. Does not establish the bfs figures or host hardware.
**Legibility-target:** for-author

E8: 1fd5b8e8's tool took `5.82` and `5.98` s, and HEAD's took `3.69` and `3.44` s, both 34 counted. That is a 1.6-1.7x speedup, a 38-42% cut. The doc's own figures (5.0-5.8 to 3.4) are a 32-41% cut. "Halves" and "about twice" round up. The precise version: "about a third to two-fifths faster". The direction and mechanism are right. Whether the critic's walk ran under bfs cannot be checked here. In bash, `find` is GNU findutils (see Claim 50).

**Evidence:** `F/p4/timing.txt`

---

## Claim 34: Rubric A18: `.claude/AGENTS.md` and `.claude/CLAUDE.local.md` counted but not listed; `.claude/rules/café.md` not counted; "Counting `.claude/AGENTS.md` without listing it stays (fails closed)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named files at HEAD. The "Fixed" status's own text (the instruction clause "names the exception") is verdicted in Claim 8.
**Legibility-target:** for-orchestrator-synthesis

E6: `.claude/AGENTS.md` gives `state=off nconf=1` with INSTR empty, and `.claude/CLAUDE.local.md` gives `state=off nconf=1` with INSTR empty. A `.claude/rules/*` path is taken by `-path '*/.claude/rules/*'` and the arm `*/.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p"` (`cc-first-open.sh:264`), so it is not counted.

**Evidence:** `F/p3/out.txt`, `devcontainer-config/cc-first-open.sh:232`, `:264`

---

## Claim 35: Rubric C17 "one lead, 'another case or spelling of a configuration name'; the generic arm adds the non-ASCII clause, so two texts remain"; research doc "Two refusal texts remain, sharing their lead"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:64`, `docs/working/research-2026-12-09-first-open-host-tool.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two refusal strings. Does not establish other refusal texts (C18).
**Legibility-target:** for-orchestrator-synthesis

`:268`: `FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")`. `:283`: `FO_BAD+=("$p (another case or spelling of a configuration name: not modelled)")`.

**Evidence:** `devcontainer-config/cc-first-open.sh:268`, `:283`

---

## Claim 36: Rubric C19 "§9 bullet; `fo_scan` pinned `LC_ALL=C`, but not exported until the pass-5 fix (A17)"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:66`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the §9 deferred-items bullet and the pin history (`git diff 1fd5b8e8 3b73e745`). Does not establish more than that.
**Legibility-target:** for-orchestrator-synthesis

The diff changes `-  local list err rc p d deep LC_ALL=C` to `+  local list err rc p d deep; local -x LC_ALL=C`. §9's bullet beginning "The items the 2026-12-09 review loop deferred to this unit" is at `docs/working/research-2026-12-04-first-open-check-build.md:174`.

**Evidence:** `devcontainer-config/cc-first-open.sh:226`, `docs/working/research-2026-12-04-first-open-check-build.md:174`

---

## Claim 37: Rubric C21 "The printed 'on' line names fewer kinds than the header; `python3 run.py "$CLAUDE_PROJECT_DIR"/x` gets the allowlist reason"

**Location:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two checkable parts. Does not cover the design remarks (an interpreter's script position, test 12's load sensitivity).
**Legibility-target:** for-orchestrator-synthesis

The on line, `"Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude)."` (`:352`), omits linked instruction files and non-regular files, which the header names. E10: `python3 run.py "$CLAUDE_PROJECT_DIR"/x` gets `BAD ... (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)`.

**Evidence:** `devcontainer-config/cc-first-open.sh:352`, `F/p6/out.txt`

---

## Claim 38: 12-04 doc §9: branch "brings over from facc8648 only `cc-first-open.sh`, `test/cc-first-open.bats`, this doc, the review records it cites ... and the override-log rows"; "Its tests source `cc-isolated.sh` ... then the tool itself ...; the cases are otherwise as at facc8648, except the device-link case's `bash -c`"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:159-161`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit 4d48214a's file list and the 4d48214a..90b2e60d test diff. Later review-loop cases are named as such by the same paragraph.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 4d48214a` lists the tool (398), the tests (388), the 12-04 doc, 16 review files and `docs/reviews/override-log.md | 13 +`. The test diff 4d48214a..90b2e60d adds `source "$CONFIG_SRC/cc-first-open.sh"` in setup, rewrites the header and changes only the device-link `bash -c` line.

**Evidence:** `git show --stat 4d48214a`, `git diff 4d48214a 90b2e60d -- test/cc-first-open.bats`

---

## Claim 39: 12-04 doc §9 "What the second unit wires": `cc-isolated.sh` (+19 / -8) items; install.sh PAYLOAD; hook `host_tools` and header list; tests (incl. "facc8648 adds no `--trust-config` case"); guide section and refusal row

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-172`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every listed item against `git diff 22e0d3bb facc8648`. Does not establish that this list is complete for the wiring yet to be built (the deferred A9, A15 and C15 items are listed separately).
**Legibility-target:** for-orchestrator-synthesis

The diff matches the list:
- `cc-isolated.sh` numstat is `19 8`. The diff adds `cc-first-open.sh` to `host_tool_files()` and to both `verify_host_tools` calls, and adds `source "$CC_ISOLATED_DIR/cc-first-open.sh"` after `cc-exit-scan.sh`.
- It adds `--trust-config` usage text, parsing (`action="trust"`) and dispatch `fo_trust ... || trc=$?`.
- `fo_launch` comes before `devcontainer up`, and `"${FO_CLAUDE[@]}"` is on the exec.
- The refusal text gains "or acknowledge", and `compgen -G "$pd/*.profile"` replaces the `ls -A` check.
- install.sh PAYLOAD and the hook's `host_tools` regex plus header gain the name.

The tests change in `cc-isolated-functions.bats` (stub, pins, `--list`, the no-config and narrowed cases), `cc-verify.bats` and `install-host.bats`. Every `trust-config` hit in facc8648's test diff is in `cc-first-open.bats`, none in `cc-isolated-functions.bats`. The guide adds "## Project settings: the first-open check" and the "refusing to launch, probe, register or acknowledge" row.

**Evidence:** `git diff 22e0d3bb facc8648 -- devcontainer-config/cc-isolated.sh devcontainer-config/install.sh hooks/live-verify-gate.sh test/ guides/cc-isolated-usage.md`

---

## Claim 40: 12-09 doc Research: facc8648's diff (tool 398, tests 388, wiring, three other test files, guide); "Main has not touched `hooks/live-verify-gate.sh` since 22e0d3bb"; "the old branch's 13 rows"; "all 24 cases failed ... (23 with `fo_launch: command not found`, one on an unset `FO_CLAUDE`)"; "`test/hooks/live-verify-gate.bats:396` pins ..."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:12-14`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each count and reference against git and E12. The "both directions" of the pin is not re-derived beyond the test's title and comment.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat 22e0d3bb facc8648` shows `cc-first-open.sh | 398`, `test/cc-first-open.bats | 388`, the three other test files, the guide and `override-log.md | 13 +`. `git log 22e0d3bb..refs/heads/main -- hooks/live-verify-gate.sh` is empty. E12 (4d48214a, main's launcher) gives 24 `not ok`, 23 with `fo_launch: command not found`, and #2 failing on `` `[ "${FO_CLAUDE[*]}" = "--setting-sources user" ]' failed ``. `test/hooks/live-verify-gate.bats:396` is `@test "the hook's host_tools regex names exactly host_tool_files, no more" {`.

**Evidence:** `F/bats-4d48214a.txt`, `test/hooks/live-verify-gate.bats:396`

---

## Claim 41: 12-09 doc Verification: "`scripts/confine-tests.sh --probe` exit 3: 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.' ... `scripts/hermeticity-lint --root .` (passes, 140 files)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands in this container as of 2026-12-10T02:24Z. Does not establish results on a host or CI runner.
**Legibility-target:** for-orchestrator-synthesis

E9 printed `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` (exit 0), and `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (exit 3).

**Evidence:** `F/lint.txt`, `F/confine.txt`

---

## Claim 42: 12-09 doc: "24 pass at 90b2e60d; 25 after the pass-1 fixes and after the final-pass fixes"; "Size: 791 ... at 90b2e60d (399, 392); 800 after the pass-1 fixes (396 and 404), and 800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:25-26`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at 90b2e60d, d33c68a1 and 3b73e745, using step 1a's numstat command at HEAD. Does not establish any count at intermediate commits other than by line count.
**Legibility-target:** for-orchestrator-synthesis

The re-derived counts:
- E12 runs 90b2e60d's suite at `24` ok, exit 0. E1 and E2 run HEAD's at `25`.
- `wc -l` gives 90b2e60d `399 392`, d33c68a1 `396 404`, and bee9faa8, 1fd5b8e8 and 3b73e745 `397 403`.
- Step 1a's `git diff --numstat refs/heads/main...HEAD -- ':(top)' ':(top,exclude)docs/' ...` gives `800`.

**Evidence:** `F/bats-90b2e60d.txt`, `F/bats-default.txt`, `/home/node/.claude/workflows/pr-prep.md:91`

---

## Claim 43: 12-09 doc pre-mortem fallback: "no `docs/working/pre-mortem-*.md` for this branch; the one present belongs to another"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files present at HEAD.
**Legibility-target:** for-orchestrator-synthesis

`ls docs/working/pre-mortem-*.md` lists only `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` (paraphrased — no quote available because the claim is about directory contents).

**Evidence:** `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`

---

## Claim 44: 12-09 doc pass 5: "Under a dotless-i locale the old walk might have missed `.claude/SKILLS/` (inferred; no such locale here)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:69`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond the claim's own hedge. A test needs a tr_TR locale, which this container lacks.
**Legibility-target:** for-orchestrator-synthesis

`locale -a` lists only `C`, `C.utf8` and `POSIX` (paraphrased — no quote available because this is environment output, not code). The claim itself is marked inferred.

**Evidence:** `docs/working/research-2026-12-09-first-open-host-tool.md:69`

---

## Claim 45: 12-09 doc pass 4: "`fo_scan` runs with `LC_ALL=C`, so the byte ranges and `${p,,}` do not depend on the host's locale; the suite passes under `C` and `C.UTF-8`."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Holds at HEAD (Claim 25) and in both named locales (E2). Does not establish anything about the state at 1fd5b8e8, where find's `[! -~]` range still followed the host. The doc's own pass-5 bullet at `:69` records that this sentence overstated the pass-4 state, so a reader of the whole doc is not misled.
**Legibility-target:** for-orchestrator-synthesis

E2 shows 25/25 under `LC_ALL=C` and under `LC_ALL=C.UTF-8`. E3 and E4 show the pin reaching find's children and `${p,,}`.

**Evidence:** `F/bats-LC_ALL_C.txt`, `F/bats-LC_ALL_C_UTF-8.txt`, `F/p1/runA-log.txt`, `F/p2-out.txt`

---

## Claim 46: 12-09 doc pass 5: "The header's settings-on list again disagreed with the arms (`.claude/AGENTS.md` is counted; `.claude/rules/café.md` is not); it now points at the walk and case arms as the list and names what counts without claiming the list is complete. The instruction-file clause names the exception." ... "The owner's checkout still scans as 34 counted, none refused."

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:67-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc's description of the header change and the scan count on /workspace (main 530b3b34, newer than the doc's run). Whether the named exception is precise is Claim 8 (Mostly accurate).
**Legibility-target:** for-orchestrator-synthesis

E6 confirms the two examples (Claim 34). `git diff 1fd5b8e8 3b73e745` shows the header now reading "(its walk and case arms are the list: ... all count)" and "(unless linked, or under .claude outside its rules)". E7: `state=off nconf=34 bad=0 err= rec=34 secs=3`.

**Evidence:** `F/p4/out.txt`, `F/p3/out.txt`, `devcontainer-config/cc-first-open.sh:14-19`

---

## Claim 47: test header: "the check must read them without running git, npm, python3 or claude, so each of those is a PATH shim that records the call, and teardown fails the test if any shim ran"

**Location:** `test/cc-first-open.bats:3-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers setup's shims (git, npm, python3, claude, curl, gh, wget, devcontainer) and teardown's check. Does not establish that the tool runs no other project-side binary (jq, find and friends are host tools).
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/cc-first-open.bats:19-22
  for t in git npm python3 claude curl gh wget devcontainer; do
    printf '#!/usr/bin/env bash\necho "%s $*" >> "%s/called"\nexit 97\n' "$t" "$TEST_TMPDIR" > "$TEST_TMPDIR/bin/$t"
```
(excerpt ends inside `setup()` `:13-32` — read)

Teardown runs `[ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }` (`:38`). All 25 cases pass (E1).

**Evidence:** `test/cc-first-open.bats:13-39`, `F/bats-default.txt`

---

## Claim 48: Commit 3b73e745: "a find shim logs LC_ALL=C under a LANG-only environment, and the caller's LC_ALL is unset again after the call"

**Location:** commit `3b73e745` message, A17 bullet
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers find and every other child of fo_scan, and the post-return state. Does not establish anything about children after fo_scan returns (see Claim 25's scope).
**Legibility-target:** for-orchestrator-synthesis

E3 run A (`env -u LC_ALL LANG=C.UTF-8`) logs `find LC_ALL=C` twice. `declare -p LC_ALL` after `fo_launch` gives `declare: LC_ALL: not found`, and `env | grep -c '^LC_ALL='` gives `0`.

**Evidence:** `F/p1/runA.txt`, `F/p1/runA-log.txt`

---

## Claim 49: Commit 3b73e745: "25 cases pass under LC_ALL=C, LC_ALL=C.UTF-8 and LANG=C.UTF-8 alone; the owner's checkout still scans as 34 counted, none refused." "Size: 800 code lines against main"

**Location:** commit `3b73e745` message
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three locale runs, the /workspace scan (main moved to 530b3b34 since) and step 1a's count.
**Legibility-target:** for-orchestrator-synthesis

E2 gives 25/25 ok and exit 0 in each of the three locales. E7 gives `nconf=34 bad=0`. Step 1a's count gives `800`.

**Evidence:** `F/bats-LC_ALL_C.txt`, `F/bats-LC_ALL_C_UTF-8.txt`, `F/bats-LANG_C_UTF-8.txt`, `F/p4/out.txt`

---

## Claim 50: Commit 3b73e745 Notes: "find here is bfs, the host's is likely GNU"

**Location:** commit `3b73e745` message, `Notes:` line
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers which `find` the tool's bash and the bats suite resolve in this container. Does not establish what binary the author's own interactive timing used, which may explain the note.
**Legibility-target:** for-author

`bfs` here is the Claude Code session's zsh shell function (`find is a shell function from .../shell-snapshots/snapshot-zsh-...sh`, which runs `ARGV0=bfs .../claude.exe -S dfs ...`). The tool is bash, and bats runs bash. There `bash -c 'type -a find'` gives `find is /usr/bin/find`, and `/usr/bin/find --version` gives `find (GNU findutils) 4.9.0`. `type -a bfs` gives `not found`. So every bats run and probe of fo_scan in this container exercised GNU find, the same family the note expects on the host. A reader acting on the note would think the GNU walk's locale behaviour was untested here, when it is what ran. The commit is immutable. The note understates coverage and does not hide a defect. The same caveat applies to the doc's "under bfs" timing (Claim 33), which may be a zsh-shell measurement of the raw walk.

**Evidence:** `/home/node/.claude/shell-snapshots/snapshot-zsh-1796866521428-30vfq4.sh:4332-4346`, `F/p1/runA-log.txt` (shims exec `/usr/bin/find`)

---

## Claims Requiring Attention

### Incorrect
- **Claim 50** (commit 3b73e745 Notes): "find here is bfs". Bash and bats resolve `find` to GNU findutils 4.9.0; bfs is only the zsh session function. The message is immutable: record it rather than fix it.

### Stale
(none)

### Mostly Accurate
- **Claim 5** (`devcontainer-config/cc-first-open.sh:14-17`): "on when fo_scan counts nothing" needs "and the check completes". No jq, or a too-deep config-free checkout, keeps it off. Fails closed.
- **Claim 8** (`devcontainer-config/cc-first-open.sh:19`): the exception "under .claude outside its rules" also catches `.claude/CLAUDE.md`, which is listed, not gated. A precise version: "other than its rules and its CLAUDE.md".
- **Claim 22** (`devcontainer-config/cc-first-open.sh:184`): the fo_rec record also carries the resolved target path (four fields, not three).
- **Claim 29** (`devcontainer-config/cc-first-open.sh:342`, `:345`, `:390`): present-tense caller comments are true only of facc8648's wiring (rubric A5, acknowledged).
- **Claim 33** (rubric A17 `:39`; 12-09 doc `:69`): "halves" or "about twice" is about 1.6-1.7x measured (5.8-6.0 s to 3.4-3.7 s).

### Unverifiable
- **Claim 4** (`devcontainer-config/cc-first-open.sh:9-14`): what `--setting-sources user` drops in subagents needs a live Claude Code run.
- **Claim 19** (`devcontainer-config/cc-first-open.sh:109-110`): Claude Code's hook working directory needs a live run.
- **Claim 44** (12-09 doc `:69`): the dotless-i miss needs a tr_TR locale.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below, in the code-fact-check skill's schema, with every claim tagged with Legibility-target and a Goal-Alignment Note at the end.
- Answered: yes. All eight named groups were checked:
  - Group 1, the locale pin, by shimmed children and `declare -p` in two caller environments, plus bash's own `${,,}`.
  - Group 2, the header, against every arm, with 11 fixtures.
  - Group 3, NOT YET WIRED, by grep of main.
  - Group 4, the counts, re-derived, plus a timing of the pre-fix and fixed tools.
  - Group 5, the rubric rows.
  - Group 6, §9, against facc8648.
  - Group 7, every behaviour comment in the tool.
  - Group 8, FP-210, reproduced on 90b2e60d.
- Point 1 of the brief answered directly: `local -x` reaches find, grep, awk and jq run by fo_scan and its callees, and the caller's LC_ALL comes back (unset stays unset; an exported `C.UTF-8` is restored, export included). Children after fo_scan returns run in the host locale: fo_check's `sha256sum` and `cut`, and fo_screen's `jq .` and `awk`. No comment claims otherwise; the `:226` comment is scoped to fo_scan, and the digest's `sort` carries its own `LC_ALL=C`.
- Out of scope: the 12-04 doc's §1-§8 history; the earlier passes' review records; Claude Code's own loading behaviour (Claims 4 and 19).
- Escalate: nothing blocking. The one Incorrect is an immutable commit note that understates test coverage. The two header Mostly-accurates (Claims 5 and 8) are comment qualifiers whose gaps fail closed; each fits in the existing lines.
- Decisions I made:
  - Read "non-regular files" in the header as device, FIFO or socket, the code's own sense at `:251`. Dangling links and links to directories under advisory names are not counted, so they are named in Claim 6's scope rather than verdicted.
  - Gave the present-tense caller comments Mostly accurate, as rubric A5 and pass 5 did.
  - Verdicted the pass-4 locale bullet against HEAD, because the doc's pass-5 bullet already records its overstatement.
