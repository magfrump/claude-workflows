Commit: ce44ea99

# Security Review: fix/gate-pin-filter-drivers (pass 4, final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD` in `/workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers` (scripts/build-loop.sh, test/scripts/build-loop-{check,dispatch,free,merge}.bats, the research doc, the brief's Status line, commit messages). Focus: commit dad5f52e (pass-3 fixes, not yet reviewed) and the main merge ce44ea99.
**Date:** 2026-12-06
**Based on:** Stage 1 merged fact-check (k=3), docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r{1,2,3}.md; prior security passes docs/reviews/security-review-2026-12-03-gate-pin-filter-{pass1,final,pass3}.md (context only)
**Threat model:** main:docs/constraints.md H1, H2, S1 (as pasted in the shared review block). A deliberately hostile loop is out of scope (S1).

## Trust Boundary Map

```
B1: [repo/worktree/submodule git config + attributes (agent-writable)] → [fgit: name read with GIT_CONFIG unset, pins via GIT_CONFIG_KEY_n] → [gate status verdicts: checkout_gate, land's W status, wt_base, free_one's worktree remove]
B2: [caller environment (GIT_DIR, GIT_WORK_TREE, GIT_INDEX_FILE, GIT_OBJECT_DIRECTORY, GIT_COMMON_DIR, GIT_CONFIG)] → [fgit's stray_vars refusal (exit 125, FGIT_WHY) / env -u GIT_CONFIG] → [which repository fgit reads names from vs which one git status runs in]
B3: [fgit outcome (FGIT_WHY, FGIT_NOTE, git's output)] → [wt_base, now via $GATE_TMP/wb (dad5f52e, moved)] → [refusal line to the orchestrator]
B4: [repo filter config + attributes] → [no pin, by design] → [the three checkout writes: checkout-index :2140, merge --ff-only :2150, worktree add :2264]
```

Input-source classification:

```
S1: .git/config, config.worktree, includes, submodule configs, info/attributes, .gitattributes
      — runtime-mutable (any same-uid loop) — UNTRUSTED toward exec (filter commands) and toward gate verdicts;
        trusted toward the checkout writes the owner's own git would perform (B4, by design, research doc option B)
S2: caller env GIT_DIR & co., GIT_CONFIG — request-time (caller shell) — UNTRUSTED toward fgit's name read (refused / unset)
S3: caller GIT_CONFIG_PARAMETERS / GIT_CONFIG_COUNT pairs — request-time — trusted by design (callervar); can override pins
S4: git_harden's HARDEN pairs, fgit's pin values, FGIT_* text — code-constant — trusted
S5: $GATE_TMP files (fk, fs, fg, wb) — mktemp -d private to the run — trusted
```

What enters from outside is S1 (agent-writable git config naming filter commands) and S2 (stray variables). The branch moves every read-only work-tree call behind fgit so S1's filter commands no longer run inside the gate or decide its verdicts; dad5f52e only changes how wt_base receives fgit's result (a file instead of a subshell, B3) and wording. The main merge ce44ea99 touches neither scripts/build-loop.sh nor scripts/lib/dev-cycle-read.sh (git_harden), the two files fgit depends on.

## Findings

No findings.

