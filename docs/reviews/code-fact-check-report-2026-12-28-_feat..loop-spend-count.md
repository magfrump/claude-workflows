Commit: 428b7668

# Code Fact-Check Report

**Commit:** 428b7668
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-loop-spend-count (claude-workflows)
**Scope:** `git diff main...HEAD` on feat/loop-spend-count, and its commit message
**Checked:** 2026-12-28
**Total claims checked:** 28
**Summary:** 17 verified, 5 mostly accurate, 0 stale, 3 incorrect, 3 unverifiable

Merged from three replicates, most severe verdict wins; each claim's text is the winning replicate's. "LOG" and "the log file" are the execution log of the replicate that won the claim (r1: `loop-spend-count-r1-2026-12-28.log`, r2: `2026-12-28-r2-loop-spend-count.log`, r3: `loop-spend-count-r3-2026-12-28.log`, all in `docs/reviews/execution-logs/`).

---

## Claim 1: "a nested agent's `.meta.json` names its parent (`parentAgentId`) in all 1,828 cases on this machine"

**Location:** `docs/roadmap.md:104`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every agent-*.meta.json on this machine at the time of the run; does not establish that later Claude Code versions keep the field.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers every agent meta file on this machine now; does not establish the property for other Claude Code versions or deleted logs." · r2: "Covers every `.meta.json` with `spawnDepth` above 1 on this machine, and that each named parent has files in the same folder; does not establish the same for other Claude Code versions."

1,828 metas have a depth over 1, all 1,828 have `parentAgentId`, and all 1,828 parents have a meta in the same folder (paraphrased — no quote available because it is a count over 2,130 files).

Executed: `python3 -I survey.py`; exit 0; 2026-12-28T19:56:26-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:183-207`, `scripts/loop-spend.py:119-126`

---

## Claim 2: "A context compaction's own request has no usage in the log, so a loop with one reads `N+`, at least."

**Location:** `docs/roadmap.md:104`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers where compaction usage is stored and whether `N+` always follows; under the narrow reading (agent-ID.jsonl itself) the first half is true, and the script does add `+` for each `compact_boundary` row.
**Replicate verdicts:** r1=— · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2: "Covers compaction requests on this machine and what the script prints for loops that made one; does not establish that every Claude Code version writes the extra file, or that all such calls can be linked to an agent."

Same mechanism as Claim 8b: the usage is logged, in `subagents/model-calls/calls.jsonl.record`, which the script does not read. The conclusion also fails for four real loops, where a compaction call was made and recorded, no `compact_boundary` row followed, and the script printed a plain total (Claim 10).

Executed: `python3 -I s7.py` and `python3 -I s8.py`; exit 0; 2026-12-28T19:56:13-08:00 and 19:56:18.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:47-133`, `scripts/loop-spend.py:94-95`

---

## Claim 3: "The line has figures only once an image carries the script."

**Location:** `docs/roadmap.md:104`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the running image and the install path; does not establish that the next image build succeeds.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the script's absence in this container and that the installer ships `scripts/`; does not establish that a future image was built or that its copy runs." · r2: "Covers how scripts reach `/opt/claude-workflows/scripts/` and that this container's image has no `loop-spend.py`; does not establish a successful image build with this branch."

The running image's `/opt/claude-workflows/scripts/` has no `loop-spend.py` (paraphrased — no quote available because it is an absent file). The installer stages the whole `scripts` folder in its `CLAUDE_HOME_SRC` list (paraphrased — no quote available because the line also names a policy file that this session's write guard blocks). The image then makes it runnable: `find /opt/claude-workflows -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod 0555 {} +` (`devcontainer-config/Dockerfile:497`).

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/Dockerfile:477-497`

---

## Claim 4: "A task notification's own figure is the size of the agent's last context and leaves out the agents it started."

**Location:** `scripts/loop-spend.py:4-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers depth-1 agents that have both a notification and a log here; does not establish how Claude Code computes the figure.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the notifications of 281 depth-1 agents; does not establish how Claude Code computes the figure." · r2: "Covers 281 depth-1 agents with both a notification and a log; does not establish how Claude Code computes the figure."

For 277 of 278 such agents, the notification's `subagent_tokens` is within 1% of the four usage counts of the agent's own last request added together, so nothing from its children is in it (paraphrased — no quote available because it is a comparison over 278 private logs).

