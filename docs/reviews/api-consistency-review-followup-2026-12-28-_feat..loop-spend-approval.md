Commit: 5ab545de

# API Consistency Review: feat/loop-spend-approval, follow-up

**Scope:** `git diff c4baf0bd..HEAD` (three commits), read against the rest of the branch
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-followup-2026-12-28-_feat..loop-spend-approval.md` (0 Incorrect)

Known and not filed again: a [3] in an answers file needs that line changed before a later [1] counts; `docs/dev-cycle.md`'s queue text does not name held briefs.

The findings rest on reading the instruction text. One scratch-repo probe ran (three `--cycle-diff` calls, one `--check-answer`); it is quoted as "probe" below.

### Baseline Conventions

- **Entry slugs** are `KIND-STEM-SUFFIX`, and rules find an entry by its heading's kind.
- **Options** are read by position: [1] `keep`, [2] `drop`, [3] `done`.
- **`Applied:`** holds one `Q-NNN=ACTION` item per ID acted on.
- **Session answers** are written as `Q-NNN: [N]` in the entry and landed with `--answered`; file answers close the entry with `--file-answered`.
- **An OPEN `you: judgment` entry** means that the owner has not answered.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `reapprove-N-STEM` | entry slug | `approve-STEM`, `stopped-STEM-N`, `capped-STEM-N` | `skills/dev-cycle/SKILL.md` steps 7, 8, 10 | N comes before STEM where siblings put it last. No reader parses it, and a leading N cannot be confused with a STEM that ends in `-2`. No finding on the name; its coverage is Finding 3 |
| `[3] hold` | option | `[3] changes needed`, `[3] review` | same | Consistent with the reader's `done` position |
| `Q-NNN=hold` | `Applied:` item | `go`, `drop`, `redispatch`, `noted` | `skills/dev-cycle/SKILL.md:1207-1210` | Name consistent; its removal is not stated (Finding 1) |
| `held: STEM` | record text | `awaiting go: STEM` | `skills/dev-cycle/SKILL.md:1614` | Consistent |
| `"held"` | final-message label | `"go, in session"`, `"dropped next iteration"` | `skills/dev-cycle/SKILL.md:1693` | Consistent |

### Findings

#### 1. Nothing takes the `hold` item off when a go comes, though the queue and the final message read its presence

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1177`, with `:1186-1187`, `:1207`, `:1224`, `:1693`
**Move:** 7 (asymmetry)
**Confidence:** High on the text, Medium on how often a session gets it wrong
**Legibility-target:** for-author

**Evidence** (verbatim, parts of longer sentences read whole):
- hold: "item `Q-NNN=hold`, in / place of a `go` one"
- drop: "replacing a `go` item"
- go: "`keep` is the go, item `Q-NNN=go`" (nothing about a `hold` item)
- general rule: "Add each ID acted on to the brief's `Applied:` line as `Q-NNN=ACTION`"
- queue: "less those the owner holds (a `hold` item)"

Hold and drop each say what they replace; go does not. Following the general rule, a session adds `Q-130=go` beside `Q-130=hold`. The same happens across two entries: a hold given during a run (`Q-130=hold`), then a surprise whose `reapprove-` entry gets a go (`Q-131=go`). The gate accepts a line with both items (probe: `ok`). Step 10 still starts the brief, because it looks at the newest entry's go. But step 8 leaves the running brief out of the queue, so with one slot it writes and asks about one more brief, and the final message lists the running brief as held with "[1] starts it". A held brief whose run finishes and waits on its merge entry gets the same wrong line. The new test's comment states the intended rule ("the go then takes its place"); the skill does not. No loop starts without a go.

**Recommendation:** In step 7 write "`keep` is the go, item `Q-NNN=go`, in place of any `hold` item on the line, an older entry's included". In the final message, limit "[1] starts it" to held briefs with no loop running and no merge entry open.

#### 2. A session hold leaves its entry OPEN, so two holds can set off watch Q-498's condition 3

