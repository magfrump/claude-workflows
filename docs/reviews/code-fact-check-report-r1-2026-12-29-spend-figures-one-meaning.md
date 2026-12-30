Commit: 956dae67

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-spend-figures-one-meaning (WT), branch fix/spend-figures-one-meaning
**Scope:** `git diff main...HEAD` (base 01a51b2e): `scripts/loop-spend.py`, `skills/dev-cycle/SKILL.md` steps 7 to 10, both test files, the research doc, the three new override-log rows, four commit messages. Earlier passes' reports and the rubric were not opened, as briefed.
**Checked:** 2026-12-29 (runs between 2026-12-30T01:36Z and 01:44Z)
**Total claims checked:** 28
**Summary:** 26 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**Result:** I found no layout that gives a plain low total beyond those the docstring admits, and none that counts something twice. The two Mostly accurate claims are wording only; neither changes a figure.

**Hallucination log:** compared; no claim matches a logged pattern, and there is nothing to add.

**Provenance for every `executed` verdict.** Outputs are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/fd-r1/` (call it S). `new_spend.py` is a copy of WT's script; `old_spend.py` is the script at 01a51b2e.

| Tag | Command, working directory | Exit | Finished (UTC, 2026-12-30) | Output |
|---|---|---|---|---|
| E1 | `python3 real.py 0 2` and `python3 real.py 1 2`, in S: old against new script, both output lines, every logged agent | not captured per process; both printed their full tables | 01:41:52 | `S/real0.txt`, `S/real1.txt` |
| E2 | `python3 marks.py`, in S: marks, times, folder pairs | 0 | 01:42:13 | `S/marks.txt` |
| E3 | `python3 sep.py`, in S: separate count, `find_tree` time | 0 | 01:42:36 | `S/sep.txt` |
| E4 | `python3 lay.py`, in S: 40 made-up layouts and 3 bad argument lists, against WT's script | 0 | 01:43:11 | `S/lay.txt` |
| E5 | `bats test/scripts/loop-spend.bats`, in WT | 0 | 01:41:20 | `S/bats1.txt` |
| E6 | `bats -f 'logs each run of a build once\|starts no build loop before' test/scripts/build-loop-orchestrator.bats`, in WT | 0 | 01:41:27 | `S/bats2.txt` |
| E7 | Terminal only, no output file: the step 7 search; the new bats file on the old script (in `S/o`); `pins.py`; `orph.py`; the confine probe; the hermeticity lint | search 0, probe 3, lint 0; others not captured | 01:36 to 01:44 | none: quoted in the claims |

E1 and E2 read live logs, so their counts are true as of those times.

---

## Claims needing attention

## Claim 1: "Step 7 of skills/dev-cycle/SKILL.md runs this for a finished build loop."

**Location:** `scripts/loop-spend.py:4`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a cold reader of the script's docstring
**Scope:** Covers which runs step 7 passes to the script; does not establish any fault in the figure, which is marked correctly for such runs.

Step 7 now runs the script for every ended run, not only for a finished loop: "For each ended run with no line, run `/opt/claude-workflows/scripts/loop-spend.py TASKID`" (`skills/dev-cycle/SKILL.md:894-895`). "Ended" includes "when a later run of its brief started, or its brief is closed" (`:894`). The research doc says a dropped build can be logged "while it still runs". In this docstring "finished" also has a narrower sense: "an agent not marked finished" is one of the things that adds a `+`. The line is unchanged from main; step 7's text moved under it.

Precise version: "runs this for each ended run of a build loop".

**Evidence:** `scripts/loop-spend.py:4`, `skills/dev-cycle/SKILL.md:893-895`

## Claim 2: "Every build that had ended when this was written has its line, so the first iteration has only newer ones to log."

**Location:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:59`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner or a later cycle asking why old builds are not logged
**Scope:** Covers the records on this branch and on main at 86cacc89; does not establish that no brief dispatched before 2026-12-29 is still open.

The conclusion holds. The search starts at the 2026-12-29 record, and each ended run listed there has a line. At the branch's base these are post-hoc-review, restamp-reports and no-early-exit-pipes; the fourth, memory-review-large-diff, was recorded as "still running".

Read literally, "every build that had ended" is too wide. The six builds dispatched in `cycle-2026-12-25.md`, and all earlier ones, have no `spent:` line. They stay out because of the search's start date, not because they have lines (paraphrased — no quote available because the claim covers absence of matches: a count of ` spent: ` per record finds hits only in `cycle-2026-12-29.md`).

Precise version: "Every build in that record that had ended when this was written has its line".

