# API Consistency Review: feat/loop-wrong-brief-stop, pass 3 (confirming)


**Commit:** 8e7c2f85
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` in /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop: the marker, the brief's fields, dev-cycle steps 6 to 10
**Date:** 2026-12-25
**Based on:** p3-known.md (its four items are not re-filed), the rubric, and the pass 2 API report, whose fixes I checked against the text
**Method:** I read steps 6, 7, 8 and 10 whole, step 9's record and land rules, the prompt and test diffs, `--cycle-diff`'s `Asked:` rule, the `--approved` code comments, and D3/D4 of the handoff plan. I ran no gate mode and no test.

### Baseline Conventions

- **Marker:** three subjects. `stopped` carries a REASON of 1 to 120 printable ASCII characters, which `--status` prints last. Bodies are read only through `--marker`.
- **Brief fields:** `Asked:` is append-only, and each new item names an entry headed `WORDS-STEM-N`. `Applied:` and `Dispatched:` are free text to the gate.
- **Send-back:** a redispatch item for TIP on `Applied:`. The item's kind plus the `7.` line select step 10's last prompt line.
- **Entries:** `stopped-` has [1] re-dispatch and [2] drop. `capped-` has [1] keep and [2] drop. A merge entry has [1] merge, [2] drop, [3] changes needed.
- **Settled questions:** an owner answer is applied and not asked again.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `brief looks wrong:` | reserved REASON opening | free-text REASON; the cycle's `stalled` | `scripts/build-loop.sh` `loop_prompt`; `skills/dev-cycle/SKILL.md` step 7 | Consistent. Prompt, script comment, skill, plan and test agree |
| `auto@TIP12=redispatch` for a checked claim | `Applied:` item | the auto send-back's identical item | `skills/dev-cycle/SKILL.md:884-902` | Consistent. The `7.` line tells the uses apart |
| `Sent back for you: your claim at TIP was checked: ...` | prompt line | `Sent back for you: the gate refused TIP: ...` | `skills/dev-cycle/SKILL.md:1569-1574` | Consistent |
| `Q-NNN ([1]: build the brief as written)` | answer gloss | `Q-NNN (its first ... line ... decides: ...)` | `skills/dev-cycle/SKILL.md:1566-1568` | Consistent |
| `capped-STEM-N` filed from step 7 | entry slug | the same slug from step 10 | `skills/dev-cycle/SKILL.md:1580-1583` | Consistent. It fits the `Asked:` heading rule |
| FOUND, HOW | placeholders | REFUSAL-LINE, REASON, WHAT | `skills/dev-cycle/SKILL.md` step 10 | Consistent |

No naming findings.

### Literal walk

**`stopped: brief looks wrong:`** (both policies behave alike, because nothing merges)

| Outcome | DISPATCHED 1 | DISPATCHED 4 | Later answer or restart |
|---|---|---|---|
| Does not hold | Item added, sent back "unchanged: build it" | Step 10's cap entry | The item and the `7.` line survive. A new stop at a new tip is judged afresh |
| Holds, owner decision | `stopped` entry | `capped-` entry from step 7; step 10 files no second | [1]: re-dispatched with "build the brief as written" (capped: stays open). A repeat stop is settled by that [1]. [2]: closed, and the remaining work now gets its roadmap item |
| Holds, work left | Rewrite and item, "rewritten: read it again" | Falls to the drop | Both land in step 9, before dispatch |
| Holds otherwise | Dropped, moved to `closed/` | Same; "still open" stops the cap entry | `Status: dropped` |

Each reaches one workable result.

**`ready` with a criterion called wrong**

| Case | DISPATCHED 1 | DISPATCHED 4 | Later answer or restart |
|---|---|---|---|
| Review, claim holds | Merge entry; [1] accepts the criterion as unmet | Same; no cap entry while it is open | [1] merges. **If that merge is refused and the loop returns at a new tip, see F1** |
| Review, claim fails | Merge entry, marked [3] | Same; the line says [3] starts no run | [3] sends it back for that point |
| Self-merge, claim holds | Merges; criterion named under `merged` | Same | None needed |
| Self-merge, claim fails | Sent back, unmerged | Merge entry, as for review | The item, or the entry's heading, stops a second check at TIP |
| Self-merge, claim holds, owner decision | Merge entry, as for review | Same | [1] merges through `--approved`, which needs neither the S rules nor the checkout. **Same exception, F1** |

Known items 1 to 3 touch some of these cells and are not repeated.

### Findings

#### F1. An owner's [1] that accepted an unmet criterion reads, at the next tip, as proof that the loop's claim fails

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:970-972`, reused by `:1005-1006` and `:1009-1010`
**Move:** 7 (asymmetry), 3 (consumer contract)
**Confidence:** Medium. The literal match is clear, but it needs an approved merge that is then refused. An orchestrator that remembers what the [1] meant would avoid it.
**Legibility-target:** the orchestrator collecting the new tip, often in a later session

