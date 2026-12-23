Commit: bbd41a48

# API Consistency Review: feat/dispatch-before-health-ends (final confirming pass)

**Scope:** `git diff main...HEAD` at bbd41a48. I read steps 0.1-0.3, 0.5, 1, 7 (status and `--ended` rules), 8, 9 (record and land) and 10 of `skills/dev-cycle/SKILL.md` whole.
**Date:** 2026-12-23
**Based on:** the fact-check results in shared2.md

**Verdict:** nothing breaking and no contradiction that blocks landing. There are two Minor findings, both about a reader that was not told where a record value can now sit. All paths below are relative to `/workspace/.worktrees/wt-2026-12-23-dispatch-before-health-ends`.

## Baseline Conventions
- Each record line is `N. label: values`. Readers match right after the label (`skipped: light pass` in step 0.5).
- A landed block is frozen except for its `9. land:` and `10. dispatch:` lines and lines added under `### Paths landed`.
- Any change to the record template needs a `mig … record` line with the template's hash.
- Step 9 lists which steps read old blocks, and which lines they read.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `health check running at W` | `1.` form | `passed at P`, `unchanged since P`, `skipped: reason` | `skills/dev-cycle/SKILL.md:497-505` | Consistent |
| `health check passed at` / `failed at SHA` / `not run: REASON` | `10.` form | `skipped: REASON`, `not started (REASON)` | `skills/dev-cycle/SKILL.md:1325,1335` | Consistent; "not run" is distinct from "skipped" (never started by choice) |
| `ended UTC TIME` | `10.` field | `lock UTC LOCKTIME`, `notified UTC ENDTIME` | `skills/dev-cycle/SKILL.md:1332,1335` | Consistent; cannot be taken for `--ended`'s ENDTIME, which comes from the `7.` line or the "not started" item |
| `record-1-10-health-running` | migration ID | `record-7-10-ended`, `record-1b-ran` | `scripts/lib/migrations.sh:162-168` | Consistent |

## Findings

#### 1. Step 9's list of what may be read from old blocks leaves out the `0.` line that step 10 reads

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1306-1309`, against `:1440-1441` and `:1506-1507`
**Move:** 7 (asymmetry: written, but not in the readers' list)
**Confidence:** High that the texts differ; Low that an agent would go wrong
**Legibility-target:** for-author

**Evidence:**
- Step 9, the exclusive list: "reading them only for what steps 0.1 (the last check's result), 0.5, 1, 2, 4, 4b and 7 take from the last ones, and step 10 (a failed check's fix brief): `1.`, `4.`, `7.` and `10.` lines"
- Step 10: "`10.` line (or, after a refused land, `0.` line) reading `health check failed at` names"

HEAD's last commit added the `0.` line as the place a refused result is carried. The "only" list was not extended. An agent following step 9 literally would miss the fix brief's queue priority. It would also miss the red that step 0.1's release entry must name as "the last recorded result". Step 10 names the `0.` line itself, and the brief is still open and would be dispatched in ordinary order, so the effect is a lost priority in a rare case. The skip rule is unaffected: it reads only `1.` and `10.`, so it still fails closed.

**Recommendation:** write "`0.` (a refused check result), `1.`, `4.`, `7.` and `10.` lines". The new test pins this phrase (`test/scripts/build-loop-orchestrator.bats`, the string beginning `and step 10 (a failed check's fix brief):`), so change both. The template block and its migration hash need no change.

#### 2. A fix brief's by-choice review reason goes on the `10.` line, but the open watch Q-482 counts only `8.` lines

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1491-1492`, against `:1136-1140` and `docs/working/watching.md:304`
**Move:** 3 (consumer contract)
**Confidence:** High on the mismatch; Low on it occurring, since it needs a fix brief marked review by choice inside the watch's window
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Step 10: "its path and any review reason go on the `10.` line, as the `8.` line stays as it landed"
- Step 8: "The record's `8.` line gives each by-choice brief's reason inside its `briefs:` text … so the reasons can be counted from the records alone"
- Q-482, the watch on whether by-choice reasons keep to step 8's bound: "Count with `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/`"

Putting the reason on the `10.` line is right, because the gate refuses a changed `8.` line. The watch's count would silently miss such a brief and could close as "no firing".

**Recommendation:** no skill change is needed. When the cycle files this unit's watch, widen Q-482's pattern to `'^(8\. briefs|10\. dispatch): .*review by choice'`. One line in the research doc's "For the dev cycle" section would carry that. This need not hold the land.

## What Looks Good
- **Written and read forms match.** Step 1's `1.` form, the template, step 10's three result forms and the skip rule use the same words, the same SHA rule and the same position.
- **The gate agrees with the prose.** `RECORD_AWK` ignores only lines starting `9. land:` or `10. dispatch:`. That is why the result must be at the head of the `10.` line and the `1.` line must stay as landed.
- **Old records stay valid.** `passed at P` and `unchanged since P` on a `1.` line still count as a pass.
- **Worktree lifetimes agree.** Steps 0.3, 1 and 10 give the same removal points: HC (the health checkout) after triage, WT after the last land.
- **Stops agree.** The Rules, step 0.3 and step 10 are consistent. The one refusal that is no stop is named, and step 0.3 covers its commit.
- **Final wait.** The "at once" cases come before the 1800 s fallback and do not contradict it.
- **Slow-set command.** It uses the same lock file, exit 75 and `HEALTH_CHECK_LOCK_HELD=1` as `scripts/health-check.sh`.

Tests I ran: `test/scripts/convention-migrations.bats` (15 of 15 pass) and the five tests for this brief in `test/scripts/build-loop-orchestrator.bats` (5 of 5 pass).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Reader list omits the `0.` line | Minor | `skills/dev-cycle/SKILL.md:1306-1309` | High (text), Low (impact) |
| 2 | Q-482's count misses reasons on the `10.` line | Minor | `skills/dev-cycle/SKILL.md:1491-1492`; `docs/working/watching.md:304` | High (text), Low (occurrence) |

## Overall Assessment
The change is consistent with the record's conventions, its gate and its registry. Both findings are one-phrase fixes, and neither can make a red or missing result read as a pass.

## Endorsed claims for verification
- The gate exempts only lines starting `9. land:` / `10. dispatch:` and additions under `### Paths landed`: `scripts/build-loop.sh:2791-2807`.
- An edit to a block before the base's last one is refused with the text step 10 quotes: `scripts/build-loop.sh:2815-2822`.
- `HEALTH_CHECK_LOCK_HELD=1` makes `health-check.sh` take no lock, and exit 75 after a timed wait means nothing was checked: `scripts/health-check.sh:1072-1093`.
- The registry line's hash matches the current record template: `scripts/lib/migrations.sh:169` (its test passes).

## Goal-Alignment Note
- **Success criterion:** "every inconsistency or contradiction the diff introduces between those, with severity, or a clear statement that there is none."
- **Answered:** yes. Two Minor inconsistencies, no contradiction that blocks landing.
- **Out of scope:** what the check runs, the accepted items in shared2.md, and wording taste. I did not read `docs/reviews/*dispatch-before-health-ends*`, or steps 1b-6 beyond their references to the check.
- **Escalate:** nothing to the owner. Finding 2 is a watch edit for the dev cycle.
