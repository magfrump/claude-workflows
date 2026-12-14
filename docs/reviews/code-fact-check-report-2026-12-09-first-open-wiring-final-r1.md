# Code Fact-Check Report

Commit: 04852f1b
**Replication:** k=3 (replicate r1)

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-wiring (branch feat/first-open-wiring)
**Scope:** full branch diff `git diff refs/heads/main...HEAD` at 04852f1b (merge base 0eff7593; main has not touched these files since), plus the commit messages of 2dbe0ada and 04852f1b. The checked-in rubric is a review artifact and was not checked.
**Checked:** 2026-12-09
**Total claims checked:** 52
**Summary:** 42 verified, 7 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

The hallucination pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) has nothing that matches these claims. Pass 1's fixes hold:
- **R1:** the routing outside `.claude/worktrees/NAME/` is identical to main for every exact-case `.claude/` path probed.
- **A1:** a `#` or non-hex value is refused when the arguments are parsed.
- **A2:** the paste parses in interactive zsh and bash.
- **C1:** passes on bash 5.2. Older bash could not be run.
- **C4:** `.claude/WORKTREES/w/x` is counted.

No Incorrect verdicts.

### Execution runs (provenance for every `executed` claim)

Scratch dir: `S=/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc2r1`. `tree-<sha>` is a `git archive` copy of that commit. Nothing was written into the checkout. No probe processes remain (checked with ps/pgrep).

| Run | Command | cwd | Exit | UTC time | Output |
|---|---|---|---|---|---|
| E1 | `timeout 120 bash route.sh head` / `... main`. Routing probes of 37 paths: HEAD's tool vs main's tool, sourced through HEAD's cc-isolated.sh | `$S` | 0 / 0 | 2026-12-10T07:30:42Z | `$S/route-head.txt`, `$S/route-main.txt` |
| E2 | `CK=$S/tree-2dbe0ada timeout 120 bash route2.sh head` | `$S` | 0 | ~07:31Z | `$S/route-2dbe.txt` |
| E3 | `timeout 600 bats test/cc-first-open.bats test/hooks/live-verify-gate.bats` | `$S/tree-04852f1b` | 0 (71 ok) | 07:32:58Z | `$S/bats-fo-hook.txt` |
| E4 | `timeout 900 bats -f 'trust-config\|first-open\|unacknowledged\|host list\|host-tools.sha256\|--list\|launch\|PAYLOAD' test/cc-isolated-functions.bats` | `$S/tree-04852f1b` | 0 (33 ok) | 07:33:53Z | `$S/bats-funcs.txt` |
| E5 | `timeout 900 bash mutants.sh`: the new nested-checkout case run against a control, unit 1's tool and three mutants | `$S` | control 0; unit1, own, guard, variant all 1 | 07:34:39Z | `$S/mut-{control,unit1,own,guard,variant}.txt` |
| E6 | `bats -f 'a nested checkout under' test/cc-first-open.bats`, with HEAD's tests and 2dbe0ada's tool | `$S/mut-r1` | 1 | ~07:35Z | `$S/mut-r1.txt` |
| E7 | `timeout 60 bash paste-sim.sh zsh` / `bash`: the research doc's paste fed to `zsh -f -i` or `bash --norc -i`, with install.sh and cc-isolated stubbed, then HEAD's real fo_launch run on the fixture | `$S` | 0 / 0 | 07:35:25Z | `$S/paste-sim-zsh.txt`, `$S/paste-sim-bash.txt` |
| E8 | `timeout 60 bash imports.sh head` / `main`: @-import listing and fo_own | `$S` | 0 (tee pipeline) | ~07:37Z | `$S/imports-head.txt`, `$S/imports-main.txt` |
| E9 | `timeout 60 bash route3.sh head` / `main`: non-ASCII worktree names | `$S` | 0 | ~07:40Z | `$S/route3.txt` |

---

## Claim 1: "a host tool (decision log row 71): install.sh's PAYLOAD ships it, the bless hashes it, and cc-isolated.sh checks it (verify_host_tools), then sources it after cc-exit-scan.sh, whose scan_vis it needs, as it needs projects_dir"

**Location:** `devcontainer-config/cc-first-open.sh:1-3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers PAYLOAD, host_tool_files/bless, the launch-time verify-then-source order and where the two helpers are defined. It does not establish what an installed copy on a real host does (no host run).

- `install.sh:121` has `PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh ...)`.
- `cc-isolated.sh:215-220` (`host_tool_files`) echoes `cc-first-open.sh`.
- `cc-isolated.sh:752-756` reads `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then source ".../cc-exit-scan.sh"; source ".../cc-first-open.sh"`.
- `scan_vis()` is defined at `cc-exit-scan.sh:1069`, and `projects_dir()` at `cc-isolated.sh:88`.
- E4 tests passed: "every regular file in install.sh's PAYLOAD is hashed...", and "bless writes host-tools.sha256" (the awk list ends `cc-first-open.sh`).

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:215-220`, `devcontainer-config/cc-isolated.sh:752-759`, `devcontainer-config/cc-exit-scan.sh:1069`, `$S/bats-funcs.txt`

---

## Claim 2: "it reads the checkout with plain file reads, find and jq (no git, no project code, no file's contents outside the checkout)"

**Location:** `devcontainer-config/cc-first-open.sh:6-7`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every read of checkout-derived paths. That includes the advisory and import greps (now through `fo_own`), and the fo_tree, fo_jq and fo_screen reads, each reached only after `fo_rec` resolved the path inside the checkout. It does not cover:
- the tool's own acknowledgement record, which is read outside the checkout (`head -n1 "$rec"` at `:335`);
- metadata reads of outside targets (`stat -L` at `:273`);
- the check-to-use window (C2, out of scope).

- `fo_own()` (`:216`) yields `/dev/null` unless `[[ "$r" == "$FO_WSR"/* ]]`. It is used at `:292`, `:294` and `:296`.
- In fo_tree, `fo_rec "$p" || return 0` (`:232`) comes before `fo_frontmatter_runs` and `grep '!\`'`.
- In fo_scan, `fo_rec "$p" || continue` (`:277`) comes before `fo_jq`. fo_screen prints only `FO_SETTINGS`, which is appended after that `fo_rec`.
- E8: a linked `AGENTS.md -> outside` containing `@~/never-read.md` gets no import line on HEAD, while main lists it.
- E1: a `.gitmodules` link out of the checkout prints no URL.
- E3: the shims for git, npm, python3 and claude recorded no call.

**Evidence:** `devcontainer-config/cc-first-open.sh:216`, `:232-237`, `:273-296`, `:335`, `$S/imports-head.txt`, `$S/imports-main.txt`, `$S/route-head.txt`, `$S/bats-fo-hook.txt`

---

## Claim 3a: "On: no flag, when the check completes and counts nothing, or the owner acknowledged the digest of what it counts now ... Anything counted it cannot model or read keeps settings off (H2)"

