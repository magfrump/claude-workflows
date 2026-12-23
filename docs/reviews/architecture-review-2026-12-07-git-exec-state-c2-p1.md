# Architecture Review — feat/git-exec-state-c2 (pass 1)

**Scope:** full branch, `git diff e9e38cce..HEAD` (HEAD a0585514): `scripts/lib/git-exec-state.sh` (new), `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh` (GATE_CODE), `devcontainer-config/install.sh`, `skills/dev-cycle/SKILL.md`, `scripts/build-loop.sh` header, tests
**Date:** 2026-12-07
**Based on:** the orchestrator's fact-check notes (private-name coupling fails silently under `set -u`; `ges_global` omits some of `git_exec_snapshot`'s locals), `docs/working/research-2026-12-07-git-exec-state-c2.md`, `main:docs/constraints.md`

Trust-boundary cross-reference: the most recent security review (`docs/reviews/security-review-2026-12-01-one-decision-pass7.md`, Commit: `a5b40578` — security review predates this diff; boundary may be stale) maps B1 to B5 over answer lines and merge entries. None coincide with the module boundaries below, so no finding carries a label.

## Dependency Map

- `scripts/dev-cycle.sh` → `scripts/lib/git-exec-state.sh` (sourced by `ges_ok`; section 7c and `--git-exec-baseline`), which reads `check_answer`, `main_entry`, `FENCE_AWK`, `rawfile` and `MAIN_SHA` from `scripts/lib/dev-cycle-read.sh` (same layer, existing pattern).
- `scripts/lib/git-exec-state.sh` → `devcontainer-config/cc-exit-scan.sh` → `devcontainer-config/cc-gitdir.sh`, found at `<lib>/../../devcontainer-config/` by physical path and sourced inside the `ges_run` subshell. It uses the scan's public functions (`git_exec_snapshot`, `scan_diff`, `scan_vis`) and also its private ones (`_snap_config`, `_snap_opt`), run under a copy of `git_exec_snapshot`'s dynamically scoped `_snap_*` locals. `GES_PERL` also depends on the scan's record format (F/C/W, the kinds `dotgit`, `commondir-file`, `hooksdir`, and the attrs strings `file MODE HASH16` and `link -> T KIND`).
- This is the first runtime edge from `scripts/` into `devcontainer-config/`. Before this branch, `scripts/` named that directory only in comments and docs. The edge points from container-side gate code to a host tool.
- `devcontainer-config/install.sh` (`install_devcontainer`) now copies the two scan files into `claude-home/devcontainer-config/`, so they become part of the image payload and its boundary manifest. They also stay in `PAYLOAD` and `host-tools.sha256` as host tools. GATE_CODE and its copies (SKILL.md PATHS and slug rule, the release-paste count, the build-loop.sh header, the test literals) list both files.
- No cycles. `cc-exit-scan.sh` does not know about `scripts/`.

## Findings

