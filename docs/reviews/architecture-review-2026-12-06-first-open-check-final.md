Commit: d7a87e99

# Architecture Review — feat/first-open-check (review-fix loop pass 3, final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (10 files); structural focus on `devcontainer-config/cc-first-open.sh` (new, 389 lines) and its seam with `devcontainer-config/cc-isolated.sh`
**Date:** 2026-12-06
**Based on:** Stage-1 code fact-check, k=3, pass 3 at d7a87e99 (Claims Requiring Attention of replicates r1-r3); pass-2 report `docs/reviews/architecture-review-2026-12-06-first-open-check.md` (Commit: 6f46d46a)

Scope check: in scope under **module structure** (a new sourced host-tool module), **public API** (the `--trust-config DIGEST [REPO]` CLI action) and **data models** (the persisted `<pid>.first-open` acknowledgement record). Docs, research and test edits are read as context only.

Trust-boundary cross-reference: the most recent `docs/reviews/security-review-*.md` is `security-review-2026-12-06-first-open-check.md` (Commit: `6f46d46a` — security review predates this diff's fix commit cdc29a3d; boundaries may be stale). Its map labels B1 (checkout → scan/model/digest → `FO_CLAUDE`), B2 (checkout strings → screen), B3 (owner `--trust-config` → `fo_trust` → record), B4 (command path → `fo_target`) and B5 (installed copy → `verify_host_tools` → sourced). Finding 1 below sits on B5. No recommendation here moves a boundary.

## Pass-2 findings: status at d7a87e99

| Pass-2 # | Finding | Status | Evidence |
|---|---|---|---|
| 1 | `fo_trust` relied on errexit its call site disables | **Fixed** | `cc-first-open.sh:382-386`: `# Each step checked: the launcher calls this left of \`\|\|\`, where errexit is off.` / `if ! { mkdir -p -- "$(projects_dir)" && tmp="$(mktemp ...)" && printf ... > "$tmp" && mv -f -- "$tmp" "$rec"; }; then ... return 1` (`tmp=""` initialised in the `local` line) |
| 2 | `.first-open` records broke `list_projects`' "non-empty dir means a `*.profile` exists" assumption | **Fixed (reader side)** | `cc-isolated.sh:550`: `if [ ! -d "$pd" ] \|\| ! compgen -G "$pd/*.profile" > /dev/null; then`. The records still share `projects/` with the egress profiles, and `--list` still shows no acknowledgements (see Finding 5) |
| 3 | Narrowed `FO_CLAUDE` default existed only inside `fo_launch` | **Fixed** | `cc-first-open.sh:39`: `FO_CLAUDE=(--setting-sources user)          # narrowed until fo_launch widens it`; `fo_launch` still re-narrows at entry (`:339`) |
| 4 | Undeclared callback into the launcher | **Partly fixed** | Header `:21`: `# Needs scan_vis (cc-exit-scan.sh) and projects_dir (cc-isolated.sh) defined.` The contract is now written down; the upward dependency remains, accepted at this size |
| 5 | Env-overridable tunables and `FO_JQ` | **Open** | Carried as Finding 2 |
| 6 | Registration list duplicated, not derived | **Open, and has now bitten** | See Finding 1 |
| 7-8 | S8 growth / GATE_CODE | Informational; re-measured in Finding 6 | — |
| 9 | `--trust-config` passes launch-only preconditions | **Open** | Carried as Finding 4 |

## Dependency Map

- `cc-isolated.sh` (launcher, 1035 lines) → verifies `cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh` against `host-tools.sha256` and only then sources `cc-exit-scan.sh` and `cc-first-open.sh` (`:752-756`), so H1 holds for the new module. On a failed check `main` refuses every action but `--bless`/`--list` (`:840`), and the message now names "acknowledge" too.
- `cc-isolated.sh` → `cc-first-open.sh`: `fo_trust` (`:887`), `fo_launch` (`:927`), reads `FO_CLAUDE` at the `claude` exec (`:1018`).
- `cc-first-open.sh` → `cc-isolated.sh`: `projects_dir` (record path). `cc-first-open.sh` → `cc-exit-scan.sh`: `scan_vis`. Both now declared in the header.
- `cc-first-open.sh` → container layout: the literal `/workspace/` (`:59-64`, `:113`), the mount point set in `devcontainer.json:134-135`.
- `cc-first-open.sh` → external: `find`, `jq` (`$FO_JQ`), `sha256sum`, `readlink`, `timeout`, `awk`. No git, no project code.
- The host-tool set is named in five places in the tree: `host_tool_files` (`cc-isolated.sh:215-221`), the launch verify list (`:752`), the `--list` mirror of it (`:531`), `install.sh` `PAYLOAD`, `hooks/live-verify-gate.sh` `host_tools`; plus test lists.

Direction is sound: the launcher owns the CLI and lifecycle; the module owns scan, model, digest, screen and record. The pass-3 diff (cdc29a3d) kept all fixes inside the module except a one-line reader guard and a message, which is the split pass 2 recommended.

## Findings

#### 1. `--list`'s copy of the launcher's verify list was not extended, so it reports a changed `cc-first-open.sh` as matching the bless

**Severity:** Coupling
**Location:** `devcontainer-config/cc-isolated.sh:521-536` (`list_projects`), against `:752`; prose `guides/cc-isolated-usage.md:1169`
**Move:** 7 (coupling surface: a hand-maintained mirror of another list) and 8 (extension point)
**Confidence:** High
**Legibility-target:** for-author

Evidence (the `--list` mirror, unchanged by this branch):
```
  # Each entry point's file list: the launcher refuses on the two files it
  # executes (and only warns on cc-push); cc-push refuses on itself and
  # cc-gitdir.sh. ...
  lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh)" || true
  perr="$(verify_host_tools "$cfg_real" cc-push.sh cc-gitdir.sh)" || true
  ...
  elif [ -z "$lerr" ] && [ -z "$perr" ]; then
    echo "Host tools — match the bless ($(host_tool_files | tr '\n' ' ' | sed 's/ $//'))"
```
(`list_projects` continues to `:563` with the projects table.)

Evidence (the list it mirrors, extended by this branch): `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then`

The launcher's "what launches refuse on" set exists twice, as literal argument lists at `:531` and `:752`, and the branch extended only one. `--list` is the owner's diagnostic for exactly this case (the guide's refusal row ends "`--list` shows which entry points refuse"), so after a change to `cc-first-open.sh` every launch refuses while `--list` prints "Host tools — match the bless (… cc-first-open.sh)", naming the very file it did not check. All three fact-check replicates report it (r1 Claim 20/40, executed; r2 Claim 20; r3 Claim 21). This is pass-2 Finding 6's duplicated-registration debt turning into a real drift on the first extension, and it sits on `B5` from `docs/reviews/security-review-2026-12-06-first-open-check.md` (Commit: `6f46d46a` — security review predates this diff; boundary may be stale): the boundary itself is intact (launch still refuses), only its diagnostic misreports. The cross-list test (`test/cc-isolated-functions.bats`) pins `host_tool_files` against the gate and PAYLOAD, not the two `verify_host_tools` call lists against each other.

**Recommendation:** Name the launch set once (e.g. `launch_host_tools() { echo cc-exit-scan.sh; echo cc-gitdir.sh; echo cc-first-open.sh; }`, or a readonly array) and use it at both `:531` and `:752`; update the `:521-523` comment ("the two files it executes") and correct guide row `:1169` (cc-push only warns; cc-verify is not checked by the launcher). This costs about 3 launcher lines (branch is at +16/−5 of the 25-line cap). At minimum, add `cc-first-open.sh` to `lerr` and one test asserting the two lists agree.

#### 2. Tunables and the jq binary still come from the ambient environment; the header's "defines functions only" is now further from true

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:2`, `:23-27`, `:39`
**Move:** 3 (module boundary: behaviour of a hash-checked module set from outside it)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
```
# the directory it is installed in; not run on its own. It defines functions only.
...
FO_MAX_DEPTH="${FO_MAX_DEPTH:-40}"      # directory levels the walk reads
FO_MAX_FILES="${FO_MAX_FILES:-5000}"    # matching files
FO_MAX_BYTES="${FO_MAX_BYTES:-1048576}" # size of one settings or .mcp.json file
FO_TIMEOUT="${FO_TIMEOUT:-60}"          # seconds for each walk, and for the reads after it
FO_JQ="${FO_JQ:-jq}"
...
FO_CLAUDE=(--setting-sources user)          # narrowed until fo_launch widens it
```

Unchanged from pass-2 Finding 5: sibling `cc-exit-scan.sh` fixes its limits as constants and `install.sh` runs jq via `sjq` with an emptied environment, while this module takes limits and the jq executable from the host shell, so H1's hash check covers the module's code but not its effective configuration (S3 in the security map classes the host env as trusted; exploitability is the security reviewer's call). The pass-3 fix added a top-level `FO_CLAUDE` assignment, which is right (Finding 3 of pass 2), but the header line "defines functions only" now misdescribes two kinds of top-level state (fact-check r1 Claim 1).

**Recommendation:** Make the limits plain constants (the bats file sources the module and can reassign after sourcing) and invoke jq as `sjq` does; change the header to "defines functions and its constants". Not merge-blocking.

#### 3. `fo_rec` gained a return-code contract every caller must guard, and the module runs under errexit in one entry point but not the other

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:185-195`, call sites `:215`, `:251`, `:259`, `:279`; entry points `cc-isolated.sh:887`, `:927`
**Move:** 7 (coupling to the caller's shell-option context)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: `case "$r" in "$FO_WSR"/*) ;; *) FO_BAD+=("$1 (a link or path leaving the checkout)"); return 1 ;; esac` / `[ -f "$r" ] || { FO_BAD+=("$1 (not a regular file)"); return 1; }`; callers `fo_rec "$1" || true`, `fo_rec "$p" || continue`, `fo_rec "$p" || true`. Entry points: `fo_trust "$ws" "$pid" "$fo_digest" || trc=$?` (errexit off inside) and `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` (errexit on inside).

All four current call sites are guarded, so nothing is wrong today. Structurally, though, `fo_scan` now executes in two shell-option contexts: under `launch` an unguarded non-zero (such as a future `fo_rec` call without `||`) aborts the launcher before `claude` starts (fails closed), while under `trust` the same line is ignored. Pass-2 Finding 1 was fixed locally in `fo_trust` with a comment naming the hazard rather than by making the module independent of the caller's errexit. Since a `trust` digest is only honoured when a later `launch` recomputes the same one, the divergence cannot widen settings; it can only make the two commands disagree on error text.

**Recommendation:** None for this merge. If the module grows, either call both entry points in the same position (e.g. `fo_trust ...; trc=$?` inside an `if`) or state in the header that functions must not rely on errexit.

#### 4. `--trust-config` still passes through launch-only preconditions

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:862-873`, `:887`
**Move:** 2 (responsibility boundaries)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: `if ! command -v devcontainer >/dev/null 2>&1 && [ "$action" != "bless" ] && [ "$action" != "list" ]; then` … `exit 1`, reached before `if [ "$action" = "trust" ]; then fo_trust ...`.

Unchanged from pass-2 Finding 9: `trust` reads the checkout and writes one host record, yet requires the devcontainer CLI and prints the cc-push warning, because the guards enumerate the actions that may skip them. Harmless; the guards keep growing by exclusion.

**Recommendation:** Optional: move the `trust` dispatch beside `register`'s ahead of the devcontainer check, or add it to the skip lists.

#### 5. Acknowledgement records still co-reside with egress profiles and stay invisible in `--list`

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh` (`fo_record_path`), `devcontainer-config/cc-isolated.sh:549-560`
**Move:** 3 (module boundary: persisted data placed in another module's directory)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }`; reader now `! compgen -G "$pd/*.profile"`.

The pass-3 fix took the glob-guard option, so `list_projects` is correct again. The directory still holds two record kinds with different owners and lifecycles, and the owner can see what has been trusted only through the `rm` line `fo_trust` prints once. Acceptable for merge; worth one `--list` line per acknowledged project when the module next changes.

**Recommendation:** None required. Later: list acknowledgements in `--list`, or move them to `$(config_dir)/first-open/`.

#### 6. Size constraints met; module headroom is now 11 lines

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh` (389 lines); `devcontainer-config/cc-isolated.sh` (+16/−5); `devcontainer-config/install.sh` (+1/−1)
**Move:** 2 (responsibility boundaries)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: `git diff --numstat refs/heads/main...HEAD -- devcontainer-config/` → `389 0 cc-first-open.sh`, `16 5 cc-isolated.sh`, `1 1 install.sh`.

All caps in the brief hold: launcher 16 added lines (≤ 25), install.sh 1 (≤ 5), new tool 389 (< 400, S8). The research doc's "+14" is stale (fact-check r1 Claim 25, r2 Claim 27, r3 Claim 20). The launcher additions are still wiring only. With 11 lines of headroom, the open fact-check items on the module (the read deadline not covering post-loop hashing, the unreachable "linked directory" branch at `:260`, the over-broad anchoring reason at `:113`) should be fixed by replacing lines rather than adding them; Finding 1's fix belongs in the launcher (~3 lines, within its cap).

**Recommendation:** Delete the unreachable `:260` branch when touching the module; it frees a line.

#### 7. The host-side module hard-codes the container mount point `/workspace/`

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:59-64`, `:113`
**Move:** 1 (dependency direction: host code depending on a container-layout detail)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence: `# @R stands for $CLAUDE_PROJECT_DIR, /workspace/ for the container's mount point.` and `if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then FO_BAD+=(...)`; the value is defined by `devcontainer.json:134-135` (`"workspaceFolder": "/workspace"`).

cdc29a3d made `/workspace/` one of only two accepted anchors for hook and helper scripts, so the module's verdict now depends on the container layout. This follows the launcher's existing convention (`cc-isolated.sh:381`, `:646` hard-code the same path), so it is not a new kind of coupling, but the module is now one more place to change if the mount point ever moves.

**Recommendation:** None for this merge. If the mount point is ever made configurable, define it once in the launcher and pass it in.

## What Looks Good

- **All three pass-2 Coupling findings are fixed inside the module**, with the launcher touched only for a one-line reader guard and a message string. That keeps the logic/wiring split pass 2 praised.
- **Fail-closed by data, not only by control flow:** `FO_CLAUDE` now starts narrowed at load time, and `fo_launch` re-narrows on entry and widens only on `FO_STATE=on`.
- **H1 holds:** `cc-first-open.sh` is in the launch verify list and is sourced only inside the success branch of that check (`cc-isolated.sh:752-756`); a failed check refuses `trust` too.
- **The module's dependencies are now declared** in its header (`scan_vis`, `projects_dir`).
- **Fixes are local:** the device/FIFO refusal, the read deadline and the `fo_rec` early returns all sit within `fo_scan`/`fo_rec` and leave the public surface (`fo_launch`, `fo_trust`, `FO_CLAUDE`, the record format) unchanged.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `--list` mirror of the launch verify list omits `cc-first-open.sh`; reports "match the bless" while launches refuse | Coupling | `cc-isolated.sh:521-536` vs `:752` | High |
| 2 | Env-overridable limits and `FO_JQ`; header "defines functions only" | Minor | `cc-first-open.sh:2,23-27,39` | Medium |
| 3 | `fo_rec` return contract; module runs under errexit in `launch`, not `trust` | Informational | `cc-first-open.sh:185-195`; `cc-isolated.sh:887,927` | Medium |
| 4 | `--trust-config` passes launch-only preconditions | Informational | `cc-isolated.sh:862-873,887` | Medium |
| 5 | Ack records share `projects/`, invisible in `--list` | Informational | `fo_record_path`; `cc-isolated.sh:549-560` | High |
| 6 | Caps met (389/400, +16/25, +1/5); 11 lines of module headroom | Informational | `devcontainer-config/` | High |
| 7 | Host module hard-codes `/workspace/` mount point | Informational | `cc-first-open.sh:59-64,113` | Medium |

## Overall Assessment

The branch maintains the system's structure: a self-contained host-tool module behind the existing hash-check-before-source contract, with the launcher growing only by wiring and within every cap. The pass-2 Coupling findings 1-3 are fixed and introduced no new structural problem. One Coupling issue remains (Finding 1): the launcher's "files a launch refuses on" set is written out twice, the branch extended only one copy, and so `--list`, the owner's diagnostic for a host-tool refusal, misreports the new tool as blessed. It is a ~3-line launcher fix within the 25-line cap, best done by naming the set once so the next host tool cannot repeat it. Everything else is Minor or Informational and can follow the merge.

## Goal-Alignment Note

The user goal is a final confirming review before merging `feat/first-open-check`. Against that goal: the pass-2 fixes hold, and no Structural finding exists. Finding 1 (Coupling, rubric tier "Must Address") is the one item that bears on the merge: it does not weaken the first-open check itself (launches still refuse on a changed `cc-first-open.sh`, so H1 and H2 hold), but it makes the owner-facing `--list` diagnostic wrong for the new tool, and the guide row at `guides/cc-isolated-usage.md:1169` points the owner at that diagnostic. Findings 2-7 do not need to block the merge.
