Commit: 5e089c4a

# Performance Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (full branch, 5e089c4a), third and last pass
**Date:** 2026-12-24
**Based on:** `docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md` (merged, k=3)

**Result:** no findings. No timing was run in this pass, and no image was built.

## Data Flow and Hot Paths

- **Hot: the `PreToolUse` hooks on Bash.** They run before each shell command (65,154 in 30 days here, by the project's own count). The branch takes one of three away. The write guard and the commit gate stay, and neither file is changed.
- **Cold: the settings merge.** `link-claude-home.sh` runs it at each container start, over a handful of hook groups. The merge program is unchanged, and its input has one entry fewer.
- **Cold, but large: the image build.** The removed layer sits above the Android, Rust, .NET, Claude Code and elan layers, so the next build redoes them once.

### What changed since pass 2

Outside `docs/`, one line differs from 5e026a41: a longer `grep` pattern in `test/link-claude-home-wiring.bats:233`. It has no runtime cost worth stating.

Pass 1's findings stay closed. The build's side effect is described at `docs/working/research-2026-12-24-retire-auto-approve-hook.md:115` (claim 11b, Verified). Row 97 gives the hook's cost as run time, not as added wait (`docs/decisions/log.md:120`; claim 3, Verified). The guide says to delete a leftover entry by hand (claims 12 and 13, Verified).

## Findings

No findings.

## Endorsements

- The merge takes the old entry out of settings that were already merged, except in the cases the guide lists, so the hook's process per shell command goes with it. **Legibility-target:** for-orchestrator-synthesis `[fact-check: claim 12 — Verified]`
- Nothing else in this repository used the removed `shfmt` layer, so its download is not needed elsewhere in the build. **Legibility-target:** for-orchestrator-synthesis `[fact-check: claim 4 — Verified]`
- For a command that is not a `git commit`, the commit gate reads its input with one `jq`, tests the text with one `grep`, and exits before the lines that inspect the commit. **Legibility-target:** for-orchestrator-synthesis `[read: hooks/live-verify-gate.sh:86-98]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | None | — | — | — |

## Overall Assessment

The branch removes a process from the hottest path in this repository and adds no work there. Its one cost is a single rebuild of the image's large layers. The notes for the dev cycle state that cost, and the Claude Code version change that comes with it. Nothing here needs profiling before the merge.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/performance-review-2026-12-24-retire-auto-approve-hook.md, structured per the performance-reviewer skill.
- **Answered:** the per-command hook cost, the settings merge, the image build cache, the cost claims in the changed prose, and the state of pass 1's three findings.
- **Out of scope:** an actual image build, timing inside a live Claude Code session, and the write guard's own cost.
- **Escalate:** none.
