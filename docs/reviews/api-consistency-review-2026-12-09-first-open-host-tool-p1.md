Commit: 90b2e60d

# API Consistency Review: feat/first-open-host-tool (review-fix loop pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`. Public surface only: the sourced tool's contract as the second unit's launcher will consume it: `fo_launch`, `fo_trust`, `fo_check`, `fo_record_path`, `FO_CLAUDE`/`FO_STATE`/`FO_DIGEST`/`FO_ERR`, the `FO_*` knobs, the `<project-id>.first-open` record, the printed screen, the state lines and the refusal messages. Compared with `cc-exit-scan.sh`, `cc-gitdir.sh` and `cc-isolated.sh` on main, and with how `cc-isolated.sh` at facc8648 consumes the tool.
**Date:** 2026-12-09
**Based on:** `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p1.md` ("Claims Requiring Attention", k=1); prior reports `docs/reviews/api-consistency-review-2026-12-06-first-open-check.md` (pass 2) and `-final.md` (pass 3); override-log rows of 2026-12-07 for `feat/first-open-check` (A11, A20, C1-C12: not re-raised).

## Baseline Conventions

- **How a sourced host tool presents itself.** `cc-exit-scan.sh` and `cc-gitdir.sh` open with a header saying who sources them and that they define "functions and constants only" (`cc-exit-scan.sh:1-6`, `cc-gitdir.sh:1-6`). Public entry points have bare names (`git_exit_scan`, `launch_gitdir_ok`, `scan_vis`, `scan_diff`, `logical_workspace`, `gitdir_valid`). Internal helpers have a leading underscore (`_snap_fail`, `_snap_hash`, `_snap_size_ok` ... `_snap_cond`, `cc-exit-scan.sh:181-1125`). The launcher calls only the bare names (`cc-isolated.sh:739`, `:927`, `:1012`).
- **Result reporting.** Sibling checks report through their return code (0/1/2) and write their reason to stderr (`launch_gitdir_ok`, `git_exit_scan`, `cc-exit-scan.sh:1041-1062`, `:1278-1300`). The launcher's own action results go to stdout, and `ERROR:` lines go to stderr with `return 1`, or `exit 2` for usage (`register_project`, `arg_usage_error`, `cc-isolated.sh:449-503`, `:769-775`).
- **Size caps.** These are named `<PREFIX>_MAX_<SCOPE>_BYTES`: `GIT_EXIT_SCAN_MAX_FILE_BYTES=$((64 * 1024 * 1024))` and `GIT_EXIT_SCAN_MAX_TOTAL_BYTES` (`cc-exit-scan.sh:206-207`).
- **Paths and records.** Paths come from `<noun>_path` helpers (`manifest_path`, `verified_path`, `host_tools_path`, `cc-isolated.sh:89-95`, `:219`). Per-project records are `$(projects_dir)/$pid.profile`, with `pid` from `project_id` (`cc-isolated.sh:387`, `:405`, `:495`).
- **State words.** Lowercase for the good state and uppercase for the bad one: `verified live: yes` / `verified live: NO` (`cc-isolated.sh:510-512`).
- **Untrusted text to the terminal** goes through `scan_vis`. A value meant for pasting is printed with `%q` (`cc-exit-scan.sh:1069-1071`, `cc-isolated.sh:487`, `:784`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `fo_launch WS PID` | function (entry point) | `launch_gitdir_ok <ws>`, `git_exit_scan <ws> ...` | `devcontainer-config/cc-exit-scan.sh:1048,1284` | Consistent: tool prefix plus verb, workspace first. It reports through globals, not a return code (see F3). |
| `fo_trust WS PID DIGEST` | function (entry point) | `register_project <ws> <profiles>` | `devcontainer-config/cc-isolated.sh:449` | Consistent: ws first, `ERROR:` on stderr, 0/1/2. Exit 2 without usage text was settled as C2. |
| `fo_check WS PID` | function (entry point) | `launch_gitdir_ok`, `gitdir_valid` | `cc-exit-scan.sh:1048`, `cc-gitdir.sh:75` | Consistent name. Its out-parameters are globals (F3). |
| `fo_record_path PID` | function | `manifest_path`, `verified_path`, `host_tools_path` | `cc-isolated.sh:89-95,219` | Consistent `<noun>_path` shape. |
| `fo_scan`, `fo_jq`, `fo_cmd`, `fo_prog`, `fo_target`, `fo_rec`, `fo_due`, `fo_linked`, `fo_frontmatter_runs`, `fo_group`, `fo_vis`, `fo_reset`, `fo_screen` | function (internal) | `_snap_fail`, `_snap_hash`, `_snap_size_ok` | `cc-exit-scan.sh:181-1125` | Inconsistent: internals carry no `_` mark, so the header does not separate them from the contract (F2). |
| `FO_CLAUDE` | out-param array | (none: first array handed to the `claude` exec) | none, searched `devcontainer-config/*.sh` for arrays read by the launcher from a sourced tool | New category. Fails closed at source time (pass-2 A6). |
| `FO_STATE`, `FO_DIGEST`, `FO_ERR` | out-params | `HOST_TOOLS_ERR` (launcher-owned) | `cc-isolated.sh` (facc8648:752), test `test/cc-first-open.bats:28` | Consistent `*_ERR` shape. |
| `FO_MAX_DEPTH`, `FO_MAX_FILES`, `FO_TIMEOUT`, `FO_JQ` | knob | `GIT_EXIT_SCAN_MAX_REWRITE_PAIRS`, `..._TARGETS` | `cc-exit-scan.sh:399-401` | Consistent apart from the prefix (settled C1). |
| `FO_MAX_BYTES`, `FO_MAX_READ` | knob (size cap) | `GIT_EXIT_SCAN_MAX_FILE_BYTES`, `GIT_EXIT_SCAN_MAX_TOTAL_BYTES` | `cc-exit-scan.sh:206-207` | Inconsistent: two per-file byte caps, one with no scope word and one with no unit, and the comment on one is wrong (F1). |
| `<pid>.first-open` (`DIGEST\tWS`) | record file | `<pid>.profile` | `cc-isolated.sh:405,495` | Consistent placement and keying. The name is A11 (settled). |
| `cc-first-open-v1` | digest domain tag | (none) | none, searched `devcontainer-config/` for versioned hash inputs | New convention, and a good one: it allows a later format change. |
| `Project settings: on (...)` / `Project settings: OFF ...` | state line | `verified live: yes` / `verified live: NO` | `cc-isolated.sh:510-512` | Consistent casing convention. |
| `(a relative path follows the session's current directory; anchor it ...)` | refusal reason | `(not an in-checkout file, nor a reviewed interpreter running one)` | `cc-first-open.sh:85`, `:117-118` | Inconsistent in scope: still printed for non-path words (F4). |
| `ERROR: ... Nothing recorded.` | error text | `ERROR: --register needs ...` | `cc-isolated.sh:468` | Consistent. |

## Findings

#### F1. The two per-file size knobs don't match the sibling `_MAX_<SCOPE>_BYTES` pattern, and `FO_MAX_READ`'s comment says it covers only "other" files

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:26-27` (the definitions), `:126`, `:195`, `:258-259` (where they are applied and printed)
**Move:** 2 (naming), 8 (contract accuracy)
**Confidence:** High (code read; the scope gap matches fact-check Claims 5 and 16)
**Legibility-target:** the owner reading `check incomplete: X is larger than FO_MAX_READ (...)` or `... FO_MAX_BYTES (...)` on the OFF line, who needs to tell which cap tripped and what it covers. Also the second unit's author, who documents the knobs in the guide.

Precedent: `<PREFIX>_MAX_<SCOPE>_BYTES` used in `devcontainer-config/cc-exit-scan.sh:206-207`

Evidence (verbatim):
```
FO_MAX_BYTES="${FO_MAX_BYTES:-1048576}" # size of one settings or .mcp.json file
FO_MAX_READ="${FO_MAX_READ:-67108864}"  # size of any other file the check reads
```
```
    elif [ -f "$FO_WS/$p" ] && [ "$(stat -L -c %s -- "$FO_WS/$p")" -gt "$FO_MAX_READ" ]; then
      FO_ERR="$p is larger than FO_MAX_READ ($FO_MAX_READ)"; break; fi
    case "/$p" in
```
Both knobs are per-file byte caps. One says neither its scope nor that it is a per-file cap (`FO_MAX_BYTES`, for settings and `.mcp.json` only). The other drops the unit (`FO_MAX_READ`). The sibling pair says both: `GIT_EXIT_SCAN_MAX_FILE_BYTES` and `..._TOTAL_BYTES`, and `FO_MAX_READ`'s default is the same 64 MiB as `GIT_EXIT_SCAN_MAX_FILE_BYTES`. The comment "any other file" is also wrong. `fo_scan:258` applies `FO_MAX_READ` to every matched file before the `case`, so it covers settings and `.mcp.json` files too, and `fo_jq:126` then applies the tighter `FO_MAX_BYTES`. Both names are printed to the owner. The prefix itself is settled (C1). This finding is about the shape of the name `FO_MAX_READ`, which was added after C1 (commit e1db5b7c) and has not been reviewed.

**Recommendation:** Either rename to `FO_MAX_SETTINGS_BYTES` / `FO_MAX_FILE_BYTES`, or keep the names and fix the comment (for example "size of any file the check reads; settings and .mcp.json files are also held to FO_MAX_BYTES"). Do whichever before the second unit's guide documents them, because the guide is when the names become owner-facing.

#### F2. Internal helpers aren't marked internal, so the contract the launcher consumes isn't visible from the names or the header

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:1-2` (header), `:47-308` (the helpers)
**Move:** 2 (naming), 3 (consumer contract)
**Confidence:** Medium (the convention is clear in `cc-exit-scan.sh`. `cc-gitdir.sh` has no internals, so it neither supports nor contradicts it.)
**Legibility-target:** the second unit's author wiring `cc-isolated.sh`, and any later maintainer deciding whether a rename or signature change in this file breaks the launcher.

Precedent: leading-underscore internals (`_snap_*`) beside bare public names (`git_exit_scan`, `launch_gitdir_ok`, `scan_vis`) used in `devcontainer-config/cc-exit-scan.sh:181-1125`

Evidence (verbatim):
```
# cc-first-open.sh — cc-isolated's first-open check, to be sourced by cc-isolated.sh
# from the directory it is installed in; not run on its own. It defines functions and defaults.
```
```
fo_vis() {
fo_reset() {
fo_target() {
fo_prog() {
fo_cmd() {
```
The launcher at facc8648 calls `fo_launch`, `fo_trust` and reads `FO_CLAUDE`, and nothing else (`git show facc8648:devcontainer-config/cc-isolated.sh`: lines 887, 927, 1018). The tests also call `fo_record_path`. The file defines 19 `fo_*` functions with no visible split between those four names and the internals. In the sibling host tool, a launcher author can tell from the name alone that `_snap_*` is not theirs to call. Here they would have to read the whole file. The tests override `fo_jq`, `fo_cmd` and `fo_rec` as seams (`test/cc-first-open.bats:220`, `:230`, `:236`), which shows the internals are already being treated as stable names.

**Recommendation:** The smallest fix is one header line naming the entry points (for example "Entry points: fo_launch WS PID, fo_trust WS PID DIGEST, fo_record_path PID; result in FO_CLAUDE, FO_STATE, FO_DIGEST, FO_ERR"). Renaming the internals to `_fo_*` would match the sibling fully, but it touches the test seams and the 399-line budget, so the header line is probably enough.

#### F3. The check reports through globals and always returns 0, while sibling checks report through return codes and stderr

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:311-322` (`fo_check`), `:348-371` (`fo_launch`)
**Move:** 1 (baseline), 4 (error consistency)
**Confidence:** Medium
**Legibility-target:** the second unit's author, who must know that `fo_launch`'s status means nothing and that `FO_CLAUDE` is the only result to act on.

Precedent: 0/1/2 return code with the reason on stderr, used in `devcontainer-config/cc-exit-scan.sh:1048-1062` (`launch_gitdir_ok`) and `:1284-1300` (`git_exit_scan`)

Evidence (verbatim):
```
# fo_check WS PID: scan and decide. Sets FO_STATE (on|off), FO_DIGEST, FO_ERR.
fo_check() {
  fo_reset
  if ! command -v "$FO_JQ" >/dev/null 2>&1; then FO_ERR="jq is not installed on the host"; return 0; fi
```
```
  if [ -n "$FO_ERR" ]; then
    echo "Project settings: OFF for this session (check incomplete: $(fo_vis "$FO_ERR"))."
    echo "  claude starts with --setting-sources user: the project's CLAUDE.md, skills, hooks, env and MCP servers do not load."
    return 0
  fi
```
This difference is deliberate and sound. The result is an array (`FO_CLAUDE`) that starts narrowed, so every path fails closed whatever the caller does with the status. The sibling's degraded-check notice is the nearest analog (`WARNING: the exit scan could not read everything ...` on stderr, return 2). Here the same kind of situation, a check that could not read everything, prints on stdout with no `WARNING:` prefix and returns 0. That is defensible, because a first-open gap fails closed and an exit-scan gap does not. It is recorded so the convention is chosen on purpose: the second unit should not add `|| ...` handling to `fo_launch`, and the guide's error table should not look for the OFF line on stderr.

**Recommendation:** No code change needed. The F2 header line, if added, could say "returns 0; act on FO_CLAUDE".

#### F4. The "anchor it" refusal reason still appears for non-path words, so hooks and `.mcp.json` give different reasons for the same command

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:115-118` (`fo_cmd`)
**Move:** 4 (error consistency), 7 (asymmetry)
**Confidence:** High (code read in full. Fact-check Claim 17, executed: `npx some-tool`, `uvx tool` and `echo hi` get the anchor reason.)
**Legibility-target:** the owner reading the OFF screen, who uses each reason to decide what the repository would have to change before it can be acknowledged.

Evidence (verbatim, complete branch):
```
  t="${out[0]}"; [[ "$t" == */* ]] || t="${out[1]:-}"
  if [[ "$t" != @R/* && "$t" != /workspace/* ]]; then
    if [[ -n "$t" && "$t" != [-/@]* && "$t" != *://* ]]; then FO_BAD+=("$2: $3 (a relative path follows the session's current directory; anchor it at \"\$CLAUDE_PROJECT_DIR\")")
    else FO_BAD+=("$2: $3 (not an in-checkout file, nor a reviewed interpreter running one)"); fi; return 0; fi
  fo_prog "$1" "$2" "$3" "${out[@]}"
```
This is new evidence on pass-3 F3, whose fix in e1db5b7c the research doc lists as "The anchoring reason is printed only for relative words". When the first word has no slash, `t` becomes the second word, whatever the first word is. For a hook `npx some-tool`, `t` is `some-tool`, which passes every test, so the owner is told to anchor it at `$CLAUDE_PROJECT_DIR`. That advice can't help, because `npx` is not a reviewed interpreter. The same `npx some-tool` as an `.mcp.json` server goes straight to `fo_prog` and gets the allowlist reason (`:85`). The pinning test only checks `Cannot be acknowledged` for `npx some-tool` (`test/cc-first-open.bats:150-155`). The anchor-reason test (`:168-176`) covers `python3 run.py` but no non-interpreter first word.

**Recommendation:** Use `out[1]` only when `out[0]` is on `FO_INTERP` (`[[ "$FO_INTERP" == *" ${out[0]} "* ]]`). Every other no-slash first word then falls to the allowlist reason. Add `npx some-tool` to the test's allowlist-reason loop.

## What Looks Good

- **The state line casing** (`on` / `OFF`) follows the launcher's `verified live: yes` / `NO`.
- **`fo_trust` follows `register_project`'s conventions:** workspace first, `ERROR:` on stderr with a "Nothing recorded." outcome, 1 for refusals, 2 for a malformed argument, results on stdout.
- **The record follows `.profile`:** same directory, same `project_id` key, and a `fo_record_path` helper in the launcher's `<noun>_path` shape. Writing it with temp-plus-`mv` is stricter than `register_project`'s direct write.
- **Text from the checkout goes through `fo_vis`, then `scan_vis`,** reusing the exit scan's sanitiser. Paste-ready values (the `--trust-config` hint, the `rm` withdrawal line) use `%q`, as `arg_usage_error` and `two_workspaces` do.
- **The paste hint matches the usage line.** `cc-isolated --trust-config DIGEST WS` has the argument order the second unit's usage line uses (`--trust-config DIGEST [WS]`, facc8648 line 22).
- **`FO_CLAUDE` fails closed.** It is narrowed at source time and again at the top of `fo_launch`, so an action that never calls `fo_launch` (or a caller that ignores its status) still gets `--setting-sources user`.
- **The digest input is versioned** (`cc-first-open-v1`), so a later change to the record format can't collide with an old acknowledgement.
- **The new `FO_TIMEOUT` read-deadline message** reuses its siblings' `FO_TIMEOUT (${FO_TIMEOUT}s)` phrasing.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `FO_MAX_BYTES` / `FO_MAX_READ` don't match the `_MAX_<SCOPE>_BYTES` sibling pattern; `FO_MAX_READ`'s comment says "any other file" though it covers every file | Minor | `cc-first-open.sh:26-27` | High |
| 2 | No mark separating internal helpers from the entry points the launcher consumes (sibling uses `_snap_*`) | Minor | `cc-first-open.sh:1-2`, `:47-308` | Medium |
| 3 | Check reports through globals and always returns 0, unlike the sibling checks' return code and stderr; deliberate, recorded so it is a chosen convention | Informational | `cc-first-open.sh:311-322`, `:348-371` | Medium |
| 4 | "Anchor it" reason still printed for `npx some-tool`, `uvx tool` and `echo hi` hooks; `.mcp.json` gives the allowlist reason for the same command | Minor | `cc-first-open.sh:115-118` | High |

Not re-raised (settled 2026-12-07): A11 (four names), A20 (allowlists track 2.1.336), C1 (`FO_` prefix), C2 (late digest validation), C3 (records unblessed), C12 (env-read knobs, `/workspace/` hard-coded, `--trust-config` preconditions, `--list`). The upward dependency on `projects_dir`/`scan_vis` was accepted by the architecture review once declared in the header (`architecture-review-2026-12-06-first-open-check-final.md:20`).

## Overall Assessment

The tool's contract fits the launcher and its sibling host tools. Entry-point names, argument order, error style, exit codes, the record's location and keying, the state-line casing and the sanitising path all follow established patterns. None of the findings breaks the second unit's planned use at facc8648. The four findings are all small and fixable in place: the size-knob name and comment (F1), the anchor reason's scope (F4), and a header line naming the entry points (F2, F3). It is worth fixing F1 and F4 in this unit, before the second unit's guide makes the knob names and reason strings owner-facing. F4 is a partial regression of the pass-3 F3 fix, which this branch's history describes as done.

## Goal-Alignment Note

- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-09-first-open-host-tool/docs/reviews/api-consistency-review-2026-12-09-first-open-host-tool-p1.md, structured per the api-consistency-reviewer skill, with `Commit: 90b2e60d` as its first line.
- Answered: yes. The whole sourced-tool surface named in the brief (`fo_launch`, `fo_trust`, `fo_check`, `FO_CLAUDE`, `FO_*` knobs, the `.first-open` record format, the screen and refusal messages) was compared with `cc-exit-scan.sh`, `cc-gitdir.sh`, `cc-isolated.sh` on main and the facc8648 launcher's call sites. There are 4 findings, none Breaking or Inconsistent.
- Out of scope: the launcher wiring, `install.sh`, the hook and the guide (the second unit's, not in this diff); the copied `docs/reviews` records; behaviour and security of the check itself (fact-check and security critics); the `FO_TIMEOUT` coverage of `fo_screen` (fact-check Claim 6, a timing matter).
- Escalate: nothing blocking. F4 is new evidence against a fix the 2026-12-04 research doc §7 records as done.
- Decisions I made: I did not re-raise settled rows A11, A20, C1, C2, C3 or C12. F1 is a naming finding about `FO_MAX_READ`'s shape, not the `FO_` prefix C1 settled. I did not run a fixture probe for F4, because the sandbox refuses scripted writes of `.claude/settings.json` fixtures. Its evidence is the complete `fo_cmd` branch and fact-check Claim 17's execution.
