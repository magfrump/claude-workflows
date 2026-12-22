Commit: 0a88f681

# Security Review — fix/auto-approve-narrowing (final pass, Stage 2)

**Scope:** whole branch, `git diff main...HEAD`; hook read in full (1,067 lines), bats diff and research doc read
**Date:** 2026-12-21
**Based on:** the Stage 1 fact-check summary (`review/fc-summary.md`) at 0a88f681
**Result:** 0 Critical, 0 High, 0 Medium, 1 Low, 1 Informational. No old-silent → new-allow change seen.

## Trust Boundary Map

```
B1: [settings files of an untrusted clone]     → [settings_files + workspace_trusted: "allow" / "deny-only"] → [ALLOW_PREFIXES]  (new)
B2: [.git entries on disk, git's answer]       → [trust_key: back-link check, root == pdir/proot]            → [trust-record key] (new)
B3: [command text from the model]              → [shfmt AST + SHAPE_FILTER + redirect check]                 → [permission "allow"] (narrowed)
B4: [Edit deny rules in any session folder]    → [SETTINGS_RULES_JQ "E" record, or assume-edit-deny]         → [writer check in SHAPE_FILTER] (new)
```

```
S1: project settings files        — runtime-mutable — UNTRUSTED for granting allow (clone-supplied);
                                                      trusted for approving less (Edit deny only narrows)
S2: .git file, worktree gitdir    — runtime-mutable — UNTRUSTED for choosing the trust key (needs the back link)
S3: git rev-parse output          — request-time    — UNTRUSTED for the key (not used for it); names the file to read,
                                                      which counts only if equal to a session folder
S4: Claude Code's trust record    — runtime-mutable — trusted: whoever can write it has already set trust for Claude Code
S5: hook environment (HOME, CLAUDE_CONFIG_DIR, CLAUDE_PROJECT_DIR) — set by Claude Code — trusted for folder choice
S6: tool_input.command            — request-time    — UNTRUSTED (all sinks)
S7: user's global settings file   — runtime-mutable — trusted for allow rules
```

The branch adds one real boundary: a cloned repository's own allow rules no longer count until the user's trust record names that repository. Both new inputs fail towards less approval. An unknown key means no project rules and an assumed Edit deny.

## Findings

#### 1. "Fails closed" does not hold for a settings path symlinked into an unsearchable folder

**Severity:** Low
**Location:** `hooks/auto-approve-allowed-commands.sh:318-326`; claim at `:100-103`
**Boundary:** B4
**Move:** #3, check the error path
**Confidence:** High on the mechanism (executed in Stage 1, r2); Low that it gives an approval Claude Code would not
**Legibility-target:** for-author

**Evidence** (`:318-326`; excerpt ends inside `read_settings_rules`, which continues to `:330`, read):
```
    if [[ -e "$f" ]]; then
      debug "Settings file (${candidates[i]}): $f"
      files+=("$f") uses+=("${candidates[i]}")
    elif [[ -d "${f%/*}" && ! -x "${f%/*}" ]]; then
      debug "Cannot look inside ${f%/*}: approving nothing"
      return 1
    else
      debug "Settings file not found: $f"
    fi
```
The claim (`:100-101`): "FAILS CLOSED on its inputs: if any settings file below exists but cannot be / read".

The new branch tests only the immediate parent folder. If the settings file, or `.claude` itself, is a symlink into a folder the user cannot search, `-e` is false and the file counts as missing. Its Edit deny is then dropped silently, and a global `Bash(cp:*)` can approve a non-literal write. H2 asks for a loud refusal here.

It is Low, not Medium, because no violated property is shown. Claude Code runs as the same uid and presumably cannot read the file either, so its deny would not be in force. The old hook did the same, and an untrusted clone gains no allow rule from it.

**Recommendation:** Either refuse when a path is a symlink but does not resolve (`-L "$f"` or `-L "${f%/*}"` with `! -e`), or add the case to the header as a residual. The refusal would also stop approvals for a harmless dangling link, so the one-line residual is the cheaper option under S1. Not a merge blocker.

#### 2. The write-target residual does not name `rm`, `touch` or `mkdir` in the header, and they were never measured

