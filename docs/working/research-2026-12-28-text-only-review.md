# Research: a lighter review for text-only changes

Roadmap, Next item 3 (owner request, 2026-12-28). Branch `feat/text-only-review`, 2026-12-28.

## Question

Which smaller review of a change to instructions or documents keeps the findings that changed
the merged text, and what does it cost?

## Method

Five merged branches whose changes outside `docs/`, as reviewed in their three passes, are
Markdown and tests that pin it. (`feat/loop-spend-approval` took two unrelated test fixes later.) Each had
three review passes: one fact-check run in the first, three planned in each later one, with the
security and API-consistency critics.

- **Findings**: the red and amber rows of each branch's rubric in `docs/reviews/` that led to a
  change in the merged text outside `docs/` (skills, workflows, guides). Left out: faults only in
  the branch's own records, in a commit message or in a test, rows closed without a change, and
  green rows. The pass is the one the row names.
- **Cost**: `scripts/loop-spend.py` on each review agent's log, weighted tokens. The builder's own
  tokens are not in it.
- **One run instead of three**: a fact-check finding counts as the share of that pass's finished
  runs that raised it. A critic's finding counts as 1, since each critic ran once in either case.

The first pass already ran one fact-check, so for passes 1 and 2 the replay is what would have
happened, but for that share. Pass 3 also depends on the fixes made after pass 2.

## Findings by pass

| Branch (merge) | Pass 1 | Pass 2 | Pass 3 |
|---|---|---|---|
| `feat/loop-spend-approval` (ecd983c8) | A1, A2, A4, A5, A6, A8, A10 | **R1**, A12, A13, A14 | A15, A16, A18, A19 |
| `docs/push-rule-in-workflows` (07d589a6) | A1, A2 | A10 | none |
| `fix/review-briefs-installed-skills` (20fe7a97) | A1, A2, A3 | A9, A10 | none |
| `feat/dev-cycle-skill-read-back` (6b161953) | A1 | none | none |
| `feat/merge-entry-open-points` (a541fadf) | A4 to A10 | **R1**, A13, A14 | A15, A16 |
| Total, 36 | 20 | 10 | 6 |

The first branch's follow-up pass on a later commit is left out. The last branch's pass 2
stopped early: two of three fact-check runs reported and no critic ran.

With one fact-check run, pass 2 keeps about 9 of its 10. Every run that finished raised the claim
behind each red (three of three, though only one called it Incorrect; two of two). The last
branch's A13 and A14 were each raised by one of two runs. Pass 3 keeps about 4 of its 6: three
came from critics, and A18, A19 and the last branch's A16 were each raised by one run of three.

## Candidates

| Candidate | Faults kept, of 36 | Reds kept, of 2 | Review cost, M weighted (share) |
|---|---|---|---|
| As it was: three passes, 1 + 3 + 3 fact-check runs | 36 | 2 | 26.0 (100%) |
| (a) one fact-check, security, API consistency; one pass | 20 | 0 | 5.3 (20%) |
| (b) the same, a second pass only after a red | 20 | 0 | 5.3 (20%) |
| (c) `scripts/lite-review.py --mode full` alone | 0 | 0 | not measured; five calls |
| (d) (a)'s agents, a second pass after fixes to the text, a third after a red, or three or more reds and ambers in the text, in the second | about 33 | 2 | 12.9 (49%) |

- **The rule as built covers four of the five.** The review of this branch added a condition that a
  changed settings file means the full review, and `feat/loop-spend-approval` changed
  `docs/dev-cycle.md`. The table replays (d) on all five. On the four it covers, (d) keeps about 19
  of 21 faults and the one red, for 8.9 of 19.4M (46%); (a) keeps 13 and no red, for 20%. Over all
  five, with that branch reviewed in full, about 34 of 36 are kept for 15.5M (60%).
  Two of the four are arguable: `docs/push-rule-in-workflows` changed `gh` and `git` commands that
  no test runs, and `feat/merge-entry-open-points`, which holds the one red, has a test that also
  runs an answer check the new text does not quote.
