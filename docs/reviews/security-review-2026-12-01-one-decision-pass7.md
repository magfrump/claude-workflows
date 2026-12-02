Commit: a5b40578

# Security Review — feat/dev-cycle-one-decision-entries, pass 7 (c6c5f843..a5b40578)

**Scope:** `git diff c6c5f843..HEAD -- skills test docs/working` (skills/dev-cycle/SKILL.md, test/scripts/build-loop-orchestrator.bats, docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md)
**Date:** 2026-12-01
**Based on:** docs/reviews/code-fact-check-report-one-decision-pass7.md (14 Verified, 1 Stale, 1 Mostly accurate); threat model H1/S1 from `docs/constraints.md` on main, as pasted in the brief.

## Trust Boundary Map

```
B1 (new): [owner answer line on main, starting "[4]"] → [--check-answer prints "unrecognized"] → [cycle re-reads the line itself at main's commit] → [Applied: Q-NNN=redispatch]
B2 (new): [loop marker body (loop text)] → [cycle picks "strongest other option" ALT] → [merge entry cell "[4] merge with ALT" on main] → [re-dispatched loop reads ALT as its note]
B3:       [Applied: Q-NNN=redispatch]   → [step 10 --prompt BRIEF --steal]   → [loop builds a new tip → new merge entry]
B4:       [owner answer on main]        → [--merge --approved Q-NNN (approval(): keep + exact heading)] → [default branch]
B5:       [user words in session]       → [step 9 translates to "Q-NNN: [N]", --answered] → [questions file on main next iteration]
```

Input-source classification:

```
S1: entry's answer line in a questions file at main     — runtime-mutable (owner commits) — trusted as owner's words for re-dispatch/merge decisions only when read from main (D8)
S2: answers file line docs/human-author/answers-* at main — runtime-mutable — same as S1; reached via the PATH:LINE --check-answer prints
S3: --marker body (loop-written, read from the loop's branch) — request-time per loop — UNTRUSTED as instructions to the cycle; data in cells/`> ` lines; acceptable as the loop's own note back to itself
S4: ALT text in the [4] cell (cycle-written from S3, committed on main) — runtime-mutable — UNTRUSTED toward the cycle's decisions; the owner sees it before answering
S5: --check-answer / approval() output                  — code (gate in scripts/lib, image copy per H1) — trusted
S6: user message in session                              — request-time — trusted only by step 9's ID-plus-option rule
```

The range adds one new crossing: when the gate reads an answer as `unrecognized`, the orchestrating agent reads the owner's answer line itself (B1) and, on `[4]`, re-dispatches with loop-sourced ALT text (B2). No merge-path code changes: `approval()` in `scripts/build-loop.sh` still approves only `keep` for the exact `merge-`/`merge-gate-` heading, so a `[4]` reaches B3, never B4.

## Findings

