# Pre-mortem: the mod check as gate code

**Proposal:** `docs/working/plan-2026-12-23-mod-check-gate-code.md`
**Date:** 2026-12-23
**Upstream what-if analysis:** none

The threat model is S1 in `docs/constraints.md`: gates stop honest slips by a loop, and outside parties' text stays in scope. A deliberately hostile loop or commit, and planted git config, hooks or refs, are out of scope and listed here once.

## Bypass families

How a change to the mod check could land with no owner's review, no trailer, or no notice at a release.

| Family | Covered? |
|---|---|
| The path in another case (`Scripts/CC-Mod-Check.sh`) | By the merge gate, which compares lower-cased paths. The hook compares exact case, for every file it gates; on Linux such a path is another file, which nothing runs |
| The script renamed, deleted, or replaced by a symlink | Yes. The hook lists both sides of a rename and never reads a deletion or a mode change as comment-only. The gate lists changed paths, so the old name is there |
| The change made elsewhere: the Dockerfile line or `probe_mods` in the launcher drops the check, or the managed settings file (a Dockerfile line) changes | By the trailer only: both files were already in `enforcement`. Neither is in `GATE_CODE`, so a self-merge can still land such a change. Unchanged by this work, which adds one path |
| A helper file the script reads or sources | None exists: it sources nothing. A future one must join the lists |
| The test weakened (`test/scripts/cc-mod-check.bats`) | Not covered, on purpose. No gate's test is in the lists; the build and the launch run the script against the real Claude Code |
| A commit the hook does not see (`git -C DIR commit`) | Known gap, unchanged (Q-379, the owner's choice to leave the hook so). The trailer scan covers the path after the fact |
| A real change dressed as a comment | The shebang line reads as a comment to the hook, for every script it gates. Unchanged; the merge gate and the release check read paths, not lines |
| Only one of the copies updated | For the copies something acts on: tests hold the skill's copies and the paste's count to the lib's pattern. Two comments (the `build-loop.sh` header, the one above `GATE_CODE`) are kept by hand |
| An old image's gate judges the merge | Open until the next release: the running gate does not know the path. Stated in the research doc |

This change can close no more of these: the open ones need other paths in the lists, a change to the hook's own code, a test, or a release.

## Failure narratives

1. **"The release paste refused every release."** The path joined PATHS and the count stayed at 11, so all twelve checks passed and the `case` took its refusing arm. Root cause: a number kept by hand beside a list. Guard: the test computes the count from PATHS and runs the paste with a stub installer. **Severity:** high. **Plausibility:** low.
2. **"The paste installed after eleven of twelve checks."** The same slip from the other side: with the count left at 11, one failing check makes exactly 11. Guard: the test changes each path in turn and expects a refusal with no install. **Severity:** high. **Plausibility:** low.
3. **"The trailer scan stopped working."** The new alternative was added on a line of its own, and the scan refuses a hook it cannot model. Guard: the path goes inside the existing quotes, and the scan's suite runs on the real hook. **Severity:** medium. **Plausibility:** low.
4. **"Everyone writes `Live-verified: no` on it and nobody checks."** The trailer asks and does not judge. Mitigation: the check runs at every image build and launch, so a script that wrongly fails stops the next one. One that wrongly passes may not show (the build's `--control` run catches a fault in the judging both runs share, not one in the plain run's own branch), and there the owner's merge entry is the guard. **Severity:** medium. **Plausibility:** medium.

## Recommendations

- Before merge: run the paste's test and both hook suites.
- Accept: the Dockerfile and launcher row, as before this work.
