Commit: 053c9a62

# API Consistency Review — chore/retire-self-improvement

**Scope:** branch diff `d077d614...HEAD` (33 deleted files, 28 modified/added)
**Date:** 2026-12-06
**Based on:** Stage-1 code-fact-check (k=1, 36 claims), `docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal.md`

## Baseline Conventions

Public surfaces this repo exposes, and their observed conventions:

- **Installed payload.** `devcontainer-config/install.sh:146` stages `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` fresh from the commit on every install, so `~/.claude/scripts/` mirrors `scripts/` exactly: a deleted script disappears from every project's `~/.claude/scripts/` at the next install. Documented installed-path callers are `~/.claude/scripts/lite-review.py`, `questions.sh` and `harness-feedback.py` (install.sh:139-140, global CLAUDE.md); none of the deleted scripts was ever named by an installed path.
- **Health-check numbering.** Checks are numbered 1-14 in the header (`scripts/health-check.sh:48-64`) and in `# ── N.` section banners; one precedent for non-renumbering edits exists (`8b`, line 605, an inserted check given a suffix rather than shifting later numbers). Tests and docs cite checks by number (`gate 11`..`gate 14` in `test/scripts/health-check.bats`).
- **Hermeticity adapter JSON.** Comment keys are `_comment` inside a nested object (`closure._comment`, `stub_rules[]._comment`) and `_<key>_comment` placed directly before the key they explain at the top level (`_command_prefixes_comment`, `_shell_wrappers_comment`, `_stub_scan_comment` in `scripts/hermeticity/adapters/bash.json`). The loader (`scripts/hermeticity-lint:597`, `:622`) reads only `cfg.get("search_dirs", [])`; underscore keys are ignored. Basename fallback appends **every** match across `search_dirs` (no first-match), so adding a dir only widens the closure.
- **Review report contracts.** The code-review skill's merged-report header carries bolded `**Commit:**` and `**Replication:**` fields; replicate reports accept either bolded or plain `Commit:`.
- **Instruction text.** `CLAUDE.md` rules name the file that implements each rule and cite log rows; `AGENTS.md`/`GEMINI.md` do not carry the headless-call rule (grep finds none), so the CLAUDE.md edit has no sibling to sync.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `_search_dirs_comment` | config key | `_command_prefixes_comment`, `_shell_wrappers_comment`, `_stub_scan_comment` | `scripts/hermeticity/adapters/bash.json:14,20,33` | Consistent — `_<key>_comment` shape; needed because `closure` already holds a `_comment` |
| `"test/skills"` (search_dirs entry) | config value | `"test"`, `"test/lib"`, `"hooks/lib"` | `scripts/hermeticity/adapters/bash.json:30` | Consistent — repo-relative dir, same form as siblings |
| `10. (Retired with the self-improvement loop; later checks keep their numbers.)` | check number slot | `8b` (inserted without renumbering) | `scripts/health-check.sh:605` | Consistent — numbers stay stable for `gate 11..14` citers; no precedent for a retired slot, but it follows the no-renumber grain |
| `anchor: the closure of generate-reports.bats reaches generate-reports.bash, a claude call site` | bats test name | `anchor: ... is still seen as a claude call site` (old names) | `test/hermeticity-lint.bats` (real-tree anchors section) | Consistent — same `anchor: <subject> <predicate>` shape |
| `anchor: lite-review-fix-drift-prompt.bats is still seen as a claude call site` | bats test name | same | same | Consistent |
| `anchor: the generate-reports suites' stubs are recognized, so the tree is green` | bats test name | `anchor: round-log-functions.bats's stub is recognized, so the tree is green` | same | Consistent |
| `the merged-report header mandates the Commit and Replication fields` | bats test name | `the merged-report header mandates the fields Gate 1h parses` | `test/skills/code-review-factcheck-replication.bats:109` | Consistent — rename keeps the subject, drops the retired consumer |

No new CLI commands, flags, functions or event names are introduced. All other changes are removals and rewordings.

## Findings

#### Path C's selector now names a context that no longer exists

