Commit: 30aa4603

# API Consistency Review: chore/retire-self-improvement (final confirming pass)

**Scope:** branch diff `d077d614...HEAD` (33 deleted files, 37 modified or added, HEAD 30aa4603)
**Date:** 2026-12-06
**Based on:** the Stage-1 code-fact-check (k=3, merged; `docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-final-r{1,2,3}.md`) and the previous API pass, `docs/reviews/api-consistency-review-2026-12-06-retire-si-removal.md` (at 053c9a62)

## Baseline Conventions

These are unchanged from the previous pass, and I re-checked them at HEAD. **Legibility-target:** for-orchestrator-synthesis

- **Installed payload.** `devcontainer-config/install.sh` stages `scripts`, `skills`, `workflows`, `guides`, `patterns`, `hooks` and `global-instructions/CLAUDE.md` fresh on each install, so a deleted script disappears from `~/.claude/scripts/` at the next install. The documented installed-path callers are `lite-review.py`, `questions.sh` and `harness-feedback.py`. No deleted script was ever named by an installed path.
- **Health-check numbering.** Checks are numbered 1-14 in the header and in `# ── N.` banners. An inserted check gets a suffix rather than shifting later numbers (`8b`, `scripts/health-check.sh:605`).
- **Hermeticity adapter JSON.** Top-level comment keys take the form `_<key>_comment`, placed just before the key they explain. The loader reads `cfg.get("search_dirs", [])` and ignores underscore keys.
- **Review report contracts.** The merged code-review report header must carry bolded `**Commit:**` and `**Replication:**` fields. Replicate reports may use either the bold or the plain form.
- **Instruction text.** A `CLAUDE.md` rule names the files that implement it and cites log rows.

## Name-Pattern Audit

**Legibility-target:** for-author

Since the previous pass, fix commit 30aa4603 added no new public names. It reworded prose and comments only. The table below repeats the names the branch adds, re-verified at HEAD.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `_search_dirs_comment` | config key | `_command_prefixes_comment`, `_shell_wrappers_comment`, `_stub_scan_comment` | `scripts/hermeticity/adapters/bash.json` | Consistent: matches the `_<key>_comment` form |
| `"test/skills"` (search_dirs entry) | config value | `"test"`, `"test/lib"`, `"hooks/lib"` | `scripts/hermeticity/adapters/bash.json:30` | Consistent |
| `10. (Retired with the self-improvement loop; later checks keep their numbers.)` | check number slot | `8b` (inserted, no renumber) | `scripts/health-check.sh:60`, `:605` | Consistent: checks 11-14 keep their numbers |
| `anchor: ...` real-tree anchor tests (3 renamed) | bats test name | the old `anchor: <subject> <predicate>` names | `test/hermeticity-lint.bats` | Consistent |
| `the merged-report header mandates the Commit and Replication fields` | bats test name | the old name, `...the fields Gate 1h parses` | `test/skills/code-review-factcheck-replication.bats` | Consistent: keeps the subject and drops the retired consumer |

No CLI commands, flags, functions or event names are added.

## Findings

#### The adapter README and `_search_dirs_comment` call `search_dirs` "only the fallback", but the lint applies it to every reference

