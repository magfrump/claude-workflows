Commit: 5949d959

# API Consistency Review — fix/auto-approve-narrowing (whole branch, final pass)

**Scope:** `git diff main...HEAD` at 5949d959. Contracts: hook stdin/stdout, options, environment, rule syntax, consumers.
**Date:** 2026-12-21
**Based on:** fc-summary.md (Stage 1 fact-check, three replicates). Its items are not re-filed here.
**Executed:** one probe script, `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/a2/probe.sh`. It compared the old and new hook under temp HOME fixtures. It has exited, its fixtures are removed, and `git status --short` in the worktree is clean.

## Baseline Conventions

- **Decision contract.** The hook prints one `hookSpecificOutput` JSON with `permissionDecision: allow`, or nothing. "No answer" means Claude Code decides.
- **Config location.** `${CLAUDE_CONFIG_DIR:-$HOME/.claude}`, where empty falls back. Shared with `devcontainer-config/link-claude-home.sh:36`, `hooks/guard-trusted-writes.py:189` and `scripts/health-check.sh:625`.
- **Hook headers are the reference documentation.** They state inputs, outputs, exit behaviour, overrides and residuals (`claude-config-audit.sh`, `live-verify-gate.sh`, `log-usage.sh`). Consumers point at the header by section name (`hooks/wiring.json:50-51`, `guides/bare-host-hook-wiring.md:214-215`).
- **`--debug`.** Prints `[DEBUG] …` on stderr. Each refusal gives its reason (`Refusing: …`, `CLAUDE_CONFIG_DIR is relative: approving nothing`).
- **`--permissions JSON`.** Replaces the settings files, for testing.

## Name-Pattern Audit

The diff adds no option, subcommand, output field or exit code. The one new external input is `CLAUDE_PROJECT_DIR`, whose name Claude Code defines. The other names are internal and listed for completeness.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `CLAUDE_PROJECT_DIR` (read) | env input | `CLAUDE_CONFIG_DIR`, `HOME` | `hooks/auto-approve-allowed-commands.sh:110-112`; `devcontainer-config/cc-first-open.sh:50` | Consistent. First hook in `hooks/` to read it (Finding 1) |
| `workspace_trusted` | function | `is_command_allowed`, `refuses_construct` | same file | Consistent: a predicate returning a status |
| `EDIT_DENY` | global | `ALLOW_PREFIXES`, `NUL_DELIM`, `REFUSE_CONSTRUCTS` | same file `:150-171` | Consistent |
| `cmd_name`, `words`, `writer`, `unresolved` | jq defs | `lit_word`, `plain_param`, `split_word`, `wrappers` | same file, `SHAPE_FILTER` | Consistent |
| `allow` / `deny-only` | internal record tag, shown by `--debug` | none | none — searched `hooks/*.sh` | New, and documented at `:185-189`. Naming is fine; what it leaves out is Finding 4 |

## Findings

#### 1. The header's "Normal usage" example no longer reads project rules, and the header does not say so

**Severity:** Inconsistent
**Location:** `hooks/auto-approve-allowed-commands.sh:20-21`, `:125-127`
**Move:** Trace the consumer contract (documentation drift)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
- `:20-21`: `#   # Normal usage (reads permissions from settings files)` / `#   echo '{"tool_input":{"command":"ls | grep foo"}}' | auto-approve-allowed-commands.sh`
- `:125-127`: `settings.json` / `# counts only from the folder the session started in (CLAUDE_PROJECT_DIR),` / `# settings.local.json only from that folder's repository root. What the hook`

Claude Code sets `CLAUDE_PROJECT_DIR` for hooks; a terminal does not. I ran the documented form in a trusted project with rule `Bash(touch:*)` and the variable unset. The old hook printed `allow`; the new hook prints nothing (`Loaded 0 allowed prefixes`). With the variable set, the new hook prints `allow`. The silence is the safe direction and bats covers it (`CLAUDE_PROJECT_DIR=''`). But anyone checking their rules with the documented example gets a false "not approved". The header names the variable but never says that unset, relative or missing means project rules are not used.

**Recommendation:** Add `CLAUDE_PROJECT_DIR="$PWD"` to the example, or note that without it only the global file's allow rules count. State the unset case in PROJECT RULES NEED TRUST.

