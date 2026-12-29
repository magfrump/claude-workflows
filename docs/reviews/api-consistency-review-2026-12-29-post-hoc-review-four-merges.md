Commit: c1cc01a3

# API Consistency Review — unread commits of four merges

**Scope:** partial: 8cdfeb62, 8156dc78, f51b6ddb, 782f0685, d8219e35, e190166b (one line), 44a9233c, 56f8fd72, each read against main at c1cc01a3
**Date:** 2026-12-29
**Based on:** `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/fc.md` (k=1)

"Fact-check N" below means claim N of that report. I ran no probes of my own. The executed evidence I cite is the fact-check's; everything else is from reading.

### Baseline Conventions

- **Owner entries.** The heading is `Q-NNN · KIND-STEM...`. Answers are `[N]`, read by `--check-answer` as `keep`, `drop`, `done` or `unrecognized`. Two sources that disagree give a `skip`.
- **`Applied:` items.** They read `Q-NNN=ACTION`, with ACTION from one closed list (`skills/dev-cycle/SKILL.md:1214-1216`).
- **Entry slugs.** Siblings put the counter last: `blocked-STEM-N`, `stopped-STEM-N`, `capped-STEM-N`.
- **Record lines that name a run.** They carry the run's number: `STEM dispatched N, task ID, lock UTC LOCKTIME`.
- **Partial counts.** `+` means "at least", `?` means not known and `+?` means both, as in the reader-test line's `Nk+?`.
- **Scripts.** Exit 0 is an answer, 1 is a refusal and 2 is usage (`scripts/harness-feedback.py`, `scripts/canon-instance.py`).
- **Review flags.** `--loop-pass` marks a non-final pass and implies `--no-gate`. The rubric's marker lines are owned by Step 1 of the code-review skill.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `hold` | `Applied:` action | `go`, `drop`, `redispatch` | `skills/dev-cycle/SKILL.md:1215` | Consistent, and in the closed list |
| `[3] hold` (`done`) | entry option | `[3] changes needed` (`done`) on merge entries | `skills/dev-cycle/SKILL.md:967` | Consistent: `done` already differs by entry kind |
| `reapprove-N-STEM` | entry slug | `stopped-STEM-N`, `blocked-STEM-N`, `capped-STEM-N` | `skills/dev-cycle/SKILL.md:1117`, `:1655` | N comes first here and last in the siblings. An earlier review saw this and raised no finding, since nothing parses it. I leave it there; its uniqueness is Finding 6 |
| `held: STEM` | `10.` line label | `awaiting go: STEM` | `skills/dev-cycle/SKILL.md:1628` | Consistent |
| `**Size:**` | entry line | `**If you say no:**`, `**Open points:**`, `**Read:**` | `skills/dev-cycle/SKILL.md:1297-1304` | Consistent. The commit-body line `Size: <count> code lines` (`workflows/review-fix-loop.md:99`) uses the word for something else, in another place, so no clash |
| `STEM spent:` / `Spent today:` | record lines | `STEM dispatched N` | `skills/dev-cycle/SKILL.md:1648` | Inconsistent: no run number (Finding 2) |
| `? REASON`, exit 1 | script output | `refused: REASON`, exit 1 | `scripts/canon-instance.py` | Consistent exit code; the `?` is deliberate, because step 7 copies it |
| `--no-gate` | flag (newly listed) | `--no-gate` in draft-review | `skills/draft-review/SKILL.md:244` | Consistent, same meaning |
| `text-only at <sha>` | rubric field | `Loop closed at <sha>`, `used at <sha>` | `skills/code-review/references/rubric.md:27` | Consistent |

### Findings

#### 1. Option [2] promises "its branch does not merge", but step 7 can merge it first

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1191-1192`
**Move:** Trace the consumer contract (3)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** "run started: stop the loop's task, if this session runs it, as soon as you read the [2]; no" / "later run starts and its branch does not merge."

I weighed Fact-check 17 and agree with it. Step 7's `ready`, self-merge bullet (line 932) names one exception, a substantial surprise. It does not name a [2]. Answers are read only later in the step ("Then answers, only through `--check-answer`", line 1130). Fact-check 17 built that state: `--check-answer` printed `drop`, and `--merge` still merged. For the owner, option [2] is the interface, and here it can end in the opposite of its label.

**Recommendation:** In the self-merge bullet, after the surprise clause, add: "nor is one whose newest `approve-STEM` or `reapprove-` entry reads `drop`, or got a [2] in session: run `--check-answer` on it before `--merge`".

#### 2. `STEM spent:` logs one run, but the `**Size:**` line reads it as a whole loop

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:886-888`, `:1301-1302`
**Move:** Look for the asymmetry (7); naming (2)
**Confidence:** High on the text; Medium on how often it matters
**Legibility-target:** for-author

