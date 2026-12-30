Commit: a6310a79

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-spend-figures-one-meaning (WT)
**Scope:** `git diff main...HEAD` on fix/spend-figures-one-meaning, plus the enclosing units (all of `scripts/loop-spend.py`; dev-cycle SKILL.md step 7 Spend, step 8 "The owner's go", step 9 record paragraph, step 10)
**Checked:** 2026-12-30, 01:16-01:21 UTC
**Total claims checked:** 23
**Summary:** 19 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Claims needing attention come first, as briefed, so order is not by file.

Provenance for every `executed` claim. cwd is WT unless stated. S = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/fc-r2`.

| Run | Command | Exit | Started (UTC) | Output |
|---|---|---|---|---|
| E1 | `timeout 100 python3 $S/layouts.py` (made-up folders, real script as a subprocess) | 0 | 01:18:04 | `$S/logs/layouts.txt` |
| E2 | `timeout 400 python3 $S/compare.py` (old script vs new, every logged agent) | 0 | 01:18:06 | `$S/logs/compare.txt` |
| E3 | `bats test/scripts/loop-spend.bats`, then `bats -f 'logs each run of a build once\|starts no build loop before' test/scripts/build-loop-orchestrator.bats` | 0, 0 | 01:19:05 | `$S/logs/bats.txt` |
| E4 | `timeout 110 python3 $S/pairs.py` (the folder pairs, and my own raw totals) | 0 | about 01:20 | `$S/logs/pairs.txt` |
| E5 | `timeout 200 bats $S/oldrun/test/scripts/loop-spend.bats` (new tests, old script) | 1, as expected | about 01:20 | `$S/logs/bats-old.txt` |
| E6 | `timeout 110 python3 $S/rowkinds.py` | 0 | about 01:21 | `$S/logs/rowkinds.txt` |
| E7 | The step 7 search as written, on WT, on main, and in `$S/empty` | 0 | about 01:19 | Terminal only, no captured file |

The logs are live: figures are as of 01:18-01:21 UTC. E2 calls each script's own `spend()`, but caches parsed logs and merges them by the same per-part maximum.

---

## Claim 1: "another session may be writing it; read_metas() refuses one of ours"

**Location:** `scripts/loop-spend.py:241`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers an unreadable `.meta.json` of a nested agent in a folder that no other file ties to the tree; does not establish that this has happened in real logs (none seen).

`read_metas()` only sees folders that `find_tree()` chose. When a record cannot be read, its parent is dropped and the file is filed under its own agent ID only:

```python
# scripts/loop-spend.py:238-243
            try:
                parent = json.loads(path.read_text(encoding="utf-8")).get("parentAgentId")
            except (OSError, ValueError, AttributeError):
                pass  # another session may be writing it; read_metas() refuses one of ours
        for name in {ident[1], parent if isinstance(parent, str) else ident[1]}:
            logged.setdefault(name, set()).add(path.parent)
