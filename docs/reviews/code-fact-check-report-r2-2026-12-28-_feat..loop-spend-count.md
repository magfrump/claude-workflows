# Code Fact-Check Report

Commit: 428b7668

**Repository:** /workspace/.worktrees/wt-loop-spend-count (claude-workflows)
**Scope:** `git diff main...HEAD` on `feat/loop-spend-count`, plus its commit message
**Checked:** 2026-12-28
**Total claims checked:** 23
**Summary:** 15 verified, 4 mostly accurate, 0 stale, 2 incorrect, 2 unverifiable

Captured output for every executed claim is in `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` ("the log file" below), one `===` section per run, with the source of the main scripts. Scratch scripts ran in `/tmp/claude-1000/s/428213306903/scratchpad/code-fact-check-report-r2` ("SCRATCH") on 2026-12-28 between 19:51 and 19:58 -08:00. They read usage fields, IDs, metadata keys and counts only. The transcripts under `~/.claude/projects` are live and grow, so counts are as of that window. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and neither Incorrect verdict is a fabricated symbol, so nothing was added there.

---

## Claim 1: "a real loop of 15 agents (9.09M weighted, 26.48M raw), and the 16-agent review unit of the roadmap item (7.70M weighted, 24.05M raw, the figures the item gives)"

**Location:** commit message of `428b7668`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both pairs of totals and both agent counts, recounted without importing the script; does not establish that 9.09M is complete (the script prints it as `9.09M+`, a mark the commit message leaves out).

The recount gave `15 agents raw 26476150 weighted 9093877.2` for the tree of `ad782943a64d7d163`, and `16 agents raw 24048897 weighted 7704025.15` for the depth-1 agents of session `6b0f3725` started before 19:00 local time. The script itself prints `spent 9.09M+ weighted (26.48M+ raw), 15 agents; at least: 1 compaction not counted`. The roadmap item gives "24.0M raw and 7.7M weighted" (`docs/roadmap.md:102`).

Run: `timeout 100 python3 recount.py`, cwd SCRATCH, exit 0, 19:51:50; `timeout 60 scripts/loop-spend.py ad782943a64d7d163`, cwd the worktree, exit 0, 19:55:53.

**Evidence:** `docs/roadmap.md:102`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `recount`, `loop-spend.py`)

---

## Claim 2: "a nested agent's `.meta.json` names its parent (`parentAgentId`) in all 1,828 cases on this machine, so no `toolUseId` match is needed"

**Location:** `docs/roadmap.md:104`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every `.meta.json` with `spawnDepth` above 1 on this machine, and that each named parent has files in the same folder; does not establish the same for other Claude Code versions.

The survey printed `nested 1828` and `('nested parent str', True) 1828`, and found no nested agent whose parent's files are missing from its folder.

Run: `timeout 500 python3 survey.py`, cwd SCRATCH, exit 0, 19:51:39.

**Evidence:** `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `survey`)

---

## Claim 3: "A context compaction's own request has no usage in the log, so a loop with one reads `N+`, at least."

**Location:** `docs/roadmap.md:104`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers compaction requests on this machine and what the script prints for loops that made one; does not establish that every Claude Code version writes the extra file, or that all such calls can be linked to an agent.

Two parts fail.

1. Claude Code does log that usage, in another file of the same folder: `SESSION/subagents/model-calls/calls.jsonl.record`. Fourteen sessions here have one. Together they hold 130 `compact` calls, 125 with a full `usage` object, median 77,604 weighted tokens. Each call's `sent.from.runs[]` carries an `agentId`. For 92 of the 130 it names an agent in the folder, and message UUIDs confirm the same agent every time. Of the 79 compaction boundaries in those sessions, 77 are in an agent with a linked record. The other 35 boundaries are in sessions with no such file, where the claim holds. The agent's own `agent-ID.jsonl` never holds this usage.
2. A loop can have such a call and still print no `+`. The script counts only `compact_boundary` lines (`scripts/loop-spend.py:94-95`, quoted):

```python
            if row.get("type") == "system" and row.get("subtype") == "compact_boundary":
                compactions += 1
