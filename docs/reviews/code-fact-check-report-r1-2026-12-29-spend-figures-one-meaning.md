Commit: a6310a79

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-spend-figures-one-meaning (WT)
**Scope:** `git diff main...HEAD` (e7c918b7, a6310a79) and the enclosing units named in shared.md; replicate r1
**Checked:** 2026-12-29 (runs between 2026-12-30T01:16Z and 01:24Z)
**Total claims checked:** 26
**Summary:** 19 verified, 3 mostly accurate, 1 stale, 2 incorrect, 1 unverifiable

**Order.** Problem claims come first, as the brief asked, not by file path.

**Provenance for `executed` claims.** All ran with cwd = WT under `timeout`. SCR = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/fc-r1/`.

| Command | Exit | Time (UTC) | Output |
|---|---|---|---|
| `python3 -I SCR/layouts.py SCR/new.py SCR/lay` | 0 | 01:20:14 | `SCR/layouts.out` |
| `python3 -I SCR/cmp.py SCR/old.py SCR/new.py {0..3} 4` (old = `01a51b2e`) | not recorded per shard; all four printed complete tables | about 01:17-01:19 | `SCR/cmp.{0..3}.out` |
| `python3 -I SCR/facts.py {0,1} 2` | not recorded; both complete | about 01:17-01:19 | `SCR/facts.{0,1}.out` |
| `python3 -I SCR/pairs.py` | 0 | 01:20:16 | `SCR/pairs.out` |
| `python3 -I SCR/real.py` | not recorded; complete | 01:24:04 | `SCR/real.out` |
| `scripts/run-tests.sh test/scripts/loop-spend.bats` | 0 (10 ok) | before 01:24 | `SCR/bats-new.out` |
| The same bats file against the old script, in a scratch tree | 1 (3 not ok) | before 01:24 | `SCR/bats-old.out` |
| `scripts/run-tests.sh test/scripts/build-loop-orchestrator.bats` | 0 | before 01:24 | `SCR/bats-orch.out` |

- `cmp.py` memoises file reads and nothing else. The counting code is each script's own.
- The real logs keep growing, so those counts are as of the run.
- These were read from the terminal with no output file: the search command, the confine probe, the lint, the pinned-text lookup (`SCR/pins.py`) and the three-build sums.

**Hallucination log.** Read. No claim matches a logged pattern, and neither Incorrect below is a fabricated symbol or API, so there is nothing to append.

**The main question (can a plain total be low, or count twice?).**
- **Low:** yes, in made-up layouts only (Claims 1, 4 and 6). On the real logs, none of the four conditions behind layouts A to D occurs: 0 unparseable metas, 0 deep agents without a parent, 0 logs with no meta, 0 parents with no meta. Also, 0 agents sit in a folder their starter lacks (`SCR/real.out`).
- **Counted twice:** I found no layout that does this.

---

## Claim 1: "another session may be writing it; read_metas() refuses one of ours"

**Location:** `scripts/loop-spend.py:241`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers an unreadable or half-written `.meta.json` of a nested agent in a folder that holds nothing else of the tree; does not establish that this has happened in real logs (0 unparseable metas today).

`read_metas()` only sees folders that `find_tree()` has already chosen. When a child's meta cannot be parsed, its parent is lost and the file is registered under the child's own ID only:

```python
# scripts/loop-spend.py, find_tree
            except (OSError, ValueError, AttributeError):
                pass  # another session may be writing it; read_metas() refuses one of ours
        for name in {ident[1], parent if isinstance(parent, str) else ident[1]}:
            logged.setdefault(name, set()).add(path.parent)
```
(excerpt ends inside `find_tree()`; the rest was read)

If nothing else puts that child or its folder in the tree, the folder is never opened, so nothing is refused. Runs:
- **Layout A:** root finished in folder 1; child `late` in folder 2 with a half-written meta and a 1M log. Result: `spent 1.00M weighted (1.00M raw), 1 agent`, exit 0, plain. The true figure is 2M.
- **Layout A':** the same files, all in folder 1. Result: `? agent-late.meta.json is not a JSON object`.

The comment holds when the broken meta is in a folder opened for another reason, or belongs to an agent already in the tree. The bats case "a folder that holds only the agent's log…" plants such a file (`session-3/…/agent-new.meta.json`) and expects a plain total.

Accurate wording: "read_metas() refuses it in a folder that is opened; a new agent of ours alone in another folder passes unseen."

**Evidence:** `scripts/loop-spend.py:241`, `test/scripts/loop-spend.bats` (third new case), `SCR/layouts.out` (A, A')

---

## Claim 2: "The final runs are in the last section of the review rubric"

**Location:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:92`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the rubric as committed at a6310a79; does not establish what the loop will add before it ends.

