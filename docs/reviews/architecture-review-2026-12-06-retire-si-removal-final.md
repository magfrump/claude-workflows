Commit: 30aa4603

# Architecture Review — chore/retire-self-improvement (removal unit, final confirming pass)

**Scope:** `git diff d077d614...HEAD` (33 files deleted, 10,764 lines; 37 added or modified, most of them review artifacts; the code edits are health check, hermeticity adapter and README, tests, `.shellcheckrc`, comments in `log-usage.sh`, `lite-review.py` and `skill-usage-report.sh`)
**Date:** 2026-12-06
**Based on:** Stage-1 code fact-check, final pass, k=3 merged (`docs/reviews/code-fact-check-report-2026-12-06-retire-si-removal-final-r{1,2,3}.md`), through the orchestrator's summary; previous pass `docs/reviews/architecture-review-2026-12-06-retire-si-removal.md` (Commit: 053c9a62)
**Scope check:** in scope. A subsystem and five `scripts/lib` modules are removed (module structure). The health check's composition root loses check 10, the headless-flags builder is replaced by a prose rule, and the hermeticity lint's resolver configuration (`search_dirs`) changes (all cross-cutting).

Trust-boundary cross-reference: `docs/reviews/security-review-2026-12-06-retire-si-removal.md` (Commit: `053c9a62`, the previous pass's HEAD, not HEAD `30aa4603`, so the security review predates this diff's last commit and a boundary may be stale; that commit changed only comments and docs, so the map still fits). Finding 1 sits on its `B1` (`[test suite text (bats)] → [hermeticity-lint closure + stub scan (bash.json search_dirs)] → [gate verdict]`).
**Legibility-target:** for-orchestrator-synthesis

## Dependency Map

Nothing changed in the dependency graph since the previous pass. The last commit, 30aa4603, edits only comments, docs and the rule text. I re-ran the checks mechanically at HEAD:

- **No dangling edges.** I ran `git grep` for every deleted script name, library name, `claude_headless_flags`, `q125-verify-check`, `validation-gates.md`, `flag-removal-candidates` and `archive-working-docs`. The search covered `scripts hooks test skills workflows guides devcontainer-config profiles install.sh *.json global-instructions patterns commands .gitignore`. It finds only history: comments at `bash.json:24`, `guides/test-hermeticity.md:30`, `skill-usage-report.sh:104` and `test/hermeticity-lint.bats:466`; the `board.bats:231` negative assertion; recorded transcripts under `test/skills/*/output/`; and one stale `.gitignore` comment (finding 3). No `source`, call, health-check `main()` entry or install wiring points at a deleted path.
- **Health-check composition root.** `check_feature_integration` is gone from the definition, from `main()` and from its bats case. The header keeps the slot 10 placeholder, so check 11 and later keep their numbers.
- **Surviving shared libs.** `log-format.sh` (used by the health check), `preflight.sh` (`skill-usage-report.sh`), `skill-paths.sh` (the hook, the health check, the usage report and install), `migrations.sh` and `test/lib/hermetic-env.bash` all keep live callers. The caller lists in the comments at `hooks/log-usage.sh:17` and `test/scripts/skill-paths.bats:4-5` now match.
- **Hermeticity lint.** `scripts/hermeticity-lint` (the engine) reads `adapters/bash.json` (configuration). The only change is one more `search_dirs` entry. The engine code is unchanged, so the direction stays config → engine. The whole-tree lint exits 0 at HEAD ("139 test file(s) checked, no unstubbed network spawns").

The removal deletes a top-of-graph consumer and inverts no edge.

## Findings

#### 1. The adapter docs describe `search_dirs` as narrower than the resolver applies it

**Severity:** Minor
**Location:** `scripts/hermeticity/adapters/README.md:69-72`; `scripts/hermeticity/adapters/bash.json:29`; engine docstring `scripts/hermeticity-lint:569-570` (pre-existing, unchanged)
**Move:** 3 (module boundary), 7 (coupling)
**Confidence:** High
**Legibility-target:** for-author

