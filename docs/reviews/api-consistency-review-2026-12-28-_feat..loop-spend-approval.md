Commit: 2db38759

# API Consistency Review: feat/loop-spend-approval

**Scope:** confirming pass, whole branch diff `main...HEAD`, read against the vocabulary that scripts, records and the owner share
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-28-_feat..loop-spend-approval.md` (one Incorrect)

All findings here are static reading. Known from the fact-check and not filed again: a session answer does not override an answers-file line that reads another option; "starts in the same iteration" and "go, in session: started" ignore a busy slot.

### Pass 1 findings

| Pass 1 | Row | Now |
|---|---|---|
| 1. Unusable answer consumed | A4 | Fixed: no `Applied:` item, so it is read again (`skills/dev-cycle/SKILL.md:1178-1181`, `:1196`). The remaining gap is the fact-check's Incorrect. The fix brought Finding 3 below |
| 2. Final message block | A5 | Fixed: one block per kind, and step 9's batch rule says "of the kind that block listed". Labels exist for [1] and [2] |
| 3. Counts class | A7 | Deferred. The reason holds: the roadmap Idea exists and describes the gap correctly |
| 4. Brainstorm in an answers file | A6 | Fixed: "in session" only |
| 5. Existing branch, no go | A8 | Fixed in steps 8 and 10. The new wording also catches finished briefs (Finding 2) |
| 6. Neighbouring text | A10, C2 | The `absent` line, the `Asked:` rule and the guide are fixed. The template and digest heading are Won't-Fix |
| 7. Loop model in skill text | C3 | Deferred. The text now says that it applies in every repo |
| 8. Other repos get no notice | C4 | Decision row 99 now gives the scope. Onboarding is Deferred |

### Baseline Conventions

- **Entry slugs** are `KIND-STEM-SUFFIX`; once-only entries have a fixed slug and are never filed twice.
- **Options** are read by position: [1] keep, [2] drop, [3] done, else `unrecognized`.
- **`Applied:`** holds `Q-NNN=ACTION`. Step 7 never reads an ID on that line again. For every kind but the go, the action happens when the item is written, or in step 10 whatever the owner says next.
- **Records**: each numbered line has a template, and later steps read some of them.
- **An owner call** appears in the final message only beside the entry that asks it.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `approve-STEM` | entry slug | `merge-STEM-SHA12`, `stopped-STEM-N`, `build-loop-policy-unset` | `skills/dev-cycle/SKILL.md` steps 7 and 10 | Consistent |
| `[1] go`, `[2] drop` | option | `[1] merge` / `[2] drop`, `[1] keep` / `[2] drop` | same | Consistent |
| `Q-NNN=go` | `Applied:` item | `redispatch`, `merged`, `drop`, `noted` | `skills/dev-cycle/SKILL.md:1193-1195` | Name consistent; the only item whose act can come later and still be refused (Finding 1) |
| `STEM spent: …`, `Spent today: N tokens` | record text | `Nk tokens, M min` | step 9, reader-test line | Consistent |
| `awaiting go: STEM` | record text | `STEM dispatched N, not started (REASON)` | step 9, record template | Consistent |
| `go, in session: started`, `dropped next iteration` | final-message label | `merge approved in session: merges next iteration` | `skills/dev-cycle/SKILL.md:1668` | Consistent |

### Findings

#### 1. A [2] given after the go has landed, but before the loop starts, is never acted on

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1123`, with `:1586-1589` and `:1273`
**Move:** 3 (consumer contract), 9 (idempotency)
**Confidence:** High on the text, Medium on how often it happens
**Legibility-target:** for-author

Evidence (verbatim; parts of longer sentences, each read whole):
- `:1122-1123`: "one call with the IDs […] of every brief's `Asked:` items, merge entries and `approve-STEM` entry, less those on its `Applied:` line."
- `:1586-1589`: "a brief's first run (absent, or DISPATCHED 0) starts only when, on the default branch, its / `Applied:` line holds its `approve-STEM` entry's `Q-NNN=go` and `--check-answer Q-NNN` prints / `keep` […]; otherwise it is not started, and the `10.` line reads / `awaiting go: STEM`."
- `:1273`: "unless WT's questions files hold one with that slug, open or answered."

A go can land and then wait: the slot is busy, `--start` is refused and retried, or `--settings` stops printing `constraints ok`. If the owner then changes the answer to `[2]`, step 10 reads `drop` and rightly starts nothing. But step 7 skips the ID, because `Q-NNN=go` is on the `Applied:` line, so the brief is never closed. It stays open, holds its slot, and reads `awaiting go: STEM` every iteration although nothing is being asked. No second entry can be filed. In session, the owner has also been told "dropped next iteration". With one slot, the queue stops until someone sets the brief's status by hand.

This does not need an answers file, so the fix for the fact-check's Incorrect will not cover it.

**Recommendation:** In the approve bullet, say that the entry of a brief whose first run has not started is read even when its `=go` is on the `Applied:` line, and that a `drop` then replaces that item with `Q-NNN=drop` and closes the brief. Add the same exception at `:1123`.