Precedent: `STEM dispatched N, task ID` used in `skills/dev-cycle/SKILL.md:1648`

**Evidence:** "**Spend.** For each build loop whose task notification this session read since the last" (line 886) and "three finished loops of that size (step 7's `spent:` lines, leaving out one whose W is `?`), or that none is logged yet, never a" (line 1302).

- **Several runs.** Each dispatch starts a new subagent with its own task ID, and a brief can have up to four. A brief sent back twice therefore leaves three `STEM spent:` lines that differ only in their figures.
- **Not finished.** A run that ended blocked, stalled or stopped by a [2] writes the same line as one that finished.
- **What the owner agreed to.** One go covers "every run up to the cap" (line 1311), so quoting one run's figure understates what the owner is asked to spend.
- **SIZE can be missing.** Every other field may read `?`, but nothing says what SIZE reads when the go question has no `**Size:**` line. Entries written before f51b6ddb have none.

No record holds a `STEM spent:` line yet, so the format can still change at no cost.

Related: Fact-check 19 found that step 8 is missing from the list of steps allowed to read old records (line 1485). This reader has to be added there too.

**Recommendation:**
- Write `STEM run N spent: ...`, N being the `10.` line's dispatch number, in both forms of the line, and update the pinned test.
- In step 8 say: "the weighted tokens of up to three briefs of that size that closed done, each the sum of its runs' `spent:` lines".
- Add: "SIZE reads `?` when the question has no `**Size:**` line".

