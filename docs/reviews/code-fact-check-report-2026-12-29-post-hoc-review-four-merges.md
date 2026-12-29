Commit: c1cc01a3

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-29-post-hoc-review-four-merges`)
**Scope:** partial: commits 8cdfeb62, 8156dc78, f51b6ddb, 782f0685, d8219e35, e190166b (one line), 44a9233c and 56f8fd72, each read as it stands on main
**Checked:** 2026-12-29
**Total claims checked:** 25 (24 numbers, one split)
**Summary:** 14 verified, 7 mostly accurate, 1 stale, 3 incorrect, 0 unverifiable
**Commit:** c1cc01a3
**Replication:** k=1 (loop pass, decision 031)

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none of the Incorrect verdicts is a fabricated symbol, so the log needs no new entry.

**Most important:** Claim 17. An owner's [2] on a brief whose self-merge branch is already ready is read only after step 7 has merged that branch.

**Runs.** The scratch directory, called S below, is `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/factcheck`. W is the worktree. `S/copy` is a `git archive` of HEAD, and every mutation was made there. Each run's output file is named in its row.

| Run | Command (cwd) | Exit | Finished UTC 2026-12-29 | Output |
|---|---|---|---|---|
| R1 | `python3 survey.py`, `att.py`, `unans.py` (S): shapes and counts in 2,148 agent logs | 0 for `survey.py`; the other two printed whole output, exit not captured | 20:37:38 | `S/survey.txt`, `S/att.txt`, `S/unans.txt` |
| R2 | `python3 recount.py W/scripts/loop-spend.py old-loop-spend.py 2026-12-29T04:04:45Z` (S): own recount against the new script and the one at `d8219e35^` | 0 | 20:38:56 | `S/recount.txt` |
| R3 | `python3 probe.py W/scripts/loop-spend.py` (S): constructed logs | 0 | 20:39:35 | `S/probe.txt` |
| R4 | `python3 notif.py`, `shared_ids.py` (S) | not captured, output whole | 20:40:34 | `S/notif.txt`, `S/shared_ids.txt` |
| R5 | `HIST_OUT=S/hist.txt bats test/scripts/zz-hist.bats` (S/copy): 21 answer histories | bats `ok 1` | 20:41:02 | `S/hist.txt` |
| R6 | `HIST_OUT=S/order.txt bats test/scripts/zz-order.bats` (S/copy) | bats `ok 1` | 20:42:03 | `S/order.txt` |
| R7 | `bash scope.sh` (S): the skill's own command on throwaway repos and real merges | 0 | 20:41:33 | `S/scope.txt` |
| R8 | `python3 mutate.py scripts/`, `skills/`, `workflows/` (S) | 0 | 20:44:11 | `S/mut1.txt`, `S/mut2.txt`, `S/mut3.txt` |
| R9 | `bats` on `loop-spend.bats`, `code-review-factcheck-replication.bats` and the go test, unmutated (S/copy) | 29 ok, 0 not ok | 20:41:09 | `S/base-tests.txt` |

R1, R2 and R4 read live logs, so their counts are true as of those times.

---

## Claim 1: "it keeps about 19 of the 21 red and amber faults found in the merged text, the one red among them, for 46% of the review tokens"

**Location:** `docs/decisions/log.md:123`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic from the research doc's tables to 19 of 21, 46%, 34 of 36 and 60%; does not establish that each rubric row was rightly counted as a change to the merged text, or the per-pass costs, which were not re-measured.
**Legibility-target:** for-orchestrator-synthesis

Recomputed from the tables in `docs/working/research-2026-12-28-text-only-review.md` (paraphrased — no quote available because the inputs are spread over three tables):

- Four covered branches: 36 − 15 = 21 faults. Kept: 13 + 5 + 1.33 = 19.3.
- Cost on those four: 8.89 of 19.36 = 45.9%.
- All five, with the excluded branch reviewed in full: 15 + 19.3 = 34.3 faults, for 15.54 of 26.01 = 59.7%.

**Evidence:** `docs/decisions/log.md:123`, `docs/working/research-2026-12-28-text-only-review.md:61-62`

---

## Claim 2: "The queue counts open briefs whose loop is absent (not yet dispatched) or working, plus those sent back to a loop"

**Location:** `docs/dev-cycle.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 8's queue rule, the `[3] hold` exception included; does not establish that a cycle counts correctly in practice.
**Legibility-target:** for-orchestrator-synthesis

