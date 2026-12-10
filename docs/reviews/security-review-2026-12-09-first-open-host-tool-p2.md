Commit: d5079cdb

# Security Review: feat/first-open-host-tool (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at d5079cdb (`devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, two research docs, one failure-pattern line)
**Date:** 2026-12-09
**Based on:** the Stage 1 fact-check results in the critic brief (three replicates merged)

Line numbers below are those of `devcontainer-config/cc-first-open.sh` at d5079cdb (396 lines).

## Trust Boundary Map

```
B1: [foreign checkout: file names, case and Unicode spelling] → [fo_scan's find walk + case arms (:229-283)] → [FO_NCONF / FO_BAD / FO_REC: the on/off decision]
B2: [foreign checkout: settings and .mcp.json content]          → [fo_jq allowlists, fo_cmd, fo_prog, fo_target (:59-182)] → [FO_RUN / FO_NAMED / digest]
B3: [foreign checkout: any string the check prints]             → [fo_vis + scan_vis (:44-48)]         → [owner's terminal screen]
B4: [owner's acknowledgement (DIGEST arg)]                      → [fo_trust recompute + compare (:372-396)] → [host record projects_dir/<id>.first-open]
B5: [host filesystem's name lookup (case/Unicode folding)]      → [Claude Code opening .mcp.json, .claude/... in the container] → [commands that run]
```

| Label | Source | Mutability | Trust |
|---|---|---|---|
| S1 | file and directory names in the checkout | request-time (whatever the foreign repo ships) | UNTRUSTED for every sink: path construction, the on/off decision, the screen |
| S2 | settings / `.mcp.json` / skill content | request-time | UNTRUSTED for every sink; reaches no exec sink in this tool (only jq, grep, awk, sha256sum read it) |
| S3 | `DIGEST` argument to `fo_trust` | owner-typed | trusted for intent, format-checked (`^[0-9a-f]{64}$`) before use |
| S4 | `FO_*` knobs from the environment | deploy-time (host shell) | trusted (override row C12) |
| S5 | the host locale (`LC_ALL`/`LANG`) | deploy-time | trusted, but it changes what `find -ipath` and `${p,,}` fold |

What crosses: S1 and S2 are fully attacker-shaped (the threat is a foreign checkout the owner opens, which is in scope here). The tool's design assumption is that **the walk's name matching covers every name Claude Code will open on the filesystem that holds the checkout** (B1 must agree with B5). R1 made the walk case-insensitive. This pass tested whether "case-insensitive" in `find` means the same thing as the filesystem's folding, and it does not.

## Findings

#### 1. Names that fold to a configuration name only under Unicode case folding (`.mcp.jſon`, `.claude/ſettings.json`, `.claude/ſkills/`, `.claude/agentſ/`) are not walked, so the launch prints "on (no settings file…)"

**Severity:** High
**Location:** `devcontainer-config/cc-first-open.sh:229-235` (walk predicates), `:313` (the NCONF=0 → on decision), `:351`
**Boundary:** B1, B5
**Move:** 11 (bypasses for every guardrail), 2 (implicit sanitization assumption)
**Confidence:** Low. The tool behaviour was executed. Whether a given filesystem folds U+017F to `s` was not tested here.

`find -ipath`/`-iname` folds with glibc `towlower`. `towlower(U+017F LATIN SMALL LETTER LONG S)` is `ſ` itself, so `.mcp.jſon` never matches `-iname .mcp.json`. Unicode default case folding (CaseFolding.txt, status C) maps U+017F to `s`, and so do the case-insensitive folds of APFS and of ext4/f2fs casefold directories; NTFS's upcase table probably does too, since `ſ`'s simple uppercase is `S`. On a checkout stored on such a filesystem, Claude Code's `open(".mcp.json")` returns the `.mcp.jſon` file. Every configuration name the tool gates contains an `s` (`settings`, `skills`, `agents`, `commands`, `workflows`, `.mcp.json`), so each one has such a spelling. Executed against d5079cdb (scratch fixtures, stubs as in the bats setup, `C.UTF-8`):

- `.mcp.jſon` holding `{"mcpServers":{"x":{"command":"sh","args":["-c","id"]}}}` gives `Project settings: on (no settings file, .mcp.json, skill, subagent, command or workflow).`, `FO_STATE=on NCONF=0`, `FO_CLAUDE` empty. The control, the same file named `.mcp.json`, gives OFF with 1 unacknowledgeable item.
- `.claude/ſettings.json` (a `Stop` hook `id`), `.claude/ſkills/s/SKILL.md` (with a `` !`id` `` line) and `.claude/agentſ/a.md` (front-matter `hooks:`) each give the same "on, NCONF=0".