- (b) equals (a) here because no first pass found a red. Both reds came in second passes. One, on
  `feat/loop-spend-approval`, was in text that the first pass's fix had added. The other, a git
  command that missed some merges, was in the original text.
- (c) was run on 2026-12-28 on the first commit of each branch, once each, with the installed
  script: 3, 1, 1, 2 and 0 findings, none of them one of the 36. This is one run of one model.
- In both branches with a red in pass 2, pass 3 found more in the merged text. In the three
  without, pass 3 found only green rows and faults in the records.
- A red alone is a weak trigger for the third pass. On `feat/loop-spend-approval` one of three runs
  called R1 Incorrect and two called it Mostly accurate, an amber. With that trigger pass 3 would
  run there one time in three, for about 31 of 36 faults at 46%. So a count is a second trigger:
  that pass raised four faults in the text whichever run is used (R1 and A14 were raised by all
  three, A12 and A13 by critics), and the three branches that needed no third pass raised one, two
  and none. The first review pass of this branch found this. Its only case is the branch the rule
  now excludes; on the other four it changes nothing.
- The fault the roadmap item names, a [2] announced as a stop while the loop ran on (A15 of
  `feat/loop-spend-approval`), is kept: critics raised it in pass 3. (d) runs that pass there, and
  the rule as built gives that branch the full review.

## Costs behind the table

M weighted, per pass. "Now" is what was spent; "(d)" uses the mean fact-check run of that pass,
without the performance and tech-debt critics and the submitted-claims check.

| Branch | Now: 1, 2, 3 | (d): 1, 2, 3 |
|---|---|---|
| `feat/loop-spend-approval` | 1.31, 2.70, 2.64 | 1.31, 1.33, 1.34 |
| `docs/push-rule-in-workflows` | 0.82, 1.61, 1.54 | 0.82, 0.80, none |
| `fix/review-briefs-installed-skills` | 1.17, 1.75, 2.04 | 1.00, 0.80, none |
| `feat/dev-cycle-skill-read-back` | 0.82, 1.90, 1.92 | 0.82, 0.90, none |
| `feat/merge-entry-open-points` | 1.32, 1.84, 2.63 | 1.32, 1.31, 1.12 |

The last branch's second pass had no critics; its (d) figure takes theirs from pass 3. One of its
fact-check runs hung, so its 1.84 and the 26.0 total are floors.

## Limits

- Five branches, all in this repo, and (d) was chosen after seeing them. Expect somewhat less on
  others. What the full review itself missed is not counted.
- No branch had a clean first pass, so ending the loop after one, which the rule allows, is not
  tested here. No branch's first pass found a red either.
- What counts as a change to the merged text is one reader's reading of the rubrics.
- A submitted-claims check, when a critic asks for one, adds 0.1 to 0.3M a pass to (d).

## Design

- **What is text-only** is decided by path, with a command that prints `full` for anything it
  does not know, and then by reading the diff. The whole branch is judged, so a
  documents-only fix on a code branch does not get the smaller review.
- **Security stays.** An earlier count found that it alone raised 78 of 391 findings in document
  loops (`docs/working/research-2026-12-22-fix-discipline-passes.md`). Performance goes: by the
  roadmap's reading of that count, dropping it would lose 1.
- **Where it is stated**: the scope and the agents in `skills/code-review/SKILL.md`, the number of
  passes in `workflows/review-fix-loop.md`. `workflows/pr-prep.md`, its quick reference and the
  build loop's prompt (`scripts/build-loop.sh`) point there. How a wrong instruction is rated is in
  `skills/code-review/references/rubric.md`, and step 7 of the dev-cycle skill says "text-only" in a
  merge entry. The prompt had to change: it tells
  each loop to make three fact-check runs in the last pass.
- **Roll-out**: sessions and build loops follow the installed copies, so this starts with the
  release that carries it.
