Commit: 2b75de53

# Performance Review — feat/git-exec-state-answer-filter, pass 2 (fix round c74f03ff..HEAD)

**Scope:** `git diff c74f03ff..HEAD` (b1c37eac, 7397ff0e, 2b75de53), plus the seven override-log rows and the rubric's Status / Author-note cells. Partial scope: the unit's first six commits are context only, not under review.
**Date:** 2026-12-15
**Based on:** pass-2 code-fact-check (66 claims, 0 Incorrect; `fc-summary.md`), pass-1 performance review (`docs/reviews/performance-review-2026-12-15-git-exec-state-answer-filter-p1.md`)

## Measurements taken for this pass

All measurements are from the worktree at 2b75de53, on a 16-core WSL2 host, on 2026-12-14 at about 23:37 local time. The 1-minute load average was 4.5 to 6.5, so other sessions were running and the figures are noisy.

| What | Command | Result |
|---|---|---|
| Full digest on the real checkout (read-only) | `bash -c 'TIMEFORMAT=...; time timeout 300 bash scripts/dev-cycle.sh > $S/digest.out'` | real 8.908 s (user 6.47, sys 3.28), exit 0; the digest printed `Section 7c took 7 s.` |
| Test file | `time timeout 600 bats --timing test/scripts/git-exec-state.bats` | 12/12 ok, real 54.9 s; test 6 (differential corpus) 29.86 s; test 9 (new tie test) 45 ms; the others 0.9 to 12.7 s |

`/usr/bin/time` is not installed, so the first attempt failed with exit 127. The timings above come from bash's `time` instead. Scratch outputs are under `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-git-exec-state-answer-filter/p2/perf/`.

## Data Flow and Hot Paths

- **Section 7c** (`scripts/dev-cycle.sh:811-814`) runs once per digest, and the digest runs once per dev-cycle iteration. This is a cold path by call frequency. Its wall time still matters, because the cycle's agent waits on it every iteration.
  - The fix round adds two things there: a `$SECONDS` read before `ges_recorded`, and an `echo` with integer arithmetic after `ges_run`.
- **`ges_baseline`** (`scripts/lib/git-exec-state.sh:127-154`) runs once per `--git-exec-baseline Q-NNN` call. That happens at most a few times per cycle.
  - The new `*)` arm runs only when `check_answer` printed a line that is none of `keep|drop|done|unrecognized ID`, `open ID` or `skip ID: ...`. In practice that means the ` from PATH:LINE` (open entry) shape.
  - On that arm the function returns before `ges_load`, `ges_snapshot` and `ges_hash`, so it never pays for the scan.
- **The test file** is tagged `# @category fast`. `scripts/run-tests.sh --jobs N` runs files side by side with `--no-parallelize-within-files`, so this file is one serial unit in a parallel run.

## Findings

#### 1. A8's revisit trigger has no reader: the skill never reads or records the printed seconds

**Severity:** Low
**Location:** `scripts/dev-cycle.sh:812-814`; `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md:67`
**Move:** Find the work that moved to the wrong place (the measurement is in place, but no one consumes it)
**Classification:** Micro (no added runtime cost; this is about monitoring) / Cold path (once per digest)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** `Section 7c took 7 s.` in a digest whose wall time was 8.908 s, measured for this pass on `/workspace` at 2b75de53

**Evidence:**
```
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # The scan walks the whole checkout, about 0.1 s per repository or worktree in it: most of a digest's time, so it is shown.
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```
Rubric A8 author note (`:67`, excerpt): "The digest prints `Section 7c took N s.` after the section ... Revisit trigger: the printed time passes 30 s on the owner's checkout."

The fix round prints the section's time, which is what pass 1 recommended. The problem is that nothing downstream acts on the number:

- `skills/dev-cycle/SKILL.md:445-448` tells the cycle to copy the `Git exec state hash:` line into the record. It says nothing about the `Section 7c took` line.
- The number goes into no cycle record, so no one can see a trend.
- The 30 s trigger is written only in a rubric author-note cell. A8 is marked Fixed, so it has no override-log row. The research doc's "For the dev cycle" bullet (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:115`) does not carry the trigger either.

The trigger also conflicts with an older one:

- The 2026-09-27 `integrate/q076` override-log row (`docs/reviews/override-log.md:152`) says to revisit "if a real checkout exceeds ~10 s per snapshot".
- The fix round's own research doc says that row "is at its trigger" (pass 1 measured 19.75 s on a cold cache).
- So the new trigger (30 s) is three times higher than one that has already fired, and no reason is given for the change.

The real handoff is the roadmap bullet. The printed line is for information and is never checked.

