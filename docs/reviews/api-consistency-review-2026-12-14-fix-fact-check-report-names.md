Commit: cdecb6a6

# API Consistency Review — fix/fact-check-report-names (loop pass 1)

**Scope:** `git diff main...HEAD` (1 commit, 5 files). The public surface here is the file-name contract of review artifacts under `docs/reviews/`, plus every consumer in skills/, workflows/, patterns/, scripts/, hooks/, test/ and guides/
**Date:** 2026-12-14
**Based on:** `docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md` (k=1, loop pass). Its verdicts are used as given and are not re-checked here.

## Baseline Conventions

- **Rubric (the model this PR copies):** `code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`, where the slug is the branch name with `/` replaced by `-` (`skills/code-review/references/rubric.md:9-11`). Within one loop the same file is updated in place. A new date mid-loop starts a new file but counts as a *continuation* of the same review (`rubric.md:14-17`). The loop-pass range finds the rubric by that exact name (`skills/code-review/SKILL.md:112-117`).
- **What is already in `docs/reviews/`:** before this PR there was no stated per-review name for fact-check reports, so loops worked around the overwrite problem by hand. Of the files there, 271 put the replicate suffix last (`code-fact-check-report-<date>-<unit>[-final]-r<N>.md`) and 24 put it before the stem (`code-fact-check-report-final-r<N>-<date>-<unit>.md`). Submitted-claims files are named `code-fact-check-submitted-claims-<date>-<unit>[-final].md`. The old fixed files `code-fact-check-report.md`, `-r1..r3.md` and `code-fact-check-submitted-claims.md` are still there as records.
- **Critic artifacts:** the Output Locations tree prescribes `<critic>-review-<date>.md` (`SKILL.md:1270-1277`). In practice, 253 of the 260 `security-review-*` files add a unit slug by hand.
- **Code that reads names under `docs/reviews/`:** `scripts/lib/rubric-check.sh:289` matches rubric names only. `scripts/lib/dev-cycle-read.sh:1049-1054` (`ownfile`) treats an added `docs/reviews/STEM.md` or `NAME-STEM.md` as a brief's own file, so the brief stem must come last. `scripts/build-loop.sh:1473` reads only `override-log.md`. `workflows/pr-prep.md:380-388` finds a branch's artifacts by keyword match against the branch name. It drops `^r[0-9]*$` tokens.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `code-fact-check-report-<date>-<branch-slug>.md` | artifact file name | `code-review-rubric-<date>-<branch-slug>.md`; ad-hoc `code-fact-check-report-<date>-<unit>.md` | `skills/code-review/references/rubric.md:9`; `docs/reviews/code-fact-check-report-2026-1*-*.md` | Consistent. It uses the rubric's date and slug, so a review's reports pair with its rubric by name |
| `code-fact-check-report-<date>-<branch-slug>-r<N>.md` | artifact file name | ad-hoc `...-<date>-<unit>-final-r<N>.md` (271 files); `...-final-r<N>-<date>-<unit>.md` (24 files) | `docs/reviews/code-fact-check-report-*-r[0-9].md` | Consistent with the majority form. The glob it implies is too wide (Finding 1) |
| `code-fact-check-submitted-claims-<date>-<branch-slug>.md` | artifact file name | ad-hoc `code-fact-check-submitted-claims-<date>-<unit>.md` | `docs/reviews/code-fact-check-submitted-claims-2026-1*-*.md` | Consistent |
| `**Fact-check reports are named per review, as the rubric is.**` paragraph | contract prose | rubric naming paragraph | `rubric.md:9-17`; `SKILL.md:1334-1338` | Consistent in substance. Its "one statement" claim is false (Finding 3), and its date rule differs from Stage 1's wording (Finding 2) |

## Findings

