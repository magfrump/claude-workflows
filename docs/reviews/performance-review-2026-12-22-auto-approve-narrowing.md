Commit: 0a88f681

# Performance Review — fix/auto-approve-narrowing (final pass)

**Scope:** `git diff main...HEAD`, chiefly `hooks/auto-approve-allowed-commands.sh` (read whole), plus the cost text in the research doc
**Date:** 2026-12-21
**Based on:** `fc-summary.md` (Stage 1, three replicates at 0a88f681)

**Result:** no performance reason to hold the merge. One Low finding and one Informational finding.

## Data Flow and Hot Paths

`hooks/wiring.json:78-85` wires the hook as a PreToolUse command on Bash, so every Bash call pays its cost before running. The path is hot by frequency, but N is small: one command, at most nine settings files and one trust record.

External processes per call, counted with PATH shims over `jq`, `git`, `shfmt`, `perl` and `cat`:

| Case | Old | New |
|---|---|---|
| Repository with no project settings file, or outside a repository | 8 (4 jq, 1 git) | 8 (4 jq, 1 git) |
| Project settings file, trusted, approved | 8 (4 jq) | 9 (5 jq) |
| Same, no rule covers the command | 8 (4 jq) | 9 (5 jq) |
| Same, Edit deny rule, `cp a b` | 8 (4 jq) | 9 (5 jq) |
| Linked worktree, trusted | 8 (4 jq) | 9 (5 jq) |
| Untrusted project, global rules exist | 8 (4 jq) | 9 (5 jq) |
| Untrusted project, no global rules | 8 (approved) | 5 (3 jq, silent) |

The extra `git` call that pass 2 counted is gone. Bash subshell forks are not counted here.

Minimum time per call for `ls -la` in a trusted project (50 interleaved runs, load 35 to 41, 16 cores, jq 1.6):

| Trust record | Old | New | New, trust `jq` stubbed out | Bare `jq` start | Trust `jq` alone |
|---|---|---|---|---|---|
| under 1 KB | 168 ms | 209 ms | 195 ms | 27 ms | 27 ms |
| 268 KB | 163 ms | 229 ms | 181 ms | 28 ms | 32 ms |

This container's own record is 266,854 bytes (I read only its size), so the second row is the realistic one. In an earlier run, two cases with identical process counts differed by +8 and -7 ms. Treat differences of that size as noise.

## Findings

#### 1. The trust lookup adds one `jq` process, and a full parse of `.claude.json`, to every Bash call in a project with a settings file

**Severity:** Low
**Location:** `hooks/auto-approve-allowed-commands.sh:183-189` (whole function), called at `:234-236` in `settings_files` (`:216-255`, read whole)
**Move:** Work moved to the wrong place; serialization tax
**Classification:** Micro (one process, plus a parse linear in record size) / Hot path (every Bash tool call)
**Confidence:** High on the process count; Medium on the milliseconds (loaded machine)
**Baseline:** 163 ms, old hook, `ls -la`, trusted project, 268 KB record, minimum of 50 (my probe, 2026-12-21)
**Legibility-target:** for-author

**Evidence:**
`hooks/auto-approve-allowed-commands.sh:186-188`
```
  jq -en --arg key "$1" \
    '[inputs] | length == 1 and .[0].projects[$key].hasTrustDialogAccepted == true' \
    "$record" >/dev/null 2>&1
```
`hooks/auto-approve-allowed-commands.sh:235`
```
        && [[ -e "$root/.claude/settings.json" || -e "$root/.claude/settings.local.json" ]] \
```

- **When it runs:** before the command is parsed or matched, whenever a project settings file exists, even one with no Bash allow rule. Commands that end silent pay for it too.
- **Size of the cost:** the same call took 229 ms on the new hook, +66 ms. Stubbing out the lookup brought it to 181 ms, so the lookup accounts for most of the increase.
- **Growth:** the whole record is parsed to read one boolean, so cost follows file size. Whole-call minimums of 12 were 303 ms at 297 KB, 395 ms at 3.0 MB and 663 ms at 10 MB, under heavier load. The two large sizes are synthetic; verify data size.

