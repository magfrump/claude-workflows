# The owner's later "no" stops the build and its merge

- **Goal**: When the owner changes a go to a "no", the dev cycle starts no later run of that build and does not merge its finished branch, wherever the answer was written.
- **Problem framing**: The cycle looks at the go question at the wrong moments: after a self-merge, and only before some runs. Considered and discarded: "the answer check misreads a later answer", because in most cases it prints a `drop` or a `skip`; the steps just do not ask it.
- **Project state**: branch fix/later-no-stops-build · first of three units from the four-merge review · not blocked (cite: docs/working/research-2026-12-29-post-hoc-review-four-merges.md)
- **Task status**: in-progress (implemented, review next)

The brief is the plan (`docs/working/briefs/2026-12-29-later-no-stops-build.md`): it names the file, the points and the tests, so there is no plan document, checkpoint or separate test-strategy run.

## What exists

All in `skills/dev-cycle/SKILL.md` as it was at c0fcfd8e. [observed]

- Step 7's self-merge bullet ran `--merge` with no look at the go question. "Then answers" came after it, and `--merge` checks the brief's status, not the go.
- Step 7's `approve-STEM` bullet had the rules for go, drop and hold, and read an answers file's own lines only until the first run started.
- Step 8's **The owner's go** files the question and the second ask, `reapprove-N-STEM`, with N the count of runs.
- Step 10 reread the answer for a first run, or when the brief had a `reapprove-` entry or a hold.
- `check_answer` in `scripts/lib/dev-cycle-read.sh` prints `keep`, `drop`, `done`, `open`, `unrecognized` or `skip`. When an entry and a file both read as an option and disagree, it prints `skip ... reads X but ... reads Y`, which names both. A `skip` for a file it cannot read names no option, even when the entry reads [2]. Words that say stop, in a file or in the entry, print a bare `keep` beside a [1] recorded in the entry; as the entry's own answer they print `unrecognized`.

## What changed, and where it departs from the report

| Point of the brief | Report's proposal | Done | Why |
|---|---|---|---|
| 1, 2, 3, and half of 7 | Separate wording in the self-merge bullet, the merge-entry bullet and the older-entries sentence | One paragraph in step 7, **The go check**, ahead of the branch states; the self-merge, review and merge-entry bullets and step 10 point to it | Point 10: one place for the rule. It stands before the first merge, so the reading order is right too |
| 1 | A [2] "recorded in an entry" is a no | Wider: a [2] or words that say stop count in the entry's own answer lines, in an answers file and in session | The first review pass ran the cases: a recorded [2] beside a malformed file, and words in the entry, print nothing that names a `drop` |
| 1 | - | The check also comes before a merge entry is filed: none after a `drop` or a [2] in session, and one filed after another no names it | Else a finished review branch would get a merge question in the same iteration that closes its brief, or a [1] could override a no the entry does not mention |
| 3 | Only a no after the merge entry was filed holds | As proposed, a `drop` included. The order comes from the commits on main, the session or a merge entry that names the no; if none shows it, the no stands and the owner is asked. A no on the merge entry itself counts too | Two answers landed in one commit have no order. A "wait" written beside a recorded [1] prints a `keep` |
| 1 | - (the old text does not write such words down) | They are quoted under the answer line of the entry they are about: on a go entry until a later [1] in session or an option on a merge entry that names them, on a merge entry until a later option on it. A [3] on the go entry does not lift them: a hold is not leave to merge | Else the next session would see a plain go and merge |
| 1 | - | A file line last changed before the question was on main is passed over | It is about another question with the same number; the answer check passes over it too when its whole file is older |
| 4 | "any run of a brief with an `approve-STEM` or `reapprove-` entry or a `hold` item" | The `hold` item is dropped from the list | A hold is only ever recorded for a brief that has such an entry |
| 4 | A third label | `answer not read: STEM (WHY)` for a `skip` with no no in it, and a fourth, `held: STEM (no)` | A no in a file prints a `skip` too, but it was read; `held:` alone means the owner's [3] |
| 5 | A new sentence after "A later [1] is the go." | Merged into the sentence at the end of the same bullet that already asked for the answer in both places | It said half of this already |
| 6 | As the brief | As proposed | - |
| 7 | `reapprove-` number one above the highest; none for a surprise already described | As proposed, and the newest question covers each surprise not answered yet | Only the newest entry's go counts, so an unanswered older surprise would otherwise be passed over by it |
| Final message | "in session" in the held list | That, and one clause for briefs the go check held | Point 1 needs the branch named there |

**Design choice.** Where the rule stands: step 7 ahead of the states, or inside the `approve-STEM` bullet. Two options, so divergent design was not run. The bullet is read after the merges, which is the fault being fixed.

**Self-eval.** Not run on the skill: the unit changes one rule, and the code review read it (`docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md`).

**Not enforced by a script.** `--merge` and `--prompt` still accept a brief whose go was taken back, as long as it reads `Status: open`. The gate scripts are out of this brief's scope, so the rule rests on the cycle following the text. [observed]

**Growth.** The skill goes from 149,426 to 152,648 bytes, 2.2% more.

## The go rules, case by case, through the new text

