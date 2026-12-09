Commit: d7a87e99

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-04-first-open-check-build (branch feat/first-open-check)
**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (10 files) plus commit messages in commits.txt; review-fix loop pass 3, replicate fc2
**Checked:** 2026-12-06 (executions stamped 2026-12-07 UTC)
**Total claims checked:** 57
**Summary:** 33 verified, 10 mostly accurate, 4 stale, 6 incorrect, 4 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 10 entries) was read first. No claim below matches a logged pattern, and none of the Incorrect verdicts is a fabricated symbol, so nothing is added to the log.

Execution provenance common to all `executed` claims: cwd `/workspace/.worktrees/wt-2026-12-04-first-open-check-build` (bats) or the probe directory named; outputs under `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/p3/fc2/` (abbreviated `$FC2/` below).

- E1: `timeout 600 bats test/cc-first-open.bats` — exit 0, 21/21 ok, 2026-12-07T05:29:13Z, `$FC2/bats-first-open.txt`.
- E2: `timeout 900 bats -f 'first-open|--list|launch|unacknowledged project hook|host list|bless writes' test/cc-isolated-functions.bats` — exit 0, 31/31 ok, 2026-12-07T05:29:44Z, `$FC2/bats-functions.txt`.
- E3: the same `test/cc-first-open.bats` run against 6f46d46a's `cc-first-open.sh` (tree copied to `$FC2/old/t`) — exit 1; tests 1, 2, 9, 12, 13, 14, 17 fail, 2026-12-07T05:33:00Z, `$FC2/bats-old.txt`.
- E4: `--bless`, then edit the installed `cc-first-open.sh`, then `--list` and a launch (cwd `$FC2/probe-list`, script `run.sh`) — exit 0, 2026-12-07T05:31:01Z, `$FC2/probe-list.txt`.
- E5: re-bless, then edit `cc-verify.sh`, then a launch (`run2.sh`) — exit 0, 2026-12-07T05:31:08Z, `$FC2/probe-list2.txt`.
- E6: front-matter spellings through `fo_frontmatter_runs` (`$FC2/probe-fo/fm.sh`) — exit 0, about 2026-12-07T05:31:30Z, `$FC2/probe-frontmatter.txt`.
- E7: `fo.sh` probes A (no config, CLAUDE.md with an `@~` import), B (reason text), D (a 3 GiB sparse named script, `FO_TIMEOUT=1`) — exit 0, 2026-12-07T05:31:59Z, `$FC2/probe-fo.txt`.
- E8: a `.claude/skills/s` link to an in-checkout directory (`linkdir.sh`) — exit 0, 2026-12-07T05:34:33Z, `$FC2/probe-linkdir.txt`.

---

## Claim 1: "A host tool (decision log row 71): install.sh's PAYLOAD installs it, the bless hashes it into host-tools.sha256, and cc-isolated.sh checks it before sourcing it."

**Location:** `devcontainer-config/cc-first-open.sh:3-4`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers PAYLOAD membership, `host_tool_files` membership and the verify-then-source order in the launcher; does not establish that `--list` checks this tool (it does not, Claim 20).