#### 2. `hooks/wiring.json` still says the hook does not read deny rules, and the branch's follow-up list omits it

**Severity:** Inconsistent
**Location:** `hooks/wiring.json:48-49`; `docs/working/research-2026-12-22-auto-approve-narrowing.md`, "For the dev cycle"
**Move:** Trace the consumer contract (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `hooks/wiring.json:48-49`: `"after auto-approve-allowed-commands.sh says allow (host test Q-082), so that hook does",` / `"not read deny rules (Q-092). It is a string match: a spelling without the literal name",`
- Against the hook, `:83-84`: `The` / `# hook reads one deny rule, Edit, and only to approve less:`
- The research doc records only the guide and the README: `**Guide line now wrong:** guides/bare-host-hook-wiring.md:210`

The sentence was true on main and is false after this branch. It sits in the file that wires the hook. The conclusion it supports still holds: the hook does not read Bash deny rules, so the credentials backstop is Claude Code's alone. The file is outside the brief's Paths, so recording it is enough for this branch.

**Recommendation:** Add `hooks/wiring.json:48-49` to the "Guide line now wrong" bullet. Suggested wording: "does not read Bash deny rules".

#### 3. `--permissions` silently turns off the write-target check

**Severity:** Minor
**Location:** `hooks/auto-approve-allowed-commands.sh:16-17`, `:116`, `:337-341`
**Move:** Look for the asymmetry
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
- `:16`: `#   --permissions JSON      Use custom permissions instead of reading from settings files`
- `:116`: `# read for Edit deny rules only. --permissions replaces all of them. Managed`
- `:341`: `… | "A" + . + "\u0000"' 2>/dev/null)`. This branch emits only `A` records, so `EDIT_DENY` stays `false`. (Excerpt is inside `load_rules`, `:334-355`, read whole.)

Before this branch, `--permissions` gave the same answer as a settings file holding the same rules. Now it does not. With a project `Edit(~/.qpp/**)` deny, `cp a ${HOME}/.qpp/t` gets `allow` through `--permissions '["Bash(cp:*)"]'` and no answer when the same rule is in the global settings file. `hooks/wiring.json:85` wires the hook without the option, so no live approval is affected. The cost is a misleading test tool: it also skips the trust check, so it cannot reproduce two of the three narrowings.

**Recommendation:** Say in the option's text that `--permissions` supplies allow rules only, so neither the trust check nor the Edit-deny check runs. No new flag is needed.

#### 4. `--debug` does not say why a project file is `deny-only`

**Severity:** Minor
**Location:** `hooks/auto-approve-allowed-commands.sh:215-220`, `:294`, `:423`
**Move:** Verify error consistency
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
- `:294`: `debug "Settings file (${candidates[i]}): $f"`
- `:423`: `debug "No Bash permissions found, exiting"`
- Sibling refusals in the same file give the reason, `:281`: `debug "CLAUDE_CONFIG_DIR is relative: approving nothing"`

An untrusted workspace and an unset `CLAUDE_PROJECT_DIR` produced identical debug output. By reading, a moved session, a set `GIT_DIR` and an unsupported git also only show `deny-only`. The final line then says no Bash permissions were found, though the file has some. This is now a likely reason for an unexpected prompt, and `--debug` is the only way to diagnose it.

**Recommendation:** Add one `debug` line in `settings_files` when a project file is demoted, naming the cause (no usable `CLAUDE_PROJECT_DIR`, git variable set, no trust key, or not trusted, with the key looked up). `debug` writes to stderr, so it cannot disturb the NUL-delimited stdout.

#### 5. The dependency line omits git, which now decides whether project rules count

**Severity:** Minor
**Location:** `hooks/auto-approve-allowed-commands.sh:10`, `:203-204`
**Move:** Trace the consumer contract
**Confidence:** Medium. The behaviour was executed against an emulated old git. The 2.31 threshold is from memory, not checked here.
**Legibility-target:** for-author

**Evidence:**
- `:10`: `# Dependencies: shfmt, jq`
- `:203-204`: `mapfile -t info < <(git -C "$pdir" rev-parse --path-format=absolute \` / `--show-toplevel --git-dir --git-common-dir 2>/dev/null)`. (Excerpt is inside `settings_files`, `:190-234`, read whole.)

git was already called on main, but only for the root. `--path-format` needs a newer git (2.31, as I recall). My shim made git echo the unknown flag, as older versions do. The result has four lines, neither `case` arm matches, and a trusted project's allow rules are silently ignored. That is fail-safe, and the container has 2.39.5. The exposure is bare-host installs, which `guides/bare-host-hook-wiring.md` supports. `devcontainer-config/cc-verify.sh:250` states its git minimum to the user; this hook does not.

**Recommendation:** Change the line to `shfmt, jq, git (>= 2.31 for project rules)` after confirming the version. `perl`, used at `:799`, is also missing, but that predates this branch.

#### 6. The header does not name the trust record file

**Severity:** Informational
**Location:** `hooks/auto-approve-allowed-commands.sh:122-125`, `:178-179`
**Move:** Trace the consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `:123`: `# projects[KEY].hasTrustDialogAccepted is true in Claude Code's own record, KEY`
- `:179`: `[[ -e "$record" ]] || record="${CLAUDE_CONFIG_DIR:-$HOME}/.claude.json"`