Executed: `python3 -I s6.py`; exit 0; 2026-12-28T19:55:48-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:18-45`

---

## Claim 5: "Read-only; prints counts, never message text."

**Location:** `scripts/loop-spend.py:6`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all output paths, errors included; a `? REASON` line can carry a usage key's name, a file name or a path, none of them message text; does not cover the traceback of an uncaught exception.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the success output and the `? REASON` paths; does not establish that a reason holds only counts (it can carry a file path, one undecodable byte or the name of an unknown `*_tokens` key), or cover the traceback of an uncaught exception." · r2: "Covers every output path, the `?` lines included; does not establish that no log-derived string is printed (an unknown usage key's name, one undecodable byte's value, and file names and paths can be)."

The script only reads: `open(path, encoding="utf-8")` (`scripts/loop-spend.py:91`) and `path.read_text(encoding="utf-8")` (`scripts/loop-spend.py:121`). A bad line is reported by file name only: `raise Unknown(f"{what} is not a JSON object")` (`scripts/loop-spend.py:84`). The one string taken from a row is a key name: `raise Unknown(f"unknown token count {sorted(new)[0]!r}")` (`scripts/loop-spend.py:61`). The tests plant `SECRET` in the content and compare the whole output.

Executed: `bash err.sh`; exit 0; 2026-12-28T19:56:26-08:00.

**Evidence:** `scripts/loop-spend.py:78-108`, `scripts/loop-spend.py:165-179`, `test/scripts/loop-spend.bats:28-50`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:135-181`

---

## Claim 6: "agent-ID.jsonl (one JSON object a line) and agent-ID.meta.json, whose parentAgentId names the agent that started a nested one"

