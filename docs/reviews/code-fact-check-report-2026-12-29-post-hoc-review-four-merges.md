Commit: 3b713f7e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-post-hoc-review-four-merges
**Scope:** `git diff main...HEAD`: the report `docs/working/research-2026-12-29-post-hoc-review-four-merges.md` and the rubric `docs/reviews/code-review-rubric-2026-12-29-post-hoc-review-four-merges.md`
**Replication:** k=1 (text-only scope, decision log 100)
**Checked:** 2026-12-29
**Total claims checked:** 33 (split claims counted separately)
**Summary:** 17 verified, 12 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

**The four Incorrect verdicts**
- **Claim 3:** the first line's workaround does not stop the merge that F1 describes.
- **Claim 20:** units 1 and 3 include a file that the merge gate refuses from any build loop.
- **Claim 13b:** F8's new words would count every old build, and count it as today's spend.
- **Claim 11a:** the workflow says outright that the pass count does not restart.

Path shorthand:
- `REPORT` = `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`
- `RUBRIC` = `docs/reviews/code-review-rubric-2026-12-29-post-hoc-review-four-merges.md`
- `S` = `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges`
- `W` = the worktree

Runs behind the `executed` verdicts (cwd `S/fc2` for all but E5; each exited 0 unless noted):

| Run | Command | Time (UTC) | Output |
|---|---|---|---|
| E1 | `python3 W/scripts/loop-spend.py a73a2d2ee5766c8e3`, then `node S/recount.mjs DIR a73a2d2ee5766c8e3` | 20:56:24 | `S/fc2/second.txt` |
| E2 | `python3 S/compare.py W/scripts/loop-spend.py` | after E1 | `S/fc2/compare.txt` |
| E3 | `bats S/cases.bats` | 20:57:04 | `S/fc2/cases.txt` |
| E4 | `bats fc2.bats` (my two probes, throwaway repos) | 21:00:10 | `S/fc2/fc2.txt` |
| E5 | `scripts/confine-tests.sh --probe` (exit 3), `scripts/hermeticity-lint --root .` (exit status not captured: piped to `tail`), cwd `W` | not stamped | not saved; quoted in Claim 19 |
| E6 | `bash S/fc2/run.sh` (sizes, build counts, row types) | 20:59:23 | `S/fc2/run.txt` |

E4's first run failed to find the scripts, because the fixture derives the repo root from the test's folder. I fixed the path and reran it. The figures above are the rerun.

---

## Claim 1: "Nothing has to be fixed before the next build is started or counted."

**Location:** `REPORT:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers starting a build and counting its spend; does not establish that a build can safely be stopped later (Claim 3).
**Legibility-target:** for-orchestrator-synthesis

The count holds on every finished build that prints a figure (Claim 16). The start rule reads the answer: "a brief's first run (DISPATCHED 0, absent or not)" starts only when `--check-answer` "prints `keep`" (`skills/dev-cycle/SKILL.md:1624-1627`; bullet read whole). No cycle record holds a ` spent: ` line yet (paraphrased — no quote available because the claim covers absence, `rg` found none).

**Evidence:** `skills/dev-cycle/SKILL.md:1624-1628`, `S/fc2/compare.txt`

---

## Claim 2: "The spend count is right to the token."

**Location:** `REPORT:1`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers finished build loops logged on this machine for which the script prints a total; does not establish the total for loops that print `?`, or for usage that is never logged.
**Legibility-target:** for-author

E2 printed "equal 149 differ 0 of which at-least 34", plus three `? 2 logs for agent` lines. So the script gave no count for 3 loops, and gave 34 totals as "at least". The report says so further down (`REPORT:140-142`), but the first line has no qualifier, and it is the line the owner relies on.

More precise: "The spend count matched a second count to the token on every finished build it gives a figure for."

**Evidence:** `REPORT:140`, `S/fc2/compare.txt`

---

## Claim 3: "until F1 and F2 are fixed, give a [2] or [3] in session and also change any answers-file line that says otherwise"

**Location:** `REPORT:1`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a self-merge brief whose branch is already `ready` when the [2] is given; does not dispute that the advice makes `--check-answer` print `drop`, or that a loop still running in this session is stopped.
**Legibility-target:** for-author

The advice cures the `skip` problem (F2) but not F1's main case. I built the state the advice produces: [2] recorded on the entry, no answers file at all, branch ready. E4 printed `drop Q-130`, and then `--merge` printed "merged docs/working/briefs/2026-10-01-x.md ...".

F1 itself says the same at `REPORT:46`: "an entry reading [2] printed `drop`, and `--merge` then merged the branch". Pass 1's fact-check claim 17 says a [2] given in session "has the same gap, more widely". An owner who follows the first line would believe the merge is stopped when it is not.

A [3] is also offered as a way to stop "a build or its merge", but by design it stops neither the current run nor its merge: "A run already going finishes, and its work is merged or filed as usual" (`skills/dev-cycle/SKILL.md:1193-1194`).

Accurate advice would be: "give a [2] in session, say that a finished branch must not be merged, and change any answers-file line that says otherwise. A [3] stops only later runs."

**Evidence:** `REPORT:1`, `REPORT:46`, `skills/dev-cycle/SKILL.md:932-934`, `skills/dev-cycle/SKILL.md:1130`, `skills/dev-cycle/SKILL.md:1190-1194`, `S/fc2/fc2.txt`

---

## Claim 4: the table of which pass read each commit

**Location:** `REPORT:12-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every commit in the four merge ranges against each review report's stamp and scope line; does not establish how carefully a pass read a commit in its range.
**Legibility-target:** for-orchestrator-synthesis

