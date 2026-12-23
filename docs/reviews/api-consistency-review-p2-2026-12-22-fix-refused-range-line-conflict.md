Commit: dc0a1cb9

# API Consistency Review — fix/refused-range-line-conflict

**Scope:** `git diff main...HEAD` at dc0a1cb9 (full branch; docs/reviews/ is context only)
**Date:** 2026-12-22
**Based on:** the Stage 1 fact-check summary in shared4.md, plus my own old/new probe

No Breaking findings. One Inconsistent, three Minor, one Informational.

### Baseline Conventions

- `check_answer` prints one line, exit 0. The first word is the class: `keep|drop|done|unrecognized|open|skip`. A skip is `skip ID: REASON`. Consumers match the class or the whole line, and quote REASON to the owner unparsed.
- A bare `OPTION ID` means the entry is marked ANSWERED. ` from PATH:LINE` means it is open and a file answers it. `answer_word` is the only parser of that suffix.
- Conflict skips against a recorded answer start `its entry in W reads H but P:L ...` (rows 18, 19). Range reasons appear as `(a range line that WHY)` in row 17 and as `P:L, a range line, WHY` in rows 20 and 23.
- A skip names its real cause. Row 20 was built to name the refused range line instead of "deleted, changed, or the file gone".
- Each contract-table row has a number, a condition, the printed text and test labels. A bats case checks that every label has a legend line.
- Three-way shell helpers return 0 for yes, 1 for a known no, and 2 for could not be determined (`scripts/build-loop.sh:1581-1600`, including `merge_result`).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| Row 26, `skip ID: its entry in W reads H but P:L has HINT (a range line that WHY)` | printed line | rows 17, 18, 19 | `scripts/lib/dev-cycle-read.sh:1431-1433` | Consistent: row 18's "has" for a hint, row 17's parenthetical |
| `entry_at` return 2 | return code | `merge_result`, `inserts_only` callers | `scripts/build-loop.sh:1581-1600` | Consistent |
| `t23`, `t24` | test label | `t19` to `t22` | `scripts/lib/dev-cycle-read.sh:1450-1472` | Consistent; the legend test passes |
| `HINT` on range rows | row field | `HINT` on bare-line rows | `scripts/lib/dev-cycle-read.sh:1236-1252` | Consistent: same field, position and "can only refuse" rule |
| ", and at its last change (commit K) a questions file cannot be read, so it may be for ID" | reason text | row 24's "(commit K, its first 12 characters)" | `scripts/lib/dev-cycle-read.sh:1438` | Wording is consistent; its use across rows is not (F1) |

The diff adds no flag, mode or result word.

### Findings

#### F1. One cause, a questions file unreadable at the line's commit, is reported three ways

**Severity:** Inconsistent
**Location:** `scripts/lib/dev-cycle-read.sh:1649` (rows 19 and 24), against `:1658-1661` (row 26)
**Move:** 4 (error consistency), 7 (asymmetry)
**Confidence:** High (executed)
**Legibility-target:** the owner, who reads the reason through the board, the merge refusal and the final message

`entry_at` can now say "cannot be told" (2), but only row 26 passes that on. I ran one fixture: a plain `Q-1..4: [2]`, committed while questions.md had an unclosed fence that was repaired in the next commit.

- **Answered `[1]`, plain range (row 19):** `skip Q-1: its entry in docs/working/questions.md reads keep but docs/human-author/answers-10-13-26.txt:1 reads drop`. Nothing says the line's reach is unknown.
- **Open entry, plain range (row 24):** `... reaches Q-4, but its entry was not in a questions file when that line was last changed (commit a6635f3ed8fc) ...`. The entry was in that file, so the reason is false. Main prints the same text, but before this branch the code could not tell the two cases apart.
- **Answered `[1]`, refused range (row 26):** adds `..., and at its last change (commit a6635f3ed8fc) a questions file cannot be read, so it may be for Q-1`.

