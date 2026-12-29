Commit: 3b713f7e

# Security Review: report on the unread commits of four merges (pass 2)

**Scope:** `git diff main...HEAD`: the new report's proposed words, its first line and its "For the dev cycle" section, plus the rubric
**Date:** 2026-12-29
**Based on:** pass 1's records on this branch; no fact-check of this pass was available
**Threat model:** S1 and H1 from `docs/constraints.md`

Commit: 3b713f7e

**Result:** four Medium and three Low findings, all fixable by changing words in the report. F1 and F2 are real and correctly rated Medium. But F1's proposed sentence is too wide in one direction and too narrow in the other, and the first line's advice does not protect the owner in the main F1 case. No private text is disclosed.

**Probe:** `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/sec2/zz.bats`, which runs `--check-answer` on throwaway repos. "SKILL" below is `skills/dev-cycle/SKILL.md`; "report" is `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`.

### Trust Boundary Map

```
B1: [owner's answer, session or file]  → [--check-answer + step 7 text]    → [go, hold or drop]
B2: [open brief + owner's answer]      → [step 10's go rule]               → [next run starts]
B3: [ready branch + owner's answer]    → [F1's proposed check] (new)       → [main]
B4: [review loop's own records]        → [`Loop closed at`, text-only test] → [how much review a branch gets]
B5: [private session logs]             → [report and review records]       → [committed text]
```

```
S1: answer in session      request-time     trusted for go/hold/drop
S2: answers file on main   runtime-mutable  trusted for go/hold/drop; may be prose, malformed or in conflict with S1
S3: `Applied:` go item     runtime-mutable  stale copy of S1/S2; UNTRUSTED for start and merge
S4: rubric marker lines    runtime-mutable  UNTRUSTED for reducing review
S5: session logs           runtime-mutable  private; trusted for counts only
```

The proposals make `--check-answer` decide merges as well as starts. Its `skip` was built to mean "cannot tell". It covers far more than two owner answers that disagree.

### Findings

#### 1. The first line's advice, and the interim rule, still let a dropped branch merge

**Severity:** Medium
**Location:** report `:1` and `:220`
**Boundary:** B3, B2
**Move:** #4 (check and use)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
- report `:1`: "until F1 and F2 are fixed, give a [2] or [3] in session and also change any answers-file line that says otherwise."
- report `:46`: "In a scratch copy, an entry reading [2] printed `drop`, and `--merge` then merged the branch [observed]."
- report `:220`: "Until it lands, treat a `skip` on a go question as "start nothing, merge nothing"."

An owner who follows line 1 exactly gets a clean `drop`. The report itself shows that a ready branch still merges on `drop`, because step 7 merges before it reads answers. The next run can also start in the same iteration: step 9 lands the [2], the brief closes only next iteration, and step 10 does not reread the answer. The interim rule names only `skip`, so it misses both. Pass 1's security review said this in its Escalate line ("Even then, a branch that is already ready can merge"), and the report's first line dropped it.

**Recommendation:**
- End line 1 with: "until F1 and F2 are fixed, give a [2] in session, say in the same message "do not merge or start STEM", and change and commit any answers-file line that says otherwise. A [3] stops later runs, not the merge of a finished one."
- In `:220` write: "Until it lands, before each self-merge and each run, check the go question. On `drop`, or a [2] given in session, start nothing and merge nothing. Treat a `skip` as F1's new text does."

#### 2. F1's "do not merge" on any `skip` lets one malformed answers file hold every self-merge that has a go

**Severity:** Medium
**Location:** report `:49` (repeated at `:59` and `:220`)
**Boundary:** B3, B1
**Move:** #3 (error path), #5
**Confidence:** High on the mechanism (executed); Medium on how often it happens
**Legibility-target:** for-author
**Evidence:** report `:49`: "On `drop` or `skip`, or when the owner gave a [2] in session, do not merge." and "A `skip` waits: the final message names both answers and says the finished branch is held."

| State on main | `--check-answer` for two briefs, both [1] in session |
|---|---|
| Answers file with an unclosed code fence | `skip` for both |
| Answers file holding a NUL byte | `skip` for both |
| Answers file is a symlink | `skip` for both |
| File says [3] for the first brief only | `skip` for that brief, `keep` for the other |

- **Rows 1 to 3:** one owner slip in one file makes every go question opened on or before that file's date read `skip`. Every brief now gets a go question, so this would hold all of their self-merges. S1 says "no restriction may stop all self-merges". There are also no "both answers" to name.
- **Row 4:** both [1] and [3] let finished work merge (SKILL `:1194`), yet the proposal blocks it.

**Recommendation:** Replace the sentence at `:49` with the text below. It also closes finding 3.

