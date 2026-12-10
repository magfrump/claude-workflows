Commit: d7a87e99

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-04-first-open-check-build (branch feat/first-open-check, HEAD d7a87e99)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (cc-first-open.sh, cc-isolated.sh, install.sh, hooks/live-verify-gate.sh, guides/cc-isolated-usage.md, docs/working/research-2026-12-04-first-open-check-build.md, test/cc-first-open.bats, test/cc-isolated-functions.bats, test/cc-verify.bats, test/install-host.bats) plus the branch's commit messages; review pass 3, replicate r1
**Checked:** 2026-12-06 (sandbox clock 2026-12-07T05:2xZ UTC)
**Total claims checked:** 51
**Summary:** 32 verified, 11 mostly accurate, 3 stale, 2 incorrect, 3 unverifiable

Execution provenance (all runs: exit code recorded per claim; captured output in the scratch directory
`/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/fc1/`, abbreviated `$FC1` below):

- E1 `timeout 900 bats test/cc-first-open.bats`, cwd the worktree, exit 0, 21/21 ok, started 2026-12-07T05:2xZ (`$FC1/bats-time.txt`), output `$FC1/bats-cc-first-open.txt`.
- E2 `timeout 1200 bats -f 'first-open|--list with only|unacknowledged project hook|no --setting-sources|launch' test/cc-isolated-functions.bats`, cwd the worktree, exit 0, 28/28 ok, output `$FC1/bats-cc-isolated-fns.txt`.
- E3 `timeout 900 bats test/cc-host-tool-sources.bats test/cc-verify.bats`, cwd the worktree, exit 0, 24/24 ok, 2026-12-07T05:34:35Z, output `$FC1/bats-sources-verify.txt`.
- E4 `timeout 700 $FC1/probe-old.sh <worktree>` (HEAD's test/cc-first-open.bats against 6f46d46a's cc-first-open.sh, in a temp copy), cwd `$FC1`, exit 1 (expected: failures), 2026-12-07T05:32:01Z, output `$FC1/old-bats.txt`.
- E5 `timeout 60 $FC1/probe-list.sh <worktree>/devcontainer-config` (install copy in a temp dir, bless, then edit only cc-first-open.sh; run `--list` and a launch), cwd `$FC1`, exit 0, 2026-12-07T05:29:28Z, output `$FC1/list-out.txt`.
- E6 `timeout 60 $FC1/probe-cases.sh <worktree>/devcontainer-config` (instruction-file links), cwd `$FC1`, exit 0, 2026-12-07T05:29:52Z, output `$FC1/cases-out.txt`.
- E7 `timeout 30 $FC1/probe-fm.sh <worktree>/devcontainer-config` (fo_frontmatter_runs on YAML spellings), cwd `$FC1`, exit 0, ~2026-12-07T05:29Z, output `$FC1/fm-out.txt`.
- E8 `timeout 300 $FC1/probe-smoke.sh <worktree>/devcontainer-config /workspace` (read-only fo_check of the owner's main checkout, record dir in scratch), cwd `$FC1`, exit 0, 2026-12-07T05:33:16Z, output `$FC1/smoke-out.txt`.

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 10 entries) read; no claim below matches a logged pattern, and neither Incorrect verdict is a fabricated symbol (no log entry added).

---

## Claim 1: "sourced by cc-isolated.sh from the directory it is installed in; not run on its own. It defines functions only."

**Location:** `devcontainer-config/cc-first-open.sh:1-2`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what sourcing the file does; does not establish anything about how the functions behave once called.
**Legibility-target:** for-author

Sourcing also assigns globals, one of which the pass-2 fix (A6) relies on: `FO_CLAUDE=(--setting-sources user)          # narrowed until fo_launch widens it` (`devcontainer-config/cc-first-open.sh:39`), plus the `FO_MAX_*`, `FO_TIMEOUT`, `FO_JQ`, `FO_ENV_OK`, `FO_INERT`, `FO_HELPERS`, `FO_INTERP`, `FO_SHOW` assignments at `:23-38`. It runs no command at source time. Precise version: "It defines functions and their default settings (FO_CLAUDE starts narrowed); it runs nothing."

**Evidence:** `devcontainer-config/cc-first-open.sh:1-2`, `devcontainer-config/cc-first-open.sh:23-39`

---

## Claim 2: "A host tool (decision log row 71): install.sh's PAYLOAD installs it, the bless hashes it into host-tools.sha256, and cc-isolated.sh checks it before sourcing it."

**Location:** `devcontainer-config/cc-first-open.sh:3-4`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers PAYLOAD membership, host_tool_files membership and the check-then-source order in the launcher; does not establish that `--list` reports this tool's state (it does not: Claim 20).
**Legibility-target:** for-orchestrator-synthesis

`PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh egress claude-home)` (`devcontainer-config/install.sh:121`); `echo "cc-first-open.sh"` in `host_tool_files()` (`devcontainer-config/cc-isolated.sh:220`), which `compute_host_tools_manifest` hashes (`:226-235`); `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then ... source "$CC_ISOLATED_DIR/cc-first-open.sh"` (`devcontainer-config/cc-isolated.sh:752-756`).

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:215-235`, `devcontainer-config/cc-isolated.sh:750-759`

---

## Claim 3: "`--setting-sources user`, which drops the project's settings files (hooks, env, helpers, status line, permission rules), .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and in every subagent it starts (probed on Claude Code 2.1.336 ...)"

**Location:** `devcontainer-config/cc-first-open.sh:11-15`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the launcher passes exactly `--setting-sources user` when narrowed; does not establish what Claude Code does with the flag (external, recorded only as the research probe's result), nor the same statement in the guide.
**Legibility-target:** for-orchestrator-synthesis

The launcher side is checkable: `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}" || rc=$?` (`devcontainer-config/cc-isolated.sh:1018`), and E2's case "a launch on a checkout with an unacknowledged project hook starts claude narrowed" greps `'^devcontainer exec .* claude --setting-sources user$'`. What the flag drops inside Claude Code rests on the research doc's probe table (`docs/working/research-2026-12-04-first-open-check-build.md:26-33`), which needs a logged-in Claude Code to re-run; this sandbox has no egress and the review brief forbids starting sessions. Same claim at `guides/cc-isolated-usage.md:226-231`.

**Evidence:** `devcontainer-config/cc-isolated.sh:1018`, `docs/working/research-2026-12-04-first-open-check-build.md:22-33`, `guides/cc-isolated-usage.md:226-231`, `$FC1/bats-cc-isolated-fns.txt`

---

## Claim 4: "Settings are on when the checkout holds no settings file, .mcp.json, skill, subagent, command or workflow (instruction files alone do not count) ... instruction files and their @ imports are listed, not gated."

**Location:** `devcontainer-config/cc-first-open.sh:15-20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what increments FO_NCONF (the "on without asking" test) for regular files, links and non-regular paths; does not establish Claude Code's own treatment of linked instruction files.
**Legibility-target:** for-author

FO_NCONF also counts things that are not in the list: an instruction file that is a link — `fo_linked() { [ -L "$FO_WS/$1" ] || return 0; FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true; }` (`devcontainer-config/cc-first-open.sh:213-216`), called for `CLAUDE.md`/`AGENTS.md`/rules at `:257` and `:265`; any link under `.claude` (walk predicate `\( -name .claude -o -path '*/.claude/*' \) -type l` at `:227`, counted at `:258-259`); and any matched path that is a device, FIFO or socket (`FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)")` at `:247-248`). Executed (E6): a checkout holding only `AGENTS.md -> notes.md` printed "Loads as instructions once you acknowledge: AGENTS.md", a digest and "Project settings: OFF"; with `AGENTS.md -> ../shared/a.md` it printed "Cannot be acknowledged ... AGENTS.md (a link or path leaving the checkout)", i.e. gated permanently. A plain `AGENTS.md` alone printed "on (no settings file, ...)". Precise version: "instruction files alone do not count unless one is a link (then it is digested, and one leaving the checkout keeps settings off)".