**Location:** `devcontainer-config/cc-first-open.sh:9-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers fo_check's decision and fo_launch's widening. It does not establish Claude Code's response to the flag (Claim 3b).

fo_check (`:326-337`) runs in this order:
- `[ -z "$FO_ERR" ] || return 0`
- `if [ "$FO_NCONF" = 0 ]; then FO_STATE=on`
- `[ "${#FO_BAD[@]}" = 0 ] || return 0`
- `FO_STATE=on` only when the record's first field equals `FO_DIGEST`

fo_launch (`:364-367`) sets `FO_CLAUDE=(--setting-sources user)` and clears it only when `FO_STATE` is on. In E4, tests 15 and 16 passed (narrowed, then widened after `--trust-config`).

**Evidence:** `devcontainer-config/cc-first-open.sh:326-337`, `:363-386`, `$S/bats-funcs.txt`

---

## Claim 3b: "`--setting-sources user`, which drops the project's settings files, .mcp.json servers, skills, subagents, rules and CLAUDE.md, in the session and its subagents (probed on Claude Code 2.1.336)"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Says nothing about Claude Code's behaviour. The claim cites an earlier probe that was not re-run.

(paraphrased — no quote available because the behaviour is inside the Claude Code binary, not this repo.) Verifying this needs Claude Code 2.1.336 run in a container, which the host check in the research doc's "For the dev cycle" section is meant to do.

**Evidence:** `devcontainer-config/cc-first-open.sh:8-9`

---

## Claim 4: "fo_own PATH: PATH's resolved file when it is inside the checkout, /dev/null otherwise (the advisory reads)"

**Location:** `devcontainer-config/cc-first-open.sh:215`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function and its three call sites. It does not cover reads that do not use it (Claim 2 covers those).

`fo_own() { local r; r="$(readlink -f -- "$FO_WS/$1")" && [[ "$r" == "$FO_WSR"/* ]] || r=/dev/null; printf '%s\n' "$r"; }` (`:216`). It is used for the instruction import grep as well as the advisory greps (`:292`), so "the advisory reads" undersells its use, which is harmless. E8 and E1 results as in Claim 2. In E5 the `own` mutant fails the new case.

**Evidence:** `devcontainer-config/cc-first-open.sh:216`, `:292-296`, `$S/imports-head.txt`, `$S/mut-own.txt`

---

## Claim 5: "fo_variant PATH: true when a name right after a .claude/ (settings files, skills, agents, commands, workflows), the .claude/ itself before one, or a .mcp.json is spelled in another case, at any position in PATH"

**Location:** `devcontainer-config/cc-first-open.sh:218-219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the segment-pair loop. Non-ASCII and `.mcp.j*on` misspellings are handled by fo_tree's other test, not by this function, and the comment does not claim them.

```bash
# devcontainer-config/cc-first-open.sh:221-225
  local r="$1/" s prev=""
  while [ -n "$r" ]; do s="${r%%/*}"; r="${r#*/}"
    [[ "${prev,,}/${s,,}" != .claude/@(settings.json|settings.local.json|skills|agents|commands|workflows) || "$prev/$s" == ".claude/${s,,}" ]] || return 0
    [[ "${s,,}" != .mcp.json || "$s" == .mcp.json ]] || return 0; prev="$s"
  done; return 1
```

E1 refuses every one of these:
- `.Claude/skills/a/CLAUDE.md`
- `.claude/Skills/s/x.md`
- `.claude/skills/t/.Claude/skills/x/SKILL.md` (not the leftmost segment)
- `.claude/skills/s/x/.claude/SKILLS/y.md`
- `.claude/skills/s/.MCP.json`

In E5 the `variant` mutant fails.

**Evidence:** `devcontainer-config/cc-first-open.sh:220-226`, `$S/route-head.txt`, `$S/mut-variant.txt`

---

## Claim 6: "fo_tree PATH: a file in a skill, subagent, command or workflow tree, or another path the walk took under a .claude/ (fo_scan's case arms say which): counted and digested; refused when a configuration name in it is spelled another way, else listed by what it runs."

**Location:** `devcontainer-config/cc-first-open.sh:228-229`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers fo_tree's body and its callers at `:283`, `:288` and `:299`. It does not establish that every refusal reason is named.

The counting and digesting are right: `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || return 0` (`:232`). The comment leaves out three refusal paths:
- the same `if` also refuses a non-ASCII name right after a `.claude/`: `"/${p,,}" == */.claude/*([!/])[!\ -~]*` (`:233`);
- the "else" branch also refuses a file whose front matter names hooks or mcpServers: `elif ... fo_frontmatter_runs ...; then FO_BAD+=(... "(front matter names hooks or mcpServers)")` (`:236`);
- fo_rec itself refuses a link leaving the checkout or a non-regular file (`:181-182`).

So "else listed by what it runs" understates the refusals.

Callers also pass paths outside the comment's two classes:
- the `.claude` link itself, via arm `*/.claude` (`:299`);
- case-variant trees such as `.Claude/skills/a/CLAUDE.md`, via the listed-name guard (`:287`).

The precise wording would be something like "refused when a configuration name in it is spelled another way, a non-ASCII name stands right after a .claude/, its front matter names hooks or mcpServers, or it leaves the checkout; else listed by what it runs."

**Evidence:** `devcontainer-config/cc-first-open.sh:178-189`, `:230-239`, `:283-299`, `$S/route-head.txt`

---

## Claim 7: "Listed names count (fo_tree) in a configuration tree of any case, and under a .claude/ but for its rules and CLAUDE.md and a nested checkout's other files (below .claude/worktrees/NAME/, outside its own .claude/)."

**Location:** `devcontainer-config/cc-first-open.sh:284-285`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard at `:286-288` for every listed name. In this guard, "under a .claude/" and `worktrees` match exact case (C4), and "its own .claude/" matches any case, which agrees with find's `-ipath` at `:251`. Not established: what a link or non-ASCII name in a nested checkout's other files would do if find reached it. find excludes them at `:251`.

```bash
# devcontainer-config/cc-first-open.sh:287-288
        if [[ "/${p,,}" == */.claude/@(skills|agents|commands|workflows)/* ]] || { [[ "/$p" == */.claude/* && "/$p" != */.claude/@(rules/*|CLAUDE.md) ]] &&
             [[ "/$p" != */.claude/worktrees/*/* || "/${p,,}" == */.claude/worktrees/*/.claude/* ]]; }; then fo_tree "$p"; continue; fi ;;&
```

E1 results on HEAD:

| Path | Result |
|---|---|
| `.claude/hooks/.envrc` | counted |
| `.claude/hooks/.envrc` as a link out of the checkout | refused, "a link or path leaving the checkout" |
| `.claude/café/CLAUDE.md` | refused (non-ASCII) |
| `.claude/hooks/AGENTS.md` | counted |
| `.claude/CLAUDE.local.md` | counted |
| `.claude/hooks/.vscode/tasks.json` | counted |
| `.claude/WORKTREES/w/AGENTS.md` | counted |
| `.claude/x/worktrees/w/AGENTS.md` | counted |
| `.claude/worktrees/AGENTS.md` | counted (no NAME segment) |
| `.claude/worktrees/w/.claude/hooks/.envrc` | counted |
| `.Claude/skills/a/CLAUDE.md` | refused |
| `.claude/rules/x.md`, `.claude/CLAUDE.md`, `.claude/rules/.envrc` | listed |
| `.claude/worktrees/w/AGENTS.md` | listed |
| `.claude/worktrees/w/.envrc` / `.vscode/tasks.json` / `.devcontainer` | listed, not counted |

**Evidence:** `devcontainer-config/cc-first-open.sh:247-254`, `:286-299`, `$S/route-head.txt`

---

## Claim 8: "`*/.claude|*/.claude/*) fo_tree "$p" ;;  # any other path the walk took under a .claude/`"

**Location:** `devcontainer-config/cc-first-open.sh:299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which paths reach this arm. Case variants of `.claude` reach the catch-all arm at `:300`, which is consistent with "under a .claude/" read in exact case.

(paraphrased — no quote available because this is about how case arms interact, which no single line shows.)
- Every listed name that leaves the guard with `;;&` has its own later `;;` arm (`:289`, `:293`, `:295`, `:297`, `:298`), so it never reaches `:299`.
- Settings, `.mcp.json` and the four trees end earlier with `;;` (`:276-283`).
- What reaches `:299` is links, non-ASCII names, `.claude` links and case-variant settings names under an exact `.claude/`. E1 shows `.claude/WORKTREES/w/x` (link) counted and `.claude/worktrees/w/.claude` (link out of the checkout) refused.

**Evidence:** `devcontainer-config/cc-first-open.sh:275-301`, `$S/route-head.txt`

---

## Claim 9: "fo_launch WS PID: called by the launch action before the container starts" / "FO_CLAUDE is read by cc-isolated.sh" / "the launcher calls this left of `||`, where errexit is off"

**Location:** `devcontainer-config/cc-first-open.sh:359-362`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three call sites in main() (read signature to end, `cc-isolated.sh:794-1032`). It does not establish that the container is not already running: "before the container starts" means before this launch's `devcontainer up`.

- `cc-isolated.sh:929`: `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"`. This comes after `check_manifest` (`:918`) and before the baseline (`:933+`) and `devcontainer up "${dc[@]}"` (`:981`).
- `cc-isolated.sh:1020`: `devcontainer exec "${dc[@]}" claude ${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"} || rc=$?`. This is the only `claude` exec.
- `cc-isolated.sh:889`: `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi` (the fo_trust comment at `cc-first-open.sh:407`).
- In E4, test 15 asserts that the screen precedes "Boundary self-probe passed", and it passed.

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `:918-981`, `:1020`, `devcontainer-config/cc-first-open.sh:407`, `$S/bats-funcs.txt`

---

## Claim 10: "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude, a nested checkout's other files aside)."

**Location:** `devcontainer-config/cc-first-open.sh:369`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The line is printed only when `FO_NCONF=0`, and every item it names is something that counts, so the statement is true whenever it prints. Not established: that the list is complete. Non-ASCII names, listed names under `.claude/` and linked instruction files also block "on" and are not named here.

The line is printed in the `FO_STATE = on` branch with an empty `FO_DIGEST` (`:366-369`), which requires `FO_NCONF = 0` (`:331`). The "aside" holds: in E1, links inside `.claude/worktrees/w/node_modules/.bin/` leave settings on. In E3 the test at `cc-first-open.bats:57` greps this exact text, and it passed.

**Evidence:** `devcontainer-config/cc-first-open.sh:331`, `:366-370`, `$S/route-head.txt`, `$S/bats-fo-hook.txt`

---

## Claim 11: "cc-isolated --trust-config DIGEST [WS] — load WS's own Claude Code settings from the next launch, after reading the first-open check a launch prints (guides/cc-isolated-usage.md)"

**Location:** `devcontainer-config/cc-isolated.sh:22-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parse and dispatch. It does not establish the guide's anchor text.

`--trust-config) ... action="trust"; fo_digest="$2"; shift 2` (`:803-806`). WS is parsed like any other workspace argument (`:828-830`). The dispatch is `fo_trust "$ws" "$pid" "$fo_digest"` (`:889`), which writes the record that fo_check reads at the next launch (`cc-first-open.sh:335`). `usage()` prints the header block (`:763-765`), so this text reaches `--help`.

**Evidence:** `devcontainer-config/cc-isolated.sh:22-24`, `:763-765`, `:803-806`, `:889`

---

## Claim 12: "the launcher refuses on the three files it runs or sources (and only warns on cc-push); cc-push refuses on itself and cc-gitdir.sh"

**Location:** `devcontainer-config/cc-isolated.sh:521-523`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `--list` computation and the launch-time list. It does not establish cc-push's own self-check, which was not read.

`lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)" || true` (`:531`) matches the launch call at `:752`. cc-gitdir.sh is sourced by cc-exit-scan.sh (`cc-exit-scan.sh:12`). In E4, test 10 ("--list reports host-tool state...") asserts `launches refuse: ... cc-first-open.sh changed`, and it passed.

**Evidence:** `devcontainer-config/cc-isolated.sh:521-545`, `:752`, `devcontainer-config/cc-exit-scan.sh:11-12`, `$S/bats-funcs.txt`

---

## Claim 13: "# Checked here, as --profile's value is: a note's later words must never act as flags." (with the `case "$2" in \#*) pasted_note_error ...;; *[!0-9a-f]*|'') arg_usage_error ...`)

**Location:** `devcontainer-config/cc-isolated.sh:804-805`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `#` values, non-hex values, empty values and a missing value at parse time (exit 2, before the host-tool check or any action). It does not establish the 64-character length check, which fo_trust does (`cc-first-open.sh:392`, tested at `cc-first-open.bats:98`).

`[ $# -ge 2 ] || arg_usage_error ...` (`:803`), then the case at `:805`. `arg_usage_error` exits 2 (`:780`). In E4, test 16 passed. It covers:
- a missing digest (status 2);
- `nothex` (status 2, no record written);
- `'#' --bless` (status 2, "looks like a pasted comment", manifest unchanged);
- `--bless` taken as the value (status 2, manifest unchanged).

**Evidence:** `devcontainer-config/cc-isolated.sh:775-787`, `:803-806`, `test/cc-isolated-functions.bats:1609-1638`, `$S/bats-funcs.txt`

---

## Claim 14: "C1: the empty FO_CLAUDE expands safely under set -u on older bash." (`${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"}`)

**Location:** `devcontainer-config/cc-isolated.sh:1020`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** On bash 5.2.15 under `set -euo pipefail` (`:82`), the empty expansion adds no word: in E4, tests 15 and 16 matched `claude$`. Not established: behaviour on bash before 4.4, the claim's actual subject.

`devcontainer exec "${dc[@]}" claude ${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"} || rc=$?` (`:1020`). This is the usual guard idiom. Blocker: execution is required and no bash older than 4.4 is available in the sandbox (only `GNU bash, version 5.2.15`).

**Evidence:** `devcontainer-config/cc-isolated.sh:82`, `:1020`, `$S/bats-funcs.txt`

---

## Claim 15: "PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh ...)" (install.sh ships the tool)

**Location:** `devcontainer-config/install.sh:121`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the list and its pin to host_tool_files. It does not establish an install on a real host.

The line is quoted in the claim. In E4, test 5 passed: "every regular file in install.sh's PAYLOAD is hashed by enforcement_files or host_tool_files", which includes `[ "$host" = $'...cc-verify.sh\ncc-first-open.sh' ]`.

**Evidence:** `devcontainer-config/install.sh:121`, `test/cc-isolated-functions.bats:1040`, `$S/bats-funcs.txt`

---

## Claim 16: "`test/hooks/live-verify-gate.bats`'s pin ('the hook's host_tools regex names exactly host_tool_files') needs no edit: both lists gain `cc-first-open.sh` together, and the pin passes."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:13`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pin at 04852f1b. It does not establish the hook's other gaps.

E3: `ok 52 the hook's host_tools regex names exactly host_tool_files, no more`. The diff does not touch `test/hooks/live-verify-gate.bats`.

**Evidence:** `test/hooks/live-verify-gate.bats:396`, `$S/bats-fo-hook.txt`

---

## Claim 17: "The caller comments in the tool are true of the wiring as built: `fo_launch` runs in `main()` for the launch action only, after the `dc` array and before the baseline and `devcontainer up`; ... `fo_trust` is called left of `||`"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:14`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same evidence as Claim 9. The bullet quotes `"${FO_CLAUDE[@]}"`, while the exec now uses the guarded form, which is the same meaning.

`local dc=(...)` (`cc-isolated.sh:924-926`), then `fo_launch` (`:929`), then the baseline (`:933+`), then `devcontainer up` (`:981`). `fo_trust ... || trc=$?` (`:889`).

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `:924-981`, `:1020`

---

## Claim 18: "Why the old walk counted a nested checkout's files: the link and non-ASCII predicates took every path below any `.claude/`, and the generic `*/.claude/*` arm came before the instruction and advisory arms"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main's fo_scan.

Main's find has `\( \( -iname .claude -o -ipath '*/.claude/*' \) -type l \)` and `-ipath '*/.claude/*[! -~]*'`. Its case arm `*/.claude/skills/*|...|*/.claude|*/.claude/*)` comes before `*/CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md)` (`git show refs/heads/main:devcontainer-config/cc-first-open.sh`). E1 (main): `.claude/worktrees/w/AGENTS.md`, `node_modules/.bin/x` and `docs/café.md` are all counted.

**Evidence:** `$S/main-cc-first-open.sh.txt` (main's lines 231-262), `$S/route-main.txt`

---

## Claim 19: "A. Below `.claude/worktrees/<name>/`, outside that checkout's own `.claude/`, links, non-ASCII names and instruction or advisory names (a linked instruction file aside) are not counted; everywhere else under a `.claude/` they count as on main ... the nested `.claude/` and `.mcp.json` are walked as before ... Nesting at another path under `.claude/` (`.claude/w/`) is still walked whole"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 37 E1 paths and the 4 E9 paths. "Everywhere else" means exact-case `.claude/`. It does not establish paths that were not probed.

E1, comparing main and HEAD: every difference lies under `.claude/worktrees/w/` outside its `.claude/`, except two intended ones. Those are `.Claude/skills/a/CLAUDE.md` (A24) and the non-leftmost variants (C24). A linked `.claude/worktrees/w/CLAUDE.md` pointing out of the checkout is refused on HEAD. The worktree's own `.claude` (a link) and `.mcp.json` are counted. `.claude/x/worktrees/w/AGENTS.md` is counted.

**Evidence:** `$S/route-head.txt`, `$S/route-main.txt`, `$S/route3.txt`

---

## Claim 20: "`cc-isolated.sh` grows by 11 lines (1024 to 1035)"; "`install.sh` stays at 1513 lines"; "412 lines (398 before)"; "Size: 324 changed code lines against main before review"; "grows two more lines for it (1037)"; "344 changed code lines ...; the tool is 414 lines"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:37-38`, `:72`, `:97`, `:99`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file lengths at main, 2dbe0ada and 04852f1b, and pr-prep step 1a's numstat count (BASE=main) at both commits. It does not establish the "11 lines are exactly the listed call sites" breakdown.

From `wc -l`: cc-isolated.sh is 1024 on main, 1035 at 2dbe0ada and 1037 at HEAD. cc-first-open.sh is 398, 412 and 414. install.sh is 1513 on main and at HEAD. `git diff --numstat refs/heads/main...<c> -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk ...` gives 324 for 2dbe0ada and 344 for 04852f1b. (Run inline in the session; the output was not captured to a file. Treat this as a static reading of a command output, not logged evidence.)

**Evidence:** `workflows/pr-prep.md:91`, `devcontainer-config/cc-isolated.sh:1037`, `devcontainer-config/cc-first-open.sh:414`

---

## Claim 21: "The listed-name arm now sends them to fo_tree under any `.claude/` except its rules and `CLAUDE.md` and a nested checkout's other files: main's routing outside the nested checkout." (also in commit 04852f1b: "main's routing outside .claude/worktrees/NAME/")

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers count, list and refuse routing for exact-case `.claude/` paths outside a nested checkout. Not covered:
- the intended departures elsewhere: case-variant trees (A24, C24) now refused;
- `.claude/rules/` and `.claude/CLAUDE.md` imports, now listed;
- advisory reads skipping outside targets.

E1 gives identical results on main and HEAD for `.claude/hooks/.envrc` (file and outside link), `.claude/café/CLAUDE.md`, `.claude/hooks/AGENTS.md`, rules, `.claude/CLAUDE.md` (file and link), `.claude/CLAUDE.local.md`, `.claude/WORKTREES/...` and `.claude/rules/.envrc` (file and link). E8 shows the import difference, which the research doc records at `:42`.

**Evidence:** `$S/route-head.txt`, `$S/route-main.txt`, `$S/imports-head.txt`, `$S/imports-main.txt`

---

## Claim 22: "Narrowed walk: below `.claude/worktrees/<name>/` but outside its own `.claude/`, links, non-ASCII names and instruction or advisory names are no longer counted (a linked instruction file still is, by fo_linked); everywhere else the routing is main's. A directory link there ... hides what is behind it ...; the nested checkout's `.claude/` and `.mcp.json` are still walked, including when `.claude` itself is a link."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same as Claims 19 and 21. "Main's routing" excludes the intended case-variant changes.

E1: `.claude/worktrees/w/CLAUDE.md` linked out of the checkout is refused, through `fo_linked` (`:207-210`). The nested `.claude` link is counted. Nested `.mcp.json` is counted. find has no `-L`/`-follow` (`:247`), so a directory link is not descended.

**Evidence:** `devcontainer-config/cc-first-open.sh:207-210`, `:247-254`, `$S/route-head.txt`

---

## Claim 23: "Case and spelling: instruction and advisory names in a configuration tree of any case now count and are refused with the tree; a variant after an exact gated segment is refused."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Read as "a case-variant tree". In an exact-case tree these names count but are not refused for case.

E1: `.Claude/skills/a/CLAUDE.md` is refused (on main it was only listed). `.claude/skills/t/.Claude/skills/x/SKILL.md` is refused (on main it was counted but not refused).

**Evidence:** `devcontainer-config/cc-first-open.sh:233`, `:287`, `$S/route-head.txt`, `$S/route-main.txt`

---

## Claim 24: "a value that is a pasted note or not hex is refused with exit 2 at parse time, and one that is not 64 hex digits by fo_trust before its check, both tested"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both checks and their tests.

- Parse time: as in Claim 13 (E4, test 16).
- fo_trust: `[[ "$3" =~ ^[0-9a-f]{64}$ ]] || { ...; return 2; }` (`cc-first-open.sh:392`), checked before `fo_check`. The test `run fo_trust "$WS" pid123 "not-a-digest"; [ "$status" -eq 2 ]` (`test/cc-first-open.bats:98-99`) passed in E3.

**Evidence:** `devcontainer-config/cc-first-open.sh:392-393`, `test/cc-first-open.bats:98-100`, `$S/bats-fo-hook.txt`, `$S/bats-funcs.txt`

---

## Claim 25: "Wiring from facc8648, applied as is: `cc-isolated.sh`, `install.sh` PAYLOAD, `hooks/live-verify-gate.sh`, the guide section and refusal row, `test/cc-isolated-functions.bats`, ..."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:54`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the file-level diff from facc8648 to 2dbe0ada. It does not separate main's own test edits since 22e0d3bb from this branch's.

`git diff --stat facc8648 2dbe0ada` shows that cc-isolated.sh, install.sh and the hook are unchanged. The guide (+12/−6) and the launcher tests (+37) differ. The doc's own items 2 and 5 (`:55`, `:58`) record those edits, so "as is" holds only for the three code files. This is the same class as pass-1 A4, which was accepted for the commit message. (paraphrased — no quote available because this is a diff summary across files.)

**Evidence:** `docs/working/research-2026-12-09-first-open-wiring.md:54-58`

---

## Claim 26: "A non-ASCII name in a nested worktree's own name, under its `.claude/`, is counted but not refused (as before)."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers files and links under `.claude/worktrees/café/.claude/`. Also observed: such a worktree's other files are not counted on HEAD (main counted them), as decision 1 intends.

E9: `.claude/worktrees/café/.claude/skills/x/SKILL.md` and `.../.claude/hooks/l` give `nconf=1`, a REC entry and no BAD entry, on both HEAD and main. The non-ASCII test `*/.claude/*([!/])[!\ -~]*` (`:233`) only looks at the segment right after a `.claude/`.

**Evidence:** `devcontainer-config/cc-first-open.sh:233`, `$S/route3.txt`

---

## Claim 27: "The new case in `test/cc-first-open.bats` fails on unit 1's tool, and on three mutants of this one (fo_own reading outside targets; the tree guard removed; fo_variant always false)."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this replicate's own versions of the three mutants (the author's exact mutants are not recorded).

E5:
- the control passes;
- unit 1's tool (main's file) fails;
- `fo_own` printing `$FO_WS/$1` fails;
- the guard forced false fails;
- `fo_variant` returning 1 fails.

**Evidence:** `$S/mutants.sh`, `$S/mut-control.txt`, `$S/mut-unit1.txt`, `$S/mut-own.txt`, `$S/mut-guard.txt`, `$S/mut-variant.txt`

---

## Claim 28: "one paste, run from the claude-workflows checkout on the host. It works in bash and zsh (no inline comments, no `read -p`)."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:76-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers parsing and argv in interactive `zsh -f` (interactive_comments off, history expansion on) and interactive bash, the fixture the paste builds, and HEAD's screen for it. Not established:
- the real install.sh, devcontainer and claude interaction;
- how a terminal delivers a multi-line paste while an interactive program reads the tty;
- whether `ps` exists in the container.

E7, in both shells:
- the stub `cc-isolated` got `argc=1 $T`, then `--trust-config <digest> $T`, then `$T`;
- the fixture's settings parse as `{"hooks":{"Stop":[...,"command":"\"$CLAUDE_PROJECT_DIR\"/hook.sh"}]}]}}`;
- HEAD's fo_launch on the fixture prints the hook `-> hook.sh`, a Digest, "Project settings: OFF" and the `cc-isolated --trust-config` command, so the digest can be acknowledged;
- `'#!/bin/sh...'` inside single quotes was not history-expanded in zsh.

**Evidence:** `$S/paste-sim.sh`, `$S/paste-sim-zsh.txt`, `$S/paste-sim-bash.txt`

---

## Claim 29: "R1: the guard described under Decisions ('Review pass 1'); three new assertions fail on 2dbe0ada."

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** bats stops at the first failing assertion. The other two were checked by E2 routing, not by bats.

- E6: HEAD's test with 2dbe0ada's tool fails at `test/cc-first-open.bats:252` (the `hooks/.envrc`/`café/CLAUDE.md` loop).
- E2 at 2dbe0ada: `.claude/hooks/.envrc` (file and outside link) and `.claude/café/CLAUDE.md` all leave `state=on` with `nconf=0`, so all three assertions would fail.

**Evidence:** `$S/mut-r1.txt`, `$S/route-2dbe.txt`

---

## Claim 30: "`cc-isolated --trust-config DIGEST [REPO]` | load REPO's own Claude Code settings from the next launch"

**Location:** `guides/cc-isolated-usage.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same evidence as Claim 11.

`fo_trust` prints "project settings load from the next launch" (`cc-first-open.sh:412`). The record is read by the next launch's fo_check (`:335`).

**Evidence:** `devcontainer-config/cc-first-open.sh:335`, `:412`, `devcontainer-config/cc-isolated.sh:889`

---

## Claim 31: "Before the note below, the **first-open check** reads the checkout's Claude Code configuration and decides whether the session loads it"

**Location:** `guides/cc-isolated-usage.md:80-83`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order within main(). It does not establish other output in between (the baseline).

`fo_launch` (`cc-isolated.sh:929`) comes after `check_manifest` (`:918`, step 3) and before `if ! is_verified_live; then echo "NOTE: blessed config ..."` (`:964-965`).

**Evidence:** `devcontainer-config/cc-isolated.sh:918-970`

---

## Claim 32: "your harness's user-level hooks, deny rules, skills and `~/.claude/CLAUDE.md` load; the project's settings files, `.mcp.json` servers, skills, subagents, `.claude/rules/` **and its `CLAUDE.md`** do not (probed on Claude Code 2.1.336; every subagent the session starts inherits it)"

**Location:** `guides/cc-isolated-usage.md:226-231`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Claude Code's behaviour. The repo sets only the flag.

(paraphrased — no quote available because the behaviour is inside the Claude Code binary.) Verifying this needs the live probe or the owner's host check.

**Evidence:** `guides/cc-isolated-usage.md:226-231`

---

## Claim 33: "`scripts/lite-review.py` runs in an empty temp directory, and `test/skills/generate-reports.bash` runs in a temp copy of its fixture with `--restricted --safe-mode`."

**Location:** `guides/cc-isolated-usage.md:232-235`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cwd and flags only. It does not establish what those flags do inside Claude Code.

- `scripts/lite-review.py:167`: `with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:`, and `:178`: `cwd=empty_cwd`.
- `test/skills/generate-reports.bash:228`: `--strict-mcp-config --restricted --safe-mode)`; `:249`: `temp_dir=$(mktemp -d)`; `:265`: `cp -R "$fixture_path"/. "$temp_dir"/`; `:285`: `(cd "$temp_dir" && ...`.

**Evidence:** `scripts/lite-review.py:167-178`, `test/skills/generate-reports.bash:228-285`

---

## Claim 34: "A checkout with no `.claude/` settings, skills, subagents, commands or workflows, no link under a `.claude/` and no `.mcp.json` at any depth (in any letter case; the check's code is the full list): there is nothing to run, so its `CLAUDE.md`, `.claude/CLAUDE.md` and `.claude/rules/` load as before, with no screen."

**Location:** `guides/cc-isolated-usage.md:237-241`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the launcher's decision. The listed conditions are not exhaustive, which the sentence itself says. The other blockers are listed names, non-ASCII names under `.claude/` and linked instruction files.

E1: a checkout holding only `.claude/rules/x.md` or `.claude/CLAUDE.md` gives `state=on nconf=0`. fo_launch then prints one line and no screen (`:366-370`).

**Evidence:** `devcontainer-config/cc-first-open.sh:366-370`, `$S/route-head.txt`

---

## Claim 35: "A checkout nested under `.claude/worktrees/` counts its configuration (and a linked instruction file) like any checkout; links, non-ASCII names and instruction or advisory files elsewhere in it (installed packages, say) do not."

**Location:** `guides/cc-isolated-usage.md:241-244`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `.claude/worktrees/NAME/` in exact case only. Anything under `.claude/WORKTREES/` is counted.

E1:
- `AGENTS.md`, `docs/café.md`, `.envrc`, `.vscode/tasks.json`, `.devcontainer` and node_modules links (inside and outside) under `.claude/worktrees/w/` all stay on;
- the worktree's `.claude/hooks/.envrc`, `.mcp.json` and `.claude` link are counted;
- a linked `CLAUDE.md` leaving the checkout is refused.

**Evidence:** `devcontainer-config/cc-first-open.sh:251`, `:287-288`, `$S/route-head.txt`

---

## Claim 36: "Instruction files and their `@` imports are not gated (the screen lists them when one prints), except one that is a link: it counts as configuration, is digested, and cannot be acknowledged if it leaves the checkout."

**Location:** `guides/cc-isolated-usage.md:244-247`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers instruction files outside `.claude/` and in `.claude/rules/` and `.claude/CLAUDE.md`. Its omission concerns instruction names elsewhere under a `.claude/`.

Instruction names elsewhere under a `.claude/` are counted, not just listed. So are instruction names in a configuration tree. The guard at `:287-288` sends `.claude/hooks/AGENTS.md`, `.claude/CLAUDE.local.md` and `.claude/skills/s/CLAUDE.md` to fo_tree, and E1 shows them counted. The guide names only the link exception. The error goes in the safe direction: such files are gated more, not less. A precise version would add "or one under a `.claude/` outside its rules and `CLAUDE.md` (a nested checkout's other files aside)".

**Evidence:** `devcontainer-config/cc-first-open.sh:283-292`, `$S/route-head.txt`

---

## Claim 37: "the check (`cc-first-open.sh`, a hash-checked host tool) reads the checkout with plain file reads, `find` and `jq` (it runs no git and no project code, and reads no file's contents outside the checkout)"

**Location:** `guides/cc-isolated-usage.md:248-251`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same as Claim 2. Not covered: the read of its own `.first-open` record outside the checkout, `stat -L` metadata of outside targets, and the C2 window.

The evidence and runs are as in Claim 2. The record read is `head -n1 "$rec" | cut -f1` (`cc-first-open.sh:335`).

**Evidence:** `devcontainer-config/cc-first-open.sh:216`, `:335`, `$S/imports-head.txt`, `$S/route-head.txt`

---

## Claim 38: "prints, grouped by when each thing acts: ... every settings file in full (up to 200 lines each), then a digest and the command to acknowledge it."

**Location:** `guides/cc-isolated-usage.md:251-258`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** The group order and the 200-line cap match fo_screen (`:343-356`). The imprecise part is the acknowledge command, which is conditional.

The command is printed only when nothing is unacknowledgeable: `if [ "${#FO_BAD[@]}" = 0 ]; then echo "  To turn them on ..."; echo "    cc-isolated --trust-config $FO_DIGEST ..."` (`cc-first-open.sh:382-385`). With anything in FO_BAD, only the digest is printed. A precise version would say "then a digest and, when everything can be acknowledged, the command to acknowledge it."

**Evidence:** `devcontainer-config/cc-first-open.sh:340-357`, `:377-386`

---

## Claim 39a: "records the digest only if it still matches ..., in `~/.config/claude-devcontainer/projects/<project-id>.first-open`, outside every bind mount"

**Location:** `guides/cc-isolated-usage.md:268-271`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Assumes the default config dir. `CLAUDE_DEVC_CONFIG_DIR` relocates it. Not established: a workspace that is itself under `~/.config`.

- `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }` (`:323`).
- `projects_dir` is `$(config_dir)/projects` (`cc-isolated.sh:88-89`).
- `if [ "$3" != "$FO_DIGEST" ]; then ... Nothing recorded` (`:401-404`).
- devcontainer.json mounts two volumes plus `workspaceMount` `source=${localWorkspaceFolder},target=/workspace,type=bind` (`devcontainer.json:77-79`, `:134`).

**Evidence:** `devcontainer-config/cc-first-open.sh:323`, `:401-411`, `devcontainer-config/cc-isolated.sh:88-89`, `devcontainer-config/devcontainer.json:77-79`, `:134`

---

## Claim 39b: "The digest covers path, executable bit and content of every settings file, `.mcp.json`, skill, subagent, command and workflow file, and every in-checkout script a command names."

**Location:** `guides/cc-isolated-usage.md:271-273`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what fo_rec records and who calls it. The imprecise part is what this list leaves out.

`printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"` (`:187`). Each record also includes the resolved path. fo_rec is also called for:
- links, listed names and non-ASCII files under a `.claude/` (fo_tree, `:232`);
- linked instruction files anywhere (fo_linked, `:209`).

So "any change to what the digest covers" (`:292`) also covers those. The listed classes are right but incomplete. A precise version would say "path, resolved path, executable bit and content of every file the check counts (...)".

**Evidence:** `devcontainer-config/cc-first-open.sh:178-189`, `:207-210`, `:230-232`

---

## Claim 40: "What cannot be acknowledged ... a command that is not an in-checkout file or bash/sh/node/python3/python running one ...; a hook ... not anchored at "$CLAUDE_PROJECT_DIR"/ (or /workspace/) ...; a hook type other than command; a settings key the check does not model; a front-matter hooks:/mcpServers: key ...; a device, FIFO or socket ...; an @ in a command, or a $ in an MCP server's command or arguments; a command that starts with an assignment; a project env entry off its short reviewed list ...; a link leaving the checkout, an instruction file or rule included; a configuration name in another letter case or spelling ..., or a non-ASCII name where one stands."

**Location:** `guides/cc-isolated-usage.md:275-290`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed item against fo_cmd, fo_prog, fo_jq, fo_frontmatter_runs, fo_rec and fo_tree. The list is not claimed to be exhaustive (for example, MCP env keys).

| Item | Code |
|---|---|
| reviewed interpreters | `FO_INTERP=' bash sh node python3 python '` (`:30`) |
| anchoring | `:104-106` |
| hook type other than command | `.type == "command"` (`:127`) |
| unmodelled settings key | `"settings key "+$k+" (not on the reviewed list)"` (`:136`) |
| `@` in a command | `:88` |
| `$` or `@` in MCP command or args | `:167` |
| leading assignment | `:92` |
| env list | `FO_ENV_OK` (`:24`) |
| device, FIFO, socket | `:271-272` |
| link leaving the checkout | `fo_rec` (`:181`) and `fo_linked` (`:207-210`); E1 refuses a rules `.envrc` link out of the checkout |
| case, spelling, non-ASCII | fo_tree (`:233`) and catch-all (`:300`) |

**Evidence:** `devcontainer-config/cc-first-open.sh:24-30`, `:86-108`, `:112-174`, `:181`, `:197-203`, `:233`, `:271-272`, `:300`

---

## Claim 41: "anything the check cannot read or model (no jq on the host, an unparseable file, a settings file or .mcp.json over 1 MiB, an unreadable path, more than 5,000 matching files, deeper than 40 levels, either walk over 60 s or failing, or reading the matched files over another 60 s, or any one of them over 64 MiB). To withdraw ... delete the .first-open file the acknowledging command named."

**Location:** `guides/cc-isolated-usage.md:292-297`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the default values and where each is checked. Env overrides change them.

| Limit | Code |
|---|---|
| depth 40, files 5000, 1 MiB, 64 MiB, timeout 60 s | `FO_MAX_DEPTH 40`, `FO_MAX_FILES 5000`, `FO_MAX_BYTES 1048576`, `FO_MAX_READ 67108864`, `FO_TIMEOUT 60` (`:14-18`) |
| no jq | `:328` |
| 1 MiB settings or `.mcp.json` | `:114` |
| unparseable file | `:115` |
| walk failing or over time | `:255-258` |
| too deep | `:259-260` |
| too many files | `:261-262` |
| reads over time | `:266` with `fo_due` |
| any file over 64 MiB | `:273-274`, `:183` |
| withdraw | `fo_trust` prints `To withdraw: rm $(printf '%q' "$rec")` (`:413`) |

**Evidence:** `devcontainer-config/cc-first-open.sh:14-18`, `:114-115`, `:183`, `:255-274`, `:328`, `:413`

---

## Claim 42: "A link to a directory outside every `.claude/` (in a nested checkout's own files too) is not followed, so what lies behind it is not walked."

**Location:** `guides/cc-isolated-usage.md:307-308`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The mechanism holds: find runs without `-L` and does not descend directory links. The imprecise part is the parenthetical's wording.

`find . -maxdepth ...` has no `-L` or `-follow` (`:247`). E1 confirms that links in a nested checkout's other files are neither followed nor counted. The parenthetical says "own files". Elsewhere the guide (`:243`) and the code comment (`:285`) call these the nested checkout's *other* files, as opposed to its own configuration. A directory link inside the nested checkout's own `.claude/` is counted and refused (E1, `.claude/worktrees/w/.claude` link). A reader could take "own files" to include that `.claude/`. Precise wording: "(in a nested checkout's files outside its own `.claude/` too)".

**Evidence:** `devcontainer-config/cc-first-open.sh:247-251`, `:285`, `$S/route-head.txt`

---

## Claim 43: "`ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge` | A host tool the launcher runs or sources (`cc-exit-scan.sh`, `cc-gitdir.sh` or `cc-first-open.sh`) changed since the last bless ...; the launcher will not source the scan."

**Location:** `guides/cc-isolated-usage.md:1177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message text and which actions it applies to. The trust branch's refusal message itself is not tested; the research doc says so.

The message is at `cc-isolated.sh:843`. The guard `[ "$action" != "bless" ] && [ "$action" != "list" ]` (`:842`) covers trust. Sourcing happens only in the success branch (`:752-756`).

**Evidence:** `devcontainer-config/cc-isolated.sh:752-759`, `:842-859`

---

## Claim 44: "HOST TOOLS (decision log row 71). cc-exit-scan.sh, cc-gitdir.sh, cc-push.sh, cc-verify.sh, cc-first-open.sh run on the host ..., so they carry their own trailer, `Host-tool-tested:`" (with the regex, and the guide's matching sentence)

**Location:** `hooks/live-verify-gate.sh:23-24`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the regex, the host_tool_files pin and the guide line at `guides/cc-isolated-usage.md:1066`. It does not establish the hook's known gaps.

`host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`:124`). E3: `ok 51 every host_tool_files entry is gated by the host-tool trailer, none by Live-verified` and `ok 52 ... names exactly host_tool_files`.

