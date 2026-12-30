Commit: a6310a79

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-spend-figures-one-meaning (WT)
**Scope:** `git diff main...HEAD`: `scripts/loop-spend.py`, `skills/dev-cycle/SKILL.md` (steps 7 to 10), both test files, the research doc, both commit messages
**Checked:** 2026-12-29 (runs between 2026-12-30T01:23Z and 01:28Z)
**Total claims checked:** 24
**Summary:** 18 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

At your request, claims that need attention come first, not in file order. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and neither Incorrect one is a fabrication, so the log needs no new entry.

**Provenance for every `executed` claim.** Working directory: WT. S = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/fc-r3`. `S/old.py` is main's script; it is the same at 01a51b2e (empty `git diff`).

| Run | Command | Exit | Started (UTC) | Output |
|---|---|---|---|---|
| E1 | `python3 -B S/layouts.py scripts/loop-spend.py S/old.py` (25 made-up layouts, L0 to L24) | 0 | 01:23:56 | `S/layouts.out` |
| E2 | `python3 -B S/logfacts.py` (facts about the real logs) | 0 | 01:23:59 | `S/logfacts.out` |
| E3 | `python3 -B S/compare.py scripts/loop-spend.py LO HI`, for 0–0.05, 0.05–0.5, 0.5–1 (old against new, every agent) | 0, 0, 0 | 01:24:47, 01:25:48 | `S/cmp-a.out`, `S/cmp-0.05.out`, `S/cmp-0.5.out` |
| E4 | `python3 -B S/real.py` (separate raw count; do the gap layouts occur) | 0 | 01:27:49 | `S/real.out` |
| E5 | `python3 -B S/rows.py` (row types other than `assistant` that carry usage) | 0 | 01:27:58 | `S/rows.out` |
| E6 | `bats test/scripts/loop-spend.bats` | 0 | 01:24:52 | `S/bats-new.out` |
| E7 | The same test file against the old script | 1 (expected) | 01:25:25 | `S/bats-old.out` |
| E8 | The step 7 search under zsh: real records, a folder with no records directory, one with it empty, made-up lines | 0 each | about 01:24 | Shown in my session only, not saved to a file; inputs in `S/shapes`, `S/norec`, `S/empty` |

---

## Claim 1: "Its docstring and the comment on compactions name what can still pass unseen."

**Location:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:18`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the two named places list the ways a plain total can be low; does not establish that any of these layouts happens in practice (none does on this machine today, E4).
**Legibility-target:** for-author

The docstring names one kind of gap, `A new count inside a known field or row type may pass unseen` (`scripts/loop-spend.py:32`). The comment names one more, `one of each in the same agent cancels out and is not seen` (`:292-293`). E1 found these others. Each printed a plain figure, exit 0:

| Layout | True raw | Printed |
|---|---|---|
| L2: two folders hold the agent, both marked finished, one log empty | not knowable | `1.00M`, plain |
| L3: the newest log is finished but holds no request; the other holds one | not knowable | `1.00M`, plain |
| L4: a folder with only `model-calls`, holding a compaction of the agent that its log does not mark | 2M | `1.00M`, plain |
| L5: as L4, but the folder also holds an unrelated agent | 2M | `1.00M`, plain |
| L7: a nested agent only in another folder, its `.meta.json` half written | 6M | `1.00M`, plain |
| L8: a nested agent only in another folder, with a log and no `.meta.json` | 6M | `1.00M`, plain |
| L9: as L7, but the `.meta.json` is readable and names no parent | 6M | `1.00M`, plain |

- **L2 and L3 are new with this change.** The old script printed `? 2 logs for agent root` for both. The check `if finished and not requests:` (`:276`) reads the sum over all folders, so another folder's requests hide the empty log. With one folder the same log prints `?`.
- **L4, L5, L7, L8 and L9 printed the same low figure in the old script.** Folders are found only by `projects.glob("*/*/subagents/agent-*")` (`:233`), so one known only through its compaction record is never opened.
- **L6, the same as L4 with the compaction marked in the log, does get its `+`.**