```

(excerpt ends :95; enclosing `read_log()` continues to :108, read)

Some compaction calls have no boundary line after them. Four real depth-1 trees contain one and print a full, unmarked total:

| Agent | Printed | Logged but not counted (weighted) |
|---|---|---|
| `af5a07cd7d595653f` | 4.16M | 64,825 |
| `ac9474f21c5019c97` | 4.54M | 61,827 |
| `a271a47084ee054a6` | 4.64M | 78,358 |
| `ace694fac8eb4f437` | 3.09M | 60,846 |

The amount is small, 1.4% to 2.0% of each total. The precise version: a compaction's usage is not in the agent's own log, newer sessions keep it in `model-calls/calls.jsonl.record`, and the script does not read that file.

Run: `python3 s6.py` and `python3 s8.py` under `timeout 400`, cwd SCRATCH, both exit 0, 19:53 to 19:55.

**Evidence:** `scripts/loop-spend.py:88-108`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `s6`, `s8`)

---

## Claim 4: "The line has figures only once an image carries the script."

**Location:** `docs/roadmap.md:104`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers how scripts reach `/opt/claude-workflows/scripts/` and that this container's image has no `loop-spend.py`; does not establish a successful image build with this branch.

The installer stages the whole `scripts` directory: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`). The image takes it with `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:477`) and makes `*.py` executable, `-exec chmod 0555` (`devcontainer-config/Dockerfile:497`). `loop-spend.py` is not in the installed payload now (paraphrased — no quote available because the claim covers the absence of a file).

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/Dockerfile:477-497`

---

## Claim 5: "A task notification's own figure is the size of the agent's last context and leaves out the agents it started."

**Location:** `scripts/loop-spend.py:4-6` (also the commit message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 281 depth-1 agents with both a notification and a log; does not establish how Claude Code computes the figure.

The last request's four counts divided by the notification's figure is 1.00 at the 10th, 50th and 90th percentiles (range 0.83 to 1.16). A figure equal to the agent's own last context leaves no room for its sub-agents' tokens.

Run: `timeout 500 python3 s9.py`, cwd SCRATCH, exit 0, about 19:54.

**Evidence:** `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `s9`)

---

## Claim 6: "Read-only; prints counts, never message text."

**Location:** `scripts/loop-spend.py:6`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every output path, the `?` lines included; does not establish that no log-derived string is printed (an unknown usage key's name, one undecodable byte's value, and file names and paths can be).

The script opens files only for reading: `with open(path, encoding="utf-8") as lines:` (`scripts/loop-spend.py:91`) and `path.read_text(encoding="utf-8")` (`scripts/loop-spend.py:121`). A line that is not JSON gives a fixed text with the file name, `raise Unknown(f"{what} is not a JSON object")` (`scripts/loop-spend.py:84`). The only log string echoed is a usage key's name: `raise Unknown(f"unknown token count {sorted(new)[0]!r}")` (`scripts/loop-spend.py:61`). With "SECRET" planted in message content, a bad line and an undecodable line, none was printed.

Run: `bash probe.sh`, cwd SCRATCH, exit 0, 19:55:17.

**Evidence:** `scripts/loop-spend.py:55-85`, `scripts/loop-spend.py:165-179`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `probe`)

---

## Claim 7: "AGENT_ID        (the task ID the Agent call returned)"

**Location:** `scripts/loop-spend.py:8` (also `skills/dev-cycle/SKILL.md:887`, "the `10.` line's task ID")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers task IDs in agent notifications on this machine and the `10.` line's format; does not establish that an ID always resolves (12 of 301 depth-1 IDs exist in two session folders and print `? 2 logs for agent`).

All 2,075 task IDs whose notification carries a subagent token figure are agent IDs with a `.meta.json`. The `10.` line records it: "STEM dispatched N, task ID, lock UTC LOCKTIME" (`skills/dev-cycle/SKILL.md:1513`).

Run: `timeout 200 python3 s10.py` (exit 0) and `timeout 550 python3 s7.py` (exit 0, 19:53:31), cwd SCRATCH.

**Evidence:** `skills/dev-cycle/SKILL.md:1513`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `s7`, `s10`)

---

## Claim 8: "A `+` after each total means "at least": the line then ends with what is missing, an agent not marked finished, or a context compaction (the log holds no usage for the request that wrote the summary)."

