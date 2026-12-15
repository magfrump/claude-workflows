Commit: 1163216d

# Performance Review: fix/bound-review-by-choice (final confirming pass)

**Scope:** full branch, `git diff refs/heads/main...HEAD` (9 commits, aa3a1940..1163216d); executable and agent-read files in depth, `docs/reviews/` records read where they bear on cost
**Date:** 2026-12-14
**Based on:** Stage 1 merged fact-check summary (`fc-summary-final.md`, k=3) and its replicate reports

## Data Flow and Hot Paths

- **`skills/dev-cycle/SKILL.md`**: agent-read prose. The orchestrator session reads it on every dev-cycle iteration (from the installed copy, so only after a release). This is the closest thing to a hot path here: per-iteration context tokens. It grows from 116,734 B / 19,554 words / 1,450 lines on `refs/heads/main` to 119,264 B / 20,011 words / 1,478 lines at HEAD, which is +2,530 B, +457 words, +28 lines, +2.17%, about 630 tokens at 4 B/token. The three passages are the Rules clause (`:134-139`), the step 6 rider (`:786-789`) and the step 8 paragraph (`:1102-1123`).
- **`test/scripts/build-loop-orchestrator.bats:542-566`**: one text-pin case. It makes one `sect` awk pass over the skill, two `grep -n`, one `awk` over the Rules bullet and one more `sect`. `setup()` (`bl_setup`) runs per case, the same as for every neighbour. This is a cold path (test suite).
- **`docs/failure-patterns.md`**: two lines, grepped by pr-prep's advisory. Negligible.
- **The research doc's watch** (`docs/working/research-2026-12-15-bound-review-by-choice.md:277`): it is not in `docs/working/watching.md` yet (`rg 'by choice' docs/working/watching.md` prints nothing). Once a cycle files it, step 3 of every full cycle checks it until ten cycle-record files dated after the release exist.

Measurements were taken at load average 9.02 / 7.53 / 9.75 rising to 11.34 / 8.64 / 9.96 on 16 CPUs, so the machine was heavily shared and the numbers are upper-biased.

## Findings

#### The watch's count command scans every cycle record, so pre-window matches are re-read on each check

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md:277`
**Move:** Hidden multiplication (per-iteration read) / work in the wrong place
**Classification:** Micro (a fixed extra read per check) / Cold path (one watch in step 3 of a full cycle)
**Confidence:** Medium
**Baseline:** the command as written prints 9 lines / 3,057 B today, measured at HEAD (`rg -n '^8\. briefs: .*review by choice' docs/working/cycles/ | wc -lc`), runtime 12-13 ms

**Evidence:** "Count: list every `8.` line that holds the words, with `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/` over those files, and read each line"

The window is "the first ten cycle record files … dated after the release". The command, however, takes the whole directory (40 files, 2.2 MB). Every check therefore returns all 9 pre-release lines (about 760 tokens), and the cycle has to discard them by date before it counts anything. That cost repeats on each full cycle while the watch is open. The window opens at a release whose date is unknown. At the observed cadence of 12 record files from 11-24 to 12-14, it then runs about 2.5 to 3 weeks. The runtime is trivial. The real cost is a misread: a pre-window "(review by choice)" line with no reason (the 2026-12-14 form) matches the fire condition. One line read without its date would fire the Reverse branch falsely and spend a review unit.

**Recommendation:** When the cycle files the watch, list the window's files explicitly in the command (or bound the glob by date, e.g. the record files after the release's date) so that only in-window lines print. This fits in the filed entry's wording and needs no change on this branch.

#### Skill text growth re-measured after 14555a93: +2,530 B, up from pass 1's +2,039 B

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1102-1123` (with `:134-139`, `:786-789`)
**Move:** Price the deployment environment (per-iteration context)
**Classification:** Micro (a fixed token cost per read) / Hot-ish (once per iteration)
**Confidence:** High (size) / Low (net effect)
**Baseline:** `git show refs/heads/main:skills/dev-cycle/SKILL.md | wc -c` = 116,734; HEAD = 119,264; 83802212 (pass 1) = 118,773

**Evidence:** "`(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis, so" / "the reasons can be counted from the records alone." (`:1122-1123`)

