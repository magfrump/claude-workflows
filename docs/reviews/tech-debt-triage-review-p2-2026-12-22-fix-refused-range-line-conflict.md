Commit: dc0a1cb9

# Tech Debt Triage: fix/refused-range-line-conflict (advisory, full branch)

The branch adds or worsens five pieces of debt, and none of them needs to block landing. Items 1 to 3 are small and touch lines the fact-check fixes will probably edit, so they are cheapest in that round. Items 4 and 5 can be carried.

I read `check_answer`, `entry_at`, `line_commit` and `main_entry` whole, along with the pass-1 triage. I ran no probes or tests. Where I rely on the fact-check's executed results, I say so.

**Pass-1 items now settled:**
- `entry_at` has a third result.
- The `dev-cycle.sh` and SKILL.md copies of the rule are hedged and point to row 26.
- The `t=""` line has its comment.
- HINT's two meanings are documented where the row format is defined, so I do not raise them again.

## Triage Summary

| Rank | Debt item | Cost to carry | Cost of deferral | Failure cost | Cost to fix | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | "Cannot be told" also changes plain ranges, with two outcomes untested | Medium | +0 (inert) | | Under 1 hour | None | Fix opportunistically |
| 2 | Row 26 is explained three times inside one comment | Medium | +3 passages to correct per change to row 26 | | Under 1 hour | None | Fix opportunistically |
| 3 | Row 24 discards the new "cannot be told" result and can print a false reason | Low | +0 (inert) | | Under 1 hour | None | Fix opportunistically |
| 4 | `entry_at` reads questions files without `main_entry`'s file-type check | Low | +0 (inert) | Low × High: a retraction could be missed before a merge | Hours (comment only: minutes) | None | Carry intentionally |
| 5 | Old research docs are kept current by dated notes | Low | +1 note per affected doc per reader-rule change | | Hours | None | Carry intentionally |

## 1. A side effect on plain range lines is untested

**Location:** `scripts/lib/dev-cycle-read.sh:1649`; nearest test block `test/scripts/dev-cycle.bats:1378`
**Nature:** testing gap, under-documented behaviour
**Evidence:**
```
entry_at "$k" "$a" || [[ $? == 2 && "$hit" != open ]] || { ...; continue; }
```
When `entry_at` returns 2, a plain range line now counts for an answered entry in every later row, not only row 19. The fact-check found two resulting changes:
- **Same option, cited by the closing line:** a row 20 `skip` on main becomes `keep`.
- **Entry answered in prose:** `unrecognized` becomes a row 19 `skip`.

The new test covers only a plain range with a different option. The inline comment mentions only the conflict case.

- **Cost to carry:** Medium. `keep` is the word that approves a merge, and one path to it changed with no test or note. A later editor cannot tell whether it was intended. The `keep` itself looks defensible, because the cited line does read that option.
- **Cost to fix:** localized, low risk. Add two assertions to the existing loop, and one sentence each to the inline comment and the research doc. If the `keep` is not wanted, this becomes a behaviour change and needs its own decision.
- **Urgency trigger:** the next edit to rows 19, 20 or 24.
- **Recommendation:** Fix opportunistically, in this review's fix round.

**Confidence:** High on the gap; Medium that the `keep` is the wanted outcome.
**Legibility-target:** for-author

## 2. Row 26's rule is told three times in the contract comment

**Location:** `scripts/lib/dev-cycle-read.sh:1392-1409` (Terms), `:1440` (table row), `:1502-1520` (Why and known limits)
**Nature:** documentation duplication
**Evidence (measured, main to dc0a1cb9):** the contract comment grew from 147 to 176 lines, while the function grew from 106 to 120. The fact-check found two of the three passages imprecise:
- Terms says HINT is "another than H", but the code needs both to be options (`:1653`).
- The known limit on what clears the skip is incomplete (`:1511-1516`).

This is separate from the deferred growth of the function itself. It concerns the prose only and can be fixed without a helper.

- **Cost to carry:** Medium. The copies have already drifted from the code. The bats check at `test/scripts/dev-cycle.bats:1400` verifies test names, not wording.
- **Cost to fix:** one file, comment only, low risk.
  - Let the table row hold the condition.
  - Cut Terms to "may be row 26's; else R unrecognized and no HINT".
  - Keep only the reasons and limits in Why.
  - Shorten the clearing advice instead of adding the missing cases.