The rubric's last section is `## 🟡 Must Address` (rows A1 to A4). It holds no test runs and has no section for them (paraphrased — no quote available because the claim is refuted by an absence). This looks like a forward reference. It becomes true only if the closing commit adds that section last.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-29-spend-figures-one-meaning.md`

---

## Claim 3: "The ID goes into a glob, so it may hold no wildcard or slash."

**Location:** `scripts/loop-spend.py:315`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the stated reason; does not question the argument check itself, which still works (the bats case "bad arguments…" passes).

True on main: `projects.glob(f"*/*/subagents/agent-{agent}.meta.json")`. On this branch the only two globs are constant strings:

```python
# scripts/loop-spend.py:207
        for path in folder.glob("agent-*.meta.json"):
# scripts/loop-spend.py:233
    for path in projects.glob("*/*/subagents/agent-*"):
```

The ID is now looked up in a dict (`if agent not in logged`). It reaches a path only through `folder / f"agent-{ident}.jsonl"`, after that lookup.

**Evidence:** `scripts/loop-spend.py:207`, `:233`, `:315`; `git show main:scripts/loop-spend.py`

---

## Claim 4: "an unknown file, top-level usage count, row type that carries usage, or parent agent ends here and not in a low number"

**Location:** `scripts/loop-spend.py:29` (docstring, "Exit 1")
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers unknown files and unknown parents, in opened and unopened folders; the usage-count and row-type parts rest on the passing bats case "a changed log shape prints ?".

True in every folder the script opens. False for a folder it does not open, and the docstring does not say so. Rubric row A2 names this gap and is marked fixed, but the text still has no such qualifier. Each layout below has root finished in folder 1 and the extra agent alone in folder 2:

| Layout | Extra agent in folder 2 | Extra agent in folder 1 |
|---|---|---|
| B: a log with no meta anywhere | plain 1.00M, true 2M | not run; the bats case with `agent-stray.jsonl` gives `?` |
| C: a grandchild whose starter has no meta anywhere | plain 1.00M, true at least 2M | `? agent-late was started by an agent with no .meta.json` |
| D: `spawnDepth` 2, no `parentAgentId` | plain 1.00M, true 2M | not run; the bats case gives `? … does not say which agent started it` |

Precise version: add "in a folder that holds a file of the agent or of one below it; an agent that only another folder records, and that cannot be tied to this one, passes unseen."

