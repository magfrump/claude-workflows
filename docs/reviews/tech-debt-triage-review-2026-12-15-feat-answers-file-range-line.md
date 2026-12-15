Commit: 1aa2088d

# Tech-debt triage: feat/answers-file-range-line (review pass 3 of 3, advisory)

**Verdict.** None of this debt blocks the merge. The main item is that `check_answer` keeps growing. Each brief that touches the reader adds about 10 lines to it and one or more rows to its table, and the research doc already lists five more candidate extensions. One cross-row defect has already come from this growth: FC-1, where row 20's cause text names the wrong line. Recommendation: break up the walk loop when the next reader brief starts, not on this branch. The rest is either worth carrying or a one-line fix (FC-2's false mechanism sentence).

Measured with `git show REV:scripts/lib/dev-cycle-read.sh` (script at /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/debt/measure.sh):

| Revision | check_answer body | Comment above it | Table rows | Locals | Lines >160 chars (longest) |
|---|---|---|---|---|---|
| 9e4ba17b (2026-11-20) | 54 | (no table) | — | — | — |
| a0d0975d (2026-12-02) | 64 | — | — | — | — |
| bd211152 (2026-12-02) | 67 | 82 | 21 | — | 2 (180) |
| bccd0142 / main (2026-12-09 to 12-15) | 74 | 93 | 22 | 23 | 3 (186) |
| HEAD 1aa2088d | 99 | 153 | 25 | 29 | 6 (327) |

Other growth on the branch:
- `ANSWERS_FILE_AWK`: body 16 → 29 lines, comment 13 → 30.
- The "Why / Known limits" block: 17 → 40 lines.
- t21 and t22: 72 and 64 lines, the two largest of 116 tests in `dev-cycle.bats` (mean 19).

---

## Tech Debt Triage: check_answer is one walk loop carrying six rows' state through flags

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1507`, `:1380-1384`, `:1552-1601` (check_answer, :1506-1604)
**Evidence:**
> `  local - a="$1" f e r hit="" where="" n why head="" opened="" rec="" cl="" x row id p l res d c k t src="" fr="" near="" own="" rw fw="" cw=""; set -o pipefail  # as brief_fields`

> `# The first row that matches decides, with four qualifiers: rows 3-9 are`
> `# checked file by file (all of questions.md before the archive); rows 16-18 are`
> `# checked line by line, each line against all three in order; rows 23 and 24`
> `# are checked with them, for each line after row 16 and before row 17; row 25`
> `# after the last line, then rows 19 and 20. The last column names the tests that pin the row (the legend below).`

> `        res=unrecognized; rw=" (a range line that $why)"`
> `        [[ "$rec" != "$a: ["[123]"] (from $p:"* ]] || cw="$p:$l, a range line, $why"  # row 20's cause`

