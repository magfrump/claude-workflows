# API Consistency Review: feat/loop-wrong-brief-stop

**Commit:** a0bbdf4a

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop: the marker contract, the brief's fields, and dev-cycle steps 6 to 10
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-2026-12-25-loop-wrong-brief-stop.md (its findings are not re-filed; F3 and F6 add to Claim 23b)
**Method:** read the prompt, `dispatch`, `steal`/`ended`, the script header and steps 6 to 10 in full. I ran no probes and rely on the fact-check's E1 for gate behaviour.

### Baseline Conventions

- **Marker:** three subjects. `stopped` takes a REASON of 1 to 120 characters. A body is read only through `--marker`.
- **Send-back:** one item per tip on `Applied:`, either `auto@TIP12=redispatch` (no owner) or `Q-NNN=redispatch` (an owner answer). Step 10 picks its extra prompt line from the kind of send-back.
- **Owner entries:** the slug is `KIND-STEM-N`. Options are answered by number and map to keep, drop and done. A stopped entry has exactly [1] re-dispatch and [2] drop.
- **Open points:** each point carries the option that acts on it. A bare [3] asks for every point marked [3].
- **Cap:** `Dispatched:` 4 is final. `dispatch` refuses, and step 10 files `capped-STEM-N`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `brief looks wrong:` | reserved REASON opening | free-text REASON; `stalled` (the cycle's own reason); `failure-pattern gaps` (matched refusal text) | `scripts/build-loop.sh:2494-2498`, `skills/dev-cycle/SKILL.md:884-913` | Consistent. A near-miss spelling falls back to the ordinary owner entry, so it fails safe |
| `auto@TIP12=redispatch` for a wrong brief | `Applied:` item | the auto send-back's identical item; `Q-NNN=redispatch` | `skills/dev-cycle/SKILL.md:880-889`, `:1163` | Consistent form, but the kind of send-back now comes only from the `7.` line (F1) |
| `Sent back for you: your stop at TIP was checked: FOUND...` | prompt line | `Sent back for you: the gate refused TIP: ...`; `Answered for you: ...` | `skills/dev-cycle/SKILL.md:1548-1560` | Consistent wording, overlapping condition (F1) |
| `Q-NNN ([1]: build the brief as written)` | answer gloss | `Q-NNN (its first ... line ... decides: ...)` | `skills/dev-cycle/SKILL.md:1552-1554` | Consistent |
| FOUND, HOW | placeholders | REFUSAL-LINE, REASON, WHAT | `skills/dev-cycle/SKILL.md:1555-1560` | Consistent |

No naming findings.

### Literal walk of steps 6 to 10

| Outcome | DISPATCHED 1 | DISPATCHED 4 | Restart between iterations |
|---|---|---|---|
| Does not hold | Clear: item added, `Sent back ... unchanged: build it` | Clear: `capped-` entry | Kept: item on the brief, FOUND on the `7.` line |
| Holds, work left | Clear: rewrite, item, `rewritten: read it again` | **Two bullets match** (F3) | Kept below the cap |
| Holds, none left | Clear: drop | Drop is clear in step 7; **step 10's cap bullet still matches** (F5) | Kept: `Status: dropped`, file under `closed/` |
| Holds, owner decision in doubt | Precedence known. After [1], **two prompt lines match** (F1). No answer means "rewrite it" (F2) | **[1] cannot run and leads to a second question** (F6) | `Asked: Q-NNN@TIP` keeps it, but a prose answer leaves the brief stranded (F2) |
| Ready, criterion wrong, review | Entry is clear. **A bare [3] asks for the criterion the check found wrong** (F4) | [3] starts no run, and the entry must say so (existing rule) | Kept: merge entry heading holds TIP |
| Ready, criterion wrong, self-merge | Merges and is recorded. **No rule when the criterion is an owner decision** (F7) | Same | Kept: once merged, it is on the record |

### Findings

#### F1. After the owner's [1], both prompt lines match, and the one written as the override drops the answer

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1554-1560`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High on the overlap, Medium that an orchestrator picks wrongly
**Legibility-target:** the orchestrator writing a re-dispatch prompt, and the loop reading it

**Evidence:**
> `and a wrong-brief stop's [1], given as "Q-NNN ([1]: build the brief as written)"; for an auto send-back, step 7's`

> `for a brief step 7 checked as looking wrong, it is "Sent back for`
> `you: your stop at TIP was checked: FOUND. The brief on the default branch is HOW."`

The owner-decision case is also "a brief step 7 checked as looking wrong". Read literally, the last clause replaces the `Answered for you` line. The loop is then told that its stop was checked and found true, and that the brief is "unchanged: build it". Nothing says that the owner decided this. That invites the same stop again and spends a dispatch. The second clause has the same problem: a wrong brief's item is also `auto@TIP12=redispatch`, which that clause names as the auto send-back's.

**Recommendation:** Choose by the item. `Q-NNN=redispatch` from a stopped entry gets `Answered for you`. `auto@TIP12=redispatch` gets one of the two `Sent back` lines, depending on whether the `7.` line holds a refusal or a checked claim.

#### F2. The owner entry has no option for "you are right, fix the brief", and that answer strands the brief

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:983-987`, with step 7's entry form, its answers list and its opening rule
**Move:** 3, 8
**Confidence:** High on the trace, Medium on how often it happens
**Legibility-target:** the owner answering, and the orchestrator applying the answer

**Evidence:**
> `entry below, quoting the decision with its PATH:LINE and saying what the check found; its`
> `[1] means build it as written. This is the only case that asks the owner.`

> `a stopped one's are **[1] re-dispatch** and **[2] drop**.`

> `the brief as step 6's check does; anything else goes to the record and the final message.`

The check has just found the brief's basis false, and work may be left. The natural owner answer is to change the decision and rewrite the brief. The entry offers only "build it anyway" or "drop it". An answer in prose reads `unrecognized` and is recorded as `Q-NNN=noted`. From then on the opening rule only reads answers for that TIP, and it re-dispatches only when the last item is `redispatch`. The brief stays open, is never dispatched and is never re-asked. The shared one-line question ("Brief STEM's build loop stopped; re-dispatch or drop?") also does not put the decision itself to the owner. Other stopped entries have the same gap, but here rewriting is this change's own normal outcome.

**Recommendation:** Smallest fix within the two-option form: say in [2]'s cell that dropping also returns the remaining work to the roadmap, on the corrected basis. Give this case its own one-line question that names the decision. If a third option is added instead, `done` needs a stated action for stopped entries in the answers list.

#### F3. At DISPATCHED 4 with work left, "rewrite" and "drop" both match

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:974-982`
**Move:** 3
**Confidence:** High
**Legibility-target:** the orchestrator choosing an outcome

**Evidence:**
> `- **It holds and work is left**: rewrite the brief in place, its file name, `Branch:`,`

> `- **It holds and no work is left**, or DISPATCHED is 4: drop the brief, closed as step 6's`

This overlap is separate from the known owner-case one, and putting the owner case first does not fix it. An orchestrator that takes the first match rewrites the brief and adds the item. Step 10 cannot dispatch at 4, so it files a `capped-` entry: a new owner question on a claim the cycle had already settled. The research doc intends a drop ("At 4 a claim that holds means a drop").

**Recommendation:** Make the rewrite bullet read "It holds, work is left and DISPATCHED is under 4".

#### F4. A bare [3] sends the loop back to meet a criterion the check confirmed is wrong

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:999-1003`, with the Open points list and its [3] rule (`:1027-1063`)
**Move:** 3
**Confidence:** High on the text, Medium on the effect
**Legibility-target:** the owner reading a merge entry, and the loop re-dispatched by [3]

**Evidence:**
> `brief's `**Open points:**` line (a departure, below) or under a self-merged one's `merged` line, where a claim`
> `that fails also makes the criterion agent work.`

> `- a departure from the brief, or a defect or a limit in how the merged result behaves ([3]),`

> `The [3] row says what a bare [3] asks for: every point marked [3], if it says nothing else; with`

Filing the criterion as "a departure" marks it [3] whether or not the loop's claim held. If the claim held, a bare [3] asks the loop to meet a criterion that both the loop and the cycle found false. The brief on main still states that criterion, so the likely result is the same ready body again and one dispatch spent. If the owner also wants another [3] point fixed, a bare [3] carries both requests.

**Recommendation:** Mark the point [3] only when the claim fails. When it holds, name it as accepted by [1] and leave it out of what a bare [3] asks for.

#### F5. Step 10's cap bullet still matches a brief step 7 has just dropped

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1566-1569`, with `:980-982`
**Move:** 3
**Confidence:** Medium
**Legibility-target:** the orchestrator running step 10

**Evidence:**
> `- A brief `--status` read with DISPATCHED 4 (the cap, D1) or more is never dispatched again: one`

The trigger is what `--status` read, and step 7 read it before the drop. Applied literally, a wrong brief dropped at 4 also gets a keep-or-drop entry after it is closed. The bullet was already loose, but this change adds the first drop that is caused by being at 4.

**Recommendation:** Add "still open and to be sent back" to the cap bullet, or "and no cap entry is filed" to the drop bullet.

#### F6. At DISPATCHED 4 the owner's [1] cannot run, and it produces a second question (adds to Claim 23b)

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:983-987`, `scripts/build-loop.sh` `dispatch`
**Move:** 3
**Confidence:** High
**Legibility-target:** the owner, and whoever fixes the precedence

**Evidence:**
> `elif [[ "${STATUS[dispatched]}" -ge "$DISPATCH_CAP" ]]; then x="it was dispatched ${STATUS[dispatched]} times, and the cap is $DISPATCH_CAP"`

If the precedence fix simply puts the owner case first, a [1] at 4 is recorded as `redispatch`. Step 10 then files a `capped-` entry for the same brief, so the owner is asked twice and the first answer had no effect.

**Recommendation:** State the case at 4 in the same edit. One consistent choice is to file the entry with [1] reading "keep it open, for work by hand", as the cap entry's [1] does. The other is to say that at 4 the drop applies even with an owner decision in doubt, and that the final message quotes that decision.

#### F7. An unmet criterion that carries out an owner decision has no rule, unlike its two neighbours

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:988-1003`
**Move:** 7
**Confidence:** Medium
**Legibility-target:** the orchestrator collecting a self-merge brief

**Evidence:**
> `instead, or also, name a criterion the loop left unmet as resting on something false: that is no pick:`

> `against the pick re-dispatches as `done`, before any merge or merge entry); else`

A pick that goes against an owner answer is re-dispatched before any merge. A whole brief that puts an owner decision in doubt is asked about. A single criterion that does the same is only checked. Under self-merge it then lands with the owner's criterion unmet, visible only under the `merged` line. "Check its claim the same way" covers the check, not what follows from it.

**Recommendation:** Add one clause. For example: a criterion that carries out an owner decision is named in the final message with its PATH:LINE, and if its claim fails it is re-dispatched before the merge, as a pick against an owner answer is. This adds no owner stop.

### What Looks Good

- The opening is identical in the prompt, the script comment and the skill, and a test pins it. Existing readers of `--status` and `--marker` need no change.
- Reusing `auto@TIP12=redispatch` keeps the once-per-tip rule and survives a restart with no new field.
- The ended loop's lock is taken at once, because the marker commit follows the dispatch tip. A send-back does not wait two hours.
- Keeping `Dispatched:` through a rewrite keeps the cap honest.
- Requiring FOUND on the `7.` line gives step 10 a durable source for its prompt text.
- A repeated stop after an owner's [1] is settled by "a doubt an owner answer already settles", so the owner is not asked again.
- Step 6, the `Applied:` paragraph, the final message, the script header and the handoff plan were all updated together.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Two prompt lines match after the owner's [1] | Inconsistent | `skills/dev-cycle/SKILL.md:1554-1560` | High / Medium |
| F2 | Owner entry has no "fix the brief" answer; prose strands the brief | Inconsistent | `skills/dev-cycle/SKILL.md:983-987` | High / Medium |
| F3 | Rewrite and drop both match at DISPATCHED 4 with work left | Inconsistent | `skills/dev-cycle/SKILL.md:974-982` | High |
| F4 | Bare [3] asks for a criterion found wrong | Inconsistent | `skills/dev-cycle/SKILL.md:999-1003` | High / Medium |
| F5 | Cap bullet matches a brief just dropped | Minor | `skills/dev-cycle/SKILL.md:1566-1569` | Medium |
| F6 | Owner's [1] at 4 cannot run and leads to a second question | Minor | `skills/dev-cycle/SKILL.md:983-987` | High |
| F7 | No rule for an unmet criterion that is an owner decision | Minor | `skills/dev-cycle/SKILL.md:988-1003` | Medium |

### Overall Assessment

The change fits the existing contracts and breaks no consumer: the marker form, the brief's fields and the entry slugs are all unchanged. The problems are in the prose conditions, where a new case overlaps an existing rule and nothing says which wins. Below the cap, "does not hold", "holds with work left" and "holds with none left" each reach one workable result when no owner decision is in doubt, and a restart keeps it. The owner case, DISPATCHED 4 with a claim that holds, and a bare [3] on a wrong criterion do not yet. All seven can be fixed in place with a clause or two each. F1, F3 and F6 belong in the same edit as the known precedence fix.

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a critique in the api-consistency-reviewer skill's format, returned whole in your final message."
- **Answered:** all the requested outcomes, each at DISPATCHED 1 and 4, under review and self-merge, with a later bare [3] and a restart between iterations. The marker, brief-field and vocabulary contracts were checked against their readers.
- **Out of scope:** the known precedence gap itself, the fact-check's other findings, security, performance, the choice of design, and any hostile loop. I did not run the gate or the tests.
- **Escalate:** F2 needs a design choice by the branch's author: keep two options with clearer cells, or add a third with a stated action. F6 needs a choice between asking and dropping at the cap. Neither needs the owner before the fix round.