**Severity:** Informational
**Location:** `hooks/auto-approve-allowed-commands.sh:93-94`, `:761-764`; `docs/working/research-2026-12-22-auto-approve-narrowing.md:122`
**Boundary:** B3, B4
**Move:** #11, enumerate bypasses
**Confidence:** High that the hook approves them; Low that Claude Code alone would prompt
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `:93-94`: "RESIDUALS: other writers / (dd, rsync, `/bin/c? a b`, ...)". `:763`: `| ($n | IN("cp","mv","install","ln","tee"))`. My run, with an Edit deny on `~/.qpp/**` and each command allow-listed:
```
old=allow(0)     new=allow(0)     | rm ${HOME}/.qpp/t
old=allow(0)     new=allow(0)     | touch ${HOME}/.qpp/t
old=allow(0)     new=allow(0)     | mkdir ${HOME}/.qpp/t
old=allow(0)     new=allow(0)     | cd ${HOME} && rm .qpp/t
```
The brief limits this case to "the listed commands", and both texts give open-ended residual lists. This is therefore a stated relaxation, valid under S1, and not a missed case. The gap is in what the reader learns: `rm` appears only in the research doc, `touch` and `mkdir` in neither, and `writes-before.txt` has no row for any of them. Whether Claude Code would have prompted is unknown.

**Recommendation:** Add `rm`, `touch` and `mkdir` to the header's residual list, and hand the hook-free measurement to the dev cycle. Do not add them to `writer` unmeasured: that could create prompts Claude Code would not raise, which the brief counts as a defect.

## Untested bypass candidates

- **Worktree of a bare repository in a folder named `.git`** (B2). `trust_key` returns the parent folder. Claude Code's key for it is unknown; the orchestrator says it is being measured. An approval still needs that parent to be trusted.
- **A settings file replaced between the trust check and the read** (B1). Not raced. It needs a concurrent writer inside an already trusted project.
- **Edit denies in managed settings or `--settings` files** (B4). The header records that they are not read. Not exercised.
- **Edit deny near-spellings** (B4). Only `Edit` or `Edit(` counts. `Write(...)`'s effect on Bash writes is recorded as unmeasured in the research doc.

## Endorsement Claims

The trust and write-target guards have the untested candidates above, so these claims cover only the inputs I ran.

- **Claim:** In eleven constructed setups where a folder poses as, points at or sits inside a trusted repository, the project's `Bash(touch:*)` rule was not approved.
  **Location:** `hooks/auto-approve-allowed-commands.sh:194-240`
  **Evidence:** executed
  **Verified:** all silent on the new hook: a borrowed worktree `gitdir`; a fake main checkout inside the folder; a worktree entry symlinked to the trusted folder; a back link pointing elsewhere; `core.worktree` set to the trusted folder; `gitdir:` set to the trusted `.git`; `.git` symlinked to it; an embedded repository naming the trusted worktree; an untrusted repository nested in a trusted one, both as the session folder and after a trusted session moved into it; no trust record. The old hook approved all of these except `core.worktree`. A real linked worktree and a session started through a symlink to a trusted folder were still approved.
  **Not verified:** Claude Code's own answer in these setups.
  **route: code-fact-check**

- **Claim:** Folder names with shell or subscript metacharacters neither run code nor lose the Edit deny.
  **Location:** `hooks/auto-approve-allowed-commands.sh:216-255`
  **Evidence:** executed
  **Verified:** 14 names, including `a]b`, `$(touch PWNED)`, backticks, `@`, `*`, `-n`, a lone backslash, a tab and byte 0xFF. For each: deny honoured from inside and from another repository, trusted rules approved, untrusted rules silent. No `PWNED` file appeared.
  **Not verified:** the same names on a linked worktree's main checkout.
  **route: code-fact-check**

- **Claim:** With an Edit deny in the session's folder, `cp a $X` gets no answer when git is absent, git exits 128 (at the root or in a subfolder), the current folder is deleted, `CLAUDE_PROJECT_DIR` is unset, or `HOME` is unset with a config dir set.
  **Location:** `hooks/auto-approve-allowed-commands.sh:221-245, 295-330, 362-383`
  **Evidence:** executed
  **Verified:** each case run; all silent. With git absent, a literal `cp a b` under the global rule was still approved, as intended.
  **Not verified:** `settings_files` being killed partway. `:305` does not check its exit status, so a truncated list would go unnoticed; I found no input that causes one.
  **route: code-fact-check**