> "First run `--check-answer` on the brief's newest `approve-STEM` or `reapprove-` entry, if it has one, and read the answers files' own lines for that ID. Do not merge on `drop`, on a [2] given in session, on a `skip` whose line names a `drop`, or when a line's text says to stop the work or not to merge it. `drop` closes the brief as below. The others wait, and the final message quotes the answers and says the finished branch is held. Any other `skip` (an unreadable file, a [1] against a [3]) does not hold the merge: the final message quotes it."

At `:59`, change "nothing new starts or merges" to "nothing new starts, and on a [2] nothing merges". Step 10 may still need `keep`: that stops new runs, as it does today for first runs, but no merge.

#### 3. A "no" written in words after the go still reads `keep`, so F1 and F2 stay open for it

**Severity:** Medium
**Location:** report `:49`, `:58`, `:59`
**Boundary:** B1, B2, B3
**Move:** #11 (bypasses)
**Confidence:** High (executed)
**Legibility-target:** for-author
**Evidence:**
- report `:59`: "A new answer in a file alone reads as `skip`"
- SKILL `:1186-1187`: "Until the run a go" / "allows starts, read an answers file's own lines for the ID each time too, since `--check-answer` prints"

With a recorded [1], the file line `Q-130: stop this, do not merge` prints `keep`, not `skip`. The skill reads the file's own words only until the run starts. After that, both new checks see `keep`, so the next run starts and the branch merges. The final message is not told to mention the line. The quoted sentence in the proposal is therefore also untrue for prose.

**Recommendation:**
- In SKILL `:1186`, replace "Until the run a go allows starts, read" with "Before each run and before a self-merge, read".
- At report `:59`, write "A new [1], [2] or [3] in a file alone reads as `skip`; one in words reads as the old answer, so read the line itself."
- Add a "go, then prose no in a file" row to the case table.

#### 4. F9's `reapprove-` numbering removes the only guard against asking twice, and can void a go

**Severity:** Medium
**Location:** report `:113`
**Boundary:** B1, B2
**Move:** #3, #8
**Confidence:** Medium (read from the text; no live cycle was run)
**Legibility-target:** for-author
**Evidence:**
- report `:113`: "(N one more than the highest `reapprove-` for that brief in either questions file)"
- SKILL `:1294`: "unless WT's questions files hold one with that slug, open or answered."
- SKILL `:1182`: "of a brief's several, only the newest"

Today N is the run count, so the slug stays the same until the next run, and the "holds one with that slug" rule prevents a repeat. With "one more than the highest", the slug is always new and that rule never applies. A brief waiting for its second go could get another question each iteration. Only the newest is read, so the owner's [1] on `reapprove-1` stops counting once `reapprove-2` is filed. That blocks work the owner approved and spends their attention.

**Recommendation:** Write: "(N one more than the highest `reapprove-` for that brief in either questions file; file one only for a surprise that no `reapprove-` entry of the brief, open or answered, already describes)".

#### 5. F9's `:1196` row turns a file "no" on an older question into silence

**Severity:** Low
**Location:** report `:112`
**Boundary:** B1
**Move:** #5
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** report `:112`: "A [2] or [3] given in session that names an older entry"

The row found a real gap: an answers-file line on the older `approve-STEM` is never read once a `reapprove-` entry exists. The fix narrows the promise to match the gap. An owner who writes [2] on the original question in a file is then ignored without notice. It is Low because the `reapprove-` entry still needs its own [1].

**Recommendation:** Keep the current sentence and add: "Run `--check-answer` on the older entries too. When one reads `drop`, or a `skip` naming a `drop` or `done`, start and merge nothing, and ask for the answer on the newest."

#### 6. F6's "whenever another pass follows" also removes a line that send-backs need

**Severity:** Low
**Location:** report `:89-91`
**Boundary:** B4
**Move:** #5
**Confidence:** High on the text; Medium on the effect
**Legibility-target:** for-author
**Evidence:**
- report `:91`: "Whenever another pass follows, first remove the `Loop closed at` line the last pass wrote."
- `workflows/review-fix-loop.md:30`: "(a `Loop closed at` line resets the review range, not this counter)"
- `workflows/review-fix-loop.md:47`: "On any other exit, a missing `Loop closed at` line's included, the merge or fix commit and its test run stand as an uncounted pass, and the cap decision comes before any further fix, review or test run."

- **Too wide:** a pass also follows when the dev cycle sends a finished branch back for a merge conflict. The exemption for that case reads this line. If it is removed first, the check fails and the loop must stop for a cap decision, which blocks routine work.
- **Partly wrong premise:** `:89` says the "pass count" starts again, but `:30` says the counter never does. What restarts is the loop and its `Fact-check runs:` line.

**Recommendation:** Write: "When a fix for a Consider item makes another pass due in the same loop, first remove the `Loop closed at` line the last pass wrote. On a send-back leave it: the exemption above reads it." In `:89`, replace "Its pass count and `Fact-check runs:` line start again" with "Its `Fact-check runs:` line starts again, though the branch's pass counter does not".

#### 7. F3's fix tells reviewers to drop the evidence that two other rules require

