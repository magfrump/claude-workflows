Commit: 159378f9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-post-hoc-review-four-merges
**Scope:** `docs/working/research-2026-12-29-post-hoc-review-four-merges.md` at 159378f9, weighted to what changed since 3b713f7e
**Replication:** k=1 (text-only scope, decision log 100)
**Checked:** 2026-12-29
**Total claims checked:** 22 (split claims counted separately)
**Summary:** 16 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

**What still needs a change**
- **Claim 11a (Incorrect):** F9's new words for `:1196` can block a brief that the owner has approved on the newest question. The answer they tell the cycle to ask for does not release it.
- **Claim 2b:** the first line's advice covers the merge but not a next run started in the same iteration. "A [3] stops only later runs" holds only for a [3] given in session.
- **Claims 3b, 12:** a "no" in words reads as `keep` in most cases, but as `skip` when it replaces the line the go was recorded from.
- **Claim 9b:** F7's rule for "finished" does not decide two of the three real cases.
- **Claim 13b:** one of the three test quotes listed for unit 2 need not change.

I applied each unit's proposed words to a scratch copy and ran every test file that reads the edited texts. Only the test that the report names failed, and only for units 1 and 2.

Path shorthand:
- `REPORT` = `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`
- `SKILL` = `skills/dev-cycle/SKILL.md`
- `S` = `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges`

Runs behind the `executed` verdicts (2026-12-29 UTC, cwd `S/fc3`):

| Run | Command | Time | Exit | Output |
|---|---|---|---|---|
| E1 | `bats fc3.bats` (answer histories, throwaway repos) | 21:06:00 | 0 | `S/fc3/answers.txt` |
| E2 | `bash run.sh`: `edit.py` puts each unit's words in a scratch copy, then `bats` runs the test files that read those texts, 768 tests a copy | 21:06:00 to 21:13:58 | copies 1 and 2: 1; copies 0 and 3: 0 failures | `S/fc3/run.txt`, `S/fc3/tests0.txt` to `tests3.txt`, `S/fc3/edit1.txt` to `edit3.txt` |
| E3 | `python3 -I pins.py` (which quoted phrases each unit breaks) | 21:16:03 | 0 | `S/fc3/pins.txt` |
| E4 | `python3 -I scope.py` (the text-only command on made-up diff lines) | 21:16:25 | 0 | `S/fc3/scope.txt` |
| E5 | inline Python calling `usage_parts` in `scripts/loop-spend.py` | about 21:10 | 0 | not saved; quoted in Claim 9a |

Earlier probes that I read and did not rerun: `S/sec/sec.txt`, `S/sec/sec2.txt`, `S/fc2/fc2.txt`, `S/dups.txt`.

---

## Claim 1: the commit table, the second count, the text-only table and the Tests section are unchanged since the last fact-check

**Location:** `REPORT:10-36`, `REPORT:130-149`, `REPORT:175-182`, `REPORT:196-198`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte equality of these sections between 3b713f7e and 159378f9, and that main's files outside `docs/reviews` and `docs/working` equal c1cc01a3's; does not re-verify their content, which rests on `S/fc2.md` claims 4, 5, 16, 18 and 19.
**Legibility-target:** for-orchestrator-synthesis

`cmp` found each section identical, and `git diff --quiet c1cc01a3 159378f9` found no other file changed (paraphrased — no quote available because the result is equality).

**Evidence:** `REPORT:10-36`, `REPORT:130-149`, `REPORT:175-182`, `REPORT:196-198`

---

## Claim 2a: "the spend count matched a second count to the token on every finished build it gives a figure for"