Step 8 says the same: "loop step 7 read as absent (one waiting on its go included) or working, plus those it sends back to a loop, less those the owner holds (a `hold` item)" (`skills/dev-cycle/SKILL.md:1231`). Both texts leave out the blocked, stopped, capped, ready and held ones.

**Evidence:** `docs/dev-cycle.md:44-47`, `skills/dev-cycle/SKILL.md:1228-1233`

---

## Claim 3: the research doc's own tables and derived figures

**Location:** `docs/working/research-2026-12-28-text-only-review.md:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the totals (20/10/6, 26.0, 12.9, 49%, 20%, "about 33", "about 31 of 36 at 46%") and who raised A12 to A19 of the first branch; does not establish the other four branches' row attributions or the raw costs.
**Legibility-target:** for-orchestrator-synthesis

All the sums reproduce: 26.01, 12.87 (49.5%) and 5.27 (20.3%). On the first branch, the rubric's source column names critics for A12, A13, A15 and A16, and the fact-check for A14, A18 and A19, as the doc says. An example is "| A15 | A [2] given after the loop started was announced as "dropped" while the loop ran on | API consistency, Security |" (`docs/reviews/code-review-rubric-2026-12-28-_feat..loop-spend-approval.md:33`; excerpt ends inside the row — read).

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:25-110`, `docs/reviews/code-review-rubric-2026-12-28-_feat..loop-spend-approval.md:13-37`

---

## Claim 4: "A task notification's own figure is the size of the agent's last context and leaves out the agents it started"

**Location:** `scripts/loop-spend.py:4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 1,942 agents with exactly one notification on this machine; does not establish what a resumed agent's later notifications hold.
**Legibility-target:** for-orchestrator-synthesis

R4: the notification's token figure divided by the last request's tokens is 1.000 at the median, the 5th and the 95th percentile. For the 125 agents with three or more children, the whole tree's raw total is at least 33.6 times the notification (median 162.8). That also supports step 7's "which is a small part of what was used" (`skills/dev-cycle/SKILL.md:892`).

**Evidence:** `scripts/loop-spend.py:4-6`, `S/notif.txt`

---

## Claim 5: "A context compaction's own request is logged apart, in model-calls/calls.jsonl.record"

**Location:** `scripts/loop-spend.py:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which files are read and that each logged compaction with usage is added once to its own agent; does not establish what a second answer to one request would mean (none exists here; the script adds both, R3).
**Legibility-target:** for-orchestrator-synthesis

R1: the record files hold 133 requests and 133 answers, all with source `compact`. 128 answers carry usage, and the other 5 are all aborted. R2: my recount, which adds them independently, equals the script's five part totals on every tree it totals. The key is the answer row's own ID: `messages[f"compaction {uuid}"] = usage_parts(came["usage"])` (`scripts/loop-spend.py`, in `read_compactions()`; excerpt ends inside it — read).

**Evidence:** `scripts/loop-spend.py:10-14`, `S/survey.txt`, `S/recount.txt`

---

## Claim 6: "A `+` after each total means "at least": the line then ends with what is missing, an agent not marked finished, or a compaction whose usage is not logged"

**Location:** `scripts/loop-spend.py:19`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cause alone, all of which give `+`, and one combination that does not; does not establish that the combination has ever occurred (none seen in 155 trees).
**Legibility-target:** for-author

Each cause alone gives `+` in R3: an aborted compaction, one never answered, a mark with no record file, and an unfinished agent with or without a log.

