# Code Fact-Check Report

**Repository:** claude-workflows
**Commit:** 064f4614
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff main...HEAD` and the commit message
**Checked:** 2026-12-23
**Total claims checked:** 27
**Summary:** 17 verified, 6 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

Condensed by the orchestrator from the returned report: the ten claims that needed attention are listed; the verified ones are named in one line each. The confirming pass replaces this file.

## Incorrect

- **Claim 6** (research doc, "Prior art"; Medium confidence): "one survivor per fixture". The old skill-arm reports say "4 of 12 survived", "4 of 13 survived" and "4 of 14 survived". What holds: one of the user's listed options is clearly favoured.
- **Claim 10** (research doc, "What goes and what stays"; Medium): glyphs "repeated the words beside them". True of the risk column only; elsewhere the glyph was the rating ("● 2–4 days" against "◐ 3–5 days").
- **Claim 12** (same section; High): the fixtures "cannot test" the runner-up part. The old dd1 and dd3 reports show it.
- **Claim 25b** (commit 064f4614, Notes; Medium): the same statement as claim 6.

## Mostly accurate

- **Claim 5**: record 036's "scorecard" is that of its own past DD run.
- **Claim 11**: the structure gate checked more than agreement between views; the soft-constraint count, coverage order and cost breakdown were dropped without a row.
- **Claim 17** (`patterns/requesting-user-input.md:93`): on Path B the block holds the comparison too. Predates the branch.
- **Claim 20b** (`workflows/divergent-design.md:261-268`): two example hypotheses drift from the required form.
- **Claim 21** (`workflows/divergent-design.md:249`): step 5 reuses the stress-test results, not the hypothesis.
- **Claim 24** (`workflows/divergent-design.md:286`): "the block's first line" is no listed requirement.

## Verified

1 section length; 2 inventory of removed parts and checks; 3 other survivors' hypotheses absent from the old reports; 4 Path B and step 5 inputs; 7 failure-pattern grep (executed); 8 example subject in no fixture; 9 stamp does not cover the workflow (executed); 13 no link to the old heading; 14 repo search (executed); 15 pr-prep's order; 16 the pattern doc's Path B bullet; 18 no leftover reference in the workflow; 19 `matrix-analysis` scale and columns; 20a example consistent; 22 recommendation line matches the checks (executed); 23 Paths A, B and C keep their meaning; 25a commit body.

## Goal-Alignment Note

- Answered: yes
- Out of scope: whether the trim is a good idea; whether models follow the new text
- Escalate: fix claims 6 and 12 before writing the fixture comparison (done)
