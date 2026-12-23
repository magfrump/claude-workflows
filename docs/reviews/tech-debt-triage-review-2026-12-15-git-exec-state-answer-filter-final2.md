Commit: fe2dd03c

# Tech-debt triage: `feat/git-exec-state-answer-filter`, final confirming pass 2 (after the merge of main)

**Scope:** the whole branch against the default branch at HEAD `fe2dd03c` (`git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, 17 files, 1,186 added and 67 removed lines). Advisory. This pass covers only debt this branch adds or carries, and concentrates on what the merge of main changed: `check_answer` now reads a range line `Q-A..B: [N]` in an answers file (contract rows 23 to 25, a changed row 20, tests t21/t22). The ten items of the previous pass (`docs/reviews/tech-debt-triage-review-2026-12-15-git-exec-state-answer-filter-final.md`, D1 to D10) and the 15 override-log rows for this branch (`docs/reviews/override-log.md:1144-1158`) were read first. No item they cover is re-filed unless the merge changed its premise. The one case where it did is item E4.

**What I executed** (each under `timeout`, in the foreground or waited on to completion, nothing left running; scratch copies only under `/tmp/claude-1000/s/734394738561/scratchpad/2026-12-15-git-exec-state-answer-filter/crit/debt`):
- **Range-line probe of the filter property.** I copied `scripts/`, `devcontainer-config/` and `test/` to the scratch directory and added eight range-line cases to the differential test (t20, "the accept rule is a filter on --check-answer"), each through its own `both` helper, then ran that one test with `bats -f`. It passed (1/1). What `--git-exec-baseline` printed:
  - open entry, `Q-001..002: [1]`: `refuse baseline: … an answers file answers it (keep from docs/human-author/answers-12-9-26.txt:1), and this mode reads only a closed entry`
  - open entry, `Q-001..002: [2]`: refuses the same way (`drop from …`)
  - open entry, `Q-001..002: [1] but hold`: `refuse baseline: docs/human-author/answers-12-9-26.txt:1, a range line, answers with something other than one plain option …` (row 23)
  - open entry, a range line with a text line under it: refuses (row 23, "is followed by a line of text")
  - open entry, `Q-001...002: [1]`: refuses (row 25, "looks like a range line but is not one the reader takes")
  - the entry closed with `Q-001: [1] (from docs/human-author/answers-12-9-26.txt:1)` over a range line: `baseline written: …` (row 20 accepts a range line as backing)
  - that range line then changed to `[2]`: `refuse baseline: its entry … reads keep but docs/human-author/answers-12-9-26.txt:1 reads drop`
  - an ANSWERED entry with the refused range line `Q-001..002: [1] but hold`: `baseline written` (row 22: the refused line meets the recorded `[1]` as prose; this is the retraction residual already recorded, override-log row A14)
- **Contract-table case.** `bats -f 'contract table names only tests' test/scripts/dev-cycle.bats` passed (1/1). After the merge's column resolution, each legend prefix (t20, t21, t22 included) still starts exactly one `@test` title.
- **Size line.** `git diff --numstat refs/heads/main -- . ':!docs'` gives 662 added and 66 removed. Their sum, 728, matches "Size: 728 code lines" (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:128`). Stage 1 marked that claim Unverifiable; it holds as added plus removed lines.
- **Shapes check.** I read `check_answer` and `answer_word` in full (`scripts/lib/dev-cycle-read.sh:1507-1640`). The range-line reader adds new `skip` reasons and reuses row 21's `R ID from SRC` (SRC is now possibly a range line's P:L). It adds no new printed shape. A closed entry still prints only a bare `H ID` or a skip.

