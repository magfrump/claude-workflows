Commit: 8f66744b

# API Consistency Review — fix/fact-check-report-names (final confirming pass, full branch)

**Scope:** `git diff main...HEAD` (cdecb6a6, 2e0e581a, 8f66744b); consumers checked across skills/, workflows/, patterns/, scripts/, hooks/, test/, guides/
**Date:** 2026-12-14
**Based on:** docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r{1,2,3}.md (final pass, k=3)
**Public surface:** the file-name contract of code-review's fact-check artifacts under `docs/reviews/`

## Baseline Conventions

- **Rubric name (the model this PR copies):** `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`, slug = branch with `/` replaced by `-` (`skills/code-review/references/rubric.md:9-11`, `skills/code-review/SKILL.md:113`). In-place update within a loop; a new date or branch means a new file (rubric.md:14-16, SKILL.md:1336-1340).
- **Replicate suffix last:** the repo already writes `<kind>-<date>-<slug>-rN.md` by hand: 115 `code-fact-check-report-DATE-SLUG-rN.md`, plus `security-review-`, `architecture-review-`, `performance-review-`, `api-consistency-review-DATE-SLUG-rN.md` (3-4 each) in `docs/reviews/`. The minority form `code-fact-check-report-final-r1-DATE-SLUG.md` has 5 files.
- **Submitted-claims:** 9 existing `code-fact-check-submitted-claims-DATE-SLUG.md` files; the prefix-then-date form is established.
- **Provenance:** every review artifact opens with `Commit: <sha>`; consumers match replicates by `Commit:` not glob (SKILL.md:506-510, rubric.md:319-323).
- **Orchestrator owns sub-skill paths:** `skills/code-fact-check/SKILL.md:480-481` ("When run via an orchestrator, the orchestrator specifies the output path"). draft-review uses the same pattern with `fact-check-report-<i>.md` (skills/draft-review/SKILL.md:179-181).
- **Gate code reads none of these names:** `scripts/lib/rubric-check.sh:289-291` reads only `code-review-rubric` names. `scripts/lib/dev-cycle-read.sh:1047-1054` (`ownfile`) classes any added `docs/reviews/NAME-STEM.md` generically.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `code-fact-check-report-<date>-<branch-slug>.md` (merged) | artifact path | `code-review-rubric-<date>-<branch-slug>.md`; hand-named `code-fact-check-report-2026-10-12-u3b2-final.md` | `skills/code-review/references/rubric.md:9`; `docs/reviews/code-fact-check-report-2026-*.md` | Consistent. Same `<kind>-<date>-<slug>` shape and same slug rule as the rubric |
| `code-fact-check-report-<date>-<branch-slug>-r1.md` … `-r3.md` | artifact path | `code-fact-check-report-2026-10-12-u3b2-final-r1.md`; `security-review-DATE-SLUG-rN.md` | `docs/reviews/*-rN.md` (115 fact-check, ~14 critic) | Consistent with the majority suffix-last form. The suffix can collide with a slug that ends `-rN` (Finding 1) |
| `code-fact-check-submitted-claims-<date>-<branch-slug>.md` | artifact path | `code-fact-check-submitted-claims-2026-12-09-counts-refusal.md`, `…-2026-12-06-gate-pin-filter-final.md` | `docs/reviews/code-fact-check-submitted-claims-2026-*.md` | Consistent |
| "Fact-check reports are named per review" rule (SKILL.md:1285-1294) | contract prose | rubric continuation rule | `skills/code-review/references/rubric.md:14-16`; `SKILL.md:1336-1340` | Consistent. Same in-place / new-date-new-file semantics. One overclaim (Finding 1) |
| bats test `no fact-check report is saved under a fixed, per-repo name` | test | `replicates write per-replicate report paths…` | `test/skills/code-review-factcheck-replication.bats:52-60` | Consistent. Uses `grep -F` on the literal placeholders, like the neighbouring test |

## Findings

