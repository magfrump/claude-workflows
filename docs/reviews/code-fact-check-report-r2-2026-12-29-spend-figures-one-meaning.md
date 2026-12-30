Commit: 956dae67

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-spend-figures-one-meaning (branch fix/spend-figures-one-meaning)
**Scope:** `git diff main...HEAD`: scripts/loop-spend.py (whole file); skills/dev-cycle/SKILL.md steps 7 (Spend), 8 (The owner's go), 9 and 10; the two changed test files; the research doc; the override-log rows; the four commit messages. The earlier passes' reports and the rubric were not read, as instructed.
**Checked:** 2026-12-29 local (2026-12-30T01:36Z to 01:44Z)
**Total claims checked:** 26
**Summary:** 24 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No new fault was found. The one Mostly accurate claim is already recorded in `docs/reviews/override-log.md` as accepted. By instruction, claims needing attention come first and Verified claims are cut to two lines each, so claims are not in file order. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and there is nothing to add to it.

**Provenance for every `executed` claim.** The working directory is WT. S is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/fd-r2`.

| Run | Command | Exit | UTC | Output |
|---|---|---|---|---|
| E1 | `python3 S/compare.py S/old.py scripts/loop-spend.py I 6`, I = 0..5 (old.py is main's script, identical to 01a51b2e's) | not captured per shard; all 6 wrote complete JSON | 01:36:58 to 01:38:08 | S/cmp.0 to S/cmp.5 |
| E2 | `python3 S/layouts.py $PWD/scripts/loop-spend.py S` (28 made-up layouts) | 0 | 01:38:58 | S/layouts.out |
| E3 | `python3 S/facts.py scripts/loop-spend.py` (own count, shares no code with the script) | 0 | from 01:39:00 | S/facts.out |
| E4 | `scripts/run-tests.sh test/scripts/loop-spend.bats test/scripts/build-loop-orchestrator.bats` | 0, 91 of 91 ok | from 01:39:57 | S/tests.out |
| E5 | `bats S/oldtree/test/scripts/case.bats` (new loop-spend tests against the old script) | 1, as expected | about 01:41 | S/oldtests.out |
| E6 | `python3 S/rows.py` (which rows hold a `usage` key) | not captured | about 01:41 | S/rows.out |
| E7 | The step 7 search, copied from the skill, on WT's records and in an empty folder | 0 | about 01:37 and 01:44 | seen in the session only, not saved to a file |

The real logs are a growing input, so E1, E3 and E6 are true as of those times.

---

## Claim 1: "The script now opens every folder with a file of an agent in the tree or of an agent one of them started"

**Location:** commit a6310a79 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which folders `find_tree` opens; does not establish anything against the docstring at HEAD, which states the limit correctly (Claim 3).
**Legibility-target:** a reader of the git history

A folder whose only link to the build is a record that cannot be read is skipped. From `scripts/loop-spend.py`, `find_tree`:

```python
            except (OSError, ValueError, AttributeError, RecursionError):
                pass  # another session may be writing it; read_metas() refuses it in our folders
```
(excerpt ends inside `find_tree()`; the rest of the function was read)

In E2, "kid meta cut short, folder untied" has a true total of 3M and prints a plain `spent 1.00M`. The precise version is "every folder with a file of an agent in the tree, or a readable `.meta.json` of an agent one of them started". A commit message cannot be edited, and `docs/reviews/override-log.md` already holds this as "Accepted-immutable" (rubric A10). **No action.**

**Evidence:** `scripts/loop-spend.py` `find_tree`, S/layouts.out, `docs/reviews/override-log.md` (last added row)

---

## Claim 2: "the check's other finding misreads the rubric's 'Fact-check runs: 1, 3', which counts runs per pass"

**Location:** commit 956dae67 (Notes)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing: the rubric is one of the files I was told not to read; does not establish that the note is wrong.
**Legibility-target:** a reader of the git history

Checking it needs `docs/reviews/code-review-rubric-2026-12-29-spend-figures-one-meaning.md`, which my brief excludes (paraphrased — no quote available because the file is off limits to this replicate). Someone allowed to read the rubric can settle it in one look.

**Evidence:** commit 956dae67

---

# Verified claims (location, verdict and mode, scope)

### scripts/loop-spend.py

**Claim 3.** Docstring: "A folder is found by an agent's file name or readable .meta.json; one that neither ties to the agent, or that cannot be listed, passes unseen." Verified, executed (E2), High. Legibility-target: whoever trusts a plain total.
Scope: true and complete for every plain low total I could build from folder layouts: child log with no record, record cut short or unreadable, folder with only `model-calls`, folder not listable, session folder not enterable. Does not cover a log cut off at a line end.

**Claim 4.** Docstring: "one total from all their folders, each request and compaction counted once." Verified, executed (E2, E3, E4), High. Legibility-target: dev-cycle step 7.
Scope: copies, continuations, a chain over three folders, a copy taken before the compaction's answer. It relies on a copy keeping its row IDs, which the real copies do; a copy with new IDs was not tested.

**Claim 5.** Docstring, Exit 1: folders that disagree on who started an agent, or on whether it finished when no times show which is newest, print `?`; so do an unknown file and an unplaced parent. Verified, executed (E2, E4), High. Legibility-target: dev-cycle step 7.
Scope: also gave `?` for a log-only folder, an empty log or missing log beside a finished one, and unreadable files in a tied folder. When folders disagree but the newest times tie, "finished" wins; the total was still complete.

**Claim 6.** Docstring, Exit 0: `+` means "at least", with what is missing named. Verified, executed (E2, E4), High. Legibility-target: the owner reading a size line.
Scope: newest side unfinished, one side with no log, two marks for one request, marks with no ID in a copy (count reads 2 for 1, still marked `+`). Exact gap counts are not guaranteed in that last case.

**Claim 7.** Docstring: "A new count inside a known field or row type may pass unseen (one in `cache_creation`, or a new kind of `iterations` step, does not)." Verified, static, High. Legibility-target: whoever updates the script after a format change.
Scope: `usage_parts` checks `set(writes) != KNOWN_WRITES` and `s.get("type") != "message"`, and tests only fields `not in KNOWN`. Does not cover future log formats.

**Claim 8.** Comment on KNOWN_ROWS: an `attachment` row can repeat a nested agent's totals from its notification. Verified, executed (E6), High. Legibility-target: a maintainer.
Scope: all 1,821 non-assistant `usage` holders in the real logs are `attachment` rows of type `queued_command`; none is a `user` row. As of the run time.

**Claim 9.** Comments in `read_log`/`read_agent`: times are "always UTC in one format"; a mark's row ID is "the same in a copy"; "a copy ends where its source does". Verified, executed (E3), High. Legibility-target: a maintainer.
Scope: 306,699 times in one format; the three copied agents have equal row IDs, marks and newest times. Holds for the logs on this machine only.

**Claim 10.** Comment in `spend`: "one of each in the same agent cancels out and is not seen." Verified, executed (E2), High. Legibility-target: a maintainer.
Scope: a mark in one folder and an unmarked request in the other gave a plain total, as admitted. Now also possible across folders, which "in the same agent" covers.

### skills/dev-cycle/SKILL.md

**Claim 11.** Step 7: "this prints the runs and the `spent:` lines (none older than 2026-12-29, when these began ...)". Verified, executed (E7, E4), High. Legibility-target: the cycle's agent.
Scope: WT's records give 4 runs and 3 lines, the first `spent:` line is in the 2026-12-29 record, and the form matches step 10's. With no records it prints only rg's "No such file" on stderr. A dispatch marked "not started" is not listed.

**Claim 12.** Step 7: "A brief's `spent:` lines with no run number are its runs' in order, from run 1." Verified, executed (E7), High. Legibility-target: the cycle's agent.
Scope: each old-form line on WT and on main belongs to a brief with one run, dispatched as 1. Does not cover a future line written without its number.

**Claim 13.** Step 7's definition of "has ended", and one line per run "whichever session ran it". Verified, static, Medium. Legibility-target: a cold reader of step 7.
Scope: covers this session's run, a closed or other session's run, a send-back and a dropped brief. The research doc admits the run that leaves no trace and the one dropped while running. Two sessions logging the same run before either lands was not tested.

**Claim 14.** Step 7: run the script "once more when it prints `?`: another session may have been writing a log". Verified, static, High. Legibility-target: the cycle's agent.
Scope: `load()` raises on a half-written line in a tied folder, which prints `?`. Does not show that a second run always succeeds.

**Claim 15.** Steps 7, 8, 9 and 10 agree on the run number, `ended DATE`, SIZE and who reads old records. Verified, static, High. Legibility-target: the cycle's agent.
Scope: step 9 names "steps 7 and 8 through step 7's **Spend** search"; step 10 writes "STEM dispatched N, task ID, lock UTC LOCKTIME", which the search matches. Agreement of wording only.

**Claim 16.** Step 8's sizes can each happen. Verified, static, High. Legibility-target: the owner and the cycle's agent.
Scope: code needs at least two passes (every pass but the confirming one carries `--loop-pass`, pr-prep step 3d), text-only work takes one to three, and the cap is 3. Does not judge whether the sizes predict tokens well.

### docs/working/research-2026-12-29-spend-figures-one-meaning.md

**Claim 17.** Before/after table: output unchanged for agents logged once. Verified, executed (E1), High. Legibility-target: the owner and the merge reviewer.
Scope: finished builds 143 same, other builds 6 same, 0 different in any group. Other agents are now 2,027 same (2,006 when written; logs grow). Both output lines compared in full.

**Claim 18.** Same table, "Logged twice, now a figure": 3 (one plain, two "at least"), 3 (all "at least"), 10. Verified, executed (E1), High. Legibility-target: the owner.
Scope: all 16 printed `?` before and a figure now. 2,155 + 16 = 2,171 agents matches the doc and commit e7c918b7.

**Claim 19.** The three pairs of folders (3 copies, 9 with no logs on one side, 4 continuations). Verified, executed (E3), High. Legibility-target: a maintainer.
Scope: copies share all row IDs and marks with one side finished; continuations share no request, and the finished side is newest in all 4.

**Claim 20.** "All 117 compaction marks have a row ID and none repeats within a log. The last row of every log has a time". Verified, executed (E3), High. Legibility-target: a maintainer.
Scope: 117 marks, 0 with no ID, 0 repeats, 0 logs whose last row has no time. As of the run time.

**Claim 21.** A separate count gave the same raw totals to the token for the three finished builds logged twice. Verified, executed (E3), High. Legibility-target: the owner.
Scope: my own count matches the script on all six builds logged twice, the three finished ones included. Raw totals only, not the weighted ones.

**Claim 22.** The search's 80 lines are "about 40 runs: over a week at the pace of the last records, under two days at the busiest one". Verified, static, Medium. Legibility-target: the owner.
Scope: the last three records hold 16 runs over 6 days (about 15 days for 40 runs); the busiest hold 28 to 34 a day. Counting the 2026-12-23 record too gives about 6 days, so "over a week" depends on which records are meant.

**Claim 23.** Tests: two of the three new cases stop at `2 logs for agent root` on the old script, the third prints a plain low total; no pinned new sentence is in the old text; `confine-tests.sh --probe` exits 3 with the quoted line; the lint passes. Verified, executed (E4, E5), High. Legibility-target: the merge reviewer.
Scope: the third case printed `spent 10.25M` where 12.25M is right. I looked up 12 key phrases from the new sentences in main's skill, 0 hits. The full suite was not run.

**Claim 24.** Decisions, departures and "Left as it is" (F7 taken, F8/F9 quotes, unread records skipped, installed image still has the old script, `docs/dev-cycle.md` says nothing about spend figures). Verified, static, High. Legibility-target: the owner.
Scope: the quotes match the review report, and `/opt/claude-workflows/scripts/loop-spend.py` is identical to main's. Does not weigh the decisions themselves.

### Commit messages and override log

**Claim 25.** e7c918b7 and aa748b56: "Each folder that marks an agent finished must hold requests of it"; "Agents logged once: still no output line changed". Verified, executed (E1, E2, E4), High. Legibility-target: a reader of the git history.
Scope: a finished record with no log or an empty log prints `?`. The comparison was made at HEAD, not at each commit.

**Claim 26.** Override-log rows C6 and C7: "0.06 s", "up to about 14 KB". Verified, executed (inline timing at 01:44Z, exit 0, output not saved to a file), Medium. Legibility-target: the merge reviewer.
Scope: `find_tree` took 0.07 to 0.09 s on a loaded machine. The search now prints 7 lines, 1,187 bytes, which scales to about 13.6 KB for 80 lines.

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (commit a6310a79): says "every folder", but a folder tied only by an unreadable record is skipped. Already accepted in the override log; the docstring is right.

### Unverifiable
- **Claim 2** (commit 956dae67): needs the rubric, which this replicate may not read.

---

## Goal-Alignment Note
- **Success criterion:** "a report structured per the code-fact-check skill, with a verdict per claim, each with evidence."
- **Answered:** all seven weighted claims. On "a figure that may be low is marked, never plain": none of the 28 layouts gave a plain low total beyond what the docstring and the code comment admit, and nothing was counted twice.
- **Out of scope:** code quality and design; the earlier passes' reports and the rubric; the full test suite.
- **Escalate:** nothing. No process of mine is still running, and WT is clean at 956dae67.
