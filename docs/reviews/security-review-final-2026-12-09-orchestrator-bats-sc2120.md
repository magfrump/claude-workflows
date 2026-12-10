Commit: 1ef53503

# Security Review — fix/orchestrator-bats-sc2120 (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD` at 1ef53503. The one code change is in `test/scripts/build-loop-orchestrator.bats`; the rest is prose (research doc, brief Status line, review records under `docs/reviews/`, read as context only).
**Date:** 2026-12-09
**Based on:** the Stage 1 code-fact-check (k=3 merged; 17 Verified, 2 Unverifiable, both about the health-check run, not about the code)
**User goal:** review branch fix/orchestrator-bats-sc2120 before a self-merge (final confirming pass).

## Trust Boundary Map

The diff changes a bats fixture helper only. No production code, no gate, no hook changes. The boundaries below are the ones the fixture feeds in the test environment.

```
B1: fixture answers-file path A (code constant in fa) → scripts/build-loop.sh --cycle-diff / --land-cycle, dev-cycle.sh --check-answer (gate under test) → test assertions
B2: commit file list                                  → hooks/live-verify-gate.sh enforcement / host_tools regexes → Live-verified trailer requirement (unchanged; not touched by this diff)
```

| Label | Source | Mutability | Trust |
|---|---|---|---|
| S1 | `A=docs/human-author/answers-12-09-26.txt` in `fa` | code-constant | trusted for all sinks (a literal; it was a literal default before too) |
| S2 | `A='docs/human-author/answers-a) from b.txt'` set by the test at line 1277 | code-constant (test-local) | trusted as test input; it is the deliberately hostile-shaped name the gate must refuse |
| S3 | staged file list read by `hooks/live-verify-gate.sh` | request-time (per commit) | untrusted toward the gate's decision; unchanged by this diff |

What crosses: the fixture writes `$A` into a temp test repo and the gate under test reads it back as an answers file. Before the change, `fa` could take the path tail from `$1`; no caller passed one, so S1 was in practice always the default. After the change, S1 is the same literal with the `$1` route removed. The diff adds, moves or removes no boundary.

## Findings

No findings.

Key questions from the brief, answered:

1. **Does removing the argument drop coverage of the gate's answers-file path handling?** No. The only callers of `fa` are bare calls (`fa;` at lines 1223, 1240, 1273), so the `${1:-...}` branch only ever took its default; no test ever exercised a non-default name through `fa`. The non-default-path cases are set up outside `fa` and are unchanged: a non-existent path in a closing line (1244), a side-branch answers file (1248-1250), and the `)`/` from `-holding name the gate must reject as "not an allowed path form" (1275-1279, which sets `A` itself after `fa`). The `--migrated` test (1282) writes its own file and does not call `fa`.
   - Evidence (1211, HEAD): `    mkdir -p docs/working docs/human-author; A=docs/human-author/answers-12-09-26.txt`
   - Evidence (1211, main): `    mkdir -p docs/working docs/human-author; A="docs/human-author/answers-${1:-12-09-26.txt}"`
   - Evidence (1277): `    A='docs/human-author/answers-a) from b.txt'; close Q-001 "$(FL Q-001 1 1)"`
   - Legibility-target: test author / reviewer.
2. **Does anything in the diff touch an enforcement file?** No. The changed paths are `test/scripts/build-loop-orchestrator.bats` and five files under `docs/`. Neither the `enforcement` regex (`^devcontainer-config/(Dockerfile|...|egress/)`) nor the `host_tools` regex (`^devcontainer-config/(cc-exit-scan\.sh|...)`) matches any of them, and `hooks/live-verify-gate.sh` is byte-identical to main (`diff` empty). No `Live-verified:` trailer is required and no pre-mortem is owed.
   - Evidence (hooks/live-verify-gate.sh:117): `enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'`
   - Evidence (hooks/live-verify-gate.sh:124): `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'`
   - Legibility-target: owner deciding the self-merge.

