Commit: 4cdad66f

# API Consistency Review — fix/counts-refusal-tests-and-comment (final confirming pass)

**Scope:** full branch, `git diff main...HEAD -- scripts test docs/failure-patterns.md docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md` at 4cdad66f
**Date:** 2026-12-09
**Based on:** docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-final.md (k=3 merged); prior passes api-consistency-review-2026-12-09-counts-refusal-p1.md and -p2.md; rubric docs/reviews/code-review-rubric-2026-12-09-fix-counts-refusal-tests-and-comment.md

## Baseline Conventions

The public surface is `questions.sh counts`: its table and trailing lines, which the weekly digest pastes verbatim (skills/dev-cycle/SKILL.md:1122); its refusal messages; the refusal list in the header comment (scripts/questions.sh:870-883); and the `parse_entries` row (`ID<TAB>route<TAB>date<TAB>status<TAB>slug<TAB>summary`, scripts/questions.sh:218-229), which other subcommands also read.

What existing code establishes:
- **Refusal shape in `counts`.** Every refusal goes through `die` and ends in `; nothing counted`. Entry-level refusals start with `$id:` and end with `— run: $QS_CMD check` (:979, :981, :982). File-level refusals name the file (`cannot read $file; nothing counted`, :960) or its basename (`$(basename -- "$ARCHIVE") cannot be read for $id's answer (...)`, :1013) and send no `check` pointer.
- **Raw ID field in messages.** The refusals print `$id` as parse_entries produced it, even when it is malformed. A heading `### Q-110 x · ok` is refused as `Q-110 x: malformed Needs line ...` (probe at 4cdad66f).
- **Non-whitespace separator for `read`.** scripts/dev-cycle.sh:360-363 already uses `IFS=$'\037'` for this reason ("`read` would collapse an empty tab field"). scripts/lib/runtime-log.sh:63-68 uses `\037` as a marker.
- **A "holds a <byte>" refusal.** scripts/lib/board-answer.sh:252: `"$f holds a carriage return, which the board does not rewrite"`.

## Name-Pattern Audit

The diff adds no new subcommand, flag, function, variable, output column or exit code. Its only new public string is one refusal message.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `<ID>: a \037 byte, counts' field separator, in its heading, Needs line or summary in <file>; nothing counted` | refusal message | `$id: no slug in its heading; nothing counted — run: …check`, `cannot read $file; nothing counted`, `$f holds a carriage return, …` | `scripts/questions.sh:960,981`, `scripts/lib/board-answer.sh:252` | Consistent. It leads with `$id:` and ends in `; nothing counted` like the entry-level refusals. It names `$file` the same way as `cannot read $file`. It leaves out `run: check` because `check` is silent on a `\037` in a summary (p2 F4). |
| `FP-209` | failure-pattern ID | `FP-207`, `FP-208` | `docs/failure-patterns.md:349-350` | Consistent. It uses the next ID and the same `symptom:/cause:/fix:/ref:` grammar, with an existing cause tag (`delimiter-handling`). |
| test names (3 `@test`) | test case | `counts refuses …` cases | `test/scripts/questions-counts.bats:103-165` | Consistent. Each uses the `counts refuses …` phrasing and sits with the other refusal cases. |

## Findings

#### 1. The header and the refusal say "in its heading, Needs line or summary", but the guard scans only the fields counts reads

**Severity:** Minor
**Location:** `scripts/questions.sh:879-881` (header), `:972` (message), against the guard at `:969`
**Move:** 3 (documentation drift on the refusal contract)
**Confidence:** High (executed at 4cdad66f; agrees with fact-check Claim 4, Mostly accurate)
**Legibility-target:** for-author

Evidence (header): `# \037 byte (its field separator) in an entry's heading, Needs line or summary, a duplicate ID, …`
Evidence (guard): `if [[ "$entries" == *$'\037'* ]]; then`. Here `$entries` holds parse_entries' six fields only.
Evidence (probes): with `### Q-108 · ok · x\037y` (a third heading part) and with `**Status:** OPEN · x\037` (an extra Needs field), counts printed the table and exited 0. With `\037` in the slug, the ID part or the summary, it refused.

Neither gap can miscount: a byte that parse_entries does not emit cannot shift a field. The wording is broader than the behaviour, though. A reader of the header could expect any `\037` on those lines to stop the count. An operator who gets the refusal for a row with a third heading part could look in the wrong place. Pass 2 (C5) narrowed the wording from "a file" to these three lines. This finding is the last step of the same narrowing. It is not new drift.

**Recommendation:** Optional. Say "in a field counts reads (the heading's ID or slug, the route, Opened, Status, or the summary)" in the header. The message can stay as it is, since it already names the entry.

#### 2. A `\037` in the ID part names a partial or space-padded ID

