Commit: a6310a79

# API Consistency Review — fix/spend-figures-one-meaning (confirming pass)

**Scope:** `git diff main...HEAD`, full branch: the `loop-spend.py` command line, output and exit codes; the `spent:` line; dev-cycle steps 7 to 10
**Date:** 2026-12-29
**Based on:** fc-summary.md (merged fact-check at a6310a79)

I read the text and ran the step 7 search on the branch's records and on main's. I did not simulate a cycle. Findings 1 and 2 come from reading the rules against each other.

### Baseline Conventions
- Record lines are `STEM verb N, key value`, with `?` for an unknown value and `+` for "at least".
- Each field can be `?` on its own, so readers must name the field they test. Main does: "leaving out one whose W is `?`" (`main:skills/dev-cycle/SKILL.md:1302`).
- `loop-spend.py` prints two lines and exits 0, prints `? REASON` and exits 1, or exits 2 on bad arguments. This is unchanged.
- Cycles run the installed skill: `~/.claude/skills` links to `/opt/claude-workflows/skills`. Its text is still the old form after this lands, until the image is released.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `STEM run N spent:` | record field | `STEM dispatched N`, `STEM spent:` | `skills/dev-cycle/SKILL.md:1523`, `docs/working/cycles/cycle-2026-12-29.md` | Consistent |
| `, ended DATE` | record field | `ended UTC TIME`, `notified UTC ENDTIME` | `skills/dev-cycle/SKILL.md:1520,1523` | Consistent in shape; the missing time zone is already in the fact-check |
| `last context C tokens` | placeholder | `last context N tokens` | `main:skills/dev-cycle/SKILL.md:891` | Consistent; avoids a clash with run N |
| New `? REASON` texts | error text | `? 0 logs for agent X` | `scripts/loop-spend.py:245` | Consistent |

### Findings

#### 1. Step 8 leaves out a build whose W is known, because TOOLS or MINUTES reads `?`

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1310` (against `:897-898`, `:901`)
**Move:** Nullability contract (8), asymmetry (7)
**Confidence:** High on the text; Medium that an agent reads it literally
**Legibility-target:** for-author

**Evidence:**
```
leave out a build with a run, from 1 to its last, that reads `?` or has no line
```
```
TOOLS and MINUTES from the notification
(`?` when not known)
```

- **Situation:** a build ends after its session closed. The next session logs it, as this change intends. It has no notification, so the line reads `x run 1 spent: 4.64M weighted (22.76M raw), 12 agents, ? tools, ? min, small`.
- **Result:** step 7 adds its W to `Spent today` as a plain figure, since `:901` tests "the W of one". Step 8 tests the whole run, and that run "reads `?`", so the build is dropped from the size figures. These are the builds the change set out to count.
- **Regression:** main says "one whose W is `?`". The earlier review of `feat/loop-spend-count` raised this same ambiguity (its API review, the finding on `SKILL.md:893` and `:1300`).

**Recommendation:** "leave out a build with a run, from 1 to its last, whose W is `?` or that has no line". Update the matching assertion in `test/scripts/build-loop-orchestrator.bats`.

#### 2. A second run logged by the old text is read as run 1's, then logged again

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:893`
**Move:** Consumer contract (3), versioning (6)
**Confidence:** Medium (the mechanism is certain; it needs a send-back before the image release)
**Legibility-target:** for-author

**Evidence:**
```
A `spent:` line with no run number is run 1's.
```

- **Why the rule can fail:** it holds for every unnumbered line in today's records. The installed skill keeps writing `STEM spent:` for every run until the next image release. Repos on an older image do the same.
- **Situation:** a build is sent back and its run 2 ends before the release. The old text logs `x spent: A`, then `x spent: B`.
- **Result:** the new text reads both as run 1's, finds run 2 "ended with no line", and logs `x run 2 spent: B`. The build's sum can become A+2B. If it is the same day, `Spent today` also counts B twice.
- **Likelihood:** send-backs are ordinary. Main's older records hold at least 15 `dispatched 2` to `4` lines with a task ID.