On the real logs (E4): 0 logs without a `.meta.json`, 0 unreadable ones, 0 folders with only `model-calls`, and 0 of 136 compaction requests naming an agent with no file in that folder. E2 found 0 empty logs.

**Evidence:** `scripts/loop-spend.py:28-33`, `:230-257`, `:260-278`, `:291-295`; `S/layouts.out`, `S/real.out`, `S/logfacts.out`

---

## Claim 2: "another session may be writing it; read_metas() refuses one of ours"

**Location:** `scripts/loop-spend.py:241`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** Medium (the behavior is certain; a narrow reading of "one of ours" would make this Mostly accurate)
**Verification mode:** executed
**Scope:** Covers an unreadable `.meta.json` found while folders are searched; does not establish how often one is caught half written.
**Legibility-target:** for-author

The handler is `except (OSError, ValueError, AttributeError): pass` (`:240-241`). The file's parent stays unknown, and its folder is listed only under the file's own agent ID (`:242-243`). `read_metas(folders)` (`:250`) then reads only folders already tied to the tree.

- **Holds:** when the half-written file sits in a folder the script opens, `load()` raises and the script prints `?` (test at `loop-spend.bats:165`, passes in E6).
- **Fails:** when a nested agent of ours is known only through that file. L7 (E1) printed `spent 1.00M weighted`, plain, where the true raw total is 6M. Nobody sees the failed read.

Precise version: "read_metas() refuses one in a folder of ours; a nested agent known only from this file is missed".

**Evidence:** `scripts/loop-spend.py:203-227`, `:230-257`; `S/layouts.out` (L7)

---

## Claim 3: "so an unknown file, top-level usage count, row type that carries usage, or parent agent ends here and not in a low number"

**Location:** `scripts/loop-spend.py:29-30`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four checks inside folders the script opens; does not establish them for a folder that nothing readable ties to the tree.
**Legibility-target:** for-author

Inside an opened folder all four hold (tests 7 to 9 in E6). L10, a nested agent's log with no record in the same folder, prints `? agent-kid.jsonl is not a file of a known agent`. The same file in another folder (L8) gives a plain 1.00M where the truth is 6M. The check loops `for folder in folders:` (`:222`), the opened ones only. Precise version: add "in a folder that holds the agent or, by its record, one it started".

**Evidence:** `scripts/loop-spend.py:218-226`; `S/layouts.out` (L8, L10), `S/bats-new.out`

---

## Claim 4: "gets one total from all their folders, each request and compaction counted once"

**Location:** `scripts/loop-spend.py:15-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers copies, continuations and copied compactions in folders with a file of the agent; does not cover a folder that holds only its compaction request (L4, L5).
**Legibility-target:** for-author

I found no layout that counts anything twice. L1 (continuation) gave 3M, L11 (copy) 1M and L15 (copied compaction) 2M, all correct. L16, copied marks with no row ID, gives a correct total with a needless `+`, the safe direction. The missing qualifier is that a folder is found by its `agent-*` files, not by its compaction record, so an unmarked compaction elsewhere is counted zero times.

**Evidence:** `scripts/loop-spend.py:141-144`, `:177-178`, `:233`; `S/layouts.out`

---

## Claim 5: "The script now opens every folder with a file of an agent in the tree or of an agent one of them started"

**Location:** commit `a6310a79`, message body; its subject ("no folder that names the agent is passed over") and `docs/working/research-2026-12-29-spend-figures-one-meaning.md:55` say much the same
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers folders tied to the tree by an agent file with a readable record; does not cover ties through a compaction record or an unreadable or missing `.meta.json`.
**Legibility-target:** for-author

L20 (a nested agent only in another folder, sound record) now gives 6M where the old script gave a plain 1M. L21 (a second folder with only the agent's log) now prints `?`. L7, L8 and L9 are folders with a file of an agent the tree started, and they stay closed. In L4 and L5 the compaction record names the agent, against the subject line. Precise version: "with a readable record".

**Evidence:** `scripts/loop-spend.py:232-249`; `S/layouts.out`

---

## Claim 6: "Every build that ended that day has its line, so the first iteration has nothing old to log."

**Location:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:58`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers builds dispatched in the record of 2026-12-29 on main; does not establish the state when this branch lands.
**Legibility-target:** for-author

