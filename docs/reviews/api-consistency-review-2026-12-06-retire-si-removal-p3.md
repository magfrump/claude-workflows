Commit: 36f4deee

# API Consistency Review: chore/retire-self-improvement (pass 3, final confirming pass)

**Scope:** branch diff `d077d614...HEAD` (33 deleted files, 10,764 deleted lines; HEAD 36f4deee). This pass focused on the fix commit 36f4deee, and re-checked the earlier findings against the current tree.
**Date:** 2026-12-06
**Based on:** Stage-1 code-fact-check, k=3, merged in `docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-p3.md`. Earlier API passes: `api-consistency-review-2026-12-06-retire-si-removal.md` (pass 1) and `...-final.md` (pass 2, at 30aa4603).

## Baseline Conventions

**Legibility-target:** for-orchestrator-synthesis

These are the same as in passes 1 and 2, and I re-checked them at 36f4deee.

- **Installed payload.** `devcontainer-config/install.sh` stages `scripts`, `skills`, `workflows`, `guides`, `patterns`, `hooks` and the global CLAUDE.md fresh on each install, so a deleted script disappears from `~/.claude/scripts/` at the next install.
- **Health-check numbering.** Checks are numbered by stable slot. Slot 10 is retired in place and no later check is renumbered.
- **Hermeticity adapter JSON.** Comment keys take the form `_<key>_comment` and sit just before the key they explain. The loader ignores underscore keys. `bash.json` still parses (checked with `json.load`).
- **Review report contracts.** The merged code-review report header must carry `**Commit:**` and `**Replication:**`.
- **Instruction text.** A `CLAUDE.md` rule names the files that implement it and cites log rows.

## Name-Pattern Audit

**Legibility-target:** for-author

Fix commit 36f4deee adds no new public names. It changes prose and comments only: `.shellcheckrc`, `CLAUDE.md`, `docs/decisions/log.md` row 93, `guides/cross-project-setup.md`, the adapter README and the `_search_dirs_comment` value. The table repeats the names the whole branch adds, and each is still consistent at HEAD.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `_search_dirs_comment` | config key | `_command_prefixes_comment`, `_shell_wrappers_comment`, `_stub_scan_comment` | `scripts/hermeticity/adapters/bash.json` | Consistent: matches the `_<key>_comment` form |
| `"test/skills"` (search_dirs entry) | config value | `"test"`, `"test/lib"`, `"hooks/lib"` | `scripts/hermeticity/adapters/bash.json:30` | Consistent |
| check slot 10, retired | check number | `8b` (inserted without renumbering) | `scripts/health-check.sh` | Consistent: checks 11-14 keep their numbers |
| `anchor: ...` real-tree anchor tests (3 renamed) | bats test name | the old `anchor: <subject> <predicate>` names | `test/hermeticity-lint.bats` | Consistent |
| `the merged-report header mandates the Commit and Replication fields` | bats test name | the earlier name, `...the fields Gate 1h parses` | `test/skills/code-review-factcheck-replication.bats` | Consistent |

The branch adds no CLI commands, flags, functions or event names.

## Status of earlier findings

**Legibility-target:** for-orchestrator-synthesis

| Pass | Finding | Status at 36f4deee |
|---|---|---|
| 1 | The DD Path C selector was keyed on multi-round context (Inconsistent) | Fixed in pass 2, and still fixed |
| 1 | The headless rule's envelope clause did not match its callers (Minor) | Fixed in pass 2, and still fixed |
| 1 | The `.claude/` skip reason in health-check named only the retired loop (Minor) | Fixed in pass 2, and still fixed |
| 2 | The README and `_search_dirs_comment` called `search_dirs` "only the fallback" (Minor) | Fixed in the lines the branch edits. The adjacent pre-existing lines still say "fallback". See finding 1 |
| 2 | CLAUDE.md named `lite-review.py` as a caller, but it lacks `--strict-mcp-config` (Minor) | Fixed. The rule itself now says "`scripts/lite-review.py` does not pass it yet". The gap is recorded where readers of the rule will see it, which is what pass 2 recommended |
| 2 | Removed scripts drop out of `~/.claude/scripts/`; no live caller remains (Informational) | Unchanged and still true. See finding 2 |

## Findings

#### 1. The `search_dirs` contract is now described two ways inside each of its two documenting files

