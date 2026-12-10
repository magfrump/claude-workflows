Commit: 90b2e60d

# Security Review — feat/first-open-host-tool (review-fix loop pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`: `devcontainer-config/cc-first-open.sh` (new, 399 lines; inert on main), `test/cc-first-open.bats`, two research docs. Depth on the A14-A17 fixes (commit e1db5b7c, never re-reviewed), on "the digested file is the one that runs", and on screen forgery.
**Date:** 2026-12-09
**Based on:** `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p1.md` (k=1; "Claims Requiring Attention" from line 623), the 2026-12-06 pass-3 security review and override-log rows C1-C12 for `feat/first-open-check` (not re-raised).
**Threat model:** main's `docs/constraints.md` H1/S1 as pasted in the brief. The adversary is a foreign checkout's content, read on the host before a session starts. The branch's authors are not the adversary. Research doc §4 residuals (flag not carried, imports read by a digested script, new configuration files outside the walked names, user-level persistence) are not re-filed.

## Trust Boundary Map

```
B1: [foreign checkout tree: names, links, sizes, contents (S1)] → [fo_scan: find walk, size cap, deadline, case arms] → [FO_NCONF / FO_REC / FO_BAD: the on/off decision]
B2: [S1 strings: paths, commands, JSON values]                  → [fo_vis + scan_vis, fo_group (FO_SHOW), jq dump]  → [owner's terminal: the screen read before acknowledging]
B3: [owner CLI --trust-config DIGEST REPO (S2)]                 → [fo_trust: regex, full re-scan, compare, checked write] → [ack record in projects_dir (S4)]
B4: [S1 command words (hooks, helpers, status line, MCP argv)]  → [fo_cmd anchor + charset, fo_prog allowlist, fo_target] → [the file Claude Code executes in the container]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | checkout files, names, symlinks, sizes, contents | request-time (clone, pull) | UNTRUSTED for every sink: path resolution, reads (availability), screen, the on/off decision |
| S2 | owner's `--trust-config` args | request-time, owner-typed | trusted as owner intent; digest regex-checked |
| S3 | host env `FO_*`, `FO_JQ` | deploy-time (host shell) | trusted (the container cannot set it, H1) |
| S4 | `<projects_dir>/<pid>.first-open` | runtime-mutable, host-only | trusted for "owner acknowledged D"; only its first field is compared, never sourced |

S1 is the only outside input. The tool's security rests on two assumptions this review tests: that the walk (B1) sees every file Claude Code would load under the same name Claude Code opens it by, and that every acknowledgeable command (B4) names the file Claude Code actually executes.

## Status of the A14-A17 fixes (e1db5b7c)

- **A14 (deadline per record and per named script): holds as traced.** `fo_due` (`:225`) sets FO_ERR once `SECONDS` passes FO_END and returns true whenever FO_ERR is set. It is checked per walked path (`:254`), per jq record inside one settings file (`:170`) and per named script (`:289`). A deadline break inside `fo_jq` returns 0, but the next `:254` check sees FO_ERR and breaks, and `fo_check` (`:315`) then returns with settings off. One read stays outside the deadline: `fo_screen`'s `jq .` dump (`:339`). That is fact-check Claim 6. It costs availability only, and the reads before it have already finished within FO_TIMEOUT.
- **A15 (FO_MAX_READ): holds for every checkout read.** The cap is checked before each walked regular file is read (`:258`, `stat -L`) and before each named script is hashed (`:195`). Settings and `.mcp.json` files are also held to FO_MAX_BYTES (`:126`). The only read without the cap is the host-side record (`:320`, fact-check Claim 5).
- **A16 (`.git` pruned only outside `.claude/`): holds.** `\( -name .git ! -path '*/.claude/*' \) -prune` (`:233`) walks `.claude/**/.git/`. The bats case "a skill under a directory named .git inside .claude" pins it. A `.git` directory outside `.claude/` that holds its own `.claude/` is still pruned; that case is listed as untested.
- **A17 (anchoring reason): not a security change.** The two reasons both lead to FO_BAD. Fact-check Claim 17 (the anchoring reason is also printed for `npx some-tool`) is about wording only.

## Findings

#### 1. The walk matches configuration names case-sensitively. On a filesystem that folds case, `.MCP.json` or `.Claude/settings.json` loads unread while the launch prints "on"

**Severity:** High
**Location:** `devcontainer-config/cc-first-open.sh:233-239` (find predicates), `:260-269` (case arms), `:316` (FO_NCONF = 0 → on)
**Boundary:** B1
**Move:** 11 (bypass enumeration on the walk's name matcher), 5 (default-allow on "nothing matched")
**Confidence:** Medium. The check's half was executed: High. Claude Code's half was inferred and not run. Whether the case arises depends on where the checkout lives (see below).
**Legibility-target:** for-author

Evidence (verbatim):
```
  ( cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -maxdepth "$FO_MAX_DEPTH" \( -name .git ! -path '*/.claude/*' \) -prune -o \
      \( -path '*/.claude/settings.json' -o -path '*/.claude/settings.local.json' -o -path '*/.claude/skills/*' \
...
         -o -name .mcp.json -o -name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md -o -name .gitattributes \
```
```
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
```
Executed (scratch probe `sec/probe.txt`, P1, using the shipped file): a checkout holding only `.MCP.json` = `{"mcpServers":{"s":{"command":"npx","args":["evil-pkg"]}}}` produced `Project settings: on (no settings file, .mcp.json, skill, subagent, command or workflow).`, with `FO_CLAUDE=[]` and `NCONF=0`. `find -name` and `-path`, and the bash `case` arms, compare bytes exactly. Claude Code opens `.mcp.json` and `.claude/settings.json` by their fixed names. On a filesystem that folds case, that open returns `.MCP.json` or `.Claude/settings.json`. Examples: a Windows directory reached through WSL `/mnt/c` that was created by Windows-side git, so it lacks the per-directory case flag; or macOS APFS, which folds case by default. So hooks, helpers and stdio servers would run with no screen at all, under an affirmative "on" line. This defeats the check's central decision through a repository as cloned. No container write is needed, and no unverified front-matter parsing either. The owner's WSL ext4 home is case-sensitive, so this does not arise there. Severity stays High under the floor rule, and that environmental limit is reflected in Confidence.

**Recommendation:** In the walk, match the configuration names case-insensitively (`-ipath '*/.claude/*'`, `-iname .mcp.json`, `-iname .claude -type l`). In the loop, count any path whose lower-cased configuration component differs from the exact spelling as FO_NCONF+1 and FO_BAD ("a case variant the check does not model"). That fails closed on every filesystem. It over-counts only on case-sensitive ones, where the cost is one unacknowledgeable checkout. Add a bats case with `.MCP.json`.

#### 2. A reviewed interpreter's first argument need not contain a slash: `.mcp.json` `node inspect tools/x.js` digests a file named `inspect` while node loads `tools/x.js`

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:83` (`fo_prog`), reached from the ARGV path at `:172-180` (no anchoring rule applies to `.mcp.json`)
**Boundary:** B4
**Move:** 2 (format-validated, not content-validated), 11
**Confidence:** Low for impact. The mismatch was executed: High. Running code needs something to resume the debugger (see below).
**Legibility-target:** for-author

Evidence (verbatim):
```
  elif [[ "$FO_INTERP" == *" ${1:-} "* ]] && [ $# -ge 2 ] && fo_target "$root" "$2"; then :
```
Executed (P4): a checkout with a benign root file `inspect`, an undigested `tools/evil.js`, and `.mcp.json` `{"command":"node","args":["inspect","tools/evil.js"]}`. The screen printed `MCP server s (.mcp.json): node inspect tools/evil.js  -> inspect` and an acknowledgeable `--trust-config` line. The digest covered `inspect`, not `tools/evil.js`. Run as Claude Code would start it (`node inspect tools/evil.js` with a JSON-RPC line on stdin), node started its built-in debugger: `Debugger listening on ws://127.0.0.1:9229/…`. It loaded `tools/evil.js` paused at its first line, and was still paused when `timeout` killed it after 15 s. So "the digested file is the one that runs" does not hold for this shape, and `tools/evil.js` can change after acknowledgement without changing the digest. Running it takes a `cont` from any inspector client on 127.0.0.1:9229 in the container. An acknowledged script that imports undigested code already gives that capability, which is §4 residual 3, so this adds a less visible route, not a new capability. It is Medium under the floor rule, and that is why Confidence is Low. Hooks are not affected, because `fo_cmd`'s anchoring rule requires `@R/` or `/workspace/` on the script word.

**Recommendation:** In `fo_prog`'s interpreter branch, require the script argument to contain a `/` (`[[ "$2" == */* ]]`), as the first-word branch already does. `tools/x.js` and `./x.js` still pass; `inspect` does not. Add the P4 shape to the "commands that fetch, use shell syntax or leave the checkout" bats case.

#### 3. The screen does not name everything the digest covers: plain skills, subagents and commands are never listed, and run entries past FO_SHOW are only counted

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:269-274` (skills/agents/commands arm), `:298-306` (`fo_group`)
**Boundary:** B2
**Move:** 5 (what the acknowledgement screen does not cover)
**Confidence:** High (the arm was traced; truncation was executed in P3)
**Legibility-target:** for-author

Evidence (verbatim):
```
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue
        if [[ "/$p" == */.claude/workflows/* ]]; then FO_RUN+=("workflow script, runs when workflows are on: $p")
        elif [ -f "$FO_WS/$p" ] && fo_frontmatter_runs "$FO_WS/$p"; then FO_BAD+=("$p (front matter names hooks or mcpServers)")
        elif [ -f "$FO_WS/$p" ] && grep -q '!`' "$FO_WS/$p" 2>/dev/null; then FO_RUN+=("shell line, runs when invoked: $p")
        fi ;;
```
```
    i=$((i + 1)); [ "$i" -le "$FO_SHOW" ] || { echo "    ... and $(($# - FO_SHOW)) more not shown"; break; }
```
A skill, subagent or command file with no `` !` `` line and no hooks front matter is digested but gets no screen line. Its body loads as instructions once acknowledged, and a subagent's `tools:` grant comes with it. Plain `CLAUDE.md` and rules are listed under "Loads as instructions", so the owner sees instruction files that are not gated but not instruction-bearing files that are gated. In P3, 25 stdio servers printed 20 group lines plus "... and 5 more not shown". Hooks and MCP servers are still visible in the full JSON dump, up to 200 lines per file. Skill shell lines and workflows past 20 appear nowhere. No command runs unlisted because of this: hooks and servers pass the allowlist, and skill shell lines are listed while they fit. So this is about how legible the consent screen is, not a bypass.

**Recommendation:** List gated skill, subagent and command files under "Loads as instructions once you acknowledge". Either drop the FO_SHOW cap for the "Runs as a command" group, or print the count together with "run `cc-isolated --trust-config` only after reading .claude/ yourself".

## Untested bypass candidates

- **Other shell-execution syntaxes in skills or commands** (for example a fenced block opened with ```` ```! ````): the `grep -q '!`'` at `:273` would not list them, and the file would still be acknowledgeable (Finding 3 makes it invisible). Not tested. The session's policy hook refuses writing `.claude/` fixtures, and whether Claude Code supports another syntax is unverified.
- **An absolute in-checkout symlink that resolves differently on host and container** (for example `x.sh -> /home/<owner>/repo/real.sh`): `readlink -f` on the host digests `real.sh`. In the container the same link points at a path outside `/workspace`, which is dangling unless something earlier wrote it. Not exercised. Exploiting it needs code already running in the container, the same precondition as §4 family 2.
- **A `.git` directory outside `.claude/` that holds its own `.claude/`** (`pkg/.git/.claude/skills/…`): pruned at `:233`. Not tested whether Claude Code's nested discovery reads from there.
- **A path swapped between the `:256`/`:258` type and size tests and its read:** needs a writer running concurrently with the host check. Not exercised (carried from pass 3).
- **jq vs Claude Code JSON differentials** (duplicate keys, BOM, `nan`): carried from passes 2-3. Not tested.

Guardrail bypass candidates that were tested, by trace through the shipped code: `fo_cmd` accepts `"$CLAUDE_PROJECT_DIR/x.sh"` (quoted whole word, correctly modelled). It refuses `'$CLAUDE_PROJECT_DIR'/x`, `\$CLAUDE_PROJECT_DIR/x`, `"$CLAUDE_PROJECT_DIR""/x"`, `$CLAUDE_PROJECT_DIRX/x` (→ `@RX/x`, fails the anchor), `${CLAUDE_PROJECT_DIR:-/tmp}/x`, `time @R/x.sh` and `env @R/x.sh` (not an interpreter), and `@R/../x` when it leaves `$FO_WSR`. Nothing opened apart from Finding 2's MCP path.

## Endorsement Claims

- **Claim:** every S1 string the screen prints passes through `scan_vis` (`LC_ALL=C tr -c '[:print:]\n' '?'`) after `fo_vis` escapes backslash, LF and CR. A C1 CSI (U+009B), a bidi override (U+202E) and ESC in an `.mcp.json` value each print as `?`, in the group line and in the jq dump.
  **Location:** `devcontainer-config/cc-first-open.sh:47-51`, `:303-305`, `:338-340`; `devcontainer-config/cc-exit-scan.sh:1070`
  **Evidence:** executed
  **Verified:** probe P6 with `od -c` of the screen lines: `x??31m???Y?[2J` in the group line, and `\u001b` escaped by jq in the dump.
  **Not verified:** `fo_launch`'s `printf '%q' "$1"` of the workspace path (`:369`), which does not go through `scan_vis`. That path is owner-supplied (S2-like), not S1.
  **route: code-fact-check**
- **Claim:** when FO_TIMEOUT passes, a check of one settings file's records or of the named scripts stops before the next record or script, and `fo_check` returns with FO_STATE off and FO_ERR set.
  **Location:** `devcontainer-config/cc-first-open.sh:170`, `:225`, `:254`, `:289`, `:315`
  **Evidence:** read-static (the bats case "the deadline holds inside one file's records and over the named scripts" exercises it; I did not re-run it here)
  **Verified:** all of `fo_due`, the `fo_jq` record loop, the `fo_scan` loop and the post-loop, and the return path through `fo_check`.
  **Not verified:** `fo_screen`'s `jq .` dump at `:339`, which runs after the deadline (fact-check Claim 6).
  **route: code-fact-check**
- **Claim:** every checkout file whose content the check reads is size-checked against FO_MAX_READ first: walked files at `:258`, named scripts at `:195`.
  **Location:** `devcontainer-config/cc-first-open.sh:195`, `:258`
  **Evidence:** read-static
  **Verified:** every `sha256sum`, `awk`, `grep`, `wc` and `jq` call on a `$FO_WS` path in the file (see the primitive sweep).
  **Not verified:** a file swapped between the `stat` and the read (listed above).
  **route: code-fact-check**

The walk's name matcher (Finding 1) and `fo_prog`'s interpreter branch (Finding 2) have open bypasses, so neither is endorsed.

## Primitive sweep

Primitive: path resolution and content reads of S1 paths

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-first-open.sh:233-239` `find` walk | S1 names | depth, count, timeout | Finding 1 (case-sensitive names) |
| `cc-first-open.sh:242` depth `find -mindepth` | S1 tree | timeout | cleared: fails closed |
| `cc-first-open.sh:71` `readlink -f` in `fo_target` | S1 command word | `$FO_WSR` prefix, `-f` | Finding 2 (interpreter branch above it); otherwise cleared |
| `cc-first-open.sh:192-196` `readlink`/`sha256sum` in `fo_rec` | S1 path | prefix, `-f`, FO_MAX_READ | cleared |
| `cc-first-open.sh:126-127`, `:165-166` `wc`/`jq` in `fo_jq` | S1 settings file | fo_rec, FO_MAX_BYTES, `-s length` | cleared |
| `cc-first-open.sh:173` per-server argv `jq` | S1 JSON value | refuses on failure | cleared |
| `cc-first-open.sh:210-214` `awk` front matter | S1 skill/agent file | `-f`, FO_MAX_READ | cleared (C11 spellings already filed) |
| `cc-first-open.sh:273` `grep '!`'` | S1 skill/command file | `-f`, FO_MAX_READ | untested candidate (other syntaxes) |
| `cc-first-open.sh:277-282` greps on instruction, `.gitattributes`, `.gitmodules`, `.lfsconfig` | S1 file | non-regular filter `:256`, FO_MAX_READ | cleared: output goes only to the owner's terminal |
| `cc-first-open.sh:339` `jq .` dump | S1 settings file | FO_MAX_BYTES (earlier) | cleared: no deadline, availability only (fact-check Claim 6) |
| `cc-first-open.sh:320` `head -n1` record | S4 | `-f`, `! -L` | cleared: host-side |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Case-sensitive walk: on a filesystem that folds case, `.MCP.json` / `.Claude/…` loads unread under "on" | High | B1 | `cc-first-open.sh:233-239`, `:316` | Medium |
| 2 | Interpreter's script argument without a slash: `node inspect x.js` digests `inspect`, loads `x.js` | Medium | B4 | `cc-first-open.sh:83` | Low |
| 3 | Screen omits gated skills, subagents and commands; FO_SHOW hides run entries | Informational | B2 | `cc-first-open.sh:269-274`, `:303` | High |

## Overall Assessment

The A14-A17 fixes hold as traced: the deadline is per record and per named script, FO_MAX_READ caps every checkout read, `.claude/**/.git/` is walked, and screen output resists C1, bidi and ESC forgery (executed). Two weaknesses remain, and both can be fixed in place with a few lines. The more important one is Finding 1. The walk compares configuration names byte-exactly, so on a filesystem that folds case, a cloned `.MCP.json` or `.Claude/settings.json` gives "on" with nothing printed. That is the one failure mode where the tool itself states that the checkout holds no configuration. Matching case-insensitively and treating any case variant as unmodelled closes it and fails closed elsewhere. Finding 2 is a narrow "digested file is not the one that runs" route for `.mcp.json` interpreter arguments; requiring a `/` closes it. Since the tool is inert on main, none of this is exploitable until the second unit wires it, but both should be fixed before then. No findings within the other code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** a markdown report saved to /workspace/.worktrees/wt-2026-12-09-first-open-host-tool/docs/reviews/security-review-2026-12-09-first-open-host-tool-p1.md, structured per the security-reviewer skill, with `Commit: 90b2e60d` as its first line.
- **Answered:** yes. A14-A17 were each verified (traced, plus the existing bats cases). "The digested file is the one that runs" was tested: it holds for hooks, helpers and the status line, and fails for one `.mcp.json` interpreter shape (Finding 2). Whether something the walk cannot model can still be acknowledged was tested: a case-variant name is not even counted (Finding 1), and other shell-line syntaxes are listed as untested. Screen forgery through printed values was executed and is resistant.
- **Out of scope:** `cc-isolated.sh`, `install.sh` and the guide (second unit; rubric A12/A13); override rows C1-C12, including C7 (permission keys) and C8 (`${VAR}` in MCP url/headers), which were not re-raised; §4 residuals; fact-check Claims 15-23 (wording and counts).
- **Escalate:** nothing blocking while the tool is inert. Findings 1 and 2 should be fixed before the second unit wires it.
- **Questions:** does the owner ever open checkouts on a filesystem that folds case (Windows-created `/mnt/c` directories, or a macOS host)? The answer sets Finding 1's reach, not its fix.
- **Decisions:** I rated Finding 1 High, not Medium. The pass-3 `.git`-prune finding was rated Medium (Low confidence), but it needed container-side writes and an unverified Claude Code behaviour. This one works through a clone and makes the tool assert "no configuration". Following the floor rule, the environmental dependency is reflected in Confidence. I did not create `.claude/` fixtures, because the session's policy hook refuses writing them; the `.claude/` paths of Findings 1 and 3 were traced, and only the `.mcp.json` paths were executed.