**Location:** `scripts/loop-spend.py:10-12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two files the script reads; the folder can also hold `model-calls/`, which the docstring does not mention (Claim 8b).
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

2,120 agent logs parsed with no bad line; none lacks a meta, and none sits outside `*/*/subagents/` (paraphrased — no quote available because it is a count over all logs).

Executed: `python3 -I survey.py`; exit 0; 2026-12-28T19:56:26-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:183-207`

---

## Claim 7: "Exit 0, two lines … Exit 1, one line `? REASON` … Exit 2: bad arguments."

**Location:** `scripts/loop-spend.py:14-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 301 depth-1 agents here, the probes and the tests; `--help` also exits 0, with the docstring; an uncaught exception would not follow the format.
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

Of the 301 agents, 193 gave a plain total, 96 a `+` total and 12 a `?` line, none with stderr output. All 12 `?` lines read `2 logs for agent …`: the agent's folder exists in two sessions. The bats file passes 5 of 5.

Executed: `python3 -I runall.py`; exit 0; 2026-12-28T19:56:35-08:00. `bats test/scripts/loop-spend.bats`; exit 0; 2026-12-28T19:56:49-08:00.

**Evidence:** `scripts/loop-spend.py:165-179`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:209-239`

---

## Claim 8: "A `+` after each total means "at least": the line then ends with what is missing, an agent not marked finished, or a context compaction (the log holds no usage for the request that wrote the summary)."

**Location:** `scripts/loop-spend.py:17-19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the script prints with a `+`, and the agent's own log; does not establish that a total without a `+` is complete (Claim 10).
**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Verified
**Replicate annotations:** r1: "Covers when `+` is printed and what follows it; does not establish that a total without `+` is complete (Claims 10 and 15)." · r3: "Covers what the script does when it prints `+`; does not establish that a total without `+` is complete (Claim 10)."

The `+` and its reasons match the code: `least = "+" if missing else ""` (`scripts/loop-spend.py:157`). "The log" is right for `agent-ID.jsonl`, the file the docstring has just named. It needs the qualifier that Claude Code's logs do hold that usage in newer sessions, in `subagents/model-calls/calls.jsonl.record`, which the script does not read (Claim 3).

Run: as Claims 1 and 3.

**Evidence:** `scripts/loop-spend.py:88-108`, `scripts/loop-spend.py:150-162`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (sections `s6`, `s8`)

---

## Claim 9: "the log holds no usage for the request that wrote the summary"

**Location:** `scripts/loop-spend.py:18-19`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers Claude Code's logs under `subagents/` on this machine; true if "the log" means only agent-ID.jsonl; does not establish that the `model-calls` format is stable or documented.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate (compound) · r3=Incorrect
**Replicate annotations:** r1: "Covers the boundary and summary rows of the 114 compactions in agent logs; does not establish that Claude Code records that usage nowhere else." · r2: "Covers what the script prints with a `+`, and the agent's own log; does not establish that a total without a `+` is complete (Claim 10)."

The usage is logged one folder down, in `SESSION/subagents/model-calls/calls.jsonl.record`. Its `model_call` attachments have `source: compact`. The `sent` half names the agent (`from.runs[].agentId`), and the `came` half has a `usage` object with the fields the script already reads, the 5-minute and 1-hour split included (paraphrased — no quote available because the file is a private transcript, of which only key names and counts were read).

- **Coverage:** all 79 compactions logged by Claude Code 2.1.347 and later belong to an agent named in such a record. None of the 35 from 2.1.334 to 2.1.337 does. The installed version is 2.1.358.
- **Not a duplicate:** none of the recorded request IDs appears in an agent log.
- **Size:** 125 of the 130 calls carry usage, about 0.33M raw each. The commit's own 15-agent loop has two, 0.67M raw and 0.144M weighted in total, on top of its 9.09M.

So agent-ID.jsonl does not hold the figure, but on current versions the logs do.

Executed: `python3 -I s8.py`; exit 0; 2026-12-28T19:56:18-08:00. `python3 -I s7.py`; exit 0; 2026-12-28T19:56:13-08:00. `python3 -I s6.py`; exit 0; 2026-12-28T19:55:48-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:18-133`, `scripts/loop-spend.py:88-108`

---

## Claim 10: "the scale of docs/working/research-2026-11-11-cycle-token-cost.md but with one-hour cache writes at 2"

**Location:** `scripts/loop-spend.py:20-22`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the match between WEIGHTS and the research doc; does not establish the ratios against a price list (Claim 9b).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the match with the research doc and the stated difference; does not establish the current list prices, which the doc marks [assumed]." · r2: "Covers the constants against the research doc and the one stated difference; does not establish that the ratios match today's published prices (no network, and the doc marks them assumed)."

The doc has `uncached input: cache read 0.1, cache write 1.25, output 5` (`docs/working/research-2026-11-11-cycle-token-cost.md:23`) and says of the two kinds of cache write that it `counts them together at` / `1.25` (`docs/working/research-2026-11-11-cycle-token-cost.md:220-221`). The script has the same values with one-hour writes at 2:

```python
# scripts/loop-spend.py:35-36
WEIGHTS = {"input": 1, "cache write 5m": 1.25, "cache write 1h": 2,
           "cache read": 0.1, "output": 5}
```

**Evidence:** `scripts/loop-spend.py:35-36`, `docs/working/research-2026-11-11-cycle-token-cost.md:22-26`, `docs/working/research-2026-11-11-cycle-token-cost.md:219-221`

---

## Claim 11: "Weighted counts each part at its list-price ratio to fresh input"

**Location:** `scripts/loop-spend.py:20-21`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that the source cited gives no price list; does not say the ratios are wrong.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Unverifiable
**Replicate annotations:** r1: "Covers the match with the research doc and the stated difference; does not establish the current list prices, which the doc marks [assumed]." · r2: "Covers the constants against the research doc and the one stated difference; does not establish that the ratios match today's published prices (no network, and the doc marks them assumed)."

The research doc marks its own ratios as unchecked: `[assumed] These are API list-price` / `ratios` (`docs/working/research-2026-11-11-cycle-token-cost.md:23-24`). This review has no network. Needed: the current price list for the model the loops run on. SKILL.md step 7's "at its list-price ratio" (`skills/dev-cycle/SKILL.md:894`) rests on the same source.

**Evidence:** `docs/working/research-2026-11-11-cycle-token-cost.md:22-26`

---

## Claim 12: "anything unknown that could hide tokens ends here, never in a low number"

**Location:** `scripts/loop-spend.py:24-26`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the absolute claim, real logs and synthetic ones; the shapes the tests list do end in `?`; does not claim that the synthetic shapes occur in today's logs.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1: "Covers the word "anything", by planting unknown shapes; does not establish that any of them exists in today's logs (none was found), and the shapes the bats file plants do end in `?`." · r2: "Covers shapes the script passes over in silence, one of them in real logs; does not dispute the shapes it does check (Claim 22), nor establish that this list is complete."

**Real loops.** Six agents have a recorded compaction call with usage but no `compact_boundary` row, the only sign the script looks for (`row.get("subtype") == "compact_boundary"`, `scripts/loop-spend.py:94`). Four root loops therefore print a plain total with no `+`, although a logged call of about 0.33M raw is left out:

| Loop | Printed | Left out, weighted |
|---|---|---|
| a271a47084ee054a6 | 4.64M | 0.078M |
| af5a07cd7d595653f | 4.16M | 0.065M |
| ac9474f21c5019c97 | 4.54M | 0.062M |
| ace694fac8eb4f437 | 3.09M | 0.061M |

That is 1.4% to 2.0% of each weighted figure.

**Synthetic shapes.** Each of these printed `spent 1.00M weighted (1.00M raw), 1 agent` with exit 0:

- A row of an unknown `type` that carries usage, beside known rows. `if row.get("type") != "assistant":` (`scripts/loop-spend.py:96`) skips it, and `?` comes only when a finished agent has no assistant row at all.
- A renamed compaction row.
- A new token count inside a nested usage object, or a top-level usage key that does not end in `_tokens`.
- An agent whose `parentAgentId` names an agent with no meta. It is filed under that name (`children.setdefault(parent, []).append(ident)`, `scripts/loop-spend.py:126`), never reached and never reported.

The commit message's "a log shape it does not know prints '?'" is the same claim with the same exceptions.

Executed: `python3 -I s7.py`; exit 0; 2026-12-28T19:56:13-08:00. `bash err.sh`; exit 0; 2026-12-28T19:56:26-08:00.

**Evidence:** `scripts/loop-spend.py:88-146`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:47-118`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:135-181`

---

## Claim 13: "The API repeats some of them in nested objects (output_tokens_details), which add nothing"

**Location:** `scripts/loop-spend.py:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the nested fields in about 114,000 logged assistant rows; does not cover fields added later (Claim 10).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `output_tokens_details.thinking_tokens` and `iterations` in the local agent logs; does not establish the API's contract or a future nested field." · r2: "Covers `output_tokens_details` and the other nested objects in this machine's agent logs; does not establish the API's written contract (docs not consulted, no network)."

`thinking_tokens` never exceeds `output_tokens`, and every one-entry `iterations` list adds up to the top-level counts (114,326 rows in the first run) (paraphrased — no quote available because these are counts over all logs).

Executed: `python3 -I s6.py`; exit 0; 2026-12-28T19:55:48-08:00. `python3 -I survey.py`; exit 0; 2026-12-28T19:56:26-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:18-45`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:183-207`

---

## Claim 14: "A request made of several model calls lists them here, and the top-level counts leave some kinds out (a compaction's, for one)."

**Location:** `scripts/loop-spend.py:62-63`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the absence of any example in the logs; the script's response (print `?`) is covered by its test; does not contradict the comment.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "Covers what the local logs show; does not establish the API behavior the comment describes." · r2: "Covers the absence of any multi-step request in the logs here; does not establish what the API's top-level counts leave out when there is one."

Every non-empty `iterations` list here has exactly one entry, of type `message`, so no row shows the case described. Checking it needs the API documentation, and this review has no network.

Executed: `python3 -I survey.py`; exit 0; 2026-12-28T19:56:26-08:00.

**Evidence:** `scripts/loop-spend.py:62-67`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:183-207`

---

## Claim 15: "One message is logged once per content block"

**Location:** `scripts/loop-spend.py:103`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all agent logs here; does not establish that repeated rows can never carry different usage, a case the script's `max` handles.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers repeated IDs in real logs and the de-duplication; does not establish the fork half of the sentence (Claim 13b)." · r2: "Covers all agent logs on this machine; does not establish anything about main-session transcripts."

No assistant row has more than one content block, about 40,000 message IDs span several rows, and the usage is the same on every row of an ID (paraphrased — no quote available because these are counts over all logs).

Executed: `python3 -I survey.py`; exit 0; 2026-12-28T19:56:26-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:183-207`

---

## Claim 16: "a forked agent's log starts with its parent's lines"

**Location:** `scripts/loop-spend.py:103-104`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the absence of forked agents here; the count-once rule itself works (test 1); does not say the comment is wrong.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "Covers the logs on this machine; does not establish how Claude Code logs a fork." · r2: "Covers the absence of forked agents in this machine's logs; does not establish how a fork is logged. The script's de-duplication across the tree itself works (the first test in `test/scripts/loop-spend.bats`)."

No message ID occurs in two logs of the same folder. The 577 IDs found in more than one log are all shared between two session folders. No agent here is of a fork type: they are general-purpose, Explore, claude-code-guide and web-fetch (paraphrased — no quote available because it is a tally of private metadata from an earlier, uncaptured run). Needed: the log of one forked agent.

Executed: `python3 -I s2.py`; exit 0; 2026-12-28T19:56:40-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:223-228`, `test/scripts/loop-spend.bats:22-23`

---

## Claim 17: "An agent stopped before its first request has no log."

**Location:** `scripts/loop-spend.py:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stopped agents here and what the script does with a missing or empty log; does not establish why one further agent, not marked stopped, has no log.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the local logs and the handling of a missing or empty log; does not establish that every agent without a log was stopped (1 of 10 is not marked so)." · r2: "Covers stopped agents on this machine and how the script treats an unfinished agent with no log or an empty one; does not establish the cause (nothing logged says when each was stopped)."

Ten metas have no log: nine are marked `stoppedByUser`, and one foreground agent is not. No existing log lacks an assistant row. What the script does, probed:

- Unfinished child, log missing or empty: `spent 1.00M+ weighted (1.00M+ raw), 2 agents; at least: 1 not marked finished`.
- Unfinished root, log missing or empty: `? no requests logged for agent a`.
- Finished agent, log missing or empty: a `?` line, exit 1.

Executed: `python3 -I s6.py`; exit 0; 2026-12-28T19:55:48-08:00. `bash err.sh`; exit 0; 2026-12-28T19:56:26-08:00.

**Evidence:** `scripts/loop-spend.py:139-149`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:18-45`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:135-181`

---

## Claim 18: "The ID goes into a glob, so it may hold no wildcard or slash."

**Location:** `scripts/loop-spend.py:169`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the argument check and its exit code 2; does not cover characters in `CLAUDE_CONFIG_DIR`.
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none

`re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]*", argv[0])` (`scripts/loop-spend.py:170`) admits no `*`, `?`, `[`, `.` or `/`. The test passes `""`, `*`, `../x` and `-x`, and each exits 2.

Run: `timeout 100 bats test/scripts/loop-spend.bats`, cwd the worktree, exit 0, 19:55:53.

**Evidence:** `scripts/loop-spend.py:165-179`, `test/scripts/loop-spend.bats:87-91`, `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `bats test/scripts/loop-spend.bats`)

---

## Claim 19: "run `/opt/claude-workflows/scripts/loop-spend.py TASKID` (the `10.` line's task ID)"

**Location:** `skills/dev-cycle/SKILL.md:887`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ID's identity and the installed path; does not cover a loop whose folder was copied to a second session, for which the script prints `?` (12 of 301 roots).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers that task IDs are the logs' agent IDs and that step 10 records that ID; does not establish that every ID gives a total (6 depth-1 IDs exist in two session folders and print `?`)." · r2: "Covers task IDs in agent notifications on this machine and the `10.` line's format; does not establish that an ID always resolves (12 of 301 depth-1 IDs exist in two session folders and print `? 2 logs for agent`)."

All 2,075 agent task IDs found in task notifications name an agent log (paraphrased — no quote available because it is a match over private logs). Step 10 writes `(the task ID` / `the Agent call returned)` on the `10.` line (`skills/dev-cycle/SKILL.md:1646-1647`). The skill reaches another installed script by the same path: `( cd WT && bash /opt/claude-workflows/scripts/d6.sh SCRIPT ARG... )` (`skills/dev-cycle/SKILL.md:74`).

Executed: `python3 -I s6.py`; exit 0; 2026-12-28T19:55:48-08:00.

**Evidence:** `skills/dev-cycle/SKILL.md:1646-1647`, `skills/dev-cycle/SKILL.md:74`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:18-45`

---

## Claim 20: "it adds up, from Claude Code's own logs, every token the loop and the agents below it used"

**Location:** `skills/dev-cycle/SKILL.md:887-888`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what is summed: the tree walk and the sum are right, "every" is not; does not measure how many tokens headless calls add.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers which usage the script can see; does not establish how many tokens the missing part holds." · r2: "Covers what is summed; does not establish whether requests with no logged reply (102 more API requests than messages, over 75 logs) were charged."

The precise version is every token recorded in the agents' own logs. Compaction calls are left out, sometimes without a `+` (Claims 8b and 10). A `claude -p` process that a loop starts is a session of its own, which the script cannot see: it reads one folder, found by `projects.glob(f"*/*/subagents/agent-{agent}.meta.json")` (`scripts/loop-spend.py:113`).