**Evidence:** `hooks/live-verify-gate.sh:23-24`, `:124`, `guides/cc-isolated-usage.md:1066`, `$S/bats-fo-hook.txt`

---

## Claim 45: header "reached as cc-isolated.sh sources it"; test "a nested checkout under .claude/worktrees counts only its own configuration; advisory reads stay inside the checkout" and its comments ("the same names under .claude outside a nested checkout still count", "the worktree's own .claude still counts", "a link's target outside is not read", "an instruction name in a case-variant tree counts", "not only the leftmost segment")

**Location:** `test/cc-first-open.bats:3`, `:245-262`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the test's assertions and setup at 04852f1b. The "own .claude" step uses a dangling `.claude` link, so it shows a link counts, not a populated nested `.claude/` (E1 covers that).

`setup()` sources only `cc-isolated.sh` and requires `[ -z "$HOST_TOOLS_ERR" ]` (`:22-23`). The tool loads through `verify_host_tools`' repo-checkout early return (`cc-isolated.sh:253-255`). In E3 the case is `ok 15`. E5 and E6 show it fails on unit 1, on the mutants and on 2dbe0ada.

**Evidence:** `test/cc-first-open.bats:10-26`, `:245-263`, `devcontainer-config/cc-isolated.sh:253-255`, `$S/bats-fo-hook.txt`, `$S/mut-unit1.txt`, `$S/mut-r1.txt`