I listed each range and read the stamp of every report at every commit that changed it.
- **ecd983c8:** passes at 391df3ad, 2db38759 and 2f16eca3, then a follow-up at 5ab545de with scope "`git diff c4baf0bd..HEAD` (three commits)".
- **0995b24a:** one pass, at 428b7668.
- **e14b31f8:** passes at 8746af78, ea65edaf and a34ad03a.
- **998be9ed:** no report.

The bold rows are the eight commits left over. c4baf0bd and b312ed97 change only `docs/reviews/`. e190166b changes one line of the skill besides records.

The four merge trees equal `git merge-tree`'s, and `git diff-tree --cc` printed nothing for each (paraphrased — no quote available because the result is equality and absence).

**Evidence:** `docs/reviews/code-fact-check-report-followup-2026-12-28-_feat..loop-spend-approval.md`, `docs/reviews/code-review-rubric-2026-12-28-_feat..text-only-review.md`, `docs/reviews/code-review-rubric-2026-12-28-_feat..loop-spend-count.md:1`

---

## Claim 5: "It lists c1595c8d and 1ff33c9f without saying whether they were reviewed. They were"

**Location:** `REPORT:34`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's wording and the follow-up fact-check's claims; does not establish that the follow-up's other critics commented on both commits.
**Legibility-target:** for-orchestrator-synthesis

The brief says only "c1595c8d and 1ff33c9f change three lines in two test files" (`docs/working/briefs/2026-12-29-post-hoc-review-four-merges.md`). The follow-up report has "**Location:** commit c1595c8d" (`:305`, `:321`) and "**Location:** commit 1ff33c9f" (`:337`, `:353`, `:369`, `:385`).

**Evidence:** `docs/reviews/code-fact-check-report-followup-2026-12-28-_feat..loop-spend-approval.md:305-385`

---

## Claim 6a: F1, "a finished self-merge branch can merge after the owner's [2]"

**Location:** `REPORT:42-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text's order and what the gate allows; does not establish that a live cycle has done it.
**Legibility-target:** for-orchestrator-synthesis

The self-merge bullet runs "`--merge BRIEF --expect TIP`" (`skills/dev-cycle/SKILL.md:932-934`; bullet read to `:953`), and answers come at "Then answers, only through `--check-answer`" (`:1130`). The quoted sentence is on main at `:1191-1192`. E4 confirms the merge under `drop`. Pass 1's saved run (`S/sec/sec.txt`) shows it under both `skip` states, for a `reapprove-` entry, and for a [3].

**Evidence:** `skills/dev-cycle/SKILL.md:932-953`, `skills/dev-cycle/SKILL.md:1130`, `skills/dev-cycle/SKILL.md:1190-1194`, `S/fc2/fc2.txt`, `S/sec/sec.txt`

---

## Claim 6b: F1's proposed words for the self-merge bullet

**Location:** `REPORT:49`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the words read in place against step 7's go rules; does not establish how a cycle would follow them.
**Legibility-target:** for-author

The words close the gap. But "On `drop` or `skip` ... do not merge" also catches a `skip` made only of a [1] and a [3]. E3 printed one: "skip Q-130: its entry ... reads keep but ... reads done". Neither answer objects to the merge. The skill says of a hold: "A run already going finishes, and its work is merged or filed as usual" (`skills/dev-cycle/SKILL.md:1193-1194`), and F1 itself says a [3] still merges (`REPORT:47`). So the new words contradict the text beside them in that case.

More precise: hold on a `skip` only when one of the answers it names reads `drop`, or when the skip names a file that could not be read. Otherwise state that holding is a deliberate change to the [3] rule. F2's added sentence, "nothing new starts or merges" (`REPORT:59`), needs the same choice.

**Evidence:** `REPORT:47-49`, `REPORT:59`, `skills/dev-cycle/SKILL.md:1190-1195`, `S/fc2/cases.txt`

---

## Claim 7a: F2, how a changed answer is read and what follows

**Location:** `REPORT:51-57`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the answer readings and step 10's condition; does not establish that a live cycle would restart a loop after a [2].
**Legibility-target:** for-author

E3 confirms the readings: a recorded go with a [2] in a file prints `skip`, and so does a session [3] with a file [1]. Step 10 rereads the answer only for "a brief's first run ... and any run of a brief with a `reapprove-` entry or a `hold` item" (`skills/dev-cycle/SKILL.md:1624-1625`). `S/sec/sec.txt` shows `--prompt` printing `dispatched 2` under `drop` and `skip`.

What is missing is in the worst case ([1] in a file, then [2] in session). The skill already has a rule for a session answer that a file contradicts: "an answers file's line that reads another option still makes `--check-answer` skip, so name its PATH:LINE and ask the owner for the same option in both places" (`:1200-1202`). The owner would therefore be asked. The rest of the case stands: the brief stays open and may run again. "Nothing says ... what the owner must do" is true only for an answer written in a file alone.

**Evidence:** `skills/dev-cycle/SKILL.md:1175-1176`, `skills/dev-cycle/SKILL.md:1199-1202`, `skills/dev-cycle/SKILL.md:1624-1628`, `S/fc2/cases.txt`, `S/sec/sec.txt`

---

## Claim 7b: F2's proposed words for steps 7, 8 and 10

**Location:** `REPORT:58-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers whether the words match the reader's behaviour and close the step 10 gap; does not cover the "nothing new ... merges" clause (Claim 6b) or how the `docs/dev-cycle.md` edit would land (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

