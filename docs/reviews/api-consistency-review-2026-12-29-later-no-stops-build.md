Commit: efb36bd4

# API Consistency Review — fix/later-no-stops-build, pass 3

**Scope:** `git diff main...HEAD`; the instruction contract of `skills/dev-cycle/SKILL.md` steps 7, 8, 9.3, 10 and the final message
**Date:** 2026-12-29
**Based on:** the pass 3 fact-check (`fcsum.md`, `fc3.md`), whose executed results I reuse
**Result:** nothing Breaking, 2 Inconsistent, 1 Informational. All fixes are wording. The two pinning tests pass at HEAD (I ran them).

### Baseline Conventions

- **Answer text.** The option rule reads an answer line. In an *answers file* only, the lines under it before the next `Q-` line are the owner's note (`SKILL.md:1210`). An entry's body is the cycle's own text.
- **Asking for an answer.** When the cycle asks for a plain [1], [2] or [3], each one leads to a different next action. `[3] hold` on a go question means "no later run; finished work is merged or filed as usual".
- **Two questions per brief.** The go entry (`approve-STEM`, `reapprove-N-STEM`) covers runs. The merge entry covers one tip.
- **Slugs.** `KIND-STEM`, or `KIND-N-STEM` / `KIND-STEM-N` with N "one more than the highest for that brief in either questions file".
- **`Applied:` items.** `Q-NNN=ACTION`, from a closed list of actions.
- **`10.` labels.** `WORDS: STEM`, with a reason in parentheses.
- **Quoted text in an entry.** A `> ` line, with an HTML comment opener replaced (`:1147-1149`).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| **The go check** | rule name | **The owner's go**, **Auto send-back**, **Open points** | `skills/dev-cycle/SKILL.md` steps 7, 8 | Consistent |
| **no** (defined term) | term | `drop`, `hold`, "substantial surprise" | same, steps 7, 8 | Consistent; defined once, then used |
| `held: STEM (no)` | `10.` label | `held: STEM`, `(review: REASON)` | same, steps 8, 10 | Consistent; distinct from the bare hold |
| `answer not read: STEM (WHY)` | `10.` label | `awaiting go: STEM`, `held: STEM` | same, step 10 | Consistent |
| `reapprove-N-STEM`, N redefined | slug | `blocked-STEM-N`, `stopped-STEM-N` | `SKILL.md:1143-1144`; `scripts/questions.sh:56,965` | Consistent; `questions.sh` matches the prefix only, so the new N breaks nothing |
| `> ` line with the owner's stop words | entry line | `> Reason: REASON` | `SKILL.md:1147-1149` | Shape consistent; the escape rule is missing (Finding 3) |

There is no new `Applied:` action. The closed list still matches the text.

### Findings

#### 1. Quoted stop words are cleared by one answer only, on one entry only

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1225-1226` (with `:931`, `:938-941`, `:1232-1234`)
**Move:** 7 (asymmetry), 3 (consumer contract)
**Confidence:** High on the text, Medium on how often it happens
**Legibility-target:** for-author

The words come out only on "a later [1] in session", and the text does not say on which entry. The bullet is about the go entry, so the natural reading is a [1] there. Three answers the owner can validly give then have no effect:

- **Merge [1] after "wait".** A merge entry is filed, the owner says "don't merge yet", and later answers `[1]` on the merge entry. The words came "after its merge entry was filed", so `:939` still stops the merge. The later approval does nothing until the owner also answers the go question again.
- **Merge [3], changes needed.** It sends the brief back to its loop. Step 10's go check then finds the quote and prints `held: STEM (no)`, so the changes are never made.
- **Go [3], hold.** This is fact-check Claim 14. The final message asks for "[1], [2] or [3]", and the [3] leaves the quote in place. The finished branch stays held, although `:936-937` and `:1220` say a hold lets it merge.

It fails closed. The harm is that the owner is asked again for an answer already given.

**Recommendation:** Replace "until a later [1] in session takes them out" with:

> until a later plain option in session, on it or the brief's merge entry, takes them out

That is a few words longer and settles all three cases. Update the pinned phrase at `test/scripts/build-loop-orchestrator.bats:1941`. No change is needed at `:939`: with the quote gone and the later option the last thing said, no no is left. If the security reviewer decides that a go [3] must keep the branch held, use "a later [1], or any option on the brief's merge entry," and drop [3] from what the final message asks for in that state.

#### 2. "The lines under it" means the owner's note at :1210, but the whole entry body in the go check (Claim 11)

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:928-931` and `:1232`
**Move:** 2 (naming against the grain)
**Confidence:** High on the wording, Low that a cycle would read it literally
**Legibility-target:** for-author

Precedent: "in an answers file the lines under it before the next `Q-` line, are a note" used in `skills/dev-cycle/SKILL.md:1210` and in the final message (`skills/dev-cycle/SKILL.md`, "or lines under it before the next `Q-` line (an owner note)")

