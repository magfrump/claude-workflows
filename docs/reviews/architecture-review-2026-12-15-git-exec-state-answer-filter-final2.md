Commit: fe2dd03c

# Architecture Review — feat/git-exec-state-answer-filter (final confirming pass 2, after the merge of main)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD `fe2dd03c` (17 files, +1186/-67), enclosing files read: `scripts/lib/git-exec-state.sh` (whole), `scripts/dev-cycle.sh` (mode parsing, check-mode dispatch, section 7c), `scripts/lib/dev-cycle-read.sh` (`check_answer` contract table and legend, `answer_word`, `check_answer`'s printing tail), `test/scripts/dev-cycle.bats` (contract-table case), `skills/dev-cycle/SKILL.md` (7c lines, step 9 template), `docs/working/research-2026-12-07-git-exec-state-c2.md` section 9
**Date:** 2026-12-15
**Based on:** the Stage 1 merged fact-check summary of this pass (k=3 at `fe2dd03c`; replicates `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`); the considered overrides at `docs/reviews/override-log.md:1144-1158`; the previous final pass `docs/reviews/architecture-review-2026-12-15-git-exec-state-answer-filter-final.md` (findings 1, 5, 6, 7 fixed in 7de62b97 per rubric C24, C26, C27; 2 and 3 closed by A15/A16 and the message rewrites; 4 covered by A28)
**Trust-boundary cross-reference:** no-op. This pass produces no module-boundary finding under move 3, so the activation condition is not met (the most recent `docs/reviews/security-review-*.md` by mtime is `security-review-2026-12-14-final.md`, another unit).

## Dependency Map

The structure is unchanged by the merge; only the reader the new mode filters grew.

- `scripts/dev-cycle.sh` (entry point) → `scripts/lib/dev-cycle-read.sh` (the reader lib: `check_answer`, `ANSWER_HEADING`, `answer_word`, `rawfile`, `GATE_CODE`) and, checked before use (`ges_ok`), → `scripts/lib/git-exec-state.sh`.
- `scripts/lib/git-exec-state.sh` → the reader lib (by name only: `check_answer`, `ANSWER_HEADING`, `answer_word`, `rawfile`; no source of its own) and → `devcontainer-config/cc-exit-scan.sh` + `cc-gitdir.sh` (sourced by physical path in `ges_load`; `install.sh` now stages both under `claude-home/devcontainer-config/` so the same relative path resolves in the image).
- Policy (gate code) follows the dependency: `GATE_CODE` and the skill's PATHS list and release paste grew by the two scan files, so a change to what 7c sources is gated as gate code.
- Direction: the new lib depends on the reader and the scan; neither depends back on it. The only back-reference is documentation: the reader's contract comment at `scripts/lib/dev-cycle-read.sh:1434-1437` names `ges_baseline` as a consumer of two printed-shape invariants, and its legend names t20 (`test/scripts/git-exec-state.bats:147`) as the guard. No cycle.
- What the merge brought in: `check_answer` now reads a range line `Q-A..B: [N]` (rows 23-25, a changed row 20). Its printing tail is still the single line `if [[ -n "$src" && "$hit" == open ]]; then echo "$fr $a from $src"; else echo "$hit $a"; fi` (`scripts/lib/dev-cycle-read.sh:1642`), and every range-line refusal is a `skip ID: ...` line. So the two invariants `ges_baseline` relies on (a bare `keep ID` only for an entry marked ANSWERED; a ` from PATH:LINE` suffix only for an open entry) hold with range lines in the reader, and the seam between the two libs did not move. Executed: the contract-table case and the t20 differential test both pass at `fe2dd03c` (log in the scratch directory, not committed).

## Findings

#### 1. The guard the reader's contract comment names (t20) does not exercise the range-line inputs the merge added

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1434-1437`; `test/scripts/git-exec-state.bats:147` (the t20 corpus)
**Move:** 7 (coupling surface: a cross-lib contract and its guard)
**Confidence:** High
**Legibility-target:** the next editor of `check_answer`'s printing or of rows 20-25, who reads the comment's "change them together" and runs t20 as the check
**Evidence:**

```
# A bare "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22), and a line ends
# " from PATH:LINE" only when the entry is open (row 21; an open entry no file answers prints "open ID").
# lib/git-exec-state.sh's ges_baseline relies on both to refuse an open entry
# (t20, its cases "an open entry a file answers"): change them together.
```

(the comment block is complete; the legend that follows it is not cited) and `grep -c 'Q-0*[0-9]\+\.\.' test/scripts/git-exec-state.bats` → `0`.

The coupling between the two libs is data coupling on one printed line, compared whole, which is the right shape, and the property holds by construction at `dev-cycle-read.sh:1642`. But the comment points the reader-side editor at t20 as the test that catches a break, and since the merge, `check_answer` has two new routes into the lines `ges_baseline` consumes: a range line as row 20's backing for a closed entry (which then prints `keep ID` and writes), and a range line as the source of an open entry's `keep ID from PATH:LINE` (which refuses). Neither route is in t20's corpus; only main's t21/t22 cover them, and those assert `--check-answer`'s output, not the baseline's. A later change to the range-line path that, say, printed a range source for a closed entry would still refuse here (the last case arm), so the failure direction is safe; the gap is that the named guard is silent on the newest inputs. This restates the fact-check replicates' advisory as a structural point; the replicates' own probes (6 to 10 range-line histories) found the filter property holding.

**Recommendation:** Add two corpus cases to t20 (an entry closed from `Q-001..002: [1]` writes; an open entry a range line answers refuses), or leave it: the safe failure direction makes this optional, and the override log's C9 trigger (corpus size, test time) is not near.

#### 2. Section 9's account of the range-line reader is structurally right, but its revisit trigger names an event that has now happened without firing

**Severity:** Informational
**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:277`, `:309`
**Move:** 3 (where the documented seam sits) as a design-record check
**Confidence:** High
**Legibility-target:** the dev cycle's revisit-trigger reader (step 2), who must decide whether the trigger at :277 has fired
**Evidence:**

