Commit: 9e19b98e

# Performance Review — fix/refused-range-line-conflict

**Scope:** `git diff main...HEAD` at 9e19b98e (full branch, confirming pass). The runtime change is all in `scripts/lib/dev-cycle-read.sh`.
**Date:** 2026-12-22
**Based on:** the Stage 1 fact-check summary in shared7.md, the 2026-12-22 override-log rows for this branch (settled), and my own process counts comparing old and new code.

## Data Flow and Hot Paths

`check_answer ID` runs once per entry and walks every row of the answers files. The branch adds work in two places:
- **`entry_at` (1561-1569):** it now runs `main_entry`, which is one `git ls-tree`, for each questions file it reads without finding the entry. An entry found in `questions.md` returns first and pays nothing. This applies to plain, accepted range lines as well as refused ones.
- **Row 26 (1659-1669):** one `git blame` plus one `entry_at` for each pair of an answered entry and a refused line that starts with another option.

**Sizes today:** the answers files (29) hold one range line, `Q-463..469: [1]`, which the reader accepts. The questions archive is 1.8 MB.

**Path temperature:** cold. These are operator scripts and gate checks, with no request path. The multiplier is entries × range lines that span them.

**Process counts**, from a PATH shim around `git` and `awk`, with `--check-answer` over 10 IDs unless noted. "Archived" means the entry was in the archive at the line's commit.

| Case | Old: blame / cat-file / ls-tree | New: blame / cat-file / ls-tree |
|---|---|---|
| No range line (live or archived) | 0 / 20 / 21 | same |
| Plain line, reaches live entries | 1 / 31 / 22 | same |
| Plain line, reaches archived entries | 1 / 41 / 22 | 1 / 41 / **32** |
| Plain line, no reach, archive file present | 1 / 41 / 22 | 1 / 41 / **42** |
| Plain line, no reach, no archive file | 1 / 31 / 22 | 1 / 31 / **42** |
| Refused line, open entries | 0 / 21 / 22 | same |
| Refused line, conflicts, live entries | 0 / 21 / 22 | **10 / 31** / 22 |
| Refused line, conflicts, archived entries | 0 / 21 / 22 | **10 / 41 / 32** |
| 5 refused lines, no reach, no archive file | 0 / 11 / 22 | **50 / 111 / 122** |
| This repo, Q-463 to Q-469 | 1 / 50 / 44 | same |

## Findings

#### 1. `entry_at` adds up to two `git ls-tree` processes per entry for each range line that does not reach it

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1566` (reached from 1647 and 1664)
**Move:** Count the hidden multiplications
**Classification:** Micro (one short process) / Cold path (operator listing and gate)
**Confidence:** High (executed)
**Baseline:** 22 ls-tree processes on the old code for 10 entries beside one plain non-reaching range line (my shim count, 2026-12-22). The new code makes 42.
**Legibility-target:** maintainer of `check_answer`

This is the settled override-log row on `ls-tree` (line 1184) with the numbers it needs. I am not reopening the decision.
- The row says "in a repo with no `questions-archive.md`" and "one more". That was true at dc0a1cb9.
- At 9e19b98e the cost is two more per non-reaching pair of entry and range line, whether or not the archive file exists.
- It is one more per pair when the entry is found in the archive.
- It is zero when the entry is found in `questions.md`.

The growth is linear in entries × range lines and needs no refused line. The check separates "absent" from "unreadable or symlinked", so it cannot simply be dropped. This repo's one range line pays nothing, because its seven entries were in `questions.md` at that commit.

**Recommendation:** Correct the row to: "each range line an entry is checked against costs up to two more `git ls-tree` (two when it does not reach the entry, one when the entry was in the archive), in any repo". Leave the code alone. If it ever matters, one `ls-tree` naming both questions files would halve it.

**Settled, not re-raised:** row 26's blame and `entry_at` per line and entry (override-log line 1180, Won't-Fix). My counts agree with it: 5 stale refused lines over 10 answered entries cost 50 blames. In that case ls-tree also rises by 100, from finding 1's cause. The row's "about 60 ms a pair" was measured before those calls were added, so it is slightly low for non-reaching pairs.

## Endorsements

- Entries with no range line over them cost the same number of git and awk processes on old and new code (10 IDs, live and archived). [unverified — submitted as claim] (I executed this; the fact-check has no numbered claim for it.)
- For an open entry, a refused range line adds no process, with or without reach. [unverified — submitted as claim] (Executed by me.)
- This repo's only range line costs the same on old and new code over the seven entries it spans. [unverified — submitted as claim] (Executed by me.)
- When a refused line conflicts and may reach the entry, the walk returns at that line, so later lines are not dated for that entry. [read: scripts/lib/dev-cycle-read.sh:1659-1668]

## Endorsement claims

I rest on these without having executed them:
- Call frequency is low: the board checks only live entries, and the approval scan checks merge entries only. This comes from pass 2's performance review. I saw the call sites in a grep but did not open or run those callers.
- The "slightly low" remark on 60 ms a pair is inferred from the added processes. I took no wall times, because the machine is loaded.
- One `ls-tree` for both files would halve the added calls. This is from reading `main_entry`; I did not build it.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Up to two more `git ls-tree` per entry and range line; the override-log row understates it | Informational | `scripts/lib/dev-cycle-read.sh:1566` | High |

## Overall Assessment

Nothing here should hold the landing. The changes since pass 2 add only short `ls-tree` processes, and only where a range line misses the entry or finds it in the archive. On this repo's data the counts are unchanged. Row 26's larger cost needs refused range lines that contradict recorded answers, and none exists today. The one action is the override-log correction already planned; finding 1 gives its wording. No profiling is needed.

**Probe state:** all probes ran in the foreground under `timeout`, in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/c3/NDm66y`. A `ps` check after the fixture run showed no probe script left. I wrote nothing in the checkout.

## Goal-Alignment Note

- **Success criterion restated:** a performance review in the skill's format, returned whole, with `Commit: 9e19b98e` as its first line and every finding carrying severity, file:line, evidence and a fix.
- **Answered:** yes. One Informational finding, with executed process counts.
- **Out of scope:** correctness of rows 24 and 26, the contract and skill wording the fact-check marked "Mostly accurate", and the research doc's wall times.
- **Escalate:** nothing.
