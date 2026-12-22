Commit: 5949d959

# Performance Review — fix/auto-approve-narrowing

**Scope:** `git diff main...HEAD`, chiefly `hooks/auto-approve-allowed-commands.sh` (read whole) and the cost claims in `docs/working/research-2026-12-22-auto-approve-narrowing.md`
**Date:** 2026-12-21
**Based on:** `fc-summary.md` (Stage 1, three replicates at 5949d959)

## Data Flow and Hot Paths

The hook is wired as a PreToolUse command on Bash, so every Bash call pays its whole cost before running. That makes it a hot path by frequency, but N is small: one command, up to nine settings files, one trust record.

New work per call:
- a second `git rev-parse`, when `CLAUDE_PROJECT_DIR` is set
- a `jq` over Claude Code's `.claude.json`, when the current root has a settings file
- a longer `SHAPE_FILTER`, inside an existing `jq`

Process counts, from PATH shims over `jq`, `git`, `shfmt`, `perl` and `cat` (`perl`, `shfmt` and `cat` stay at 1 each):

| Case | Old | New |
|---|---|---|
| Project with a settings file, approved (`ls -la`, `touch x`) | 1 git, 4 jq | 2 git, 5 jq |
| Same project, no matching rule (`npm test`) | 1 git, 4 jq | 2 git, 5 jq |
| Same project, shape refused (`for …`) | 1 git, 3 jq | 2 git, 4 jq |
| Repository with no project settings file, approved | 1 git, 4 jq | 2 git, 4 jq |

Component minimums over 40 interleaved runs (8 for the 3.2 MB record and the 20- to 200-command rows), load average about 30, jq 1.6:

| Component | Minimum |
|---|---|
| `jq -n 1` (startup only) | 22.6 ms |
| `git rev-parse`, three fields | 1.7 ms |
| Trust `jq`, 8 KB record | 23.4 ms |
| Trust `jq`, 321 KB record | 34.1 ms |
| Trust `jq`, 3.2 MB record | 159.3 ms |
| Shape filter, 1 command (old / new) | 35.4 / 35.1 ms |
| Shape filter, 200 commands (old / new, Edit deny on) | 208.6 / 304.0 ms |

This container's own trust record is 261,177 bytes. I read only its size.

## Findings

#### 1. The trust lookup adds a full `jq` process, and a full parse of `.claude.json`, to every Bash call in a project with a settings file

**Severity:** Low
**Location:** `hooks/auto-approve-allowed-commands.sh:177-183` (whole function), called at `:215-217` in `settings_files` (`:190-234`, read whole)
**Move:** Work moved to the wrong place; serialization tax
**Classification:** Micro (one process, plus a parse linear in record size) / Hot path (every Bash tool call)
**Confidence:** High on the process count and linear growth; Medium on the milliseconds (loaded machine)
**Baseline:** 144.8 ms, old hook, `ls -la` in a trusted project, minimum of 40 (my probe, 2026-12-21)
**Legibility-target:** for-author

**Evidence:**
`hooks/auto-approve-allowed-commands.sh:180-182`
```
  jq -en --arg key "$1" \
    '[inputs] | length == 1 and .[0].projects[$key].hasTrustDialogAccepted == true' \
    "$record" >/dev/null 2>&1
```
`hooks/auto-approve-allowed-commands.sh:216`
```
        && [[ -e "$root/.claude/settings.json" || -e "$root/.claude/settings.local.json" ]] \
```

The new hook's minimum for the same call was 215.5 ms, so +71 ms. An earlier, less closely interleaved probe gave +44 and +47 ms at the same record size. With no project settings file the interleaved difference was +11 ms, so most of the cost is this lookup.

The lookup runs before the command is parsed and whenever a project settings file exists, even one with no Bash allow rule. Commands that are then refused or unmatched pay for it too. The whole record is materialized to read one boolean, so cost follows the size of the file: about 11 ms above startup at 321 KB, about 137 ms at 3.2 MB. The 3.2 MB case is synthetic; verify data size.

**Recommendation:** Acceptable to merge as is. A cheap later gain is to run the lookup only when a project file's text contains `Bash(`, tested with bash's `$(<file)` and no new process. A rule spelled with JSON escapes would then count as untrusted, which only approves less.

