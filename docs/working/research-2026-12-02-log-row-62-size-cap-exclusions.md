# Research: decision-log row 62 records the size cap's exclusions

Brief: `docs/working/briefs/2026-12-02-log-row-62-size-cap-exclusions.md` (at 97935398)
Branch: `docs/log-row-62-size-cap-exclusions`
Workflow: research-plan-implement (no plan-approval gate), then pr-prep Step 0 and its review-fix loop.

## Motive

Row 62 of `docs/decisions/log.md` (the ~400-line review-unit size cap) says the cap counts changed lines "outside `docs/`". Since merge a9d02873 (Q-403 [1], carrying out the owner's Q-376 line B1 answer "I'd lean toward reports not counting toward cap size"), `workflows/pr-prep.md` step 1a also leaves out `runs/` and `test/skills/*/output/`. The record describes a count that no longer runs.

## Findings (read at 97935398)

- Step 1a (`workflows/pr-prep.md` line 86 onward) states the rule, cites Q-376 line B1, names both directories, and its pathspec adds `':(top,exclude)runs/'` and `':(top,exclude,glob)test/skills/*/output/**'`. The merge a9d02873's diff to `workflows/pr-prep.md` is that change, plus the Phase 1 completion criterion now deferring to step 1a's count.
- `workflows/review-fix-loop.md` § Size re-check re-runs "step 1a's command", so the in-loop ~800 re-check leaves the two directories out too.
- Q-403 (archived, ANSWERED `[1]`) asked to merge that change; its "If it's wrong" column notes that run scripts and probes under `runs/` (about 1,590 lines) stop counting though review still reads them. The amendment says so.
- Row 62's earlier amendment uses the form `**Amended 2026-10-15 (Q-104 [2], Q-160):**` inside the rationale column; the new one follows it there.
- Criterion 3: `rg -n 'outside .docs/' docs/decisions/` matches only row 62 itself. No other decision record quotes the cap that way.

## Gotchas

Failure-pattern grep: no matches found

(Command: `grep -inE 'decisions/log|log\.md|size.?gate|size.?cap|pr-prep.*1a|stale.?record|amend' docs/failure-patterns.md`.)

## Design choices

No choice with three or more viable options. Placement of the amendment (end of the rationale column, after the 2026-10-15 amendment) follows the earlier amendment's form; wording names the directories but not the pathspec, per the brief and constraint S3 (one source of truth per rule).

## Plan

1. Append one `**Amended 2026-12-02 (Q-376 line B1, Q-403 [1]):**` sentence group to row 62's rationale column. Leave the rest of the row as written.
2. Review with `/code-review` passes (fact-check against `workflows/pr-prep.md` and a9d02873), review files in scratch.
3. Run `scripts/hermeticity-lint --root .` and `scripts/health-check.sh`.
4. Set the brief's Status to done in the final change.

## For the dev cycle

- No other place in `docs/decisions/` quotes the cap as "outside `docs/`" (criterion 3's search matched row 62 only), so nothing is left for the owner on that count.
- Row 62's bold headline still reads "counted outside `docs/`"; the brief keeps it as written, and the amendment qualifies it. If the cycle wants the headline itself to name the exclusions, that is a further edit to the record for the owner.
- Out of this brief's scope (seen by the first fact-check pass): row 62's 2026-10-15 amendment says "past 800 the loop stops until the user answers a waiver entry", while `workflows/review-fix-loop.md` § Size re-check now has /away loops split first. The new amendment does not repeat that sentence; the older one may want its own amendment, for the owner.