#### 1. The replicate glob `-<branch-slug>-r*.md` also matches other reviews whose slug continues with `-r…`, and the stale-replicate guard deletes what it matches

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:501-509` (stale-replicate guard); `skills/code-review/references/rubric.md:319-321` (cross-check glob)
**Move:** 2 (naming), 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** the orchestrating agent that runs Stage 1 step 4 and deletes files from the glob literally

Precedent: replicate suffix last (`-r<N>.md`) used in `docs/reviews/code-fact-check-report-*-r[0-9].md` (271 files)

Evidence:
> `**Stale-replicate guard:** before dispatching, delete or overwrite any existing replicate`
> `of this review, \`docs/reviews/code-fact-check-report-<date>-<branch-slug>-r*.md\`, whose`
> `\`Commit:\` line does not match the current HEAD`
> `rubric-selection failure class). Replicates with another date or branch slug belong to`
> `other reviews: never delete, overwrite or read them.`

The slug comes straight from the branch name, and `-r*` is open-ended. Take branch `fix/foo`. The glob `code-fact-check-report-<date>-fix-foo-r*.md` also matches the merged report and replicates of branch `fix/foo-retry` or `fix/foo-review-x` (`...-fix-foo-retry.md`, `...-fix-foo-retry-r1.md`). Branch `fix/foo-r1` has a merged report whose name is exactly `fix/foo`'s replicate 1. Another branch's report will carry a different `Commit:` line, so the guard's "delete if Commit does not match" rule deletes it. That breaks the PR's own promise that a review "never renames, moves or deletes another review's reports" (`SKILL.md:1290-1291`). Slugs that continue with `-r…` are common here (`review-post-hoc-…`, `rebuild-hint`, `removal-stale-comments`). The two branches would also need reports from the same date present in the same checkout, for example after the other branch merged to main. None of today's 23 local branches form such a pair, so the risk is real but rare. In `rubric.md:320` the same glob is harmless because the Commit filter there only selects files and never deletes. The research doc's reason for putting the suffix last ("keeps the merged report a prefix of its replicates", research doc line 92) is what causes the overlap.

**Recommendation:** Keep the suffix last, which matches 271 of the 295 replicate files already in `docs/reviews/`. Write the guard and rule 4 as the closed set `-r1.md`, `-r2.md`, `-r3.md` (or `-r[1-3].md`) instead of `-r*.md`. Optionally add a line that a branch slug ending in `-r<digit>` needs `--range`/`--full` naming by hand. Moving the suffix before the date (`-r<N>-<date>-<slug>.md`, the 24-file form) would also fix it, but it goes against the majority form.

#### 2. Stage 1 says replicates with "another date … belong to other reviews", but the rubric contract says a new date mid-loop continues the same review

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:506-507` vs `skills/code-review/references/rubric.md:14-17` and `SKILL.md:1289-1290`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High (the fact-check rated this Mostly Accurate)
**Legibility-target:** the orchestrating agent and the author of a loop pass that runs past midnight

Evidence:
> SKILL.md:506-507 `Replicates with another date or branch slug belong to other reviews: never delete, overwrite or read them.`
> rubric.md:16 `A new date mid-loop is a continuation, not a new review: the new file copies the \`Commit:\` stamp and any marker line from the previous one.`
> SKILL.md:1289-1290 `Within one review-fix loop, each pass rewrites these files in place, as it updates the rubric; a new date or branch means new files`

The PR says fact-check names follow the rubric's, and the Output Locations paragraph says only "new files". Stage 1 goes further and calls a file with another date another review's. For the rubric, a date change mid-loop is the same review, so the two contracts now classify the same event differently. Behaviour barely changes: an earlier pass's replicates carry a stale `Commit:` and no consumer reads them. But a reader who checks "is this my review's report?" now gets two answers depending on which file they read.

**Recommendation:** Reword SKILL.md:506-507 to say these replicates "are not this pass's: never delete, overwrite or read them" (or "belong to other reviews or earlier dates"). That keeps the protection and drops the contradiction.

#### 3. "This section is the one statement of those names" is false: the names are restated at seven places

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:1287`
**Move:** 3 (documentation drift)
**Confidence:** High (the fact-check rated it Incorrect)
**Legibility-target:** the maintainer who next edits the names and trusts the "one statement" claim to edit only one place

Evidence:
> `above. This section is the one statement of those names. Fixed names let`

The full name patterns are spelled out again at `SKILL.md:451, 495, 502, 551, 1053, 1058` and `rubric.md:320`. The slug definition is repeated at `SKILL.md:1285` ("the branch name with `/` replaced by `-`"), even though the research doc (line 88-89) says it is not restated. A maintainer who believes the claim and edits only this section leaves seven stale copies. The new bats test catches a slide back to a fixed name and three exact strings. It does not catch two places disagreeing on the per-review form.

**Recommendation:** Either drop the sentence, or state the patterns once here and make the stage steps link to `#output-locations` without repeating the full pattern. The steps already say "named per Output Locations", so the second option is cheap. Also drop the slug restatement at :1285, which the link to rubric.md already covers.