**Recommendation:** Fine to merge as is. If the delay is ever noticed, run the lookup only when a project file's text contains `Bash(`, read with `$(<file)` and no new process. A rule spelled with JSON escapes would then count as untrusted, which only approves less.

#### 2. The header's cost note does not mention this branch's extra process

**Severity:** Informational
**Location:** `hooks/auto-approve-allowed-commands.sh:50-51`; the PROJECT RULES NEED TRUST section (`:123-140`) gives no cost
**Move:** Hidden multiplications
**Classification:** Micro / Hot path
**Confidence:** High
**Baseline:** 163 ms, old hook, same probe as finding 1
**Legibility-target:** for-author

**Evidence:**
`hooks/auto-approve-allowed-commands.sh:50-51`
```
# Each approved call spawns one more jq process than before: about +25 ms
# (mean of 20 approved `git status` calls, 110 -> 136 ms, 2026-09-28).
```

The note is dated and describes the September change, so it is not false. A reader looking for the current per-call cost will miss the second added `jq`, which unapproved calls pay as well. Only the research doc (`:87`) records it. Pass 2 raised the same point.

**Recommendation:** Optional: add one line to the trust section, such as "one more `jq` per call when the project has a settings file".

## Checked, no finding

- **Research doc cost paragraph (`:87`):** it now gives the process count correctly, says every call pays, and names the growth with file size. Its "145 ms before and 190 to 215 ms after" is in line with my +41 to +66 ms. Stage 1 already covers the provenance of its 190 ms figure.
- **Large commands with an Edit deny rule:** these runs show no cliff in the new shape filter.

| Command | Old | New |
|---|---|---|
| `cp a b` × 50, joined by `&&` | 565 ms | 627 ms |
| one `cp`, 500 arguments | 298 ms | 423 ms |
| one `cp`, 2,000 arguments | 831 ms | 904 ms |
| one `cp`, 8,000 arguments | 2,500 ms | 3,139 ms |

These are minimums of 4, so they are rough. At 200 and 400 chained commands both hooks stayed silent, so those sizes do not compare the filter.

## Endorsements

- The trust key is found with file tests, `cd` and `read`, with no external command in `trust_key` or the upward `.git` walk. `[read: hooks/auto-approve-allowed-commands.sh:194-208, 223-233]`
- The write-target check runs inside the existing shape `jq`, not in a new process. `[read: hooks/auto-approve-allowed-commands.sh:716-818, 900-940]`
- The session's other folders are de-duplicated by `seen` and read by the same single settings `jq`, so the list is at most nine files. `[read: hooks/auto-approve-allowed-commands.sh:242-254, 295-330]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Trust lookup adds a `jq` and a full `.claude.json` parse per call | Low | `hooks/auto-approve-allowed-commands.sh:183-189, 234-236` | High (count), Medium (ms) |
| 2 | Header cost note omits this branch's process | Informational | `hooks/auto-approve-allowed-commands.sh:50-51` | High |

## Overall Assessment

The branch adds one external process per Bash call in projects with a settings file, and none elsewhere. The only new input that grows independently of the command is the trust record. The increase is about 25 to 40 percent of the hook's time here, under heavy load, and it pays for the trust check the branch exists to add. Both findings can be fixed in place, and neither needs to be fixed before merge. An idle-machine timing would settle the absolute milliseconds but would not change the severities.

**Not covered:** idle-machine timing, jq versions other than 1.6, and slow or network filesystems.

**Cleanup:** both probes have exited, their temp directories are removed, and the worktree is clean. Scripts and the first probe's output:
- `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/p3/probe.py`
- `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/p3/probe2.py`
- `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/p3/out.txt`

The second probe's output was not saved; its figures are the timing table above.

## Goal-Alignment Note

- **Success criterion:** "A markdown performance review structured per the performance-reviewer skill, every finding with severity, location, verbatim evidence and confidence."
- **Answered:** yes
- **Out of scope:** approval correctness; the fact-check items already listed in `fc-summary.md`
- **Escalate:** none
- **Decisions I made:** rated finding 1 Low, not Medium, because the added work is one process with a small typical input