Executed: `python3 -I s7.py`; exit 0; 2026-12-28T19:56:13-08:00.

**Evidence:** `scripts/loop-spend.py:111-146`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:47-118`

---

## Claim 21: "the notification's token figure, which is several times too low"

**Location:** `skills/dev-cycle/SKILL.md:891-892`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the ratio of weighted total to notification figure on this machine; does not separate build loops from other agents that start more than two.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers 140 depth-1 agents that started three or more agents, a stand-in for build loops; does not establish the ratio for a loop with fewer." · r3: "Covers depth-1 agents that started others, as build loops do; for an agent with no children the weighted total can be as little as 1.5 times the figure."

The direction is right, but the size is understated for a loop with review agents. For the 140 depth-1 trees of more than three agents, the weighted total is 33 times the notification's figure at the median (10th to 90th percentile 16 to 110, minimum 7). For `ad782943a64d7d163` it is about 27 times (331,230 against 9.09M). "Several times" fits a single agent's own log (median 6 times). The precise version: "often 15 to 100 times too low for a loop that starts agents".

Run: `timeout 500 python3 s9.py`, cwd SCRATCH, exit 0.

**Evidence:** `docs/reviews/execution-logs/2026-12-28-r2-loop-spend-count.log` (section `s9`)

---

## Claim 22: "W, R and AGENTS as the script prints them ... When the script is missing or prints `?` ... write `STEM spent: ? (REASON; last context N tokens), ...` ... `Spent today: N weighted`, the sum of W over the `7.` lines in this record"

**Location:** `skills/dev-cycle/SKILL.md:889-893`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the output supplies W, R, AGENTS and REASON and that the day's sum can be computed from the lines as specified; does not establish that an orchestrator follows the text, or cover exit 2, which prints neither form.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "Covers the path, the executable bit and that both failure cases have a stated line; does not establish that a session follows the text, nor what REASON is when the script is missing (the text does not say)."
**Legibility-target:** for-orchestrator-synthesis

The script prints `f"spent {weighted / 1e6:.2f}M{least} weighted "`, then the raw total and the agent count
(`scripts/loop-spend.py:158-160`), and on failure `print("? " + " ".join(str(exc).split()))`
(`scripts/loop-spend.py:177`). W is always in millions with two decimals, so it sums. A line that reads `?` has no
W, and the text gives that day `N+?`.

**Evidence:** `scripts/loop-spend.py:158-162`, `scripts/loop-spend.py:174-179`, `docs/reviews/execution-logs/loop-spend-count-r1-2026-12-28.log:110-174` (R7, R9)

---

## Claim 23: "`Spent today: N weighted`, the sum of W over the `7.` lines in this record, `N+` when one has a `+`, `N+?` when one reads `?`"

**Location:** `skills/dev-cycle/SKILL.md:892-893`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether the rule can be followed from the lines as specified; does not cover a real record, since none has a `spent:` line yet.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers that the output supplies W, R, AGENTS and REASON and that the day's sum can be computed from the lines as specified; does not establish that an orchestrator follows the text, or cover exit 2, which prints neither form." · r2: "Covers that every input is on the `7.` lines and that records are one per day; does not establish the case where one agent is continued and notified twice (its second total would include the first), nor that a session adds correctly."

Each line gives W as a figure with an optional `+`, or `?`, so the sum and its suffix are determined. `N+?` already contains the `+` when both occur. The fallback figure stays out: it `is never added to a total` (`skills/dev-cycle/SKILL.md:892`). One branch covers both failures: `When the script is missing or prints` `?` (`skills/dev-cycle/SKILL.md:890`).

**Evidence:** `skills/dev-cycle/SKILL.md:886-895`

---

## Claim 24: "the weighted tokens of up to three finished loops of that size (step 7's `spent:` lines, leaving out one that reads `?`)"

**Location:** `skills/dev-cycle/SKILL.md:1299-1300`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this line and every other description or reader of the spend line outside docs/reviews, runs and archive; roadmap lines 102-103 keep the old behaviour as the item's motive, followed by the dated "built" line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers agreement with step 7 and the other places that name the spend line; does not establish that a `+` is kept when the go question quotes a figure, which the text does not mention." · r2: "Covers every match for the spend line's wording outside `docs/reviews/`; does not cover copies installed in other repos or images."

No cycle record holds an old, unweighted `spent:` line, so step 8 cannot mix units (paraphrased — no quote available because the search of `docs/working/cycles/` has no match). Nothing else found is stale:

- The final message names only `Spent today` and its step (`skills/dev-cycle/SKILL.md:1705`).
- Decision log row 99 says only `each loop's spend is logged` (`docs/decisions/log.md:122`).
- `docs/dev-cycle.md:42` speaks of the owner's go and gives no figure (paraphrased — no quote available because the claim is the absence of a figure).
- The watch entry Q-497, which mentions `each loop's reported tokens`, is closed (`docs/working/watching.md:568-576`).