- **Claim:** 25 non-literal `cp`, `tee`, `sed -i` and `cd`-beside-writer spellings get no answer under an Edit deny.
  **Location:** `hooks/auto-approve-allowed-commands.sh:749-764, 805-809`
  **Evidence:** executed
  **Verified:** among them `cp -t ${HOME}/…`, `--target-directory="$D"`, `cd "-"`, `cd -- -`, `cd -P ~-`, `sed --in-p`, `sed -l5 -i`, `sed -f s.sed $D -i`, `tee -a -- $D`, `|& tee $D`.
  **Not verified:** `mv`, `install` and `ln` in these extra spellings; the bats cases cover their basic forms.

## Primitive sweep

No `eval`, `source` or `sh -c` runs on input. `get_shell_c_inner` output is re-parsed as text, not executed.

Primitive: subprocess given untrusted text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:186` `jq -en --arg key` | S2, S4 | own argv element; static program | cleared |
| `:221` `git rev-parse` | S3 | output used only as a path and compared | cleared; does not choose the key |
| `:329` `jq -nj … --args` | S1, S7 | absolute paths, or `./…` with a deleted cwd; newline refused | cleared |
| `:369` `jq -j` | `--permissions` option | stdin; testing only | cleared |
| `:435` `jq -r` | S6 | stdin | cleared |
| `:827` `perl -pe` | S6 | stdin; static program | cleared, unchanged |
| `:842` `shfmt` | S6 | stdin | cleared, unchanged |
| `:861` `jq -r "$JQ_FILTER"` | S6 | stdin; static program | cleared, unchanged |
| `:910` `jq --argjson edit_deny` | S6, S1 | value is the hook's own true/false | cleared |

Primitive: path opened or entered from repository-controlled text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:197` read `$1/.git` | S2 | `-f` test first | cleared; read only |
| `:204` `cd -- "$link"` | S2 | `--`, empty `CDPATH`, in a subshell | cleared; back link must match |
| `:205` read `$wt/gitdir` | S2 | failure gives no key | cleared |
| `:206` `cd -- "${back%/.git}"` | S2 | same, then compared with `$1` | cleared |
| `:224` `cd -- "$CLAUDE_PROJECT_DIR"` | S5 | must be absolute, no newline | cleared |
| `:318-329` settings files | S1, S7 | one-document and shape checks | Finding 1 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | "Fails closed" misses a settings path symlinked into an unsearchable folder | Low | B4 | `hooks/auto-approve-allowed-commands.sh:318-326` | High (mechanism) / Low (impact) |
| 2 | `rm`, `touch`, `mkdir` residual not named in the header, not measured | Informational | B3, B4 | `hooks/auto-approve-allowed-commands.sh:93-94` | High (behaviour) / Low (native answer) |

## Overall Assessment

The change narrows access, and I found nothing that widens it. In about 110 paired old/new runs, no command went from silent to allow. The trust key comes from `.git` entries with a back-link check, which held against every impersonation I built. Unknown session folders lead to an assumed Edit deny, not a lost one. Both findings can be fixed in place with header text, and neither needs a design change. If only one thing is done, correct the "FAILS CLOSED" paragraph, since that is a false statement in the header. No findings block the merge within the code paths read; endorsement claims are pending execution verification by code-fact-check, and the bare-repository-named-`.git` measurement is still open.

**Probe record:** `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/s3/` holds `probe.sh`, `p2.sh` and `out.txt`. In `out.txt`, ignore the "no git" row (my restricted PATH lacked `timeout`) and the "session via symlink" row (the fixture had no rules); `p2.sh` reruns both properly. One inline shell command was refused by the write guard, so I moved that test to a script file as the brief directs. The worktree is unmodified and no probe is left running.

## Goal-Alignment Note

- **Success criterion:** "A markdown security review structured per the security-reviewer skill, every finding with severity, location, verbatim evidence and confidence."
- **Answered:** yes
- **Out of scope:** `Bash(X)` as an exact rule and `Edit(...)` ask rules (routed in the research doc); hostile-loop mechanisms, out of scope (constraints S1).
- **Escalate:** nothing to halt on; the bare-repository-named-`.git` measurement is still pending with the orchestrator.
- **Decisions I made:** rated Finding 1 Low despite H2, because Claude Code presumably cannot read the same file, so no lost protection is shown.