All three refuse, so no gate is unsafe. The cost is an owner looking for an entry that was never missing, or seeing a conflict without learning it may be about another question.

**Recommendation:** Keep `entry_at`'s code at line 1649.
- On 2 with an open entry, set `unr` to a reason such as "..., and a questions file cannot be read at that line's last change (commit K), so whether its entry was there cannot be told".
- On 2 with an answered entry, set `rw` to a short note and have row 19 print it (`$fr$fw`, as row 17 does).
- Update the printed-text cells of rows 19 and 24, and add an open-entry case to t23.

If you want the smallest change, fix row 24 alone: it is the only one of the three that is false.

#### F2. A plain range line of unknown reach changes two other readings, and the usage text and skill do not say so

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:91-99`; `skills/dev-cycle/SKILL.md:1029-1037`; cause at `scripts/lib/dev-cycle-read.sh:1649`
**Move:** 3 (consumer contract, documentation and test drift)
**Confidence:** High (executed on old and new)
**Legibility-target:** the dev-cycle agent, and maintainers of callers

The branch presents its contract change as "row 26 adds a skip". The same fixture shows two more changes for plain lines:

| Entry | Old | New |
|---|---|---|
| ANSWERED, `Q-2: [2] (from ...:1)` | row 20 `skip` | `drop Q-2` |
| ANSWERED, `Q-3: seen` | `unrecognized Q-3` | row 19 `skip` |

- **First row:** a refusal becomes an acceptance. With `[1]` in place of `[2]`, `approval()` and `ges_baseline` would take the result. The reading is defensible, because the cited line does hold that option.
- **Second row:** step 7 re-dispatches a blocked entry on `unrecognized` but not on `skip`, so the routing changes.
- **Docs:** the lib's Terms paragraph covers it ("where that cannot be told, it reaches an answered entry and no open one"). The usage text and the skill still say a range is read only for an entry that was on main when the line last changed.
- **Tests:** t23 covers only the differing-option case for a plain line.

**Recommendation:** Add one clause to both texts, for example "(for an answered entry, also when that cannot be told)". Add two t23 assertions, for the same option cited by a closing line and for a prose-answered entry. List both changes in the research doc's Callers section. Whether skip-to-keep is acceptable is already escalated to security.

#### F3. The skill's "such a refused range line ... counts as prose otherwise" also covers lines that are no line at all

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1036-1037`
**Move:** 3 (documentation drift)
**Confidence:** Medium (read, not executed)
**Legibility-target:** the dev-cycle agent

"Such" refers back to every condition in the sentence before it, including "for an entry that was on main when that line was last changed". A plain range failing only that condition is passed over (`continue` at `:1649`; Terms: "a file line for no ID's reading"). It is not prose. The difference matters because prose can still disagree with another file line (row 17), while a passed-over line cannot. The new usage text gets this right with "refused for its text, order, width or date".

**Recommendation:** Reuse the usage wording: "a range line refused for its text, order, width or date is a `skip` when ...; it counts as prose otherwise. A plain range line that does not reach the entry is not read for it."

#### F4. The range-line design doc's Presence row and its new note leave out the plain-line case

**Severity:** Minor
**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:67` and the "(Changed 2026-12-22 ...)" note below the table
**Move:** 3 (documentation drift; builds on the fact-check's Stale verdict)
**Confidence:** High
**Legibility-target:** maintainers

The Presence row still says a range counts "only if" the entry was in a questions file at that commit. The added note covers refused lines only, so this doc and the lib's Terms paragraph now disagree about answered entries.

**Recommendation:** Add a sentence to the note: "For an answered entry, a plain range line also counts when a questions file cannot be read at that commit."

#### F5. Row 26's skip gives no way out, and the remedy row 24 teaches does not clear it

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1661`; `skills/dev-cycle/SKILL.md:1036`
**Move:** 4 (error helpfulness)
**Confidence:** High (executed)
**Legibility-target:** the owner