**Location:** `scripts/loop-spend.py:17-19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the script prints with a `+`, and the agent's own log; does not establish that a total without a `+` is complete (Claim 10).

The `+` and its reasons match the code: `least = "+" if missing else ""` (`scripts/loop-spend.py:157`). "The log" is right for `agent-ID.jsonl`, the file the docstring has just named. It needs the qualifier that Claude Code's logs do hold that usage in newer sessions, in `subagents/model-calls/calls.jsonl.record`, which the script does not read (Claim 3).

Run: as Claims 1 and 3.

**Evidence:** `scripts/loop-spend.py:88-108`, `scripts/loop-spend.py:150-162`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `s6`, `s8`)

---

## Claim 9: "Weighted counts each part at its list-price ratio to fresh input (WEIGHTS), the scale of docs/working/research-2026-11-11-cycle-token-cost.md but with one-hour cache writes at 2."

**Location:** `scripts/loop-spend.py:20-22`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the constants against the research doc and the one stated difference; does not establish that the ratios match today's published prices (no network, and the doc marks them assumed).

The doc says "cache read 0.1, cache write 1.25, output 5" (`docs/working/research-2026-11-11-cycle-token-cost.md:22-23`) and that it counts both write kinds together at 1.25 (`:219-221`). The script has `WEIGHTS = {"input": 1, "cache write 5m": 1.25, "cache write 1h": 2, "cache read": 0.1, "output": 5}` (`scripts/loop-spend.py:35-36`, line break removed). Both units in Claim 1 have no one-hour writes, so the difference does not affect those figures.

**Evidence:** `scripts/loop-spend.py:35-36`, `docs/working/research-2026-11-11-cycle-token-cost.md:20-25`, `docs/working/research-2026-11-11-cycle-token-cost.md:219-221`

---

## Claim 10: "anything unknown that could hide tokens ends here, never in a low number"

**Location:** `scripts/loop-spend.py:24-26`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers shapes the script passes over in silence, one of them in real logs; does not dispute the shapes it does check (Claim 22), nor establish that this list is complete.

Each case below exits 0 with no `?` and no `+`:

- **Real data.** The `model-calls/` folder beside the agent logs holds usage and is never looked at, because the script globs only `agent-*.meta.json` and `agent-*.jsonl` (`scripts/loop-spend.py:119`, `:127`). Four real trees print an unmarked low total for this reason (table in Claim 3).
- **Fixture:** a nested agent whose `parentAgentId` names an agent with no files. The check asks only that the parent is a string: `if type(depth) is not int or (depth > 1 and not isinstance(parent, str)):` (`scripts/loop-spend.py:124`). Not seen in real logs.
- **Fixture:** a line of an unknown row type that carries usage, in a log that also has normal lines. `if row.get("type") != "assistant": continue` (`scripts/loop-spend.py:96-97`, line break removed). Not seen in real logs.
- **Fixture:** an unknown usage key that does not end in `_tokens`: `new = {k for k in usage if k.endswith("_tokens")} - KNOWN` (`scripts/loop-spend.py:59`). Not seen in real logs.

A smaller mismatch with "Exit 1, one line `? REASON`": a `parentAgentId` that is a list on a depth-1 agent raises an uncaught `TypeError`, so a traceback is printed, with no `?` line (exit code still 1).

The precise version: the listed unknown shapes end in `?`; others can still be missed.

Run: `bash probe.sh` (exit 0, 19:55:17) and `timeout 400 python3 s8.py` (exit 0), cwd SCRATCH.

**Evidence:** `scripts/loop-spend.py:55-162`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `probe`, `s8`)

---

## Claim 11: "The API repeats some of them in nested objects (output_tokens_details), which add nothing"

**Location:** `scripts/loop-spend.py:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `output_tokens_details` and the other nested objects in this machine's agent logs; does not establish the API's written contract (docs not consulted, no network).

`output_tokens_details` holds only `thinking_tokens`, and it is at most `output_tokens` in all 114,380 records that have it. The other nested objects are `cache_creation`, which the script checks against its total, and `server_tool_use`, which holds request counts, not tokens. Medium because "at most" fits "part of" but does not prove it.