#### 4. Code-review's fact-check names now differ from the standalone `code-fact-check` name, and decision 001 records the old name

**Severity:** Informational
**Location:** `skills/code-fact-check/SKILL.md:477`; `docs/decisions/001-code-fact-checking.md:51`; `test/skills/code-fact-check/eval-criteria.md:64`
**Move:** 1 (baseline), 3 (documentation drift)
**Confidence:** High
**Legibility-target:** the owner (decision 001 is theirs to annotate) and the dev cycle (question to file)

Precedent: fixed standalone name `docs/reviews/code-fact-check-report.md` used in `skills/code-fact-check/SKILL.md:477`

Evidence:
> code-fact-check SKILL.md:477 `When run standalone, save your report as \`docs/reviews/code-fact-check-report.md\` in the`

This is deliberate and documented: editing that file makes the 20 recorded eval reports stale. The research doc says 25; per the fact-check the correct count is 20. Code-review no longer writes the fixed name, so the two no longer collide. The cost is that "the fact-check report" now has two naming rules depending on who called the skill. Separate standalone runs can still overwrite each other, and decision 001:51 is stale.

**Recommendation:** File the question the research doc proposes (options [1]/[2]/[3]). Fix the "25" in the research doc and commit body to 20.

#### 5. Sibling critic artifacts in the same Output Locations tree keep date-only names

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1270-1277`
**Move:** 2 (naming), 1 (baseline)
**Confidence:** High
**Legibility-target:** the author or the dev cycle, as a follow-up item. It is out of this brief's scope

Precedent: `<date>-<branch-slug>` used in `skills/code-review/references/rubric.md:9` and now the fact-check names; `<critic>-review-<date>.md` used in `skills/code-review/SKILL.md:1270-1277`

Evidence:
> `├── security-review-<date>.md`
> `├── api-consistency-review-<date>.md`

The tree now uses two naming schemes. The rubric and fact-check reports carry `<date>-<branch-slug>`. The critic reviews carry only `<date>`, so two parallel reviews on the same day still overwrite each other's critic reports, which is the same failure this PR fixes. In practice orchestrators already work around it: 253 of 260 `security-review-*` files add a slug by hand, and this review's own path, given by the orchestrator, is `api-consistency-review-2026-12-14-fix-fact-check-report-names.md`.

**Recommendation:** Don't widen this PR. Add a roadmap item to give critic artifacts the same `<date>-<branch-slug>` names.

#### 6. Under the self-merge floor, the new names count as the brief's own only when the branch slug ends in the brief stem, and replicates never do

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1049-1054` (consumer); names at `skills/code-review/SKILL.md:1264-1269`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** the dev-cycle orchestrator that judges a self-merge build loop's added review files

Precedent: stem-last `NAME-STEM.md` used in `scripts/lib/dev-cycle-read.sh:1053`

Evidence:
> `[[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]`

A self-merge brief's added review counts as its own only if the name ends in `-<brief stem>.md`. Branch slugs (here `fix-fact-check-report-names` against stem `2026-12-15-fact-check-report-names`) usually differ from the stem, and `-r<N>` replicate names can never end in the stem. This is not a regression. The old fixed names were modifications (status M), and the floor never counts those as a brief's own. The rubric behaves the same way. The research doc (lines 40-44) already notes it. I record it here so the contract's one machine consumer is named in the review.

**Recommendation:** No change in this PR. If self-merge loops are meant to land their fact-check reports, a later brief should line up the review name with the stem, or let `ownfile` accept a `-r<N>` suffix.

#### 7. The regression test scans only the two code-review files

**Severity:** Informational
**Location:** `test/skills/code-review-factcheck-replication.bats:63-76`
**Move:** 3 (test drift)
**Confidence:** High (the fact-check rated it Mostly Accurate)
**Legibility-target:** the author