**Evidence:** `skills/dev-cycle/SKILL.md:1294-1301`, `skills/dev-cycle/SKILL.md:1705`, `docs/decisions/log.md:122`, `docs/dev-cycle.md:42`, `docs/working/watching.md:568-576`

---

## Claim 25: "SKILL.md starts no build loop before the owner's go on its brief, logs what each loop spent, …"

**Location:** `test/scripts/build-loop-orchestrator.bats:1902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the changed phrases are pinned and match the skill text; a text pin does not establish that a session follows it.
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the five test names against their assertions, and that both files' relevant tests pass; does not establish that each test fails when its check is removed (no mutation run)."

The changed pins are `leaving out one that reads` `?` for step 8 (`test/scripts/build-loop-orchestrator.bats:1910`) and, for step 7, the command, the `STEM spent:` line, `is never added to a total` and `Spent today: N weighted` (`test/scripts/build-loop-orchestrator.bats:1915`). The fallback line `STEM spent: ? (REASON; last context N tokens)` is not pinned.

Executed: `bats -f "starts no build loop before" test/scripts/build-loop-orchestrator.bats`; exit 0; 2026-12-28T19:56:50-08:00.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1902-1919`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:241-246`

---

## Claim 26: "a tree's total, what makes it 'at least', and every log shape that must end in '?' and not in a low number"

**Location:** `test/scripts/loop-spend.bats:3-4`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the header and the five test names; each name matches what its test asserts; "every" is too broad.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers whether each test checks what its name says and whether "every" holds for the script's own refusals; does not cover shapes the script itself misses (Claim 10)." · r2: "Covers the shapes tested against the script's `raise Unknown` sites and Claim 10's cases; does not rate the tests otherwise."

All five tests pass and check what they name: the whole output with `SECRET` planted, a 9M-token unrelated agent left out, both causes of `+`, missing or unplaceable logs, nine changed shapes, and the bad arguments `"" "*" "../x" "-x"`. Two `?` paths have no case (a finished agent with an empty log, a negative or boolean count), and the shapes in Claim 10 that do not end in `?` are not there either. The precise version is "the log shapes listed here".

Executed: `bats test/scripts/loop-spend.bats`; exit 0; 2026-12-28T19:56:49-08:00.

**Evidence:** `test/scripts/loop-spend.bats:37-91`, `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:230-239`

---

## Claim 27: "a real loop of 15 agents (9.09M weighted, 26.48M raw)"

**Location:** commit 428b7668, message body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the figures for agent ad782943a64d7d163 by a recount that does not import the script; the figures are right, their qualifier is missing.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** r1: "Covers both totals and agent counts, recounted without importing the script; does not establish that the author's own recount happened, or that the loop total is complete." · r2: "Covers both pairs of totals and both agent counts, recounted without importing the script; does not establish that 9.09M is complete (the script prints it as `9.09M+`, a mark the commit message leaves out)."

The recount gives 15 agents, 26,476,150 raw and 9,093,877 weighted. The script prints `9.09M+` and `26.48M+` for this loop because of one compaction, so by the commit's own rule these are "at least" figures.

Executed: `python3 -I recount.py`; exit 0; 2026-12-28T19:55:48-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:3-16`

