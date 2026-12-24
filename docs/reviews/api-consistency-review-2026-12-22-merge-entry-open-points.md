Commit: 57528709

# API Consistency Review: feat/merge-entry-open-points (pass 3, confirming)

**Scope:** `git diff main...HEAD` at 57528709 (merge base ecc696df). In `skills/dev-cycle/SKILL.md` I read the Rules, step 7, step 8 and step 10 in full, plus parts of step 9.
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary in shared2.md. Its findings are not repeated here.
**Method:** reading and grep only. I ran no suite and started no background process.

**Result:** nothing Breaking or Inconsistent. There is 1 Minor and 1 Informational finding, and neither needs to hold the merge. No script that reads merge entries breaks.

### Baseline Conventions

- **Entry order** (Rules, `skills/dev-cycle/SKILL.md:142-146`): question, `**If you say no:**`, the lines needed to decide, the options table, the grammar's closing lines, then verbatim text. Loop text and quoted owner words never sit at column 0.
- **Options:** on a merge entry [1] is `keep`, [2] is `drop` and [3] is `done`, which re-dispatches. A [4] reads `unrecognized` and also re-dispatches (`:1055-1057`, `:1103-1110`).
- **What settles a call:** a questions answer line, an answers file or a `docs/decisions/` record, on the default branch (`:132-134`).
- **Where a review reason is recorded:**
  - By-choice briefs: the brief's own sentence and the record's `8.` line (`:1171-1191`).
  - Briefs the floor or a never glob refuses: the `8.` line only (`:1184-1186`).
  - A failed check's fix brief: the `10.` line (`:1543`), or the next iteration's `0.` line after a refused land (`:1552-1559`).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Open points:** WHAT` | entry line | `**If you say no:** WHAT`, `**How it was reviewed:** WHAT` | `skills/dev-cycle/SKILL.md:115`, `:962` | Consistent |
| `You are asked because REASON` | entry clause | `**Why it's yours:**`, `> Reason: REASON` | `global-instructions/CLAUDE.md:247`; `skills/dev-cycle/SKILL.md:1044` | Consistent; the replacement is stated |
| STAMP | placeholder | TIP, MAIN, BASE, `Commit:` | `skills/dev-cycle/SKILL.md:859`, `:1371`, `:1414` | Consistent |
| `not checked: WHY` | value form | `not checked: why` | `skills/dev-cycle/SKILL.md:1378`, `:1383` | Consistent |
| `settled by you: POINT (WHERE)` | value form | "one line quoting it with its PATH:LINE" | `skills/dev-cycle/SKILL.md:134` | Consistent; it now accepts all three sources |
| `none that the record shows` | value form | "none open" | `skills/dev-cycle/SKILL.md:964` | Consistent, and deliberately weaker |
| "re-asked entry" | term | "re-asked because the tip changed" | `docs/working/questions-archive.md:16351` | Consistent with earlier merge entries |
| "start no new loop run" | term | "one more loop run under the cap" | `skills/dev-cycle/SKILL.md:1529` | Consistent; pass 1's "pass" is gone |

### Findings

#### 1. After a refused land, a fix brief's review reason is on the `0.` line, which the new clause does not name

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1021-1023`, against `:1492-1493` and `:1552-1559`
**Move:** Trace the consumer contract
**Confidence:** High on the text, Low on how often it happens
**Legibility-target:** for-author

Evidence, `:1021-1023`:
> the brief's stated reason ("its brief says ..."); the reason on the `8.` line (for a failed
> check's fix brief, the `10.` line) of the record that wrote the brief ("the cycle record says
> ..."); else "its brief says review, without giving a reason".

Evidence, `:1492-1493`:
> `slots` less the loops this session runs), first the fix brief that the newest
> `10.` line (or, after a refused land, `0.` line) reading `health check failed at` names,

Evidence, `:1556-1559`:
> into WT, put main's copy of the record back (`git -C WT checkout refs/heads/main -- RECORD`)
> and commit: the next iteration's step 0.3 merges that commit, which carries the fix brief
> and the entry's correction, and its `0.` line
> gives this result in the same words.

When step 10's last land is refused, main's copy of the record replaces the `10.` line. The reason then survives only on the next iteration's `0.` line. An agent following the new clause looks at the `10.` line of "the record that wrote the brief", finds nothing, and falls through to "without giving a reason". That would be false. Step 10's own reader of the same line already allows for this case.

The reach is small. It needs a red health check, a refused land, and a fix brief that is under review without a by-choice sentence. The only harm is a wrong reason on one line.

**Recommendation:** Use step 10's wording: "(for a failed check's fix brief, the `10.` line, or after a refused land the next record's `0.` line)". The bats case pins the current phrase, so change both. It is also safe to accept with a note.

#### 2. A missing or malformed "Fact-check runs" line is not an open point

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:988-990`, against `:969-971` and `:923-924`
**Move:** Asymmetry between two readers of the same gate lines
**Confidence:** Medium
**Legibility-target:** for-author

