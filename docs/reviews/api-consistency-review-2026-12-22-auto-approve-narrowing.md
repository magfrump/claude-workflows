Commit: 0a88f681

# API Consistency Review — fix/auto-approve-narrowing (whole branch, final pass)

**Scope:** `git diff main...HEAD` at 0a88f681. Contracts covered: hook stdin/stdout, options, environment, rule syntax, consumers.
**Date:** 2026-12-21
**Based on:** fc-summary.md (Stage 1 fact-check, three replicates). Its items are not re-filed here.
**Executed:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/a3/probe.sh`, which runs the old and new hook on temp HOME fixtures. It has exited, its fixtures are removed, and the worktree is clean.

## Baseline Conventions

- **Decision contract:** the hook prints one `hookSpecificOutput` object with `permissionDecision: allow`, or nothing. Nothing means Claude Code decides.
- **Config location:** `${CLAUDE_CONFIG_DIR:-$HOME/.claude}`, as in `devcontainer-config/link-claude-home.sh:36` and `scripts/health-check.sh:625`.
- **Reference documentation:** the hook's header. `hooks/wiring.json:50-51` and the bare-host guide point to it by section name.
- **Options:** `--debug` writes `[DEBUG] …` to stderr with a reason per refusal. `--permissions JSON` replaces the settings files, for testing.
- **Subcommand:** `parse_commands` lists commands, with exit codes separate from the hook path.

## Name-Pattern Audit

The diff adds no option, subcommand, output field or exit code. Its new external inputs are named by Claude Code, not by this repo. The internal names that show up in `--debug` output or tests are included.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `CLAUDE_PROJECT_DIR` | environment input | `CLAUDE_CONFIG_DIR` | `devcontainer-config/cc-first-open.sh:50` | Consistent: Claude Code's own name |
| `.claude.json`, `.config.json` | input files | `settings.json`, `settings.local.json` | hook header, `:5-7` | Names are Claude Code's; paths missing from the header (Finding 4) |
| `workspace_trusted`, `trust_key` | functions | `settings_files`, `read_settings_rules`, `is_command_allowed` | `hooks/auto-approve-allowed-commands.sh` | Consistent: snake_case |
| `EDIT_DENY` | global flag | `REFUSE_CONSTRUCTS`, `NUL_DELIM` | same file | Consistent: upper-case true/false flag |
| `allow` / `deny-only` / `assume-edit-deny` | record tags (first two shown by `--debug`) | none | none — searched `hooks/*.sh` | New category, documented above `settings_files` |

## Findings

#### 1. Three consumer documents describe the old contract until the recorded follow-up lands

**Severity:** Minor (Inconsistent in kind; lowered because the branch records all three)
**Location:** `guides/bare-host-hook-wiring.md:210`, `hooks/wiring.json:48-49`, `README.md:163`
**Move:** Trace the consumer contract (documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `guides/bare-host-hook-wiring.md:210`: `It emits only `allow` or nothing, and it does not read deny rules: Claude Code`
- `hooks/wiring.json:48-49`: `so that hook does",` / `"not read deny rules (Q-092).`
- The research doc, `:150`, records the guide and the README: `**Guide line now wrong:** `guides/bare-host-hook-wiring.md:210``
- The research doc, `:151`: `**`hooks/wiring.json:48-49` is now wrong the same way**`

The hook now reads whether an `Edit` deny exists, so the first two statements become false at merge. README's two conditions are no longer enough for an approval. The conclusion both statements support still holds: Claude Code alone enforces the credentials deny. The earlier pass found these files outside the brief's Paths, so recording them is the right handling here.

**Recommendation:** No change on this branch. Carry both research-doc bullets into the merge record so the follow-up is not lost.

#### 2. `--debug` gives a wrong or missing reason for two of the new refusals

**Severity:** Minor
**Location:** `hooks/auto-approve-allowed-commands.sh:241`, `:245`, `:319`, `:451`, `:809`
**Move:** Verify error consistency
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
- `:809`: `then "write to a target that is not a literal path, under an Edit deny rule"` (inside `SHAPE_FILTER`)
- `:245`: `if [[ -z "$key" ]]; then printf '%s\0' assume-edit-deny ""; fi` (inside `settings_files`, read whole)
- `:451`: `debug "No Bash permissions found, exiting"` (inside `main`)

Two cases from the probe:
- **Assumed deny.** With `CLAUDE_PROJECT_DIR` unset and no deny rule anywhere, `cp $S b` printed `Refusing: write to a target that is not a literal path, under an Edit deny rule`. No such rule exists; the hook assumed one.
- **Untrusted project.** The output showed `trust key [@T@/proj]`, then `Settings file (deny-only)`, then `No Bash permissions found`. The file does hold a Bash allow rule. Nothing says the workspace is untrusted.

HEAD's `Session folder […]` line does separate an unset project folder from an untrusted one. Other refusals in this file name their cause, for example `CLAUDE_CONFIG_DIR is relative: approving nothing`. Only diagnosis is affected, not the decision.

**Recommendation:** Print one debug line when the deny is assumed, and one when `workspace_trusted` fails. Both go to stderr, so the decision output is unaffected.

#### 3. The header words the write-target check as conditional, but the shipped wiring always turns it on

**Severity:** Informational
**Location:** `hooks/auto-approve-allowed-commands.sh:90-91`; `hooks/wiring.json:142-145`
**Move:** Trace the consumer contract
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
- Hook `:90-91`: `So when a settings` / `# file below denies Edit, a line where cp, mv, install, ln, tee or sed -i, or a`
- `hooks/wiring.json:145`: `"Edit(~/CLAUDE.md)"`, one of four shipped `Edit(...)` denies

Every install that merges `wiring.json` has an `Edit` deny in its global file. For those users, `cp *.txt out/` under `Bash(cp:*)` always loses the hook's approval, whatever folder it writes to. I confirmed this with the shipped deny list: the old hook printed `allow`, the new one prints nothing. `cp a b` is still approved. This is intended, and the research doc says Claude Code prompts for `cp *.txt out/` itself.

**Recommendation:** Optionally add "(the shipped wiring does)" after "denies Edit".

#### 4. The header still does not give the trust record's path

**Severity:** Informational
**Location:** `hooks/auto-approve-allowed-commands.sh:126`, `:184-185`
**Move:** Trace the consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `:126`: `# projects[KEY].hasTrustDialogAccepted is true in Claude Code's own record, KEY`
- `:185`: `[[ -e "$record" ]] || record="${CLAUDE_CONFIG_DIR:-$HOME}/.claude.json"` (`workspace_trusted`, `:183-189`, read whole)

SETTINGS SOURCES gives exact paths for the settings files it reads. This file's path is only in the code and the research doc. Its fallback is `$HOME`, not the repo's usual `$HOME/.claude`. That matches the research doc's measurement, but a later maintainer could "correct" it. The earlier pass raised this and it is unchanged at HEAD.

**Recommendation:** Name `.claude.json` in the header, and say that the `$HOME` fallback is Claude Code's own.

## What Looks Good

- **Output contract unchanged.** Every probed call printed either nothing or the same single `allow` object, with exit 0.
- **Extractor compatible.** For three inputs (one a parse error), `parse_commands` gave identical output and exit codes on old and new. An unknown option still exits 1. `--help` still prints the whole header, now 152 lines instead of 110.
- **Three earlier findings are closed.** The usage example now sets `CLAUDE_PROJECT_DIR=$PWD`, the dependency line names git, and `--permissions` is documented as `Allow rules only: the trust and Edit deny checks below do not run`. The probe matches that last statement.
- **Rule syntax documentation matches the matcher.** RULE SYNTAX and `is_command_allowed` agree that a path under a prefix is never covered.
- **Wiring needs no edit to keep working.** The command, matcher and arguments are unchanged, so already merged settings are not stranded.
- **Tests follow the new contract.** `setup()` supplies the project folder and the trust record, as Claude Code would.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Guide, wiring comment and README describe the old contract (recorded follow-up) | Minor | `guides/bare-host-hook-wiring.md:210`, `hooks/wiring.json:48-49`, `README.md:163` | High |
| 2 | `--debug` gives a wrong or missing reason for an assumed deny and an untrusted project | Minor | `hooks/auto-approve-allowed-commands.sh:241-245`, `:451`, `:809` | High |
| 3 | Write-target check is always on under the shipped wiring; header words it as conditional | Informational | `hooks/auto-approve-allowed-commands.sh:90-91` | High |
| 4 | Trust record path missing from the header | Informational | `hooks/auto-approve-allowed-commands.sh:126`, `:184-185` | High |

## Overall Assessment

The branch is consistent with the hook's established contract. I found nothing Breaking and nothing that needs fixing before handoff. The approvals it withdraws are its stated purpose, and each falls through to Claude Code's own decision by the existing no-answer path. The remaining items are documentation and diagnostics. Finding 1 is already routed. Findings 2 to 4 are optional small edits in the hook; any such edit touches an enforcement file and needs its commit trailer.

## Goal-Alignment Note

- **Success criterion:** A markdown API consistency review structured per the api-consistency-reviewer skill, every finding with severity, location, verbatim evidence and confidence.
- **Answered:** yes.
- **Out of scope:** the `Bash(X)` exact-rule and `ask`-rule gaps (already routed), and Stage 1's items.
- **Escalate:** none.
- **Decisions I made:** I rated Finding 1 Minor because the branch already records it. I did not run the bats suite or a live Claude Code check.