**Severity:** Low
**Location:** report `:68`
**Boundary:** B4
**Move:** #5
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
- report `:68`: "Quote the lines that matter in the report."
- `skills/code-fact-check/SKILL.md:237-239`: "Raw output must be" / "captured to a file" and "reader must be able to open the captured output"
- `skills/code-review/references/rubric.md:629`: "output captured under `docs/reviews/execution-logs/`"

A loop would hold two opposite instructions, and following the new one leaves "executed" verdicts that nobody can open later. The scope command accepts any plain `.md` file outside a test or fixture folder, so there is a way that keeps both.

**Severity of F3 itself:** it can only cause more review and cost tokens, by the report's own account. Low fits better than Medium, beside F4 and F6.

**Recommendation:** Write: "Save a review's raw output as a `.md` file, the output in a code block, under `docs/reviews/execution-logs/`: any other file type there makes the scope `full`."

### Untested bypass candidates

- **Merge entries:** F1's check sits only in the self-merge bullet. If a merge entry reads [1] and the go question then gets a [2], step 7 has no order between them, though SKILL `:1191` promises the branch "does not merge". Not run. One added clause covers it: "the same check comes before `--merge --approved`".
- **A [2] given in session between the check and `--merge`:** the window is seconds long. Not tested.
- **F7's "count an agent as finished if any copy says so":** an agent finished in one session and resumed in another could print a plain total that is too low. This is an accuracy point, not a security one. Not tested. Safer words: "if the copy with the newest message says so".

### Endorsement Claims

- **Claim:** The report and its six review records hold token counts, agent IDs and row-type or field names from session logs, and no quoted message text was found.
  **Location:** `docs/working/research-2026-12-29-post-hoc-review-four-merges.md:125-144`; `docs/reviews/code-fact-check-report-2026-12-29-post-hoc-review-four-merges.md:228-240`, `:498-510`
  **Evidence:** read-static
  **Verified:** the report, the rubric and the security review read whole; the whole diff searched for log paths, `.jsonl` names and transcript wording; the fact-check's log passages read.
  **Not verified:** a line-by-line reading of the API-consistency, performance and tech-debt records.
  **route: code-fact-check**
- **Claim:** F2's step 10 wording requires `keep` on main for every run of a brief with a go question, so `drop`, `done`, `skip` and `open` each leave the run unstarted.
  **Location:** report `:58`; `skills/dev-cycle/SKILL.md:1624-1628`
  **Evidence:** read-static
  **Verified:** the replaced clause read together with the unchanged rest of the bullet.
  **Not verified:** a live cycle following it; a prose "no" is finding 3.
- **Claim:** F5's wording for a hold agrees with the rule that a run already going finishes and merges.
  **Location:** report `:85`; `skills/dev-cycle/SKILL.md:1188-1194`
  **Evidence:** read-static
  **Verified:** both passages.
  **Not verified:** the wakeup rule at `:1722` when a hold is the only change.

Primitive sweep: no dangerous primitives in scope (the branch adds only Markdown).

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | First-line advice and interim rule miss the `drop` case | Medium | B3, B2 | report `:1`, `:220` | High |
| 2 | Any `skip` holds merges, so one bad file can hold them all | Medium | B3, B1 | report `:49` | High / Medium |
| 3 | A prose "no" reads `keep` | Medium | B1, B2, B3 | report `:49`, `:58`, `:59` | High |
| 4 | New `reapprove-` numbering allows repeats and can void a go | Medium | B1, B2 | report `:113` | Medium |
| 5 | A file "no" on an older question is ignored | Low | B1 | report `:112` | Medium |
| 6 | Removing `Loop closed at` breaks the send-back exemption | Low | B4 | report `:91` | High / Medium |
| 7 | F3's fix drops required evidence; F3 is Low | Low | B4 | report `:68` | High |

### Overall Assessment

The report finds the right faults, and its fixes need no redesign. As worded, it should not be briefed yet: the fix for F1 would hold too much on an unreadable file and too little on a plain-words "no". Fix finding 1 first, because the owner relies on that line today. The rubric's tiers for F1 and F2 match what I found. Its A3 row (F3) is higher than the harm warrants. Outside these findings there are none within the text read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a short report in the security-reviewer format, returned as your final message, each finding saying what words to change. No findings is a fine result."
- **Answered:**
  - Gaps in the proposals: findings 2 to 6.
  - Part of F1 or F2 left open: finding 3, and the merge-entry candidate.
  - S1: finding 2.
  - Weaker review: finding 7.
  - Private text: none found.
  - Severity: F3 should be Low; the others stand.
  - First line: unsafe as written, finding 1.
- **Out of scope:** the settled points, and whether the report's token counts are right.
- **Escalate:** finding 1, since the owner may act on line 1 before any fix lands.
- **Decisions I made:** I rated finding 2 Medium because it breaches S1 through one honest slip, although it fails on the cautious side. Nothing in the repository was changed, and the probe has ended.