**Location:** `REPORT:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers finished build loops logged on this machine, from the last pass's saved run; does not establish totals for the three that print `?`, or usage that is never logged.
**Legibility-target:** for-orchestrator-synthesis

The saved comparison ends "equal 149 differ 0 of which at-least 34" (`S/fc2/compare.txt`). The missing qualifier from the last pass is now there.

**Evidence:** `REPORT:1`, `REPORT:145`, `S/fc2/compare.txt`

---

## Claim 2b: "give a [2] in session, say in the same message that the finished branch must not be merged, and change any answers-file line that says otherwise. A [3] stops only later runs."

**Location:** `REPORT:1`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the advice against steps 7 and 10 as they stand; does not establish how often a brief waits for another run when the [2] arrives.
**Legibility-target:** for-author

The merge part is now right. Three gaps remain:

- **The next run.** The line promises to cover "a build or its merge", but the owner is told to forbid only the merge. A [2] in session is "acted on in the next iteration" (`SKILL:1210-1212`, the merge-entry bullet), and the final message calls it "dropped next iteration" (`SKILL:1707`). In that same iteration step 10 rereads the answer only for a first run or a brief with "a `reapprove-` entry or a `hold` item" (`SKILL:1624-1625`). So a brief sent back that iteration can still start. A saved probe shows "check-answer: drop Q-130" beside "dispatched 2" (`S/sec/sec2.txt`).
- **[3] in a file.** After a recorded go, the same probe shows a file [3] reading `skip`, again with "dispatched 2". That [3] does not stop later runs. Only one given in session does.
- **The file change must be committed.** Answers are read from "main's commit: an answer in a working tree is not seen until it lands" (`SKILL:1130-1131`).

More precise: "give a [2] in session, say in the same message that no further run may start and the finished branch must not be merged, and change and commit any answers-file line that says otherwise. A [3] given in session stops only later runs."

**Evidence:** `REPORT:1`, `SKILL:1130-1131`, `SKILL:1206-1212`, `SKILL:1624-1628`, `SKILL:1707`, `S/sec/sec2.txt`

---

## Claim 3a: F1, the branch merges on a `drop`, on a `skip`, and on a [2] on a `reapprove-` entry; one malformed answers file makes every go question it could answer read `skip`

**Location:** `REPORT:46-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate and the answer reader in throwaway repos; does not establish that a live cycle has merged such a branch.
**Legibility-target:** for-orchestrator-synthesis

- **Merges:** `S/sec/sec.txt` prints "merged docs/working/briefs/2026-10-01-x.md" for "ready; reapprove entry, [2]" and for both `skip` states. `S/fc2/fc2.txt` prints it for a plain `drop`.
- **Malformed file:** E1, with an unclosed fence, printed `skip` for both questions: "an answers file on or after its Opened: date cannot be read". A NUL byte did the same.
- **S1:** "no restriction may stop all self-merges" (`docs/constraints.md:15`).

**Evidence:** `SKILL:932-953`, `SKILL:1190-1194`, `docs/constraints.md:15`, `S/fc3/answers.txt`, `S/sec/sec.txt`, `S/fc2/fc2.txt`

---

## Claim 3b: "once a go is recorded, a "no" written in words in the file still reads as `keep`"

**Location:** `REPORT:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers four ways to write the words; does not affect F1's proposed text, which reads the words themselves in every case.
**Legibility-target:** for-author

E1's results:

| How the "no" is written | Reads |
|---|---|
| Go in session, then words in a file | `keep` |
| Go recorded from a file, words added on the line below | `keep` |
| Go recorded from a file, words added after the `[1]` | `keep` |
| Go recorded from a file, that line changed to words | `skip` |

The last one prints "no line of that answers file on the default branch reads that option for Q-130 now (deleted, changed, or the file gone)". It names neither `drop` nor `done`.

More precise: "still reads as `keep`, unless it replaces the line the go was recorded from, which reads as `skip`".

**Evidence:** `REPORT:47`, `S/fc3/answers.txt`

---

## Claim 3c: F1's proposed words for the self-merge bullet and the merge-entry bullet

**Location:** `REPORT:50`, `REPORT:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the words match what the reader prints and leave the tests passing; does not establish how a live cycle would follow them.
**Legibility-target:** for-orchestrator-synthesis

A `skip` caused by a disagreement does name each reading: "its entry in docs/working/questions.md reads drop but docs/human-author/answers-2026-10-02.txt:1 reads keep" (`S/sec/sec.txt`). So "a `skip` that names a `drop`" can be applied. Two file lines that disagree also name both (E1). The words agree with "A run already going finishes, and its work is merged or filed as usual" (`SKILL:1193-1194`). In E2 the insertion broke no test phrase.

**Evidence:** `SKILL:932-934`, `SKILL:1190-1194`, `SKILL:1203-1206`, `S/fc3/answers.txt`, `S/fc3/pins.txt`

---

## Claim 4a: F2, what happens after a changed answer, and the worst case

