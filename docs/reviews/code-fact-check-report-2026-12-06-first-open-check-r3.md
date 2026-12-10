Commit: d7a87e99

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-04-first-open-check-build (branch feat/first-open-check)
**Scope:** branch diff `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (cc-first-open.sh, cc-isolated.sh, install.sh, hooks/live-verify-gate.sh, guides/cc-isolated-usage.md, docs/working/research-2026-12-04-first-open-check-build.md, test/cc-first-open.bats, test/cc-isolated-functions.bats, test/cc-verify.bats, test/install-host.bats) plus the commit messages in commits.txt; review pass 3, replicate 3
**Checked:** 2026-12-06 (executions ran 2026-12-07 05:28–05:35 UTC)
**Total claims checked:** 43 (40 numbered, with 4 and 8 split into 4a/4b and 8a/8b/8c)
**Summary:** 23 verified, 11 mostly accurate, 4 stale, 2 incorrect, 3 unverifiable

Execution logs are in the scratch directory `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/fc3/` (abbreviated `FC3/` below; the repo holds only this report). All runs used cwd `FC3/probe/` (probes) or the worktree root (bats).

- `FC3/bats-cc-first-open.txt`: `timeout 900 bats test/cc-first-open.bats`, 21/21 ok, exit 0 (`FC3/bats-time.txt`, 05:28:47Z)
- `FC3/bats-cc-isolated-functions-full.txt`: `timeout 1500 bats test/cc-isolated-functions.bats`, 210/210 ok, exit 0 (`FC3/bats-full-time.txt`, 05:29:40Z–05:34:50Z)
- `FC3/bats-old-first-open.txt`: HEAD's `test/cc-first-open.bats` run against 6f46d46a's `cc-first-open.sh` (git archive into `FC3/oldtree`), exit 1
- `FC3/probe/{fm,cmd,linked,list,dirlink,deadline}.sh` with outputs `*-out.txt`; `FC3/ps-probe-record.txt`

Hallucination-pattern log read: no logged pattern matches a claim here. Claim 37's "418 of 418" is a test-count claim of the same shape as the logged "All 85 tests…" and "mode1-equiv 33" entries, but it could not be checked (Unverifiable, not a fabrication).

Legibility-target: every claim below carries one. `owner` = text the owner reads to act (guide, launch screen, CLI text); `reviewer` = text a code reviewer or later agent reads (comments, research doc, test names, commit messages).

---

## Claim 1: "A host tool ...: install.sh's PAYLOAD installs it, the bless hashes it into host-tools.sha256, and cc-isolated.sh checks it before sourcing it."

**Location:** `devcontainer-config/cc-first-open.sh:3-4`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the PAYLOAD entry, the host_tool_files entry, and the hash check that runs before `source`. It does not establish that `--list` reports this tool's state (it does not: Claim 21).
**Legibility-target:** reviewer

`devcontainer-config/install.sh:121` has `PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh egress claude-home)`. `devcontainer-config/cc-isolated.sh:220` has `echo "cc-first-open.sh"` in `host_tool_files`. At `devcontainer-config/cc-isolated.sh:752-756`:

```bash
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then
  source "$CC_ISOLATED_DIR/cc-exit-scan.sh"
  source "$CC_ISOLATED_DIR/cc-first-open.sh"
```

Executed: `bash FC3/probe/list.sh <devcontainer-config>` (cwd `FC3/probe`, exit 0, 05:30:45Z) blessed a copied config, appended a line to `cc-first-open.sh`, and ran a launch. The launch printed `ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge: .../cc-first-open.sh changed since the last bless`. The bats case "bless writes host-tools.sha256 ..." (`test/cc-isolated-functions.bats:1049-1052`) passed in the full run.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:216-221`, `devcontainer-config/cc-isolated.sh:752-757`, `FC3/probe/list-out.txt`, `FC3/bats-cc-isolated-functions-full.txt`

---

## Claim 2: "it reads the checkout with plain file reads, find and jq (no git, no project code)"

**Location:** `devcontainer-config/cc-first-open.sh:9-10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every function in the file: none calls git or runs a checkout file. "Plain file reads" here includes grep, awk, sha256sum, wc and readlink. It does not establish what `jq` itself might do with a hostile file beyond parsing it.

The external commands the file runs are `find`, `jq`, `grep`, `awk`, `sha256sum`, `readlink`, `wc`, `tr`, `head`, `cut`, `sort`, `mktemp` and `timeout`. No `git` appears, and no command runs a path taken from the checkout (paraphrased — no quote available because the claim is about the absence of code across the whole 389-line file, checked by reading it end to end). In the test, `test/cc-first-open.bats:19-22` shims `git npm python3 claude curl gh wget devcontainer` so that a call is recorded, and teardown (`:32-37`) fails the test if any shim ran. All 21 cases passed.

**Evidence:** `devcontainer-config/cc-first-open.sh:1-389`, `test/cc-first-open.bats:19-37`, `FC3/bats-cc-first-open.txt`
**Legibility-target:** reviewer

---

## Claim 3: "Settings are on when the checkout holds no settings file, .mcp.json, skill, subagent, command or workflow (instruction files alone do not count)"

**Location:** `devcontainer-config/cc-first-open.sh:15-17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FO_NCONF=0 condition in `fo_check`. Settings are not on without asking when there is an instruction file that is a symlink, a symlink anywhere under a `.claude/` directory, or a device/FIFO/socket at any matched path. This does not establish what Claude Code does with such a checkout.
**Legibility-target:** reviewer

Settings come on only when `FO_NCONF` is 0 (`devcontainer-config/cc-first-open.sh:306`: `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi`). `fo_linked` adds to that count for any instruction file that is a link (`:214-215`: `[ -L "$FO_WS/$1" ] || return 0` / `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true`). The device guard at `:247-248` also adds to it for any matched path. Executed: `FC3/probe/linked.sh` (exit 0, 05:30:19Z) used a checkout whose only file of interest is `AGENTS.md -> README.md`, a link inside the checkout. It printed `FO_NCONF=1 FO_STATE=off`, showed the screen and printed a `--trust-config` command. With a plain `AGENTS.md` it printed `on (no settings file, ...)`. A `CLAUDE.md -> AGENTS.md` link is a common layout. With that layout alone, settings are off until the owner acknowledges. The `fo_linked` comment (`:211-212`) does state the exception. The header comment and the launch line do not.

**Evidence:** `devcontainer-config/cc-first-open.sh:211-216`, `:247-248`, `:301-312`, `FC3/probe/linked-out.txt`

---

## Claim 4a: "Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)"

**Location:** `devcontainer-config/cc-first-open.sh:19-20`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers settings files, .mcp.json, skill/subagent/command/workflow files and the walk. Each of these sets FO_ERR (printed as "check incomplete: ...") or adds to FO_BAD (printed under "Cannot be acknowledged"). Instruction files and advisory files are outside "those files" and are not covered.
**Legibility-target:** reviewer

