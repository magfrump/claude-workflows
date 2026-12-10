Commit: 63b878a1

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-wiring (branch feat/first-open-wiring)
**Scope:** Full branch diff `refs/heads/main...63b878a1` (merge base 0eff7593), excluding docs/reviews/. Covered: the comments in devcontainer-config/cc-first-open.sh, cc-isolated.sh and install.sh; hooks/live-verify-gate.sh; the test-header comments; guides/cc-isolated-usage.md; guides/devcontainer-setup.md; docs/working/research-2026-12-09-first-open-wiring.md; and the three branch commit messages (2dbe0ada, 04852f1b, 63b878a1). I gave extra attention to `git diff 04852f1b 63b878a1`.
**Checked:** 2026-12-10
**Replication:** k=3 (replicate r1)
**Total claims checked:** 37
**Summary:** 26 verified, 4 mostly accurate, 3 stale, 1 incorrect, 3 unverifiable

Execution sandbox: I read files at 63b878a1 from an extract made with `git archive 63b878a1 | tar -x`. The extract is at /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1 (called `$S` below). Every probe ran under `timeout` with PATH shims for git, npm, python3, claude, curl, gh, wget, devcontainer and docker. No shim was called. Captured output is in /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/ (called `L/` below). The probe scripts are /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1-probe1.sh to fc3r1-probe4.sh. Probe fixtures use AGENTS.md and .mcp.json in place of CLAUDE.md and settings files because the session's write guard blocks those names. AGENTS.md takes the same case arm as CLAUDE.md (cc-first-open.sh:288,291). The pattern log docs/reviews/hallucination-patterns.md was read. No claim matches a logged pattern, though the size and attribution claims were checked with its "measured value quoted from a combined count" class in mind.

---

## Claim 1: "it reads the checkout with plain file reads, find and jq (no git, no project code, no file's contents outside the checkout)"

**Location:** `devcontainer-config/cc-first-open.sh:6-7` (also `guides/cc-isolated-usage.md:253-254`: "reads no file's contents outside the checkout")
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every read site reachable from fo_launch, tested with links to outside files that carry markers. The tested arms are .gitmodules, .lfsconfig, .gitattributes, AGENTS.md, .claude/rules, skills, agents, workflows and .mcp.json, and no project tool was run. It does not establish the absence of a race between fo_rec's `readlink -f` and the later read (TOCTOU), and does not cover `stat -L` metadata reads of outside targets (`cc-first-open.sh:275`), which read no contents.

Every content read is gated on a path that resolves inside the checkout. `fo_tree` returns before reading when `fo_rec` refuses: `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || return 0` (`cc-first-open.sh:234`; the enclosing fo_tree continues to :241 and was read). `fo_rec` refuses outside targets: `case "$r" in "$FO_WSR"/*) ;; *) FO_BAD+=("$1 (a link or path leaving the checkout)"); return 1 ;; esac` (`cc-first-open.sh:181`). The advisory and import greps read `"$(fo_own "$p")"`, and fo_own returns /dev/null for an outside target: `fo_own() { local r; r="$(readlink -f -- "$FO_WS/$1")" && [[ "$r" == "$FO_WSR"/* ]] || r=/dev/null; printf '%s\n' "$r"; }` (`cc-first-open.sh:216`). Executed: probe1 linked 10 checkout paths to outside files that each held a `MARK_*` string. The output held no marker, and 6 "leaving the checkout" rows were printed. The bats suite's teardown fails any test that calls a git, npm, python3 or claude shim, and all 55 cc-first-open tests passed.

