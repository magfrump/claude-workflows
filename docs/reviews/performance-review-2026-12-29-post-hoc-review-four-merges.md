Commit: c1cc01a3

# Performance Review — post-hoc review of unread commits from four merges

**Scope:** 8cdfeb62, 8156dc78, f51b6ddb, 782f0685, d8219e35, e190166b, 44a9233c, 56f8fd72, read against the files on main (partial scope)
**Date:** 2026-12-29
**Based on:** `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/fc.md`

### Data Flow and Hot Paths

- **`scripts/loop-spend.py`** is a cold path: one short process per finished build loop. It globs for the agent's metadata and reads every metadata file in that session's folder. It then streams the logs of the agent's own tree and reads one compaction record.
  - This machine has 2,151 agent metadata files and 155 agents with nested agents. The largest compaction record is 264 KB.
  - I ran the script on the six trees with the most log bytes. The largest (78.4 MB, 59 agents) took 1.08 s, and peak memory over all six runs was about 14 MB. One of the six printed `?` and exited 1; the other five exited 0.
  - Work grows with the tree's log bytes plus the number of metadata files in the session. The new `holds()` walk visits only usage fields and row types the script does not know. `messages` keeps five integers per request, not the rows.
- **The dev-cycle text** runs once per iteration or once per brief. Its cost is what the agent reads into context.
- **The text-only review rules** set how many passes and agents a review uses.

### Findings

#### The Size line sends the cycle through an unbounded set of records, with no cheap way to look

**Severity:** Low
**Classification:** Macro (input grows with every day of records) / Cold path (once per brief written)
**Location:** `skills/dev-cycle/SKILL.md:1302`
**Move:** Ask "what's the size of N?"
**Confidence:** Medium
**Baseline:** 2,945,152 bytes in `docs/working/cycles/`, measured with `ls -l` on 2026-12-29 (48 directory entries, largest file 269,188 bytes)
**Legibility-target:** for-author

**Evidence:** "three finished loops of that size (step 7's `spent:` lines, leaving out one whose W is `?`), or that none is logged yet, never a" (excerpt ends inside its sentence; I read the whole paragraph)

Each go question needs up to three past loops of one size, or the statement that none is logged. The text gives no command and no limit on how far back to look. "None is logged yet" can only be known after checking every record. That is the case today: `rg -n ' spent: ' docs/working/cycles` finds no line. A cycle that opens the files instead of searching them loads up to 269 KB per file, and the set grows daily. The same search took 0.016 s over all records. I have not seen a cycle do the costly version, so the impact is a risk read from the text, not an observed cost.

This interacts with the fact-check's Claim 19, that step 8 is missing from the list of steps that may read old records (`skills/dev-cycle/SKILL.md:1485`). If that is fixed by only adding step 8 to the list, whole-file reading becomes permitted and this cost becomes more likely.

**Recommendation:** Put the search in the Size sentence, for example: "find them with `rg -n ' spent: ' docs/working/cycles`, newest first; do not open the records for this". Use the same words when step 8 is added to the list at line 1485.

### Endorsements (evidence-gated)

- `read_log` and `read_compactions` iterate over the open file line by line and keep only counts and IDs, not whole rows. `[read: scripts/loop-spend.py:56-180]`
- The tree walk skips an agent already in `seen`, so each agent's log is read at most once per run. `[read: scripts/loop-spend.py:207-222]`
- The text-only rules set one fact-check run per pass and cap the loop at two passes, or three once a third is due. `[read: workflows/review-fix-loop.md:79-87]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The Size line's search over old records has no command and no bound | Low | `skills/dev-cycle/SKILL.md:1302` | Medium |

### Overall Assessment

I found no performance problem in the script that is worth a change: the largest real tree costs about a second, once per finished loop. The one finding is a one-sentence text fix, best made together with the Claim 19 fix. No further profiling is needed.

Two fact-check results also cost extra review work. I weighed them and do not raise them again as findings:
- **Claim 12:** a raw log committed under `docs/reviews/` turns a text-only branch into a full review.
- **Claim 14:** a leftover `Loop closed at` line restarts the pass count. Each needless restart allows another full-branch pass, so fixing it also saves tokens.

## Goal-Alignment Note

- **Success criterion:** "a short report in the performance-reviewer format, returned as your final message, with each finding still true of main's files and each saying what to change. No findings is a fine result."
- **Answered:** I read the whole script and timed it on the six largest real trees. I read the full unread diff for costly repeated work in a cycle or a review.
- **Out of scope:** the already settled points, correctness of the counts (fact-check), and whether the changes should have been made.
- **Not checked:** the roadmap, decision-log, research-doc and watch-entry changes, which are not in the diff file. I did not open them. I did not measure token use of a real cycle or a text-only review.
- **Escalate:** nothing.
- **Decisions I made:** I rated the finding Low because the path is cold and no cycle has been seen paying the cost. I changed nothing in the repository, and my timing script has ended. It is at `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/perf/t.py`.
