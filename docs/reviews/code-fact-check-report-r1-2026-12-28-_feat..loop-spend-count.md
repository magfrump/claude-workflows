# Code Fact-Check Report

Commit: 428b7668

**Repository:** /workspace (worktree wt-loop-spend-count, branch feat/loop-spend-count)
**Scope:** `git diff main...HEAD`
**Checked:** 2026-12-28
**Total claims checked:** 20
**Summary:** 14 verified, 3 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Runs.** Output, commands, working directories, exit codes and the probe scripts' text are in one file,
`docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log` (LOG below). WT is
`/workspace/.worktrees/wt-loop-spend-count`; PD is
`/tmp/claude-1000/s/428213306903/scratchpad/code-fact-check-report-r1`. All on 2026-12-28, UTC-8:

| Run | Command | cwd | Exit | Start |
|---|---|---|---|---|
| R2 | `python3 r2.py` (independent recount, message IDs) | PD | 0 | 19:54:31 |
| R3 | `python3 r3.py` (unfinished agents) | PD | 0 | 19:54:39 |
| R4 | `python3 r4.py` (the script on every depth-1 agent) | PD | 0 | 19:54:40 |
| R5 | `python3 r5.py` (notifications, compactions, parents) | PD | 0 | 19:54:53 |
| R6 | `python3 r6.py` (token fields outside assistant rows) | PD | 0 | 19:55:03 |
| R7 | `bash p.sh` (planted log shapes) | PD/probe | 0 | 19:55:12 |
| R8 | `python3 m.py` (the bats file against altered copies of the script) | PD/mut | 0 | 19:55:12 |
| R9 | `scripts/loop-spend.py ad782943a64d7d163` | WT | 0 | 19:55:19 |
| R10 | `ls -l /opt/claude-workflows/scripts/loop-spend.py` | WT | 2 | 19:55:19 |
| R11 | `bats test/scripts/loop-spend.bats` | WT | 0 | 19:55:19 |
| R12 | `python3 recount.py` (meta keys, usage keys) | PD | 0 | 19:56:48 |

The logs under `~/.claude/projects` are live, so counts are true as of those times. "Log counts" below
are paraphrased — no quote available because each is a count over about 2,100 private log files.

---

## Claim 1: "a real loop of 15 agents (9.09M weighted, 26.48M raw), and the 16-agent review unit of the roadmap item (7.70M weighted, 24.05M raw, the figures the item gives)"

**Location:** commit 428b7668 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both totals and agent counts, recounted without importing the script; does not establish that the author's own recount happened, or that the loop total is complete.
**Legibility-target:** for-orchestrator-synthesis

The recount printed `loop 15 (9.0938772, 26.47615, ...)` and `unit 16 (7.7040251500000005, 24.048897, ...)`
(LOG:6-7), leaving out agents started after 19:00 local. The item gives "24.0M raw and 7.7M weighted"
(`docs/roadmap.md:102`), the same figures rounded. The script's own line for the loop is
`spent 9.09M+ weighted (26.48M+ raw), 15 agents; at least: 1 compaction not counted` (R9); the message leaves out the `+`.

**Evidence:** `docs/roadmap.md:102`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:6-7` (R2, R9)

---

## Claim 2: "a nested agent's `.meta.json` names its parent (`parentAgentId`) in all 1,828 cases on this machine"

**Location:** `docs/roadmap.md:104`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every agent meta file on this machine now; does not establish the property for other Claude Code versions or deleted logs.
**Legibility-target:** for-orchestrator-synthesis

R12 printed `metas 2130 nested 1828 with parent 1828`. R5 printed `dangling parents 0`: every named parent has
a meta file in the same folder.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:98`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:395` (R5, R12)

---

## Claim 3: "The line has figures only once an image carries the script."

**Location:** `docs/roadmap.md:104`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's absence in this container and that the installer ships `scripts/`; does not establish that a future image was built or that its copy runs.
**Legibility-target:** for-orchestrator-synthesis

The path step 7 names does not exist here (R10, exit 2). The installer takes the whole directory from the commit:
`CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`
(`devcontainer-config/install.sh:146`), and the image puts it at that path:
`COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:477`).

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/Dockerfile:477`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:176-180` (R10)

---

## Claim 4: "A task notification's own figure is the size of the agent's last context and leaves out the agents it started."

**Location:** `scripts/loop-spend.py:4-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the notifications of 281 depth-1 agents; does not establish how Claude Code computes the figure.
**Legibility-target:** for-orchestrator-synthesis

