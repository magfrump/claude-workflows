Commit: 956dae67

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-spend-figures-one-meaning (WT), branch fix/spend-figures-one-meaning
**Scope:** `git diff main...HEAD` plus the enclosing units named in the shared brief. Earlier passes' reports were not read.
**Checked:** 2026-12-29 (runs 2026-12-30T01:46Z to 01:52Z)
**Total claims checked:** 27
**Summary:** 25 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim is Incorrect or Stale. The one Mostly accurate claim is Consider-level: a comment about a record shape that never occurs in the real logs.

**Provenance for every `executed` claim.** cwd is WT. Outputs are in FD = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/fd-r3/`. `old.py` is `git show main:scripts/loop-spend.py`.

| Tag | Command | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| E1 | `python3 FD/cmp.py scripts/loop-spend.py FD/old.py {0,1,2} 3` | 0, 0, 0 | 01:46:15 | `FD/cmp0.out`, `FD/cmp1.out`, `FD/cmp2.out` |
| E2 | `python3 FD/facts.py` | 0 | 01:46:15 | `FD/facts.out` |
| E3 | `python3 FD/layouts.py scripts/loop-spend.py FD/old.py FD/lay` | 0 | 01:51:00 | `FD/layouts.out` |
| E4 | `scripts/run-tests.sh test/scripts/loop-spend.bats test/scripts/build-loop-orchestrator.bats` | 0 | 01:48:18 | `FD/bats-new.out` (91 ok, 0 not ok) |
| E5 | `bats FD/t/test/scripts/loop-spend.bats` (new tests, old script) | 1, as expected | 01:51:50 | `FD/bats-old.out` |
| E6 | `python3 FD/raw.py` (separate raw count) | 0 | 01:51:48 | `FD/raw.out` |
| E7 | `python3 FD/ft.py` (`find_tree` timing, pinned sentences) | 0 | about 01:52:43 | `FD/ft.out` |
| E8 | `python3 FD/known.py` (which usage fields hold counts) | 0 | about 01:52 | `FD/known.out` |
| E9 | The step 7 search as written, on WT, on `/workspace` main, with no records folder, with an empty one, and on a made-up record | 0 each | about 01:46 and 01:52 | Terminal only, no file kept. Results are quoted in claim 15. |

The first E3 run stopped on an error in my harness (a `chmod` on a path it could no longer enter). I fixed that and re-ran the whole set. E1, E2, E6 and E8 are true as of the logs at those times; the logs keep growing.

---

## Claim 1: "each side can show one the other misses; one of each in the same agent cancels out and is not seen"

**Location:** `scripts/loop-spend.py:292-294`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed (E3, E2)
**Scope:** Covers which compaction gaps within one agent print a plain total; does not establish that Claude Code can ever write this shape, and none is in the real logs.
**Legibility-target:** maintainer reading the comment to learn what the `+` can miss

The named cancellation is real. A second one is not named: a request with two logged answers hides another request that has none.

```python
# scripts/loop-spend.py:200-203
    if agent in agents and came.get("usage") is not None:
        messages[f"compaction {uuid}"] = usage_parts(came["usage"])
        counted[agent] = counted.get(agent, 0) + 1
        unlogged[agent] -= 1