Run: `timeout 200 python3 s10.py`, cwd SCRATCH, exit 0.

**Evidence:** `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `s10`)

---

## Claim 12: "A request made of several model calls lists them here, and the top-level counts leave some kinds out (a compaction's, for one)."

**Location:** `scripts/loop-spend.py:62-63`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the absence of any multi-step request in the logs here; does not establish what the API's top-level counts leave out when there is one.

All 114,315 agent-log records with a non-empty `iterations` hold exactly one `message` step, and its counts equal the top-level ones. The main transcripts likewise show only single `message` steps (13,415). So no local record exercises the comment. The code's response, a `?`, is tested. To verify it: the API's documentation on `usage.iterations`, or a logged request with a compaction step. Network use was ruled out for this review.

Run: `survey.py` and `s3.py` under `timeout 500`, cwd SCRATCH, both exit 0.

**Evidence:** `scripts/loop-spend.py:62-67`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `survey`, `s3`)

---

## Claim 13a: "One message is logged once per content block"

**Location:** `scripts/loop-spend.py:103`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all agent logs on this machine; does not establish anything about main-session transcripts.

All 114,327 assistant lines hold exactly one content block. 40,471 messages span several lines, and none of them has differing usage between its lines, so counting an ID once loses nothing.

Run: `timeout 500 python3 survey.py`, cwd SCRATCH, exit 0, 19:51:39.

**Evidence:** `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `survey`)

---

## Claim 13b: "a forked agent's log starts with its parent's lines, so an ID counts once in the whole tree"

**Location:** `scripts/loop-spend.py:103-104`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the absence of forked agents in this machine's logs; does not establish how a fork is logged. The script's de-duplication across the tree itself works (the first test in `test/scripts/loop-spend.bats`).

No agent here has the type `fork`; the types are `general-purpose`, `Explore`, `claude-code-guide` and `web-fetch`. 577 message IDs appear in more than one agent log, but all are copies of the same agent in two session folders, never a parent and its child. To verify it: one real fork's log.

Run: `s3.py` and `s5.py` under `timeout`, cwd SCRATCH, both exit 0.

**Evidence:** `scripts/loop-spend.py:98-107`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `s3`, `s5`)

---

## Claim 14: "An agent stopped before its first request has no log."

**Location:** `scripts/loop-spend.py:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers stopped agents on this machine and how the script treats an unfinished agent with no log or an empty one; does not establish the cause (nothing logged says when each was stopped).

Of 18 agents marked stopped, 9 have no log and 9 have a log with assistant messages; none has a log without any. A tenth agent has no log and no stop mark; its `.meta.json` also has no `spawnDepth`, so the script would print `?` for it. An unfinished child with no log, or an empty one, gives `N+` with "1 not marked finished". An unfinished root with an empty log gives `? no requests logged for agent root`. Neither is a silent low number.

Run: `timeout 500 python3 s2.py` and `bash probe.sh`, cwd SCRATCH, both exit 0.

**Evidence:** `scripts/loop-spend.py:133-149`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `s2`, `probe`)

---

## Claim 15: "The ID goes into a glob, so it may hold no wildcard or slash."

**Location:** `scripts/loop-spend.py:169`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the argument check and its exit code 2; does not cover characters in `CLAUDE_CONFIG_DIR`.

`re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]*", argv[0])` (`scripts/loop-spend.py:170`) admits no `*`, `?`, `[`, `.` or `/`. The test passes `""`, `*`, `../x` and `-x`, and each exits 2.

Run: `timeout 100 bats test/scripts/loop-spend.bats`, cwd the worktree, exit 0, 19:55:53.

**Evidence:** `scripts/loop-spend.py:165-179`, `test/scripts/loop-spend.bats:87-91`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `bats test/scripts/loop-spend.bats`)

---

## Claim 16: "it adds up, from Claude Code's own logs, every token the loop and the agents below it used"

**Location:** `skills/dev-cycle/SKILL.md:887-888`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what is summed; does not establish whether requests with no logged reply (102 more API requests than messages, over 75 logs) were charged.

