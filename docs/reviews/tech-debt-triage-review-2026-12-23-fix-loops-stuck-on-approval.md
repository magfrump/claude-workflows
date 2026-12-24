# Tech Debt Triage: fix/loops-stuck-on-approval vs main (pass 3, at c6514336)

**Commit:** c6514336

**Result:** one new item. It is minor and does not block the merge. I found no other new debt. C5 to C11 and C17 stand as dispositioned, and I have no new evidence on them.

## Tech Debt Triage: hand-copied descriptions of what a file-tool write asks about, which open question Q-515 may make stale

**Severity:** Minor
**Confidence:** High on the copies and on today's behaviour (executed). Medium on the future cost, which depends on the owner's answer to Q-515.
**Legibility-target:** for-author

**Location:**
- `hooks/guard-trusted-writes.py:292-296` (refusal text)
- `hooks/guard-trusted-writes.py:125-126` (header)
- `guides/sandbox-tool-map.md:44`
- `guides/bare-host-hook-wiring.md:202`
- `guides/cc-isolated-usage.md:207`
- `docs/working/research-2026-12-23-loops-stuck-on-approval.md:222` (where the fix goes)

The rule these texts describe is `_SOFT_SEGS` and `_is_soft_parts`, `hooks/guard-trusted-writes.py:416-430`.

**Nature:** documentation and testing. One rule is restated by hand in several texts, with no test or pointer linking them.

**Evidence:**
- The rule, line 416: `_SOFT_SEGS = {"skills", "memories", "commands", "agents"}`
- The refusal, lines 292-293 (truncated): `Keep that file in your scratch directory, not below a folder "` / `"named .claude, skills, memories, commands or agents: there a Write can ask too.`
- `bare-host-hook-wiring.md:202`: ``or `Write` to a soft policy file still asks, and can still wait.``
- `cc-isolated-usage.md:207` (truncated): `its Edit or Write still asks.`
- `test/hooks/guard-subagent-deny.bats` does not check the folder advice.
- I ran the guard as a subagent in a marked session. A Write of `msg.txt`, `msg.md` or `msg` below each of the five named folders asks, and below an ordinary folder it does not. **The copies agree with the code today.**

**How this differs from C8:** C8 is about two refusals sharing advice. This is about text that goes stale when the file-tool rule changes. C6514336 added the folder list to the refusal and to the guide row.

**Cost of Deferral:** `+0 — inert` until the file-tool rule changes, then up to five places to correct in that one change.

### Carrying Cost: Medium
Nothing is wrong with the copies today. I rate it Medium because the skill's floor applies: these texts have already needed corrections in both earlier passes (A7, A8, A12, A16). A stale copy misleads agents and lets nothing past the guard.

### Fix Cost
- **Scope:** localized, one line in the research doc
- **Effort:** minutes
- **Risk:** low. It does not touch the guard, so it needs no new live run or `Live-verified:` trailer.
- **Incremental?** yes

### Urgency Triggers
- **An answer to Q-515** (open: should the guard let scratch files pass without asking?).
  - **[1], the recommended option:** the folder advice becomes stricter than the rule.
  - **[2], drop every ask:** "the main thread would be asked", "where the owner can be asked" and "still asks" become false.
- **A new name added to the soft rule.** The refusal would then send scratch files to a place that asks.

### Recommendation

**Recommendation:** Fix opportunistically

Extend the Q-515 bullet at line 222 of the research doc to say: "If Q-515 changes the file-tool rule, also correct the refusal and header in the guard, `guides/sandbox-tool-map.md:44`, `guides/bare-host-hook-wiring.md:202` and `guides/cc-isolated-usage.md:207`." Do it only if this branch gets another commit anyway. Otherwise put the sentence in the brief that carries out Q-515. I would not generate the refusal from `_SOFT_SEGS`: that changes the enforcement file for four words and leaves the guides uncovered.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Hand-copied descriptions of the file-tool ask | Medium | +0 (inert) until the rule changes | | Minutes | Q-515's answer | Fix opportunistically |

## Coverage notes (for-orchestrator-synthesis, not findings)
- **The revisit triggers are not lost, but they need a hand-off at merge.** The dev-cycle digest reads triggers only from `docs/decisions/`, and this branch adds no decision-log row, so line 129's "Revisit if" is invisible to it. The doc's "For the dev cycle" section repeats all three triggers, and earlier units' sections of that name are cited by entries in `docs/working/watching.md`. The brief bars this branch from editing that file, so the cycle has to file the post-release check as a watch when it merges.
- **Editing `SUBAGENT_BASH`:** if you act on the escalated point about a scratch file's own name, change the guide row in the same commit. That edit also changes the guard blob, so it needs another live run and trailer.
- **Checkout state:** `git status` shows four modified, uncommitted fact-check reports under `docs/reviews/`. I did not touch them.

## Goal-Alignment Note
- **Success criterion:** "a tech-debt triage of what this diff adds, in the skill's format, returned as your final message."
- **Answered:** debt the branch adds as of c6514336, including the new folder advice, the guide row, the corrected replay script and the follow-up section.
- **Out of scope:** C5 to C11 and C17; the fact-check's findings (the no-space redirect, "still asks" versus "can still ask", the `--until` time zone, scratch file names); debt older than the branch. I did not run the test suite, the replay or the live script. My probe is `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/debt3/probe.py`; I changed nothing in the checkout.
- **Escalate:** nothing.