One combination hides a missing compaction. An agent has one mark whose request was never logged, and one logged request that has no mark. Then `n - counted` is 0 and `unlogged` is 0, so R3 prints `spent 2.00M weighted (2.00M raw), 1 agent` with no `+`, although a third request is missing. The comment above that code says "so each side can show one the other misses" (`scripts/loop-spend.py:231`). That holds only while the two do not cancel out.

Suggested change: say so in the comment, or count marked and unmarked requests apart.

**Evidence:** `scripts/loop-spend.py:19-21`, `scripts/loop-spend.py:230-233`, `S/probe.txt`

---

## Claim 7a: "an unknown file ... or parent agent ends here and not in a low number"

**Location:** `scripts/loop-spend.py:27`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unknown files in `subagents/` and `model-calls/`, and a named parent with no metadata; does not cover files beside `subagents/` (never looked at), or a nested agent logged as depth 1 with no parent, which is read as another agent.
**Legibility-target:** for-orchestrator-synthesis

R3: an extra file, an extra file in `model-calls` and an empty `model-calls` all exit 1 with one `?` line. `S/mut1.txt` shows the repo's tests catch the removal of each of these checks. In the real logs, every agent with depth 2 names a parent.

**Evidence:** `scripts/loop-spend.py:26-29`, `scripts/loop-spend.py:205`, `S/probe.txt`, `S/mut1.txt`, `S/survey.txt`

---

## Claim 7b: "an unknown ... usage count, row that carries usage ... ends here and not in a low number"

**Location:** `scripts/loop-spend.py:27`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unknown counts nested in fields the script knows, and usage in row types it knows; does not say any such count exists in today's logs (none was found).
**Legibility-target:** for-author

The check looks only at top-level fields it does not know: `new = [k for k in usage if k not in KNOWN and holds(usage[k], is_count)]` (in `usage_parts()`; excerpt ends inside it — read). R3 put a 1,000,000 count in each of four known fields: `output_tokens_details.other_tokens`, `server_tool_use`, `iterations[0]` and `fallback_credit`. All four printed a plain `spent 1.00M weighted`, exit 0. A `system` or `attachment` row carrying a request's usage was also passed over, with a plain total.

An unknown top-level count and an unknown row type with a `usage` key do end in `?`, so the sentence is right for those.

Suggested change: "an unknown file, top-level usage count, row type that carries `usage`, or parent agent ends here; a new count inside a known field does not". Or check the known fields' contents too.

**Evidence:** `scripts/loop-spend.py:26-29`, `scripts/loop-spend.py:42-48`, `S/probe.txt`

---

## Claim 8: "Exit 2: bad arguments"