`fo_rec` sets `FO_ERR="$1 cannot be read"` when hashing fails (`:190-191`). `fo_jq` sets FO_ERR for an oversize file, invalid JSON or a jq failure (`:121-122`, `:160-163`). The walk sets it on a non-zero status or timeout (`:231-239`). Every unmodelled key or shape becomes a `BAD` record (`:128-155`, `:177`). `fo_launch` prints FO_ERR (`:347-349`), and `fo_screen` prints FO_BAD (`:319`). The bats cases "each H2 path keeps settings off and names the gap" and "a jq or depth walk that fails partway ..." passed.

**Evidence:** `devcontainer-config/cc-first-open.sh:119-195`, `:219-285`, `:338-361`, `test/cc-first-open.bats:190-204`, `:262-275`, `FC3/bats-cc-first-open.txt`

---

## Claim 4b: "instruction files and their @ imports are listed, not gated"

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True for regular-file instruction files and for `@` imports, which are only appended to FO_INSTR. Not true for an instruction file that is a link: it is counted, digested and gated, and one that leaves the checkout cannot be acknowledged (Claim 3).
**Legibility-target:** reviewer

`devcontainer-config/cc-first-open.sh:265-268`: `*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"` and imports become `FO_INSTR+=("  imports ...")`. `fo_linked` gates links (see Claim 3, executed in `FC3/probe/linked-out.txt`). The precise version: "listed, not gated, unless the file is a link".

**Evidence:** `devcontainer-config/cc-first-open.sh:211-216`, `:257`, `:265-268`, `test/cc-first-open.bats:293-305`

---

## Claim 5: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shell functions the file calls but does not define. The external binaries it needs (jq, find, timeout, sha256sum, readlink) are not part of this claim.
**Legibility-target:** reviewer

The only calls to functions not defined in the file are `scan_vis` (`:47`, `:329`) and `projects_dir` (`:298`, `:383`) (paraphrased — no quote available because the claim covers the absence of other undefined calls, checked by reading the whole file). `projects_dir` is defined at `devcontainer-config/cc-isolated.sh:88-90`.

**Evidence:** `devcontainer-config/cc-first-open.sh:44-48`, `:298`, `:329`, `:383`, `devcontainer-config/cc-isolated.sh:88-90`

---

## Claim 6: "FO_TIMEOUT ... # seconds for each walk, and for the reads after it"

**Location:** `devcontainer-config/cc-first-open.sh:26`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True for the two `find` walks, which run under `timeout`. For the reads, the deadline is only checked at the start of each matched file in the main loop. It does not interrupt a read already in progress, and it does not cover the post-loop hashing of command-named scripts (`:279`). This does not establish that any read can block forever: device, FIFO and socket paths are excluded (Claim 13).
**Legibility-target:** reviewer

```bash
# devcontainer-config/cc-first-open.sh:242-245
  end=$((SECONDS + FO_TIMEOUT))
  while IFS= read -r -d '' p; do
    p="${p#./}"
    [ "$SECONDS" -le "$end" ] || { FO_ERR="reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)"; break; }
```
(excerpt ends :245; enclosing fo_scan continues to :285 — read; `:279` is `for p in "${FO_NAMED[@]}"; do fo_rec "$p" || true; done`, with no deadline check)

Executed: `timeout 120 bash ./deadline.sh <devcontainer-config>` (cwd `FC3/probe`, exit 0, 05:33:10Z). The fixture was a `.mcp.json` naming `bash big.sh`, where `big.sh` is a 4 GiB sparse in-checkout file, run with `FO_TIMEOUT=1`. Output: `elapsed=34s FO_TIMEOUT=1 FO_ERR=[] FO_DIGEST=bc11956643bf BAD=0`. The check finished 33 s past the deadline, reported no error and produced an acknowledgeable digest. Precise wording: "seconds for each walk; the matched-file reads after it are checked against the same budget between files".

**Evidence:** `devcontainer-config/cc-first-open.sh:23-27`, `:219-285`, `FC3/probe/deadline.sh`, `FC3/probe/deadline-out.txt`

---

## Claim 7: "FO_CLAUDE=(--setting-sources user) # narrowed until fo_launch widens it"

**Location:** `devcontainer-config/cc-first-open.sh:39`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the value at source time, `fo_launch` re-narrowing at its start (`:339`), and widening only when `FO_STATE=on` (`:341-342`). It does not establish that every launch path calls `fo_launch`: only `action=launch` does (`cc-isolated.sh:927`), and only that path execs claude.
**Legibility-target:** reviewer

The bats case "FO_CLAUDE starts narrowed once the tool is sourced, before any launch" passed at HEAD and failed against 6f46d46a (`FC3/bats-old-first-open.txt`, `not ok 2`). The launcher's exec is `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"` (`devcontainer-config/cc-isolated.sh:1018`).

**Evidence:** `devcontainer-config/cc-first-open.sh:39`, `:338-346`, `devcontainer-config/cc-isolated.sh:926-927`, `:1018`, `FC3/bats-cc-first-open.txt`, `FC3/bats-old-first-open.txt`

---

## Claim 8a: "Claude Code runs these in the session's current directory, which a cd moves: only a script anchored at the project root resolves to the file digested." (the code's rule)

