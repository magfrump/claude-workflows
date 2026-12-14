Commit: 04852f1b
**Replication:** k=3 (replicate r2)

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-09-first-open-wiring`, branch feat/first-open-wiring)
**Scope:** full branch, `git diff refs/heads/main...HEAD` at 04852f1b (11 files), plus the commit messages of 2dbe0ada and 04852f1b
**Checked:** 2026-12-09
**Total claims checked:** 51
**Summary:** 42 verified, 7 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

The hallucination-pattern log was read. The closest pattern is the `GIT_CONFIG_COUNT` entry: a claim read off a function without reading its caller. I read every caller claim against `cc-isolated.sh` `main()`, and none matches that pattern. The pass-1 fixes R1, A1, C1 and C4 hold under execution. No new Incorrect was found.

Execution provenance (cwd `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc2r2` unless stated; all exit 0; output files in that directory):
- **E1, routing probe.** `SCR=$S timeout 120 bash route.sh <checkout>/devcontainer-config branch`, and the same run on `git archive refs/heads/main` (86b61f6e). Run at 2026-12-10T07:29:34Z. Output: `route-branch.txt`, `route-main.txt`.
- **E2, extra routing cases.** `timeout 60 bash route2.sh <checkout>/devcontainer-config`. Run at 07:33:24Z. Output: `route2.txt`.
- **E3, bats suites.** Run in the checkout with TMPDIR set to the scratch dir: `timeout 500 bats test/cc-first-open.bats test/hooks/live-verify-gate.bats` (71/71 ok, output `bats-fo.txt`), then `bats -f '<trust-config|first-open|--list|PAYLOAD|...>' test/cc-isolated-functions.bats` (8/8 ok, output `bats-cif.txt`). Run at 07:31:58Z.
- **E4, the owner's paste.** `timeout 90 bash runpaste2.sh` runs the paste as one buffer in `bash --norc -i -c` and `zsh -f -i -c`, with `install.sh` and `cc-isolated` stubbed and the digest on stdin. Run at 07:31:47Z. Output: `paste2-out.txt`. A second variant, `runpaste.sh`, feeds the paste line by line on stdin. Output: `paste-out.txt`.
- **E5, new test against old tools.** `timeout 600 bash mutant.sh` runs HEAD's new nested-checkout case against `cc-first-open.sh` from main, from 2dbe0ada and from HEAD. Run at 07:34:03Z. Output: `mutant-out.txt`.
- **E6, sizes.** Line counts, step 1a's command and a `git log`, run in the checkout at 07:34:50Z. Output: `sizes.txt`.

---

## Claim 1: "a host tool (decision log row 71): install.sh's PAYLOAD ships it, the bless hashes it, and cc-isolated.sh checks it (verify_host_tools), then sources it after cc-exit-scan.sh, whose scan_vis it needs, as it needs projects_dir"

**Location:** `devcontainer-config/cc-first-open.sh:1-3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers PAYLOAD membership, the bless hashing `host_tool_files`, and the verify-then-source order at the launcher's top level. It does not establish the hash-then-reopen window (C3, out of scope under S1).

`PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh egress claude-home)` (`devcontainer-config/install.sh:121`). `host_tool_files` echoes `cc-first-open.sh` (`cc-isolated.sh:220`). `compute_host_tools_manifest` hashes `host_tool_files` (`cc-isolated.sh:230`: `mapfile -t files < <(host_tool_files)`). `cc-isolated.sh:752-756`:
```bash
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then
  source "$CC_ISOLATED_DIR/cc-exit-scan.sh"
  source "$CC_ISOLATED_DIR/cc-first-open.sh"
```
`fo_vis` pipes to `scan_vis` (`cc-first-open.sh:39`), and `fo_record_path` calls `projects_dir` (`:323`). E3: "every regular file in install.sh's PAYLOAD is hashed..." and "bless writes host-tools.sha256..." pass.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:215-235`, `devcontainer-config/cc-isolated.sh:752-759`, `bats-cif.txt`

---

## Claim 2: "it reads the checkout with plain file reads, find and jq (no git, no project code, no file's contents outside the checkout)"

**Location:** `devcontainer-config/cc-first-open.sh:6-7`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every content read of a checkout path. Each one is gated by `fo_rec` or `fo_target` resolving inside `$FO_WSR`, or goes through `fo_own`. It does not establish freedom from check-to-use races (C2, Won't-Fix). Under a literal reading it is also not true of the tool's own acknowledgement record, `head -n1 "$rec"` (`:335`), which lives in `projects_dir` outside the checkout. That file is the tool's state, not checkout content.

The advisory greps now read `"$(fo_own "$p")"` (`:292`, `:294`, `:296`). `fo_own` gives `/dev/null` for a target outside (`:216`: `[[ "$r" == "$FO_WSR"/* ]] || r=/dev/null`). These reads happen only after `fo_rec` has accepted the path: `fo_tree` (`:232` `fo_rec "$p" || return 0`), the settings arm (`:277` `fo_rec "$p" || continue`), and `fo_screen`'s jq over `FO_SETTINGS`, which holds only paths that passed `fo_rec`. A named script resolves inside through `fo_target` (`:60`). The size pre-check `stat -L` (`:273`) reads metadata, not contents. E2: root `AGENTS.md` and `.gitattributes` linked to files outside holding `@/etc/passwd SECRETIMPORT` and `* -diff SECRETATTR` gave no import line and an empty `FO_HIDE`. E3: the new case's `run ! grep -q 'never-shown'` passes. Every project-side tool is shimmed to record calls, and teardown fails the test if a shim ran.

**Evidence:** `devcontainer-config/cc-first-open.sh:216`, `devcontainer-config/cc-first-open.sh:232-237`, `devcontainer-config/cc-first-open.sh:271-299`, `devcontainer-config/cc-first-open.sh:335`, `route2.txt`, `bats-fo.txt`

---

## Claim 3a: "Off: claude starts with `--setting-sources user` ... On: no flag, when the check completes and counts nothing, or the owner acknowledged the digest of what it counts now"

**Location:** `devcontainer-config/cc-first-open.sh:7-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers how `fo_check` and `fo_launch` set FO_CLAUDE. It does not establish what Claude Code does with the flag (Claim 3b).

```bash
# cc-first-open.sh:331-335
if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
FO_DIGEST="$(printf '%s\n' cc-first-open-v1 "${FO_REC[@]}" | LC_ALL=C sort -u | sha256sum | cut -d' ' -f1)"
[ "${#FO_BAD[@]}" = 0 ] || return 0
...
if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
```
`fo_launch` starts from `FO_CLAUDE=(--setting-sources user)` and empties it only when `FO_STATE` is on (`:364-367`). An error leaves `FO_STATE=off` (`fo_reset`, `:43`). E3 launcher cases: narrowed launch → `claude --setting-sources user$`; acknowledged launch → `claude$`.

**Evidence:** `devcontainer-config/cc-first-open.sh:326-337`, `devcontainer-config/cc-first-open.sh:363-386`, `bats-cif.txt`

---

## Claim 3b: "which drops the project's settings files, .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and its subagents (probed on Claude Code 2.1.336)"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This is a claim about Claude Code's behaviour, outside this codebase. Nothing here was checked.

paraphrased — no quote available because the subject is an external binary's behaviour. To verify, run the probe recorded in research-2026-12-04 §1 against Claude Code 2.1.336 on a host.

**Evidence:** `devcontainer-config/cc-first-open.sh:8-9`

---

## Claim 4: "What counts, is listed or cannot be acknowledged is the code's, not restated here: fo_scan's walk and case arms, fo_tree and fo_jq."

**Location:** `devcontainer-config/cc-first-open.sh:11-12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fact that the named symbols exist and are the entry points. The refusal reasons also live in helpers they call (`fo_cmd`, `fo_prog`, `fo_rec`, `fo_frontmatter_runs`, `fo_linked`), which the pointer does not name.

`fo_scan()` is at `:242`, `fo_tree()` at `:230`, `fo_jq()` at `:112`. `fo_jq` reaches `fo_cmd` and `fo_prog` (`:159`, `:168`), and `fo_tree` reaches `fo_rec` and `fo_frontmatter_runs` (`:232`, `:236`).

**Evidence:** `devcontainer-config/cc-first-open.sh:112-174`, `devcontainer-config/cc-first-open.sh:230-310`

---

## Claim 5: "fo_own PATH: PATH's resolved file when it is inside the checkout, /dev/null otherwise (the advisory reads)."

**Location:** `devcontainer-config/cc-first-open.sh:215`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function body and its three advisory callers plus the import grep. It does not establish behaviour when `$FO_WSR` itself is a prefix of a sibling path: the pattern requires `"$FO_WSR"/*`, so a sibling does not match.

`fo_own() { local r; r="$(readlink -f -- "$FO_WS/$1")" && [[ "$r" == "$FO_WSR"/* ]] || r=/dev/null; printf '%s\n' "$r"; }` (`:216`). E2 and E3 show outside targets are not read.

**Evidence:** `devcontainer-config/cc-first-open.sh:216`, `devcontainer-config/cc-first-open.sh:292-296`, `route2.txt`

---

## Claim 6: "fo_variant PATH: true when a name right after a .claude/ (settings files, skills, agents, commands, workflows), the .claude/ itself before one, or a .mcp.json is spelled in another case, at any position in PATH."

**Location:** `devcontainer-config/cc-first-open.sh:218-219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every adjacent segment pair. It does not establish that every path reaches `fo_variant`: it is called only from `fo_tree`, so a variant that the case arms send to the `*)` catch-all is refused there instead.

```bash
# cc-first-open.sh:222-225
while [ -n "$r" ]; do s="${r%%/*}"; r="${r#*/}"
  [[ "${prev,,}/${s,,}" != .claude/@(settings.json|settings.local.json|skills|agents|commands|workflows) || "$prev/$s" == ".claude/${s,,}" ]] || return 0
  [[ "${s,,}" != .mcp.json || "$s" == .mcp.json ]] || return 0; prev="$s"
done; return 1
```
E1 on the branch: `.claude/skills/t/.Claude/skills/x/SKILL.md` → BAD, and `a/.claude/skills/b/.claude/Agents/x.md` → BAD. Main's tool counted both without refusing them, which is the C24 fix.

**Evidence:** `devcontainer-config/cc-first-open.sh:220-226`, `route-branch.txt`, `route-main.txt`

---

## Claim 7: "fo_tree PATH: a file in a skill, subagent, command or workflow tree, or another path the walk took under a .claude/ (fo_scan's case arms say which): counted and digested; refused when a configuration name in it is spelled another way, else listed by what it runs."

**Location:** `devcontainer-config/cc-first-open.sh:228-229`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the routing into `fo_tree` and its branches. The comment's either/or ("refused when ... spelled another way, else listed by what it runs") is incomplete, as described below.

`fo_tree` also refuses three other cases. A non-ASCII name: the same condition as the case-variant test (`:233` `*/.claude/*([!/])[!\ -~]*`). Front matter naming hooks or mcpServers (`:236` `FO_BAD+=("$p (front matter names hooks or mcpServers)")`). A link leaving the checkout or a non-regular file, through `fo_rec` (`:181-182`), in which case the path is counted but not digested. E1: `.claude/café/CLAUDE.md` → BAD (non-ASCII), and `.claude/hooks/.envrc` linked outside → BAD "(a link or path leaving the checkout)". A precise version: "refused when a name in it is another spelling, non-ASCII, a link leaving the checkout, or its front matter names hooks/mcpServers; else listed by what it runs".

**Evidence:** `devcontainer-config/cc-first-open.sh:178-189`, `devcontainer-config/cc-first-open.sh:230-239`, `route-branch.txt`

---

## Claim 8: "Listed names count (fo_tree) in a configuration tree of any case, and under a .claude/ but for its rules and CLAUDE.md and a nested checkout's other files (below .claude/worktrees/NAME/, outside its own .claude/)."

**Location:** `devcontainer-config/cc-first-open.sh:284-285`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the routing of the representative paths below. Two points are left open. "Its own .claude/" is matched as any `.claude/` below the worktree (`*/.claude/worktrees/*/.claude/*`, where `*` spans slashes), so a doubly nested `.claude/worktrees/w/.claude/worktrees/v/AGENTS.md` is counted, which fails closed. "Under a .claude/" is exact case, so `.Claude/hooks/AGENTS.md` is listed, as on main.

```bash
# cc-first-open.sh:287-288
if [[ "/${p,,}" == */.claude/@(skills|agents|commands|workflows)/* ]] || { [[ "/$p" == */.claude/* && "/$p" != */.claude/@(rules/*|CLAUDE.md) ]] &&
     [[ "/$p" != */.claude/worktrees/*/* || "/${p,,}" == */.claude/worktrees/*/.claude/* ]]; }; then fo_tree "$p"; continue; fi ;;&
```
E1 on the branch:
- `.claude/hooks/.envrc` → counted (REC).
- An outside link at the same path → BAD, "leaving the checkout".
- `.claude/café/CLAUDE.md` → BAD.
- `.claude/hooks/AGENTS.md` → counted.
- `.claude/rules/x.md` and `.claude/CLAUDE.md` → INSTR, NCONF=0.
- `.claude/worktrees/w/AGENTS.md` → INSTR, NCONF=0.
- `.claude/worktrees/w/.envrc` → HOST.
- `.claude/worktrees/w/.claude/hooks/.envrc` → counted.
- `.Claude/skills/a/CLAUDE.md` → BAD.
- `.claude/WORKTREES/w/AGENTS.md` → counted, the C4 exact-case fix.
- `.claude/skills/s/.claude/rules/r.md` → counted (in a tree).

**Evidence:** `devcontainer-config/cc-first-open.sh:284-289`, `route-branch.txt`

---

## Claim 9: "any other path the walk took under a .claude/" (the `*/.claude|*/.claude/*` arm)

**Location:** `devcontainer-config/cc-first-open.sh:299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers links, non-ASCII paths and a `.claude` link reaching `fo_tree`. The arm also takes the `.claude` entry itself (a link named `.claude`), not only paths under it.

`*/.claude|*/.claude/*) fo_tree "$p" ;;` (`:299`). E1: `.claude/WORKTREES/w/x` linked → BAD "(not a regular file)" via `fo_tree`. E2: worktree `.claude` linked to an in-checkout dir → BAD "(not a regular file)", NCONF=1.

**Evidence:** `devcontainer-config/cc-first-open.sh:299`, `route-branch.txt`, `route2.txt`

---

## Claim 10: "fo_launch WS PID: called by the launch action before the container starts."

**Location:** `devcontainer-config/cc-first-open.sh:359`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the one call site and its order before `devcontainer up`. It does not establish that no container is already running: `devcontainer up` reuses a running one, which the guide's residuals cover.

```bash
# cc-isolated.sh:928-929
# The first-open check (cc-first-open.sh): before `devcontainer up` and the baseline.
[ "$action" != "launch" ] || fo_launch "$ws" "$pid"
```
The probe action's `devcontainer up` comes later (`:978`ff.), and so does the launch's `devcontainer up "${dc[@]}"`. `rg fo_launch` finds no other caller in `devcontainer-config/`. E3 "a launch on a checkout with an unacknowledged project hook starts claude narrowed" asserts that the screen precedes "Boundary self-probe passed".

**Evidence:** `devcontainer-config/cc-isolated.sh:924-929`, `devcontainer-config/cc-isolated.sh:972-984`, `bats-cif.txt`

---

## Claim 11: "FO_CLAUDE is read by cc-isolated.sh"

**Location:** `devcontainer-config/cc-first-open.sh:362`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the one claude exec. A hand-started `claude` in a second shell does not read it, as the guide says.

`devcontainer exec "${dc[@]}" claude ${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"} || rc=$?` (`cc-isolated.sh:1020`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1020`

---

## Claim 12: "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude, a nested checkout's other files aside)."

**Location:** `devcontainer-config/cc-first-open.sh:369`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line as a true statement whenever it prints (FO_NCONF=0). It is not an exhaustive list of what counts. Non-ASCII and listed names under `.claude/` also count.

The line prints only in the `FO_STATE=on`, empty-digest branch, which requires `FO_NCONF = 0` (`:331`). E1: a link inside a nested checkout's other files gives NCONF=0, and one in its `.claude/` counts. E3 test 1 greps the exact text.

**Evidence:** `devcontainer-config/cc-first-open.sh:366-370`, `bats-fo.txt`, `route-branch.txt`

---

## Claim 13: "Each step checked: the launcher calls this left of `||`, where errexit is off."

**Location:** `devcontainer-config/cc-first-open.sh:407`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the one launcher call. It does not cover test callers, which call `fo_trust` directly.

`if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` (`cc-isolated.sh:889`).

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `devcontainer-config/cc-first-open.sh:406-411`

---

## Claim 14: "cc-isolated --trust-config DIGEST [WS] — load WS's own Claude Code settings from the next launch, after reading the first-open check a launch prints"

**Location:** `devcontainer-config/cc-isolated.sh:22-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers parsing, the dispatch, and the widened next launch. It does not establish behaviour beyond the stubbed devcontainer.

`usage()` prints the contiguous header comment (`:765`), and the new lines are inside it. E3 test "--trust-config parses its digest, records it with no container, and the next launch starts claude widened" passes.

**Evidence:** `devcontainer-config/cc-isolated.sh:22-24`, `devcontainer-config/cc-isolated.sh:800-805`, `bats-cif.txt`

---

## Claim 15: "the launcher refuses on the three files it runs or sources (and only warns on cc-push)"

**Location:** `devcontainer-config/cc-isolated.sh:521-522`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `--list` computation and the launcher's verify call. `cc-gitdir.sh` is sourced indirectly, through cc-exit-scan.sh.

`lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"` (`:531`) matches the launcher's list at `:752`. E3 "--list reports host-tool state..." asserts `launches refuse: ...cc-first-open.sh changed`.

**Evidence:** `devcontainer-config/cc-isolated.sh:521-541`, `bats-cif.txt`

---

## Claim 16: "Checked here, as --profile's value is: a note's later words must never act as flags."

**Location:** `devcontainer-config/cc-isolated.sh:804-805`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers values starting with `#`, empty values, and non-lowercase-hex values, all refused at parse time with exit 2. The 64-digit length is left to `fo_trust` (`cc-first-open.sh:392`).

`case "$2" in \#*) pasted_note_error "$2" "a digest" ;; *[!0-9a-f]*|'') arg_usage_error "..." ;; esac` (`:805`). E3: `--trust-config '#' --bless` and `--trust-config --bless` give exit 2 with the manifest unchanged.

**Evidence:** `devcontainer-config/cc-isolated.sh:803-806`, `bats-cif.txt`

---

## Claim 17: `${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"}` on the claude exec (C1: empty array safe under `set -u`)

**Location:** `devcontainer-config/cc-isolated.sh:1020`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers bash 5.2 under `set -euo pipefail` (`:82`), with an empty and a two-element array. A bash before 4.4 was not run. The idiom is the standard workaround.

E3: the launch with no config asserts `^devcontainer exec .* claude$`, and the narrowed launch asserts `claude --setting-sources user$`. Both pass.

**Evidence:** `devcontainer-config/cc-isolated.sh:82`, `devcontainer-config/cc-isolated.sh:1020`, `bats-cif.txt`

---

## Claim 18: install.sh PAYLOAD gains `cc-first-open.sh`

**Location:** `devcontainer-config/install.sh:121`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers PAYLOAD and its pin to `host_tool_files`. It does not establish a host install.

`PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh egress claude-home)`. E3 PAYLOAD pin test passes.

**Evidence:** `devcontainer-config/install.sh:121`, `bats-cif.txt`

---

## Claim 19: "main touched only `test/cc-isolated-functions.bats` since 22e0d3bb (6310aa15, 6311d1ca, git-config isolation in tests)"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commit list over the seven named files. The `git apply --3way` claim was not re-run.

E6 `git log --oneline 22e0d3bb..0eff7593 -- <seven files>` lists exactly `6311d1ca fix(test): ...` and `6310aa15 fix(test): ...`.

**Evidence:** `sizes.txt`

---

## Claim 20: "fo_launch runs in main() for the launch action only, after the dc array and before the baseline and devcontainer up; "${FO_CLAUDE[@]}" is on the one claude exec; fo_trust is called left of ||"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three call sites. The exec now uses the `${...+...}` form rather than the bare `"${FO_CLAUDE[@]}"` quoted here. The meaning is the same.

`local dc=(...)` (`cc-isolated.sh:924-926`), then `fo_launch` (`:929`), then `local git_before` (`:933`). The exec is at `:1020`, and `fo_trust ... || trc=$?` is at `:889`.

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `devcontainer-config/cc-isolated.sh:924-935`, `devcontainer-config/cc-isolated.sh:1020`

---

## Claim 21: Decision 1, option A: below `.claude/worktrees/<name>/` outside its own `.claude/`, links, non-ASCII and instruction/advisory names are not counted; "Nesting at another path under `.claude/` (`.claude/w/`) is still walked whole"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the representative paths. A nested worktree's `.mcp.json` inside its `node_modules` is still counted, because `-iname '.mcp.j*on'` is not excluded. That fails closed.

E1:
- `.claude/worktrees/w/node_modules/.bin/x` (link) → NCONF=0. Main: BAD.
- `.claude/worktrees/w/docs/café.md` → NCONF=0.
- `.claude/worktrees/w/AGENTS.md` → INSTR.
- `.claude/w/AGENTS.md` → counted.

E2: `.claude/worktrees/w/node_modules/p/.mcp.json` → counted.

**Evidence:** `devcontainer-config/cc-first-open.sh:247-254`, `route-branch.txt`, `route-main.txt`, `route2.txt`

---

## Claim 22: "`.claude/rules/` and `.claude/CLAUDE.md` now share the instruction arm, so their `@` imports are listed as well"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the arm membership. Import output for these paths was not executed.

`*/.claude/rules/*|*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) FO_INSTR+=("$p"); fo_linked "$p"` followed by the import grep (`:289-292`). `*/CLAUDE.md` covers `.claude/CLAUDE.md`. Main's arm ended in `continue` before any grep (diff line 90).

**Evidence:** `devcontainer-config/cc-first-open.sh:289-292`

---

## Claim 23: Size figures: cc-isolated.sh 1024→1035 (→1037), install.sh 1513, the tool 398→412 (→414), 324 / 344 changed code lines (step 1a)

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:37-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every number cited, including those at `:72`, `:99` and `:93`. Measured with step 1a's exact pathspec against `refs/heads/main...`.

E6 output: `refs/heads/main: cc-isolated=1024 cc-first-open=398 install=1513`, `2dbe0ada: 1035 412 1513`, `HEAD: 1037 414 1513`, `2dbe0ada step1a: 324`, `HEAD step1a: 344`.

**Evidence:** `sizes.txt`, `workflows/pr-prep.md:86-91`

---

## Claim 24: "The listed-name arm now sends them to fo_tree under any `.claude/` except its rules and `CLAUDE.md` and a nested checkout's other files: main's routing outside the nested checkout."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:39`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers listed names under an exact-case `.claude/`, where routing matches main. It does not hold for listed names in a case-variant configuration tree: the branch counts and refuses them (A24), and main listed them. The difference is deliberate and recorded elsewhere, but "main's routing" omits it.

E1, outside nested checkouts, branch versus main. These match: `.claude/hooks/.envrc` file and link, `.claude/café/CLAUDE.md`, `.claude/hooks/AGENTS.md`, `.claude/rules/x.md`, `.claude/CLAUDE.md`, `.claude/WORKTREES/w/*`, `.claude/w/AGENTS.md`, `docs/.claude/hooks/.envrc`. This one differs: `.Claude/skills/a/CLAUDE.md` is BAD and REC on the branch, `INSTR` with NCONF=0 on main. A precise version: "main's routing outside the nested checkout, except names in a case-variant tree (A24)".

**Evidence:** `devcontainer-config/cc-first-open.sh:286-289`, `route-branch.txt`, `route-main.txt`

---

## Claim 25: Pre-mortem 3: "everywhere else the routing is main's ... the nested checkout's `.claude/` and `.mcp.json` are still walked, including when `.claude` itself is a link"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:48`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The conclusion holds: the nested configuration counts, and a `.claude` link keeps settings off. Two parts are imprecise. A `.claude` link is not walked; it is recorded as one path and refused. "Everywhere else the routing is main's" has the same A24/C24 exceptions as Claim 24, which pre-mortem 4 states separately.

E2: worktree `.claude` → in-checkout dir holding `settings.json` gives exactly one entry, `BAD .claude/worktrees/w/.claude (not a regular file)`. The target's contents are not enumerated, because `find` does not follow links. E1 shows the A24/C24 differences from main.

**Evidence:** `devcontainer-config/cc-first-open.sh:250-251`, `devcontainer-config/cc-first-open.sh:299`, `route2.txt`, `route-branch.txt`, `route-main.txt`

---

## Claim 26: Pre-mortem 5: "a value that is a pasted note or not hex is refused with exit 2 at parse time, and one that is not 64 hex digits by fo_trust before its check, both tested"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parse-time tests and `fo_trust`'s regex test (`test/cc-first-open.bats:98`, `"not-a-digest"`). No test passes a hex value of the wrong length through the launcher.

`[[ "$3" =~ ^[0-9a-f]{64}$ ]] || { ... return 2; }` (`cc-first-open.sh:392`) runs before `fo_check`. Both suites pass (E3).

**Evidence:** `devcontainer-config/cc-first-open.sh:392`, `test/cc-first-open.bats:98`, `bats-fo.txt`, `bats-cif.txt`

---

## Claim 27: Residual: "A non-ASCII name in a nested worktree's own name, under its `.claude/`, is counted but not refused (as before)."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a skill file under `.claude/worktrees/wé/.claude/`. Files outside that `.claude/` are not counted at all (`wé/AGENTS.md` → INSTR, NCONF=0).

E2: `.claude/worktrees/wé/.claude/skills/x/SKILL.md` → REC only, no BAD.

**Evidence:** `devcontainer-config/cc-first-open.sh:233`, `route2.txt`

---

## Claim 28: "The new case in `test/cc-first-open.bats` fails on unit 1's tool, and on three mutants of this one" (and the rubric's "three new assertions fail on 2dbe0ada")

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers failure on main's tool and on 2dbe0ada's tool, and a pass on HEAD's. The three named mutants were not rebuilt. For 2dbe0ada only the first failing assertion (the `.claude/hooks/.envrc` loop) is observed, not all three.

E5: main's tool fails at `launch; widened` (line 250). 2dbe0ada's tool fails at the `hooks/.envrc` `narrowed` loop (line 252). HEAD's passes.

**Evidence:** `test/cc-first-open.bats:245-263`, `mutant-out.txt`

---

## Claim 29: "It works in bash and zsh (no inline comments, no `read -p`)." (the "For the dev cycle" paste)

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:76-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers parsing and execution when the block arrives as one buffer, which is what a bracketed paste followed by Enter gives (the default in bash 5.1+ and zsh 5.1+). It does not cover a terminal that delivers the paste line by line: there `read -r D` would take a later pasted line as the digest, and a launched `claude` would receive the rest. It does not establish real `install.sh` or `cc-isolated` behaviour, since both were stubbed.

The block in the doc is byte-identical to the probe input (`diff` → IDENTICAL). E4, `bash --norc -i -c` and `zsh -f -i -c` with `interactive_comments` confirmed off:
- `INSTALL-STUB` runs.
- `cc-isolated argc=1 [$T]` runs.
- `Digest the screen printed: CCI-STUB argc=3 [--trust-config] [abc123def] [$T]`, then `argc=1 [$T]` again.
- The fixture's `settings.json` parses: `{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\"$CLAUDE_PROJECT_DIR\"/hook.sh"}]}]}}`.
- `git log` shows `fixture`, and `$PWD` returns to the start directory.

The line-by-line variant (`paste-out.txt`) shows `read` consuming input that was not meant as the digest.

**Evidence:** `docs/working/research-2026-12-09-first-open-wiring.md:78-86`, `paste2-out.txt`, `paste-out.txt`

---

## Claim 30: "Before the note below, the first-open check reads the checkout's Claude Code configuration and decides whether the session loads it"

**Location:** `guides/cc-isolated-usage.md:80-83`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order for a launch. The step also describes `--probe-only`, where the check does not run.

`fo_launch` (`cc-isolated.sh:929`) comes before `if ! is_verified_live; then echo "NOTE: blessed config ..."` (`:967`ff.).

**Evidence:** `devcontainer-config/cc-isolated.sh:929`, `devcontainer-config/cc-isolated.sh:966-972`

---

## Claim 31a: "your harness's user-level hooks, deny rules, skills and `~/.claude/CLAUDE.md` load; the project's settings files, `.mcp.json` servers, skills, subagents, `.claude/rules/` and its `CLAUDE.md` do not (probed on Claude Code 2.1.336; every subagent the session starts inherits it)"

**Location:** `guides/cc-isolated-usage.md:225-230`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This is external Claude Code behaviour. Not checked.

paraphrased — no quote available because the subject is the claude binary's settings loading. To verify, run the 2.1.336 probe on a host.

**Evidence:** `guides/cc-isolated-usage.md:225-230`

---

## Claim 31b: "`scripts/lite-review.py` runs in an empty temp directory, and `test/skills/generate-reports.bash` runs in a temp copy of its fixture with `--restricted --safe-mode`"

**Location:** `guides/cc-isolated-usage.md:233-235`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the flags and the temp directories. The copy step in generate-reports was read only at its `mktemp -d`.

`with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:` (`scripts/lite-review.py:167`) and `cwd=empty_cwd` (`:178`). `--strict-mcp-config --restricted --safe-mode)` (`test/skills/generate-reports.bash:228`) and `temp_dir=$(mktemp -d)` (`:249`).

**Evidence:** `scripts/lite-review.py:167-178`, `test/skills/generate-reports.bash:228-249`

---

## Claim 32: "A checkout nested under `.claude/worktrees/` counts its configuration (and a linked instruction file) like any checkout; links, non-ASCII names and instruction or advisory files elsewhere in it (installed packages, say) do not." (with the "on without asking" conditions)

**Location:** `guides/cc-isolated-usage.md:237-244`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the paths probed. A nested worktree's `.mcp.json` anywhere, and a `.claude` link anywhere inside it, still count, as configuration does in any checkout.

E1: nested `AGENTS.md`, `.envrc`, `café.md` and the `node_modules` link → NCONF=0, while the nested `.claude/hooks/.envrc` → counted. E1: nested `CLAUDE.md` linked outside → BAD (linked instruction file).

**Evidence:** `devcontainer-config/cc-first-open.sh:251`, `devcontainer-config/cc-first-open.sh:287-289`, `route-branch.txt`

---

## Claim 33: "Instruction files and their `@` imports are not gated (the screen lists them when one prints), except one that is a link"

**Location:** `guides/cc-isolated-usage.md:244-246`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** True for instruction files outside `.claude/`, and for `.claude/rules/` and `.claude/CLAUDE.md`. It does not hold for instruction names elsewhere under a `.claude/` or in a configuration tree. Those count, are digested, and keep settings off until acknowledged.

E1: `.claude/hooks/AGENTS.md` → NCONF=1 (REC). `.claude/café/CLAUDE.md` and `.Claude/skills/a/CLAUDE.md` → BAD. The guide's earlier "(the check's code is the full list)" covers this only implicitly. A precise version: "... except one that is a link, or one under a `.claude/` outside its `rules/` and `CLAUDE.md` (or in a skill, subagent, command or workflow tree): it counts as configuration ...".

**Evidence:** `devcontainer-config/cc-first-open.sh:286-289`, `route-branch.txt`

---

## Claim 34: "... every settings file in full (up to 200 lines each), then a digest and the command to acknowledge it. Every string from the checkout is escaped to one line."

**Location:** `guides/cc-isolated-usage.md:248-259`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the screen's groups, the 200-line cap, escaping, and the no-git / no-outside-read statement (see Claim 2). The acknowledge command is printed only when nothing is unacknowledgeable, which the sentence does not say.

```bash
# cc-first-open.sh:382-385
if [ "${#FO_BAD[@]}" = 0 ]; then
  echo "  To turn them on from the next launch, after reading the above:"
  echo "    cc-isolated --trust-config $FO_DIGEST $(printf '%q' "$1")"
fi
```
The 200-line cap is `awk '{ if (NR <= 200) print ...` (`:355`). Group items go through `fo_vis` (`:319`). A precise version: "then a digest and, when everything is acknowledgeable, the command to acknowledge it".

**Evidence:** `devcontainer-config/cc-first-open.sh:340-357`, `devcontainer-config/cc-first-open.sh:377-386`

---

## Claim 35: Acknowledging: re-reads and records only on a match, in `~/.config/claude-devcontainer/projects/<project-id>.first-open`; "The digest covers path, executable bit and content of every settings file, `.mcp.json`, skill, subagent, command and workflow file, and every in-checkout script a command names."

**Location:** `guides/cc-isolated-usage.md:261-273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The digest list is a subset statement. The digest also covers resolved paths, `.claude` links, listed names under `.claude/` and linked instruction files. "Outside every bind mount" depends on the devcontainer config and was not re-checked.

`fo_trust` runs `fo_check`, compares `"$3" != "$FO_DIGEST"`, then does `mv -f -- "$tmp" "$rec"` (`:393-409`). `fo_record_path` is `"$(projects_dir)/$1.first-open"` (`:323`). `fo_rec` records `path, resolved, x, sha256` (`:187`), and FO_NAMED scripts are recorded at `:304`. E3 test 8 passes.

**Evidence:** `devcontainer-config/cc-first-open.sh:178-189`, `devcontainer-config/cc-first-open.sh:304`, `devcontainer-config/cc-first-open.sh:390-414`, `bats-cif.txt`

---

## Claim 36: "What cannot be acknowledged" list (interpreters, anchoring, hook type, unmodelled keys, front matter, devices, `@` and `$`, assignments, env list, outside links incl. instruction files, case and non-ASCII variants)

**Location:** `guides/cc-isolated-usage.md:275-290`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each item against its code. The exhaustiveness of the list was not tested. The MCP refusal covers `@` as well as `$` in args.

`FO_INTERP=' bash sh node python3 python '` (`:30`). Anchoring: `if [[ "$t" != @R/* && "$t" != /workspace/* ]]` (`:104`). Hook type: `.type == "command"` (`:127`). The `@` check: `[[ "$c" == *@* ]]` (`:88`). The leading assignment: `"${w[0]:-}" == *=*` (`:92`). MCP args: `*[\$@]*` (`:167`). `FO_ENV_OK` excludes PATH, NODE_OPTIONS, LD_PRELOAD, PYTHONPATH and GIT_CONFIG_* (`:24`). Front matter: `/\\/ || /(^|[{,])[ \t]*(-[ \t]+)*[?*&%]/` (`:201`).

**Evidence:** `devcontainer-config/cc-first-open.sh:24-30`, `devcontainer-config/cc-first-open.sh:86-108`, `devcontainer-config/cc-first-open.sh:167`, `devcontainer-config/cc-first-open.sh:197-203`

---

## Claim 37: "anything the check cannot read or model (no `jq` on the host, an unparseable file, a settings file or `.mcp.json` over 1 MiB, ... more than 5,000 matching files, deeper than 40 levels, either walk over 60 s or failing, or reading the matched files over another 60 s, or any one of them over 64 MiB)"

**Location:** `guides/cc-isolated-usage.md:292-298`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the defaults. All of them are env-overridable, which the guide does not mention. The withdraw-by-delete instruction matches `:413`.

`FO_MAX_DEPTH=40`, `FO_MAX_FILES=5000`, `FO_MAX_BYTES=1048576`, `FO_MAX_READ=67108864`, `FO_TIMEOUT=60` (`:14-18`). The jq-missing error is at `:328`.

**Evidence:** `devcontainer-config/cc-first-open.sh:14-18`, `devcontainer-config/cc-first-open.sh:255-266`, `devcontainer-config/cc-first-open.sh:328`, `devcontainer-config/cc-first-open.sh:413`

---

## Claim 38: "A link to a directory outside every `.claude/` (in a nested checkout's own files too) is not followed, so what lies behind it is not walked."

**Location:** `guides/cc-isolated-usage.md:307-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `find`'s default no-follow behaviour and the exclusion of links inside a nested checkout's other files. The other residuals are design statements and were not checked.

`find` runs without `-L` (`:247`). E1: the nested `node_modules/.bin/x` link → NCONF=0, not followed.

**Evidence:** `devcontainer-config/cc-first-open.sh:247-254`, `route-branch.txt`

---

## Claim 39: Usage-table row "`cc-isolated --trust-config DIGEST [REPO]` | load REPO's own Claude Code settings from the next launch"

**Location:** `guides/cc-isolated-usage.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same coverage as Claim 14.

The test (E3) asserts `Project settings: on (you acknowledged digest $dg)` on the next launch.

**Evidence:** `test/cc-isolated-functions.bats:1609-1638`, `bats-cif.txt`

---

## Claim 40: Host-only tools list "(`cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-push.sh`, `cc-verify.sh`, `cc-first-open.sh`) carry `Host-tool-tested:`"

**Location:** `guides/cc-isolated-usage.md:1066`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hook regex. See Claim 42.

The list matches `host_tools='^devcontainer-config/(...|cc-first-open\.sh)'` (`hooks/live-verify-gate.sh:124`).

**Evidence:** `hooks/live-verify-gate.sh:124`, `bats-fo.txt`

---

## Claim 41: Refusal row: "A host tool the launcher runs or sources (`cc-exit-scan.sh`, `cc-gitdir.sh` or `cc-first-open.sh`) ... the launcher will not source the scan"

**Location:** `guides/cc-isolated-usage.md:1177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message text and the verify list. The message branch is not covered by a test asserting its text, as research pre-mortem 2 itself says.

`echo "ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge:"` (`cc-isolated.sh:844`). The verify list is at `:752`.

**Evidence:** `devcontainer-config/cc-isolated.sh:752-759`, `devcontainer-config/cc-isolated.sh:843-845`

---

## Claim 42: Hook header "cc-exit-scan.sh, cc-gitdir.sh, cc-push.sh, cc-verify.sh, cc-first-open.sh run on the host ..." and the `host_tools` regex

**Location:** `hooks/live-verify-gate.sh:23-24`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the header and regex against `host_tool_files`. It does not establish the hook's known gaps, which are documented.

`host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`:124`). E3: `test/hooks/live-verify-gate.bats`, including the pin "the hook's host_tools regex names exactly host_tool_files", passes.

**Evidence:** `hooks/live-verify-gate.sh:23-24`, `hooks/live-verify-gate.sh:124`, `bats-fo.txt`

---

## Claim 43: "The first-open check (devcontainer-config/cc-first-open.sh), reached as cc-isolated.sh sources it."

**Location:** `test/cc-first-open.bats:3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers setup and the device-link case. Neither sources the tool directly any more.

`source "$CONFIG_SRC/cc-isolated.sh"` followed by `[ -z "$HOST_TOOLS_ERR" ] || ...` (`:22-23`). There is no direct `source .../cc-first-open.sh`, and the suite passes (E3).

**Evidence:** `test/cc-first-open.bats:10-26`, `bats-fo.txt`

---

## Claim 44: Test "a nested checkout under .claude/worktrees counts only its own configuration; advisory reads stay inside the checkout" and its comments ("the same names under .claude outside a nested checkout still count", "the worktree's own .claude still counts", "a link's target outside is not read", "an instruction name in a case-variant tree counts", "not only the leftmost segment")

**Location:** `test/cc-first-open.bats:245-263`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each comment against its assertion. "The worktree's own .claude" is a dangling link (`ln -s ../x`), so the test shows only that a link counts, not that a real nested `.claude/` directory is walked. E1 covers the real-directory case.

E3 passes on HEAD. E5 fails on main's and 2dbe0ada's tools. E1 confirms the per-comment routing independently.

**Evidence:** `test/cc-first-open.bats:245-263`, `bats-fo.txt`, `mutant-out.txt`, `route-branch.txt`

---

## Claim 45: "the host list is exactly the five tools below"

**Location:** `test/cc-isolated-functions.bats:1031-1032`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the assertion that follows it.

`[ "$host" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]` (`:1040`) names five tools. The test passes (E3).

**Evidence:** `test/cc-isolated-functions.bats:1028-1043`, `bats-cif.txt`

---

## Claim 46: "The first-open check is sourced by every launch, so --list names it as a refusal too."

**Location:** `test/cc-isolated-functions.bats:1272`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** "Every launch": the source happens at the launcher's top level for every action whose verify passes, which includes launch.

The assertion `launches refuse: *cc-first-open.sh changed` passes (E3). The source is at `cc-isolated.sh:756`.

**Evidence:** `test/cc-isolated-functions.bats:1272-1276`, `devcontainer-config/cc-isolated.sh:752-756`, `bats-cif.txt`

---

## Claim 47: Test "--trust-config parses its digest, records it with no container, and the next launch starts claude widened" (with "A pasted '# note' after the flag is refused at parse time" and "acknowledging starts no container")

**Location:** `test/cc-isolated-functions.bats:1609-1638`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stubbed launcher path. The test does not cover a real devcontainer.

`: > "$DC_LOG"` runs before the acknowledgement, and `[ ! -s "$DC_LOG" ]` after it. The test passes (E3).

**Evidence:** `test/cc-isolated-functions.bats:1609-1638`, `bats-cif.txt`

---

## Claim 48: Commit 2dbe0ada: "The wiring from feat/first-open-check (facc8648, against 22e0d3bb) applied to main unchanged" (with the other listed wiring and tool changes)

**Location:** commit `2dbe0ada` message
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** The listed changes all exist at 2dbe0ada (Claims 1, 14-18, 23). The commit's own body says "A launcher case for --trust-config is new", so "unchanged" does not hold for the tests. Pass-1 rubric A4 recorded that the guide and tests were edited, and accepted the point as immutable. This verdict re-confirms A4 and is not a new finding.

paraphrased — no quote available because the comparison spans facc8648 and 2dbe0ada across seven files. The research doc's "Plan as built" item 2 lists the added launcher case.

**Evidence:** `docs/working/research-2026-12-09-first-open-wiring.md:54-55`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md` (row A4)

---

## Claim 49: Commit 04852f1b: R1 "... main's routing outside .claude/worktrees/NAME/"; A1, C1, C4 descriptions

**Location:** commit `04852f1b` message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The A1, C1 and C4 descriptions are verified (Claims 16, 17 and 8, the last via the `.claude/WORKTREES` probe). "Main's routing" has the same case-variant-tree exception as Claim 24.

See Claim 24's E1 comparison: `.Claude/skills/a/CLAUDE.md` is routed differently from main.

**Evidence:** `route-branch.txt`, `route-main.txt`, `bats-cif.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 7** (`devcontainer-config/cc-first-open.sh:228-229`): fo_tree also refuses non-ASCII names, front matter naming hooks or mcpServers, and outside links or non-regular files (counted but not digested). The comment's "refused when ... spelled another way, else listed" leaves these out.
- **Claim 24** (`docs/working/research-2026-12-09-first-open-wiring.md:39`): "main's routing outside the nested checkout" needs "except names in a case-variant tree (A24)".
- **Claim 25** (`docs/working/research-2026-12-09-first-open-wiring.md:48`): a nested `.claude` link is counted and refused as one path, not walked. "Everywhere else the routing is main's" needs the A24/C24 exceptions.
- **Claim 33** (`guides/cc-isolated-usage.md:244-246`): instruction names under a `.claude/` outside `rules/` and `CLAUDE.md`, or inside a configuration tree, count too. The text says only a link is the exception.
- **Claim 34** (`guides/cc-isolated-usage.md:258`): the acknowledge command is printed only when nothing is unacknowledgeable.
- **Claim 48** (commit 2dbe0ada): "applied ... unchanged" (already A4, Accepted-immutable).
- **Claim 49** (commit 04852f1b): "main's routing outside .claude/worktrees/NAME/" has the A24 exception (immutable, history only).

### Unverifiable
- **Claim 3b** (`devcontainer-config/cc-first-open.sh:8-9`): what `--setting-sources user` drops needs a Claude Code 2.1.336 probe on a host.
- **Claim 31a** (`guides/cc-isolated-usage.md:225-230`): the same external behaviour, the same host probe.

No Incorrect verdicts, so nothing was added to `docs/reviews/hallucination-patterns.md`, which was not written to. All probes ran under `timeout` in the scratch directory and have finished. The only bats processes still running at report time belong to the orchestrator's gate run (`gate-04852f1b.txt`), not to this replicate.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report, in the skill's format, returned in full as your final message.
- Answered: yes. All nine claim groups in the brief were verified. Routing was executed against both branch and main, the paste was run in bash and interactive zsh, and the tests were run against old tools.
- Out of scope: C2 and C3 (S1), not re-raised. The facc8648 → main `git apply --3way` claim was not re-run. The three named mutants in research §Verification were not rebuilt.
- Escalate: nothing blocking. Five author-side wording fixes (Claims 7, 24, 25, 33, 34) are optional doc tightening, none of them behavioural.
- Decisions I made: I read "no file's contents outside the checkout" as being about checkout-reachable files, so it excludes the tool's own `.first-open` record, and I named that residue in Scope. I verdicted the paste on a single-buffer run (bracketed paste) and put the line-by-line delivery risk in its Scope instead of failing it. I marked the pre-mortem's "walked, including when .claude itself is a link" Mostly accurate rather than Incorrect, because the stated outcome (it counts and fails closed) holds and only the verb is wrong.
