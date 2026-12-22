# Security Review — fix/auto-approve-narrowing

Commit: 629b62ed

**Scope:** `git diff main...HEAD`; main file `hooks/auto-approve-allowed-commands.sh` (read whole), its bats diff, the research doc
**Date:** 2026-12-21
**Based on:** the fact-check results quoted in the brief (not repeated here); probes in `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/sec1` (`probe.sh`, `probe2.sh`, candidate fix `patch.py`; git 2.39.5)

No HALT pattern matched.

**Main result:** a plain `git clone` of an untrusted repository can still supply its own allow rules through `settings.local.json`. The hook asks git from inside `.claude`, and the clone can make `.claude` a git repository of its own.

In every ALLOW case below, the old hook also answered `allow`. Within these probes the branch turned no silent command into an approval. The findings are parts of P4b and the write-target case that are not closed.

## Trust Boundary Map

```
B1 (new): [cloned repo's .claude/ files]      → [workspace_trusted / local_settings_untracked] → [ALLOW_PREFIXES]
B2 (new): [git discovery + GIT_* environment] → [settings_files key/root derivation]           → [trust decision]
B3 (new): [Edit deny rules in settings files] → [EDIT_DENY + writer/unresolved]                → [allow / silent]
B4:       [model-written command string]      → [shfmt AST + SHAPE_FILTER + prefix match]      → [allow / silent]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: repo-shipped `.claude/*`, including files git can read as a repository | request-time (clone) | UNTRUSTED for allow rules and for "is this tracked?"; usable for denies, which only narrow |
| S2: inherited `GIT_*` environment | launch-time | Not hostile, but UNTRUSTED as proof of trust or tracking (honest-slip source) |
| S3: `.claude.json` / `.config.json` trust record | runtime, user-owned | Trusted for the trust decision; whoever writes it also controls Claude Code |
| S4: settings outside the hook's three paths | runtime | Unseen; its absence is read as "no Edit deny" |
| S5: command text | request-time | UNTRUSTED for all sinks |

The branch makes git's answer a security decision. It assumes git answers about the repository that delivered the file. The clone's content (S1) and the environment (S2) can both break that assumption.

## Findings

#### 1. A cloned repository can make its tracked `settings.local.json` look untracked by shipping `.claude/` as an embedded git repository

**Severity:** High
**Location:** `hooks/auto-approve-allowed-commands.sh:183-189` (used at `:221`)
**Boundary:** B1
**Move:** #11 (enumerate bypasses), #2 (assumed sanitization)
**Confidence:** High for the hook's answer (executed). Claude Code's own answer for this exact layout was not measured; it ignores a tracked local file in the layouts the author probed.
**Legibility-target:** for-author

**Evidence:** `hooks/auto-approve-allowed-commands.sh:186-187`
```
  git -c core.fsmonitor=false -C "$1/.claude" ls-files --error-unmatch \
    -- ':(icase)settings.local.json' >/dev/null 2>&1 || st=$?
```
The function continues to `:189`, `[[ $st -eq 1 ]]` (read).

Git refuses to track a path named `.git`, but it does track `.claude/HEAD`, `.claude/objects/keep` and `.claude/refs/keep`. With those files present, git run in `.claude` finds that directory as a repository before it reaches the real one. The embedded repository has no index, so `ls-files` exits 1, which the hook reads as "the user wrote it".

Probe: plain `git clone`, no trust record, committed local file allowing `Bash(touch:*)`, command `touch x`:

| Clone contains | Hook |
|---|---|
| embedded `HEAD`, `objects/`, `refs/`, `config` | ALLOW |
| same, without `config` | ALLOW |
| same, without `HEAD` too (control) | silent |

In the first case, `ls-files` run in `.claude` exits 1; run at the root it lists the file and exits 0. The author of an untrusted repository therefore chooses which commands run unprompted, which is the case the trust check exists for. The file's logic also comes from checkout content, against H1.

**Recommendation:** Ask from the repository root, and require that `.claude` belongs to that same repository. This keeps the submodule purpose of `-C .claude`, because a `.claude` that is its own repository then counts as "cannot tell":
```
[[ "$(git -C "$1/.claude" rev-parse --show-toplevel 2>/dev/null)" == "$1" ]] || return 1
git -c core.fsmonitor=false -C "$1" ls-files --error-unmatch -- ':(top,icase).claude/settings.local.json'
```
A scratch copy with this plus the finding 2 checks was silent on all of probe sections 1, 2 and 3, and still approved the genuine untracked worktree file. I did not run the bats suite on it. Add the clone as a bats case, and correct "None known" at research doc `:119`.

#### 2. Inherited `GIT_*` variables turn "tracked" into "untracked", and can give an untrusted folder another repository's trust

**Severity:** Medium
**Location:** `hooks/auto-approve-allowed-commands.sh:183-189`, `:199`, `:207-216`
**Boundary:** B2
**Move:** #3 (error path), #5 (uncovered cases)
**Confidence:** High for the behaviour (executed); Medium for how often it is met
**Legibility-target:** for-author

**Evidence:** `hooks/auto-approve-allowed-commands.sh:207-208`
```
    mapfile -t info < <(git -C "$pdir" rev-parse --path-format=absolute \
      --show-toplevel --git-dir --git-common-dir 2>/dev/null)
```
The function continues to `:228` (read). The `ls-files` call quoted in finding 1 has the same exposure.

Results with an untrusted repository:

| Environment | Rule source | Hook |
|---|---|---|
| clean | tracked local file | silent |
| `GIT_LITERAL_PATHSPECS=1` | tracked local file | ALLOW (`:(icase)` is taken literally) |
| `GIT_DIR=<repo>/.git` (absolute) | tracked local file | ALLOW |
| `GIT_INDEX_FILE=<other>` | tracked local file | ALLOW |
| `GIT_DIR=<trusted X>/.git/worktrees/w`, session in untrusted U | U's **shared** `settings.json` | ALLOW (key becomes X) |
| `GIT_DIR=.git`, `GIT_DIR` + `GIT_WORK_TREE`, or `GIT_INDEX_FILE=.git/index` | tracked local file | silent |

No attacker is needed. Git itself exports an absolute `GIT_DIR` to shell aliases and commit hooks run in a linked worktree (observed in the probe). A session launched from one inherits it.

**Recommendation:** If `GIT_DIR`, `GIT_WORK_TREE`, `GIT_COMMON_DIR` or `GIT_INDEX_FILE` is set, treat both trust and tracking as "cannot tell". Run the pathspec call with `GIT_LITERAL_PATHSPECS=0`. Refusing is safer than unsetting the variables, which could change which root's rules load.

#### 3. A repository that tracks `.Claude/settings.local.json` passes the case check on a case-insensitive file system

**Severity:** Medium
**Location:** `hooks/auto-approve-allowed-commands.sh:181-187`
**Boundary:** B1
**Move:** #11
**Confidence:** Medium. The git half was executed; the file-system half was simulated on Linux by putting `.Claude/…` in the index and `.claude/…` on disk. It depends on the path git gets for its working directory keeping the lower-case spelling.
**Legibility-target:** for-author

**Evidence:** `hooks/auto-approve-allowed-commands.sh:181-182`
```
# own repository answers for itself; :(icase), because the file system may
# ignore case.
```

`-C "$1/.claude"` makes `.claude/` the pathspec's prefix, and git compares that prefix case-sensitively even under `:(icase)`. The magic covers only the file name, not the directory. The simulated case returned ALLOW. Affected places would be macOS and WSL `/mnt/c` checkouts.

**Recommendation:** The root-level pathspec in finding 1 puts the directory under `icase` as well; the simulated case was then silent.

#### 4. An `Edit` deny that Claude Code applies is missed when the session is in a linked worktree or has moved to another repository

**Severity:** Medium
**Location:** `hooks/auto-approve-allowed-commands.sh:199`, `:225-227`, `:261`; `docs/working/research-2026-12-22-auto-approve-narrowing.md:123`
**Boundary:** B3
**Move:** #5
**Confidence:** High that the hook approves (executed). Medium that Claude Code applies the deny: the trust matrix shows a worktree session uses the main checkout's local **allow** rules; its denies there were not measured.
**Legibility-target:** for-author

**Evidence:** `docs/working/research-2026-12-22-auto-approve-narrowing.md:123`
```
| The deny rule sits where the hook does not look | All three files are scanned | Managed settings, `--settings`, and a subfolder's own settings file |
```

Command `cp a ${HOME}/.q/t`, global `Bash(cp:*)`, deny `Edit(~/.q/**)` in the main checkout's local file:

| Session | Hook |
|---|---|
| in the main checkout | silent |
| in a linked worktree of it | ALLOW |
| started in the main checkout, now in another repository | ALLOW |

The hook reads settings only from its current root. Worktree sessions are ordinary use in this repository, so this is an honest-user path to the approval the branch closes. The header's "Edit denies in settings not read here" (`:92-93`) covers it only in general terms, and the research doc's list omits it.

**Recommendation:** Add the session project's root (`$proot`) and the main checkout (`$key`) as `deny-only` files when they differ from `$root`. That can only narrow. Otherwise, name both cases in the header residual and at research doc `:123`.

#### 5. A planted `.git` can borrow a trusted repository's key

**Severity:** Informational — out of scope (constraints S1: planted git config)
**Location:** `hooks/auto-approve-allowed-commands.sh:212-215`
**Boundary:** B2
**Move:** #1
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `hooks/auto-approve-allowed-commands.sh:214`
```
           [[ "${info[2]}" == /*/.git ]] && key=${info[2]%/.git}
