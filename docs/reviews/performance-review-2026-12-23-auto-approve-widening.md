Commit: 86e3c846

# Performance Review: docs/auto-approve-widening research document, pass 2

**Scope:** `git diff main...HEAD`, one file, `docs/working/research-2026-12-23-auto-approve-widening.md` (321 lines, read whole). Time, wait and size statements only.
**Date:** 2026-12-23
**Based on:** the three pass 2 fact-check reports (`docs/reviews/code-fact-check-report-r1`, `-r2`, `-r3-2026-12-23-auto-approve-widening.md`); the performance reviews of 2026-12-22 and of pass 1; my own recount of the 67 waits and a new timing run

**Result:** no performance reason to change either recommendation. The figures match their sources. There are two Low findings and one Informational finding, all wording fixes in the owner drafts or the `:98` row.

## Data Flow and Hot Paths

The document changes no code. It makes three kinds of performance statement:
- **Hook time, hot path:** three hooks start on every Bash call, 65,154 calls in 30 days.
- **Waits on stopped calls, rare:** 67 in 30 days.
- **Line counts.**

**Waits, recounted** from the author's extracted call data and saved guard answers (`scan/calls.jsonl`, `scan/guard.json`):

| Group | Count | Median | Range | Dates |
|---|---|---|---|---|
| Job-folder writes, approved | 31 | 34 s | 2 s to 12.7 min | all 2026-12-09 |
| Scratchpad writes, not approved | 6 | 28 min | 17.7 to 28.1 min | 5 on 12-04, 1 on 12-23 |
| Shell, approved | 23 | 9 min | 14 s to 86.5 min | 20 on 12-23, 2 on 12-04, 1 on 12-09 |
| Shell, not approved | 7 | 22.5 min | 10.4 to 128.9 min | 6 on 12-23, 1 on 12-04 |

**Hook wait** is the median for all three hooks started together, with and without the auto-approve hook. Claude Code itself was not timed.

| Run | Installed version | Main's version | Without it | Share saved |
|---|---|---|---|---|
| Pass 1, run 1 | 233 ms | 287 ms | 68 ms | 71%, 76% |
| Pass 1, run 2 | 189 ms | 238 ms | 65 ms | 66%, 73% |
| Pass 2 fact-check, `ls -la` | 92 ms | 106 ms | 51 ms | 45%, 52% |
| Pass 2 fact-check, `cd` and `git` line | 80 ms | 89 ms | 43 ms | 46%, 52% |
| Mine now, `ls -la` (15 rounds, load about 50) | 204 ms | 203 ms | 126 ms | 38%, 38% |
| Mine now, `cd` and `git` line | 182 ms | 195 ms | 98 ms | 46%, 50% |

## Findings

#### 1. The write-guard draft gives the short waits for scratch files and leaves out the long ones

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:281` (also `:47`; the missing figure is at `:183`)
**Move:** Ask "what's the size of N?"
**Classification:** Micro / Cold path (37 calls in 30 days)
**Confidence:** High
**Baseline:** median hold of 28 minutes for the 6 unapproved scratch writes (my recount, 1,683 s; pass 2 fact-check r1 claim 26 gives 28.05 min)
**Legibility-target:** for-author

**Evidence:**
- `:281`: "They sat in the session's scratch folder (6, none approved) or in a job's own `tmp` folder under `~/.claude/jobs` (31, all approved, half within 34 seconds, the longest after 13 minutes)."
- `:183`: "It leaves 6 of the 37: the ones that were never approved, held for a median of 28 minutes."

Each clause is true. But the only times shown are the short ones, so the owner will read 13 minutes as the longest wait this question covers. The longest was 28 minutes. Added up, the 6 were held for about 158 minutes and the 31 for about 73 (some waits may overlap). The draft therefore understates what option [1] saves. This came from my pass 1 wording, which said I had not worked out the declined writes.

**Recommendation:** Write "(6, none approved, each held 18 to 28 minutes)". At `:47`, "The 13 others were held 10 to 129 minutes" is fuller than "up to 129 minutes".

#### 2. "Agents wait unseen" on 2026-12-09 does not fit that day's waits

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:288` (also `:46`)
**Move:** Ask "what's the size of N?"
**Classification:** Micro / Cold path
**Confidence:** High on the waits; Medium on "seen", which I infer from the speed of the answers
**Baseline:** median wait of 34 seconds for the 31 scratch writes of 2026-12-09 (document `:47`; my recount)
**Legibility-target:** for-author

**Evidence:**
- `:288`: "Agents wait unseen, as they did on 2026-12-04, 2026-12-09 and 2026-12-23"
- `:46`: "65 of 67 were subagents' calls, where nobody was watching for a prompt."