[inferred: read from the text; what `--check-answer` prints in each case is the report's own observation]

| Case | Next action now | Steps 7, 8 and 10 |
|---|---|---|
| Go in session | Recorded at once with `go`; step 10 checks again and starts the build in the same iteration | Agree |
| Go in an answers file | Step 7 records it from the file and line; step 10 checks again and starts it | Agree |
| Hold, then go, both in session | The hold is applied in its own iteration and frees the slot; the go replaces it and step 10 starts the build | Agree |
| Hold in session, then go in a file | `skip`: nothing starts, the `10.` line says `answer not read` (a `skip` comes before a hold there), and the final message asks for the answer in session | Agree: step 8 says "a later [1], given in session" |
| Go, then a "no" in words in a file | A no: the `go` item comes off, no run starts, nothing merges, the final message quotes the line. A running loop goes on, and the final message says so | Agree |
| Hold in a file, then go in session | `skip`, which names a `done` and no `drop`: nothing starts until the file line changes too; a finished branch still merges | Agree |
| [2] in session after the build started | The loop is stopped at once, no merge and no run in this iteration; the brief closes in the next | Agree. If a file still says [1], the `skip` names a `drop`: the brief stays held, and the final message asks for that line to be changed |
| [2] in a file after the build started | `skip` that names a `drop`: no run, no merge; a running loop goes on; the final message asks for the answer in session | Agree |
| Brief sent back | The first go covers the next run; step 10 rereads it first | Agree |
| Brief rewritten, no big surprise | The same go covers it, reread before the run | Agree |
| Brief rewritten, big surprise | A `reapprove-` entry; no run before its own [1]. A second surprise gets the next number, and its question covers both if the first is unanswered | Agree |
| Size line | Not changed here; the spend unit (merged at faf93c5c) settled it | Agree |
| `spent:` line | Not changed here; the same unit settled it | Agree |

Cases the table does not have:

| Case | Next action now |
|---|---|
| One malformed answers file, every go recorded | Each go question the file could answer reads `skip` with no "no": no run starts, merges go ahead, the final message quotes it |
| The same file holds a readable line that says stop | A no for that brief alone |
| A malformed file, and one entry whose own answer reads [2] or says stop | A no for that brief alone: the check reads the entry's lines too |
| Words that say not to merge, given in session after a [1] on the merge entry | Held; the words are quoted on that entry, so a later session holds it too, until the next option on it |
| Words that say stop, given in session | A no: a running loop is stopped, the words are quoted under the entry's answer line, so a later session sees them too, and the final message asks for a plain [2] |
| A go line deleted from its answers file | `skip`: no run starts, a merge goes ahead, the final message quotes the `skip` |
| The go question still open, or its answer unclear | No run starts; a merge goes ahead unless the words say stop |
| An approved merge, with a no older than its merge entry | Merges: the entry's [1] answers it, a `drop` too |
| An approved merge, with a no given after its merge entry was filed | A `drop` closes the brief. Any other no holds the merge: its ID stays off `Applied:`, and it is looked at again next iteration |
| An older entry reads `drop`, the newest got a [1] afterwards | The [1] stands |
| The same, with the newest unanswered or answered earlier | The older `drop` counts: the brief closes |

## Tests

- `test/scripts/build-loop-orchestrator.bats`: one new test pins the sentences in steps 7, 8 and 10. Four quotes in the older go test follow their reworded text.
- On the skill as it was, 29 of the new test's 30 assertions and all four reworded quotes fail. The other is "no later run starts and its branch does not merge": the sentence already stood there, untested, so it passes on the old text. [observed]
- In a scratch copy, 36 phrases the tests pin were taken out one at a time, that sentence among them (some are parts of one assertion, or stand in the four reworded quotes). Each removal failed the tests. [observed]
- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this rests on `scripts/run-tests.sh` and the hermeticity lint.

## Invariants

- One malformed file must not stop every self-merge (`docs/constraints.md`, S1). [observed: any `skip` that names no `drop` lets the merge go ahead]
- The Applied line carries one of `go`, `hold` and `drop`; unchanged. [observed]
- `--cycle-diff` accepts the hold, go and drop edits as before; the test that lands them still passes. [observed]

## Prior art

- FP-216's fix made an approved merge stop when an answers file takes the approval back. This is the same rule for the go questions, which came later.
- `blocked-STEM-N` already takes "one more than the highest for that brief in either questions file"; `reapprove-` now does the same.

## Gotchas

- Failure-pattern grep: FP-207, FP-216
- FP-207: one entry's `skip` once hid every other question on the board. It is why a `skip` alone holds no merge here.
- FP-216: a "no" after an approval left the approval standing. This branch adds FP-228 for the timing form of it.

## For the dev cycle

Items 1 and 2 are edits to `docs/dev-cycle.md`, under **Slots**, once this branch has landed. No build loop can land them.

1. Replace

   > and `[3] hold` sets it aside for the next work until you answer `[1]`.

   with

   > and `[3] hold` sets it aside for the next work until you answer `[1]` in session. To change an answer you already gave, say the new one in session, and change any answers-file line that still says the old one: a new number in a file alone does not stop a loop that is running.

2. Right after that, add

   > If a loop turns up a substantial surprise, you are asked again (`reapprove-N-STEM`), or get a merge entry when the work is finished.

In the file, the text of edit 1 is broken over two lines, after "work".

3. A follow-up to file on the roadmap: have `--merge` and `--prompt` in `scripts/build-loop.sh` refuse a brief when one of its go questions reads `drop` or prints a `skip` that names one, and let any other `skip` pass, so that one malformed file still stops no merge. Today only the skill's text stops them. The motive: a cycle that skips the check by a slip still merges.

## Files read

Last verified: 2026-12-29

- skills/dev-cycle/SKILL.md
- test/scripts/build-loop-orchestrator.bats
- scripts/lib/dev-cycle-read.sh
- scripts/questions.sh
- hooks/live-verify-gate.sh
- docs/dev-cycle.md
- docs/constraints.md
- docs/failure-patterns.md
- docs/working/research-2026-12-29-post-hoc-review-four-merges.md
