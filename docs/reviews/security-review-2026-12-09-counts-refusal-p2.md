# Security Review — fix/counts-refusal-tests-and-comment (pass 2)

**Scope:** `git diff 4341c2c9..687f1d8a` (scripts/questions.sh `cmd_counts` new `\037` refusal and comments, `archive_dates` comment; test/scripts/questions-counts.bats, one new case; research doc corrections; pass-1 review artifacts). Commits before 4341c2c9 are context only.
**Date:** 2026-12-09
**Based on:** code-fact-check k=1 pass 2, as relayed in the review brief; pass-1 security review `docs/reviews/security-review-2026-12-09-counts-refusal-p1.md`
Commit: 687f1d8a

**Threat model applied:** `git show main:docs/constraints.md` H1 and S1 (the range does not change constraints.md). S1: gates defend against honest slips by a same-uid loop, not a deliberately hostile one. `counts` is a reporting tool feeding the weekly digest, not a gate, so H1 does not bind it.

## Trust Boundary Map

```
B1: [questions.md / questions-archive.md text, agent-written] → [parse_entries awk → \037 refusal (new) → tab→\037 swap → IFS=$'\037' read + regex refusals] → [counter classes, digest table]
B2: [counter output (stdout table, stderr refusals)]          → [weekly digest pasted by the dev cycle]                                          → [owner's reading of ask statistics]
B3: [code comments / research doc]                            → [next author or reviewer of counts / check]                                     → [their belief about which shapes `check` refuses]
```

B2's git-history boundary from pass 1 (`archive_dates`) is touched only by a comment in this range and is not redrawn.

Input-source classification:

```
S1: heading line (ID, slug)             — runtime-mutable (any loop writes it) — UNTRUSTED for classification; ID regex-gated before awk -v / date
S2: Needs line (route, Opened, Status)  — runtime-mutable — UNTRUSTED; each field regex-gated before use
S3: summary line (first prose line)     — runtime-mutable, may quote outside text — UNTRUSTED; read into `_`, unused by counts; now also feeds the \037 refusal (availability sink)
S4: --since / --until argv              — request-time (operator) — regex + `date -d` gated
```

What changed at B1: a whole-output check refuses any `\037` byte in `parse_entries`' rows before the tab swap, closing pass-1 Finding 1 (a `\037` in Status or slug reclassing an entry). The guard fails closed (exit 1, names the file). No new sink: the only new code is a bash pattern test and a `die`. The remaining trust assumption is that no field holds a literal tab, which the new comment says `check` enforces; it does not.

## Findings

#### 1. The new comment says `check` refuses a tab inside a field; it does not, so a tab in Status still reclasses an entry silently

**Severity:** Informational
**Location:** `scripts/questions.sh:963-966` (comment); research doc's matching residual line
**Boundary:** B1, B3
**Move:** 11 (bypass enumeration for the refusal guardrail), 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** the comment at `scripts/questions.sh:963-966` and the research doc residual line (the next author of a counts/check change, and the owner reading digest numbers)