It adds up every token in the agents' own logs. It leaves out each compaction's request, which is usually marked `+` and in four real trees is not (Claim 3). The precise version: "every token logged for the loop's own requests and those of the agents below it; a compaction's request is not counted".

Run: `s8.py` and `s9.py` under `timeout`, cwd SCRATCH, both exit 0.

**Evidence:** `scripts/loop-spend.py:88-162`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `s8`, `s9`)

---

## Claim 17: "run `/opt/claude-workflows/scripts/loop-spend.py TASKID`" and "When the script is missing or prints `?`, W and R are not known: write `STEM spent: ? (REASON; last context N tokens), …`"

**Location:** `skills/dev-cycle/SKILL.md:887-891`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the path, the executable bit and that both failure cases have a stated line; does not establish that a session follows the text, nor what REASON is when the script is missing (the text does not say).

The path is the one the skill uses for its other scripts, for example `bash /opt/claude-workflows/scripts/d6.sh` (`skills/dev-cycle/SKILL.md:74`). The image makes `*.py` executable (Claim 4). `?` lines have the form `print("? " + " ".join(str(exc).split()))` (`scripts/loop-spend.py:177`), which supplies REASON.

**Evidence:** `skills/dev-cycle/SKILL.md:74`, `skills/dev-cycle/SKILL.md:886-895`, `devcontainer-config/Dockerfile:477-497`, `scripts/loop-spend.py:173-179`

---

## Claim 18: "the notification's token figure, which is several times too low"

**Location:** `skills/dev-cycle/SKILL.md:891-892`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the ratio of weighted total to notification figure on this machine; does not separate build loops from other agents that start more than two.

The direction is right, but the size is understated for a loop with review agents. For the 140 depth-1 trees of more than three agents, the weighted total is 33 times the notification's figure at the median (10th to 90th percentile 16 to 110, minimum 7). For `ad782943a64d7d163` it is about 27 times (331,230 against 9.09M). "Several times" fits a single agent's own log (median 6 times). The precise version: "often 15 to 100 times too low for a loop that starts agents".

Run: `timeout 500 python3 s9.py`, cwd SCRATCH, exit 0.

**Evidence:** `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `s9`)

---

## Claim 19: "`Spent today: N weighted`, the sum of W over the `7.` lines in this record, `N+` when one has a `+`, `N+?` when one reads `?`"

**Location:** `skills/dev-cycle/SKILL.md:892-893`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that every input is on the `7.` lines and that records are one per day; does not establish the case where one agent is continued and notified twice (its second total would include the first), nor that a session adds correctly.

W is on each line as printed, `f"spent {weighted / 1e6:.2f}M{least} weighted "` (`scripts/loop-spend.py:158`), so the sum needs nothing else. A line with both marks present in the day reads `N+?`, which also covers "at least". Records are daily files such as `docs/working/cycles/cycle-2026-12-25.md`, and none has a `spent:` line in the old unit that would be mixed into the sum (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `skills/dev-cycle/SKILL.md:886-895`, `scripts/loop-spend.py:150-162`

---

## Claim 20: "Step 8's size line quotes the weighted figures" (and no other description of the spend line is stale)

**Location:** `skills/dev-cycle/SKILL.md:1299-1300` (claim text from the commit message)
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every match for the spend line's wording outside `docs/reviews/`; does not cover copies installed in other repos or images.

Step 8 reads "then the weighted tokens of up to three finished loops of that size (step 7's `spent:` lines, leaving out one that reads `?`)" (`skills/dev-cycle/SKILL.md:1299-1300`, joined). The other places still hold:

- The final message names only "`Spent today` (step 7)" (`skills/dev-cycle/SKILL.md:1705`), with no unit.
- Decision log row 99 says only "each loop's spend is logged" (`docs/decisions/log.md:122`).
- `docs/dev-cycle.md:42-43` says "loops spend your quota" and does not describe the line.
- `docs/working/watching.md:576` says "by each loop's reported tokens", inside Q-497 (the closed watch to revisit loop spend), which is marked `met` at `:570`.
- `docs/roadmap.md:102` describes the old behavior as the item's motive, and `:104` records the change.

**Evidence:** `skills/dev-cycle/SKILL.md:1299-1300`, `skills/dev-cycle/SKILL.md:1705`, `docs/decisions/log.md:122`, `docs/dev-cycle.md:42-43`, `docs/working/watching.md:570-576`, `docs/roadmap.md:102-104`

---

## Claim 21: "every log shape that must end in "?" and not in a low number"

**Location:** `test/scripts/loop-spend.bats:3-4`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the shapes tested against the script's `raise Unknown` sites and Claim 10's cases; does not rate the tests otherwise.

The file covers most `raise` sites. "Every" is too wide: the silent shapes in Claim 10 (a parent with no files, an unknown row type beside normal ones, usage in `model-calls/`) have no test. Nor does the `raise` for a tree with no requests, `no requests logged for agent` (`scripts/loop-spend.py:149`). The precise version: "the log shapes the script knows must end in `?`".

Run: as Claims 10 and 15.

**Evidence:** `test/scripts/loop-spend.bats:61-85`, `scripts/loop-spend.py:55-149`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `probe`, `bats test/scripts/loop-spend.bats`)

---

## Claim 22: each test in `loop-spend.bats`, and the changed pins in `build-loop-orchestrator.bats`, checks what its name says

**Location:** `test/scripts/loop-spend.bats:42-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five test names against their assertions, and that both files' relevant tests pass; does not establish that each test fails when its check is removed (no mutation run).