It held when committed (17:15 PST): the three builds that had ended each have a `spent:` line. The day was not over. Main's record lists four more dispatched builds with no line, and one of them, `2026-12-29-text-only-review-edge-cases`, put its `handoff: ready` marker at 17:22:45 PST (commit 90b75a20). The purpose still holds, since such a build is due a line anyway. Precise version: "Every build that had ended when this was written has its line". The other half of the bullet is right: that record is the only one with a `spent:` line. (Paraphrased — no quote available because it is spread over git history and one long record.)

**Evidence:** `docs/working/cycles/cycle-2026-12-29.md:258`, `:449`, `:567`, `:612` (WT copy); main's copy, `10.` lines

---

## Claim 7: "A `+` after each total means "at least": the line then ends with what is missing"
**Location:** `scripts/loop-spend.py:21-23` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/layouts.out` (L6, L14, L17, L18), `S/bats-new.out` · **Legibility-target:** for-author
**Scope:** Covers unfinished agents and marked or unlogged compactions across folders; does not establish that every low total gets a `+` (Claim 1).

## Claim 8: "so do folders that disagree on who started an agent or do not show which log of it is newest"
**Location:** `scripts/loop-spend.py:30-31`; research doc `:54`, `:56`, `:57` · **Type:** Error-handling · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/layouts.out` (L13, L21, L22), `S/bats-new.out` · **Legibility-target:** for-author
**Scope:** Covers folders where "finished" differs; does not cover two folders both marked finished (L2 has no time check), nor a log with no record of a nested agent nothing else shows (L8).

## Claim 9: "A new count inside a known field or row type may pass unseen (one in `cache_creation`, or a new kind of `iterations` step, does not)"
**Location:** `scripts/loop-spend.py:32-33` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/layouts.out` (L23, L24), `S/bats-new.out` (test 9) · **Legibility-target:** for-author
**Scope:** Covers one case of each kind; does not establish that the list is complete (Claim 1).

## Claim 10: "an `attachment` row can repeat a nested agent's totals from its notification"
**Location:** `scripts/loop-spend.py:49-50` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/rows.out` · **Legibility-target:** for-author
**Scope:** Of the rows that are not `assistant`, only `attachment` ones carry usage (1,810 of them); does not establish that each repeats a nested agent's totals.

## Claim 11: "A mark is its row's ID, the same in a copy" and "an ID counts once in the whole tree"
**Location:** `scripts/loop-spend.py:120-121`, `:141-142` · **Type:** Invariant · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/logfacts.out`, `S/layouts.out` (L11, L15) · **Legibility-target:** for-author
**Scope:** Covers the three real copies (all request, row and mark IDs shared) and made-up ones; does not cover a copy that gives rows new IDs (none seen).

## Claim 12: "always UTC in one format, so text order is time order"
**Location:** `scripts/loop-spend.py:128` · **Type:** Invariant · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/logfacts.out` · **Legibility-target:** for-author
**Scope:** 0 times in another format over 2,186 logs; does not bind later Claude Code versions, and the script does not check it.