SETTINGS SOURCES gives exact paths for every other input. The trust record's path appears only in code. Its fallback is `$HOME`, not `$HOME/.claude` as everywhere else in this repo. The research doc's measurements confirm this is right, but it looks like a typo to a maintainer who knows the convention.

**Recommendation:** Name both paths in the header, and say in one clause that the different fallback is Claude Code's own.

## What Looks Good

- **The output contract is unchanged.** Stdout is still empty or the same single `allow` object, with no `ask`, `deny` or new field. Refusals use the existing no-answer path.
- **The extractor is unaffected.** `parse_commands 'cp a $X | tee ~/b'` gives identical output and exit code on old and new. The write check sits behind `REFUSE_CONSTRUCTS`.
- **Wiring needs no change.** The command, matcher and arguments in `hooks/wiring.json` still work, so merged settings files are not stranded.
- **The global settings path still matches `link-claude-home.sh`'s `DEST`.** An empty value falls back and a relative one approves nothing.
- **The narrowed rule syntax reaches no shipped rule.** I found no `Bash(...)` rule in `hooks/wiring.json`, the guides, skills or workflows that relies on covering a path under its prefix.
- **No consumer of the removed debug text.** Nothing outside docs/reviews and runs/ matches `Reading rules from:`.
- **The new refusal reason** goes through the existing `REFUSE <reason>` channel and reads like its neighbours.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "Normal usage" example ignores project rules without `CLAUDE_PROJECT_DIR` | Inconsistent | `hooks/auto-approve-allowed-commands.sh:20-21`, `:125-127` | High |
| 2 | `wiring.json` says the hook reads no deny rules; missing from follow-up list | Inconsistent | `hooks/wiring.json:48-49` | High |
| 3 | `--permissions` skips the Edit-deny check, undocumented | Minor | `hooks/auto-approve-allowed-commands.sh:16`, `:337-341` | High |
| 4 | `--debug` gives no reason for `deny-only` | Minor | `hooks/auto-approve-allowed-commands.sh:215-220`, `:294` | High |
| 5 | Dependency line omits git and its version | Minor | `hooks/auto-approve-allowed-commands.sh:10`, `:203` | Medium |
| 6 | Trust record path only in code | Informational | `hooks/auto-approve-allowed-commands.sh:122-125` | High |

## Overall Assessment

The branch is consistent with the hook's established contract, and I found nothing breaking. The approvals it withdraws are the stated purpose and fall through to Claude Code's prompt. No probe here showed a silent-to-allow change through the settings files. All six findings concern documentation or diagnostics, and all can be fixed in place: five in the hook, and one as a line in the research doc. Findings 1 and 2 matter most, because each leaves a false or misleading statement where a reader would look first.

## Goal-Alignment Note

- **Success criterion:** A markdown API consistency review structured per the api-consistency-reviewer skill, every finding with severity, location, verbatim evidence and confidence.
- **Answered:** yes.
- **Out of scope:** the `Bash(X)` exact-rule and `ask`-rule gaps (already routed); Stage 1's items; the guide and README drift the research doc already records.
- **Escalate:** none. Finding 2's file is outside the brief's Paths, so record it rather than edit it here.
- **Decisions I made:** the write guard refused my first inline probe, which did not run. I followed its advice and the shared brief: the probe became a script file with fixtures only in my scratch directory.
