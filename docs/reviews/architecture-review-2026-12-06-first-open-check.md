Commit: 6f46d46a

# Architecture Review — feat/first-open-check (review-fix loop pass 2)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (11 files); structural focus on `devcontainer-config/cc-first-open.sh` (new) and its seam with `devcontainer-config/cc-isolated.sh`
**Date:** 2026-12-06
**Based on:** Stage-1 code fact-check, k=1, pass 2 at 6f46d46a (Claims Requiring Attention excerpt)

Scope check: in scope under **module structure** (a new host-tool module), **public API** (a new `--trust-config` CLI action) and **data models** (a new persisted `<pid>.first-open` record under the host config dir). Docs, research and test edits are read only as context.

Trust-boundary cross-reference: the most recent `docs/reviews/security-review-*.md` is `security-review-2026-12-06-retire-si-removal-final.md` (Commit: `30aa4603`), a review of a different branch; none of its labels (B1-B4: test-suite lint, headless `claude -p` flags, retired loop gate, shellcheck) coincide with the boundaries discussed here. No security review of this branch exists, so no finding below cites a label.

## Dependency Map

- `cc-isolated.sh` (launcher, 1035 lines) → verifies `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-first-open.sh` against `host-tools.sha256`, then sources `cc-exit-scan.sh` and `cc-first-open.sh` at top level (`:752-756`). On a failed check neither is loaded and `main` refuses every action but `--bless`/`--list` (`:840`), which covers the new `trust` action.
- `cc-isolated.sh` → `cc-first-open.sh`: calls `fo_trust` (`:887`) and `fo_launch` (`:927`); reads the global array `FO_CLAUDE` at the `claude` exec (`:1018`).
- `cc-first-open.sh` → `cc-isolated.sh`: calls `projects_dir` (`:282`, `:366-367`). **New direction**: neither existing sourced host tool calls a launcher function (checked: no `cc-isolated.sh` function name is used in `cc-exit-scan.sh` or `cc-gitdir.sh` besides comments).
- `cc-first-open.sh` → `cc-exit-scan.sh`: calls `scan_vis` (`:43`, `:313`). Sibling-to-sibling, resolved at call time, so source order does not matter.
- `cc-first-open.sh` → external: `find`, `jq` (as `$FO_JQ`), `sha256sum`, `readlink`, `timeout`, `awk`. No git, no project code.
- `cc-verify.sh` → `cc-first-open.sh` (text only): `source_lines_ok` greps every file the launcher sources, which constrains how the jq program in `cc-first-open.sh` may be written (`:115-116`).
- Registration of the new tool is spread over `host_tool_files` (`cc-isolated.sh:220`), the `verify_host_tools` argument list (`:752`), `install.sh` `PAYLOAD` (`:121`), `hooks/live-verify-gate.sh` `host_tools` (`:124`) and four test files.

The direction is mostly sound: the launcher owns the CLI and the process lifecycle, and the new module owns scanning, modelling, the digest, the screen and the acknowledgement record. The two places where it leaks are the output global (`FO_CLAUDE`) and the record's location (inside the launcher's `projects/` directory).

## Findings

#### 1. `fo_trust` relies on errexit, which its only call site switches off: a failed write reports "Acknowledged" and exits 0