## Triage summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation | Recorded by the branch? |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|---|
| E1 | Working-doc statements about `check_answer` predate the range-line reader now on main: the c2 doc's section 9 calls it "a later roadmap item", a revisit trigger names it as the event that adds a shape, and the answer-filter doc's invariant says t1 to t19 pin the reader | Low | +1 stale statement per reader change the docs describe in the future tense | | Minutes (docs only, not gate code) | None | Fix now | No (Stage 1 fact-check, Stale) |
| E2 | Gate-code prose that restates the reader's behaviour without the range-line case: the skill's "whatever follows the option" and the lib's "'seen' or prose is unrecognized, which declines" | Low | +1 prose clause per reader change, each landing only with a release | | Minutes, plus a release entry (gate code) | The next edit to `skills/dev-cycle/SKILL.md` or `scripts/lib/git-exec-state.sh` | Fix opportunistically | No (Stage 1 fact-check, Stale and Mostly accurate) |
| E3 | The differential corpus (t20) has no range-line case, although the reader lib's comment names t20 as the pin of the shapes `ges_baseline` relies on | Low | +0 now; +1 unpinned reader path per change to range-line rows | Low × Med: a later range-line change that printed a bare `keep ID` for an open entry would write an unaccepted baseline with no test failing | Hours at most (8 lines, about 2 s of run time) | The next change to rows 20 to 25 | Fix opportunistically | Partly: Stage 1 advisory (r1, r2); not in the branch's records |
| E4 | Re-evaluation of the previous D6 (one more caller casing over `check_answer`'s printed line). Its urgency trigger, "the range-line reader item", has fired | Low | +1 case table to update per new printed shape | | Hours | Roadmap candidate f (a separate reading for "option, then text") | Defer and monitor | Yes: the contract comment in `dev-cycle-read.sh`, t20 |

Previous items D2, D3, D5, D7, D8, D9 and D10 carry over unchanged. The merge touched none of their files except tests and the reader lib's comment and table, and none of their triggers has fired. D7's case count moves only if E3 is taken: 116 to 124, under the 150-case limit. D1 (`changed again:` naming a next step) and D4 (the tie test's name pattern) are fixed at this HEAD. `ges_baseline` prints `changed again: the state now hashes to $h, not the $w in $1's heading` (`scripts/lib/git-exec-state.sh:154`). The tie test now counts every `source` line of the scan against the lines it can read (`test/scripts/git-exec-state.bats:276-277`).

## E1. Working-doc statements that predate the range-line reader

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:309` (also `:277`, `:305`; `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:25`)
**Evidence:**
- `:309` `A later roadmap item has \`check_answer\` read a range line (\`Q-A..B: [N]\`) in an answers file.` … `which is that change's own job` [excerpt; the paragraph continues to the end of line 309]
- `:277` `\`check_answer\` gains a printed shape for an answered entry other than \`keep ID\` (the range-line reader below)` [excerpt from the Revisit triggers line]
- `:305` `For an open entry a file answers, \`--check-answer\` prints the same \`keep ID from PATH:LINE\` with or without a caveat` [excerpt]
- `research-2026-12-15-…:25` `- \`check_answer\` is unchanged: what it reads as keep, drop or done, and its printed lines (brief, out of scope; \`dev-cycle.bats\` t1 to t19 pin it).`

**Nature:** documentation (tense and scope). **Severity:** Minor. **Confidence:** High. **Verified by:** execution (the probe above) and reading. The account of where the two touch still holds: row 20 accepts a range line as backing, and no new shape was added. Only three things are wrong. The future tense is out of date. The trigger's parenthetical names an event that has happened without firing it. "With or without a caveat" holds only for a line of the entry's own, since a range line followed by text is a skip. t21/t22 now pin the reader as well. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+1 stale statement per reader change the docs describe in the future tense`

### Carrying cost: Low
A reader who trusts section 9 would think the range-line interaction is untested future work and might redo the analysis. Nothing executes these lines.

### Fix Cost
- **Scope:** localized (two working docs)
- **Effort:** minutes
- **Risk:** low. The files are working docs, not gate code, so no release entry is needed.
- **Incremental?** yes

### Urgency Triggers
- None identified. It is a record, but it is the unit's design record, which the next reviewer reads first.

### Recommendation
**Recommendation:** Fix now

The fix is trivial and lands in place. Change the tense ("`check_answer` reads a range line (on main since `feat/answers-file-range-line`)"), say row 20 accepts it (probe: a close over `Q-001..002: [1]` writes), drop the "(the range-line reader below)" parenthetical or mark it "landed, added no shape", and add t21/t22 to `:25`.

## E2. Gate-code prose that restates the reader without the range-line case

**Location:** `skills/dev-cycle/SKILL.md:452`; `scripts/lib/git-exec-state.sh:122`
**Evidence:**
- `SKILL.md:452` `For an open entry an answers file answers, \`--check-answer\` prints the same \`keep Q-NNN from PATH:LINE\` whatever follows the option, so read the line at PATH:LINE itself.` [excerpt; the 7c paragraph continues]
- `git-exec-state.sh:121-122` `# check_answer reads (the option rule is its own: OPTION_AWK's comment in the reader lib): text after an option it takes` / `# is not read, and "seen" or prose is unrecognized, which declines.` [excerpt; the comment ends at :123]

**Nature:** documentation in gate code: a second statement of the reader's behaviour (the class the previous pass's D10 and the 2026-12-14 rubric's A20 describe). **Severity:** Minor. **Confidence:** High. **Verified by:** execution. In the probe, `Q-001..002: [1] but hold` on an open entry prints a row 23 skip, not `keep … from`. An open entry with a file `seen` refuses rather than declines (existing corpus case at `test/scripts/git-exec-state.bats:207`). Both errors point the safe way: each case the prose gets wrong refuses, and none writes. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+1 prose clause to correct per reader change, each landing only with a release`

### Carrying cost: Low
The skill's instruction that follows, "read the line at PATH:LINE itself", still leads to the right action, and the mode refuses whatever the prose gets wrong. The cost is a cycle that reasons from the sentence about a range line and is surprised by a skip.

### Fix Cost
- **Scope:** localized (two lines)
- **Effort:** minutes to write. Both files are GATE_CODE, so the change ships through an `image-lag` release entry, which is the owner's attention.
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next edit to either file, which pays the release cost anyway.

### Recommendation
**Recommendation:** Fix opportunistically

Fold "(for a line of the entry's own; a range line with text after its option is a skip)" and "(for an entry marked ANSWERED; an open one refuses)" into the next gate-code edit of these files. A release just for these two clauses would spend owner attention on prose that fails safe.

## E3. The differential corpus has no range-line case

**Location:** `test/scripts/git-exec-state.bats:211`
**Evidence:**
- `:211` `    entry OPEN "$h"; afile 12-9-26 'Q-001: [1]'; both "an open entry a file answers" r`
- `scripts/lib/dev-cycle-read.sh:1436-1437` `# lib/git-exec-state.sh's ges_baseline relies on both to refuse an open entry` / `# (t20, its cases "an open entry a file answers"): change them together.` [excerpt; the comment block opens at :1434]

**Nature:** testing. **Severity:** Minor. **Confidence:** High. **Verified by:** execution. Eight range-line cases (listed above) added to a scratch copy of t20 pass. The filter property holds in every one of them. The open-entry cases refuse, and the close over a range line writes. Over the merge, the "change them together" contract was honoured only by inspection. Main's range-line change touched rows 20 to 25 and t21/t22, and t20 was not involved. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+0 now (the probe shows the shapes hold); +1 unpinned reader path per later change to rows 20 to 25`
**Failure Cost:** `Low × Med`. Suppose a future range-line change printed a bare `keep ID` for an open entry a range line answers. `ges_baseline` would then write a baseline the owner never accepted, and t20's own-line cases would not fail. `both` checks only that the two readers agree, and the `r` labels cover only `Q-001:` lines. The tail is one unaccepted 7c baseline, which the next change re-surfaces, not a run of code.

### Carrying cost: Low
The suite is green, and the reader's own tests (t21, t22) pin the range-line shapes from the reader's side. The gap is that nothing pins them from this caller's side.

### Fix Cost
- **Scope:** localized (one test, 3 to 8 lines)
- **Effort:** under an hour. The probe's cases can be pasted in.
- **Risk:** low. At about 0.25 s a case it adds about 2 s, and the corpus grows from 116 to 124 cases, under the test's own 150-case limit.
- **Incremental?** yes

### Urgency Triggers
- The next change to `check_answer`'s rows 20 to 25. The reader's change-together comment would then have one more pin to check.

### Recommendation
**Recommendation:** Fix opportunistically

The fix is trivial and fixes in place. It does not need to block this landing, since the property holds today by execution. The minimal set is open-entry range keep (`r`), open-entry range with text (`r`), and the close over a range line (`w`). The comment at `dev-cycle-read.sh:1437` should then name the range cases too.

## E4. D6 re-evaluated: one more caller casing over `check_answer`'s printed line

**Location:** `scripts/lib/git-exec-state.sh:134`
**Evidence:**
- `:134` `  case "$out" in`
- `:144` `    *)  # answer_word (the reader lib) is the one classifier of an answers file's " from PATH:LINE" suffix`

**Nature:** structural. **Severity:** Informational. **Confidence:** High. **Verified by:** reading `check_answer` to its final line (`dev-cycle-read.sh:1640`) and the probe. The previous pass's trigger ("the range-line reader item, or roadmap candidate f, whichever adds a printed shape first") has half-fired. The reader landed, but its only new outputs are `skip` lines, which `ges_baseline`'s `skip $1: *` arm passes through. Its open-entry answers reuse row 21's `R ID from SRC`, which `answer_word` classifies unchanged (`dev-cycle-read.sh:1511`). None of the four `answer_word` callers' case tables needed an edit. **Legibility-target:** for-orchestrator-synthesis.
**Cost of deferral:** `+1 case table to update per new printed shape` (none added by this merge)

### Carrying cost: Low
The new shapes failed closed, as predicted. The range-line reader was the most likely event to add a shape, and it did not.

### Fix Cost
- **Scope:** cross-cutting (five callers)
- **Effort:** hours (an `answer_class` helper)
- **Risk:** low to medium
- **Incremental?** yes

### Urgency Triggers
- Roadmap candidate f, the only remaining named change that would add a printed shape.

### Recommendation
**Recommendation:** Defer and monitor

The trigger was checked and found not to bite. Narrow it to candidate f.

## Goal-Alignment Note

**Success criterion (verbatim):** "a markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-15-git-exec-state-answer-filter-final2.md, structured per the tech-debt-triage skill."

**Answered:**
- After the merge, does the branch's debt change? Slightly. Range lines add no new debt in the code. Three items record or test the reader as it was before the range-line merge (E1 to E3), and D6's trigger has been checked and narrowed (E4).
- Do the branch's statements about `check_answer` and `ges_baseline`'s rule hold with range lines? Yes in behaviour: eight range-line histories keep the filter property (probe). The contract comment's two claims hold: a bare word is only a closed entry, and ` from` only an open one. Some wording is stale (E1, E2). The contract-table rule passes.
- Nothing found blocks the landing. E1 is a minutes-long docs fix worth doing before the merge. E2 and E3 are opportunistic.

**Out of scope:** the repo's older debt; changes to `check_answer` itself (brief); the retraction residual RANGE8 re-demonstrates (override-log row A14, its trigger has not fired); security and performance verdicts beyond the debt framing.

**Escalate:** none.

**Questions / Decisions:** none for the owner. All four items are agent work at the recommendations above.