```
(quote is the end of `read_call`, :175-203, all read)

`unlogged` is one number per agent, not per request, so a second answer takes it one too low. The check at `:295` then reads zero:

```python
    uncounted = sum(max(0, unlogged.get(ident, 0), len(marks) - counted.get(ident, 0))
```
(excerpt ends :295; enclosing `spend()` continues to :309, read)

- **Layout tried:** two marks, request `s` with answers `c` and `d`, and request `s2` with no answer.
- **Printed:** `spent 3.00M weighted (3.00M raw), 1 agent`, with no `+`, although one compaction's usage is missing.
- **Old script:** prints the same, so this branch did not introduce it.
- **Real logs:** 138 requests, 138 answers, and no request with two answers.
- **Precise version:** add "so does a request answered twice beside one never answered". Declining with that reason is equally sound.

**Evidence:** `scripts/loop-spend.py:175-203`, `scripts/loop-spend.py:292-296`, `FD/layouts.out`, `FD/facts.out`

---

## Claim 2: "the check's other finding misreads the rubric's 'Fact-check runs: 1, 3', which counts runs per pass"

**Location:** commit 956dae67 (message body)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about the finding itself; the same commit's subject, that step 7 now says when to run the script again, is confirmed in claim 17.
**Legibility-target:** the orchestrator closing the loop

This needs the drift check's output and the rubric. I did not find the first in the diff, and the second is an earlier pass's report that this brief told me not to read (paraphrased — no quote available because the sources are out of reach by instruction).

**Evidence:** `skills/dev-cycle/SKILL.md:895`

---

# Verified claims (short form)

## scripts/loop-spend.py

**Claim 3.** `:15-16`, "one total from all their folders, each request and compaction counted once". **Verified**, High, executed (E3, E6). Legibility-target: caller.
Scope: holds for a copy, a cut-short copy, a continuation, three folders and a copied compaction record; does not cover a copy whose compaction rows get new IDs. No real pair has a compaction record on both sides, so that part rests on made-up logs.

**Claim 4.** `:16-18`, a folder that neither a file name nor a readable `.meta.json` ties to the agent, or that cannot be listed, "passes unseen". **Verified**, true and complete for folders, High, executed (E3). Legibility-target: owner of the figure.
Scope: all 9 unseen folder layouts I built fall under this sentence, and a folder that is found but unreadable prints `?`. Compaction gaps inside a found folder are claim 1.

**Claim 5.** `:23-25`, `+` means at least, and the line ends with what is missing. **Verified**, High, executed (E3, E4). Legibility-target: owner of the figure.
Scope: an unfinished newest log and a compaction with no usage both print `+`; the masked cases are those in claim 1.

**Claim 6.** `:30-34`, unknown file, top-level count, row type or parent, and folders that disagree, end in `?` with exit 1. **Verified**, High, executed (E3, E4). Legibility-target: caller.
Scope: covers log shapes. If a new nested agent appears between the folder scan and the read, `logged[ident]` (`:251`) raises an uncaught KeyError, simulated once: exit 1 and no `?` line. Step 7's "exits with anything but 0" still covers that.

**Claim 7.** `:35-36`, a new count inside a known field or row type may pass; one in `cache_creation`, or a new kind of `iterations` step, does not. **Verified**, High, executed (E3). Legibility-target: maintainer.
Scope: tried `server_tool_use`, `output_tokens_details`, a plain `iterations` step and a `user` row (all pass), and the two exceptions (both `?`).

**Claim 8.** `:52-53`, an `attachment` row can repeat a nested agent's totals. **Verified**, High, executed (E2). Legibility-target: maintainer.
Scope: all 1,826 non-assistant rows with usage are `attachment` rows of type `queued_command`; I did not match their numbers to the nested logs.

**Claim 9.** `:123-124` and `:131`, a mark's row ID is the same in a copy; times are "always UTC in one format". **Verified**, High, executed (E2). Legibility-target: maintainer.
Scope: 119 marks, all with an ID; both copied marks share theirs; 307,144 timed rows have one format. This does not bind future versions.

**Claim 10.** `:155-158`, `:164`, `:180`, how compaction rows link, and copied rows are skipped. **Verified**, High, executed (E2, E3). Legibility-target: maintainer.
Scope: 19 real records follow the described shape; claim 1 has the double-answer case.

**Claim 11.** `:221`, `:244`, `:250`, `:268`, the comments in `read_metas`, `find_tree` and `read_agent`. **Verified**, High, executed (E3). Legibility-target: maintainer.
Scope: chains through a second and third folder are followed, and a bad `.meta.json` in a found folder is refused.

**Claim 12.** `:273`, "the newest log says; a copy ends where its source does". **Verified**, High, executed (E2, E3). Legibility-target: maintainer.
Scope: the three copied agents end at the same time as their source. An older unfinished log with no request in it still gives a plain total, with no known request missing.

**Claim 13.** `:316`, the ID "is part of a file name, so it may hold no slash". **Verified**, High, static. Legibility-target: maintainer.
Scope: the pattern at `:317` allows only letters, digits, `_` and `-`; the ID no longer enters a glob.

## skills/dev-cycle/SKILL.md

**Claim 14.** `:887`, no `spent:` line is older than 2026-12-29. **Verified**, High, executed (a count of `spent: ` over all records). Legibility-target: cycle agent.
Scope: only `cycle-2026-12-29.md` holds any; a run dispatched in an older record and still unlogged is never listed.

**Claim 15.** `:887-891`, the search "prints the runs and the `spent:` lines". **Verified**, High, executed (E9, E4). Legibility-target: cycle agent.
Scope: main gives 7 runs and 4 `spent:` lines. "Not started" dispatches are left out. With no records folder it prints one rg error on stderr, no lines, and exits 0. Two `spent:` texts on one line print as one line.

**Claim 16.** `:886`, `:893-896`, one line per run, and when "a run has ended". **Verified**, Medium, static. Legibility-target: cold-reading cycle agent.
Scope: read against steps 7 and 10 and `marker_kind`. It covers another session's run, a closed session with a marker or a later run, a dropped brief and a send-back; the research doc admits the rest. Nothing addresses two sessions' cycles logging the same run at the same moment.

**Claim 17.** `:895-902`, line format, one re-run on `?`, SIZE `?`, `ended DATE`, and the `Spent today` rule. **Verified**, High, static, with E4 for the pinned wording. Legibility-target: cycle agent.
Scope: the script's output and step 10's `10.` line supply each field named; arithmetic by a live cycle was not observed.

**Claim 18.** `:1307-1310`, a build's figure is the sum of its runs, `done` briefs only, incomplete ones left out. **Verified**, High, static. Legibility-target: cycle agent and owner.
Scope: consistent with step 7's format and with closed briefs' `Status: done`; no real build with several logged runs exists yet.

**Claim 19.** `:1308-1309`, each size can happen under the review rules. **Verified**, High, static. Legibility-target: cycle agent.
Scope: code needs two passes or more (only a confirming pass ends the loop, and pr-prep starts with `--loop-pass`); text-only work takes one to three (`workflows/review-fix-loop.md`, "Exit conditions" and "Text-only branches"). Whether real builds sort cleanly was not tested.

**Claim 20.** `:1495`, steps 7 and 8 read old records through step 7's search. **Verified**, High, static. Legibility-target: cycle agent.
Scope: steps 7, 8, 9 and 10 agree on who reads what and on the `10.` line's form.

## docs/working/research-2026-12-29-spend-figures-one-meaning.md

**Claim 21.** `:28-36`, 16 agents in three folder pairs, and what each pair is. **Verified**, High, executed (E2). Legibility-target: reviewer.
Scope: pairs of 3, 9 and 4 agents match in every property. Totals have since grown to 2,197 agents and 119 marks, as expected from live logs.

**Claim 22.** `:40-48`, unchanged for agents logged once; three finished builds match a separate count. **Verified**, High, executed (E1, E6). Legibility-target: owner and reviewer.
Scope: 143 finished builds, 6 other builds and now 2,032 other agents are the same, with 0 different. Logged twice: 3 (one plain, two "at least"), 3 (all "at least") and 10. My own raw totals match to the token: 111,389,122, 123,954,709 and 37,777,398.

**Claim 23.** `:18`, what can pass unseen is named, and none of it occurs in the logs here. **Verified**, Medium, executed (E2, E8). Legibility-target: maintainer.
Scope: every `.meta.json` parses, every log has one, and no unknown nested count exists. A cancelling pair of compaction gaps cannot be ruled out by counting. The sentence speaks only of what the reviews had found, so claim 1 does not refute it.

**Claim 24.** `:54-68`, the decisions and departures, "every build that had ended ... has its line" included. **Verified**, High, executed (E3) and static. Legibility-target: owner.
Scope: at commit e7c918b7 the three ended builds had lines and the fourth was still running. The quoted report wording matches F4, F7, F8 and F9.

**Claim 25.** `:72-82`, the limits left as they are. **Verified**, High, executed (dispatch counts; `cmp` of the image copy with the old script). Legibility-target: owner.
Scope: 80 lines is about 40 runs. The busiest record has 28 dispatches (under two days) and the last three hold 6, 6 and 7. The installed image's script is identical to the old one.

**Claim 26.** `:91-97`, tests and probe. **Verified**, High, executed (E4, E5, E7). Legibility-target: reviewer.
Scope: the probe exits 3 with the quoted line and the lint exits 0. On the old script two new cases stop at `2 logs for agent root` and the third prints a plain 10.25M. All 12 pinned sentences are in the new text and none in the old. I did not open the rubric section it points to.

## Commit messages and override log

**Claim 27.** Commits e7c918b7, a6310a79 and aa748b56, and the three new rows of `docs/reviews/override-log.md`. **Verified**, High, executed (E1, E3, E7). Legibility-target: reviewer.
Scope: 143 + 6 + 2,006 = 2,155, and all 16 agents logged twice now get a figure. C6 and C7 are in the log. The "0.06 s" reads 0.08 to 0.11 s here at a load of 24, so I take it as the same order. Commit a6310a79's "every folder" wording is already settled there as Accepted-immutable and is not raised again.

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`scripts/loop-spend.py:292-294`): the comment names one way compaction gaps cancel out. A request answered twice also hides one never answered. Pre-existing, 0 of 138 in real logs, Consider-level.

### Unverifiable
- **Claim 2** (commit 956dae67): needs the drift check's output and the rubric.

**Hallucination log:** I read only the entry headlines, cut to 140 characters; no claim resembled one. Nothing to add, as no claim is Incorrect.

**State:** WT is unchanged (`git status --short` is empty), and every process I started has ended.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the code-fact-check skill, with a verdict per claim, each with evidence."
- **Answered:** all seven weighted claims in the shared brief. The docstring's sentence on unseen folders is true and complete for folders. The only plain low total I found that neither the docstring nor a comment admits is claim 1's compaction shape. No layout counted anything twice.
- **Out of scope:** code quality, whether the design is right, and earlier passes' reports. Verified claims are in the two-line form you asked for, not the skill's full seven-field block.
- **Escalate:** nothing blocks. Two optional notes for the orchestrator: claim 1's comment, and the KeyError race in claim 6's scope.
