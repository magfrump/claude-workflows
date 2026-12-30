Commit: 28a5b286

# API Consistency Review — fix/later-no-stops-build, second pass

**Scope:** `git diff main...HEAD`. The surface is the instruction contract in `skills/dev-cycle/SKILL.md` steps 7, 8, 10 and the final message, read against `scripts/questions.sh`, `scripts/lib/dev-cycle-read.sh` and the pinned tests.
**Date:** 2026-12-29
**Based on:** `fcsum.md` and `fc2.md` (Stage 1 at 28a5b286), and the first-pass API review and rubric. I read `check_answer`'s code; I ran no tests and no `--check-answer` cases.

**Result:** nothing Breaking. Two Inconsistent, three Minor, one Informational. The first pass's six API findings are fixed in the text. What remains is mostly in the wording the fixes added.

## Baseline Conventions

- **`--check-answer`** prints `keep`, `drop`, `done`, `open`, `unrecognized` or `skip Q-NNN: WHY`. It compares only answers-file lines that can belong to the entry (by date, and by reach for ranges).
- **`Applied:` items** are `Q-NNN=ACTION`. The brief's line carries one of `go`, `hold` and `drop` at a time.
- **`10.` labels** are `LABEL: STEM`, with an optional parenthesis. No script parses them (fact-check Claim 22).
- **Slugs** take "one more than the highest for that brief in either questions file".
- **Merge entries** have named lines. A fact the owner must weigh goes on `**Open points:**`.
- **Shared rules** stand once in bold and are pointed to with "(above)" or "(step N)".

### Name-Pattern Audit

| New or changed name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| **The go check** | named rule | **The owner's go**, **Spend**, **Open points** | `skills/dev-cycle/SKILL.md` steps 7, 8 | Consistent; all four users point to it |
| a **no** | defined term | `drop`, "text that withholds the go" | `skills/dev-cycle/SKILL.md:1210-1215` | Defined once; its limits in time are loose (Findings 1, 3) |
| `held: STEM (no)` | `10.` label | `held: STEM`, `awaiting go: STEM` | `skills/dev-cycle/SKILL.md` step 10 on main | Consistent; the order gives one label per state |
| `answer not read: STEM (WHY)` | `10.` label | "an answer not read (WHY names which)" | `scripts/build-loop.sh:611-612` | Consistent with the script's own phrase |
| `reapprove-N-STEM`, N one more than the highest | slug number | `blocked-STEM-N`, `stopped-STEM-N` | `skills/dev-cycle/SKILL.md:1141-1142` | Consistent numbering; N before STEM was there already |
| "the briefs on hold (a `hold` item)" | final-message list | "those the owner holds (a `hold` item)" | `skills/dev-cycle/SKILL.md` step 8 | Consistent |
| `Q-NNN=go`, `=hold`, `=drop` | `Applied:` items | the same | `skills/dev-cycle/SKILL.md:1240-1242` | Unchanged |
| FP-228 | library ID | FP-225 to FP-227 | `docs/failure-patterns.md` | Consistent |

## Findings

#### 1. The order rule cannot place a no given in session, so the entry's own [1] may never clear it

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:929-930,932,937-939`, against `:1221-1223`
**Move:** 3, consumer contract
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> [2] or words that say to stop, not to start or not to merge, in any of those lines or in session, landed or not.

> The commits on main show which came first; if they do not, the no stands and the final message asks.

> starts nothing and gets no `Applied:` item: the entry stays as it is (one given in session is not written)

Words that say stop, given in session, now count as a no, but they are never written down. No commit on main can therefore show when they came. The route:
1. The owner says "don't merge that yet" in session.
2. The review branch finishes, and its merge entry names that no.
3. The owner answers the entry [1].
4. The commits do not show the order, so "the no stands" and the approved merge is held again.

This contradicts "that entry's [1] answers any earlier one". The same gap leaves an earlier in-session [2] or words literally in force after a later in-session [1]. A sensible reader would get this right, but the text says otherwise.

**Recommendation:** Two short changes:
- After "landed or not", add "unless the owner took it back later".
- Replace the last sentence with: "The commits on main, the session, or a merge entry that names the no show which came first; if none does, the no stands and the final message asks."

#### 2. A `drop` has two actions once a merge entry is answered [1] (Claim 5)

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:931,937-939,1214-1216`
**Move:** 7, asymmetry
**Confidence:** High that the sentences conflict; Low that it is met often
**Legibility-target:** for-author

