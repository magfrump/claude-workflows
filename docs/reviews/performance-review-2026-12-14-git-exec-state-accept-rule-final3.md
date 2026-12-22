Commit: 486b3096

# Performance Review — feat/git-exec-state-accept-rule (final confirming pass 3, iteration 4)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD 486b3096 (13 files). This pass focuses on what iteration 4 (66fbc237) changed in `scripts/lib/git-exec-state.sh` and `scripts/lib/dev-cycle-read.sh`. 486b3096 changes only the research doc.
**Date:** 2026-12-14
**Based on:** the Stage-1 merged k=3 code-fact-check summary for this pass (`docs/reviews/code-fact-check-report-2026-12-14-git-exec-state-accept-rule-final3-r{1,2,3}.md`) and the previous final pass, `docs/reviews/performance-review-2026-12-10-git-exec-state-accept-rule-final2.md`

## Data Flow and Hot Paths

The path's temperature has not changed. `scripts/dev-cycle.sh --git-exec-baseline Q-NNN` is a one-shot CLI mode that the owner runs, about once per accepted change. Path temperature: **cold**. The digest's section 7c (`ges_section`) calls none of the accept-rule code, and 66fbc237 does not touch `ges_section`, `ges_snapshot` or `GES_PERL`.

66fbc237 changes four things that affect runtime:
- **GES_ENTRY_AWK header** (`scripts/lib/git-exec-state.sh:139-142`): the first unfenced `**Needs:**` line in the entry is split on ` · ` once (guarded by `hdr`), and the fields are scanned twice. It emits one `S` record plus the header's `L` record. This costs O(fields) once per entry, inside the existing single awk pass over each questions file.
- **GES_ADDED_AWK** (`:150-158`): removes the per-line ANSWERED-to-OPEN regex and rewrite. Each `L` record now costs one less regex test, so the program does slightly less work.
- **ges_baseline Status check** (`:233`): `grep -qx $'S\tANSWERED'` replaces `grep -qE` over the same in-memory `$a`. It still runs once per call.
- **ges_names** (`:121-122`): the regex widens to `Q[- \t]*[0-9]+`, with a `gsub` on each match. It runs per answers-file line in `GES_FILE_AWK`. Each `match` call starts after the previous match, so the cost per line stays linear in the line length times the number of `Q<digits>` tokens on it. awk's regex engine does not backtrack catastrophically on this pattern.

66fbc237 adds no new process, git call, file read or loop level.

**Re-measurement.** Done on this host on 2026-12-14: 16 cores, WSL2, load average 1.97-2.39, which is higher than the 0.39-0.46 of the previous pass. refs/heads/main is now eb548429, with 664 commits touching the questions files, against 656 at 4d7dacc0 in the previous pass. The end-to-end runs used the worktree's `scripts/dev-cycle.sh` inside a `--shared` scratch clone. No `cw-git-exec-state` file was written in the clone's git dir or in /workspace/.git. Raw output: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/perf/timings2.txt`.

| Step | Previous final pass (35f2a398, main 4d7dacc0) | This pass (486b3096, main eb548429) |
|---|---|---|
| `git log -G` walk alone, Q-451 / Q-001 (3 runs each) | 0.505-0.530 s | 0.453-0.469 s |
| End to end, declined at GES_ADDED_AWK (Q-451, Q-200; 3 runs each) | 0.835-0.967 s | 0.816-0.897 s |
| End to end, through ges_files to the missing-hash refusal (Q-448; 3 runs) | 1.205-1.239 s | 1.287-1.313 s |

The Q-448 path is about 0.07 s slower, a difference not separately attributed. On that path the only new per-line work is `ges_names`' wider regex over the answers files. The host load was about 5x the previous pass's, and the history has 8 more commits. Both decline paths are flat or faster. The difference is within what load explains, and it is not a regression signal at this temperature.

## Findings

No new findings. 66fbc237 does not change the two carried items, so following the brief they are not re-filed here. They are the `git log -G` history walk growing with history (Low, `scripts/lib/git-exec-state.sh:185`; re-measured above at 0.453-0.469 s over 664 commits) and the answers files being read three times per call (Informational, `:197` and the `check_answer` call at `:217`). Their line numbers moved by the comment growth in 66fbc237, and their code is unchanged.

## Endorsements

- The R2 header handling stays inside GES_ENTRY_AWK's existing single pass. The split and two field scans run once per entry (they are guarded by `hdr`), and no extra file read or process is added. [read: scripts/lib/git-exec-state.sh:132-145]
- GES_ADDED_AWK in 66fbc237 drops a per-record regex test and `sub`, so its per-record cost goes down. [read: scripts/lib/git-exec-state.sh:150-158]
- `ges_names`' wider pattern keeps each answers-file line linear. Every `match` resumes after the previous match, and the `gsub` touches only the matched token. [unverified — submitted as claim]
- End-to-end cost at 486b3096 is unchanged from 35f2a398 within run-to-run and load variation: 0.816-0.897 s for a decline and 1.287-1.313 s through ges_files. [read: /tmp/claude-1000/s/793368012320/scratchpad/2026-12-09-git-exec-state-accept-rule/perf/timings2.txt:1-16]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No new findings. The carried Low and Informational items are unchanged and not re-filed. | — | — | — |

## Overall Assessment

Iteration 4 adds no material cost. It adds a once-per-entry header split, and it removes a per-record regex from GES_ADDED_AWK. It swaps one in-memory grep for another and widens one per-line regex in the answers-file scan. Re-measured timings match the previous pass within noise, on a busier host and a slightly longer history. The posture is still a cold, one-shot path of about 0.8-1.3 s. Its only structural item is the history walk already filed as a forward note. Nothing here blocks the merge. The fact-check's F1, where a re-filed entry plus a later `seen` writes a baseline after an earlier objection, is a correctness and security item. Its cost is the same either way, so it is out of scope here.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-09-git-exec-state-accept-rule/docs/reviews/performance-review-2026-12-14-git-exec-state-accept-rule-final3.md (first line `Commit: 486b3096`), structured per the performance-reviewer skill.
- Answered: yes. I read 66fbc237's diff and the whole lib, and re-timed the walk and three end-to-end paths. Iteration 4 adds no material cost.
- Out of scope: fact-check F1 (a drop/done reading passes the accept rule after a re-filing) and F2 (the skill's close-test wording). Both are correctness items.
- Escalate: nothing.