#### 3. After an answer is recorded, a new answer in an answers file never takes effect, and the text covers only one direction

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1194-1195`, `:1307`; `docs/dev-cycle.md:43-44`
**Move:** Look for the asymmetry (7); trace the consumer contract (3)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** "tokens are short: the next work is offered instead, and a later [1] starts it; if the [3] is in an answers file, that line must change too)." (line 1307) and "quota); a brief waiting on that keeps its slot, and `[3] hold` sets it aside for the next work" / "until you answer `[1]`." (`docs/dev-cycle.md:43-44`; the excerpt ends inside the sentence — read).

An answers file works for a first answer. For a change of answer it does not. Fact-check 16's histories show:

- An entry that records [3], with a file line reading [1], prints `skip`.
- A recorded [1], then a file [2] or [3], also prints `skip`.

So an owner who held in session and later writes `[1]` in a file starts nothing. One who writes `[2]` in a file to stop a running loop does not stop it. The words quoted above cover only the case where the old [3] sits in the file. A `skip` reaches the final message, but the general bullet (line 1175) does not say what the owner must do.

**Recommendation:**
- In the step 7 bullet, after "A later [1] is the go", add: "To change a recorded answer the owner gives the new one in session, and changes any answers-file line that reads the old one. A new answer in a file alone reads as `skip`: the final message says that nothing changed, that a running loop goes on, and asks for it in session."
- Put the first sentence, in plain words, in the entry's [3] row (line 1307) and in `docs/dev-cycle.md:44`.

#### 4. A `Loop closed at` line left by a clean pass turns the text-only loop's own second pass into a new loop

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:84`, `:87`; `skills/code-review/SKILL.md:148-150`
**Move:** Trace the consumer contract (3)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "So one clean pass ends the loop, after one fact-check run and two critics, unless a fix for a Consider item then changes the text the branch delivers." (`workflows/review-fix-loop.md:87`; excerpt is the paragraph's last sentence — read)

I weighed Fact-check 14 and agree. The marker has three readers:

- **Step 1** reads it as "new loop".
- **The `Fact-check runs:` rule** then starts that line afresh.
- **The cap-exempt block** (`workflows/review-fix-loop.md:38`) takes the reviewed commit from it.

The workflow removes the marker only when a scope condition fails. On the Consider-fix path it stays, so the second pass counts as pass 1 of a new loop, and the rubric reads `Fact-check runs: 1` where it should read `1, 1`. The merge entry quotes that count to the owner.

**Recommendation:** Add a sentence to line 87: "Whenever another pass follows, first remove the `Loop closed at` line the last pass wrote." The removal clause in line 84 can then point to it.

#### 5. `Spent today` prints a plain total when a build's spend was never logged

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:886`, `:892-893`
**Move:** Nullability (8)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "**Spend.** For each build loop whose task notification this session read since the last" and "the sum of W over the `7.` lines in this record, `N+` when one has a `+`, `N+?` when the W of one is `?`."

The unknown markers fire only for a line that exists. A loop that ended after its session closed, or under another session, sends no notification here. It gets no `spent:` line, and the total stays plain. That is the low number without a mark that the script itself is built to avoid. The script does not need the notification: it finds an agent by ID across all sessions, and the `10.` lines hold those IDs.

**Recommendation:** Change the trigger to: "For each task ID on a `10.` line whose run has ended and that no `spent:` line covers yet, whichever session ran it". TOOLS and MINUTES already read `?` without a notification. If that is not wanted, print `N+` when such an ID exists. The label could also read `Build loops spent today:`, since the cycle's own agents are not in it.

#### 6. A second surprise at the same run count gets no new question

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1314-1316`
**Move:** Idempotency (9)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "would run again gets a new entry, slug `reapprove-N-STEM` (N the brief's DISPATCHED), with the same" and "and every rule here for an `approve-STEM` entry holds for it too."

One of the rules carried over is "unless WT's questions files hold one with that slug, open or answered" (line 1294). N moves only when a run starts. If the owner's note on `reapprove-1-STEM` forces a second substantial change before the next run, the slug is the same and the filing rule suppresses the new question. The old go then covers work the owner was not asked about. The sibling slugs avoid this by using "one more than the highest for that brief" (line 1118). This should be rare.

**Recommendation:** Define N as the siblings do: "(N: one more than the highest `reapprove-` for that brief in either questions file)".

#### 7. "Still gets the security and API-consistency critics" conflicts with the first-red short-circuit

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:164-165`, `:789-791`
**Move:** Trace the consumer contract (3)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "only condition 2 still gets the security and API-consistency critics, whatever Stage 1.5 says):" and "the Stage-1.5/Stage-2 critic panel for this pass (all of it, except the security critic" (excerpt ends inside the sentence — read).

A branch that fails only condition 2 runs under the full rules, so its early passes carry `--loop-pass`. If the fact-check then finds a behavioral red, the short-circuit skips the panel. Security survives only on an enforcement file, and API consistency never does. The new clause overrides Stage 1.5 but does not mention the short-circuit, and neither Stage 1.5 nor the short-circuit section points back to it. The final pass still runs both critics, so nothing merges unread.

**Recommendation:** Add "on each pass that reaches Stage 2" to the clause. Add one line to Stage 1.5's "How to apply": "A review that failed only condition 2 of the text-only scope skips neither the security nor the API-consistency critic."

#### 8. The options of one go question take effect at different times, and [3]'s is not stated

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1188-1190`, `:1707`, `:1722`
**Move:** Look for the asymmetry (7)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "off for text that withholds the go. A go given in session is applied as its answer is written," (line 1188) and "answer or an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next), one wakeup in" (line 1722).

An in-session [1] acts at once. A [2] acts in the next iteration, with a wakeup set for it. A [3] has neither rule, though the final message already calls it "held" (Fact-check 20). Read literally, the slot stays taken and `/loop` can end before the hold is applied, which defeats the point of [3]: "the next work is offered instead".

**Recommendation:** Change line 1188 to "A go or a hold given in session is applied as its answer is written". Step 8 then sees the free slot in the same iteration, and no wakeup is needed.

#### 9. "Small: one review pass" cannot happen for a change that contains code

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1300-1301`
**Move:** Trace the consumer contract (3)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** "loop is likely to be (small: one area and one review pass; medium: a few files with tests, or two" (excerpt ends inside the parenthesis — read)

`workflows/pr-prep.md:159` says "The first pass carries `--loop-pass` like every pass but the confirming one", and only a confirming pass can end a loop (`workflows/review-fix-loop.md:63`). A change under the full rules therefore takes at least two passes, and by this scale it is always at least medium. In effect only text-only changes, or a run that skips the loop, can be small. The size sorts past spend into groups and is the yardstick for "clearly larger", so the bands should match the pass counts the review rules give.

**Recommendation:** Define small as "one area, and the fewest passes its review rules allow (one or two)", medium as "a few files with tests", and large as "gate code, several areas, or all three passes".

#### 10. The owner's settings page does not mention the second ask

**Severity:** Informational
**Location:** `docs/dev-cycle.md:41-47`
**Move:** Trace the consumer contract (3), documentation drift
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** "until you answer its brief's `approve-STEM` entry with `[1] go` (Q-493 [1]: loops spend your"

8156dc78 updated this paragraph for `[3] hold` but not for `reapprove-N-STEM`. An owner who reads that one go starts a brief is not told that a substantial surprise asks again, or that a ready self-merge branch then waits for a merge answer.

**Recommendation:** Add one sentence: "If a loop turns up a substantial surprise, you are asked again (`reapprove-N-STEM`), or, when the work is already finished, get a merge entry."

### What Looks Good

- **One state per brief.** `go`, `hold` and `drop` replace each other on the `Applied:` line, older entries' items included, and `hold` is in the closed action list.
- **Step 10's start condition.** It names `approve-`, `reapprove-` and `hold` explicitly, so I found no path where a held brief starts without a new go.
- **`loop-spend.py` and step 7 fit together.** The skill copies W, R and AGENTS in the form the script prints, keeps the `+`, and falls back on every non-zero exit. The fallback figure is labelled and never added to a total.
- **Error lines.** They keep full paths out of the committed record.
- **`--no-gate`** is now in the flag list with the meaning draft-review gives it, and `pr-prep.md` and `review-fix-loop.md` use it the same way.
- **The text-only severity rule** is stated once, in `rubric.md`, and the skill links to it.
- **`text-only at`** is written, removed and read under one spelling in all four files, and the dev cycle reads it from the branch's tip.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A [2] can be followed by a merge | Inconsistent | `skills/dev-cycle/SKILL.md:1191` | High |
| 2 | `STEM spent:` is per run, `**Size:**` reads it per loop | Inconsistent | `skills/dev-cycle/SKILL.md:886` | High / Medium |
| 3 | A changed answer in a file is only a `skip` | Inconsistent | `skills/dev-cycle/SKILL.md:1194` | High |
| 4 | A leftover `Loop closed at` restarts the loop | Inconsistent | `workflows/review-fix-loop.md:87` | Medium |
| 5 | `Spent today` is plain when a run was never logged | Minor | `skills/dev-cycle/SKILL.md:886` | Medium |
| 6 | `reapprove-N` can repeat and suppress a question | Minor | `skills/dev-cycle/SKILL.md:1314` | Medium |
| 7 | Condition-2 critics clause against the short-circuit | Minor | `skills/code-review/SKILL.md:164` | Medium |
| 8 | When an in-session [3] takes effect is not stated | Minor | `skills/dev-cycle/SKILL.md:1188` | Medium |
| 9 | "Small" needs a pass count code changes cannot have | Minor | `skills/dev-cycle/SKILL.md:1300` | Medium |
| 10 | The settings page omits the second ask | Informational | `docs/dev-cycle.md:41` | High |

### Overall Assessment

The new names and formats mostly follow the repo's conventions, and nothing here breaks an existing script or record. The faults are in the contracts between writer and reader. Three concern what the owner's answer does (1, 3, 8), and three concern what the spend figures mean (2, 5, 9). All can be fixed in place with a sentence or two. Finding 1 matters most, because an owner's "no" can be followed by a merge. Finding 2 is best fixed before the first `STEM spent:` line is written, which could be this build's own. The gap Fact-check 7b found in the script's docstring (an unknown count inside a known field prints a plain total) is also a contract fault, and I have nothing to add to it.

## Goal-Alignment Note

- **Success criterion:** "a report in the api-consistency-reviewer format, returned as your final message, with each finding still true of main's files and each saying what words or code to change."
- **Answered:** every interface you named: the `approve-`/`reapprove-` entry and its options, `Applied:` items, the `STEM spent:` and `Spent today:` lines, `loop-spend.py`'s arguments, output and exits, `--no-gate` and `--loop-pass`, the rubric's `**Scope:**`, `Loop closed at` and `Fact-check runs:` lines, and the shared text-only rules.
- **Out of scope:** the points listed as settled, and whether the changes should have been made.
- **Escalate:** Finding 1, to the orchestrator: rate it with the security critic's view if that critic raises it too. Finding 2, for its timing.
- **Decisions I made:**
  - Findings 1, 4 and 8 build on Fact-checks 17, 14 and 20, and Finding 3 on the histories in Fact-check 16. I kept them because each is a contract the owner or a later pass binds to.
  - I rated Finding 1 Inconsistent, not Breaking: before these commits no option promised to stop a merge.
  - I changed nothing in the repository, wrote no files and left no process running.