The notification's figure divided by the token sum of the agent's own last request is 1.0 at all 19 printed
5% steps (LOG:99; log counts). That request is the agent's alone, so nested agents are not in it.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:99` (R5)

---

## Claim 5: "Read-only; prints counts, never message text."

**Location:** `scripts/loop-spend.py:6`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the success output and the `? REASON` paths; does not establish that a reason holds only counts (it can carry a file path, one undecodable byte or the name of an unknown `*_tokens` key), or cover the traceback of an uncaught exception.
**Legibility-target:** for-orchestrator-synthesis

Files are only read: `with open(path, encoding="utf-8") as lines:` (`scripts/loop-spend.py:91`) and
`path.read_text(encoding="utf-8")` (`scripts/loop-spend.py:121`). A parse error drops the text:
`raise Unknown(f"{what} is not a JSON object")` (`scripts/loop-spend.py:84`). The one string from a log's content
in a reason is a usage key: `raise Unknown(f"unknown token count {sorted(new)[0]!r}")` (`scripts/loop-spend.py:61`).
With a planted SECRET in a bad line, a bad-UTF-8 line and a bad meta file, no message text was printed (R7).

**Evidence:** `scripts/loop-spend.py:61`, `scripts/loop-spend.py:84`, `scripts/loop-spend.py:91`, `scripts/loop-spend.py:174-179`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:110-151` (R7)

---

## Claim 6: "AGENT_ID        (the task ID the Agent call returned)"

**Location:** `scripts/loop-spend.py:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that task IDs are the logs' agent IDs and that step 10 records that ID; does not establish that every ID gives a total (6 depth-1 IDs exist in two session folders and print `?`).
**Legibility-target:** for-orchestrator-synthesis

281 depth-1 agent IDs from the logs match a notification's task ID (LOG:99; log counts). Step 10 records
"STEM dispatched N, task ID, lock UTC LOCKTIME" with "the task ID the Agent call returned"
(`skills/dev-cycle/SKILL.md:1646-1647`). On every depth-1 meta file the script gave 193 totals, 96 with `+`,
and 12 refusals, all `? # logs for agent #` (digits masked), which are those 6 IDs twice (LOG:86, LOG:97).

**Evidence:** `skills/dev-cycle/SKILL.md:1646-1647`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:86-99` (R4, R5)

---

## Claim 7: "A `+` after each total means \"at least\": the line then ends with what is missing, an agent not marked finished, or a context compaction"

**Location:** `scripts/loop-spend.py:17-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when `+` is printed and what follows it; does not establish that a total without `+` is complete (Claims 10 and 15).
**Legibility-target:** for-orchestrator-synthesis

`missing` gets one entry for `unfinished` and one for `compactions`, then `least = "+" if missing else ""`
(`scripts/loop-spend.py:152-157`), which follows both totals (`scripts/loop-spend.py:158-161`). The bats case
passes (R11) and a real loop prints it (R9).

**Evidence:** `scripts/loop-spend.py:139-162`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:169-191` (R9, R11)

---

## Claim 8: "the log holds no usage for the request that wrote the summary"

**Location:** `scripts/loop-spend.py:18-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the boundary and summary rows of the 114 compactions in agent logs; does not establish that Claude Code records that usage nowhere else.
**Legibility-target:** for-orchestrator-synthesis

None of the 114 `compact_boundary` rows and none of the 114 summary rows holds a `usage` object (LOG:96; log
counts), and no agent type in the meta files is a compaction's. The boundary row does carry `preTokens` and
`postTokens`, which are context sizes and not usage.

**Evidence:** `scripts/loop-spend.py:94-95`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:92-108` (R5, R6)

---

## Claim 9: "Weighted counts each part at its list-price ratio to fresh input (WEIGHTS), the scale of docs/working/research-2026-11-11-cycle-token-cost.md but with one-hour cache writes at 2."

**Location:** `scripts/loop-spend.py:20-22`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match with the research doc and the stated difference; does not establish the current list prices, which the doc marks [assumed].
**Legibility-target:** for-orchestrator-synthesis

The code (`scripts/loop-spend.py:35-36`):

```python
WEIGHTS = {"input": 1, "cache write 5m": 1.25, "cache write 1h": 2,
           "cache read": 0.1, "output": 5}
