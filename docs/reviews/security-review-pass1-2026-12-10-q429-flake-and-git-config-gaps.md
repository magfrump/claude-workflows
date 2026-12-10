Commit: d60148b1

# Security Review — test/q429-flake-git-config-gaps (pass 1)

**Scope:** `git diff f54fe7db..d60148b1 -- test/` (full branch; test-only: `test/cc-isolated-functions.bats`, `test/hooks/hermetic-git.bats`, `test/scripts/board.bats`)
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report-pass1-2026-12-10-q429-flake-and-git-config-gaps.md (21 claims, 0 Incorrect/Stale); threat model H1/S1 from `git show main:docs/constraints.md`

## Trust Boundary Map

```
B1: [runner's git env: global/system config, GIT_* vars, hooksPath] → [pin_hermetic_git (test/hooks/hermetic-git.bash)] → [fixture repos built by a suite]
B2: [host's own global/system git config]                           → [_snap_host_config (cc-exit-scan.sh:606), `git config --list` from /] → [exit-scan snapshot / verdict]
B3: [agent-writable checkout: .git/hooks, .githooks]                → [_snap_gitdir/_snap_hooks layout walk]                → [exit-scan verdict]
B4: [board.sh write path through a planted symlink]                 → [ls -lR listing compare (board.bats:451-453, 595-598, 620-622)] → [test verdict "nothing lands outside"]
```

No boundary is added, moved or removed: the diff changes no production code. It adds tests that pin behaviour at B1, B2 and B3, and changes the B4 detector's listing format.

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | `$TEST_TMPDIR` (mktemp -d) / `$BATS_TEST_TMPDIR` | request-time (per run, under runner's TMPDIR) | trusted toward script-text and path sinks in tests (bats/mktemp-generated; runner controls TMPDIR, honest-slip only per S1) |
| S2 | fixture git config files written by the cases (`host.gitconfig`, `system.gitconfig`, `owner/gitconfig`) | code-constant (literal values in the test) | trusted (all sinks) |
| S3 | runner's real global/system git config and GIT_* env | runtime-mutable (runner's machine) | untrusted toward fixture build and hook-exec sinks; neutralised by B1 pin, which the hermetic-git C4 case now tests |
| S4 | hooks planted by `plant_hook` / owner hook scripts | code-constant script text, S1 path | trusted; executed only in the control phase of the hermetic-git case, by design |

What enters: the runner's git environment (S3), which the pin is supposed to strip; and the host config the exit scan reads by design (B2). The diff assumes the fixtures stand in for the owner's real host shape (absolute global `core.hooksPath`) and for a system config; the fact-check reproduced mutants for all three C4 cases, so the cases discriminate.

## Findings

#### The global-hooksPath scan case does not show its setting is live in git's view

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:2177-2192`
**Boundary:** B2, B3
**Move:** #11 (bypass enumeration on the guard the test pins)
**Confidence:** Medium
**Evidence:**
> `  export GIT_CONFIG_GLOBAL="$TEST_TMPDIR/host.gitconfig"`
> `  git config --global core.hooksPath "$TEST_TMPDIR/owner-hooks"`
**Legibility-target:** for-author

The scan walks `.git/hooks` by fixed layout (`_snap_gitdir`, cc-exit-scan.sh: `_snap_hooks "$real/hooks"`), independent of any hooksPath, so this case passes whether or not git actually sees the owner-shape setting. The sibling system-config case asserts liveness (`--show-scope core.hooksPath` = `system	.githooks`, line 2211); this one does not. Today the setting is live (the fact-check's mutant "skip .git/hooks under a global hooksPath" was caught), so nothing is broken; the gap is that a later change to setup() or the pin that kept GIT_CONFIG_GLOBAL from taking effect would leave the case green while no longer modelling Q-439's shape. No security property is violated.

**Recommendation:** Add `[ "$(git -C "$SCAN_WS" config --show-scope core.hooksPath)" = "global	$TEST_TMPDIR/owner-hooks" ]` after the `git config --global` line, mirroring line 2211.

#### System-config coverage is one key; the test/scripts pin copy has no owner-shape case

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:2194-2218`; `test/hooks/hermetic-git.bats:132-161`
**Boundary:** B1, B2
**Move:** #12 (sweep sibling sites of the engaged primitive: config read / hook exec)
**Confidence:** High
**Evidence:**
> `  printf '[core]\n\thooksPath = .githooks\n' > "$TEST_TMPDIR/system.gitconfig"`
> `   pin_hermetic_git`
**Legibility-target:** for-orchestrator-synthesis

The system case covers a relative `core.hooksPath` only. `_snap_host_config` reads system and global scope through one scope-agnostic `git config --list`, so `core.attributesFile`, `include.path`/`includeIf` and insteadOf rules in system scope follow the same code as their already-tested global-scope counterparts; the residual gap is small. Separately, the hermetic-git C4 case exercises `pin_hermetic_git` only; `test/lib/build-loop-fixtures.bash:15-16` carries its own copy of the unset and the config pins (it does not pin GIT_TEMPLATE_DIR or XDG_CONFIG_HOME, by its own documented scope) and is not exercised under the owner shape. Both are coverage notes for the roadmap, not fix rounds for this branch; the brief (C4) asked for exactly the cases delivered.

**Recommendation:** None required for merge. If the build-loop-fixtures copy is ever merged into the hooks helper (its header already notes the duplication), the C4 case then covers both.

## Untested bypass candidates

Guardrails engaged: the B1 pin (tested by the new hermetic-git case) and the B4 listing compare.

