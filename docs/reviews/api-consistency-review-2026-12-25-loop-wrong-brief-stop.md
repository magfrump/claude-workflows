# API Consistency Review: feat/loop-wrong-brief-stop, pass 2

**Commit:** 40bc942a

**Commit:** 40bc942a
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'` in /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop: the marker contract, the brief's fields, and dev-cycle steps 6 to 10
**Date:** 2026-12-25
**Based on:** p2-known.md (its four items are not re-filed), and the pass 1 rubric and API report, whose fixes I checked against the text
**Method:** I read steps 6, 7, 8 and 10 and the Rules, step 9's record and land rules, the prompt diff, both test diffs, `--cycle-diff`'s `Asked:` rule and D3/D4 of the handoff plan. I ran no gate or test. Gate behaviour rests on the research doc's probe table and the code read.

### Baseline Conventions

- **Marker:** three subjects. `stopped` carries a REASON of 1 to 120 characters, and `--status` prints it last. A body is read only through `--marker`.
- **Brief fields:** `Asked:` is append-only, and each added item must name an entry headed `WORDS-STEM-N` (`scripts/build-loop.sh:3031-3035`). `Applied:` and `Dispatched:` are free text to the gate.
- **Send-back:** a redispatch item for TIP on `Applied:`, either `auto@TIP12=redispatch` or `Q-NNN=redispatch`. The kind of item, plus the `7.` line, selects step 10's last prompt line.
- **Owner entries:** `stopped-STEM-N` has [1] re-dispatch and [2] drop. `capped-STEM-N` has [1] keep and [2] drop. The answer's action comes from step 7's answers list, not from the entry's cell.
- **Cap:** `Dispatched:` 4 is final.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `brief looks wrong:` | reserved REASON opening | free-text REASON; the cycle's `stalled` | `scripts/build-loop.sh` `loop_prompt`; `skills/dev-cycle/SKILL.md` step 7 | Consistent. The prompt, script comment, skill and test agree. A near-miss falls back to the ordinary entry |
| `auto@TIP12=redispatch` for a checked claim | `Applied:` item | the auto send-back's identical item | `skills/dev-cycle/SKILL.md` step 7, "Auto send-back" | Consistent. The `7.` line tells the two uses apart |
| `Sent back for you: your claim at TIP was checked: FOUND...` | prompt line | `Sent back for you: the gate refused TIP: ...` | `skills/dev-cycle/SKILL.md:1561-1568` | Consistent |
| `Q-NNN ([1]: build the brief as written)` | answer gloss | `Q-NNN (its first ... line ... decides: ...)` | `skills/dev-cycle/SKILL.md`, step 10 | Consistent |
| `capped-STEM-N` filed from step 7 | entry slug | the same slug from step 10 | `skills/dev-cycle/SKILL.md:1574-1577` | Consistent. `--cycle-diff`'s heading rule accepts it |
| FOUND, HOW | placeholders | REFUSAL-LINE, REASON, WHAT | `skills/dev-cycle/SKILL.md`, step 10 | Consistent |

No naming findings.

### Literal walk

**`stopped: brief looks wrong:`** (review and self-merge behave alike, because nothing merges)

| Outcome | DISPATCHED 1 | DISPATCHED 4 | Later answer or restart |
|---|---|---|---|
| Does not hold | One result: item added, "unchanged: build it" | One result: step 10's cap entry | Item on the brief and FOUND on the `7.` line both survive |
| Holds, owner decision | One result: `stopped` entry | One result: `capped-` entry from step 7; step 10 files no second | [1]: "build the brief as written", and a repeat stop is settled as "already settles". [2]: **closes the brief, but the promised roadmap item has no step (F1)** |
| Holds, work left | One result: rewrite, item, "rewritten: read it again" | Falls to the drop, as intended | The rewrite and item land together before dispatch |
| Holds otherwise | One result: drop | One result: drop; "still open" stops the cap entry | `Status: dropped`, file in `closed/` |

**`ready` with a criterion named wrong**

| Case | DISPATCHED 1 | DISPATCHED 4 |
|---|---|---|
| Review, claim holds | Merge entry. [1] accepts it, and a bare [3] does not ask for it | Same entry, **plus a cap entry (F2)** |
| Review, claim fails | Merge entry, marked [3]. If `--check` refuses for a conflict, the loop is not told the claim failed (F3) | Same entry; the line says [3] starts no run. **Plus a cap entry (F2)** |
| Self-merge, claim holds | Merges, and the criterion is named under `merged` | Same |
| Self-merge, claim fails | Sent back unmerged | Merge entry, as for review, **plus a cap entry (F2)** |
| Self-merge, claim holds, owner decision | Merge entry, as for review | Same, **plus a cap entry (F2)** |

On restart, the merge entry's heading or the `auto@` item for TIP keeps each of these from being settled twice.

### Findings

