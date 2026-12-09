Commit: 4341c2c9

# API Consistency Review — fix/counts-refusal-tests-and-comment (pass 1)

**Scope:** `git diff main...HEAD` (scripts/questions.sh `cmd_counts` read loop and `archive_dates` comment; test/scripts/questions-counts.bats, two new tests; docs/failure-patterns.md FP-209; docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md)
**Date:** 2026-12-09
**Based on:** code-fact-check k=1 pass 1 (claims 7, 8, 11b and the executed checks, as relayed in the brief)

## Baseline Conventions

- **Row contract.** `parse_entries` (scripts/questions.sh:218-280) emits `ID<TAB>route<TAB>date<TAB>status<TAB>slug<TAB>summary`, one row per entry. Every consumer reads it with `IFS=$'\t'` or `awk -F'\t'`. That covers `cmd_check` (:452), `render_index` (:540-548), `cmd_archive` (:608), `cmd_migrate` (:721/756), `cmd_open` (:790-792) and, on main, `cmd_counts`. `cmd_next_id` uses `cut -f1`. After this branch, `cmd_counts` is the only reader that converts tabs to `\037`.
- **Refusal shape.** The format is `die "<ID>: <problem>; nothing counted — run: $QS_CMD check"`. A file-level problem is `die "cannot read <file>; nothing counted"`, written to stderr with the `  ✗ questions.sh:` prefix (:95) and exit 1. The header comment (:870-884) lists every refusal class, and it is the documented contract for the digest.
- **Output contract.** The digest (skills/dev-cycle/SKILL.md:1122) pastes the stdout table and the five trailing list lines unchanged. A refusal means nothing is pasted.
- **Failure-pattern ledger.** Lines follow the grammar at docs/failure-patterns.md:19-30. `ref:` may be a path or a SHA, and categories come from the tables at :76-91.

## Name-Pattern Audit

The diff adds no public names: no subcommands, flags, functions, row fields or error codes. It adds one refusal path that becomes reachable, using an existing message. The audit therefore covers the strings that consumers match on.

| New name / string | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Q-NNN: no slug in its heading; nothing counted — run: … check` (now reachable when a summary exists) | refusal message | `Q-NNN: duplicate id; nothing counted — run: …`, `Q-NNN: malformed Needs line (…); nothing counted — run: …` | `scripts/questions.sh:965-970` | Consistent. The text is the same as on main. Only its reachability changed. |
| `FP-209 … cause:delimiter-handling fix:structural-parse ref:15b761a0` | ledger entry | FP-208 `cause:delimiter-handling`, FP-025 `fix:structural-parse`, FP-008 `ref:0386fa0` | `docs/failure-patterns.md:19-30,76,91,150,167` | Consistent. Both categories exist and a SHA ref is allowed. |
| test names `counts refuses an entry with no slug by its ID, …`, `counts refuses an archive whose answers it cannot read, naming the entry` | bats test | `counts refuses a duplicate ID and an Opened that is not a calendar date, by ID` | `test/scripts/questions-counts.bats` | Consistent. Both follow the `counts refuses … by ID` / `naming the entry` phrasing. |

## Findings

#### 1. A `\037` byte in Status or slug now shifts fields silently, which breaks counts' documented "a Status other than OPEN or ANSWERED stops the count" contract

**Severity:** Minor
**Location:** `scripts/questions.sh:959-963` (the new conversion and read), against the contract at `:878-884`
**Move:** 3 (consumer contract), 7 (asymmetry with `check`)
**Confidence:** High (executed)
**Legibility-target:** maintainer of questions.sh

Evidence (code):
```
        entries="${entries//$'\t'/$'\037'}"
        while IFS=$'\037' read -r id route opened status slug _; do
```
Evidence (probe, live entry `### Q-030 · some-slug` with `**Status:** OPEN\037merge-x`):
```
== counts 037 status
| merge | 1 | 0 | 0 | - | - |
== check 037
  ✗ Q-030: invalid status 'OPENmerge-x'
```
`parse_entries` passes any byte through, and the new reader splits on `\037`. Status `OPEN\037merge-x` is therefore read as status `OPEN` with slug `merge-x`. The entry moves from `real choice` to `merge`, and counts exits 0. `check` refuses the same file. This matches fact-check claim 8. The header contract (:880-882) says a Status outside OPEN/ANSWERED "stops the count", and in this case it does not. The research doc (line 21) names this residual and dismisses it as a hostile-author shape (constraint S1). That is a reasonable call, but the code comment at :959-961 says "each field keeps its place" with no qualifier. A later reader will take that as an invariant. On main, a tab inside a field shifted fields in the same way, so this swaps one in-band delimiter for a rarer one and is not a new class of problem. That is why it is Minor.

**Recommendation:** Do one of the following:
- Refuse any row that contains a `\037` before the conversion. For example, add `[[ "$entries" != *$'\037'* ]] || die "…; nothing counted — run: $QS_CMD check"`. This matches the fail-closed shape of the neighbouring refusals.
- Add "(a field holding a literal \037 would still shift)" to the comment, so the invariant is not overstated.

#### 2. The archive_dates comment states as universal a fact that history shows is rare (Opened "is written from the cycle's UTC iteration stamp")

**Severity:** Minor
**Location:** `scripts/questions.sh:889-891`
**Move:** 3 (documentation drift on the contract)
**Confidence:** High (rests on fact-check claim 11b, which I did not re-verify)
**Legibility-target:** maintainer of questions.sh / digest reader investigating a "No wait" line

