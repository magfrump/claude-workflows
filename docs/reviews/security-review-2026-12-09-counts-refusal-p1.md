# Security Review — fix/counts-refusal-tests-and-comment (pass 1)

**Scope:** `git diff main...HEAD` (scripts/questions.sh `cmd_counts` read loop and `archive_dates` comment; test/scripts/questions-counts.bats, two new cases; docs/failure-patterns.md FP-209; docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md)
**Date:** 2026-12-09
**Based on:** code-fact-check k=1 pass 1 (claims 7, 8, 11b, plus executed verifications), as relayed in the review brief
Commit: 4341c2c9

**Threat model applied:** `git show main:docs/constraints.md` H1 and S1 (the branch does not change constraints.md). S1: gates defend against honest slips by a same-uid loop, not a deliberately hostile one.

## Trust Boundary Map

```
B1: [questions.md / questions-archive.md text, agent-written]  → [parse_entries awk → \037 swap → IFS=$'\037' read + regex refusals] → [counter classes, digest table]
B2: [git history of the archive (author dates, commit ids)]     → [archive_dates: git log with HARDEN, awk regex on @hash/date] → [dated[] / sha[] maps → wait arithmetic]
B3: [counter output (stdout table, stderr refusals)]            → [weekly digest pasted by the dev cycle]  → [owner's reading of ask statistics]
```

Input-source classification:

```
S1: heading line (ID, slug) in questions files — runtime-mutable (any loop writes it) — UNTRUSTED for classification/exec sinks; ID is regex-gated (^Q-[0-9]+$) before reaching awk -v / date
S2: Needs line (route, Opened, Status)          — runtime-mutable — UNTRUSTED; each field regex-gated before use; Opened also parsed by `date -u -d` (argv, after regex)
S3: summary line                                — runtime-mutable, may quote outside text — UNTRUSTED; read into `_` and never used by counts
S4: git archive history (%as, %H)               — runtime-mutable — UNTRUSTED for exec; parsed by anchored awk regex, git run with HARDEN config (no ext-diff/textconv)
S5: --since / --until argv                      — request-time (operator) — regex + `date -d` gated
S6: lib FENCE_AWK / ANSWER_AWK programs, ROUTES — code-constant from need_lib — trusted (not changed by this diff)
```

The diff touches only B1: it changes how S1/S2 fields are split (tabs → `\037`, read with a non-whitespace IFS) so an empty field keeps its place and the existing missing-slug refusal fires. Nothing new crosses into a shell re-parse, exec or fetch sink; the counter is a reporting tool, not a gate (H1 does not bind it). The trust assumption the diff makes is that no S1/S2 field contains a literal `\037` byte.

## Findings

#### 1. A literal `\037` in Status or the slug is accepted silently and can reclass an entry; the research doc's residual statement says otherwise

**Severity:** Informational — out of scope (constraints S1)
**Location:** `scripts/questions.sh:962-972`; `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md` Design notes, "Field separator" line
**Boundary:** B1
**Move:** 11 (bypass enumeration for the refusal guardrail), 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** the research doc's residual line (author of the next counts change, and the owner reading digest numbers)

Evidence (code):
```
        entries="${entries//$'\t'/$'\037'}"
        while IFS=$'\037' read -r id route opened status slug _; do
```
Evidence (doc):
```
Residual: a literal `\037` byte inside a heading or Needs field would shift fields again; every shift but a contrived Opened value lands on a field whose regex refuses it, and such a file is a hostile-author shape (constraints S1).
```
Executed probe (`rd` = the two lines above on one row):
```
rd $'Q-3\tyou: judgment\t2026-11-03\tOPEN\037merge-x\treal-slug\tsum'
id=[Q-3] route=[you: judgment] opened=[2026-11-03] status=[OPEN] slug=[merge-x] rest=[_]
```
`status` passes `^(OPEN|ANSWERED)$`, `slug` is non-empty, so the entry is counted under `ask_class` → `merge` instead of `real choice`; the fact-check reproduced this end to end (exit 0). Only a shift that lands on route/Opened is refused. Reaching it needs a `\037` byte in an agent-written heading or Needs line, which no honest slip plausibly produces (the summary, the only field that may quote outside text, is the last field and absorbs any `\037` into `_`), so per S1 this is out of scope as an attack. The real defect is the doc's residual claim ("every shift ... lands on a field whose regex refuses it"), which is false and would mislead a later reviewer weighing this separator.

**Recommendation:** Correct the residual line to say a `\037` in Status or the slug is accepted and can move an entry between classes, and that `check` refuses both shapes. No code change is warranted under S1; if one is wanted, refuse a row whose `_` holds more than the summary, or have `parse_entries` strip `\037` from fields.

#### 2. A tab inside a field still truncates silently (unchanged from main)

**Severity:** Informational
**Location:** `scripts/questions.sh:962` (and `parse_entries`, `scripts/questions.sh:229`)
**Boundary:** B1
**Move:** 11
**Confidence:** High (executed)
**Legibility-target:** the code comment at `scripts/questions.sh:959-961`

