# Research: per-review names for code-review's fact-check reports

Brief: `docs/working/briefs/2026-12-15-fact-check-report-names.md` (at 7e6cf372)
Branch: `fix/fact-check-report-names`
Workflow: research-plan-implement (no plan-approval gate), then pr-prep's review-fix loop.

## What the code does today (at 7e6cf372)

- `skills/code-review/SKILL.md` names five fixed paths: the merged report
  `docs/reviews/code-fact-check-report.md` (Stage 1 loop-pass k=1 paragraph, "Merging replicate
  verdicts", Stage 2.5 step 4, Output Locations tree), the replicates `-r1/-r2/-r3.md` (Stage 1
  step 4, the stale-replicate guard, the tree), and `code-fact-check-submitted-claims.md`
  (Stage 2.5 step 3, the tree). Its own Output Locations prose says prior reviews' artifacts are
  never overwritten — date-stamping keeps them — which these five names contradict.
- `skills/code-review/references/rubric.md` already names the rubric per review
  (`code-review-rubric-<YYYY-MM-DD>-<branch-slug>.md`, slug = branch with `/` → `-`), and its
  Confirmed-Good cross-check (provenance rule 4) globs `code-fact-check-report-r*.md`.
- `skills/code-fact-check/SKILL.md` "Output location" names `docs/reviews/code-fact-check-report.md`
  for a standalone run.
- Tests naming the old paths: `test/skills/code-review-factcheck-replication.bats` (asserts the
  fixed names are stated), `test/skills/code-fact-check-format.bats` (its usage comment, plus a
  historical comment at :18 about the committed old-path report, left as is; the
  report it checks comes from `REPORT_PATH`/`resolve_skill_report`, not this path), and the
  eval doc `test/skills/code-fact-check/eval-criteria.md` (C6.2). Comments in
  `test/cc-push.bats` and `test/cc-isolated-functions.bats` cite historical reports at specific
  commits; they are records, left as they are. Recorded eval outputs under
  `test/skills/code-fact-check/output/` quote the old path; they are past model outputs, left.
- Prior art in `docs/reviews/`: loops that worked around the clash mostly used
  `code-fact-check-report-[<date>-]<unit>[-final][-rN].md`, the replicate suffix last (271 files;
  24 put `final-rN` before the date).

## Gate dependency check (acceptance criterion 4)

`rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh`
prints nothing. What the gate does read under `docs/reviews/`:
`scripts/lib/rubric-check.sh` reads only rubric files (`([^/]*-)?code-review-rubric[^/]*\.md`);
`scripts/build-loop.sh` reads `docs/reviews/override-log.md` (UNION_LOGS); `ownfile` in
`scripts/lib/dev-cycle-read.sh` treats an added `docs/reviews/STEM.md` or `NAME-STEM.md` as a
brief's own file, keyed on the brief's stem, not on any fact-check name. Confirmed: the gate does
not depend on the old names. No gate code changed.

One consequence worth knowing, not a dependency: on a self-merge brief, `ownfile` accepts a
review file only if it ends in `-<brief stem>.md`. The new names end in `<date>-<branch-slug>`
(or `-rN`), so a self-merge loop's merged and submitted-claims reports are "its own" to the
floor only when `<date>-<branch-slug>` ends in the brief stem (for example the same date and a
branch slug equal to the brief slug), and its replicates never are. The rubric has the same property today, so this
change adds no new class; review-policy briefs (like this one) are not floored.

## Decision 001 (acceptance criterion 5)