**Location:** `REPORT:56-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the readings, step 10's condition and the script's dispatch; does not establish that a live cycle would start the run, as the report says.
**Legibility-target:** for-orchestrator-synthesis

- **Readings:** E1 shows a recorded go with a file [3] reading `skip`.
- **Dispatch:** `S/sec/sec2.txt` shows "dispatched 2" under `drop`, under `skip` with a [2], and under `skip` with a [3].
- **Worst case:** it now matches "name its PATH:LINE and ask the owner for the same option in both places" (`SKILL:1201-1202`).
- **Line numbers:** `:1175`, `:1186`, `:1194-1202`, `:1307` and `:1624-1628` hold the subjects named.

**Evidence:** `SKILL:1175-1202`, `SKILL:1307`, `SKILL:1624-1628`, `S/fc3/answers.txt`, `S/sec/sec2.txt`

---

## Claim 4b: F2's proposed words for steps 7, 8 and 10

**Location:** `REPORT:61-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each text to replace exists once, that the new words read in place, and which tests change; does not establish a live cycle's behavior.
**Legibility-target:** for-orchestrator-synthesis

`edit.py` found each old phrase exactly once (`S/fc3/edit1.txt`), including "Until the run a go allows starts, read", which begins on `SKILL:1185`. The third label fits after "`awaiting go: STEM`, or `held: STEM`" (`SKILL:1628`). `docs/dev-cycle.md:43-44` reads "until you answer `[1]`", with no "in session".

**Evidence:** `SKILL:1185-1187`, `SKILL:1194-1195`, `SKILL:1307`, `SKILL:1624-1628`, `docs/dev-cycle.md:43-44`, `S/fc3/edit1.txt`

---

## Claim 5: F3, a `.log` or `.txt` file makes the scope `full`, and saving the output as `.md` avoids it

**Location:** `REPORT:66-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill's own command on three file types, and the two rules that ask for saved output; does not establish that reviewers will follow the new sentence.
**Legibility-target:** for-orchestrator-synthesis

E4 printed "a.log full", "a.txt full", "a.md text-only". The new sentence keeps "the reader must be able to open the captured output" (`skills/code-fact-check/SKILL.md:238-239`). A `.md` file in that subfolder is not taken for a rubric: the gate reads only `^docs/reviews/([^/]*-)?code-review-rubric[^/]*\.md$` (`scripts/lib/rubric-check.sh:289`). 0995b24a added three `.log` files there (paraphrased — no quote available because it is a file listing).

**Evidence:** `skills/code-review/SKILL.md:171-177`, `skills/code-fact-check/SKILL.md:235-239`, `skills/code-review/references/rubric.md:629`, `scripts/lib/rubric-check.sh:289`, `S/fc3/scope.txt`

---

## Claim 6: F4, the `spent:` line logs one run, and the proposed words with their line numbers

**Location:** `REPORT:74-83`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gap, the corrected line numbers and the words in place; does not establish how a cycle would group runs by brief in practice.
**Legibility-target:** for-orchestrator-synthesis

The two forms are at `SKILL:888` ("`STEM spent: W weighted (R raw)") and `SKILL:891` ("`STEM spent: ? (REASON; last context N tokens)"). C no longer collides with the run number. The size words at `:1301-1303` keep both a `?` rule and a `+` rule, and end as the original does. The search matches both new forms. At c1cc01a3 no cycle record holds ` spent: ` (paraphrased — no quote available because the claim covers absence; `rg -c` found none).

**Evidence:** `SKILL:886-893`, `SKILL:1299-1303`, `SKILL:1485-1490`, `S/fc3/edit2.txt`

---

## Claim 7: F5, a [3] given in session has no rule for when it acts, and the proposed words

**Location:** `REPORT:85-89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gap and the replacement read in place; does not establish that a loop has ended with a held slot.
**Legibility-target:** for-orchestrator-synthesis

`SKILL:1707` says only "its [3] "held"", and the wakeup rule names only "an `approve-STEM` entry's [2]" (`SKILL:1722`). The replacement now limits the start to "after a go", so it no longer says that a hold starts a brief. `:1188-1190` is the right range. E3 shows that it breaks the phrase quoted at `:1914`, as the report says.

**Evidence:** `SKILL:1188-1190`, `SKILL:1707`, `SKILL:1721-1723`, `S/fc3/pins.txt`

---

## Claim 8: F6, only the `Fact-check runs:` line restarts, and the proposed words