**Severity:** Inconsistent
**Location:** `docs/working/watching.md:416`, with `skills/dev-cycle/SKILL.md:1188`
**Move:** 3 (consumer contract)
**Confidence:** High on the text, Medium on when it fires
**Legibility-target:** for-author

**Evidence** (verbatim):
- watch: "two or more entries of `git show C:docs/working/questions.md` are `you: judgment`, OPEN, and opened before at least four cycle days"
- skill: "An `OPEN` entry stays so, a hold given in session being written only as the item"

Until now OPEN meant unanswered, and condition 3 counts OPEN entries as the sign that asks are not being read. A hold is an answer, and the owner expects to use it for work that waits. Two briefs held in session for four cycle days meet the condition and file a research item about too many asks, although the owner answered both. This diff extends condition 4's exclusion to `reapprove-`, but condition 3 has none. The weekly digest's "one line per `you:` entry open 21 days or more, with a proposed fate" also picks up held entries.

**Recommendation:** Add to condition 3: "leave out an entry whose brief's `Applied:` line at C holds its `Q-NNN=hold`". Or resolve it through Finding 4 by closing a held entry with `[3]`, which removes the cause.

#### 3. Four rules for the go name only `approve-STEM`, not `reapprove-`

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1539-1545`, `:1693`, `:1708`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence** (verbatim):
- step 9: "A merge or `approve-STEM` entry's answer / counts only when the user's own message names its ID and an option"
- step 9: "nor answers a [4] or an `approve-STEM` entry, whose own ID each go names"
- final message: "an `approve-STEM` entry's [1] "go, in session""
- Wait: "an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next), one wakeup"

Rules find entries by heading, and steps 7 and 10 name `reapprove-` explicitly, so its absence elsewhere can be read as meant. Read that way, a "yes" in session could count as the go for a second spend, and a [2] on a `reapprove-` entry sets no wakeup: the `/loop` ends with the drop not acted on until the owner restarts it. A careful session will probably carry the rules over from step 7's parenthesis.

**Recommendation:** One sentence in step 8, after "with the same options": "every rule here for an `approve-STEM` entry holds for it too". No other line then needs a change.

#### 4. Step 7 and the general answer rules disagree on how a [3] is written

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1188`, with the file-close rule in step 7 and step 9's "Write each as"
**Move:** 7 (asymmetry)
**Confidence:** High on the text; the effect is small
**Legibility-target:** for-author

**Evidence** (verbatim):
- hold: "An `OPEN` entry stays so, a hold given in session being written only as the item"
- file rule: "When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:` / line below, close the entry in WT"
- step 9: "Write each as `Q-NNN: [N]`, N the number of that option in the entry's table"

For a file [3], one rule closes the entry and the other keeps it OPEN. For a session [3], step 9 writes the answer line and step 7 forbids it. Both forms land and neither strands the brief: the probe took the item alone with `--answered` (`ok`), and took an archived `[3]` changed to `[1]` (`ok`, then `keep Q-130`). So a session loses only time, but the same answer leaves two different states, and only the OPEN one causes Finding 2.

**Recommendation:** Use the general form for both: a [3] is written and closes the entry as any answer does, and a later [1] replaces the line. If OPEN is kept on purpose, limit the sentence to session holds and add "but for a hold (step 7)" at step 9.

