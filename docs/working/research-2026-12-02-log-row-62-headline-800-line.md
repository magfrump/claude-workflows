# Research: decision-log row 62's headline and its 800-line sentence

Brief: `docs/working/briefs/2026-12-02-log-row-62-headline-800-line.md` (at bf400096)
Branch: `docs/log-row-62-headline-800-line`
Workflow: research-plan-implement (no plan-approval gate), then pr-prep Step 0 and its review-fix loop.

## Motive

Row 62 of `docs/decisions/log.md` (the ~400-line review-unit size cap) has two sentences a reader of the row alone gets wrong, both named by the previous row 62 loop (merged at 9320aaf6, Q-405):

- the bold headline says the cap counts lines "counted outside `docs/`", with no mention of `runs/` and `test/skills/*/output/`, which step 1a has left out since a9d02873;
- the 2026-10-15 amendment says "past 800 the loop stops until the user answers a waiver entry", while the review-fix loop now splits first (in /active mode it proposes the split and waits) and waits on a waiver only when no split exists.

## Findings (read at bf400096)

Each claim the amendment makes, with the file and line that bears it:

| Claim in the amendment | Source |
|---|---|
| The count leaves out `docs/`, `runs/` and `test/skills/*/output/` | `workflows/pr-prep.md` line 86 (prose: "leaving out `docs/`", "`test/skills/*/output/` ... and `runs/`", "leaves out all three") and line 91 (the pathspec's three `exclude` entries) |
| Step 1a states the count and its command and governs it | `workflows/pr-prep.md` line 86 (the count) and line 91 (its command); row 62's own 2026-12-02 (Q-376 line B1) amendment says step 1a "is the one place the rule's test and its count command are stated, and it governs if this row's list of directories ever differs from it" |
| The in-loop re-check's limit is ~800, or the limit a waiver set | `workflows/review-fix-loop.md` line 78 ("The unit's limit is ~800 lines (twice the entry cap) until a waiver sets another"); `workflows/pr-prep.md` line 96 |
| Section name "Size re-check (after any iteration and before merge)" | `workflows/review-fix-loop.md` line 76 (the heading) |
| Past the limit, the unit splits before any further fix commit, drift check, re-review or merge | `workflows/review-fix-loop.md` line 80, first sentence |
| /active: propose the split and wait | `workflows/review-fix-loop.md` line 80 |
| /away and autonomous loops: split without asking, into stacked units under the limit | `workflows/review-fix-loop.md` line 80 |
| The loop stops until the user answers a waiver entry only when no split exists | `workflows/review-fix-loop.md` line 80 ("Only when no split exists does the loop stop on this unit until the user answers a waiver entry") |
| The 2026-10-15 amendment's quoted sentence and its Q-160 reading that the agent does not split | `docs/decisions/log.md` line 85 (row 62's 2026-10-15 amendment: "past 800 the loop stops until the user answers a waiver entry", "the agent not splitting the unit itself") |
| Log 80 (2026-11-01) superseded that reading | `docs/decisions/log.md` line 103 (row 80: "Supersedes row 62's Q-160 reading that the agent never splits past 800"); also `workflows/review-fix-loop.md` line 82 ("The /away split replaced Q-160's reading ... (restriction audit row K37, 2026-11-01)") |

Do the two workflows disagree? No. `workflows/pr-prep.md` step 3's size re-check (line 247) says "Past ~800 lines (or the limit a waiver set), split the unit, and ask the user for a waiver only when it cannot be split" and names `review-fix-loop.md` § Size re-check as the owner of the rule; it omits the /active "propose and wait" detail but does not contradict it. Step 6c (line 461) and the Phase 1 checklist (line 290) agree on the ~800 limit. Step 1a (line 96) says the entry gate checks once and the loop re-runs "the same count", tolerating ~800 or a waiver's limit.

Revisit trigger (criterion 4): row 62's triggers ("Revisit if stacking overhead dominates small features" and the replacement "revisit if two or more units need a waiver past the in-loop ~800 re-check within any 14 days") are untouched; the change only inserts text before the row's references column.

## Gotchas

Failure-pattern grep: no matches found

(Command: `grep -inE 'decisions/log|log\.md|size.?gate|size.?cap|pr-prep.*1a|stale.?record|amend|headline' docs/failure-patterns.md`.)

## Design choices

No choice with three or more viable options. One-line notes:

- Placement: at the end of the rationale column, after the row's existing 2026-12-02 (Q-376 line B1) amendment, the form every earlier amendment uses; the headline and the 2026-10-15 text stay as written (brief criterion 2).
- Wording: names the three left-out directories but not the pathspec, and points at step 1a as governing (constraint S3: one source of truth per rule); quotes the review-fix-loop section heading verbatim; cites no line numbers (review-fix-loop's fix discipline: cite records by path and name).
- Parenthetical: `(log 80; the headline and the 2026-10-15 stop)`, since log row 80 is the decision that changed the stop, and no new owner answer is involved.

## Plan

1. Append one `**Amended 2026-12-02 (...)**` sentence group to row 62's rationale column.
2. Review: `/code-review` passes with the fact-check stage, `--loop-pass` on all but the final confirming pass; review files in scratch (docs-only unit).
3. Run `scripts/hermeticity-lint --root .` and `scripts/health-check.sh`.
4. Set the brief's Status to done in the final change.

## For the dev cycle

- The two workflows agree on the ~800 rule; no disagreement to file.
- Row 62 now carries two amendments dated 2026-12-02, told apart by their parentheticals.