(excerpt ends :1580; enclosing check_answer() continues to :1604, read. `cw` is first used at :1600 in row 20's echo.)

**Confidence:** High (sizes measured; the defect is FC-1, executed 3 of 3)
**Legibility-target:** for-author
**Nature:** structural. One function, one long loop. Per-row state is passed between rows through flags (`own`, `near`, `rw`, `fw`, `cw`, `cl`, `src`, `fr`). The table's row numbers now follow the order rows were added, not the order they are checked.
**Cost of Deferral:** `+~10 body lines and +1 to 3 table rows per brief that touches the reader`. That has been about one brief a week since 2026-11-20 (54 → 99 lines over 4 briefs).
**Failure Cost:** `Low × High`. A cross-row slip in the shared loop could read keep (a merge approval) the owner never gave. Every interaction found so far (FC-1, and pass 2's A11) failed closed.

### Carrying Cost: Medium
The rule "the first matching row decides" now needs four qualifiers to say when each row is actually checked: rows 23 and 24 run between 16 and 17, and row 25 runs before 19 and 20. A reader can no longer go down the table in order. This debt has already caused a defect. Row 20's cause variable `cw` is set inside the range branch and keyed on the cited file, not the cited line. In two cases it prints another line's reason (FC-1). The same class of bug turned up in pass 2 (A11). There is also merge friction: `feat/git-exec-state-answer-filter` (not merged) edits the same table rows 21 and 22 and the same legend (t20).

### Fix Cost
- **Scope:** localized to `check_answer` plus a new helper or two in the same file. Callers don't change: the printed output is the contract, and t1–t22 plus the contract-table test pin it.
- **Effort:** a few hours of code. The real cost is a full review-fix loop, because `scripts/lib/` is gate code under the self-merge floor. That makes it days.
- **Risk:** medium. A refactor of the merge-approval reader can quietly change which row wins. The existing tests pin every row's output, which keeps this manageable.
- **Incremental?** yes. Pull the range verdict (:1566-1582) into a function that returns `why`. Collect the near line and `own` in a pre-pass. Then put the table rows in evaluation order.

### Urgency Triggers
- The research doc's "For the dev cycle" section lists five candidate extensions to this reader: the presence rule for single lines, lists and worded ranges, a mention rule, lifting row 24, and bullet lines. Each one adds rows and state to this loop.
- `feat/git-exec-state-answer-filter` merging adds a second consumer that filters on `check_answer`'s output, so the contract gets more expensive to change.

### Recommendation

**Recommendation:** Fix opportunistically

Make the split the first step of the next brief that adds a row to `check_answer`, while that brief is paying for a gate-code review loop anyway. Don't do it on this branch: its review cap is reached, and a refactor here would need its own three passes. If none of the five listed extensions is briefed by the time the table reaches 28 rows, record it as a roadmap item.

---

## Tech Debt Triage: a second (and third) answer-reading path, one for each line kind

**Severity:** Low
**Location:** `scripts/lib/dev-cycle-read.sh:1259-1280` (ANSWERS_FILE_AWK, :1258-1286); `:1566-1582` (check_answer); `:1486-1503` (ans_names, entry_at)
**Evidence:**
> `function note() { if (rp) sub(/[^\t]+$/, "noted", rows[rp]); rp = 0 }`

> `fence($0) { pend = 0; note(); next }`

> `      rp = (rows[nrows] ~ /\t(keep|drop|done)$/) ? nrows : 0; next`

> `  if (t ~ /^Q-[0123456789]+[ \t]*(\.+|-+|\342\200\223|\342\200\224)[ \t]*((Q-?)?[0123456789]|:)/) { rows[++nrows] = "~\t" NR "\tnear"; hint[nrows] = ""; pend = 0; rp = 0; next }`

(excerpt ends :1278; enclosing ANSWERS_FILE_AWK continues to :1286, read)

**Confidence:** High
**Legibility-target:** for-author
**Nature:** structural, from duplication. The awk now has three line parsers: single, range and near. They share hand-reset state (`pend`, `rp`, `hint[]`). The "noted" rule only holds if every branch, and the fence rule, resets `rp` or calls `note()`. On the shell side, a range takes its own path: it remaps `res`, checks presence through `entry_at` (a third git read), and matches by number where a single line matches by string (C5, already acknowledged, not re-filed). The `ANS_ROWS` ID field is overloaded three ways (ID, `LO..HI`, `~`). I checked: `check_answer` is its only reader. `approval-reask-scan.sh`, `board-collect.sh` and `rubric-check.sh` only call `answers_index`.
**Cost of Deferral:** `+0 — inert` until someone adds a fourth line kind.

### Carrying Cost: Low
The code is compact and t21/t22 pin it: each state reset is exercised (the fence, the bare line, the range under a range). The cost is that you have to understand the reset choreography before adding a line kind. Nothing here has caused a defect.

### Fix Cost
- **Scope:** localized (`ANSWERS_FILE_AWK`, and how `check_answer` dispatches row kinds)
- **Effort:** hours of code, days with the review loop it requires
- **Risk:** low to medium. Moving the state resets can change `noted` and HINT behaviour, which t7/t21/t22 pin.
- **Incremental?** yes

### Urgency Triggers
- A brief for lists (`Q-463, Q-464: [1]`) or worded ranges, both on the research doc's roadmap list, would add a fourth parser to the same state machine.

### Recommendation

**Recommendation:** Carry intentionally

Revisit when a fourth line kind is briefed. At that point, change the awk to classify the line first and then run one shared post-step (reset `pend`/`rp`, call `note()`), so a new kind can't forget a reset.

---

## Tech Debt Triage: the reader's rules are restated in five places, and the prose is drifting

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1452-1474` (Why / Known limits), `:1240-1256` (ANSWERS_FILE_AWK comment); `scripts/dev-cycle.sh:89-95`; `skills/dev-cycle/SKILL.md:1026-1034`; `docs/working/research-2026-12-15-answers-file-range-line.md` (pre-mortem, "For the dev cycle")
**Evidence:**
> `# default branch when its file was last changed. A single line has no such`
> `# rule, but one in another file does not lift row 24 (the range's row is met`
> `# first): the remedy is in the range's file. Known limits: any later change of that file, to another line too, lets`

> `#             A range line there, "Q-A..B: [N]" (or "Q-A..Q-B: [N]"), is that`

> `drop or done is a `skip`. A range line, `Q-A..B: [N]` or `Q-A..Q-B: [N]`, is read as that`

**Confidence:** High for the drift (FC-2, FC-4, FC-5 and FC-6 were each found by 2 or 3 of the 3 fact-check runs). Medium for the rate.
**Legibility-target:** for-author
**Nature:** documentation duplication. The same limits appear in the table rows, a 40-line "Why / Known limits" block (17 on main), the awk comment, the `--check-answer` header, SKILL step 7 and the research doc. Each copy words them a little differently.
**Cost of Deferral:** `+2 to 4 doc-accuracy findings per review pass on the reader`. Pass 2 had claims 16, 17, 34 and 35, all fixed in 5af9ef61. Pass 3 has FC-2, FC-4, FC-5 and FC-6.

### Carrying Cost: Medium
This has already produced defects in the docs. The quoted "met first" sentence gives a false mechanism (FC-2: `ANS_ROWS` is in tree order of paths). The "seen only there" sentence is too strong in both directions (FC-4). The research doc's row references have gone stale (FC-5, FC-6). Every review pass spends fact-check claims and fix-commit lines on this prose instead of the code. The cost is review attention; nothing has misread an answer because of it.

### Fix Cost
- **Scope:** comments and docs in 3 files. No code.
- **Effort:** hours, but `skills/dev-cycle/` and `scripts/lib/` are gate code, so it rides a review loop.
- **Risk:** low. The contract-table test checks labels, not prose.
- **Incremental?** yes. FC-2's sentence is a trivial in-place fix: drop "(the range's row is met first)", or replace it with "rows 23 and 24 return for every range row reached". Brief criterion 9 requires SKILL step 7 to keep the form and its limits, so that copy has to stay.

### Urgency Triggers
- none identified beyond the next reader brief, which will add more rows to all five copies

### Recommendation

**Recommendation:** Fix opportunistically

When the next reader brief lands, make the table rows the one place a rule lives. Cut the "Known limits" block to just the limits no row states, and have the `--check-answer` header point to the table instead of restating the limits. FC-2's false mechanism sentence is a one-line comment fix that can go into this branch's last fix round if the orchestrator is fixing FC-1 anyway.

---

## Tech Debt Triage: t21 and t22 are long sequential scenarios on a mutating fixture

**Severity:** Low
**Location:** `test/scripts/dev-cycle.bats:1173-1244` (t21), `:1246-1309` (t22)
**Evidence:**
> `    sed -i '4s/^$/thanks, merged/' "$F"; af_commit 2026-10-13 thanks`

> `    sed -i -e 's/^Q-463\.\.469: \[1\]$/Q-464..469: [1]/' -e 's/^Q-470: \[1\]$/Q-465: [2]/' "$F"; af_commit 2026-10-14 narrow`

(excerpts end :1230 and :1235; enclosing t21 continues to :1244, read)

**Confidence:** High
**Legibility-target:** for-author
**Nature:** testing. The two tests are the largest in the suite (72 and 64 lines against a mean of 19). t21 makes 10 commits and 9 `--check-answer` runs. t22 makes 7 commits and 8 runs, plus 17 more inside its loops. Each step edits the previous step's fixture, sometimes by line number (`4s/...`). An early failure hides every later assertion. t21 grew from 58 to 72 lines and t22 from 46 to 64 over the two fix rounds.
**Cost of Deferral:** `+~10 lines per review round that touches range behaviour`. That's the branch's own rate; it stops when the branch merges.

### Carrying Cost: Low
Both run in 3.1 s together (measured). Each failure echoes the line under test and the full output. The contract-table legend pins rows to these two whole tests, so splitting them means renaming legend lines (the test enforces that each prefix starts exactly one title). The line-number `sed` edits are the brittle part: a fixture line added above line 4 breaks them in a way that's confusing to debug.

### Fix Cost
- **Scope:** one test file, plus the legend lines in the lib comment
- **Effort:** hours
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- none identified. It becomes worth doing when a future reader brief appends more steps to t21/t22 instead of adding a new case.

### Recommendation

**Recommendation:** Carry intentionally

These tests are slow to read, not slow to run, and they pin every row. When the next brief touches them, replace the `4s/...` line-address edits with pattern edits, and add new scenarios as new `@test` cases with their own legend labels rather than more steps on these two.

---

## Coverage note

**Severity:** Informational
**Location:** n/a
**Evidence:** n/a (no located claim)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Not re-filed, because the rubric records reasons for them and I don't find those reasons wrong: C11 and C12 (`entry_at` and `ans_names` cost), C5 (number vs string identity), A3 and A10. The only debt here that has already produced a behavioural defect is the first triage's (FC-1). Whether to fix FC-1 on this branch is the orchestrator's call under the fact-check escalation, not a tech-debt call.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| 1 | `check_answer` as one walk loop with cross-row flags; table order is no longer evaluation order | Medium | +~10 body lines, +1 to 3 rows per reader brief (~weekly) | Low × High — a cross-row slip could read a merge approval; so far fails closed | Days (review loop) | Next reader brief (5 candidates listed) | Fix opportunistically |
| 2 | Three awk line parsers with hand-reset shared state; a range-only shell path | Low | +0 (inert) |  | Days (review loop) | A fourth line kind | Carry intentionally |
| 3 | Rules restated in five places; prose drifts (FC-2, FC-4 to FC-6) | Medium | +2 to 4 doc findings per review pass |  | Hours (+ review loop) | None | Fix opportunistically |
| 4 | t21/t22 long sequential scenarios with line-number fixture edits | Low | +~10 lines per review round (branch-local) |  | Hours | None | Carry intentionally |

### Recommended Order
Do 1 and 3 together, as the first step of the next brief that adds a `check_answer` row: put the table in evaluation order, pull out the range verdict and the near pre-pass, and make the table the single statement of each rule. That way one gate-code review loop covers both. Do 2 inside that work if the brief adds a line kind. Fold 4 in when that brief writes its tests. The only piece worth doing before this merge is FC-2's one-sentence comment fix, and only if a fix round runs for FC-1 anyway.

## Goal-Alignment Note
- Success criterion (restated verbatim): a tech-debt triage in the tech-debt-triage skill's format, returned as your final message, each finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes — all four named areas triaged with measured growth across main/HEAD and history; no item blocks merge.
- Out of scope: FC-1's fix itself (orchestrator escalation, not debt); acknowledged rubric items (C5, C11, C12, A3, A10) not re-filed.
- Escalate: FC-2's false "met first" mechanism is a trivial comment fix if a fix round runs for FC-1; suggest the cycle add a roadmap rider "split check_answer's walk before the next reader row".
- Decisions I made: Severity mirrors carrying cost (the skill has no severity scale); counted "growth rate" from the five revisions where check_answer's body changed (9e4ba17b → HEAD).