`install.sh:121` `PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh egress claude-home)`; `cc-isolated.sh:220` `echo "cc-first-open.sh"` in `host_tool_files`; `cc-isolated.sh:752-756` `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then ... source "$CC_ISOLATED_DIR/cc-first-open.sh"`.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:216-221`, `devcontainer-config/cc-isolated.sh:752-759`

---

## Claim 2: "it reads the checkout with plain file reads, find and jq (no git, no project code) ... Off: claude starts with `--setting-sources user` ... On: no flag."

**Location:** `devcontainer-config/cc-first-open.sh:9-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers what the host side runs and the argv handed to `claude`; does not establish what `--setting-sources user` drops inside Claude Code (the "probed on 2.1.336" part rests on the research doc's in-container probe, not re-run here).

`cc-isolated.sh:1018` `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}" || rc=$?`; `cc-first-open.sh:339-342` `FO_CLAUDE=(--setting-sources user)` / `fo_check "$1" "$2"` / `if [ "$FO_STATE" = on ]; then` / `FO_CLAUDE=()` (excerpt ends :342; enclosing fo_launch() continues to :361 — read). E1's teardown fails any test in which a git, npm, python3 or claude shim ran (`test/cc-first-open.bats:32-37`), and all 21 pass; E2 asserts `claude$` and `claude --setting-sources user$` on the exec line.

**Evidence:** `devcontainer-config/cc-first-open.sh:338-361`, `devcontainer-config/cc-isolated.sh:1018`, `test/cc-first-open.bats:19-37`, `test/cc-isolated-functions.bats:1569-1591`, `$FC2/bats-first-open.txt`, `$FC2/bats-functions.txt`

---

## Claim 3: "Settings are on when the checkout holds no settings file, .mcp.json, skill, subagent, command or workflow (instruction files alone do not count)"

**Location:** `devcontainer-config/cc-first-open.sh:15-17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the FO_NCONF counting in fo_scan; does not establish behaviour when the walk itself errors (settings off, Claim 4).

The counter also rises for a linked instruction file, a device/FIFO/socket at any matched path, and any symlink under `.claude/`: `cc-first-open.sh:213-215` `[ -L "$FO_WS/$1" ] || return 0` / `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true`; `:247-248` `if [ -e ... ] && [ ! -f ... ] && [ ! -d ... ]; then FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=(...)`; `:227` `\( \( -name .claude -o -path '*/.claude/*' \) -type l \)`. E1 test 18 (`test/cc-first-open.bats:293-305`) shows a linked rule alone yields a `--trust-config` line, i.e. it counted. Precise version: "...(instruction files alone do not count, unless one is a link or not a regular file; a symlink under .claude/ counts)".

**Evidence:** `devcontainer-config/cc-first-open.sh:213-216`, `devcontainer-config/cc-first-open.sh:224-230`, `devcontainer-config/cc-first-open.sh:246-248`, `devcontainer-config/cc-first-open.sh:306`, `$FC2/bats-first-open.txt`

---

## Claim 4: "Anything in those files the check cannot model, or cannot read, keeps them off and is named (H2)"

**Location:** `devcontainer-config/cc-first-open.sh:19-20`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the modelled-key allowlists, the FO_ERR paths (jq missing, parse, size, count, depth, walk/read failure) and their printing by fo_launch; does not establish that a single slow read is bounded (Claim 7).

`cc-first-open.sh:308` `[ "${#FO_BAD[@]}" = 0 ] || return 0` leaves FO_STATE off; `:347-349` `if [ -n "$FO_ERR" ]; then echo "Project settings: OFF for this session (check incomplete: $(fo_vis "$FO_ERR"))."`. E1 tests 7, 11, 16 exercise unmodelled keys and each H2 path and pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:119-181`, `devcontainer-config/cc-first-open.sh:300-312`, `devcontainer-config/cc-first-open.sh:347-351`, `test/cc-first-open.bats:123-204`, `$FC2/bats-first-open.txt`

---

## Claim 5: "instruction files and their @ imports are listed, not gated."

**Location:** `devcontainer-config/cc-first-open.sh:20`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers when FO_INSTR is printed and when instruction files affect the decision; does not establish Claude Code's own @-import resolution.

They are listed only by `fo_screen`, which runs only on the off-and-complete path: `cc-first-open.sh:341-345` `if [ "$FO_STATE" = on ]; then FO_CLAUDE=() ... return 0` precedes `:352` `fo_screen "$1"`. E7 probe A (no config, `CLAUDE.md` holding `@~/secret.md`) printed only `Project settings: on (no settings file, .mcp.json, skill, subagent, command or workflow).` — no import listed. And a linked instruction file is gated (Claim 3). Precise version: "listed on the off screen; not gated unless linked or not a regular file".

**Evidence:** `devcontainer-config/cc-first-open.sh:265-268`, `devcontainer-config/cc-first-open.sh:314-332`, `devcontainer-config/cc-first-open.sh:338-361`, `$FC2/probe-fo.txt`

---

## Claim 6: "Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined."

**Location:** `devcontainer-config/cc-first-open.sh:21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the two named external functions; does not establish the absence of other external commands (jq, find, sha256sum, readlink, timeout are host binaries).

`cc-exit-scan.sh:1069` `scan_vis() {`; `cc-isolated.sh:88-90` `projects_dir() { echo "$(config_dir)/projects"; }`. The tool calls them at `cc-first-open.sh:47` (`| scan_vis`) and `:298` (`$(projects_dir)`); no other cc-isolated function is called (paraphrased — no quote available because the claim covers absence of further calls, checked by reading the whole 389-line file).

**Evidence:** `devcontainer-config/cc-exit-scan.sh:1069-1071`, `devcontainer-config/cc-isolated.sh:88-90`, `devcontainer-config/cc-first-open.sh:44-48`, `devcontainer-config/cc-first-open.sh:298`

---

## Claim 7: "FO_TIMEOUT ... # seconds for each walk, and for the reads after it"

**Location:** `devcontainer-config/cc-first-open.sh:26`
**Type:** Configuration / Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the deadline's placement in fo_scan and a measured run; does not establish whether the walks' own `timeout` bounds hold (they do, by `timeout "$FO_TIMEOUT" find`).

The read deadline is tested only at the top of each loop iteration, between files: `cc-first-open.sh:242-245` `end=$((SECONDS + FO_TIMEOUT))` / `while IFS= read -r -d '' p; do` / `p="${p#./}"` / `[ "$SECONDS" -le "$end" ] || { FO_ERR="reading the matched files took longer ..."; break; }` (excerpt ends :245; enclosing fo_scan() continues to :285 — read). A single read is never interrupted, and the hashing of every command-named script after the loop has no deadline at all: `:279` `for p in "${FO_NAMED[@]}"; do fo_rec "$p" || true; done`. E7 probe D (hook naming a 3 GiB sparse in-checkout script, `FO_TIMEOUT=1`): `elapsed=29s state=off err=[] bad=0` — 29 s with no FO_ERR and an acknowledgeable digest. Time scales with the file's size, which the checkout controls. Precise version: "seconds for each walk; reading the matched files stops before the next file once this has passed (a single read and the named scripts' hashing are not bounded)".

**Evidence:** `devcontainer-config/cc-first-open.sh:183-195`, `devcontainer-config/cc-first-open.sh:242-284`, `$FC2/probe-fo.txt`, `$FC2/probe-fo/fo.sh`

---

## Claim 8: "FO_CLAUDE=(--setting-sources user) # narrowed until fo_launch widens it"

**Location:** `devcontainer-config/cc-first-open.sh:39`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the value at source time and fo_launch's reset/widen; does not establish behaviour if a later caller mutates FO_CLAUDE (none does: the only reader is `cc-isolated.sh:1018`).

E1 test 2 (`test/cc-first-open.bats:64-66`) passes on HEAD and fails on 6f46d46a (E3). `cc-first-open.sh:339` re-narrows at the start of each `fo_launch`.

**Evidence:** `devcontainer-config/cc-first-open.sh:39`, `devcontainer-config/cc-first-open.sh:338-346`, `$FC2/bats-first-open.txt`, `$FC2/bats-old.txt`

---

## Claim 9: "Only "$CLAUDE_PROJECT_DIR" and plain words are modelled ... A literal @ is refused before @R stands in for the variable ... and so is a first word holding ="

**Location:** `devcontainer-config/cc-first-open.sh:89-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers fo_cmd's refusal order and token character class; does not establish which of these the shell would actually treat differently.

`cc-first-open.sh:97` `if [[ "$c" == *@* ]]; then FO_BAD+=(... "(an @ the check does not model)"); return 0; fi` precedes `:98` the three `@R` substitutions; `:101` `if [[ "${w[0]:-}" == *=* ]]; then FO_BAD+=("$2: $3 (a leading assignment)")`; `:104` rejects any char outside `[A-Za-z0-9@._/+:,%=-]`. E1 tests 8 and 15 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:95-115`, `test/cc-first-open.bats:144-158`, `test/cc-first-open.bats:242-260`, `$FC2/bats-first-open.txt`

---

## Claim 10a: "only a script anchored at the project root resolves to the file digested" (the anchoring rule as coded)

**Location:** `devcontainer-config/cc-first-open.sh:110-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers hooks, helpers and the status line (all routed through fo_cmd); does not establish anything for `.mcp.json` servers, which bypass fo_cmd (Claim 11).

`cc-first-open.sh:112-113` `t="${out[0]}"; [[ "$t" == */* ]] || t="${out[1]:-}"` / `if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then FO_BAD+=(...); return 0; fi`. E1 test 9 (`python3 run.py`, `./run.py`, `run.py`, a relative status line refused; `/workspace/run.py` accepted) passes on HEAD and fails on 6f46d46a (E3).

**Evidence:** `devcontainer-config/cc-first-open.sh:110-115`, `test/cc-first-open.bats:160-174`, `$FC2/bats-first-open.txt`, `$FC2/bats-old.txt`

---

## Claim 10b: "Claude Code runs these in the session's current directory, which a cd moves"

**Location:** `devcontainer-config/cc-first-open.sh:110`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers nothing beyond the fact that no test or probe in the branch exercises Claude Code's hook cwd; does not establish or refute the external behaviour.

A claim about Claude Code's runtime (paraphrased — no quote available because the subject is an external binary's behaviour, not code in this repo). Needs a live Claude Code run with a hook that prints `pwd` after a `cd`; the sandbox has no egress for the docs and this pass does not start `claude`.

**Evidence:** `devcontainer-config/cc-first-open.sh:110-111`, `docs/working/research-2026-12-04-first-open-check-build.md:115`

---

## Claim 10c: refusal reason "(a relative path follows the session's current directory; anchor it at "$CLAUDE_PROJECT_DIR")"

**Location:** `devcontainer-config/cc-first-open.sh:113`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner (reads the screen)
**Scope:** Covers the reason text for commands whose checked token is not a relative path; does not change the outcome (all such commands are unacknowledgeable either way).

When the first word holds a slash it is the token checked, so an absolute interpreter or an option before the script gets this reason though nothing is relative. E7 probe B: `bash -x "$CLAUDE_PROJECT_DIR"/x.sh` and `/usr/bin/node "$CLAUDE_PROJECT_DIR"/x.sh` both printed `(a relative path follows the session's current directory; anchor it at "$CLAUDE_PROJECT_DIR")`. Tighter: "not anchored at "$CLAUDE_PROJECT_DIR" (or an option/absolute path before the script)".

**Evidence:** `devcontainer-config/cc-first-open.sh:112-113`, `$FC2/probe-fo.txt`

---

## Claim 11: MCP stdio servers are excluded from the anchoring rule (research §7 decision 3: "Relative paths stay acknowledgeable for `.mcp.json` stdio servers")

**Location:** `devcontainer-config/cc-first-open.sh:166-175`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the code path (ARGV records go to fo_prog, never fo_cmd); does not establish the decision's premise that stdio servers start from the project root (Claim 33).

`cc-first-open.sh:166` `CMD) fo_cmd "$root" "$l ($f)" "$v" ;;` versus `:175` `fo_prog "$root" "$l ($f)" "$(printf '%q ' "${a[@]}")" "${a[@]}" ;;` for `ARGV`. E1 test 10 (`node tools/srv.js`, relative) is acknowledgeable and passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:164-179`, `test/cc-first-open.bats:176-188`, `$FC2/bats-first-open.txt`

---

## Claim 12: "names hooks or mcpServers ... as a plain, quoted or tagged key (indented, a blank before the colon, in a flow mapping, CRLF or a byte-order mark). A line that could spell a key some other way (a backslash escape; an explicit-key, alias, anchor or directive mark where a key starts) counts as naming them"

**Location:** `devcontainer-config/cc-first-open.sh:197-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers files whose front matter opens with a bare `---` line and uses LF or CRLF; does not establish files with CR-only line ends or an opener carrying content (`--- !!map`), which the function treats as having no front matter — whether Claude Code's parser accepts either is unverified.

`cc-first-open.sh:206` `NR > 1 && /(^|[ \t{,?])["']?(hooks|mcpServers)["']?[ \t]*:/` and `:207` `NR > 1 && (/\\/ || /(^|[{,])[ \t]*(-[ \t]+)*[?*&%]/)`. E6 caught spellings the comment does not list: `!!str hooks:`, `!!str 'hooks':`, `!<tag:yaml.org,2002:str> hooks:`, `{"a":1,"hooks":x}`, `hooks\t:`, `"hooks"\t:`, `? >` block key, `!!map {hooks: x}`, `- hooks: x`, content after a `...` end marker. Missed: `[hooks: x]` (a top-level sequence, so not a top-level key), CR-only (`---\rhooks: x\r---\r`) and `--- !!map\nhooks: x` (first line fails `^---[ \t]*$`, `:205`). E1 test 17 passes on HEAD and fails on 6f46d46a (E3).

**Evidence:** `devcontainer-config/cc-first-open.sh:203-209`, `test/cc-first-open.bats:277-291`, `$FC2/probe-frontmatter.txt`, `$FC2/bats-old.txt`

---

## Claim 13: "an instruction file that is a link counts as configuration, so it is digested and one leaving the checkout cannot be acknowledged."

**Location:** `devcontainer-config/cc-first-open.sh:211-212`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers links at the instruction-file paths the walk matches; does not establish `@`-imported files (listed, never read).

`cc-first-open.sh:214-215` `[ -L "$FO_WS/$1" ] || return 0` / `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true`; fo_rec adds `(a link or path leaving the checkout)` at `:188`. E1 test 18 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:185-195`, `devcontainer-config/cc-first-open.sh:213-216`, `test/cc-first-open.bats:293-305`

---

## Claim 14: "A device, FIFO or socket (a link to /dev/zero, say) is never read: it could block."

**Location:** `devcontainer-config/cc-first-open.sh:246`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers every walk-matched path; does not establish command-named scripts, which never reach a read unless `fo_target`'s `[ -f "$r" ]` holds (`:70`).

`cc-first-open.sh:247-248` `if [ -e "$FO_WS/$p" ] && [ ! -f "$FO_WS/$p" ] && [ ! -d "$FO_WS/$p" ]; then` / `FO_NCONF=$((FO_NCONF + 1)); FO_BAD+=("$p (not a regular file)"); continue; fi`. E1 test 13 (`.mcp.json` and `AGENTS.md` linked to `/dev/zero`) passes under `timeout 20` and fails on 6f46d46a (E3).

**Evidence:** `devcontainer-config/cc-first-open.sh:246-248`, `devcontainer-config/cc-first-open.sh:60-72`, `test/cc-first-open.bats:214-225`, `$FC2/bats-old.txt`

---

## Claim 15: `fo_rec "$p" || continue` — "a rejected settings file or skill is not read further" (research §7 A3, commit cdc29a3d)

**Location:** `devcontainer-config/cc-first-open.sh:251`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the settings/.mcp.json and skill/agent/command/workflow branches; does not establish a dedicated test for it (Claim 51).

`cc-first-open.sh:251` `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue; FO_SETTINGS+=("$p")` and `:259` the same before the front-matter and `!`-line reads; fo_rec returns 1 only after adding to FO_BAD (`:188-189`), so the skip is never silent. fo_rec's unreadable case returns 0 with FO_ERR set (`:191`), so the later fo_jq read then fails into FO_ERR too.

**Evidence:** `devcontainer-config/cc-first-open.sh:185-195`, `devcontainer-config/cc-first-open.sh:250-264`

---

## Claim 16: message "(a linked directory the walk does not enter)"

**Location:** `devcontainer-config/cc-first-open.sh:260`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner (reads the screen)
**Scope:** Covers links to directories at `.claude/` paths; does not change the outcome (still unacknowledgeable).

The new `|| continue` on `:259` makes this branch unreachable: fo_rec has already returned 1 for any non-regular target (`:189` `[ -f "$r" ] || { FO_BAD+=("$1 (not a regular file)"); return 1; }`). At 6f46d46a fo_rec had no `|| continue` (`git show 6f46d46a:...:243` `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p"`), so both lines printed. E8 (`.claude/skills/s` -> `../../real`) printed only `BAD: .claude/skills/s (not a regular file)`.

**Evidence:** `devcontainer-config/cc-first-open.sh:189`, `devcontainer-config/cc-first-open.sh:258-260`, `$FC2/probe-linkdir.txt`

---

## Claim 17: "fo_launch WS PID: called by the launch action before the container starts. Sets FO_CLAUDE ...; it starts narrowed, and only a completed check widens it."

**Location:** `devcontainer-config/cc-first-open.sh:334-336`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the single call site and the widen condition; does not establish behaviour for `--probe-only` (no fo_launch, no claude).

`cc-isolated.sh:927` `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` precedes `:979` `devcontainer up "${dc[@]}"`; widen only at `cc-first-open.sh:341-342` when `FO_STATE = on`, which fo_check sets only with FO_ERR empty (`:305-310`). E2's narrowed-launch test asserts the screen precedes the probe output.

**Evidence:** `devcontainer-config/cc-first-open.sh:338-361`, `devcontainer-config/cc-isolated.sh:926-927`, `devcontainer-config/cc-isolated.sh:979`, `$FC2/bats-functions.txt`

---

## Claim 18: "Each step checked: the launcher calls this left of `||`, where errexit is off."

**Location:** `devcontainer-config/cc-first-open.sh:382`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the mkdir/mktemp/printf/mv chain and the launcher's call shape; does not establish fsync durability of the record.

`cc-isolated.sh:887` `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` under `set -euo pipefail` (`:82`). `cc-first-open.sh:383-385` `if ! { mkdir -p -- ... && tmp="$(mktemp ...)" && printf ... > "$tmp" && mv -f -- "$tmp" "$rec"; }; then [ -z "$tmp" ] || rm -f -- "$tmp"; echo "ERROR: could not write ..." >&2; return 1; fi`. E1 test 14 (read-only projects dir, called left of `||`) passes; it fails on 6f46d46a (E3).

**Evidence:** `devcontainer-config/cc-first-open.sh:365-389`, `devcontainer-config/cc-isolated.sh:82`, `devcontainer-config/cc-isolated.sh:887`, `test/cc-first-open.bats:227-240`, `$FC2/bats-old.txt`

---

## Claim 19: usage "cc-isolated --trust-config DIGEST [WS] — load WS's own Claude Code settings from the next launch, after reading the first-open check a launch prints"

**Location:** `devcontainer-config/cc-isolated.sh:22-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers argument parsing and the dispatch; does not establish that the action runs without the devcontainer CLI (it does not: the CLI check at `:868` precedes the dispatch).

`cc-isolated.sh:803-804` `--trust-config) [ $# -ge 2 ] || arg_usage_error ...` / `action="trust"; fo_digest="$2"; shift 2 ;;`; dispatch at `:887`.

**Evidence:** `devcontainer-config/cc-isolated.sh:22-24`, `devcontainer-config/cc-isolated.sh:803-804`, `devcontainer-config/cc-isolated.sh:868-887`

---

## Claim 20: `--list` output "Host tools — match the bless (cc-exit-scan.sh cc-gitdir.sh cc-push.sh cc-verify.sh cc-first-open.sh)"

**Location:** `devcontainer-config/cc-isolated.sh:531-536`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers `--list` when only `cc-first-open.sh` changed; does not establish the launch refusal itself, which works (E4).

The branch adds `cc-first-open.sh` to the names this line prints (via `host_tool_files`, `:220`) but not to what `--list` checks: `cc-isolated.sh:531-532` `lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh)" || true` / `perr="$(verify_host_tools "$cfg_real" cc-push.sh cc-gitdir.sh)" || true`; `:535-536` `elif [ -z "$lerr" ] && [ -z "$perr" ]; then echo "Host tools — match the bless ($(host_tool_files | ...))"` (excerpt ends :536; enclosing list_projects() continues to :564 — read). E4: after editing the installed `cc-first-open.sh`, `--list` printed `Host tools — match the bless (... cc-first-open.sh)` while a launch printed `ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge: .../cc-first-open.sh changed since the last bless`. `--list` should check `cc-first-open.sh` in `lerr`, like the launcher's `:752`.

**Evidence:** `devcontainer-config/cc-isolated.sh:216-221`, `devcontainer-config/cc-isolated.sh:525-564`, `devcontainer-config/cc-isolated.sh:752`, `$FC2/probe-list.txt`

---

## Claim 21: `--list` reports "No projects registered" when projects/ holds only `.first-open` records (`compgen -G "$pd/*.profile"`)

**Location:** `devcontainer-config/cc-isolated.sh:550`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the empty-of-profiles branch; does not establish ordering of mixed listings.

`cc-isolated.sh:550` `if [ ! -d "$pd" ] || ! compgen -G "$pd/*.profile" > /dev/null; then`; the loop after it reads only `"$pd"/*.profile` (`:555`). E2's test at `test/cc-isolated-functions.bats:1460` passes.

**Evidence:** `devcontainer-config/cc-isolated.sh:548-559`, `test/cc-isolated-functions.bats:1460-1468`, `$FC2/bats-functions.txt`

---

## Claim 22: "ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge:"

**Location:** `devcontainer-config/cc-isolated.sh:841`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the actions the refusal blocks (all but bless and list); does not establish which tools trigger it (Claim 44).

`cc-isolated.sh:840` `if [ -n "$HOST_TOOLS_ERR" ] && [ "$action" != "bless" ] && [ "$action" != "list" ]; then` runs before the trust dispatch at `:887`. E4 shows the refusal on a launch.

**Evidence:** `devcontainer-config/cc-isolated.sh:840-858`, `$FC2/probe-list.txt`

---

## Claim 23: "The first-open check (cc-first-open.sh): before `devcontainer up` and the baseline."

**Location:** `devcontainer-config/cc-isolated.sh:926`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers source order in main(); does not establish timing of probe-only runs (not called there).

`:927` `fo_launch` precedes `:929-960` the git baseline and `:979` `devcontainer up "${dc[@]}"`.

**Evidence:** `devcontainer-config/cc-isolated.sh:926-979`

---

## Claim 24: size caps — cc-isolated.sh added lines ≤ 25, install.sh ≤ 5, cc-first-open.sh under 400 lines

**Location:** `devcontainer-config/cc-isolated.sh:1`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers `git diff --numstat refs/heads/main...HEAD` and `wc -l` at d7a87e99; does not establish any net-line reading of the cap (16 added, 5 removed).

`git diff --numstat`: `16 5 devcontainer-config/cc-isolated.sh`, `1 1 devcontainer-config/install.sh`, `389 0 devcontainer-config/cc-first-open.sh`; `wc -l` 389 (paraphrased — no quote available because the evidence is command output, run 2026-12-07T05:2xZ in the worktree, exit 0, shown inline in this session; not separately captured).

**Evidence:** `devcontainer-config/cc-isolated.sh`, `devcontainer-config/install.sh:121`, `devcontainer-config/cc-first-open.sh:1-389`

---

## Claim 25: "What the digest covers: ... not `.claude/worktrees/` itself, nor locks and caches, which churn"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:57`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the walk's match expression; does not establish what a real `.claude/worktrees/` tree holds.

The walk descends into `.claude/worktrees/` (only `.git` is pruned): `cc-first-open.sh:224` `find . -maxdepth "$FO_MAX_DEPTH" -name .git -prune -o`, so each nested worktree's `.claude/settings*.json`, skills etc. are digested, and `:227` `\( \( -name .claude -o -path '*/.claude/*' \) -type l \)` counts every symlink anywhere under a `.claude/` (a `node_modules/.bin` link inside a worktree there included). Tighter: "the directory is not digested as such, but configuration files and symlinks inside it are".

**Evidence:** `devcontainer-config/cc-first-open.sh:224-230`, `devcontainer-config/cc-first-open.sh:258-264`

---

## Claim 26: "Plugins and remote MCP servers: printed as 'fetched from outside, not inspected' and acknowledgeable"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers FETCH records; does not establish inspection of plugin content (none, as stated).

`cc-first-open.sh:142` `["FETCH",$k,($v|tojson)]`, `:154` `["FETCH","MCP server "+$n,$s.url]`, `:176` `FETCH) FO_FETCH+=(...)` (never FO_BAD). E1 test 10 shows a remote server with no "Cannot be acknowledged".

**Evidence:** `devcontainer-config/cc-first-open.sh:142`, `devcontainer-config/cc-first-open.sh:153-155`, `devcontainer-config/cc-first-open.sh:176`, `test/cc-first-open.bats:176-188`

---

## Claim 27: "`devcontainer-config/cc-isolated.sh` (+14 lines)"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:65`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the count at d7a87e99; does not establish the count at the commit that wrote it.

`git diff --numstat` now reports 16 added, 5 removed (net +11) (paraphrased — no quote available because the evidence is command output, Claim 24). Within the cap either way.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:65`, `devcontainer-config/cc-isolated.sh`

---

## Claim 28: "A headless `claude -p` started inside the session gets no flag either; the harness's two keep project settings out by running in a temp directory (§7)."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:76`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the cwd and flags of the two callers; does not establish that a fixture copied into the temp dir holds no `.claude/` of its own (generate-reports relies on `--restricted --safe-mode` there).

`scripts/lite-review.py:167` `with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:` and `:178` `cwd=empty_cwd`; `test/skills/generate-reports.bash:227-228` `claude_args=(-p --system-prompt-file "$SKILL_FILE" --strict-mcp-config --restricted --safe-mode)`, `:249` `temp_dir=$(mktemp -d)`, `:265` `cp -R "$fixture_path"/. "$temp_dir"/`, `:285` `(cd "$temp_dir" && ...`.

**Evidence:** `scripts/lite-review.py:165-181`, `test/skills/generate-reports.bash:74-80`, `test/skills/generate-reports.bash:225-290`

---

## Claim 29: "Tool replaced on the host. The installed copy is hash-checked by `verify_host_tools` before it is sourced; a mismatch refuses every launch, as for the other host tools."

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:84`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers launch/probe/register/trust; does not establish `--list`, which misses it (Claim 20).

For cc-first-open.sh it holds (E4). "As for the other host tools" is not uniform: a changed `cc-push.sh` only warns (`cc-isolated.sh:862-866` `WARNING: $push_err — do not run cc-push ...`) and `cc-verify.sh` is not checked by the launcher at all (E5: launch passed the host-tool check after editing it).

**Evidence:** `devcontainer-config/cc-isolated.sh:752`, `devcontainer-config/cc-isolated.sh:862-866`, `$FC2/probe-list.txt`, `$FC2/probe-list2.txt`

---

## Claim 30: §5 hermetic suite list and the owner's host check (screen prints, `ps` shows `--setting-sources user`, `--trust-config`, relaunch says on and shows none)

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:88-89`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the existence of the named suites and the launcher-side half of the procedure (screen, argv, trust, on line); does not establish the in-container `ps -o args= -C claude` match (process name not checked; needs a live host).

All five named test files exist (`ls` in the worktree). The procedure's hook (anchored at `"$CLAUDE_PROJECT_DIR"`) is acknowledgeable (`cc-first-open.sh:113`), the screen prints for it (E1 test 3), trust records it and the next launch is on (E1 test 4), and the exec argv carries/omits the flag (E2).

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:88-89`, `test/cc-first-open.bats:68-89`, `devcontainer-config/cc-isolated.sh:1018`, `$FC2/bats-first-open.txt`, `$FC2/bats-functions.txt`

---

## Claim 31: "A smoke run of the check against the owner's main checkout ...: 4.4 s, acknowledgeable, digest printed; 464 lines of screen"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:90`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers nothing beyond noting the claim is a past measurement; does not establish that the current code (stricter since cdc29a3d: relative hooks and front-matter marks now refuse) would still find that checkout acknowledgeable.

A historical run (paraphrased — no quote available because no log of the run is in the repo). Needs a re-run against the main checkout with a scratch record dir.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:90`

---

## Claim 32: Decision 2: "the headless half and the launcher's mark go ... the commit after the merge removes it from cc-first-open.sh and cc-isolated.sh"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:113`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers the shipped tree; does not establish history.

`git grep -n 'CC_PROJECT_SETTINGS\|claude_headless_flags' -- devcontainer-config guides test scripts hooks` returns only `test/scripts/board.bats:231`, a negative grep pattern (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `test/scripts/board.bats:231`, `devcontainer-config/cc-first-open.sh:338-361`

---

## Claim 33: Decision 3 premises: "(what Claude Code's hook documentation recommends)" for `"$CLAUDE_PROJECT_DIR"/` or `/workspace/`, and stdio servers "start once from the project root"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:115`
**Type:** Reference / Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** reviewer
**Scope:** Covers nothing about Claude Code itself; the code-side exclusion is Verified in Claim 11.

External documentation and runtime behaviour (paraphrased — no quote available because the subject is outside this repo; the sandbox has no egress). `/workspace/` is this container's mount point, not something Claude Code's docs could recommend; the docs' recommendation is `$CLAUDE_PROJECT_DIR`. Needs the hook docs page and a live stdio-server cwd probe.

**Evidence:** `docs/working/research-2026-12-04-first-open-check-build.md:115`

---

## Claim 34: Pass-2 list A1, A2, A4, A5, A6 (front-matter marks; relative scripts; fo_trust write steps; `--list` glob; FO_CLAUDE narrowed at source), "each new path with a bats case checked to fail against 6f46d46a's cc-first-open.sh"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:117-124`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the HEAD code and E3's failures (tests 2, 9, 14, 17) for those rows; A5's case lives in `test/cc-isolated-functions.bats` and was run only at HEAD (E2).

E3 failures map: A1 → test 17, A2 → test 9, A4 → test 14, A6 → test 2. Code per Claims 8, 10a, 12, 18, 21.

**Evidence:** `$FC2/bats-old.txt`, `$FC2/bats-functions.txt`, `docs/working/research-2026-12-04-first-open-check-build.md:119-124`

---

## Claim 35: A3: "reading the matched files has its own `FO_TIMEOUT` deadline"

**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:121`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer
**Scope:** Covers the matched-file loop only; the post-loop hashing of named scripts is the Incorrect part of Claim 7.

The deadline exists for the matched-file loop but is checked between files only (`cc-first-open.sh:245`); E1 test 12 (two files, slow first) passes and fails on 6f46d46a. Tighter: "a deadline checked before each matched file".

**Evidence:** `devcontainer-config/cc-first-open.sh:242-245`, `test/cc-first-open.bats:206-212`, `$FC2/bats-old.txt`

---

## Claim 36: launch sequence step 3: "Before the note below, the **first-open check** reads the checkout's Claude Code configuration and decides whether the session loads it"

**Location:** `guides/cc-isolated-usage.md:80-83`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Covers order relative to the not-verified-live NOTE; does not establish step 4 timing (also after, Claim 23).

`cc-isolated.sh:927` fo_launch precedes `:962-967` `if ! is_verified_live; then echo "NOTE: blessed config ... has NOT been verified in a live container."`.

**Evidence:** `devcontainer-config/cc-isolated.sh:926-968`

---

## Claim 37: "A headless `claude -p` started inside the session gets no flag of its own. The harness's two keep project settings out by other means: `scripts/lite-review.py` runs in an empty temp directory, and `test/skills/generate-reports.bash` runs in a temp copy of its fixture with `--restricted --safe-mode`."

**Location:** `guides/cc-isolated-usage.md:232-235`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** owner
**Scope:** Same evidence and residual as Claim 28 (inline mode of generate-reports runs in an empty temp dir, not a fixture copy).

`test/skills/generate-reports.bash:246-247` `# Every mode runs in a fresh temp directory: empty for inline, a minimal git repo holding the fixture for repo and tree.`; other quotes in Claim 28.

**Evidence:** `scripts/lite-review.py:165-181`, `test/skills/generate-reports.bash:225-290`

---

## Claim 38: "When settings are on without asking. ... its `CLAUDE.md`, `.claude/CLAUDE.md` and `.claude/rules/` load as before (instruction files and their `@` imports are listed on a screen, never gated)."

**Location:** `guides/cc-isolated-usage.md:237-241`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the parenthetical in this paragraph's case (no configuration); does not dispute that the files load.

In this case no screen is printed: `cc-first-open.sh:341-345` returns after the one `on` line, before `fo_screen` (`:352`). E7 probe A (`CLAUDE.md` with `@~/secret.md`, nothing else) printed only `Project settings: on (no settings file, .mcp.json, skill, subagent, command or workflow).` An owner reading this paragraph expects to see the out-of-checkout import listed and does not. "Never gated" is also wrong for a linked instruction file (`:213-215`, counted and digested; one leaving the checkout is unacknowledgeable, as the guide's own `:283` says). Tighter: "(instruction files and `@` imports are listed on the screen a checkout with configuration gets; a linked one counts as configuration)".

**Evidence:** `guides/cc-isolated-usage.md:237-241`, `devcontainer-config/cc-first-open.sh:213-216`, `devcontainer-config/cc-first-open.sh:338-352`, `$FC2/probe-fo.txt`

---

## Claim 39: "What a launch prints otherwise" (groups, every settings file in full up to 200 lines, digest and command, every string escaped to one line, session starts narrowed)

**Location:** `guides/cc-isolated-usage.md:243-253`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the off-and-complete path; does not cover the check-incomplete path, which prints only the reason (`:347-350`).

`cc-first-open.sh:318-330` the nine `fo_group` titles and the full-file loop with `if (NR <= 200)`; `:353-359` digest and the `--trust-config` line (only when FO_BAD is empty). E1 tests 3, 20, 21 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:314-361`, `test/cc-first-open.bats:68-77`, `test/cc-first-open.bats:319-350`

---

## Claim 40: "Acknowledging" (re-reads and records only on a match; record at `~/.config/claude-devcontainer/projects/<project-id>.first-open`; digest covers path, executable bit and content of settings, .mcp.json, skill, subagent, command, workflow files and every in-checkout script a command names)

**Location:** `guides/cc-isolated-usage.md:255-267`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers fo_trust and fo_rec; the digest also covers linked instruction files and `.claude/` symlinks (unstated, harmless).

`cc-first-open.sh:368` `fo_check "$1" "$2"`, `:376` `if [ "$3" != "$FO_DIGEST" ]; then echo "ERROR: the checkout changed since that screen ..."`; `:193` `printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"`; `:298` `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }`; `cc-isolated.sh:84-90` default `$HOME/.config/claude-devcontainer`. E1 tests 4, 5, 6 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:185-195`, `devcontainer-config/cc-first-open.sh:298`, `devcontainer-config/cc-first-open.sh:365-389`, `test/cc-first-open.bats:79-121`

---

## Claim 41: "What cannot be acknowledged" (allowlist; unanchored hook/helper/status-line scripts; non-command hooks; unmodelled keys; front-matter keys and marks; devices; `@` in a command or `$` in an MCP command/args; a leading assignment; env off the list; a link leaving the checkout)

**Location:** `guides/cc-isolated-usage.md:269-283`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers each listed item against code and E1; front-matter residuals as in Claim 12.

`cc-first-open.sh:37` `FO_INTERP=' bash sh node python3 python '`; `:113` anchoring; `:134-135` non-command hook to BAD; `:143` unknown key; `:174` `*[\$@]*` for MCP argv; `:97` `@`; `:101` assignment; `:141` env list; `:247-248` devices; `:188` leaving the checkout. E1 tests 7-10, 13, 15, 17-19 pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:28-37`, `devcontainer-config/cc-first-open.sh:95-181`, `devcontainer-config/cc-first-open.sh:246-248`, `$FC2/bats-first-open.txt`

---

## Claim 42: "What turns settings off again ... either walk over 60 s or failing, or reading the matched files over another 60 s"

**Location:** `guides/cc-isolated-usage.md:285-290`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the defaults (5000 files, 40 levels, 60 s) and the read deadline; does not establish an upper bound on a launch's check time (none exists, Claim 7).

Defaults match `cc-first-open.sh:23-26`. The read deadline only fires if another matched file remains once it passes (`:245`); a slow last file, or slow hashing of command-named scripts after the loop (`:279`), does not turn settings off (E7 D: 29 s at `FO_TIMEOUT=1`, `err=[]`). Tighter: "or the 60 s read deadline passing before the last matched file".

**Evidence:** `devcontainer-config/cc-first-open.sh:23-26`, `devcontainer-config/cc-first-open.sh:231-245`, `devcontainer-config/cc-first-open.sh:279`, `$FC2/probe-fo.txt`

---

## Claim 43: host-only tools "(`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`, `cc-first-open.sh`) carry `Host-tool-tested:`"

**Location:** `guides/cc-isolated-usage.md:1058`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the gate's pattern; does not establish the gate's known gaps (stated in the guide).

`hooks/live-verify-gate.sh:124` `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'`.

**Evidence:** `hooks/live-verify-gate.sh:23-27`, `hooks/live-verify-gate.sh:124`

---

## Claim 44: error row "A host tool (`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh` or `cc-first-open.sh`) changed since the last bless ... `--list` shows which entry points refuse."

**Location:** `guides/cc-isolated-usage.md:1169`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers which tool changes raise this refusal and what `--list` shows; does not cover the manifest-level causes in the same row (unchanged, correct).

The refusal checks only `cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh` (`cc-isolated.sh:752`). A changed `cc-push.sh` gives the next row's WARNING instead (`:862-866`), and a changed `cc-verify.sh` gives nothing (E5: the launch went past the host-tool check to `is not inside a git repository`). The row before this branch named `cc-exit-scan.sh` or `cc-gitdir.sh`, which was right; cdc29a3d widened it. And for `cc-first-open.sh`, `--list` says the tools match the bless (Claim 20, E4). Tighter: "(`cc-exit-scan.sh`, `cc-gitdir.sh` or `cc-first-open.sh`)", plus fixing `--list`.

**Evidence:** `guides/cc-isolated-usage.md:1169-1170`, `devcontainer-config/cc-isolated.sh:752`, `devcontainer-config/cc-isolated.sh:862-866`, `$FC2/probe-list.txt`, `$FC2/probe-list2.txt`

---

## Claim 45: test names in `test/cc-first-open.bats` (all but the one in Claim 46) match what each asserts

**Location:** `test/cc-first-open.bats:57-334`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers names against assertions for tests 1-9, 11-21; does not establish coverage of the "not read further" path (Claim 51).

Each name was read against its body (paraphrased — no quote available because the claim spans 20 test bodies; read in full at `test/cc-first-open.bats:1-351`). E.g. `:214` "a link to a device is never read: the check finishes and settings stay off" runs under `timeout 20` and greps `(not a regular file)` and `Project settings: OFF`; `:227` asserts `trc -eq 1`, `ERROR: could not write`, no record. All 21 pass (E1).

**Evidence:** `test/cc-first-open.bats:1-351`, `$FC2/bats-first-open.txt`

---

## Claim 46: "a stdio MCP server with an in-checkout script is digested; one that fetches is not acknowledgeable"

**Location:** `test/cc-first-open.bats:176`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers the name against the body.

The body's remote server (`url: "https://mcp.example"`), listed in the "Fetched from outside" group, is acknowledgeable (`:184` `run ! grep -q 'Cannot be acknowledged' "$OUT"`); the refused case is `uvx` (`:185-187`). Tighter: "...; one run by a package fetcher (uvx) is not acknowledgeable, a remote one is listed as fetched".

**Evidence:** `test/cc-first-open.bats:176-188`

---

## Claim 47: new cases and comments in `test/cc-isolated-functions.bats` ("--list with only first-open acknowledgements ... reports no projects, cleanly"; "no project configuration ... claude starts with no --setting-sources"; "the host list is exactly the five tools below")

**Location:** `test/cc-isolated-functions.bats:1460`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** maintainer
**Scope:** Covers `:1020-1029`, `:1460-1468`, `:1569-1572`; Claim 48 covers `:1589`.

`:1466-1467` `[[ "$output" == *"No projects registered"* ]]` / `[[ "$output" != *"No such file"* ]]`; `:1571-1572` `grep -q '^devcontainer exec .* claude$'` / `run ! grep -q -- '--setting-sources'`; `:1029` the five-name string. E2 passes.

**Evidence:** `test/cc-isolated-functions.bats:1017-1033`, `test/cc-isolated-functions.bats:1460-1468`, `test/cc-isolated-functions.bats:1569-1573`, `$FC2/bats-functions.txt`

---

## Claim 48: "The check runs before the container starts: its screen precedes `up` in the output."

**Location:** `test/cc-isolated-functions.bats:1589`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainer
**Scope:** Covers the assertion's proxy; the code order itself is Verified in Claim 23.

The assertion checks the self-probe line, not `up`: `:1590` `[[ "${output%%Project settings: OFF*}" != *"Boundary self-probe passed"* ]]`. The probe runs after `up` (`cc-isolated.sh:979-1000`), so the proxy implies the order but does not test `up` directly.

**Evidence:** `test/cc-isolated-functions.bats:1575-1591`, `devcontainer-config/cc-isolated.sh:979-1000`

---

## Claim 49: cdc29a3d: "the reads after the walks have their own FO_TIMEOUT deadline"

**Location:** `commits.txt:166-167` (commit cdc29a3d)
**Type:** Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer (history)
**Scope:** Same as Claim 7; history, cannot be edited — the fix belongs in the code or comment.

E7 D (29 s at `FO_TIMEOUT=1`, no FO_ERR); `cc-first-open.sh:279` hashes named scripts outside the deadline.

**Evidence:** `devcontainer-config/cc-first-open.sh:242-279`, `$FC2/probe-fo.txt`

---

## Claim 50: cdc29a3d: "Header comment, launch line, guide, research doc, test names and the host-tool prose lists corrected."

**Location:** `commits.txt:172-173` (commit cdc29a3d)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** reviewer (history)
**Scope:** Covers the "host-tool prose lists" part; the other corrections are covered by Claims 3, 5, 38, 45.

The guide's error row that cdc29a3d rewrote now names `cc-push.sh` and `cc-verify.sh` as causes of a refusal they do not trigger (Claim 44, E5).

**Evidence:** `guides/cc-isolated-usage.md:1169`, `$FC2/probe-list2.txt`

---

## Claim 51: cdc29a3d: "Each new path has a bats case that fails against 6f46d46a's cc-first-open.sh."

**Location:** `commits.txt:175-176` (commit cdc29a3d)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** reviewer (history)
**Scope:** Covers the cc-first-open.bats cases; the `--list` case (cc-isolated.sh) was not run against old code.

E3: tests 2, 9, 12, 13, 14, 17 fail against 6f46d46a (test 1 fails on changed on-line wording). No case isolates "a rejected settings file or skill is not read further": test 19 (a settings link leaving the checkout) passes on old code too (E3 `ok 19`).

**Evidence:** `$FC2/bats-old.txt`, `test/cc-first-open.bats:307-317`

---

## Claim 52: cdc29a3d: "Targeted suites: 418 of 418 pass."

**Location:** `commits.txt:176` (commit cdc29a3d)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** reviewer (history)
**Scope:** Not re-run in full; E1 and a filtered E2 pass at d7a87e99.

The suite set is not named in the message (paraphrased — no quote available because the claim names a count, not suites). Needs the exact suite list.

**Evidence:** `$FC2/bats-first-open.txt`, `$FC2/bats-functions.txt`

---

## Claim 53: cdc29a3d Live-verified trailer: "run cc-isolated --list with a .first-open record present and no profile: it prints "No projects registered""

**Location:** `commits.txt:178` (commit cdc29a3d)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** owner
**Scope:** Covers the hermetic equivalent; the host run remains the owner's.

E2's `--list` test (Claim 21).

**Evidence:** `test/cc-isolated-functions.bats:1460-1468`, `$FC2/bats-functions.txt`

---

## Claim 54: 6f46d46a: "The guide says the two remaining headless claude -p calls run in an empty temp directory, where no project settings load."

**Location:** `commits.txt:137-139` (commit 6f46d46a)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer (history)
**Scope:** History, cannot be edited; noted only.

The guide now says `generate-reports.bash` runs "in a temp copy of its fixture with `--restricted --safe-mode`" (`guides/cc-isolated-usage.md:234-235`), which matches the code (Claim 28).

**Evidence:** `guides/cc-isolated-usage.md:232-235`

---

## Claim 55: pre-merge commits naming `claude_headless_flags` / `CC_PROJECT_SETTINGS` (6f7abbc8, 68688864 "Acknowledged launches carry --remote-env CC_PROJECT_SETTINGS=on", 9d40f980, 5e8ebccb)

**Location:** `commits.txt:11-75` (commits before b9602221)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** reviewer (history)
**Scope:** History made stale by the merge b9602221 and 6f46d46a; noted per the brief, not re-litigated.

No shipped file reads either name (Claim 32).

**Evidence:** `test/scripts/board.bats:231`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7** (`devcontainer-config/cc-first-open.sh:26`): FO_TIMEOUT does not bound "the reads after" the walk — the deadline is checked only between matched files, and command-named scripts are hashed after the loop with no deadline (29 s at FO_TIMEOUT=1 on a 3 GiB sparse script, no FO_ERR).
- **Claim 20** (`devcontainer-config/cc-isolated.sh:531-536`): `--list` checks only cc-exit-scan.sh/cc-gitdir.sh (and cc-push.sh), so a changed cc-first-open.sh prints "Host tools — match the bless (... cc-first-open.sh)" while every launch refuses; add cc-first-open.sh to `lerr`.
- **Claim 38** (`guides/cc-isolated-usage.md:237-241`): in the on-without-asking case no screen is printed, so instruction files and `@` imports are not listed; and linked instruction files are gated.
- **Claim 44** (`guides/cc-isolated-usage.md:1169`): cc-push.sh (warns) and cc-verify.sh (unchecked) do not trigger this refusal; "`--list` shows which entry points refuse" is false for cc-first-open.sh.
- **Claim 49** (commit cdc29a3d): same as Claim 7 (history; fix in code/comment).
- **Claim 50** (commit cdc29a3d): "host-tool prose lists corrected" introduced the Claim 44 error (history).

### Stale
- **Claim 16** (`devcontainer-config/cc-first-open.sh:260`): "(a linked directory the walk does not enter)" is unreachable since `fo_rec ... || continue`; such links now show "(not a regular file)".
- **Claim 27** (`docs/working/research-2026-12-04-first-open-check-build.md:65`): "+14 lines" — now 16 added / 5 removed.
- **Claim 54** (commit 6f46d46a): headless sentence superseded by the guide's current, accurate one (history).
- **Claim 55** (commits 6f7abbc8, 68688864, 9d40f980, 5e8ebccb): name the removed helper/mark (history; noted, not re-litigated).

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-first-open.sh:15-17`): a linked or non-regular instruction file, and any `.claude/` symlink, also count as configuration.
- **Claim 5** (`devcontainer-config/cc-first-open.sh:20`): listed only on the off screen; linked ones are gated.
- **Claim 10c** (`devcontainer-config/cc-first-open.sh:113`): "a relative path" reason is printed for an absolute interpreter or an option before the script too.
- **Claim 25** (`docs/working/research-2026-12-04-first-open-check-build.md:57`): the walk enters `.claude/worktrees/`; nested configs and symlinks there are digested/counted.
- **Claim 29** (`docs/working/research-2026-12-04-first-open-check-build.md:84`): "as for the other host tools" — cc-push only warns, cc-verify is not checked; `--list` misses cc-first-open.sh.
- **Claim 35** (`docs/working/research-2026-12-04-first-open-check-build.md:121`): the read deadline is checked between files only.
- **Claim 42** (`guides/cc-isolated-usage.md:285-290`): "reading the matched files over another 60 s" turns settings off only if a file remains after the deadline; named-script hashing is unbounded.
- **Claim 46** (`test/cc-first-open.bats:176`): the remote (fetched) server in the body is acknowledgeable; the refused one is `uvx`.
- **Claim 48** (`test/cc-isolated-functions.bats:1589`): assertion uses the self-probe line as a proxy for `up`.
- **Claim 51** (commit cdc29a3d): no case fails on old code for "a rejected settings file or skill is not read further".

### Unverifiable
- **Claim 10b** (`devcontainer-config/cc-first-open.sh:110`): Claude Code's hook cwd — needs a live hook printing `pwd` after a `cd`.
- **Claim 31** (`docs/working/research-2026-12-04-first-open-check-build.md:90`): past smoke-run figures — needs a re-run (likely changed since cdc29a3d made the check stricter).
- **Claim 33** (`docs/working/research-2026-12-04-first-open-check-build.md:115`): Claude Code docs/stdio cwd premises — needs the docs and a live probe; `/workspace/` cannot be a docs recommendation.
- **Claim 52** (commit cdc29a3d): "418 of 418" — suite list not named.

## Goal-Alignment Note

The PR's goal is that a foreign checkout's Claude Code configuration never loads unread, and that the owner is told accurately what loads and why. None of the findings opens a fail-open route: every Incorrect claim either overstates a bound (Claim 7: a hostile checkout can stall the launch arbitrarily long by naming a huge sparse in-checkout script, but settings stay off until acknowledged) or misinforms the owner in a way that matters for the goal's second half — `--list` reporting a tampered `cc-first-open.sh` as matching the bless (Claim 20) undermines the one review command the refusal row points the owner to, and the guide's error row (Claim 44) and on-without-asking paragraph (Claim 38) tell the owner they will see things (a refusal for cc-push/cc-verify; a listing of out-of-checkout `@` imports) that do not happen. Claim 20 is a behaviour fix in `cc-isolated.sh` (one argument; within the size cap); the rest are text fixes. The pass-2 fixes the brief asked to confirm hold (Claims 8, 10a, 12, 14, 18, 21, 34), with one new staleness they introduced (Claim 16).