**Severity:** Informational
**Location:** `scripts/questions.sh:970-972`
**Move:** 4 (error helpfulness)
**Confidence:** High (executed; fact-check Claim 5 annotations)
**Legibility-target:** for-author

Evidence (probes):
```
### Q-104 x\037y · ok  →  ✗ questions.sh: Q-104 x: a \037 byte, …
### Q-105 \037 · ok    →  ✗ questions.sh: Q-105 : a \037 byte, …
```
The message prints the text before the row's first tab, cut at the `\037`, so a byte inside the ID field gives a truncated or space-padded name. The malformed-Needs refusal does the same (`Q-110 x: malformed Needs line …`), so this matches existing behaviour. The shapes are contrived, and `check`'s heading regex refuses them anyway.

**Recommendation:** No change needed.

#### 3. The research doc quotes pass-1 comment wording and leaves out `archive` from the reader list

**Severity:** Informational
**Location:** `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:11`, `:12`
**Move:** 3 (documentation drift)
**Confidence:** High (fact-check Claims 3 and 6)
**Legibility-target:** for-author

Evidence (:11): "So the comment now says Opened is usually the same local date and the cycle has written some from its UTC stamp". HEAD's comment (:891) says "its opening commit's local date". Evidence (:12): "Other `IFS=$'\t' read` loops over `parse_entries` exist in `check`, `index`, `open` and `migrate`". `archive` (:595-608) also reads parse_entries rows. It reads only Status, so an empty slug does not affect it.

This is a working doc, not a consumer contract. It matters only because the C4 follow-up (fixing the separator in the shared row contract) will start from this list of readers.

**Recommendation:** Update :11 to quote "its opening commit's local date", and add `archive` to :12 as unaffected. Either one-line edit is enough.

## What Looks Good

- **Valid-input output is unchanged.** The table, the trailing lines, the flags and the exit codes are unchanged (fact-check: verified, all tests pass). The digest's paste needs no change.
- **The separator follows precedent.** `IFS=$'\037'` matches scripts/dev-cycle.sh:360-363, which gives the same reason. The fix leaves parse_entries' tab-separated row unchanged, so `check`, `index`, `open`, `migrate` and `archive` see the same contract as before.
- **The refusal shape fits its siblings.** It starts with `<ID>:` and ends in `; nothing counted`, and it names the file because the entry may be in either file. It correctly omits `run: check`, because `check` cannot point to a `\037` in a summary. Pass-2 C6, the missing locator, is resolved: the ID now locates the entry.
- **The refusal list is maintained with the code.** Every refusal `counts` can raise is listed in the header, including the new one. The tab-in-Status residual is disclosed in the comment and the research doc rather than claimed as covered (pass-2 A3).
- **The tests pin the contract.** They check exit 1, the exact message substring and the absence of a `| merge |` row. The missing-slug case covers a slug with and without a summary. The `\037` case uses the Status shift that pass 1 showed miscounting.
- **Earlier wording findings are resolved in the code.** The archive_dates comment now says "its opening commit's local date" (p2 F3 / A4). The incorrect commit bodies (15b761a0, 83bf05d8) are history only and corrected by later bodies. No consumer reads them.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | The header and message say "heading, Needs line or summary"; the guard covers only the parsed fields (a third heading part or an extra Needs field passes, harmlessly) | Minor | `scripts/questions.sh:879-881`, `:972` | High |
| 2 | A `\037` inside the ID part names `Q-104 x` / `Q-105 `; matches the existing malformed-Needs refusal | Informational | `scripts/questions.sh:970-972` | High |
| 3 | The research doc :11 quotes pass-1 wording, and :12 leaves out `archive` | Informational | research doc `:11`, `:12` | High |

## Overall Assessment

The branch is consistent with the codebase's conventions. It fixes a real silent miscount without changing the output that `counts` prints for valid input, its flags or its exit codes, and without touching the shared parse_entries row. The new refusal follows the shapes of its siblings in `counts`, and the separator has direct precedent in dev-cycle.sh. All pass-1 and pass-2 API findings are resolved or deliberately deferred (C4, the shared-row-contract follow-up). What remains is one Minor wording gap in the header that cannot cause a miscount, and two Informational notes. None blocks the merge. The tab-in-Status residual is unchanged from main and disclosed in the comment. It belongs with C4.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/api-consistency-review-2026-12-09-counts-refusal-final.md (Commit: 4cdad66f at top), structured per the api-consistency-reviewer skill."
- **Answered:** Yes. The report reviews the full-branch API surface: the output contract, the refusal messages, the header's refusal list and the parse_entries row. It finds no Breaking or Inconsistent issues, one Minor and two Informational.
- **Out of scope:** The sibling subcommands' tab-collapse (check, index, open, migrate, archive; rubric C4), the tab-in-Status residual (unchanged from main), and commit bodies (history).
- **Escalate:** Nothing. Finding 1 is an optional for-author wording fix. If the author skips it, nothing is left that should hold the merge.