#### 1. Exact replicate names can still name another branch's merged report. The guard can delete it, and the prose says it can't

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:500-510` (stale-replicate guard), `skills/code-review/SKILL.md:1292-1294` (Output Locations rule)
**Move:** 3 (consumer contract), 7 (asymmetry: merged vs replicate namespace)
**Confidence:** High (fact-check final pass: Mostly Accurate, 3/3 replicates)
**Legibility-target:** the orchestrator running Stage 1 step 4's guard. It reads only these lines before deleting files.

Precedent: suffix-last `-rN` replicate names used in `docs/reviews/code-fact-check-report-*-r[1-3].md`

Evidence (verbatim):
- SKILL.md:501-504: "delete or overwrite any existing replicate of this review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>-r1.md`, `-r2.md` or `-r3.md` (those three names exactly, never a `-r*` glob: another branch's slug can begin with this one's followed by `-r`, as `fix-foo-retry` does `fix-foo`)"
- SKILL.md:1293-1294: "a new date or branch means new files, and a review never renames, moves or deletes another review's reports."

Using exact names fixes the glob case (`fix-foo-retry`), but it doesn't remove every collision. On the same date, branch `fix/foo-r1`'s merged report `code-fact-check-report-<date>-fix-foo-r1.md` has the same name as branch `fix/foo`'s replicate r1. When `fix/foo` runs a k=3 pass, the guard finds that file. Its `Commit:` line doesn't match HEAD, so the guard deletes it. If the guard doesn't delete it, step 4 overwrites it. Either way, the "never … deletes another review's reports" sentence is false for this pair. Commit cdecb6a6's message "so no review deletes or reads another's" is false in the same way (fact-check final pass, Incorrect 3/3; that commit can't be changed). Branch names ending `-r1`…`-r3` are rare, and this needs two reviews on the same date in one checkout or merge. Consumers who read only the rule paragraph will still assume the namespace is collision-free.

**Recommendation:** Name the remaining collision in the paragraph at 1292-1294. For example: "barring a branch slug that ends `-r1`…`-r3`, whose merged report shares a name with another branch's replicate". Or make the guard skip any file whose header carries the merged report's `**Replication:**` field (SKILL.md:451, 546). Only merged reports write that field, so the guard would never delete a merged report.