Tested:
- B4, same-size rewrite within the minute: default `ls -lR` missed it, `--time-style=+%s.%N` caught it (executed probe in scratch: "default: rewrite missed", "epoch: caught"). The change strictly tightens the detector.
- B4, non-GNU `ls` rejecting `--time-style`: read-static. The first `ls ... > out.before` fails under bats' errexit and fails the case loudly; the second (in a pipe) yields empty output that `cmp` rejects. Not a vacuous pass.
- B1, caller GIT_CONFIG_GLOBAL with an absolute hooksPath exported before the pin: executed (the new case passes; the fact-check's mutant fails it).
- B2, system config with GIT_CONFIG_NOSYSTEM unset: executed (case passes; the unpinned half fails a scan that ignores system config, per fact-check).

Listed, not tested:
- B1, hooksPath arriving through `GIT_CONFIG_COUNT`/`GIT_CONFIG_KEY_0` set by the caller: not tested here; `pin_hermetic_git` unsets them via `git rev-parse --local-env-vars`, and the existing hostile-env cases cover the inherited-env family.
- B1, an `include.path` in the caller's global config naming a hooksPath file: not tested; GIT_CONFIG_GLOBAL=/dev/null drops the include source, so it is expected to hold.
- B2, system config naming an absolute hooksPath inside the checkout: not tested; `_snap_inside_ws` handles absolute and relative the same after `_snap_path`.

## Endorsement Claims

- **Claim:** The three new C4 cases pass at d60148b1 in this container.
  **Location:** `test/cc-isolated-functions.bats:2177-2218`, `test/hooks/hermetic-git.bats:132-161`
  **Evidence:** executed
  **Verified:** `timeout 300 bats -f C4` over both files: `1..3`, all ok, rc=0.
  **Not verified:** a run on the owner's host, whose real global config holds the absolute hooksPath.
- **Claim:** The unpinned half of the system-config case reads the fixture system file, not the runner's `/etc/gitconfig`.
  **Location:** `test/cc-isolated-functions.bats:2201,2210-2211`
  **Evidence:** read-static
  **Verified:** `GIT_CONFIG_SYSTEM` is exported to the fixture before `unset GIT_CONFIG_NOSYSTEM`, and line 2211 asserts the system-scope value equals the fixture's; bats runs each case in its own process, so the unset does not reach later cases.
  **Not verified:** whether `GIT_ATTR_NOSYSTEM` (still pinned) would matter to a future system-attributes variant.
- **Claim:** The board.bats listing change makes the "a write landed outside" detector at least as sensitive as before.
  **Location:** `test/scripts/board.bats:451-453, 595-598, 620-622`
  **Evidence:** executed
  **Verified:** scratch probe above; all three listing pairs use the same style (grep shows no remaining default-style `ls -l`).
  **Not verified:** a directory-mtime change from a create-then-delete temp file inside `out/` by board.sh's refused path; the new style would now flag it (correctly), which could surface as a new failure rather than a missed write.

## Primitive sweep

Primitive: process exec via generated shell script text (printf into an executable file)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/cc-isolated-functions.bats:2166-2171` (`net_shims`) | S1 `$TEST_TMPDIR` | double-quoted `%s` in script text | cleared — mktemp path, test-only; a quote in TMPDIR is an honest-slip robustness issue, not a security one |
| `test/hooks/hermetic-git.bats:138-142` (netshim loop) | S1 `$T` | double-quoted `%s` | cleared — same |
| `test/hooks/hermetic-git.bats:143-144` (owner post-commit hook) | S1 `$marker` | double-quoted `%s` | cleared — same; hook runs only in the control phase, by design |
| `test/cc-isolated-functions.bats:1639-1643` (`plant_hook`, pre-existing, called by new cases) | S1 `$TEST_TMPDIR` | none (unquoted `touch %s`) | cleared — pre-existing, unchanged; the scan must not run it, and the cases assert `ran/` stays empty |

Primitive: git config read (B2 sink)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-exit-scan.sh:614` `_snap_host_config` (exercised, unchanged) | S2 fixture system/global config | `_snap_inside_ws` before any walk | cleared — production code unchanged; new cases add coverage only |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Global-hooksPath scan case has no liveness assertion for its setting | Informational | B2, B3 | `test/cc-isolated-functions.bats:2177-2192` | Medium |
| 2 | System-config coverage is one key; build-loop-fixtures pin copy not exercised under owner shape | Informational | B1, B2 | `test/cc-isolated-functions.bats:2194-2218`; `test/hooks/hermetic-git.bats:132-161` | High |

## Overall Assessment

A test-only diff with no production change and no new trust boundary. It closes the I1/I2 deferral from the 2026-12-08 hermetic-git review with discriminating cases (mutants reproduced by the fact-check, cases executed green here), and the board.bats flake fix tightens rather than loosens the symlink-write detector (executed probe). No H1 issue: no gate or reviewer logic is newly sourced from agent-writable config, hooks or attributes. Both findings are Informational; finding 1 is a one-line hardening worth taking in place, finding 2 is a roadmap note. Every endorsement claim is either executed or names its unverified hop, so this is safe to merge from a security standpoint.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/security-review-pass1-2026-12-10-q429-flake-and-git-config-gaps.md (first line `Commit: d60148b1`), structured per the security-reviewer skill.
- Answered: yes — full-branch diff reviewed against H1/S1; two Informational findings, no Medium+.
- Out of scope: production cc-exit-scan.sh and hermetic-git.bash logic (unchanged by the diff; read only to check what the tests pin).
- Escalate: nothing.
- Decisions I made: put `Commit:` as line 1 per the brief, ahead of the skill's title-first rule; treated the build-loop-fixtures pin copy as a coverage note, not a fix round.
