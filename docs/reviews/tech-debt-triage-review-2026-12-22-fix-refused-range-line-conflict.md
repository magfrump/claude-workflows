Commit: 9e19b98e

# Tech Debt Triage: fix/refused-range-line-conflict (advisory, full branch)

There are two small new items, both rated Low, and neither blocks landing. The debt from passes 1 and 2 is either fixed or settled in the override log, so I do not list it again.

I read `check_answer`, `entry_at`, `main_entry` and `line_commit` whole, and the two earlier tech-debt records. I ran the new `dev-cycle.bats` case once and it passes.

## Triage Summary

| Rank | Debt item | Cost to carry | Cost of deferral | Failure cost | Cost to fix | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | `entry_at` points `main_entry` at another commit by overriding a global | Low | +0 (inert) | | About 1 hour (comment only: minutes) | None | Carry intentionally |
| 2 | One bats case holds every row 26 scenario | Low | +1 block per new row 26 case | | 1 to 2 hours | None | Fix opportunistically |

## 1. `main_entry` is reused for another commit through `MAIN_SHA`

**Location:** `scripts/lib/dev-cycle-read.sh:1566` (new); callee at `:393`, its header at `:378-392`
**Nature:** structural, an implicit parameter
**Evidence:**
```
case "$(MAIN_SHA="$1"; main_entry "$f") $rc $r" in "absent "*|"blob 0 ") ;; *) no=2 ;; esac
```
`main_entry`'s header says it reads "the default branch's commit" and does not mention this second use. The pattern already exists: `scripts/lib/board-answer.sh:281` swaps `MAIN_SHA` around a `check_answer` call.

- **Cost to carry:** Low. The subshell confines the override, and the fact-check confirmed that nothing leaks. If `main_entry` later cached results or checked `MAIN_SHA` against the branch, this caller could be affected. An error or refusal word from `main_entry` gives result 2, which refuses. A stale cached `blob` or `absent` would not be caught that way.
- **Cost to fix:** localized, low risk. Either give `main_entry` an optional commit argument that defaults to `MAIN_SHA`, or add one sentence to its header naming this caller.
- **Urgency triggers:** a cache added to `main_entry`, or a third place that overrides `MAIN_SHA`.
- **Recommendation:** Carry intentionally. Add the header sentence only if that file is edited again in this round.

**Confidence:** High
**Legibility-target:** for-author

## 2. One test case carries all of row 26's behaviour

**Location:** `test/scripts/dev-cycle.bats:1330-1413`
**Nature:** testing, structure
**Evidence:** one `@test` of about 84 lines covers:
- each refusal cause
- the prose cases
- line order against row 17
- the file window
- reach
- blame failure
- eight unreadable-file combinations
- cited closes

Later blocks reuse the repo state left by earlier ones. The run took 17.5 s wall and about 11 s CPU, at a load average of about 43.

- **Cost to carry:** Low. The first failure hides every later block, and no block can be run alone with `bats -f`. The assertions print wanted and actual text, so a failure is still easy to read.
- **Cost to fix:** 1 to 2 hours, low risk. The natural split is refusal causes, unknown reach (blame and unreadable files), and cited closes. Each new title needs its own legend line and row label, because the contract-table test matches each legend prefix to exactly one title. The helpers `was`, `ca`, `is` and `put` would move to file level.
- **Urgency trigger:** the next scenario added to this case.
- **Recommendation:** Fix opportunistically, when the next range case is written. It is not worth another review round now.

**Confidence:** High
**Legibility-target:** for-author

## Recommended order

Land without either fix. Item 1's header sentence can go in with any remaining comment corrections. Item 2 waits for the next range case.

## Note on a settled row (not a new item)

`docs/reviews/override-log.md:1183` defers a helper that would classify range rows. Its trigger is "the next range shape or refusal cause added". Pass 2's fix (94db2729) came after that row was written, and it gave row 26 a second print site (`scripts/lib/dev-cycle-read.sh:1649`, beside `:1667`). From main to this commit, `check_answer` grew from 106 to 128 lines and its contract comment from 166 to 196.

I read this as completing the same fix, so the deferral stands. The next change to rows 23, 24 or 26 should start with that helper.

**Legibility-target:** for-orchestrator-synthesis

## Goal-Alignment Note

- **Success criterion (restated):** a short triage in the skill's format, returned whole in the final message, with `Commit: 9e19b98e` as its first line, each item with file:line, cost to carry, cost to fix and rank.
- **Answered:** yes. Two ranked items, both added by this branch.
- **Out of scope:** the 2026-12-22 override-log rows, the fact-check's text findings, new range shapes, and debt older than the branch. I changed nothing in the checkout.
- **Escalate:** nothing blocks landing on debt grounds. The orchestrator may want to confirm my reading that the trigger on override-log line 1183 has not fired.