Evidence, `:988-990`:
> - a `rubric` line reads `open` or `stale`, or `unread` for a fault in the file, or counts paths
>   outside `docs/` with no rubric ([3]; the row or the reason stays in `**How it was
>   reviewed:**`);

Evidence, `:923-924` (self-merged units):
> and the final message names each one but `clean`,
> the docs-only `none` and a `fact-check-runs` line that gives the loop's count.

For a self-merged unit, a `fact-check-runs` line that gives no count (`missing`, `malformed`, `repeated`) is flagged in the final message. For a merge entry with the same line, the first point does not list it. `Open points` can then read "none that the record shows" while `How it was reviewed` says the gate has no count. The fact is still on the entry, so nothing is hidden, and leaving it out may be deliberate.

**Recommendation:** Leave it unless the owner wants the two to match. If so, add "or a `fact-check-runs` line gives no count" to the first point.

### What Looks Good

- **Entry order fits the Rules.** The line goes above the table, right after `**If you say no:**`. "In the cycle's own words, never a quote" keeps loop and owner text out of column 0. Evidence `:982-984`: "right after its `**If you say no:**` line, one line `**Open points:** WHAT. You are asked because REASON.`, in place of the grammar's `**Why it's yours:**` line". Confidence: High. Legibility-target: for-orchestrator-synthesis.
- **Steps 7 and 10 agree on [3].**
  - `:1107` says "`done` re-dispatches it, naming the ID". `:1507` now passes on every ID whose answer "carries a note for the loop or is a merge entry's [3]". Pass 1's gap for a bare [3] is closed.
  - `:1015-1016` gives the row its text in both cases, with and without a [3] point.
  - Confidence: High. Legibility-target: for-orchestrator-synthesis.
- **[4] has the same condition everywhere.** The point applies only "when [4] is offered for it" (`:999`), which matches step 7's test for offering it (`:954-956`). A pick that does not need the owner stays in [1]'s cell. Confidence: High. Legibility-target: for-orchestrator-synthesis.
- **The `10.` line clause agrees with main's new rule in the ordinary case.** `:1543` reads "its path and any review reason go on the `10.` line, as the `8.` line stays as it landed". Finding 1 is the only exception. Confidence: High. Legibility-target: for-orchestrator-synthesis.
- **The ban on naming an unshown gate rule fits step 8.** An `8.` line may say `(review: REASON)` naming a floor rule; `:1023-1025` has the entry repeat only the kind of file. Confidence: High. Legibility-target: for-orchestrator-synthesis.
- **No script consumer breaks.** A grep of `scripts`, `skills`, `workflows`, `guides`, `global-instructions`, `hooks` and `test` for `Why it's yours` and `If you say no` finds only instruction text and test pins, and no script. An entry without `Why it's yours` therefore fails no script check. Location: `global-instructions/CLAUDE.md:247`. Evidence: "- **Why it's yours:** <what only the user can decide — omit if obvious>". Confidence: High. Legibility-target: for-orchestrator-synthesis. `route: code-fact-check`
- **The owner profile matches the skill.** `docs/audiences/owner.md:55-56` says "on merge entries, the `**Open points:**` line in place of `Why it's yours`", and the success test at `:138` includes it. Confidence: High. Legibility-target: for-orchestrator-synthesis.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | After a refused land the review reason is on the `0.` line, not named | Minor | `skills/dev-cycle/SKILL.md:1021-1023` | High on text, Low on reach |
| 2 | A `fact-check-runs` line with no count is not an open point | Informational | `skills/dev-cycle/SKILL.md:988-990` | Medium |

### Overall Assessment

The new paragraph and its clauses agree with the Rules and with steps 7, 8 and 10 as they stand after the merge of main. That covers terms, option meanings, what counts as an owner answer, and where reasons are recorded, except for the refused-land case in finding 1. Apart from that case, I found no place where an agent following the text could do two different things with a different effect on the gate or on a dispatch. What remains open to judgement is the wording of a line no script reads. Both findings can be fixed in place or accepted with a note.

## Goal-Alignment Note

- **Success criterion:** a consistency review of the diff, structured per the api-consistency-reviewer skill, returned as your final message.
- **Answered:** yes. The new text agrees with the Rules and steps 7, 8 and 10, with one narrow gap (finding 1). No consumer of merge entries breaks.
- **Out of scope:** whether the git command finds the right commits (covered by the fact-check), security, and the two earlier declined findings.
- **Escalate:** nothing.
- **Decisions I made:**
  - I did not run the bats suite, because shared2.md reports it green at HEAD and no finding depends on it.
  - I did not raise the docs-only point again (row C6 of the rubric), since it was settled by design.