**Location:** `REPORT:91-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, the record line and the send-back exemption; does not establish that a loop has taken this path.
**Legibility-target:** for-orchestrator-synthesis

- **Pass count:** "a `Loop closed at` line resets the review range, not this counter" (`workflows/review-fix-loop.md:30`).
- **Record line:** "a pass that starts a new loop ... writes the line afresh with its own number" (`skills/code-review/references/rubric.md:44-45`; elided words read), and "no merge waits on it" (`:53`).
- **Send-back:** the exemption block reads `REVIEWED=$(grep '^Loop closed at ' "$RUBRIC"` (`workflows/review-fix-loop.md:38`), so leaving the line there is right.

**Evidence:** `workflows/review-fix-loop.md:30-47`, `workflows/review-fix-loop.md:84-87`, `skills/code-review/SKILL.md:202-203`, `skills/code-review/references/rubric.md:41-53`

---

## Claim 9a: F7, the four gaps, the corrected docstring and the compaction marks

**Location:** `REPORT:97-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the script does and the words for `:26-29`, `:45-46` and `:230-233`; does not establish the true total of the third build.
**Legibility-target:** for-orchestrator-synthesis

E5 printed, for a new count in each place: "server_tool_use passes", "output_tokens_details passes", "cache_creation stops: cache writes not split into 5-minute and 1-hour ones", "iterations kind stops: a request made of several model calls" and "top-level stops: unknown count 'new_tokens'". That is what the new docstring says.

Marks are counted once per row: `compactions += 1` (`scripts/loop-spend.py:122`), with no ID kept. Each copy of the two copied builds holds one mark. They have no `model-calls` folder, so their `+` would be true either way (paraphrased — no quote available because these are private logs, counts only).

**Evidence:** `scripts/loop-spend.py:26-29`, `scripts/loop-spend.py:42-49`, `scripts/loop-spend.py:79-99`, `scripts/loop-spend.py:112-137`, `scripts/loop-spend.py:183-188`, `scripts/loop-spend.py:229-233`

---

## Claim 9b: F7, "taking "finished" from the copy with the newest message"

**Location:** `REPORT:101`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three real build loops logged twice; does not cover shapes not seen yet.
**Legibility-target:** for-author

The rule works for the third build: its newest message is in the copy marked finished. It does not decide the two copied builds. Both copies end at the same instant, and only one is marked:

| Build | Copy 1 | Copy 2 |
|---|---|---|
| `ac07063bf8945afa4` | finished True, last 02:01:08.870Z | finished None, last 02:01:08.870Z |
| `adc9fac00629ad646` | finished True, last 01:08:46.920Z | finished None, last 01:08:46.920Z |

A script that picks the unmarked copy would print "not marked finished" and a false `+`. Unit 2's test asks for exactly this shape ("once as a copy").

More precise: "taking "finished" from the copy with the newest message, or, when copies end on the same message, from any of them that says so".

The times come from a saved run of `python3 S/dups.py scripts/loop-spend.py` at 12:32 local time.

**Evidence:** `REPORT:101`, `scripts/loop-spend.py:215-216`, `S/dups.txt`

---

## Claim 10: F8, `Spent today` can be low without a mark, and the proposed words

**Location:** `REPORT:106-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the words read in place and the total's rule; does not cover a run that ended more than two days after its dispatch record.
**Legibility-target:** for-orchestrator-synthesis

The two limits (records of the last two days, lines written since the rule landed) remove the backlog found last time. The added total rule fits "the sum of W over the `7.` lines in this record" (`SKILL:893`). Step 7 and the `10.` lines are already on the list at `SKILL:1485-1489`. In E2 the new start broke no test phrase.

**Evidence:** `SKILL:886-893`, `SKILL:1483-1491`, `S/fc3/edit2.txt`, `S/fc3/pins.txt`

---

## Claim 11a: F9's words for `:1196`: "When one reads `drop` or `done`, or a `skip` that names either, start nothing ...; ask for the answer on the newest"

**Location:** `REPORT:117`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the proposed words when the newest question already has, or then gets, its own [1]; does not dispute the fault in the row's second column, which is real.
**Legibility-target:** for-author

The remedy in the words does not release the brief. An older question keeps its own reading whatever the newest one says. E1 built both histories:

| State | Older question | Newest question |
|---|---|---|
| Older: go in session, then [3] in a file. Newest: [1] | "skip Q-130: ... reads keep but ... reads done" | "keep Q-131" |
| Older: [3] in session. Newest: [1] | "done Q-130" | "keep Q-131" |

In the first row the cycle asks for an answer on the newest, the owner gives [1], and nothing starts, because the older one still reads `skip`. In the second the owner has released the hold on the newest question, and it stays blocked for good.

This also contradicts the sentence beside it: "the new item replaces the old, an older entry's included" (`SKILL:1195-1196`). The error is on the cautious side: approved work is held, and nothing unwanted runs.

Words that work: after "ask for the answer on the newest" add "; a [1] the owner then gives on it, or has given on it since that older answer, settles it, and the older reading no longer counts".

**Evidence:** `REPORT:117`, `SKILL:1182-1183`, `SKILL:1195-1197`, `S/fc3/answers.txt`

---

## Claim 11b: F9's other four rows

**Location:** `REPORT:118-121`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each fault, line number and proposed text in place; does not establish how a cycle would judge that a surprise is "already described".
**Legibility-target:** for-orchestrator-synthesis

- **`:1314`:** "(N the brief's DISPATCHED)" is there. The last clause restores the guard at `SKILL:1294`, "unless WT's questions files hold one with that slug, open or answered".
- **`:1300`:** the words fit in place, and no test quotes the old ones.
- **`skills/code-review/SKILL.md:164`:** the exception is said only there, and Stage 1.5 (`:856-870`) lacks it. Moving it broke none of the 768 tests in E2.
- **`docs/dev-cycle.md:41-47`:** the passage names `approve-STEM` and `[3] hold`, but not the second ask.

**Evidence:** `SKILL:1294`, `SKILL:1300-1301`, `SKILL:1314`, `skills/code-review/SKILL.md:163-165`, `skills/code-review/SKILL.md:856-870`, `docs/dev-cycle.md:41-47`, `S/fc3/tests3.txt`

---

## Claim 12: the new case row, "Go, then a "no" in words in a file"

**Location:** `REPORT:161`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reading and the text of steps 7 and 10; does not establish a live cycle's behavior.
**Legibility-target:** for-author

The row holds for a go in session and for words added to or below the file's line. When the words replace the line the go was recorded from, the check reads `skip` (Claim 3b). The outcome is the same today, because step 10 does not reread a plain go and the merge bullet does not look.

The rest is right: "Until the run a go allows starts, read an answers file's own lines" (`SKILL:1185-1186`) is the only such reading before a start or a merge. The final message quotes a file note only for "each entry step 7 closed" (`SKILL:1705`).

More precise: "Reads as `keep`, or as `skip` when the words replace the recorded line: either way the next run starts and the branch merges".

**Evidence:** `REPORT:161`, `SKILL:1183-1188`, `SKILL:1624-1628`, `SKILL:1705`, `S/fc3/answers.txt`

---

## Claim 13a: unit 1's files, test quotes and untested sentence

**Location:** `REPORT:226-229`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every test file that reads the edited texts, with unit 1's words applied; does not cover the tests the unit will add, or Claim 11a's fault in one of its rows.
**Legibility-target:** for-orchestrator-synthesis

In E2 the unedited copy passed 768 of 768. With unit 1's words exactly one test failed, in `test/scripts/build-loop-orchestrator.bats`. E3 lists the broken phrases at `:1914` ("note and item together, so step 9 lands them and step 10 can start the brief in the same iteration") and `:1917` ("- a brief's first run (DISPATCHED 0, absent or not)"), and no others. No test holds "its branch does not merge" or "no later run" (paraphrased — no quote available because the claim covers absence; `rg` over `test/` found none). The interim rule now covers `drop`, a [2] in session and words that say stop.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1914`, `test/scripts/build-loop-orchestrator.bats:1917`, `S/fc3/tests0.txt`, `S/fc3/tests1.txt`, `S/fc3/pins.txt`

---

## Claim 13b: unit 2, "whose quotes at `:890`, `:1910` and `:1915` change with it"

**Location:** `REPORT:231-232`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skill edits of unit 2; does not cover the script change itself or its new tests.
**Legibility-target:** for-author

`:1910` and `:1915` do break (E3), and the file list is complete: with unit 2's skill words, only that one test failed. `:890` did not break. Its phrases are "only for what steps 0.1 (the last pass and any later result), 0.5, 1," and "and step 10 (a failed check's fix brief): ...". Adding step 8 between them, as F4 allows, leaves both whole. It breaks only if step 8 goes inside the step 10 clause.

