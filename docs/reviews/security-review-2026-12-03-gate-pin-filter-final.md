Commit: d59141d3

# Security Review — fix/gate-pin-filter-drivers (final confirming pass)

**Scope:** branch diff d76eb925..d59141d3 (`scripts/build-loop.sh`: fgit and its four call sites, comment and usage text; `test/scripts/build-loop-{check,merge,free,dispatch}.bats`; research doc `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`; commit messages of 80cadb08 and 270999db)
**Date:** 2026-12-03
**Based on:** Stage 1 code-fact-check, merged k=3 (`docs/reviews/code-fact-check-report-r{1,2,3}.md`, summary in the shared review block); pass-1 security review (`docs/reviews/security-review-2026-12-03-gate-pin-filter-pass1.md`); threat model H1, H2 and S1 as the shared block pasted them from `main:docs/constraints.md`

## Trust Boundary Map

```
B1: [repo/worktree/submodule git config: filter.<x>.*, includes, config.worktree] → [fgit name enumeration → GIT_CONFIG_KEY_n pins] → [gate's read-only git calls: checkout_gate status, land W status, wt_base status, free_one worktree remove]
B2: [attributes: .gitattributes, info/attributes]                                → [git's filter selection inside the pinned call]  → [gate verdict (status output)]
B3: [caller environment: GIT_CONFIG, GIT_DIR, GIT_WORK_TREE, GIT_INDEX_FILE, GIT_COMMON_DIR, GIT_CONFIG_PARAMETERS/COUNT] → [git_harden; fgit's `git config` / `ls-files` reads] → [what the enumeration sees vs what the call and its submodule children read]
B4: [repo git config: filter.<x>.smudge/clean/process]                          → [unpinned writes: checkout-index, merge --ff-only in W, worktree add] → [owner's main checkout / loop worktree contents]
B5: [concurrent session writes to shared .git/config or submodule population]  → [window between enumeration and call] → [pinned call's config read]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | repo-local git config (`.git/config`, includes, `config.worktree`, submodule configs) | runtime-mutable (any same-uid loop or session) | UNTRUSTED as a source of gate logic or exec (H1). Its key names only build pins and are never executed |
| S2 | attributes (`.gitattributes`, `info/attributes`) | runtime-mutable | UNTRUSTED for exec selection. Input only |
| S3 | caller environment (`GIT_CONFIG`, the GIT_DIR family, config pairs) | per-invocation (the orchestrator's shell; a hook would export GIT_DIR) | the config pairs are trusted as the owner's own (callervar). The GIT_DIR family and `GIT_CONFIG` are honest-slip inputs that must not desynchronise fgit's view from the call's view |
| S4 | the index (`ls-files --stage` gitlink paths) | runtime-mutable | trusted for path shape. Untrusted for "is populated", which the filesystem test decides |
| S5 | `HARDEN` and fgit's pin values | code-constant | trusted |

The branch puts a pinning layer between agent-writable config (S1) and the gate's read-only git calls. It is sound only while fgit's enumeration reads the same config that the call and its submodule children read. Pass 1's F1 (`GIT_CONFIG`) broke that invariant, and the fix closes that variable. Finding 1 below is the remaining environment variable family that breaks it, for submodules only, in the modes that do not refuse that family.

## Findings

#### 1. With an absolute GIT_DIR (or GIT_WORK_TREE / GIT_INDEX_FILE) in the caller's environment, fgit reads submodule filter names from the wrong repository, so the submodule's filter runs inside the pinned status (`--merge`, `--land-cycle`, `--start`, `--prompt`)

**Severity:** Medium
**Location:** `scripts/build-loop.sh:1053`, `:1059`, `:1064` (fgit's per-directory reads); reached from `:2102` (land's W status) and `:2286` (wt_base)
**Boundary:** B3, B1
**Move:** 11 (bypass enumeration: environment variants of F1), 12 (sweep of fgit's call sites)
**Confidence:** Low. The mechanism was executed end to end. Reachability needs the GIT_DIR family set in a `--merge`/`--start` caller's environment, which the orchestrator's earlier `--state` would have refused, plus a populated submodule with its own filter config.
**Legibility-target:** for-author

**Evidence:**
```
1053	    rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
...
1059	    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
...
1064	      [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
...
1073	  env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"
```
(the whole of fgit, `:1046-1074`, was read; the excerpt omits the parse loops and pin construction, which do not touch the environment)

The F1 fix unsets `GIT_CONFIG` only. A caller's GIT_DIR overrides discovery for every git call, so for a queued submodule directory `git -C "$d/$p" config` reads the superproject's config, not the submodule's. A caller's GIT_INDEX_FILE likewise makes the submodule-level `ls-files` read the superproject's index. When the pinned `git status` recurses into a submodule, git strips these repo-local variables from the child, which then reads the submodule's own config. The submodule's drivers are therefore never enumerated, and its filter runs unpinned. A GIT_WORK_TREE that differs from `$d` similarly makes the line-1064 `-e "$d/$p/.git"` test look in a different work tree from the one status recurses into. I executed this with the extracted fgit and git_harden (scratch `sec/probe.sh`, `probe2.sh`). With an absolute `GIT_DIR=<r>/.git` the submodule's `filter.sub.clean` marker appeared and fgit returned 0 with `FGIT_WHY` empty. With no variable, with a relative `GIT_DIR=.git`, and with `GIT_INDEX_FILE` set (one level of submodules only), no marker appeared. I also ran it end to end (`sec/probe-merge5.bats`, a review-policy `--merge --approved` into W from an orchestrator worktree). With `GIT_DIR=$R/.git` the merge printed `merged …` and the submodule's clean filter ran. The same run with no variable ran no filter. `--merge` and `--start` do not run caller_gate (`:1119` runs it for state, free-worktrees, worktree-base and health-prep only), and checkout_gate's stray_vars refusal (`:1701-1702`) covers only the self-merge path. My probe confirms that the self-merge `--merge` refuses before fgit, so the exposure is land's W status in an approved merge or `--land-cycle`, and wt_base in `--start`/`--prompt`. This is the H2 "present-but-inert" shape that F1 had, narrowed to submodules. An honest filter gives the owner's own answer, so in practice the verdict usually matches. But H1 is breached whatever the attacker: the gate's status verdict is again produced by repository-config filter code. The floor rule keeps the severity at Medium, and the reachability doubt goes in Confidence.

**Recommendation:** Make fgit refuse (FGIT_WHY, return 125) when `stray_vars` prints anything, matching checkout_gate. That costs nothing in the modes that already refuse these variables. Alternatively, run the reads for queued submodules (`d` ≠ the first argument) under `env -u` of every name `git rev-parse --local-env-vars` lists, as git does for its own submodule children. Add a case like the branch's GIT_CONFIG one, with an absolute GIT_DIR and a submodule filter, on `--merge --approved` into W.

#### 2. wt_base drops FGIT_WHY and FGIT_NOTE inside `$(...)`; a pin-caused false positive there names the wrong cause

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2286-2289`
**Boundary:** B1
**Move:** 3 (error path)
**Confidence:** High (read-static; fact-check r2 claim 14)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
2286	    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
2287	    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
2288	    if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
2289	    elif [[ "$rc" -eq 1 || -n "$out" ]]; then WT_BASE_WHY="git does not ignore everything in $b in the main worktree (its .gitignore, or a negation in another one); make it ignore the directory's contents, as a .gitignore of * does"
```
(the enclosing function wt_base was read through its WT_BASE_WHY assignments; the remainder is the unchanged directory and .gitignore checks)

Every failure path fails closed: a 125 becomes the "git status or check-ignore failed" refusal. But a stat-stale filtered tracked file under `.worktrees`, which reads as modified under the pin, produces a refusal that blames `.gitignore` and does not name the way forward that the other three sites append. The research doc (`:51`) says the refusal "now ends with the way forward", which is not true for this site. This is legibility only, not a security gap, and it is pass-1 API 7 (Won't-Fix, rubric C12).

**Recommendation:** None required. Scope the research sentence to the three sites that carry FGIT_NOTE.

#### 3. Residuals from pass 1 confirmed as stated (window, unpinned writes, global/attributesFile lfs)

**Severity:** Informational
**Location:** `scripts/build-loop.sh:975-988` (comment), `:2127`, `:2137`, `:2251`; research doc Residuals
**Boundary:** B4, B5
**Move:** 4 (TOCTOU), 1
**Confidence:** High (read-static; fact-check r3 5a/19/46 probed the attributesFile case)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
2137	    GIT_REFLOG_ACTION="$msg" git -C "$w" -c gc.auto=0 -c maintenance.auto=false -c "branch.$MAIN.mergeOptions=" merge --ff-only -q "$NEW" > "$GATE_TMP/ff" 2>&1 \
```
(one line of land's fast-forward. The rest of the statement is its failure branch, which was read and is unchanged by the diff)

Pass-1 F2's enumeration window is now named both in fgit's comment and in the research residuals. F3's overstatement is scoped to repository-local config in the code comment and in 270999db. F4 (a lying clean filter in the ff's up-to-date check) remains out of scope (constraints S1). Fact-check r3 adds a case: an attribute that exists only in the user's `core.attributesFile` selects no filter in the gate's writes (git_harden pins it to /dev/null), so content arrives as pointers. That is the same class as the global-lfs residual. It affects content, not safety, and the research doc (`:30`, `:50`) still lacks the "attribute from the repository" qualifier. No new security exposure.

**Recommendation:** Optional doc touch-up, as the fact-check asks.

## Untested bypass candidates

- **GIT_WORK_TREE ≠ `$d`, or GIT_COMMON_DIR, with a populated submodule** (Finding 1's other members): only traced. The end-to-end `--merge` probes with these variables refused earlier for unrelated reasons ("no commit the default branch lacks"), so they never reached fgit. The recommendation (refuse on stray_vars) covers them whatever the outcome.
- **GIT_INDEX_FILE with nested submodules (depth ≥ 2)**: traced only. At one level no marker appeared (probe2.sh). At depth 2, the submodule-level `ls-files` would read the superproject's index and could miss the nested gitlink.
- **includeIf `onbranch:` / `hasconfig:`**: not executed. Both sides evaluate with the same environment and repository, so they differ only inside B5's window (unchanged from pass 1).

Tested and cleared (executed, scratch `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review2/sec/`):
- `GIT_CONFIG=/dev/null`, against the F1 fix: no marker (probe.sh). The branch's bats case 3 covers an empty file and a missing file.
- `GIT_CONFIG_SYSTEM`/`GIT_CONFIG_GLOBAL` and `HOME`/`XDG_CONFIG_HOME`: no marker. git_harden pins global to /dev/null and NOSYSTEM for both reads alike.
- Caller `GIT_CONFIG_PARAMETERS` naming `filter.top.clean`: no marker. The pin wins on git 2.39.5.
- Relative `GIT_DIR=.git`: no marker. It resolves per `-C`, so the submodule read finds the submodule's gitfile.
- `GIT_INDEX_FILE` (the real one, or an empty file) with one submodule level: no marker.
- Self-merge `--merge` with GIT_DIR set: checkout_gate refuses before fgit (probe-merge2.bats).
- All 8 branch cases (`bats -f gate-pin-filter-drivers`): pass (`sec/bats.out`).

## Endorsement Claims

- **Claim:** With `GIT_CONFIG` set to an empty file, a missing file or /dev/null in the caller's environment, fgit still enumerates and pins the repository's filter drivers (pass-1 F1 fixed for that variable).
  **Location:** `scripts/build-loop.sh:1053`
  **Evidence:** executed
  **Verified:** branch bats case 3 (`--check`, empty and missing file) passes; probe.sh `GIT_CONFIG=/dev/null` through the extracted fgit left no marker.
  **Not verified:** the other caller variables in Finding 1, which the fix does not cover.
  **route: code-fact-check**
- **Claim:** Each of the four pinned call sites turns a fgit 125 into a refusal and does not run the git call unpinned after a failed read.
  **Location:** `scripts/build-loop.sh:1706-1707`, `:2102-2103`, `:2286-2288`, `:2326-2327`
  **Evidence:** read-static (checkout_gate executed by the branch's shim case 4)
  **Verified:** fgit returns before line 1073 on every read failure (`:1054`, `:1059`, `:1061`). checkout_gate and land use `fgit … && … || { WHY=${FGIT_WHY:-…}; return 1; }`. wt_base maps a non-zero exit to rc=128 and the "failed" refusal. free_one's `if` falls through to `why`, the lock re-take and "kept".
  **Not verified:** the free_one and wt_base 125 paths under execution.
  **route: code-fact-check**
- **Claim:** Pin pairs reach `env` as separate argv elements, so no driver name is re-parsed by a shell.
  **Location:** `scripts/build-loop.sh:1067-1073`
  **Evidence:** read-static (pass 1 executed the odd-name cases; the branch's `a=b.c` bats case passes)
  **Verified:** `pin+=("GIT_CONFIG_KEY_$c=…" "GIT_CONFIG_VALUE_$c=…")` and `env "${pin[@]}" … git "$@"`, with no `eval` or `sh -c`.
  **Not verified:** E2BIG with very many drivers (it would make the call fail, which refuses at every site).

## Primitive sweep

Primitive: process exec through config-sourced filter commands (clean/smudge/process) in gate git calls that touch a work tree

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `build-loop.sh:1706` checkout_gate status | S1, S2, S3 | stray_vars refusal (`:1701`) then fgit | cleared (GIT_CONFIG fixed; GIT_DIR family refused first) |
| `build-loop.sh:2102` land W status | S1, S2, S3 | fgit | Finding 1 (GIT_DIR family, submodules) |
| `build-loop.sh:2286` wt_base status | S1, S2, S3 | fgit | Finding 1 (traced, not executed); Finding 2 (legibility) |
| `build-loop.sh:2326` free_one worktree remove | S1, S2, S3 | caller_gate (`:1119`) then fgit | cleared (GIT_DIR family refused for --free-worktrees) |
| `build-loop.sh:2127` land checkout-index | S1, S2 | none, by design | Finding 3 (stated residual) |
| `build-loop.sh:2137` land merge --ff-only | S1, S2 | none, by design | Finding 3; pass-1 F4 out of scope (constraints S1) |
| `build-loop.sh:2251` dispatch worktree add | S1, S2 | none, by design | Finding 3 (stated residual) |
| `build-loop.sh:1053`, `:1059` fgit's own `git config` / `ls-files` | S1, S3, S4 | read no content, run no filter | cleared |
| `build-loop.sh:1574`, `:2017`, `:2032`, `:2043` `gate_git hash-object --no-filters` | S1 | `--no-filters`, gate_repo | cleared |
| `build-loop.sh:2757`, `:3030` `diff-index --cached` | S1 | index vs tree, no work-tree content | cleared (outside diff) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | GIT_DIR family in a `--merge`/`--start` caller's env makes fgit miss submodule drivers; the submodule filter runs in the pinned status | Medium | B3, B1 | `scripts/build-loop.sh:1053,1059,1064` via `:2102`, `:2286` | Low |
| 2 | wt_base drops FGIT_WHY/FGIT_NOTE; false positive names the wrong cause | Informational | B1 | `scripts/build-loop.sh:2286-2289` | High |
| 3 | Pass-1 residuals (window, unpinned writes, global/attributesFile lfs) confirmed as stated | Informational | B4, B5 | `scripts/build-loop.sh:975-988,2127,2137,2251` | High |

## Overall Assessment

The F1 fix is correct for `GIT_CONFIG`, and the executed probes and bats confirm it. Pass 1's other security items are now stated residuals, or out of scope under S1. The fix is incomplete for the invariant behind it, though: fgit's view must equal the call's view. An absolute GIT_DIR (and, traced only, GIT_WORK_TREE or a nested GIT_INDEX_FILE) in the caller's environment makes fgit read submodule config from the superproject while status's submodule child reads its own. I confirmed end to end that `--merge --approved` into W then runs the submodule's filter inside the pinned status. It is narrow: it needs that variable at `--merge`/`--start`, after the orchestrator's `--state` has passed, plus a populated submodule with its own filter. It is fixable in place in one line: make fgit refuse when `stray_vars` is non-empty, as checkout_gate does. Nothing meets the HALT bar. The endorsement claims are pending execution verification for the free_one and wt_base refusal paths. The design itself is sound.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/security-review-2026-12-03-gate-pin-filter-final.md, structured per the security-reviewer skill, first line `Commit: d59141d3`.
- Answered: is the F1 fix complete? For `GIT_CONFIG`, yes (executed). For the wider class of environment variables that change what fgit's `git config`/`ls-files` read versus the call, no. The GIT_DIR family desynchronises submodule enumeration in the modes without a stray-variable refusal (Finding 1, executed end to end). GIT_CONFIG_SYSTEM/GLOBAL, HOME/XDG, GIT_CONFIG_PARAMETERS, relative GIT_DIR and a one-level GIT_INDEX_FILE are cleared by execution. Pass-1 F2, F3 and F4 are confirmed as residuals or out of scope. All 8 branch bats cases pass.
- Out of scope: lying filters (pass-1 F4, constraints S1); lfs content semantics (fact-check r3); prose accuracy items the fact-check owns.
- Escalate: Finding 1 (Medium) is a candidate fix round before landing: a one-line stray_vars refusal in fgit plus a test. Whether to land with it as a stated residual, given its Low reachability, is the orchestrator's call under S1.