**Severity:** Inconsistent
**Location:** `workflows/divergent-design.md:341-346`, `:445`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
341: **Path C — tradeoff unclear, no human present (a build loop / any non-interactive overnight run).** Do **not** call `AskUserQuestion`;
346: The live prompt is reserved for Path B. The trigger that selects Path C over Path B is the same multi-round context that gates the step-5 `## Hypothesis: this round's claim` section.
445: - **Round claim** *(optional — only when DD is invoked within a multi-round generation/picker context, such as the retired self-improvement loop, ...
```

This workflow is installed into every project's `~/.claude/workflows/`, and build loops and `/away` runs are its non-interactive consumers. Line 341 defines Path C by "no human present (a build loop ...)", but line 346 defines the selector as "the same multi-round context", and line 445 now gives the only example of that context as the retired loop. Before the diff both lines said "SI loop", so they agreed; removing "SI loop" from 346 but keeping "multi-round" left two different selectors. An agent in a build loop that reads 346 literally finds no multi-round context, picks Path B and calls `AskUserQuestion`, which hangs a non-interactive run: the exact failure Path C exists to prevent. (Matches the Stage-1 Incorrect verdict on `workflows/divergent-design.md:346`.)

**Recommendation:** Make 346 select Path C on "no human present (non-interactive run)", matching 341 and line 318's wording. Keep "multi-round context" only as the gate for the optional round-claim section.

#### CLAUDE.md's envelope rule disagrees with the two callers it names

**Severity:** Minor
**Location:** `CLAUDE.md:10`; `scripts/lite-review.py:38`; `test/skills/generate-reports.bash:303-307`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
CLAUDE.md:10: A call that asks for JSON output is judged by its envelope (`is_error`, `subtype`), not its exit code (log rows 24, 37).
scripts/lite-review.py:38: - Success is judged from the JSON envelope (is_error, num_turns), not the
test/skills/generate-reports.bash:306:         | if . == null then "none" elif .is_error == true then "error" else "ok" end' \
```

The rule changed its field pair from (`is_error`, `num_turns`) to (`is_error`, `subtype`) but kept its citations. `lite-review.py`'s code checks `is_error` and `subtype` (line 216), so the rule matches that code, but its own docstring still says `num_turns`. `generate-reports.bash` checks `is_error` only. A reader who follows the rule to either named file finds a different field set. (Stage-1: Mostly Accurate on CLAUDE.md:10.)

**Recommendation:** Fix `lite-review.py:38` to say `subtype`. Either add a `subtype` check to `generate-reports.bash` or word the rule as "at least `is_error`; `subtype` where the mode emits it".

#### health-check's `.claude/` skip comment now gives a wrong reason for live behaviour

**Severity:** Minor
**Location:** `scripts/health-check.sh:482-484`
**Move:** 3 (documentation drift)
**Confidence:** Medium (relies on Stage-1's history trace)
**Legibility-target:** for-author

**Evidence:**
```
482:     # Skip .claude/ as well as .git/: the retired self-improvement loop parked
483:     # nested git worktrees under .claude/worktrees/ (gitignored), and old
484:     # checkouts can still hold them. Those are whole second
```

The comment now ties check 6's `.claude/` exclusion to a retired producer. Per Stage-1, `.claude/worktrees/` is Claude Code's own agent-worktree dir, which is the live reason for the skip. Because the comment frames the skip as legacy, a later subtraction pass may remove a behaviour that is still needed.

**Recommendation:** Name Claude Code's agent worktrees as the reason, and keep the loop as history at most.

#### Removed scripts vanish from the installed `~/.claude/scripts/` with no notice

**Severity:** Informational
**Location:** `devcontainer-config/install.sh:146`; deleted `scripts/self-improvement.sh`, `scripts/flag-removal-candidates.sh`, `scripts/archive-working-docs.sh`, `scripts/lib/{si-*,json-utils}.sh`
**Move:** 3, 6 (versioning)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
146: CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)
```

Because `scripts` is staged wholesale and fresh, the next install removes these entry points from every project's `~/.claude/scripts/`. A search of `skills/`, `workflows/`, `guides/`, `patterns/`, `hooks/`, `global-instructions/`, `devcontainer-config/`, `AGENTS.md` and `GEMINI.md` finds no live caller of any removed path. The remaining hits are history comments (`guides/test-hermeticity.md:30`, `bash.json:24`, `hooks/guard-trusted-writes.py:262-263`, `link-claude-home.sh:26`, `.gitignore:19`). Nothing tracked from another repo can be checked from here, and the repo has no deprecation convention for scripts. The loop has been dormant since June 2026, so the risk is low. Decision-log row 93 is the change record.

**Recommendation:** None required. Optionally mention the removal in the next install's release note so an owner cron or another repo that called them fails knowingly.

#### Two guards now check for a name that can no longer exist

**Severity:** Informational
**Location:** `docs/constraints.md:13`; `test/scripts/board.bats:231`
**Move:** 3 (test drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
docs/constraints.md:13: success: `rg -n -e '^[^#]*claude -p' -e '^[^#]*claude_headless_flags' -- scripts/build-loop.sh ...
test/scripts/board.bats:231:     run grep -nE -e '^[^#]*(^|[;&|( ])(claude|curl|wget|gh)( |$)' -e 'claude_headless_flags' -- "$BOARD" ...
```

`claude_headless_flags` no longer exists anywhere, so the second alternative in each check can never match. Both checks stay correct, because the `claude -p` / `claude` alternative still carries them, but they now pin a removed API. The research doc left both alone on purpose (constraints.md is the owner's file).

**Recommendation:** None for this unit. Drop the dead alternative the next time either file is edited.

#### Adding `test/skills` widens every bash suite's basename fallback

**Severity:** Informational
**Location:** `scripts/hermeticity/adapters/bash.json:29-30`
**Move:** 6 (behaviour change in a config schema)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
30:     "search_dirs": ["scripts", "scripts/lib", "hooks", "hooks/lib", "test", "test/lib", "test/skills"]
```

`_resolve_basename_in_dirs` (`scripts/hermeticity-lint:569-602`) appends every basename hit, so a token such as `helpers` or `runner` in any suite now also pulls `test/skills/helpers.bash` into that suite's closure. That direction is safe: the lint over-approximates, and a false positive is one annotation, per the adapters README. The README's "Reference, not mention" section argues against enumerating helper dirs, but this addition only targets a variable-built path (`$TEST_TMPDIR/...`) that the relative-first rule cannot reach, and the `_search_dirs_comment` says so. Stage-1 verified the whole-tree lint stays green. None of the 50+ `.bash` files under `test/skills/` shares a basename with a file in the other search dirs.

**Recommendation:** None.

## What Looks Good

- **Stable health-check numbering.** Check 10 is retired in place rather than renumbering 11-14, so `gate 11`..`gate 14` test names and doc citations stay valid. This matches the `8b` no-renumber precedent.
- **`_search_dirs_comment`** follows the adapter's `_<key>_comment` convention and documents why the dir exists, so a later reader does not prune it.
- **Code-review merged-report contract.** It is preserved: the `**Commit:**` / `**Replication:**` fields stay mandatory (SKILL.md:616-622), the replicate-report cross-reference now points to an existing in-file anchor (step 3 of "Merging replicate verdicts", line 589), and the bats case still pins the field vocabulary. No script in `scripts/`, `hooks/`, `workflows/` or `skills/` parses these fields any more, and the reworded text says "a reader" rather than claiming a parser, which is accurate.
- **Repointed installed instruction pointers.** In `global-instructions/CLAUDE.md` and `guides/sandbox-tool-map.md`, they now name `test/generate-reports.bats`, which exists and has the described PATH-shim pattern (`mkdir -p ... "$TEST_TMPDIR/bin"`, `cat > "$TEST_TMPDIR/bin/claude"`, `PATH="$TEST_TMPDIR/bin:$PATH"`, lines 11, 25, 41).
- **Hermeticity anchors.** They are repointed rather than dropped. The indirect anchor asserts the spawn on the runner's line and fails explicitly if the suite's own line spawns, avoiding a bare `! grep`.
- **No dangling installed references.** No skill, workflow, hook, guide, pattern, AGENTS.md, GEMINI.md or install.sh line still invokes a removed entry point.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Path C selector names a context that no longer exists (build loop may pick Path B and hang) | Inconsistent | `workflows/divergent-design.md:341-346` | High |
| 2 | CLAUDE.md envelope fields disagree with lite-review.py docstring and generate-reports.bash | Minor | `CLAUDE.md:10`, `scripts/lite-review.py:38`, `test/skills/generate-reports.bash:306` | High |
| 3 | `.claude/` skip comment gives a retired producer as the reason for live behaviour | Minor | `scripts/health-check.sh:482-484` | Medium |
| 4 | Removed scripts leave `~/.claude/scripts/` at next install; no live caller found | Informational | `devcontainer-config/install.sh:146` | High |
| 5 | Two guards check for the removed `claude_headless_flags` name | Informational | `docs/constraints.md:13`, `test/scripts/board.bats:231` | High |
| 6 | `test/skills` widens the basename fallback (safe direction) | Informational | `scripts/hermeticity/adapters/bash.json:30` | High |

## Overall Assessment

The removal is consistent with the repo's public-surface conventions. Installed entry points are deleted cleanly with no live caller left behind, health-check numbers stay stable, the adapter's new key follows its naming grain, and the code-review header contract is kept with an accurate cross-reference. The one consumer-affecting problem is in the installed DD workflow. Dropping "SI loop" from line 346 while keeping "multi-round" leaves Path C's selector pointing at a context that no longer exists, so a non-interactive build loop could take the prompting Path B. It is a one-line fix in place. The two Minor items are documentation drift in comments and instruction text. Fix them in place; no survey of conventions is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/api-consistency-review-2026-12-06-retire-si-removal.md, structured per the api-consistency-reviewer skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: security of the hermeticity widening (security critic); whether any repo outside this checkout calls the removed scripts (not inspectable here)
- Escalate: nothing