**Evidence:**

`:970-972`
> `  - **It does not hold**, which includes evidence missing from the research doc, evidence you`
> `    cannot check (say what, and why), and a doubt the owner settled knowing that fact (an earlier`
> `    [1] on this stop), never by the very decision in doubt: the brief's text stays as it is. Add `auto@TIP12=redispatch` to its `Applied:` line, and step 10 sends`

`:1005-1006`
> `  resting on something false: that is no pick. Check the claim, before any merge, as a wrong`
> `  brief's (above); the `7.` line names the criterion and what the check found. On a review brief,`

`:1009-1010`
> `  named under the `merged` line. A claim that fails is not merged: add`
> `  `auto@TIP12=redispatch`, and step 10 sends it back. At DISPATCHED 4, or when the claim holds`

"A doubt the owner settled" counts as "does not hold". That is right for a stop's [1], which means "build it as written". A merge entry's [1] means the opposite: the owner accepts the criterion as unmet. The ready bullet borrows the stop's check whole, so both answers land in the same outcome.

How it happens:
1. A self-merge brief leaves an owner-decision criterion unmet, and its claim holds, so a merge entry is filed.
2. The owner answers [1].
3. `--merge --approved` refuses for a conflict, and the loop is sent back (`Q-NNN=redispatch`).
4. The loop merges main in and names the same criterion at a new tip.
5. The owner has now "settled" that doubt knowing the fact, so the claim "does not hold". The brief goes back with "unchanged: build it", against what the owner approved.

On a review brief, the new merge entry marks the accepted criterion [3], as a failed claim. The cost is one dispatch or one misleading entry. The brief still ends at an owner entry, so nothing merges wrongly.

**Recommendation:** Say which way the owner settled it. For example: "a doubt the owner settled against the claim, knowing that fact (an earlier [1] on this stop, or a [3] asking for the criterion; a merge entry's [1] accepted it as unmet, so there the claim still holds)".

### What Looks Good

- The pass 2 fixes are in the text. The answers bullet creates the roadmap item for [2], capped entries included. The cap bullet excludes a brief with an open merge entry. A line holding both a refusal and a claim sends both sentences.
- The four stop outcomes are ordered, "the first that fits", and a test pins the order.
- A rewrite keeps `Dispatched:`, `Asked:` and `Applied:`, so the cap and the once-per-tip rule survive a restart with no new field.
- The new REASON for a self-merge brief's held entry sits before the "brief says review" reasons, so that entry no longer gives a false reason.
- The prompt's newest clause, on which claims reach the owner, matches step 7's one owner outcome for a stop.
- No reader or gate mode changes, so no existing marker, brief or entry changes meaning.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | An owner's [1] accepting an unmet criterion reads, at the next tip, as proof the claim fails | Minor | `skills/dev-cycle/SKILL.md:970-972`, `:1005-1006`, `:1009-1010` | Medium |

### Overall Assessment

The change is consistent with the existing marker, brief-field and entry contracts, and breaks no consumer. Apart from the known items, every outcome of the stop and of a ready body reaches one workable result at DISPATCHED 1 and 4, under both policies and across a restart. The one exception is narrow: after an approved merge is refused, the shared "settled by the owner" clause reads the approval backwards. One clause fixes it in place. It does not block the branch.

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a critique in the api-consistency-reviewer skill's format, returned whole in your final message."
- **Answered:** the walk through every outcome of a `brief looks wrong:` stop and of a ready body naming a wrong criterion, at DISPATCHED 1 and 4, under review and self-merge, with the owner's later answers and a restart. One new finding, Minor.
- **Out of scope:** the four items in p3-known.md, the deferred C9, security, performance, the choice of design, and any hostile loop. No gate or test was run, so gate behaviour rests on the code and comments read and the research doc's probe table.
- **Escalate:** nothing needs the owner.