**Severity:** Minor
**Location:** `scripts/hermeticity/adapters/README.md:69-70`; `scripts/hermeticity/adapters/bash.json:29`
**Move:** 3 (documentation drift in a config schema's semantics)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
README.md:69: the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is only the fallback
README.md:70: for a path built from a variable, which cannot be resolved literally; `test/skills` joined it when the
bash.json:29: ... It is a fallback, not the rule below: resolution relative to the referring file still comes first.",
scripts/hermeticity-lint:593:        # (2) basename, in the search dirs
scripts/hermeticity-lint:597:        for d in cfg.get("search_dirs", []):
```

In `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-601`, read in full), step (2) runs for every token, including literal ones that step (1) has already resolved. Its results are appended to step (1)'s, so they add to it and do not replace it. The README's "only the fallback for a path built from a variable" is therefore wrong. The bash.json comment says "a fallback", which is looser but leans the same way. A maintainer who trusts either text will underestimate how far a new `search_dirs` entry widens every bash suite's closure. This is the same widening the comment's own `runner-contract.bash` sentence describes. The wording echoes the function's docstring (line 569, "as the fallback"), so the confusion predates this branch, but this branch restates it in the consumer-facing README. The lint only over-approximates, so no gate fails open. (Stage-1 merged verdict: Incorrect, r3.)

**Recommendation:** Reword the README text (and optionally the comment) to say that every reference's basename is also looked up in `search_dirs`, in addition to the relative lookup. Literal and variable-built paths are treated alike.

#### CLAUDE.md's headless rule names `lite-review.py` as a caller, but that caller lacks `--strict-mcp-config`

**Severity:** Minor
**Location:** `CLAUDE.md:10`; `scripts/lite-review.py:170-176`
**Move:** 3 (documentation drift), 7 (asymmetry between the two named callers)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
CLAUDE.md:10: - A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, ... `--tools` does not remove account MCP connectors, `--strict-mcp-config` does; ...
test/skills/generate-reports.bash:228:     --strict-mcp-config --restricted --safe-mode)
scripts/lite-review.py:174:                "--tools", "",
```

The rule names two callers as instances. `generate-reports.bash` passes `--strict-mcp-config --restricted --safe-mode`. `lite-review.py` passes `--tools ""` and none of those three flags, so the rule reads as though both callers already comply. The fix commit's own Notes defer this ("lite-review.py's missing --strict-mcp-config is left as a follow-up (needs a live check)"), so the gap is known but recorded only in a commit body. Stage-1 r2 also noted that the parenthesis leaves out the host harnesses under `runs/review-arms/` that call `claude -p`. Those are not installed, so that omission matters less. The envelope clause ("`is_error`, plus `subtype` where it is read") now matches both callers: `lite-review.py:216` reads both fields, and `generate-reports.bash:306` reads `is_error`. That fixes pass 1's finding 2.

**Recommendation:** Either add the flag to `lite-review.py` in a follow-up, or file the gap where it will be seen (the roadmap) rather than only in the commit Notes. Optionally, introduce the parenthesis with "e.g." so it does not read as a list of callers that comply.

#### Removed scripts leave the installed `~/.claude/scripts/` at the next install, and no live caller remains

**Severity:** Informational
**Location:** deleted `scripts/self-improvement.sh`, `scripts/flag-removal-candidates.sh`, `scripts/archive-working-docs.sh`, `scripts/lib/{si-*,json-utils}.sh`
**Move:** 3, 6
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** (a `git grep` at HEAD over `skills workflows guides patterns hooks global-instructions devcontainer-config scripts test AGENTS.md GEMINI.md` for every deleted name; these are all the live, non-fixture hits)
```
guides/test-hermeticity.md:30: class behind commit 4d39475, the incident this rule exists for: a bats suite sourced `self-improvement.sh`,
scripts/hermeticity/adapters/bash.json:24:     "_comment": "4d39475 was INDIRECT: the suite sourced self-improvement.sh, which held the live `claude -p`. ...
scripts/skill-usage-report.sh:104: # (then flag-removal-candidates.sh, since retired) read as "no removal
test/hermeticity-lint.bats:466:   # fail-open, and ${#…} is pervasive (self-improvement.sh, the incident file,
test/scripts/board.bats:231:     run grep -nE -e '^[^#]*(^|[;&|( ])(claude|curl|wget|gh)( |$)' -e 'claude_headless_flags' -- "$BOARD" ...
```

Every hit is history or a dead alternative in a negative grep. The board.bats hit and `docs/constraints.md:13` carry the dead `claude_headless_flags` alternative; pass 1 already reported them and they are still correct. Skills, workflows, AGENTS.md and GEMINI.md invoke no removed entry point. The installed global CLAUDE.md now points to `test/generate-reports.bats`, which exists and has the PATH shim it describes (`setup()`, lines 9-41). `guides/sandbox-tool-map.md` points there as well. Callers in other repos cannot be checked from this checkout.

**Recommendation:** None for this unit.

## What Looks Good

**Legibility-target:** for-author

- **Path C selector (pass 1's Inconsistent finding) is fixed.** `workflows/divergent-design.md:346` now selects Path C on "no human is present to answer (a build loop, any non-interactive run)". This matches line 341 and the three-path paragraph at line 318. Multi-round context now only gates the optional round-claim section (lines 344, 445, 459), so an installed build loop can no longer reach Path B through the old wording.
- **The `.claude/` skip reason is fixed.** `scripts/health-check.sh:482-484` now gives Claude Code's agent worktrees as the live reason and keeps the loop's `.claude/wt-*` only as history, which fixes pass 1's finding 3.
- **The `lite-review.py` docstring** now says `(is_error, subtype)`, which matches its code at line 216.
- **Health-check numbering is stable.** Slot 10 is retired in place. No test or doc outside history cites a check 10.
- **The code-review merged-report contract is preserved.** The `**Commit:**` and `**Replication:**` fields stay mandatory, and the cross-reference "step 3 of 'Merging replicate verdicts' below" resolves to an existing step (`skills/code-review/SKILL.md:589`). `test/skills/code-review-factcheck-replication.bats` passes at HEAD (18/18). This report's first-line `Commit:` follows the replicate form.
- **The hermeticity anchors are repointed, not dropped.** `scripts/hermeticity-lint --root .` exits 0 at HEAD ("139 test file(s) checked, no unstubbed network spawns").

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | README and adapter comment call `search_dirs` "only the fallback", but the lint applies it to every reference, additively | Minor | `scripts/hermeticity/adapters/README.md:69-70`, `bash.json:29` | High |
| 2 | CLAUDE.md's headless rule names `lite-review.py`, which lacks `--strict-mcp-config`; the gap is deferred only in commit Notes | Minor | `CLAUDE.md:10`, `scripts/lite-review.py:170-176` | High |
| 3 | Removed scripts leave `~/.claude/scripts/` at the next install; no live caller remains | Informational | deleted scripts | High |

## Overall Assessment

The branch now follows the repo's public-surface conventions. Pass 1's only consumer-affecting problem was the Path C selector in the installed DD workflow, which could have led a non-interactive run to `AskUserQuestion`. That is fixed, along with both of pass 1's Minor documentation drifts. Health-check numbers, the adapter key convention and the code-review header contract are all intact, and nothing installed still calls a removed entry point. The two remaining Minor items are both documentation that overstates the code: the README's "only the fallback" wording about `search_dirs`, and the CLAUDE.md headless rule naming a caller that does not yet meet it. Neither breaks a consumer or makes a gate fail open. Both can be fixed in place with a sentence each, or the second can be deferred with a roadmap entry. No merge blocker from the API-consistency angle.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/api-consistency-review-2026-12-06-retire-si-removal-final.md, structured per the api-consistency-reviewer skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: whether repos outside this checkout call the removed scripts (cannot be inspected here); whether lite-review.py needs `--strict-mcp-config` in practice (security critic; needs a live check)
- Escalate: nothing
