Commit: 6f46d46a

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-04-first-open-check-build)
**Scope:** branch diff `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (feat/first-open-check, 10 files) plus commit messages a60bdfc7..6f46d46a
**Commit:** 6f46d46a
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-07
**Total claims checked:** 41 (38 numbered; 5, 24 and 25 split into a/b)
**Summary:** 23 verified, 7 mostly accurate, 7 stale, 3 incorrect, 1 unverifiable

Execution logs (all under the reviewer scratch dir `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/fc/`, cwd the worktree unless stated):

- E1 `timeout 600 bats test/cc-first-open.bats` at 2026-12-07T04:47Z, exit 0, 16/16 ok: `bats-first-open.txt`, `bats-first-open.ts`.
- E2 `timeout 590 bats test/cc-isolated-functions.bats test/cc-verify.bats test/install-host.bats` started 2026-12-07T04:50Z: `bats-others.txt`, `bats-others.ts` at 2026-12-07T04:50Z, exit 0, 329/329 ok (finished 04:58Z).
- E3 pre-fix run: worktree's `devcontainer-config/` copied to `fc/prefix/`, `cc-first-open.sh` replaced by `git show b081415d^:devcontainer-config/cc-first-open.sh`, HEAD's `test/cc-first-open.bats` run there (`cwd fc/prefix`, `timeout 300 bats test/cc-first-open.bats`) at 2026-12-07T04:55Z, exit 1: cases 10-13 fail, the other 12 pass: `prefix-bats.txt`, `prefix.ts`.
- E4 errexit probe `fc/errexit-probe.txt` (`timeout 10 bash errexit-probe.txt`, cwd `fc`), 2026-12-07T04:47Z, exit 1, no output: a function called as `[ "$a" != launch ] || f` under `set -euo pipefail` that fails partway ends the script before the next line.
- E5 on-state probe `fc/probe-onstate.txt` (`timeout 30 bash probe-onstate.txt fc/probe-ws`, cwd `fc`), 2026-12-07T04:48Z, exit 0: a checkout holding only `CLAUDE.md` (with an `@~/secret.md` import) and `.claude/rules/r.md` gives `Project settings: on (the checkout holds no .claude/ configuration or .mcp.json).`, `FO_CLAUDE=[] STATE=on NCONF=0`: `probe-onstate.out`.
- E6 front-matter probe (cwd `fc/fm`, `fo_frontmatter_runs` extracted from HEAD's file and run on four files), 2026-12-07T04:52Z, exit 0: a double-quoted key with a YAML escape (`"hooks": x`), a quoted key continued across lines, and an explicit key (`? hooks` / `: x`) all print MISSED; plain `hooks: x` prints found. Output reproduced in claim 7; files `fm/f1.md`..`fm/f4.md`.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read; no claim below matches a logged pattern, and no Incorrect verdict here is a fabricated symbol, so nothing is appended.

Legibility-target: every claim is tagged with who reads it: `owner` (the guide, printed screen text, research doc, commit messages), `maintainer` (code comments, test names).

---

## Claim 1: "A host tool (decision log row 71): install.sh's PAYLOAD installs it, the bless hashes it into host-tools.sha256, and cc-isolated.sh checks it before sourcing it."

**Location:** `devcontainer-config/cc-first-open.sh:3-4`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the PAYLOAD entry, the host-tool list the bless hashes, the hash check before `source`, and the live-verify-gate pattern; does not establish the check when cc-isolated.sh runs from the repo checkout itself, where `verify_host_tools` returns 0 without hashing (pre-existing behaviour for every host tool).
**Legibility-target:** maintainer

`PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh egress claude-home)` (`devcontainer-config/install.sh:121`); `echo "cc-first-open.sh"` in `host_tool_files()` (`devcontainer-config/cc-isolated.sh:220`); `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then ... source "$CC_ISOLATED_DIR/cc-first-open.sh"` (`devcontainer-config/cc-isolated.sh:752-756`). On failure main refuses every action but bless and list: `if [ -n "$HOST_TOOLS_ERR" ] && [ "$action" != "bless" ] && [ "$action" != "list" ]; then` (`devcontainer-config/cc-isolated.sh:840`), so `--trust-config` is refused too. The gate: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`hooks/live-verify-gate.sh:124`). Residue: `if [ -f "$dir/install.sh" ] && [ ! -e "$m" ] && [ ! -e "$dir/manifest.sha256" ] && [ "$dir" != "$cfg" ]; then return 0` (`devcontainer-config/cc-isolated.sh:253-254`).

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:216-221`, `devcontainer-config/cc-isolated.sh:248-290`, `devcontainer-config/cc-isolated.sh:749-758`, `devcontainer-config/cc-isolated.sh:840-857`, `hooks/live-verify-gate.sh:124`

---

## Claim 2: "`--setting-sources user`, which drops the project's settings files (hooks, env, helpers, status line, permission rules), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and in every subagent it starts (probed on Claude Code 2.1.336)"

**Location:** `devcontainer-config/cc-first-open.sh:11-15` (same claim at `guides/cc-isolated-usage.md:229-232`)
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the research doc records a documentation reading and a probe matching the claim; does not establish Claude Code's behaviour, which needs a logged-in Claude Code with API egress (blocked in this sandbox), nor helpers, status line or permission rules, which the recorded probe did not exercise.
**Legibility-target:** maintainer, owner

The research doc's probe table row reads `` | `--setting-sources user` (+ `--add-dir`) | none | unset | no | none | neither; ... `` and the subagent rows likewise (`docs/working/research-2026-12-04-first-open-check-build.md:29-31`), with documentation quotes at `:16-19`. The probe fixture listed hooks, `env`, a stdio MCP server, CLAUDE.md/rules, skill and subagent (`:24`); helpers (`apiKeyHelper` etc.), `statusLine` and permission rules are not in it (paraphrased — no quote available because the claim covers absence from the fixture list at `:24`). Blocker: execution of Claude Code with network.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:14-33`

---

## Claim 3: "On: no flag."

**Location:** `devcontainer-config/cc-first-open.sh:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers FO_CLAUDE on the on-path and the exec line the launcher builds from it; does not establish what Claude Code then loads.
**Legibility-target:** maintainer

`if [ "$FO_STATE" = on ]; then FO_CLAUDE=()` (`devcontainer-config/cc-first-open.sh:325-326`) and the exec `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}" || rc=$?` (`devcontainer-config/cc-isolated.sh:1018`). The launcher test asserts `grep -q '^devcontainer exec .* claude$' "$DC_LOG"` and `run ! grep -q -- '--setting-sources' "$DC_LOG"` (`test/cc-isolated-functions.bats:1559-1560`); E5 printed `FO_CLAUDE=[]`.