**Location:** `scripts/loop-spend.py:28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exits 0, 1 and 2 on good, missing, unreadable, non-UTF-8 and malformed logs and on bad arguments; does not cover `-h`, which exits 0 and prints the docstring, not two lines.
**Legibility-target:** for-orchestrator-synthesis

R3: no argument, two arguments and `*` exit 2; an unknown ID exits 1 with `? 0 logs for agent nosuch`; an unreadable log exits 1 with only its file name.

**Evidence:** `scripts/loop-spend.py:16-29`, `S/probe.txt`

---

## Claim 9: "Row types that hold no request's usage of their own (a tool result in a `user` row can repeat a nested agent's, whose log is read itself)"

**Location:** `scripts/loop-spend.py:45`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every non-assistant row in this machine's agent logs, Claude Code 2.1.333 to 2.1.358; does not establish later versions.
**Legibility-target:** for-author

The rule holds, but the example names the wrong row type. R1 found `usage` in 1,769 non-assistant rows, and all of them are `attachment` rows of type `queued_command`, holding a nested agent's notification totals. No `user` row in an agent log has one. R4 matched every such notification to an agent whose log exists.

Suggested change: "(a nested agent's notification, an `attachment` row, repeats its totals; its own log is read)".

**Evidence:** `scripts/loop-spend.py:45-48`, `S/survey.txt`, `S/att.txt`, `S/notif.txt`

---

## Claim 10: "One message is logged once per content block, and a log copied from another repeats its messages, so an ID counts once in the whole tree"

**Location:** `scripts/loop-spend.py:132`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers counting each ID once with the per-part `max`; does not establish that `max` is ever needed (no message here has differing usage between its rows), and no test covers it.
**Legibility-target:** for-orchestrator-synthesis

R1: 114,949 assistant rows hold about 59,400 messages, and none has rows with different usage. R4: no ID appears in two different agents' logs. R3: a row with output 1 followed by one with output 1M counts 1M. `max` could overcount only if parts peaked in different rows, which R3 shows and the logs do not.

**Evidence:** `scripts/loop-spend.py:132-135`, `S/survey.txt`, `S/shared_ids.txt`, `S/probe.txt`

---

## Claim 11: "add up the tokens one agent, and every agent below it, really used"

**Location:** `scripts/loop-spend.py:2`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers every token whose usage is logged, on all 155 trees with nested agents, 24 of them from 2.1.357 and 2.1.358; does not establish the tokens of requests that were sent and have no logged answer.
**Legibility-target:** for-orchestrator-synthesis

R2: 145 trees give a total equal to my recount in every part, 10 print `?`, and none differs. Examples on 2.1.358: `a99687944086a5c37` 7.82M and `af86357ef488d09ed` 7.54M.

Residue: R1 counted 59,486 `api-request` rows against 59,386 answered messages. In finished agents, 87 of those requests have no assistant row before the next request, and the script gives no `+` for them. The logs do not say whether they were billed. A failed or retried call is the likely cause, but I could not confirm it. At most this is about 0.15% of requests.

**Evidence:** `scripts/loop-spend.py:2`, `S/recount.txt`, `S/unans.txt`

---

## Claim 12: "A change to instructions or documents alone gets a smaller review"

**Location:** `skills/code-review/SKILL.md:163`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the files a review commits under `docs/reviews/`; does not establish how often future text-only loops will commit raw logs.
**Legibility-target:** for-author

Rubrics and critic reports are `.md` and keep the scope text-only. Raw logs do not. R7 prints `full` for a skill change plus `docs/reviews/execution-logs/r1-bats.txt`, and the same for `.log`. The fact-check skill suggests that very place: "captured to a file (e.g., under `docs/reviews/execution-logs/`)" (`skills/code-fact-check/SKILL.md:237`).

So a review that saves its evidence there makes its own branch fail condition 1 at the closing check in `workflows/review-fix-loop.md`, and the loop goes on under the full rules. The practice is real:

- Merges e4977f85 and 9a268937 had non-`.md` files only under `docs/reviews/`.
- 0995b24a committed three `.log` files there, though it also changed a script.

The error is toward more review, not less.

Suggested change: let the command pass regular files under `docs/reviews/`, or tell a text-only pass to save raw output as `.md` or outside the branch.

**Evidence:** `skills/code-review/SKILL.md:163-177`, `skills/code-fact-check/SKILL.md:237`, `S/scope.txt`

---

## Claim 13: "Every changed file is a plain `.md` file outside a test or fixture folder (the names in the command), or a test file that still exists, with at least one of the former ... This prints `text-only`"

**Location:** `skills/code-review/SKILL.md:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command on ten constructed file lists, eight real merges and the repo's own cases; does not establish condition 2, which is a reader's judgment.
**Legibility-target:** for-orchestrator-synthesis

R7: the five replayed branches and 998be9ed print `text-only`; 0995b24a (a script) and e14b31f8 (`scripts/build-loop.sh`) print `full`. A helper, a fixture `.md`, a JSON file and tests alone print `full`. R9 passes the repo's own cases, and R8 shows that two breaks of the command are caught.

