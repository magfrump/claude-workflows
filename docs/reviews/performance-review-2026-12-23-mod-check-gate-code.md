Commit: a3f42d18

# Performance Review — feat/mod-check-gate-code

**Scope:** `git diff main...HEAD` (one commit, a3f42d18; merge base 025837a9)
**Date:** 2026-12-23
**Based on:** the fact-check summary in shared/block-2.md (29 claims)

### Data Flow and Hot Paths

All paths here are cold: per commit, per merge, per release, per image build or per test run.

- **Patterns.** `GATE_CODE` and the hook's `enforcement` each gain one alternative. They are matched against changed-path lists, typically tens of entries. No process, loop or read is added.
- **Release paste.** It checks one more path, which costs two more `git rev-parse` calls per release.
- **Mod check.** Only the header comment of `scripts/cc-mod-check.sh` changes. The launcher already ran the check before each session, so launches gain no work.
- **Image layers.**
  - The Dockerfile edit is a comment inside the per-project tail (lines 495-499), below every toolchain layer. Comments are not part of a layer's cache key, so the shared layers above stay cached.
  - The release does re-run the tail once. The changed `claude-home/` payload invalidates `COPY claude-home/` (line 516), and the new `CC_CONFIG_HASH` applies to the RUNs after it, including the two mod checks. Every bless that ships a payload change already does this.
  - I read this from the Dockerfile; I ran no image build.

**Test time**, from `bats --timing` with the host at load average about 45, so noisy:

| Test | /workspace main (ab8dabce) | This branch |
|---|---|---|
| Release paste, broken at every word (existing test), run 1 | 30.2 s | 36.4 s |
| Same test, run 2 | 36.5 s | 40.6 s |
| Two new hook cases | n/a | 1.5 s and 0.4 s |
| New trailer-scan case | n/a | 0.7 s |
| `merge-gate-STEM-SHA12` case (one more loop entry) | not measured | 9.9 s |

- The branch was slower in both pairs, by 6.3 s and 4.0 s. The spread between two runs of the same code was 6.4 s and 4.1 s, so these runs do not separate a real increase from noise.
- /workspace main is ahead of this branch's merge base, so the comparison is approximate.
- Structurally, one more path adds one word to the paste, so one more break position in each of the two `broken` passes. It also adds one more "changed after M" round, run under up to three shells.
- Each such round checks every path, so that part grows with the square of the path count. The count is now 10 including the installer, so this does not matter at this size.
- All the tests in the table passed.

### Findings

No findings.

### Endorsements

- The Dockerfile comment sits in the per-project tail, after the last toolchain layer. `[read: devcontainer-config/Dockerfile:489-516]`
- Changing only this comment causes no rebuild of the layers above line 494. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | None | — | — | — |

### Overall Assessment

The change has no material performance cost. It adds one regex alternative in two cold-path patterns, one path to a paste run once per release, and a few seconds of tests at most. The slowest item it touches is the paste test, at 30-41 s under heavy load, and most of that time was there before this branch. No profiling is needed before landing.

### Goal-Alignment Note

- **Success criterion restated:** a complete critique in the performance-reviewer skill's structure, returned as the final message.
- **Answered:** yes. No findings; image layer cache effects were read from the Dockerfile, and test run time was measured.
- **Out of scope:** what the mod check does, its exit codes and its existing per-launch cost; the paste test's existing run time; the fact-check's wording items.
- **Escalate:** nothing.
