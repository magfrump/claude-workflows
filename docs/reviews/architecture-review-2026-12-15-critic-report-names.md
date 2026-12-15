Commit: 40b5fa1d

# Architecture Review — fix/critic-report-names (pass 2)

**Scope:** `git diff 4fc5f9ac..40b5fa1d -- . ':!docs/reviews'` (loop pass, partial scope: the pass-1 fixes only)
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check summary of `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md` (k=1 loop pass); pass-1 report `git show 435b9d65:docs/reviews/architecture-review-2026-12-15-critic-report-names.md`

**Scope check:** in scope under *Data models*. The commit changes the persisted name grammar of every code-review report: the non-loop key goes from `<date>.<branch>` to `<date>-_<branch>`, with new `.pr<N>` and `.<sha>` forms. It also adds a second trigger for the stem key, a brief's `Branch:` line. Gate code reads these names (`ownfile`, `rubric_lines`, and through `rubric_lines`, `landings.sh`), and the commit adds a test that pins gate source text.

**Trust-boundary cross-reference:** active for A2 only. The source is `docs/reviews/security-review-2026-12-15-critic-report-names.md` (Commit: `4fc5f9ac`, the base of this pass's range, so it is not stale). No finding below recommends moving a boundary.

## Pass-1 fixes checked

| Pass-1 | Rubric row | Fix in 40b5fa1d | Verdict |
|---|---|---|---|
| A1: the non-loop rubric name missed the gate's dated-rubric regex, so digest 6b (`landings.sh`) would misgroup rubrics | A1 | The key becomes `<date>-_<branch>`. Output Locations (`SKILL.md:1320-1322`) states that both key kinds keep the `-` after the date. Research doc :165 names `landings.sh` and drops "harmless". A new bats case pins the pattern. | **Fixed.** A probe calling the real `rubric_lines`, with `fp_blob` stubbed, printed `superseded docs/reviews/code-review-rubric-2026-12-15-_feat..x.md by docs/reviews/code-review-rubric-2026-12-16-_feat..x.md (not read)`, and gave the same result for `-_.pr42`. Paths print in full: `_` and `.` are in `NAMECHARS` (`dev-cycle-read.sh:208`), so `showpath` prints no `?`. The comments at `rubric-check.sh:242` and `build-loop.sh:530` still say SLUG and are filed as a gate follow-up (research :165). |
| A2: whether a review is in a build loop was inferred from prompt wording | A2 | Output Locations (`SKILL.md:1299-1300`) now keys a review to a brief when "the run's instructions name it, or its `Branch:` line names the branch under review". A bats assertion pins the phrase. | **Fixed.** dev-cycle requires a new branch name per brief (`skills/dev-cycle/SKILL.md:1086`: "a new name: `--check-branch` prints `absent`"). I found no duplicate `Branch:` line across open and closed briefs, so the lookup has one answer. See A2 for wording left behind. |
| A3: `ownfile` is a suffix match, and the test title overclaimed | A8 | Test retitled "…and the branch's non-loop key does not" (`code-review-report-names.bats:138`), with a comment at :135-137. The gap is recorded at research :166, together with a concrete tightening (refuse `-_` in the key part). | **Fixed.** |
| A4: the gate lib's header omits the new suite | C16 (deferred) | Research :168 records it for the next gate change. | Deferred as intended. Pass 2 adds a second such edge (A1 below). |
| A5: readers that take "latest by glob" assume name order is time order | A9; C15 (deferred) | The `helpers.bash:95-97` comment now reads "glob order follows the dates in the names … and the last match is taken as newest". | **Fixed** for the comment on this branch. `architecture-review` and `pr-prep.md:237` are deferred (C15, outside Paths). |

## Dependency Map

- **Rule owner:** unchanged. `skills/code-review/SKILL.md` § Output Locations (:1293-1322) is the single statement. Step 1 (:113-116), the stage steps (:506, :556, :1063, :1068) and `references/rubric.md` (:9-11) now link to it by `<key>`, which closes pass-1's fact-check claim 22 (rubric A5).
- **Edges from the skill into the gate:** before this commit, `ownfile` was the only one. Output Locations now names a second gate function as a fact the grammar relies on: `rubric_lines` in `scripts/lib/rubric-check.sh` (:1320-1322). The `-_` marker exists to fit that function's regex. The portable rule is therefore shaped by an unchanged, repo-local gate detail. That is a deliberate trade, since the brief forbids changing `scripts/`, and the research doc records it (:165).
- **Edges from the skill into dev-cycle's brief grammar:** new. The stem arm now reads a brief's column-0 `Branch:` line, which dev-cycle owns (`skills/dev-cycle/SKILL.md:1086`).
- **Contract tests (consumer side):** `code-review-report-names.bats` calls the real `ownfile` (:144-150), the same as in pass 1. The new case (:160-170) pins `rubric_lines`'s regex by **text**: it greps the regex string out of `rubric-check.sh` and matches a copy of it against test-built names.
- **Direction:** the skill depends on the gate's details, and the gate does not depend on the skill. The tests hold that coupling at the consumer side. A1 is about how well they hold it.

## Findings

#### A1. The new skill↔gate contract for the rubric pattern is pinned by copying text, not by calling the gate, and two of its three copies are unchecked

**Severity:** Minor
**Location:** `test/skills/code-review-report-names.bats:155-170`; `scripts/lib/rubric-check.sh:291`; `docs/working/research-2026-12-15-critic-report-names.md:168`
**Move:** 7 (coupling surface), 1 (dependency direction)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- `code-review-report-names.bats:161-163`: `local re='^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$' k n` / `grep -qF -- "$re" "$REPO_ROOT/scripts/lib/rubric-check.sh" \` / `|| fail "scripts/lib/rubric-check.sh no longer holds the pattern this test copies"`
- `code-review-report-names.bats:164-165`: `for k in 2026-12-15-critic-report-names "$(branch_key 2026-12-15 feat/x)" \` / `"$(branch_key 2026-12-15 main)" 2026-12-15-_.pr42 2026-12-15-_.a1b2c3d; do`
- `code-review-report-names.bats:144`: `run bash -c 'source "$1" && ownfile "$2" "$3" A' _ "$LIB" \` (the ownfile case, for contrast; it continues to :150)
- Research doc :168: `- **The gate lib's header** (\`scripts/lib/dev-cycle-read.sh:13-14\`) does not list \`test/skills/code-review-report-names.bats\`, which sources it (architecture A4); add it with the next gate change.`
- Fact-check summary, Claim 36: `Changing the skill's \`--pr\` or detached form to one the gate misses fails no test (mutations M2, M3).`

The contract that A1 of pass 1 found now has three copies: the skill's prose grammar, the test's names, and the gate's regex. The test checks two of the links. `branch_key` is held to the skill's worked examples (:97-110), and the regex string is held to the gate's text.

Two links are weak. First, the `.pr<N>` and `.<sha>` forms are test-local literals that nothing ties to the skill, which is fact-check Claim 36. Second, the gate side is held by text, not by behaviour. A behaviour-preserving edit to the gate, such as writing the date as `$DIGIT{4}` the way `dev-cycle-read.sh:224-226` does, fails a skills test. An edit that changes grouping without touching that string, such as a filter applied earlier in `rubric_lines`, passes it. The `ownfile` case shows the stronger pattern: it sources the lib and calls the real function. A probe in this review drove the real `rubric_lines` with one stub (`fp_blob() { return 3; }`) and a two-array input, and read its `superseded … by …` lines. That makes a behavioural case roughly a ten-line test, with no git fixture.

The test also adds an edge from `test/skills/` to a second gate file. `rubric-check.sh`'s header lists no suites a change must pass, and the follow-up at research :168 names only `dev-cycle-read.sh`. A gate maintainer who edits the regex would find out from a skills test failing in the health check.

**Recommendation:** Either replace the grep with a call to the real `rubric_lines` that asserts one `superseded` line per key form, or keep the text pin and pull the `.pr<N>` and detached examples from Output Locations the way `branch_key` is held. In the same research-doc bullet (:168), add `scripts/lib/rubric-check.sh` as a second gate file this suite depends on, for the next gate change.

#### A2. The stem key now also applies outside a build loop, but Step 1 and rubric.md still describe its arm as "in a build loop"

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:113-114` and `:1299-1300`; `skills/code-review/references/rubric.md:17-18`
**Move:** 3 (module boundary), 2 (responsibility)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence:
- `SKILL.md:1299-1300`: `- **For a build-loop brief**: when the review serves a brief, \`docs/working/briefs/<stem>.md\`` / `(the run's instructions name it, or its \`Branch:\` line names the branch under review), the`
- `SKILL.md:113-114`: `` `<key>` this review's key per [Output Locations](#output-locations): in a build loop, the one file `` / `named after its brief's stem; otherwise the file with the latest date among those whose name is`
- `rubric.md:17-18`: `created only when the key changes (outside a build loop, a new date or branch; a build loop's key` / `never changes). Outside a build loop, a new date mid-loop is a continuation, not`

With the `Branch:` arm, the stem key is chosen by the branch, not by who runs the review. A hand `/code-review` of a loop's branch, with an open brief naming it, therefore writes into the loop's own files and continues its rubric. That follows from "a later run with the same key continues the same review's files". Two neighbouring texts still describe the arms as in-loop versus outside-loop: Step 1's gloss and rubric.md's new-file rule. Output Locations takes precedence in both, since each says "per Output Locations" first. The cost is a reader who stops at the gloss. Such a reader runs a hand loop pass, looks for `-_<branch>` files, finds none, and falls back to full-branch scope. That costs time and loses no recall.

This arm also widens the input to the key rule that the security review labels `B2` from `docs/reviews/security-review-2026-12-15-critic-report-names.md` (Commit: `4fc5f9ac`): `[brief stem, docs/working/briefs/<stem>.md] → [key rule, SKILL.md:1299-1303]`. The brief's `Branch:` line is now a second way into that crossing. The recommendation below changes wording only and moves no boundary.

**Recommendation:** For synthesis, a wording follow-up. Gloss Step 1's arm as "for a brief's branch (the stem)" and rubric.md's as "a brief's key never changes", or leave both as they are, since Output Locations governs. Nothing blocks.

## What Looks Good

- **A1 is fixed at the right layer.** The brief forbids gate changes, so the skill's grammar moves to fit the gate's existing reader (`-_` keeps the `-` after the date). The gate is not given a second arm. The fix keeps one reader, closes the `landings.sh` misgrouping, and needs no gate review. The probe confirms the real reader groups the new key forms and prints their paths in full.
- **The discriminator still works.** `_` is outside the brief-stem alphabet (`SLUG` at `dev-cycle-read.sh:225`), so stem keys and branch keys stay disjoint after the date's `-`. Every key keeps one shape after the date, which the gate can group.
- **`--pr` gets its own namespace.** `.pr<N>` cannot be confused with a branch, because no encoded branch starts with `.`, and it stays separate from the detached-HEAD form. Head branches that repeat across forks no longer collide.
- **Citation, not restatement.** Every stage step that names a report now links Output Locations. The defining phrase is still counted once (:66-69). This makes the "one statement of the rule" claim true.
- **Gate follow-ups are consolidated.** The research doc's "For the dev cycle" section (:164-175) now lists every gate-side gap with a concrete fix: the suffix match, slug grouping, the header and comment wording. The gate team gets a ready list instead of scattered notes.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| A1 | Rubric-pattern contract pinned by grepping gate text, with `.pr<N>`/`.<sha>` literals untied to the skill; the new edge to `rubric-check.sh` is missing from the follow-up list | Minor | `test/skills/code-review-report-names.bats:155-170`; research doc :168 | High |
| A2 | `Branch:` arm makes the stem key branch-scoped; Step 1 and rubric.md still gloss it as "in a build loop" (touches `B2`) | Informational | `skills/code-review/SKILL.md:113-114`; `references/rubric.md:17-18` | Medium |

## Overall Assessment

The commit fixes what pass 1 found, and it does so structurally: the non-loop key now matches the gate's existing rubric reader, the stem key is tied to a mechanical brief signal, and the remaining gate-side gaps are written up as concrete follow-ups. No Structural or Coupling problem was introduced. The most important remaining point is how the contract with `rubric_lines` is held (A1). It is pinned by copying text, where the `ownfile` contract next to it calls the real function. It is also missing from the follow-up note that would tell a gate maintainer about the dependency. Both can be fixed in place in the test and one doc bullet, and neither blocks the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/architecture-review-2026-12-15-critic-report-names.md, structured per the architecture-review skill.
- Answered: yes
- Out of scope: 4fc5f9ac's original change, except where a pass-1 fix depends on it; the gate code changes that A1's tightening and the deferred A4/C15 items would need (`scripts/` and `workflows/` are outside the brief's Paths); security, performance and naming consistency, which belong to the other critics.
- Escalate: nothing