**Evidence:** `skills/code-review/SKILL.md:167-177`, `S/scope.txt`, `S/base-tests.txt`, `S/mut2.txt`

---

## Claim 14: "With or without the flag, a pass that finds a `Loop closed at` line starts a new loop, as Step 1 says"

**Location:** `skills/code-review/SKILL.md:202`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers one path, a clean first pass followed by a Consider fix to the delivered text; does not establish that any loop has taken it.
**Legibility-target:** for-author

On that path the two files disagree. A clean pass writes `Loop closed at`. The workflow says one clean pass ends the loop "unless a fix for a Consider item then changes the text the branch delivers" (`workflows/review-fix-loop.md:87`), so a second pass of the same loop is due. The workflow removes the closing line only when a scope condition fails: "remove any `Loop closed at` line this pass wrote, and go on" (in its fourth bullet). With both conditions still met the line stays, and the next pass, by this sentence, starts a new loop with a fresh count and not pass 2 of 2.

Suggested change: have the workflow remove the line whenever another pass follows.

**Evidence:** `skills/code-review/SKILL.md:148-150`, `skills/code-review/SKILL.md:201-204`, `workflows/review-fix-loop.md:77-87`

---

## Claim 15: "adds up, from Claude Code's own logs, every token logged for the loop and the agents below it (a headless `claude -p` they run is left out)"

**Location:** `skills/dev-cycle/SKILL.md:888`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's behavior, the task-ID match and the fallback on any exit but 0; does not establish TOOLS and MINUTES in a real record, since no record holds a `STEM spent:` line yet.
**Legibility-target:** for-orchestrator-synthesis

See Claims 4 to 11 for the count. Of 222 agent IDs named in cycle records, 158 match an agent log on this machine; the other 64 have none here (paraphrased — no quote available because the match runs over many record files). `/opt/claude-workflows/scripts/loop-spend.py` is byte-identical to the repo's file. The fallback covers both `?` (exit 1) and exit 2: "When the script is missing, prints `?` or exits with anything but 0" (`skills/dev-cycle/SKILL.md:890`).

**Evidence:** `skills/dev-cycle/SKILL.md:886-895`, `S/recount.txt`, `S/ids.txt`

---

## Claim 16: what `--check-answer` prints for each history of answers