```

The doc: "cache read 0.1, cache write 1.25, output 5" (`docs/working/research-2026-11-11-cycle-token-cost.md:23`).
On the two write durations: "this doc counts them together at 1.25"
(`docs/working/research-2026-11-11-cycle-token-cost.md:220-221`).

**Evidence:** `scripts/loop-spend.py:35-36`, `docs/working/research-2026-11-11-cycle-token-cost.md:22-25`, `docs/working/research-2026-11-11-cycle-token-cost.md:219-221`

---

## Claim 10: "anything unknown that could hide tokens ends here, never in a low number."

**Location:** `scripts/loop-spend.py:25-26`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word "anything", by planting unknown shapes; does not establish that any of them exists in today's logs (none was found), and the shapes the bats file plants do end in `?`.
**Legibility-target:** for-author

Five planted unknown shapes, each hiding tokens, all gave `spent 1.00M weighted (1.00M raw), 1 agent` with
no `?` and no `+` (R7):

- A new top-level usage object, `"audio":{"tokens":5000000}`. The guard sees only keys with one suffix:
  `new = {k for k in usage if k.endswith("_tokens")} - KNOWN` (`scripts/loop-spend.py:59`).
- A new count inside `output_tokens_details`, which the same line does not look into.
- A row of an unknown type that carries `usage`, beside known rows: `if row.get("type") != "assistant":`
  then `continue` (`scripts/loop-spend.py:96-97`).
- A nested agent whose `parentAgentId` names an agent with no files. Only a parent that is not a string is
  refused: `(depth > 1 and not isinstance(parent, str))` (`scripts/loop-spend.py:124`).
- A nested agent logged in a subfolder of `subagents/`, which `folder.glob("agent-*.meta.json")`
  (`scripts/loop-spend.py:119`) does not search.

Precise version: the shapes the script checks for end in `?`; an unknown shape outside those checks can
still give a low number.

**Evidence:** `scripts/loop-spend.py:55-75`, `scripts/loop-spend.py:88-108`, `scripts/loop-spend.py:111-149`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:110-151` (R7)

---

## Claim 11: "The API repeats some of them in nested objects (output_tokens_details), which add nothing"

**Location:** `scripts/loop-spend.py:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers `output_tokens_details.thinking_tokens` and `iterations` in the local agent logs; does not establish the API's contract or a future nested field.
**Legibility-target:** for-orchestrator-synthesis

In every assistant row of the agent logs `thinking_tokens` is at most `output_tokens`, and in every row with an
`iterations` entry its counts equal the top-level ones (LOG:94-95; log counts).

**Evidence:** `scripts/loop-spend.py:37-41`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:94-95` (R5)

---

## Claim 12: "A request made of several model calls lists them here, and the top-level counts leave some kinds out (a compaction's, for one)."

**Location:** `scripts/loop-spend.py:62-63`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what the local logs show; does not establish the API behavior the comment describes.
**Legibility-target:** for-orchestrator-synthesis

No local log has such a request: every non-empty `iterations` list is exactly one `message` entry (R12; log
counts). The API's documentation would settle it, and this review allows no network. The code's own response
does hold for a planted two-call request (R11): `raise Unknown("a request made of several model calls")`
(`scripts/loop-spend.py:67`).

**Evidence:** `scripts/loop-spend.py:62-67`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log` (R11, R12)

---

## Claim 13a: "One message is logged once per content block ... so an ID counts once in the whole tree."

**Location:** `scripts/loop-spend.py:103-104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers repeated IDs in real logs and the de-duplication; does not establish the fork half of the sentence (Claim 13b).
**Legibility-target:** for-orchestrator-synthesis

Every assistant row holds exactly one content block, and about 55,000 rows repeat an earlier ID, all with
identical usage (LOG:24, LOG:404; log counts). The code keeps one entry per ID,
`messages[ident] = tuple(map(max, old, parts))` (`scripts/loop-spend.py:106`), in one dict passed to every log of
the tree: `read_log(log, messages)` (`scripts/loop-spend.py:143`).