#### 1. The [4] path reads an answer outside `--check-answer` without naming which line is "the answer line"

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:988-991` (against the Rules at `:230`)
**Boundary:** B1, B2
**Move:** 2 (implicit sanitization assumption), 11
**Confidence:** Low

**Evidence:**
> `unrecognized`: read the answer line itself at main's commit (the entry's, or the PATH:LINE printed); one starting `[4]` where offered re-dispatches as `done`, [4]'s ALT its note

and the Rules, unchanged: "A question ID from a brief is read only through `--check-answer`."

This is the one place step 7 now acts on an answer the gate did not classify. `ANSWER_AWK` (`scripts/lib/dev-cycle-read.sh`) prints `unrecognized` in two cases: an answer line whose text is not [1]-[3], and an entry with `**Status:** ANSWERED` but no `Q-NNN:`/`**Answer` line at all (`done` unset). In the second case, which is an honest slip, "the answer line itself" does not exist. A cycle that looks for one may take the nearest line starting `[4]`, such as a `> `-quoted marker-body line below the table that holds loop text (S3). The brief must place that text there, and a loop's question text often lists its options as `[4] ...`. That would re-dispatch with ALT, which the owner never chose. The gate's other refusals (fences, `quoted`, `dup`) are already cleared when it prints `unrecognized`, so the gap is narrow. The impact is a re-dispatch rather than a merge: one of the cap's 4 dispatches spent, the owner's own pick delayed, and a new merge entry that keeps the merge gate in force. The leading-token rule is also undefined for `**[4]**` or ` [4]`, where `option()` strips spaces and `*`. That can only fail closed (noted).

**Recommendation:** Define the line in the rule's own terms: the first line after the `**Needs:**` line that starts with `Q-NNN:` (after an optional `- `) or `**Answer`, as `--check-answer` reads it. With no such line, the answer is `noted`. Read `[4]` by `option()`'s normalisation (leading blanks and `*` stripped, any case). Add a one-clause exception to the Rules line at `:230` so the two sentences agree. A later gate unit could have `--check-answer` print `alt` for `[4]` and remove the hand read (research doc :71 already proposes that unit).

#### 2. A [4] answered in an answers file never reaches the loop as ALT

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:990` (the note), `:1237-1239` (step 10's send-back line, unchanged)
**Boundary:** B2, B3
**Move:** 3 (error path)
**Confidence:** Medium

**Evidence:** step 7 says "[4]'s ALT its note". Step 10's only channel to the loop is "Answered for you: Q-NNN, ..., read from the default branch's questions files."

Step 10 hands the loop no note. The loop reads its answer from the questions files. An answer given in `docs/human-author/answers-*` leaves the entry open there (`--check-answer` prints `from PATH:LINE` only for an open entry). So the re-dispatched loop finds no answer, keeps its pick, and the owner's `[4]` is not carried out. This fails closed: the new tip gets its own merge entry, nothing merges unapproved, and the loop text is not elevated. The owner's choice is lost silently, which is an integrity gap rather than an exploit. The rating is held at Low because no security property is violated.

**Recommendation:** For a `[4]`, add the answer's PATH:LINE to step 10's "Answered for you" line, or quote the ALT cell from main as the note. The note must come from main's entry (S4), never re-read from the marker (S3).

#### 3. Two "merge…" labels: a [4] given in session is reported as an approved merge

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:992-994`, `:1170-1172`, `:1269`
**Boundary:** B5
**Move:** 5
**Confidence:** Medium (matches fact-check "Mostly accurate", skill :992-994)

**Evidence:**
> An answer the user gave in session is read here once step 9 has landed it (as `--answered`), so it merges in the next iteration

and the final message: "the `--answered` IDs (a merge entry's marked "merge approved in session: merges next iteration")".

[1] and [4] both carry labels that start with "merge". Step 9 accepts "Q-NNN merge, the option's label" and translates the label to a number. A session `[4]` is then announced to the owner as an approved merge when it will be re-dispatched. The reverse direction, an owner who means [4] but types "Q-NNN merge", is the owner's own words and gets written as `[1]`, so it merges the pick. The gate is not bypassed in either direction (`approval()` refuses everything but `keep`). The owner's picture of what will happen is wrong, though, and the merge entry exists to give the owner that picture.

**Recommendation:** Step 9: a session label that could name both [1] and [4] ("merge" alone) maps to [1] only when the entry offers no [4]. Otherwise the cycle asks which one. Mark a [4] session answer "re-dispatch with ALT approved in session" in the final message, and add ", or for a [4] is re-dispatched" at :994.

#### 4. Re-read "at main's commit" is not pinned to the commit `--check-answer` read

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:988-989`
**Boundary:** B1
**Move:** 4 (TOCTOU)
**Confidence:** Low

**Evidence:** "read the answer line itself at main's commit".

If main moves between the `--check-answer` call and the hand read (concurrent sessions are in scope), the cycle can act on a different answer than the one the gate classified. For example, the gate saw prose, then an owner `[1]` landed, and the hand read records `noted`. The ID then sits on `Applied:` and the later `[1]` is never read. Both reads are main's (D8 holds), so this is a lost answer, not a forged one.

**Recommendation:** Read at the MAIN commit step 7 records for `--main-log` (`git show MAIN:PATH`), the same commit the gate used. Alternatively, record `noted` only when the hand read and the gate saw the same line.

## Untested bypass candidates

Guardrail: "one starting `[4]` where offered" (B1). Candidates:
- `**[4]**` / leading blanks / `[4 ]`: traced against `option()`. Under the skill's wording the outcome depends on the reader (Finding 1). Not executed: the reader is an agent, not code.
- An answer starting `[4]` on an entry whose table has no [4] row: traced in the text ("where offered"). The result is `noted`. Not executed.
- A `[4]` given for a `merge-gate-` entry: traced. Same route (re-dispatch), no `--approved` call. Not executed.
- A `> [4] ...` marker-body line in an ANSWERED entry that has no answer line: Finding 1. Not executed.

## Endorsement Claims

- **Claim:** A `[4]` answer cannot approve a merge through `--merge --approved`: `approval()` accepts only `keep $1` and then the exact heading `$1 · merge[-gate]-STEM-SHA12`.
  **Location:** `scripts/build-loop.sh` `approval()` (context, outside the range)
  **Evidence:** read-static
  **Verified:** the `case` in `approval()`: every non-`keep` result sets MERGE_WHY and returns 1. The fact-check verified this too (`--approved` accepts only keep and the exact merge heading).
  **Not verified:** `answer_word`'s rewrite of a `from PATH:LINE` result before the `case`.
  **route: code-fact-check**
- **Claim:** The range changes no file under `scripts/`. Gate logic (H1) is untouched, and the [4] route reuses the existing `Q-NNN=redispatch` path, whose new tip gets its own merge entry (`:829`, `:860`).
  **Location:** `git diff --stat c6c5f843..HEAD -- scripts` (empty); `skills/dev-cycle/SKILL.md:820-829`
  **Evidence:** executed (diff stat)
  **Verified:** the diff stat, and the once-per-tip rule's text.
  **Not verified:** step 10's `--prompt` handling of a redispatch at DISPATCHED 3.
- **Claim:** ALT reaches the owner as loop text inside a table cell, and the marker body stays below the table on `> ` lines. ALT is never at column 0, where `ANSWER_AWK` could read it as an answer line.
  **Location:** `skills/dev-cycle/SKILL.md:128-130`, `:911-914`
  **Evidence:** read-static
  **Verified:** the Rules' placement sentence and step 7's [4] sentence. `ANSWER_AWK` matches only lines that start `Q-NNN:` or `**Answer`.
  **Not verified:** an ALT holding `|` or `**`, which would reshape the row the owner reads.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The range is prose instructions and bats string pins. No new exec, fetch, eval or path construction. The bats `! grep -nF "STEM's pick" "$K"` passes a fixed string and a test-owned path.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | [4] hand read has no defined answer line; an ANSWERED entry without one can be read from quoted loop text | Medium | B1, B2 | `skills/dev-cycle/SKILL.md:988-991` | Low |
| 2 | [4] from an answers file never reaches the loop as ALT (fails closed) | Low | B2, B3 | `skills/dev-cycle/SKILL.md:990`, `:1237-1239` | Medium |
| 3 | Session [4] reported as "merge approved"; "merge" label names two options | Low | B5 | `skills/dev-cycle/SKILL.md:992-994`, `:1170-1172`, `:1269` | Medium |
| 4 | Hand re-read not pinned to the gate's commit | Informational | B1 | `skills/dev-cycle/SKILL.md:988-989` | Low |

## Overall Assessment

The [4] route does not bypass the merge gate. `approval()` is unchanged and refuses anything but `keep` for the exact heading, so a [4] can only cause a re-dispatch, and the new tip is gated again. Every answer read stays on main (D8). The weak point is the one new hand read of an answer outside `--check-answer` (Finding 1). It contradicts the Rules' "read only through `--check-answer`" and does not say which line it reads. Under an honest slip (an ANSWERED entry with no answer line), the cycle could take quoted loop text for a `[4]` and spend a dispatch. All four findings can be fixed in place in the skill's prose. The durable fix is the gate unit the research doc already proposes: let `--check-answer` classify `[4]`. No findings within the code paths read rise above Medium. Endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved at docs/reviews/security-review-2026-12-01-one-decision-pass7.md in the worktree (first line `Commit: a5b40578`), structured per the security-reviewer skill."
- **Answered:** Can a [4] be acted on that the owner did not give on main (D8)? Not off main. On main it can, only in the edge case in Finding 1, and only as a re-dispatch. Can loop-written text steer the re-dispatch? ALT is loop text, but the owner sees it in the cell, and it goes back to the same loop. Finding 1 is the one way quoted loop text could be read as the choice itself. Can the merge gate be bypassed? No (endorsement 1).
- **Out of scope:** a deliberately hostile loop that writes a misleading ALT or marker (S1, constraints). Gate code under `scripts/` (unchanged in range).
- **Escalate:** none. No HALT pattern.
- **Questions:** Should Finding 1's fix wait for the `--check-answer` `[4]` gate unit (research doc :71), or should the prose rule land first?
