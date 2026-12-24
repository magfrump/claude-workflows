# Performance Review: docs/auto-approve-widening research document, pass 3 (final)

**Scope:** `git diff main...HEAD`, one file, `docs/working/research-2026-12-23-auto-approve-widening.md` (333 lines, read whole). Time, wait and size statements only.
**Date:** 2026-12-23
**Based on:** crit3-brief.txt (it replaced crit2-brief.txt while I was working); the pass 2 fact-check reports r1 to r3; the performance reviews of 2026-12-22 and 2026-12-23; my recount of the 67 waits. No new timing runs.

**Result:** no findings. The time, wait and size statements are true and fairly put in the body and both drafts, once the "as 6 did" fix already planned is made.

## Data Flow and Hot Paths

The document changes no code. It makes three kinds of performance statement:
- **Hook time (hot path):** paid on every Bash call, 65,154 calls in 30 days.
- **Waits on stopped calls (rare):** 67 in 30 days.
- **Sizes:** line counts and one log file.

**Waits, recounted** from the author's extracted calls and saved guard answers:

| Group | Count | Median | Range | Document |
|---|---|---|---|---|
| Job-folder writes, approved | 31 | 34 s | 2 s to 12.7 min | `:47`, `:292` match |
| Scratchpad writes, not approved | 6 | 28.1 min | 17.7 to 28.1 min | `:193`, `:292`, `:299` match |
| Shell, approved | 23 | 9.0 min | 14 s to 86.5 min, 10 over 10 min | `:47` matches |
| Shell, not approved | 7 | 22.5 min | 10.4 to 128.9 min | `:47`, `:291` match |

The 13 unapproved calls together run from 10.4 to 128.9 minutes, as `:47` says.

**Hook time against the recorded timings:**

| Statement | Recorded | Verdict |
|---|---|---|
| `:98` "0.16 s as installed, 0.23 s as on main" | 163 and 229 ms, 2026-12-22 review | Matches the cited source |
| `:98` "fell by 40 to 75 percent, 0.04 to 0.2 s, in timings on a loaded machine" | 38 to 76 percent, 37 to 219 ms | Fair rounding, with the load stated |
| `:274` "About 0.1 to 0.2 s of hook time on each shell command" | Minimums for main's version run from 68 to 229 ms | Fair for an owner draft |

## Findings

No findings.

**Pass 2 findings:** all three are fixed in the text.
1. The 18 to 28 minute holds are in the draft (`:292`).
2. 2026-12-09 is no longer called unseen (`:299`), and `:46` now says "easy to miss".
3. The hook times carry a range (`:98`, `:274`).

**Planned wording for "as 6 did" (`:299`): right on the times.** The 5 writes of 2026-12-04 started within 6 seconds of each other and all ended at the same moment, 28 minutes later. The one on 2026-12-23 was held 17.7 minutes. That is two stalls, about 46 minutes of elapsed time. I confirmed the timing, not that the 5 came from one agent.

**Correction to my pass 2 report:** it added the 6 holds up to "about 158 minutes" and noted only that some might overlap. Five overlap almost completely, so do not carry that total anywhere. The document does not use it.

**Optional, for the same edit:** `:193` ("held for a median of 28 minutes") and `:292` ("each held 18 to 28 minutes") are true per write. A reader could still take them as six separate waits. Adding "in two stalls" at `:292` would match the corrected `:299`. This does not affect the choice.

## Endorsements

- The medians, maxima and the count over 10 minutes at `:47` match the records. `[fact-check: r1 claim 9 — medians and maxima reproduced]`
- The line counts at `:98`, 1,073 and 759, are right, so "about 1,800" (`:272`) and "about 1,000" (`:274`) are fair. `[fact-check: r1 claim 14 — counts match]`
- "Slowest of the three hooks" at `:98` held in the fact-check's timings. `[fact-check: r3 claim 12a — slowest in every run]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| — | None | | | |

## Overall Assessment

Nothing about time or size stands against either recommendation. Retiring the hook saves a small amount on every shell command. The scratch exemption removes 37 interruptions, most of them short, plus two long stalls. The drafts now say this without leaning either way, apart from the planned "as 6 did" fix. An idle-machine timing would narrow the hook figures but would not change a decision.

**Not covered:** idle-machine timing, hook start-up inside Claude Code itself, and the classifier's time per call. My recount relies on the author's extraction and saved guard answers; I did not re-extract the transcripts.

**Side effects:** I changed no repo files and left no process running. I reused the pass 2 script `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-crit2-zu3ktv/w.py` and created no new scratch directory.

## Goal-Alignment Note

- **Success criterion:** a performance review in the final message, structured per the performance-reviewer skill, saying whether the document's time, wait and size statements are true and fairly stated in the body and both owner drafts.
- **Answered:** yes. They are, given the planned fix at `:299`.
- **Out of scope:** what each option could let through, the replay counts, and the fact-check items already listed in the brief.
- **Escalate:** nothing.