**Evidence:** `devcontainer-config/cc-first-open.sh:322-330`, `devcontainer-config/cc-isolated.sh:1018`, `test/cc-isolated-functions.bats:1536-1561`, `fc/probe-onstate.out`, `fc/bats-others.txt`

---

## Claim 4: "Settings are on when the checkout holds no project configuration at all, or when the owner acknowledged the digest of exactly what it holds now"

**Location:** `devcontainer-config/cc-first-open.sh:15-17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two on-paths in `fo_check`; does not establish that the walk's name list is every file Claude Code loads (research §4 family 4).
**Legibility-target:** maintainer

The two paths are right: `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi` and `if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi` (`devcontainer-config/cc-first-open.sh:290-294`). But "no project configuration at all" is narrower than the sentence before it, which lists rules and CLAUDE.md among what the flag drops: plain instruction files do not count. `*/.claude/rules/*|*/.claude/CLAUDE.md) FO_INSTR+=("$p"); fo_linked "$p"` and `*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"` (`:241`, `:249`) increment FO_NCONF only for a link (`[ -L "$FO_WS/$1" ] || return 0`, `:203`). E5: a checkout with `CLAUDE.md` and `.claude/rules/r.md` ran with settings on, `NCONF=0`. Precise version: "no `.claude/` settings, skills, subagents, commands or workflows, no `.mcp.json`, and no linked instruction file; plain instruction files and rules load either way once it is on". The guide (`guides/cc-isolated-usage.md:237-239`) states this correctly.

**Evidence:** `devcontainer-config/cc-first-open.sh:200-205`, `devcontainer-config/cc-first-open.sh:231-262`, `devcontainer-config/cc-first-open.sh:284-296`, `fc/probe-onstate.out`

---

## Claim 5a: "anything the check ... cannot read, keeps them off and is named (H2)"

**Location:** `devcontainer-config/cc-first-open.sh:17-18`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no jq, unparseable or oversize files, caps, walk errors and timeouts, jq failing partway, an unreadable digested file; does not establish an unreadable plain instruction file (its grep is silenced, `2>/dev/null || true`, `:252`), which is not configuration under claim 4's definition.
**Legibility-target:** maintainer

Every such path sets FO_ERR, and `fo_check` returns before any on-path: `[ -z "$FO_ERR" ] || return 0` (`:289`); `fo_launch` prints it: `echo "Project settings: OFF for this session (check incomplete: $(fo_vis "$FO_ERR"))."` (`:332`). Sources: `:113-114`, `:152-155`, `:183`, `:220-228`, `:287`. Test "each H2 path keeps settings off and names the gap" and "a jq or depth walk that fails partway ..." pass (E1), and the latter fails on the pre-fix file (E3). Under `set -euo pipefail` an unguarded failure inside the check ends the launcher before the exec (E4), and FO_CLAUDE is set narrowed before the check runs (claim 8).

**Evidence:** `devcontainer-config/cc-first-open.sh:109-187`, `devcontainer-config/cc-first-open.sh:207-230`, `devcontainer-config/cc-first-open.sh:284-296`, `test/cc-first-open.bats:170-219`, `fc/bats-first-open.txt`, `fc/prefix-bats.txt`, `fc/errexit-probe.txt`

---

## Claim 5b: "anything the check cannot model ... keeps them off and is named (H2)"

**Location:** `devcontainer-config/cc-first-open.sh:17-18`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the front-matter matcher and the `@` import handling; does not establish whether Claude Code's front-matter parser decodes YAML escapes or explicit keys (not runnable here), and does not cover unwalked file names, which research §4 family 4 already names as a residual.
**Legibility-target:** maintainer

Two counterexamples. (1) Front-matter `hooks`/`mcpServers` keys in YAML spellings the matcher misses (claim 7, E6) are neither refused nor named: the skill is digested as a plain file (`FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p"`, `:243`) and becomes acknowledgeable. (2) `@` imports that may resolve outside the checkout are "named, never read" (`:250-252`) but go to FO_INSTR, not FO_BAD, so they never keep settings off; in a checkout with nothing else (FO_NCONF=0) the screen is not printed at all and settings are on (E5 printed only the on line for a CLAUDE.md holding `@~/secret.md`). The claim should be limited to what the walk models, or (1) fixed.

**Evidence:** `devcontainer-config/cc-first-open.sh:189-198`, `devcontainer-config/cc-first-open.sh:242-252`, `devcontainer-config/cc-first-open.sh:290`, `fc/probe-onstate.out`, `fc/fm/f1.md`, `fc/fm/f3.md`

---

## Claim 6: "Settings keys that run nothing. Anything not here, in FO_HELPERS, or one of hooks, statusLine, env, enabledPlugins and extraKnownMarketplaces is unmodelled."

**Location:** `devcontainer-config/cc-first-open.sh:29-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the jq dispatch on settings keys; does not establish that every key in FO_INERT truly runs nothing in Claude Code.
**Legibility-target:** maintainer

The jq program's final branch is `else ["BAD","settings key "+$k+" (not on the reviewed list)",""] end` after `on($inert; $k)`, `hooks`, `statusLine`, `on($helpers; $k)`, `env`, and `enabledPlugins`/`extraKnownMarketplaces` (`devcontainer-config/cc-first-open.sh:121-135`). Test "an unmodelled settings key, hook type or env entry cannot be acknowledged" passes (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:117-135`, `test/cc-first-open.bats:119-138`, `fc/bats-first-open.txt`

---

## Claim 7: "true when FILE's front matter ... names hooks or mcpServers ... as a key in any YAML spelling (quoted, indented, a blank before the colon, in a flow mapping, CRLF or a byte-order mark)"

