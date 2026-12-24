Commit: 74eac093

## Tech Debt Triage: feat/dd-trim-display-template (HEAD 74eac093, full branch, last pass)

**Overall:** one new low-cost item, and it does not block landing. The branch still removes more debt than it adds: `workflows/divergent-design.md` goes from 608 lines / 11,870 words on main to 565 / 10,463. The fixes for the previous triage's D1-D3 (rubric C6, C7, C8) are in place. D4 (rubric C9) is deferred with an override-log row.

### D1. The new "close" rule counts axes but not how large the differences are, and no run has used it

**Location:** `workflows/divergent-design.md:305`, read by `:250` and `:377`; it also applies on Path A (`:280`)
**Nature:** an untested rule, added by the fix for rubric A21. This is a side effect of that fix, not a claim that the fix is wrong.

**Evidence:**
- `:305` "The choice is close when the recommended candidate is clearly better than another survivor on at most one of effort, risk and coverage, and always on Paths B and C."
- `:305`, next sentence: "Then explicitly name the **axis of disagreement** (e.g., "speed vs robustness", "control vs simplicity") and the project's stated preference along that axis."
- `:377` "If the choice was close, the axis of disagreement and the project's stated preference (or the tiebreaker rule used in its absence) are recorded explicitly"
- Research doc: "No fixture was re-run, since the brief limits re-runs and the owner's answer covered six."

**What follows from the text:**
- Survivors have normally met the hard constraints, so coverage is often equal. That leaves effort and risk.
- The pick must then clearly beat every survivor on both, or the choice counts as close.
- A pick at 90% confidence that is low risk against high, and slightly dearer, is "close". Path A must then print a runner-up and record a preference or tiebreaker, although one option dominates.

**What the runs show:** they used the earlier wording, so they do not test this. The committed dd1 report has [3] ahead of both other survivors on effort and risk, so it is not close under either wording. dd2 and dd3 took Path C, where the new rule always applies.

**Confidence:** High on what the text says. Low on how often it adds an unneeded runner-up on Path A.
**Legibility-target:** for-author
**Cost of Deferral:** +0, inert
**Failure Cost:** blank (prose; no plausible incident)

**Carrying Cost: Low.** At worst, a clear decision carries an extra runner-up and one line on the axis. That errs towards showing a tradeoff. The wording it replaced erred towards hiding one.

**Fix Cost**
- **Scope:** localized, one sentence
- **Effort:** minutes
- **Risk:** low, but it would be another step 4 wording change that no run has measured
- **Incremental?** yes

**Smallest fix:** none now. If it proves noisy, limit the count to Path A picks where the one better axis is not decisive.

**Urgency Triggers:** a real Path A decision that prints a runner-up the user finds pointless. None is imminent.

**Recommendation:** Carry intentionally. Another rewording in the last pass costs more than the extra line it might save. If the research doc is edited for G1 or G2 anyway, one optional line under "For the dev cycle" could name the trigger above.

### Checked, no further debt reported

- **Calibration section:** G3 (`:380` still says all three cells come from sub-agents) is the only leftover I found. `:218` "nothing after that changes" reads slightly oddly beside `:215`, where the effort and coverage ratings now "help decide whether the choice is close". It needs no separate fix; if `:380` is corrected, `:218` can be tidied in the same edit.
- **Fixture coupling:** the `eval-criteria.md` note now covers both the ID-only runner-up and the example's subject.
- **Reports older than the current text:** the committed reports were made on the text of 7f94ffec, and their stamps cannot show that. The research doc states it, and the rubric carries the older override on this coupling.
- **Leftover names:** my search of `workflows/`, `skills/`, `patterns/`, `guides/` and `global-instructions/` for "scorecard", "structure gate", "token key" and "drill-down" found only the general "scorecard row" at `patterns/requesting-user-input.md:84`, which the research doc keeps on purpose.
- **Example against the "close" rule:** consistent. [2] beats [7] on effort and risk, and [4] on risk and coverage, so no runner-up is due.

## Goal-Alignment Note

- **Success criterion:** "a short tech-debt triage structured per the skill, returned in full in your final message."
- **Answered:** yes. One new item (D1, Low, Carry intentionally).
- **Out of scope:** G1-G8 and all rubric rows, cited only where they touch an item; steps 1-3, step 5 and the variants beyond references. I read and searched only; I ran no fixtures, bats tests or other checks.
- **Escalate:** none.