Pass 1 fixed the previous pass's finding 2 by adding a README sentence. That sentence says `search_dirs` "is only the fallback for a path built from a variable". The resolver does not work that way. In `_resolve_basename_in_dirs` (`scripts/hermeticity-lint:561-602`), step (2) runs for every token, literal paths included, and adds every basename match in every search dir to whatever step (1) found. The fact-check (r3) reports the same mismatch. Architecturally, this means the config's effective reach is wider than its documented contract. Adding `test/skills` means a literal `load helpers` or `source x/eval-helpers.bash` in any suite, in any directory, also pulls the same-named file from `test/skills/` into that suite's closure. A maintainer who reads the README and adds a dir would expect only variable-built paths to be affected.

The blast radius today is only real reaches. I searched for a `load`, `source` or `.` of any of the six `test/skills/*.bash` basenames from outside `test/skills/`. The hits are `generate-reports.bats` (`malformed-transcripts`, `runner-contract`, all real) and `scripts/run-tests.sh:326` (not a suite). The `B1` boundary is not moved, because this is a documentation fix and not a structural one. The README sentence is correct in the part that matters: relative resolution comes first.

**Evidence:**
```
69:the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is only the fallback
70:for a path built from a variable, which cannot be resolved literally; `test/skills` joined it when the
```
(excerpt truncated: the sentence continues to line 72 with the generate-reports `GEN=` reason)
```
        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
```
(`scripts/hermeticity-lint:593-597`; the excerpt is truncated: the loop appends each `root / d / (base + ext)` that is a file, then returns `out` at line 602.)

**Recommendation:** Reword README line 69 and the end of `_search_dirs_comment` along these lines: "`search_dirs` is also searched by basename for every reference, additively; that is what makes a variable-built path resolvable." Make the same edit to the docstring at `hermeticity-lint:569-570` if it is in reach. The docstring is an engine file, so that edit may carry the enforcement-file trailer cost; the README and JSON comment alone are enough for this unit.

#### 2. `classify_skill_path` stays orphaned (carried from the previous pass, deferred)

**Severity:** Minor
**Location:** `scripts/lib/skill-paths.sh:86-101`
**Move:** orphan sweep
**Confidence:** High
**Legibility-target:** for-author

This is unchanged. The only live callers are its own tests (`test/scripts/skill-paths.bats:88-124`). The rubric records it as C4 "Deferred", and the research doc lists it at line 167. Nothing depends on it, so it is not dangling. It is a public function that the library's remaining consumers (the hook, the health check, the usage report) never call. I raise it here only so the final pass shows it is still open by choice and was not missed.

**Evidence:**
```
86:classify_skill_path() {
```

**Recommendation:** Keep the deferral, and point the subtraction-pass port brief at it (delete it, or reuse it there).

#### 3. `.gitignore` keeps patterns and a present-tense comment for files only the retired loop wrote

**Severity:** Informational
**Location:** `.gitignore:15-19`
**Move:** orphan sweep (data written only by the removed loop)
**Confidence:** Medium
**Legibility-target:** for-author

Line 19 still says "`scripts/self-improvement.sh` writes it" about `docs/working/reviews/round-*/`, and lines 15-16 ignore `docs/working/archive/` as "Process artifacts from self-improvement rounds". The writers of both are deleted (`self-improvement.sh`, `archive-working-docs.sh`). A `git grep` for `docs/working/archive`, `reviews/round-` and `feature-ideas-round` over `scripts hooks skills workflows test` now finds no writer or reader except prose at `workflows/divergent-design.md:611`. This is not dangling, because an unused ignore pattern consumes nothing and costs nothing. The patterns should stay, because old checkouts may still hold those local files. Only the comment is now wrong in tense.

**Evidence:**
```
18:# Self-improvement code-review rubric archive: a local-only calibration corpus
19:# (Q-036). scripts/self-improvement.sh writes it; it is never committed.
```