The go check applies the phrase to entries as well. There, the lines under the answer are the cycle's own body, which names `[2]` in its "If you say no" line and options table. Read literally, every go is a no and nothing self-merges, which S1 forbids. "This entry's own lines" at `:1232` has the same fault. It is wider there, because a merge entry can also carry the loop's marker body, and a "do not merge until ..." in that body is not the owner's.

**Recommendation:** Two small swaps:
- `:929`: "each with the lines under it before" becomes "each with **the owner's words** under it before".
- `:1232`: "this entry's own lines read for a no too" becomes "**the owner's words on this entry** read for a no too".

The second phrase is pinned at `build-loop-orchestrator.bats:1944`. The first is not pinned; add it to the `for f in` list.

#### 3. The new `> ` quote omits the comment-opener rule its neighbour has

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1225`
**Move:** 4 (error consistency)
**Confidence:** Medium (read from the text and the `check_answer` table, not run)
**Legibility-target:** for-author

The existing `> Reason:` line replaces a comment opener, "since `--check-answer` would then refuse the whole questions file" (`:1147-1149`). The owner's quoted words get no such rule. An owner typing those four characters in a stop message is very unlikely.

**Recommendation:** Leave it. The words are not worth their length.

### Escalations answered

1. **Claim 11's phrase against `:1210`.** Yes, they conflict. `:1210` is the established meaning, so the go check should change, not `:1210`. "The owner's words" covers all three places: an answers-file note, the new `> ` quote and a merge entry (Finding 2).
2. **Does a new [1] on the merge entry take out words quoted under the go entry?** As written, no, or at best unclear. It should: it is the owner's latest word on that same merge. The wording in Finding 1 does this, and also covers a merge [3].

### One next action per state

| State | Run | Merge | `10.` label | One action? |
|---|---|---|---|---|
| `keep`, no stop words | starts | goes ahead | dispatched | Yes |
| `drop` | none | none; the brief closes | `held: STEM (no)` if step 10 meets it first | Yes |
| `skip` naming a `drop`, or a [2] in a file | none | held | `held: STEM (no)` | Yes |
| Any other `skip` | none | goes ahead | `answer not read: STEM (WHY)` | Yes |
| `done` | none | goes ahead | `held: STEM` | Yes |
| `open`, or unclear without stop words | none | goes ahead | `awaiting go: STEM` | Yes |
| Stop words, then go [1] or [2] in session | starts / closes | goes ahead / none | as above | Yes |
| Stop words, then go [3] | none | held by the quote, allowed by the [3] | `held: STEM (no)` or `held: STEM` | **No: Finding 1** |
| Stop words, then merge [1] or [3] | held | held, though just approved or sent back | `held: STEM (no)` | **No: Finding 1** |
| Approved merge, older no (a `drop` too) | n/a | merges | n/a | Yes |
| Approved merge, later `drop` | none | none; the brief closes | n/a | Yes. "A no ... is retried" at `:1233` also covers it, with the same outcome (Claim 12) |

### What Looks Good

- The rule stands in one place, and the self-merge, review, approved-merge and dispatch steps point to it by the same name.
- The four `10.` labels are ordered, so a state that fits two of them gets one.
- `reapprove-` now takes its number the same way as `blocked-` and `stopped-`.
- "The briefs on hold (a `hold` item)" keeps an owner's [3] apart from a brief the go check held.
- Step 9.3 needs no change: the quote passes `--cycle-diff` with the flags it already gives (Claim 13, executed).

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Quoted stop words are cleared only by a [1], with no entry named | Inconsistent | `skills/dev-cycle/SKILL.md:1225-1226` | High |
| 2 | "The lines under it" takes in the cycle's own text | Inconsistent | `skills/dev-cycle/SKILL.md:928-931`, `:1232` | High |
| 3 | The quote lacks the comment-opener rule | Informational | `skills/dev-cycle/SKILL.md:1225` | Medium |

### Overall Assessment

The change fits the skill's existing contract. Its slugs, labels and `Applied:` items follow their neighbours, and no script consumer breaks. Finding 1 comes from the stop-words quote that 93f6ef30 added. Finding 2's phrase is from 79393d39, but the quote now relies on it. Three phrase swaps and their test pins fix both, with almost no growth. Neither fix needs a redesign.

## Goal-Alignment Note

- **Success criterion:** "an API-consistency review in the skill's format, starting with a `Commit: <HEAD short SHA>` line, returned as your final message."
- **Answered:** Terms, labels, slugs, `Applied:` items and the one-action-per-state check across steps 7, 8, 9.3, 10 and the final message, plus both escalations.
- **Out of scope:** Script enforcement (A2) and the deleted go line (C4), both already accepted; the gate scripts; `docs/dev-cycle.md`.
- **Escalate:** To the security reviewer: whether a go [3] after "don't merge" should release the branch. The contract says a [3] lets finished work merge, so I recommend release. Finding 1 gives the wording for either answer.
- **Decisions I made:** I rated Finding 2 Inconsistent, not Breaking, because the intent is clear from `:1210`. I recommend no change for Finding 3. I wrote nothing in the repo or in my scratch directory.