The `2 logs for agent root` check exists at `test/scripts/loop-spend.bats:109`.

More precise: "whose quotes at `:1910` and `:1915` change with it (`:890` only if step 8 is added after step 10)". A brief that follows the present wording loses nothing.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:890`, `test/scripts/build-loop-orchestrator.bats:1910`, `test/scripts/build-loop-orchestrator.bats:1915`, `test/scripts/loop-spend.bats:109`, `S/fc3/tests2.txt`, `S/fc3/pins.txt`

---

## Claim 14: each unit changes a skill file, so each is `Policy: review`; unit 3 needs only its two files

**Location:** `REPORT:224`, `REPORT:233`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's instruction-file pattern and the tests with unit 3's words applied; does not cover each brief's final path list.
**Legibility-target:** for-orchestrator-synthesis

The pattern ends `|^skill\.md$` (`scripts/lib/dev-cycle-read.sh:681`), and all three units edit a `SKILL.md`. With F3, F6 and the moved Stage 1.5 sentence applied, 768 of 768 tests passed, so no test file is missing from unit 3.

**Evidence:** `scripts/lib/dev-cycle-read.sh:681`, `docs/dev-cycle.md:20-25`, `S/fc3/tests3.txt`

---

## Claim 15: "The merge gate refuses that file from every build loop"

**Location:** `REPORT:235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `docs/dev-cycle.md` on a branch under `Policy: review`, from the last pass's saved run, and the settings page's words for both policies; does not cover an edit by the owner or a session they ask.
**Legibility-target:** for-orchestrator-synthesis