The pass-1 fixes added 491 B (+24% over pass 1's figure). The total is now about 630 tokens per iteration read, 2.17% of the file. The declined row in `docs/reviews/override-log.md` (the last row, "about 510 tokens … one avoided merge entry repays it") rests on the trade of owner reads against tokens. That trade does not depend on 120 more tokens, so its premise holds. The size no longer matches the row's figure, though. Its revisit trigger ("the research doc's watch closes with no by-choice brief avoided") is unchanged and still the right one.

**Recommendation:** No change to the text. Optionally, update the override-log row's figure to about 630 tokens / 2,530 B so the record matches the branch.

## Cleared (scope checked)

- **The new bats case.** `bats -T --filter 'SKILL.md'` was run three times: the new case took 82, 95 and 79 ms. Its neighbouring pure text-pin cases ran 40-104 ms (the "one decision per owner entry" case 135-168 ms, the "reader-tests" case 136-181 ms). The file's slow case is the release-paste one at 11.9-13.4 s, which is unrelated and unchanged. A single-filter wall time of 1.47-1.52 s matches the neighbours' 1.41-1.65 s, which is bats start-up. The new case passed in every run (rc 0). It adds about 0.1 s to a suite whose cost is dominated elsewhere.
- **The step 6 rider (`:786-789`).** It holds no slot: "unless it is under `closed/` or `--check-brief` prints `done` or `dropped` for it" (`:225-226`). A merged brief prints `done` from main on the next check. The rider repeats no work either. The next iteration already runs `--check-brief` on every In flight brief (`:768-771`), and main's text before this branch already left the move to that check (research doc "What exists"; FC: no other step moves a merged brief, verified by all three). The rider only rules out a same-iteration move, so the count of `--check-brief` and `git mv` calls is unchanged. The cost is one In flight line that stays one iteration longer, which is negligible.
- **The Rules clause (`:134-139`).** It adds 6 lines inside an existing bullet, and its token cost is included in the size finding above. It adds no step or check per entry.
- **FP-212/FP-213.** Two lines in a file grepped by pr-prep. Negligible.
- **Fact-check M1-M7.** These are about the correctness of routes and records. None changes a cost, a call count or a slot, so none is a performance finding.

## Endorsements

- The step 6 rider defers the move to a check that already runs, so it adds no per-iteration call and holds no slot. `[fact-check: final summary, "no other step moves a merged brief; the next iteration's step 6 moves a done brief" — Verified by all three]`
- The new case costs about the same as its text-pin neighbours (79-95 ms against 40-104 ms, measured under load 9-11 on 16 CPUs). `[read: test/scripts/build-loop-orchestrator.bats:542-566]`
- A brief with no allowed reason being written self-merge removes one owner read and one held merge per avoided entry (2026-12-14: 6 entries, 5 with no decision). `[unverified — submitted as claim]`: only the watch can show it.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The watch's `rg` scans all cycle records; 9 pre-window lines (3,057 B) are re-read on each check and could be misread as a firing | Informational | `docs/working/research-2026-12-15-bound-review-by-choice.md:277` | Medium |
| 2 | Skill text +2,530 B (about 630 tokens, 2.17%) per iteration read, up from 2,039 B; the settled call's premise holds | Informational | `skills/dev-cycle/SKILL.md:1102-1123` | High (size) / Low (net) |

## Overall Assessment

The change costs almost nothing in performance terms. The only executable addition is a cold text-pin case that runs at its neighbours' cost. The skill grows 2.17% per iteration read, which the override-log row already weighed and which this pass re-measured without finding a change to the premise. Neither finding needs a fix on this branch. Finding 1 is a wording point for whoever files the watch, and its real risk is a false firing rather than time. No profiling is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every cost the diff adds (test run time, and the owner's or a cycle's time and quota that the new skill text causes or saves) is either reported as a finding with verbatim evidence and a severity, or explicitly cleared with the scope that was checked.
- Answered: yes
- Out of scope: the routing errors M1-M3 (correctness, the fact-check's and the orchestrator's); whether the bound actually saves owner reads (only the post-release watch can show it)
- Escalate: nothing new. Optional: refresh the override-log row's 510-token figure to about 630.
- Decisions I made: I treated the per-iteration skill read as "hot-ish" but kept it at Informational, as pass 1 did, because the cost is fixed (Micro); I counted the watch as a cost of this diff although it is filed later, because the diff's research doc specifies its command.
