Commit: 824f2d66

# Architecture Review: feat/test-run-resume (confirming pass after 8d2abc86)

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-test-run-resume` (HEAD 824f2d66; the last code commit is 8d2abc86), docs/reviews excluded. In scope: `scripts/lib/run-log.sh`, `scripts/test-run-report.sh`, `scripts/run-tests.sh`. Prose and test bodies read as context only.
**Date:** 2026-12-08
**Based on:** Stage 1 code fact-check at 824f2d66 (0 Incorrect claims, as relayed by the orchestrator). Context only: the prior pass `docs/reviews/architecture-review-2026-12-08-test-run-resume-4ad9bf7c.md` (Commit: 4ad9bf7c) and the rubric `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md`.

**Scope check:** applies. The diff adds a sourced library and a CLI, and changes a persisted contract (the runner folds the run log in place; `.bats/last-run` has a writer in the runner and readers in the library).

**Trust-boundary cross-reference:** `docs/reviews/security-review-2026-12-08-test-run-resume-4ad9bf7c.md` exists (no security review at 824f2d66). This pass files no module-boundary finding that moves a crossing, so the cross-reference is a no-op.

## Dependency Map

```
scripts/run-tests.sh ──sources──▶ scripts/lib/run-log.sh ◀──sources── scripts/test-run-report.sh
   │ writes .bats/last-run (inline, :523-530)        │ readers: run_log_field, run_log_files
   │ folds the newest log in place under the lock    │ results: run_log_folded → run_log_results
   └──exec──▶ bats 1.8.2                             │ decision: run_log_verdict (unresolved > partial > complete)
                                                     │ shared constant: RUN_LOG_COUNT_RE
                                                     │ display: run_log_names / run_log_count / run_log_encode
