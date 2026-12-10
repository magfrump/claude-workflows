Commit: 1fd5b8e8

# API Consistency Review — feat/first-open-host-tool (final confirming pass, 3rd attempt)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 1fd5b8e8: `devcontainer-config/cc-first-open.sh` (397 lines), `test/cc-first-open.bats`, `docs/failure-patterns.md` (FP-210), both research docs. Public surface: the owner-facing screen, its "on" line and refusal reasons, the printed `cc-isolated --trust-config DIGEST REPO` hint, the `<project-id>.first-open` record, the `fo_launch` / `fo_trust` entry points with `FO_CLAUDE`, and the `FO_*` knobs.
**Date:** 2026-12-09
**Based on:** the Stage 1 fact-check merge for this pass (three replicates, in the brief); this unit's pass-1, pass-2 and pass-4 API reports; override-log rows dated 2026-12-07 and 2026-12-09.

## Baseline Conventions

- **Host-tool function names** (`devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/cc-gitdir.sh`): a lowercase per-tool prefix with a few public entry points. `fo_*` follows it; the `FO_` prefix and size-knob names were declined as renames (2026-12-07 C1; 2026-12-09 C4).
- **Errors and exit codes** (`devcontainer-config/cc-isolated.sh`): `ERROR: <sentence>` on stderr; 0 ok, 1 refused, 2 bad usage. `fo_trust` (`cc-first-open.sh:373-397`) matches.
- **Per-project state:** `$(projects_dir)/<project-id>.<suffix>`; `.first-open` sits beside `.profile`.
- **Refusal rows** (this tool, nearest precedent): `<subject> (<reason>)`; command rows `<label> (<file>): <command> (<reason>)`. The jq-emitted layouts are the declined C18.
- **Locale pinning** (repo precedent): an exported pin for the whole script (`export LC_ALL=C` at `scripts/questions.sh:84`, `scripts/paper-queue.sh:35`, `scripts/live-verify-trailer-scan.sh:82`) or a per-command prefix (`env LC_ALL=C grep` at `scripts/dev-cycle.sh:166`, `:369`; `LC_ALL=C sort -u` in this very file at `cc-first-open.sh:315`). Both reach child processes.
- **Instruction files** (this tool): `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md` and `.claude/rules/*`, `.claude/CLAUDE.md` are listed under "Loads as instructions", not counted, unless linked (`cc-first-open.sh:19`, `:264`, `:273`).

## Name-Pattern Audit

No public name is new since pass 4 (bee9faa8..1fd5b8e8 changes one condition, one `local`, the header, and one reason text). The full branch's names, re-checked:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `fo_launch`, `fo_trust`, `fo_check`, `fo_scan`, `fo_screen` | functions | `git_exit_scan`, `launch_gitdir_ok`, `scan_git_dirs` | `devcontainer-config/cc-exit-scan.sh`, `cc-gitdir.sh` | Consistent (entry points unmarked: declined, C5) |
| `fo_record_path` | function | `projects_dir`, `project_id` | `devcontainer-config/cc-isolated.sh` | Consistent |
| `FO_CLAUDE`, `FO_STATE`, `FO_DIGEST`, `FO_ERR` | output globals | `HOST_TOOLS_ERR` | `devcontainer-config/cc-isolated.sh` | Consistent (`*_ERR`) |
| `FO_MAX_DEPTH/FILES/BYTES/READ`, `FO_TIMEOUT`, `FO_JQ` | env knobs | `CC_VERIFY_ROOT`, `CC_EGRESS_DIR` | `devcontainer-config/cc-verify.sh`, `init-firewall.sh` | Declined renames (C1, C4); not re-raised |
| `--trust-config DIGEST [REPO]` (printed only) | CLI flag | `--probe-only [WS]`, `--bless`, `--list` | `devcontainer-config/cc-isolated.sh:17` | Consistent in form (A11 acknowledged) |
| `<project-id>.first-open` | state file | `<project-id>.profile` | `devcontainer-config/cc-isolated.sh` | Consistent |
| `cc-first-open-v1` | digest tag | none | none — searched `devcontainer-config/*.sh` for `-v1` | New, deliberate |
| `(another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)` / `(another case or spelling of a configuration name: not modelled)` | refusal texts | each other | `devcontainer-config/cc-first-open.sh:268`, `:283` | Consistent enough: shared prefix, the longer adds the reason only that arm can have; pass-4 F1 closed. But "one refusal text" in rubric C17 and commit 1fd5b8e8 is not literally true (F4) |
| `local LC_ALL=C` in `fo_scan` | locale pin idiom | `export LC_ALL=C`; `LC_ALL=C sort -u`; `env LC_ALL=C grep` | `scripts/questions.sh:84`; `cc-first-open.sh:315`; `scripts/dev-cycle.sh:166` | Inconsistent: the only unexported pin, and the only one that does not reach the commands it is meant for (F1) |