**Location:** `devcontainer-config/cc-first-open.sh:110-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule fo_cmd applies to hooks, helpers and statusLine: the script word (first word, or second when the first has no slash) must start with `@R/` (from `$CLAUDE_PROJECT_DIR`) or `/workspace/`. Whether Claude Code really runs these from the session cwd is Claim 8c.
**Legibility-target:** reviewer

```bash
# devcontainer-config/cc-first-open.sh:112-114
  t="${out[0]}"; [[ "$t" == */* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then FO_BAD+=(...); return 0; fi
  fo_prog "$1" "$2" "$3" "${out[@]}"
```

Executed: `FC3/probe/cmd.sh` (exit 0, 05:29:48Z). `"$CLAUDE_PROJECT_DIR"/x.sh` and `/workspace/x.sh` were accepted (`RUN hook: ... -> x.sh`). Relative forms were refused. The bats case "a hook or status line naming a relative script ..." passed at HEAD and failed against 6f46d46a.

**Evidence:** `devcontainer-config/cc-first-open.sh:95-115`, `FC3/probe/cmd-out.txt`, `FC3/bats-old-first-open.txt`

---

## Claim 8b: refusal text "(a relative path follows the session's current directory; anchor it at \"$CLAUDE_PROJECT_DIR\")"

**Location:** `devcontainer-config/cc-first-open.sh:113`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reason printed for every command whose script word is not anchored. That includes absolute paths outside /workspace, URLs, and interpreter flags such as `-e` or `-c`, none of which is a relative path. The outcome (refused, settings off) is right. Only the stated reason is wrong.
**Legibility-target:** owner

Executed (`FC3/probe/cmd-out.txt`):

```
IN  /usr/local/bin/tool
  BAD hook: /usr/local/bin/tool (a relative path follows the session's current directory; anchor it at "$CLAUDE_PROJECT_DIR")
IN  https://example.com/x.sh
  BAD hook: https://example.com/x.sh (a relative path follows ...)
IN  node -e 1
  BAD hook: node -e 1 (a relative path follows ...)
```

The screen tells the owner to anchor `/usr/local/bin/tool` or a URL at the project dir. That fix would not make either acknowledgeable. Before cdc29a3d, these reached `fo_prog`'s "(not an in-checkout file, nor a reviewed interpreter running one)", which was the accurate reason. The message should be conditional, or `fo_prog`'s reason should be kept for non-relative words. The check still fails closed.

**Evidence:** `devcontainer-config/cc-first-open.sh:110-114`, `:77-87`, `FC3/probe/cmd.sh`, `FC3/probe/cmd-out.txt`

---

## Claim 8c: "Claude Code runs hooks, helpers and the status line from the session's current directory" (cc-first-open.sh:110; research §7 decision 3; guide; commit cdc29a3d)

**Location:** `devcontainer-config/cc-first-open.sh:110`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** This is a claim about Claude Code's runtime. Proving it needs a live Claude Code session with a hook that records its cwd after a Bash `cd`, which was not run here (it costs a model call and a project-hook fixture). The research doc cites Claude Code's hook documentation's recommendation to use `$CLAUDE_PROJECT_DIR`, and that recommendation is consistent with the claim. The anchoring rule fails closed whichever way this turns out.
**Legibility-target:** reviewer

(paraphrased — no quote available because the subject is external Claude Code behaviour, not code in this repository)

**Evidence:** `devcontainer-config/cc-first-open.sh:110-111`, `docs/working/research-2026-12-04-first-open-check-build.md:115`, `guides/cc-isolated-usage.md:271-274`

---

## Claim 9: fo_frontmatter_runs: matches hooks/mcpServers "as a plain, quoted or tagged key (indented, a blank before the colon, in a flow mapping, CRLF or a byte-order mark). A line that could spell a key some other way (a backslash escape; an explicit-key, alias, anchor or directive mark where a key starts) counts as naming them"

**Location:** `devcontainer-config/cc-first-open.sh:197-208`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the listed spellings, all of which are caught, plus extra tagged, anchored and merge-key forms tried here. It does not cover two spellings that may be valid YAML: a quoted or plain key inside a flow mapping whose `:` is on the next line, and a file with CR-only line breaks. Whether Claude Code's front-matter parser accepts either was not established, because no YAML parser is available in the sandbox and Claude Code was not run.
**Legibility-target:** reviewer

Executed: `timeout 30 bash fm.sh <devcontainer-config>` (cwd `FC3/probe`, exit 0, 05:29:16Z). CAUGHT: plain, CRLF, `!!str hooks:`, `!!str "hooks":`, `!<tag:...> hooks:`, `&a hooks:`, `hooks\t:`, a multi-line flow mapping with `hooks:` on its own line, `{"hooks":1}`, `<<: {hooks: x}`, `%YAML`, `"hooks"`, indented `? hooks`, `-  ? hooks`, `!!map { ? hooks : x }`, `!!str` on the line above `hooks:`, and `---   ` with trailing blanks. Missed:

```
missed  ---\r hooks: x \r---\r            (CR-only line breaks: awk sees one line, line 1 is not ---)
missed  ---\n{ a: 1,\n  "hooks"\n  : x }\n---\n   (flow-mapping key, colon on the next line)
missed  ---\n!!str"hooks": x\n---\n        (tag glued to the quote; likely invalid YAML)
missed  ---\nHooks: x / [hooks: x] / NEL-prefixed  (not the top-level key hooks)
```

The awk pattern at `:206` needs the `:` on the same line as the key, `["'"'"']?(hooks|mcpServers)["'"'"']?[ \t]*:`. YAML 1.2's flow-mapping entry productions allow a line break before the `:`, which is the "in a flow mapping" case the comment lists. CR-only input fails at `NR == 1 && $0 !~ /^---[ \t]*$/ { exit 1 }` (`:205`). Precise version: "... in a flow mapping with the colon on the key's line ...; LF or CRLF line ends".

**Evidence:** `devcontainer-config/cc-first-open.sh:197-209`, `FC3/probe/fm.sh`, `FC3/probe/fm-out.txt`, `test/cc-first-open.bats:277-291`

---

## Claim 10: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:246-248`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path the walk printed, including links to devices (`-e`/`-f` follow links). It does not cover dangling links (`-e` false), which fall through to `fo_rec` and are refused there as "not a regular file" or "leaving the checkout".
**Legibility-target:** reviewer

```bash
# devcontainer-config/cc-first-open.sh:247-248
    if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then
      FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue; fi
```

The bats case "a link to a device is never read ..." (a `/dev/zero` link as `.mcp.json` and as `AGENTS.md`, under `timeout 20`) passed at HEAD and failed against 6f46d46a (`not ok 13`).

**Evidence:** `devcontainer-config/cc-first-open.sh:243-249`, `test/cc-first-open.bats:214-225`, `FC3/bats-cc-first-open.txt`, `FC3/bats-old-first-open.txt`

---

## Claim 11: "a rejected settings file or skill is not read further" (commit cdc29a3d, research §6 A3), and the linked-directory message at :260

**Location:** `devcontainer-config/cc-first-open.sh:251`
**Type:** Behavioral / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** The "not read further" half is true: `fo_rec "$p" || continue` at `:251` and `:259`. The verdict is carried by the `:260` branch. Because `fo_rec` now refuses every non-regular target first, that branch and its message "(a linked directory the walk does not enter)" can no longer be reached. This does not change the outcome: the path is still BAD and settings stay off.
**Legibility-target:** reviewer

```bash
# devcontainer-config/cc-first-open.sh:259-260
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue
        if [ -L "$FO_WS/$p" ] && [ -d "$FO_WS/$p" ]; then FO_BAD+=("$p (a linked directory the walk does not enter)")
```

`fo_rec` returns 1 with `FO_BAD+=("$1 (not a regular file)")` for any directory target (`:189`), so `:260`'s condition is never reached true. Executed: `FC3/probe/dirlink.sh` (exit 0, 05:32:51Z), with `.claude/skills/s -> ../../real`, a directory inside the checkout, printed only `BAD .claude/skills/s (not a regular file)`. At 6f46d46a, `fo_rec` had no `|| continue`, so the linked-directory line was printed as well.

**Evidence:** `devcontainer-config/cc-first-open.sh:185-195`, `:258-264`, `FC3/probe/dirlink-out.txt`

---

## Claim 12: "fo_launch WS PID: called by the launch action before the container starts. Sets FO_CLAUDE ...; it starts narrowed, and only a completed check widens it."

**Location:** `devcontainer-config/cc-first-open.sh:334-336`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the one call site and its order relative to `devcontainer up`. "Completed check" means FO_STATE=on, which requires an empty FO_ERR and either FO_NCONF=0 or an empty FO_BAD plus a matching record. This does not establish the record file's integrity against a host-side writer, which the research doc names out of scope.
**Legibility-target:** reviewer

`devcontainer-config/cc-isolated.sh:926-927`: `# The first-open check (cc-first-open.sh): before \`devcontainer up\` and the baseline.` / `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"`. `devcontainer up` comes later, at `:978`. The bats case "a launch on a checkout with an unacknowledged project hook starts claude narrowed" passed. Its `DC_LOG` shows `devcontainer exec .* claude --setting-sources user$`.

**Evidence:** `devcontainer-config/cc-first-open.sh:300-312`, `:338-361`, `devcontainer-config/cc-isolated.sh:924-980`, `test/cc-isolated-functions.bats:1575-1591`, `FC3/bats-cc-isolated-functions-full.txt`

---

## Claim 13: "fo_trust WS PID DIGEST: record an acknowledgement, only of the digest the checkout has now and only when everything in it is modelled."

**Location:** `devcontainer-config/cc-first-open.sh:363-364`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of checks: format, then re-scan, then FO_ERR, then nothing configured, then FO_BAD, then digest equality, then the write. It does not establish atomicity against a concurrent second `--trust-config` (each uses its own mktemp file and `mv -f`, so the last writer wins).
**Legibility-target:** reviewer

`:367-380` refuse, in order, a bad format (return 2), FO_ERR, FO_BAD, and a digest mismatch, each with `Nothing recorded`. The bats cases "a stale or malformed digest is refused ..." and "an unmodelled settings key ... cannot be acknowledged" (which runs `fo_trust` and expects status 1) passed.

**Evidence:** `devcontainer-config/cc-first-open.sh:365-389`, `test/cc-first-open.bats:91-102`, `:123-142`, `FC3/bats-cc-first-open.txt`

---

## Claim 14: "Each step checked: the launcher calls this left of `||`, where errexit is off."

**Location:** `devcontainer-config/cc-first-open.sh:382-385`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the call site (`cc-isolated.sh:887`) and the `&&`-chained write (mkdir, mktemp, printf, mv), which removes the temp file and returns 1 on any failure. It does not cover the two `echo` lines after success (`:387-388`). Their failure, for example stdout closed, would not change the recorded state.
**Legibility-target:** reviewer

`devcontainer-config/cc-isolated.sh:887`: `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` (`set -euo pipefail` at `:82`). The bats case "--trust-config says so and records nothing when the record cannot be written" calls it the same way (`fo_trust ... || trc=$?`) with a mode-555 projects dir. It passed at HEAD and failed against 6f46d46a (`not ok 14`).

**Evidence:** `devcontainer-config/cc-first-open.sh:381-386`, `devcontainer-config/cc-isolated.sh:82`, `:887`, `test/cc-first-open.bats:227-240`, `FC3/bats-old-first-open.txt`

---

## Claim 15: usage "cc-isolated --trust-config DIGEST [WS] — load WS's own Claude Code settings from the next launch, after reading the first-open check a launch prints"

**Location:** `devcontainer-config/cc-isolated.sh:22-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers argument parsing (`--trust-config` takes the next argument, and WS is the usual positional default) and the dispatch to `fo_trust`. It does not establish the record's effect, which is Claim 13 plus `fo_check:310`.
**Legibility-target:** owner

`devcontainer-config/cc-isolated.sh:803-804`: `--trust-config) [ $# -ge 2 ] || arg_usage_error "--trust-config needs the digest a launch printed."` / `action="trust"; fo_digest="$2"; shift 2 ;;`. Dispatch is at `:887`, after `resolve_workspace`.

**Evidence:** `devcontainer-config/cc-isolated.sh:22-24`, `:795-806`, `:880-887`

---

## Claim 16: refusal text "ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge:"

**Location:** `devcontainer-config/cc-isolated.sh:841`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the actions that reach this check: everything except bless and list, which includes trust. It does not establish what `--list` reports for the same state (Claim 21).
**Legibility-target:** owner

The refusal block runs when `[ -n "$HOST_TOOLS_ERR" ] && [ "$action" != "bless" ] && [ "$action" != "list" ]` (`:840`), before the trust dispatch at `:887`. Executed in `FC3/probe/list-out.txt` (the launch printed this line).

**Evidence:** `devcontainer-config/cc-isolated.sh:840-857`, `:887`, `FC3/probe/list-out.txt`

---

## Claim 17: list_projects `compgen -G "$pd/*.profile"`: `.first-open` records do not break `--list` (cdc29a3d; research §6 A5; new bats case)

**Location:** `devcontainer-config/cc-isolated.sh:550`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a projects dir that holds only `.first-open` records, which now prints "No projects registered". It does not cover a dir holding both kinds (the `for f in "$pd"/*.profile` loop is unchanged and correct there).
**Legibility-target:** reviewer

`devcontainer-config/cc-isolated.sh:550`: `if [ ! -d "$pd" ] || ! compgen -G "$pd/*.profile" > /dev/null; then`. The new case "--list with only first-open acknowledgements in projects/ reports no projects, cleanly" (`test/cc-isolated-functions.bats:1460-1468`) asserts status 0, "No projects registered" and no "No such file", and it passed.

**Evidence:** `devcontainer-config/cc-isolated.sh:549-560`, `test/cc-isolated-functions.bats:1460-1468`, `FC3/bats-cc-isolated-functions-full.txt`

---

## Claim 18: "# The first-open check (cc-first-open.sh): before `devcontainer up` and the baseline."

**Location:** `devcontainer-config/cc-isolated.sh:926`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order inside main(): `fo_launch` at `:927`, the git baseline at `:933-958`, then `devcontainer up` at `:978`. It does not establish that output from the check is visible before the build output on a real host, since that is terminal-dependent.
**Legibility-target:** reviewer

`:927` `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` comes before `if ! git_before="$(git_exec_snapshot ...` (`:948`) and `devcontainer up "${dc[@]}"` (`:978`).

**Evidence:** `devcontainer-config/cc-isolated.sh:924-980`

---

## Claim 19: size caps: cc-isolated.sh added lines ≤ 25, install.sh ≤ 5, cc-first-open.sh under 400 lines

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers numstat against `refs/heads/main` at HEAD: cc-isolated.sh +16/−5, install.sh +1/−1, cc-first-open.sh 389 lines. This does not establish whether the brief counts rewritten lines differently.
**Legibility-target:** reviewer

Executed (worktree root, 05:3xZ, exit 0): `git diff --numstat refs/heads/main...HEAD -- devcontainer-config/` printed `389 0 cc-first-open.sh`, `16 5 cc-isolated.sh`, `1 1 install.sh`. `wc -l` gave `389`. The output is captured only in this report: (paraphrased — no quote available because the command's output was read inline and is reproduced here in full).

**Evidence:** `devcontainer-config/cc-isolated.sh`, `devcontainer-config/install.sh:121`, `devcontainer-config/cc-first-open.sh:1-389`

---

## Claim 20: research §3 "`devcontainer-config/cc-isolated.sh` (+14 lines)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:65`
**Type:** Configuration / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count. It was +14/−3 at 68688864, b081415d and 6f46d46a, and it is +16/−5 since cdc29a3d (list_projects glob, refusal text). It is still under the cap of 25.
**Legibility-target:** reviewer

Executed: `git diff --numstat $(git merge-base refs/heads/main $c) $c -- devcontainer-config/cc-isolated.sh` printed `14 3` for 68688864, b081415d and 6f46d46a, and `16 5` for cdc29a3d. HEAD vs main prints `16 5` (paraphrased — no quote available because the output was read inline; the command is reproduced above).

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:65`, `devcontainer-config/cc-isolated.sh:547-551`, `:841`

---

## Claim 21: `--list` "Host tools — match the bless (cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh cc-first-open.sh)", and the guide's "`--list` shows which entry points refuse"

**Location:** `devcontainer-config/cc-isolated.sh:531-536`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a changed `cc-first-open.sh`. `--list` checks only cc-exit-scan.sh, cc-gitdir.sh and cc-push.sh, yet prints the whole `host_tool_files` list, now including cc-first-open.sh, as matching. Launches refuse in that state. The `--list` lines are unchanged in this diff, but the diff adds cc-first-open.sh to both the printed list and the launch's refusal set, so the mismatch is new.
**Legibility-target:** owner

```bash
# devcontainer-config/cc-isolated.sh:531-536
  lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh)" || true
  perr="$(verify_host_tools "$cfg_real" cc-push.sh cc-gitdir.sh)" || true
  if [ ! -e "$(host_tools_path)" ]; then
    echo "No blessed host tools (review them, then run: $(bless_cmd))."
  elif [ -z "$lerr" ] && [ -z "$perr" ]; then
    echo "Host tools — match the bless ($(host_tool_files | tr '\n' ' ' | sed 's/ $//'))"
```
(excerpt ends :536; enclosing list_projects continues to :562 — read)

Executed: `timeout 120 bash ./list.sh <devcontainer-config>` (cwd `FC3/probe`, exit 0, 05:30:45Z). After appending to `cc-first-open.sh`, `--list` printed `Host tools — match the bless (cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh cc-first-open.sh)`. A launch in the same state printed `refusing to launch, probe, register or acknowledge: .../cc-first-open.sh changed since the last bless`. The guide's troubleshooting row (`guides/cc-isolated-usage.md:1169`) ends "`--list` shows which entry points refuse", which is false for this tool. Fix: add cc-first-open.sh to `lerr`'s list.

**Evidence:** `devcontainer-config/cc-isolated.sh:525-562`, `:752`, `guides/cc-isolated-usage.md:1169`, `FC3/probe/list.sh`, `FC3/probe/list-out.txt`

---

## Claim 22: research §2 "Record: `~/.config/claude-devcontainer/projects/<project-id>.first-open`, not in the blessed manifest"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:56`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the default path (`CLAUDE_DEVC_CONFIG_DIR` unset) and the fact that the config dir is not bind-mounted. It does not establish the "a forger needs host write access" reasoning beyond this.
**Legibility-target:** reviewer

`devcontainer-config/cc-isolated.sh:85`: `echo "${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}"`, `:89`: `echo "$(config_dir)/projects"`, and `cc-first-open.sh:298`: `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }`. `devcontainer-config/devcontainer.json:5-6` says the config dir "sits outside every bind mount". The only workspace mount is `source=${localWorkspaceFolder},target=/workspace` (`:134`).

**Evidence:** `devcontainer-config/cc-isolated.sh:84-90`, `devcontainer-config/cc-first-open.sh:298`, `devcontainer-config/devcontainer.json:5-6`, `:134`

---

## Claim 23: research §2 "What the digest covers: `.claude/settings*.json`, `.mcp.json`, everything under `.claude/{skills,agents,commands,workflows}/` at any depth, and every in-checkout script a command names; not `.claude/worktrees/` itself" (and the guide's same list at :265-267)

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:57`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `fo_rec` records. Two things are digested but not listed: instruction files that are links (`fo_linked`), and any symlink under any `.claude/` directory, including inside `.claude/worktrees/` (walk clause `\( -name .claude -o -path '*/.claude/*' \) -type l`). It does not establish how often such links occur.
**Legibility-target:** reviewer

`devcontainer-config/cc-first-open.sh:227`: `-o -path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md' -o \( \( -name .claude -o -path '*/.claude/*' \) -type l \)`. Every such path reaches the `*/.claude/*` arm, which does `fo_rec "$p"` (`:258-259`). `fo_linked` digests linked instruction files (`:214-215`). The listed items are correct.

**Evidence:** `devcontainer-config/cc-first-open.sh:224-230`, `:251`, `:257-265`, `:279`, `guides/cc-isolated-usage.md:265-267`

---

## Claim 24: research §4 item 9 "Tool replaced on the host. The installed copy is hash-checked by `verify_host_tools` before it is sourced; a mismatch refuses every launch, as for the other host tools." (and items 1, 6)

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:84`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers launch, probe, register and trust (all refused). It does not cover `--list`, which misreports the state (Claim 21). Item 1 (a hand-started claude does not carry the flag) and item 6 (degraded check is tested) match the code and tests.
**Legibility-target:** reviewer

Executed in `FC3/probe/list-out.txt`: the launch refused after `cc-first-open.sh` changed. Item 6's degraded paths are the passing bats case "each H2 path keeps settings off and names the gap".

**Evidence:** `devcontainer-config/cc-isolated.sh:752-757`, `:840-857`, `FC3/probe/list-out.txt`, `test/cc-first-open.bats:190-204`

---

## Claim 25: research §5 owner's host check: "inside the session `ps -o args= -C claude` shows `--setting-sources user`; ... relaunch: ... `ps -o args= -C claude` shows no `--setting-sources`"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:89`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** A probe established that a `claude -p` started with `--setting-sources user` keeps its argv visible to `ps -o args= -C claude` (comm is `claude`). It did not establish this for an interactive session, which is what the launcher starts. The interactive session process in this container shows `args=claude` with unknown launch flags, so it can neither confirm nor refute that an interactive claude rewrites its process title. Settling it needs the host check itself, or a TTY-attached probe.
**Legibility-target:** owner

Executed (cwd `FC3/pdir`, 05:28:41Z): `( sleep 6 | timeout 10 claude --setting-sources user --settings '{"disableAllHooks":true}' --strict-mcp-config -p )`, inspected after 3 s, gave `pid 627953: cmdline=[claude --setting-sources user ...] ps-args=[same] comm=claude`. claude exited 1 ("Input must be provided"), as intended. The interactive process pid 1737 has `/proc/1737/cmdline` = `claude` (paraphrased — no quote available because these are process observations, recorded in the evidence file).

**Evidence:** `FC3/ps-probe-record.txt`, `FC3/probe-claude.out`

---

## Claim 26: research §6 pass-1 bullet "Claim 2d: front-matter `hooks`/`mcpServers` are matched in any YAML key spelling" (and commit b081415d's "matched in any YAML key spelling")

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:101`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** This is a historical record of pass 1. The pass-2 bullet A1 at `:119` corrects it ("'any YAML spelling' is gone ..."), but `:101` still states it without a pointer. b081415d's message is history and is not re-litigated. Claim 9 shows spellings that are still missed.
**Legibility-target:** reviewer

`docs/working/research-2026-12-04-first-open-check-build.md:101`: "front-matter `hooks`/`mcpServers` are matched in any YAML key spelling (quoted, indented, ...)". Against the 6f46d46a matcher, the escaped and explicit-key spellings failed (`FC3/bats-old-first-open.txt`, `not ok 17`).

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:101`, `:119`, `FC3/bats-old-first-open.txt`

---

## Claim 27: research §6 A3 "reading the matched files has its own `FO_TIMEOUT` deadline" (and cdc29a3d's "the reads after the walks have their own FO_TIMEOUT deadline")

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:121`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same finding as Claim 6. The deadline is checked between matched files. It is not enforced on one long read, nor on the post-loop hashing of named scripts. The A3 device-guard and `|| continue` parts are Verified (Claims 10, 11).
**Legibility-target:** reviewer

See Claim 6: `FC3/probe/deadline-out.txt`, `elapsed=34s FO_TIMEOUT=1 FO_ERR=[]`.

**Evidence:** `devcontainer-config/cc-first-open.sh:242-245`, `:279`, `FC3/probe/deadline-out.txt`

---

## Claim 28: research §7 decision 2: "The two live headless calls on main keep a checkout's project settings out already: `scripts/lite-review.py` runs `claude -p` in an empty temp directory, and `test/skills/generate-reports.bash` in a temp copy of its fixture with `--restricted --safe-mode`" (and guide :232-236)

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:113`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cwd and flags of both calls, and that `CC_PROJECT_SETTINGS`/`claude_headless_flags` no longer appear in the scoped code. "Temp copy of its fixture" holds for repo and tree modes. Inline mode uses an empty temp dir and puts the fixture in the prompt. It does not establish that no other live `claude -p` exists outside `scripts/` and `test/skills/` (a grep found only test fixtures and archived scripts).
**Legibility-target:** owner

`scripts/lite-review.py:167`: `with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:` … `cwd=empty_cwd`. `test/skills/generate-reports.bash:227-228`: `local -a claude_args=(-p --system-prompt-file "$SKILL_FILE"` / `--strict-mcp-config --restricted --safe-mode)`. `:249`: `temp_dir=$(mktemp -d)`. `:285`: `(cd "$temp_dir" && printf '%s' "$stdin_text" \`. A grep for `CC_PROJECT_SETTINGS|claude_headless_flags` in `devcontainer-config/*.sh`, the guide and both bats files found nothing.

**Evidence:** `scripts/lite-review.py:165-180`, `test/skills/generate-reports.bash:222-290`, `guides/cc-isolated-usage.md:232-236`

---

## Claim 29: research §7 decision 3: "Relative paths stay acknowledgeable for `.mcp.json` stdio servers, which start once from the project root."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:115`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the code: `.mcp.json` command/args go straight to `fo_prog`, bypassing fo_cmd's anchoring, and resolve against the `.mcp.json`'s directory. Not established: that Claude Code starts stdio servers only once, from the project root (Claim 8c's kind of external fact). Also not established: what happens for a nested `sub/.mcp.json`, whose root the check takes as `sub/`.
**Legibility-target:** reviewer

`devcontainer-config/cc-first-open.sh:175`: `fo_prog "$root" "$l ($f)" "$(printf '%q ' "${a[@]}")" "${a[@]}" ;;`, with no `fo_cmd`. The bats case "a stdio MCP server with an in-checkout script is digested ..." accepts `node tools/srv.js` (relative) and passed.

**Evidence:** `devcontainer-config/cc-first-open.sh:153-155`, `:164-179`, `test/cc-first-open.bats:176-188`, `FC3/bats-cc-first-open.txt`

---

## Claim 30: research §7 pass-2 list: "each new path with a bats case checked to fail against 6f46d46a's `cc-first-open.sh`" (and cdc29a3d's "Each new path has a bats case that fails against 6f46d46a's cc-first-open.sh")

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cc-first-open.sh paths: FO_CLAUDE at source, relative scripts, read deadline, device link, trust write failure and front-matter marks. Each has a case that fails on the old file. Not covered: the `fo_rec || continue` change, which has no case that fails on the old file (the symlink cases pass on both). A5 is a cc-isolated.sh change with its own case in cc-isolated-functions.bats.
**Legibility-target:** reviewer

Executed: HEAD's `test/cc-first-open.bats` was run against `git show 6f46d46a:devcontainer-config/cc-first-open.sh` in `FC3/oldtree` (exit 1). Results: `not ok` 1, 2, 9, 12, 13, 14, 17. Case 1 fails on the changed launch-line text.

**Evidence:** `FC3/bats-old-first-open.txt`, `test/cc-first-open.bats:57-66`, `:160-174`, `:206-240`, `:277-291`

---

## Claim 31: guide launch step 3: "Before the note below, the **first-open check** reads the checkout's Claude Code configuration and decides whether the session loads it ... If no live probe has recorded the hash yet, say so"

**Location:** `guides/cc-isolated-usage.md:78-83`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order: check_manifest/blessed_hash, then fo_launch, then the unverified NOTE, then up. It does not establish the order of other output, such as the unregistered-profile NOTE, which comes earlier.
**Legibility-target:** owner

`devcontainer-config/cc-isolated.sh:916-927` (`check_manifest`, `CC_CONFIG_HASH="$(blessed_hash)"`, `fo_launch`) comes before `:960`, `if ! is_verified_live; then echo "NOTE: blessed config $CC_CONFIG_HASH has NOT been verified ..."`.

**Evidence:** `devcontainer-config/cc-isolated.sh:916-967`

---

## Claim 32: guide "When settings are on without asking. A checkout with no `.claude/` settings, skills, subagents, commands or workflows and no `.mcp.json` at any depth ... (instruction files and their `@` imports are listed on a screen, never gated)."

**Location:** `guides/cc-isolated-usage.md:237-241`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True for regular instruction files. An instruction file that is a symlink (for example `CLAUDE.md -> AGENTS.md`), a symlink under `.claude/`, or a device at a matched path turns settings off until acknowledged. "Never gated" is false for those. The guide's "What cannot be acknowledged" covers only links that leave the checkout.
**Legibility-target:** owner

Same execution as Claim 3: `FC3/probe/linked-out.txt` (`AGENTS.md -> README.md` alone gives `FO_STATE=off` and a `--trust-config` line).

**Evidence:** `guides/cc-isolated-usage.md:237-241`, `devcontainer-config/cc-first-open.sh:211-216`, `FC3/probe/linked-out.txt`

---

## Claim 33: guide "What cannot be acknowledged": "... a hook, helper or status-line script not anchored at `"$CLAUDE_PROJECT_DIR"/` (or `/workspace/`) ...; a front-matter `hooks:`/`mcpServers:` key ... (plain, quoted or tagged), or any front-matter line holding a backslash or an explicit-key, alias, anchor or directive mark (`?`, `*`, `&`, `%`) where a key starts; a device, FIFO or socket where a file is expected; an `@` in a command, or a `$` in an MCP server's command or arguments; a command that starts with an assignment; a project `env` entry off its short reviewed list; a link leaving the checkout, an instruction file or rule included."

**Location:** `guides/cc-isolated-usage.md:269-283`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed category against the code and the passing bats cases. It does not establish that the list is exhaustive (other refusals exist, such as an empty command or a non-list hook event). The front-matter matcher's misses are in Claim 9, and the refusal reason text is in Claim 8b.
**Legibility-target:** owner

Each category maps to code: anchoring `:113`, front matter `:206-207`/`:262`, device `:247-248`, `@` `:97`, MCP `$`/`@` `:174`, assignment `:101`, env allowlist `:141`/`:152`, links `fo_rec:188`. A passing bats case covers each (`FC3/bats-cc-first-open.txt` cases 7–19) (paraphrased — no quote available because the mapping spans twelve code sites, all quoted in earlier claims).

**Evidence:** `devcontainer-config/cc-first-open.sh:95-115`, `:119-181`, `:185-209`, `:243-249`, `FC3/bats-cc-first-open.txt`

---

## Claim 34: guide "What turns settings off again ... anything the check cannot read or model (no `jq` on the host, an unparseable file, an unreadable path, more than 5,000 matching files, deeper than 40 levels, either walk over 60 s or failing, or reading the matched files over another 60 s)."

**Location:** `guides/cc-isolated-usage.md:285-291`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The defaults (5000, 40, 60) match `:23-26`, and every listed failure sets FO_ERR. "Reading the matched files over another 60 s" is checked only between files. A long single read, or hashing a large command-named script after the loop, can overrun without turning settings off (Claim 6). "An unreadable path" holds for configuration files and directories, not for an unreadable instruction or advisory file, which is skipped silently.
**Legibility-target:** owner

`devcontainer-config/cc-first-open.sh:23-26` set `FO_MAX_DEPTH 40`, `FO_MAX_FILES 5000`, `FO_TIMEOUT 60`. Grep on instruction files is `2>/dev/null || true` (`:268`). The deadline overrun is from `FC3/probe/deadline-out.txt` (34 s with FO_TIMEOUT=1, FO_ERR empty).

**Evidence:** `devcontainer-config/cc-first-open.sh:23-26`, `:231-245`, `:265-268`, `:279`, `FC3/probe/deadline-out.txt`

---

## Claim 35: test name "commands that fetch, use shell syntax or leave the checkout cannot be acknowledged"

**Location:** `test/cc-first-open.bats:144`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The test passes and every listed command is refused. Since cdc29a3d, though, the "leave the checkout" cases (`node ../outside.js`, `/usr/local/bin/tool`) and the fetch cases (`npx`, `uvx`, `python3 -m`, the URL) are refused by the anchoring rule before `fo_target`'s in-checkout test runs. The test asserts only "Cannot be acknowledged". No hook case in this test exercises the leave-the-checkout reason.
**Legibility-target:** reviewer

`FC3/probe/cmd-out.txt`: `node ../outside.js` gives `(a relative path follows the session's current directory ...)`. `"$CLAUDE_PROJECT_DIR"/../outside.sh`, the anchored form, gives `(not an in-checkout file, nor a reviewed interpreter running one)`. That is the case that tests leaving the checkout, and it is not in the test.

**Evidence:** `test/cc-first-open.bats:144-158`, `devcontainer-config/cc-first-open.sh:110-114`, `FC3/probe/cmd-out.txt`

---

## Claim 36: test name "a stdio MCP server with an in-checkout script is digested; one that fetches is not acknowledgeable"

**Location:** `test/cc-first-open.bats:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The test's remote `url` server, which does fetch, is shown as acknowledgeable (`run ! grep -q 'Cannot be acknowledged'`). Only a stdio `uvx pkg` server is refused. The name reads as if fetching servers cannot be acknowledged, which the test refutes for remote servers. The guide says remote MCP servers are acknowledgeable.
**Legibility-target:** reviewer

`test/cc-first-open.bats:179-184`: `remote: {type: "http", url: "https://mcp.example"}` … `run ! grep -q 'Cannot be acknowledged' "$OUT"`. Then `:185-187`: `{command: "uvx", args: ["pkg"]}` … `grep -q 'Cannot be acknowledged'`. Precise name: "...; a stdio server run by a package fetcher is not acknowledgeable".

**Evidence:** `test/cc-first-open.bats:176-188`, `FC3/bats-cc-first-open.txt`

---

## Claim 37: the remaining test names in test/cc-first-open.bats (cases 1–13 and 15–21 except 8 and 10), and commit cdc29a3d's "Targeted suites: 418 of 418 pass"

**Location:** `test/cc-first-open.bats:57`
**Type:** Behavioral / Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Most severe part wins. Each remaining test name matches what its body asserts, and all 21 pass (verified). The verdict comes from the "418 of 418" count: the commit does not name which suites it counted, so the number cannot be reproduced. cc-first-open.bats (21) plus cc-isolated-functions.bats (210) gives 231, and the other suites were not re-run.
**Legibility-target:** reviewer

The names were read against the bodies (paraphrased — no quote available because this covers 19 test names and bodies in `test/cc-first-open.bats:57-350`, each read in full). The 21/21 pass is in `FC3/bats-cc-first-open.txt`. cdc29a3d's message is history and is noted only.

**Evidence:** `test/cc-first-open.bats:57-350`, `FC3/bats-cc-first-open.txt`, `FC3/bats-cc-isolated-functions-full.txt`

---

## Claim 38: test comment "The check runs before the container starts: its screen precedes `up` in the output."

**Location:** `test/cc-isolated-functions.bats:1589-1590`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The assertion checks that "Boundary self-probe passed" does not appear before "Project settings: OFF". The stub's `up` writes nothing to the output (it logs to `$DC_LOG`), so the assertion proves the screen comes before the post-`up` probe, not before `up` itself. The ordering claim is still true from the code (Claim 18).
**Legibility-target:** reviewer

`test/cc-isolated-functions.bats:1590`: `[[ "${output%%Project settings: OFF*}" != *"Boundary self-probe passed"* ]]`. The stub at `:1333-1335`: `echo "devcontainer $*" >> "$DC_LOG"` / `if [ "$1" = up ]; then env > "$DC_LOG.up-env"; fi`.

**Evidence:** `test/cc-isolated-functions.bats:1329-1340`, `:1575-1591`

---

## Claim 39: new cases in test/cc-isolated-functions.bats: "--list with only first-open acknowledgements ..." and the no-config launch assertion "claude starts with no --setting-sources"

**Location:** `test/cc-isolated-functions.bats:1460`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the names against their assertions (`No projects registered`, no "No such file"; `devcontainer exec .* claude$` and no `--setting-sources` in DC_LOG). The updated host-tool list assertions (`:1029`, `:1052`, `:1247`) are covered too. It does not cover `--list`'s per-tool state (Claim 21).
**Legibility-target:** reviewer

`:1569-1572`: `grep -q '^devcontainer exec .* claude$' "$DC_LOG"` / `run ! grep -q -- '--setting-sources' "$DC_LOG"`. All 210 cases passed.

**Evidence:** `test/cc-isolated-functions.bats:1460-1468`, `:1566-1573`, `FC3/bats-cc-isolated-functions-full.txt`

---

## Claim 40: commit messages before b9602221 that name claude_headless_flags / CC_PROJECT_SETTINGS (6f7abbc8, 68688864, 9d40f980, 5e8ebccb)

**Location:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/commits.txt:11-75`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Noted, not re-litigated, as instructed. The merge (b9602221) and 6f46d46a removed the helper and the mark, and both of those commit messages say so. Commits 6f46d46a and cdc29a3d describe the current tree accurately, apart from the cdc29a3d items flagged in Claims 11, 27 and 37.
**Legibility-target:** reviewer

`commits.txt:28-29` (68688864): "Acknowledged launches carry --remote-env CC_PROJECT_SETTINGS=on for claude_headless_flags()". At HEAD, `devcontainer-config/cc-isolated.sh:1018` is `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}"`, with no `--remote-env`.

**Evidence:** `devcontainer-config/cc-isolated.sh:1018`, commits.txt lines 11-75, 118-147

---

## Claims Requiring Attention

### Incorrect
- **Claim 8b** (`devcontainer-config/cc-first-open.sh:113`): every unanchored script word gets the reason "a relative path follows the session's current directory; anchor it at $CLAUDE_PROJECT_DIR", including absolute non-/workspace paths, URLs and `node -e`. Keep fo_prog's "not an in-checkout file ..." reason for words that are not relative paths.
- **Claim 21** (`devcontainer-config/cc-isolated.sh:531-536`, `guides/cc-isolated-usage.md:1169`): `--list` checks only cc-exit-scan/cc-gitdir (launch) and cc-push/cc-gitdir, yet prints cc-first-open.sh as "match the bless" while launches refuse on it. Add cc-first-open.sh to `lerr`'s verify list.

### Stale
- **Claim 11** (`devcontainer-config/cc-first-open.sh:260`): since `fo_rec || continue`, the "(a linked directory the walk does not enter)" branch can no longer be reached. Such links are named "(not a regular file)" instead.
- **Claim 20** (`docs/working/research-2026-12-04-first-open-check-build.md:65`): "+14 lines" is now +16/−5 (still ≤ 25).
- **Claim 26** (`docs/working/research-2026-12-04-first-open-check-build.md:101`): the pass-1 bullet still says "any YAML key spelling", corrected only by A1 at :119.
- **Claim 40** (commits.txt): pre-merge commit messages naming claude_headless_flags / CC_PROJECT_SETTINGS. History, noted only.

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-first-open.sh:15-17`): "instruction files alone do not count", except a linked one (for example CLAUDE.md -> AGENTS.md), which keeps settings off until acknowledged.
- **Claim 4b** (`devcontainer-config/cc-first-open.sh:20`): "listed, not gated", unless the instruction file is a link.
- **Claim 6** (`devcontainer-config/cc-first-open.sh:26`): the read deadline is checked between matched files. The post-loop hashing of named scripts (`:279`) and single long reads overran it (34 s at FO_TIMEOUT=1).
- **Claim 9** (`devcontainer-config/cc-first-open.sh:197-202`): a flow-mapping key with its `:` on the next line, and CR-only line breaks, are not matched. Whether Claude Code's parser accepts them is unverified.
- **Claim 23** (`docs/working/research-2026-12-04-first-open-check-build.md:57`, guide :265-267): the digest also covers linked instruction files and every symlink under any `.claude/`, including `.claude/worktrees/`.
- **Claim 27** (`docs/working/research-2026-12-04-first-open-check-build.md:121`): same deadline imprecision as Claim 6.
- **Claim 32** (`guides/cc-isolated-usage.md:237-241`): "never gated" is false for linked instruction files.
- **Claim 34** (`guides/cc-isolated-usage.md:285-291`): "reading the matched files over another 60 s" is checked between files only, and an unreadable instruction file does not turn settings off.
- **Claim 35** (`test/cc-first-open.bats:144`): the "leave the checkout" hook cases are now refused by the anchoring rule. No case exercises fo_target's out-of-checkout refusal for hooks.
- **Claim 36** (`test/cc-first-open.bats:176`): the remote (fetching) server in the test is acknowledgeable. The name should say a package-fetcher stdio server is refused.
- **Claim 38** (`test/cc-isolated-functions.bats:1589`): the assertion is against the post-`up` self-probe line, not `up` (the stub's up prints nothing).

### Unverifiable
- **Claim 8c** (`devcontainer-config/cc-first-open.sh:110`): that Claude Code runs hooks, helpers and the status line from the session cwd needs a live Claude Code hook probe after a `cd`.
- **Claim 25** (`docs/working/research-2026-12-04-first-open-check-build.md:89`): `ps -o args= -C claude` shows the flags for `claude -p`. For an interactive session it needs the host check, or a TTY probe, to confirm the process title keeps its argv.
- **Claim 37** (cdc29a3d message): "418 of 418" names no suite list and cannot be reproduced.

---

## Goal-Alignment Note

The branch's goal: until the owner acknowledges a digest of exactly what a checkout's Claude Code configuration would run, claude starts narrowed, and the check fails closed on anything it cannot read or model. The code meets the core of that goal. Every verified refusal path fails closed, the pass-2 fixes hold (each has a case that fails against 6f46d46a), and both suites pass at HEAD (21/21, 210/210). The findings that bear on the goal:

1. Claim 21 is an owner-facing state report that is wrong in the unsafe-looking direction: `--list` says the first-open tool matches the bless while launches refuse. No settings load because of it, but the guide sends the owner to `--list` to diagnose exactly this case.
2. Claim 6/34: FO_TIMEOUT does not bound the whole check. The outcome is a slow check, never settings on unread.
3. Claims 3/32: a linked CLAUDE.md alone keeps settings off. This fails closed but contradicts the guide's "on without asking" promise for a common repository layout.
4. Claim 9's possible front-matter misses are the only route found here by which a skill could be acknowledged with a `hooks` key unseen. Whether it is real depends on Claude Code's YAML parser, which was not checked.
