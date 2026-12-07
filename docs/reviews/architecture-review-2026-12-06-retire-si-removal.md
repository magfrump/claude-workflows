Commit: 053c9a62

# Architecture Review — chore/retire-self-improvement (removal unit)

**Scope:** `git diff d077d614...HEAD` (61 files; 33 deleted, ~10,764 deleted lines; edits to health check, hermeticity adapter, tests, guides, skills, CLAUDE.md files)
**Date:** 2026-12-06
**Based on:** `docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal.md` (Stage-1, k=1, 36 claims), via the orchestrator's summary
**Scope check:** in scope: module structure (a whole subsystem and five `scripts/lib` modules removed), a cross-cutting concern (the single headless-flags builder `claude_headless_flags()` removed and replaced by a prose rule), the health check's composition root (check 10 unwired), and the hermeticity lint's resolver configuration (`search_dirs`).

Trust-boundary cross-reference: the scan found security reviews under `docs/reviews/`, but none covers this diff. The newest by name (`security-review-q092b-pass2-2026-10-15.md`, Commit: `c9ff3e84`, which predates this diff) maps B1-B4 to the Bash permission hook path. No module-boundary finding below touches those boundaries, so the cross-reference changes nothing here.
**Legibility-target:** for-orchestrator-synthesis

## Dependency Map

Before the change, the self-improvement subsystem was a leaf consumer. `scripts/self-improvement.sh` sourced `lib/json-utils.sh`, `lib/preflight.sh`, `lib/si-commit.sh`, `lib/si-functions.sh`, `lib/si-input.sh` and `lib/si-morning-summary.sh`. `si-morning-summary.sh` sourced the shared `lib/skill-paths.sh`. `flag-removal-candidates.sh` sourced `lib/log-format.sh` and `si-morning-summary.sh`. `docs/working/q125-verify-check.sh` sourced `self-improvement.sh` to call `claude_headless_flags`. Inbound edges into the subsystem came from:
- 24 test files that sourced its scripts (all deleted)
- `scripts/health-check.sh` check 10, which read `si-functions.sh` (removed)
- the hermeticity lint's real-tree anchors, which pinned `self-improvement.sh` and `si-morning-summary.sh` as call sites (repointed)
- one test, `code-review-factcheck-replication.bats`, which grepped Gate 1h inside `self-improvement.sh` (its gate half was removed)
- prose pointers in CLAUDE.md files, guides, skills and workflows (reworded)

After the change, nothing sources a deleted path. A mechanical check confirmed this. For each deleted file, I listed its `source`/`load` targets and searched the tree for every caller of each surviving target. A `git grep` over live code (scripts, hooks, test, skills, workflows, guides, devcontainer-config, profiles, `*.json`) for every deleted script name and every deleted `.bats` basename finds only history comments: `bash.json:24` and `:38`, `test-hermeticity.md:30`, `guard-trusted-writes.py:262`, and the `board.bats:231` negative assertion. No live caller, health-check wiring or install wiring remains.

Surviving shared modules the subsystem used:
- `log-format.sh`: now used only by `health-check.sh`, which uses all four of its functions.
- `preflight.sh`: now used only by `skill-usage-report.sh`.
- `skill-paths.sh`: still used by the hook, the health check, the usage report and install. One of its functions lost its only caller (finding 1).
- `migrations.sh`: still used by build-loop and dev-cycle.
- `test/lib/hermetic-env.bash`: 9 suites still load it.

Dependency direction is unchanged everywhere else. The removal deletes a top-of-graph consumer and does not invert any edge.

## Findings

#### 1. `classify_skill_path` in `skill-paths.sh` is now an orphaned public function

**Severity:** Minor
**Location:** `scripts/lib/skill-paths.sh:82-100`
**Move:** 3 (module boundary), orphan sweep
**Confidence:** High
**Legibility-target:** for-author

`classify_skill_path` was the shared library's highest-level entry point. Its only production caller was the deleted `si-morning-summary.sh` (`d077d614:scripts/lib/si-morning-summary.sh:1123: classified=$(classify_skill_path "$path")`). Now only its unit tests (`test/scripts/skill-paths.bats:87-123`) call it. The other consumers, `hooks/log-usage.sh`, `health-check.sh` and `skill-usage-report.sh`, call the three `extract_*_name` functions directly. The library's public surface is therefore wider than its users need. The tests keep the function looking supported, and its precedence rule ("skills win over workflows") is a contract nobody relies on. This is low harm, but this PR is the cleanup pass where it is cheapest to decide. The subtraction-pass port (roadmap) may want a classifier again.

**Evidence:**
```
86:classify_skill_path() {
```
(`git grep -wn classify_skill_path -- scripts hooks test devcontainer-config` returns only `scripts/lib/skill-paths.sh:86` and `test/scripts/skill-paths.bats` lines 87-123.)

**Recommendation:** Pick one of two options. Delete the function and its seven tests in this unit. Or keep it and note in its header comment that it is kept for the subtraction-pass port, so the next orphan sweep does not have to rediscover it.