**Severity:** Coupling
**Location:** `devcontainer-config/cc-first-open.sh:365-370`; call site `devcontainer-config/cc-isolated.sh:887`
**Move:** 7 (coupling surface: the module depends on the caller's shell-option context)
**Confidence:** High
**Legibility-target:** for-author

Evidence (call site): `if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi`

Evidence (callee, end of the function, complete through its last line):
```
  rec="$(fo_record_path "$2")"
  mkdir -p -- "$(projects_dir)"
  tmp="$(mktemp "$(projects_dir)/.first-open.XXXXXX")"
  printf '%s\t%s\n' "$FO_DIGEST" "$1" > "$tmp" && mv -f -- "$tmp" "$rec"
  echo "Acknowledged $FO_DIGEST for $(fo_vis "$1"): project settings load from the next launch."
  echo "  Any change to what that digest covers turns them off again. To withdraw: rm $(printf '%q' "$rec")"
}
```

The launcher runs under `set -euo pipefail` (`cc-isolated.sh:82`), and the write sequence is written as if errexit would stop it at the first failure. But bash ignores errexit for the whole body of a function called on the left of `||`, so in this call shape a failed `mkdir`, `mktemp` or `printf` falls through to the success message. Probe (scratch, read-only `projects_dir`, a checkout holding only `{"mcpServers":{}}` in `.mcp.json`): `mkdir: ... Permission denied`, `mktemp: failed to create file`, `line 368: : No such file or directory`, then `Acknowledged ac4da909... project settings load from the next launch.` and `trc=0`; nothing was written. The outcome fails safe (no record, so the next launch stays narrowed), but the owner is told the opposite, and the module's error handling silently depends on how it is called. The bats suite calls `fo_trust` directly or under `run`, not in the launcher's `|| trc=$?` position (CLAUDE.md: test a check in its real default position), so this is not covered.

**Recommendation:** Make the write explicit about failure instead of relying on errexit, e.g. `mkdir -p -- "$d" && tmp="$(mktemp ...)" && printf ... > "$tmp" && mv -f -- "$tmp" "$rec" || { rm -f -- "${tmp:-}"; echo "ERROR: could not record ... Nothing recorded." >&2; return 1; }`. Add one bats case that runs `cc-isolated.sh --trust-config` end to end with an unwritable projects dir and asserts a non-zero exit and no "Acknowledged" line.

#### 2. The new acknowledgement record shares `projects/` with the egress registrations, and `--list` misreads it

**Severity:** Coupling
**Location:** `devcontainer-config/cc-first-open.sh:282`; affected reader `devcontainer-config/cc-isolated.sh:549-558` (`list_projects`)
**Move:** 3 (module boundary: a persisted data model placed inside another module's directory, whose implicit schema it breaks)
**Confidence:** High
**Legibility-target:** for-author

Evidence (new): `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }`

Evidence (existing reader, `list_projects` tail):
```
  pd="$(projects_dir)"
  if [ ! -d "$pd" ] || [ -z "$(ls -A "$pd" 2>/dev/null)" ]; then
    echo "No projects registered (all run with the base egress profile)."
    return 0
  fi
  printf '%-14s  %s\n' "PROJECT-ID" "EGRESS (base + …)"
  for f in "$pd"/*.profile; do
    pid="$(basename "$f" .profile)"
    printf '%-14s  %s\n' "$pid" "$(tr -d '[:space:]' < "$f")"
  done
  ...
}
```

`list_projects` treats "the directory is non-empty" as "at least one `*.profile` exists" (no `nullglob`). Before this branch only `register_project` wrote there, so the assumption held. Acknowledging an unregistered checkout now breaks it. Probe (scratch config dir holding only `projects/abcdef.first-open`): `--list`'s project section printed the header, `cc-isolated.sh: line 557: .../projects/*.profile: No such file or directory`, and a project row reading `*`, rc 0. The `.first-open.XXXXXX` temp file (`:367`) lands in the same directory. More broadly, `projects/` now holds two record kinds with different owners and lifecycles (egress grant vs. config trust), and `--list` shows neither the acknowledgements nor any way to see what has been trusted. The only withdrawal path is the `rm` line printed once at `:370`.

**Recommendation:** Store the records in a directory of their own, e.g. `$(config_dir)/first-open/<pid>` (the module then owns its data, and `list_projects`' assumption holds again). Alternatively, guard the glob in `list_projects` with `[ -e "$f" ] || continue`. Either way, consider one `--list` line per acknowledged project so trust stays visible.

#### 3. The narrowed default for `FO_CLAUDE` lives only inside `fo_launch`; the consumer expands a global it never initializes

**Severity:** Coupling
**Location:** `devcontainer-config/cc-first-open.sh:321-323`; consumer `devcontainer-config/cc-isolated.sh:927`, `:1018`
**Move:** 7 (output passed through a global: control coupling across the seam)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: `# shellcheck disable=SC2034  # FO_CLAUDE is read by cc-isolated.sh` / `fo_launch() {` / `  FO_CLAUDE=(--setting-sources user)` (the function continues to `:345`), and at the consumer `[ "$action" != "launch" ] || fo_launch "$ws" "$pid"` … `devcontainer exec "${dc[@]}" claude "${FO_CLAUDE[@]}" || rc=$?`.

The safe value ("narrowed") is assigned only when `fo_launch` runs. The exec line reads `FO_CLAUDE` with no default of its own. Today the only path that reaches the exec is `launch` (`--probe-only` exits at `:975`), so it holds. But the invariant "claude never starts with project settings unless the check widened it" is now enforced by control flow in `main`, not by the data. A future action that reaches the exec without `fo_launch` (a resume or re-attach mode, say) would expand an unset array, which bash ≥4.4 accepts under `set -u`, and start `claude` with project settings on. That would fail open, against H2. The module header promises "it starts narrowed, and only a completed check widens it", but that is true only per call, not per load.

**Recommendation:** Initialize `FO_CLAUDE=(--setting-sources user)` at the module's top level (next to the other `FO_*` globals), so the narrowed value exists whenever the module is loaded and `fo_launch` only ever widens it. Optionally have `fo_launch` print the flags to the caller instead of setting a global.

#### 4. First sourced host tool that calls back into the launcher (`projects_dir`), with its required symbols undeclared

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:1-7`, `:43`, `:282`, `:366-367`
**Move:** 1 (dependency direction)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: header `# cc-first-open.sh — cc-isolated's first-open check, sourced by cc-isolated.sh from` / `# the directory it is installed in; not run on its own. It defines functions only.`; uses `fo_record_path() { echo "$(projects_dir)/$1.first-open"; }` and `printf '%s\n' "$s" | scan_vis`.

`cc-exit-scan.sh` and `cc-gitdir.sh` depend on nothing in the launcher. `cc-first-open.sh` depends upward on its includer (`projects_dir`) and sideways on a sibling (`scan_vis`), and the header names neither. The module cannot be loaded or tested without the whole launcher (the bats file sources all of `cc-isolated.sh` for this reason, `test/cc-first-open.bats:25`), and a rename in the launcher breaks it at run time, not at source time. This is small at 371 lines. Still, it is the first instance of the pattern and sets it for the next host tool.

**Recommendation:** Pass the record directory in (`fo_launch WS PID RECDIR`, `fo_trust WS PID DIGEST RECDIR`), or at least list the required external functions (`projects_dir`, `scan_vis`) in the header so the contract is written down.

#### 5. Tunables and the jq binary come from the ambient environment, unlike the sibling host tool's fixed constants

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:20-24`
**Move:** 3 (module boundary: behaviour of a hash-checked module set from outside it)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
```
FO_MAX_DEPTH="${FO_MAX_DEPTH:-40}"      # directory levels the walk reads
FO_MAX_FILES="${FO_MAX_FILES:-5000}"    # matching files
FO_MAX_BYTES="${FO_MAX_BYTES:-1048576}" # size of one settings or .mcp.json file
FO_TIMEOUT="${FO_TIMEOUT:-60}"          # seconds for each walk
FO_JQ="${FO_JQ:-jq}"
```

Prior art in `cc-exit-scan.sh` fixes its limits as constants (`GIT_EXIT_SCAN_MAX_FILE_BYTES=$((64 * 1024 * 1024))`, `:206`), and `install.sh` runs jq through `sjq` with an emptied environment and `HOME=/nonexistent` so no `~/.jq` shapes the result (`:733-736`). The new module takes its limits and the jq executable from the host shell's environment, and plain `jq` reads `~/.jq`. This makes the hash check (H1) cover the module's code but not its effective configuration. It also adds a second, different jq-invocation policy to the same tree. It also contradicts the header's "It defines functions only". Exploitability is the security reviewer's call (S1: the host environment is the owner's). The structural point is the inconsistency with the sibling modules.

**Recommendation:** Make these plain constants, as `cc-exit-scan.sh` does (the bats file sources the module, so tests can still reassign them after sourcing), and invoke jq the way `install.sh`'s `sjq` does. Correct the header line.

#### 6. Adding one host tool touches eight files; the registration list is duplicated, not derived

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:220`, `:752`; `devcontainer-config/install.sh:121`; `hooks/live-verify-gate.sh:124`; `test/cc-isolated-functions.bats:37,841,941,1029,1052,1247`; `test/cc-verify.bats:237`; `test/install-host.bats:104`
**Move:** 8 (extension point)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh|cc-first-open\.sh)'` alongside `echo "cc-first-open.sh"` in `host_tool_files` and the `PAYLOAD=(...)` line. The diff follows the existing pattern correctly, and the cross-list test (`test/cc-isolated-functions.bats:1029`) catches drift between `host_tool_files` and the enforcement list. Neither the `live-verify-gate.sh` regex nor `PAYLOAD` is derived from `host_tool_files`, though, and the test comment at `:1020-1021` already says "exactly the three tools" for a list of five (fact-check Claim 36, pre-existing). This is pre-existing debt the branch extends by one entry, not a regression.

**Recommendation:** None required for this merge. If a sixth host tool comes, derive the gate regex and PAYLOAD membership from `host_tool_files`, or add one test asserting all four lists agree.

#### 7. Growth of the 500-plus-line launcher, and remaining headroom in the new module

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh` (1035 lines, +14 net); `devcontainer-config/install.sh` (one line changed, net 0); `devcontainer-config/cc-first-open.sh` (371 lines)
**Move:** 2 (responsibility boundaries)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: constraint S8, `docs/constraints.md:22`: "under the ~400-line cap (log row 62), no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)". The brief's caps (25 and 5 lines) are met, and the launcher's additions are only wiring: usage, the host-tool list, sourcing, argument parsing, one call and the exec flags. The logic stayed out of the launcher, which is the right split. S8's literal "no growth" is waived by the brief, not met. The new module has 29 lines of headroom under 400. The fact-check's open items (Claim 7: refuse unparseable front matter, Claims 5b/4/9 wording) and findings 1-3 above will consume some of it.

**Recommendation:** Keep finding 1-3 fixes inside `cc-first-open.sh`, not the launcher. Finding 3's fix moves a line into the module, and finding 2's touches `list_projects` only if the glob-guard option is chosen.

#### 8. `cc-first-open.sh` is correctly not in GATE_CODE

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1063`; `docs/working/research-2026-12-04-first-open-check-build.md:60`
**Move:** 4 (layering: which governance layer owns this file)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'`. Research §2: "The new file gates what a session loads, not what a merge lands; like `cc-isolated.sh` and the four existing host tools, it reaches the host only through `install.sh`'s reviewed diff and runs from the installed, hash-checked copy (H1)".

I agree. GATE_CODE names the dev cycle's merge-gate code, which the self-merge floor refuses (`floor`, `:1095`). None of the four existing host tools or the launcher is in it. The host-tool layer has its own governance: the bless hash, `verify_host_tools` before sourcing, and the `live-verify-gate.sh` `host_tools` pattern, which this diff extends (Finding 6 evidence). Adding this one file to GATE_CODE would split host tools across two governance layers with no matching gain.

**Recommendation:** None.

#### 9. `--trust-config` passes through launch-only preconditions

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:863-873`, `:887`
**Move:** 2 (responsibility boundaries)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: `if ! command -v devcontainer >/dev/null 2>&1 && [ "$action" != "bless" ] && [ "$action" != "list" ]; then` … `exit 1`, reached before `if [ "$action" = "trust" ]; then fo_trust ...`.

`trust` only reads the checkout and writes one host record. It still requires the devcontainer CLI and prints the cc-push tamper warning, because the guards list the actions that may skip them (`bless`, `list`) rather than the ones that need them. This is harmless today. It is one more example of the guards in `main` growing by exclusion as actions are added.

**Recommendation:** Optional: add `trust` to the skip lists, or place the `trust` dispatch beside `register`'s before the devcontainer check.

## What Looks Good

- **Logic out of the 1035-line launcher.** All scanning, modelling, digesting and presentation sit in the new module. The launcher gains only wiring, which respects S8's intent.
- **The host-tool contract is reused rather than reinvented.** The module is hash-checked before sourcing (H1), installed through PAYLOAD, gated by `live-verify-gate.sh`, and refused with the rest when the check fails. `cc-verify.sh`'s `source_lines_ok` already covers it.
- **The check runs before `devcontainer up` and the exit-scan baseline** (`cc-isolated.sh:926-927`), so the decision depends on the checkout alone, never on container state.
- **Fail-closed structure.** `fo_launch` starts narrowed and widens only on `FO_STATE=on` (within a call; see Finding 3), and jq output goes to a file before it is read, so a partial parse cannot become a shorter list (`:149-155`).
- **The acknowledgement record lives outside the checkout**, keyed by project id and bound to a content digest, so the session cannot write its own trust.
- **Tests exercise the real seam:** `test/cc-first-open.bats` sources the launcher as shipped, and `test/cc-isolated-functions.bats` checks the flags on the stubbed `devcontainer exec`, including that the screen precedes `up`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `fo_trust` relies on errexit its call site disables; failed write reports "Acknowledged", exit 0 | Coupling | `cc-first-open.sh:365-370`, `cc-isolated.sh:887` | High |
| 2 | `.first-open` records share `projects/` with `*.profile`; `--list` prints a `*` row | Coupling | `cc-first-open.sh:282`, `cc-isolated.sh:549-558` | High |
| 3 | `FO_CLAUDE`'s narrowed default exists only inside `fo_launch`; consumer has none | Coupling | `cc-first-open.sh:321-323`, `cc-isolated.sh:1018` | Medium |
| 4 | Module calls back into the launcher (`projects_dir`); required symbols undeclared | Minor | `cc-first-open.sh:1-7,282` | Medium |
| 5 | Env-overridable limits and `FO_JQ`, unlike sibling constants and `sjq` | Minor | `cc-first-open.sh:20-24` | Medium |
| 6 | Host-tool registration duplicated across eight files | Informational | `cc-isolated.sh:220`, `live-verify-gate.sh:124`, `install.sh:121` | High |
| 7 | Launcher +14 lines (brief cap 25; S8 literal waived); module 29 lines of headroom | Informational | `cc-isolated.sh`, `cc-first-open.sh` | High |
| 8 | Not in GATE_CODE: agree with research §2 | Informational | `dev-cycle-read.sh:1063` | High |
| 9 | `--trust-config` passes launch-only preconditions | Informational | `cc-isolated.sh:863-887` | Medium |

## Overall Assessment

The branch keeps the system's structure healthy. A 371-line host-tool module owns the feature, and the launcher gains only wiring within the brief's cap. It reuses the existing host-tool governance (bless hash, verify-before-source, live-verify gate) instead of inventing its own, and it is correctly left out of GATE_CODE. All issues are fixable in place, and none calls for restructuring. The most important concern is the seam's reliance on implicit shell context. `fo_trust` assumes errexit that its call site disables (Finding 1, a false success message confirmed by probe), and `FO_CLAUDE`'s safe default holds only because `main` happens to call `fo_launch` on the one path that reaches the exec (Finding 3). Both are a few lines each in `cc-first-open.sh`. The record-location fix (Finding 2) should land in the same round, because it is the branch's one new persisted data model, and it already breaks an existing reader.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/architecture-review-2026-12-06-first-open-check.md (first line `Commit: 6f46d46a`), structured per the architecture-review skill, with its severity mapping (Structural, Coupling, Minor/Informational).
- Answered: yes. Covered the seam (FO_* globals, sourcing, errexit), GATE_CODE placement, and S8/H1 sizing and hash-check.
- Out of scope: correctness of the modelling itself (front-matter spellings, `@` imports, digest coverage), which belongs to the fact-check and security critics; exploitability of the env-overridable `FO_JQ` is left to security-reviewer.
- Escalate: Finding 1 should get a bats case in the launcher's real `--trust-config` call position (CLAUDE.md "real default position" rule); the test-strategy or test critic may want it.
- Decisions I made: rated Finding 1 Coupling rather than Minor because the defect sits in the cross-module contract (caller's shell options), though its effect fails safe; the alternative was Minor. Ran two scratch probes (outside the repo) to confirm Findings 1 and 2, rather than reporting from reading alone.