"Given in session ... and if the [3] is in an answers file, that line must change too" matches E3: a hold in a file with [1] in session prints `skip`, and `keep` once both agree. The step 10 words bring every brief that has a go question under the reread. The current sentence is pinned at `test/scripts/build-loop-orchestrator.bats:1917`, so the test must change with it, and unit 1 lists the test.

**Evidence:** `skills/dev-cycle/SKILL.md:1194-1195`, `skills/dev-cycle/SKILL.md:1307`, `test/scripts/build-loop-orchestrator.bats:1917`, `S/fc2/cases.txt`

---

## Claim 8a: F3, a raw log makes a text-only branch `full`

**Location:** `REPORT:62-67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the command's rule for a `.log` file and the two texts that ask for such files; I did not rerun the command, and rely on its passing test and pass 1's `S/raw.txt`.
**Legibility-target:** for-orchestrator-synthesis

A file that is neither a test nor `.md` reaches "{ other = 1 }", and the end rule prints `full` (`skills/code-review/SKILL.md:175-176`). The fact-check skill says "captured to a file (e.g., under `docs/reviews/execution-logs/`)" (`skills/code-fact-check/SKILL.md:237`), and the rubric reference says the same at `:629`. e190166b, inside 0995b24a, added three `.log` files there. One narrow exception to "any file there": a file named like a test (`.bats`) passes.

**Evidence:** `skills/code-review/SKILL.md:171-177`, `skills/code-fact-check/SKILL.md:235-239`, `skills/code-review/references/rubric.md:627-629`

---

## Claim 8b: F3's proposed words

**Location:** `REPORT:68`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the words against the two rules that ask for saved output; does not establish which rule the owner prefers.
**Legibility-target:** for-author

The words would keep the scope text-only. They also collide with a rule they do not mention. The fact-check skill requires output "referenced from the claim's `**Evidence:**` line", because "the reader must be able to open the captured output" (`skills/code-fact-check/SKILL.md:237-239`). If the log is not committed, that reference points at nothing for a later reader. Neither `skills/code-fact-check/SKILL.md` nor `references/rubric.md` is in unit 3's file list.

More precise: say on a text-only branch where the output goes instead (a scratch path, or an `.md` file under `docs/reviews/`), or add an exception to both texts.

**Evidence:** `skills/code-fact-check/SKILL.md:235-239`, `skills/code-review/references/rubric.md:627-629`, `REPORT:222`

---

## Claim 9a: F4, the `spent:` line logs one run and the size line reads a whole build

**Location:** `REPORT:70-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of steps 7, 8 and 9; does not establish how a cycle would reconcile it.
**Legibility-target:** for-orchestrator-synthesis

Step 7 writes one line "For each build loop whose task notification this session read" (`skills/dev-cycle/SKILL.md:886`), with no run number. Step 8 reads "three finished loops of that size (step 7's `spent:` lines" (`:1302`), while "One go covers the brief end to end: every run up to the cap" (`:1311`). The list at `:1485-1487` names steps 0.1, 0.5, 1, 2, 4, 4b, 7 and 10, not 8.

**Evidence:** `skills/dev-cycle/SKILL.md:886-893`, `skills/dev-cycle/SKILL.md:1299-1303`, `skills/dev-cycle/SKILL.md:1311`, `skills/dev-cycle/SKILL.md:1484-1491`

---

## Claim 9b: F4's proposed words and their line numbers