Row 24 ends "(a line of its own, ID: [N], answers it)". An owner who tries that after a row 26 skip still gets a skip: adding `Q-1: [1]` below the refused line left it standing. The Known limits comment says so, but the owner never sees that comment. Rows 18 and 19 give no remedy either, so this is not a deviation. Main also skipped in the own-line case, through row 17.

**Recommendation:** Optional. Add to the skill sentence that the owner clears it by removing or correcting that range line, not by adding a line. Take the exact wording from the fact-check's correction of the known limit, since a cited line needs the recorded option alone.

### What Looks Good

- **No new shape for callers.** The result is still `skip ID: ...`. By reading, `approval()`, `ges_baseline`, `file_cleared`, the board listing, `board.sh answer`, `rubric-check.sh` and `approval-reask-scan.sh` all handle it in their existing skip or default branch.
- **The keep-to-skip change is intended and fails closed.** It joins the existing rows 18 and 19 family, so it needs no separate versioning step.
- **Both options and the reason are in one line.** Checking row 26 before row 17 keeps the message the same whichever file line comes first.
- **`entry_at`'s three results** follow the repo's return-code convention, and both call sites handle all three.
- **The bare-result note** now lists `unrecognized ID`, matching what `ges_baseline` already matched.
- **The board guide needs no edit.** Its "or two answers for it disagree" already covers the new skip.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | One cause reported three ways; row 24's reason is false | Inconsistent | `scripts/lib/dev-cycle-read.sh:1649` | High |
| F2 | Two more reading changes missing from usage, skill and tests | Minor | `scripts/dev-cycle.sh:91-99`, `skills/dev-cycle/SKILL.md:1029-1037` | High |
| F3 | "Such a refused range line" covers too much | Minor | `skills/dev-cycle/SKILL.md:1036-1037` | Medium |
| F4 | Design doc's Presence row is stale for answered entries | Minor | `docs/working/research-2026-12-15-answers-file-range-line.md:67` | High |
| F5 | Skip names no remedy | Informational | `scripts/lib/dev-cycle-read.sh:1661` | High |

### Overall Assessment

The change fits the reader's existing interface: same result words, same skip phrasing, same table and test-label structure, and no consumer needs editing. The weak spot is the second change it carries, the "cannot be told" result. It is fully reported in row 26 but not in rows 19 and 24, and it is described in the lib comment but not in the usage text or the skill. All of it can be fixed in place with small message, prose and test edits.

### Endorsement claims (relied on, not executed)

- The consumers' handling of the new skip was read, not run, except `--approved`. Its new bats case passes.
- `ges_baseline`'s refusal rests on reading the code. I did not run the changed `git-exec-state.bats` corpus case.
- That a cited `[1]` going from skip to `keep` would pass `approval()` and `ges_baseline` is inferred from the `[2]` probe plus reading both callers.
- F3's claim that a non-reaching plain range is passed over for an answered entry rests on reading `:1649`.
- The symlink-at-K case and the advisory rubric check are taken from the fact-check summary.

**Executed:** the old/new `--check-answer` probe on three fixture states; the new `dev-cycle.bats` case; the contract-table case; the new `build-loop-merge.bats` case. All three bats cases pass. The checkout is unchanged and none of my probes is still running. One probe under `c2/6NhEHM` was running when I finished; it is not mine and I left it alone.

### Goal-Alignment Note

- **Success criterion:** an API-consistency review in the skill's format, returned whole, with `Commit: dc0a1cb9` as its first line, and every finding with severity, file:line, evidence and a fix.
- **Answered:** yes, for the printed lines, the contract table, `entry_at`'s return codes, the usage text, the skill sentence and the callers in scripts/.
- **Out of scope:** new range shapes, reading a refused range as an answer, timing, and the decision-log row 76 text.
- **Escalate:** to security, whether the skip-to-keep change in F2 is acceptable (already escalated by the fact-check). Nothing needs the owner.