```
(excerpt ends :243; enclosing `find_tree()` continues to :257, read)

If that nested agent is one of ours and nothing else points at its folder, the folder never enters `folders`, so `read_metas(folders)` (:250) never opens the record. The result is a plain total that is low.

Observed in E1, root 1M in session 1 and a nested agent of 2M in session 2, true total 3M:

| Session 2 holds the nested agent's log and | Printed |
|---|---|
| a full record | `spent 3.00M weighted (3.00M raw), 2 agents` |
| a half-written record | `spent 1.00M weighted (1.00M raw), 1 agent`, exit 0 |
| no record | the same plain 1.00M |
| a record whose `parentAgentId` is a list | the same plain 1.00M |
| the half-written record, but in session 1 | `? agent-k.meta.json is not a JSON object` |

The comment holds only for the last row, or when another file brings the folder in. The new test accepts the passed-over case for a record with no log: `loop-spend.bats`, "a folder that holds only the agent's log, or only an agent it started, is not passed over", plants `{"half` as `session-3/subagents/agent-new.meta.json` and expects a plain total.

Precise version: "read_metas() refuses one in a folder we open; one alone in another folder passes unseen."

**Evidence:** `scripts/loop-spend.py:230-257`, `scripts/loop-spend.py:203-227`, `$S/logs/layouts.txt`

---

## Claim 2: "gets one total from all their folders" and "an unknown file, top-level usage count, row type that carries usage, or parent agent ends here and not in a low number ... A new count inside a known field or row type may pass unseen"

**Location:** `scripts/loop-spend.py:15-16`, `scripts/loop-spend.py:28-33`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each named shape in an opened folder, and the listed exceptions; does not establish that the "may pass unseen" list is complete, and it is not.

All named shapes in an opened folder behave as stated in E1. A new row type with usage, a new top-level count, a new `cache_creation` key, a new `iterations` kind, an unknown file and differing starters each print `?`. A count inside `server_tool_use` or in a `system` row passes plain, as documented.

The missing qualifier is that these checks cover only folders the script opens. Three made-up shapes give a plain low total that the docstring does not name:

- The unreadable or missing nested record of claim 1.
- A second folder with only `model-calls/` and no agent file. It printed plain 1.00M where 2M was logged, when the agent's log has no mark for that compaction. With a mark, it correctly prints `+`. The glob is `projects.glob("*/*/subagents/agent-*")` (:233), so such a folder is never found.
- A nested agent whose own parent is recorded nowhere, in a folder of its own. It printed plain 1.00M. Whether it belongs to the tree cannot be known from the logs.

None of these was found in the real logs.

Precise version: add "in a folder that has a readable record tying it to the agent", or list the unlinked folder among what may pass unseen.

**Evidence:** `scripts/loop-spend.py:15-33`, `scripts/loop-spend.py:230-257`, `$S/logs/layouts.txt`

---

## Claim 3: "The script follows those too, one that no other folder records included; otherwise a total could be low with no mark."

**Location:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:55`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers nested agents with a readable `.meta.json`, chains over three folders included; does not cover an unreadable or absent one.

With readable records it holds: E1's "s2 only nested, full meta", "s2 grandchild, child in s1" and "chain over three folders" gave 3.00M, 4.00M and 4.00M, all correct. Without one, the "low with no mark" outcome the sentence says is avoided still occurs (claim 1).

Precise version: "one that no other folder records included, when its `.meta.json` can be read". The following "Not seen in real logs" agrees with E2: all 16 agents in two folders have a record in both.

**Evidence:** `scripts/loop-spend.py:237-243`, `$S/logs/layouts.txt`, `$S/logs/compare.txt`

---

## Claim 4: "no folder that names the agent is passed over" / "The script now opens every folder with a file of an agent in the tree or of an agent one of them started"

**Location:** commit message of a6310a79 (subject and first body paragraph)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the folder search with readable records, and the two `?` cases the message names; does not cover a started agent whose record is unreadable or absent.

The subject holds for the asked-for agent's own files: a second folder with only its log prints `? agent-root.jsonl is not a file of a known agent`. "Or of an agent one of them started" fails for claim 1's shapes: that folder has a file of a started agent and is not opened.

The rest is right in E1: a log with no record prints `?`, and an unfinished record with no log beside a finished one prints `? no times to show which log of agent-root is newest`. The search does print lock times (E7).

This is a commit message, so the correction can only go in a later message or in the research doc.

**Evidence:** `scripts/loop-spend.py:230-257`, `scripts/loop-spend.py:260-278`, `$S/logs/layouts.txt`

---

# Verified claims

Compressed to three lines each, as briefed. Confidence is High unless stated. Line references are in the first line of each.

## Claim 5: each request and compaction counted once across folders
`scripts/loop-spend.py:15-16`, `:120-121`, `:141-144`, `:177`. **Verified**, Behavioral, executed (E1, E3, E4). Legibility-target: for-author.
Scope: copies with the same IDs, a request in one folder with its answer in another, and continuations. A copied mark with no `uuid` gives a false `+`, the safe side; all 117 real marks have one.

## Claim 6: `+` means "at least", for an unfinished agent or an unlogged compaction
`scripts/loop-spend.py:21-23`. **Verified**, Behavioral, executed (E1, E3). Legibility-target: for-author.
Scope: both causes, over one or two folders. Does not establish that every low total gets a `+` (claims 1, 2, 7).

## Claim 7: "one of each in the same agent cancels out and is not seen"
`scripts/loop-spend.py:291-293`. **Verified**, Behavioral, executed (E1); a gap in a different agent still prints `+`. Legibility-target: for-author.
Scope: one marked-unlogged plus one logged-unmarked. A second route is not named: two answers to one request hide one aborted request (plain 3.00M). Hypothetical: all 136 real requests have exactly one answer (E4).

## Claim 8: newest log decides "finished"; "a copy ends where its source does"
`scripts/loop-spend.py:269-275`, research doc `:54`. **Verified**, Behavioral, executed (E1, E4: the 3 copies tie, the 4 continuations end latest on the finished side). Legibility-target: for-author.
Scope: folders that disagree on "finished". When all say finished, times are not compared.

## Claim 9: row times are "always UTC in one format, so text order is time order"
`scripts/loop-spend.py:128`, research doc `:36`. **Verified**, Invariant, executed (E2: 0 odd formats and 0 last rows without a time in 2,185 logs). Legibility-target: for-author.
Scope: logs on this machine now; not future Claude Code versions.

## Claim 10: KNOWN_ROWS comment, an `attachment` row can repeat a nested agent's totals
`scripts/loop-spend.py:49-50`. **Verified**, Behavioral, executed (E6: all 1,806 non-assistant rows with a `usage` key are `attachment` rows of kind `queued_command`; none is a `user` row). Legibility-target: for-author.
Scope: which row type carries it. I did not match each repeated total to its agent's log.

## Claim 11: "0 logs", bad-argument and exit-code text
`scripts/loop-spend.py:18`, `:28`, `:33`, `:244-245`, `:315-318`. **Verified**, Behavioral, executed (E1: `a/b` exits 2; E3 tests 8 and 10). Legibility-target: for-author.
Scope: exit 0, 1 and 2 as documented; OSError text shows a file name only.

## Claim 12: output unchanged for an agent logged once
Research doc `:38-46`, commit e7c918b7 ("2,155 agents"). **Verified**, Behavioral, executed (E2: finished builds 143 of 143 same, other builds 6 of 6, other agents 2,014 of 2,014, none different). Legibility-target: for-author.
Scope: both lines in full. The doc's 2,006 is now 2,014 because 8 newer agents were logged. Main's script is byte-identical to 01a51b2e's.

## Claim 13: agents logged twice now get a figure (3 finished builds, one plain and two "at least"; 3 other builds, all "at least"; 10 others)
Research doc `:42-46`, commit e7c918b7. **Verified**, Behavioral, executed (E2: exactly these counts, 16 in all; the old script printed `? 2 logs` for each). Legibility-target: for-author.
Scope: this machine's 16 agents.

## Claim 14: a separate count gave the same raw totals for the three finished builds
Research doc `:48`. **Verified**, Behavioral, executed (E4, my own counter: 111,389,122, 123,954,709 and 37,777,398, each equal to the script's parts summed). Legibility-target: for-author.
Scope: raw totals and agent counts (16, 14, 11). I did not see the author's own loop.

## Claim 15: the three pairs of folders, and the 117 marks
Research doc `:28-36`. **Verified**, Behavioral, executed (E2, E4: pairs of 3, 9 and 4; same row and mark IDs in the copy; no logs on one side; no request in common; 117 marks, none without an ID or repeated). Legibility-target: for-author.
Scope: the total of 2,171 is the author's snapshot (2,155 + 16); it is 2,179 now.

## Claim 16: the search "prints the runs and the `spent:` lines (none older than 2026-12-29 ...)"
`skills/dev-cycle/SKILL.md:886-891`. **Verified**, Behavioral, executed (E7: WT 4 runs and 3 `spent:` lines, main 7 and 3, matching every dispatch in the record; E3 runs it on made-up records). Legibility-target: for-author.
Scope: with no records folder it prints only an `rg` IO error and exits 0. Two builds on one `7.` line come out as one output line, both readable. A "not started" dispatch is not printed. It keeps the last 80 lines.

## Claim 17: 2026-12-29 is the first record with a `spent:` line, and old lines carry no run number
SKILL.md `:887`, `:893`, research doc `:58`. **Verified**, Reference, static (a search of all records; all three lines are for runs dispatched as 1). Legibility-target: for-author.
Scope: "every build that ended that day has its line" holds for the three collected builds. `2026-12-29-memory-review-large-diff` has none and its record is not marked finished, so I read it as still running.

## Claim 18: when a run "has ended", and that each run is logged once
SKILL.md `:886`, `:893-896`, research doc `:63`. **Verified**, Behavioral, static, Medium confidence. Legibility-target: for-author.
Scope: another session's, a closed session's, a dropped and a sent-back run each meet a condition, and step 10's `10.` line supplies the lock time. Not covered: a closed session's run with no marker, on a brief that stays open and never runs again (at the cap and kept, say), meets none and gets no line; two sessions iterating at once could both log one; a build logged while still running keeps its `+` (research doc `:71` says so, the skill does not).

## Claim 19: steps 7, 8, 9 and 10 agree
SKILL.md `:886-903`, `:1307-1311`, `:1492-1497`, `:1523`, `:1656`. **Verified**, Architectural, static. Legibility-target: for-author.
Scope: the run number, the `, task ID, lock UTC` form, and the list of who may read old records. One open reading: "a day before this record's" uses the record's local date, while the lock and end times are UTC, and the text does not say which day counts.

## Claim 20: the size definitions can each happen under the review rules
SKILL.md `:1307-1308`, research doc `:66`. **Verified**, Behavioral, static (code: a loop pass, then a confirming pass, capped at three, `workflows/pr-prep.md:159`, `:243-255`; text-only: one clean pass can end it, usually two, sometimes three, `workflows/review-fix-loop.md:79-87`). Legibility-target: for-author.
Scope: each size is reachable. The sizes can overlap: a few files with tests in one area after two passes fits small and medium.

## Claim 21: the new tests fail on the old script and text
Research doc `:91`. **Verified**, Behavioral, executed (E5: tests 4 and 5 stop at `2 logs for agent root`, test 6 prints a plain 10.25M; none of the new pinned sentences is in main's skill text). Legibility-target: for-author.
Scope: old script and old wording. I did not run the new orchestrator test against the old skill file.

## Claim 22: `confine-tests.sh --probe` exits 3 with the quoted line; the hermeticity lint passes
Research doc `:90`. **Verified**, Behavioral, executed (exit 3, same first line; lint exit 0, 151 files; output seen in the terminal, not captured to a file). Legibility-target: for-author.
Scope: this container. I did not run the full test suite or the health check.

## Claim 23: `docs/dev-cycle.md` says nothing about spend figures; the research doc's account of the old behaviour and of the report's F4, F7, F8 and F9 wording
Research doc `:12-14`, `:62-67`, `:86`. **Verified**, Reference, static. Legibility-target: for-author.
Scope: `docs/dev-cycle.md:42` says loops spend the owner's quota, but names no figure. The departures match the report's text at `docs/working/research-2026-12-29-post-hoc-review-four-merges.md:74-117`.

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`scripts/loop-spend.py:241`): `read_metas()` does not refuse an unreadable record of a nested agent that sits alone in another folder. The total comes out plain and low. Either handle that case or say it passes unseen.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`scripts/loop-spend.py:15-33`): the docstring's checks hold only in folders the script opens, and unlinked folders are missing from "may pass unseen".
- **Claim 3** (`docs/working/research-2026-12-29-spend-figures-one-meaning.md:55`): add "when its `.meta.json` can be read".
- **Claim 4** (commit a6310a79): "every folder ... of an agent one of them started" has the same exception.

### Unverifiable
- None.

All four share one cause, the unlinked folder. No real log on this machine shows it. No entry is due in `docs/reviews/hallucination-patterns.md`: claim 1 is a wrong scope, not a made-up symbol, and no logged pattern matched. I found no wrong claim in the review rubric's own rows, though its A2 row ("its list of what passes unseen is short", marked Fixed) is only partly met, per claim 2.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the code-fact-check skill, with a verdict per claim, each with evidence."
- **Answered:** all seven weighted claims in the shared brief. The figures, the before-and-after comparison, the search and the size definitions hold. "A figure that may be low is marked, never plain" does not hold for the layouts in claims 1 and 2, nor for the two-answers case in claim 7.
- **Out of scope:** code quality, whether to fix or only document the unlinked-folder case, the full test suite and the health check.
- **Escalate:** whether claim 1 needs a code change (print `?` when a record outside the opened folders cannot be read) or only corrected wording. A change to `?` could make the script refuse whenever another session is part-way through writing a record, which the present code deliberately avoids.

No file in WT was changed, and no process I started is still running. My scripts and logs are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/fc-r2/`.