Evidence (comment):
```
        # (a tab inside a field still splits it, as before; `check` refuses
        # that). The substitution is cheap only under the LC_ALL=C set above.
```
Evidence (executed, this review's probe of the HEAD guard + split over `parse_entries`):
```
statustab: id=[Q-1] status=[OPEN] slug=[merge-x] rest=[real-slugsum]
```
The fact-check independently ran `check` on `**Status:** OPEN<TAB>merge-x`: rc 0, and `counts` counted it as a merge (rc 0); same on main. So the shape pass 1 recorded for `\037` survives with a tab: Status stays `OPEN`, the text after the tab becomes the slug, and `ask_class` reclasses the entry. Unlike a `\037`, a tab is a plausible honest slip (an editor or a pasted value), so this is in scope under S1; it is not a regression from main and `counts` gates nothing, so the effect is a wrong digest number, not a bypassed control. The security-relevant defect is the comment: it tells the next reader that a gate covers this shape, which is the kind of assumed sanitization that stops anyone adding the check.

**Recommendation:** Either drop "`check` refuses that" from the comment and the research doc (say a tab in a field shifts it silently in both `check` and `counts`), or make the refusal real: have `check` (and so the gate the comment points to) reject a tab in a heading or Needs line. A row-field count in `counts` would not work on its own, because a tab in the summary also adds a field.

#### 2. The `\037` guard refuses the whole count for a byte in the summary, which shifts nothing

**Severity:** Informational
**Location:** `scripts/questions.sh:967`
**Boundary:** B1, B2
**Move:** 3 (error path), 8 (availability)
**Confidence:** High (executed)
**Legibility-target:** the comment at `scripts/questions.sh:963-965` ("A \037 already in the file would shift fields unseen")

Evidence:
```
        [[ "$entries" != *$'\037'* ]] || die "$file holds a \\037 byte, counts' field separator; nothing counted"
```
Executed: a `\037` only in the summary line → `summary: REFUSED`; a `\037` in a later body line (not a parsed field) → counted normally (`body: id=[Q-1] status=[OPEN] slug=[real-slug] rest=[sum]`). The summary is the one field that may quote outside text (S3), and it is last, so a `\037` there lands in `_` and moves nothing; the guard still stops the count for both files. This is fail-closed and loud (exit 1, file named), the fix is one edit, and a control byte in quoted outside text is rare, so the cost is availability of a non-gate report. It also means the message "holds a \037 byte" is slightly over-broad: a `\037` outside parsed fields passes (the fact-check noted this too). Neither is a security weakness; recorded so the comment is not read as "any \037 in the file stops the count".

**Recommendation:** None required. Optionally word the comment as "a \037 in a parsed field (heading, Needs or summary line)" so the scope matches the check.

No other findings. The `archive_dates` comment change and the commit-body claim about Opened dates (fact-check: incorrect) are documentation accuracy with no security consequence; they are left to the fact-check's fix round.

## Untested bypass candidates

None. Candidates for the new `\037` refusal, all executed against HEAD's guard + split (probe: `.../sec-p2/probe.sh` in the review scratchpad):
- `\037` in Status (the bats case's shape): refused — new bats case passes (16/16 in the file).
- `\037` in the slug (`real\037slug`): refused.
- `\037` in the route (`you: judgment\037`): refused.
- `\037` in the summary only: refused (over-broad, Finding 2).
- `\037` in a body line past the summary: not in the rows, counted, no field shift (correct pass).
- tab in Status instead of `\037` (alternate separator byte): not refused, reclasses → Finding 1.

## Endorsement Claims

- **Claim:** Any `\037` byte in a heading, Needs or summary field read by `parse_entries` makes `counts` exit 1 before any field is split, so pass-1 Finding 1's reclass shape no longer reaches the table.
  **Location:** `scripts/questions.sh:967`
  **Evidence:** executed
  **Verified:** probe over Status, slug, route and summary placements (all REFUSED); new bats case and the whole `test/scripts/questions-counts.bats` (16 ok, rc 0) at 687f1d8a; fact-check: the case fails at 4341c2c9.
  **Not verified:** the other `IFS=$'\t'` readers of `parse_entries` (`check`, `index`, `open`, `migrate`), which this range does not touch.
  **route: code-fact-check**
- **Claim:** The range adds no new subprocess, re-parse, fetch or path sink; the new line is a bash pattern test feeding `die`, whose message interpolates only `$file` (a script-set path) to stderr.
  **Location:** `scripts/questions.sh:960-972`
  **Evidence:** read-static
  **Verified:** read `cmd_counts` in full at 687f1d8a and the range's diff of `scripts/` and `test/`.
  **Not verified:** `die`'s callers' handling of exit 1 in the dev cycle's digest step (outside the diff).
- **Claim:** The new bats case writes only into the fixture tree under `$P` and calls no network-capable binary.
  **Location:** `test/scripts/questions-counts.bats:193-202`
  **Evidence:** read-static
  **Verified:** the case uses `printf >> "$P/docs/working/questions.md"` and the file's `counts` helper (`bash "$QS" counts`).
  **Not verified:** `scripts/confine-tests.sh` ground truth for this run.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The range's code change is a pattern test and a `die`; the argv sinks in `cmd_counts` (`date -u -d "$opened"`, `awk -v id="$id"`, `git log` in `archive_dates`) are unchanged and were swept in pass 1.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Comment claims `check` refuses an in-field tab; it does not, and a tab in Status reclasses silently | Informational | B1, B3 | `scripts/questions.sh:963-966`; research doc | High |
| 2 | `\037` guard stops the count for a summary-only byte that shifts nothing | Informational | B1, B2 | `scripts/questions.sh:967` | High |

## Overall Assessment

The range does what pass 1 asked for: the `\037` reclass shape is now refused, fail-closed, with an executed test that fails on the prior commit, and no new sink is introduced. The one thing to fix is the new comment's claim that `check` refuses a tab inside a field: it is false (executed), and a tab in Status is an honest-slip shape that still moves an entry between digest classes unseen. Since `counts` is a report, not a gate, this is Informational and fixable in place by correcting the comment and research doc (or, optionally, adding a real refusal). The endorsement claims marked read-static are scoped to the paths named; no finding blocks merge.

## Goal-Alignment Note

- **Success criterion (verbatim):** A markdown report saved to docs/reviews/security-review-2026-12-09-counts-refusal-p2.md (Commit: 687f1d8a at top), structured per the security-reviewer skill.
- **Answered:** yes — security review of 4341c2c9..687f1d8a; two Informational findings, neither blocking; the false "`check` refuses that" comment is the one to fix.
- **Out of scope:** the commit-body Opened-date claim and the `archive_dates` comment wording (fact-check items, no security effect); sibling tab-IFS readers in `check`/`index`/`open`/`migrate` (not in the range).
- **Escalate:** nothing; no HALT pattern matched.