All 31 scratch writes on 2026-12-09 were approved, 18 of them within a minute, so someone was answering prompts that day. The long scratch waits were the 5 on 2026-12-04 and the 1 on 2026-12-23. Option [3]'s cost is overstated for one date, while finding 1 understates it elsewhere. Fact-check r2 also found this, but it is not on the brief's list of planned fixes, so I file it here so it is not lost.

**Recommendation:** At `:288`: "Agents can wait unseen, as 6 did on 2026-12-04 and 2026-12-23 (18 to 28 minutes each); on 2026-12-09 you were asked 31 times". At `:46`, drop "where nobody was watching for a prompt" or change it to "where a prompt is easy to miss".

#### 3. The hook times are one loaded-machine measurement stated as fixed values, and the planned "half to two thirds" is narrower than the runs show

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:98` (also `:263`)
**Move:** Find the contention point (hooks started together finish with the slowest)
**Classification:** Micro / Hot path (every Bash call)
**Confidence:** High that the figures vary; Medium on any single value
**Baseline:** 163 ms per call, installed hook, 268 KB trust record, minimum of 50 (`docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:34`)
**Legibility-target:** for-author

**Evidence:**
- `:98`: "A hook process per shell command goes: 0.16 s as installed, 0.23 s as on main" and "It is the slowest of the three hooks that run together, so most of that is saved"
- `:263`: "None to you. About 0.2 s of hook time on each shell command"

The document quotes its source correctly. Later runs give other values for `ls -la`:
- **Fact-check run:** minimums of 67 ms installed and 68 ms on main.
- **Mine:** 129 and 142 ms.

So the gap between the two versions ranges from almost nothing to 66 ms. "Slowest of the three" held in every run I have figures for. The share of the wait saved ranged from 38% to 76%, or about 0.04 to 0.2 s per command. The planned "about half to two thirds" is a fair middle but not the range. None of this changes the choice, because the saving is small either way and favours retiring the hook.

**Recommendation:** At `:98`: "0.07 to 0.23 s, depending on load; removing it cut the wait for all hooks by roughly 40 to 75 percent (0.04 to 0.2 s) in our runs". At `:263`: "About 0.1 to 0.2 s of hook time on each shell command".

## Endorsements

- The figures at `:47` (9 minutes, 10 over 10 minutes, 87, 34 seconds, 13 and 129 minutes) match the records. `[fact-check: r1 claim 9 — medians and maxima reproduced]`
- "Two of them held for over an hour" at `:280` is right: 86.5 minutes (approved) and 128.9 minutes (not approved), both shell commands. `[fact-check: r3 claim 32 — counts match]`
- The line counts hold: 1,073 and 759, 1,832 together, so "about 1,800" and "about 1,000" are fair. `[fact-check: r1 claim 14 — counts match]`
- The 28-minute median at `:183` is right. `[fact-check: r1 claim 26 — median 28.05 min]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Draft omits the 18 to 28 minute holds on 6 scratch writes | Low | `:281`, `:47` | High |
| 2 | "Wait unseen" is wrong for 2026-12-09 | Low | `:288`, `:46` | High (waits), Medium (seen) |
| 3 | Hook times and share saved need a range | Informational | `:98`, `:263` | High (varies), Medium (values) |

## Overall Assessment

The pass 1 fixes landed: the hour-long waits now sit with the shell commands, and the hook's running cost is in the first draft. What remains is balance in the second draft. It understates the wait on 6 files and overstates how unseen the other 31 were. Findings 1 and 2 are best fixed together, since they describe the same 37 calls. An idle-machine timing would narrow finding 3 but would not affect the decision.

**Not covered:** idle-machine timing, hook start-up inside Claude Code itself, and the classifier's time per call. My wait recount relies on the author's extraction and saved guard answers; I did not re-extract the transcripts.

**Side effects:** no repo files changed and no probe is left running. My first timing run hit its time limit, so the figures come from a shorter second run. My scripts are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-crit2-zu3ktv` (`w.py` for the waits, `t2.py` for the timing).

## Goal-Alignment Note

- **Success criterion:** a performance review in the final message, structured per the performance-reviewer skill, saying whether the document's time, wait and size statements are true and fairly stated in the body and both drafts.
- **Answered:** yes. The figures match their sources. Two statements in the second draft are not fairly put (findings 1 and 2), and the hook times need a range (finding 3).
- **Out of scope:** what each option could let through, the replay counts, and the fact-check items already listed in the brief.
- **Escalate:** nothing. The author can make all three fixes without the owner.