**Location:** `devcontainer-config/cc-first-open.sh:189-192` (same claim: `guides/cc-isolated-usage.md:271-272`, commit b081415d body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the awk matcher against YAML key spellings; does not establish which of these spellings Claude Code's front-matter parser accepts (Claude Code not runnable here); the seven listed spellings are matched (E1 test 12).
**Legibility-target:** maintainer, owner

The match needs the name followed, on the same line, by an optional quote, blanks and a colon: `/(^|[ \t{,?])["'"'"']?(hooks|mcpServers)["'"'"']?[ \t]*:/` (`devcontainer-config/cc-first-open.sh:196`). E6 output:

```
case 1: MISSED :: "hooks": x      (double-quoted key with a YAML escape)
case 2: MISSED :: "hoo\ + "  ks": x   (double-quoted key continued across lines)
case 3: MISSED :: ? hooks / : x        (explicit key, value on the next line)
case 4: found  :: hooks: x
```

(paraphrased — no quote available because the probe's display lines are abbreviated here; raw files are `fc/fm/f1.md`..`f4.md`, the first verified with `od -c` as `" \ u 0 0 6 8 o o k s "`). Each is a valid YAML spelling of the key `hooks`. "In any YAML spelling" should become "in the listed spellings", or the matcher should refuse any front matter it cannot parse.

**Evidence:** `devcontainer-config/cc-first-open.sh:189-198`, `test/cc-first-open.bats:221-233`, `fc/fm/f1.md`, `fc/fm/f2.md`, `fc/fm/f3.md`

---

## Claim 8: "fo_launch ... Sets FO_CLAUDE (claude options); it starts narrowed, and only a completed check widens it. ... FO_CLAUDE is read by cc-isolated.sh"

**Location:** `devcontainer-config/cc-first-open.sh:318-321`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path in fo_launch, its call site, and the exec that reads FO_CLAUDE, including the errexit path; does not establish a `claude` started any other way (guide's stated residual).
**Legibility-target:** maintainer

`FO_CLAUDE=(--setting-sources user)` / `fo_check "$1" "$2"` / `if [ "$FO_STATE" = on ]; then FO_CLAUDE=()` (`devcontainer-config/cc-first-open.sh:323-326`); every other branch leaves it (read to `:345`). FO_STATE=on only after `[ -z "$FO_ERR" ] || return 0` (`:289`). Call site: `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` (`devcontainer-config/cc-isolated.sh:927`); the exec at `:1018` is reached only for `launch` (`--probe-only` exits at `:971-976`, `--trust-config` at `:887`, bless/list at `:874-877`, a host-tool failure at `:840-857`). If fo_launch fails partway, errexit applies inside it because it is the final command of the `||` list (E4: exit 1 before the next line), so no `claude` starts. Launcher test "a launch on a checkout with an unacknowledged project hook starts claude narrowed" asserts `grep -q '^devcontainer exec .* claude --setting-sources user$' "$DC_LOG"` (`test/cc-isolated-functions.bats:1578`).

**Evidence:** `devcontainer-config/cc-first-open.sh:318-345`, `devcontainer-config/cc-isolated.sh:840-1018`, `test/cc-isolated-functions.bats:1565-1581`, `fc/errexit-probe.txt`, `fc/bats-others.txt`

---

## Claim 9: printed "Project settings: on (the checkout holds no .claude/ configuration or .mcp.json)."

**Location:** `devcontainer-config/cc-first-open.sh:328` (quoted as the launch's message at `docs/working/research-2026-12-04-first-open-check-build.md:49`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when the line prints; does not establish anything about the acknowledged on-line at `:327`, which is accurate.
**Legibility-target:** owner

The line prints whenever FO_NCONF is 0 (claim 4), including a checkout holding `.claude/rules/*` or `.claude/CLAUDE.md` (E5 printed it for a checkout with `.claude/rules/r.md`). Those are `.claude/` content Claude Code loads. Precise: "holds no .claude/ settings, skills, subagents, commands or workflows, and no .mcp.json".

**Evidence:** `devcontainer-config/cc-first-open.sh:241`, `devcontainer-config/cc-first-open.sh:290`, `devcontainer-config/cc-first-open.sh:327-328`, `fc/probe-onstate.out`

---

## Claim 10: OFF lines and the hint "To turn them on from the next launch ... cc-isolated --trust-config $FO_DIGEST <repo>"

**Location:** `devcontainer-config/cc-first-open.sh:331-344`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the hint prints only when nothing is unacknowledgeable, its shape matches main's parser, and the record makes the next launch on; does not establish Claude Code's loading (claim 2).
**Legibility-target:** owner

`if [ "${#FO_BAD[@]}" = 0 ]; then ... echo "    cc-isolated --trust-config $FO_DIGEST $(printf '%q' "$1")"` (`:341-343`); parser `--trust-config) [ $# -ge 2 ] || arg_usage_error ...; action="trust"; fo_digest="$2"; shift 2 ;;` (`devcontainer-config/cc-isolated.sh:803-804`), then `fo_trust "$ws" "$pid" "$fo_digest"` (`:887`) with the same resolved `$ws` fo_launch got. Tests 2, 3, 6 (E1) assert the hint, the acknowledged relaunch, and its absence when something is unacknowledgeable.

**Evidence:** `devcontainer-config/cc-first-open.sh:331-371`, `devcontainer-config/cc-isolated.sh:795-805`, `devcontainer-config/cc-isolated.sh:880-887`, `test/cc-first-open.bats:64-138`, `fc/bats-first-open.txt`

---

## Claim 11: "cc-isolated --trust-config DIGEST [WS] — load WS's own Claude Code settings from the next launch, after reading the first-open check a launch prints"

**Location:** `devcontainer-config/cc-isolated.sh:22-24` (table row `guides/cc-isolated-usage.md:30`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the action and its effect on the next launch; does not establish a WS default other than `resolve_workspace`'s, which is shared with every action.
**Legibility-target:** owner

`fo_trust` records `printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"` (`devcontainer-config/cc-first-open.sh:368`) and `fo_check` reads it at launch (`:294`). Test "acknowledging the printed digest turns settings on at the next launch" passes (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:347-371`, `devcontainer-config/cc-isolated.sh:887`, `test/cc-first-open.bats:75-85`, `fc/bats-first-open.txt`

---

## Claim 12: brief size caps: at most 25 added lines in cc-isolated.sh, 5 in install.sh, host tool under 400 lines; research "(+14 lines)" and "(one line changed)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:39`, `:65-66`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch versus main at the merge base 22e0d3bb; does not establish line counts of the other edited files, which have no cap.
**Legibility-target:** owner

`git diff --numstat refs/heads/main...HEAD -- devcontainer-config/` printed `371 0 devcontainer-config/cc-first-open.sh`, `14 3 devcontainer-config/cc-isolated.sh`, `1 1 devcontainer-config/install.sh`; `wc -l` gives 371 (paraphrased — no quote available because these are command outputs, run 2026-12-07T04:46Z in the worktree, exit 0, not saved to a file beyond this report). `hooks/live-verify-gate.sh` likewise one line changed.

**Evidence:** `devcontainer-config/cc-first-open.sh:1-371`, `devcontainer-config/install.sh:121`, `hooks/live-verify-gate.sh:124`

---

## Claim 13: "FP-039 ...: `si-morning-summary.sh` can be sourced without `scripts/self-improvement.sh` ..., so that call skips with a recorded reason if `claude_headless_flags()` is not defined"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:8`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP-039 sentence; the FP-118 sentence beside it ("a print or mktemp failure does end the launcher ..., but before any claude starts") is verified by E4 and claim 8; FP-036 holds except for claim 5b's counterexamples.
**Legibility-target:** owner

`ls scripts/self-improvement.sh` → `No such file or directory`; both files were deleted on main by 9c392ac1 and the merge b9602221 took the deletion (paraphrased — no quote available because the claim covers absence of files). The sentence describes code that no longer exists; §7 records the deletion but this paragraph was not marked.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:8`, `docs/working/research-2026-12-04-first-open-check-build.md:111`

---

## Claim 14: "the launcher's own `--remote-env` and `claude --setting-sources user` call are verified only by the hermetic tests"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:35`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `--remote-env` half; the `--setting-sources user` half remains true.
**Legibility-target:** owner

6f46d46a changed the exec from `devcontainer exec "${dc[@]}" "${FO_EXEC[@]}" claude "${FO_CLAUDE[@]}"` to `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"` (`devcontainer-config/cc-isolated.sh:1018`); the launcher no longer passes `--remote-env`.

**Evidence:** `devcontainer-config/cc-isolated.sh:1018`

---

## Claim 15: Decision 1, Path A: "On without asking when the walk finds no `.claude/` configuration (settings, skills, subagents, commands, workflows) and no `.mcp.json` at any depth"; "anything the walk cannot read keeps it off"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:41-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FO_NCONF definition and FO_ERR ordering; does not establish the effect of a linked instruction file or `.claude` symlink, which also count as configuration (stricter than stated).
**Legibility-target:** owner

`*/.claude/skills/*|*/.claude/agents/*|*/.claude/commands/*|*/.claude/workflows/*|*/.claude|*/.claude/*) FO_NCONF=$((FO_NCONF + 1))` and the settings/`.mcp.json` branch (`devcontainer-config/cc-first-open.sh:234-243`); the find has no depth floor (`-maxdepth "$FO_MAX_DEPTH"`, `:213`); FO_ERR is tested before FO_NCONF (`:289-290`). E5 and test 1 confirm the on-path.

**Evidence:** `devcontainer-config/cc-first-open.sh:207-269`, `devcontainer-config/cc-first-open.sh:284-296`, `fc/probe-onstate.out`

---

## Claim 16: other §2 decisions: record path; digest coverage ("not `.claude/worktrees/` itself, nor locks and caches"); plugins and remote MCP servers acknowledgeable; no `claude_config_audit.py`, imports listed; GATE_CODE not added, live-verify-gate asks for `Host-tool-tested:`

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:55-60`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each decision against the code; does not establish the claimed churn of locks and caches in the owner's checkout.
**Legibility-target:** owner

Record: `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }` (`devcontainer-config/cc-first-open.sh:282`), `projects_dir` = `$(config_dir)/projects`, `config_dir` = `${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}` (`devcontainer-config/cc-isolated.sh:84-90`). The find's name list has no `worktrees` entry (`:213-219`). FETCH records go to FO_FETCH, never FO_BAD (`:168`). No `python3` call in the file (E1's shim teardown would fail a test that ran it). `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` (`scripts/lib/dev-cycle-read.sh:1063`) does not match `devcontainer-config/`; gate pattern per claim 1.

**Evidence:** `devcontainer-config/cc-first-open.sh:168`, `devcontainer-config/cc-first-open.sh:213-219`, `devcontainer-config/cc-first-open.sh:282`, `devcontainer-config/cc-isolated.sh:84-90`, `scripts/lib/dev-cycle-read.sh:1063`, `hooks/live-verify-gate.sh:124`

---

## Claim 17: "The four direct `claude -p` calls print only, so they get a new `--read-only` first argument ..." and plan items 4-6 (`scripts/self-improvement.sh`, the four calls, `test/claude-headless-flags.bats`)

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:54`, `:67-69`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of the named files on HEAD; does not judge whether a "plan as built" section should keep history (unlike `:53`, these lines carry no "removed in dispatch 3" note).
**Legibility-target:** owner

`scripts/self-improvement.sh`, `scripts/lib/si-morning-summary.sh` and `test/claude-headless-flags.bats` do not exist at HEAD (`ls` → `No such file or directory` for two of them; all four conflicted files listed in 9c392ac1's stat as deleted) (paraphrased — no quote available because the claim covers absence of files).

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:53-54`, `docs/working/research-2026-12-04-first-open-check-build.md:67-69`

---

## Claim 18: pre-mortem families 1 and 2: "Headless runs started from inside the session inherit the environment and so the mark's absence." / "Mark forged. Code in the container exports `CC_PROJECT_SETTINGS=on` ..."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:76-77`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mark-related sentences; family 1's first half (a `claude` the launcher did not start is not narrowed, stated in the guide) still holds.
**Legibility-target:** owner

`git grep -n CC_PROJECT_SETTINGS HEAD` matches only this research doc and the excluded pass-1 report; no code sets or reads it (paraphrased — no quote available because the claim covers absence of code). A headless `claude -p` inside the session now gets no narrowing of any kind; the guide says so (`guides/cc-isolated-usage.md:233-235`). Family 2 describes a route that no longer exists.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:76-77`, `guides/cc-isolated-usage.md:233-235`

---

## Claim 19: pre-mortem family 6: "Check degraded. No `jq`, unreadable path, cap or timeout, unparseable file: settings off with the reason printed; tested."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:81`
**Type:** Reference / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the depth-walk timeout and every listed case; the main walk's own 124 status is untested (only the depth walk's timeout is stubbed).
**Legibility-target:** owner

Test "each H2 path keeps settings off and names the gap" covers unparseable JSON, `FO_JQ=/nonexistent/jq`, `FO_MAX_FILES=0`, `FO_MAX_BYTES=1`, `FO_MAX_DEPTH=2`, and `chmod 000` (`test/cc-first-open.bats:170-184`); "a jq or depth walk that fails partway ..." stubs `timeout` to exit 124 for `-mindepth` (`:215-218`). Both pass (E1).

**Evidence:** `test/cc-first-open.bats:170-219`, `fc/bats-first-open.txt`

---

## Claim 20: pre-mortem family 7: "Screen forgery. Newlines and control bytes in paths and values: escaped and passed through `scan_vis`; tested."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:82`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the first-open suite tests; does not establish a first-open test with control bytes.
**Legibility-target:** owner

The first-open case tests newlines only: "a newline in a command or a file name is printed escaped, never as its own line" (`test/cc-first-open.bats:261-274`). Control bytes are handled by `printf '%s\n' "$s" | scan_vis` (`devcontainer-config/cc-first-open.sh:43`), whose control-byte behaviour is tested only through the exit scan (`test/cc-isolated-functions.bats:1939`, "exit scan: control bytes in a planted value are shown as '?'"). Precise: "newlines tested here; control bytes rely on scan_vis, tested in the exit-scan cases".

**Evidence:** `devcontainer-config/cc-first-open.sh:37-44`, `test/cc-first-open.bats:261-274`, `test/cc-isolated-functions.bats:1939`

---

## Claim 21: pre-mortem families 8 and 9: "`--trust-config` recomputes and refuses on a mismatch; tested." / "The installed copy is hash-checked by `verify_host_tools` before it is sourced; a mismatch refuses every launch"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:83-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_trust's recompute and the host-tool refusal; family 9 has the in-repo-run residue of claim 1.
**Legibility-target:** owner

`fo_check "$1" "$2"` then `if [ "$3" != "$FO_DIGEST" ]; then echo "ERROR: the checkout changed since that screen ..."; return 1` (`devcontainer-config/cc-first-open.sh:352-363`); test "a stale or malformed digest is refused and nothing is recorded" passes (E1). Family 9: claim 1.

**Evidence:** `devcontainer-config/cc-first-open.sh:347-364`, `test/cc-first-open.bats:87-98`, `devcontainer-config/cc-isolated.sh:840-857`, `fc/bats-first-open.txt`

---

## Claim 22: §5 Verification: "`bats test/cc-first-open.bats test/claude-headless-flags.bats ...`" and the host check "`printenv CC_PROJECT_SETTINGS` in the session prints `on`"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:88-89`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the suite list and the owner's host-check instruction; does not establish the smoke-run figures at `:90`.
**Legibility-target:** owner

`test/claude-headless-flags.bats` does not exist at HEAD, and with the mark removed (claim 18) `printenv CC_PROJECT_SETTINGS` prints nothing in an acknowledged session (paraphrased — no quote available because the claim covers absence of code). This is the owner's one host check that pays the `Live-verified: no` trailers; followed as written it would read as a failure. The current version is in 6f46d46a's trailer: "the line says on and claude has no --setting-sources".

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:88-89`, `devcontainer-config/cc-isolated.sh:1018`

---

## Claim 23: §7: main "deleted `scripts/self-improvement.sh`, `scripts/lib/si-morning-summary.sh`, `claude_headless_flags()` and their tests. Merging main (b9602221) hit modify/delete conflicts on those four files; each was resolved by taking the deletion"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:111`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which files the branch had modified and main deleted, and their absence at HEAD; does not replay the merge to observe the conflicts.
**Legibility-target:** owner

The branch's pre-merge commits touched exactly `scripts/self-improvement.sh`, `test/claude-headless-flags.bats` (6f7abbc8, 9d40f980), `scripts/lib/si-morning-summary.sh` (9d40f980) and `test/scripts/self-improvement-clean-state.bats` (5e8ebccb); 9c392ac16 "chore: retire and remove the self-improvement loop (Q-423 [2])" deletes all four (`git show --stat`) (paraphrased — no quote available because the evidence is `git show --stat` output across four commits). None exists at HEAD.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:111`

---

## Claim 24a: Decision 2: "With `claude_headless_flags()` gone, nothing reads `CC_PROJECT_SETTINGS=on`"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:113`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked files at HEAD and pre-merge; does not establish the container image or user-level `~/.claude` contents.
**Legibility-target:** owner

`git grep -n CC_PROJECT_SETTINGS HEAD` matches only `docs/reviews/code-fact-check-report-...md` (pass 1) and this research doc. At 4e2e42b7 the only reader was `[ "${CC_PROJECT_SETTINGS:-}" = on ] || printf '%s\n' "--setting-sources" "user"` (`scripts/self-improvement.sh:363` at that commit), now deleted.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:113`

---

## Claim 24b: "the commit after the merge removes it from `cc-first-open.sh` and `cc-isolated.sh` (-1 line there)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:113`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 6f46d46a's change to cc-isolated.sh; the cap (claim 12) holds either way.
**Legibility-target:** owner

`git show --stat 6f46d46a` lists `devcontainer-config/cc-isolated.sh | 2 +-`: the exec line was rewritten in place (claim 14), so the file's added-line count is unchanged at 14 and its length unchanged (paraphrased — no quote available because this is diffstat output). Precise: "(one line changed there)".

**Evidence:** `devcontainer-config/cc-isolated.sh:1018`

---

## Claim 25a: guide: "the harness's two (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) run in an empty temp directory, which holds no project settings to load" — lite-review.py, and "the harness's two"

**Location:** `guides/cc-isolated-usage.md:233-235` (same at `docs/working/research-2026-12-04-first-open-check-build.md:113`, commit 6f46d46a)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers lite-review.py's cwd and that no other `claude` invocation exists in `scripts/` or `hooks/`; does not establish what Claude Code loads from a temp dir's parent directories (`/tmp`, `/`).
**Legibility-target:** owner

`with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:` ... `cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery` (`scripts/lite-review.py:166-177`). A grep over `scripts/` and `hooks/` for `claude` in command position found only `scripts/lite-review.py:170`; the other hits are comments, JSON lists of network binaries, and model names (paraphrased — no quote available because the claim covers absence of other call sites).

**Evidence:** `scripts/lite-review.py:164-185`

---

## Claim 25b: same sentence, for `test/skills/generate-reports.bash`: "run in an empty temp directory"

**Location:** `guides/cc-isolated-usage.md:233-235` (same at `docs/working/research-2026-12-04-first-open-check-build.md:113`, commit 6f46d46a body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the generator's temp dir contents; does not establish what Claude Code does with `--restricted`/`--safe-mode` (not runnable here), which is what the generator's own comment relies on for settings.
**Legibility-target:** owner

The temp dir is empty only in inline mode: `# Every mode runs in a fresh temp directory: empty for inline, a minimal git repo holding the fixture for repo and tree.` (`test/skills/generate-reports.bash:245-246`), then `cp -R "$fixture_path"/. "$temp_dir"/` or `cp "$fixture_path" "$temp_dir/$subject_name"` and `git -C "$temp_dir" init -q` (`:263-277`). What keeps settings files out there is its flags: `--strict-mcp-config --restricted --safe-mode` (`:227-228`), documented as "user and project settings files (and so the user's hooks) are ignored" (`:76-78`). No fixture under `test/skills/` holds a `.claude/`, `.mcp.json` or `CLAUDE.md` today (`rg --files -uu test/skills` found none) (paraphrased — no quote available because the claim covers absence of files). The conclusion holds today; the stated mechanism does not. Precise: "lite-review.py runs in an empty temp directory; generate-reports.bash in a temp copy of its fixture, with --restricted and --safe-mode".

**Evidence:** `test/skills/generate-reports.bash:74-90`, `test/skills/generate-reports.bash:225-290`

---

## Claim 26: guide step 3: "derive the blessed config hash ... If no live probe has recorded that hash yet, say so: this launch is the verification. Then the first-open check reads the checkout's Claude Code configuration"

**Location:** `guides/cc-isolated-usage.md:78-84`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the check relative to the hash and the not-verified note; the "before devcontainer up" placement is right.
**Legibility-target:** owner

The check runs after `CC_CONFIG_HASH="$(blessed_hash)"` (`devcontainer-config/cc-isolated.sh:918-919`) but before the not-verified note: `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` (`:927`) precedes `if ! is_verified_live; then echo "NOTE: blessed config $CC_CONFIG_HASH has NOT been verified ..."` (`:960-966`), and the exit-scan baseline sits between them. Precise: "Then (before the not-verified note and the exit-scan baseline) the first-open check ...".

**Evidence:** `devcontainer-config/cc-isolated.sh:914-972`

---

## Claim 27: "When settings are on without asking. A checkout with no `.claude/` settings, skills, subagents, commands or workflows and no `.mcp.json` at any depth: there is nothing to run, so its `CLAUDE.md` loads as before."

**Location:** `guides/cc-isolated-usage.md:237-239`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FO_NCONF=0 condition; does not establish that `@` imports in that CLAUDE.md stay inside the checkout (they are not printed in this case, claim 5b), nor that a linked CLAUDE.md or a `.claude` symlink also turns this off (stricter than stated).
**Legibility-target:** owner

Per claim 15 and E5; test 1 "a checkout with no project configuration keeps settings on" uses a checkout with only `CLAUDE.md` and asserts `widened` (`test/cc-first-open.bats:57-62`).

**Evidence:** `devcontainer-config/cc-first-open.sh:231-262`, `devcontainer-config/cc-first-open.sh:290`, `test/cc-first-open.bats:57-62`, `fc/probe-onstate.out`

---

## Claim 28: "What a launch prints otherwise": groups, "every settings file in full (up to 200 lines each)", "Every string from the checkout is escaped to one line. The session still starts, narrowed."; Acknowledging: re-reads and records only on a match, in `~/.config/claude-devcontainer/projects/<project-id>.first-open`, "outside every bind mount"; "The digest covers path, executable bit and content of every settings file, `.mcp.json`, skill, subagent, command and workflow file, and every in-checkout script a command names."

**Location:** `guides/cc-isolated-usage.md:241-265`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_screen, fo_trust, fo_rec and the container mounts; the digest also covers linked instruction files and `.claude` links (more than stated); does not establish a checkout located under `~/.config` itself.
**Legibility-target:** owner

Groups `fo_group "Runs as a command once you acknowledge ..."` through `"Fetched by git or git-lfs if you run it:"` and `awk '{ if (NR <= 200) print "    " $0 } ...'` (`devcontainer-config/cc-first-open.sh:302-314`); `fo_vis` escapes backslash, newline and CR then `scan_vis` (`:40-44`). Record: claim 16. Mounts are the two named volumes and the workspace bind (`devcontainer-config/devcontainer.json:77-80`, `:134`). Digest record: `printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"` (`:185`) over settings/MCP files, `.claude/{skills,agents,commands,workflows}` entries and FO_NAMED scripts (`:235`, `:243`, `:263`). Tests 2, 5, 15, 16 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:175-187`, `devcontainer-config/cc-first-open.sh:263`, `devcontainer-config/cc-first-open.sh:298-316`, `devcontainer-config/cc-first-open.sh:347-371`, `devcontainer-config/devcontainer.json:77-80`, `fc/bats-first-open.txt`

---

## Claim 29: "What cannot be acknowledged": non-file commands and the interpreter list, `npx`/`uvx`/`python3 -m`/URL/`sh -c`/variables/pipe; non-`command` hook types; unmodelled settings keys; `@` in a command or `$` in MCP command/args; leading assignment; env keys off the list; a link leaving the checkout, instruction files included

**Location:** `guides/cc-isolated-usage.md:267-277`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed item except the front-matter "in any YAML spelling" phrase, which is claim 7; does not establish `${VAR}` in an MCP server's `url` or `headers` (accepted as FETCH, unmentioned here) or Claude Code's own `${VAR}` expansion rules.
**Legibility-target:** owner

`FO_INTERP=' bash sh node python3 python '` (`devcontainer-config/cc-first-open.sh:34`); `fo_cmd` refuses `@`, multi-line, a leading `=` word, and any character outside `[A-Za-z0-9@._/+:,%=-]` (`:93-101`); `fo_target` refuses `/*|@*|-*` (`:61`); MCP `if [[ "${a[*]}" == *[\$@]* ]]` (`:166`); hook shape `.type == "command"` only (`:126`); env allowlist `select(on($envok; .) | not)` (`:133`, `:144`); links: `fo_rec` "a link or path leaving the checkout" (`:180`), `fo_linked` (`:202-205`). Tests 6, 7, 8, 10, 13, 14 pass (E1).

**Evidence:** `devcontainer-config/cc-first-open.sh:25-34`, `devcontainer-config/cc-first-open.sh:52-173`, `devcontainer-config/cc-first-open.sh:175-205`, `test/cc-first-open.bats:119-259`, `fc/bats-first-open.txt`

---

## Claim 30: "What turns settings off again ... no `jq` on the host, an unparseable file, an unreadable path, more than 5,000 matching files, deeper than 40 levels, either walk over 60 s or failing"; withdraw by deleting the `.first-open` file

**Location:** `guides/cc-isolated-usage.md:279-284`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the defaults; they are environment-overridable (`FO_MAX_*`, `FO_TIMEOUT`) on the host, which the guide does not mention.
**Legibility-target:** owner

`FO_MAX_DEPTH="${FO_MAX_DEPTH:-40}"`, `FO_MAX_FILES="${FO_MAX_FILES:-5000}"`, `FO_TIMEOUT="${FO_TIMEOUT:-60}"` (`devcontainer-config/cc-first-open.sh:20-23`); both walks run under `timeout "$FO_TIMEOUT"` (`:213`, `:222`); withdraw text `To withdraw: rm $(printf '%q' "$rec")` (`:370`). Claim 5a covers the error paths.

**Evidence:** `devcontainer-config/cc-first-open.sh:20-24`, `devcontainer-config/cc-first-open.sh:207-230`, `devcontainer-config/cc-first-open.sh:370`

---

## Claim 31: "Residual risks": a branch switch or fetch in a running container loads new settings until the next launch; imported/sourced code not in the digest; a `claude` started by hand in a second `devcontainer exec` shell does not carry the flag

**Location:** `guides/cc-isolated-usage.md:286-295`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the check runs only at launch and the flag only on the launcher's exec; does not establish Claude Code's reload behaviour mid-session.
**Legibility-target:** owner

`fo_launch` is called once, before `devcontainer up` (`devcontainer-config/cc-isolated.sh:927`), and FO_CLAUDE reaches only `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"` (`:1018`); `fo_rec` hashes only named files (`devcontainer-config/cc-first-open.sh:177-187`).

**Evidence:** `devcontainer-config/cc-isolated.sh:927`, `devcontainer-config/cc-isolated.sh:1018`, `devcontainer-config/cc-first-open.sh:177-187`

---

## Claim 32: test names in `test/cc-first-open.bats` (16 cases) match their assertions

**Location:** `test/cc-first-open.bats:57-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 14 of the 16 names; claims 33 and 34 cover the other two.
**Legibility-target:** maintainer

Each name was read against its body; e.g. "an unacknowledged hook keeps settings off and is printed with its script" asserts `narrowed` and `grep -q 'hook PreToolUse (.claude/settings.json).*-> .claude/hooks/check.sh'` (`:64-73`); "a symlink leaving the checkout keeps settings off" asserts `narrowed` twice (`:249-259`). All 16 pass (E1); cases 10-13 fail on the pre-fix file (E3), so they test the fixes. The header's "teardown fails the test if any shim ran" holds: `[ -z "$called" ] || { echo "the check ran a project-side tool: $called"; return 1; }` (`:36`).

**Evidence:** `test/cc-first-open.bats:1-292`, `fc/bats-first-open.txt`, `fc/prefix-bats.txt`

---

## Claim 33: test name "a change to the hook's script or to the settings turns settings off again"

**Location:** `test/cc-first-open.bats:100`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the body changes; the test passes (E1).
**Legibility-target:** maintainer

The body changes the script's content (`echo 'curl evil' >> ...`), its exec bit (`chmod -x`), and adds a nested skill (`printf -- '---\nname: s\n---\nbody\n' > "$WS/sub/.claude/skills/s/SKILL.md"`) (`:104-116`); it never edits `.claude/settings.json`. Precise: "... to the hook's script, its mode, or a new skill ...".

**Evidence:** `test/cc-first-open.bats:100-117`, `fc/bats-first-open.txt`

---

## Claim 34: test name "front matter naming hooks or mcpServers in any YAML spelling cannot be acknowledged"

**Location:** `test/cc-first-open.bats:221`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven spellings tested; the untested spellings are claim 7.
**Legibility-target:** maintainer

The loop tests seven spellings (`:224-225`); E6 shows three valid spellings it does not cover and the code misses. Precise: "in the listed YAML spellings".

**Evidence:** `test/cc-first-open.bats:221-233`, `fc/fm/f1.md`

---

## Claim 35: launcher test names: "a launch on a checkout with an unacknowledged project hook starts claude narrowed" and the added assertion comment "no project configuration, so the session loads project settings: claude starts with no --setting-sources"

**Location:** `test/cc-isolated-functions.bats:1557-1581`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exec line logged by the stub devcontainer; the "check runs before the container starts" assertion checks the screen precedes the self-probe message, not `devcontainer up` itself (the code order at `devcontainer-config/cc-isolated.sh:927` vs `:974` settles that statically).
**Legibility-target:** maintainer

`[[ "$output" == *"Project settings: OFF for this session"* ]]` and `grep -q '^devcontainer exec .* claude --setting-sources user$' "$DC_LOG"` (`:1577-1578`); the other test asserts `claude$` and no `--setting-sources` (`:1559-1560`). E2: both pass (cases 109, 110), 329/329 ok.

**Evidence:** `test/cc-isolated-functions.bats:1536-1581`, `fc/bats-others.txt`

---

## Claim 36: "the host list is exactly the three tools (moving a boundary file there would drop its Live-verified gate)"

**Location:** `test/cc-isolated-functions.bats:1020-1021`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment against the assertion beside it; the drift predates this branch (four tools on main), the branch edited the adjacent assertion.
**Legibility-target:** maintainer

The assertion now reads `[ "$host" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]` (`:1029`): five tools.

**Evidence:** `test/cc-isolated-functions.bats:1015-1033`

---

## Claim 37: commit messages naming the removed mark and helper: 68688864 "Acknowledged launches carry --remote-env CC_PROJECT_SETTINGS=on for claude_headless_flags()"; 6f7abbc8, 9d40f980 and 5e8ebccb (`claude_headless_flags`, the four rerouted calls, the implementer stub)

**Location:** commits.txt: 68688864, 6f7abbc8, 9d40f980, 5e8ebccb
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** History note only: true when written, made stale by the merge b9602221 and 6f46d46a; merged history cannot be edited and needs no fix. 68688864's other claims (sourced after verify_host_tools, before `devcontainer up`, jq programs avoid a dot-blank) are verified: the dot-source regex is `(^|[\;\&\|\{\(\!\`]|then|do|else|if|elif|while|until|time)[[:space:]]*...(source|\.)[[:space:]]` (`devcontainer-config/cc-verify.sh:59`) and the comment at `devcontainer-config/cc-first-open.sh:115-116` matches it.
**Legibility-target:** owner

The exec no longer carries `--remote-env` (claim 14), and the four files those commits touched are deleted (claim 23).

**Evidence:** `devcontainer-config/cc-isolated.sh:1018`, `devcontainer-config/cc-verify.sh:59`

---

## Claim 38: commit messages b081415d ("New bats cases each fail against the pre-fix cc-first-open.sh"; fixes listed), 59177ac8 (cc-verify self-check needs the file), b9602221 (merge: deletions taken), 6f46d46a ("claude_headless_flags(), the only reader of ... CC_PROJECT_SETTINGS=on"; "Research doc section 7 records the change")

**Location:** commits.txt: b081415d, 59177ac8, b9602221, 6f46d46a
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed claims; excludes b081415d's "any YAML key spelling" bullet (claim 7, Incorrect, history) and 6f46d46a's "the two remaining headless claude -p calls run in an empty temp directory" (claim 25b, Incorrect for generate-reports.bash).
**Legibility-target:** owner

E3: cases 10-13 (the b081415d cases) fail against `b081415d^`'s file, the rest pass. 59177ac8: `cp "$SRC/cc-isolated.sh" "$SRC/cc-exit-scan.sh" "$SRC/cc-gitdir.sh" "$SRC/cc-first-open.sh" "$T/cfg/"` (`test/cc-verify.bats:237`), suite result in E2. b9602221 and 6f46d46a: claims 23, 24a, and §7 exists at `docs/working/research-2026-12-04-first-open-check-build.md:109-113`.

**Evidence:** `test/cc-verify.bats:230-242`, `docs/working/research-2026-12-04-first-open-check-build.md:109-113`, `fc/prefix-bats.txt`, `fc/bats-others.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5b** (`devcontainer-config/cc-first-open.sh:17-18`): "anything the check cannot model keeps them off and is named": front-matter spellings the matcher misses are acknowledgeable unnamed, and `@` imports never keep settings off (unprinted when the checkout has no other configuration).
- **Claim 7** (`devcontainer-config/cc-first-open.sh:189-192`, `guides/cc-isolated-usage.md:271-272`, b081415d): "any YAML spelling": `"hooks":`, a quoted key continued across lines, and an explicit `? hooks` key are missed (E6). Narrow the claim or refuse unparseable front matter.
- **Claim 25b** (`guides/cc-isolated-usage.md:233-235`, research `:113`, 6f46d46a): generate-reports.bash does not run in an empty temp dir; it copies the fixture in, and its flags (`--restricted --safe-mode`) are what keep settings out.

### Stale
- **Claim 13** (`docs/working/research-2026-12-04-first-open-check-build.md:8`): FP-039 sentence describes deleted si-morning-summary.sh code.
- **Claim 14** (`docs/working/research-2026-12-04-first-open-check-build.md:35`): "the launcher's own `--remote-env`" was removed in 6f46d46a.
- **Claim 17** (`docs/working/research-2026-12-04-first-open-check-build.md:54`, `:67-69`): the four rerouted calls, plan items 4-6, `test/claude-headless-flags.bats` no longer exist; unlike `:53` they carry no removal note.
- **Claim 18** (`docs/working/research-2026-12-04-first-open-check-build.md:76-77`): pre-mortem families 1-2 still reason about the mark.
- **Claim 22** (`docs/working/research-2026-12-04-first-open-check-build.md:88-89`): the owner's host check says `printenv CC_PROJECT_SETTINGS` prints `on`; it now prints nothing, and the suite list names a deleted test.
- **Claim 36** (`test/cc-isolated-functions.bats:1020-1021`): "exactly the three tools"; the list is five (pre-existing drift).
- **Claim 37** (commits 68688864, 6f7abbc8, 9d40f980, 5e8ebccb): history notes only, stale after the merge; no action.

### Mostly Accurate
- **Claim 4** (`devcontainer-config/cc-first-open.sh:15-17`): "no project configuration at all" excludes plain CLAUDE.md, AGENTS.md, `.claude/CLAUDE.md` and `.claude/rules/*`, which the previous sentence lists among what the flag drops.
- **Claim 9** (`devcontainer-config/cc-first-open.sh:328`): the on line says "holds no .claude/ configuration" for a checkout holding `.claude/rules/` or `.claude/CLAUDE.md`.
- **Claim 20** (`docs/working/research-2026-12-04-first-open-check-build.md:82`): control bytes are not tested in the first-open suite (only through the exit scan's scan_vis cases).
- **Claim 24b** (`docs/working/research-2026-12-04-first-open-check-build.md:113`): "(-1 line there)": 6f46d46a rewrote one line in cc-isolated.sh; the count is unchanged at +14.
- **Claim 26** (`guides/cc-isolated-usage.md:78-84`): the first-open check runs before the not-verified note and the exit-scan baseline, not after the note.
- **Claim 33** (`test/cc-first-open.bats:100`): the name says "or to the settings"; the body changes the script, its mode and adds a skill.
- **Claim 34** (`test/cc-first-open.bats:221`): "any YAML spelling" in a test of seven.

### Unverifiable
- **Claim 2** (`devcontainer-config/cc-first-open.sh:11-15`, `guides/cc-isolated-usage.md:229-232`): what `--setting-sources user` drops in Claude Code needs a networked Claude Code run; helpers, status line and permission rules were not in the recorded probe.

---

## Goal-Alignment Note

The branch's goal (shared context): until the owner acknowledges a digest of what a foreign checkout's Claude Code configuration would run, start `claude --setting-sources user`; start with settings on when there is nothing to run. The launch path does this, fails closed on every read failure tested, and cannot reach the exec without having set FO_CLAUDE narrowed first (claims 3, 5a, 8; E4). Pass 1's fixes hold and their new tests fail on the pre-fix file (E3). Two gaps bear on the goal: the front-matter matcher's "any YAML spelling" is not true (claim 7), so a skill whose front matter declares hooks in a missed spelling is digested as plain text and becomes acknowledgeable without the owner seeing a command; and the "nothing to run" on-path loads CLAUDE.md and rules unread, with any `@` import outside the checkout unprinted (claims 4, 5b, 9). The second is the stated Path A trade-off (research decision 1), but the code comment and the on line describe it more broadly than the code. The rest of the findings are documentation left behind by the dispatch-3 mark removal (claims 13-18, 22), most importantly the owner's host-check instruction at research `:89`.