#### 2. "No loop has run yet" also matches a hand-made branch that is already finished

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1273-1275`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (verbatim): "An open brief that no loop has / run yet (absent, or DISPATCHED 0 on a branch made by hand) and that has none gets one here too, / however full the queue."

DISPATCHED is only the brief's own `Dispatched: N` line, "or 0 without one" (`scripts/build-loop.sh:111-112`). It says nothing about whether work was done. The skill allows for a person starting a brief by hand (`:1671`, "whoever starts one by hand reads it first"). When that branch ends in `handoff: ready` under `review`, step 7 files its merge entry and step 8 files a go for the same finished work in the same iteration. The second question asks whether to start a loop that has nothing to do, and its "If you say no" line, that the brief keeps its slot, is false for a ready brief. Pass 1's fix for A8 brought this in. The case is rare and costs one needless question.

**Recommendation:** Limit the sentence to briefs step 7 read as `absent`, or as `working` with DISPATCHED 0. Step 10's rule can stay as it is only if a ready or blocked hand-run brief that is sent back gets its entry then; otherwise tie that rule to the same two states.

#### 3. "Lines under it" reads the entry's own question as the owner's note

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1174-1176`
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (verbatim): "Read the whole answer first: text after the option, and lines under it before the next / `Q-` line, are a note that changes the brief, so edit the brief to it in WT, within step 8's / rules."

Pass 1's fix for A2 dropped the words that told the two places apart ("the entry's, or PATH:LINE"). In an answers file the rule is right. In a questions file the recorded `Q-NNN: [1]` sits above the question, its options table and its closing lines, and none of those starts with `Q-`. Followed literally, the whole entry is a note, which the cycle cannot apply, so a plain committed `[1]` would start nothing. A sensible reader avoids this, but the same rule in the Final message (`:1666`) limits it to "an answers file whose file line has […] lines under it", so the two differ.

**Recommendation:** Say "and, in an answers file, the lines under it before the next `Q-` line".

#### 4. The `Applied:` exception is narrower than the bullet it points to

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1193-1196` against `:1178-1179`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim; excerpts):
- `:1178-1179`: "Any other answer, or a note you cannot apply, starts nothing and gets no / `Applied:` item"
- `:1196`: "An `approve-STEM` entry's `unrecognized` answer gets no item (above)."

A `[3]` reads `done`, not `unrecognized`, and an unusable note sits under a `keep`. The bullet covers both and the exception names neither. The general rule opens "Add each ID acted on", so nothing goes wrong if the reader decides that these were not acted on. This is a wording mismatch, not a dead end.

**Recommendation:** "An `approve-STEM` answer that starts nothing gets no item (above)."

#### 5. The brainstorm offer is an owner call with no entry, and the Final message does not list it

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:760-761` against `:1662`
**Move:** 7 (asymmetry)
**Confidence:** Low
**Legibility-target:** for-author

Evidence (verbatim; excerpts):
- `:760-761`: "Not asked: nothing runs; the `5.` line reads `not due`, naming each signal that holds, and the / final message then offers a brainstorm in one line."
- `:1662`: "It may list an owner call only beside the questions-file entry that asks it (step 8), never as the call's only record."

Whether to spend quota on a brainstorm is the owner's call by the Rules' own test (`:144`, "spend their time or quota"). A strict reader of the Final message would leave the offer out, or file an entry for it. The sentence also does not say whether the offer is made when no signal holds. The offer is harmless either way, since the `5.` line records the signals.

**Recommendation:** Say "when a signal holds, the final message offers a brainstorm in one line (an offer, not an owner call: it needs no entry)".

### What Looks Good

- The go is read from the default branch at two points, and the `Applied:` item and the answer must agree before a loop starts.
- A file go closes its entry through the existing `--file-answered` route, and an unusable one stays open, with no new gate rule.
- The batch rule and the final-message blocks now use the same unit, "the kind that block listed".
- A brief waiting for its go does not stop a later one that has it. The Wait paragraph covers a session [2], a fix brief with its go, and the state where everything waits on the owner.
- `docs/dev-cycle.md`, `guides/parallel-sessions.md`, `guides/harness-feedback.md`, decision row 99, the closed watch Q-497 and both roadmap edits describe the rule the same way as the skill.
- The stated reasons for the Acknowledged, Deferred and Won't-Fix rows that this review covers hold.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | A [2] after a landed go that has not started is never read | Inconsistent | `skills/dev-cycle/SKILL.md:1123`, `:1586` | High / Medium |
| 2 | A finished hand-made branch still gets a go question | Minor | `skills/dev-cycle/SKILL.md:1273` | Medium |
| 3 | "Lines under it" takes in the entry's own question | Minor | `skills/dev-cycle/SKILL.md:1174` | Medium |
| 4 | `Applied:` exception narrower than its bullet | Minor | `skills/dev-cycle/SKILL.md:1196` | High |
| 5 | Brainstorm offer against the owner-call rule | Informational | `skills/dev-cycle/SKILL.md:760` | Low |

### Overall Assessment

The new vocabulary fits the existing one, no script or existing record breaks, and pass 1's fixes hold. One dead end is left: a go that lands before a slot is free cannot be taken back through the entry. It shares its cause with the fact-check's Incorrect, that an approve answer can change after it was first read, so one edit to the approve bullet can settle both. Findings 2 and 3 were brought in by pass 1's fixes and need a few words each. Everything is fixable in place, in `skills/dev-cycle/SKILL.md`.

## Goal-Alignment Note

**Success criterion (verbatim):** the report saved at that path, structured per the skill.

**Answered:** each pass 1 finding has a verdict; slugs, option numbers, `Applied:` items, record lines, batch blocks and the settings doc were compared; each branch of the approve entry (go, go with a note, drop, other answer, no answer, changed answer) was followed from step 7 to the Wait paragraph.

**Out of scope:** whether to ask before each loop; whether `--start` should enforce the go (Won't-Fix); whether the new test fails when its wording is removed (the fact-check's job; not run here).

**Escalate:** nothing needs the owner.