**Severity:** Minor
**Location:** `scripts/hermeticity/adapters/README.md:49-53` against `:69-73`; `scripts/hermeticity/adapters/bash.json:24` against `:29`
**Move:** 3 (documentation drift in a config schema's semantics)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
README.md:50: actually do: `load helpers` in `test/skills/foo.bats` means `test/skills/helpers.bash`), then falls back to
README.md:51: the token's basename in `search_dirs` — the fallback exists because a source path is usually built from a
README.md:69: the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is searched as
README.md:70: well, by basename, for every reference (literal ones included), and its matches are added to the closure; it
bash.json:24: ... Resolution is relative to the referring file first (...), with search_dirs as the fallback for variable-built paths. ...
bash.json:29: ... The lookup is additive, not a fallback: every reference's basename is searched in every dir listed here (literal references included) ...
scripts/hermeticity-lint:593:        # (2) basename, in the search dirs
scripts/hermeticity-lint:597:        for d in cfg.get("search_dirs", []):
```

Fix 36f4deee corrected the sentences the branch had added. They now match `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-601`, read in full): step (2) runs for every token, and its matches are appended to step (1)'s. The older text did not change. In the README, the `resolve: "basename_in_dirs"` bullet still says the lint "falls back" to `search_dirs`. In bash.json, the `closure._comment` still says "search_dirs as the fallback". The lint's own docstring at `:569` says the same. A maintainer who reads either file therefore finds the `search_dirs` contract stated both ways. Stage 1 already reported this as Claim 1, Incorrect, with all three replicates agreeing. I cite it here only because it is a schema-semantics drift, not a new claim. The lint over-approximates either way, so no gate fails open.

**Recommendation:** In the same unit, change "falls back to" (README:50) and "as the fallback for variable-built paths" (bash.json:24) to the additive wording, and optionally the docstring at hermeticity-lint:569. Otherwise, accept the contradiction as pre-existing text and leave it to a follow-up.

#### 2. Removed scripts leave the installed `~/.claude/scripts/` at the next install, and no live caller remains

**Severity:** Informational
**Location:** deleted `scripts/self-improvement.sh`, `scripts/flag-removal-candidates.sh`, `scripts/archive-working-docs.sh`, `scripts/lib/{si-*,json-utils}.sh`
**Move:** 3, 6
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** These are all the hits, apart from fixtures, from a `git grep` for every deleted name at HEAD over `skills workflows guides patterns hooks global-instructions devcontainer-config scripts test AGENTS.md GEMINI.md CLAUDE.md`. Lines are trimmed.
```
guides/test-hermeticity.md:30: class behind commit 4d39475, the incident this rule exists for: a bats suite sourced `self-improvement.sh`,
scripts/hermeticity/adapters/bash.json:24:     "_comment": "4d39475 was INDIRECT: the suite sourced self-improvement.sh, which held the live `claude -p`. ...
scripts/skill-usage-report.sh:104: # (then flag-removal-candidates.sh, since retired) read as "no removal
test/hermeticity-lint.bats:466:   # fail-open, and ${#…} is pervasive (self-improvement.sh, the incident file,
test/scripts/board.bats:231: ...grep -nE -e '^[^#]*(^|[;&|( ])(claude|curl|wget|gh)( |$)' -e 'claude_headless_flags' -- "$BOARD" ...
```

The list is the same as in pass 2. There are also hits in `test/skills/divergent-design/output/*.transcript.jsonl`, which are recorded eval outputs and therefore history. Every hit is either history or a dead alternative inside a negative grep. Skills, workflows, AGENTS.md and GEMINI.md invoke no removed entry point. The CLAUDE.md headless rule's "live ones:" parenthesis lists the two `claude -p` callers in installed or tested code (`scripts/lite-review.py:170`, `test/skills/generate-reports.bash`). The only other hits are uninstalled host harnesses and archives under `runs/` and `archive/`. Callers in other repos cannot be checked from this checkout.

**Recommendation:** None for this unit.

## What Looks Good

**Legibility-target:** for-author

- **The headless rule's caller list is honest now.** "(live ones: ...)" together with "(`scripts/lite-review.py` does not pass it yet)" means the rule no longer suggests that both named callers comply. `lite-review.py:170-176` passes `--tools ""` and no `--strict-mcp-config`, which matches what the rule says.
- **The new `search_dirs` wording matches the code.** The README (:69-73) and `_search_dirs_comment` both describe the lookup as additive and applied to every reference, and that is what `_resolve_basename_in_dirs` does. They also say that each added dir widens every suite's closure.
- **Row 93's attributions are corrected.** Row 24 is credited with "a missing flag fails silently" and row 37 with "never pass `--bare`". The CLAUDE.md rule cites "log rows 24, 37", so the two now agree.
- **The `cross-project-setup.md` "do not copy" list** now names only the tracked `hypothesis-backlog.md`, and notes that the log is gitignored. A reader no longer goes looking for a file the repo does not ship.
- **Tests and lint pass at HEAD.** `bats test/hermeticity-lint.bats test/skills/code-review-factcheck-replication.bats` gives 70 ok and 0 not ok. `scripts/hermeticity-lint --root .` exits 0 with "139 test file(s) checked, no unstubbed network spawns." The orchestrator's health check passed at the same commit.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The `search_dirs` contract is stated two ways in each file. The branch's new lines say "additive", but the older adjacent lines still say "fallback" (Stage-1 Claim 1) | Minor | `adapters/README.md:50-51`, `bash.json:24` | High |
| 2 | Removed scripts leave `~/.claude/scripts/` at the next install; no live caller remains | Informational | deleted scripts | High |

## Overall Assessment

From the API-consistency angle, the branch is ready to merge. All three of pass 1's findings stay fixed. Both of pass 2's Minor items were addressed in the lines this branch owns. The headless rule now states its known gap inline, and the new `search_dirs` text matches the lint's behaviour. Health-check slot numbers, the adapter's `_<key>_comment` convention and the code-review header contract are intact, and no installed artifact calls a removed entry point. The one remaining item is that older sentences in the README and in the `closure._comment` of the same two files still call `search_dirs` "the fallback", so each file now contradicts itself. Stage 1 already reported this. It is a two-phrase fix in place, or it can be left as pre-existing text. Either way it does not affect any consumer or gate. No merge blocker.

## Goal-Alignment Note
- Success criterion (restated verbatim): An API-consistency review saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/api-consistency-review-2026-12-06-retire-si-removal-p3.md, structured per the api-consistency-reviewer skill, first line `Commit: 36f4deee`.
- Answered: yes
- Out of scope: callers of the removed scripts in repos outside this checkout (cannot be inspected here); whether `lite-review.py` needs `--strict-mcp-config` in practice (a security question that needs a live check)
- Escalate: nothing