#### 2. The fix for the hermeticity lint widens a global fallback to make one anchor resolve, and the adapter README still argues against enumerating helper dirs

**Severity:** Minor
**Location:** `scripts/hermeticity/adapters/bash.json:29-30`; `scripts/hermeticity/adapters/README.md:65-69`
**Move:** 3 (module boundary), 7 (coupling)
**Confidence:** Medium
**Legibility-target:** for-author

`search_dirs` is the resolver's fallback for paths built from variables, and it applies to every suite. `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-602`) adds every basename match in every search dir to the closure. Adding `test/skills` therefore means any variable-built reference whose basename matches one of the six files in that directory now reaches them. The six are `critic-dimensions`, `eval-helpers`, `generate-reports`, `helpers`, `malformed-transcripts` and `runner-contract`, each `.bash`.

I checked the blast radius, and it is benign today. There are no basename collisions with the other six search dirs. Outside `test/skills/`, the new fallback adds only these reaches, and each is a real one:
- `generate-reports.bats` and `generate-reports-web-grant.bats` assign `GEN=` to the runner
- `generate-reports.bats` sources `runner-contract.bash` and `malformed-transcripts.bash`
- `scripts/run-tests.sh:326` sources `runner-contract.bash`; `scripts/` is not a suite

The fact-check also confirmed that the whole-tree lint stays green. So the change closes a real false negative: the suite runs a copy of a live `claude -p` runner, and the lint could not see that before. The cost is structural. The README's own design note says the reach should not depend on enumerating helper dirs, and that note now contradicts the config without saying why. The real-tree anchor also moves from one dormant subsystem to the skill-eval runner, whose temp-copy layout (`$TEST_TMPDIR/test/skills/...`) is incidental. If that suite changes its staging path or basename, the anchor fails (loudly, which is the intended failure mode, but for a reason unrelated to the lint).

**Evidence:**
```
29:    "_search_dirs_comment": "test/skills is here so generate-reports.bats's GEN=\"$TEST_TMPDIR/test/skills/generate-reports.bash\" (a copy of the runner it then runs) resolves to the runner: with the self-improvement loop retired, that is the tree's indirect claude call site, which test/hermeticity-lint.bats anchors.",
30:    "search_dirs": ["scripts", "scripts/lib", "hooks", "hooks/lib", "test", "test/lib", "test/skills"]
```
```
Enumerating helper directories does not work — the one you forget is the hole. (`test/skills/` was: 20 suites
`load` from it, and the generator inside it holds two live `claude -p`.) Resolve the way the runtime does,
relative to the referring file.
```

**Recommendation:** Keep the change. It is a net gain in what the lint sees. Add one sentence to README §"Reference, not mention" saying that `test/skills` is also in the fallback list because a suite stages a copy of its runner under a variable-built path. Then the config and the design note agree, and a later cleanup will not remove the dir as redundant with relative resolution.

#### 3. The headless-invocation rule moved from one code builder to prose that lists its call sites