**Evidence:** `scripts/loop-spend.py:29`, `:233-241`; `SCR/layouts.out` (B, C, C', D)

---

## Claim 5: "so do folders that … do not show which log of it is newest" (end in `?`)

**Location:** `scripts/loop-spend.py:31`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers when the newest-log check fires; does not establish that skipping it otherwise makes a figure low.

The check runs only when the folders disagree on `finished`:

```python
# scripts/loop-spend.py, read_agent
    if len(set(copies.values())) > 1:
        if None in ends.values():
            raise Unknown(f"no times to show which log of agent-{ident} is newest")
```
(excerpt ends inside `read_agent()`; the rest was read)

- **Layouts E and F:** both folders marked finished, one or both logs with no times. Result: a plain, correct 2.00M, not `?`.
- **Layout G:** both marked finished, folder 2's log empty. Result: a plain 1.00M. In a single folder an empty finished log prints `? no assistant messages` (layout T shows this for a child).

Precise version: "folders that disagree on whether an agent finished and do not show which log is newest". The research doc's decision "It matters only when the folders disagree on 'finished'" already says this correctly.

**Evidence:** `scripts/loop-spend.py:31`, `SCR/layouts.out` (E, F, G, T)

---

## Claim 6: "The script marks a figure that may be low with a `+` … Its docstring and the comment on compactions name what can still pass unseen."

**Location:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:18`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers whether the two named places list every unmarked low figure I could build; does not claim my list is complete.

The two places name a new count inside a known field or row type, and cancelling compaction gaps. Neither names these plain low totals:
- layouts A to D (Claims 1 and 4);
- layout L: a compaction of root logged only in a folder with no file of the tree, and with no mark in root's log. Result: plain 1.00M, true 2M.

For every layout seen in real logs the sentence holds. Commit a6310a79's subject, "no folder that names the agent is passed over", is true for `agent-*` files with a readable meta. In layout L, folder 2's `calls.jsonl.record` names the agent and is passed over.

**Evidence:** `scripts/loop-spend.py:29-33`, `SCR/layouts.out` (A, B, C, D, L)

---

## Claim 26: "A dispatch that was never started uses up a run number, so step 8 leaves that build out."

**Location:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:73`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the first half (the number is used up); the second half follows if the first holds, since step 8 leaves out a build with a run that "has no line" and the search does not print a not-started line.

`scripts/build-loop.sh:2260` takes the next number from the brief: `n=$(( ${STATUS[dispatched]} + 1 ))`. Step 10 says to write "`Dispatched: N` on the brief" in the sentence about a started subagent. It does not say whether a not-started dispatch writes it too. If it does not, the next run reuses N. To settle it: a rule in step 10, or a real not-started record (none in the 2026-12-29 file).

**Evidence:** `scripts/build-loop.sh:2260`, `skills/dev-cycle/SKILL.md:934`, `:1523`

---

# Verified claims

Shortened to three lines each, as the brief asked. Confidence is High and the Legibility-target is for-author unless stated. Statements about code here are paraphrased — no quote available because of the three-line limit.

## Claim 7: one total from all folders, each request and compaction counted once
`scripts/loop-spend.py` docstring · Behavioral · Verified, executed (`SCR/layouts.out` J, K, N, O, Q; new bats cases)
Scope: covers a copy, a continuation, a chain over three folders, and a request whose answer is only in the second folder; does not cover folders the script cannot link (Claims 1, 4, 6).

## Claim 8: `+` means "at least", then what is missing
`scripts/loop-spend.py` docstring · Behavioral · Verified, executed (bats 2, 3, 5; layouts J, M)
Scope: covers unfinished agents and unlogged compactions; does not establish that every low figure gets a `+` (Claim 6).

## Claim 9: a new count inside a known field or row type may pass; one in `cache_creation` or a new `iterations` step does not
`scripts/loop-spend.py:32` · Behavioral · Verified, static (`usage_parts()` tests only top-level keys; the two exceptions are pinned by passing bats shapes)
Scope: covers the usage checks; does not show that such a count exists.

## Claim 10: an `attachment` row can repeat a nested agent's totals
`scripts/loop-spend.py`, `KNOWN_ROWS` comment · Behavioral · Verified, executed (`SCR/facts.*.out`: 1,806 non-assistant rows mention `usage`, all of them `attachment`)
Scope: covers which row type carries it; I did not match those totals to a given notification.

## Claim 11: one gap of each kind in the same agent cancels out and is not seen
`scripts/loop-spend.py`, comment in `spend()` · Behavioral · Verified, executed (layout P: plain 3.00M with one compaction unlogged)
Scope: covers the made-up case; not looked for in real logs.

## Claim 12: the other new comments and docstrings (`read_log`, `read_compactions`, `read_metas`, `read_agent`, the `while more` loop, "always UTC in one format")
`scripts/loop-spend.py` · Behavioral · Verified, static, plus `SCR/facts.*.out` (305,384 row times, none in another format)
Scope: covers each unit read whole; excludes the comments in Claims 1 and 3.

## Claim 13: 2,171 agents, 16 in two folders, in three pairs of 3, 9 and 4, as the table describes them
Research doc `:28` and table · Configuration · Verified, executed (`SCR/pairs.out`; 2,179 agents now, the same 16 and the same pairs)
Scope: covers row counts, marks, `finished`, shared request IDs and newest side; the total grows with time.

## Claim 14: all 117 marks have a row ID, none repeats within a log, and every log's last row has a time
Research doc, "What the logs on this machine show" · Invariant · Verified, executed (`SCR/facts.*.out`: 58 + 59 marks, 2,185 logs)
Scope: covers today's logs only.

## Claim 15: output unchanged for agents logged once; the 16 logged twice now get a figure
Research doc table and both commit messages · Behavioral · Verified, executed (`SCR/cmp.*.out`: finished builds 143 same and 3 twice (1 plain, 2 at least); other builds 6 and 3 (all at least); other agents 2,014 and 10; 0 different)
Scope: covers both output lines in full; "other agents" was 2,006 when written, and 143 + 6 + 2,006 = 2,155 matches the commit message.

## Claim 16: a separate count gives the same raw totals for the three finished builds logged twice
Research doc, "Before and after" · Behavioral · Verified, executed (my own counter: 111,389,122, 123,954,709 and 37,777,398, each equal to the sum of the script's parts)
Scope: covers raw totals; weighted totals were not counted separately.

## Claim 17: the new tests fail on the old script and text as described
Research doc, Tests · Behavioral · Verified, executed (`SCR/bats-old.out`: two stop at `2 logs for agent root`, the third prints a plain 10.25M; 11 pinned phrases, all absent on main and present at HEAD)
Scope: covers the three new loop-spend cases and the changed orchestrator pins; I did not run the orchestrator suite on the old text.

## Claim 18: the confine probe exits 3 with the quoted line; the hermeticity lint passes
Research doc, Tests · Configuration · Verified, executed (probe exit 3, same first line; lint exit 0, 151 files)
Scope: covers these two commands; the full fast and slow sets were not run.

## Claim 19: the step 7 search "prints the runs and the `spent:` lines (none older than 2026-12-29…)"
`skills/dev-cycle/SKILL.md:887` · Behavioral · Verified, executed (WT's records: 4 runs with lock times and 3 `spent:` lines, nothing older; no record before 2026-12-29 has a `spent:` line)
Scope: does not cover not-started dispatches, which it never prints, or lines beyond the last 80. With no records folder it prints nothing on stdout, one `rg` IO error on stderr, and exits 0.

## Claim 20: "A `spent:` line with no run number is run 1's"
`skills/dev-cycle/SKILL.md:893` · Invariant · Verified, executed (all three old-form lines belong to builds whose only run is `dispatched 1`)
Scope: covers the records on main today.

## Claim 21: one line per run whichever session ran it; steps 7, 8 and 9 agree
`skills/dev-cycle/SKILL.md:886-901`, `:1310`, `:1495` · Architectural · Verified, static, Medium confidence
Scope: covers another session's run, a closed or dropped brief, and a send-back. A closed session's run with no marker waits for a later run or the brief's closing. A run taken over while still running is logged then, as the research doc says. The text does not say whether a `+` on an `ended DATE` line, which the sum leaves out, still marks `Spent today`.

## Claim 22: each size can happen under the review rules; "code (two at least)", "text-only (one to three)"
`skills/dev-cycle/SKILL.md`, step 8; research doc `:66` · Reference · Verified, static (`workflows/pr-prep.md:159`: the first pass "carries `--loop-pass` like every pass but the confirming one"; `workflows/review-fix-loop.md:63`: only a confirming pass ends the loop; `:82-83`: text-only ends after one, two or three)
Scope: covers whether each size can occur; does not say which applies when a medium build takes three passes ("large" also lists that).

## Claim 23: "Every build that ended that day has its line, so the first iteration has nothing old to log"
Research doc `:58` · Behavioral · Verified, executed, Medium confidence (main's record: three builds ended, three lines; `memory-review-large-diff` still had 3 agents not marked finished)
Scope: covers builds dispatched in that day's record; earlier dispatches are outside the search by design.

## Claim 24: the installed script still prints `?` for an agent in two folders
Research doc, "Left as it is" · Configuration · Verified, executed (`/opt/claude-workflows/scripts/loop-spend.py` is identical to main's; main's gives `?` on all 16)
Scope: covers the image installed here now.

## Claim 25: the quotes from the review report, the three F7 points taken, and "`docs/dev-cycle.md` says nothing about spend figures"
Research doc, "Departures" and "For the dev cycle" · Reference · Verified, static (F7, F8 and F9 text matched in the report; `docs/dev-cycle.md:42` mentions only that loops spend quota)
Scope: covers wording and presence; does not judge the reasons for departing.

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`scripts/loop-spend.py:241`): `read_metas()` does not refuse a new nested agent whose broken meta is alone in another folder; the total is plain and low.
- **Claim 2** (`docs/working/research-2026-12-29-spend-figures-one-meaning.md:92`): the rubric has no section with the final runs yet; add it or drop the line.

### Stale
- **Claim 3** (`scripts/loop-spend.py:315`): the ID no longer goes into a glob.

### Mostly Accurate
- **Claim 4** (`scripts/loop-spend.py:29`): true only in folders the script opens; say so.
- **Claim 5** (`scripts/loop-spend.py:31`): the newest-log check fires only when folders disagree on "finished".
- **Claim 6** (`docs/working/research-2026-12-29-spend-figures-one-meaning.md:18`): the named places do not list the unlinked-folder cases.

### Unverifiable
- **Claim 26** (`docs/working/research-2026-12-29-spend-figures-one-meaning.md:73`): step 10 does not say whether a not-started dispatch writes `Dispatched: N`.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the code-fact-check skill, with a verdict per claim, each with evidence."
- **Answered:** all seven weighted claims in shared.md. Output for agents logged once is unchanged, and no layout counts twice. Plain low totals exist only in made-up layouts where another folder's agent cannot be tied to the tree.
- **Out of scope:** code quality, whether to handle those layouts, the full test gate, and the rubric's own rows (beyond noting that A2's fix leaves Claim 4's gap).
- **Escalate:** nothing for the owner. For the orchestrator: decide whether layouts A to D need code (for example, `?` or `+` when a meta anywhere cannot be read) or only accurate wording. No repo file was edited, and no process of mine is still running.