The saved probe (`bats fc2.bats`, cwd `S/fc2`, 21:00:10 UTC, exit 0) printed "deny ... M docs/dev-cycle.md: one of the dev cycle's own files". The page says "Under both policies the N rules refuse a change to" (`docs/dev-cycle.md:30`), and that sentence goes on to name this file. No unit lists it any more.

**Evidence:** `docs/dev-cycle.md:30-31`, `S/fc2/fc2.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 11a** (`REPORT:117`): as worded, an older [3] or a disagreeing file line blocks a brief whose newest question has its own [1]. Say that a [1] given on the newest settles it.

### Stale
- None.

### Mostly Accurate
- **Claim 2b** (`REPORT:1`): add "no further run may start", "given in session" for the [3], and "commit" for the file change.
- **Claim 3b** (`REPORT:47`): add the exception for words that replace the recorded line.
- **Claim 9b** (`REPORT:101`): say what to do when both copies end on the same message.
- **Claim 12** (`REPORT:161`): the same exception in the case row.
- **Claim 13b** (`REPORT:231`): `:890` changes only if step 8 is added after step 10.

### Unverifiable
- None.

## Escalations

- **To the orchestrator (Claims 11a, 2b):** this is the last pass. Claim 11a sits in unit 1, the first unit to be briefed, and errs toward holding work. Claim 2b is the line the owner acts on. Each needs one sentence. Tiers are your call.
- **To the security reviewer (Claim 11a):** does "a [1] on the newest settles it" leave a gap when a [2] is written in a file on the older question after that [1]? The check cannot tell which came first.
- **To the API-consistency reviewer (Claim 9b):** confirm the tie rule against the `+` convention.

No fabricated symbol or option turned up, so nothing here qualifies for `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message, with a verdict on every claim that carries weight."
- **Answered:** the first line; F1 to F9 with their proposed words; the new case row; all three units, their test quotes and file lists; the hand edits; the sections unchanged since 3b713f7e.
- **Out of scope:** the rubric, the settled points, and F10 beyond its statement on untested sentences.
- **Escalate:** the items above. I did not rerun the second count, the merge and dispatch probes, or the gate probe; I read their saved outputs.
- **Decisions I made:** I tested the proposed words by applying them to scratch copies, using shortened forms of some insertions (F1's bullet and F2's step 7 sentence); every replaced phrase was the report's own. I rated Claim 11a Incorrect rather than Mostly accurate because the remedy it states does not work, at Medium confidence because the histories are uncommon. The scratch copies remain in `S/fc3/`; no probe is running, and the worktree is clean.