**Severity:** Informational
**Location:** `CLAUDE.md:10`
**Move:** 2 (responsibility), 8 (extension points)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Before, the rule was enforced by structure. One function, `claude_headless_flags()`, built the flags, and `test/claude-headless-flags.bats` asserted that "every flags array a claude -p expands is built by claude_headless_flags, once". Now each of the two remaining callers carries its own flags and its own `--bare`-refusing stub test (`test/lite-review-fix-drift-prompt.bats:70`, `test/generate-reports-web-grant.bats:58`), and CLAUDE.md names those two files. Research §4 chose this deliberately (Path A), and it is proportionate for two sites. Two consequences follow. A third headless caller is not caught by any test and depends on someone reading the rule. And the parenthetical list in CLAUDE.md will go stale silently. A related point: `docs/constraints.md:13` (H4's success check) still searches for `claude_headless_flags`. That half of the search can no longer match anything, which is harmless.

**Evidence:**
```
10:- A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, which drops subscription auth, and gets the least access it needs: ...
```
(excerpt truncated: the line continues with the access ladder and the JSON-envelope clause)

**Recommendation:** No change needed in this unit. If a third headless caller is added, either introduce a shared builder again or add a tree-wide `--bare` grep test at that point. Consider changing "(`scripts/lite-review.py`, `test/skills/generate-reports.bash`)" to "e.g." so the list does not read as exhaustive.

#### 4. The merged-report `**Commit:**` / `**Replication:**` header is now a contract with no machine consumer

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:616-622`; `test/skills/code-review-factcheck-replication.bats:109-120`
**Move:** 7 (coupling), data-model contract
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Gate 1h was the only code that parsed these fields. `git grep 'Replication:'` over `scripts/` and `hooks/` now finds nothing. The PR handles this honestly: the skill text now calls the fields "a contract" for a reader, not a "parsed contract", and the test keeps only the producer-side half. The data model is now enforced only on the producer side, so it can drift without any reader noticing. That is acceptable while the fields are reviewer-facing. Note it in case a future gate (for example the outcome-check port) wants to parse them again.

**Evidence:**
```
619:     the degraded path). These two are a contract, not decoration: a reader matches a
```

**Recommendation:** None for this unit. If the outcome-check port parses review headers, re-add a consumer-side test there.

#### 5. Leftover data and comment residue from the removed writer

**Severity:** Informational
**Location:** `docs/working/hypothesis-backlog.md:1-4`; `scripts/health-check.sh:482-484`
**Move:** orphan sweep
**Confidence:** Medium
**Legibility-target:** for-author

`docs/working/hypothesis-backlog.md` is tracked. Its only code readers were the deleted `si-morning-summary.sh` and `archive-working-docs.sh`, and now only `guides/cross-project-setup.md:45` (a "do not copy" list) names it. It is now a history document with no consumer. It is not dangling, because nothing reads it and fails. Separately, the Stage-1 fact-check found that the reworded health-check skip comment gives the wrong reason for skipping `.claude/worktrees/`. The deleted script's own comment (`d077d614:scripts/self-improvement.sh:503-504`) calls that dir "Claude Code ... its own .claude/worktrees/". The architectural point is that the skip's live owner is Claude Code's agent worktrees, not the retired loop. If a reader takes the comment at its word, they may remove a skip that is still needed.

**Evidence:**
```
482:    # Skip .claude/ as well as .git/: the retired self-improvement loop parked
483:    # nested git worktrees under .claude/worktrees/ (gitignored), and old
484:    # checkouts can still hold them. Those are whole second
```
```
1:# Hypothesis Backlog
```

**Recommendation:** Reword lines 482-484 so the reason is Claude Code's own agent worktrees under `.claude/worktrees/`; this is also in the fact-check. Leave the backlog file as history, or move it to `archive/` during the subtraction-pass port.

## What Looks Good

- **Clean leaf excision.** Every deleted module was a consumer, not a provider. The one shared provider it used (`skill-paths.sh`) and the libs it shared (`log-format.sh`, `preflight.sh`, `migrations.sh`, `hermetic-env.bash`) all keep live callers, and no surviving file sources a deleted path.
- **The health check's composition root stays consistent.** `check_feature_integration` was removed in all three places: its definition, its `main()` call and its bats case. The check-number header keeps a placeholder, so external references to check 11 and later stay valid.
- **Coupled fixtures were moved together.** The paste-check exclusion row for `validation-gates.md` and the fixture that deleted that guide were both moved to `pr-prep-quick-ref.md`, so the failure-path test still exercises the "stale entry" branch.
- **The real-tree anchors still pin both halves of the rule.** They cover an indirect reach (now proven not to be a direct spawn, through an explicit check rather than a bare `! grep`), a direct reach, and the green whole tree. The detector's ground-truth tie stays in place after its original subject is gone.
- **The Q-125 check pair was deleted because it depended on the removed builder**, not just bundled in. `q125-verify-check.sh:39,73` sourced `self-improvement.sh` for `claude_headless_flags`. `live-check-q125.sh` does not depend on it.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `classify_skill_path` orphaned (only caller was si-morning-summary) | Minor | `scripts/lib/skill-paths.sh:82-100` | High |
| 2 | `test/skills` added to the global `search_dirs` fallback; README design note now contradicts the config | Minor | `scripts/hermeticity/adapters/bash.json:29-30`, `README.md:65-69` | Medium |
| 3 | Headless-flags rule went from a code builder to prose that lists call sites; a third caller is unguarded | Informational | `CLAUDE.md:10` | High |
| 4 | Merged-report Commit/Replication header has no machine consumer | Informational | `skills/code-review/SKILL.md:616-622` | High |
| 5 | `hypothesis-backlog.md` has no reader; health-check skip comment names the wrong owner | Informational | `docs/working/hypothesis-backlog.md:1`, `scripts/health-check.sh:482-484` | Medium |

## Overall Assessment

The removal keeps the system's structure intact. It deletes a leaf subsystem without leaving any dangling `source`, call, health-check or install edge. The one cross-cutting abstraction it removes, the shared headless-flags builder, is replaced on purpose by per-call-site tests plus a prose rule, which is proportionate for two callers. The cleanup leaves one orphan behind, `classify_skill_path`. The most important structural point is the hermeticity change. Widening the global basename fallback with `test/skills` is the right call for coverage, and its current blast radius is only real reaches. But it now contradicts the adapter README's stated design principle, so one README sentence should reconcile them before the inconsistency confuses a later maintainer. All findings can be fixed in place. Nothing is Structural or Coupling severity.
**Legibility-target:** for-orchestrator-synthesis

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/architecture-review-2026-12-06-retire-si-removal.md, structured per the architecture-review skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: comment accuracy beyond its structural effect (the fact-check covers it); whether retiring the loop is the right product decision
- Escalate: nothing