Whether "measure and hand over" is enough depends on that roadmap bullet being filed. For this unit, I think deferring is right: the cut pass 1 named moves the worktree-layout decision into the host scan, and that needs its own security read (A7).

**Recommendation:** Do one of these:
- Make the trigger watchable: have the skill copy the `Section 7c took` line next to the hash line in the record.
- Or drop the 30 s trigger from A8. Then the 2026-09-27 row (already at its trigger) and the research doc's roadmap bullet are the only handoff, and the orchestrator confirms the dev cycle files that bullet as a roadmap item.

If a trigger stays, use one threshold and give the reason for it.

#### 2. C9's revisit trigger "the corpus passes 150 cases" has no counter; its "about 90 s" depends on host load

**Severity:** Informational
**Location:** `docs/reviews/override-log.md:1136`; `test/scripts/git-exec-state.bats:214`
**Move:** Ask "what's the size of N?"
**Classification:** Micro / Cold path (test suite)
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** test 6 took 29.86 s of a 54.9 s file run (`bats --timing`, measured for this pass); pass 1 measured 52.5 s of about 90 s

**Evidence:**
```
| 2026-12-15 | `feat/git-exec-state-answer-filter` | The differential test takes 47 to 52 s of its file's about 90 s, and the file is tagged `fast`, `test/scripts/git-exec-state.bats:2,146` (performance pass 1 #2, tech-debt D3 and D7; rubric C9) | 🟢 Consider (Low) | Defer | ... Revisit trigger: this file sets the floor of a `--jobs` run of the suite, or the corpus passes 150 cases; then move the test to its own file. |
```
```
    [ "$NW" -ge 30 ] || { echo "only $NW cases wrote a baseline: the corpus no longer tests the accept side"; return 1; }
```

The test counts only the cases that write a baseline (`NW`). Nothing counts or prints the total number of cases, so "passes 150 cases" can only be checked by hand. The fact-check had to count the 116 cases manually.

The other trigger, "sets the floor of a `--jobs` run", is observable, but only if someone runs `bats --timing` under `--jobs`. Nothing records per-file times.

The run time in the row varies with host load:
- Pass 1 measured 52.5 s of about 90 s.
- This pass measured 29.9 s of 54.9 s, at a lower load.

This round's two new corpus cases follow the refusal path, which returns before the snapshot. At roughly 0.26 s per case (29.86 s / 116), they add about 0.5 s. That is small, and it does not change the Defer.

**Recommendation:** Add a total-case counter next to `NW` and assert or print it, so the 150-case trigger can be checked mechanically. Otherwise, reword the trigger as "the corpus has grown by a third" and leave the count to the reviewer. The deferral itself holds.

#### 3. C10's second revisit clause cannot be observed from the one printed number