Evidence:
```
rd $'Q-5\tyou: judgment\t2026-11-03\tOPEN\tsl\tug\tsum'
id=[Q-5] route=[you: judgment] opened=[2026-11-03] status=[OPEN] slug=[sl] rest=[_]
```
The swap converts every tab, including one inside a field, so a tab typed into a slug or Status still shifts fields without a refusal. Main behaves the same, so this is not a regression; a tab in a heading is a plausible honest slip, but the only effect is a slug prefix used for classing (`merge-*`, `stopped-*`, `blocked-*`), and `check`'s heading regex is the gate that catches it. Recorded so the comment's "each field keeps its place" is not read as covering in-field tabs.

**Recommendation:** None required; optionally note in the comment that in-field tabs are `check`'s to refuse.

No other findings. The new comment's factual error (fact-check claim 11b: Opened is mostly the local date, not the UTC stamp) and the grep-list omission (claim 7) are correctness/documentation issues with no security consequence; they are left to the fact-check's fix round.

## Untested bypass candidates

None. Candidates for the missing-slug / malformed-Needs refusal guardrail, all executed:
- empty slug with a summary (Q-1 row): slug empty → refusal fires (also covered by the new bats case, which fails on main).
- empty slug, empty summary (Q-2 row): slug empty → refusal fires.
- `\037` in Status (Q-3 row): accepted, reclassed → Finding 1.
- tab inside slug (Q-5 row): accepted, truncated → Finding 2.
- tabs inside summary (Q-4 row): absorbed into `_`, fields intact.

## Endorsement Claims

- **Claim:** The new missing-slug test fails against main's `cmd_counts` and passes at HEAD; the whole counts bats file passes at HEAD.
  **Location:** `test/scripts/questions-counts.bats:176-191`
  **Evidence:** executed
  **Verified:** this review ran `bats test/scripts/questions-counts.bats` at 4341c2c9 (15/15 ok); the fact-check ran the new case against main's script (fails, exit 0 with a table).
  **Not verified:** the other suites that call `parse_entries` (`test/questions-doc.bats`) in this pass; the research doc reports them green.
  **route: code-fact-check**
- **Claim:** The diff introduces no new shell re-parse, exec, fetch or path sink; values reaching `date -u -d` and `awk -v id=` are regex-gated before use, as before.
  **Location:** `scripts/questions.sh:965-995`
  **Evidence:** read-static
  **Verified:** read `cmd_counts` (930-1019) in full; the `[[ ... ]] || ! date` order means `date` sees only an Opened that matched `^[0-9]{4}-[0-9]{2}-[0-9]{2}$`; `id` matches `^Q-[0-9]+$` before `awk -v` (which processes escapes) receives it.
  **Not verified:** the lib's `ANSWER_AWK`/`FENCE_AWK` bodies loaded by `need_lib`, unchanged by this diff.
- **Claim:** The new tests write only under `$BATS_TEST_TMPDIR` and spawn no network-capable binary.
  **Location:** `test/scripts/questions-counts.bats:10-38, 176-203`
  **Evidence:** read-static
  **Verified:** setup creates the fixture repo at `$BATS_TEST_TMPDIR/proj` with `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`; the new cases use `printf`, `cp` and `bash "$QS" counts` against that tree.
  **Not verified:** `scripts/confine-tests.sh` ground truth (the research doc reports it has no confinement primitive here).

## Primitive sweep

Primitive sweep: no dangerous primitives newly engaged by the diff. For completeness, the argv-level sinks inside the changed loop:

Primitive: subprocess argv with entry-derived values
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/questions.sh:966` `date -u -d "$opened"` | S2 Opened | date regex first (short-circuit) | cleared — argv, validated |
| `scripts/questions.sh:995` `awk -v id="$id" ...` | S1 ID | `^Q-[0-9]+$` at 965 | cleared — escapes cannot arise in a validated ID |
| `scripts/questions.sh:898` `git ... log` | S4 / ARCHIVE path | HARDEN `-c`, `--no-ext-diff --no-textconv`, `--` | cleared — unchanged by diff (comment only) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `\037` in Status/slug silently reclasses; research doc residual misstates it | Informational (out of scope, constraints S1) | B1 | `scripts/questions.sh:962-972`; research doc Design notes | High |
| 2 | In-field tab still truncates silently (unchanged from main) | Informational | B1 | `scripts/questions.sh:962` | High |

## Overall Assessment

The change narrows a silent-acceptance gap in a reporting tool (not a gate) and adds no new sink; the missing-slug refusal now fires with or without a summary, confirmed by execution. The one thing to fix is documentary: the research doc's residual line claims every `\037` shift is refused, when a shift into Status/slug is accepted and reclasses the entry. That shape needs a deliberately written control byte, so it is out of scope under S1 and needs no code change. No findings within the code paths read warrant blocking; the endorsement claims not marked `executed` are scoped to the paths named.

## Goal-Alignment Note

- **Success criterion (verbatim):** A markdown report saved to docs/reviews/security-review-2026-12-09-counts-refusal-p1.md (Commit: 4341c2c9 at top), structured per the security-reviewer skill.
- **Answered:** yes — security review of the full branch diff; two Informational findings, neither blocking.
- **Out of scope:** comment accuracy (claim 11b) and the grep-list omission (claim 7), which are fact-check fix items; the sibling `IFS=$'\t'` loops in `check`/`index`/`open`/`migrate` (not in the diff).
- **Escalate:** nothing; no HALT pattern matched.
