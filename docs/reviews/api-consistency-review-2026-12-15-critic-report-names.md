Commit: 258c310c

# API Consistency Review — fix/critic-report-names (final confirming pass, full branch)

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` (merge base e832cdb4, HEAD 258c310c): `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/{code-review-report-names.bats,code-review-factcheck-replication.bats,code-fact-check-format.bats,code-review-format.bats,helpers.bash}`, `docs/working/research-2026-12-15-critic-report-names.md`
**Date:** 2026-12-15
**Based on:** Stage-1 merged fact-check (k=3), `docs/reviews/code-fact-check-report-2026-12-15-critic-report-names.md`; pass-2 report (`git show 258c310c~1:docs/reviews/api-consistency-review-2026-12-15-critic-report-names.md`, at 40b5fa1d); rubric rows A1-A14, C1-C21
**Public surface:** the code-review skill's report-naming contract (`<kind>[-r<N>]-<key>.md`, the key rule, `--pr` and `--loop-pass` behaviour) as read by build loops, the gate (`ownfile` in `scripts/lib/dev-cycle-read.sh:1049-1053`; `rubric_lines` in `scripts/lib/rubric-check.sh:289-296`, and `scripts/lib/landings.sh` through it), `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, `skills/architecture-review/SKILL.md` and the tests.

## Baseline Conventions

- **Report names on main** use `-` as the only separator; before this branch no `docs/reviews/` name held `_` (pass-2 baseline, unchanged). Critic reports were `<kind>-<date>.md`; the rubric and fact-check reports `<kind>-<date>-<branch-slug>[-r<N>].md`; build loops wrote `<kind>[-<pass>]-<STEM>.md`.
- **Gate readers (unchanged by this branch):**
  - `ownfile`: an added `docs/reviews/STEM.md` or `docs/reviews/*-STEM.md`, no subdirectory (suffix match).
  - `rubric_lines`: `^code-review-rubric-([0-9]{4}-[0-9]{2}-[0-9]{2})-(.+)\.md$`, newest DATE per SLUG.
- **Other consumers:** `workflows/pr-prep.md:237` globs `code-review-rubric-*.md` and reads the `Commit:` stamp; `workflows/pr-prep.md:358-365` finds artifacts by branch words; `skills/architecture-review/SKILL.md:195-209` lists `security-review-*.md`; `workflows/review-fix-loop.md:49` triggers Carried-forward on "a new dated rubric file".
- **The condition term** "build loop" names the stem-key case across Step 1, the short-circuit, Output Locations and rubric.md.

## Prior findings: fix check (pass 2 → HEAD)

| Pass-2 | Rubric row | Holds at 258c310c? | Evidence |
|---|---|---|---|
| F1 ("build loop" vs widened `Branch:` route) | A11 | Yes for Step 1, Output Locations, rubric.md; one site missed (new F1) | `SKILL.md:1305-1306`: "\"In a build loop\", here, in Step 1 and in `references/rubric.md`, means a review keyed this way, whether a loop or a person runs it." |
| F2 (date-stamp wording) | C17 | Yes | `SKILL.md:126` "same file"; `:1371` "is named per review" |
| F3 (`-_` first of its kind) | C18 | Acknowledged, unchanged | Consumers re-traced: still no break |
| `--pr` never takes a brief key | A10 | Yes | `SKILL.md:1300-1301`: "or its `Branch:` line names the branch under review and the run has no `--pr`" |
| Key examples pinned to the skill | A14 | Yes | `code-review-report-names.bats:166-169` greps Output Locations for `(\`2026-12-15-_.pr42\`)` and the detached example |
| Gate rubric pattern | A1 | Yes | bats test 8 holds the regex to `rubric-check.sh`'s text |

Both naming suites pass on an archive copy of 258c310c (`bats test/skills/code-review-report-names.bats test/skills/code-review-factcheck-replication.bats`: 27/27 ok; output `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-critic-report-names/final/api/bats.txt`).

## Name-Pattern Audit

