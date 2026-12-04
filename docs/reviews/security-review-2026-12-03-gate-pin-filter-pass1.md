Commit: 80cadb08

# Security Review — fix/gate-pin-filter-drivers (pass 1)

**Scope:** branch diff d76eb925..80cadb08 (`scripts/build-loop.sh` fgit and its four call sites, its comment block; four bats files; research doc)
**Date:** 2026-12-03
**Based on:** code-fact-check pass 1 (`docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md`, summary in the brief); threat model H1, H2, S1 from `docs/constraints.md` on main, as the brief pasted them
**User goal:** review branch fix/gate-pin-filter-drivers before it lands.

## Trust Boundary Map

```
B1: [repo/worktree/submodule git config: filter.<x>.*, includes, config.worktree] → [fgit name enumeration → GIT_CONFIG_KEY_n pins] → [gate's read-only git calls: checkout_gate status, land W status, wt_base status, free_one worktree remove]
B2: [attributes: .gitattributes, .git/info/attributes]                          → [git's filter selection inside the pinned call]  → [gate verdict (status output)]
B3: [caller environment: GIT_CONFIG, GIT_CONFIG_PARAMETERS, GIT_CONFIG_COUNT]     → [git_harden; fgit's `git config` read]            → [what the enumeration sees vs what the call reads]
B4: [repo git config: filter.<x>.smudge/clean/process]                           → [unpinned writes: checkout-index, merge --ff-only in W, worktree add] → [owner's main checkout / loop worktree contents]
B5 (new): [concurrent session writes to shared .git/config or submodule population] → [window between enumeration and call] → [pinned call's config read]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | repo-local git config (`.git/config`, includes, `config.worktree`, submodule configs) | runtime-mutable (any same-uid loop or session writes it) | UNTRUSTED as a source of gate logic or exec (H1); its key *names* are used only to build pins, never executed |
| S2 | attributes (`.gitattributes`, `info/attributes`) | runtime-mutable | UNTRUSTED for exec selection; input only |
| S3 | caller environment (`GIT_CONFIG`, `GIT_CONFIG_PARAMETERS`, `GIT_CONFIG_COUNT`) | per-invocation (the orchestrator's shell) | trusted as the owner's own pairs (callervar); but toward fgit's enumeration a stray variable is an honest-slip input that must not blind it |
| S4 | the index (`ls-files --stage`: gitlink paths) | runtime-mutable | trusted for path shape (git's verify_path); untrusted for "is populated" (decided by the filesystem test) |
| S5 | `HARDEN` constant, fgit's pin values | code-constant | trusted |

The diff introduces a pinning layer between agent-writable config (S1) and the gate's read-only git calls: it enumerates filter driver names from the same config sources the call reads and appends empty-command pins after git_harden's. The security assumption is that the enumeration's config view equals the call's config view; findings 1 and 2 are the two places it does not.

## Findings

#### 1. `GIT_CONFIG` in the caller's environment blinds fgit's enumeration; the call then runs every filter unpinned, with no refusal

**Severity:** Medium
**Location:** `scripts/build-loop.sh:1039-1040`, `:1056`
**Boundary:** B3, B1
**Move:** 11 (bypass enumeration), 3 (error path)
**Confidence:** Medium (mechanism executed; reachability depends on a caller shell having `GIT_CONFIG` set, an uncommon honest slip)
**Legibility-target:** for-author

**Evidence:**
```
1039	    rc=0; git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
1040	    [[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }
...
1056	  env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"
```

`git config` (and only `git config`) honours the legacy `GIT_CONFIG` variable: with it set, `git config --get-regexp` reads that one file and none of the repository's. Every other git command ignores it. So when the caller's environment carries `GIT_CONFIG`, the enumeration finds no driver (exit 1, "no match", which line 1040 accepts), `pin` stays empty, and line 1056 runs `git status` / `worktree remove` with the repository's filters live: exactly main's behaviour, while the code reports nothing. Executed on git 2.39.5 against the extracted `fgit` (scratch `sec/p1/probe.sh`, `probe2.sh`): with `GIT_CONFIG=<empty file>` and with `GIT_CONFIG=<nonexistent path>`, the planted `filter.*.clean` marker appeared, `fgit` returned 0 and `FGIT_WHY` was empty; without the variable no marker appeared. Nothing in the gate unsets or refuses it: `stray_vars` (`:1005`) lists only GIT_DIR, GIT_WORK_TREE, GIT_INDEX_FILE, GIT_OBJECT_DIRECTORY and GIT_COMMON_DIR, and git_harden does not touch it (grep of `build-loop.sh` and `lib/dev-cycle-read.sh` finds no `GIT_CONFIG` without a suffix). This is H2's "present-but-inert" shape: the pin degrades to nothing without refusing, and the H1 verdict source the branch removes comes back. It is in scope under S1 because it needs no hostile author. A stray variable in the orchestrator's shell is the same honest slip that `stray_vars` already guards against for GIT_DIR and the like.

**Recommendation:** Run the enumeration as `env -u GIT_CONFIG git -C "$d" config ...` (line 1039), or refuse when `GIT_CONFIG` is set by adding it to `stray_vars`, the refusal checkout_gate and caller_gate already make. Add a bats case that sets `GIT_CONFIG` and asserts that no filter runs or that the gate refuses.

#### 2. Window between enumeration and the pinned call (concurrent config write or submodule population)

**Severity:** Low
**Location:** `scripts/build-loop.sh:1037-1056`
**Boundary:** B5
**Move:** 4 (TOCTOU)
**Confidence:** High (the window exists, traced read-static); Low that it fires (milliseconds wide, needs a concurrent writer)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
1039	    rc=0; git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
...
1047	      [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
...
1056	  env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"
```

The pins are computed from a snapshot. A driver name written to the shared `.git/config` (loops' worktrees share it), or a submodule populated, between line 1039/1047 and the call's own config read is not pinned, so that filter runs in the gate's read. Concurrency between sessions is in scope under S1. I rate it Low rather than at the Medium floor because the reachable variant, an honest concurrent `git lfs install --local` or `submodule update`, runs an honest filter whose output is the owner's own git's view. No verdict diverges from what the owner would see, and that is the same exposure the branch already accepts for the three writes. A verdict that diverges needs a lying filter, which is a hostile author and out of scope (S1). git has no wildcard key, so the window cannot be closed by pinning.

**Recommendation:** Optional. Re-run the enumeration after the call and refuse if it finds a name not in `seen`. That turns a concurrent addition into a fail-closed refusal (H2). Otherwise, name this window in the research doc's residuals.

#### 3. The write-residual justification is overstated for global git-lfs config; unpinned writes keep their honest-slip failure modes

**Severity:** Informational
**Location:** `scripts/build-loop.sh:975-981` (comment), `:2109`, `:2119`, `:2233`
**Boundary:** B4
**Move:** 1 (trust boundaries), 3 (error path)
**Confidence:** High (fact-check claim 9b; read-static for the failure modes)
**Legibility-target:** for-author

**Evidence:**
```
978	# --start's worktree add. Each writes the content the owner's own git would
979	# (an empty smudge would leave git-lfs pointer files where the owner expects
980	# content), and the ff rewrites every path the restore wrote, so a pin there
```

As fact-check 9b found, git_harden sets `GIT_CONFIG_GLOBAL=/dev/null`, so with `filter.lfs.*` in global config (plain `git lfs install`, the common setup) the gate's ff already writes pointer files where the owner's git writes content. Option A's stated downside already happens for most lfs users, and option B's "as the owner's own git would" holds only for repository-local filter config. There is no security consequence: data is not lost, and the owner's `git lfs checkout` restores content. The unpinned writes also keep main's honest-slip availability modes: a smudge or process filter that fails under `required=true` (git-lfs not on the gate's PATH) or that blocks will kill or hang `merge --ff-only` part way through W's checkout, with dispatch or merge locks held. This is pre-existing and not changed by the diff.

**Recommendation:** Scope the comment and research sentences to repository-local filter config, as the fact-check asks. Consider naming the failing or hanging smudge among the write residuals.

#### 4. A lying clean filter can still decide the unpinned fast-forward's up-to-date check

**Severity:** Informational (out of scope (constraints S1))
**Location:** `scripts/build-loop.sh:2119`
**Boundary:** B4
**Move:** 4 (TOCTOU), 11
**Confidence:** Medium (read-static; git's verify_uptodate hashes stat-dirty entries through the clean filter)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
2119	    GIT_REFLOG_ACTION="$msg" git -C "$w" -c gc.auto=0 -c maintenance.auto=false -c "branch.$MAIN.mergeOptions=" merge --ff-only -q "$NEW" > "$GATE_TMP/ff" 2>&1 \
```

The pinned W status (`:2084`) reads raw bytes, so at that moment a lying filter cannot hide an edit. An owner edit made between that status and the ff, at a path the merge changes, is then judged by the ff's own up-to-date check, which runs the repository's clean filter. A filter that prints the index's bytes would let the ff overwrite the edit. This needs a deliberately lying filter, so it is out of scope under S1. An honest filter gives the owner's own git's answer. The residual section says the W status that guards the ff is pinned, which is consistent with this.

## Untested bypass candidates

- **includeIf `onbranch:` / `hasconfig:remote.*.url:` evaluating differently between enumeration and call**: not executed. Read-static: both evaluate in the same repository with the same environment, so they differ only if HEAD or the remotes change inside finding 2's window.
- **Nested submodule depth > 1 with a gitfile `.git` at each level**: not executed beyond the bats one-level case. The loop at `:1037-1048` queues each populated gitlink and recurses, and `-e` covers gitfiles. Traced only.
- **Very large number of drivers (argv/env size)**: not tested. It would only make `env` fail (E2BIG) and the call refuse. That fails closed and needs a hostile config anyway.

Tested and cleared (executed, scratch `sec/p1/`):
- Uppercase and odd driver names (`Up`, `q"b\s`, empty subsection `[filter ""]` with `filter=`): pinned, no marker (probe.sh, probe2.sh). `a=b.c` is covered by the branch's bats case.
- Caller `GIT_CONFIG_PARAMETERS` carrying `filter.Up.clean`: no marker. The enumeration sees the command-scope key and the pin wins (probe.sh P2).
- `extensions.worktreeConfig` with `config.worktree` and `includeIf "gitdir:"` in a linked worktree, through `fgit "$p" worktree remove`: both counted, no marker (probe3.sh).
- Stale submodule gitfile: the owner's `git status` itself exits 128; fgit refuses with 125 and names `./sub` (probe4.sh). This is not a new refusal surface for the full-tree statuses.
- The branch's seven bats cases: all pass (`sec/bats.out`).

## Endorsement Claims

- **Claim:** Each of the four pinned call sites turns fgit's 125 into a refusal and never runs the git call unpinned after a failed read.
  **Location:** `scripts/build-loop.sh:1688-1689`, `:2084-2085`, `:2268-2270`, `:2308-2311`
  **Evidence:** read-static (plus executed for checkout_gate via the branch's H2 bats case)
  **Verified:** checkout_gate and land use `fgit … && [[ ! -s err ]] || { WHY="${FGIT_WHY:-…}"; return 1; }`. wt_base's `$(fgit …) || rc=128` reaches the "git status or check-ignore failed" refusal; FGIT_WHY is lost in the subshell, as the research doc states. free_one's `if fgit …` falls to `why="${FGIT_WHY:-…}"`, puts the lock back and prints "kept".
  **Not verified:** free_one's and wt_base's 125 path under execution (only checkout_gate's has a shim test).
  **route: code-fact-check**
- **Claim:** The pin pairs are passed as separate argv elements to `env`, so no driver name is shell-reparsed, and a name holding `=`, `"`, `\` or space reaches git intact.
  **Location:** `scripts/build-loop.sh:1050-1056`
  **Evidence:** executed (probe2.sh; branch bats `a=b.c`)
  **Verified:** names `q"b\s`, `""`, `Up`, and `a=b.c` (bats) pinned with no marker.
  **Not verified:** names containing bytes git config would print NUL-escaped (git rejects newline in a subsection, so none is expected).
- **Claim:** The enumeration reads the same config scopes as the pinned call, includes and `config.worktree` included, when `GIT_CONFIG` is unset.
  **Location:** `scripts/build-loop.sh:1039`
  **Evidence:** executed (probe3.sh, bats include case)
  **Verified:** include.path, includeIf gitdir and config.worktree in a linked worktree.
  **Not verified:** includeIf onbranch/hasconfig (listed above); this claim excludes the `GIT_CONFIG` case (Finding 1).

## Primitive sweep

Primitive: process exec through git config-sourced filter commands (clean/smudge/process) in gate git calls touching a work tree

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `build-loop.sh:1688` checkout_gate status | S1, S2, S3 | fgit pins | cleared, except Finding 1 (GIT_CONFIG) and Finding 2 (window) |
| `build-loop.sh:2084` land W status | S1, S2, S3 | fgit pins | same as above |
| `build-loop.sh:2268` wt_base status | S1, S2, S3 | fgit pins | same as above |
| `build-loop.sh:2308` free_one worktree remove (child status) | S1, S2, S3 | fgit pins | same as above (probe3 executed) |
| `build-loop.sh:2109` land checkout-index | S1, S2 | none (by design) | Finding 3 (stated residual) |
| `build-loop.sh:2119` land merge --ff-only | S1, S2 | none (by design) | Findings 3, 4 |
| `build-loop.sh:2233` dispatch worktree add | S1, S2 | none (by design) | Finding 3 (stated residual) |
| `build-loop.sh:1039`, `:1044` fgit's own `git config` / `ls-files --stage` | S1, S4 | read no content, run no filter | cleared |
| `build-loop.sh:2739`, `:3012` `diff-index --cached` | S1 | index vs tree only, no work-tree content read | cleared (outside diff) |
| `build-loop.sh:1999`, `:2014`, `:2025` `gate_git hash-object --no-filters` | S1 | `--no-filters`, gate_repo | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `GIT_CONFIG` blinds the enumeration; filters run unpinned with no refusal | Medium | B3, B1 | `scripts/build-loop.sh:1039-1040,1056` | Medium |
| 2 | Enumeration-to-call window (concurrent config write or submodule population) | Low | B5 | `scripts/build-loop.sh:1037-1056` | High (exists) / Low (fires) |
| 3 | Write-residual justification overstated for global lfs; failing or hanging smudge in writes | Informational | B4 | `scripts/build-loop.sh:975-981,2109,2119,2233` | High |
| 4 | Lying clean filter in the ff's up-to-date check — out of scope (constraints S1) | Informational | B4 | `scripts/build-loop.sh:2119` | Medium |

## Overall Assessment

The design is sound and removes the H1 verdict source it targets. The pins are built safely as argv pairs, they win over the repository's and the caller's config, and every call site fails closed on a failed read. One fixable gap remains. `git config` alone honours a caller's `GIT_CONFIG`, so with that variable set the enumeration sees nothing and fgit silently runs main's unpinned behaviour. That is an H2 "present-but-inert" case reachable by an honest slip. The one-line fix is `env -u GIT_CONFIG` on the read, or adding it to `stray_vars`, plus a test. The TOCTOU window is a Low residual worth naming or closing with a post-call re-enumeration. The rest is comment accuracy (fact-check 9b) or out of scope under S1. No findings remain within the code paths read beyond these. The endorsement claims for the free_one and wt_base refusal paths are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/security-review-2026-12-03-gate-pin-filter-pass1.md, structured per the security-reviewer skill, first line `Commit: 80cadb08`.
- Answered: whether fgit's enumeration can miss a driver the call runs (yes, under `GIT_CONFIG` (F1) and in the concurrent window (F2); includes, config.worktree, gitfile submodules and caller `GIT_CONFIG_PARAMETERS` cleared by execution); safety of the env pairs for odd names (cleared: empty subsection, uppercase, quotes, backslash, space; newline impossible); TOCTOU under S1 (F2, Low); ff left unpinned versus H1 (consistent given the pinned W status; hostile residual F4 out of scope); fail-closed at every site, including `$(...)` in wt_base and in free_one (endorsement 1).
- Out of scope: hostile, lying filters (F4, S1); git-lfs content semantics beyond the fact-check's 9b; files outside the diff except the call sites swept.
- Escalate: Finding 1 needs a fix round (Medium). Nothing meets the HALT bar.