**Evidence:** `devcontainer-config/cc-first-open.sh:213-216`, `devcontainer-config/cc-first-open.sh:227`, `devcontainer-config/cc-first-open.sh:247-268`, `$FC1/cases-out.txt`, `$FC1/probe-cases.sh`

---

## Claim 5: "or when the owner acknowledged the digest of exactly what it holds now (cc-isolated --trust-config DIGEST [REPO])"

**Location:** `devcontainer-config/cc-first-open.sh:17-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the record-match path in fo_check and the trust-config entry point; does not establish protection of the record file beyond its `-L` check.
**Legibility-target:** for-orchestrator-synthesis

`if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi` (`devcontainer-config/cc-first-open.sh:310`), reached only after `[ "${#FO_BAD[@]}" = 0 ] || return 0` (`:308`). E1 cases "acknowledging the printed digest turns settings on at the next launch" and "a change to the hook's script, its mode or the skills turns settings off again" pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:300-312`, `$FC1/bats-cc-first-open.txt`

---

## Claim 6: "Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)"

**Location:** `devcontainer-config/cc-first-open.sh:19-20`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unmodelled settings/MCP keys and shapes, unreadable or oversized files, walk failures, jq failures and the timeouts; does not establish behavior for Claude Code configuration files outside the walk's name list (stated residual, research §4 item 4).
**Legibility-target:** for-orchestrator-synthesis

Unmodelled values become BAD records (`else ["BAD","settings key "+$k+" (not on the reviewed list)",""] end end'` at `devcontainer-config/cc-first-open.sh:143`; `*) FO_BAD+=("$l ($f)") ;;` at `:177`); unreadable content sets FO_ERR (`[ -n "$h" ] || { FO_ERR="$1 cannot be read"; return 0; }` at `:191`; `FO_ERR="jq could not read $f"` at `:162`); fo_launch prints FO_ERR (`check incomplete: $(fo_vis "$FO_ERR")` at `:348`) and fo_screen prints FO_BAD (`:319`). E1 cases "each H2 path keeps settings off and names the gap", "an unmodelled settings key, hook type or env entry cannot be acknowledged" and "a jq or depth walk that fails partway ..." pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:119-195`, `devcontainer-config/cc-first-open.sh:338-361`, `$FC1/bats-cc-first-open.txt`

---

## Claim 7: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two external shell functions called; does not establish the external commands needed (jq, timeout, readlink -f, sha256sum, find).
**Legibility-target:** for-orchestrator-synthesis

`printf '%s\n' "$s" | scan_vis` (`devcontainer-config/cc-first-open.sh:47`) and `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }` (`:298`); both are defined by the sourcing launcher (`projects_dir()` at `devcontainer-config/cc-isolated.sh:88-90`; cc-exit-scan.sh sourced at `:754`, before cc-first-open.sh at `:756`). No other function outside the file is called (paraphrased — no quote available because the claim covers absence of further external calls across the whole file, checked by reading all 389 lines).

**Evidence:** `devcontainer-config/cc-first-open.sh:47`, `devcontainer-config/cc-first-open.sh:298`, `devcontainer-config/cc-isolated.sh:88-90`, `devcontainer-config/cc-isolated.sh:752-757`

---

## Claim 8: "FO_TIMEOUT ... # seconds for each walk, and for the reads after it"

**Location:** `devcontainer-config/cc-first-open.sh:26`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the read deadline is checked; does not establish whether any regular-file read on a local file system can in practice run long.
**Legibility-target:** for-author

Both walks run under `timeout "$FO_TIMEOUT"` (`devcontainer-config/cc-first-open.sh:224`, `:233`). The reads get a deadline that is only polled between files: `end=$((SECONDS + FO_TIMEOUT))` then, at the top of each iteration, `[ "$SECONDS" -le "$end" ] || { FO_ERR="reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)"; break; }` (`:242-245`). A single slow read (sha256sum of a large regular file in fo_rec at `:190`, which runs before fo_jq's size cap at `:121`) is not interrupted, and the re-hash of every named script after the loop — `for p in "${FO_NAMED[@]}"; do fo_rec "$p" || true; done` (`:279`) — is outside the deadline. Precise version: "checked before each matched file is read; one read, and the named-script hashes after the loop, are not bounded".

**Evidence:** `devcontainer-config/cc-first-open.sh:224-245`, `devcontainer-config/cc-first-open.sh:279`, `devcontainer-config/cc-first-open.sh:185-195`

---

## Claim 9: "FO_CLAUDE=(--setting-sources user) # narrowed until fo_launch widens it"

**Location:** `devcontainer-config/cc-first-open.sh:39`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the value after sourcing and fo_launch's only widening path; does not establish the value when cc-first-open.sh fails its host-tool check (the launch then refuses before any exec, `devcontainer-config/cc-isolated.sh:840-858`).
**Legibility-target:** for-orchestrator-synthesis

`fo_launch` re-narrows first (`FO_CLAUDE=(--setting-sources user)` at `devcontainer-config/cc-first-open.sh:339`) and widens only under `if [ "$FO_STATE" = on ]; then FO_CLAUDE=()` (`:341-342`). E1 "FO_CLAUDE starts narrowed once the tool is sourced, before any launch" passes at HEAD and fails against 6f46d46a's file (E4, `not ok 2`).

**Evidence:** `devcontainer-config/cc-first-open.sh:39`, `devcontainer-config/cc-first-open.sh:338-346`, `$FC1/bats-cc-first-open.txt`, `$FC1/old-bats.txt`

---

## Claim 10: "ROOT (the directory holding the .claude/ or .mcp.json, relative to the checkout) ... @R stands for $CLAUDE_PROJECT_DIR, /workspace/ for the container's mount point."

**Location:** `devcontainer-config/cc-first-open.sh:56-59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how fo_target resolves @R and /workspace/; does not establish whether Claude Code ever loads a settings file below the checkout root (if it does not, the divergence below has no effect).
**Legibility-target:** for-author

`@R/*) p="${1:+$1/}${t#@R/}" ;;` (`devcontainer-config/cc-first-open.sh:63`) resolves @R against ROOT, the directory of that settings file; for `sub/.claude/settings.json` the root is `sub` (`d="${d%.claude}"; d="${d%/}"` at `:255`). `$CLAUDE_PROJECT_DIR` in the container is the project root `/workspace` (`"workspaceFolder": "/workspace"`, `devcontainer-config/devcontainer.json:135`), not `/workspace/sub`. So @R equals `$CLAUDE_PROJECT_DIR` only for the checkout-root settings file and `.mcp.json`. `/workspace/*) p="${t#/workspace/}" ;;` (`:64`) is checkout-relative as stated.

**Evidence:** `devcontainer-config/cc-first-open.sh:56-72`, `devcontainer-config/cc-first-open.sh:250-256`, `devcontainer-config/devcontainer.json:134-135`

---

## Claim 11: "Only "$CLAUDE_PROJECT_DIR" and plain words are modelled: any other shell syntax (a variable, quoting inside a word, sh -c, a pipe, a newline) ... is unacknowledgeable. A literal @ is refused before @R stands in ... and so is a first word holding =."

**Location:** `devcontainer-config/cc-first-open.sh:89-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_cmd's refusals for hooks, helpers and status line; does not establish fo_prog's file resolution beyond fo_target (Claim 10).
**Legibility-target:** for-orchestrator-synthesis

`if [[ "$c" == *@* ]]; then FO_BAD+=...` precedes the `$CLAUDE_PROJECT_DIR` substitutions (`devcontainer-config/cc-first-open.sh:97-98`); newline/CR/tab refused (`:99`); `if [[ "${w[0]:-}" == *=* ]]; then FO_BAD+=("$2: $3 (a leading assignment)")` (`:101`); each word, after stripping one pair of whole-word double quotes, must match `[A-Za-z0-9@._/+:,%=-]` only (`:102-108`). `sh -c` is refused by the anchoring rule at `:112-113` (second word `-c`), not the character class — same outcome. E1 cases "commands that fetch, use shell syntax or leave the checkout ..." and "a command whose digested file is not the one that runs ..." pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:95-115`, `$FC1/bats-cc-first-open.txt`