#### F1. The owner's [2] promises a roadmap item that no answer step creates

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:979-980`, `:1155-1156`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** Medium (the text gap is certain; an orchestrator that re-reads the entry could still honour it)
**Legibility-target:** the orchestrator applying the owner's answer in a later iteration

**Evidence:**

`:979-980`
> `written; [2] drops the brief, and work still worth doing goes to the roadmap on the true`
> `facts. At DISPATCHED 4, where no run is left, file it here as step`

`:1155-1156`
> `- A stopped entry: `keep` re-dispatches (a `capped-` one's changes nothing); `drop` closes`
> `the brief as step 6's check does; anything else goes to the record and the final message.`

The entry is filed in one iteration and answered in a later one, often by another session. That session gets only `drop Q-NNN` from `--check-answer`, and its instruction is only to close the brief. Step 6's close moves the item to Ideas as dropped, with the reason. It writes no new item on the true facts. The parallel non-owner drop does say so (`:990`, "Work still worth doing is a new roadmap item, which carries over any reason the brief gave for the owner's review"). So the owner who agrees with the finding can lose the remaining work, although the option's cell said otherwise. This is what is left of pass 1's A8: the promise was added, but not the action. The capped form is affected too. It is filed "with its options", so its [2] cell may not carry the promise at all.

**Recommendation:** Add a clause to the answers bullet, for example: "`drop` closes the brief as step 6's check does (a wrong brief's: work still worth doing becomes a new roadmap item, as in its drop above)". That covers both `stopped-` and `capped-`.

#### F2. At DISPATCHED 4, a ready brief that gets a merge entry also matches step 10's cap bullet

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1010-1011`, `:1574-1577`
**Move:** 3
**Confidence:** Medium (the literal match is certain; the bullet was already this loose for an ordinary ready review brief, and an orchestrator may read it as covering only briefs that need a dispatch)
**Legibility-target:** the orchestrator running step 10, and the owner receiving two questions

**Evidence:**

`:1010-1011`
> `` `auto@TIP12=redispatch`, and step 10 sends it back. At DISPATCHED 4, or when the claim holds``
> `but the criterion carries out an owner decision, file a merge entry as for review instead.`

`:1574-1577`
> `- A brief still open that `--status` read with DISPATCHED 4 (the cap, D1) or more is never dispatched again: one`
> `entry as step 7 files them (its item `Q-NNN` alone when TIP is `-`), slug`
> `` `capped-STEM-N`, unless WT's questions files hold one for it, with options **[1] keep** (it stays open, for work by hand) and **[2] drop**``
> `(step 7 closes it).`

The brief is still open at 4, and "hold one for it" means a `capped-` entry, not a merge entry. Read literally, the owner gets "merge, drop or changes" and "keep or drop" for the same finished work in one iteration. The two answers can then contradict each other. This diff narrowed the bullet to "still open" and gave the wrong-brief stop its own exclusion ("step 10 then files no second one"). The new merge-entry route at 4 has no such exclusion.

**Recommendation:** Narrow the bullet to a brief that would otherwise be dispatched. For example: "A brief still open that step 7 sends back, or that would be dispatched again, and that `--status` read with DISPATCHED 4". Or except one whose merge entry for TIP is unanswered.

#### F3. A gate refusal on the same tip hides a failed claim from the loop

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1566-1567`
**Move:** 3
**Confidence:** Medium
**Legibility-target:** the loop reading its send-back line

**Evidence:**
> `from the `7.` line that recorded it; when the `auto@` item's `7.` line holds a checked claim and no refusal, it is`
> `"Sent back for you: your claim at TIP was checked: FOUND. The brief on the default branch is HOW.", FOUND`

A review brief's criterion claim is checked first. If `--check` then refuses for a conflict or a fixable gap, the brief goes back with the refusal line only. A loop whose claim failed is not told, so it will probably fix the conflict and name the same criterion again. The cycle checks that claim a second time, and the owner's entry arrives with a [3] point the loop could have closed in that run. The result is still workable.

**Recommendation:** Optional. When the `7.` line holds both, send the refusal sentence followed by the claim sentence.

### What Looks Good

- Pass 1's API fixes are in the text. The four stop outcomes are read in order, the rewrite needs DISPATCHED under 4, and [1] has its own answer line.
- [3] is marked only for a failed claim, and an owner-decision criterion now has a rule.
- The `capped-` entry filed from step 7 fits the `Asked:` grammar, and it leaves the owner with one question.
- Rewriting in place keeps `Dispatched:`, so the cap holds. The `auto@` item keeps the once-per-tip rule across restarts, with no new field.
- "A doubt an owner answer already settles" closes the loop after an owner's [1].
- The prompt, the script header, the skill and D3/D4 of the handoff plan describe the same marker contract. No existing reader changes.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | The owner's [2] promises a roadmap item that no answer step creates | Inconsistent | `skills/dev-cycle/SKILL.md:979-980`, `:1155-1156` | Medium |
| F2 | A ready brief at DISPATCHED 4 matches both the merge entry and the cap entry | Minor | `skills/dev-cycle/SKILL.md:1010-1011`, `:1574-1577` | Medium |
| F3 | A refusal on the same tip hides a failed claim from the loop | Informational | `skills/dev-cycle/SKILL.md:1566-1567` | Medium |

### Overall Assessment

The change is consistent with the existing contracts and breaks no consumer. Apart from the known items, every outcome of the stop reaches one workable result at DISPATCHED 1 and 4, and a restart keeps it. The exception is the owner's [2], whose promised follow-up has no step (F1). The ready-body outcomes also resolve to one result, except that a literal reading of the cap bullet adds a second owner question at DISPATCHED 4 (F2). F1 and F2 are each a one-clause fix in place. F3 is optional.

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a critique in the api-consistency-reviewer skill's format, returned whole in your final message."
- **Answered:** every outcome of a `brief looks wrong:` stop and of a ready body naming a wrong criterion, at DISPATCHED 1 and 4, under review and self-merge, with the owner's later answers and a restart. The marker, brief-field and outcome-vocabulary contracts were checked against their readers.
- **Out of scope:** the four known items in p2-known.md, the deferred C9, security, performance, the choice of design, and any hostile loop. I did not run the gate or the tests.
- **Escalate:** nothing needs the owner. F2's looseness partly predates this branch, so the author may fix it here or name it for the dev cycle.
