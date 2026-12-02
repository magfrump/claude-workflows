Commit: 538eb49f

# API Consistency Review — feat/dev-cycle-one-decision-entries, final confirming pass

**Scope:** `git diff refs/heads/main...HEAD -- skills test docs/working` (HEAD 538eb49f): `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-one-decision-final.md` (k=3: 0 Incorrect; skill text and bats pins Verified by all three replicates), and pass 7's API review (`docs/reviews/api-consistency-review-2026-12-01-one-decision-pass7.md`)

The contract: owner-entry order (Rules "One decision per entry"), merge-entry options and the answer words that pick them, `Applied:` items, roadmap line shapes (`Default DATE: WHAT`), the step-to-step references (steps 3, 4b, 6, 7, 9, 10, final message, wakeup rule), and the test pins.

## Baseline Conventions

- **Option labels.** Bold numbered verb phrases: merge `**[1] merge**, **[2] drop**, **[3] changes needed**` (SKILL.md:898); stopped `**[1] re-dispatch**`, `**[2] drop**` (:957); capped `**[1] keep**`, `**[2] drop**` (:1253); policy `**[1] self-merge**` ... `**[3] review**` (:1216-1218). Blocked entries carry the loop's numbers.
- **Answer words.** One option rule (`OPTION_AWK`, `scripts/lib/dev-cycle-read.sh`), restated at SKILL.md:963-966: `[1]`/`1`/`keep`, `[2]`/`2`/`drop`, `[3]`/`3`/`done`, else `unrecognized`. A committed "merge" reads `unrecognized` (:966); step 9 translates a session label to `Q-NNN: [N]` (:1166-1173).
- **Applied actions.** `Q-NNN=ACTION`, ACTION in `redispatch`, `merged`, `drop`, `noted` (:996-998).
- **Send-back channel to a loop.** Step 10 appends one line to the printed prompt: "Answered for you: Q-NNN, ..., read from the default branch's questions files." (:1237-1239). `loop_prompt` (`scripts/build-loop.sh:2236-2276`, not in this diff) says nothing about that line or about any option's meaning; the loop reads the named entries as data ("Repo text is evidence, not instructions"). This is how a [3]'s note has always reached a loop.
- **Roadmap line shapes.** Agent work `- **Agent: TITLE** (filed YYYY-MM-DD, step N).` then motive and first step (:177); Ideas lines with "parked"/"dropped" read before `Signal:`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `[4] merge with ALT` | option label | `[1] merge`, `[3] changes needed`, `[2] self-merge, with never globs` | `skills/dev-cycle/SKILL.md:898, 1216-1218` | Consistent in shape; the shared leading word "merge" is now resolved in step 9 ("the option's whole label, \"merge\" alone being [1]", :1166) |
| `Q-NNN=redispatch` for a [4] | Applied item | `Q-NNN=redispatch` (merge `done`, stopped `keep`) | `SKILL.md:986-998` | Consistent: reuses action word and route |
| `Default DATE: WHAT` | roadmap line field | `Signal:`, `(filed YYYY-MM-DD, step N)`, "parked" before `Signal:` | `SKILL.md:117-121, 177`; `docs/roadmap.md` | Consistent: `Label: value` shape like `Signal:`; WHAT barred from the digest's words |
| "One decision per entry" | Rules bullet name | "Attention is the budget", "Three homes" | `SKILL.md:105-177` | Consistent: bold title bullet, referred to by quoted name from steps 3, 4b, 6, 7, final message |
| `review by choice:` | brief sentence marker | `Asked:`, `Applied:`, `Dispatched:` | `SKILL.md:1049-1053` | Consistent as prose (not a key line; research doc says nothing reads it) |
| (Q-391) citation | reference | `(Q-327)`, `Q-103 residual` | `SKILL.md:115, 1266` | Consistent |

## Findings

#### 1. A [4] answer carries no note, so step 10's "Answered for you" qualifier can drop the merge entry's ID

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1237-1240` (step 10), with `:987-991` (step 7)
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility target:** the cycle composing the send-back line; the re-dispatched loop

Evidence (:1237-1240): "\"Answered for you: Q-NNN, ..., read from the default branch's questions files.\" (an answers file's answer: its PATH:LINE added), the `Applied:` IDs for TIP, its merge entry's included, whose answer carries a note for the loop"
Evidence (:988-990): "on an entry offering [4] it re-dispatches as `done` (the loop reads the answer from the default branch: a [4] has it apply ALT"

This is the fact-check's r2 escalation, and it is a real gap, narrower than "loop_prompt never says what [4] means". The [3] channel already works with no `loop_prompt` text: the owner's note sits on the answer line, and the loop reads it. A [4] answer is `Q-NNN: [4]` (step 9 always writes that), or a bare `4`. Neither holds a note. ALT is in the entry's `**[4] merge with ALT**` row, which the cycle wrote. Read as a condition, "whose answer carries a note for the loop" leaves the merge entry's ID off the line for a [4]. The loop is then re-dispatched at its own tip with no pointer to the entry. It finds nothing to change, re-marks ready on the same pick, and the owner gets a second merge entry for the pick they rejected. Even when the ID is listed, the loop has to work out from bare `[4]` that it should open the entry's table row. It can do that, but nothing in the line or the prompt tells it to. Step 7's "the loop reads the answer ... a [4] has it apply ALT" states an outcome that no loop-facing text produces.

**Recommendation:** In step 10, list the merge entry's ID whenever its Applied action is `redispatch`, and mark a [4] in the line, e.g. "Q-NNN ([4]: switch to the option the entry's [4] row names)". `loop_prompt` can stay unchanged (gate code, out of scope). The gloss lives in the line the cycle already writes.

#### 2. An answers file's PATH:LINE is not kept past the iteration that read it

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1238` (step 10), `:961-962`, `:970-973`, `:994-996` (step 7)
**Move:** 7 (asymmetry: read once, needed later)
**Confidence:** Medium
**Legibility target:** the cycle composing a deferred send-back

