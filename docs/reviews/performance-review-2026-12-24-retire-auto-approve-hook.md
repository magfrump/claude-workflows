Commit: 71f3b57f

# Performance Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (full branch, 71f3b57f)
**Date:** 2026-12-24
**Based on:** `docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md` (30 claims)

**Result:** no performance reason to hold the merge. One Low finding and two Informational ones.

## Data Flow and Hot Paths

- **Hot: the `PreToolUse` hooks on Bash.** They run before every shell command (65,154 in 30 days here, by the project's own count). `main` wires three: the write guard, the auto-approve hook and the commit gate. This branch leaves two. N is one command per call.
- **Cold: the settings merge.** `link-claude-home.sh` runs once per container start, over a settings file with a handful of hook groups. The merge program is unchanged, and its input is one entry smaller.
- **Cold, but large: the image build.** The branch deletes a layer that sits above the Android, Rust, .NET, Claude Code and elan layers.

One short timing run, on 16 cores at load 44, 9 interleaved rounds, command `ls -la | head`, with an empty config directory and no project rules. That is the auto-approve hook's cheap case.

| Started together | Median | Min | Max |
|---|---|---|---|
| auto-approve alone (`main`'s copy) | 118 ms | 68 ms | 125 ms |
| guard alone | 69 ms | 66 ms | 125 ms |
| commit gate alone | 70 ms | 65 ms | 128 ms |
| `bash` on a missing file | 4 ms | 2 ms | 10 ms |
| all three | 126 ms | 69 ms | 184 ms |
| guard and gate | 120 ms | 75 ms | 175 ms |

The last two rows differ by less than the noise. This run supports the direction of the saving at most, not its size.

## Findings

#### 1. The next build also moves Claude Code to that day's `latest`, and the notes mention only a slower build

**Severity:** Low
**Location:** `devcontainer-config/Dockerfile:143` (where the layer was removed), `:372-380`; `docs/working/research-2026-12-24-retire-auto-approve-hook.md:113`
**Move:** Question the cache; price the deployment environment
**Classification:** Macro (every later layer is rebuilt) / Cold path (once per image build). Low by the matrix.
**Confidence:** High that the later layers lose their cache, by Docker's rule and the file's own comment; Medium on the version change, which needs a newer release to exist. No image was built.
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
`devcontainer-config/Dockerfile:372-373`
```
# Docker reuses this layer until something above it changes, so `latest` means the
# latest on the day it was built. To fetch the current one, change the date in
```
`devcontainer-config/devcontainer.json:29`
```
      "CLAUDE_CODE_VERSION": "latest",
```
`docs/working/research-2026-12-24-retire-auto-approve-hook.md:113`
```
- The next image build redoes every layer below the removed one, so it is slower once.
```

The removed layer sits above the `npm install` of Claude Code, so the build after this merge runs that install again although `CLAUDE_CODE_REFRESH` has not changed. It also downloads the JDK, the Android SDK (about 2 GB by the Dockerfile's comment), Rust and .NET again. The size of the delay is unknown. The version change matters more: this branch's evidence was taken on 2.1.358, and the build runs `cc-mod-check.sh` against whatever version arrives, so a failure there could look like this branch's fault. The cost is paid once, because project images share these layers.

**Recommendation:** Keep the change. Extend line 113 to say that the build also installs that day's Claude Code, and release it together with any other pending Dockerfile change so the rebuild is paid once.

#### 2. Row 97's "0.1 to 0.2 s on each shell command" is the hook's own run time, not the wait it added

**Severity:** Informational
**Location:** `docs/decisions/log.md:120`
**Move:** Find the contention point (concurrent hooks: the slowest sets the wait)
**Classification:** Micro / Hot path (every Bash call). Below the matrix default because only the wording is at issue.
**Confidence:** Medium
**Baseline:** 163 ms, minimum of 50 runs of the hook alone as then installed (`docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md`, 268 KB trust record)
**Legibility-target:** for-author

**Evidence:**
`docs/decisions/log.md:120` (one sentence of the row)
```
It cost 0.1 to 0.2 s on each shell command and about 1,800 lines to keep matched to each Claude Code release.
```
`docs/working/research-2026-12-23-auto-approve-widening.md:98` (part of the row)
```
It is the slowest of the three hooks that run together; without it the wait for all three fell by 40 to 75 percent, 0.04 to 0.2 s, in timings on a loaded machine
```

The three hooks run together, so removing one saves only the time by which it outlasted the others. The cited research gives that as 0.04 to 0.2 s. The row's lower bound of 0.1 s therefore overstates the wait saved. The decision does not depend on it.

**Recommendation:** Optional: write "It ran for 0.1 to 0.2 s on each shell command (0.04 to 0.2 s of added wait)".

#### 3. A stranded entry costs one failed `bash` start per shell command

**Severity:** Informational
**Location:** `guides/bare-host-hook-wiring.md:221-223`
**Move:** Count the hidden multiplications
**Classification:** Micro / Hot path (every Bash call), only in a settings file the merge does not clean. Below the matrix default because it is rare and cheaper than the hook it replaces.
**Confidence:** High on the process cost; the cost of the error line inside Claude Code was not measured
**Baseline:** 4 ms median for `bash` on a missing file (this review's run, 9 rounds, load 44)
**Legibility-target:** for-author

**Evidence:**
`guides/bare-host-hook-wiring.md` (last bullet, final lines)
```
  `install.sh` unwires it (its review shows an `UNWIRE hook:` line). It stays wired only if
  you put a hook of your own inside the same group, or merge by hand: then each shell
  command shows a non-blocking error for the missing file until you delete the entry.
```

Where the old entry survives, each shell command starts a `bash` that exits 127. That is far cheaper than the hook was, and the guide already tells the reader to delete the entry.

**Recommendation:** None needed.

## Endorsements

- The merge drops the old entry from already-merged settings, so the per-command process goes at the next container start with no hand edit, apart from the exceptions in the fact-check. `[fact-check: claim 21 — Mostly accurate]`
- A leftover entry for the missing file neither blocks nor approves a command. `[fact-check: claim 20 — Verified]`
- The commit gate reads its input with one `jq` and leaves at the `git commit` pattern test for other commands, before any `git` call. `[read: hooks/live-verify-gate.sh:86-98]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Next build also moves Claude Code to `latest`; notes say only "slower" | Low | `devcontainer-config/Dockerfile:143`, `:372-380` | High / Medium |
| 2 | Row 97 gives run time as if it were added wait | Informational | `docs/decisions/log.md:120` | Medium |
| 3 | Stranded entry costs one failed `bash` start per command | Informational | `guides/bare-host-hook-wiring.md:221-223` | High |

## Overall Assessment

The branch removes work from the hottest path in this repository, one process tree per shell command, and adds none there. Its one real cost is a single full rebuild of the image's large layers, which also brings in a new Claude Code version if one is out. That is a release note, not a defect, and all three findings can be handled in prose. More timing would not change the result; the size of the saving is best taken from the earlier measurements, because this machine was too loaded to resolve it.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/performance-review-2026-12-24-retire-auto-approve-hook.md, structured per the performance-reviewer skill.
- **Answered:** the per-command hook cost, the settings merge, the image build cache, and the cost claims in the changed prose.
- **Out of scope:** an actual image build, timing inside a live Claude Code session, and the write guard's own cost.
- **Escalate:** the next image build will install that day's Claude Code even though `CLAUDE_CODE_REFRESH` is unchanged (finding 1).