- Test 1 compares both output lines whole and requires exactly two, so planted "SECRET" text or an extra agent would fail it. The expected 10.25M matches its own comment, `1 + 1.25 + 2 + 10 x 0.1 + 5 = 10.25` (`test/scripts/loop-spend.bats:45`).
- Test 2 compares the whole first line, with both unfinished agents and the compaction.
- Tests 3 and 4 require exit 1, one line, a leading `? ` and the specific reason. `shape()` also fails if its edit changed nothing.
- Test 5 requires exit 2 for four bad arguments, for none and for two.

All five pass. The orchestrator test that pins the skill's text passes too.

Run: `timeout 100 bats test/scripts/loop-spend.bats` and `timeout 110 bats -f 'go|spen' test/scripts/build-loop-orchestrator.bats`, cwd the worktree, both exit 0, 19:55:53.

**Evidence:** `test/scripts/loop-spend.bats:10-91`, `test/scripts/build-loop-orchestrator.bats:1915`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (the two `bats` sections)

---

## Claims Requiring Attention

### Incorrect
- **Claim 3** (`docs/roadmap.md:104`): a compaction's usage is logged, in `subagents/model-calls/calls.jsonl.record`, and four real loops with such a call print no `+`. Correct the sentence, or have the script read or flag that file.
- **Claim 10** (`scripts/loop-spend.py:24-26`): some unknown shapes do end in a low number with no mark. `model-calls/` does so in real logs; a parent with no files, an unknown row type and an unknown key not ending in `_tokens` do so in fixtures. Narrow the claim or add the checks.

### Stale
- None.

### Mostly Accurate
- **Claim 8** (`scripts/loop-spend.py:17-19`): "the log" should be "the agent's own log"; newer sessions keep the usage in `model-calls/`.
- **Claim 16** (`skills/dev-cycle/SKILL.md:887-888`): "every token" leaves out compaction requests.
- **Claim 18** (`skills/dev-cycle/SKILL.md:891-892`): "several times too low" is a median of 33 times for trees of more than three agents.
- **Claim 21** (`test/scripts/loop-spend.bats:3-4`): "every log shape" leaves out Claim 10's cases and the no-requests case.

### Unverifiable
- **Claim 12** (`scripts/loop-spend.py:62-63`): needs the API's documentation or a logged request with several steps; none exists here.
- **Claim 13b** (`scripts/loop-spend.py:103-104`): needs one real forked agent's log; none exists here.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the output path below, structured per the code-fact-check skill.
- Answered: yes, all 11 listed areas checked, most by running them
- Out of scope: whether the API charges for the 102 requests with no logged reply; mutation testing of the bats file
- Escalate: Claims 3 and 10 touch the owner's rule "never a low number"; the shortfall seen in real loops is 1.4% to 2.0%
- Decisions I made: saved captured output to a new untracked file under `docs/reviews/execution-logs/`, as the skill requires