H1 (gate logic runs from a copy the change cannot edit) and S1 (proportionate measures; honest-slip threat model) are not engaged: no gate, reviewer or bound changes, and the change removes an input route rather than adding one.

## Endorsement Claims

- **Claim:** After the change, `fa`'s body references no positional parameter, and the answers-file path it writes is the same literal the old default produced.
  **Location:** `test/scripts/build-loop-orchestrator.bats:1210-1217`
  **Evidence:** read-static
  **Evidence quote:** `fa() {` / `    mkdir -p docs/working docs/human-author; A=docs/human-author/answers-12-09-26.txt` / `    printf '%s\n' '# answers' 'Q-001: [1]' 'Q-002: drop, see' '  the note below' 'Q-008: [1]' 'Q-009: [4] another way' > "$A"` / `    commit_all questions; git checkout -q -b chore/dev-cycle-2026-10-12`
  **Verified:** read the whole of `fa` (1210-1217) and the helpers `FL`/`UF`/`FB` that read `$A` (1218-1220); `${1:-12-09-26.txt}` with no argument expands to `12-09-26.txt`.
  **Not verified:** the bodies of `commit_all` and `close`, which do not read `$1` of `fa` but were not re-read in this pass.
  **Legibility-target:** test author.
- **Claim:** shellcheck no longer reports SC2120 for this file at HEAD, and does at main.
  **Location:** `test/scripts/build-loop-orchestrator.bats:1210`
  **Evidence:** executed
  **Verified:** `timeout 120 shellcheck -s bash -i SC2120 -- <file>` exited 0 at HEAD; on main's copy it printed `fa references arguments, but none are ever passed.` at line 1210.
  **Not verified:** gate 6 of `scripts/health-check.sh` itself (not run per brief; a run is in progress), which may pass other flags.
  **Legibility-target:** owner.
- **Claim:** No other file in `test/`, `scripts/` or `hooks/` calls a shell function `fa`; the other `fa` tokens are an awk variable (`scripts/build-loop.sh:2689-2698`) and a Python local (`scripts/cross-model-review.py:361-603`).
  **Location:** repo-wide `rg` over `test/ scripts/ hooks/`
  **Evidence:** executed
  **Verified:** the rg sweep output, excluding the orchestrator file's own 12xx lines.
  **Not verified:** files outside those three directories (the fact-check's repo-wide sweep covers them).
  **route: code-fact-check** (already Verified in Stage 1).
  **Legibility-target:** reviewer.

## Untested bypass candidates

None: the diff adds or modifies no guardrail, matcher or filter (move #11 not engaged).

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The change replaces a parameter expansion with a literal in a test fixture; the file write `> "$A"` (1216) was already present and its source (S1) is now a code constant.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings | — | — | — | — |

## Overall Assessment

The change removes an argument route that no caller ever used and sets the same path as a literal; it drops no test case or assertion. The tests that cover the gate's answers-file path handling (wrong path, side-branch file, a path name the gate must reject) set their paths outside `fa` and are untouched. No enforcement file or gate changes, so no Live-verified trailer is owed and H1 and S1 are not engaged. Safe to self-merge from a security standpoint: every endorsement claim is either executed or names its unread hop. The one open item is not a security one: the health-check line in the research doc and brief is Unverifiable until the in-progress HEAD run finishes.

## Goal-Alignment Note

- **Success criterion (verbatim):** a markdown report saved to docs/reviews/security-review-final-2026-12-09-orchestrator-bats-sc2120.md in that worktree (first line "Commit: 1ef53503"), structured per the security-reviewer skill, and its summary in your final message.
- **Answered:** coverage question (no coverage dropped; the non-default path cases live outside `fa`); enforcement question (no enforcement or host-tool file touched; the gate hook is unchanged).
- **Out of scope:** the prose files' accuracy (fact-check's job); the in-progress health-check run.
- **Escalate:** nothing.
- **Questions/Decisions:** none.