**Evidence:**
> A `drop` closes the brief (below)

> approved merge is held only by a no given after its merge entry was filed: that entry's [1] answers any earlier one.

> `drop` closes the brief as step 6's check does, replacing a `go` item, even after a run started

Fact-check Claim 5 gives the route. From the contract side, the merge entry's [1] should win: the entry named the no, so the [1] is the later and better-informed answer. That is also what acceptance criterion 3 says. The risk decision is security-reviewer's.

**Recommendation:** Replace "An approved merge is held only by a no given after its merge entry was filed" with: "Once a merge entry is answered [1], only a no given after it was filed counts, a `drop` included". Update the pinned phrase in the new test. The research doc's row for a later no should add "a plain `drop` closes the brief instead".

#### 3. The go check reads lines the answer rule says are not for this entry (answers the escalation on Claim 6)

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:927-929`, against step 7's answer rules (`:1166-1168` and the range rule after it); `scripts/lib/dev-cycle-read.sh`, `check_answer`
**Move:** 3, consumer contract
**Confidence:** High on the mismatch; Low on how often it is met
**Legibility-target:** for-author

**Evidence:**
> read on main each entry's own answer lines and the answers files' lines that name or span its ID

> mode 100644, added on or after the entry's `Opened:` date; any other file there is not read

> `[[ "$c" < "$opened" ]] && continue`

**Answer to the escalation:** yes, step 7 now holds two rules for which file lines belong to an entry, and it should hold one. There are two mismatches:
- **Date.** An old file's line for a reused ID reads as a no in the go check, while the script passes over it.
- **Range reach.** "Span its ID" takes in a range line written before the entry existed. The answer rule says such an entry "is answered only by a line of its own".

Both fail closed, for one brief. The cost is a brief held on a line about another question, and an owner asked to change that line.

**Do not use the fact-check's wording, "dated on or after its `Opened:`".** For an answered entry, the script also compares an older file that was *changed* since. If the owner adds "Q-NNN: no, stop" to such a file, the script still prints `keep`, so only the go check can catch it. A window on the added date alone would lose that no.

**Recommendation:** After "span its ID", add: "(in a file added or changed on or after its `Opened:` date; a range line only if the entry was on main when it was written)". The date half matters more; the range half can go if length matters.

#### 4. "Names that no" gives no place in the merge entry

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:932`, against `:978-990`, `:1080-1086` and `:1345`
**Move:** 7, asymmetry
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> no merge entry is filed either, and one filed after any other no names that no.

> review, its `**Open points:**` line naming the surprise.

> WHAT names each point below that holds for TIP

Every other fact the owner must weigh in a merge entry has a named line. A substantial surprise and an unmet criterion both go on `**Open points:**`. The no has none, and the list under **Open points** does not include it, so a cycle filling the entry from the review bullet can miss it. That matters because the entry's [1] overrides that no.

**Recommendation:** "and one filed after any other no names it on its `**Open points:**` line".

