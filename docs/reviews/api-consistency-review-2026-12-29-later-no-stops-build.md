Commit: bd967e03

# API Consistency Review — fix/later-no-stops-build

**Scope:** `git diff main...HEAD` (4 files). The public surface is the instruction contract in `skills/dev-cycle/SKILL.md` steps 7, 8, 10 and the final message, read against `scripts/lib/dev-cycle-read.sh`, `scripts/questions.sh` and the pinned tests.
**Date:** 2026-12-29
**Based on:** `fcsum.md` and `fc1.md` (Stage 1 fact-check at bd967e03). Behavior they observed is cited, not re-run. I ran no tests.

## Baseline Conventions

- **`--check-answer` words.** It prints `keep`, `drop`, `done`, `open`, `unrecognized` or `skip Q-NNN: WHY`. WHY is free text. It usually uses the option words (`reads keep but P:L reads drop`), but one branch quotes the recorded line instead (`records "Q-1: [2] (from F:1)"`).
- **`Applied:` items.** The shape is `Q-NNN=ACTION`, one of `go`, `hold`, `drop` at a time for the go question. Only the cycle reads these. I found no `Applied` parser in `build-loop.sh`, `dev-cycle.sh` or the lib.
- **`10.` line labels.** The shape is `LABEL: STEM`, written for the next iteration and for people. No script parses the labels.
- **Slugs.** They are lower-case and hyphenated, numbered "one more than the highest for that brief in either questions file" (`blocked-STEM-N`, `stopped-STEM-N`).
- **"Held", before this branch.** For a go question it meant the owner's [3], a `hold` item. Such a brief leaves the queue and is offered again.
- **Shared rules.** A rule stands once in bold and is pointed to with "(above)", "(below)" or "(step N)".

### Name-Pattern Audit

| New or changed name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| **The go check** | named rule | **The owner's go**, **Auto send-back**, **Spend** | `skills/dev-cycle/SKILL.md:886,904,1316` | Consistent |
| a **no** | defined term | `drop`, "[2] drop", "text that withholds the go" | `skills/dev-cycle/SKILL.md:1210-1215` | New term, defined once; the definition misses some reader output (Finding 2) |
| `answer not read: STEM (WHY)` | `10.` label | `awaiting go: STEM`, `held: STEM`, `health check not run: REASON` | `skills/dev-cycle/SKILL.md:1654,1712` | Name fits; its condition overlaps `held:` (Finding 1) |
| `held: STEM` (a hold or a no) | `10.` label, widened | `hold` item, "the held briefs" | `skills/dev-cycle/SKILL.md:1256,1734`; `docs/dev-cycle.md:43-47` | Inconsistent: one word now has two next actions (Finding 5) |
| `reapprove-N-STEM`, N one more than the highest | slug number | `blocked-STEM-N`, `stopped-STEM-N` | `skills/dev-cycle/SKILL.md:1140-1141` | Consistent numbering; the infix N was there before |
| "make the go check (above)" | pointer | "(above)", "(step 7)" | `skills/dev-cycle/SKILL.md` | Consistent; one user of the rule has no pointer (Finding 3) |
| FP-228 | library ID | FP-225 to FP-227 | `docs/failure-patterns.md` | Consistent |

## Findings

#### 1. `held:` and `answer not read:` both fit the commonest "no" (answers Claim 17)

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1653-1655`; pinned at `test/scripts/build-loop-orchestrator.bats:1948`
**Move:** 4, error consistency
**Confidence:** High
**Legibility-target:** for-author
Precedent: one label per not-started state, used in `skills/dev-cycle/SKILL.md` step 10 on main (`awaiting go: STEM`, or `held: STEM`)

**Evidence:**
> `awaiting go: STEM`, `held: STEM` (a hold or a no) or, on a `skip`, `answer not read: STEM (WHY)`,

> A **no** is a `drop`, a `skip` that names a `drop`, a [2] given in session, landed

Claim 17 is confirmed. There are two overlaps:
- **A `skip` that names a `drop`.** It is a no, so `held:`. It is also a `skip`, so `answer not read:`. This is what a [2] written in a file after a go prints, the main case this branch handles.
- **A `hold` item with a disagreeing file.** The brief is on hold, so `held:`, and the answer prints `skip`, so `answer not read:`. The research doc's row "Hold in session, then go in a file" expects `answer not read`, but the skill does not say which wins.

No run starts either way, so the harm is to the record. "Answer not read" on a no that was read tells the next iteration and the owner the wrong thing.

**Recommendation:** Give an order: "`held: STEM` on a no; on any other `skip`, `answer not read: STEM (WHY)`, WHY the `skip` line's reason; `held: STEM` on a hold; else `awaiting go: STEM`". Update the pinned phrase at test line 1948.

#### 2. "A `skip` that names a `drop`" does not cover every way the reader reports a recorded [2]

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:929-930,934`; reader at `scripts/lib/dev-cycle-read.sh` (`check_answer`, the closing-line branch)
**Move:** 3, consumer contract
**Confidence:** High on the mismatch; Medium on how often it is met
**Legibility-target:** for-author

