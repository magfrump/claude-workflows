Commit: a6df247a

# Tech Debt Triage: fix/refused-range-line-conflict (advisory)

The diff adds four pieces of debt. None needs to block landing. Item 1 is the only one with a failure cost. Item 2 is cheapest to do now, because the pending fact-check fixes already touch those lines.

I read `check_answer`, `line_commit`, `entry_at` and `ANSWERS_FILE_AWK` whole, plus the file's recent history on main. I ran one probe for item 1 and removed its repos.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Row 26 relies on `entry_at`, which reads "cannot tell" as "not there" | Low | +0 (inert) | Low × High: an approved merge could land after a retraction | Hours | None | Fix opportunistically |
| 2 | Row 26's rule is restated in full outside the contract table | Medium | +2 prose copies to correct per rule change | | Under 1 hour | Pending fact-check fixes | Fix opportunistically |
| 3 | `check_answer` and its contract comment keep growing by special case | Medium | +1 table row and +10 to 20 comment lines per new line shape | | About a day | Next line shape | Defer and monitor |
| 4 | The HINT field now has two meanings | Low | +0 (inert) | | Hours | None | Carry intentionally |

## 1. Row 26 inherits `entry_at`'s fail-open answer

**Location:** `scripts/lib/dev-cycle-read.sh:1646` (new caller), `:1553-1560` (`entry_at`)
**Nature:** error handling; a two-valued return for a three-valued question
**Evidence:**
```
          if [[ -z "$k" ]] || entry_at "$k" "$a"; then
```
```
    r="$(git cat-file blob "$1:$f" 2>/dev/null | env LC_ALL=C awk -v id="$2" "$FENCE_AWK$ANSWER_AWK")" || continue
    case "$r" in open$'\n'*|keep$'\n'*|drop$'\n'*|done$'\n'*|unrecognized$'\n'*) return 0 ;; esac
```
A questions file that is `odd`, `unbalanced`, `quoted` or `dup` at commit K falls through to `return 1`, meaning "no entry".

**Probe (executed):**
1. Q-1 is recorded `[1]`.
2. One commit adds `Q-1..2: [2]` with `hold` under it, and leaves an unclosed fence in `questions.md`.
3. The next commit repairs the fence.
4. `--check-answer Q-1` prints `keep Q-1`, so the retraction is silent.

With `Q-1: [2]` as a single line in the same repo, it prints the conflict skip.

**What is new:** `entry_at` itself is older, and plain ranges against an answered entry already had this gap. The diff adds a second dependent, in a rule whose purpose is to refuse. It also treats the two unknowns differently: a line with no blame date refuses "(H2)", while an unreadable questions file passes. The author states the limit in the table's "Known limits" and in the research doc, so it is known debt, not an oversight.

- **Carrying cost:** Low. It needs a questions file that was malformed at exactly the commit that last changed the range line.
- **Fix:** localized, hours, low risk. Return a distinct status (such as 2) for a file that exists but cannot be read, and have row 26 refuse on it. Row 24's caller should get a deliberate choice too.
- **Urgency triggers:** none imminent. Revisit if a malformed `questions.md` reaches main.
- **Recommendation:** Fix opportunistically. The failure is severe but improbable, and the fix is small. The research doc lists it as "Seen, not changed", so the dev cycle should put it on the roadmap.

**Confidence:** High on behaviour (executed); Medium on probability.
**Legibility-target:** for-orchestrator-synthesis

## 2. The rule is written out in full in several places

**Location:** `scripts/dev-cycle.sh:96-98`, `skills/dev-cycle/SKILL.md:1036-1038`, and `scripts/lib/dev-cycle-read.sh` (Terms text, row 26, the "Why" text)
**Nature:** documentation duplication
**Evidence:** `scripts/dev-cycle.sh`:
```
#             (check_answer's rows 23 to 25 say when); against a recorded
#             keep, drop or done, a range line outside them is a skip when its
#             text starts with another option (row 26), else as a prose line.
#             The lib's check_answer comment lists every case.
```
`skills/dev-cycle/SKILL.md`:
```
`keep`, `drop` or `done`, when its text starts with another option and the entry was on main when the line
was last changed; with the same option or none it leaves the recorded answer standing. A line that only looks like a range (three dots, a dash for the dots, no colon
```
Both passages already point to the lib's comment for every case.