## Claim 13: "the newest log says; a copy ends where its source does" and "one stopped before its first request has no log"
**Location:** `scripts/loop-spend.py:265`, `:269` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/logfacts.out`, `S/layouts.out` (L11, L14), `S/bats-new.out` (tests 2, 4) · **Legibility-target:** for-author
**Scope:** Covers equal and unequal end times; does not cover rows without times after a timed one (L12 reads plain although that side went on; every real log ends on a timed row).

## Claim 14: "each side can show one the other misses; one of each in the same agent cancels out and is not seen"
**Location:** `scripts/loop-spend.py:291-293` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/layouts.out` (L17, L18, L19) · **Legibility-target:** for-author
**Scope:** Covers this pair of gaps; does not establish that it is the only unseen compaction gap (L4, L5).

## Claim 15: "In WT, this prints the runs and the `spent:` lines (none older than 2026-12-29 ...)"
**Location:** `skills/dev-cycle/SKILL.md:886-891` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** run E8, `S/shapes/docs/working/cycles/cycle-2026-12-30.md` · **Legibility-target:** for-author
**Scope:** Real records gave 4 runs and 3 `spent:` lines, all correct; an empty records folder prints nothing, a missing one prints only an `rg` error, both exit 0. The text does not say that only the last 80 lines show, that "not started" dispatches are left out, or that two `spent:` entries on one `7.` line print as one line.

## Claim 16: "Each run of a build loop gets one `spent:` line, by the first iteration that can tell it ended, whichever session ran it"
**Location:** `skills/dev-cycle/SKILL.md:886-887`, `:893-895` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** Medium (instruction text, traced by hand) · **Verification mode:** static · **Evidence:** `skills/dev-cycle/SKILL.md:869-903`, `:1610-1673` · **Legibility-target:** for-author
**Scope:** The rule reaches another session's run, a closed session's, a dropped brief and a send-back. It does not stop two sessions' iterations from logging one run at once, reach a run beyond the last 80 lines, or log a closed session's run that left no marker until a later run starts or the brief closes. Another session's live run is logged early on a drop or takeover (research doc `:71` says so).

## Claim 17: "(small: one area and at most two review passes; medium: a few files with tests; large: gate code, several areas, or all three passes)"
**Location:** `skills/dev-cycle/SKILL.md:1308-1309` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Evidence:** `workflows/review-fix-loop.md:60-87`, `workflows/pr-prep.md:159`, `:243-247` · **Legibility-target:** for-author
**Scope:** Each size can happen: code usually takes a loop pass and a confirming pass, with a third as the cap; text-only work ends after one, two or three. Does not establish that the sizes never overlap (a small unit can also be "a few files with tests").

## Claim 18: "steps 7 and 8 through step 7's **Spend** search", and steps 7, 8, 9 and 10 agree
**Location:** `skills/dev-cycle/SKILL.md:1495`, with `:895-903`, `:1309-1311`, `:1503-1523`, `:1642-1662` · **Type:** Architectural · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Evidence:** the same lines; `build-loop.sh --status` printed `done` for a closed brief · **Legibility-target:** for-author
**Scope:** Step 10's "STEM dispatched N, task ID, lock UTC LOCKTIME" is the shape the search reads, and the go, hold and "no" sentences are unchanged. A run lost before its `10.` line lands leaves no gap in the numbers, so that build's sum can be low and plain; only the research doc (`:75`) says so.

## Claim 19: "2,171 agents, 16 of them in two session folders, in three pairs of folders", the pair table, and the 117 compaction marks
**Location:** research doc `:28-36` · **Type:** Invariant · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/logfacts.out`, `S/cmp-0.5.out` · **Legibility-target:** for-author
**Scope:** 16 doubles in pairs of 3, 9 and 4 agents as described, 117 marks with IDs and none repeated, every log ending on a time. The total is now 2,181 because agents have started since; 2,171 matches the doc's own table.

## Claim 20: the before-and-after table (143, 6 and 2,006 logged once, 0 different; 3, 3 and 10 logged twice)
**Location:** research doc `:40-46` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/cmp-a.out`, `S/cmp-0.05.out`, `S/cmp-0.5.out` · **Legibility-target:** for-author
**Scope:** Both lines are the same for all 143 finished and 6 other builds and for 2,016 other agents (10 newer ones). Doubles match too: 3 finished (one plain, two "at least"), 3 other builds (all "at least"), 10 others. Covers this machine's logs only.