Notes, none rising to a finding:
- dad5f52e closes pass 3's Informational F2 ("wt_base drops fgit's stray-variable reason inside `$(...)`"): executed below, both the read-failure reason and the stray-variable reason now reach the `--worktree-base`/`--start` refusal.
- Caller `GIT_CONFIG_PARAMETERS` naming a non-empty `filter.X.process` overrides fgit's pin (S3). This is the caller's own pair, trusted by design (callervar), not agent-written repo state; unchanged since pass 3, where it was probed.
- The enumeration window (a filter name written between fgit's read and its call) and the relocated-submodule `core.worktree` layout remain stated residuals in the research doc; under S1 the first needs a lying concurrent filter (hostile author: out of scope, constraints S1).

## Untested bypass candidates

Bypass candidates against the guardrail "every gate call that reads a work tree runs with every filter driver that call could consult pinned off" (move 11), with disposition:

| Candidate | Disposition |
|---|---|
| Filter defined via include, a submodule's config, info/attributes, or a name containing `=` and `.` | Tested (executed): bats case 2 passes at ce44ea99. |
| `GIT_CONFIG` set to an empty or missing file | Tested (executed): bats case 3 passes. |
| `GIT_DIR` set (honest slip from a hook) on `--merge` into W and on `--start` (wt_base, through the dad5f52e file path) | Tested (executed): bats cases 6 and 10 pass; `--worktree-base` with `GIT_WORK_TREE` set refuses at caller_gate (probe, below). |
| fgit's name read failing (H2) on the wt_base path changed by dad5f52e | Tested (executed probe): `--worktree-base` with a git shim failing `--get-regexp ^filter\.` prints `refuse worktree-base: the filter drivers configured in <repo> could not be read (git config exit 3)`, rc 2. |
| Planted clean filter on a stale tracked file under `.worktrees` (wt_base's status) | Tested (executed probe): `--worktree-base` returned ok and wrote no marker; the owner's own `git status` on the same file afterwards wrote the marker (setup in effect). |
| `includeIf "onbranch:"`/`gitdir:` evaluated differently by fgit's read and the call | Traced (read-static): fgit reads at the same directory the call (or, for free_one, its child status) runs in, so both evaluate the same HEAD and git dir. Not executed. |
| Name written to config, or a submodule populated, between fgit's read and the call | Listed, not tested: race; stated residual; an honest concurrent filter gives the owner's own answer, a lying one is a hostile author (out of scope, constraints S1). |
| Nested submodule populated only under a submodule's relocated `core.worktree` | Listed, not tested here: stated residual (pass 3 probed it unpinned); unusual layout, honest-slip reachability low. |

Because two candidates remain listed, the fgit guardrail itself does not appear in Endorsement Claims; only the dad5f52e and merge-delta claims below do.

## Endorsement Claims

- **Claim:** dad5f52e's wt_base change propagates fgit's FGIT_WHY to the refusal line when fgit's filter-name read fails.
  **Location:** `scripts/build-loop.sh:2300-2306`
  **Evidence:** executed
  **Verified:** probe `--worktree-base` with a git shim exiting 3 on `--get-regexp ^filter\.` printed `refuse worktree-base: the filter drivers configured in .../r could not be read (git config exit 3)`, rc 2.
  **Not verified:** the `ls-files` failure branch of fgit through wt_base (exercised only through checkout_gate in bats case 4).
  **route: code-fact-check**

- **Claim:** with a filter planted on a stale tracked file in `.worktrees`, `--worktree-base` at ce44ea99 runs no clean filter while the owner's plain `git status` does.
  **Location:** `scripts/build-loop.sh:2300`, `:1058-1087`
  **Evidence:** executed
  **Verified:** scratch probe (marker absent after `--worktree-base`, present after the owner's status); bats case 9 for `--start`.
  **Not verified:** `--prompt`'s wt_base call (same function, same call site, not separately run).
  **route: code-fact-check**

- **Claim:** dad5f52e changes no git invocation other than wt_base's output destination; its other hunks are comment text, the stray-variable FGIT_WHY string and a bats expectation.
  **Location:** `git show dad5f52e -- scripts/ test/`
  **Evidence:** read-static
  **Verified:** read the whole dad5f52e code and test diff; `$GATE_TMP/wb` is used only at :2300-2301, and GATE_TMP is set by state_start/gate_start in every mode that reaches wt_base (`--start`, `--prompt`, `--worktree-base`, :3143-3157).
  **Not verified:** behaviour when `cat "$GATE_TMP/wb"` itself fails after a successful fgit (would leave `out` empty and pass on check-ignore alone); not exercised.

- **Claim:** the main merge ce44ea99 leaves the code fgit depends on byte-identical to the branch's pre-merge tip d2050b20.
  **Location:** `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh` (git_harden :362-371)
  **Evidence:** executed
  **Verified:** `git diff --name-only d2050b20 ce44ea99` lists neither file; build-loop.sh sources only READ_LIB, RUBRIC_LIB and lib/migrations.sh, none of the files main deleted (self-improvement.sh, si-*.sh, json-utils.sh); the 10 filter bats cases pass at ce44ea99 (git 2.39.5).
  **Not verified:** the full build-loop bats suites after the merge (only the 10 filter-tagged cases run here).

Primitive sweep:

Primitive: process exec via git filter drivers (config-sourced command execution)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/build-loop.sh:1719` checkout_gate status | S1, S2 | fgit pins + stray_vars | cleared: bats cases 1-4 executed |
| `scripts/build-loop.sh:2115` land W status | S1, S2 | fgit pins + stray_vars | cleared: bats cases 5-6 executed |
| `scripts/build-loop.sh:2300` wt_base status (changed in dad5f52e) | S1, S2 | fgit pins + stray_vars | cleared: bats 9-10 and probe executed |
| `scripts/build-loop.sh:2342` free_one worktree remove | S1, S2 | fgit pins + stray_vars | cleared: bats case 8 executed |
| `scripts/build-loop.sh:2140` checkout-index in W | S1 | none, by design (B4) | cleared: owner-equivalent write, research doc option B |
| `scripts/build-loop.sh:2150` merge --ff-only in W | S1 | none, by design (B4) | cleared: owner-equivalent write; the status guarding it is pinned (bats 5, 7) |
| `scripts/build-loop.sh:2264` worktree add | S1 | none, by design (B4) | cleared: owner-equivalent write into the loop's own worktree (bats 9) |

The Stage 1 fact-check's enumeration (k=3) found no other git call that can run a filter; this review relies on it for the remaining calls (fgit, `--no-filters`, index-only diffs, gate_repo) and did not re-enumerate them.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| - | No findings | - | - | - | - |

## Overall Assessment

No findings within the code paths read and executed. dad5f52e changes one call site (wt_base now takes fgit's output from a private temp file), and that closes pass 3's Informational F2: the read-failure and stray-variable reasons now reach the refusal, and no filter runs (executed). Its other hunks are text. The main merge changes nothing fgit relies on: build-loop.sh and git_harden are byte-identical to the pre-merge tip, and build-loop.sh sources none of the files main deleted. The 10 filter bats cases pass at ce44ea99. The remaining open items are the stated residuals (the race window, relocated submodule work trees, global lfs config) and the trusted-by-design caller `-c` override. None is reachable by an honest slip in a way that breaks H1 or H2. The fgit guardrail as a whole keeps two listed bypass candidates, so it is not endorsed categorically. The endorsement claims above are either executed or name the hop they did not verify. From a security standpoint the branch can merge.

## Goal-Alignment Note

The user's goal is to confirm fix/gate-pin-filter-drivers is clean before it merges. This pass checked the two deltas earlier passes had not reviewed: the pass-3 fix commit dad5f52e and the main merge ce44ea99. It found no security regression in either and no finding at any severity. It did not re-review the parts passes 1-3 already cleared, beyond re-running the 10 filter bats cases at ce44ea99.
