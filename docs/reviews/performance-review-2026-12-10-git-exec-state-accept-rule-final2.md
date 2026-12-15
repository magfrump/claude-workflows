Commit: 35f2a398

# Performance Review — feat/git-exec-state-accept-rule (final confirming pass 2)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD 35f2a398. This pass focuses on what b1ac2e78 changed in `scripts/lib/git-exec-state.sh` and `scripts/lib/dev-cycle-read.sh`, and re-checks the previous final pass's two findings.
**Date:** 2026-12-10
**Based on:** the k=3 code-fact-check at 35f2a398 (`docs/reviews/code-fact-check-report-2026-12-10-git-exec-state-accept-rule-final2-r{1,2,3}.md`, via this pass's shared context), and the previous final pass's report `docs/reviews/performance-review-2026-12-10-git-exec-state-accept-rule-final.md`

## Data Flow and Hot Paths

Nothing has changed since the previous pass. `scripts/dev-cycle.sh --git-exec-baseline Q-NNN` is a one-shot, owner-run CLI mode that runs about once per accepted change. Path temperature: **cold**. The digest's section 7c calls none of the accept-rule code.

b1ac2e78 changes three things that affect performance:
- **Status check:** ges_baseline now runs one `grep -qE` over the entry's records, which are already in memory (`$a`, a here-string). It runs once per call, after the `ges_entry` loop and before `ges_filed`.
- **"Quoted" test:** GES_ENTRY_AWK's test now applies to fenced lines only. It is one regex plus one substring comparison per line, inside the existing awk pass over each questions file.
- **Heading record:** the matching heading line now also emits an `L` record. That adds one line per entry to the `filed` and `cur` inputs of GES_ADDED_AWK.

It adds no process, git call, file read or loop. The `ges_ok` to `reads_ok` rename and the comment edits have no runtime effect.

I re-measured on this host on 2026-12-10 (16 cores, WSL2, load average 0.39-0.46). refs/heads/main was still 4d7dacc0, the same commit as the previous two passes. The end-to-end runs used the worktree's `scripts/dev-cycle.sh` inside a `--shared` scratch clone under the perf scratch dir. No `cw-git-exec-state` file was written in the clone or in /workspace's git dir. Raw output is in `/tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/perf/timings.txt`.

| Step (main 4d7dacc0) | Previous final pass (01a51fe6) | This pass (35f2a398) |
|---|---|---|
| `git log -G` walk alone, Q-451 / Q-001 (3 runs each) | 0.50-0.52 s | 0.505-0.530 s |
| End to end, declined at GES_ADDED_AWK (Q-451, Q-200; 3 runs each) | 0.82-0.86 s | 0.835-0.967 s |
| End to end, through ges_files to the missing-hash refusal (Q-448; 3 runs) | 1.18-1.24 s | 1.205-1.239 s |

The decline band's upper end is about 0.1 s higher (Q-451 ran at 0.92-0.97 s). The two ranges overlap, and the added work is one grep over an in-memory string plus one awk line per entry. Run-to-run variation is the likely cause, not the diff. This is not separately attributed.

## Findings

No new findings. Both findings from the previous final pass still stand as they were written, and b1ac2e78 does not touch either one.

#### (carried) ges_filed's `git log -G` history walk grows with commits × archive size

**Severity:** Low
**Location:** `scripts/lib/git-exec-state.sh:177`
**Move:** Ask "what's the size of N?" / asymptotic behavior
**Classification:** Macro (a text diff of both questions files per touching commit) / Cold path (one-shot `--git-exec-baseline`)
**Confidence:** High
**Baseline:** 0.505-0.530 s wall over 656 touching commits at main 4d7dacc0, measured 2026-12-10 in this pass (unchanged from 0.51 s in the previous final pass).

b1ac2e78 changed only the comment above this walk (A14's merge wording). The command itself is unchanged.

**Recommendation:** No change before merge. Keep this item with the override log's forward note on check_brief's `git log -G`. When the walk starts to matter, bound it by the entry's `**Opened:**` date.

#### (carried) Answers files read three times per call (answers_index cache lost in check_answer's subshell)

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:209`, `scripts/lib/git-exec-state.sh:189-196`
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path
**Confidence:** High
**Baseline:** this pass measured a 0.24-0.40 s end-to-end gap between Q-448, which reaches ges_files, and the decline runs, which do not. That gap is consistent with the previous pass's 0.37 s.

b1ac2e78 does not change this.

**Recommendation:** Optional. Call `answers_index` once before `check_answer`.

## Endorsements

- b1ac2e78's Status check is one `grep -qE` over `$a`, which is already in memory. It runs once per call and adds no git or file read. [read: scripts/lib/git-exec-state.sh:207-226]
- GES_ENTRY_AWK's changes stay inside its existing single pass: a per-line regex and substring test, gated on `infence`, plus one extra `o[]` element for the heading. [read: scripts/lib/git-exec-state.sh:127-138]
- End-to-end cost is unchanged within run-to-run variation. Decline runs took 0.835-0.967 s and the ges_files path took 1.205-1.239 s, measured in this pass. [read: /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/perf/timings.txt:1-27]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | (carried) `git log -G` walk 0.51 s, grows with history | Low | `scripts/lib/git-exec-state.sh:177` | High |
| 2 | (carried) answers files read three times per call | Informational | `scripts/lib/git-exec-state.sh:189-209` | High |

## Overall Assessment

b1ac2e78 adds no material cost. It adds one in-memory grep and one constant per-line awk test, and no process, read or git call. The re-measured walk and end-to-end times match the previous pass within noise. The performance posture is unchanged: a cold, one-shot path of about 0.8-1.2 s, whose only structural item is the history walk already filed as a forward note. Nothing here blocks the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): report saved at docs/reviews/performance-review-2026-12-10-git-exec-state-accept-rule-final2.md in that worktree (first line "Commit: 35f2a398"), structured per the skill, ending with the Goal-Alignment Note; nothing committed.
- Answered: yes. I checked whether b1ac2e78 changed anything material, by reading its diff and re-timing it on the same main commit. It did not.
- Out of scope: the fact-check's behavioural Incorrect (the Status grep also matches fenced Needs lines, so R1's fix is partial). That is a correctness item; its cost is the same either way.
- Escalate: nothing.
- Decisions I made: I took 3 runs per ID instead of 5 for Q-448, because the result agreed with the previous pass. I ran `--git-exec-baseline` only in a `--shared` scratch clone. All processes ran in the foreground under `timeout`, so none was left running.