Evidence:
> `for f in "$SKILL" "$REPO_ROOT/skills/code-review/references/rubric.md"; do`

The fact-check found no fixed fact-check name in workflows/, patterns/, scripts/ or hooks/ today, so nothing currently slips past. If one is added there later, the test won't catch it. The narrow scope is deliberate (code-fact-check SKILL.md and the eval outputs keep the old name).

**Recommendation:** Optional: also scan `workflows/` and `patterns/`, which have no exempt files.

## What Looks Good

- The new names copy the rubric's `<date>-<branch-slug>` exactly and link to rubric.md for the slug definition. A review's rubric and fact-check reports therefore pair by name, and pr-prep's keyword scan (`workflows/pr-prep.md:384-388`) now finds a branch's fact-check reports, which it could not with the fixed names.
- The suffix-last replicate form and the submitted-claims form match how loops had already named these files by hand (271 and 31 files), so existing readers see nothing new.
- The stale-replicate guard is narrowed to this review's files and still matches by `Commit:`, never by glob alone (FP-083). Before, it deleted any `r*.md` with a foreign Commit, which under per-review names would have deleted other reviews' records. Only the glob width needs work (Finding 1).
- No gate code reads these names (checked: rubric-check.sh, build-loop.sh, d6.sh). Past records under `docs/reviews/`, `runs/` and test comments are left alone. The `code-fact-check-format.bats` usage comment was updated, and the report it checks comes from `REPORT_PATH`, so it is unaffected.
- The rubric's Stage 3 cross-check (rule 4) was updated together with Stage 1, so the producer and its only consumer of replicate names stay in step.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Replicate glob `-<slug>-r*.md` matches other reviews with `-r…` slugs; the guard deletes them | Minor | `skills/code-review/SKILL.md:501-509` | Medium |
| 2 | "Another date … other reviews" contradicts the rubric's continuation rule | Minor | `skills/code-review/SKILL.md:506-507` | High |
| 3 | "One statement of those names" is false (7 restatements) | Minor | `skills/code-review/SKILL.md:1287` | High |
| 4 | Standalone code-fact-check keeps the fixed name; decision 001 is stale | Informational | `skills/code-fact-check/SKILL.md:477` | High |
| 5 | Critic artifacts in the same tree keep date-only names | Informational | `skills/code-review/SKILL.md:1270-1277` | High |
| 6 | Self-merge `ownfile` does not treat the new names as the brief's own (no regression) | Informational | `scripts/lib/dev-cycle-read.sh:1049-1054` | Medium |
| 7 | Regression test scans only the two code-review files | Informational | `test/skills/code-review-factcheck-replication.bats:63-76` | High |

## Overall Assessment

The change is consistent with the repo's conventions. It turns the hand-rolled names loops were already using into the stated contract, and it matches the rubric that sets the pattern. Nothing that reads these names breaks: no gate code reads them, and the only live consumer (rubric rule 4) was updated in step. All findings can be fixed in place in prose. The one worth fixing before merge is Finding 1: the open-ended `-r*` glob in a rule that deletes files can, in a rare case, delete another review's records, which is the overwrite problem this PR exists to remove. Findings 2 and 3 are one-line wording fixes. Findings 4-7 are follow-ups or notes.

## Goal-Alignment Note

- **Success criterion (verbatim):** A markdown report saved to docs/reviews/api-consistency-review-2026-12-14-fix-fact-check-report-names.md (in the worktree), structured per the api-consistency-reviewer skill.
- **Answered:** Yes. The report is saved at that path with Baseline, Name-Pattern Audit, Findings (each with Severity, Location, verbatim Evidence, Confidence and Legibility-target), What Looks Good, Summary Table and Overall Assessment. Consumers were checked across skills/, workflows/, patterns/, scripts/, hooks/, test/ and guides/.
- **Out of scope:** renaming the critic artifacts (Finding 5); editing `skills/code-fact-check/SKILL.md` or decision 001 (Finding 4); defining a slug for a detached HEAD (noted in the research doc).
- **Escalate:** None needing the owner now. The code-fact-check standalone-name question (Finding 4) is already queued for the dev cycle per the research doc.