**Location:** `skills/dev-cycle/SKILL.md:1186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 21 histories of one approve entry, the statements at lines 1186-1187, 1200-1202 and 1307; does not cover range lines or two entries for one brief.
**Legibility-target:** for-orchestrator-synthesis

R5, main results:

| History | Printed |
|---|---|
| Session [1], [2], [3] | `keep`, `drop`, `done` |
| Session `[1] but only docs` | `keep` |
| File `[1] but hold it`, or [1] with a note under it, entry open | `keep Q-130 from PATH:1` |
| File [3], closed from it | `done` |
| File [3] unchanged, later session [1] | `skip ... reads keep but ... reads done` |
| File [3] changed to [1], entry still records [3] | `skip` |
| The same, with a session [1] recorded too | `keep` |
| Old file [1], later session [3] | `skip`, so nothing starts |
| Session [1], later file [2] or [3] | `skip` |

So "if the [3] is in an answers file, that line must change too" (`skills/dev-cycle/SKILL.md:1307`) is right: both places must change.

One consequence: after a go is recorded, a [2] or [3] written only in an answers file reads as `skip`, not `drop` or `done`. A `skip` goes to the record and the final message, and a running loop goes on until the owner also answers in session. The text asks for that, but nothing says the loop keeps running meanwhile.

**Evidence:** `skills/dev-cycle/SKILL.md:1182-1202`, `skills/dev-cycle/SKILL.md:1307`, `S/hist.txt`

---

## Claim 17: "no later run starts and its branch does not merge"

**Location:** `skills/dev-cycle/SKILL.md:1191`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a self-merge brief whose branch is ready in the iteration that first reads the [2]; does not affect review-policy briefs, which wait for a merge entry, or any later iteration, where the closed brief is refused.
**Legibility-target:** for-author

Step 7 handles ready branches before it reads answers. The ready bullet runs `--merge` at once: "- **ready**, POLICY `self-merge` (one whose work is a substantial surprise by step 8's **The" (`skills/dev-cycle/SKILL.md:932`; excerpt ends inside the bullet — read). Answers come later: "Then answers, only through `--check-answer`" (`skills/dev-cycle/SKILL.md:1130`). The gate does not look at the approve entry.

R6 built that state: the entry reads [2] on main, the brief is open and self-merge, and its branch is ready. `--check-answer` printed `drop Q-130`, and `--merge` then printed `merged docs/working/briefs/2026-10-01-x.md ...`.

A [2] given in session has the same gap, more widely. The final message calls it "dropped next iteration" (`skills/dev-cycle/SKILL.md:1707`), and step 7's ready bullet can merge the branch in the current one.

The new test covers only the state after the brief is closed.

Suggested change: have step 7 read approve entries first, or add to the self-merge bullet "unless its approve entry reads `drop`, or the owner gave a [2] in session".

**Evidence:** `skills/dev-cycle/SKILL.md:932-939`, `skills/dev-cycle/SKILL.md:1130-1133`, `skills/dev-cycle/SKILL.md:1190-1192`, `S/order.txt`

---

## Claim 18: "A [2] or [3] that names an older entry of the brief is taken as given on the newest"

**Location:** `skills/dev-cycle/SKILL.md:1196`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers how such an answer would be seen; does not establish that a brief has ever had two entries.
**Legibility-target:** for-author

It works for an answer given in session. For one in an answers file, the same bullet has the cycle read "of a brief's several, only the newest" (`skills/dev-cycle/SKILL.md:1182`), so the older ID is never passed to `--check-answer`, and nothing tells the cycle to look for its line.

Suggested change: "given in session", or read the older entries' IDs for a [2] or [3] too.

**Evidence:** `skills/dev-cycle/SKILL.md:1182-1197`

---

## Claim 19: "reading them only for what steps 0.1 ..., 0.5, 1, 2, 4, 4b and 7 take from the last ones, and step 10"

**Location:** `skills/dev-cycle/SKILL.md:1485`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of steps allowed to read old records against step 8's text; does not establish what a cycle does when the two conflict.
**Legibility-target:** for-author

Step 8 is not in the list, but its Size line needs old records: "then the weighted tokens of up to three finished loops of that size (step 7's `spent:` lines" (`skills/dev-cycle/SKILL.md:1301-1302`; excerpt ends inside the sentence — read). Those lines sit in the `7.` lines of earlier days' records, so a cycle that keeps to the rule cannot fill the line and would write "none is logged yet". Step 8's hold rule also reads old `8.` lines, so the list was already short.

The line can otherwise be read from where it says: the `7.` line carries W and SIZE. No record holds a `STEM spent:` line today, so nothing is lost yet.

Suggested change: add step 8 (the `7.` lines' `spent:` parts and the `8.` lines) to the list.

**Evidence:** `skills/dev-cycle/SKILL.md:1483-1491`, `skills/dev-cycle/SKILL.md:1299-1303`, `skills/dev-cycle/SKILL.md:1237-1239`

---

## Claim 20: "its [2] "dropped next iteration" and its [3] "held""

**Location:** `skills/dev-cycle/SKILL.md:1707`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the text says about when an in-session [1], [2] and [3] take effect; does not cover answers files.
**Legibility-target:** for-author

- **[1]**: same iteration. "A go given in session is applied as its answer is written" (`skills/dev-cycle/SKILL.md:1188`).
- **[2]**: next iteration, and the Wait paragraph sets a wakeup for it: "an `approve-STEM` entry's [2] this iteration landed through `--answered` (step 7 acts on it next)" (`skills/dev-cycle/SKILL.md:1722`). The loop's task is stopped "as soon as you read the [2]" (line 1191).
- **[3]**: not stated. "Held" suggests the same iteration, but the same-iteration rule names only a go, and the Wait paragraph sets no wakeup for a [3]. If a cycle leaves the `hold` item for the next iteration, `/loop` can end with the slot still taken.

Suggested change: "A go or a hold given in session is applied as its answer is written".

**Evidence:** `skills/dev-cycle/SKILL.md:1188-1194`, `skills/dev-cycle/SKILL.md:1707`, `skills/dev-cycle/SKILL.md:1720-1724`

---

## Claim 21: the changed tests fail when what they cover is broken

**Location:** `test/scripts/loop-spend.bats:3`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 54 single mutations against the changed tests in three files (one more target string was not found, so not tried); does not cover the rest of the suite, which might catch some of the survivors.
**Legibility-target:** for-author

- **Script:** 22 of 23 breaks are caught. The survivor is replacing `tuple(map(max, old, parts))` with `parts` (`scripts/loop-spend.py:135`).
- **Pinned sentences:** each sentence a changed test quotes that I altered was caught: the text-only severity rule in `rubric.md`, "never on a text-only scope", the waiver clause, "take `text-only at` off that line", "says `text-only at`", and 56f8fd72's "but the text-only note below".
- **Changed text that no assertion covers** (altered or removed, and these tests still pass):
  - in the dev-cycle skill, "its branch does not merge", "no later run starts", what a hold does to a running loop, "A later [1] is the go", the older-entry rule, the size definitions, the `claude -p` note, and `N+?`;
  - in code-review, the `--no-gate` flag's meaning, "for none on a text-only scope", the condition-2 critics clause, and "a prompt that a program loads";
  - in `workflows/pr-prep.md`, both `--no-gate` phrases;
  - in `workflows/review-fix-loop.md`, the Consider-fix exception.

**Evidence:** `test/scripts/loop-spend.bats:3-4`, `S/mut1.txt`, `S/mut2.txt`, `S/mut3.txt`, `S/base-tests.txt`

---

## Claim 22: the text-only rules agree on when they apply, how many passes, which flags and when the loop ends

**Location:** `workflows/review-fix-loop.md:77`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers code-review's section, `rubric.md`, the workflow, pr-prep 3a, 3d and 3e, the quick reference, row 100 and the build-loop prompt; does not cover the two edge cases in Claims 12 and 14.
**Legibility-target:** for-orchestrator-synthesis

- **When:** all point to the skill's section for the test.
- **Passes:** "The cap is two passes, or three once a third is due." (`workflows/review-fix-loop.md:87`). pr-prep 3e and the quick reference say "usually 2". Row 100 gives the same three triggers, without the waiver exception.
- **Flags:** the workflow and pr-prep say `--no-gate` and no `--loop-pass`. The build-loop prompt says "no --loop-pass, one fact-check run a pass, fewer passes" (`scripts/build-loop.sh:2485`; excerpt ends inside the line — read) and sends the loop to the workflow, which adds `--no-gate`.
- **Severity:** `rubric.md` limits its rule to "On a text-only scope, and only there".

**Evidence:** `workflows/review-fix-loop.md:77-89`, `workflows/pr-prep.md:159`, `workflows/pr-prep.md:235`, `workflows/pr-prep.md:255`, `guides/pr-prep-quick-ref.md:23`, `guides/pr-prep-quick-ref.md:53`, `docs/decisions/log.md:123`, `scripts/build-loop.sh:2485`, `skills/code-review/SKILL.md:149-208`

---

## Claim 23: "144 totals equal, 38 of them "at least"; 10 print "?" because the agent has a log in two sessions"

**Location:** commit d8219e35, message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 154 trees whose last row is older than the commit; does not cover agents without nested ones.
**Legibility-target:** for-orchestrator-synthesis

R2 reproduces it exactly: 154 trees before the commit, 144 equal (106 plain, 38 with `+`), and 10 `?`, each reading `2 logs for agent`. The one tree added since is equal too.

**Evidence:** `S/recount.txt`

---

## Claim 24: "Four real loops printed a total 1.4% to 2.0% low with no "+""

**Location:** commit d8219e35, message
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers trees where the script at `d8219e35^` printed a plain total and a compaction request was logged; does not change what the current script prints, which is right for all five.
**Legibility-target:** for-orchestrator-synthesis

There are five such loops, not four, and the range is 0.5% to 2.0% (compaction tokens as a share of the old weighted total):

| Agent | Low by |
|---|---|
| a271a47084ee054a6 | 1.7% |
| ac9474f21c5019c97 | 1.4% |
| af5a07cd7d595653f | 1.6% |
| ace694fac8eb4f437 | 2.0% |
| a868a905b89662afb | 0.5% |

The fifth is left out of the message; it is a loop named in `docs/working/cycles/cycle-2026-12-14.md`. The message is merged and cannot be edited, so this is an `Accepted-immutable` case and needs no fix.

**Evidence:** `S/recount.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 17** (`skills/dev-cycle/SKILL.md:1191`): a ready self-merge branch merges before step 7 reads the owner's [2]. Read approve entries first, or make the self-merge bullet check for a [2].
- **Claim 7b** (`scripts/loop-spend.py:27`): an unknown count inside a known usage field, or usage in a known row type, gives a plain total and not `?`. Narrow the sentence or widen the check.
- **Claim 24** (commit d8219e35): five loops were low by 0.5% to 2.0%, not four by 1.4% to 2.0%. Immutable.

