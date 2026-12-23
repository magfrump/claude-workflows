Commit: 0b5479ec

# Performance Review — feat/git-exec-state-c2 (dispatch 4, final confirming pass)

**Scope:** full branch diff `e9e38cce...0b5479ec` (docs/reviews/ left out), with a focus on what dispatch 4 changed (`1681d9e4..0b5479ec`: `LABEL_AWK`/`label_text`, `GES_ENTRY_AWK`, the upper-cased mention scan in `GES_FILE_AWK`)
**Date:** 2026-12-09
**Based on:** Stage 1 merged fact-check summary (reports `docs/reviews/code-fact-check-report-2026-12-09-git-exec-state-c2-d4-r{1,2,3}.md`), via the review's shared-d4.md

Known performance rows, not re-raised because their code did not change in dispatch 4: C1 (N+1 re-walk of a resource only worktree contexts reach, plus the hash-cap charge), C16 (`ges_recorded` reads records oldest-first; baseline mode reads questions files more than once), C18 (the re-walk measured on /workspace, about 0.7 s per iteration), C22 (the answers index is built twice in baseline mode) and C23 (`ges_objection` reads every answers file again). I checked C22 and C23 at 0b5479ec. `out="$(check_answer "$1")"` and `l="$(ges_objection "$1")"` still run in subshells, and nothing warms `answers_index` in the parent first (`scripts/lib/git-exec-state.sh` `ges_baseline`). `ges_objection`'s list-and-read loop is unchanged. Both rows stand as filed. The Stage 1 escalation (more objection shapes the entry reader does not read) is about correctness, not cost. It is outside this review.

## Data Flow and Hot Paths

Dispatch 4 changes three awk programs and nothing else on a code path:

1. **`ANSWER_AWK`** (`scripts/lib/dev-cycle-read.sh`). The inline bold-label extraction moved into `LABEL_AWK`'s `label_text()`, and `ANSWER_AWK` is now `$OPTION_AWK$LABEL_AWK` plus its body. This is the one change that reaches paths warmer than baseline mode. `ANSWER_AWK` runs in `check_answer`, `board-collect.sh`, `questions.sh` and `build-loop.sh`, over `docs/working/questions.md` (33.5 KB) and `questions-archive.md` (1.46 MB). Those paths run once per iteration or once per command, never per request. The function is called only on a line inside the target entry that already matches `^\*\*answer(:|ed| \()`, which is a handful of lines per run. The fact-check (r1, r2 and r3, executed) found its output identical to the dispatch-3 inline code.
2. **`GES_ENTRY_AWK`** (`scripts/lib/git-exec-state.sh`), the entry reader. It runs only in `ges_baseline`, so only in `--git-exec-baseline`. That is a cold, owner-run, one-shot mode (one caller: `scripts/dev-cycle.sh`'s `ges_run ges_baseline`). Each line inside the entry now does two `tolower` calls, one `sub`, a regex test, and either `label_text` or an upper-cased `Q-` token scan. That scan's `while (match(...))` loop advances past each token, so it is linear in line length. Lines outside the entry exit at `!inside { next }` as before.
3. **`GES_FILE_AWK`**, the answers-file reader. Its mention scan now runs over `toupper($0)` instead of `$0`, which adds one string copy per line. Its caller is `ges_objection`, which is baseline mode only (cold). The input is 27 answers files, 90 KB in all.

The digest's per-iteration section 7c (`ges_section`, `ges_snapshot`, `GES_PERL`) and the scan's tag mode are unchanged since dispatch 3. Their costs are C1, C16 and C18 above. The tag-mode `_snap_nested` call is one more small cost I checked and did not file. It forks a `printf '%q'` command substitution for every `HEAD` under a `worktrees/` dir, including `logs/HEAD`. /workspace has 40 such files, and each fork takes about 0.3 ms (100 forks took 0.032 s), so the total is about 13 ms per iteration. That is micro and cold, so it is not a finding.

Measured on this host on 2026-12-09, comparing the dispatch-3 and dispatch-4 libs, two runs each. The probes are in `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-07-git-exec-state-c2/perf/` (`probe.txt`, `probe3.txt`, `probe5.txt`).

| Program, input | d3 (1681d9e4) | d4 (0b5479ec) |
|---|---|---|
| `FENCE_AWK$ANSWER_AWK`, 5 runs over 5 copies of the archive (7.3 MB), IDs Q-434 / Q-001 / Q-448 | 0.137–0.153 s | 0.136–0.150 s |
| Entry reader, Q-001, 5 runs over 7.3 MB | 0.134 / 0.138 s | 0.130 / 0.133 s |
| `GES_FILE_AWK`, Q-102, 20 runs over all answers files (90 KB) | 0.032 / 0.034 s | 0.030 / 0.034 s |

The differences are within run-to-run noise. The refactor and the reader changes cost nothing that can be measured.

## Findings

No findings.

## Endorsements

- The `LABEL_AWK` extraction leaves `ANSWER_AWK`'s output unchanged on 9,093 generated entries, 22 shapes, all 400 real IDs and a 616-line differential, with 0 diffs, so the warm `ANSWER_AWK` consumers get the same result as before. `[fact-check: Stage 1 merged summary, r1/r2/r3 — Verified (executed)]`
- `label_text` runs only after `ANSWER_AWK`'s existing `low !~ /^\*\*answer(:|ed| \()/` filter, inside the target entry, so it adds no per-line work to the rest of a 1.46 MB questions file. `[read: scripts/lib/dev-cycle-read.sh ANSWER_AWK body and LABEL_AWK (diff lines 643-673)]`
- Dispatch 4 did not make `ANSWER_AWK`, the entry reader or the answers-file reader slower on this host's real inputs. On the 7.3 MB and 90 KB probes above, d3 and d4 timings differ by less than run-to-run noise. `[unverified — submitted as claim]`
- `GES_ENTRY_AWK` and `GES_FILE_AWK` each make one forward pass. Their only loop, `while (match(s, /Q-[0123456789]+/))`, cuts `s` past each match, so each line costs time linear in its length. `[read: scripts/lib/git-exec-state.sh GES_ENTRY_AWK and GES_FILE_AWK (diff lines 798-829)]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

Dispatch 4 adds no performance cost. The `LABEL_AWK` refactor is the only change that touches paths warmer than the owner-run baseline mode. It calls a function only on answer-label lines inside one entry, and on a 7.3 MB input its timing is the same as the inline code it replaced. The entry and answers-file reader changes add a few string operations per line on cold, one-shot inputs, with no change in complexity. The branch's standing performance items are C1, C16, C18, C22 and C23. They are unchanged, and each keeps its recorded revisit trigger. The most useful of them is still C22's one-line `answers_index` warm-up, which saves about 1 s per baseline run. It is optional, and nothing here holds the merge. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report saved to docs/reviews/performance-review-2026-12-09-git-exec-state-c2-d4.md, structured per the performance-reviewer skill."
- **Answered:** I did a performance review of the full branch diff, focused on dispatch 4. It has no new findings, and the d3-vs-d4 measurements show no regression in `ANSWER_AWK`, the entry reader or the answers-file reader. I re-checked C22 and C23: both are unchanged, so neither is re-raised.
- **Out of scope:** the Stage 1 escalation-shaped objection shapes the entry reader still does not read. They are correctness and policy, not cost, and belong to the security, correctness and synthesis passes.
- **Escalate:** none from performance.
- **Questions / Decisions:** none.
