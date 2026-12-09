Commit: 687f1d8a

# API Consistency Review — fix/counts-refusal-tests-and-comment (pass 2)

**Scope:** `git diff 4341c2c9..687f1d8a` (scripts/questions.sh: the new `\037` file refusal in `cmd_counts`, its in-loop comment, the counts header's refusal list, the archive_dates comment; test/scripts/questions-counts.bats: one new case; docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md). The pass-1 review reports and rubric added in this range are context, not under review.
**Date:** 2026-12-09
**Based on:** code-fact-check k=1 pass 2 (as relayed in the brief); pass-1 report docs/reviews/api-consistency-review-2026-12-09-counts-refusal-p1.md; rubric docs/reviews/code-review-rubric-2026-12-09-fix-counts-refusal-tests-and-comment.md

## Baseline Conventions

- **Refusal shape (counts).** Every counts refusal goes through `die` (scripts/questions.sh:95, `  ✗ questions.sh: …` on stderr, exit 1) and ends `; nothing counted`. Entry-level refusals start with the ID and end `— run: $QS_CMD check` (:973, :975, :976). File-level refusals name the file and carry no pointer: `cannot read $file; nothing counted` (:960), `cannot read the git history of $ARCHIVE; nothing counted` (:952). The archive-answer refusal (:1007) names the entry and uses `basename`.
- **"holds a <byte>" file refusal.** The only sibling is in scripts/lib/board-answer.sh:252: `nope "$f holds a carriage return, which the board does not rewrite"`. It is file-level, gives the reason as a trailing clause, and has no locator.
- **`\037` as an in-script separator.** scripts/dev-cycle.sh:360-363 already reads US-separated records with `IFS=$'\037'`, for the same reason given here ("`read` would collapse an empty tab field").
- **Documented contract.** The counts header comment (:870-885) lists every refusal class, and the digest relies on it (skills/dev-cycle/SKILL.md:1122 pastes the output unchanged, and a refusal means nothing gets pasted).
- **Test naming.** The refusal cases are named `counts refuses <input> …`, with a `by ID` / `naming the entry` / `instead of <silent failure>` suffix (test/scripts/questions-counts.bats:103-204).

## Name-Pattern Audit

The diff adds no subcommand, flag, function, row field or exit code. It adds one refusal message, one documented refusal class and one test name. Those are the strings that consumers and maintainers match on.

| New name / string | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `<file> holds a \037 byte, counts' field separator; nothing counted` | refusal message | `cannot read $file; nothing counted`; `$f holds a carriage return, which the board does not rewrite` | `scripts/questions.sh:960`, `scripts/lib/board-answer.sh:252` | Consistent. It is file-level, uses the full `$file` like :960, follows the `holds a <byte>` + reason shape from board-answer, and ends with the `; nothing counted` suffix. Omitting `— run: check` matches the other file-level refusals. |
| header clause "a file it cannot read or that holds a \037 byte (its field separator)" | documented refusal class | "a file it cannot read", "a duplicate ID", "a missing slug" | `scripts/questions.sh:879-883` | The position in the list is consistent. The scope is overstated (Finding 2). |
| `counts refuses a file holding its field separator byte instead of shifting fields` | bats test | `counts refuses an unreadable questions file instead of printing an empty table` | `test/scripts/questions-counts.bats:157` | Consistent. It uses the same `refuses <input> instead of <failure>` form. |

## Findings

#### 1. The new code comment and the research doc name `check` as the backstop for a tab inside a field, but a tab in Status passes `check` and counts still miscounts it

**Severity:** Minor
**Location:** `scripts/questions.sh:964-966`; `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md:21`
**Move:** 3 (consumer contract / documentation drift), 7 (asymmetry with `check`)
**Confidence:** High (executed; agrees with fact-check pass 2)
**Legibility-target:** maintainer of questions.sh

Evidence (code):
```
        # already in the file would shift fields unseen, so it stops the count
        # (a tab inside a field still splits it, as before; `check` refuses
        # that). The substitution is cheap only under the LC_ALL=C set above.
```
Evidence (research doc): "Residual, unchanged from main: a tab typed inside a field still splits it; `check` refuses those shapes."
Evidence (probe at 687f1d8a, live entry `### Q-022 · pick-me`, `**Status:** OPEN<TAB>merge-x`):
```
-- counts
rc=0
| merge | 1 | 0 | 0 | - | - |
-- check
rc=1      (its only ✗ line: "index is stale — run: … index")
```
The header contract (:882) says "a Status other than OPEN or ANSWERED stops the count". A tab in Status breaks that contract silently: the entry moves from `real choice` to `merge` and counts exits 0. `check` names no entry problem either. This happens on main too, so it is not a regression. What is new in this range is the comment telling the next maintainer that `check` covers it, which is the same overstated invariant that pass-1 Finding 1 flagged for `\037`. A tab in the slug does get caught by `check`'s heading regex, so the claim holds for some fields and fails for Status.

**Recommendation:** Reword both places to say what holds. For example: "a tab inside a field still splits it, as on main; `check` catches it in the heading, not in Needs". Optionally, file the Status case with the pass-1 Finding 3 follow-up, which fixes the delimiter in parse_entries' row contract. Do not widen the `\037` guard to tabs on this branch: a tab in summary prose is legitimate, so a tab guard would need the contract fix anyway.

#### 2. The documented refusal list says "a file … that holds a \037 byte" and "by ID", but the guard scans only the parsed fields and names no ID

**Severity:** Minor
**Location:** `scripts/questions.sh:879-883` (header), against the guard at `:967`
**Move:** 3 (documentation drift on the contract), 8 (when the refusal fires)
**Confidence:** High (executed)
**Legibility-target:** digest reader who hits the refusal; maintainer of questions.sh

Evidence (header):
```
# with no archive commit is listed as undated, and a file it cannot read or
# that holds a \037 byte (its field separator), a duplicate ID, a missing
# slug or a Needs line with a route outside ROUTES, an Opened that is not a
# date or a Status other than OPEN or ANSWERED stops the count, by ID
```
Evidence (guard): `[[ "$entries" != *$'\037'* ]] || die "$file holds a \\037 byte, counts' field separator; nothing counted"`. Here `$entries` is parse_entries' output (ID, route, Opened, Status, slug, first summary line), not the file.
Evidence (probes at 687f1d8a):
- `\037` in a later body line: counts printed the table and exited 0.
- `\037` only in the summary line: counts refused, although nothing shifts because the summary is read into `_`.

Both behaviours are acceptable: a byte that is never parsed cannot shift a field, and refusing the summary case is fail-closed. The documented contract describes neither. A reader who sees the refusal will look anywhere in the file, and a reader of the header will expect a body-line `\037` to stop the count. The trailing "by ID" now covers two file-level refusals that name a file. That was already true for "a file it cannot read" on main, and this range extends it.

**Recommendation:** Narrow the clause to match the guard, for example "a file whose headings, Needs lines or first prose lines hold a \037 byte (its field separator)". Move the two file-level classes out from under "by ID", for example "a file it cannot read or … stops the count; a duplicate ID, … stops it by ID".

#### 3. The archive_dates comment's "that same local date" reads as if Opened equals the archiving commit's date

**Severity:** Minor
**Location:** `scripts/questions.sh:889-895`
**Move:** 3 (documentation of the "No wait" line's cause)
**Confidence:** Medium (it is a reading ambiguity; fact-check pass 2 rated it "mostly accurate, antecedent ambiguous")
**Legibility-target:** maintainer of questions.sh / digest reader investigating a "No wait" line

Evidence:
```
# archive: its earliest author date (in the author's own offset, the
# archiving commit's local date), the older commit on a tie (git log lists
# newest first). An entry's Opened is usually that same local date, but the
# cycle has written some from its UTC iteration stamp instead (Q-416), so the
```
The only date named just before "that same local date" is "the archiving commit's local date". Read literally, the comment says Opened usually equals the answer date, which would make every wait 0. The intended meaning, which the research doc states, is that Opened is usually written in the same clock, local time, on the day the entry was opened. Commit 83bf05d8's body repeats the slip ("Opened is usually the archiving commit's local date"); fact-check pass 2 marked that Incorrect. A commit body cannot be amended without a rewrite, so the code comment is the place to get this right. The body's "This corrects the body of 15b761a0 too" is likewise only true by way of the comment and the research doc.

**Recommendation:** Say "An entry's Opened is usually a local date too (the opening commit's), but the cycle has written some from its UTC iteration stamp …". Leave the commit body as it is.

#### 4. The new refusal gives no locator, and `check` cannot supply one when the byte sits in a summary

**Severity:** Informational
**Location:** `scripts/questions.sh:967`
**Move:** 4 (error consistency / helpfulness)
**Confidence:** High (executed)
**Legibility-target:** whoever runs the digest and gets the refusal

Evidence (probe, `\037` only in the summary line):
```
  ✗ questions.sh: …/docs/working/questions.md holds a \037 byte, counts' field separator; nothing counted
-- check
(no entry-level ✗ line)
```
Dropping `— run: check` is correct. `check` finds a Status-borne `\037` indirectly (`invalid status 'OPENmerge-x'`, the bats case's shape) and a slug-borne one through its heading regex, but it says nothing about a summary-borne one. The refusal names neither an ID nor a line, so the operator has to hunt for an invisible byte. The board-answer precedent (`holds a carriage return`) has no locator either, so this is consistent and not a defect. It is the one refusal in counts with no next step.

**Recommendation:** Optional: append a locator such as `(find it: grep -n $'\x1f' FILE)`, or name the first ID whose row holds the byte. Either keeps the `; nothing counted` shape.

## What Looks Good

- **Pass-1 Finding 1 was resolved by the fail-closed option.** A `\037` in a parsed field now refuses before any field is read. The bats case pins the exact message substring, exit 1, and the absence of a `| merge |` row. The fact-check confirmed that the case fails at 4341c2c9 and passes at HEAD.
- **The message matches its nearest siblings.** It uses the same `$file` form as `cannot read $file`, the same `holds a <byte>, <reason>` form as board-answer.sh:252, and the same `; nothing counted` suffix. It correctly omits the `run: check` pointer that only the entry-level refusals carry.
- **The documented refusal list was updated in the same change.** The header (:879-880) now lists the new class, so the code-to-contract gap that pass 1 found is not reopened by a new, undocumented refusal.
- **Pass-1 Finding 2 was addressed.** The archive_dates comment now states the UTC case as the exception and cites Q-416, which matches the conditional wording of the in-loop comment at :1001-1004. Finding 3 covers the one wording slip.
- **No change for valid inputs.** The table, the trailing lines, the flags and the exit codes are unchanged. The guard is one string test on rows already held in a variable.
- **The separator choice has precedent.** scripts/dev-cycle.sh:360 already uses `\037` for the same reason.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The comment and research doc say `check` refuses a tab inside a field; a tab in Status passes check and counts miscounts it (also on main) | Minor | `scripts/questions.sh:964-966`, research doc :21 | High |
| 2 | The header says "a file … that holds a \037 byte … by ID"; the guard scans only parsed fields and names a file | Minor | `scripts/questions.sh:879-883` | High |
| 3 | "that same local date" reads as Opened = archiving commit's date (the commit body 83bf05d8 says so outright) | Minor | `scripts/questions.sh:889-895` | Medium |
| 4 | The new refusal has no locator, and `check` is silent on a summary-borne `\037` | Informational | `scripts/questions.sh:967` | High |

## Overall Assessment

The range is consistent with the public-surface conventions of questions.sh. The new refusal follows the file-level refusal shape and the existing "holds a <byte>" precedent, the documented refusal list was updated alongside it, valid inputs produce the same output, and the only behaviour change turns a silent miscount into a refusal. The four findings are all about prose describing the contract, and each can be fixed in place in a line or two:
- a comment and the research doc name `check` as a backstop it is not, for a tab in Status
- the header overstates the guard's scope and the "by ID" wording
- one antecedent in the archive_dates comment is misleading

None of them breaks a consumer. The tab-in-Status miscount is pre-existing and belongs with pass-1 Finding 3's row-contract follow-up, not on this branch.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/api-consistency-review-2026-12-09-counts-refusal-p2.md (Commit: 687f1d8a at top), structured per the api-consistency-reviewer skill."
- **Answered:** Is the pass-2 range's public surface (the new counts refusal message, the documented refusal list, the comments describing the contract) consistent with existing conventions and safe for the digest? Yes. There are 3 Minor findings and 1 Informational finding, all wording, and no Breaking or Inconsistent findings.
- **Out of scope:** Fixing the tab-in-Status miscount (pre-existing on main; it belongs to the parse_entries row-contract follow-up from pass-1 Finding 3). The sibling readers (check, index, open, migrate). Exploitability of crafted bytes (security-reviewer; constraint S1). Rewriting commit 83bf05d8's body.
- **Escalate:** Nothing needs the owner. The Status-tab case should go on the roadmap with the pass-1 Finding 3 follow-up.
