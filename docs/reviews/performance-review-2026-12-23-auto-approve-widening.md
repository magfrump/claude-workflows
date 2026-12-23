Commit: 9c81fdca

# Performance Review — docs/auto-approve-widening research document

**Scope:** `git diff main...HEAD`, one new file, `docs/working/research-2026-12-23-auto-approve-widening.md` (301 lines, read whole)
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-auto-approve-widening.md` (claims 13, 18, 36); `docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md`; `hooks/wiring.json`; my own timing probe

**Result:** no performance reason to change either recommendation. There are two Low findings and one Informational finding, all wording fixes.

## Data Flow and Hot Paths

The document changes no code. Its performance statements are of two kinds:

- **Hook time per shell command (hot path).** Every Bash call starts three hooks: the guard, the auto-approve hook and `live-verify-gate.sh`. That is 65,154 calls in 30 days.
- **How long stopped calls waited (rare).** 67 calls in 30 days, with waits from seconds to about two hours.

**My probe.** I timed the hooks on an `ls -la` payload with `CLAUDE_PROJECT_DIR=/workspace`. I did two runs of 30 interleaved rounds, on 16 cores at load 24 to 35. "Together" means I started the hooks at the same moment and waited for the last one. Claude Code itself was not timed.

| Case | Minimum (run 1 / run 2) | Median (run 1 / run 2) |
|---|---|---|
| Auto-approve, installed version | 165 / 164 ms | 218 / 216 ms |
| Auto-approve, version on main | 215 / 165 ms | 317 / 266 ms |
| Guard, installed | 33 / 32 ms | 66 / 65 ms |
| `live-verify-gate.sh`, installed | 32 / 32 ms | 66 / 65 ms |
| All three together, installed auto-approve | 179 / 147 ms | 233 / 189 ms |
| All three together, main's auto-approve | 180 / 179 ms | 287 / 238 ms |
| Guard and gate together, no auto-approve | 32 / 33 ms | 68 / 65 ms |

The installed minimum matches the document's 0.16 s. Two earlier runs without `CLAUDE_PROJECT_DIR` are discarded: main's hook then took its short path for an unknown session folder and looked faster than it is.

## Findings

#### 1. The write-guard draft supports its question with long waits that its recommended option does not remove

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:259` (also `:261`; the split figures are at `:47`)
**Move:** Ask "what's the size of N?"
**Classification:** Micro / Cold path (67 calls in 30 days)
**Confidence:** High
**Baseline:** median wait of 34 seconds for the 31 approved writes (document `:47`; fact-check claim 13, executed, 33.8 s)
**Legibility-target:** for-author

**Evidence:**
- `:259`: "67 in 30 days, some held for over an hour. None aimed at a file it protects."
- `:261`: "**37 were scratch files,** and that fix leaves them." and "This question is about these."
- `:47`: "The 31 approved writes waited a median of 34 seconds, the longest 13 minutes."
- Fact-check claim 36: "Over an hour: one approved (86.5 minutes) and one not (128.9 minutes), both shell commands."

Both waits over an hour were shell commands, which the Q-506 fix already handles. The 37 writes this question is about had much shorter waits: the 31 approved ones took a median of 34 seconds and at most 13 minutes. The draft gives only the long figure, so an owner who reads only the draft will overestimate the time option [1] saves. The case for [1] still stands on the number of interruptions. I did not work out how long the 6 declined writes were held, only that none exceeded an hour.

**Recommendation:** Move "held for over an hour" to the shell-command bullet, and say it was two calls. Add to the scratch-file bullet: "the 31 you approved waited a median of 34 seconds, the longest 13 minutes".

