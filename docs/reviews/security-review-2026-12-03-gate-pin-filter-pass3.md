Commit: bb7bf9da
# Security Review — fix/gate-pin-filter-drivers (pass 3, final confirming)

**Scope:** `git diff d76eb925..bb7bf9da`: scripts/build-loop.sh, test/scripts/build-loop-{check,merge,free,dispatch}.bats, docs/working/research-2026-12-03-gate-pin-filter-drivers.md, commit messages of 80cadb08, 270999db, bb7bf9da
**Date:** 2026-12-03
**Based on:** Stage 1 fact-check summary (pass 3, k=3; docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r{1,2,3}.md); prior reports security-review-2026-12-03-gate-pin-filter-pass1.md and -final.md
**Threat model:** main:docs/constraints.md H1, H2, S1 as pasted in the review brief; a deliberately lying filter or hostile loop is out of scope (S1).

## Trust Boundary Map

```
B1: [repo config + includes + config.worktree (S1)] → [fgit name read: env -u GIT_CONFIG git -C DIR config --get-regexp ^filter\.] → [GIT_CONFIG_KEY_n pins on the read-only call]
B2: [populated submodule configs (S2)]             → [fgit ls-files gitlink walk, git -C DIR/PATH config]  → [same pins, inherited by git's submodule status child]
B3: [caller environment: GIT_DIR family (S3)]      → [stray_vars refusal in fgit (new in bb7bf9da) / checkout_gate / caller_gate] → [name read and git call address the same repository]
B4: [caller environment: GIT_CONFIG, -c pairs (S4)] → [env -u GIT_CONFIG; callervar keeps -c pairs] → [name read and git call read the same config set]
B5: [repo filter config (S1)]                       → [no pin: checkout-index, merge --ff-only in W; worktree add] → [owner's / loop's checkout bytes] (unchanged, by design)
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | `.git/config`, includes, `config.worktree`, `info/attributes`, `.gitattributes` of the checkout / W / MAINWT / linked worktree | runtime-mutable (any same-uid loop) | UNTRUSTED for exec sinks and for gate verdicts (H1); trusted as the owner's own setup for the three write calls (B5) |
| S2 | each populated submodule's config | runtime-mutable | UNTRUSTED for exec / verdict sinks (H1) |
| S3 | `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY`, `GIT_COMMON_DIR` in the caller's env | request-time (per invocation) | UNTRUSTED for repository selection: an honest slip (gate run from a hook) is in scope |
| S4 | `GIT_CONFIG`, `GIT_CONFIG_PARAMETERS`/`GIT_CONFIG_COUNT` | request-time | `GIT_CONFIG`: untrusted for name reads (unset); caller `-c`/COUNT pairs: trusted by design (callervar, git_harden extends them) |
| S5 | fgit's literal pin values, the four call sites' argv | code-constant | trusted |

What crosses: filter names flow from S1/S2 (agent-writable) into env pins that keep the filter commands themselves from executing in the four read-only calls. The property the branch must hold is that the set of names read equals the set git would consult in the pinned call, i.e. the name reads and the call address the same repositories and config set. bb7bf9da closes the one known divergence (S3 making the reads follow a variable that git's submodule child drops) by refusing; the remaining question of this pass is whether any divergence survives.

## Findings

#### 1. The stray-variable refusal is reached only where fgit runs; the paths without fgit run no work-tree read, so no name-read/filter-run split remains there

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1062` (fgit's refusal), `:2104` (land's W branch), `:2259` (dispatch's default-dir wt_base), `:2263` (worktree add)
**Boundary:** B3
**Move:** 5 (invert the access model: which modes the refusal does not cover), 12
**Confidence:** High (read-static over every work-tree-reading git call; see Primitive sweep)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
1062	  k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY="${k%%$'\n'*} is set in the caller's environment, so the filter drivers in $d could not be read"; return 125; }
...
2104	  if [[ -n "$w" ]]; then
...
2259	    elif [[ "$DIR" == "$MAINWT/$WT_BASE_NAME/wt-$stem" ]] && ! wt_base; then x="$WT_BASE_WHY; give --dir"
...
2263	    elif ! git worktree add -q --lock --reason "$reason" "$DIR" "$br" > "$GATE_TMP/add" 2>&1; then
```
(excerpts; land :2063-2152, dispatch :2229-2270 and wt_base :2280-2304 were read whole)

The brief asked whether anything still reads filter names from one repository while git runs filters from another. With a stray variable set: `--start`/`--prompt` with `--dir` or a reused worktree skip wt_base, and `--merge`/`--land-cycle` with no worktree on the default branch skip land's W block (`:2104`) and with it the restore loop (RESTORE is filled only by `edits "$w"`). On those paths the only git call that touches a work tree is the unpinned `worktree add` at `:2263`, which reads no filter names at all: git runs whatever the repository it addresses configures, the same as the owner's `git worktree add` would under that variable (B5's by-design residual). So no split between a name read and a filtered call remains on any path. What those paths still lack is a mode-level refusal of the variable itself (a GIT_DIR from a hook makes `--start --dir` add a worktree of the other repository); that is pre-existing at d76eb925, unrelated to filter drivers, and the orchestrator's `--state` (caller_gate, `:1131`) refuses it each iteration. The fact-check already marks the research doc :49 / bb7bf9da body "did not refuse these before" as too broad on exactly this coverage.

**Recommendation:** No code change for this branch. If the wording is touched again, say the four modes refuse these variables only where they reach fgit; a mode-level `caller_gate` for `--merge`/`--land-cycle`/`--start`/`--prompt` is a separate brief if wanted.

#### 2. wt_base still names the generic cause when fgit refuses on a stray variable

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2298-2300`
**Boundary:** B3
**Move:** 3 (error path)
**Confidence:** High (read-static; fact-check r2/r3 "with the generic text")
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
2298	    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
2299	    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
2300	    if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
```
(excerpt; the elif/else and `return 1` at :2301-2304 were read and do not change the rc>1 branch)

fgit runs inside `$(...)`, so the new `FGIT_WHY` ("GIT_DIR is set in the caller's environment...") is lost and `--start`/`--prompt` refuse with "git status or check-ignore failed; give --dir". The gate still fails closed (H2's first half holds), but the line does not name the variable, and its "give --dir" points at a path where, per Finding 1, the variable is then not refused at all. This is the same `$(...)` loss as the final pass's F2 (FGIT_NOTE), extended to bb7bf9da's new reason; rubric C12 kept the earlier one.

**Recommendation:** Optional: run fgit to a file (as checkout_gate does) and use `${FGIT_WHY:-...}`; otherwise record it under C12's kept item.

## Untested bypass candidates

Bypass candidates enumerated against the guardrail "fgit's name reads address the same config set as the pinned call" (move 11), with disposition:

| Candidate | Disposition |
|---|---|
| GIT_DIR / GIT_WORK_TREE / GIT_INDEX_FILE / GIT_OBJECT_DIRECTORY / GIT_COMMON_DIR set | Tested: refusal at :1062; bats case "--merge into W refuses with GIT_DIR set" passes at HEAD and fails at 270999db (fact-check, executed). No mode's own startup exports one (GIT_DIR/GIT_OBJECT_DIRECTORY only inside GATE_ENV/union_git's `env` array, :1426, :1450; board-answer's GIT_INDEX_FILE is per-command, read). |
| GIT_CONFIG set | Tested: `env -u GIT_CONFIG` at :1065; bats GIT_CONFIG case (fact-check, executed). git's submodule child unsets GIT_CONFIG too, so both sides agree. |
| Caller `-c filter.X.*` / GIT_CONFIG_PARAMETERS | Tested (probe): `GIT_CONFIG_COUNT` pair `count` vs `-c` `param` → `param` wins, so a caller pair overrides fgit's pin. Out of scope by design: caller pairs are trusted (callervar), not agent-written repo state. |
| Gate run from a subdirectory (ls-files lists only cwd's subtree while status covers the whole tree) | Traced: the script `cd "$ROOT"` (show-toplevel) at :1117-1118; the other three sites pass a top level (`$w` checked by show-toplevel at :2106, MAINWT and `$p` from `worktree list`). |
| Sparse index hiding a gitlink from `ls-files --stage` | Tested (probe): with `--sparse-index` and the submodule outside the cone, `ls-files -z --stage` still lists the 160000 entry. |
| includeIf `onbranch:` / `gitdir:` evaluated differently in free_one (name read via `git -C $p`, status child via `GIT_DIR=$p/.git`) | Tested (probe): both forms list the same `filter.*` names in a linked worktree. |
| Submodules in free_one's worktree | Tested (probe): `git worktree remove` refuses any worktree containing submodules ("working trees containing submodules cannot be moved or removed"), so the walk there only over-collects. |
| GIT_CEILING_DIRECTORIES / discovery variables | Traced: both the name read and the call use the same `-C DIR`, so discovery is shared; a failed discovery fails the status call (refuse). Not separately probed beyond one ceiling run. |
| Name written / submodule populated between read and call | Not testable as a guard; accepted residual (research "Enumeration window"); a lying concurrent filter is out of scope (constraints S1). |

## Endorsement Claims

- **Claim:** At bb7bf9da, every git call in build-loop.sh and lib/dev-cycle-read.sh that reads a work tree's tracked content with filter conversion (status in checkout_gate, land's W, wt_base; worktree remove's clean check) goes through fgit; the remaining work-tree calls are the three by-design writes or are `--cached`/`--no-filters`/`ls-files --others`/`check-ignore`.
  **Location:** `scripts/build-loop.sh:1718`, `:2114`, `:2298`, `:2338`
  **Evidence:** read-static
  **Verified:** grep of both files for status, diff-files/diff-index, ls-files, update-index, add, stash, checkout, reset, worktree add/remove, merge, hash-object; each hit read in context (sweep below).
  **Not verified:** lib files other than dev-cycle-read.sh that build-loop.sh sources (board-answer.sh's index calls were seen only as grep hits).
  **route: code-fact-check**

- **Claim:** With none of the five stray variables set and GIT_CONFIG unset for the read, fgit's name read for DIR and git's submodule status child for DIR/PATH consult the same repository config, so a submodule filter is pinned inside the status.
  **Location:** `scripts/build-loop.sh:1057-1086`
  **Evidence:** executed (fact-check: bats submodule case passes at HEAD, fails at main; this pass's probes for sparse index and includeIf)
  **Verified:** bats "--check runs no filter driver planted in ... a submodule's or an include"; probes in review3/sec/probe.*, probe2.*.
  **Not verified:** a submodule with `core.worktree` pointing outside its path (read-static reasoning only: both sides read the submodule's own gitdir config).
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec via git filter drivers (work-tree-reading or -writing git calls)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/build-loop.sh:1718` checkout_gate status | S1, S2, S3 | checkout_gate's own stray_vars refusal (:1713-1714), then fgit pins | cleared |
| `scripts/build-loop.sh:2114` land W status | S1, S2, S3 | fgit stray_vars refusal + pins | cleared |
| `scripts/build-loop.sh:2298` wt_base status | S1, S2, S3 | fgit stray_vars refusal + pins | cleared; Finding 2 (refusal text) |
| `scripts/build-loop.sh:2338` free_one worktree remove | S1, S3 | caller_gate at startup (:1131) + fgit | cleared (git refuses submodule worktrees) |
| `scripts/build-loop.sh:2139` land checkout-index | S1 | none (by design, B5) | cleared — owner's own filter, residual stated |
| `scripts/build-loop.sh:2149` land merge --ff-only | S1 | none (by design, B5); its guarding W status is pinned | cleared — residual stated |
| `scripts/build-loop.sh:2263` dispatch worktree add | S1, S3 | none (by design, B5) | Finding 1 (no stray refusal on --dir path; pre-existing, no name split) |
| `scripts/build-loop.sh:1065`, `:1071` fgit's own config / ls-files reads | S1, S2 | no work-tree content read | cleared — run no filter |
| `scripts/build-loop.sh:2771`, `:3044` diff-index --cached | S1 | `--cached` reads no work tree | cleared |
| `scripts/lib/dev-cycle-read.sh:867`, `:923` ls-files (--others / index) | S1 | no conversion | cleared |
| gate_git hash-object (`:2028` in edits, `:2136`) | S1 | `--no-filters`, GATE_ENV repo | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Stray-variable refusal reached only via fgit; no-fgit paths have no name/filter split (pre-existing mode-level gap only) | Informational | B3 | `scripts/build-loop.sh:1062`, `:2104`, `:2259`, `:2263` | High |
| 2 | wt_base drops fgit's new stray-variable reason inside `$(...)` | Informational | B3 | `scripts/build-loop.sh:2298-2300` | High |