- **Carrying cost:** Medium, because it has already caused defects. The fact-check found both outside copies imprecise on the day they were written. A bats test checks that the table's rows name real tests, but I know of no check that compares these copies with the table.
- **Fix:** two files, under an hour, low risk. Shorten each copy to the safe part plus the pointer, for example: "a refused range line that starts with another option than the recorded one can also be a `skip` (row 26)". Drop the reach, same-option and no-option clauses.
- **Urgency trigger:** those two sentences are about to be edited for the fact-check. Adding the missing cases would make the copies longer; cutting them removes the drift.
- **Recommendation:** Fix opportunistically, in that same edit.

**Confidence:** High
**Legibility-target:** for-author

## 3. `check_answer` grows by one special case per line shape

**Location:** `scripts/lib/dev-cycle-read.sh:1376-1678`
**Nature:** structural
**Evidence (measured, main to a6df247a):** the function went from 106 to 116 lines, and its contract comment from 166 to 187. The ordering text now reads:
```
# The first row that matches decides, with five qualifiers: rows 3-9 are
```
It was "four qualifiers" on main. The new branch sits three levels deep inside the row walk, and its result depends on where it sits relative to rows 17 to 20.

- **Carrying cost:** Medium. The file has had 28 commits on main since 2026-11-20, several of them review-pass fixes to range handling. The table and its pinned tests keep it manageable, but a safe edit means holding the row order in mind.
- **Fix:** about a day, medium risk. The natural seam is a helper that takes a range row and returns one of: refuse with text, not a line for this entry, or treat as prose. It can be done alone. The exact-output tests would catch regressions.
- **Urgency trigger:** the next new range shape or refusal reason. The research doc names one candidate: `Q-1..2:` with the option on the next line.
- **Recommendation:** Defer and monitor. Extract the helper before adding row 27, not in this branch. This diff's own share is modest and follows the existing pattern.

**Confidence:** High on size; Medium on effort.
**Legibility-target:** for-orchestrator-synthesis

## 4. HINT means two things

**Location:** `scripts/lib/dev-cycle-read.sh:1277` (set), `:1650` (cleared), `:1660` (row 18's reader)
**Nature:** overloaded field
**Evidence:**
```
      a += 0; b += 0; pend = 0; hint[nrows + 1] = option(r)
```
```
        res=unrecognized; t=""; rw=" (a range line that $why)"
```
For a bare line, HINT is the next line's option. For a range line it is the line's own option. The `t=""` stops row 18 from printing its bare-line message for a range that does not reach the entry. No comment at that line says so; the research doc's Gotchas do.

- **Carrying cost:** Low. Reusing the field avoids an eighth column and is documented where the row format is defined.
- **Fix:** hours for a separate field, with parsing risk because HINT must stay the last column.
- **Urgency trigger:** a third meaning for the field.
- **Recommendation:** Carry intentionally. A short comment beside `t=""` ("else row 18 reads it as a bare line's next line") gets most of the benefit.

**Confidence:** High
**Legibility-target:** for-author

## Recommended order

1. Item 2, plus item 4's one-line comment, with the pending fact-check fixes.
2. Item 1, as a small roadmap item.
3. Item 3, only when a new line shape is about to be added.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique structured per the tech-debt-triage skill, returned whole in your final message, with a line `Commit: a6df247a` at the top. Keep it short: only debt this diff adds or makes worse."
- **Answered:** yes. Four items, each added or made worse by this diff, each with a fix-or-carry recommendation.
- **Out of scope:** the fact-check items already being fixed, except that item 2 suggests shortening two of them instead of extending them; older debt this diff does not touch; new range shapes. I ran no test suites.
- **Escalate:** nothing blocks landing. One call for the orchestrator: whether item 1's demonstrated silent `keep` stays a stated limit with a roadmap item (my recommendation) or is closed in this branch, given that the branch's purpose is constraint H2.