---

## Claim 46: "the host list is exactly the five tools below (moving a boundary file there would drop its Live-verified gate)"

**Location:** `test/cc-isolated-functions.bats:1031-1032`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count and the pin. It does not establish the parenthetical's rationale.

`[ "$host" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]` (`:1040`) lists five names. E4: test 5 passed.

**Evidence:** `test/cc-isolated-functions.bats:1031-1040`, `$S/bats-funcs.txt`

---

## Claim 47: "The first-open check is sourced by every launch, so --list names it as a refusal too." and "--list with only first-open acknowledgements in projects/ reports no projects, cleanly"

**Location:** `test/cc-isolated-functions.bats:1272`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both tests. It does not establish `--list` with a mix of `.profile` and `.first-open` files.

The `--list` refusal arm checks `cc-first-open.sh` (`cc-isolated.sh:531`). The `*.profile` count is `compgen -G "$pd/*.profile"` (`:550`). E4: tests 10 and 12 passed.

**Evidence:** `test/cc-isolated-functions.bats:1272-1276`, `:1476-1484`, `devcontainer-config/cc-isolated.sh:531`, `:550`, `$S/bats-funcs.txt`

---

## Claim 48: "no project configuration, so the session loads project settings: claude starts with no --setting-sources"; "The check runs before the container starts: its screen precedes the self-probe that follows `up`"; "--trust-config parses its digest, records it with no container, and the next launch starts claude widened"; "A pasted '# note' after the flag is refused at parse time, so its words never act as flags."