**Recommendation:** Optionally change line 19 to "the retired self-improvement loop wrote it". This is not a merge blocker.

#### 4. Headless-flags rule is prose with an illustrative caller list (carried, informational)

**Severity:** Informational
**Location:** `CLAUDE.md:10`
**Move:** 2, 8
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

The previous pass's finding 3 still applies. Pass 1 expanded the rule's ladder (the MCP-connector clause, the settings/hooks clause and the Bash-as-write-tool clause). The parenthesis still names two callers as if the list were complete. The fact-check (r1, r2) adds that `scripts/lite-review.py` itself lacks `--strict-mcp-config`, which the commit body defers as a follow-up, and that `runs/review-arms/` host harnesses also call `claude -p`. So the list is neither exhaustive nor all-compliant. That is a correctness and wording matter for the other critics. The structural point remains that no code guards a third caller.

**Evidence:**
```
- A headless `claude -p` call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) never passes `--bare`, which drops subscription auth, and gets the least access it needs:
```
(excerpt truncated: the line continues with the access ladder, the MCP and settings clauses, and the JSON-envelope clause)

**Recommendation:** None for this unit beyond the "e.g." wording already suggested. Re-add a shared builder or a tree-wide `--bare` grep test when a third in-repo caller appears.

## What Looks Good

- **The excision is clean at HEAD.** Every deleted module was a consumer. The mechanical grep finds no live reference to a deleted script, library or function.
- **Pass 1 fixed the comment drift without touching structure.** The health-check `.claude/` skip now names its live owner (Claude Code's agent worktrees), so the skip will not be removed by mistake. The skill-paths caller lists are accurate. The `lite-review.py` envelope comment matches the code (`is_error`, `subtype`).
- **The hermeticity change keeps the engine/config boundary.** Only `bash.json` data changed, and the engine is untouched. The JSON comment now names the side effect: `runner-contract.bash` enters every eval suite's closure through `eval-helpers.bash`'s variable-built source. The anchors pin an indirect reach, with an explicit check that it is not direct, plus a direct reach and the green whole tree. The fact-check confirms that the indirect anchor fails without `test/skills`.
- **Composition-root numbering is stable.** The check 10 placeholder keeps outside references to checks 11 and later valid.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Adapter README and JSON comment say `search_dirs` is only a variable-path fallback; the resolver applies it to every reference by basename, additively (on `B1`) | Minor | `scripts/hermeticity/adapters/README.md:69-72`, `bash.json:29` | High |
| 2 | `classify_skill_path` still has no production caller (deferred as C4) | Minor | `scripts/lib/skill-paths.sh:86` | High |
| 3 | `.gitignore` comment says the deleted loop "writes" an ignored dir | Informational | `.gitignore:15-19` | Medium |
| 4 | Headless rule's caller list reads as exhaustive; no code guards a third caller | Informational | `CLAUDE.md:10` | High |

## Overall Assessment

The branch keeps the system's structure intact. The subsystem is removed as a leaf, and no `source`, call, health-check or install edge still points at a deleted path. The orphan left behind (`classify_skill_path`) is known and deferred on purpose, and the loop-only data files have no remaining consumer that could break. The hermeticity adapter change keeps the lint's module boundary sane: it is a config-only addition, its reach today is only real, and the anchors that prove it are in place. The one thing left to fix is that pass 1's README reconciliation describes `search_dirs` as narrower than the engine applies it. That is a one-sentence doc fix and does not need a restructure. Nothing is Structural or Coupling severity, and nothing blocks the merge from an architecture standpoint.
**Legibility-target:** for-orchestrator-synthesis

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-06-retire-self-improvement-removal/docs/reviews/architecture-review-2026-12-06-retire-si-removal-final.md, structured per the architecture-review skill, with a `Commit: <HEAD short sha>` first line.
- Answered: yes
- Out of scope: comment and rule accuracy beyond its structural effect (the fact-check covers it); whether `lite-review.py` should add `--strict-mcp-config` (security)
- Escalate: nothing