`docs/decisions/001-code-fact-checking.md:51` says the output is "a Markdown report in
`docs/reviews/code-fact-check-report.md`". After this change that is stale. It is the owner's
record, so it is not edited here. Recommendation: yes, it earns a one-line dated note (e.g.
"2026-12-xx: the report is now named per review, `code-fact-check-report-<date>-<branch-slug>.md`;
see code-review's Output Locations"), for the cycle to file.

## Design choices

- **Acceptance criterion 2 versus criterion 3: whether to edit `skills/code-fact-check/SKILL.md`
  (no clear winner; Path C tentative pick).** Found while running the tests: every recorded
  code-fact-check eval report (`test/skills/code-fact-check/output/*.report.md`, 20 fixtures)
  carries a `.stamp` with the hash of the whole `skills/code-fact-check/` directory
  (`report_stamp` in `test/skills/runner-contract.bash`). Any edit to that SKILL.md makes all 20
  stale, and `check_report_stamp` fails them: 69 failing cases across
  `code-fact-check-eval.bats`, `code-fact-check-edge-cases.bats` and `code-fact-check-format.bats`
  (run log on this branch, first attempt). Regenerating needs about 20 live `claude -p` runs,
  which constraint H3 (verification is hermetic, no live `claude`) keeps out of a build loop,
  and re-stamping without regenerating would forge the reports' provenance. Options:

  | Option | What it means | Cost | If it's wrong |
  |---|---|---|---|
  | **[1] Edit it, land red** | code-fact-check points at Output Locations as the brief asks | 69 red cases until a regeneration run | every health check is red meanwhile |
  | **[2] Leave it (pick)** | code-review names all its reports per review; standalone keeps its fixed name | criterion 2 unmet for now | standalone runs still overwrite one another |
  | **[3] Edit it and regenerate** | a measurement run of the 20 fixtures with the edit | ~20 live runs, outside a build loop | none beyond the compute |

  Tentative pick [2]; tiebreaker: the owner's Q-328 [3] answer ("fix first, merge later": do not
  land a red health check) and the brief's own motive, which [2] fully meets: the overwrites came
  from parallel `code-review` runs, whose replicates save where the orchestrator says
  (code-fact-check's "When run via an orchestrator" clause), so code-review's names alone stop
  them. [1] or [3] stays one small edit later: code-fact-check's "Output location" sentence
  becomes a pointer to `../code-review/SKILL.md#output-locations`, then the fixture reports are
  regenerated.

- **Where the one statement of the name pattern lives (S3: one source of truth)**, for when
  code-fact-check follows (under the pick above it does not yet). Options:
  (a) code-review's Output Locations, with code-fact-check pointing at it; (b) code-fact-check's
  Output location, with code-review pointing at it; (c) `references/rubric.md`, beside the
  rubric's own name. Path A, (a) dominates: code-review is the only producer of the replicate
  and submitted-claims names (code-fact-check never writes them), Output Locations already holds
  the tree, and rubric.md is loaded only at tiering time, after Stage 1 has written the files.
  The `<date>`/`<branch-slug>` definitions stay in rubric.md, which Output Locations links;
  Output Locations repeats the slug rule in a short gloss, and the stage steps repeat the full
  names where they write or read the files.
- **Replicate suffix placement** (two options, one-line note): `...-<date>-<branch-slug>-rN.md`
  (suffix last) over `...-rN-<date>-<branch-slug>.md`; it matches the prior art in
  `docs/reviews/` and keeps the merged report a prefix of its replicates.
- **Which date and slug** (one-line note): the same ones as the rubric this review writes, so
  a review's rubric and fact-check reports pair by name and a new date or branch starts new
  files in step with the rubric.
- **Stale-replicate guard scope** (one-line note): narrowed to this review's own replicates;
  the old guard's rule (delete any replicate with a foreign `Commit:`), carried over to an
  open-ended `-<date>-<branch-slug>-r*` glob, would delete other reviews' records, since a
  branch slug can extend another's with `-r...` (review pass 1, A1). The guard names
  `-r1.md`, `-r2.md` and `-r3.md` exactly. Commit-matching stays (FP-083).
- **Submitted-claims name** (one-line note): `code-fact-check-submitted-claims-<date>-<branch-slug>.md`,
  the existing stem plus the review's date and slug.

## Gotchas

- Failure-pattern grep: FP-064, FP-083
  - FP-064 (rubric overwritten each run destroyed prior findings; fixed by date-stamping the
    rubric): this is the same class, left open on the rubric's sibling artifacts.
  - FP-083 (stale replicate matched by a bare glob): the guard keeps matching replicates by
    `Commit:` line, never by glob alone.
- Failure-pattern skip line (below, unprefixed, for the gate).

Failure-pattern skip: the bug is FP-064's pattern (a per-repo fixed artifact name overwritten by each review) recurring on sibling files; extending that fix adds no new pattern.

- Grep used: `grep -inE 'fact-check-report|code-fact-check|replicate|overwrit|artifact-lifecycle|docs/reviews|rubric-overwritten|stale-replicate' docs/failure-patterns.md`.
- A review on a detached HEAD has no branch slug; the rubric has the same gap (Step 1 requires
  `--range`/`--full` but names no slug). Not addressed here.
- Under the tentative pick, a standalone `code-fact-check` run still writes the fixed
  `docs/reviews/code-fact-check-report.md`, which no code-review run writes any more, so the two
  no longer collide; standalone runs can still overwrite one another.

## Plan (executed)

1. Name the five reports per review in `skills/code-review/SKILL.md` (k=1 paragraph, Stage 1
   step 4, stale-replicate guard, merge step, Stage 2.5 steps 3 and 4, Output Locations tree)
   and add the naming paragraph to Output Locations.
2. (Not done; see the first design choice.) Point `skills/code-fact-check/SKILL.md`'s
   standalone output at that section — tried, reverted because it stales the 20 eval reports.
3. Update the replicate glob in `references/rubric.md` rule 4.
4. Tests: update `code-review-factcheck-replication.bats` to the new names, add a regression
   case that neither code-review file names a fixed fact-check report path (fails on 7e6cf372,
   checked); update the usage comment in `code-fact-check-format.bats` (a test file, not
   hashed into any stamp).
5. Leave `docs/reviews/` past files, `docs/decisions/` and gate code untouched.

## For the dev cycle

- Question to file (tentative pick taken): criterion 2 is not done. Editing
  `skills/code-fact-check/SKILL.md` stales all 20 recorded code-fact-check eval reports (69
  failing cases) until they are regenerated with live runs. Options and pick are in the first
  design choice above: [1] edit and land red, [2] leave the standalone name (picked), [3] edit
  and regenerate in a measurement run.

- Gate code does not depend on the old names (criterion 4): nothing to change there.
- Decision 001 line 51 names the old path; it earns a dated one-line note (criterion 5),
  which is the owner's to add.
- The branches behind Q-464 and Q-466 still write all five old fixed paths, and Q-468's the
  fixed merged and submitted-claims paths (its replicates already have their own names); when they merge
  after this, their reports land under the old names (records, left as they are), and their next
  reviews use the new names.
- Open gap, not filed by this unit: no branch slug is defined for a detached HEAD, for the rubric
  or the fact-check reports.
- Possible roadmap item (review pass 1, rubric C2): critic reports in code-review's Output
  Locations tree keep date-only names (`security-review-<date>.md`), the same overwrite risk
  this unit fixes for fact-check reports; most loops already add a slug by hand.
- Commit cdecb6a6's message says "25" eval reports (there are 20) and that Output Locations
  states the names once; both are recorded as Accepted-immutable rows in
  `docs/reviews/override-log.md` and corrected here and in SKILL.md.
- Possible roadmap item (review rubric C3 and A8): branch slugs are not unique. `feat/x` and
  `feat-x` share every name, and a slug that is another's plus `-r1`, `-r2` or `-r3` makes that
  branch's merged report share a name with the other's replicate, which the stale-replicate guard
  can then delete on the same date. The rubric's own name has the first gap too. A separator
  no slug can produce (for example `--`) would close both.
- Commit cdecb6a6's "no review deletes or reads another's" (false at that commit) and commit
  2e0e581a's "C2-C4 deferred" (C3 was missing until now) are also recorded as Accepted-immutable
  rows in `docs/reviews/override-log.md`.