**Location:** `test/cc-isolated-functions.bats:1585-1586`, `:1605`, `:1609`, `:1623`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the assertions as written, against the devcontainer stub. "No container" is shown by an empty `DC_LOG`.

E4: the base launch test, plus tests 15 and 16, all passed. They assert:
- `'^devcontainer exec .* claude$'` with no `--setting-sources`;
- `claude --setting-sources user$`;
- `[ ! -s "$DC_LOG" ]` after acknowledging;
- the manifest unchanged after `'#' --bless`.

**Evidence:** `test/cc-isolated-functions.bats:1585-1638`, `$S/bats-funcs.txt`

---

## Claim 49: "The wiring from feat/first-open-check (facc8648, against 22e0d3bb) applied to main unchanged: cc-first-open.sh in host_tool_files, both verify_host_tools calls and sourced after cc-exit-scan.sh; --trust-config DIGEST [WS]; fo_launch before devcontainer up; FO_CLAUDE on the claude exec; the refusal text; --list counts *.profile only; install.sh PAYLOAD; the hook's host_tools; the guide section."

**Location:** `commit 2dbe0ada (message body)`
**Type:** Reference / Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Every listed wiring item is present at 2dbe0ada. The imprecise part is "unchanged". This is pass-1 A4 (Accepted-immutable), not raised as new.