---

## Claim 28: "the 16-agent review unit of the roadmap item (7.70M weighted, 24.05M raw, the figures the item gives)"

**Location:** commit 428b7668, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the depth-1 agents of session 6b0f3725 started before 19:00 on 2026-12-28; does not recheck the item's 3.1M notification total.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1: "Covers both totals and agent counts, recounted without importing the script; does not establish that the author's own recount happened, or that the loop total is complete." · r2: "Covers both pairs of totals and both agent counts, recounted without importing the script; does not establish that 9.09M is complete (the script prints it as `9.09M+`, a mark the commit message leaves out)."

The recount gives 16 agents, 24,048,897 raw and 7,704,025 weighted. The item gives them rounded: `24.0M raw and 7.7M weighted` (`docs/roadmap.md:102`).

Executed: `python3 -I recount.py`; exit 0; 2026-12-28T19:55:48-08:00.

**Evidence:** `docs/reviews/execution-logs/loop-spend-count-r3-2026-12-28.log:10-16`, `docs/roadmap.md:102`

---

## Claims Requiring Attention

- Claim 2: "A context compaction's own request has no usage in the log, so a loop with one reads `N+`, at least." (Incorrect, `docs/roadmap.md:104`)
- Claim 8: "A `+` after each total means "at least": the line then ends with what is missing, an agent not marked finished, or a context compaction (the log holds no usage for the request that wrote the summary)." (Mostly accurate, `scripts/loop-spend.py:17-19`)
- Claim 9: "the log holds no usage for the request that wrote the summary" (Incorrect, `scripts/loop-spend.py:18-19`)
- Claim 11: "Weighted counts each part at its list-price ratio to fresh input" (Unverifiable, `scripts/loop-spend.py:20-21`)
- Claim 12: "anything unknown that could hide tokens ends here, never in a low number" (Incorrect, `scripts/loop-spend.py:24-26`)
- Claim 14: "A request made of several model calls lists them here, and the top-level counts leave some kinds out (a compaction's, for one)." (Unverifiable, `scripts/loop-spend.py:62-63`)
- Claim 16: "a forked agent's log starts with its parent's lines" (Unverifiable, `scripts/loop-spend.py:103-104`)
- Claim 20: "it adds up, from Claude Code's own logs, every token the loop and the agents below it used" (Mostly accurate, `skills/dev-cycle/SKILL.md:887-888`)
- Claim 21: "the notification's token figure, which is several times too low" (Mostly accurate, `skills/dev-cycle/SKILL.md:891-892`)
- Claim 26: "a tree's total, what makes it 'at least', and every log shape that must end in '?' and not in a low number" (Mostly accurate, `test/scripts/loop-spend.bats:3-4`)
- Claim 27: "a real loop of 15 agents (9.09M weighted, 26.48M raw)" (Mostly accurate, commit 428b7668, message body)

## Escalations

- `scripts/loop-spend.py:24-26`, `:94-97`, `docs/roadmap.md:104` (r1, r2, r3), addressee: orchestrator. Two problems meet the owner's rule "never a low number". (a) Compaction calls are logged with their usage in `subagents/model-calls/calls.jsonl.record`, which the script does not read; four real loops print a total 1.4% to 2.0% low with no `+`. (b) Planted unknown shapes (an unknown row type with usage, a usage key not ending in `_tokens`, a parent with no files, a nested agent in a subfolder) print a low total with exit 0. The author chooses between reading the record and rewording.

## Verdict stability

28 clusters; 25 seen by more than one replicate, 5 of them with differing verdicts; agreement 20/25 (80%).

- Claim 8: r1=Verified · r2=Mostly accurate (compound) · r3=Verified
- Claim 9: r1=Verified · r2=Mostly accurate (compound) · r3=Incorrect
- Claim 11: r1=Verified (compound) · r2=Verified (compound) · r3=Unverifiable
- Claim 21: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 27: r1=Verified (compound) · r2=Verified (compound) · r3=Mostly accurate