## Findings

#### F1. `fo_scan`'s locale pin is the one unexported pin in the repo, so it misses the `find` walks it was added for

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:226` (against `:228-238`, `:315`)
**Move:** 1, 2 (idiom against the grain)
**Confidence:** High

Precedent: an exported or per-command `LC_ALL=C` used in `devcontainer-config/cc-first-open.sh:315`, `scripts/questions.sh:84`, `scripts/paper-queue.sh:35`, `scripts/dev-cycle.sh:166`

This is the API-facing half of the fact-check's Incorrect verdict on `:226`. Every other locale pin in the repo either exports `LC_ALL` or prefixes the command, including this file's own digest sort at `:315`. `local LC_ALL=C` does neither: bash's own matching and `${p,,}` (`:266-268`) are pinned, but the child `find` (`-ipath`/`-iname` folding and the `[! -~]` range at `:229-233`), `jq`, `grep` and `awk` keep the caller's locale unless the caller had already exported `LC_ALL`. Probe (`f3api/probe`, `timeout`, bash 5.2.15): `env -u LC_ALL bash -c 'f(){ local LC_ALL=C; env | grep -c ^LC_ALL=; }; f'` prints `0`; with an exported `LC_ALL` the local is passed on. So the comment's contract ("must not depend on the host's locale") holds for half the walk, and the half that differs is the walk that decides what is counted. Fails closed or open depends on the locale; not runnable here (no tr_TR locale, `find` is bfs).

**Recommendation:** `local -x LC_ALL=C` (0 lines; matches the repo's exported-pin idiom and covers find, jq, grep and awk in `fo_scan`), or the fact-check's planned `LC_ALL=C` prefix before both `timeout ... find` (0 lines; matches `:315`). Either keeps the tool at 397 lines and the unit at 800. Correct the rubric C19 row and the 12-09 doc's pass-4 bullet in the same commit.

#### F2. An instruction file directly under `.claude/` (`AGENTS.md`, `CLAUDE.local.md`) turns settings off and leaves an empty screen, while `.claude/CLAUDE.md` is listed and gates nothing

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:264-265` (arm order), `:273`; header `:19`
**Move:** 7 (asymmetry), 4 (helpful messages)
**Confidence:** High

Precedent: instruction names listed under "Loads as instructions", not counted, used in `devcontainer-config/cc-first-open.sh:264` and `:273`

The instruction arm at `:264` takes only `.claude/rules/*` and `.claude/CLAUDE.md`; `.claude/AGENTS.md` and `.claude/CLAUDE.local.md` (both walked by `-name` at `:233`) fall into the generic `*/.claude/*` arm at `:265`, are counted and digested, and match no listing branch. Probe (`f3api/probe/p1.txt`): a checkout holding only `.claude/AGENTS.md` prints `First-open check of …`, no group at all, `Digest: c840…`, `Project settings: OFF`, and the acknowledge hint; the same checkout with `.claude/CLAUDE.md` instead prints `Project settings: on (…)`. The owner is asked to acknowledge a digest of nothing shown, and the restored header (`:19`, "instruction files (unless linked) … are listed, not gated") is false for these two names. Unchanged since facc8648 (`:267-268` there). Related to, but not the same as, declined C8 (digested skills not named) and C15 (advisory names inside a worktree under `.claude/`): the new evidence is a top-level `.claude/` instruction name producing an empty screen that contradicts the header. Fails closed.

**Recommendation:** extend the `:264` pattern to `*/.claude/rules/*|*/.claude/CLAUDE.md|*/.claude/CLAUDE.local.md|*/.claude/AGENTS.md` (0 lines; the line grows), so they are listed like `.claude/CLAUDE.md`; or, if counting them is intended, say so in `:19` (0 lines). A fixture can join the advisory-groups case (`test/cc-first-open.bats`, ~0-1 line).

#### F3. The printed "on" line and the header give two different lists of what keeps settings off

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:352` against `:14-17`; `test/cc-first-open.bats:63`
**Move:** 7 (asymmetry), 3 (documentation drift)
**Confidence:** High

Precedent: the enumerated list in `devcontainer-config/cc-first-open.sh:14-17`

Pass 4 restored the header's list ("no settings file, .mcp.json, skill, subagent, command or workflow in any case or spelling, no link or non-ASCII name under .claude, no linked instruction file, no file that is not regular"). The owner-facing line at `:352` still says "no settings file, .mcp.json, skill, subagent, command, workflow or link under .claude". The line is true when printed (all those kinds were absent), so nothing misleads about safety; it is the shorter of two copies of one contract, and the one owners will quote. The test at `:63` pins the shorter text.

**Recommendation:** leave as is at the cap, or append "(in any case or spelling)" to `:352` and `:63` (0 lines each). Consider it when the second unit's guide quotes the line.

#### F4. "One refusal text" (rubric C17, commit 1fd5b8e8) is two texts sharing a prefix

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:268`, `:283`; `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md` row C17
**Move:** 4 (error consistency)
**Confidence:** High