```

Unchanged from 4ad9bf7c: dependencies point one way, `run-log.sh` is a leaf, no cycle. The runner owns the only writes, the library owns the data, the record's readers and the decision, the report presents. 8d2abc86 added one public symbol to the library, `RUN_LOG_COUNT_RE` (`run-log.sh:73`), read by the verdict and twice by the report (`test-run-report.sh:76, 83`).

## Prior findings at 8d2abc86

- **4ad9bf7c F1 (partial outranked unresolved): fixed.** `run_log_verdict` (`run-log.sh:74-80`) now tests `^status-filtered missed\t` first, then the count. Probe (`arch5/matrix2.sh.txt`, the library sourced, synthetic results): full+unresolved → `unresolved`, short+unresolved → `unresolved`, short+clean → `partial`, full+clean → `complete`, `?` / `01` / a 20-digit count → `partial`, empty with `expected=0` → `complete`. All three consumers branch on that one value: the runner at `run-tests.sh:317, 322, 328`, the report's Next line at `test-run-report.sh:136-144`. The new test "a log both short and with a lost earlier result gets a full run, not a --resume" passes (run in the worktree under timeout, `--filter 'resume|report|lost earlier'`, 12 of 12 ok, output in `arch5/bats.out`).
- **4ad9bf7c F2 (setup_file wording): fixed.** The report's label names the cause ("stopped before its end, or a setup_file failed", `test-run-report.sh:77`), its partial Next line says a resume that adds no result means a failed setup_file or an unparsed file (`:139`), and the runner's `--resume` help and the verdict comment say the same. This is the wording the prior pass asked for; no "no progress" detection was added, which the prior pass called optional. The underlying data limit stays as the inherited teardown_file override row decides.
- **4ad9bf7c F3 (last-run writer in the runner, readers in the library): unchanged**, still Informational; the format did not change in 8d2abc86.

## Findings

#### F1. The report's label re-implements the verdict's count test instead of reading it from the library

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:67-68, 75-78` (duplicates `scripts/lib/run-log.sh:75-78`); related recounts at `scripts/run-tests.sh:314-316` and `scripts/test-run-report.sh:67-71`
**Move:** 2 (where a rule lives), 7 (coupling to a predicate's internals)
**Confidence:** High (read and probed)

Before 8d2abc86 the label was derived from the verdict (`stopped:partial`), which mislabelled a short, unresolved log as "ended". The fix makes the label count-based: "ended" if `expected =~ RUN_LOG_COUNT_RE && recorded -eq expected`, else "stopped…". That expression is the negation of the verdict's partial clause (`! "$2" =~ $RUN_LOG_COUNT_RE || "$n" -ne "$2"`), with `recorded` computed the same way as the verdict's `n`. The probe confirms the two agree in every cell today: label is "ended" exactly when the count clause holds, whatever the verdict (full+unresolved → verdict `unresolved`, label "ended"; short+unresolved → `unresolved`, "stopped…"). The split is deliberate and documented on `:73` ("The runner's verdict decides what is next; the count, the label"), and the label and the Next line answer different questions, so this is not drift.

The structural cost is that the library's comment "the one rule runner and report apply" (`run-log.sh:68`) now holds for the decision but not for the count test, which lives in two files. Sharing `RUN_LOG_COUNT_RE` keeps the regex in one place, but not the comparison. The likely next change to the partial rule is the one the prior F2 and the teardown_file override row point at: an end-of-run marker or per-file count that tells "stopped" from "setup_file failed". That change would go into `run_log_verdict` and could miss the report's label, which would then say "ended" over a `--resume` Next line, or the reverse. The runner and the report also each recount `recorded` and `unresolved` from `results` (`run-tests.sh:314-316`, `test-run-report.sh:67-71`). Today those counts are display only and match.

**Recommendation:** No change needed for this merge (the branch is already past the Q-438 size waiver). If the partial rule ever changes, move the count test into the library at the same time, for example `run_log_counted <results> <expected>` used by both `run_log_verdict` and the label, so the label cannot outlive the rule it mirrors.

### RUN_LOG_COUNT_RE as a shared constant (asked; no finding)

It is the right home: it is defined once beside its first user, has the library's `RUN_LOG_` prefix like `RUN_LOG_TEST_RE`, and its comment says what it guarantees ("a count bash compares as decimal"). It closes the octal (`01`) and overflow cases in every consumer at once (probe: both → `partial`). The bound holds: 18 digits is at most 10^18−1, below bash's 2^63−1. Two observations, neither a finding:
- Exposing it is what lets the report re-implement the comparison (F1). A predicate function would keep the regex private; a constant invites copies of the test around it.
- The report's per-file check `total =~ ^[0-9]+$` (`test-run-report.sh:103`) does not use it. That is correct: `total` comes from `run_log_count`'s own arithmetic counter, never from a record, so no octal or overflow input reaches it. The runner's `--jobs` check is a different domain (1 to 999) with its own regex.

## Out of scope, noted for the rubric

- The label names "a setup_file failed" but not "a file did not parse", the likelier cause when `expected=?` (bats could not count). The Next line and the `--failed` message name both. Wording only.
- `git status` in the worktree shows `docs/reviews/code-fact-check-report-r{1,2,3}.md` staged as deleted and present as untracked. That is another pass's working state, not this branch's code; mentioned so the merge step does not commit it by accident.

## What Looks Good

- The A18 fix is a one-line reorder in the shared verdict, and every consumer picked it up with no other code change. That is the payoff of last round's move of the verdict into the library.
- The precedence now matches what the verdict's comment always claimed: unresolved needs a full run, whatever the count.
- `RUN_LOG_COUNT_RE` replaced two independent `^[0-9]+$` checks with one guarded definition.
- The report still writes nothing; the runner still owns the only writes; no new dependency, layer crossing or cycle.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Report label re-implements the verdict's count test (consistent today; diverges only if the partial rule changes) | Informational | `scripts/test-run-report.sh:75-78`; `scripts/lib/run-log.sh:75-78` | High |

## Overall Assessment

8d2abc86 holds structurally. The prior F1 (verdict order) is fixed in the one shared function and verified by probe and by the new test. The prior F2 (setup_file wording) is fixed in the report and the runner's help. `RUN_LOG_COUNT_RE` is a sound shared constant. The only new observation is that the report's count-based label repeats the verdict's count test rather than asking the library for it. That repetition is intentional, documented and consistent in every case today, so it is Informational: worth folding into the library together with any future change to the partial rule, not before. Nothing blocks the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-test-run-resume/docs/reviews/architecture-review-2026-12-08-test-run-resume-824f2d66.md, structured per the architecture-review skill, first line `Commit: 824f2d66`.
- Answered: yes. 4ad9bf7c F1 (verdict order) and F2 (setup_file wording) are fixed in 8d2abc86, checked by reading, a library probe and the worktree's resume/report tests (12/12 ok). The label logic does repeat the verdict's count test (F1 here, Informational). RUN_LOG_COUNT_RE is sound as a shared constant (no finding).
- Out of scope: the label's missing "file did not parse" wording; the stray fact-check report status in the worktree; prose files and test bodies.
- Escalate: nothing. F1 needs no fix for this merge; tie it to the prior F3 (`last-run` writer) as a "do it when the record or the partial rule changes" item if the rubric wants a row.
- Decisions I made: rated F1 Informational rather than Minor, because the duplication is deliberate, documented at `test-run-report.sh:73`, and agrees in every probed case; harm needs a future change to the partial rule.
