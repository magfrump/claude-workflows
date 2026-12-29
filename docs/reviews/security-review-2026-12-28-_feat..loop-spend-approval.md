Commit: 391df3ad

# Security Review — feat/loop-spend-approval

**Scope:** whole branch diff `main...HEAD` (7 files), first loop pass
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-2026-12-28-_feat..loop-spend-approval.md` (0 Incorrect)
**Threat model:** main's `docs/constraints.md`, S1 (honest slips by a same-uid loop; hostile author or loop out of scope) and H1

## Trust Boundary Map

```
B1 (new): [owner's words in session]        → [session translates to `Q-NNN: [N]`, --answered]   → [recorded go]
B2 (new): [owner's answers file / entry]    → [--check-answer: keep / drop / unrecognized]       → [`Q-NNN=go` on the brief's Applied: line]
B3 (new): [recorded go, keyed on STEM]      → [step 10 text: item present and answer reads keep] → [--start: loop spends quota]
B4:       [brief text, editable by a cycle] → [step 7 rewrite rules, step 8 brief rules]         → [prompt of the loop the go covers]
B5:       [repo, loop and notification text] → [step 9: "never one from repo text, ..."]          → [recorded go]
```

```
S1: owner's message in session   — request-time    — trusted for the go; its translation by the session is where a slip can enter
S2: answers file / entry answer  — runtime-mutable — trusted for the go (read from main's commit; docs/human-author/ is refused to a cycle and to a self-merge);
                                                     its option is parsed, its note is not
S3: brief text and Applied: line — runtime-mutable — cycle-written input; NOT trusted as proof of a go on its own (no script checks the item)
S4: loop / marker / repo text    — runtime-mutable — UNTRUSTED for the go
S5: notification usage figures   — request-time    — trusted for the spend log only; decides nothing
```

The diff adds one authorization: the owner's go. The option crosses the boundary through a parser. The note, and what the go was given for (the brief's content), cross on instruction text alone. That is where the findings sit.

## Findings

#### 1. A go given in session with a note the cycle cannot apply becomes an unconditional go on the next iteration

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1173-1179`, with `:1519`
**Boundary:** B1, B3
**Move:** 3 (error path), 4 (check to use)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `text after the option is a note` / `that changes the brief, so edit the brief to it in WT first, within step 8's rules; a note you` / `cannot apply gets no item, and the final message asks about it.` (1174-1176, starts and ends mid-line)

> `Write each as `Q-NNN: [N]`, N the number of that option in the entry's table` (1519, truncated both ends)

For an answer given in session, step 9 records the option number only; the owner's words go under `### Answers committed` in the cycle record, which step 7 does not read for notes. If the note cannot be applied, the entry is still closed as `Q-NNN: [1]` with no `=go` item. The next iteration reads the ID again (it is not on `Applied:`), gets `keep`, finds no text after the option on "the answer's own line", adds `Q-NNN=go`, and step 10 starts the loop. The owner's condition is lost and quota is spent while the question about the note is still open. Executed: an ANSWERED entry holding `Q-130: [1]` prints `keep Q-130`. The answers-file route does not leak this way: an entry whose ID gets no item is not closed, so the file line and its note are re-read. Confidence is Medium because no line says whether the answer is written when its note is refused; a session that leaves it unwritten avoids this.

**Recommendation:** Say that a session go whose note cannot be applied is not recorded: the entry stays OPEN, no `--answered`, and the final message asks. One sentence in the `approve-STEM` bullet, pinned by the wording test.

#### 2. A note on the lines under an answers-file `[1]` is not read before the loop starts

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1174`, with `:1663`
**Boundary:** B2, B3
**Move:** 2 (implicit assumption), 11 (guardrail bypass)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> `Read the answer's own line (the entry's, or PATH:LINE): text after the option is a note` (1174, starts mid-line)

> `each entry step 7 closed from an answers file whose file line has text after the option, or lines under it before the next `Q-` line (an owner note), with PATH:LINE and the note quoted` (1663, truncated both ends)

The skill already defines an owner note in an answers file as covering the lines under the answer, but the new bullet tells the session to read one line. An owner who writes `Q-130: [1]` and, on the next line, "but leave scripts/ alone, docs only" gets a loop started on the unedited brief in the same iteration. The final message then quotes the note, after the dispatch. Executed: that two-line file prints `keep Q-130 from docs/human-author/answers-2026-12-28.txt:1`, with no sign that a second line exists.

**Recommendation:** Use the Final message's definition in the bullet: "text after the option, or lines under it before the next `Q-` line, is a note". Pin it in the wording test.

#### 3. The go is bound to the brief's name, not its content, and explicitly survives a rewrite

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1278-1279`, with `:992-996` and `:1584-1586`
**Boundary:** B3, B4
**Move:** 4 (check to use)
**Confidence:** Medium
**Legibility-target:** for-author; the choice is the owner's

**Evidence:**
> `One go covers every run of the` / `brief up to the cap (a send-back, an answered block, a wrong brief rewritten in place).` (1278-1279, starts mid-line)

> `(the `7.` line and` / `final message name any change to those two)` (995-996, truncated both ends; "those two" are `Paths:` and what is out of scope)

A merge approval names one tip; this approval names only STEM. Two honest paths let the loop build something the owner did not read. (a) After a "brief looks wrong" stop, the cycle rewrites the brief, possibly changing `Paths:` or scope, and step 10 starts another run on the old go; the owner hears of it in the final message, after the dispatch. (b) An edit between filing the entry and the answer, or between the go and a free slot, is compared with nothing. Existing rules bound (a): same goal, only what the false fact reaches, never `review` to `self-merge`, at most four dispatches. So the exposure is quota spent on changed scope, not an unreviewed merge. The proposal 6d147331 that the owner approved has no such sentence, and neither the log row nor the commit message is a question to the owner about it.

**Recommendation:** Keep one go for send-backs and answered blocks. For a rewrite that changes `Paths:`, what is out of scope, or what the entry said the loop would change, file a fresh go (a suffixed slug, since the current slug rule blocks a second entry) or have the merge entry state this coverage so the owner accepts it knowingly. A content hash is not needed under S1.

#### 4. A prose answer can be marked `noted`, after which a corrected `[1]` or `[2]` is never read

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1192-1193`, with `:1123` and `:1178-1179`
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `or `noted` (`unrecognized`, but `redispatch` on an entry offering [4]), so each answer is acted on once` (1193, truncated at the end)

> `less those on its `Applied:` line.` (1123, starts mid-line)

An approve entry answered "yes, start it" or "go" in a file or in the entry reads `unrecognized` (executed, both). The final message asks for [1] or [2]. The general rule also puts `Q-NNN=noted` on `Applied:`, which removes the ID from later reads, so the owner's correction is not seen. It fails closed (nothing starts), so the floor rule does not apply, but at one slot the waiting brief holds the whole queue. "go" is the likely word, since it is the option's label and is accepted in session.

**Recommendation:** State that an `unrecognized` answer to an `approve-STEM` entry gets no `Applied:` item, so it is read again.

#### 5. The batch rule covers approve entries, but the block it relies on lists merge entries only

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1518`, with `:1659-1661`
**Boundary:** B1
**Move:** 5 (uncovered cases)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `The batch answers only entries of those two kinds that block listed, never a later one` (1518, starts mid-line)

> `(merge` / `entries marked, with their open points and anything not checked, if any; several open ones also as one block` (1659-1660, truncated both ends)

Builds on fact-check claim 20. Read strictly, no batch can answer an approve entry, which fails closed. A session that resolves the mismatch by listing both kinds in one block makes `[1]` mean "land this" for some lines and "spend quota on this" for others, so "merge all three" could be taken as a go. No text says that a batch label must be an option of every entry it covers.

**Recommendation:** Have the Final message offer approve entries as a block of their own, and say that a label answers only the entries whose table has it.

#### 6. The go is enforced by instruction text only

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1584-1586`; `scripts/build-loop.sh:2256-2301`
**Boundary:** B3
**Move:** 11
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
> `- absent: `--start BRIEF`, only when, on the default branch, the brief's `Applied:` line holds its` (1584, sentence continues to 1586)

Fact-check claim 11 executed `--start` on a brief whose entry was open: `dispatched 1`, exit 0. No script reads the `=go` item either. This is a spend control, not a gate on what lands, and the step 10 text checks two independent facts on main, so a stale or invented item alone starts nothing. The same uid can start a loop by hand, so under S1 this does not block.

**Recommendation:** None required for this branch. If a loop ever starts without a go, move the two-part check into `--start` (S4), which is gate code and needs its own entry.

## Untested bypass candidates

- An owner edit, or another session's land, that changes the brief between the go and `--start`: traced in text (Finding 3b), not executed.
- An approve entry filed in the same iteration as its session answer, for a brief written that iteration: `--cycle-diff` with `--answered` on a new entry was not run.
- An answers-file range line that spans both merge and approve entries: the range rule was read, not run on mixed kinds.

Bypasses dispatched by execution (temporary repo, `scripts/dev-cycle.sh --check-answer`): bare `[1]`, `[1]` with a note, `[1] only after Friday` (all `keep`); `yes, start it` and `go` (both `unrecognized`); a file note on the next line (`keep`, Finding 2).

## Endorsement Claims

- **Claim:** A committed prose "yes" or "go" does not read as the go.
  **Location:** `skills/dev-cycle/SKILL.md:1124-1126`
  **Evidence:** executed
  **Verified:** `--check-answer` printed `unrecognized Q-130` for both words in the entry, and for `go` in an answers file.
  **Not verified:** how a session treats "yes" said in conversation, which rests on step 9's text.
  **route: code-fact-check**
- **Claim:** The step 9 text names repo text, a loop's report and a task notification as sources that do not count as the owner's answer, and the approve entry falls under that sentence.
  **Location:** `skills/dev-cycle/SKILL.md:1512-1521`
  **Evidence:** read-static
  **Verified:** the paragraph and its extension to `approve-STEM`.
  **Not verified:** `--cycle-diff` takes `--answered` on the session's word, so whether a session follows the sentence.
- **Claim:** The path rule refuses `docs/human-author/` and `docs/dev-cycle.md`, the homes of the owner's file answers and the slots line.
  **Location:** `scripts/lib/dev-cycle-read.sh:1010-1021`
  **Evidence:** read-static
  **Verified:** `truthrule`'s `record` and `settings` branches.
  **Not verified:** each caller's use of the returned word.
  **route: code-fact-check**

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff changes prose and one bats file; the bats file runs only repo scripts with fixed arguments.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Session go with an unappliable note becomes unconditional | Medium | B1, B3 | `skills/dev-cycle/SKILL.md:1173` | Medium |
| 2 | Note under an answers-file `[1]` not read before start | Medium | B2, B3 | `skills/dev-cycle/SKILL.md:1174` | High |
| 3 | Go survives a rewritten brief | Medium | B3, B4 | `skills/dev-cycle/SKILL.md:1278` | Medium |
| 4 | `noted` hides a corrected answer | Low | B2 | `skills/dev-cycle/SKILL.md:1193` | Medium |
| 5 | Batch rule and block disagree | Low | B1 | `skills/dev-cycle/SKILL.md:1518` | Medium |
| 6 | Go enforced by text only | Informational | B3 | `skills/dev-cycle/SKILL.md:1584` | High |

## Overall Assessment

The design is sound for its threat model: the go needs an answer on main and an item on the brief, prose does not pass as a go, and merge gates are untouched, so the worst outcome of any finding is quota spent on work the owner had limited, not an unreviewed landing. The weak point is the note after `[1]`: Findings 1 and 2 both start a loop while dropping the owner's condition. All fixes are a sentence or two in place, with no architectural problem. Fix 1 and 2 first; 3 needs either a narrower rule or a plain statement to the owner. Beyond these findings, nothing further was found within the text and code paths read; endorsement claims are pending execution verification where marked.

## Goal-Alignment Note

**Success criterion (verbatim):** a report saved to docs/reviews/security-review-2026-12-28-_feat..loop-spend-approval.md, structured per the security-reviewer skill.

**Answered:** whether the go can be inferred (not from prose in a file or entry; in session, by text only), forged from repo text (step 9 text excludes it; no script checks it), reused for a changed brief (yes, Finding 3), or applied by an honest slip (Findings 1, 2 and 5; Finding 4 is the fail-closed case).

**Out of scope:** a hostile author or loop (S1); whether one go per brief is worth the owner's attention; test coverage beyond the sentences the findings touch.

**Escalate:** Finding 3's choice, whether one go should cover a rewritten brief. The proposal the owner approved does not say so, so the merge entry should name it if the text stays. No HALT pattern matched.