### Stale
- **Claim 19** (`skills/dev-cycle/SKILL.md:1485`): the list of steps that may read old records leaves out step 8, which the Size line needs.

### Mostly Accurate
- **Claim 6** (`scripts/loop-spend.py:19`): a missing marked compaction and a logged unmarked one cancel out, with no `+`.
- **Claim 9** (`scripts/loop-spend.py:45`): the repeated usage sits in `attachment` rows, not `user` rows.
- **Claim 12** (`skills/code-review/SKILL.md:163`): a raw log committed under `docs/reviews/execution-logs/` turns a text-only branch into a full review.
- **Claim 14** (`skills/code-review/SKILL.md:202`): after a clean first pass and a Consider fix, `Loop closed at` makes the next pass a new loop.
- **Claim 18** (`skills/dev-cycle/SKILL.md:1196`): an answers-file [2] or [3] on an older entry is never read.
- **Claim 20** (`skills/dev-cycle/SKILL.md:1707`): when an in-session [3] takes effect is not said.
- **Claim 21** (`test/scripts/loop-spend.bats:3`): the `max` rule and many changed instruction sentences have no assertion in the changed tests.

### Unverifiable
- None. Claim 11's residue, whether requests with no logged answer were billed, cannot be settled from the logs.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check format, returned as your final message, that gives a verdict on every checkable claim in the changed text and code that carries weight."
- **Answered:** all six areas you named. The spend script was run on all 155 real agent trees and on about 30 constructed logs, the answer reader on 21 histories, and the text-only command on ten file lists and eight merges. The 44a9233c figures were recomputed.
- **Out of scope:** the points listed as already settled, and whether the changes should have been made.
- **Not checked:** the roadmap items of 782f0685 and the watch entry of 8cdfeb62 were read but not verified claim by claim. Whether `feat/merge-entry-open-points` really has "a test that also runs an answer check" was not checked.
- **Escalate:** Claim 17, for the security and API-consistency critics if they run. It is the one finding where an owner's "no" can be followed by a merge.
- **Decisions I made:**
  - I took "real loops" in d8219e35 to mean any agent with nested agents, and confirmed that the fifth one appears in a cycle record.
  - Nothing in the repository was changed. The scratch copy and outputs are left in `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/factcheck`, and every probe I started has ended.