- **Urgency trigger:** the pending fact-check corrections to these sentences.
- **Recommendation:** Fix opportunistically, in that same edit. Correct by cutting.

**Confidence:** High
**Legibility-target:** for-author

## 3. Row 24 throws away what `entry_at` now knows

**Location:** `scripts/lib/dev-cycle-read.sh:1649` (message built), `:1438` (row 24)
**Nature:** misleading message
**Evidence:** for an open entry, results 1 and 2 both print "its entry was not in a questions file when that line was last changed". With result 2 that may be false. The text is the same on main, but main could not tell the cases apart. This branch can, and row 26 already words the difference (`:1660`).

- **Cost to carry:** Low. The entry is still refused, and the printed remedy (a line of its own) still works.
- **Cost to fix:** a few lines, one row 24 wording change and one assertion. Low risk, but tests match these strings exactly.
- **Urgency triggers:** none identified.
- **Recommendation:** Fix opportunistically, together with item 1, since both sit on the same line.

**Confidence:** High
**Legibility-target:** for-author

## 4. `entry_at` is a second, looser reader of the questions files

**Location:** `scripts/lib/dev-cycle-read.sh:1561-1571`; the stricter reader is `main_entry` at `:393`
**Nature:** structural duplication
**Evidence:** `check_answer` calls `main_entry` before reading, which refuses symlinks and other non-plain entries. `entry_at` calls `git cat-file` directly and runs `ls-tree` only after a failed read. A questions file that was a symlink at that commit therefore reads as its target text and returns 1. The fact-check executed this: a refused `[2]` leaves `keep` in silence. The gap is older than the branch. The branch adds a refusal rule that depends on it, and a comment (`:1557`) that calls result 1 "known not to be".

- **Cost to carry:** Low. It needs a questions file that was a symlink at exactly the commit that last changed the range line.
- **Cost to fix:** hours, low to medium risk. `main_entry` reads only `MAIN_SHA`, so it would need a commit parameter, or `entry_at` would need its own mode check before the read. The second option adds a git process per file read. Correcting the comment takes minutes.
- **Urgency triggers:** a questions file on main ever becoming a symlink, or a third caller of `entry_at`.
- **Recommendation:** Carry intentionally, and correct the comment now. If security rates the symlink case higher, follow that rating.

**Confidence:** High on behaviour (fact-check executed it); Medium on probability.
**Legibility-target:** for-orchestrator-synthesis

## 5. Superseded rules stay in old research docs, patched by notes

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:305` and `:313`, `docs/working/research-2026-12-15-answers-file-range-line.md:70`, `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117`
**Nature:** documentation
**Evidence:** four dated notes now sit beside text that still states the old rule. The fact-check found one statement the notes missed, at `docs/working/research-2026-12-15-answers-file-range-line.md:67`.

- **Cost to carry:** Low. The lib's comment is the working reference, and these docs are history.
- **Cost to fix:** hours to replace the restated rules with pointers to `check_answer`'s table. The missed line alone takes minutes.
- **Urgency trigger:** a loop acting on one of these docs instead of the lib.
- **Recommendation:** Carry intentionally. Fix line 67 if the fact-check round touches that file. In future docs, cite the row number instead of restating the rule.

**Confidence:** High
**Legibility-target:** for-author

## Recommended order

1. Items 1 and 3 together, since they share line 1649.
2. Item 2, with the fact-check's comment corrections, plus item 4's one-line comment fix.
3. Leave the rest of item 4 and item 5 until a trigger fires.

## Goal-Alignment Note

- **Success criterion (restated):** a short triage in the skill's format, returned whole in the final message, with `Commit: dc0a1cb9` as its first line, each item with file:line, cost to carry, cost to fix and rank.
- **Answered:** yes. Five ranked items, each added or worsened by this branch.
- **Out of scope:** `check_answer`'s growth by one special case per line shape (already deferred in the override log), the other settled override-log rows, new range shapes, and fact-check items that are not debt (the Callers table, timing figures). I changed nothing in the checkout.
- **Escalate:** nothing blocks landing on debt grounds. Two calls for the orchestrator: whether item 1's `skip` to `keep` change is intended, and whether security's reading of the symlink case changes item 4's recommendation.