#### 2. Critic reports in the same tree keep date-only names

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1272-1279`
**Move:** 2 (naming against the grain), 7
**Confidence:** High
**Legibility-target:** whoever writes the critic-report naming follow-up (rubric C2, deferred). This branch doesn't need to change.

Precedent: per-review `<kind>-<date>-<branch-slug>.md` used in `docs/reviews/security-review-2026-12-14-fix-fact-check-report-names.md`, `docs/reviews/api-consistency-review-2026-12-14-fix-fact-check-report-names.md`, `skills/code-review/references/rubric.md:9`

Evidence (verbatim):
- SKILL.md:1272: "├── security-review-<date>.md"
- SKILL.md:1290-1291: "Fixed names let parallel reviews of different branches overwrite one another's reports; per-review names keep each review's record."

Two parallel reviews on the same date still collide on the critic reports, for the reason the new paragraph gives for the fact-check reports. The orchestrator already names critic reports per review in practice, including this branch's own reports, so the tree describes an older contract than the one in use. The name predates this branch, and the pass-1 rubric deferred it (C2). It is recorded here only so the asymmetry stays visible.

**Recommendation:** None for this branch. Make the C2 follow-up extend the tree and the paragraph to the critic reports.

#### 3. Standalone code-fact-check keeps the fixed name, so the two skills now differ

**Severity:** Informational
**Location:** `skills/code-fact-check/SKILL.md:477`; `docs/decisions/001-code-fact-checking.md:51`; `test/skills/code-fact-check/eval-criteria.md:64`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** the owner, who answers the research doc's question (pass-1 rubric C4)

No existing precedent in `skills/*/SKILL.md` Output-location sections (rg `docs/reviews/.*-report` across skills/: no other skill has an orchestrated name that differs from its standalone name except draft-review's ensemble `-<i>` form)

Evidence (verbatim): skills/code-fact-check/SKILL.md:477: "When run standalone, save your report as `docs/reviews/code-fact-check-report.md`"

This is deliberate. Editing that skill stales its 20 recorded eval reports, and line 480's "When run via an orchestrator, the orchestrator specifies the output path" means code-review's names apply when it orchestrates. No code-review consumer still reads the fixed name. The new bats test (`replication.bats:68-81`) checks skills/code-review, workflows and patterns, and a rg over scripts/, hooks/ and guides/ found no reader. Severity was already Informational before the downgrade, so it stays at the floor. The legacy fixed-name files (`docs/reviews/code-fact-check-report.md`, `-r1.md`, `code-fact-check-submitted-claims.md`) remain, as brief item 6 requires.

**Recommendation:** None for this branch. Settle it through the research doc's question.

#### 4. The build-loop own-review rule never matches a `-rN` replicate

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1047-1054` (read only; gate code is outside this brief)
**Move:** 3
**Confidence:** Medium
**Legibility-target:** a future dev-cycle author deciding whether a self-merge loop's k=3 review can land without a review entry

No existing precedent in `scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh` (neither mentions replicate suffixes)

Evidence (verbatim): dev-cycle-read.sh:1053: `[[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]`

`ownfile` counts an added `NAME-STEM.md` as the brief's own review. `<kind>-<date>-<slug>-rN.md` ends in `-rN.md`, so it never matches. The merged report can match, but only when the review's `<date>-<branch-slug>` equals the brief stem. This is not a regression: the old fixed names never matched either, and modified files never count. The new names still don't fit the gate's own-file shape, so the floor still refuses ("review") a self-merge that adds replicates.

**Recommendation:** None here. If self-merge loops should land their own k=3 replicates, widen the gate's own-file rule in its own unit.

## What Looks Good

- Every stage step that writes or reads a fact-check report uses the same placeholder name: Stage 1 loop-pass (SKILL.md:450-451), replicate save (495-496), guard (501-503), merge (553), Stage 2.5 save and append (1055, 1060), Output Locations tree (1267-1271), rubric rule 4 (rubric.md:320-321). The fact-check verified this.
- `<date>` and `<branch-slug>` are defined once by pointing at the rubric's definition (SKILL.md:1286-1289 → rubric.md:9-11), not restated.
- The guard now lists three exact names and states the `-r*` glob hazard with a concrete example. It also says what to do with files under any other name (never delete, overwrite or read them).
- The names match the repo's majority hand-written form (suffix-last `-rN`, 115 files) and the existing submitted-claims form. No new convention is invented.
- Backward compatibility: old fixed-name files are left in place, and no script, hook or gate reads them.
- The new test checks the right thing. `grep -F` on literal placeholders plus a negative regex over three directories fails on base and passes at HEAD. It ran at HEAD here: 19/19 ok.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Exact replicate names can still name another branch's merged report; guard can delete it; "never deletes" overclaims | Minor | `skills/code-review/SKILL.md:500-510, 1292-1294` | High |
| 2 | Critic reports in the same tree keep date-only names (deferred C2) | Informational | `skills/code-review/SKILL.md:1272-1279` | High |
| 3 | Standalone code-fact-check keeps the fixed name (deferred C4) | Informational | `skills/code-fact-check/SKILL.md:477` | High |
| 4 | The gate's own-review rule never matches a `-rN` replicate (not a regression) | Informational | `scripts/lib/dev-cycle-read.sh:1047-1054` | Medium |

## Overall Assessment

The change follows the repo's conventions. The new names copy the rubric's `<kind>-<date>-<branch-slug>` shape, reuse its slug definition by reference, and match the replicate and submitted-claims forms already common in `docs/reviews/`. Every writer and reader in code-review uses the same names, and nothing outside skills/code-review, workflows and patterns reads the old fixed names. Nothing breaks for existing consumers. The one issue in this diff is Minor (Finding 1): exact names close the glob hazard but not the case where a branch slug ends in `-rN`, and the new paragraph says no review can delete another's reports. A one-clause qualification fixes it in place. Findings 2-4 are deferred items or limits that predate this branch, recorded for visibility only. They don't block it.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/api-consistency-review-2026-12-14-fix-fact-check-report-names.md (in the worktree; overwrite the pass-1 file there, which is this loop's own), structured per the api-consistency-reviewer skill, with first line `Commit: 8f66744b`."
- **Answered:** Yes. The report is at that path with the required first line and follows the skill's sections. It covers the PR's goal (per-review fact-check names so parallel reviews stop overwriting each other). Every code-review writer and reader is consistent, and no consumer in skills/, workflows/, patterns/, scripts/, hooks/, test/ or guides/ still expects the fixed names.
- **Out of scope:** brief criterion 2 (standalone code-fact-check name, deferred C4), critic-report names (deferred C2), gate code (`scripts/lib/`, Finding 4), editing commit messages that can't change.
- **Escalate:** None. Finding 1 can be fixed or accepted by the loop. C4 already goes to the owner through the research doc's question.