| New or changed name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `<kind>[-r<N>]-<key>.md` | file-name shape | `<kind>-<date>.md`; `<kind>-<date>-<branch-slug>[-r<N>].md`; loops' `<kind>[-<pass>]-<STEM>.md` | main's `skills/code-review/SKILL.md` Output Locations; `docs/reviews/*-2026-12-15-health-check-getcwd-warning.md` | Consistent with the loops' existing label-before-stem shape, which is what `ownfile` accepts; replicate label moved before the key deliberately (collision fix) |
| `<stem>` (loop key) | key shape | `STEM` in `ownfile`, `research-STEM.md` | `scripts/lib/dev-cycle-read.sh:1042-1053` | Consistent: same token the gate keys own files on |
| `<date>-_<branch>` (non-loop key) | key shape | `<date>-<branch-slug>` | main's `references/rubric.md:9-11` | Consistent with `rubric_lines`' DATE-SLUG grouping; `_` new (C18, acknowledged) |
| `.pr<N>` / `.<short HEAD SHA>` | key tail | `pr3` in `dryrun-discourse-pr3` | `runs/review-arms/crb/dryrun-discourse-pr3/` | Consistent (pass-2 audit, unchanged) |
| `r1`..`r3` replicate label | label | `-r<N>` suffix (fact-check names, 9e746c8f) | main's `skills/code-review/SKILL.md` Stage 1 step 4 | Changed position (suffix → prefix of key); all in-repo readers updated in the same diff; no reader outside `skills/code-review/` and its tests names replicates (`rg 'fact-check-report-r' workflows scripts skills --glob '!skills/code-review/**'`: none) |
| "In a build loop" (defined term) | contract term | same term, undefined before | `SKILL.md:113,117,760,1328`; `rubric.md:17-18,28` | Defined now; scope list omits the short-circuit (F1) |
| bats test names in `code-review-report-names.bats` | test names | sibling `code-review-*.bats` declarative titles | `test/skills/code-review-factcheck-replication.bats` | Consistent |

## Findings

#### F1. The "In a build loop" definition lists its scope as "here, in Step 1 and in references/rubric.md", but the short-circuit's "(outside a build loop)" at :760 is outside that list

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:1305-1306` (definition); `skills/code-review/SKILL.md:759-761` (uncovered use)
**Move:** 2 (naming against the grain), 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Precedent: "build loop" as the name of the stem-key condition, used in `skills/code-review/SKILL.md:113,117,760,1328` and `skills/code-review/references/rubric.md:17-18,28`

Evidence (`SKILL.md:1305-1306`):
> across days and dispatches. "In a build loop", here, in Step 1 and in
> `references/rubric.md`, means a review keyed this way, whether a loop or a person runs it.

Evidence (`SKILL.md:759-761`, the end of short-circuit mechanic 6, which continues to :762):
> be read, so do not short-circuit. When the loop's rubric is a new day's file (outside a build loop), the pass that
> creates it copies any marker line, and the [`Fact-check runs:` line](references/rubric.md#deliverable-2-code-review-rubric), from the previous dated file, so both carry forward,
> unless that file is closed (`Loop closed at`), which starts a new loop per Step 1.

The pass-2 fix (A11) defines the term by enumerating where it applies, and the enumeration skips the one site pass-2 F1 named as mattering most: the short-circuit's copy-the-marker rule. Mechanic 6 sits in Stage 1's first-red short-circuit, not Step 1. A person hand-running `/code-review --loop-pass` on a brief's branch reads :760 with the everyday meaning ("I am not a build loop"), while the key rule gives them the stem file, which never has a new day's file. The file name is still right; only the explanation can mislead, and in the direction of expecting a carry-forward that cannot occur. The fact-check flagged the same omission (claim 44, Mostly accurate).

**Recommendation:** Make the definition unconditional ("'In a build loop', anywhere in this skill and in `references/rubric.md`, means …"), or add "the first-red short-circuit" to the list.

#### F2. Step 1 restates the non-loop key form and its `/` encoding; no test holds it to Output Locations

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:114-116` vs `:1307-1309`; `test/skills/code-review-report-names.bats:66-84`
**Move:** 3 (consumer contract: documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence (`SKILL.md:114-116`, inside the Loop-pass default range paragraph, which continues to :130):
> named after its brief's stem; otherwise the file with the latest date among those whose name is
> exactly `code-review-rubric-<date>-_<branch>.md`, `<branch>` this branch written as the key
> writes it (each `/` as `..`). Several dated files for one branch

Evidence (`code-review-report-names.bats:68-69`):
> n=$(grep -rnF -- 'with each `/` written as `..`' "$REPO_ROOT/skills/code-review" | wc -l)
> [ "$n" -eq 1 ] || fail "the key rule's defining phrase appears $n times, want 1"

Output Locations claims to be "the one statement of the rule" that Step 1 uses "by its `<key>`", but Step 1 spells out the non-loop shape (`<date>-_`) and the encoding again in different words, so the once-only test does not see it. This is the glossing pass-1 F1 asked for, and it is correct today. A later change to the key form in Output Locations (the separator moved once already, `.` → `-_`) would leave Step 1's lookup silently on the old form; a wrong form makes the loop pass fall back to full scope (recall kept, cost paid). Fact-check escalation E1 and claim 42 record the same gap.

**Recommendation:** Either reduce Step 1 to "the file with the latest date among this branch's non-loop keys per Output Locations" (no shape), or extend test 3 to assert Step 1's `code-review-rubric-<date>-_<branch>.md` appears in Output Locations' form too. Fine to defer; no consumer is wrong today.

#### F3. Under `--loop-pass --pr`, short-circuit mechanic 6 identifies the loop's rubric "as in Step 1", which gives no `--pr` form; "rubrics for this branch" also predates the key

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:753-762`, `:111-116`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (`SKILL.md:753-754`, start of mechanic 6, which continues to :762):
> 6. **Once per loop.** Before skipping, read the loop's rubric (identified as in
>    [Step 1](#step-1-determine-scope)'s loop-pass default range). If it carries the marker line

Evidence (`SKILL.md:758-759`):
> pass of a loop), there is no marker, so the short-circuit is allowed. If rubrics for this
> branch exist but none has the canonical name, or HEAD is detached, the loop's history cannot

Step 1's lookup applies only "with none of the flags above", so it names a stem form and a `<date>-_<branch>` form but no `<date>-_.pr<N>` form. Mechanic 6 borrows that lookup without the flag condition. A `--loop-pass --pr 42` run would therefore look for a branch-keyed rubric while its own rubric is `code-review-rubric-<date>-_.pr42.md`, find none, and treat the run as a loop's first pass, allowing a second short-circuit. No workflow in the repo issues `--pr` with `--loop-pass` (pr-prep uses `--range`; `rg -- '--loop-pass --pr|--pr.*--loop-pass' workflows skills` finds none), so this is latent. The "for this branch" wording at :758 is from before the key; with a stem key the rubrics are "for this key".

**Recommendation:** In mechanic 6, say "read this review's rubric, `code-review-rubric-<key>.md` (newest dated one outside a build loop)", and change "rubrics for this branch" to "rubrics for this review's key". One-line wording; can ride with F1.

## What Looks Good

- **One shape, label before key.** Moving `-r<N>` before the key makes every report name end in `-<key>.md`, which is exactly the suffix `ownfile` already accepts, so loops follow the rule and pass the unchanged gate; bats test 7 calls the real `ownfile` for every kind and label, and checks the branch's non-loop key is refused.
- **No consumer outside the skill breaks.** Re-traced at HEAD: `rubric_lines` and `landings.sh` (both key forms keep `DATE-`; pinned to the gate's text), `pathform`/`NAMECHARS` (`_`, `.` allowed), pr-prep's `code-review-rubric-*.md` glob (:237) and keyword scan (:358-365), architecture-review's `security-review-*.md` glob (still matches; "most recent" ambiguity pre-exists, C15). No workflow, script or other skill names a replicate or a dated critic report.
- **`--pr` and detached forms** are keyed apart from every branch and every stem, and the `--pr` exclusion from the `Branch:` route closes the fork-PR overwrite (A10).
- **Critic skills' standalone defaults left alone** deliberately, with the reason (eval reports staled, H3) and the residual collision recorded in the research doc.
- **Every stage step cites Output Locations** (k=1 report :454, replicates :498-506, merge :556, step 6 :919-921, Stage 2.5 :1063/:1068, Deliverable 2 :1259, rubric.md :9-10, :248, :322).
- **All pass-2 findings hold** except the one scope-list gap in F1.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | "In a build loop" definition's scope list omits the short-circuit's "(outside a build loop)" | Minor | `skills/code-review/SKILL.md:1305-1306`, `:759-761` | High |
| F2 | Step 1 restates the non-loop key form; no test pins it to Output Locations | Informational | `skills/code-review/SKILL.md:114-116`; `test/skills/code-review-report-names.bats:66-84` | High |
| F3 | Short-circuit's rubric lookup has no `--pr` form; "rubrics for this branch" predates the key | Informational | `skills/code-review/SKILL.md:753-762` | Medium |

## Overall Assessment

The branch is consistent with its consumers. The naming contract is one rule, stated in Output Locations and cited by every stage step, and it matches what the unchanged gate already reads (`ownfile`'s `-STEM.md` suffix, `rubric_lines`' `DATE-SLUG` grouping), with tests holding both to the gate's own code and text. No breaking change reaches any consumer outside `skills/code-review/` and its tests. The pass-1 and pass-2 fixes hold. What remains is wording: F1 is a one-phrase scope gap left by the A11 fix (Minor, for-author, inside the brief's Paths); F2 and F3 are latent drift and an unused flag combination, fine to defer. Nothing here blocks the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-critic-report-names/docs/reviews/api-consistency-review-2026-12-15-critic-report-names.md (overwrite the pass-2 file there), structured per the api-consistency-reviewer skill, with Commit: 258c310c as its first line.
- Answered: yes. Full-branch API-consistency inventory at 258c310c: 0 Breaking, 0 Inconsistent, 1 Minor (F1), 2 Informational (F2, F3); all pass-1/pass-2 API fixes verified.
- Out of scope: gate code (`scripts/`), `workflows/` and the four critic skills' standalone defaults (named only as consumers; not changed by this branch); commit-message wording (immutable); previously acknowledged rows C10-C16, C18, C20, C21 (not re-filed); test-coverage gaps such as E2 belong to test-strategy.
- Escalate: nothing.