#### 2. The recorded timing does not support "it is small"

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-auto-approve-narrowing.md`, last paragraph of "Cost: the 168-call corpus"
**Move:** Asymptotic behaviour, not just the constant (unstated scaling input)
**Classification:** Micro / Hot path
**Confidence:** High
**Baseline:** 144.8 ms, old hook, same probe as finding 1
**Legibility-target:** for-author

**Evidence:**
`docs/working/research-2026-12-22-auto-approve-narrowing.md`
> Time per approved call: the new hook adds one `git` call, and one `jq` call when the project has a settings file. The machine was loaded (load average about 14), so the measured difference, +40 and -3 ms in the two rounds of `timing.out.txt`, says only that it is small.

`runs/auto-approve-narrowing-2026-12-22/timing.sh.txt`
> `printf '{"projects":{"%s":{"hasTrustDialogAccepted":true}}}' "$T/proj" > home/.claude.json`

The process counts in the sentence are right; I reproduced them. The conclusion is not supported: two 20-call means that disagree in sign show noise, not smallness. Minimum times put the increase at roughly 45 to 70 ms on a 145 ms call here. The probe's trust record holds one project, so the size-dependent part never showed. "Per approved call" is also too narrow, since unapproved calls pay the same.

**Recommendation:** State the process counts, say every call pays them, and replace "small" with a minimum-based figure or "about one jq start (~23 ms here) plus parsing `.claude.json`, which grows with that file".

#### 3. The header's cost note stops at the September change

**Severity:** Informational
**Location:** `hooks/auto-approve-allowed-commands.sh:48-49`; the PROJECT RULES NEED TRUST section (`:120-134`) gives no cost
**Move:** Hidden multiplications
**Classification:** Micro / Hot path
**Confidence:** High
**Baseline:** 144.8 ms, old hook, same probe as finding 1
**Legibility-target:** for-author

**Evidence:**
`hooks/auto-approve-allowed-commands.sh:48-49`
```
# Each approved call spawns one more jq process than before: about +25 ms
# (mean of 20 approved `git status` calls, 110 -> 136 ms, 2026-09-28).
```

The note is dated and is true of the change it describes. A reader looking for the hook's current per-call cost will still miss this branch's extra `git` and `jq`.

**Recommendation:** Add one line to the trust section: one more `git` per call, and one more `jq` when the project has a settings file.

## Endorsements

- The write-target check runs inside the existing shape `jq`, not in a new process: `if ! out=$(jq -r --argjson edit_deny "$EDIT_DENY" "$SHAPE_FILTER" <<<"$ast"); then`. `[read: hooks/auto-approve-allowed-commands.sh:688-790, 872-912]`
- The new shape filter's time grows about linearly with command count: 98, 178 and 304 ms at 20, 100 and 200 commands, against 68, 123 and 209 ms for the old one. I measured this; Stage 1 did not. `[unverified — submitted as claim]`
- The deny-only files of the session's other folders go to the same single settings `jq`, de-duplicated by `seen`, so the list is at most nine files. `[read: hooks/auto-approve-allowed-commands.sh:222-233, 274-302]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Trust lookup adds a `jq` and a full `.claude.json` parse per call | Low | `hooks/auto-approve-allowed-commands.sh:177-183, 215-217` | High (count), Medium (ms) |
| 2 | Recorded timing does not support "small" | Informational | research doc, "Cost" section, last paragraph | High |
| 3 | Header cost note omits this branch's processes | Informational | `hooks/auto-approve-allowed-commands.sh:48-49` | High |

## Overall Assessment

I found no performance reason to hold the merge. The branch adds a bounded, constant number of processes, and the only input that grows is the trust record, linearly. The increase is noticeable in relative terms (about a third to a half more per call here, under heavy load), and it buys the trust check the branch exists for. The most useful fix is the wording in finding 2; the gate in finding 1 is optional follow-up. Timing on an idle machine would settle the absolute milliseconds but would not change the severities.

**Not covered:** idle-machine timing, jq versions other than 1.6, and slow or network filesystems. A 400-stage pipeline exceeded jq's parse depth on both hooks, so it gave no comparison; large pipelines are already accepted in the override log.

**Cleanup:** both probes have exited, their temp directories are removed, and the worktree is clean. The scripts remain at `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/p2/probe.sh` and `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/p2/probe2.sh`.

## Goal-Alignment Note

- **Success criterion:** "A markdown performance review structured per the performance-reviewer skill, every finding with severity, location, verbatim evidence and confidence."
- **Answered:** yes
- **Out of scope:** approval correctness; the fact-check items already queued for fixing
- **Escalate:** none
- **Decisions I made:** rated finding 1 Low, not Medium, because the added work is one process with a small typical input