**Location:** `REPORT:77-79`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the replacements at the cited lines; does not cover other wordings that would do the same job.
**Legibility-target:** for-author

- **Wrong lines.** The two `STEM spent:` forms are at `:888` ("The `7.` line adds `STEM spent: W weighted (R raw)") and `:891` ("write `STEM spent: ? (REASON"), not `:889` and `:892`.
- **A rule is lost.** The replacement for `:1301-1302` drops "leaving out one whose W is `?`" and does not say what a sum does when one run reads `?` or has a `+`. The dropped words are pinned at `test/scripts/build-loop-orchestrator.bats:1910`. Unit 2's file list (`REPORT:221`) does not include that test file, which also pins the `STEM spent:` form (`:1915`).
- **The search works.** `rg -n ' spent: '` matches both new forms.

**Evidence:** `skills/dev-cycle/SKILL.md:888-892`, `skills/dev-cycle/SKILL.md:1301-1303`, `test/scripts/build-loop-orchestrator.bats:1910`, `test/scripts/build-loop-orchestrator.bats:1915`, `REPORT:221`

---

## Claim 10: F5, when a [3] takes effect, and its proposed words

**Location:** `REPORT:81-85`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gap and the replacement read in place; does not establish that a loop has ended with a held slot.
**Legibility-target:** for-author

The gap is real: `:1707` says only "its [3] "held"", and `:1722` sets a wakeup for a [2] alone. But the replaced words run on: "note and item together, so step 9 lands them and step 10 can start the brief in the same iteration" (`skills/dev-cycle/SKILL.md:1189-1190`). With "A go or a hold" in front, the sentence says a hold lets step 10 start the brief.

More precise: "A go or a hold given in session is applied as its answer is written, note and item together, so step 9 lands them; after a go, step 10 can start the brief in the same iteration." The tail is pinned at `test/scripts/build-loop-orchestrator.bats:1914`.

**Evidence:** `skills/dev-cycle/SKILL.md:1188-1190`, `skills/dev-cycle/SKILL.md:1707`, `skills/dev-cycle/SKILL.md:1721-1723`, `test/scripts/build-loop-orchestrator.bats:1914`

---

## Claim 11a: F6, "after a clean first pass, a late fix restarts the text-only count" ("Its pass count ... start again")

**Location:** `REPORT:87-89`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pass count that the cap uses; does not cover the `Fact-check runs:` line, which does restart (Claim 11b).
**Legibility-target:** for-author

The workflow rules this out in words: the count "never starts again at 1 (a `Loop closed at` line resets the review range, not this counter)" (`workflows/review-fix-loop.md:30`; paragraph read whole). The text-only section keeps that rule: "Everything else here holds" (`:87`). So the late pass is pass 2 of 2.

The skill's "starts a new loop, as Step 1 says" (`skills/code-review/SKILL.md:203`) resets the range and the markers. On a text-only branch the range is the full branch anyway. Pass 1's fact-check claim 14 and API finding 4 made the same reading without citing `:30`.

What is left of F6 is the `Fact-check runs:` line. The case is smaller than described, and rubric row A7 needs the same correction.

**Evidence:** `workflows/review-fix-loop.md:30`, `workflows/review-fix-loop.md:87`, `skills/code-review/SKILL.md:143-146`, `skills/code-review/SKILL.md:202-204`

---

## Claim 11b: F6, "`Fact-check runs:` line start again"

