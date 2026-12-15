Commit: f6793415

# Test Strategy: research/fix-drift-unverified-claim-score

(Returned as a message by the test-strategy agent of review pass 1; saved by the orchestrator, condensed.)

**Scope:** `git diff 73dcbd30..HEAD`: the four research scripts, their data, and the doc numbers resting on them.
**Lens:** which checks let a reader trust the doc's numbers. `test/` is outside the brief's Paths, so every recommendation is a self-check inside a script under `runs/fix-drift-unverified-score-2026-12-15/` or a recorded output file.

## Test Conventions

`build-replay-table.py:39-41` already exits on an ID mismatch; `rates.py:88-91` prints an exact Fraction. Probe: all four scripts regenerate their committed outputs byte for byte; the recorded IDs match (65 each); all 13 SAME groups are verdict- and severity-consistent; every raw "unverified" line was extracted; the 50 `findings.json` entries with `domain == "unverified claim"` equal the 50 `parsed=True` rows. The current data passes every check below; the gaps concern catching an error in later edits.

## Untested Paths Touched by the Change

- **G1** doc :35, 122, 135, 137, 139, 145, 171, 175: numbers no script prints (the -G count, "four … nothing but this check", "15 of 104", "1.3 a week"/"12 weeks", "about 9 a week", 94/103, "about 5 in 6"). All four Stage-1 Incorrect verdicts fall here.
- **G2** `rates.py:19-23`: a misspelt verdict counts in `rows` but in no bucket (no `h + w + t == len(rs)`).
- **G3** `rates.py:15-17`: `recorded-rows.tsv` is never read, so a row with no verdict line drops silently.
- **G4** `rates.py:60-85`: a SAME ID matching no row is ignored; the kept member is the first in file order.
- **G5** `rates.py:47-49`: the `cycle` set is not checked for 19 recorded IDs.
- **G6** `build-replay-table.py:11-28, 49-50`: a wrong row missing from SEVERITY/ALSO_FOUND gets an empty value silently.
- **G7** `extract-replay-rows.py:20-26, 36`: a row in another layout is skipped silently.
- **G8** `rates.py:54-57` and doc :104-122: "also found by" is free text, so "caught by nothing else" is tallied by eye (how four-against-five got in).
- **G9** doc :65-86 against `rates.txt`: tables copied by hand.

## Recommended Tests

1. **Record the search counts as command output** (`searches.txt` plus `searches.sh.txt`). Closes G1 (80, 160). Priority high. Severity Medium. Cites FP-153 (`counts-written-from-recollection-not-command-output`). Evidence: doc :35 `The last search lists 160 commits.`
2. **Have rates.py print every derived number the doc uses**: the material-only rate, the uncaught-wrong count from a normalized `caught_elsewhere` column, the line-number share on one denominator, per-week rates from fixed dates, the replay cost. Closes G1, G8. Priority high. Severity Medium.
3. **Input-integrity assertions at the top of rates.py**: verdict vocabulary and `h + w + t == len(rs)`; severity iff wrong; recorded-rows IDs equal recorded-verdicts IDs; `len(cycle) == 19` and a subset of recorded IDs; every SAME ID exists and members agree on (verdict, severity). Closes G2–G5. Priority medium. Severity Low.
4. **build-replay-table.py dicts agree with the verdicts**: `set(SEVERITY) == wrong == set(ALSO_FOUND)`. Closes G6. Priority medium. Severity Low.
5. **Cross-check the extraction** against `findings.json` and the raw text. Closes G7. Priority low. Severity Low.
6. **Doc-against-rates consistency check** (optional). Closes G9. Priority low.

All Legibility-target: for-author.

## What NOT to Test

A bats suite under `test/` (out of Paths, frozen corpus); the per-row verdicts (judgments); whether a SAME group is the same sentence (semantic); `cell()` cosmetics; the 61-run breakdown (a documentation gap).

## Coverage Gaps Beyond Current Scope

`harness-feedback.py pending` exit code on an unreadable file; FP-211's parser drop in `lite-review.py`.

## Summary

The highest-value step is to stop writing derived numbers by hand: record the git counts and have `rates.py` print the rest, which closes the class behind all four Incorrect verdicts. The input assertions come second. None of the gaps threatens the keep-the-class recommendation.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a test-strategy report in the skill's format (named gaps G1, G2...), returned as your final message."
- Answered: yes
- Out of scope: bats tests under `test/`; re-scoring verdicts.
- Escalate: nothing
- Decisions I made: counted the hand-derived numbers as a test gap because the fix is mechanical; verified reproduction by probe before calling gaps latent.