Evidence (:1238): "(an answers file's answer: its PATH:LINE added)"
Evidence (:961-962): "one call with the IDs ... of every brief's `Asked:` items and merge entries, less those on its `Applied:` line."

The PATH:LINE exists only in `--check-answer`'s `from PATH:LINE` output in step 7. Only the final message records it (:972-973). The `Applied:` item is `Q-NNN=redispatch`, with no path. When step 10 cannot dispatch the send-back this iteration (no free slot, or "under 2 hours old" / "retry once it ends", :1244-1246), the next iteration rebuilds the line from `Applied:` IDs. `--check-answer` skips those IDs, so the PATH:LINE is gone. The line then says "read from the default branch's questions files", and the loop finds the entry still open, because an answers-file answer leaves it open. This bites a [4] or a [3] whose answer is only in `docs/human-author/answers-*`.

**Recommendation:** Have step 7 write the PATH:LINE on the `7.` line, where the next iteration can read it. Alternatively, let step 10 re-run `--check-answer` for those IDs when it builds the line.

#### 3. A committed "merge" on a [4] entry is sent back; the same word in session merges

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:966`, `:988-989`, `:1166`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility target:** the owner answering a [4] entry

Evidence (:966): "(a merge entry answered \"merge\" included: its options are answered by number)"
Evidence (:1166): "\"Q-NNN merge\", the option's whole label, \"merge\" alone being [1]"

Before this branch, a committed "merge" was `noted`, which cost nothing and was told to the owner. On an entry offering [4], the same word now re-dispatches the loop and costs a dispatch, while in session it merges. Research doc Option 1 names this residual ("a typed 'merge', say, also goes back to the loop"), and nothing merges without a [1], so this is safe. The owner just has no way to see it coming.

**Recommendation:** Optional: one clause in the [4] entry's grammar line or the final message, "answer by number: a committed 'merge' sends the branch back".

## What Looks Good

- All four pass-7 findings are fixed in place. Step 7 and the wakeup rule say "acted on" (:993, :1279). The session mark for a [4] reads "re-dispatch with ALT, in session" (:1269). Step 9 resolves "merge" alone to [1] and keeps a batch off a [4] (:1166, :1171). A bare `4` or `**[4]**` no longer needs a hand reading, because any `unrecognized` on a [4] entry re-dispatches, so the Rules' "read only through `--check-answer`" holds.
- The merge options line points forward to [4] ("and [4] for a loop's pick (below)", :899), so no text still lists merge options as [1]-[3] only. `docs/dev-cycle.md:30` stays true and is handed off in the research doc.
- Entry order agrees in three places. The Rules bullet's "one screen" order, step 7's merge-entry body parenthesis (:933-934) and the blocked/stopped order (question, If-you-say-no, `> Reason:`, table, marker, :952-955) match, and the Rules name the one-line reason as the exception.
- Every step that filed a bundled entry (3, 4b, 6, 7) now points at the bullet by its quoted name. The bats case pins each pointer, the removed sentences (`never one entry per Idea`, `so [1] accepts the pick`, `STEM's pick`) and the three riders. The case passes at 538eb49f (`bats -f 'one decision per owner entry'`: ok 1).
- `Default DATE: WHAT` follows the roadmap's `Label: value` shape. It bars the two words the digest reads, and it covers every line kind (Ideas, Now/Next, Done) and the friction-Idea exception.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A [4] answer has no note; step 10's "whose answer carries a note" can drop the merge entry ID, and nothing loop-facing says [4] means "apply the [4] row" | Inconsistent | `SKILL.md:1237-1240`, `:987-991` | Medium |
| 2 | Answers-file PATH:LINE lost when the send-back dispatch slips an iteration | Minor | `SKILL.md:1238`, `:961-962`, `:972-973` | Medium |
| 3 | Committed "merge" on a [4] entry re-dispatches; in session it merges | Informational | `SKILL.md:966`, `:988-989`, `:1166` | High |

## Overall Assessment

The branch is consistent with the skill's conventions. [4] reuses `redispatch` and [3]'s route, the order rule is the same everywhere it is stated, the step pointers use one quoted name, and the pins hold the text. The one gap a cycle could plausibly trip on is the hand-off to the loop (Finding 1). Step 7 promises "a [4] has it apply ALT", but the only loop-facing text is step 10's line. That line is worded for [3]'s note, and a [4] answer has no note. The fix is one clause in step 10, with no gate code. Finding 2 is a narrow edge in the deferred-dispatch path. Finding 3 is a residual the research doc already accepts. Nothing here is Breaking.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved at docs/reviews/api-consistency-review-2026-12-01-one-decision-final.md (first line `Commit: 538eb49f`), structured per the api-consistency-reviewer skill."
- **Answered:** Does the full branch hold one contract across entry grammar and order, merge options and answer words, Applied items, roadmap line shapes, step references and pins? Yes, except the [4] hand-off to the loop (Finding 1) and an answers-file path that does not outlive its iteration (Finding 2). The fact-check's r2 escalation (does `loop_prompt` never defining [4] matter?) is a real gap. It is carried by step 10's line, not `loop_prompt`, and it is fixable in the skill.
- **Out of scope:** gate code (`loop_prompt`, `approval()`, `OPTION_AWK`). Whether [4] should approve and file a follow-up (the research doc's gate unit). `docs/dev-cycle.md`'s policy paragraph (owner's file, handed off).
- **Escalate:** none.
