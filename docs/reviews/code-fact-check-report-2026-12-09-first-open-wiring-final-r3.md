# Code Fact-Check Report

Commit: 04852f1b
**Replication:** k=3 (replicate r3)

**Repository:** /workspace/.worktrees/wt-2026-12-09-first-open-wiring (branch feat/first-open-wiring)
**Scope:** full branch diff `git diff refs/heads/main...HEAD` (merge-base 0eff7593, HEAD 04852f1b), plus commit messages of 2dbe0ada and 04852f1b
**Checked:** 2026-12-09
**Total claims checked:** 30
**Summary:** 24 verified, 5 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

The hallucination pattern log (`docs/reviews/hallucination-patterns.md`) was read. None of its patterns match a claim here. The nearest class is wrong counts and sizes in commit messages, and every number this branch states was recomputed and matches.

Execution artefacts are all under `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-first-open-wiring/fc2r3/` (written `$FC` below):
- **E1, routing probe.** Script `$FC/route.sh`. It builds a fresh checkout for each of 34 fixture paths, runs `fo_check`, and prints FO_NCONF, FO_BAD, FO_INSTR, FO_HOST and the FO_REC count. It ran from cwd `$FC` at 2026-12-10T07:30:27Z against HEAD's tool (`$FC/route-branch.txt`, exit 0) and main's tool (`$FC/route-main.txt`, exit 0), and at 07:33Z against 2dbe0ada's tool (`$FC/route-2dbe.txt`, exit 0).
- **E2, test runs.** From cwd = checkout at 2026-12-10T07:33:14Z (end 07:34:15Z), with TMPDIR=`$FC/tmp`:
  - `bats test/cc-first-open.bats`: exit 0, 26 ok (`$FC/logs/cc-first-open.txt`).
  - `bats test/hooks/live-verify-gate.bats`: exit 0, 45 ok (`$FC/logs/lvg.txt`).
  - `bats -f 'trust-config|first-open|narrowed|host list|host-tools.sha256|--list|launch with no' test/cc-isolated-functions.bats`: exit 0, 7 ok (`$FC/logs/cci.txt`).
  - At 07:34:25Z, `bats -f 'PAYLOAD|enforcement_files' test/cc-isolated-functions.bats`: exit 0, 2 ok (`$FC/logs/cci-pin.txt`).
- **E3, mutants.** `bash $FC/mutants.sh` from cwd `$FC` at 2026-12-10T07:34:04Z. It runs the new nested-checkout case against five configs: HEAD (exit 0), unit 1's tool from main (exit 1), fo_own unguarded (exit 1), guard forced false (exit 1), and fo_variant always false (exit 1). Logs: `$FC/logs/mut-*.txt` and `$FC/logs/mutants-rc.txt`.
- **E4, owner paste.** `bash $FC/paste-probe.sh zsh -f -i` and `bash $FC/paste-probe.sh bash --norc --noprofile -i`, from cwd `$FC` at 2026-12-10T07:33:31Z, both exit 0. They run the research doc's paste verbatim, with `install.sh` and `cc-isolated` stubbed. Logs: `$FC/logs/paste-zsh.txt` and `$FC/logs/paste-bash.txt`.
- **E5, small checks.** At 2026-12-10T07:34:57Z:
  - `scripts/confine-tests.sh --probe` from cwd = checkout: exit 3 (`$FC/logs/confine.txt`).
  - `bash $FC/fo-empty.sh`: exit 0, printed `argc=1` then `argc=3`.
  - The research doc's failure-pattern grep, re-run: same FP list.
- **E6, size counts.** From cwd = checkout, about 07:31Z:
  - pr-prep step 1a's `git diff --numstat ... | awk` gives 324 at 2dbe0ada and 344 at 04852f1b.
  - `wc -l` of cc-isolated.sh gives 1024 on main, 1035 at 2dbe0ada, 1037 at 04852f1b.
  - `wc -l` of cc-first-open.sh gives 398 on main, 412 at 2dbe0ada, 414 at 04852f1b.
  - `wc -l` of install.sh gives 1513 on main and at both commits.
  - Command output was read inline, not saved to a file.

---

## Claim 1: "a host tool (decision log row 71): install.sh's PAYLOAD ships it, the bless hashes it, and cc-isolated.sh checks it (verify_host_tools), then sources it after cc-exit-scan.sh, whose scan_vis it needs, as it needs projects_dir"

**Location:** `devcontainer-config/cc-first-open.sh:1-3`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers PAYLOAD membership, bless hashing via host_tool_files, the launch-time verify-then-source order, and where scan_vis and projects_dir are defined. It does not establish that the hash check runs for a repo checkout: verify_host_tools exempts a directory with install.sh beside it and no manifests.
**Legibility-target:** for-orchestrator-synthesis

- **PAYLOAD.** `devcontainer-config/install.sh:121` has `PAYLOAD=(... cc-verify.sh cc-first-open.sh link-claude-home.sh egress claude-home)`.
- **Bless.** `devcontainer-config/cc-isolated.sh:220` puts `echo "cc-first-open.sh"` in `host_tool_files()`, which `compute_host_tools_manifest` hashes.
- **Verify, then source** (`devcontainer-config/cc-isolated.sh:752-756`):

```bash
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then
  source "$CC_ISOLATED_DIR/cc-exit-scan.sh"
  source "$CC_ISOLATED_DIR/cc-first-open.sh"
```

- **Dependencies.** `scan_vis()` is at `devcontainer-config/cc-exit-scan.sh:1069` and `projects_dir()` at `devcontainer-config/cc-isolated.sh:88`.
- **Tests.** E2's pin tests pass: "every regular file in install.sh's PAYLOAD is hashed by enforcement_files or host_tool_files", and "bless writes host-tools.sha256…", which expects five tool names.

**Evidence:** `devcontainer-config/install.sh:121`, `devcontainer-config/cc-isolated.sh:215-221`, `devcontainer-config/cc-isolated.sh:248-288`, `devcontainer-config/cc-isolated.sh:752-756`, `devcontainer-config/cc-exit-scan.sh:1069`, `$FC/logs/cci.txt`, `$FC/logs/cci-pin.txt`

---

## Claim 2: "it reads the checkout with plain file reads, find and jq (no git, no project code, no file's contents outside the checkout)"