**Evidence:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:59`, `docs/working/cycles/cycle-2026-12-29.md`, `docs/working/cycles/cycle-2026-12-25.md`, E7

---

## Verified claims (two lines each, as asked; each has High confidence unless it says otherwise)

### scripts/loop-spend.py

## Claim 3: one total from all folders, each request and compaction counted once
`scripts/loop-spend.py:16-17` · Verified, executed (E4, E5) · Legibility-target: whoever reads a figure.
Scope: copies, prefix copies, continuations, chains over three folders, a second project, a compaction split over two folders; not one request logged under two different IDs.

## Claim 4: which folders pass unseen ("one that neither ties to the agent, or that cannot be listed")
`scripts/loop-spend.py:17-19` · Verified as true and complete, executed (E4) · Legibility-target: a reader deciding how far to trust a plain total.
Scope: each plain low total I produced from a passed-over folder fits this sentence (list below); logs outside `PROJECT/SESSION/subagents/` are outside what the docstring says it reads.

## Claim 5: `+` means "at least", and the line names what is missing
`scripts/loop-spend.py:24-27` · Verified, executed (E4, E5) · Legibility-target: the owner reading a size line.
Scope: unfinished agents, marks with no request, requests with no usage; not the cancelling pair that `:293-294` admits.

## Claim 6: unknown file, top-level usage count, row type with usage, or parent agent gives `?`
`scripts/loop-spend.py:32-34` · Verified, executed (E4, E5) · Legibility-target: a maintainer after a Claude Code update.
Scope: files in the agent's own folders; an unknown parent recorded only in an untied folder is Claim 4's case.

## Claim 7: folders that disagree on the starter, or on "finished" with no times, give `?`
`scripts/loop-spend.py:34-36` · Verified, executed (E4, E5) · Legibility-target: a maintainer.
Scope: includes an empty log and a record with no log beside a finished one; when both logs end at the same time, "finished" wins and the total is plain.

## Claim 8: a new count inside a known field or row type may pass, except in `cache_creation` or a new kind of `iterations` step
`scripts/loop-spend.py:37-38` · Verified, executed (E4) · Legibility-target: a maintainer.
Scope: both exceptions gave `?`; `server_tool_use` and a `system` row with usage passed plain, as admitted.

## Claim 9: exit codes and output shapes (0 two lines, 1 one line `? REASON`, 2 bad arguments)
`scripts/loop-spend.py:21-38` · Verified, executed (E4, E5) · Legibility-target: step 7's reader.
Scope: every shape tried; not a crash outside the caught exception types.

## Claim 10: comment, an `attachment` row can repeat a nested agent's totals
`scripts/loop-spend.py:54-55` · Verified, executed (E3), Medium confidence · Legibility-target: a maintainer.
Scope: in a quarter of the real logs all 452 non-assistant rows with a `usage` key are `attachment`, none `user`; what each repeats was not traced.

## Claim 11: a mark is its row's ID, "the same in a copy"; times are "always UTC in one format"; "a copy ends where its source does"
`scripts/loop-spend.py:123-124, 131, 273` · Verified, executed (E2) · Legibility-target: a maintainer.
Scope: all 306,777 timed rows share one format, and the three real copies share marks and end times; true of today's logs, no promise about Claude Code's format.

## Claim 12: "one of each in the same agent cancels out and is not seen"
`scripts/loop-spend.py:291-294` · Verified, static (the formula takes a per-agent difference) · Legibility-target: a maintainer.
Scope: the admitted limit exists; whether it ever happened cannot be seen from the logs.

## Claim 13: a record that cannot be read is skipped in the search, and `read_metas()` refuses it "in our folders"
`scripts/loop-spend.py:240-244` · Verified, executed (E4, E5) · Legibility-target: a maintainer.
Scope: broken JSON in tied and untied folders; not a file being written at that moment.

### skills/dev-cycle/SKILL.md

## Claim 14: the step 7 search prints the runs and the `spent:` lines, none older than 2026-12-29
`skills/dev-cycle/SKILL.md:886-891` · Verified, executed (E6, E7) · Legibility-target: the cycle agent.
Scope: real records gave 7 lines (4 runs, 3 `spent:`). With no records folder it prints only rg's "No such file" on stderr and exits 0. Dispatches "not started" are not printed.

## Claim 15: old lines with no run number are the brief's runs in order, from run 1
`skills/dev-cycle/SKILL.md:893` · Verified, executed (E7) · Legibility-target: the cycle agent at step 8.
Scope: the three such lines on this branch are each the only run, number 1; on main a fourth fits too.

## Claim 16: when "a run has ended", and one line per run
`skills/dev-cycle/SKILL.md:886-895` · Verified, static, Medium confidence · Legibility-target: the cycle agent.
Scope: covers another session's run, a closed session, a drop and a send-back; the lock time it needs is printed. Two sessions logging one run at the same moment were not tested, and the research doc lists the runs that get no line, or a late one.

## Claim 17: what the script adds up, and `spent: ?` when it is missing, still prints `?` or exits non-zero
`skills/dev-cycle/SKILL.md:895-901` · Verified, executed (E4) · Legibility-target: the cycle agent.
Scope: W, R, AGENTS and `+` match the script's output; TOOLS and MINUTES come from the notification and were not checked.

## Claim 18: the size definitions can each happen under the review rules
`skills/dev-cycle/SKILL.md:1307-1309` · Verified, static · Legibility-target: the owner reading a go question.
Scope: code needs at least two passes (`workflows/review-fix-loop.md:63`, `workflows/pr-prep.md:159`), text-only one to three (`review-fix-loop.md:81-87`), cap three; not whether sizes predict cost.

## Claim 19: steps 7, 8, 9 and 10 agree on who reads old records and where the lines are
`skills/dev-cycle/SKILL.md:1309-1311`, step 9's record paragraph, step 10 · Verified, static · Legibility-target: a cold reader.
Scope: step 9 lists "steps 7 and 8 through step 7's **Spend** search", and step 10's dispatch form matches the search; the installed older script was not run with this text.

### Research doc, tests, commits, override log

## Claim 20: 2,171 agents, 16 in two folders, three pairs of 3, 9 and 4, as described
`docs/working/research-2026-12-29-spend-figures-one-meaning.md:31-39` · Verified, executed (E1, E2) · Legibility-target: the owner.
Scope: 2,192 agents now; those logged before the first commit are exactly 2,171. Pair 1 shares all requests, pair 2 has one side with no logs, pair 3 shares none and its finished side is newest.

## Claim 21: 117 marks, all with a row ID, none repeated within a log; every log's last row has a time
Same doc, "What the logs on this machine show" · Verified, executed (E2) · Legibility-target: a maintainer.
Scope: 117 marks, 115 distinct over all logs, since pair 1's copy repeats two.

## Claim 22: the before-and-after table (143, 6 and 2,006 the same, 0 different; 3, 3 and 10 now a figure)
Same doc, "Before and after" · Verified, executed (E1) · Legibility-target: the owner.
Scope: every cell reproduced, including one plain and two "at least"; the 21 agents logged since are also unchanged. One of the 2,006 prints `?` under both scripts.

## Claim 23: a separate count of the three finished builds logged twice gives the same raw totals
Same doc, below the table · Verified, executed (E3) · Legibility-target: the owner.
Scope: my own count equals the script's to the token for all three; raw totals only, not weighted.

## Claim 24: shapes "not seen in real logs"; nothing the docstring admits occurs in the logs here
Same doc, "Invariants" and "Decisions" · Verified, executed (E2, E7), Medium confidence · Legibility-target: the owner.
Scope: 0 unreadable records, 0 logs without a record, 0 of 1,875 nested agents with an unrecorded starter or in a folder without it; the cancelling pair and unknown counts in known fields were not searched for.

## Claim 25: "about 40 runs: over a week at the pace of the last records, under two days at the busiest one"
Same doc, `:78` · Verified, executed (E7) · Legibility-target: the owner.
Scope: 28 dispatches on 2026-12-23, about 20 over 2026-12-24 to 12-29; two printed lines a run is assumed.

## Claim 26: the new tests fail on the old script and text; the probe exits 3; the lint passes
Same doc, "Tests" · Verified, executed (E5, E6, E7) · Legibility-target: the reviewer.
Scope: two cases stop at `2 logs for agent root`, the third prints a plain 10.25M; all 12 new pinned sentences are absent from the old skill. The full suite was not run.

## Claim 27: the commit messages' statements on behaviour and counts
Commits e7c918b7, a6310a79, aa748b56, 956dae67 · Verified, executed (E1, E4) · Legibility-target: a reader of the history.
Scope: excludes a6310a79's sentence already accepted in the override log, and 956dae67's note on the rubric, which I was told not to open.

## Claim 28: the override-log rows' figures (0.06 s; up to about 14 KB; about 40 runs)
`docs/reviews/override-log.md`, last three rows · Verified, executed (E3, E7) · Legibility-target: the owner.
Scope: `find_tree` took 0.08 s here; the longest real search line is 231 characters, so 80 lines come to about 14 KB; I did not judge the decisions to decline.

---

## Layouts that give a plain low total (all admitted, not findings)

Each printed a plain 1.00M where 2.00M was logged:
- a nested agent's log with no record, in another session's folder;
- a nested agent's unreadable record, in another session's folder;
- a grandchild whose starter is recorded nowhere;
- a folder holding only a compaction record, when the agent's log has no mark for it (with a mark, the total gets a `+`);
- a folder that cannot be listed or searched, or whose session folder cannot.

One more printed a plain 1.00M: a nested agent one level deeper than `subagents/`. The docstring's path excludes that place, and no real session here has such a folder.

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`scripts/loop-spend.py:4`): say "for each ended run of a build loop" instead of "for a finished build loop".
- **Claim 2** (`docs/working/research-2026-12-29-spend-figures-one-meaning.md:59`): limit "every build that had ended" to the builds in the 2026-12-29 record.

### Unverifiable
None.

## Goal-Alignment Note
- **Success criterion:** "a report structured per the code-fact-check skill, with a verdict per claim, each with evidence."
- **Answered:** the seven weightiest claims in the shared brief. Verified claims are cut to two lines as asked, so they do not carry all seven fields on separate lines.
- **Out of scope:** the rubric and earlier reports, and so the research doc's pointer to final runs in the rubric; the full test suite; the research doc's "Failure-pattern grep" line, which was not re-run.
- **Escalate:** nothing. Both findings are one-phrase wording fixes. My processes have ended, WT's `git status` is clean, and only files in my scratch folder were written.