Command: `timeout 120 bash ../fc3r1-probe1.sh "$S" "$W"`. Cwd: `$S`. Exit 0. Time: 2026-12-10T08:03:20Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:181`, `devcontainer-config/cc-first-open.sh:216`, `devcontainer-config/cc-first-open.sh:232-241`, `devcontainer-config/cc-first-open.sh:291-298`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe1.out, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/bats-small.txt

---

## Claim 2: "What counts, is listed or cannot be acknowledged is the code's, not restated here: fo_scan's walk and case arms, fo_tree, fo_variant, fo_jq and fo_cmd."

**Location:** `devcontainer-config/cc-first-open.sh:11-12`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named function exists and that the other deciders (fo_prog, fo_target, fo_rec, fo_frontmatter_runs, fo_linked) are reached only through the named ones. It does not establish that the list names every helper that decides acknowledgeability. The pointer is to entry points, not an exhaustive list.

The named functions are defined at `fo_cmd() {` (:86), `fo_jq() {` (:112), `fo_variant() {` (:220), `fo_tree() {` (:232) and `fo_scan() {` (:244). `fo_prog` is called from fo_cmd (`fo_prog "$1" "$2" "$3" "${out[@]}"`, :107) and from fo_jq (:168). fo_frontmatter_runs and fo_rec are called from fo_tree (:234, :238).

**Evidence:** `devcontainer-config/cc-first-open.sh:86-108`, `devcontainer-config/cc-first-open.sh:112-174`, `devcontainer-config/cc-first-open.sh:220-241`, `devcontainer-config/cc-first-open.sh:244-312`

---

## Claim 3: "counted, and digested unless fo_rec refuses it (a link leaving the checkout, not a file); refused when a name in it is spelled another way or is non-ASCII, or its front matter names hooks or mcpServers; listed if it is a workflow or holds a shell line."

**Location:** `devcontainer-config/cc-first-open.sh:228-231` (changed in 63b878a1)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_tree's refusal conditions for non-ASCII and case-variant names at depth 1 and deeper below a `.claude/`, plus its counting, digesting and listing branches. It does not establish front-matter matcher coverage, which is settled in override rows.

A non-ASCII name is refused only in the segment directly after a `.claude/`, which is where a configuration name stands. One elsewhere in the path is counted, digested and acknowledgeable. The test is `if [[ "/${p,,}" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] || fo_variant "$p"; then` (`cc-first-open.sh:235`). Here `*([!/])` cannot cross a `/`, so only the first segment after `.claude/` is tested. Executed, probe4:
- `.claude/café/x.md` printed `bad=1` with "another case or spelling ... or a non-ASCII name where one stands".
- `.claude/skills/café/SKILL.md`, `.claude/hooks/café.sh` and `.claude/skills/s/ünïcode.md` each printed `bad=0 ack=1`: counted, digested, and the acknowledge command printed.
- `.claude/skills/Sub/SKILL.md` also gave `bad=0`, which is correct because `Sub` is not a configuration name.

The existing bats case asserts the same split (`run ! grep -Eq '(agents/a|docs/caf.*)\.md \(another' "$OUT"`, `test/cc-first-open.bats:244`). The 04852f1b text said "a configuration name in it". The 63b878a1 rewrite dropped "configuration", so the natural reading now covers any non-ASCII name in the path. Precise version: "refused when a configuration name in it (the segment after a .claude/, or .mcp.json) is spelled another way or is non-ASCII". The guide already uses this form: "a non-ASCII name where one stands" (`guides/cc-isolated-usage.md:291`).

Command: `timeout 60 bash ../fc3r1-probe4.sh "$S" "$W"`. Cwd: `$S`. Exit 0. Time: 2026-12-10T08:04:44Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:228-241`, `test/cc-first-open.bats:244`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe4.out

---

## Claim 4: "Listed names count (fo_tree) in a configuration tree of any case, and under a .claude/ but for its rules and CLAUDE.md and a nested checkout's other files (below .claude/worktrees/NAME/, outside any .claude/ in it)."

**Location:** `devcontainer-config/cc-first-open.sh:286-287` (changed in 63b878a1)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the routing of instruction and advisory names among fo_tree, listing and no-count, at the top level and in a nested checkout. It does not establish routing at nested paths other than `worktrees/NAME/` (a residual stated in the research doc).

The guard is in `cc-first-open.sh:289-290`: `if [[ "/${p,,}" == */.claude/@(skills|agents|commands|workflows)/* ]] || { [[ "/$p" == */.claude/* && "/$p" != */.claude/@(rules/*|CLAUDE.md) ]] && [[ "/$p" != */.claude/worktrees/*/* || "/${p,,}" == */.claude/worktrees/*/.claude/* ]]; }; then fo_tree "$p"; continue; fi ;;&`. Probe1 results:
- `.claude/foo/AGENTS.md`: counted (nconf=1).
- `.claude/rules/sub/AGENTS.md`: not counted (nconf=0).
- `.claude/skills/s/AGENTS.md`: counted.
- Nested `.claude/worktrees/w/node_modules/p/AGENTS.md`: not counted.
- Nested `.claude/worktrees/w/.claude/foo/AGENTS.md`: counted.
- Nested `.claude/worktrees/w/.claude/rules/r.md`: not counted.

The case-variant tree case (`.Claude/skills/a/CLAUDE.md`) is asserted by `test/cc-first-open.bats:254-256`, which passed.

Command: as in Claim 1. Exit 0. Time: 2026-12-10T08:03:20Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:286-291`, `test/cc-first-open.bats:247-256`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe1.out

---

## Claim 5: "cc-isolated --trust-config DIGEST [WS] — load WS's own Claude Code settings from the next launch, after reading the first-open check a launch prints"

**Location:** `devcontainer-config/cc-isolated.sh:22-24` (also the `guides/cc-isolated-usage.md:30` command-table row)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers parse, record and the widened next launch through the stubbed devcontainer CLI. It does not establish what Claude Code itself loads (Claim 22).

The parse arm sets `action="trust"; fo_digest="$2"; shift 2` (`cc-isolated.sh:807`), and dispatch runs `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` (`cc-isolated.sh:890`). Executed: bats test 112, "--trust-config parses its digest, records it with no container, and the next launch starts claude widened", passed. It asserts `grep -q '^devcontainer exec .* claude$' "$DC_LOG"` after acknowledging.

Command: `PATH="$S/stub:$PATH" timeout 900 bats --jobs 6 test/cc-isolated-functions.bats`. Cwd: `$S`. Exit 0 (211/211). Time: 2026-12-10T07:59:29Z.

**Evidence:** `devcontainer-config/cc-isolated.sh:803-807`, `devcontainer-config/cc-isolated.sh:890`, `test/cc-isolated-functions.bats:1609-1638`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/bats-launcher.txt

---

## Claim 6: "a --trust-config value that is not 64 hex digits [is bad usage, exit 2] ... a usage error raised while parsing, before main's first refusal ... Values are printed with %q"

**Location:** `devcontainer-config/cc-isolated.sh:27-30`, `devcontainer-config/cc-isolated.sh:771-774` (also 63b878a1's message: "--trust-config tests the full 64-hex shape at parse and names the value")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers too-short, too-long, uppercase, non-hex and '#' values at the launcher. It does not establish behaviour after `--`, where `--trust-config` is read as a workspace word, as documented.

The check is `[[ "$2" =~ ^[0-9a-f]{64}$ ]] || arg_usage_error "$(printf -- '--trust-config needs the 64-hex digest a launch printed, not %q.' "$2")"` (`cc-isolated.sh:806`), and `arg_usage_error` ends with `exit 2` (`cc-isolated.sh:780`). Results:
- `abc`, 63 × `a` and 64 × `A` all exit 2.
- `x y$(id)` printed as `not x\ y\$\(id\).`
- `#note` gives the pasted-comment error, exit 2.

The parse runs before the host-tool refusal at `cc-isolated.sh:843`.

Commands: `HOME=$S/home PATH=$S/stub:$PATH timeout 20 bash devcontainer-config/cc-isolated.sh --trust-config <v> "$S"`. Cwd: `$S`. Exit 2 for each value. Time: 2026-12-10T07:57:34Z-07:57:38Z.

**Evidence:** `devcontainer-config/cc-isolated.sh:775-781`, `devcontainer-config/cc-isolated.sh:803-807`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/parse.txt, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/parse-exit.txt

---

## Claim 7: "the launcher refuses on the three files it runs or sources (and only warns on cc-push); cc-push refuses on itself and cc-gitdir.sh"

**Location:** `devcontainer-config/cc-isolated.sh:521-523`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file lists passed to verify_host_tools in `--list`. It does not establish cc-push.sh's own call, which was not reread here beyond the `perr` line.

`lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)" || true` and `perr="$(verify_host_tools "$cfg_real" cc-push.sh cc-gitdir.sh)" || true` (`cc-isolated.sh:531-532`).

**Evidence:** `devcontainer-config/cc-isolated.sh:521-532`

---

## Claim 8: "It, the cc-gitdir.sh it sources and the first-open check (cc-first-open.sh) are host tools, checked against host-tools.sha256 first ... When the check fails neither is loaded"

**Location:** `devcontainer-config/cc-isolated.sh:743-748`. The same claim appears in the `guides/cc-isolated-usage.md:1181` troubleshooting row ("the launcher sources neither the scan nor the first-open check") and in `guides/devcontainer-setup.md:306-307` ("The launcher checks `cc-exit-scan.sh`, `cc-gitdir.sh` and `cc-first-open.sh`. When any has changed it refuses every action except `--bless` and `--list`").
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers top-level sourcing and the refusal gate. It does not establish the message text of the refusal under a cc-first-open.sh mismatch, which the research doc says is untested by message.

```bash
# devcontainer-config/cc-isolated.sh:752-759
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then
  source "$CC_ISOLATED_DIR/cc-exit-scan.sh"
  source "$CC_ISOLATED_DIR/cc-first-open.sh"
else
  HOST_TOOLS_ERR="${HOST_TOOLS_ERR:-host-tool check failed}"
fi
```
(The shellcheck lines are omitted.) The refusal is `if [ -n "$HOST_TOOLS_ERR" ] && [ "$action" != "bless" ] && [ "$action" != "list" ]; then echo "ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge:"` (`cc-isolated.sh:843-844`).

**Evidence:** `devcontainer-config/cc-isolated.sh:743-759`, `devcontainer-config/cc-isolated.sh:843-861`

---

## Claim 9: "errexit off, as for fo_trust; FO_CLAUDE stays narrowed", and 63b878a1: "fo_launch runs with errexit off, as fo_trust does, so a failure inside the check leaves settings off instead of ending the launch silently"

**Location:** `devcontainer-config/cc-isolated.sh:930`; commit 63b878a1 message
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a mktemp failure inside fo_scan under the script's `set -euo pipefail`, in the branch's call form and in 04852f1b's. It does not establish that every possible failure inside the check fails closed now that errexit is off. A failure that leaves FO_DIGEST empty while an empty record file exists would satisfy `cc-first-open.sh:337`; I judged that unreachable without two coincident faults and did not test it.

The call is `if [ "$action" = "launch" ]; then fo_launch "$ws" "$pid" || true; fi` (`cc-isolated.sh:930`). FO_CLAUDE is narrowed first and widened only on `FO_STATE = on` (`cc-first-open.sh:366-369`). Executed in probe2, as a top-level `set -euo pipefail` script with `TMPDIR` pointing to a missing directory:
- The new form printed "Project settings: OFF for this session (check incomplete: the walk could not read every path: )", then reached the next line with `FO_CLAUDE=[--setting-sources user]`, exit 0.
- The old form (`[ "$action" != "launch" ] || fo_launch ...`) ended at the failure with exit 1. Its only output was mktemp's own error, with no first-open message.

Commands: `timeout 60 bash ../fc3r1-probe2.sh "$S" "$W" new|old`. Cwd: `$S`. Exits: new 0, old 1. Time: 2026-12-10T08:03:36Z.

**Evidence:** `devcontainer-config/cc-isolated.sh:929-930`, `devcontainer-config/cc-first-open.sh:328-339`, `devcontainer-config/cc-first-open.sh:365-388`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe2-new.out, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe2-old.out

---

## Claim 10: "projects/ holds per-project egress registrations (and first-open acknowledgements, not hashed)"

**Location:** `devcontainer-config/install.sh:581-582`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the boundary manifest's projects/ glob. It does not establish anything about host-tools.sha256, which lists only host_tool_files.

`for f in projects/*.profile; do [ ! -e "$f" ] || echo "$f"; done | LC_ALL=C sort` (`cc-isolated.sh:160`) is the only projects/ entry in `enforcement_files`. The record is written as `$(projects_dir)/$1.first-open` (`cc-first-open.sh:325`).

**Evidence:** `devcontainer-config/cc-isolated.sh:144-166`, `devcontainer-config/cc-first-open.sh:325`

---

## Claim 11: "fo_launch runs in main() for the launch action only, after the dc array and before the baseline and devcontainer up; "${FO_CLAUDE[@]}" is on the one claude exec; fo_trust is called left of || (|| trc=$?)"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers call positions in main(). It does not establish the order of output, which bats test 111 asserts ("its screen precedes the self-probe").

The dc array ends at `cc-isolated.sh:927`, fo_launch is at :930, and `devcontainer up` is at :977/:982. The exec is `devcontainer exec "${dc[@]}" claude ${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"} || rc=$?` (:1021), and the trust call is at :890.

**Evidence:** `devcontainer-config/cc-isolated.sh:890`, `devcontainer-config/cc-isolated.sh:925-982`, `devcontainer-config/cc-isolated.sh:1021`

---

## Claim 12: "Header (A5, A24): a pointer to fo_scan's walk and case arms, fo_tree and fo_jq"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:35`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function list the pointer names. It does not establish anything about the decision rationale.

63b878a1 changed the header to "fo_scan's walk and case arms, fo_tree, fo_variant, fo_jq and fo_cmd" (`cc-first-open.sh:12`). The pass-2 note at :108 says "the header pointer" was fixed but does not name the two additions. The precise version should list fo_variant and fo_cmd.

**Evidence:** `devcontainer-config/cc-first-open.sh:11-12`, `docs/working/research-2026-12-09-first-open-wiring.md:108`

---

## Claim 13: "`install.sh` stays at 1513 lines (one line changed)."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:37`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers install.sh's length and the branch's numstat at each commit. It does not establish anything about the S8 reasoning.

install.sh was 1513 lines at 2dbe0ada and 04852f1b. At 63b878a1 it is 1514, and `git diff --numstat refs/heads/main...63b878a1 -- devcontainer-config/install.sh` gives `3 2`. The PAYLOAD line was changed and the projects/ comment grew from one line to two. Unlike cc-isolated.sh, the pass-2 note at :108 does not update this figure.

Command: the line-count and numstat loop captured in sizes.txt. Cwd: /workspace/.worktrees/wt-2026-12-09-first-open-wiring. Exit 0. Time: 2026-12-10T08:06:36Z.

**Evidence:** `devcontainer-config/install.sh:581-582`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/sizes.txt

---

## Claim 14: Size figures: "1024 to 1035", "412 lines (398 before)", "Size: 324 changed code lines", "(1037)", "344 changed code lines ... the tool is 414 lines", "379 changed code lines; cc-isolated.sh 1038 lines", "cc-first-open.sh is 416 lines"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:37-38`, `:69`, `:77`, `:102`, `:104`, `:108`. The same figures appear in commit 2dbe0ada ("grows 11 lines") and commit 63b878a1 ("379 changed code lines").
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each figure at the commit it describes, using pr-prep step 1a's pathspec against 0eff7593. It does not establish the attribution in :108's parenthesis (Claim 15).

sizes.txt records:
- 0eff7593: 398 / 1024 / 1513 lines.
- 2dbe0ada: 412 / 1035, step 1a count 324.
- 04852f1b: 414 / 1037, count 344.
- 63b878a1: 416 / 1038, count 379.

Command: `git show <c>:devcontainer-config/<f> | wc -l` and `git diff --numstat 0eff7593...<c> -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk ...`. Cwd: the worktree. Exit 0. Time: 2026-12-10T08:06:36Z.

**Evidence:** /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/sizes.txt

---

## Claim 15: "`cc-isolated.sh` 1038 lines (one more, the errexit change, within the S8 reason)"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:108`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which hunk of 63b878a1 added cc-isolated.sh's one net line. It does not establish anything about the S8 judgement itself.

The errexit change replaced one line with one line (`@@ -929 +930 @@`). The added line is the `--trust-config` parse hunk (`@@ -805 +805,2 @@`): the one-line `case` became `case "$2" in \#*) pasted_note_error "$2" "a digest" ;; esac` plus the new `[[ "$2" =~ ^[0-9a-f]{64}$ ]] || arg_usage_error ...` line (`cc-isolated.sh:805-806`). The other three hunks are 2→2, 3→3 and 2→2. The count (1038) is right. The precise version: "one more, the 64-hex parse check". This is not a fabrication of a symbol, so it is not a hallucination-log entry.

Command: `git diff -U0 04852f1b 63b878a1 -- devcontainer-config/cc-isolated.sh | grep '^@@'`, captured in sizes.txt. Exit 0. Time: 2026-12-10T08:06:36Z.

**Evidence:** `devcontainer-config/cc-isolated.sh:805-806`, `devcontainer-config/cc-isolated.sh:930`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/sizes.txt

---

## Claim 16: "the nested checkout's `.claude/` and `.mcp.json` are still walked, including when `.claude` itself is a link"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:48`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a nested `.claude` that is a link to a directory, and a nested `.mcp.json`. It does not establish a nested `.claude` link to a regular file, which was not tried.

A `.claude` link is found by the walk (`-o \( -iname .claude -type l \)`, `cc-first-open.sh:252`), but find does not follow it, so what lies behind it is not walked. It reaches `*/.claude|*/.claude/*) fo_tree "$p" ;;` (:301), and fo_rec refuses it. Probe1 printed `.claude/worktrees/w/.claude (a link or path leaving the checkout)` with `bad=1 ack=0`; a link to an in-checkout directory hits `FO_BAD+=("$1 (not a regular file)")` (:182) instead. The conclusion (it counts and keeps settings off) holds. Precise version: "is counted and cannot be acknowledged when `.claude` itself is a link (its target is not walked)". A nested `.mcp.json` was counted (nconf=1).

Command: as Claim 1. Exit 0. Time: 2026-12-10T08:03:20Z.

**Evidence:** `devcontainer-config/cc-first-open.sh:181-182`, `devcontainer-config/cc-first-open.sh:252`, `devcontainer-config/cc-first-open.sh:301`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe1.out

---

## Claim 17: "a value that is a pasted note or not hex is refused with exit 2 at parse time, and one that is not 64 hex digits by fo_trust before its check, both tested."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:50`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where a malformed digest is refused when it comes through the launcher, and what the tests assert. It does not establish anything about fo_trust's guard as a library function, which still exists and is tested.

Since 63b878a1 the parse rejects every value that is not `^[0-9a-f]{64}$` (Claim 6: 63 × `a` exits 2 at parse). So through the launcher, fo_trust's own `[[ "$3" =~ ^[0-9a-f]{64}$ ]] || { ... return 2; }` (`cc-first-open.sh:394`) is never the one that refuses. Neither test uses a hex value of the wrong length. The launcher case passes `nothex` (`test/cc-isolated-functions.bats:1621`), and the direct case passes `"not-a-digest"` (`test/cc-first-open.bats:98`). The pass-2 note at :108 records the parse change but this line was not updated. Precise version: "any value not 64 lowercase hex digits is refused with exit 2 at parse; fo_trust keeps the same check for direct callers".

**Evidence:** `devcontainer-config/cc-isolated.sh:806`, `devcontainer-config/cc-first-open.sh:394`, `test/cc-isolated-functions.bats:1619-1628`, `test/cc-first-open.bats:98-99`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/parse-exit.txt

---

## Claim 18: "Wiring from facc8648, applied as is (the guide section and the launcher tests were edited afterwards, items 2 and 5)"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the files item 1 lists, comparing facc8648's diff against 22e0d3bb with 2dbe0ada's diff against 0eff7593. It does not establish context-line equivalence, since only +/- lines were compared.

The diff-of-diffs gives 0 differing lines for cc-isolated.sh, install.sh, hooks/live-verify-gate.sh, test/cc-verify.bats and test/install-host.bats. It gives 18 for guides/cc-isolated-usage.md (the decision-1 and case-rule text) and 26 for test/cc-isolated-functions.bats (the new `--trust-config` case).

Command: the diff-of-diffs loop. Cwd: the worktree. Exit 0. Time: 2026-12-10T08:06:40Z.

**Evidence:** /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/facc-vs-2dbe.txt

---

## Claim 19: "(performance pass 2 #1: 52 s at 4,800 such files, where main fails outright)" and "(5.8 s on a 457k-entry tree; performance pass 2 #2)"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:66`, `:68`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the cited pass-2 rows carry these figures. It does not establish the timings themselves, which I did not re-measure.

`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md:16` reads "52 s at 4,800 files (main fails the same fixture)" (row P2-C3, perf #1). `:17` reads "5.8 s on a 457k-entry tree" (row P2-C4, perf #2).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md:16-17`

---

## Claim 20: "`cc-first-open.sh` is 416 lines, past the 400 the 2026-12-09 override row C10 names as its revisit trigger" and "A revert of this unit leaves `projects/*.first-open` on the host, which main's `--list` misreads"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:69-70`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the override row's trigger and main's `--list` branch. It does not establish main's exact output, which I did not run.

Override row (`docs/reviews/override-log.md:1116`, 2026-12-09, rubric C10): "Revisit if a later fix would push the tool past 400." Main's `--list` gates on `[ -z "$(ls -A "$pd" 2>/dev/null)" ]` and then loops `for f in "$pd"/*.profile` with no match guard. So a projects/ dir that holds only `.first-open` files is listed as registered, with the literal glob as a row (`git show refs/heads/main:devcontainer-config/cc-isolated.sh`, list_projects). The branch's fix is `! compgen -G "$pd/*.profile"` (`cc-isolated.sh:550`).

**Evidence:** `docs/reviews/override-log.md:1116`, `devcontainer-config/cc-isolated.sh:549-553`

---

## Claim 21: "Before the note below, the first-open check reads the checkout's Claude Code configuration ... If no live probe has recorded the hash yet, say so"

**Location:** `guides/cc-isolated-usage.md:80-83`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order check_manifest → fo_launch → unverified NOTE → `devcontainer up`. It does not establish anything about the other numbered steps.

`check_manifest` is at `cc-isolated.sh:919`, fo_launch at :930, `echo "NOTE: blessed config $CC_CONFIG_HASH has NOT been verified in a live container."` at :966, and `devcontainer up` at :977/:982.

**Evidence:** `devcontainer-config/cc-isolated.sh:919-982`

---

## Claim 22: "(probed on Claude Code 2.1.336; every subagent the session starts inherits it)"

**Location:** `guides/cc-isolated-usage.md:231`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about Claude Code's runtime. The claim is about external product behaviour.

The claim concerns what Claude Code loads under `--setting-sources user`. Checking it would need a live Claude Code 2.1.336 session, which the review sandbox has no route to (the tests stub `claude`). The research doc for unit 1 is the cited probe record; I did not re-read it.

**Evidence:** `guides/cc-isolated-usage.md:226-231`

---

## Claim 23: "`scripts/lite-review.py` runs in an empty temp directory, and `test/skills/generate-reports.bash` runs in a temp copy of its fixture with `--restricted --safe-mode`"

**Location:** `guides/cc-isolated-usage.md:233-235`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the cwd and flags at the two call sites. It does not establish that the temp dir in generate-reports.bash holds a copy of the fixture (only the `mktemp -d` and the `cd` were read).

`with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:` ... `cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery` (`scripts/lite-review.py:167-178`). `--strict-mcp-config --restricted --safe-mode)` (`test/skills/generate-reports.bash:228`), `temp_dir=$(mktemp -d)` (:249), `(cd "$temp_dir" && ...` (:285).

**Evidence:** `scripts/lite-review.py:167-178`, `test/skills/generate-reports.bash:228-285`

---

## Claim 24: "A checkout nested under `.claude/worktrees/` counts its configuration (any `.claude/` or `.mcp.json` in it, and a linked instruction file) like any checkout; links, non-ASCII names and instruction or advisory files elsewhere in it (installed packages, say) do not."

**Location:** `guides/cc-isolated-usage.md:241-244` (changed in 63b878a1)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers nested `.mcp.json`, nested `.claude/<other>/`, nested `.claude/rules/`, a nested linked AGENTS.md, and nested node_modules links, non-ASCII names and instruction names. It does not establish `worktrees` in another letter case, which is not excluded and so is counted in full (Claim 33).

Probe1 results:
- Nested `.mcp.json`: nconf=1.
- Nested `.claude/foo/AGENTS.md`: nconf=1.
- Nested linked `AGENTS.md` (target in the checkout): nconf=1, acknowledgeable.
- Nested `node_modules/p/AGENTS.md`: nconf=0, settings on.
- Nested `.claude/rules/r.md`: nconf=0, the same as at top level.

The bats case "a nested checkout under .claude/worktrees counts only its own configuration" (node_modules link, `docs/café.md`, AGENTS.md, `.envrc`) passed. The find predicate excludes them with `\( ! -path '*/.claude/worktrees/*/*' -o -ipath '*/.claude/worktrees/*/.claude/*' \)` (`cc-first-open.sh:253`).

Commands: as Claims 1 and 4. Exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:253`, `devcontainer-config/cc-first-open.sh:289-291`, `test/cc-first-open.bats:247-253`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe1.out

---

## Claim 25: "Instruction files and their `@` imports are not gated ..., except one that is a link, one in a skill, subagent, command or workflow tree, or one under a `.claude/` other than its `rules/` and `CLAUDE.md` (outside a nested checkout's other files): those count as configuration and are digested, and a link leaving the checkout cannot be acknowledged."

**Location:** `guides/cc-isolated-usage.md:245-249` (changed in 63b878a1)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers routing for the four named exception kinds and the plain top-level case. It does not establish anything about instruction names under a case-variant `.Claude/` outside a configuration tree. Those are listed, not counted, and the sentence does not address them.

Probe1 results:
- `.claude/foo/AGENTS.md` and `.claude/skills/s/AGENTS.md`: counted (nconf=1) and acknowledgeable, so digested through fo_tree → fo_rec (`cc-first-open.sh:234`).
- `.claude/rules/sub/AGENTS.md`: nconf=0.
- An instruction file and a rule linked outside the checkout: "(a link or path leaving the checkout)" rows, ack=0. fo_linked counts and records a link: `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$1" || true` (:209).

Commands: as Claim 1. Exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:205-210`, `devcontainer-config/cc-first-open.sh:286-291`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe1.out

---

## Claim 26: "then a digest and, when nothing in it is unacknowledgeable, the command to acknowledge it"

**Location:** `guides/cc-isolated-usage.md:261` (changed in 63b878a1)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the screen path of fo_launch. It does not establish the incomplete-check path, which prints no digest, as the guide's "otherwise" framing implies.

`echo "Digest: $FO_DIGEST"` is unconditional (`cc-first-open.sh:380`), and the command is printed under `if [ "${#FO_BAD[@]}" = 0 ]; then` (:384-387). Probe1, with an `npx` MCP server, printed one `Digest: <64 hex>` line, bad=1 and ack=0.

**Evidence:** `devcontainer-config/cc-first-open.sh:379-388`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe1.out

---

## Claim 27: "The digest covers path, resolved path, executable bit and content of everything the check counts (...) and of every in-checkout script a command names."

**Location:** `guides/cc-isolated-usage.md:274-277` (changed in 63b878a1)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every counted item whenever the checkout is acknowledgeable (FO_BAD empty, no FO_ERR). It does not establish that counted but refused items (a link leaving the checkout, a device, the `*)` case-variant arm) are digested. They are not, but they always block acknowledgement, so the digest's acknowledgeable use is unaffected.

The record format is `printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"` (`cc-first-open.sh:187`), which holds path, resolved path, x bit and sha256. Every counting site either calls fo_rec (:209, :234, :279) or appends to FO_BAD (:274, :302). fo_rec itself appends to FO_BAD or sets FO_ERR on every non-recording return (:181-185). Named scripts are added by `for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done` (:306).

**Evidence:** `devcontainer-config/cc-first-open.sh:178-189`, `devcontainer-config/cc-first-open.sh:269-306`, `devcontainer-config/cc-first-open.sh:334`

---

## Claim 28: "a settings file or `.mcp.json` over 1 MiB, ... more than 5,000 matching files, deeper than 40 levels, either walk over 60 s or failing, or reading the matched files over another 60 s, or any one of them over 64 MiB"

**Location:** `guides/cc-isolated-usage.md:297-300`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the defaults. It does not establish behaviour when the FO_* environment variables are overridden.

`FO_MAX_DEPTH="${FO_MAX_DEPTH:-40}"`, `FO_MAX_FILES="${FO_MAX_FILES:-5000}"`, `FO_MAX_BYTES="${FO_MAX_BYTES:-1048576}"`, `FO_MAX_READ="${FO_MAX_READ:-67108864}"` and `FO_TIMEOUT="${FO_TIMEOUT:-60}"` (`cc-first-open.sh:14-18`). FO_TIMEOUT is applied to each find (:249, :259) and to the reads after them, via `FO_END=$((SECONDS + FO_TIMEOUT))` (:268).

**Evidence:** `devcontainer-config/cc-first-open.sh:14-18`, `devcontainer-config/cc-first-open.sh:249-268`

---

## Claim 29: The host-only tool list in the hook, the guide and the hook test: "cc-exit-scan.sh, cc-gitdir.sh, cc-push.sh, cc-verify.sh, cc-first-open.sh run on the host ... carry `Host-tool-tested:`"; "host-only tool (host_tool_files in cc-isolated.sh; decision log row 71)"

**Location:** `guides/cc-isolated-usage.md:1070`, `hooks/live-verify-gate.sh:23-24`, `test/hooks/live-verify-gate.bats:8`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex matching host_tool_files exactly. It does not establish the hook's commit-time behaviour beyond what its suite asserts.

`host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`hooks/live-verify-gate.sh:124`) matches `host_tool_files` (`cc-isolated.sh:215-221`). The suite's test 61, "the hook's host_tools regex names exactly host_tool_files, no more", passed.

Command: `PATH="$S/stub:$PATH" timeout 900 bats --jobs 4 test/cc-first-open.bats test/cc-host-tool-sources.bats test/hooks/live-verify-gate.bats test/cc-verify.bats test/install-host.bats`. Cwd: `$S`. Exit 1: 199/200, and the one failure is install-host T9, which runs `git archive` in an extract that has no .git (an environment artifact, unrelated to this diff). Time: 2026-12-10T07:57:42Z.

**Evidence:** `hooks/live-verify-gate.sh:23-24`, `hooks/live-verify-gate.sh:124`, `devcontainer-config/cc-isolated.sh:215-221`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/bats-small.txt

---

## Claim 30: "They are `cc-exit-scan.sh` ..., `cc-gitdir.sh` ..., `cc-push.sh`, `cc-verify.sh` and `cc-first-open.sh` (the first-open check the launcher sources). They run on the host ..., and the image never copies them"

**Location:** `guides/devcontainer-setup.md:298-301` (changed in 63b878a1)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers host_tool_files and the Dockerfile's COPY lines. It does not establish anything about the devcontainer build context, which holds the whole config dir but copies only what the Dockerfile names.

host_tool_files echoes exactly those five names (`cc-isolated.sh:215-221`). The Dockerfile's COPY lines name only `egress/`, `init-firewall.sh`, `cc-sni-proxy.py`, `link-claude-home.sh` and `claude-home/` (`Dockerfile:494-508`).

**Evidence:** `devcontainer-config/cc-isolated.sh:215-221`, `devcontainer-config/Dockerfile:494-508`

---

## Claim 31: "No other test ties the list to the `source` lines; the names in use today are pinned one by one."

**Location:** `test/cc-host-tool-sources.bats:5-6` (changed in 63b878a1)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what check_entry checks for the launcher today. It does not establish that any test names cc-first-open.sh literally. None does.

The loop checks each sourced name one by one against the verify list and host_tool_files: `for f in "${SOURCED[@]}"; do [[ " $args " == *" $f "* ]] || { echo "$entry sources $f unchecked"; return 1; }` (`test/cc-host-tool-sources.bats:56-59`). Probe3 shows SOURCED for the launcher is `cc-exit-scan.sh cc-first-open.sh cc-gitdir.sh`, and the verify list is `cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh`. A literal per-name pin exists only for cc-gitdir.sh (the positive control at :53, and the sed in test :102). "Pinned" reads as naming each one, and cc-first-open.sh is checked only through the generic loop. Precise version: "each name sourced today is checked one by one".

Command: `timeout 60 bash ../fc3r1-probe3.sh "$S" "$W"`. Cwd: `$S`. Exit 0. Time: 2026-12-10T08:03:54Z.

**Evidence:** `test/cc-host-tool-sources.bats:43-62`, `test/cc-host-tool-sources.bats:101-106`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe3.out

---

## Claim 32: "C1: the empty FO_CLAUDE expands safely under set -u on older bash."

**Location:** commit 04852f1b message
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the expansion on bash 5.2.15. It does not establish behaviour on bash below 4.4, which is the claim's subject.

The exec uses `${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"}` (`cc-isolated.sh:1021`). On bash 5.2.15 under `set -u`, an empty array expands to nothing (`[claude]`) and a filled one to `[claude][--setting-sources][user]`. No bash older than 4.4 is installed in the sandbox, so the "older bash" part could not be run. That is the blocker.

Command: `timeout 10 bash -c 'set -u; A=(); printf "[%s]" claude ${A[@]+"${A[@]}"}; ...'`. Cwd: `$S`. Exit 0. Time: 2026-12-10T08:05:35Z.

**Evidence:** `devcontainer-config/cc-isolated.sh:1021`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe5.out

---

## Claim 33: "C4: the nested-checkout exclusion matches worktrees in exact case."

**Location:** commit 04852f1b message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the find predicate and the case-arm guard for `Worktrees`. It does not establish the case of the nested `.claude/` inside, which is lowercased (`${p,,}`) by design.

Probe4: `.claude/Worktrees/w/node_modules/p/AGENTS.md` was counted (nconf=1). The exclusions are exact-case: `! -path '*/.claude/worktrees/*/*'` (`cc-first-open.sh:253`) and `[[ "/$p" != */.claude/worktrees/*/* || ...` (:290).

Command: as Claim 3. Exit 0.

**Evidence:** `devcontainer-config/cc-first-open.sh:253`, `devcontainer-config/cc-first-open.sh:289-290`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe4.out

---

## Claim 34: "R1: ... It now sends them to fo_tree under any .claude/ but its rules and CLAUDE.md and a nested checkout's other files, main's routing outside .claude/worktrees/NAME/."

**Location:** commit 04852f1b message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same routing as Claim 4. It does not establish "main's routing" for the A24 and C24 case rules, which differ from main's by design (the research doc :39 says so).

The evidence is the same as Claim 4: `.claude/foo/AGENTS.md` is counted, `.claude/rules/sub/AGENTS.md` is not, and the nested node_modules name is not. The bats case `for n in hooks/.envrc café/CLAUDE.md` (`test/cc-first-open.bats:249-251`) passed.

**Evidence:** `devcontainer-config/cc-first-open.sh:289-290`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/probe1.out, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/bats-small.txt

---

## Claim 35: "The wiring from feat/first-open-check (facc8648, against 22e0d3bb) applied to main unchanged: ...; the guide section. A launcher case for --trust-config is new."

**Location:** commit 2dbe0ada message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven files the wiring touched. It does not establish context-line equivalence.

The code, hook and installer were applied unchanged (0 differing +/- lines). The guide section differs by 18 lines in the same commit: the decision-1 nested-checkout sentence, "reads no file's contents outside the checkout", the case-variant refusal and the directory-link residual. The research doc's plan item 1 now gives the precise version: "applied as is (the guide section and the launcher tests were edited afterwards)".

**Evidence:** /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/facc-vs-2dbe.txt, `docs/working/research-2026-12-09-first-open-wiring.md:54`

---

## Claim 36: "--list counts *.profile only"

**Location:** commit 2dbe0ada message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "no projects" gate. It does not establish the listing loop for a mix of `.profile` and `.first-open` files, which is unchanged from main.

`if [ ! -d "$pd" ] || ! compgen -G "$pd/*.profile" > /dev/null; then` (`cc-isolated.sh:550`). Bats test 104, "--list with only first-open acknowledgements in projects/ reports no projects, cleanly", passed.

Command: as Claim 5. Exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:549-553`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/bats-launcher.txt

---

## Claim 37: "test 12 (FO_TIMEOUT=1) failed once under load and passed three reruns."

**Location:** commit 04852f1b message
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about the past runs. The test passed in this replicate's run.

This is a past-run event with no captured log on the branch. Checking it would need the author's run logs. In this replicate the FO_TIMEOUT case passed with the suite running at `--jobs 4`.

**Evidence:** `test/cc-first-open.bats:225-237`, /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc3r1/logs/bats-small.txt

---

## Claims Requiring Attention

### Incorrect
- **Claim 15** (`docs/working/research-2026-12-09-first-open-wiring.md:108`): the one-line growth to 1038 comes from the 64-hex parse check (`cc-isolated.sh:805-806`), not the errexit change, which was one line for one line. Fix the parenthesis.

### Stale
- **Claim 12** (`docs/working/research-2026-12-09-first-open-wiring.md:35`): the header pointer now also names fo_variant and fo_cmd.
- **Claim 13** (`docs/working/research-2026-12-09-first-open-wiring.md:37`): install.sh is 1514 lines at 63b878a1, with 3 lines added and 2 removed against main. It is not "1513, one line changed".
- **Claim 17** (`docs/working/research-2026-12-09-first-open-wiring.md:50`): the parse now refuses every value that is not 64 hex digits, so fo_trust's own check never fires through the launcher. Neither test uses a hex value of the wrong length.

### Mostly Accurate
- **Claim 3** (`devcontainer-config/cc-first-open.sh:229-230`): only a configuration name (the segment right after a `.claude/`, or `.mcp.json`) is refused for being non-ASCII or another case. A deeper non-ASCII name (`.claude/skills/café/SKILL.md`) is counted, digested and acknowledgeable. Restore "configuration name".
- **Claim 16** (`docs/working/research-2026-12-09-first-open-wiring.md:48`): a nested `.claude` that is a link is counted and refused, not walked.
- **Claim 31** (`test/cc-host-tool-sources.bats:6`): names are checked one by one by a generic loop. Only cc-gitdir.sh is pinned by name.
- **Claim 35** (commit 2dbe0ada): the guide section was edited in the same commit, not applied unchanged. The research doc now says so.

### Unverifiable
- **Claim 22** (`guides/cc-isolated-usage.md:231`): what Claude Code 2.1.336 loads under `--setting-sources user` needs a live Claude Code session.
- **Claim 32** (commit 04852f1b): needs a bash older than 4.4, and none is installed in the sandbox. It holds on bash 5.2.15.
- **Claim 37** (commit 04852f1b): a past flaky run with no captured log.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report in the skill's format (first line `Commit: 63b878a1`, a `**Replication:** k=3 (replicate r1)` line), returned in full as your final message.
- Answered: yes. All comments, guides, the research doc and the three commit messages in the branch diff were checked, with the 04852f1b..63b878a1 changes read in full. No Incorrect touches code behaviour. The one Incorrect (Claim 15) and the three Stale claims are research-doc wording.
- Out of scope: the rubric and fact-check reports under docs/reviews/, and the settled or deferred rows the brief lists (P2-C3..C9, including the "on" line wording at cc-first-open.sh:371). Nothing was written to the repository or to hallucination-patterns.md, as instructed, and no fabrication-class Incorrect was found anyway.
- Escalate: Claim 3 (fo_tree comment broadened in 63b878a1) and Claim 17 (research doc :50) are wording fixes. The errexit-off change (Claim 9) carries a scope residual: with errexit off, a check that fails while leaving FO_DIGEST empty could match an empty record file. I judged it unreachable without two faults and did not test it.
- Decisions I made: I used AGENTS.md and .mcp.json fixtures in place of CLAUDE.md and settings files because the session's write guard blocks those names in probes; they take the same case arms. I treated the install-host T9 failure (git archive in an extract with no .git) as an environment artifact and not a finding.