## Overall Assessment

bb7bf9da's stray_vars refusal closes the final pass's Medium (F1) completely for the threat model: with the five variables refused and GIT_CONFIG unset for the read, every path that runs a pinned call reads filter names from the same repositories and config set git's status (and its submodule children) consult, and the paths that run no fgit run no work-tree read, so nothing is left that reads names from one repository while git runs filters from another. The refusal breaks no legitimate caller (no mode exports these variables; GATE_ENV/union_git set them only in `env` arrays), and the bypass candidates were tested or traced, with the caller's own `-c` override out of scope by design. The two findings are Informational wording/coverage notes, not fix rounds. No findings at Medium or above within the code paths read; the endorsement claims are scoped with their Not-verified hops and routed to code-fact-check.

## Goal-Alignment Note

**Success criterion:** a security review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/security-review-2026-12-03-gate-pin-filter-pass3.md, structured per the security-reviewer skill, first line `Commit: bb7bf9da`.

**Answered:** Yes. The stray_vars refusal is complete for H1 under S1: no remaining path splits the name read from the filtered call (Finding 1 explains the --dir / no-W paths). It breaks no caller. No Medium+ finding.

**Out of scope:** a caller's own `-c filter.X.*` pairs overriding the pins (trusted by design); a lying concurrent filter in the enumeration window (constraints S1, hostile author); the mode-level absence of a stray-variable refusal on `--start --dir` and no-W `--merge` (pre-existing, not filter-related).

**Escalate:** nothing.

**Questions/Decisions:** whether Finding 2's text gap joins rubric C12's kept item or is fixed with a to-file fgit call; either is consistent with H2's fail-closed half.
