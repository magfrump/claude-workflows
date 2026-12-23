Commit: 862d8779

# Performance Review — test/three-test-gaps

**Scope:** `git diff main...HEAD`: three bats files and one research doc (`docs/reviews/` excluded)
**Date:** 2026-12-23
**Based on:** Stage 1 fact-check summary (k=3) in `shared4.md`; timings I ran for this review

### Data Flow and Hot Paths

No shipped code changes. The affected path is the test suite: **cold**, once per suite run, with small fixed inputs.

- **`test/cc-first-open.bats`**: adds an integer counter and an equality check. No new sleep or process launch.
- **`test/cc-isolated-functions.bats`**: the profile case now composes 11 times (10 profiles alone, plus one real grant) instead of 2. The cost is linear in the number of profiles. All 10 profile files total 427 lines.
- **`test/scripts/dev-cycle.bats`**: the single nested line grows from 1000 to 2040 sequences. Three `grep` passes over captured output are added. The number of digest runs is unchanged.

**Case timings.** I ran main's test files in a scratch copy and the branch's in the worktree, alternating. The machine had 16 cores and a load average of about 12 to 15. Figures are user CPU seconds and include bats' own start-up.

| Changed cases | Main | Branch | Pairs |
|---|---|---|---|
| `cc-first-open.bats` (2 deadline cases) | 1.3–1.8 | 1.2–1.9 | 4 |
| `cc-isolated-functions.bats` (profile case) | 2.2–3.1 | 2.0–3.1 | 4 |
| `dev-cycle.bats` (scrub case) | 11.0–15.4 | 12.3–14.7 | 3 |

The ranges overlap in every row, so any added cost is below this machine's noise. This agrees with the research doc's claim that the changed cases take the same time as before. I did not time the whole files.

**Direct measurements:**
- Composing all 10 profiles one after another took 0.064 s in total.
- The scrub took 4–9 ms of CPU on the nested line at both 1000 and 2040 sequences, so the longer line does not measurably use up the 12 s CPU limit.
- The unchanged 1200-line input took 3.3–3.5 s of CPU in the scrub. That is inside the test comment's stated range (1.2–1.4 s quiet, up to 4.7 s busy) and well below the 12 s limit. The branch does not change this input.

### Findings

No findings.

### Endorsements (evidence-gated)

- The longer nested line stays within the scrub's existing per-line bound: the scrub cuts any line over 4096 bytes before its deletion loop, and resumes at most 3 bytes before each deletion. `[read: scripts/lib/dev-cycle-read.sh:114-131]`
- The new deadline assertions use the held clock and a counter, so they add no wall-clock wait. `[read: test/cc-first-open.bats:52-61]`
- The new scrub assertions reuse the `$output` already captured by each `run`, so they add no digest run. `[read: test/scripts/dev-cycle.bats:177-190]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| – | None | – | – | – |

### Overall Assessment

The change is performance-neutral at the scale it runs at. The only multiplied work is one short script launch per egress profile, about 6 ms each. That would stay negligible even with several times as many profiles. The enlarged scrub input is bounded by the existing line cut and leaves the CPU limit's headroom unchanged. No further profiling is needed before merge.

### Goal-Alignment Note

- **Success criterion:** A markdown performance review, structured per the performance-reviewer skill.
- **Answered:** yes, no performance findings.
- **Out of scope:** whole-file and full-suite timings (the brief said not to run whole suites); correctness, security and prose accuracy (other stages).
- **Escalate:** nothing.