**Evidence:** `scripts/loop-spend.py:103-107`, `scripts/loop-spend.py:143`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:24` (R2, R12)

---

## Claim 13b: "a forked agent's log starts with its parent's lines"

**Location:** `scripts/loop-spend.py:103-104`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the logs on this machine; does not establish how Claude Code logs a fork.
**Legibility-target:** for-orchestrator-synthesis

No agent here has a fork type (types seen: general-purpose, Explore, claude-code-guide, web-fetch), and no
message ID is in the logs of two different agents (LOG:25, LOG:92; log counts). A real forked agent's log is
needed. The bats fixture plants the shape (`test/scripts/loop-spend.bats:22-23`), which is not evidence for it.

**Evidence:** `test/scripts/loop-spend.bats:22-23`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:25` (R2, R5)

---

## Claim 14: "An agent stopped before its first request has no log."

**Location:** `scripts/loop-spend.py:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the local logs and the handling of a missing or empty log; does not establish that every agent without a log was stopped (1 of 10 is not marked so).
**Legibility-target:** for-orchestrator-synthesis

Of 10 agents with no log, 9 are marked `stoppedByUser`, and every unfinished agent that has a log has at least
one assistant row (R3, R12; log counts). For an unfinished agent below the root, a missing or an empty log adds
0 and the total gets `+`: `if finished or log.exists() else (0, 0)` (`scripts/loop-spend.py:143`). An unfinished
root with nothing else logged gives `? no requests logged for agent root`, and a finished agent with no log
gives `?` (R7).

**Evidence:** `scripts/loop-spend.py:139-149`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:29-151` (R3, R7, R12)

---

## Claim 15: "it adds up, from Claude Code's own logs, every token the loop and the agents below it used"

**Location:** `skills/dev-cycle/SKILL.md:887-888`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which usage the script can see; does not establish how many tokens the missing part holds.
**Legibility-target:** for-author

It adds every request logged for those agents. Two kinds are not in it: a compaction's own request, which gets
a `+`, and a headless `claude -p` run the loop starts, which is no agent below it and gets no `+`. The review-fix
workflow calls for such runs: "`~/.claude/scripts/lite-review.py --repo . --range <last-review-commit>..HEAD --mode fix-drift`"
(`workflows/review-fix-loop.md:133`), where "the script is a headless `claude -p` call on the subscription"
(`workflows/review-fix-loop.md:155`). The script looks only at `*/*/subagents/` agent files
(`scripts/loop-spend.py:113`). Precise version: every token logged for the loop and the agents below it. "really
used" in the script's first line (`scripts/loop-spend.py:2`) has the same gap.

**Evidence:** `scripts/loop-spend.py:111-149`, `workflows/review-fix-loop.md:131-134`, `workflows/review-fix-loop.md:155`, `scripts/lite-review.py:247`

---

## Claim 16: "W, R and AGENTS as the script prints them ... When the script is missing or prints `?` ... write `STEM spent: ? (REASON; last context N tokens), ...` ... `Spent today: N weighted`, the sum of W over the `7.` lines in this record"

**Location:** `skills/dev-cycle/SKILL.md:889-893`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the output supplies W, R, AGENTS and REASON and that the day's sum can be computed from the lines as specified; does not establish that an orchestrator follows the text, or cover exit 2, which prints neither form.
**Legibility-target:** for-orchestrator-synthesis

The script prints `f"spent {weighted / 1e6:.2f}M{least} weighted "`, then the raw total and the agent count
(`scripts/loop-spend.py:158-160`), and on failure `print("? " + " ".join(str(exc).split()))`
(`scripts/loop-spend.py:177`). W is always in millions with two decimals, so it sums. A line that reads `?` has no
W, and the text gives that day `N+?`.

**Evidence:** `scripts/loop-spend.py:158-162`, `scripts/loop-spend.py:174-179`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:110-174` (R7, R9)

---

## Claim 17: "the notification's token figure, which is several times too low"

**Location:** `skills/dev-cycle/SKILL.md:891-892`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 140 depth-1 agents that started three or more agents, a stand-in for build loops; does not establish the ratio for a loop with fewer.
**Legibility-target:** for-author

The direction is right and the size understated. Over those 140 agents the weighted total is at least 7 times
the notification's figure, the median is 33 times and the middle 90% is 14 to 137 times (LOG:100; log counts).
The loop in the commit message is 27 times (9.09M against 331,230). "Several times" fits single review agents:
3.1M against 7.7M weighted (`docs/roadmap.md:102`). Precise version: for a loop, usually more than ten times too low.

**Evidence:** `docs/roadmap.md:102`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:100-101` (R5)