## Claim 21: "a separate count ... gave the same raw totals to the token"
**Location:** research doc `:48` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/real.out` · **Legibility-target:** for-author
**Scope:** My own count gives 37,777,398, 111,389,122 and 123,954,709, equal to the script's figures (the first checked to the token against its parts, the others as printed). Does not check the weights.

## Claim 22: the departures from the report, "Left as it is", and "For the dev cycle"
**Location:** research doc `:60-77`, `:86` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Evidence:** `docs/working/research-2026-12-29-post-hoc-review-four-merges.md:74-122`, `skills/dev-cycle/SKILL.md:1670-1673`, `/opt/claude-workflows/scripts/loop-spend.py` (byte-equal to the old script) · **Legibility-target:** for-author
**Scope:** Quotes of the report match, the installed script does print `?` for doubles, and `docs/dev-cycle.md` says nothing about spend figures. Does not judge whether the departures are good.

## Claim 23: the Tests section: probe exit 3, lint passes, "two of the three new cases ... stop at `2 logs for agent root`, and the third prints a plain low total", new sentences absent from the old text
**Location:** research doc `:90-91` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/bats-old.out`, `S/bats-new.out`, `S/pins.txt`, `S/oldflat.txt` · **Legibility-target:** for-author
**Scope:** Probe exit 3 with that first line, lint clean over 151 files, 10 of 10 tests pass on the new script, 3 fail on the old as described; 11 phrases from the new pins occur 0 times in the old skill. The new skill test passes. I did not run the full suite or the health check.

## Claim 24: "Over the 2,155 agents logged once on this machine both output lines are unchanged; the 16 logged twice now get a figure", and "Agents logged once: still no output line changed"
**Location:** commits `e7c918b7` and `a6310a79`, message bodies · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Evidence:** `S/cmp-a.out`, `S/cmp-0.05.out`, `S/cmp-0.5.out` · **Legibility-target:** for-author
**Scope:** 2,155 is 143 + 6 + 2,006, and all 16 doubles get a figure at HEAD. I did not run the script as it stood at `e7c918b7`.

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-29-spend-figures-one-meaning.md:18`): the docstring and comment do not name everything that passes unseen. Seven layouts give an unmarked figure; L2 and L3 (an empty log hidden by another folder's requests) printed `?` before this change. None occurs in the real logs.
- **Claim 2** (`scripts/loop-spend.py:241`): `read_metas()` does not refuse a half-written record of a nested agent known only from that file; the total is then low and plain.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`scripts/loop-spend.py:29-30`): say that these checks hold in folders the script opens.
- **Claim 4** (`scripts/loop-spend.py:15-16`): a folder that holds only the agent's compaction request is not found.
- **Claim 5** (commit `a6310a79`; research doc `:55`): "every folder" needs "with a readable record".
- **Claim 6** (research doc `:58`): "had ended when this was written"; another build ended seven minutes after the commit.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the code-fact-check skill, with a verdict per claim, each with evidence."
- **Answered:** all seven weighted claims in the shared brief. (1) Claims 3, 4, 7 to 9. (2) Claims 1, 2 and 4: seven layouts with an unmarked figure, no double count. (3) Claims 20 and 24. (4) Claim 15. (5) Claims 16 and 18. (6) Claim 17. (7) Claims 5, 6, 10 to 14 and 19 to 24.
- **Out of scope:** code quality, whether the departures are good choices, the full test suite, and the rubric's own rows (I saw none that was wrong).
- **Escalate:** whether L2 and L3 count against acceptance criterion 5 ("a figure that may be low is marked, never plain"). They are the only plain figures this change adds where the old script printed `?`. For the other five layouts, the choice is to fix them or name them in the docstring.

No repo file was changed, and no process I started is still running.