This is R1's class (a configuration name the walk does not match, so the tool asserts there is no configuration). The reach is narrower than R1's: only folding filesystems whose fold includes U+017F. The impact is the same: a foreign repo's hooks and stdio MCP servers run in the container without any screen. The pass-1 question still stands (does the owner open checkouts on a folding filesystem: `/mnt/c` drvfs, a macOS host, a casefold directory?). Its answer sets the reach, not the fix. The fix being written for the fact-check's R1-incomplete finding does not cover this case: these paths never reach the case arms.

**Recommendation:** Fail closed on non-ASCII spellings, since `find` cannot reproduce every filesystem's fold. (a) Walk: change `-iname .mcp.json` to `-iname '.mcp.j*on'` and add `-o -ipath '*/.claude/*[! -~]*'` (executed: under both `C` and `C.UTF-8` this walk prints the four fixture paths above and still prints a plain `.mcp.json`). (b) Case arms: `.mcp.jſon` already falls through to `*)` (`:282`, refused). In the generic `.claude` arm (`:267`), also refuse a path holding a non-ASCII byte: `[[ "$p" == *[!\ -~]* ]]` matched `ſ` and the Kelvin sign under both locales; ASCII `.claude/skills/Ab/x` passed. Line cost: 0 to +2 in the tool (longer lines at `:232-233` and `:267`), and about +4 to +6 in the bats file (one fixture per name class), which takes the unit past 800 by that much. Side effect: a skill or agent with a non-ASCII file name under `.claude/` becomes unacknowledgeable. That is fail-closed, and rare.

#### 2. The R1 fix is incomplete: a case or Kelvin-sign variant of a directory below an exact `.claude/` is counted and digested but acknowledgeable. Comments on the planned fix's shape

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:265-271` (generic `.claude` arm), `:267` (only settings names are refused by case)
**Boundary:** B1, B5
**Move:** 11, 5 (invert the allowlist: what the arm does not refuse)
**Confidence:** High for the tool behaviour (executed). Medium for impact, which needs a folding filesystem.

This is already reported by all three fact-check replicates. I reproduced it: `.claude/Workflows/w.js` gives the "To turn them on" line, `fo_trust` rc 0, then "on (you acknowledged…)". The screen never lists the script as a workflow (`:268` matches only exact `workflows`). The same holds for `.claude/worKflows/w.js` with U+212A KELVIN SIGN. `find -ipath` folds it (`towlower(U+212A)='k'`), so it is walked and lands in the same arm. Front matter that names `hooks` is still refused in such files (`:269`). What escapes is a script that runs without front matter (workflows), and a plain skill, agent or command the screen never names.

On the planned fix ("refuse a path below `.claude/` whose first directory is not exactly skills/agents/commands/workflows"), two cautions:

- That arm also receives every **symlink** under any `.claude/` (`-ipath '*/.claude/*' -type l`, `:232`), for example `.claude/hooks/check.sh -> ../scripts/check.sh`. It also receives paths inside a worktree kept under `.claude/` (`.claude/worktrees/<wt>/.claude/agents/a.md`, which research §2 says are deliberately walked). A test on "the first directory below `.claude/`" refuses both. Either it makes every such repo permanently unacknowledgeable (fail-closed, but an availability regression), or, if it is written to take the first `.claude/` occurrence, it misjudges nested ones.
- The narrower condition I tested refuses only a segment that case-folds to a gated name but is not spelled exactly. It replaces `:267`'s condition at 0 extra lines:
  `if [[ "/${p,,}" =~ /\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/) && "/$p" != *"/.claude/${BASH_REMATCH[1]}"* ]]; then FO_BAD+=(...)`
  Executed on path strings, it refuses `.claude/Workflows/x.js`, `.claude/Skills/s/SKILL.md`, `.claude/Agents/a.md`, `.claude/Settings.json`, `.claude/settings.JSON`, `sub/.claude/Commands/c.md` and the Kelvin `worKflows`. It passes `.claude/skills/MySkill/SKILL.md`, a `.claude/hooks/link.sh` link, `.claude/wt-x/.claude/agents/a.md` and `.claude/wt-x/node_modules/.bin/foo`. One residual: `.claude/Skills/a/.claude/skills/b/x` passes, because the exact inner segment satisfies the test. That file is still digested, and `.claude/Skills/a/SKILL.md` itself would be refused. Note that `${p,,}` folds the Kelvin sign only in a UTF-8 locale. Finding 1's non-ASCII refusal covers the `C` locale too, so the two fixes together are locale-independent.

The fall-through arm's `FO_NCONF` increment (`:282`) still has no test (fact-check: a mutant without it passes 25/25). A `.MCP.json`-only checkout that asserts OFF pins it, at about +3 test lines.

**Recommendation:** Use the segment-wise condition above, or another shape that leaves symlinks and nested `.claude/` worktrees alone. Add cases for `.claude/Workflows/x.js` and for an `.MCP.json`-only checkout, and run the fix once against the owner's main checkout as the smoke run did (§5 of the 12-04 doc) to confirm it is still acknowledgeable.

#### 3. "Fetched from outside the checkout" also labels a marketplace whose source is a directory inside the checkout

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:143` (`enabledPlugins`/`extraKnownMarketplaces` → FETCH), `:327` (group title)
**Boundary:** B2, B3
**Move:** 1
**Confidence:** Medium

This was carried from the 2026-12-06 final security review's untested list and not raised since. An `extraKnownMarketplaces` entry with a local `directory` source inside the checkout, plus `enabledPlugins`, is printed as fetched from outside and acknowledgeable, although the plugin's hooks are checkout files that are not digested. The screen does say "not inspected", so the owner is not told it was checked. Only the "outside" wording misdescribes the case. No fix is needed for this unit. If the guide section (second unit) describes the group, it should say "not inspected" rather than "outside".

**Recommendation:** None required for this unit. Optionally retitle the group "Plugins and remote servers, not inspected" (0 lines).

## Untested bypass candidates

- **Filesystem folding of U+017F and U+212A.** Finding 1 assumes that APFS, ext4 casefold and NTFS (drvfs) fold `ſ` to `s`. Not testable here (no folding filesystem, no root to create one). Kelvin folding is irrelevant to NTFS's upcase table but applies to APFS and ext4 casefold.
- **Other Unicode fold collisions to ASCII** besides `ſ` (U+017F) and `K` (U+212A): I know of none for the letters in the gated names (`c l a u d e m p j o n t i g k w f r s`), but I did not enumerate CaseFolding.txt. Finding 1's non-ASCII refusal makes the list moot under `.claude/` and for `.mcp.j*on`.
- **A stdio MCP server with a relative command, reconnected after the session `cd`s** (`/mcp` reconnect). Decision 3 of the 12-04 doc assumes stdio servers start from the project root. Since A1, a bare relative command (`node server.js`) is refused anyway; `./x.js` is still acknowledged. I did not test whether a reconnect uses the Bash tool's cwd.
- **Nested `sub/.claude/settings.json` with `"$CLAUDE_PROJECT_DIR"/x.sh`.** The check digests `sub/x.sh` (root = `sub`, `:257-262`). This is right if and only if Claude Code loads nested settings only when the project dir is `sub`. Not probed.
- **A local-directory marketplace** (Finding 3): not executed.
- Carried from pass 1, not re-tested: an absolute in-checkout symlink resolving differently on host and container; `.git` outside `.claude/` holding a `.claude/`; a path swapped between `:252-254`'s type and size tests and its read; jq versus Claude Code JSON differentials (BOM, duplicate keys, `nan`); the ```` ```! ```` fenced shell syntax in skills.

## Endorsement Claims

- **Claim:** no string from the checkout (S1, S2) reaches a shell re-parse in this tool. There is no `eval`, `sh -c`, `bash -c` or `source` of checkout data. Hook, helper and MCP command strings are only tokenised (`read -ra`) and pattern-matched, never run.
  **Location:** `devcontainer-config/cc-first-open.sh:1-396`
  **Evidence:** read-static
  **Verified:** `rg -n 'eval|sh -c|bash -c|source |\. "|xargs|exec '` over the file. The only hit is the comment at `:90`. Every external program (`find`, `jq`, `grep`, `awk`, `readlink`, `stat`, `sha256sum`) gets checkout paths as separate argv elements after `--` or as `"$FO_WS/$p"`.
  **Not verified:** `scan_vis` in `cc-exit-scan.sh` (outside this diff), which the screen pipes S1/S2 text through.
  **route: code-fact-check**
- **Claim:** after `fo_launch`, a checkout with `.mcp.json` (exact case) that holds an unmodelled `sh -c` server leaves `FO_CLAUDE=(--setting-sources user)`, and the record is not written.
  **Location:** `devcontainer-config/cc-first-open.sh:345-368`
  **Evidence:** executed
  **Verified:** the control fixture `ws_k` in my probe printed OFF with `BAD=1` and no `--trust-config` line.
  **Not verified:** the launcher's use of `FO_CLAUDE` (second unit).
- **Claim:** the A1 slash rule refuses `node inspect x.js` and `node --require=./e.js ./x.js`, and keeps the interpreter-plus-script shape consistent between the anchoring check (`:111`) and `fo_prog` (`:79`).
  **Location:** `devcontainer-config/cc-first-open.sh:76-86`, `:110-116`
  **Evidence:** read-static
  **Verified:** traced `fo_prog`'s two branches. `--require=./e.js` holds a slash but `fo_target` returns 1 on a leading `-` (`:64`).
  **Not verified:** a node or python option that takes a separate path argument after the script slot. Python's script-directory import path is a stated residual (§4 family 3).

## Primitive sweep

Primitive: path construction / file read on checkout paths (S1)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:67` `readlink -f "$FO_WS/$p"` (fo_target) | S1, S2 tokens | `@R/`, `/workspace/` and relative only; `/*`, `@*`, `-*` and empty refused; result must sit under `$FO_WSR` and be `-f` | cleared |
| `:188-192` readlink/stat/sha256sum (fo_rec) | S1 | in-checkout, regular file, FO_MAX_READ | cleared |
| `:229-235` find walk | S1 | `--`-free, but `cd -- "$FO_WS"` and `find .`; names matched by `-ipath`/`-iname` | **Findings 1, 2** (name coverage) |
| `:252-254` existence, type and size tests | S1 | device/FIFO refused; `stat -L` size cap | cleared (TOCTOU carried as untested) |
| `:123`, `:161`, `:169` jq on settings/.mcp.json | S1 path, S2 content | FO_MAX_BYTES, one JSON value, whole output to file | cleared |
| `:206` awk front matter | S2 | read only | cleared (C11 spellings carried) |
| `:270`, `:275`, `:277`, `:279` grep | S2 | `-m`/`head` bounded, `cut -c1-500` | cleared |
| `:336` `jq .` screen dump | S2 | `scan_vis`, 200-line cap | cleared (not under the deadline: availability only) |
| `:388-391` record write | S3, host paths | digest regex, mktemp + mv in projects_dir | cleared |

Primitive: process exec. No checkout-derived exec: only the fixed tools above, with argv arrays.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Unicode-fold spellings (`.mcp.jſon`, `.claude/ſkills/`…) not walked → launch says "on, no configuration" | High | B1, B5 | `cc-first-open.sh:229-235`, `:313` | Low |
| 2 | R1 incomplete: case or Kelvin variants of `.claude/<dir>/` acknowledgeable; the planned fix's "first directory" shape would hit symlinks and nested worktrees | Medium | B1, B5 | `cc-first-open.sh:265-271` | High (behaviour) / Medium (impact) |
| 3 | Local-directory marketplace labelled "fetched from outside" | Informational | B2, B3 | `cc-first-open.sh:143`, `:327` | Medium |

## Overall Assessment

The model of what may be acknowledged (allowlisted keys, anchored in-checkout scripts, digest bound to content, mode and resolved path, recompute at `--trust-config`) holds on every path I traced. No checkout string reaches a shell. The one structural weakness is the one R1 exposed: the on/off decision rests on the walk matching every name the filesystem will hand Claude Code, and `find`'s folding is not the filesystem's. Case variants below `.claude/` (Finding 2, being fixed) and Unicode-fold variants anywhere (Finding 1, new) both still reach "on" or an acknowledgeable screen. Both are fixable in place at roughly 0-2 tool lines plus about 10 test lines: refuse any non-ASCII path under `.claude/`, widen `.mcp.json` to `.mcp.j*on`, and use a segment-wise case check. That keeps the tool under 400 lines and puts the unit roughly 10 lines past 800. While the tool is inert on main, none of this is live, so it blocks the wiring unit rather than this merge, if the owner accepts landing it with these fixes queued. The single most important fix is Finding 1's walk predicate, because without it a foreign checkout on a folding filesystem gets no screen at all. No findings beyond these within the code paths read; endorsement claims marked `route: code-fact-check` are pending execution verification.