#### 2. The hook's running cost is missing from the Q-475 draft, and "no difference" and "Cost: None" are not quite true

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:228` and `:243` (the cost appears only at `:98`)
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed cost per call) / Hot path (every Bash call)
**Confidence:** High that it is missing; Medium on the milliseconds (loaded machine)
**Baseline:** 163 ms per call, installed hook, 268 KB trust record, minimum of 50 (`docs/reviews/performance-review-2026-12-22-auto-approve-narrowing.md:34`)
**Legibility-target:** for-author

**Evidence:**
- `:228`: "**If you say no:** the hook stays, narrowed as it is on main. You see no difference."
- `:243`: "| **[3] keep it as it is** | No change | None | About 1,000 lines to keep matched to each Claude Code release, for no effect seen |"
- `:98`: "A hook process of about 0.16 s per shell command goes"
- Source timing row: "| 268 KB | 163 ms | 229 ms | 181 ms | 28 ms | 32 ms |"

Keeping the hook means the next release replaces the 163 ms version with main's 229 ms version, on every shell command. At 65,154 calls in 30 days, that is about 2.9 hours of hook process time now and about 4.1 hours after the release. Those totals are spread over many parallel subagents, so they are not hours the owner waits. The cost is small, but it favours the recommended option and the owner does not see it. This extends fact-check claim 18, which covers only the figure at `:98`.

**Recommendation:** At `:98`, write "about 0.16 s as installed, 0.23 s as on main". In option [3]'s cost cell, replace "None" with something like "About 0.2 s of hook time on every shell command, slightly more than today after the next release".

#### 3. "The time saved is less" is true, but most of the hook's time would be saved

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:98`
**Move:** Find the contention point (parallel hooks finish with the slowest)
**Classification:** Micro / Hot path (every Bash call)
**Confidence:** Medium (loaded machine; hooks started by my probe, not by Claude Code)
**Baseline:** 189 ms median for the three installed hooks together, run 2 of my probe, 2026-12-23
**Legibility-target:** for-author

**Evidence:** `:98`: "it runs beside the guard, so the time saved is less"

A reader could take this to mean the saving is close to nothing. The auto-approve hook is the slowest of the three, so the call waits for it. Without it, the median wait for all hooks fell from 233 to 68 ms in one run and from 189 to 65 ms in the other. That is roughly 0.12 to 0.17 s saved per shell command against the installed version.

**Recommendation:** Optional. Replace the clause with "it is the slowest of the three hooks that run together, so most of that is saved (about 0.12 to 0.17 s, measured on a loaded machine)".

## Endorsements

- The wait figures at `:47` match the transcripts. `[fact-check: claim 13 — Verified]`
- The document says at `:28` that a wait includes the command's run time, which is the main limit on those figures. `[read: docs/working/research-2026-12-23-auto-approve-widening.md:28]`
- 0.16 s is right for the installed hook. `[fact-check: claim 18 — Mostly accurate]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Long waits quoted for a question about short ones | Low | `:259`, `:261` | High |
| 2 | Hook's running cost missing from the Q-475 draft | Low | `:228`, `:243`, `:98` | High (omission), Medium (ms) |
| 3 | Saving from retirement is understated | Informational | `:98` | Medium |

## Overall Assessment

The performance statements are sound, and every fix is a wording change. Finding 1 matters most, because the owner may read only the draft, and it credits option [1] with waits that another fix removes. Findings 2 and 3 both strengthen the case for retiring the hook. An idle-machine timing would firm up the milliseconds but would not change either recommendation.

**Not covered:** idle-machine timing, hook start-up inside Claude Code itself, and the time the auto-mode classifier takes per call. The document does not discuss classifier time, and measuring it needs a live model.

**Side effects:** no repo files changed, and no probe process is left running. The only file I created is the probe script, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-perf1/t.py`. The write guard refused my first version of the probe, an inline shell command that named hook paths. I then used the script-file route that its message and your brief allow for read-only checks.

## Goal-Alignment Note

- **Success criterion:** a performance review in the final message, structured per the performance-reviewer skill, saying whether the document's performance statements are true, fairly stated and complete enough for the owner's decision.
- **Answered:** yes. The statements are true, apart from the installed-versus-main distinction already in claim 18. Two are not fairly or fully carried into the owner drafts (findings 1 and 2).
- **Out of scope:** what each option could let through, the replay counts (323, 312 and so on), and the other fact-check corrections.
- **Escalate:** nothing. The author can make all three fixes without the owner.