**Evidence:**
> `skip $a: its entry in $where records \"$rec\", but no line of that answers file on the default branch reads that option for $a now`

> On a `done` (a [3] given in session too) or any other `skip`, no run starts, but a merge goes ahead

This is the contract side of Claim 3. The skill keys on the word `drop`, but the reader does not always print it. The fact-check observed three cases with a recorded [2]:
- The closing line's file line is gone. The `skip` shows `[2]`, not `drop`.
- An answers file is malformed. The `skip` names only that file.
- `questions.md` has an unclosed fence. The `skip` names only that.

The go check reads "the answers files' own lines", never the entry's own answer line. In all three cases the literal text lets a merge go ahead over a recorded [2].

**Recommendation:** Add the entry to the definition: "a [2] given in session, landed or not, or recorded in the entry". That is the report's original wording, and it needs no script change. A malformed file with no recorded [2] would still stop no merge, so S1 holds. I leave the severity of the merge itself to security-reviewer.

#### 3. The bullet that files merge entries has no pointer to the go check

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:926-927,931-932` against the "**ready**, review" bullet (from about `:976`)
**Move:** 7, asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> Make this check with each iteration's answers (below), before each merge,
> and again before each run (step 10)

> A `drop` closes the brief (below); after it, or a [2] in session,
> no merge entry is filed either.

> - **ready**, review: `--check BRIEF --expect TIP`. On `ok`, one merge entry, heading

The self-merge bullet, the approved-merge bullet and step 10 each point to the check. The bullet that files a merge entry does not, and the timing list leaves that moment out. "Then answers" comes later in the step. Read in order, a review brief's merge entry is filed before its `drop` is seen, so the owner is asked to merge work they just dropped. This agrees with Claim 5.

**Recommendation:** Change the list to "before each merge or merge entry", and add "after the go check (above)" to the review bullet.

#### 4. "Only the newest" stands against "older ones too", and the `Applied:` ID for an older no is not given (answers Claim 14)

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1205-1206`, also `:1155`, against `:927` and `:936`; pinned at `test/scripts/build-loop-orchestrator.bats:1966`
**Move:** 7, asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> An `approve-STEM` entry (step 8; of a brief's several, only the newest, a `reapprove-` one
> included), read every iteration until its brief closes

> run `--check-answer` on every such entry of the brief, older ones too

> An older entry's no, `done` or `skip` (never its go) counts as the newest's

Claim 14 is confirmed as a wording conflict. The two rules can be reconciled: only the newest gives the go, and any of them can take it away. A reader who starts at the bullet will not see that.

There is also a gap. When an older entry reads `drop` or `done`, the text does not say whose ID goes in `Q-NNN=drop` or `Q-NNN=hold`. In-session answers have a rule ("taken as given on the newest"); answers-file ones do not. It matters because step 7 closes an entry from a file only when "the ID goes on an `Applied:` line".

**Recommendation:** Write "of a brief's several, only the newest gives the go; the go check reads the older ones too". Add that the item for an older entry's answer carries the ID of the entry that holds it. Update the pinned quote.

