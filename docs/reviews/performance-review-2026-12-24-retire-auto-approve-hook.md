Commit: 5e026a41

# Performance Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (full branch, 5e026a41), final confirming pass
**Date:** 2026-12-24
**Based on:** `docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md` (merged, k=3)

**Result:** no findings. No timing was run in this pass, and no image was built.

## Data Flow and Hot Paths

- **Hot: the `PreToolUse` hooks on Bash.** They run before each shell command (65,154 in 30 days here, by the project's own count). The branch takes one of three away and leaves the write guard and the commit gate, both unchanged.
- **Cold: the settings merge.** `link-claude-home.sh` runs it at each container start, over a handful of hook groups. The merge program is unchanged, and its input has one entry fewer.
- **Cold, but large: the image build.** The removed layer sits above the Android, Rust, .NET, Claude Code and elan layers, so the next build redoes them.

### Pass 1's findings at this commit

| Pass 1 finding | State at 5e026a41 |
|---|---|
| 1. The next build also installs that day's Claude Code; the notes said only "slower" | Fixed: `docs/working/research-2026-12-24-retire-auto-approve-hook.md:115` now says so, and says a mod-check failure there need not come from this change. The fact-check could not run a build (claim 17, Unverifiable); the layer order supports it. |
| 2. Row 97 gave the hook's run time as if it were added wait | Fixed: `docs/decisions/log.md:120` now reads "0.1 to 0.2 s of run time on each shell command" (claim 5, Verified). |
| 3. A leftover entry costs one failed `bash` start per command | No change was needed. The guide's last bullet now lists more ways an entry can stay, and says to delete it by hand (claim 24, Verified). |

## Findings

No findings.

## Endorsements

- The merge takes the old entry out of settings that were already merged, so its process per shell command goes at the next container start. The exceptions are the ones the guide lists. `[fact-check: claim 3 — Verified]`
- Nothing else in the repository used the removed `shfmt` layer, so no later build step has to download it again. `[fact-check: claim 4 — Verified]`
- The commit gate reads its input with one `jq` and leaves at the `git commit` pattern test for other commands, before its first `git` call. `[read: hooks/live-verify-gate.sh:86-98]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | None | — | — | — |

## Overall Assessment

The branch removes a process from the hottest path in this repository and adds no work there. Its one cost is a single rebuild of the image's large layers, which the notes for the dev cycle now state together with the Claude Code version change that comes with it. The changes since pass 1 are prose, comments and test comments, and add no runtime work. Nothing here needs profiling before the merge.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/performance-review-2026-12-24-retire-auto-approve-hook.md, structured per the performance-reviewer skill.
- **Answered:** the per-command hook cost, the settings merge, the image build cache, the cost claims in the changed prose, and the state of pass 1's three findings.
- **Out of scope:** an actual image build, timing inside a live Claude Code session, and the write guard's own cost.
- **Escalate:** none.