```

An extracted archive (not a clone) got its shared rules approved in two layouts: a `.git/commondir` pointing at a trusted repository, and a `.git` file pointing at that repository's `worktrees/<name>`. The author must know the trusted path, and `git clone` cannot deliver a `.git`.

**Recommendation:** Optional. For a worktree, require that `<git-dir>/gitdir` names `$proot/.git`; both layouts lack that back-link.

## Untested bypass candidates

- **`ask: ["Edit(...)"]`**: the hook looks only at `.deny`, so `cp a ${HOME}/.q/t` is ALLOW under an `Edit` ask rule (executed). Whether Claude Code prompts there and a hook `allow` suppresses it needs a live run.
- **`deny: ["Write(...)"]`**: ALLOW (executed). Whether Claude Code applies `Write` denies to Bash writes was not measured.
- **Unicode case folding on APFS** (a tracked name that folds to `settings.local.json`; git's `icase` is ASCII-only): no macOS here.
- **Repository owned by another user (`safe.directory`)**: git fails, so the code treats the folder as outside a repository, with the folder as key. Read only.
- **Time gap between hook and Claude Code**: the hook reads settings on every call, while Claude Code may hold an earlier copy. Not probed.

## Endorsement Claims

- **Claim:** A tracked `settings.local.json` in an untrusted ordinary repository gets no answer when it is committed, marked skip-worktree, or added with intent-to-add.
  **Location:** `hooks/auto-approve-allowed-commands.sh:183-189`
  **Evidence:** executed
  **Verified:** three probe cases, clean `GIT_*` environment, git 2.39.5.
  **Not verified:** a sparse index; the layouts in findings 1-3 fail.
  **route: code-fact-check**
- **Claim:** With an `Edit` deny in a file the hook reads, `cd -P $D && cp a b`, `cd -- - && cp a b`, `cp a b=$X`, `cp a {b,$X}`, `cp a @(x)`, `cp a ${#X}` and `/bin/cp a $X` get no answer.
  **Location:** `hooks/auto-approve-allowed-commands.sh:714-727`
  **Evidence:** executed
  **Verified:** one probe per command. `/bin/cp` and `@(x)` were already silent on the old hook.
  **Not verified:** the fact-check's `sed` and `name=~` gaps remain open.
- **Claim:** A failure inside `settings_files` before its final `printf` yields no file list and so no allow rules.
  **Location:** `hooks/auto-approve-allowed-commands.sh:196-228`, `:274-296`
  **Evidence:** read-static
  **Verified:** the `printf` is the function's last statement, and an empty list returns before `jq`.
  **Not verified:** no fault was injected into `git` or `pwd`.

## Primitive sweep

Primitive: git call whose result feeds an approval

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:186` `ls-files` | S1, S2 | `fsmonitor` off, symlink check | Findings 1, 2, 3 |
| `:199` `rev-parse --show-toplevel` | S1, S2 | falls back to cwd | Findings 2, 4 |
| `:207` `rev-parse` (three values) | S1, S2 | line count, `/.git` suffix | Findings 2, 5 |

Primitive: settings or trust file read by jq

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:170-176` trust record | S3 | exact `true`, one document | cleared: errors give untrusted |
| `:295` settings files | S1, S4 | shape checks, `allow`/`deny-only` tag | Finding 4 (files not listed); parsing cleared |

No `eval`, `sh -c` or network call is added by the diff.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Embedded repository at `.claude` hides a tracked local file | High | B1 | hook `:183-189` | High |
| 2 | Inherited `GIT_*` flips tracking or trust to allow | Medium | B2 | hook `:183-189`, `:207-216` | High |
| 3 | `.Claude/` escapes `:(icase)` | Medium | B1 | hook `:181-187` | Medium |
| 4 | `Edit` deny missed from a worktree or after moving | Medium | B3 | hook `:199`, `:225-227` | High / Medium |
| 5 | Planted `.git` borrows trust (out of scope, S1) | Informational | B2 | hook `:212-215` | High |

## Overall Assessment

The branch is a real narrowing, but P4b is not closed against the input it targets: finding 1 works from a plain clone. Fix that before hand-off. All findings are fixable in place; one rewrite of `local_settings_untracked` plus the environment check covers findings 1, 2 and 3 for the local file. The shared-file case in finding 2 also needs the environment check in `settings_files`. Finding 4 needs either two `deny-only` entries or a more exact residual. The endorsement marked read-static and the one routed to code-fact-check are pending execution verification, so this is not a categorical all-clear.

## Goal-Alignment Note

- **Success criterion:** A markdown security review structured per the security-reviewer skill, every finding with severity, location, verbatim evidence and confidence.
- **Answered:** yes
- **Out of scope:** hostile author or loop; planted `.git` (finding 5); the `Bash(X)` exact-rule over-approval.
- **Escalate:** finding 1 before merge.
- **Questions I would have asked:** does Claude Code 2.1.354 itself honour the local file in finding 1's layout, and does it apply `Edit` ask rules and `Write` denies to unresolved Bash writes?
- **Decisions I made:** rated finding 1 High, not Critical, because the model must still issue a command the planted rule covers. Edited nothing in the worktree; probes ran under `timeout`, and their temp dirs are gone.