#### 5. "Held" now covers both a [3] and a no, and the final message has two "held" lists

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1654,1732,1734`
**Move:** 2, naming against the grain
**Confidence:** Medium
**Legibility-target:** for-author
Precedent: "held" for a go question means a `hold` item, used in `skills/dev-cycle/SKILL.md:1256` ("less those the owner holds (a `hold` item)") and `docs/dev-cycle.md:43-47`

**Evidence:**
> `held: STEM` (a hold or a no)

> each brief the go check held (step 7), its finished branch named and the answers quoted

> the held briefs in roadmap order, each with its ID and "[1], in session, starts it"

A next iteration that fills "the held briefs" from `held:` lines would list a brief the owner said no to, with "[1], in session, starts it". The two states also differ in the queue: a `hold` item frees the slot, while a no in words has no item and keeps it.

**Recommendation:** Say "the briefs on hold (a `hold` item) in roadmap order" in the final message. If the author prefers one meaning per label, use `held: STEM (no, PATH:LINE)` for a no. The first change alone is enough.

#### 6. "A later [1] is the go" lacks the "in session" that step 8 and the final message gained

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1217-1218` against `:1332` and `:1734`
**Move:** 7, asymmetry
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> A later [1] is the go.

> a later [1], given in session, starts it

A [1] put only in a file after a recorded [3] prints `skip` and starts nothing. The end of the same bullet says so, so no wrong action follows.

**Recommendation:** Add "given in session" if the bullet is edited for Finding 4.

## What Looks Good

- The `reapprove-` number now follows the `blocked-STEM-N` / `stopped-STEM-N` rule, in nearly the same words. `route: code-fact-check`
- The slug still matches its one script reader, `ask_class` in `scripts/questions.sh:965` (`reapprove-*` counts as `build go`), whatever N is. `route: code-fact-check`
- The `Applied:` vocabulary (`go`, `hold`, `drop`) is unchanged, and no script I searched parses it or the `10.` labels, so the label change breaks no script consumer. `route: code-fact-check`
- An approved merge held by a no reuses the existing route: retried next iteration, named in the final message, ID left off `Applied:`. `route: code-fact-check`
- The rule stands once, and three of its four users point to it.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | `held:` and `answer not read:` overlap | Inconsistent | `skills/dev-cycle/SKILL.md:1653-1655` | High |
| 2 | "names a `drop`" misses some recorded [2]s | Inconsistent | `skills/dev-cycle/SKILL.md:929-934` | High / Medium |
| 3 | No go-check pointer where merge entries are filed | Inconsistent | `skills/dev-cycle/SKILL.md:926-932`, review bullet | Medium |
| 4 | "Only the newest" against "older ones too"; `Applied:` ID not given | Minor | `skills/dev-cycle/SKILL.md:1205` | Medium |
| 5 | "Held" has two meanings | Minor | `skills/dev-cycle/SKILL.md:1654,1732,1734` | Medium |
| 6 | "A later [1]" lacks "in session" | Informational | `skills/dev-cycle/SKILL.md:1217` | High |

## Overall Assessment

The change fits the skill's conventions, and nothing breaks a script consumer. The faults are at the edges of the new terms: one state with two labels, a definition narrower than the reader's output, and one user of the rule with no pointer. All can be fixed with a few words in place. Findings 2 and 3 matter most, because read literally they allow a merge over a recorded [2], or a merge question on dropped work. Fixing 1 and 4 also means changing pinned test phrases.

## Goal-Alignment Note

- **Success criterion:** "an API-consistency review in the skill's format, starting with a `Commit: <HEAD short SHA>` line, returned as your final message."
- **Answered:**
  - Claim 17: confirmed and extended with a second overlap (Finding 1).
  - Claim 14: confirmed as a wording conflict that can be reconciled, plus the missing `Applied:` ID rule (Finding 4).
  - Terms, labels, slugs and `Applied:` items were compared across the steps, the final message, both scripts and the pinned tests.
- **Out of scope:** the gate scripts' own behavior, whether the prose could be shorter, and running the test suite.
- **Escalate:**
  - To security-reviewer: the merge consequence of Finding 2 (Claim 3), given S1.
  - To the orchestrator: Findings 2 and 3 overlap Claims 3 and 5, so merge the rows and do not count them twice.
- **Decisions I made:**
  - I rated Finding 1 Inconsistent and not Minor because it hits the branch's main case, though no action changes.
  - I treated the `10.` labels as public because later iterations and the owner read them.