**Location:** `devcontainer-config/cc-first-open.sh:6-7` (repeated in `guides/cc-isolated-usage.md:250-251`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:**
- **Covers:** every read of checkout-reachable content. Each content read (sha256sum, jq, awk, grep) runs only after `fo_rec` or `fo_own` has resolved the path inside `$FO_WSR`, or after `fo_target` has done the same for named scripts.
- **Does not establish:** reads of the tool's own host state, such as `head -n1 "$rec"` on the `.first-open` record outside the checkout (`:335`). Nor does it establish re-resolution between check and read, the C2 window ruled out of scope under S1.

**Legibility-target:** for-orchestrator-synthesis

- **Gated before reads.**
  - Settings and `.mcp.json` run `fo_rec "$p" || continue` before `fo_jq` (`:277`).
  - fo_tree runs `fo_rec "$p" || return 0` before `fo_frontmatter_runs` and `grep` (`:232`).
  - fo_rec refuses a resolved path outside the checkout (`:181`): `case "$r" in "$FO_WSR"/*) ;; *) FO_BAD+=("$1 (a link or path leaving the checkout)"); return 1 ;; esac`.
- **Advisory reads.** These use `"$(fo_own "$p")"`, which gives `/dev/null` for an outside target (`:216`, `:292-296`).
- **Device check.** The size check (`:271-273`) uses `stat -L`, which reads metadata only.
- **Tests.** E3: an unguarded `fo_own` mutant prints the outside `.gitmodules` URL ("never-shown") and fails the new case. HEAD passes it. E2: cc-first-open.bats teardown fails any test that ran the git, npm, python3 or claude shims, and all 26 tests pass.

**Evidence:** `devcontainer-config/cc-first-open.sh:178-189`, `:215-216`, `:230-239`, `:271-299`, `:335`, `$FC/logs/mut-m_own.txt`, `$FC/logs/cc-first-open.txt`

---

## Claim 3: "Off: claude starts with `--setting-sources user` … On: no flag, when the check completes and counts nothing, or the owner acknowledged the digest of what it counts now … Anything counted it cannot model or read keeps settings off (H2)."

**Location:** `devcontainer-config/cc-first-open.sh:7-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_check's on/off decision and the flag the launcher passes. It does not establish what `--setting-sources user` does inside Claude Code (see Claim 15).
**Legibility-target:** for-orchestrator-synthesis

The decision is in `devcontainer-config/cc-first-open.sh:330-335`:

```bash
  [ -z "$FO_ERR" ] || return 0
  if [ "$FO_NCONF" = 0 ]; then FO_STATE=on; return 0; fi
  FO_DIGEST="$(printf '%s\n' cc-first-open-v1 "${FO_REC[@]}" | LC_ALL=C sort -u | sha256sum | cut -d' ' -f1)"
  [ "${#FO_BAD[@]}" = 0 ] || return 0
  ...
  if [ -f "$rec" ] && [ ! -L "$rec" ] && [ "$(head -n1 "$rec" | cut -f1)" = "$FO_DIGEST" ]; then FO_STATE=on; fi
```

An unreadable counted file sets FO_ERR (`:185`), which keeps the state off. E2's launcher cases pass: "a launch on a checkout with an unacknowledged project hook starts claude narrowed" (`claude --setting-sources user`), and the `--trust-config` case (`claude` with no flag after acknowledging).

**Evidence:** `devcontainer-config/cc-first-open.sh:183-185`, `:326-337`, `:363-386`, `$FC/logs/cci.txt`

---

## Claim 4: "fo_own PATH: PATH's resolved file when it is inside the checkout, /dev/null otherwise (the advisory reads)."

**Location:** `devcontainer-config/cc-first-open.sh:215`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fo_own's return value and its use in the `.gitattributes`, `.gitmodules` and `.lfsconfig` reads and the instruction-file `@`-import read. It does not establish whether the import grep should be called "advisory".
**Legibility-target:** for-orchestrator-synthesis

The code is `fo_own() { local r; r="$(readlink -f -- "$FO_WS/$1")" && [[ "$r" == "$FO_WSR"/* ]] || r=/dev/null; printf '%s\n' "$r"; }` (`:216`). Its callers are at `:292`, `:294` and `:296`. In E3 the new case passes on HEAD and fails on the mutant without the guard.

**Evidence:** `devcontainer-config/cc-first-open.sh:216`, `:289-296`, `$FC/logs/mut-head.txt`, `$FC/logs/mut-m_own.txt`

---

## Claim 5: "fo_variant PATH: true when a name right after a .claude/ (settings files, skills, agents, commands, workflows), the .claude/ itself before one, or a .mcp.json is spelled in another case, at any position in PATH."

**Location:** `devcontainer-config/cc-first-open.sh:218-219`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-segment-pair case testing at any depth, which closes rubric C24. It does not establish detection of non-case spellings: those are handled by fo_tree's separate `.mcp.j*([!/])on` and non-ASCII patterns.
**Legibility-target:** for-orchestrator-synthesis

The loop walks every segment (`devcontainer-config/cc-first-open.sh:222-224`):

```bash
  while [ -n "$r" ]; do s="${r%%/*}"; r="${r#*/}"
    [[ "${prev,,}/${s,,}" != .claude/@(settings.json|settings.local.json|skills|agents|commands|workflows) || "$prev/$s" == ".claude/${s,,}" ]] || return 0
    [[ "${s,,}" != .mcp.json || "$s" == .mcp.json ]] || return 0; prev="$s"
```

E1 results:
- `.claude/skills/t/.Claude/skills/x/SKILL.md` and `.claude/skills/t/.claude/Skills/x/SKILL.md` are refused at HEAD ("another case or spelling…"). On main both were counted, not refused.
- `.Claude/skills/a/CLAUDE.md` is refused at HEAD.
- In E3, the always-false mutant fails the new case.

**Evidence:** `devcontainer-config/cc-first-open.sh:220-226`, `$FC/route-branch.txt`, `$FC/route-main.txt`, `$FC/logs/mut-m_variant.txt`

---

## Claim 6: "fo_tree PATH: a file in a skill, subagent, command or workflow tree, or another path the walk took under a .claude/ (fo_scan's case arms say which): counted and digested; refused when a configuration name in it is spelled another way, else listed by what it runs."

**Location:** `devcontainer-config/cc-first-open.sh:228-229`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:**
- **Covers:** fo_tree's counting, digesting and its first refusal branch.
- **Does not establish:** that the reasons named are the only ones. Refusal also follows from fo_rec (a link leaving the checkout, a non-regular file), from a non-ASCII name where a configuration name stands, and from front matter naming hooks or mcpServers. A file that runs nothing is digested but listed nowhere.

**Legibility-target:** for-author

The body is in `devcontainer-config/cc-first-open.sh:232-237`:

```bash
  FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || return 0
  if [[ "/${p,,}" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] || fo_variant "$p"; then
    FO_BAD+=("$p (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)")
  elif [[ "/$p" == */.claude/workflows/* ]]; then FO_RUN+=(...)
  elif [ -f "$FO_WS/$p" ] && fo_frontmatter_runs "$FO_WS/$p"; then FO_BAD+=("$p (front matter names hooks or mcpServers)")
  elif [ -f "$FO_WS/$p" ] && grep -q '!`' "$FO_WS/$p" 2>/dev/null; then FO_RUN+=(...)
```

"Counted and digested" holds only when fo_rec succeeds. A failing fo_rec adds to FO_BAD and no record is written. E1: `.claude/hooks/.envrc` as an outside link gives NCONF=1 and BAD "(a link or path leaving the checkout)" with REC=0. `.claude/hooks/.devcontainer/` gives BAD "(not a regular file)". A plain `.claude/hooks/AGENTS.md` gives NCONF=1 and REC=1, but appears in no group the screen prints.

A precise version would read: "counted; digested when it resolves to a regular file inside the checkout, else refused; refused also for another case or spelling, a non-ASCII name where a configuration name stands, or front matter naming hooks or mcpServers; listed under 'Runs' when it is a workflow or holds a shell line".

**Evidence:** `devcontainer-config/cc-first-open.sh:178-189`, `:230-239`, `$FC/route-branch.txt`

---

## Claim 7: "Listed names count (fo_tree) in a configuration tree of any case, and under a .claude/ but for its rules and CLAUDE.md and a nested checkout's other files (below .claude/worktrees/NAME/, outside its own .claude/)."

**Location:** `devcontainer-config/cc-first-open.sh:284-285`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:**
- **Covers:** the guard's routing for every representative path in the brief.
- **Does not establish:** that "its own .claude/" is the only exception inside a nested checkout. The guard, like the find predicate, matches a `.claude/` (any case) at any depth below `.claude/worktrees/NAME/`, so an installed package's own `.claude/` there counts too. This is the fail-closed direction.

**Legibility-target:** for-author

The guard is in `devcontainer-config/cc-first-open.sh:287-288`:

```bash
        if [[ "/${p,,}" == */.claude/@(skills|agents|commands|workflows)/* ]] || { [[ "/$p" == */.claude/* && "/$p" != */.claude/@(rules/*|CLAUDE.md) ]] &&
             [[ "/$p" != */.claude/worktrees/*/* || "/${p,,}" == */.claude/worktrees/*/.claude/* ]]; }; then fo_tree "$p"; continue; fi ;;&
```

The matching find predicate (`:251`) is `\( ! -path '*/.claude/worktrees/*/*' -o -ipath '*/.claude/worktrees/*/.claude/*' \)`.

E1 results at HEAD:

| Path | Result |
|---|---|
| `.claude/hooks/.envrc` (file) | counted |
| `.claude/hooks/.envrc` (outside link) | refused (leaves the checkout) |
| `.claude/café/CLAUDE.md` | refused (non-ASCII) |
| `.claude/rules/x.md`, `.claude/CLAUDE.md` | listed (INSTR), NCONF=0 |
| `.claude/worktrees/w/AGENTS.md` | listed, NCONF=0 |
| `.claude/worktrees/w/node_modules/.bin/x` (inside or outside link) | not walked |
| `.claude/worktrees/w/.claude/hooks/.envrc` (file) | counted |
| `.claude/worktrees/w/.claude/hooks/.envrc` (outside link) | refused |
| `.Claude/skills/a/CLAUDE.md` | refused |
| `.claude/WORKTREES/w/x` (link) | counted (exact-case exclusion, C4) |
| `.claude/WORKTREES/w/AGENTS.md`, `.claude/Worktrees/w/.envrc` | counted |
| `.claude/worktrees/w/node_modules/pkg/.claude/x` (inside link) | counted (NCONF=1, REC=1) |

The last row is why "its own .claude/" is imprecise. A precise version would read: "… outside any .claude/ within it, in any case".

**Evidence:** `devcontainer-config/cc-first-open.sh:247-254`, `:283-299`, `$FC/route-branch.txt`

---

## Claim 8: "any other path the walk took under a .claude/" (catch-all fo_tree arm)

**Location:** `devcontainer-config/cc-first-open.sh:299`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which walked paths reach `*/.claude|*/.claude/*) fo_tree`. It does not establish the final `*)` arm's "another case or spelling" label for paths outside an exact-case `.claude`, which this diff did not change.
**Legibility-target:** for-orchestrator-synthesis

The arm is `*/.claude|*/.claude/*) fo_tree "$p" ;;` (`:299`). It follows every listed-name arm, so it receives only paths those arms did not end with `continue` or `;;`. In E1 these were links, non-ASCII names, the `WORKTREES` link, and a package `.claude/` link in a worktree, each counted or refused through fo_tree. The `.Claude/settings.json` and `.MCP.json` fixtures fell through to `*)` and were refused, as on main.

**Evidence:** `devcontainer-config/cc-first-open.sh:299-300`, `$FC/route-branch.txt`, `$FC/route-main.txt`

---

## Claim 9: "fo_launch WS PID: called by the launch action before the container starts" and "FO_CLAUDE is read by cc-isolated.sh"

**Location:** `devcontainer-config/cc-first-open.sh:359-362`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the single call site, the only reader, and ordering relative to `devcontainer up`. It does not establish fo_launch's behaviour under `set -e`; it is called as the last command of an `||` list, so errexit is live inside it, and E2's launcher cases pass under it.
**Legibility-target:** for-orchestrator-synthesis

- **Call site.** `devcontainer-config/cc-isolated.sh:929` is `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"`. It runs after `check_manifest` and the `dc` array, and before the baseline, `devcontainer up` (`:982`) and the probe action's `up`.
- **Reader.** `devcontainer-config/cc-isolated.sh:1020` is `devcontainer exec "${dc[@]}" claude ${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"} || rc=$?`. No other caller or reader matched a grep of the launcher.
- **Test.** E2's narrowed-launch test asserts that the screen precedes "Boundary self-probe passed".

**Evidence:** `devcontainer-config/cc-isolated.sh:925-929`, `:982`, `:1020`, `test/cc-isolated-functions.bats:1586-1602`, `$FC/logs/cci.txt`

---

## Claim 10: "Project settings: on (no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude, a nested checkout's other files aside)."

**Location:** `devcontainer-config/cc-first-open.sh:369`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that, whenever this line prints (FO_NCONF=0), none of the named items exists outside a nested checkout's other files. It does not establish that the list is complete: non-ASCII names, listed names under a `.claude/`, linked instruction files and devices also count.
**Legibility-target:** for-orchestrator-synthesis

The line prints only on `FO_STATE=on` with an empty FO_DIGEST, that is FO_NCONF=0 (`:331`, `:366-369`). In E1, every link under a `.claude/` outside the nested-checkout exclusion was counted, so it would have suppressed this line. E2's test 1 matches the exact text with `grep -qF`.

**Evidence:** `devcontainer-config/cc-first-open.sh:331`, `:366-370`, `test/cc-first-open.bats:60`, `$FC/logs/cc-first-open.txt`

---

## Claim 11: "Each step checked: the launcher calls this left of `||`, where errexit is off."

**Location:** `devcontainer-config/cc-first-open.sh:407`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the one launcher call site. It does not establish direct calls from tests: those are plain calls or `run`.
**Legibility-target:** for-orchestrator-synthesis

The call site is `devcontainer-config/cc-isolated.sh:890`: `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi`. fo_trust is left of `||`. The script runs under `set -euo pipefail` (`:82`), and errexit is ignored inside a command left of `||`.

**Evidence:** `devcontainer-config/cc-isolated.sh:82`, `:890`, `devcontainer-config/cc-first-open.sh:390-414`

---

## Claim 12: Usage text "cc-isolated --trust-config DIGEST [WS] / load WS's own Claude Code settings from the next launch, after reading the first-open check a launch prints (guides/cc-isolated-usage.md)"

**Location:** `devcontainer-config/cc-isolated.sh:22-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the flag records the digest and that the next launch widens. It does not establish behaviour once the checkout has changed: fo_trust refuses a mismatched digest, and a later change turns settings off again.
**Legibility-target:** for-orchestrator-synthesis

`usage()` prints the header comment block (`:762`). That block runs from line 2 to the first non-comment line, so it contains these three lines. E2's `--trust-config` case acknowledges a digest, and the next launch prints "Project settings: on (you acknowledged digest …)" and runs `claude` with no flag.

**Evidence:** `devcontainer-config/cc-isolated.sh:2-31`, `:760-763`, `test/cc-isolated-functions.bats:1609-1639`, `$FC/logs/cci.txt`

---

## Claim 13: "the launcher refuses on the three files it runs or sources (and only warns on cc-push)"

**Location:** `devcontainer-config/cc-isolated.sh:521-522`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file list `--list` checks against what the launcher's load-time check uses. It does not establish cc-push's own self-check.
**Legibility-target:** for-orchestrator-synthesis

The two lists match:
- `--list` (`:531`): `lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)" || true`.
- Load time (`:752`): the same three files.

cc-exit-scan.sh sources cc-gitdir.sh (`devcontainer-config/cc-exit-scan.sh:12`). E2's "--list reports host-tool state…" passes, including the new assertion `launches refuse: …cc-first-open.sh changed`.

**Evidence:** `devcontainer-config/cc-isolated.sh:521-531`, `:752`, `devcontainer-config/cc-exit-scan.sh:11-12`, `test/cc-isolated-functions.bats:1272-1276`, `$FC/logs/cci.txt`

---

## Claim 14: "Both it and the cc-gitdir.sh it sources are host tools, checked against host-tools.sha256 first: sourcing runs a file's top level. When the check fails the scan is not loaded"

**Location:** `devcontainer-config/cc-isolated.sh:746-748`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the unchanged comment directly above the edited check. It does not establish that the comment describes the full set; it names two files where the check below it now covers three.
**Legibility-target:** for-author

The check this comment introduces now also verifies and sources `cc-first-open.sh` (`:752-756`, quoted in Claim 1). When the check fails, the first-open check is not loaded either. The comment still names only cc-exit-scan.sh ("it") and cc-gitdir.sh, and says only "the scan is not loaded". Nothing in it is false, but a reader learns about only two of the three sourced files. A precise version would read: "It, the cc-gitdir.sh it sources and cc-first-open.sh are host tools… When the check fails neither the scan nor the first-open check is loaded".

**Evidence:** `devcontainer-config/cc-isolated.sh:743-756`

---

## Claim 15: "Checked here, as --profile's value is: a note's later words must never act as flags."

**Location:** `devcontainer-config/cc-isolated.sh:804-805`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:**
- **Covers:** a `#` value, a flag-shaped value (any `-` is non-hex), and empty or missing values, all refused with exit 2 at parse time.
- **Does not establish:** length. A short all-hex value passes the parse, and fo_trust then refuses it with exit 2. A hex value followed by a real flag (`--trust-config abcd --bless`) changes the action under the parser's last-flag-wins rule, which predates this diff and involves no pasted note.

**Legibility-target:** for-orchestrator-synthesis

The parse check is in `devcontainer-config/cc-isolated.sh:803-806`:

```bash
      --trust-config) [ $# -ge 2 ] || arg_usage_error "--trust-config needs the digest a launch printed."
                    case "$2" in \#*) pasted_note_error "$2" "a digest" ;; *[!0-9a-f]*|'') arg_usage_error "--trust-config needs the 64-hex digest a launch printed." ;; esac
                    action="trust"; fo_digest="$2"; shift 2 ;;
```

A note that follows a valid digest starts with a `#` word, which the positional arm refuses (`:827`). E2's `--trust-config` case checks four inputs, all exit 2 with the manifest unchanged: `'#' --bless`, `--bless` as the value, `nothex`, and a missing value. The fo_trust length refusal is tested at `test/cc-first-open.bats:98-99`.

**Evidence:** `devcontainer-config/cc-isolated.sh:775-787`, `:803-806`, `:827`, `devcontainer-config/cc-first-open.sh:392`, `test/cc-isolated-functions.bats:1619-1627`, `$FC/logs/cci.txt`

---

## Claim 16: `${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"}` expands safely when empty under `set -u` (04852f1b, C1)

**Location:** `devcontainer-config/cc-isolated.sh:1020`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2 here, where an empty array gives no word and a two-element array gives two words. It does not establish behaviour on bash older than 4.4: no such shell was available. The `${a[@]+…}` idiom is the standard form for that case.
**Legibility-target:** for-orchestrator-synthesis

E5's `$FC/fo-empty.sh` runs under `set -u` and prints `argc=1` for an empty FO_CLAUDE and `argc=3` for `(--setting-sources user)`, each counting a leading `x`. E2 checks both exec lines: `claude$` when widened and `claude --setting-sources user$` when narrowed.

**Evidence:** `devcontainer-config/cc-isolated.sh:1020`, `$FC/fo-empty.sh`, `$FC/logs/cci.txt`

---

## Claim 17: "The harness's two keep project settings out by other means: scripts/lite-review.py runs in an empty temp directory, and test/skills/generate-reports.bash runs in a temp copy of its fixture with --restricted --safe-mode."

**Location:** `guides/cc-isolated-usage.md:232-235`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cwd and flags of the two headless callers. It does not establish what those flags do inside Claude Code.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/lite-review.py:167`: `with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:`, then `:178` `cwd=empty_cwd,  # empty non-repo dir`.
- `test/skills/generate-reports.bash:228`: `--strict-mcp-config --restricted --safe-mode)`.
- `:249`: `temp_dir=$(mktemp -d)`.
- `:265`: `cp -R "$fixture_path"/. "$temp_dir"/`.

**Evidence:** `scripts/lite-review.py:167-178`, `test/skills/generate-reports.bash:228-265`

---

## Claim 18: "your harness's user-level hooks, deny rules, skills and ~/.claude/CLAUDE.md load; the project's settings files, .mcp.json servers, skills, subagents, .claude/rules/ and its CLAUDE.md do not (probed on Claude Code 2.1.336; every subagent the session starts inherits it)"

**Location:** `guides/cc-isolated-usage.md:227-231` (also `devcontainer-config/cc-first-open.sh:8-9`)
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the launcher passes the flag (verified in Claim 3). It does not establish Claude Code's handling of `--setting-sources user`, which is external.
**Legibility-target:** for-orchestrator-synthesis

Checking this needs a live Claude Code 2.1.336 session in the container. That is the owner's host check under the research doc's "For the dev cycle" heading, and it pays the commits' `Live-verified: no` and `Host-tool-tested: no` trailers (paraphrased — no quote available because the claim concerns an external binary's behaviour, not code in this repo).

**Evidence:** `guides/cc-isolated-usage.md:227-231`, `docs/working/research-2026-12-09-first-open-wiring.md:74-88`

---

## Claim 19: "A checkout nested under .claude/worktrees/ counts its configuration (and a linked instruction file) like any checkout; links, non-ASCII names and instruction or advisory files elsewhere in it (installed packages, say) do not."

**Location:** `guides/cc-isolated-usage.md:241-244`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:**
- **Covers:** the nested checkout's root-level `.claude/`, its `.mcp.json`, a linked instruction file, and its plain files and `node_modules/.bin` links.
- **Does not establish:** that installed packages are always exempt. A `.claude/` inside a package (for example `node_modules/pkg/.claude/`) is treated as configuration, so its links, non-ASCII names and instruction or advisory names count.

**Legibility-target:** for-author

E1 at HEAD:
- Not counted: `.claude/worktrees/w/AGENTS.md`, `.envrc`, `docs/café.md`, and `node_modules/.bin/x` (inside or outside link).
- Counted: `.claude/worktrees/w/.claude/hooks/.envrc`, and the outside link `.claude/worktrees/w/CLAUDE.md` (NCONF=1, refused).
- Counted against the sentence: `.claude/worktrees/w/node_modules/pkg/.claude/x` (inside link), NCONF=1.

The predicate is `-ipath '*/.claude/worktrees/*/.claude/*'` (`devcontainer-config/cc-first-open.sh:251`), where `*` matches `/`. Behaviour fails closed. A precise version would say "elsewhere in it, outside any `.claude/` (installed packages, say)".

**Evidence:** `devcontainer-config/cc-first-open.sh:251`, `:287-288`, `$FC/route-branch.txt`

---

## Claim 20: "Instruction files and their @ imports are not gated (the screen lists them when one prints), except one that is a link: it counts as configuration, is digested, and cannot be acknowledged if it leaves the checkout."

**Location:** `guides/cc-isolated-usage.md:244-246`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:**
- **Covers:** instruction files at the checkout's own level, in `.claude/rules/`, at `.claude/CLAUDE.md`, and the link exception.
- **Does not establish:** that the link is the only exception. An instruction-named file under a `.claude/` other than its rules and `CLAUDE.md`, or in a configuration tree of any case, is counted and digested (and refused if variant-cased or non-ASCII), as R1's fix intends.

**Legibility-target:** for-author

E1 at HEAD:
- `.claude/hooks/AGENTS.md`: NCONF=1, REC=1, INSTR empty.
- `.claude/café/CLAUDE.md`: refused.
- `.Claude/skills/a/CLAUDE.md`: refused.
- `CLAUDE.md` at root, `.claude/rules/x.md`, `.claude/CLAUDE.md`: listed only.

The routing is at `devcontainer-config/cc-first-open.sh:287-289` (quoted in Claim 7). A precise version would add: "or one under a `.claude/` other than its rules and CLAUDE.md, which counts with the configuration around it".

**Evidence:** `devcontainer-config/cc-first-open.sh:283-292`, `$FC/route-branch.txt`

---

## Claim 21: "prints, grouped by when each thing acts: what runs … what cannot be acknowledged … every settings file in full (up to 200 lines each), then a digest and the command to acknowledge it. Every string from the checkout is escaped to one line. The session still starts, narrowed."

**Location:** `guides/cc-isolated-usage.md:248-260`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers group order, the 200-line cap, the digest line and the return-0 path. It does not establish that the command always prints: it is printed only when nothing is unacknowledgeable (`[ "${#FO_BAD[@]}" = 0 ]`), and the "Cannot be acknowledged" group says why. "Escaped to one line" means per line for the full settings print, which goes through `jq . | scan_vis`.
**Legibility-target:** for-orchestrator-synthesis

- **Group order.** fo_screen prints groups in this order: RUN, BAD, FETCH, INSTR, INSTALL, UNUSED, HOST, HIDE, GIT, then settings with `if (NR <= 200) print` (`devcontainer-config/cc-first-open.sh:343-355`).
- **Digest and command.** fo_launch prints `echo "Digest: $FO_DIGEST"` (`:378`), and prints the command only under `if [ "${#FO_BAD[@]}" = 0 ]` (`:382-385`).
- **Escaping.** Strings go through `fo_vis` (`:36-40`).

**Evidence:** `devcontainer-config/cc-first-open.sh:36-40`, `:340-386`

---

## Claim 22: "records the digest only if it still matches … in ~/.config/claude-devcontainer/projects/<project-id>.first-open, outside every bind mount. The digest covers path, executable bit and content of every settings file, .mcp.json, skill, subagent, command and workflow file, and every in-checkout script a command names."

**Location:** `guides/cc-isolated-usage.md:268-273`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match check, record path and the record fields of the named items. It does not establish that the list is complete: the digest also covers other counted files (links and listed names under a `.claude/`, linked instruction files) and each record's resolved path. The override log already records the screen not naming every digested file.
**Legibility-target:** for-orchestrator-synthesis

- **Record and path.** `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }` (`:323`), with `projects_dir` = `$(config_dir)/projects` and `config_dir` defaulting to `$HOME/.config/claude-devcontainer` (`devcontainer-config/cc-isolated.sh:85-89`).
- **Match check.** `if [ "$3" != "$FO_DIGEST" ]; then echo "ERROR: the checkout changed…"` (`:401`).
- **Record fields.** `printf -v q '%q\t%q\t%s\t%s' "$1" "${r#"$FO_WSR"/}" "$x" "$h"` (`:187`). Named scripts are digested through `for p in "${FO_NAMED[@]}"; do … fo_rec "$p"` (`:304`).
- **Test.** E2's `--trust-config` case acknowledges and then widens.

**Evidence:** `devcontainer-config/cc-first-open.sh:187`, `:304`, `:323`, `:390-414`, `devcontainer-config/cc-isolated.sh:84-89`, `$FC/logs/cci.txt`

---

## Claim 23: The "What cannot be acknowledged" list and the "What turns settings off again" limits (1 MiB, 5,000 files, 40 levels, 60 s per walk and for reads, 64 MiB)

**Location:** `guides/cc-isolated-usage.md:275-298`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the constants, the refusal reasons quoted, and the find/depth/count error paths. It does not establish each item's Claude Code rationale (for example that Claude Code expands `$` in `.mcp.json`).
**Legibility-target:** for-orchestrator-synthesis

- **Constants** (`devcontainer-config/cc-first-open.sh:14-18`): `FO_MAX_DEPTH=40`, `FO_MAX_FILES=5000`, `FO_MAX_BYTES=1048576` (1 MiB, checked in fo_jq `:114`), `FO_MAX_READ=67108864` (64 MiB), `FO_TIMEOUT=60`.
- **Error paths.** Walk timeout or failure, depth, and file count are at `:255-263`. The reads deadline is `FO_END=$((SECONDS + FO_TIMEOUT))` (`:266`).
- **Refusal reasons.** `@` is refused at `:88`, a leading assignment at `:92`, an unanchored relative path at `:105`, `$` or `@` in MCP argv at `:167`, front-matter marks at `:200-201`, env keys outside FO_ENV_OK at `:24`, a link leaving the checkout at `:181`, and devices at `:271-272`.
- **Withdrawing.** The rm line is printed at `:413`.
- **Tests.** E2's cc-first-open.bats exercises these (26 ok).

**Evidence:** `devcontainer-config/cc-first-open.sh:14-30`, `:86-108`, `:112-174`, `:197-203`, `:255-274`, `:413`, `$FC/logs/cc-first-open.txt`

---

## Claim 24: "A link to a directory outside every .claude/ (in a nested checkout's own files too) is not followed, so what lies behind it is not walked."

**Location:** `guides/cc-isolated-usage.md:307-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers find's default non-following of links. It does not establish handling of a directory link under a `.claude/`: it is counted and refused as not a regular file, or as leaving the checkout.
**Legibility-target:** for-orchestrator-synthesis

The walk is `find . -maxdepth …` with no `-L` or `-follow` (`devcontainer-config/cc-first-open.sh:247`). In E1, the inside and outside `node_modules/.bin/x` links in the nested checkout produced no record.

**Evidence:** `devcontainer-config/cc-first-open.sh:247-254`, `$FC/route-branch.txt`

---

## Claim 25: Usage-table row, step 3 ("Before the note below, the first-open check reads…"), the refusal row ("A host tool the launcher runs or sources (cc-exit-scan.sh, cc-gitdir.sh or cc-first-open.sh) … refusing to launch, probe, register or acknowledge"), and the gate paragraph's host-tool list

**Location:** `guides/cc-isolated-usage.md:30`, `:80-83`, `:1066`, `:1177`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message text, the three-file list, the order of fo_launch before the not-verified-live NOTE, and the hook's host-tool list. It does not establish the refusal branch by test: the research doc says it is untested by its message.
**Legibility-target:** for-orchestrator-synthesis

- **Refusal message.** `devcontainer-config/cc-isolated.sh:843` reads `echo "ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge:" >&2`. It is reached for every action except bless and list, which includes trust.
- **Order.** fo_launch (`:929`) comes before the `is_verified_live` NOTE (`:966-972`).
- **Hook list.** The regex at `hooks/live-verify-gate.sh:124` names the same five tools as the gate paragraph. E2's lvg pin passes.

**Evidence:** `devcontainer-config/cc-isolated.sh:842-858`, `:929`, `:966-972`, `hooks/live-verify-gate.sh:124`, `$FC/logs/lvg.txt`

---

## Claim 26: Hook header "cc-exit-scan.sh, cc-gitdir.sh, cc-push.sh, cc-verify.sh, cc-first-open.sh run on the host…" and `host_tools` regex; install.sh PAYLOAD

**Location:** `hooks/live-verify-gate.sh:23-24`, `hooks/live-verify-gate.sh:124`, `devcontainer-config/install.sh:121`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers list equality with host_tool_files and PAYLOAD membership. It does not establish the hook's known index-only gaps, which are documented elsewhere.
**Legibility-target:** for-orchestrator-synthesis

The regex is `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` (`:124`). E2's tests pass:
- `ok 26 the hook's host_tools regex names exactly host_tool_files, no more`
- the PAYLOAD/enforcement pin

**Evidence:** `hooks/live-verify-gate.sh:23-24`, `:124`, `devcontainer-config/install.sh:121`, `$FC/logs/lvg.txt`, `$FC/logs/cci-pin.txt`

---

## Claim 27: Test names and comments

The claims checked:
- `test/cc-first-open.bats:3`: "reached as cc-isolated.sh sources it".
- The nested-checkout case name, "a nested checkout under .claude/worktrees counts only its own configuration; advisory reads stay inside the checkout", and its inline comments.
- `test/cc-isolated-functions.bats:1031`: "the host list is exactly the five tools below".
- `test/cc-isolated-functions.bats:1272`: "sourced by every launch".
- The `--trust-config` case name and its "refused at parse time" comment.

**Location:** `test/cc-first-open.bats:3`, `test/cc-first-open.bats:245-263`, `test/cc-isolated-functions.bats:1031-1040`, `:1272`, `:1609-1639`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name and comment against its assertions and a passing run. It does not establish that "advisory reads stay inside the checkout" is tested for every advisory arm: only `.gitmodules` is exercised.
**Legibility-target:** for-orchestrator-synthesis

- **Sourcing.** `setup()` sources only `cc-isolated.sh` and fails if `HOST_TOOLS_ERR` is set (`:21-23`).
- **Five tools.** The assertion below the comment is `[ "$host" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]`.
- **Runs.** The nested case passes on HEAD and fails on unit 1's tool and on all three mutants (E3). Every named launcher case passes (E2).

**Evidence:** `test/cc-first-open.bats:10-26`, `:245-263`, `test/cc-isolated-functions.bats:1031-1040`, `:1269-1276`, `:1609-1639`, `$FC/logs/mut-*.txt`, `$FC/logs/cci.txt`

---

## Claim 28: Research doc. Decision 1 option A and pre-mortem 3: "below .claude/worktrees/<name>/ but outside its own .claude/, links, non-ASCII names and instruction or advisory names are no longer counted …; everywhere else the routing is main's"; plus "Review pass 1 … main's routing outside the nested checkout"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:23`, `:39`, `:48`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:**
- **Covers:** the E1 comparison of HEAD with main over 34 paths. Outside the nested checkout, the only differences are the intended case-variant refusals (A24 `.Claude/skills/a/CLAUDE.md`, C24 inner-segment variants), which the doc records separately.
- **Does not establish:** "outside its own .claude/". As in Claim 7, any `.claude/` at any depth in the nested checkout is counted.

**Legibility-target:** for-author

E1 `route-main.txt` vs `route-branch.txt`:
- Main counts every nested-checkout path, including `AGENTS.md`, `.envrc`, the `node_modules` links and `docs/café.md`. HEAD counts only `.claude/worktrees/w/.claude/…`, the outside-link `CLAUDE.md`, and `node_modules/pkg/.claude/x`.
- Every non-nested row is identical except `.Claude/skills/a/CLAUDE.md` (main lists it, HEAD refuses it) and the two inner-variant SKILL.md paths (main counts them, HEAD refuses them).

The pass-1 wording "a link or a non-ASCII path such as `.claude/café/CLAUDE.md` was no longer counted" is confirmed: 2dbe0ada's tool gives `.claude/café/CLAUDE.md` NCONF=0 and lists the outside `.claude/hooks/.envrc` link as HOST with NCONF=0.

**Evidence:** `$FC/route-main.txt`, `$FC/route-branch.txt`, `$FC/route-2dbe.txt`

---

## Claim 29: Research doc numbers and verification lines

The numbers checked:
- Sizes: 1024 to 1035, then 1037; install.sh stays at 1513; the tool 398, then 412, then 414.
- Changed code lines: 324 before review, 344 after.
- `confine-tests --probe` exit 3.
- "fails on unit 1's tool, and on three mutants".
- "three new assertions fail on 2dbe0ada".
- The failure-pattern FP list.
- Pre-mortem 2 and 5.

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:8`, `:37-38`, `:47`, `:50`, `:69-72`, `:96-99`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each number and each test claim by recomputation (E1, E3, E5, E6). It does not establish that the author's three mutants are byte-identical to the three re-created here from the doc's descriptions.
**Legibility-target:** for-orchestrator-synthesis

- **Sizes and counts.** E6's step-1a count prints 324 at 2dbe0ada and 344 at 04852f1b. The `wc -l` values match every figure.
- **Confinement probe.** E5's probe prints "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." with exit 3.
- **FP list.** The re-run grep yields FP-011 … FP-210, identical to the doc.
- **Mutants.** E3: unit 1's tool and all three mutants fail the new case.
- **Pass-1 assertions.** 2dbe0ada's tool leaves the three pass-1 fixtures (`.claude/hooks/.envrc` file, `.claude/café/CLAUDE.md`, the outside `.envrc` link) at NCONF=0. So the three `narrowed` assertions fail there.
- **Pre-mortem 5.** Parse refusal is tested (Claim 15), and fo_trust's 64-hex refusal at `test/cc-first-open.bats:98-99`.

**Evidence:** `$FC/route-2dbe.txt`, `$FC/logs/mutants-rc.txt`, `$FC/logs/confine.txt`, `$FC/logs/mut-*.txt`, `test/cc-first-open.bats:98-99`

---

## Claim 30: "For the dev cycle" paste: "one paste … It works in bash and zsh (no inline comments, no `read -p`)"

**Location:** `docs/working/research-2026-12-09-first-open-wiring.md:76-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:**
- **Covers:** the paste's syntax and argument shape in interactive bash 5.2 and interactive zsh with `-f` (interactive_comments off). Each `cc-isolated` call gets exactly the intended argv, the fixture's hook JSON parses to `"$CLAUDE_PROJECT_DIR"/hook.sh`, and the shell returns to the start directory.
- **Does not establish** that the block works pasted all at once. Three things read the terminal mid-paste: install.sh's y/N `read -r reply` (`devcontainer-config/install.sh:446`), claude's TUI in the first launch, and `read -r D`. They consume later pasted lines unless the terminal delivers the paste as one edit buffer (bracketed paste, the default in current zsh and bash ≥ 5.1). The probe's stdin was a file, so it took the digest from the next input line.
- **Also not established:** a host `git commit` without a configured identity, and the real launcher's behaviour.

**Legibility-target:** for-author

E4 with stubs:
- In both shells the probe shows `CC-ISOLATED-STUB argc=1 args=[<T>]`, then `argc=3 args=[--trust-config abcdef0123 <T>]`, then `argc=1` again. The shell then prints `PWD-AFTER=…/repo` and exits 0.
- `jq -r` of the fixture's settings prints `"$CLAUDE_PROJECT_DIR"/hook.sh`. That anchored in-checkout command is acknowledgeable, per fo_cmd's `@R` mapping (`devcontainer-config/cc-first-open.sh:89`, `:104-107`).

**Evidence:** `docs/working/research-2026-12-09-first-open-wiring.md:76-88`, `devcontainer-config/install.sh:446`, `$FC/paste-probe.sh`, `$FC/logs/paste-zsh.txt`, `$FC/logs/paste-bash.txt`

---

## Claim 31: Commit 2dbe0ada "The wiring from feat/first-open-check (facc8648, against 22e0d3bb) applied to main unchanged"; rest of 2dbe0ada and all of 04852f1b's body

**Location:** commit `2dbe0ada` and commit `04852f1b` (messages)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:**
- **Covers:** every itemised statement in both messages, checked against the code and E1–E6.
- **Does not establish:** 2dbe0ada's "applied to main unchanged". Per pass-1 rubric A4, the guide section and launcher tests were edited after applying. That row is already Accepted-immutable, so this is not re-raised as a fix item.

**Legibility-target:** for-orchestrator-synthesis

2dbe0ada's other items match the code:
- cc-first-open.sh in host_tool_files and in both verify calls, sourced after cc-exit-scan.sh.
- `--trust-config DIGEST [WS]`.
- fo_launch before `devcontainer up`.
- FO_CLAUDE on the exec.
- `--list` counts `*.profile` only (`compgen -G "$pd/*.profile"`, `devcontainer-config/cc-isolated.sh:550`).
- PAYLOAD and the hook regex.
- "grows 11 lines".

04852f1b's items also hold:
- R1: E1 diff between 2dbe0ada and HEAD.
- A1: Claim 15.
- C1: Claim 16.
- C4: `.claude/WORKTREES/…` is counted at HEAD.
- The zsh-safe paste: Claim 30.

**Evidence:** `git log -2 --format=%B 04852f1b`, `devcontainer-config/cc-isolated.sh:550`, `$FC/route-2dbe.txt`, `$FC/route-branch.txt`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md` (row A4)

---

Note on the count: the header says 30 claims, but Claim 31 above makes 31 sections. Claim 31 is a Mostly accurate already accepted under rubric A4, so the tallies would be 24 verified, 6 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable. Use those corrected figures when merging.

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 6** (`devcontainer-config/cc-first-open.sh:228-229`): fo_tree's comment names one refusal reason and "listed by what it runs". It also refuses outside links, non-regular files, non-ASCII names and front-matter hooks or mcpServers. "Digested" holds only when fo_rec succeeds, and a file that runs nothing is listed nowhere.
- **Claim 7** (`devcontainer-config/cc-first-open.sh:284-285`): "outside its own .claude/" is too narrow. Any `.claude/` at any depth in the nested checkout, in any case (for example `node_modules/pkg/.claude/`), is counted. This fails closed.
- **Claim 14** (`devcontainer-config/cc-isolated.sh:746-748`): the unchanged "Both it and the cc-gitdir.sh…" comment above the edited check omits cc-first-open.sh, which is now verified and sourced there too.
- **Claim 19** (`guides/cc-isolated-usage.md:241-244`): "(installed packages, say) do not" has the same exception as Claim 7: a package's own `.claude/` counts.
- **Claim 20** (`guides/cc-isolated-usage.md:244-246`): "Instruction files … are not gated, except one that is a link" omits instruction-named files under a `.claude/` (outside its rules and CLAUDE.md) or in a configuration tree. Those count, which is R1's fix.
- **Claim 28** (`docs/working/research-2026-12-09-first-open-wiring.md:23,48`): decision 1 and pre-mortem 3 use the same "its own .claude/" wording as Claim 7.
- **Claim 31** (commit 2dbe0ada): "applied to main unchanged". This is pass-1 A4, already Accepted-immutable.

### Unverifiable
- **Claim 18** (`guides/cc-isolated-usage.md:227-231`): what `--setting-sources user` loads inside Claude Code needs the owner's live host check.

All pass-1 fixes hold at 04852f1b:
- **R1:** listed names under `.claude/` are counted again, with main's routing outside the nested checkout.
- **A1:** the parse-time check is executed and holds.
- **C1:** the empty-array expansion is safe.
- **C4:** the `worktrees` match is exact-case.
- **A2:** the paste runs in interactive zsh with interactive_comments off and in bash.

No new behavioural defect was found. No hallucination-pattern entry is warranted.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report, in the skill's format, returned in full as your final message.
- Answered: yes. All nine claim areas in the brief were checked, and routing was executed for every path the brief listed and compared with main's and 2dbe0ada's tools.
- Out of scope: C2 and C3 (S1); bash before 4.4 not available; real host or container runs (the owner's check).
- Escalate: Claims 7, 19 and 28 share one wording imprecision (any nested `.claude/` counts, not only the worktree's own); fix the three together. Claim 30's residual: the paste relies on bracketed paste because install.sh's y/N and claude read the terminal.
- Decisions I made: I used "for-orchestrator-synthesis" on Verified and Unverifiable claims and "for-author" on the actionable Mostly-accurate ones, except Claim 31, which is already accepted. I re-created the research doc's three mutants from its descriptions; they are not the author's exact edits.