Precedent: `(another case or spelling of a configuration name…: not modelled)` used in `devcontainer-config/cc-first-open.sh:268`, `:283`

Probe output puts both on one screen: `.MCP.json (another case or spelling of a configuration name: not modelled)` and `.claude/Settings.json (another case or spelling of a configuration name, or a non-ASCII name where one stands: not modelled)`. This is the shape pass-4 F1 asked for (same category, no hedged question), and the tests grep the common prefix, so the consumer-facing problem is closed. Only the record overstates it.

**Recommendation:** no code change. The rubric row's wording can say "one category, a shared prefix" when it is next edited; the commit is history.

#### F5. A16's fix suppresses the anchoring advice for `python3 run.py "$CLAUDE_PROJECT_DIR"/x`, where anchoring would help

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:111-114`
**Move:** 4 (helpful messages)
**Confidence:** High

Precedent: anchoring reason for a relative interpreter script used in `devcontainer-config/cc-first-open.sh:113` (`python3 run.py` case, `test/cc-first-open.bats:167`)

The new conjunct (`out[2]` not anchored) fixes pass-4 F3 (`node inspect @R/x.js` no longer told to anchor). It also turns `python3 run.py "$CLAUDE_PROJECT_DIR"/run.py` from the anchoring reason to the allowlist reason (probe: `… (not an in-checkout file named by a path with a slash, nor a reviewed interpreter running one)`), though `run.py` is the script and anchoring it is the fix. The fact-check lists this; the tool cannot tell a subcommand from a script without per-interpreter knowledge (A16's recorded residual). Fails closed either way.

**Recommendation:** accept; record it beside A16's residual so the second unit's guide does not promise the anchoring advice for every relative script.

## What Looks Good

- **Pass-4 F1 closed in substance:** every variant refusal now starts with the same category phrase, the hedged `?` text is gone, and the tests grep the shared prefix at all six sites (`test/cc-first-open.bats:242-245`).
- **Pass-4 F3 closed:** `node inspect`/`bash +x` with an anchored script now get the same allowlist reason as `bash -x`, at 0 lines.
- **Header contract restored:** `:14-17` enumerates what the walk counts, matching the `find` clauses at `:229-235`.
- **`fo_trust` and state:** exit codes 0/1/2, `ERROR:` on stderr with "Nothing recorded", `%q`-quoted hints, `.first-open` beside `.profile`, a versioned digest tag; unchanged and consistent.
- **No breaking change:** the tool is inert on main (nothing sources it), so it has no existing consumer.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | `local LC_ALL=C` is unexported, unlike every other pin; `find`/jq/grep keep the host locale | Minor | `devcontainer-config/cc-first-open.sh:226` | High |
| F2 | `.claude/AGENTS.md` / `.claude/CLAUDE.local.md` counted, unlisted: empty screen, settings off; `.claude/CLAUDE.md` listed and on | Minor | `devcontainer-config/cc-first-open.sh:264-265`, `:19` | High |
| F3 | "on" line lists fewer kinds than the header | Informational | `devcontainer-config/cc-first-open.sh:352` vs `:14-17` | High |
| F4 | "One refusal text" is two with a shared prefix | Informational | `devcontainer-config/cc-first-open.sh:268`, `:283`; rubric C17 | High |
| F5 | Anchoring advice now withheld from `python3 run.py @R/x` | Informational | `devcontainer-config/cc-first-open.sh:111-114` | High |

## Overall Assessment

The branch is consistent with the launcher's and sibling host tools' conventions (names, exit codes, `ERROR:` style, state location, paste hints), and the pass-4 API fixes (one refusal category, no anchoring advice for anchored scripts) landed correctly at 0 lines. Two Minor items remain, both fixable at 0 lines: the locale pin uses the one idiom in the repo that does not reach child processes (F1, the API-side view of the fact-check's Incorrect verdict), and two instruction names directly under `.claude/` gate settings while showing the owner an empty screen (F2, pre-existing). The rest is wording. Everything fails closed; nothing here blocks merge on API grounds, and F1 and F2 are cheap enough to take now.

Endorsement claims routed to code-fact-check: (1) F1's claim that `local LC_ALL=C` is not passed to `find` when the caller has not exported `LC_ALL` (already the fact-check's Incorrect verdict; probe above confirms the export rule). (2) F2's claim that `.claude/AGENTS.md` alone yields OFF with no listed group (probe `f3api/probe/p1.txt`). (3) Whether Claude Code 2.1.336 loads `.claude/AGENTS.md` or `.claude/CLAUDE.local.md` at all, which decides between F2's two fixes; not checkable here.

Probes: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f3api/probe/p1.sh` (output `p1.txt`) and one inline `env`/`bash` check, each under `timeout`, temp dir removed; nothing left running.