---

## Claim 12a: "only a script anchored at the project root resolves to the file digested" (the anchoring rule as enforced)

**Location:** `devcontainer-config/cc-first-open.sh:110-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that hooks, helpers and status line with a script word not starting `@R/` or `/workspace/` are refused, and that `.mcp.json` servers skip this rule; does not establish Claude Code's runtime cwd (Claim 12b).
**Legibility-target:** for-orchestrator-synthesis

`t="${out[0]}"; [[ "$t" == */* ]] || t="${out[1]:-}"` then `if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then FO_BAD+=("$2: $3 (a relative path follows the session's current directory; anchor it at \"\$CLAUDE_PROJECT_DIR\")"); return 0; fi` (`devcontainer-config/cc-first-open.sh:112-113`). fo_cmd is called only for `CMD` records (`:166`); `.mcp.json` `ARGV` records go to fo_prog directly (`:175`). E1 "a hook or status line naming a relative script cannot be acknowledged (it follows the session's cd)" passes at HEAD and fails against 6f46d46a (E4, `not ok 9`). An absolute first word other than `/workspace/` (e.g. `/usr/bin/env`) is also refused, under the "relative path" wording.

**Evidence:** `devcontainer-config/cc-first-open.sh:110-115`, `devcontainer-config/cc-first-open.sh:164-176`, `$FC1/bats-cc-first-open.txt`, `$FC1/old-bats.txt`

---

## Claim 12b: "Claude Code runs these in the session's current directory, which a cd moves" (also: hooks documentation recommends `$CLAUDE_PROJECT_DIR`; `.mcp.json` stdio servers "start once from the project root")

**Location:** `devcontainer-config/cc-first-open.sh:110`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers the claim about Claude Code's runtime working directory for hooks, helpers, status line and MCP servers; does not establish anything in this repo's code.
**Legibility-target:** for-orchestrator-synthesis

The claim is about Claude Code internals and its documentation, not this repository (paraphrased — no quote available because the subject is external behaviour with no in-repo implementation). The same claim appears at `docs/working/research-2026-12-04-first-open-check-build.md:115` ("what Claude Code's hook documentation recommends"; "`.mcp.json` stdio servers, which start once from the project root"), `guides/cc-isolated-usage.md:274-276`, and in cdc29a3d's message. Needed: the Claude Code hooks/MCP docs or a host probe (a hook printing `pwd` after a `cd`); the sandbox has no egress.

**Evidence:** `devcontainer-config/cc-first-open.sh:110-111`, `docs/working/research-2026-12-04-first-open-check-build.md:115`, `guides/cc-isolated-usage.md:274-276`

---

## Claim 13: "fo_frontmatter_runs FILE: true when FILE's front matter (between the first two --- lines) names hooks or mcpServers ...: as a plain, quoted or tagged key (indented, a blank before the colon, in a flow mapping, CRLF or a byte-order mark). A line that could spell a key some other way (a backslash escape; an explicit-key, alias, anchor or directive mark where a key starts) counts as naming them"

**Location:** `devcontainer-config/cc-first-open.sh:197-202`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the awk matcher on the listed spellings and on nine further spellings tried; does not establish how Claude Code's own front-matter parser delimits front matter (leading blank lines, CR-only line endings), which decides whether the two misses below matter.
**Legibility-target:** for-author

The awk requires line 1 itself to be `---` (after stripping CR and a BOM): `NR == 1 && $0 !~ /^---[ \t]*$/ { exit 1 }` (`devcontainer-config/cc-first-open.sh:205`), with key match `/(^|[ \t{,?])["'"'"']?(hooks|mcpServers)["'"'"']?[ \t]*:/` and mark match `/(^|[{,])[ \t]*(-[ \t]+)*[?*&%]/` plus `/\\/` (`:206-207`). E7 results: flagged — `!!str hooks: x`, `!<tag:yaml.org,2002:str> hooks: x`, `"hooks"<TAB>: x`, a flow mapping continued onto a second line (`{a: 1,` / ` hooks: x}`), `? |` / `  hooks` / `: x`, `{"a":1,"hooks":2}`, `--- ` with a trailing blank, a front matter closed by `...`; not flagged — a file whose front matter starts after a leading blank line (`\n---\nhooks: x\n---`), a file with CR-only line endings (`---\rhooks: x\r---\r`, one awk record), and `[hooks]: x` (a sequence key, not `hooks`). The listed spellings are all caught (E1 front-matter case passes at HEAD, fails at 6f46d46a: E4 `not ok 17`). Precise version: "front matter (a first line of `---`, up to the next `---` line)"; whether Claude Code accepts a leading blank line or CR-only endings is unverified.

**Evidence:** `devcontainer-config/cc-first-open.sh:197-209`, `$FC1/fm-out.txt`, `$FC1/probe-fm.sh`, `$FC1/old-bats.txt`

---

## Claim 14: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:246`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path the walk matched; does not establish the same guard for scripts named by commands (those go through fo_target's `[ -f "$r" ]`, `:70`, which also excludes them).
**Legibility-target:** for-orchestrator-synthesis

`if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue; fi` (`devcontainer-config/cc-first-open.sh:247-248`) runs before the `case` that reads files. E1 "a link to a device is never read: the check finishes and settings stay off" passes (under `timeout 20`) and fails against 6f46d46a (E4, `not ok 13`).

**Evidence:** `devcontainer-config/cc-first-open.sh:243-249`, `$FC1/bats-cc-first-open.txt`, `$FC1/old-bats.txt`

---

## Claim 15: "a rejected settings file or skill is not read further" (the `fo_rec ... || continue` changes; research §7 A3, cdc29a3d)

**Location:** `devcontainer-config/cc-first-open.sh:251`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the settings/.mcp.json and skills/agents/commands/workflows branches; does not establish anything for instruction files, whose `fo_linked` uses `|| true` and still greps the file for imports (`:265-268`) — a link leaving the checkout is grepped through to its target.
**Legibility-target:** for-orchestrator-synthesis

`FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue; FO_SETTINGS+=("$p")` (`devcontainer-config/cc-first-open.sh:251`) and `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue` (`:259`); fo_rec returns 1 after adding a BAD record for a path leaving the checkout or not a regular file (`:188-189`). After `continue` neither fo_jq nor the front-matter/`!` greps run.

**Evidence:** `devcontainer-config/cc-first-open.sh:183-195`, `devcontainer-config/cc-first-open.sh:250-268`

---

## Claim 16: "FO_BAD+=("$p (a linked directory the walk does not enter)")"

**Location:** `devcontainer-config/cc-first-open.sh:260`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reachability of this message; does not affect the outcome (the linked directory still keeps settings off).
**Legibility-target:** for-author

Since cdc29a3d the branch is unreachable: a link to a directory reaches `fo_rec "$p" || continue` (`devcontainer-config/cc-first-open.sh:259`) first, and fo_rec rejects it — `[ -f "$r" ] || { FO_BAD+=("$1 (not a regular file)"); return 1; }` (`:189`) — so `continue` skips `if [ -L "$FO_WS/$p" ] && [ -d "$FO_WS/$p" ]` (`:260`). At 6f46d46a the call was `fo_rec "$p"` without `|| continue` (`git show 6f46d46a:devcontainer-config/cc-first-open.sh`, line 243), so both messages printed. A linked `.claude` or `.claude/skills` inside the checkout is now named only "(not a regular file)", never "a linked directory the walk does not enter". No test asserts the latter text (grep of test/*.bats: no hit).

**Evidence:** `devcontainer-config/cc-first-open.sh:185-189`, `devcontainer-config/cc-first-open.sh:258-264`

---

## Claim 17: "fo_trust WS PID DIGEST: record an acknowledgement, only of the digest the checkout has now and only when everything in it is modelled."

**Location:** `devcontainer-config/cc-first-open.sh:363-364`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-check, the BAD refusal and the digest comparison; does not establish atomicity against a concurrent change to the checkout between fo_check and the write.
**Legibility-target:** for-orchestrator-synthesis

`fo_check "$1" "$2"` (`devcontainer-config/cc-first-open.sh:368`), then refusals on FO_ERR (`:369`), on BAD (`if [ "${#FO_BAD[@]}" -gt 0 ]; then ... return 1`, `:371-375`) and on a mismatch (`if [ "$3" != "$FO_DIGEST" ]; then ... return 1`, `:376-380`) before the write (`:383-386`). E1 "a stale or malformed digest is refused and nothing is recorded" and "an unmodelled settings key ... cannot be acknowledged" pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:363-389`, `$FC1/bats-cc-first-open.txt`

---

## Claim 18: "Each step checked: the launcher calls this left of `||`, where errexit is off."

**Location:** `devcontainer-config/cc-first-open.sh:382`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the write sequence and the launcher's call site; does not establish behavior of fo_check's own internal failures under errexit-off (they surface as FO_ERR, e.g. a failed mktemp makes the walk's redirect fail).
**Legibility-target:** for-orchestrator-synthesis

Call site: `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` (`devcontainer-config/cc-isolated.sh:887`). The steps: `if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")" && printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"; }; then [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write ..." >&2; return 1; fi` (`devcontainer-config/cc-first-open.sh:383-386`). E1 "--trust-config says so and records nothing when the record cannot be written" calls it as `fo_trust ... || trc=$?` with a read-only projects dir and passes; it fails against 6f46d46a (E4, `not ok 14`).

**Evidence:** `devcontainer-config/cc-first-open.sh:381-389`, `devcontainer-config/cc-isolated.sh:887`, `$FC1/bats-cc-first-open.txt`, `$FC1/old-bats.txt`

---

## Claim 19: "cc-isolated --trust-config DIGEST [WS] — load WS's own Claude Code settings from the next launch, after reading the first-open check a launch prints"

**Location:** `devcontainer-config/cc-isolated.sh:22-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers argument parsing and dispatch; does not establish fo_trust's internals (Claims 17-18).
**Legibility-target:** for-orchestrator-synthesis

`--trust-config) [ $# -ge 2 ] || arg_usage_error "--trust-config needs the digest a launch printed."; action="trust"; fo_digest="$2"; shift 2 ;;` (`devcontainer-config/cc-isolated.sh:803-804`); WS is resolved like the other actions before `fo_trust` at `:887`. Same row in `guides/cc-isolated-usage.md:30`.

**Evidence:** `devcontainer-config/cc-isolated.sh:22-24`, `devcontainer-config/cc-isolated.sh:795-805`, `devcontainer-config/cc-isolated.sh:887`

---

## Claim 20: "Each entry point's file list: the launcher refuses on the two files it executes (and only warns on cc-push)" — and `--list`'s "Host tools — match the bless (...)" line

**Location:** `devcontainer-config/cc-isolated.sh:521-523`
**Type:** Staleness / Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers list_projects' host-tool report and its comment; does not establish anything about the launch-time refusal itself, which is correct.
**Legibility-target:** for-author

The launcher now refuses on three files — `verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh` (`devcontainer-config/cc-isolated.sh:752`) — but `--list` still checks two: `lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh)" || true` (`:531`), and prints `Host tools — match the bless ($(host_tool_files ...))` when `lerr` and `perr` are empty (`:535-536`). Executed (E5): after a bless, appending one line to the installed cc-first-open.sh, `--list` printed `Host tools — match the bless (cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh cc-first-open.sh)`, while a launch printed `ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge: .../cfg/cc-first-open.sh changed since the last bless`. The comment and the `lerr` list are as on main; the branch added a third launcher-checked file without updating them.

**Evidence:** `devcontainer-config/cc-isolated.sh:519-544`, `devcontainer-config/cc-isolated.sh:750-759`, `$FC1/list-out.txt`, `$FC1/probe-list.sh`

---

## Claim 21: list_projects' `compgen -G "$pd/*.profile"` reports no projects when projects/ holds only `.first-open` records (test "--list with only first-open acknowledgements in projects/ reports no projects, cleanly")

**Location:** `devcontainer-config/cc-isolated.sh:550`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a projects dir with no `*.profile`; does not establish behavior for a projects dir path containing glob metacharacters.
**Legibility-target:** for-orchestrator-synthesis

`if [ ! -d "$pd" ] || ! compgen -G "$pd/*.profile" > /dev/null; then echo "No projects registered ..."; return 0; fi` (`devcontainer-config/cc-isolated.sh:550-553`); before it, the main version `[ -z "$(ls -A "$pd" 2>/dev/null)" ]` let a `.first-open` file through to `for f in "$pd"/*.profile` (`:558`) with no match. E2 test 8 passes; it asserts `"No projects registered"` and no `"No such file"` (`test/cc-isolated-functions.bats:1460-1468`).

**Evidence:** `devcontainer-config/cc-isolated.sh:548-566`, `test/cc-isolated-functions.bats:1460-1468`, `$FC1/bats-cc-isolated-fns.txt`

---

## Claim 22: "ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge:"

**Location:** `devcontainer-config/cc-isolated.sh:841`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which actions reach the refusal; does not establish which host-tool changes trigger it (see Claim 40).
**Legibility-target:** for-orchestrator-synthesis

`if [ -n "$HOST_TOOLS_ERR" ] && [ "$action" != "bless" ] && [ "$action" != "list" ]; then` (`devcontainer-config/cc-isolated.sh:840`) covers action `trust` (set at `:804`), and the gate precedes the trust dispatch at `:887`. E5 printed this exact line on a launch.

**Evidence:** `devcontainer-config/cc-isolated.sh:838-858`, `$FC1/list-out.txt`

---

## Claim 23: "The first-open check (cc-first-open.sh): before `devcontainer up` and the baseline." and the exec carrying FO_CLAUDE

**Location:** `devcontainer-config/cc-isolated.sh:926-927`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers order in main() for the launch action; does not establish anything for `--probe-only`, which skips the check and starts no claude.
**Legibility-target:** for-orchestrator-synthesis

`[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` (`devcontainer-config/cc-isolated.sh:927`) precedes the git baseline (`:928-960`), the not-verified note (`:962-967`), `devcontainer up "${dc[@]}"` (`:979`) and `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}" || rc=$?` (`:1018`). fo_launch is the last command of its `||` list, so errexit applies inside it (a failure ends the launcher before any claude starts). E2 "a launch on a checkout with an unacknowledged project hook starts claude narrowed" and the no-config assertion `grep -q '^devcontainer exec .* claude$'` (`test/cc-isolated-functions.bats:1571-1572`) pass.

**Evidence:** `devcontainer-config/cc-isolated.sh:921-980`, `devcontainer-config/cc-isolated.sh:1015-1020`, `$FC1/bats-cc-isolated-fns.txt`

---

## Claim 24: "S8 caps of 25 lines in `cc-isolated.sh` and 5 in `install.sh`, a host tool under 400 lines"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch diff against main by `git diff --numstat`; does not establish how the brief counts modified lines (both counts are under the cap).
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat refs/heads/main...HEAD -- devcontainer-config/` (cwd the worktree, exit 0, 2026-12-07T05:2xZ) printed `389 0 cc-first-open.sh`, `16 5 cc-isolated.sh`, `1 1 install.sh`; `wc -l` gives 389 for cc-first-open.sh (output quoted here; not saved to a file). cc-isolated.sh: 16 `+` lines (11 new, 5 rewritten in place), under 25; install.sh 1, under 5; cc-first-open.sh 389, under 400.

**Evidence:** `devcontainer-config/cc-first-open.sh:1-389`, `devcontainer-config/install.sh:121`

---

## Claim 25: "`devcontainer-config/cc-isolated.sh` (+14 lines)" and "`hooks/live-verify-gate.sh` (one line changed)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:65-66`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two size statements in §3; does not affect the cap claim (Claim 24).
**Legibility-target:** for-author

Same numstat as Claim 24: cc-isolated.sh is `16 5` (16 added lines, net +11), neither 14. hooks/live-verify-gate.sh changes three lines: the comment `# HOST TOOLS (decision log row 71). cc-exit-scan.sh, cc-gitdir.sh, cc-push.sh, cc-verify.sh,` / `# cc-first-open.sh run on the host ...` (`hooks/live-verify-gate.sh:23-24`) and the pattern `host_tools='^devcontainer-config/(...|cc-first-open\.sh)'` (`:124`). Precise version: "+16 lines (net +11)"; "one pattern line and its comment".

**Evidence:** `devcontainer-config/cc-isolated.sh:22-24`, `hooks/live-verify-gate.sh:23-24`, `hooks/live-verify-gate.sh:124`

---

## Claim 26: "A headless `claude -p` started inside the session gets no flag either; the harness's two keep project settings out by running in a temp directory (§7)."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:76`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named callers' cwd and flags; does not establish that no other headless `claude -p` call exists in the repo.
**Legibility-target:** for-orchestrator-synthesis

`with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:` ... `cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery` (`scripts/lite-review.py:167-178`); generate-reports runs `temp_dir=$(mktemp -d)`, copies the fixture in (`cp -R "$fixture_path"/. "$temp_dir"/`), and runs `(cd "$temp_dir" && ... | claude "${claude_args[@]}"` with `--strict-mcp-config --restricted --safe-mode` (`test/skills/generate-reports.bash:228`, `:249-286`). §7 decision 2 (`:113`) states the fixture-copy detail exactly.

**Evidence:** `scripts/lite-review.py:165-180`, `test/skills/generate-reports.bash:228-286`, `docs/working/research-2026-12-04-first-open-check-build.md:113`

---

## Claim 27: "Tool replaced on the host. The installed copy is hash-checked by `verify_host_tools` before it is sourced; a mismatch refuses every launch, as for the other host tools."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:84`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers launch-time behaviour on a changed cc-first-open.sh; does not establish `--list` reporting (Claim 20).
**Legibility-target:** for-author

Refusal confirmed (E5). "As for the other host tools" holds for cc-exit-scan.sh and cc-gitdir.sh only: cc-push.sh is checked separately and only warns — `echo "WARNING: $push_err — do not run cc-push until you have reviewed it and re-blessed." >&2` (`devcontainer-config/cc-isolated.sh:862-866`) — and cc-verify.sh is not checked by the launcher at all (the only verify_host_tools calls are at `:531`, `:532`, `:752`, `:851`, `:864`, none naming cc-verify.sh). Precise version: "as for cc-exit-scan.sh and cc-gitdir.sh".

**Evidence:** `devcontainer-config/cc-isolated.sh:752`, `devcontainer-config/cc-isolated.sh:859-866`, `$FC1/list-out.txt`

---

## Claim 28: owner's host check: "run `cc-isolated` on a checkout with a `.claude/settings.json` hook anchored at `"$CLAUDE_PROJECT_DIR"`; the screen prints, ... `--setting-sources user`; then `cc-isolated --trust-config <digest> <repo>` and relaunch: the line says on, and ... no `--setting-sources`."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the steps follow the code's acknowledgeable path (an anchored hook to an in-checkout script; relative ones are now refused); does not establish the host-side outcome, which only the owner's run can show.
**Legibility-target:** for-orchestrator-synthesis

E1's `with_hook` builds exactly this fixture (`hook_settings "$WS/.claude/settings.json" '"$CLAUDE_PROJECT_DIR"/.claude/hooks/check.sh'`, `test/cc-first-open.bats:45-50`) and "acknowledging the printed digest turns settings on at the next launch" passes; the on line is `echo "Project settings: on (you acknowledged digest $FO_DIGEST)."` (`devcontainer-config/cc-first-open.sh:343`). The instruction specifies an anchored hook, as decision 3 requires.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:89`, `test/cc-first-open.bats:45-89`, `devcontainer-config/cc-first-open.sh:338-346`, `$FC1/bats-cc-first-open.txt`

---

## Claim 29: "A smoke run of the check against the owner's main checkout ...: 4.4 s, acknowledgeable, digest printed"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:90`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the main checkout is still acknowledgeable under HEAD's stricter rules; does not reproduce the 4.4 s or 464-line figures (a different moment, checkout state and load).
**Legibility-target:** for-orchestrator-synthesis

E8 at HEAD's cc-first-open.sh on `/workspace`: `seconds=10 state=off err= nconf=34 bad=0 run=0` — no FO_ERR and no BAD record, so a digest is offered (acknowledgeable). Run time 10 s on a shared host with another session's bats suite running.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:90`, `$FC1/smoke-out.txt`, `$FC1/probe-smoke.sh`

---

## Claim 30: §7: merge b9602221 resolved each modify/delete conflict by taking the deletion; decision 2 removes the CC_PROJECT_SETTINGS mark ("one line there rewritten in place")

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:111-113`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers presence of the deleted files and the mark at HEAD; does not establish the content of the merge's conflict resolution beyond the result.
**Legibility-target:** for-orchestrator-synthesis

`ls scripts/self-improvement.sh scripts/lib/si-morning-summary.sh` reports "No such file or directory" for both; `grep -rn 'CC_PROJECT_SETTINGS\|claude_headless_flags'` over devcontainer-config, the guide and both bats files returns nothing (paraphrased — no quote available because the claim covers absence of code: no matching grep results). The exec line at `devcontainer-config/cc-isolated.sh:1018` is the one modified line (`claude "${FO_CLAUDE[@]}"`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1018`, `docs/working/research-2026-12-04-first-open-check-build.md:111-113`

---

## Claim 31: "Relative paths stay acknowledgeable for `.mcp.json` stdio servers"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:115`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code path (MCP argv skips fo_cmd's anchoring); does not establish the rationale's premise about where Claude Code starts stdio servers (Claim 12b).
**Legibility-target:** for-orchestrator-synthesis

ARGV records call `fo_prog "$root" "$l ($f)" "$(printf '%q ' "${a[@]}")" "${a[@]}"` directly (`devcontainer-config/cc-first-open.sh:175`), not fo_cmd. E1 "a stdio MCP server with an in-checkout script is digested ..." uses `args: ["tools/srv.js"]` (relative) and asserts no "Cannot be acknowledged" (`test/cc-first-open.bats:179-184`); it passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:164-176`, `test/cc-first-open.bats:176-188`, `$FC1/bats-cc-first-open.txt`

---

## Claim 32: pass-2 list: "eleven amber rows"; A1-A6 fixed, "each new path with a bats case checked to fail against 6f46d46a's `cc-first-open.sh`"; A5 "(`cc-isolated.sh`, no new line)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:117-126`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers A1-A4 and A6 by the old-code test run, A5 by the diff, and the row count in the rubric; does not establish that the A7-A10 text corrections are complete (Claims 20, 40 find two host-tool prose spots not corrected).
**Legibility-target:** for-orchestrator-synthesis

E4 (HEAD's tests against 6f46d46a's cc-first-open.sh): `not ok` for tests 2 (A6), 9 (A2), 12 and 13 (A3), 14 (A4), 17 (A1); test 1 also fails there (launch-line wording). A5's change replaces one line in place (`if [ ! -d "$pd" ] || ! compgen -G "$pd/*.profile" > /dev/null; then`, `devcontainer-config/cc-isolated.sh:550`). `grep -c '^| A[0-9]'` over the rubric `docs/reviews/code-review-rubric-2026-12-06-feat-first-open-check.md` returns 11.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:117-126`, `devcontainer-config/cc-isolated.sh:550`, `$FC1/old-bats.txt`

---

## Claim 33: launch sequence step 3: "Before the note below, the **first-open check** reads the checkout's Claude Code configuration and decides whether the session loads it ... If no live probe has recorded the hash yet, say so"

**Location:** `guides/cc-isolated-usage.md:78-83`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers order relative to check_manifest, the hash and the not-verified note; does not establish the order of the git-baseline checks, which the step does not mention (they run between the check and the note).
**Legibility-target:** for-orchestrator-synthesis

`check_manifest` (`devcontainer-config/cc-isolated.sh:916`), `CC_CONFIG_HASH="$(blessed_hash)"` (`:919`), `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` (`:927`), then `if ! is_verified_live; then echo "NOTE: blessed config $CC_CONFIG_HASH has NOT been verified in a live container."` (`:962-963`), then `devcontainer up` (`:979`).

**Evidence:** `devcontainer-config/cc-isolated.sh:916-979`

---

## Claim 34: "A headless `claude -p` started inside the session gets no flag of its own. The harness's two keep project settings out by other means: `scripts/lite-review.py` runs in an empty temp directory, and `test/skills/generate-reports.bash` runs in a temp copy of its fixture with `--restricted --safe-mode`."

**Location:** `guides/cc-isolated-usage.md:232-235`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named scripts' cwd and flags; does not establish what `--restricted --safe-mode` drop inside Claude Code (documented only in the script's own comment, `test/skills/generate-reports.bash:74-79`).
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claim 26: `cwd=empty_cwd` (`scripts/lite-review.py:178`); `cp -R "$fixture_path"/. "$temp_dir"/` and `--strict-mcp-config --restricted --safe-mode)` (`test/skills/generate-reports.bash:265`, `:228`). Nothing in the launcher passes a flag into the session's environment (the mark is gone, Claim 30).

**Evidence:** `scripts/lite-review.py:165-180`, `test/skills/generate-reports.bash:74-79`, `test/skills/generate-reports.bash:228-286`

---

## Claim 35: "When settings are on without asking. A checkout with no `.claude/` settings, skills, subagents, commands or workflows and no `.mcp.json` at any depth ... (instruction files and their `@` imports are listed on a screen, never gated)."

**Location:** `guides/cc-isolated-usage.md:237-241`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 4; does not establish Claude Code behavior.
**Legibility-target:** for-author

"Never gated" does not hold for a linked instruction file: `fo_linked` counts it as configuration (`FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true`, `devcontainer-config/cc-first-open.sh:215`), so E6's checkout holding only `AGENTS.md -> notes.md` launched OFF with a digest to acknowledge, and one with `AGENTS.md -> ../shared/a.md` could not be acknowledged. A link anywhere under `.claude/`, or a FIFO/device at a matched name, also turns this case off (`:227`, `:247-248`). The guide's own "What cannot be acknowledged" (`guides/cc-isolated-usage.md:282-283`) names the leaving-link case; this paragraph should carry the qualifier (a `CLAUDE.md -> AGENTS.md` checkout is a common shape).

**Evidence:** `guides/cc-isolated-usage.md:237-241`, `devcontainer-config/cc-first-open.sh:211-216`, `devcontainer-config/cc-first-open.sh:247-268`, `$FC1/cases-out.txt`

---

## Claim 36: "What a launch prints otherwise" — groups, "every settings file in full (up to 200 lines each)", "Every string from the checkout is escaped to one line. The session still starts, narrowed."

**Location:** `guides/cc-isolated-usage.md:243-253`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_screen's groups and escaping; does not establish the session start on hosts (hermetic stub only).
**Legibility-target:** for-orchestrator-synthesis

fo_screen prints the nine groups in the stated order (`devcontainer-config/cc-first-open.sh:318-326`) and each settings file via `"$FO_JQ" . "$FO_WS/$f" 2>/dev/null | scan_vis | awk '{ if (NR <= 200) print "    " $0 } ...'` (`:329-330`); items go through fo_vis, which escapes backslash, newline and CR (`:44-48`). E1 "a newline in a command or a file name is printed escaped, never as its own line" and "the advisory groups name install, host, diff-hiding and fetched files" pass; fo_launch returns 0 after the screen, so the launch continues (`:352-360`).

**Evidence:** `devcontainer-config/cc-first-open.sh:44-48`, `devcontainer-config/cc-first-open.sh:314-361`, `$FC1/bats-cc-first-open.txt`

---

## Claim 37: "It re-reads the checkout and records the digest only if it still matches ..., in `~/.config/claude-devcontainer/projects/<project-id>.first-open`, outside every bind mount. The digest covers path, executable bit and content of every settings file, `.mcp.json`, skill, subagent, command and workflow file, and every in-checkout script a command names."

**Location:** `guides/cc-isolated-usage.md:260-267`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers record location, the re-check and the listed digest inputs; does not establish that the list is exhaustive (links under `.claude/` and linked instruction files are digested too), nor that a non-default CLAUDE_DEVC_CONFIG_DIR stays outside the mounts.
**Legibility-target:** for-orchestrator-synthesis

`config_dir() { echo "${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}"; }` and `projects_dir() { echo "$(config_dir)/projects"; }` (`devcontainer-config/cc-isolated.sh:84-90`); the container's mounts are two named volumes and the workspace bind (`devcontainer-config/devcontainer.json:77-79`, `:134`). Record: `printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"` — path, resolved path, executable bit, sha256 (`devcontainer-config/cc-first-open.sh:193`), added for settings/.mcp.json (`:251`), `.claude/{skills,agents,commands,workflows}` (`:259`) and FO_NAMED scripts (`:279`).

**Evidence:** `devcontainer-config/cc-isolated.sh:84-90`, `devcontainer-config/devcontainer.json:77-79`, `devcontainer-config/cc-first-open.sh:183-195`, `devcontainer-config/cc-first-open.sh:250-279`

---

## Claim 38: "What cannot be acknowledged" paragraph (command allowlist; unanchored hook/helper/status-line script; non-command hook type; unmodelled key; front-matter keys and marks; device/FIFO/socket; `@` in a command or `$` in MCP command/args; leading assignment; env off the list; a link leaving the checkout, instruction files included)

**Location:** `guides/cc-isolated-usage.md:269-283`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed item against the code and E1; does not establish the "since Claude Code runs it from the session's current directory" rationale (Claim 12b) nor completeness (e.g. MCP servers also refuse `@`; a `.claude` link inside the checkout is also refused).
**Legibility-target:** for-orchestrator-synthesis

Items map to: fo_prog allowlist (`devcontainer-config/cc-first-open.sh:77-87`); anchoring (`:112-113`); hook type (`:134-135`); unmodelled keys (`:143`); front matter (`:262`, Claim 13); device guard (`:247-248`); `@` (`:97`) and MCP `$`/`@` (`if [[ "${a[*]}" == *[\$@]* ]]`, `:174`); leading assignment (`:101`); env (`:140-141`, `:152`); leaving links (`:188`). Each has a passing E1 case (test names at `test/cc-first-open.bats:123`, `:144`, `:160`, `:214`, `:242`, `:277`, `:293`, `:307`).

**Evidence:** `devcontainer-config/cc-first-open.sh:77-115`, `devcontainer-config/cc-first-open.sh:123-176`, `devcontainer-config/cc-first-open.sh:183-262`, `$FC1/bats-cc-first-open.txt`

---

## Claim 39: "What turns settings off again. Any change to what the digest covers ... at the next launch; anything the check cannot read or model (no `jq` on the host, an unparseable file, an unreadable path, more than 5,000 matching files, deeper than 40 levels, either walk over 60 s or failing, or reading the matched files over another 60 s)."

**Location:** `guides/cc-isolated-usage.md:285-291`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers defaults and the listed conditions; does not establish that the 60 s read budget interrupts a single slow read (it is checked between matched files — Claim 8; "reading the matched files" correctly leaves out the named-script hashes, which have no deadline).
**Legibility-target:** for-orchestrator-synthesis

Defaults `FO_MAX_DEPTH:-40`, `FO_MAX_FILES:-5000`, `FO_TIMEOUT:-60` (`devcontainer-config/cc-first-open.sh:23-26`); `command -v "$FO_JQ"` (`:303`); walk/depth-walk errors and timeouts (`:231-238`); read deadline (`:242-245`). E1 "each H2 path ...", "reading the matched files past FO_TIMEOUT ..." and "a jq or depth walk that fails partway ..." pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:23-26`, `devcontainer-config/cc-first-open.sh:219-245`, `devcontainer-config/cc-first-open.sh:300-305`, `$FC1/bats-cc-first-open.txt`

---

## Claim 40: error table row: "`ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge` | A host tool (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh` or `cc-first-open.sh`) changed since the last bless ... `--list` shows which entry points refuse."

**Location:** `guides/cc-isolated-usage.md:1169`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which host-tool changes produce this refusal and what `--list` reports; does not cover the manifest-missing/malformed causes in the same row, which are accurate.
**Legibility-target:** for-author

The refusal is driven only by `verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh` (`devcontainer-config/cc-isolated.sh:752`). A changed cc-push.sh does not refuse — the very next row says "The launch goes on" and the code warns: `echo "WARNING: $push_err — do not run cc-push until you have reviewed it and re-blessed." >&2` (`:865`) — and cc-verify.sh is checked by no launcher call (`:531`, `:532`, `:752`, `:851`, `:864`). "`--list` shows which entry points refuse" is false for cc-first-open.sh: E5 shows `--list` printing "Host tools — match the bless" while the launch refuses on that file (Claim 20). On main this row named only cc-exit-scan.sh and cc-gitdir.sh; the branch widened it to all five. Fix: name cc-exit-scan.sh, cc-gitdir.sh or cc-first-open.sh, and either add cc-first-open.sh to `lerr` at `:531` or drop the `--list` sentence.

**Evidence:** `guides/cc-isolated-usage.md:1169-1171`, `devcontainer-config/cc-isolated.sh:529-544`, `devcontainer-config/cc-isolated.sh:750-759`, `devcontainer-config/cc-isolated.sh:859-866`, `$FC1/list-out.txt`

---

## Claim 41: test names in test/cc-first-open.bats (20 of 21) versus what each asserts

**Location:** `test/cc-first-open.bats:57-350`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name except `:176` (Claim 42) against its body; does not establish branch coverage beyond what each body asserts.
**Legibility-target:** for-orchestrator-synthesis

Read each body against its name (paraphrased — no quote available because the claim spans 20 test bodies; each was read in full). Notable: "a change to the hook's script, its mode or the skills turns settings off again" (`:104`) relies on bats errexit for the intermediate `fo_trust ... >/dev/null` calls succeeding, which does hold; "reading the matched files past FO_TIMEOUT ..." (`:206`) stubs `fo_jq() { sleep 2; }` (`:209`), so it exercises the between-file check only, as its comment says. E1: 21/21 ok.

**Evidence:** `test/cc-first-open.bats:57-350`, `$FC1/bats-cc-first-open.txt`

---

## Claim 42: "a stdio MCP server with an in-checkout script is digested; one that fetches is not acknowledgeable"

**Location:** `test/cc-first-open.bats:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the name against the body; does not establish other MCP shapes.
**Legibility-target:** for-author

The same case shows a server that fetches being acknowledgeable: `remote: {type: "http", url: "https://mcp.example"}` is asserted listed (`grep -q 'MCP server remote (.mcp.json): https://mcp.example'`) with `run ! grep -q 'Cannot be acknowledged'` (`test/cc-first-open.bats:179-184`); only the `uvx` package runner is refused (`:185-187`). "Digested" is asserted only via the `-> tools/srv.js` line (`:182`). Precise name: "... one run by a package runner (uvx) is not acknowledgeable; a remote one is listed as fetched".

**Evidence:** `test/cc-first-open.bats:176-188`, `$FC1/bats-cc-first-open.txt`

---

## Claim 43: new cases and comment in test/cc-isolated-functions.bats ("--list with only first-open acknowledgements ... reports no projects, cleanly"; "a launch on a checkout with an unacknowledged project hook starts claude narrowed"; "the host list is exactly the five tools below")

**Location:** `test/cc-isolated-functions.bats:1020`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names and the comment against their bodies; does not establish that the narrowed-launch case isolates "unacknowledged" (its hook `./x.sh` is relative, so it is also unacknowledgeable under decision 3) or that its order check targets `up` itself (it checks the screen precedes "Boundary self-probe passed").
**Legibility-target:** for-orchestrator-synthesis

`[ "$host" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]` (`test/cc-isolated-functions.bats:1029`) matches "exactly the five". The --list case asserts `"No projects registered"` and no `"No such file"` (`:1465-1467`). The launch case writes `"command":"./x.sh"` (`:1578`) and asserts `grep -q '^devcontainer exec .* claude --setting-sources user$' "$DC_LOG"` (`:1588`). E2: 28/28 ok, including these.

**Evidence:** `test/cc-isolated-functions.bats:1016-1035`, `test/cc-isolated-functions.bats:1460-1468`, `test/cc-isolated-functions.bats:1575-1591`, `$FC1/bats-cc-isolated-fns.txt`

---

## Claim 44a: cdc29a3d: "Each new path has a bats case that fails against 6f46d46a's cc-first-open.sh."

**Location:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/commits.txt:175-176`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cc-first-open.sh paths; the --list fix lives in cc-isolated.sh and was not re-run against main's launcher (static reading shows main's `ls -A` test would let a `.first-open` file through).
**Legibility-target:** for-orchestrator-synthesis

E4: tests 2, 9, 12, 13, 14, 17 fail against 6f46d46a's file and pass at HEAD (E1).

**Evidence:** `$FC1/old-bats.txt`, `$FC1/bats-cc-first-open.txt`

---

## Claim 44b: cdc29a3d: "the reads after the walks have their own FO_TIMEOUT deadline"

**Location:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/commits.txt:166-167`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 8.
**Legibility-target:** for-author

The deadline is polled before each matched file (`[ "$SECONDS" -le "$end" ] || { ...; break; }`, `devcontainer-config/cc-first-open.sh:245`); the named-script re-hash after the loop (`:279`) has none. Commit message; editable only by rewriting branch history.

**Evidence:** `devcontainer-config/cc-first-open.sh:242-245`, `devcontainer-config/cc-first-open.sh:279`

---

## Claim 44c: cdc29a3d: "Header comment, launch line, guide, research doc, test names and the host-tool prose lists corrected."

**Location:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/commits.txt:172-173`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the host-tool prose lists part only; the other corrections named were not found wrong except as noted in Claims 4, 35.
**Legibility-target:** for-author

The host-tool list this commit widened in the guide's error row is wrong for cc-push.sh and cc-verify.sh (Claim 40), and the list_projects comment "the launcher refuses on the two files it executes" (`devcontainer-config/cc-isolated.sh:521`) was left stale with its `lerr` list (Claim 20). Same defect as Claims 20/40; the message itself is history.

**Evidence:** `guides/cc-isolated-usage.md:1169`, `devcontainer-config/cc-isolated.sh:521-531`, `$FC1/list-out.txt`

---

## Claim 44d: cdc29a3d: "Targeted suites: 418 of 418 pass."

**Location:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/commits.txt:176`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** Covers the suites run here (E1-E3, 73 cases, all pass); does not establish the 418 figure, whose suite list the message does not name.
**Legibility-target:** for-orchestrator-synthesis

E1 21/21, E2 28/28 (filtered), E3 24/24 pass. Needed: the suite list behind "418" (research §5 names seven files; running them all was outside this pass's budget).

**Evidence:** `$FC1/bats-cc-first-open.txt`, `$FC1/bats-cc-isolated-fns.txt`, `$FC1/bats-sources-verify.txt`

---

## Claim 45: 6f46d46a: "The guide says the two remaining headless claude -p calls run in an empty temp directory, where no project settings load."

**Location:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/commits.txt:137-139`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the guide at 6f46d46a and the scripts; does not apply to HEAD's guide, which is right (Claim 34).
**Legibility-target:** for-author

It describes the guide at 6f46d46a faithfully (`git show 6f46d46a:guides/cc-isolated-usage.md` line 233-235: "run in an empty temp directory, which holds no project settings to load"), but that statement was imprecise for generate-reports, which runs in a temp copy of its fixture (`cp -R "$fixture_path"/. "$temp_dir"/`, `test/skills/generate-reports.bash:265`); cdc29a3d corrected the guide. History; no action beyond noting it.

**Evidence:** `test/skills/generate-reports.bash:249-286`, `guides/cc-isolated-usage.md:232-235`

---

## Claim 46: b9602221: "Resolved each modify/delete conflict by taking the deletion ... Notes: the launcher's CC_PROJECT_SETTINGS mark is now read by nothing; the next commit removes it."

**Location:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/commits.txt:118-128`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the HEAD state; does not establish the intermediate tree at b9602221.
**Legibility-target:** for-orchestrator-synthesis

Deleted files absent and no mark remaining at HEAD (Claim 30; paraphrased — no quote available because the claim covers absence of files and of grep matches).

**Evidence:** `devcontainer-config/cc-isolated.sh:1018`

---

## Claim 47: pre-merge history naming `claude_headless_flags` / `CC_PROJECT_SETTINGS` (6f7abbc8, 68688864 "Acknowledged launches carry --remote-env CC_PROJECT_SETTINGS=on", 9d40f980, 5e8ebccb) and b081415d "matched in any YAML key spelling"

**Location:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/commits.txt:11-106`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Noted per the brief, not re-litigated; history before b9602221 cannot be edited.
**Legibility-target:** for-author

The helper and mark no longer exist (Claim 30), and "any YAML key spelling" was withdrawn in pass 2 (research `:119`; Claim 13 shows two delimiting cases still unmatched). Readers of `git log` should take §7 of the research doc as the current state.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:109-126`

---

## Claims Requiring Attention

### Incorrect
- **Claim 40** (`guides/cc-isolated-usage.md:1169`): the refusal row names cc-push.sh and cc-verify.sh as causes (cc-push only warns; cc-verify is not checked by the launcher) and says `--list` shows which entry points refuse, which is false for cc-first-open.sh (executed: `--list` says "match the bless" while the launch refuses).
- **Claim 44c** (commits.txt:172-173, cdc29a3d): "host-tool prose lists corrected" — the error row was widened incorrectly and the `--list` comment/`lerr` list left stale (same defect as Claims 20/40; history).

### Stale
- **Claim 16** (`devcontainer-config/cc-first-open.sh:260`): "a linked directory the walk does not enter" is unreachable since `fo_rec ... || continue` (`:259`); such links are named "(not a regular file)".
- **Claim 20** (`devcontainer-config/cc-isolated.sh:521-531`): comment says the launcher refuses on "the two files it executes"; it now refuses on three, and `lerr` still checks two, so `--list` reports a changed cc-first-open.sh as matching the bless.
- **Claim 47** (commits.txt:11-106): pre-merge commit messages naming claude_headless_flags / CC_PROJECT_SETTINGS and "any YAML key spelling" — history, noted only.

### Mostly Accurate
- **Claim 1** (`devcontainer-config/cc-first-open.sh:1-2`): "defines functions only" — also sets defaults, including FO_CLAUDE narrowed.
- **Claim 4** (`devcontainer-config/cc-first-open.sh:15-20`): "instruction files alone do not count / listed, not gated" — a linked instruction file counts (gated; unacknowledgeable if it leaves the checkout), as do links under .claude and FIFOs/devices.
- **Claim 8** (`devcontainer-config/cc-first-open.sh:26`): the read deadline is polled between matched files; one read, and the named-script hashes after the loop (`:279`), are unbounded.
- **Claim 10** (`devcontainer-config/cc-first-open.sh:56-59`): @R resolves to the settings file's own root, equal to $CLAUDE_PROJECT_DIR only for root-level files.
- **Claim 13** (`devcontainer-config/cc-first-open.sh:197-202`): "between the first two --- lines" — awk needs line 1 to be `---`; a leading blank line or CR-only endings are not scanned (whether Claude Code reads those as front matter is unverified). All listed and nine further spellings are caught.
- **Claim 25** (`docs/working/research-2026-12-04-first-open-check-build.md:65-66`): cc-isolated.sh is +16 (net +11), not +14; live-verify-gate.sh changes 3 lines, not 1.
- **Claim 27** (`docs/working/research-2026-12-04-first-open-check-build.md:84`): "as for the other host tools" holds only for cc-exit-scan/cc-gitdir.
- **Claim 35** (`guides/cc-isolated-usage.md:237-241`): "never gated" needs the linked-instruction-file qualifier (Claim 4).
- **Claim 42** (`test/cc-first-open.bats:176`): "one that fetches is not acknowledgeable" — the remote URL server in the same case fetches and is acknowledgeable; only the uvx runner is refused.
- **Claim 44b** (commits.txt:166-167): same as Claim 8.
- **Claim 45** (commits.txt:137-139, 6f46d46a): faithfully describes the then-guide, whose generate-reports wording was imprecise (corrected since).

### Unverifiable
- **Claim 3** (`devcontainer-config/cc-first-open.sh:11-15`): what `--setting-sources user` drops inside Claude Code; needs a logged-in Claude Code probe (research §1 records one).
- **Claim 12b** (`devcontainer-config/cc-first-open.sh:110`): Claude Code runs hooks/helpers/status line from the session's cwd and stdio MCP servers from the project root; needs the Claude Code docs or a host probe (no egress here).
- **Claim 44d** (commits.txt:176): "418 of 418" — suite list not named.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to the output path given at the end of this prompt, first line `Commit: d7a87e99`, structured per the skill.
- Answered: yes — all eleven focus areas checked; 51 claims, 21 executed against bats runs or probes.
- Out of scope: code quality and security judgements (sibling critics); full slow-suite run behind "418 of 418"; re-running the Claude Code flag probe (needs a logged-in session and egress).
- Escalate: Claims 20/40 — `--list` (`devcontainer-config/cc-isolated.sh:531`) does not check cc-first-open.sh, so it reports a tampered first-open tool as matching the bless while every launch refuses; the guide's error row compounds it. This is a code gap, not only prose: worth a fix before merge. Also Claim 13's two delimiting cases (leading blank line, CR-only) for the security critic to weigh against Claude Code's parser.
- Decisions I made: Claude Code-behaviour claims (flag effects, hook cwd) marked Unverifiable rather than trusted from the research probe; the in-place dead message (Claim 16) verdicted Stale since it was reachable at 6f46d46a; probes used an AGENTS.md link in place of a CLAUDE.md link (same code branch) because the harness blocks scripts that write CLAUDE.md fixtures.