> `check_answer` gains a printed shape for an answered entry other than `keep ID` (the range-line reader below); (:277, one clause of a four-clause trigger line)

> A later roadmap item has `check_answer` read a range line (`Q-A..B: [N]`) in an answers file. ... After the close, the entry prints `keep ID` only if `check_answer`'s row 20 ... accepts a range line as that backing, which is that change's own job. (:309, excerpt; the paragraph continues to the "no known shape" and skill sentences)

The structural account holds against the merged reader: the three touch points (`check_answer`'s whole line, `ANSWER_HEADING`, `answer_word`) are still the only ones, row 20 does accept a range line as backing (the fact-check's probe: `Q-001..002: [1]` closes to `keep Q-001` and writes), and no new printed shape for an answered entry appeared (`dev-cycle-read.sh:1642`). So the trigger at :277 did not fire. What is stale is the tense: the parenthetical "(the range-line reader below)" now points at a landed change, and a trigger reader at step 2 cannot tell from the text whether "the range-line reader" landing was itself the firing event. This is the fact-check's Stale (high) row seen from the design-record side; it is not a separate defect, and no code change follows from it.

**Recommendation:** When the fact-check's Stale row is fixed, also re-word :277's parenthetical to say the range-line reader landed (main, `feat/answers-file-range-line`) without adding a shape, so the trigger stays live for the next reader change rather than reading as discharged.

## What Looks Good

- The merge did not move the seam. `ges_baseline` still reads only `check_answer`'s printed line and `ANSWER_HEADING`, and classifies the suffix only through `answer_word`, which now has three callers (`build-loop.sh`, `board-answer.sh`, `git-exec-state.sh`): one classifier, not three globs. A reader that grew three rows of input grammar needed no edit in the new lib, which is the payoff of the filter design over the 2026-12-09 rule's own parsing.
- The contract is now written on the producer's side, next to the table, with the consumer and the test named, and the conflict resolution put t20 on rows 21 and 22 beside main's t21/t22 so the contract-table case holds the legend across both test files (executed: it passes).
- Fail-closed in the right place: any printed shape the case arms do not know refuses (`ges_baseline`'s last arm), so additions to the reader can only narrow what writes.
- Dependency direction is one-way: the new lib depends on the reader and the scan, the entry point checks it before sourcing (`ges_ok`, mirroring `lib/migrations.sh`), and `d6.sh` says why it is left out of its list. The gate-code list followed the new dependency on the scan files in all copies (`GATE_CODE`, the skill's PATHS and release paste, `build-loop.sh`'s header), each pinned by a test except the prose count (override row C32).
- The one writing mode is isolated: parsed and dispatched before the read-only check loop, run in a subshell through `ges_run`, its write a temp-file-and-rename into one named file in the common git dir.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The guard the reader's contract comment names (t20) does not exercise the range-line inputs the merge added | Informational | `scripts/lib/dev-cycle-read.sh:1434-1437`; `test/scripts/git-exec-state.bats:147` | High |
| 2 | Section 9's revisit trigger names the range-line reader, which has landed without firing it | Informational | `docs/working/research-2026-12-07-git-exec-state-c2.md:277`, `:309` | High |

No Structural, Coupling or Minor findings. No prior override row is re-filed: the merge changed no premise of rows 1148-1158 (A7's copied layout rule, C3, C5, C8-C11, A14, C29-C32), and none of their revisit triggers has fired.

## Overall Assessment

The change maintains structural integrity through the merge. The accept rule's design, a strict filter on the cycle's one answer reader, is exactly what made main's range-line reader a no-op here: three new rows of input grammar on the producer side required no edit on the consumer side, and the two invariants the consumer relies on are stated, held at a single printing line, and fail safe if broken. Both findings are Informational and concern the record around the seam, not the seam: the named guard's corpus predates the range-line inputs, and the design doc's trigger is worded against a change that has now landed. Neither blocks landing. The single most important structural point to preserve is that `ges_baseline` keeps comparing `check_answer`'s line whole and never acquires a reading of its own.

## Goal-Alignment Note

**Success criterion (verbatim):** "a markdown report saved to docs/reviews/architecture-review-2026-12-15-git-exec-state-answer-filter-final2.md, structured per the architecture-review skill."

**Answered:** Saved at that path with the skill's sections (header, Dependency Map, Findings, What Looks Good, Summary Table, Overall Assessment). For the user goal (the branch is clean before it lands): no Structural, Coupling or Minor findings; two Informational. The shared context's specific question, whether this branch's statements about `check_answer` and `ges_baseline`'s rule still hold with range lines in the reader, is answered yes structurally (Dependency Map, last bullet; finding 2), with the contract-table case and t20 executed green at `fe2dd03c`.

**Out of scope:** The wording/tense accuracy of individual claims (claims 3, 5 and 6 of the shared context) is the fact-check's; this pass relies on its merged summary and adds only the structural reading. Security, performance and API-naming concerns are other critics'. Commit-message claims (claim 6) were not reviewed here.

**Escalate:** None.

**Decisions:** Finding 1 is optional by design (safe failure direction); the author may take it or record it as Acknowledged.