#### 5. A surprise in what a loop reports has no stated effect on finished or blocked work

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1299-1305`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence** (verbatim): "unless a rewrite, or what a loop reports, is a substantial / surprise" and "no further run starts before its own go"

The rule stops runs only. Step 7's wrong-brief rewrite points to it; the ready, blocked and stopped bullets do not.
- **Ready, self-merge:** step 7 merges before step 8 is read. The surprise lands, and a `reapprove-` entry would then ask about a closed brief. The `Paths:` list limits this, but not a change in what the owner gets.
- **Blocked or stopped:** the owner gets two entries on one matter, and answering only the `blocked-` one starts nothing. The record then reads `awaiting go: STEM`, so this is a delay and not a dead end.

**Recommendation:** Say that the `reapprove-` entry is for a brief that would run again. For a ready self-merge brief with such a surprise, choose one: file a merge entry as for review, or merge and name it. For a blocked or stopped loop, let its own entry's question carry the surprise in place of a second entry.

#### 6. "Nothing ranked above them" has no rank to read once a brief is in flight

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1693`
**Move:** 8 (nullability: a value that may be absent)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence** (verbatim): "the held briefs in roadmap order, each with its ID and "[1] starts it", saying when nothing ranked above them is waiting"

Step 8 moves a briefed item to In flight, which has no ranking rule; only Next is "ranked", and an item leaves it when briefed. So a later session cannot tell whether a waiting Now or Next item outranks the held one. This sentence is what tells the owner that a held brief is worth approving now, which is the purpose they gave for the hold.

**Recommendation:** Use a test the files can answer: "saying when no other brief awaits its go and no Now or Next item is ready".

### What Looks Good

- **No start without a go.** Hold before a run, hold during one, hold after a recorded [1], a file [3] and a `reapprove-` entry were each followed from step 7 to the Wait paragraph. Step 10's condition covers all of them.
- **A held brief is not stranded.** It stays in the glob, in step 7's reads and in the final message, and a [1] works from OPEN, ANSWERED and archived entries.
- **The one slot is freed in the same iteration.** Step 7 sets the item before step 8 counts, so the next work is offered at once.
- **The loop still ends cleanly.** With only held or unanswered briefs, the Wait paragraph stops the `/loop`, as for any wait on the owner.
- **A held fix brief does not block others.** Step 10 passes over it, and the Wait paragraph restarts at once only for one "that has its go".
- **A send-back survives a hold.** Its `redispatch` item stays, so step 10 takes it after the later go.
- Decision row 99 matches the skill, and no script reads `Applied:` actions.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | A go does not say it replaces the `hold` item | Inconsistent | `skills/dev-cycle/SKILL.md:1177` | High / Medium |
| 2 | Held entries stay OPEN and can set off watch Q-498 | Inconsistent | `docs/working/watching.md:416` | High / Medium |
| 3 | Four go rules do not name `reapprove-` | Minor | `skills/dev-cycle/SKILL.md:1539` | Medium |
| 4 | Two rules on how a [3] is written | Minor | `skills/dev-cycle/SKILL.md:1188` | High |
| 5 | A loop's surprise has no route for ready or blocked work | Minor | `skills/dev-cycle/SKILL.md:1299` | Medium |
| 6 | "Ranked above" cannot be read for an in-flight brief | Informational | `skills/dev-cycle/SKILL.md:1693` | Medium |

### Overall Assessment

The hold and the second ask fit the existing vocabulary, and nothing in the diff breaks a script or an existing record. A cold orchestrator reaches no dead end, and no path starts a loop without an explicit go if `reapprove-` is read as covered by the `approve-STEM` rules (Finding 3). Finding 1 is worth fixing before the merge: left as is, the queue count and the final message can be wrong after the normal hold-then-go sequence. Closing a held entry with its [3] settles Findings 2 and 4 together. All six are wording changes in place.

## Goal-Alignment Note

- **Success criterion (restated):** the report, structured per the skill, saved at this path with `Commit: 5ab545de` first.
- **Answered:** whether hold, a later go and the `reapprove-` entry can be followed through steps 7 to 10, the final message and the Wait paragraph. Yes, with no dead end; two contradictions (Findings 1 and 4) and two gaps (3 and 5).
- **Out of scope:** commits before c4baf0bd, the two known items, whether the new test fails when its wording is removed (the fact-check ran that), and the slot and tag test changes beyond reading them.
- **Escalate:** Finding 5's ready case is a choice about the owner's rule: whether surprising finished work may self-merge.