---

## Claim 18: "then the weighted tokens of up to three finished loops of that size (step 7's `spent:` lines, leaving out one that reads `?`)"

**Location:** `skills/dev-cycle/SKILL.md:1299-1300`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 7 and the other places that name the spend line; does not establish that a `+` is kept when the go question quotes a figure, which the text does not mention.
**Legibility-target:** for-orchestrator-synthesis

Step 7's line holds what this needs: `STEM spent: W weighted (R raw), AGENTS agents, TOOLS tools, MINUTES min, SIZE`
(`skills/dev-cycle/SKILL.md:888`). No other reader is stale:

- The final message lists "`Spent today` (step 7)" (`skills/dev-cycle/SKILL.md:1705`).
- Decision row 99 says "each loop's spend is logged" (`docs/decisions/log.md:122`).
- "by each loop's reported tokens" (`docs/working/watching.md:576`) belongs to a watch marked "met" (`docs/working/watching.md:570`).
- No cycle record holds an old-format `spent:` line, and `docs/dev-cycle.md` does not mention one (paraphrased — no quote available because the claim covers absence of grep matches).

**Evidence:** `skills/dev-cycle/SKILL.md:886-895`, `skills/dev-cycle/SKILL.md:1705`, `docs/decisions/log.md:122`, `docs/working/watching.md:568-576`

---

## Claim 19: "a tree's total, what makes it \"at least\", and every log shape that must end in \"?\" and not in a low number."

**Location:** `test/scripts/loop-spend.bats:3-4`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether each test checks what its name says and whether "every" holds for the script's own refusals; does not cover shapes the script itself misses (Claim 10).
**Legibility-target:** for-author

All 5 tests pass (R11), and each checks what its name says. "Every" is too wide. With each of these refusals
removed in turn, the file still passed (R8): a negative count (`or n < 0`, `scripts/loop-spend.py:50`), an
`iterations` that is not a list and a single iteration that is not a `message` (`scripts/loop-spend.py:65-66`), a
`.meta.json` that is not a JSON object (`scripts/loop-spend.py:84`), and a tree with no requests
(`scripts/loop-spend.py:148`). "No message text" is checked on the success output only
(`test/scripts/loop-spend.bats:42-48`): a version that prints the bad log line in its `?` reason also passes.
Precise version: "the main log shapes that must end in ?".

**Evidence:** `test/scripts/loop-spend.bats:42-85`, `scripts/loop-spend.py:50`, `scripts/loop-spend.py:65-66`, `scripts/loop-spend.py:148`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:153-191` (R8, R11)

---

## Claims Requiring Attention

### Incorrect
- **Claim 10** (`scripts/loop-spend.py:25-26`): five planted unknown shapes gave a low total with no `?` or `+`; narrow the sentence or widen the checks.

### Stale
- none

### Mostly Accurate
- **Claim 15** (`skills/dev-cycle/SKILL.md:887-888`): headless `claude -p` runs a loop starts are not counted and get no `+`; say "logged for".
- **Claim 17** (`skills/dev-cycle/SKILL.md:891-892`): for a loop the figure is typically 14 to 137 times too low (median 33), not "several".
- **Claim 19** (`test/scripts/loop-spend.bats:3-4`): five refusals, and the privacy of a `?` reason, have no test; "every" is too wide.

### Unverifiable
- **Claim 12** (`scripts/loop-spend.py:62-63`): needs the API's documentation or a real multi-call request in a log.
- **Claim 13b** (`scripts/loop-spend.py:103-104`): needs a real forked agent's log.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the output path below, structured per the code-fact-check skill.
- Answered: yes, all 11 listed claim groups checked
- Out of scope: whether to fix or reword; the API's published behavior (no network)
- Escalate: Claim 10, since the owner's rule is that an unknown log shape prints `?`, never a low number
- Decisions I made: saved run output as an untracked log beside the report; added no hallucination-pattern entry, since Claim 10 is an over-wide guarantee and not a made-up name