**Recommendation:** "A brief's `spent:` lines with no run number are its runs' in order, the first run 1's." This covers today's lines too. It would misnumber only if the old text had also missed an earlier run.

#### 3. "Its go question" and "builds of that size" are undefined when a brief was asked about twice

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:898`, `:1309-1310`
**Move:** Asymmetry (7)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
SIZE from its go question, step 8 (`?` when that has no `**Size:**` line)
```
```
then the weighted tokens of the newest builds of that size, up to
three, whose brief reads `done`, each the sum of its runs' W
```

A build that grew "clearly larger than its `**Size:**` line said" gets a `reapprove-N-STEM` entry with its own size line. Run 1 can then read `small` and run 2 `large`. Step 8 has one sum and two sizes, so two cycles can file the build differently. Filed under `small`, it inflates that figure.

**Recommendation:** Say that a build's size is its last run's, and that SIZE comes from the brief's newest go question.

#### 4. The `?` form has no value for C when there was no notification

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:899-900`
**Move:** Nullability contract (8)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
write `STEM run N spent: ? (REASON; last context C tokens), TOOLS tools, MINUTES min, SIZE`, C the
notification's token figure
```

A run from a closed session can now reach this line with no notification. The `(`?` when not known)` rule names only TOOLS and MINUTES. A cold reader will probably write `?` anyway, and no step reads C.

**Recommendation:** Optional: "C the notification's token figure (`?` too when not known)".

### Steps 7 to 10, other cases traced
- **Land refused after logging:** the line never reaches main, so the next iteration logs the run again. No loss and no double count.
- **Several builds on one `7.` line:** the search prints them as one row, with every figure present.
- **Not-started dispatch:** the search omits it, so it is never logged. Step 8 then leaves the build out, on the safe side.
- **Dropped, stalled or taken-over run:** each meets one of the "has ended" conditions. A run still live elsewhere is logged with `+`, as the research doc says.
- **Go, hold and "no" sentences:** untouched. The skill diff has three hunks (step 7 **Spend**, the size line, step 9's reading list), and none changes an option, item or answer rule.

### What Looks Good
- The command line, both output lines and the exit codes keep their shape, so the installed script and the new skill text work together. `[unverified — submitted as claim]`
- One search serves steps 7 and 8, and step 9's list of who may read old records points to it. `[unverified — submitted as claim]`
- The go, hold and "no" sentences are unchanged from main. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Step 8 drops a build for a `?` that is not W | Inconsistent | `skills/dev-cycle/SKILL.md:1310` | High (text) |
| 2 | Old-form line of a later run is read as run 1's, then logged again | Inconsistent | `skills/dev-cycle/SKILL.md:893` | Medium |
| 3 | Size undefined after a second go question | Minor | `skills/dev-cycle/SKILL.md:898`, `:1309` | Medium |
| 4 | C has no value without a notification | Informational | `skills/dev-cycle/SKILL.md:899` | High |

### Overall Assessment
The script's interface is consistent and breaks no consumer. The problems are in the `spent:` line's contract, and each is fixable in place with a few words. Finding 1 should be fixed before landing: it undoes an earlier fix and works against this change's own goal. Finding 2 gives a wrong number only in the window before the image release, but one sentence closes it.

### Goal-Alignment Note
- **Success criterion:** "a critique structured per the api-consistency-reviewer skill, each finding with severity, location, verbatim evidence, confidence and a Legibility-target tag."
- **Answered:** yes. Logged twice or a wrong number: finding 2. Two steps reading one line differently: finding 1. Never logged: no new case beyond those in the fact-check and the research doc. Go, hold and "no" sentences: untouched.
- **Out of scope:** the script's counting in unlinked folders, and the local or UTC day (both in the fact-check).
- **Escalate:** none.