#### 5. A no is quoted in the final message but not in the record

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:932-934,936`, against the `skip` rule after the answers paragraph and the `7.` template at `:1539`
**Move:** 4, error consistency
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> The final message quotes any other no with its PATH:LINE, names the finished branch it holds

> A `skip`: the record and the final message.

Neighbouring outcomes that stop a merge go to the record as well ("recorded, named in the final message, and tried again next iteration"). Step 10's `held: STEM (no)` covers runs, but a merge held by a no has only the template's generic "what was done". The override-log row for A2 is to be revisited "when a cycle record shows a merge or a run after a no", which needs the no in the record.

**Recommendation:** "The `7.` line and the final message quote any other no …".

#### 6. Five sentences the fixes rely on have no test

**Severity:** Informational
**Location:** `test/scripts/build-loop-orchestrator.bats:1929-1954`
**Move:** 3, test drift
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** each phrase below is in the skill once and in the test file zero times (literal search):
> no merge entry is filed either

> names that no

> if they do not, the no stands

> keeps that entry

> on a hold, else

The last one means the plain `held: STEM` label can be lost with the tests still green.

**Recommendation:** Pin whichever of these survive the edits for Findings 1, 2 and 4. The merge-entry sentence and the label's tail are the most useful two.

## What Looks Good

- The `10.` labels now have an order, and a `skip` that names a `drop` fits only `held: STEM (no)`. Verified by the fact-check (Claim 3).
- All four users of the go check point to it, the review bullet included. Verified (Claim 12).
- The `reapprove-` numbering matches `blocked-` and `stopped-`, and its slug still reads as `build go` in `scripts/questions.sh`. Verified (Claims 20, 21).
- No script parses the `Applied:` words or the labels, so no script consumer breaks. Verified (Claim 22).
- "Only the newest … gives the go; the go check reads the older ones too" settles the first pass's Finding 4, and "one read from an older entry keeps that entry's ID" fills its `Applied:` gap.
- "Answer not read" is the phrase `scripts/build-loop.sh:611` already uses for an answer that does not count. `route: code-fact-check`
- The replacement text for `docs/dev-cycle.md` (research doc, item 1) states the same change-an-answer rule as step 7. Verified (Claim 11).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Order rule cannot place a no given in session | Inconsistent | `skills/dev-cycle/SKILL.md:929-930,937-939` | Medium |
| 2 | `drop` has two actions after an approved merge entry | Inconsistent | `skills/dev-cycle/SKILL.md:931,937-939,1214` | High / Low |
| 3 | Go check has no date window or range reach | Minor | `skills/dev-cycle/SKILL.md:927-929` | High / Low |
| 4 | "Names that no" has no place in the merge entry | Minor | `skills/dev-cycle/SKILL.md:932` | High |
| 5 | A no is not put in the record | Minor | `skills/dev-cycle/SKILL.md:932-936` | Medium |
| 6 | Five new sentences unpinned | Informational | `test/scripts/build-loop-orchestrator.bats:1929-1954` | High |

## Overall Assessment

The branch fits the skill's conventions, and its terms, labels, slugs and `Applied:` items now agree across the steps, the final message, both scripts and the tests. The remaining faults are in the go check paragraph's last bullet and its definition of a no: they do not say clearly when a no stops counting. All fail closed except Finding 2, where the text allows either action. Findings 1 to 5 can be fixed inside that one paragraph with a few words each.

## Goal-Alignment Note

- **Success criterion:** "an API-consistency review in the skill's format, starting with a `Commit: <HEAD short SHA>` line, returned as your final message."
- **Answered:**
  - Claim 6: confirmed as two rules for one question, with wording that avoids losing a no added to an older file (Finding 3).
  - The first pass's API findings 1 to 6 were re-read at HEAD, and all are fixed.
  - Terms, labels, slugs and `Applied:` items were compared across all the surfaces named in the task.
- **Out of scope:** changes to the gate scripts, the prose's length, and running the test suite.
- **Escalate:**
  - To security-reviewer: Finding 2 (Claim 5). I recommend that the merge entry's [1] wins; the risk call is theirs.
  - To the orchestrator: Findings 2 and 3 are the same defects as Claims 5 and 6, so merge the rows. Findings 1 and 2 edit the same bullet, so fix them together.
- **Decisions I made:**
  - I rated Finding 1 Inconsistent because it contradicts the paragraph's own rule on a plausible route, though it fails closed.
  - I rated Finding 3 Minor because it needs a reused ID or a range written before the entry, and it holds only one brief.
  - The script behaviour in Finding 3 for an older file changed later comes from reading `check_answer`, not from a run.