#### 1. The lib depends on the scan's private names and locals, and a break in that coupling fails silently

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:250-263` (`ges_global`), `:248` (`declare -F … _snap_config _snap_opt`), `:387-388` (`ges_run`); `scripts/dev-cycle.sh` section 7c (`ges_run ges_section "$rec" || true`) and the `--git-exec-baseline` branch (`ges_run ges_baseline …; exit`)
**Move:** 7 (coupling surface), 3 (module boundary)
**Confidence:** High

`ges_global` calls the scan's private `_snap_config` and `_snap_opt`. To do that it redeclares a hand-copied subset of `git_exec_snapshot`'s locals (`_snap`, `_snap_tmp`, `_snap_seen`, `_snap_names`, …). This is content coupling: the scan can no longer change its internals without checking this lib. The scan's header still says it is "sourced by cc-isolated.sh … not run on its own". The copy is already out of step: `_snap_lws`, `_snap_rhs`, `_snap_rhn`, `_snap_rrs`, `_snap_rrn`, `_snap_lgs` and `_snap_lgn` are missing. That is harmless today only because the code paths that run assign them before reading them. A scan refactor that reads a new or renamed local before assigning it does not produce the "NOT checked" line that the research doc (§3, pre-mortem item 5) and the lib's header promise. The cause: an unbound-variable error under `set -u` exits the `ges_run` subshell outright, the error goes to `$1.why` inside the temp dir that `ges_run` then deletes, and the caller's `|| true` swallows the exit status. I reproduced this pattern in isolation: section 7c prints only its heading and the shell exits 0. `--git-exec-baseline` fails the same way: it exits non-zero with no `refuse baseline:` line, which breaks its one-line, exit-0 contract. The skill then has neither a hash line nor a NOT checked line to copy into the record. This is an H2 gap (fail closed and loudly, naming what went unenforced), and it sits on the module boundary that this design created.

**Recommendation:** Make the lib's boundary fail closed whatever the scan does inside it. `ges_run` should print `$GES_NC …` (or `refuse baseline: …`) whenever the subshell exits non-zero, or exits 0 without printing the hash line. Add a bats case that sources a scan copy with one `_snap_*` local renamed and asserts the NOT checked line appears. Longer term, the cleaner fix is a small public entry point in the scan, such as `git_exec_snapshot_files <ws> <file>...` that declares its own locals. That is a host-tool change needing a `Host-tool-tested:` trailer. The research doc avoided it to spare the host tool, but finding 2 makes the scan image gate code anyway, so that rationale is weaker than it was.

#### 2. The two scan files now sit in both the host-tool and image trust regimes, which partly reverses decision-log row 71 without recording it

**Severity:** Coupling
**Location:** `devcontainer-config/install.sh:510-512`; `scripts/lib/dev-cycle-read.sh` GATE_CODE (`:1056-1064`); `devcontainer-config/cc-exit-scan.sh:1-6` (header, now stale)
**Move:** 3 (module boundary), 4 (layer)
**Confidence:** High

Row 71 kept host tools out of the boundary manifest so that a host-tool change does not trigger an image rebuild and is verified on the host (`host-tools.sha256`, `verify_host_tools`, `Host-tool-tested:`). After this branch, `cc-exit-scan.sh` and `cc-gitdir.sh` are a host tool (sourced by `cc-isolated.sh` and checked against `host-tools.sha256`) and image gate code (hashed in the boundary manifest via `claude-home`, listed in GATE_CODE) at the same time. The research doc names this ("for these two files it no longer does"), but the change has four effects it underplays:

- Every scan edit made for the exit report's sake now also needs a `merge-gate-` owner entry instead of a self-merge, an image rebuild, and a release paste. The host tool has lost its own release cadence.
- An edit has to pass two verification regimes, host-tested and in-sandbox gate tests, for one file.
- Anyone who maintains the scan by reading its header or row 71 will not learn this. Both still describe it as host-only.
- The same file is now authoritative in two trust regimes. S3 asks for one regime per job; these are two jobs, but they share one source.

The cost is real but bounded to two files. The approach is consistent with S3's "reuse before adding a second", which is the owner's Q-424 [2] choice.

**Recommendation:** Record the exception as a decision-log row that amends row 71: these two files are both host tools and image gate code, and a change to either costs an owner merge entry, a rebuild and a host test. Update the scan's header comment to name its second consumer and the private names that consumer relies on (finding 1), so a scan maintainer sees the coupling where they edit. The header edit touches a host tool, so it needs that file's trailer.

#### 3. GES_PERL copies scan knowledge (the record format, the standard-worktree rule, the container path) instead of sharing it

**Severity:** Coupling
**Location:** `scripts/lib/git-exec-state.sh:264-300` (`GES_PERL`), notably `my $cws = "/workspace"` and the attrs regexes at `:293-294`
**Move:** 7 (stamp/content coupling), 2 (responsibility)
**Confidence:** Medium

`GES_PERL` re-derives three things from the scan:

- The standard-worktree layout rule, which the research doc says "mirrors" `scan_std_worktrees`. That is a second source for one rule (S3).
- `GIT_EXIT_SCAN_CONTAINER_WS`, as the literal `/workspace`.
- The exact attrs string formats, for redaction.

The record format is documented only in comments and carries no version. The failure modes are uneven:

- An unknown record type `die`s, which fails closed.
- A changed attrs format, such as a different hash width or `link ->` layout, stops the substitutions from matching. Link targets would then pass through unhashed, so redaction fails open.
- A tightening of `scan_std_worktrees`, such as a new plant shape it learns to reject, would not reach the perl rule. The digest could keep dropping records that the exit scan now flags.

Each drift is silent and lands on whoever next edits the scan.

**Recommendation:** Pass `GIT_EXIT_SCAN_CONTAINER_WS` into the perl script as an argument instead of a literal. Add a tripwire test that runs a snapshot with a symlink and a URL value through `GES_PERL` and asserts that no raw target or value survives, so a format change fails a test instead of the redaction. Add a one-line note in `scan_std_worktrees`'s comment that `GES_PERL` copies its layout rule.

#### 4. The installer and five pinned lists now encode the lib's lookup layout and the two filenames

**Severity:** Minor
**Location:** `devcontainer-config/install.sh:510-512`; `scripts/lib/git-exec-state.sh:13-14`; GATE_CODE and its copies (`skills/dev-cycle/SKILL.md` PATHS, slug rule and the "eleven checks" count; `scripts/build-loop.sh:553-557`; `test/scripts/build-loop-orchestrator.bats`)
**Move:** 1 (dependency direction), 8 (extension points)
**Confidence:** Medium

`install.sh` is a boundary file over the 500-line cap (S8). It now knows one consumer's lookup convention: `scripts/lib/` expects `../../devcontainer-config/`, and the installer builds that path specially inside `claude-home`. The two filenames appear as literals in the installer, GATE_CODE, the SKILL.md PATHS line, the build-loop header and the tests. Tests pin most of these copies to GATE_CODE, but not the installer's list. If a third scan helper is added, or the scan is split, someone has to find every one of those places by hand. This branch is also the first runtime use of `devcontainer-config/` from `scripts/`, so it sets a pattern. The direction is acceptable: the scan is a reviewed, hashed mechanism, more stable than the digest. But it makes the image layout part of the lib's contract.

**Recommendation:** Name the staged host-tool files once in `install.sh`, as an array beside `PAYLOAD` (for example `IMAGE_HOST_TOOLS=(cc-exit-scan.sh cc-gitdir.sh)`). Have a test check that the array matches GATE_CODE's `devcontainer-config/` alternation, the same way the SKILL.md copies are already pinned. The next addition is then one edit plus a failing test.

## What Looks Good

- The scan is sourced inside a `ges_run` subshell, so the 1,300-line scan's globals and the borrowed `_snap_*` names never leak into `dev-cycle.sh`.
- The lib finds the scan by physical path (`cd -P`), so a run through `~/.claude/scripts` cannot pick up a session-written sibling. The installer stages the scan under `claude-home`, not as a top-level `CLAUDE_HOME_SRC` entry, so `link-claude-home.sh` and the bare-host install are untouched. The boundary is placed with care.
- Hashing and redaction live in a wrapper (`GES_PERL`) instead of a mode flag in the host tool. That keeps one output shape in the scan and keeps the host's exit report readable.
- Display reuses `scan_diff`/`scan_vis`, so the digest and the exit warning read alike (S3).
- Option J, staging into `claude-home`, puts the staged copy under the boundary manifest. A scan change therefore re-blesses and rebuilds the image instead of leaving a stale copy, which option B would have done.
- GATE_CODE was extended in one place, and the existing tests force its pinned copies to follow.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The lib depends on the scan's private names and locals, and a break in that coupling fails silently | Coupling | `scripts/lib/git-exec-state.sh:250-263, 387-388`; `scripts/dev-cycle.sh` 7c | High |
| 2 | The scan files are now in both the host-tool and image trust regimes; row 71 is partly reversed without a record, and the scan's header is stale | Coupling | `devcontainer-config/install.sh:510-512`; GATE_CODE; `cc-exit-scan.sh:1-6` | High |
| 3 | GES_PERL copies the record format, the standard-worktree rule and `/workspace` instead of sharing them | Coupling | `scripts/lib/git-exec-state.sh:264-300` | Medium |
| 4 | The installer and five pinned lists encode the lib's lookup layout and the two filenames | Minor | `devcontainer-config/install.sh:510-512` and GATE_CODE copies | Medium |

Rubric mapping: Structural → red (none); Coupling → amber (1, 2, 3); Minor → green (4).

## Overall Assessment

The change keeps the system's structural integrity in its main shape. Reusing the exit scan is the S3-preferred direction, the dependency points at a more stable and reviewed mechanism, and the image-staging choice (J) closes the stale-copy hole that option B had. There are no structural reds. The issues are coupling, and all can be fixed in place. The most important one is finding 1. By choosing to call the scan's private `_snap_*` functions under a hand-copied set of locals, the lib made the scan's internals part of its own contract. The failure that coupling should produce, "NOT checked", does not survive `set -u` plus `ges_run` plus `|| true`, so a routine scan refactor would make section 7c silently empty. Making `ges_run` fail closed is a few lines and should land on this branch. The two-regime status of the scan files (finding 2) is a deliberate tradeoff but needs a decision-log record and a header update, so the next person who edits the scan knows that edit is now an image release.
