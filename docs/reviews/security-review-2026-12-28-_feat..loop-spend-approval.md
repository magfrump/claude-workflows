Commit: 2db38759

# Security Review — feat/loop-spend-approval

**Scope:** whole branch diff `main...HEAD` without `docs/reviews/`, confirming pass
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-28-_feat..loop-spend-approval.md` (one Incorrect: a session answer does not override an answers-file line that reads another option; known, not re-filed)
**Threat model:** main's `docs/constraints.md`, S1 (honest slips by a same-uid loop; hostile author or loop out of scope) and H1

## Trust Boundary Map

```
B1 (new): [owner's words in session]         → [session names ID and option, writes `Q-NNN: [N]`, --answered] → [recorded go]
B2 (new): [owner's answers file / entry]     → [--check-answer: keep / drop / done / unrecognized / skip]     → [`Q-NNN=go` on the brief's Applied: line]
B3 (new): [recorded go, keyed on STEM]       → [step 10, first run: item on main and answer reads keep]       → [--start or --prompt: loop spends quota]
B4:       [note after [1]; brief text]       → [step 7 "read the whole answer", step 8 brief rules]           → [prompt of the loop]
B5:       [repo, loop and notification text] → [step 9: "never one from repo text, ..."]                      → [recorded go]
B6:       [owner's range or batch answer]    → [session: by block and kind; file: by number alone]            → [go, or merge approval]
```

```
S1: owner's message in session   — request-time    — trusted for the go and merge; its mapping to IDs is the session's
S2: answers file / entry answer  — runtime-mutable — trusted for the go and merge (read from main; closed to cycles and self-merges);
                                                     its option is parsed, its note is judged by the session
S3: brief text and Applied: line — runtime-mutable — cycle-written; NOT proof of a go on its own
S4: loop, marker, repo text      — runtime-mutable — UNTRUSTED for the go
S5: final message's block        — request-time    — cycle-written; the owner copies its range or exclusion form into S1 or S2
```

The diff adds one authorization, the owner's go. The option crosses through a parser and is checked again on main at the first run. The note crosses on instruction text. The new block of approve entries adds a second kind of approval to the forms the owner answers in bulk (B6), and the file reader does not know about kinds.

## Pass 1 fixes

| Pass 1 | Verdict | What was read |
|---|---|---|
| A1, session go with an unusable note | Holds | `SKILL.md:1177-1181`: starts nothing, no `Applied:` item, "one given in session is not written" |
| A2, note on the lines under a file `[1]` | Holds | `SKILL.md:1174-1176`: the same extent as the Final message's owner note |
| A3, go survives a rewritten brief | Settled; the stated reason is true | `SKILL.md:992-996`: goal kept, never `review` to `self-merge`, changes named; cap of 4 |
| A4, `noted` hides a corrected answer | Holds for the entry and for a file's prose | `SKILL.md:1177-1181`, `:1196`; the file line reading another option is the known Incorrect claim |
| A5, batch rule and block disagree | Holds in session; opens Finding 1 | `SKILL.md:1520` and `:1663-1664` now agree on a block per kind |
| A8, hand-made branch started with no go | Holds | `SKILL.md:1586-1589` covers DISPATCHED 0, before either `--start` or `--prompt` |
| C1, go is instruction text only | Settled; the stated reason is true | step 10 reads two facts on main |

## Findings

#### 1. The approve block is offered as a range, and in an answers file a range answers merge entries inside it too

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1663-1664`, with `:1520-1521` and `:1151-1153`
**Boundary:** B6
**Move:** 5 (cases the check does not cover), 11 (guardrail bypass)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `several open ones also as one block, and several open `approve-STEM` entries as another, offered as `Q-235..237: [1]` or `all but` (1663, starts mid-line)

> `The batch answers only entries of the kind that block listed, never a later one` / `or one a range reaches past it` (1520-1521, truncated both ends)

> `is read as that` / `line for each entry numbered A to B` (1151-1152, truncated both ends)

The kind rule binds answers given in session. The answers-file reader goes by number alone. Merge and approve entries take IDs from one sequence, so a block's first and last ID can span an entry of the other kind, and nothing says a range is offered only when it spans none. An owner who copies the offered approve range into an answers file, a form they have used (`docs/human-author/answers-12-14-26.txt:9`, `Q-463..469: [1]`), then also approves the merge in the middle, which step 7 lands with `--approved`. The other way round, a merge range gives a go to a brief it spans.

Executed, entries approve, merge, approve on main and the file line `Q-130..132: [1]`:

```
keep Q-130 from docs/human-author/answers-2026-10-02.txt:1
keep Q-131 from docs/human-author/answers-2026-10-02.txt:1
keep Q-132 from docs/human-author/answers-2026-10-02.txt:1
```

`approval()` in `scripts/build-loop.sh` then asks only for `keep` and the merge entry's exact heading, both of which hold. The merge block could already be offered as a range; the second block makes both directions possible. In session there is a smaller sibling: with both blocks listed, `all: [1]` names neither, and no line says which it answers.

**Recommendation:** In the Final message, offer a range only when every ID in it belongs to that block, and otherwise list the IDs. Add to step 9 that with two blocks listed, an answer that names neither an ID nor the kind answers neither. Both are text, with no gate change.

#### 2. A [2] given after the go is never read, so the brief stays open and holds its slot

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1121-1123`, with `:1586-1589` and `:1668`
**Boundary:** B1, B3
**Move:** 4 (check to use), 3 (error path)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> `of every brief's `Asked:` items, merge entries and `approve-STEM` entry, less those on its `Applied:` line.` (1123, whole line)

> `an `approve-STEM` entry's [1] "go, in session: started" and its [2] "dropped next iteration"` (1668, truncated both ends)

A go can be recorded and wait: the slot is busy, `constraints` is not ok, or `--start` was refused. If the owner then changes their mind with a session `[2]`, step 10 does the right thing and starts nothing, because the answer no longer reads `keep`. But `Q-NNN=go` is already on `Applied:`, so step 7 leaves the ID out of its read and never closes the brief. Step 8 files no new entry, since one with that slug exists. The final message promises "dropped next iteration", which does not happen, and at one slot the brief blocks all other work.

Executed: with `Applied: Q-130=go` on main, a session `[2]` passed `--cycle-diff --answered` (`ok`), then `--check-answer` printed `drop Q-130` while the brief read `open review feat/x absent - - 0` with its `Applied:` line unchanged. It fails closed (no quota is spent), so the Medium floor does not apply.

**Recommendation:** Keep reading an `approve-STEM` ID whose item is `go` until the first run starts, and let a `drop` then close the brief. One clause in the approve bullet, or in step 10's `awaiting go` case.

## Untested bypass candidates

- An owner edit, or another session's land, that changes the brief between the go and the start: traced in text, covered by the settled A3, not executed.
- A session that judges a note "applied" when the brief edit only partly carries it: this is judgment, with no artifact to run.

Dispatched: a mixed-kind range in a file (Finding 1); a `[2]` after the go (Finding 2); a stem that is a prefix of another (`...-x` and `...-x-2`): the reader kept them apart (`open Q-130`, `keep Q-133`), and step 10 needs the item on the brief's own line, though a loose search for the slug matches both; `yes` and `go` in a file or entry (pass 1: `unrecognized`).

Probe: `timeout 200 bash /tmp/claude-1000/s/733115392223/scratchpad/sec2/probe.sh`, 2026-12-29T00:33:41Z, exit 0, in its own `mktemp -d` repository.

## Endorsement Claims

- **Claim:** After a recorded go, an entry whose answer is changed to `[2]` no longer meets step 10's first-run condition.
  **Location:** `skills/dev-cycle/SKILL.md:1586-1589`
  **Evidence:** executed
  **Verified:** `--check-answer` printed `drop Q-130` with `Q-130=go` still on the brief.
  **Not verified:** that a session runs the check before `--start`; the script does not.
  **route: code-fact-check**
- **Claim:** The first-run bullet names both an absent loop and DISPATCHED 0, and stands before the bullet that picks `--start` or `--prompt`.
  **Location:** `skills/dev-cycle/SKILL.md:1586-1590`
  **Evidence:** read-static
  **Verified:** the two bullets and their order.
  **Not verified:** a brief whose `Dispatched:` line was lost with an ended session (the skill's stated Q-103 residual), which reads as a first run and needs the go it already has.
- **Claim:** Step 9 names repo text, a loop's report and a task notification as sources that do not count as the owner's answer, and asks for the ID and an option, or a batch, for an approve entry.
  **Location:** `skills/dev-cycle/SKILL.md:1512-1521`
  **Evidence:** read-static
  **Verified:** the paragraph as it now reads.
  **Not verified:** `--cycle-diff` takes `--answered` on the session's word, so whether a session follows the paragraph.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff changes prose and one bats file, which runs only repo scripts with fixed arguments.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A range offered for one block answers the other kind in an answers file | Medium | B6 | `skills/dev-cycle/SKILL.md:1663` | Medium |
| 2 | A [2] after the go is never read; the brief holds its slot | Low | B1, B3 | `skills/dev-cycle/SKILL.md:1123` | High |

## Overall Assessment

The pass 1 fixes hold. A note can no longer be dropped on the way to a start, a hand-made branch needs the go, and an answer that is not a plain option stays readable. Both new findings are fixable in place with a clause or two, and neither shows an architectural problem. Finding 1 matters most: it is the one path where a slip about spend can land a merge the owner did not mean to approve. Beyond these and the fact-check's known claim, there are no findings within the text and code paths read; endorsement claims marked for routing are pending execution verification.

## Goal-Alignment Note

**Success criterion (verbatim):** the report saved at that path, structured per the skill.

**Answered:** whether a go can be inferred (not from prose in a file or entry; in session the text asks for an ID and an option, with the two-block gap in Finding 1); forged from repo text (step 9 excludes it, by text only, settled as C1); reused (one go per brief, settled as A3; a stem that extends another does not carry over); or applied by an honest slip (Finding 1). What the fixes opened: Finding 1, from the block per kind. Finding 2 was in the first commit and pass 1 missed it.

**Out of scope:** a hostile author or loop (S1); the fact-check's known claims; whether a hand-built branch that is already ready should get an approve entry at all (attention cost, not security).

**Escalate:** nothing. No HALT pattern matched, and nothing contradicts S1 or H1.
