Commit: f6793415

# API Consistency Review: research/fix-drift-unverified-claim-score

(Returned as a message by the api-consistency-reviewer agent of review pass 1; saved by the orchestrator, condensed.)

**Scope:** `git diff 73dcbd30..HEAD` (one commit, f6793415): the research doc, four scripts and seven data/output files under `runs/fix-drift-unverified-score-2026-12-15/`.

## Baseline Conventions

Run data under `runs/<name>-<date>/`, kebab-case names, `.sh.txt` drivers, plain `.md` markdown; `findings.json` fields `path`, `lines`, `severity` (High/Medium/Low), `domain`, `title`, `description`; rubric row IDs `R<n>`/`A<n>`/`C<n>`/`U<n>`; research docs in practice carry `Failure-pattern grep:` under `## Gotchas` and a `## For the dev cycle` section; owner questions follow the global grammar (Needs, one-line question, Read, four-column table, Interim, If the answer differs), with the closest sibling at `docs/working/research-2026-12-15-fix-drift-replay.md:139-160`.

## Findings

1. **The owner question mixes two denominators** (Minor, High, for-author). doc :171,175,11. "83 of 96 distinct" and "one in seven" against option [1]'s "about 5 in 6" (94/113). Two fact-check Incorrects (4 vs 5; 12 vs ~16 weeks) also land in the entry. Recommendation: one denominator (distinct claims, about 6 in 7); carry the corrected numbers.
2. **The owner question departs from the grammar and its sibling** (Minor, Medium, for-orchestrator-synthesis). doc :167-179: no heading, no `Needs:`, no `Read:` link for R43, no `If the answer differs`. Recommendation: `### Owner question:` heading, `Needs: you: judgment`, a Read line, an If-the-answer-differs bullet.
3. **`severity` means two things** (Minor, High, for-author). `replay-rows.json` keeps the model's Low/Medium; `build-replay-table.py:10-16,44` writes minor/material under the same name. Recommendation: rename the scored column (e.g. `wrong_extent`) or keep the model's value beside it.
4. **Shape labels in three spellings; "other file's contents" collides with "other"** (Minor, High, for-author). `build-replay-table.py:29` `SHAPES = {"contents": "other file's contents", ...`; the doc uses the brief's "Another file's contents". Recommendation: the brief's spellings in the data; one label for the not-recorded rows.
5. **Recorded IDs R01–R65 reuse the rubric's `R<n>` namespace** (Minor, Medium, for-author). doc :116-117 cite "rubric R1" and "(R25)" in the same table. Recommendation: a prefix no rubric uses (e.g. `L01`), or at least gloss R43 in the owner entry as a row of appendix A2.
6. **Replay and recorded data are stored asymmetrically, and the doc's file list omits half the pipeline** (Minor, High, for-author). Dicts vs TSV columns; headerless vs headed; the doc :185-192 never names `replay-rows.json`, `replay-verdicts.tsv`, `build-replay-table.py`, `appendix.md.txt`, nor the run order. Recommendation: list all files and the order (extract → build table → rates, appendix, from the run dir).
7. **Header follows sibling practice, not the RPI template** (Informational, High, for-orchestrator-synthesis). No change needed; the gap is repo-wide.
8. **`appendix.md.txt` introduces a new suffix** (Informational, Medium, for-author). Rename to `.md` or name it in the doc.
9. **`range` and `prose_at_B` mix markers into git-looking values** (`..aa8a818c`, `~…(inferred)`) (Informational, Medium, for-author). Acceptable for a one-off.
10. **Option [3] bundles an independent recording change with a deferral** (Informational, Low, for-orchestrator-synthesis). Consider filing the recording change as roadmap work.

## What Looks Good

Run dir, doc and script names follow conventions; uniform `Usage: python3 -I` docstrings; `build-replay-table.py:39-41` refuses an ID mismatch; the extraction keeps parser-dropped rows (FP-211); the appendix is reproducible; the owner table has the four required columns, states the status quo as an option and glosses Q-194 [2]; the `Failure-pattern grep:` line is in gate form.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Owner entry mixes 83/96 and 94/113; fact-check's 5 and ~16 weeks land here | Minor | doc :171,175 | High |
| 2 | Owner question lacks heading, Needs, Read, If the answer differs | Minor | doc :167-179 | Medium |
| 3 | `severity` reused with two meanings | Minor | build-replay-table.py:10-16,43-49 | High |
| 4 | Shape labels in three spellings | Minor | build-replay-table.py:29-30, TSVs, rates.txt | High |
| 5 | R01–R65 collide with rubric `R<n>` | Minor | doc :106-120,198-327 | Medium |
| 6 | Storage asymmetric; doc omits 4 files and the run order | Minor | run dir, doc :185-192 | High |
| 7 | Header follows siblings, not the template | Informational | doc :3-6 | High |
| 8 | `.md.txt` suffix | Informational | appendix.md.txt | Medium |
| 9 | Markers inside git-looking values | Informational | recorded-rows.tsv | Medium |
| 10 | Option [3] bundles two axes | Informational | doc :177 | Low |

## Goal-Alignment Note
- Success criterion (restated verbatim): "an API-consistency review in the skill's format, returned as your final message."
- Answered: yes
- Out of scope: correctness of the numbers (fact-check); code quality, performance, security.
- Escalate: nothing
- Decisions I made: treated the owner and the dev cycle as the owner question's consumers; rated the template gap and `.md.txt` Informational.