**Severity:** Informational
**Location:** `docs/reviews/override-log.md:1137`; `scripts/dev-cycle.sh:812`
**Move:** Count the hidden multiplications (one number covers two costs)
**Classification:** Micro / Cold path
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 0.131 s for 40 cycle records (pass 1's measurement, 2026-12-14); 40 records on main today (`ls docs/working/cycles/cycle-*.md | wc -l`, this pass)

**Evidence:**
```
| ... | `ges_recorded` reads the cycle records oldest first on every digest, `scripts/lib/git-exec-state.sh:112` (performance pass 1 #3; rubric C10) | 🟢 Consider (Informational) | Defer | 0.13 s over 40 records beside a 7 s scan. Revisit trigger: the records pass 300 files, or the section's printed time is dominated by anything but the scan. |
```
```
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
```

The timer starts before `ges_recorded`, so the one printed number covers both the record read and the scan. It cannot show which of the two dominates.

The first clause (300 files) is measurable, and it is a long way off: 40 records now.

The time is in integer `SECONDS`. Two whole-second reads can be off by just under 1 s either way, which is about ±14% at 7 s. That is enough precision for a 10 to 30 s threshold, and far too coarse to see `ges_recorded`'s 0.13 s.

**Recommendation:** Drop the second clause, or reword it as "a `--timing` probe shows `ges_recorded` above 1 s". The Defer holds.

## Pass-1 performance findings: does the fix round's disposition hold?

| Pass-1 finding | Rubric row / disposition | Holds? | Note |
|---|---|---|---|
| 1. 7c is 85 to 90% of digest time (Medium) | A8, ✅ Fixed b1c37eac (prints elapsed seconds; roadmap handoff in research doc) | **Holds, with a gap** | The printed line is what pass 1 recommended, and its numbers check out: 7 s printed against 8.9 s for the whole digest, today. The cost itself is unchanged and is properly deferred to the roadmap, because the cut needs a host-tool security read. The gap is that the 30 s trigger has no reader and conflicts with the 10 s row already at its trigger (finding 1). The line adds nothing measurable to the run, and it does not break the output contract (see Endorsements). |
| 2. Differential corpus is a serial floor (Low) | C9, Defer (override-log row) | **Holds** | Re-measured at 29.9 s of 54.9 s. The new cases add about 0.5 s and the tie test 45 ms. The 150-case trigger needs a counter (finding 2). |
| 3. `ges_recorded` scans old records (Informational) | C10, Defer | **Holds** | 0.13 s; the first trigger is measurable, the second is not (finding 3). |
| 4. Interrupted digest leaks temp dir (Informational, speculative) | C11, Won't-Fix | **Holds** | `ges_run` removes `$d` after the subshell on both the success and death paths (`:157`). Only a signal that kills the parent shell skips the `rm`, and the row names that case. The row's `:151` cite is stale; it should be `:156-158` (fact-check claim 19a). |

## Endorsements

- The `*)` arm of `ges_baseline` calls `answer_word` through a single `$(...)`. `answer_word` is one `case` with a `printf`, with no loop and no I/O. The arm runs only on the refusal path for an unmodelled or open-entry line, and it returns before `ges_load`/`ges_snapshot`. So its cost is one subshell per `--git-exec-baseline` call that reaches it, a few ms. `[read: scripts/lib/git-exec-state.sh:127-154, scripts/lib/dev-cycle-read.sh:1413-1415]`
- The new `Section 7c took` line still leaves a newline after the `Entry heading:` line, which `test/scripts/git-exec-state.bats:67` requires. The skill's wording changed from "ends with" to "prints" an `Entry heading:` line. `sec()` extracts `/^## 7c/,/^## 8/`, so it includes the line, and test 1 asserts on it. No consumer found in `scripts/`, `skills/` or `test/` reads 7c's last line positionally (search: `rg 'Entry heading|Git exec state hash|Section 7c|tail -n'`). `[read: scripts/dev-cycle.sh:809-814, test/scripts/git-exec-state.bats:23-28,60-67, skills/dev-cycle/SKILL.md:446-448]`
- The whole test file passes at 2b75de53 (12/12, 54.9 s), and the tie test (test 9) takes 45 ms. `[unverified — submitted as claim]`: it was executed in this pass, but on one run under shared host load; the fact-check's own run is the binding verdict.
- The digest's printed 7c time (7 s) is consistent with its total wall time (8.9 s) and with pass 1's figure of 1.4 s for sections 1 to 7b. `[unverified — submitted as claim]`: one run on a warm cache; no per-section timestamps were taken in this pass.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A8's 30 s revisit trigger has no reader (the skill never records the printed time) and sits above the 2026-09-27 10 s trigger that has already fired | Low | `scripts/dev-cycle.sh:812-814`; rubric `:67` | High |
| 2 | C9's "150 cases" trigger has no counter; its run time depends on host load | Informational | `docs/reviews/override-log.md:1136` | High |
| 3 | C10's "dominated by anything but the scan" cannot be seen from one combined integer | Informational | `docs/reviews/override-log.md:1137` | High |

## Overall Assessment

The fix round adds no runtime cost that matters. The timing line is one `$SECONDS` read and one `echo`. The `answer_word` arm costs one subshell on a refusal path that skips the scan. The tests add about 0.5 s to a 30 s corpus.

All four of pass 1's performance dispositions hold. The weak point is the paperwork around the deferral, not the code:
- A8's 30 s trigger has no reader.
- It contradicts an existing 10 s trigger that has already fired.
- C9's and C10's triggers are partly unmeasurable as written.

The section's real cost, about 7 s warm and about 20 s cold per digest, is unchanged. For this unit it is properly deferred to the roadmap, as long as the "For the dev cycle" bullet is actually filed as a roadmap item. None of these findings needs another implementation round. They are wording fixes to the triggers, or one skill sentence that records the printed time.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/performance-review-2026-12-15-git-exec-state-answer-filter-p2.md, structured per the performance-reviewer skill.
- Answered: yes
- Out of scope: the correctness wording issues the fact-check raised (claims 47/50b/55/61), because they are not performance; a cold-cache digest timing, because I ran the digest once only, as the brief allows.
- Escalate: confirm that the research doc's "Scan cost, for the roadmap" bullet becomes a filed roadmap item. A8's 30 s trigger has no reader, and the 2026-09-27 10 s trigger has already fired.
- Questions I would have asked: whether A8 should be "Deferred" rather than "Fixed", given the cost is unchanged.
- Decisions I made: I judged A8 as "holds with a gap", since the printed line was pass 1's own recommendation. I counted executed but single-run timings as unverified.