`git diff --stat facc8648 2dbe0ada` shows the guide changed (+12/−6). The test file also differs, partly from main's own edits. The code files are unchanged. (paraphrased — no quote available because this is a diff-stat summary.) The rest of the message also holds:
- the header points at fo_scan, fo_tree and fo_jq (`cc-first-open.sh:11-12` at 2dbe0ada);
- the nested-checkout change, A24, C24 and A25 are confirmed by E1, E5 and E8.

**Evidence:** `devcontainer-config/cc-isolated.sh:215-220`, `:752-756`, `:929`, `:1020`, `$S/route-head.txt`

---

## Claim 50: "R1: the listed-name arm sent instruction and advisory names under any .claude/ to the listing arms, so a link or non-ASCII path there left settings on with no screen. It now sends them to fo_tree ...; A1: --trust-config refuses a pasted '#' note or a non-hex value at parse time, as --profile does (--trust-config '#' --bless ran a bless); C4: the nested-checkout exclusion matches worktrees in exact case; A2, A3: the owner's paste (zsh-safe), comments, guide and research doc."

**Location:** `commit 04852f1b (message body)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers R1, A1, C4 and A2. Claim 14 covers C1 (older bash, Unverifiable). "Comments ... corrected" is verified only as far as Claims 6, 36, 38, 39b and 42 allow (each Mostly accurate).

- R1: E2 shows the defect at 2dbe0ada (on, no screen), and E1 shows the fix at HEAD.
- A1: E4 test 16.
- C4: find `! -path '*/.claude/worktrees/*/*'` (`cc-first-open.sh:251`) and the guard `"/$p" != */.claude/worktrees/*/*` (`:288`). E1 counts `.claude/WORKTREES/w/x`.
- A2: E7.

**Evidence:** `devcontainer-config/cc-first-open.sh:251`, `:287-288`, `devcontainer-config/cc-isolated.sh:803-806`, `$S/route-2dbe.txt`, `$S/route-head.txt`, `$S/bats-funcs.txt`, `$S/paste-sim-zsh.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 6** (`devcontainer-config/cc-first-open.sh:228-229`): fo_tree also refuses non-ASCII names, front matter that names hooks or mcpServers, and links leaving the checkout. "Else listed by what it runs" understates the refusals.
- **Claim 25** (`docs/working/research-2026-12-09-first-open-wiring.md:54`): "applied as is" holds only for the code files. The guide and tests were edited, as the doc's own items 2 and 5 record (A4 class).
- **Claim 36** (`guides/cc-isolated-usage.md:244-247`): instruction names under a `.claude/` (other than its rules and `CLAUDE.md`, and outside a nested checkout's other files) and in config trees are counted, not just listed. The guide names only the link exception.
- **Claim 38** (`guides/cc-isolated-usage.md:251-258`): the acknowledge command is printed only when nothing is unacknowledgeable.
- **Claim 39b** (`guides/cc-isolated-usage.md:271-273`): the digest also covers the resolved path, links, listed names and non-ASCII files under `.claude/`, and linked instruction files.
- **Claim 42** (`guides/cc-isolated-usage.md:307-308`): "in a nested checkout's own files too" should read "files outside its own `.claude/`". Directory links inside its own `.claude/` are counted.
- **Claim 49** (commit 2dbe0ada): "unchanged" (pass-1 A4, accepted-immutable).

### Unverifiable
- **Claim 3b** (`devcontainer-config/cc-first-open.sh:8-9`) and **Claim 32** (`guides/cc-isolated-usage.md:226-231`): what `--setting-sources user` drops in Claude Code. Needs the live probe or the owner's host check.
- **Claim 14** (`devcontainer-config/cc-isolated.sh:1020`, commit C1): safe expansion on bash before 4.4. Execution is required, and no such bash is in the sandbox. It passes on 5.2.15.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report, in the skill's format, returned in full as your final message.
- Answered: yes. All nine claim groups in the brief were checked, with routing executed on HEAD, main and 2dbe0ada, the tests and mutants run, and the paste simulated in zsh and bash.
- Out of scope: C2 and C3 (S1); the real host run of the paste (install, devcontainer, claude); Claude Code's `--setting-sources` semantics; the checked-in rubric file.
- Escalate: nothing blocking. Five Mostly-accurate wording items for the author: Claims 6, 36, 38, 39b and 42.
- Decisions I made: I read "under a .claude/" in the guard comment as exact case, which matches the code and main. I treated the tool reading its own `.first-open` record as outside the "contents outside the checkout" claim and named it in the Scope fields. Execution logs stay in the scratch dir, because the brief forbids writing into the checkout's `docs/reviews/execution-logs/`.