Evidence:
```
# archiving commit's local date), the older commit on a tie (git log lists
# newest first). An entry's Opened is written from the cycle's UTC iteration
# stamp instead, so the two can disagree by a day (cmd_counts names such an
```
Fact-check claim 11b found that 180 of 186 historical Opened values match local dates and only 6 match UTC. The comment explains where negative waits come from, which feeds the digest's "No wait" line. Read literally, it predicts that negative or off-by-one waits are systematic, when they are the exception. The older inline comment at :1001-1004 ("An Opened written as the UTC date while … can sit a day past") states this correctly as a conditional.

**Recommendation:** Reword it as a conditional, for example: "An entry's Opened can be written from the cycle's UTC iteration stamp instead (Q-416), so the two can disagree by a day …". That brings it into line with :1001-1004.

#### 3. The row contract is now read two ways: counts reads it by field position, while every sibling still collapses an empty slug

**Severity:** Informational
**Location:** `scripts/questions.sh:963` vs `:452` (check), `:540-548` (index), `:790-792` (open)
**Move:** 1 (baseline), 7 (asymmetry)
**Confidence:** High (executed)
**Legibility-target:** maintainer of questions.sh; author of the follow-up

Evidence (probe, live entry `### Q-020 · ` with a summary line):
```
== check
  ✗ questions.md: malformed entry heading: ### Q-020 · 
== counts
  ✗ questions.sh: Q-020: no slug in its heading; nothing counted — run: ~/.claude/scripts/questions.sh check
== index
Q-020  you: judgment     Q-020 has a summary.
```
(The block labelled `== index` is the output of `open`. The probe mislabelled it.)

With this branch, counts reads an empty slug correctly. The siblings still read it as the summary:
- `open` prints the summary in the slug column. It is consumed by `dev-cycle.sh`, which splits on runs of two spaces.
- `index` builds the anchor from the summary.
- `check`'s own `✗ $id: missing slug` (:467-469) fires only when the summary is also empty, which is the bug FP-209 describes, still present in check.

Counts' remedy pointer (`run: … check`) still works, because check's heading regex (:441) catches the heading. The two subcommands name the problem differently ("no slug" vs "malformed entry heading"), but the user is not misled. The brief scopes the sibling readers out, and the research doc defers changing `parse_entries`' output. This finding records the divergence so it is decided deliberately. The ledger already has this shape: FP-206 and FP-208 are both "rebuilt beside the shared reader … read differently". FP-209 fixes one consumer and leaves the shared contract as it was.

**Recommendation:** None for this branch. File a follow-up to fix the delimiter at the contract instead of in each reader. Options include `parse_entries` emitting `\037`, or a shared `read_entry_row` helper that every subcommand uses. Until then, consider extending FP-209's symptom text or adding a line to the research doc so the open siblings are recorded.

## What Looks Good

- **No CLI or output change for valid inputs.** The flags, the table, the five trailing lines and the exit codes are the same. The fact-check found byte-identical counts output on the real repo against main, so the digest paste in skills/dev-cycle/SKILL.md:1122 is unaffected.
- **The refusal reuses the existing message and shape.** The newly reachable path uses the existing `"$id: no slug in its heading; nothing counted — run: $QS_CMD check"`. The header contract (:880) already listed "a missing slug", so the code now does what the documentation claimed.
- **Behaviour change only toward fail-closed.** An input that main counted, with its summary misread as the slug and possibly misclassed (a summary starting `merge-` would have counted as merge), is now refused by ID. This is the direction the rest of counts takes ("Nothing is dropped silently").
- **The tests pin the strings the digest relies on.** The new tests assert the exact refusal substrings and that no table is printed (`!= *"| merge |"*`), for both the with-summary and no-summary cases and for the ANSWER_AWK "unbalanced" path. All 15 tests in questions-counts.bats pass at 4341c2c9.
- **The FP-209 line follows the ledger grammar.** The categories exist at :76 and :91, and a SHA `ref:` is allowed (:30).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A `\037` in Status or slug shifts fields silently, so counts accepts a Status the contract says stops the count | Minor | `scripts/questions.sh:959-963` | High |
| 2 | The archive_dates comment states UTC-written Opened as universal (fact-check: 6 of 186) | Minor | `scripts/questions.sh:889-891` | High |
| 3 | Counts now reads the row contract by field position, while check, index and open still collapse an empty slug | Informational | `scripts/questions.sh:963` vs `:452,540-548,790-792` | High |

## Overall Assessment

The branch is consistent with questions.sh's API conventions. It changes no public names, the refusal reuses the existing message, valid inputs produce the same output, and the one behaviour change turns silent miscounting into a refusal by ID, which is how the rest of counts behaves. Both Minor findings can be fixed in place in one line or a comment reword each:
- the new delimiter still collides with a literal `\037`, which quietly breaks one documented refusal (rare, and judged out of scope by the author under S1, but the comment overstates the invariant)
- the reworded archive_dates comment states as a general rule what history shows is the exception.

The Informational finding is the larger point for the codebase: the fix was made in one reader, not in the shared row contract. Check, index and open still have the FP-209 shape, and that needs its own follow-up rather than a change on this branch.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/api-consistency-review-2026-12-09-counts-refusal-p1.md (Commit: 4341c2c9 at top), structured per the api-consistency-reviewer skill."
- **Answered:** Is the branch's public surface (counts' CLI output, refusal messages, the parse_entries row contract) consistent with the conventions and backward-compatible for the digest? Yes. There are 2 Minor findings, and the Informational finding records the readers that still differ.
- **Out of scope:** Fixing the sibling readers (check, index, open, migrate, archive), which the brief excludes. Security exploitability of the `\037` collision (security-reviewer, and S1 covers hostile authors). Re-verifying fact-check claim 11b's 180/186 count.
- **Escalate:** Nothing needs the owner. The follow-up in Finding 3 belongs on the roadmap, not in a question.