**Location:** `REPORT:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric line only; does not establish any effect on a gate, since "no merge waits on it".
**Legibility-target:** for-orchestrator-synthesis

"a pass that starts a new loop, as SKILL.md's Step 1 decides it, writes the line afresh with its own number" (`skills/code-review/references/rubric.md:44-45`). A clean pass adds the marker (`skills/code-review/SKILL.md:149-150`), and `workflows/review-fix-loop.md:84` removes it only when a scope condition fails. The rubric would then read `1` where `1, 1` was made.

**Evidence:** `skills/code-review/references/rubric.md:41-46`, `workflows/review-fix-loop.md:84`

---

## Claim 11c: F6's proposed words

**Location:** `REPORT:91`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the words against the other reader of the marker; does not establish that a text-only branch has been sent back.
**Legibility-target:** for-author

"Whenever another pass follows, first remove the `Loop closed at` line" is too wide. A branch sent back for a merge conflict needs that line: the exemption block reads `REVIEWED=$(grep '^Loop closed at ' "$RUBRIC"` (`workflows/review-fix-loop.md:38`), and the text says "a missing `Loop closed at` line's included" among the cases that lose the exemption (`:47`). A loop that follows the new words literally would lose it.

More precise: "When a fix for a Consider item makes a second pass due, first remove the `Loop closed at` line the first pass wrote."

**Evidence:** `workflows/review-fix-loop.md:32-47`, `workflows/review-fix-loop.md:87`

---

## Claim 12: F7, four gaps at the edges of the spend script

**Location:** `REPORT:93-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four gaps and the words proposed; does not establish that merging the folders gives the true total for the third build.
**Legibility-target:** for-orchestrator-synthesis

- **Two sessions:** `if len(found) != 1` raises `Unknown` (`scripts/loop-spend.py:186-187`). E2 lists exactly three finished loops. For two, both folders share all messages (207 of 207, 350 of 350). For the third they share none (33 and 91), per `S/dups.txt`. The earlier trigger is real: "revisit if a build loop's record reads `? 2 logs`" (that branch's rubric, `:48`).
- **Docstring:** only keys outside `KNOWN` are tested (`scripts/loop-spend.py:83`), so a count inside a known field passes. A known row type that carries usage is skipped at `:124`.
- **Cancelling:** `max(0, unlogged.get(ident, 0), n - counted.get(ident, 0))` (`:232`) is 0 for one of each.
- **Row name:** in E6, all 1,775 non-assistant rows with a `usage` key are `attachment` rows. None is a `user` row.

**Evidence:** `scripts/loop-spend.py:26-29`, `scripts/loop-spend.py:45-48`, `scripts/loop-spend.py:79-85`, `scripts/loop-spend.py:123-126`, `scripts/loop-spend.py:185-187`, `scripts/loop-spend.py:229-233`, `docs/reviews/code-review-rubric-2026-12-28-_feat..loop-spend-count.md:48`, `S/fc2/compare.txt`, `S/fc2/run.txt`, `S/dups.txt`

---

## Claim 13a: F8, "`Spent today` can be low without a mark"

**Location:** `REPORT:102-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text's trigger and total rule; does not establish that it has happened.
**Legibility-target:** for-orchestrator-synthesis

A line is written only for a loop "whose task notification this session read since the last iteration" (`skills/dev-cycle/SKILL.md:886-887`), and the marks apply only to lines that exist: "`N+` when one has a `+`, `N+?` when the W of one is `?`" (`:893`).

**Evidence:** `skills/dev-cycle/SKILL.md:886-893`

---

## Claim 13b: F8's proposed words

**Location:** `REPORT:106`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the words read in place on the first iteration after they land; does not dispute that the script finds an agent in any session.
**Legibility-target:** for-author

The words are "For each task ID on a `10.` line whose run has ended and that no `spent:` line covers yet, whichever session ran it". They have no start date, and no record holds a `spent:` line yet. I counted 215 "dispatched N, task ID" entries across the cycle records.

- **Backlog:** the next iteration would have to run the script for every past build it finds.
- **Wrong day:** the total is "the sum of W over the `7.` lines in this record" (`skills/dev-cycle/SKILL.md:893`), so all of them would be added to `Spent today`. The fix for a low total would make it far too high.
- **Reading rule:** it also needs `10.` lines from older records, which `:1485-1487` gives step 7 no clear leave to search in full.

More precise: limit it to dispatches from the date the change lands, or to those the last full block lists as running, and say that a build which ended on an earlier day is logged but left out of `Spent today`.

**Evidence:** `REPORT:106`, `skills/dev-cycle/SKILL.md:886-893`, `skills/dev-cycle/SKILL.md:1484-1491`, `docs/working/cycles/`

---

## Claim 14: F9, the five wording rows

**Location:** `REPORT:108-116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each fault and whether the new words fit in place; does not cover how the `docs/dev-cycle.md` row would land (Claim 20), and the `:1196` change documents its gap and does not close it.
**Legibility-target:** for-author

- **`:1196`:** only the newest entry is read ("of a brief's several, only the newest", `skills/dev-cycle/SKILL.md:1182`). After the change, a [2] written in a file against an older entry is still ignored without a word. For a unit about making a "no" count, that residue is worth a line in the final message.
- **`:1314`:** "N the brief's DISPATCHED" does repeat, and "unless WT's questions files hold one with that slug" (`:1294`) carries over by "every rule here for an `approve-STEM` entry holds for it too" (`:1316`).
- **`:1300`:** a code change needs a confirming pass after its first `--loop-pass` run (`workflows/review-fix-loop.md:63`, `workflows/pr-prep.md:159`), so two passes at least.
- **`skills/code-review/SKILL.md:164`:** Stage 1.5 (`:856-869`) does not carry the exception.
- **`docs/dev-cycle.md:41-47`:** no mention of the second ask.

**Evidence:** `skills/dev-cycle/SKILL.md:1182`, `skills/dev-cycle/SKILL.md:1196-1197`, `skills/dev-cycle/SKILL.md:1293-1316`, `skills/code-review/SKILL.md:163-165`, `skills/code-review/SKILL.md:856-869`, `docs/dev-cycle.md:39-47`

---

## Claim 15: F10, the informational items

**Location:** `REPORT:118-123`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures against saved outputs and main; I read pass 1's mutation results and did not rerun them, nor recount the 43 phrases.
**Legibility-target:** for-orchestrator-synthesis

- **54 breaks:** the three mutation files hold 31 `caught` and 23 `SURVIVES` lines (54), with one target not found. The script part is 22 of 23.
- **d8219e35:** five loops printed a total with no `+` before the fix, short by 0.52% to 1.93% in the saved table (up to about 2% of the old total), and all five now print no `+` (`S/factcheck/recount.txt`).
- **Growth:** the skill was 124,331 characters at 6977b1a4 and is 148,204 at c1cc01a3 (E6). That is about 3,300 to 3,400 a day over seven days. The plan says "about 1,240 characters a day" (`docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:136`).
- **Five files:** the tech-debt report lists five restating files, though its heading says six (`:114`).

**Evidence:** `S/factcheck/mut1.txt`, `S/factcheck/mut2.txt`, `S/factcheck/mut3.txt`, `S/factcheck/recount.txt`, `S/fc2/run.txt`, `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md:136`, `docs/reviews/tech-debt-triage-2026-12-29-post-hoc-review-four-merges.md:114-121`

---

## Claim 16: the second count and its figures

**Location:** `REPORT:125-144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number in the table and the totals below it, as the logs stood at 20:56 UTC; does not establish usage that is never logged. The 145 of 155 and the 0.15% come from pass 1's saved outputs, not a rerun.
**Legibility-target:** for-orchestrator-synthesis

E1 gave the same figures from both counters: input 43,327; 5-minute cache writes 2,691,110; 1-hour writes 0; cache reads 27,890,109; output 400,610; raw 31,025,156; 11 agents. Weighted was 8.20M from the script and 8,199,275.4 from the second counter. The Node script shares no code with the Python one. Unlike the script, it keeps the last usage row for a message, and it counts requests by ID as a cross-check.

E2 gave 149 equal, 0 different, 34 "at least", 3 `?`. E6 counts 59 builds since 2026-12-21, 54 of them from 3M to 14M.

**Evidence:** `S/fc2/second.txt`, `S/fc2/compare.txt`, `S/fc2/run.txt`, `S/recount.mjs`, `S/factcheck/recount.txt`

---

## Claim 17: the case table for the go rules

**Location:** `REPORT:146-163`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all twelve rows: the readings by E3, the next actions by reading steps 7, 8 and 10; does not establish what a live cycle would do.
**Legibility-target:** for-orchestrator-synthesis

Each answer reading in the table matches E3's output. The brief's six required cases are all present. The "Hold in session, then go in a file" row is right that step 8 disagrees: "a later [1] starts it" (`skills/dev-cycle/SKILL.md:1307`), while the reader prints `skip`. The row "[2] in session after the build started" states F1's gap correctly, which is why the first line's advice (Claim 3) stands out.

**Evidence:** `skills/dev-cycle/SKILL.md:1182-1202`, `skills/dev-cycle/SKILL.md:1299-1316`, `skills/dev-cycle/SKILL.md:1624-1628`, `S/fc2/cases.txt`

---

## Claim 18: the text-only table, "The four places agree"

**Location:** `REPORT:165-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four places the brief names; does not cover `references/rubric.md` or `guides/pr-prep-quick-ref.md`, which repeat parts of the rule and which I only skimmed.
**Legibility-target:** for-orchestrator-synthesis

The cell on passes matches `workflows/review-fix-loop.md:82-83`. `workflows/pr-prep.md:255` reads "[usually 2](review-fix-loop.md#text-only-branches) on a text-only branch". `scripts/build-loop.sh:2485` reads "no --loop-pass, one fact-check run a pass, fewer passes" and names no `--no-gate`, as the report says. F6 as an edge case is narrower than stated (Claim 11a).

**Evidence:** `skills/code-review/SKILL.md:161-208`, `workflows/review-fix-loop.md:77-89`, `workflows/pr-prep.md:159`, `workflows/pr-prep.md:235`, `workflows/pr-prep.md:255`, `scripts/build-loop.sh:2485`

---

## Claim 19: the Tests section

**Location:** `REPORT:190-192`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the confinement probe and the lint, rerun, and the saved gate file; I did not rerun the four suites, and E5's output was not saved to a file.
**Legibility-target:** for-automated-gate

E5: the probe printed "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." and exited 3. The lint ran to its closing note; I piped it, so I did not capture its own exit status. `S/gate1.txt` has the plan line `1..129`, 129 `ok` lines and no `not ok`.

**Evidence:** `S/gate1.txt`, `REPORT:192`

---

## Claim 20: units 1 and 3 can be briefed with `docs/dev-cycle.md` among their files

**Location:** `REPORT:220`, `REPORT:222`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a build-loop branch under either policy; does not cover an edit made by the owner or by a session they ask.
**Legibility-target:** for-author

The report calls these "Three pieces of work to brief" and lists `docs/dev-cycle.md` in units 1 and 3. The merge gate refuses that file from any build loop. I ran `--check` on a **review** brief whose branch edits it, and E4 printed "refuse ... 1 of 2 changed paths refused" and "deny ... M docs/dev-cycle.md: one of the dev cycle's own files".

The settings page says the same: "Under both policies the N rules refuse a change to `docs/constraints.md`, this file" (`docs/dev-cycle.md:30-31`). The loop prompt forbids it too: "Never write the questions files, docs/working/watching.md, the roadmap, docs/dev-cycle.md" (`scripts/build-loop.sh:2501`).

A brief written from the report as it stands would end as stopped, after the tokens are spent. The settings-page edits (F2's `:43-44` and F9's last row) need to be split off for the owner, or for a session they ask. Rubric rows A2 and C4 depend on this.

**Evidence:** `docs/dev-cycle.md:30-34`, `scripts/build-loop.sh:480-495`, `scripts/build-loop.sh:1647-1648`, `scripts/build-loop.sh:2501`, `S/fc2/fc2.txt`

---

## Claim 21: "`workflows/` is on the list of paths that always need the owner's approval to merge"

**Location:** `REPORT:222`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the never line and the gate's fixed floor; does not establish each future brief's policy line.
**Legibility-target:** for-author

True of `workflows/` ("Self-merge never: workflows/ guides/owner-questions.md", `docs/dev-cycle.md:11`). By saying it for unit 3 alone, the report implies that units 1 and 2 can merge themselves. They cannot. Both change `skills/dev-cycle/SKILL.md`, and every `SKILL.md` is on the floor: the instruction-file pattern ends `|^skill\.md$` (`scripts/lib/dev-cycle-read.sh`, `INSTRUCTION_FILE`).

More precise: "All three units change a skill file, so each needs the owner's approval to merge."

**Evidence:** `docs/dev-cycle.md:11`, `docs/dev-cycle.md:20-25`, `docs/dev-cycle.md:55-56`, `scripts/lib/dev-cycle-read.sh:678-690`

---

## Claim 22: "Until it lands, treat a `skip` on a go question as "start nothing, merge nothing""

**Location:** `REPORT:220`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the interim rule for the cycle against F1's two states; does not establish that the cycle reads this doc before each merge.
**Legibility-target:** for-author

The interim rule covers `skip` and leaves out `drop`, which is F1's main case. E4 shows the merge going through under `drop`. Nothing tells the cycle to run the check before `--merge` in the meantime.

More precise: "Until it lands, run `--check-answer` on the brief's go question before every self-merge and every dispatch, and on `drop` or `skip` start nothing and merge nothing" (with Claim 6b's exception for [1] against [3], if wanted).

**Evidence:** `REPORT:46-49`, `REPORT:220`, `S/fc2/fc2.txt`

---

## Claim 23a: rubric rows, citations, tiers and `Split` targets, apart from A2, A7, A12 and A14

**Location:** `RUBRIC:16-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers R1, A1, A3 to A6, A8 to A11, A13 and C1 to C8 against main, pass 1's reports, the severity mapping and the report's units; does not establish that the units can land as listed (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

- **Citations:** each cited line on main holds the subject named, and each source number matches the pass 1 report.
- **Tiers:** R1 is red by "an instruction that an agent follows ... is behavior" (`skills/code-review/references/rubric.md:437-439`). A8 is amber as "Incorrect (high) on a comment/doc only" (`:398`). Security Medium, API Inconsistent, Stale and Mostly accurate map to amber (`:398`). C8 is green because contextual critics "default to 🟢" (`:401-402`).
- **Targets:** units 1, 2 and 3 name the findings these rows point to.

**Evidence:** `RUBRIC:16`, `RUBRIC:24-36`, `RUBRIC:45-52`, `skills/code-review/references/rubric.md:395-410`, `skills/code-review/references/rubric.md:429-441`, `REPORT:220-222`

---

## Claim 23b: rows A2 and A7, the findings as worded

**Location:** `RUBRIC:25`, `RUBRIC:30`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording of the two rows; does not dispute their amber tier, which their sources support.
**Legibility-target:** for-author

- **A2** says a changed answer in a file reads as `skip`, "and the text does not say so". The text does: "A file answer that disagrees with another or with the entry's own answer ... prints a `skip`" (`skills/dev-cycle/SKILL.md:1154-1156`). What is not said is what then happens to a running loop, or that the owner must answer in session.
- **A7** says the leftover line "restarts the text-only count". The pass count does not restart. Only the `Fact-check runs:` line does (Claims 11a and 11b).

**Evidence:** `skills/dev-cycle/SKILL.md:1154-1158`, `workflows/review-fix-loop.md:30`, `skills/code-review/references/rubric.md:44-45`

---

## Claim 23c: row A12, `Split: follow-up unit 1`

**Location:** `RUBRIC:35`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what unit 1 says it will test; does not establish what its brief will contain.
**Legibility-target:** for-author

The row's gap is that no test covers "its branch does not merge" or "no later run starts". Unit 1's test line pins two other sentences: "pin the new sentence in step 7's merge bullet and the one in step 10" (`REPORT:220`). Unit 1 names neither F10 nor these two phrases, so the row could close with its gap still open. Adding the two phrases to unit 1's test line would match the row.

**Evidence:** `REPORT:121`, `REPORT:220`, `RUBRIC:35`

---

## Claim 23d: row A14's amber tier

**Location:** `RUBRIC:37`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the mapping of the row's two stated sources; does not judge how much the finding matters.
**Legibility-target:** for-author

The sources are "tech debt 1 + API consistency 7", rated "Medium; Minor". API Minor maps to green (`skills/code-review/references/rubric.md:399`). A contextual critic's finding is green unless confirmed through the executable-defect channel (`:401-404`), and "Convergence alone no longer escalates a tier" (`:500`). By those rules the row is 🟢, as C8 is. The error is on the cautious side.

**Evidence:** `skills/code-review/references/rubric.md:395-410`, `skills/code-review/references/rubric.md:493-509`, `RUBRIC:37`, `RUBRIC:52`

---

## Claims Requiring Attention

### Incorrect
- **Claim 3** (`REPORT:1`): a [2] given in session does not stop a ready branch from merging, and a [3] never does. Tell the owner also to say that the finished branch must not be merged.
- **Claim 11a** (`REPORT:87-89`): the pass count does not restart (`workflows/review-fix-loop.md:30`). Cut F6 down to the `Fact-check runs:` line.
- **Claim 13b** (`REPORT:106`): the new words would log every past build and add it to `Spent today`. Give them a start date and leave earlier days out of the total.
- **Claim 20** (`REPORT:220`, `:222`): the gate refuses `docs/dev-cycle.md` from any build loop. Take those edits out of units 1 and 3.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`REPORT:1`): add "on every finished build it gives a figure for".
- **Claim 6b** (`REPORT:49`): a `skip` of [1] against [3] would hold a merge that both answers allow.
- **Claim 7a** (`REPORT:57`): mention the rule at `:1199-1202` that asks for the same option in both places.
- **Claim 8b** (`REPORT:68`): the words conflict with the fact-check skill's rule that a reader can open the saved output.
- **Claim 9b** (`REPORT:77-78`): the lines are `:888` and `:891`; keep a rule for `?`; add the orchestrator test file to unit 2.
- **Claim 10** (`REPORT:85`): as placed, the sentence says a hold lets the brief start.
- **Claim 11c** (`REPORT:91`): limit the removal to the Consider-fix case.
- **Claim 21** (`REPORT:222`): all three units need the owner's approval.
- **Claim 22** (`REPORT:220`): the interim rule leaves out `drop`.
- **Claim 23b** (`RUBRIC:25`, `:30`): reword A2 and A7.
- **Claim 23c** (`RUBRIC:35`): unit 1 does not name A12's two phrases.
- **Claim 23d** (`RUBRIC:37`): A14 maps to green.

### Unverifiable
- None.

## Escalations

- **To the orchestrator (Claims 3, 20, 13b):** these change what the owner is told on the first line and what the cycle would brief. On a text-only scope, where an instruction an agent follows counts as behavior, Claims 13b and 20 look red. Claim 3 instructs the owner and the cycle, so I would treat it the same way. Your call.
- **To the security reviewer (Claims 3, 6b, 22):** is "do not merge on `drop`, on a `skip` that names a `drop`, or on a `skip` from an unreadable file" enough, or should every `skip` hold?
- **To the API-consistency reviewer (Claims 8b, 9b, 13b):** check the record format after the F4 and F8 changes together: run number, `?` in a sum, `+` in a sum, and which day a late build counts toward.

No fabricated symbol or option turned up, so nothing here qualifies for `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message, with a verdict on every claim that carries weight."
- **Answered:** the first line; the pass table and the correction to the brief; F1 to F10 with their proposed words; both rule tables; the second count; every rubric row's citation, tier and `Split` target.
- **Out of scope:** whether the four merges should have been made, the prose of the five other pass 1 records, and wording style.
- **Escalate:** the items under "Escalations". Not rerun: the four test suites, pass 1's 54 mutations, its 155-tree count, and its `skip`, `reapprove-` and dispatch probes. For those I read the saved outputs.
- **Decisions I made:** I split findings into "what happens" and "proposed words" where the verdicts differed. I treated the report's list of work to brief as a claim that it can be briefed. I left no process running and wrote only in `S/fc2/`; the worktree is clean.
