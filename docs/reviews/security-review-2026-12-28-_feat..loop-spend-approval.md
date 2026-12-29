Commit: 2f16eca3

# Security Review — feat/loop-spend-approval

**Scope:** whole branch diff `main...HEAD` without `docs/reviews/`, last confirming pass
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-28-_feat..loop-spend-approval.md` (0 Incorrect)
**Threat model:** main's `docs/constraints.md`, S1 (honest slips by a same-uid loop; hostile author or loop out of scope) and H1

## Trust Boundary Map

```
B1 (new): [owner's words in session]         → [names one ID and an option; written `Q-NNN: [N]`, --answered]  → [recorded go]
B2 (new): [owner's answers file]             → [--check-answer: keep / drop / done / unrecognized / skip]      → [`Q-NNN=go` on the brief's Applied: line]
B3 (new): [recorded go on main]              → [step 10, first run: item present and answer reads keep]        → [--start or --prompt: loop spends quota]
B4 (new): [owner's later word, after the go] → [step 7 re-read "until the brief's first run starts"]           → [go withdrawn or narrowed]
B5:       [repo, loop and notification text] → [step 9: "never one from repo text, ..."]                       → [recorded go]
B6:       [owner's range or batch answer]    → [session: merge entries only; file: by number alone]            → [merge approval, or go]
```

```
S1: owner's message in session   — request-time    — trusted for the go and merge; its mapping to an ID is the session's
S2: answers file / entry answer  — runtime-mutable — trusted for the go and merge (read from main; closed to cycles and self-merges);
                                                     the option is parsed, a note is judged by the session
S3: brief text and Applied: line — runtime-mutable — cycle-written; NOT proof of a go on its own
S4: loop, marker, repo text      — runtime-mutable — UNTRUSTED for the go
S5: final message's block        — request-time    — cycle-written; the owner copies its range form into S1 or S2
```

A go enters from the owner, in session or in an answers file, and is checked again on main before the first run. Pass 2 added B4, a re-read of the entry while the go waits. That re-read rests on `--check-answer`, which prints an option and, for an entry already answered, does not mention a file line that adds prose.

## Pass 2 fixes

| Pass 2 | Verdict | What was read or run |
|---|---|---|
| R1, file line reading another option | Holds | `SKILL.md:1181-1183` names the line and asks the owner to change it; the reader skips, and step 10 needs `keep`, so nothing starts meanwhile |
| A12, a [2] after the go | Holds before the first run, for a session `[2]` or a file's plain `[2]` (`drop`, or `skip` under R1). Not after the first run (Finding 2), and not for a file's prose (Finding 1) | `SKILL.md:1173`, `:1123`; probe A, B |
| A13, a range over a merge and a go | Holds for open entries, in session and in the offered range. Narrow gap for an entry answered but not yet applied (Finding 3) | `SKILL.md:1522-1523`, `:1666`; probe C |
| A14, "started" with a busy slot | Holds | the label now says whether step 10 started the loop or why not |
| C7, finished branches | Holds | `SKILL.md:1275-1277`: queue only. A hand-run brief sent back joins the queue and gets its entry; step 10 waits for it |
| C8, note lines limited to answers files | Holds | `SKILL.md:1174-1176` |
| C9, `Applied:` exception | Holds | `SKILL.md:1198` matches the approve bullet |
| C10, brainstorm offer | Holds; no security bearing | step 5 |

The settled rows A3, A7, C1, C3 and C4 were not reopened; no stated reason was found false.

## Findings

#### 1. A note or a "wait" the owner adds in an answers file after the go is not reported, and the loop starts without it

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1173-1176`, with `:1588-1591`
**Boundary:** B2, B4
**Move:** 4 (check to use), 2 (assumed check elsewhere)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `- An `approve-STEM` entry (step 8), read every iteration until the brief's first run starts, its` (1173, whole line)

> `# 22 | otherwise: H with every file line agreeing, or R1 unrecognized against a recorded H | H ID` (`scripts/lib/dev-cycle-read.sh`, `check_answer` table, truncated at the end)

With one slot, a go often waits for the running loop. If the owner then writes in an answers file, `--check-answer` still prints a bare `keep`, with no PATH:LINE, because the entry already holds an option. Executed on main, entry `Q-130: [1]`, `Applied: Q-130=go`:

```
Q-130: [1] but only docs        → keep Q-130
Q-130: wait, not this week      → keep Q-130
```

The same holds when the go itself came from the file and the owner edits that line to add the note. "Read the whole answer first" tells the session to look for a note, but the output points at none and the entry shows a plain `[1]`, so both of step 10's conditions hold and the loop spends quota on a scope, or at a time, the owner had just changed. The `answers` commit is listed by `--main-log`, but no text says to compare it with a waiting go. The re-read added by pass 2 now promises this case is covered. The reader's behaviour is older than the branch. Confidence is Medium because it needs the owner to use a file for the second word.

**Recommendation:** In the approve bullet, say that while a go waits, the session also looks for that ID's own line in the answers files main holds (the `answers` commits step 7 lists), and treats text there as the note, or as "any other answer", even when `--check-answer` prints `keep`. Text only; no gate change.

#### 2. A [2] given after the first run is never read, later runs still start, and the final message says "dropped next iteration"

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1173`, with `:1588` and `:1670`
**Boundary:** B3, B4
**Move:** 5 (cases the check does not cover)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `read every iteration until the brief's first run starts` (1173, truncated both ends)

> `- a brief's first run (DISPATCHED 0, absent or not) starts only when, on the default branch, its` (1588, whole line)

> `an `approve-STEM` entry's [1] "go, in session", saying whether step 10 started the loop or why not, and its [2] "dropped next iteration"` (1670, truncated both ends)

An owner who sees a loop's spend and answers `Q-130: [2]` on the go entry has it recorded, listed as "dropped next iteration", and given a wakeup by the Wait paragraph. Nothing then acts on it: step 7 stopped reading the entry when the first run started, and step 10 checks the go only for that first run. A send-back or an answered block starts run 2, 3 or 4. Executed with `Dispatched: 1` and the entry at `[2]` on main: `--check-answer` printed `drop Q-130`, `--status` read `open`, and `--start` printed `dispatched 2`. A `[2]` in an answers file is quieter still, since the ID is no longer queried. A12's fix covered the wait before the start, which failed closed; this side spends. "One go covers every run" is the design; the gap is that the withdrawal is accepted and confirmed, then ignored. The owner can still stop a loop by saying so in plain words.

**Recommendation:** Keep reading the entry until the brief closes, and let a `drop` after the first run close the brief as step 6's check does once no loop runs, with no further dispatch. If that is not wanted, the smaller fix is to the label: after the first run, the final message says the `[2]` came too late and asks whether to drop the brief.

#### 3. The offered merge range may span a go entry that is answered [2] but not yet applied

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1666`
**Boundary:** B4, B6
**Move:** 11 (guardrail bypass)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `a range only when it spans no other open entry` (1666, truncated both ends)

A `[2]` given in session lands this iteration and is applied in the next, so its entry is no longer open when the final message offers the merges as a range. If the owner puts `Q-130..132: [1]` in an answers file and the dropped go is Q-131, executed output was `keep Q-130`, `skip Q-131: ... reads drop but ... reads keep`, `keep Q-132`. The brief is not dropped and keeps the slot until the owner edits the range line. It fails closed (nothing starts, and the final message names the line), so the Medium floor does not apply.

**Recommendation:** Say "only when it spans no entry outside the block", open or answered.

## Untested bypass candidates

- A session that judges a note "applied" when its brief edit carries only part of it: judgment, with no artifact to run.
- Another session's land that edits the brief between the go and the start: read in text, covered by the settled A3, not executed.

Dispatched: prose and noted `[1]` in a file after a go (Finding 1); `[2]` after the first run (Finding 2); a range over an answered go (Finding 3); a range over open merge and go entries in a hand-written file (still a go; stated in commit 2f16eca3, so not a finding); a file `[2]` against a session `[1]` (`skip`, so nothing starts).

Probe: `timeout 200 bash /tmp/claude-1000/s/733115392223/scratchpad/sec3/probe.sh`, 2026-12-29T00:47:11Z, exit 0, in its own `mktemp -d` repository at HEAD 2f16eca3's scripts.

## Endorsement Claims

- **Claim:** Step 9 excludes repo text, a loop's report and a task notification as sources of an owner's answer, and excludes a batch for an approve entry.
  **Location:** `skills/dev-cycle/SKILL.md:1512-1524`
  **Evidence:** read-static
  **Verified:** the paragraph as it reads at HEAD.
  **Not verified:** whether a session follows it; `--cycle-diff` takes `--answered` on the session's word (settled, C1).
- **Claim:** With a recorded `Q-NNN=go` and a changed answer of `[2]`, `--check-answer` prints `drop`, so step 10's first-run condition is not met.
  **Location:** `skills/dev-cycle/SKILL.md:1588-1591`
  **Evidence:** executed
  **Verified:** probe B's reader output, and the new test's own case.
  **Not verified:** that the session runs the check before `--start`; the script does not, as probe B shows.
  **route: code-fact-check**

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff changes prose and one bats file, which runs repo scripts with fixed arguments.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A note or "wait" in an answers file after the go goes unreported; the loop starts | Medium | B2, B4 | `skills/dev-cycle/SKILL.md:1173` | Medium |
| 2 | A [2] after the first run is confirmed, then ignored; later runs start | Medium | B3, B4 | `skills/dev-cycle/SKILL.md:1173` | Medium |
| 3 | The offered range may span an answered, unapplied [2] | Low | B4, B6 | `skills/dev-cycle/SKILL.md:1666` | Medium |

## Overall Assessment

Every pass 2 fix does what its row says. What remains is at the edges of the re-read that A12 added: it does not see prose in an answers file, and it ends at the first run while the final message still confirms a later `[2]`. All three findings are fixable in place with a clause each, and none shows an architectural problem. No path was found by which a go is inferred from other words or taken from repo text. The most important one to address is Finding 2, because the owner is told the spend stops when it does not. Beyond these there are no findings within the text and code paths read; endorsement claims are pending execution verification where marked.

## Goal-Alignment Note

**Success criterion (verbatim):** the report saved at that path, structured per the skill.

**Answered:** a go is not inferred or forged by any text path read (exclusion by instruction only, settled as C1). It is reused only within one brief's runs, by design, but cannot be withdrawn after the first (Finding 2). An honest slip can apply it against the owner's later word (Finding 1). What pass 2 opened: no new way to start a loop; Findings 1 and 2 are gaps the A12 fix left at its edges, and Finding 3 is one A13's wording left.

**Out of scope:** a hostile author or loop (S1); the three known points in the brief for this pass (watch Q-498's text, the spend figure, the "If you say no" line).

**Escalate:** nothing. No HALT pattern matched, and nothing contradicts S1 or H1. Findings 1 and 2 need the orchestrator's call, since this is the loop's last pass: a clause each, or an acknowledged row.
