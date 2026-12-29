#!/usr/bin/env python3
"""loop-spend: add up the tokens one agent, and every agent below it, really used.

Step 7 of skills/dev-cycle/SKILL.md runs this for a finished build loop. A task
notification's own figure is the size of the agent's last context and leaves out
the agents it started. Read-only; prints counts, never message text.

Usage: loop-spend.py AGENT_ID        (the task ID the Agent call returned)

Reads Claude Code's own logs, $CLAUDE_CONFIG_DIR (default ~/.claude), below it
projects/PROJECT/SESSION/subagents/: agent-ID.jsonl (one JSON object a line) and
agent-ID.meta.json, whose parentAgentId names the agent that started a nested one.

Exit 0, two lines:
  spent 7.70M weighted (24.00M raw), 17 agents
  parts: input N, cache write 5m N, cache write 1h N, cache read N, output N
A `+` after each total means "at least": the line then ends with what is missing,
an agent not marked finished, or a context compaction (the log holds no usage for
the request that wrote the summary).
Raw is the plain sum. Weighted counts each part at its list-price ratio to fresh
input (WEIGHTS), the scale of docs/working/research-2026-11-11-cycle-token-cost.md
but with one-hour cache writes at 2. It compares loops on one model; it is no bill.

Exit 1, one line `? REASON`: the logs are missing or not in the shape above. The
format is Claude Code's own and may change, so anything unknown that could hide
tokens ends here, never in a low number. Exit 2: bad arguments.
"""

import json
import os
import re
import sys
from pathlib import Path

WEIGHTS = {"input": 1, "cache write 5m": 1.25, "cache write 1h": 2,
           "cache read": 0.1, "output": 5}
# The token counts a usage object is known to hold. The API repeats some of them in
# nested objects (output_tokens_details), which add nothing; a new top-level one might.
KNOWN = {"input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens",
         "output_tokens"}
KNOWN_WRITES = {"ephemeral_5m_input_tokens", "ephemeral_1h_input_tokens"}


class Unknown(Exception):
    """The logs cannot be read as a full count."""


def count(obj, key):
    n = obj.get(key)
    if type(n) is not int or n < 0:  # bool is an int subclass, so no isinstance
        raise Unknown(f"no usable {key} in a usage record")
    return n


def usage_parts(usage):
    """One request's tokens, in WEIGHTS order."""
    if not isinstance(usage, dict):
        raise Unknown("an assistant message with no usage record")
    new = {k for k in usage if k.endswith("_tokens")} - KNOWN
    if new:
        raise Unknown(f"unknown token count {sorted(new)[0]!r}")
    # A request made of several model calls lists them here, and the top-level counts
    # leave some kinds out (a compaction's, for one).
    steps = usage.get("iterations") or []
    if not isinstance(steps, list) or len(steps) > 1 or any(
            not isinstance(s, dict) or s.get("type") != "message" for s in steps):
        raise Unknown("a request made of several model calls")
    writes = usage.get("cache_creation")
    if not isinstance(writes, dict) or set(writes) != KNOWN_WRITES:
        raise Unknown("cache writes not split into 5-minute and 1-hour ones")
    w5, w1h = (count(writes, f"ephemeral_{t}_input_tokens") for t in ("5m", "1h"))
    if w5 + w1h != count(usage, "cache_creation_input_tokens"):
        raise Unknown("cache writes that do not add up")
    return (count(usage, "input_tokens"), w5, w1h,
            count(usage, "cache_read_input_tokens"), count(usage, "output_tokens"))


def load(text, what):
    try:
        obj = json.loads(text)
    except ValueError:
        obj = None
    if not isinstance(obj, dict):
        raise Unknown(f"{what} is not a JSON object")
    return obj


def read_log(path, messages):
    """Add the log's requests to MESSAGES, by message ID; return (requests, compactions)."""
    requests = compactions = 0
    with open(path, encoding="utf-8") as lines:
        for line in lines:
            row = load(line, f"a line of {path.name}")
            if row.get("type") == "system" and row.get("subtype") == "compact_boundary":
                compactions += 1
            if row.get("type") != "assistant":
                continue
            message = row.get("message")
            ident = message.get("id") if isinstance(message, dict) else None
            if not isinstance(ident, str) or not ident:
                raise Unknown("an assistant message with no ID")
            parts = usage_parts(message.get("usage"))
            # One message is logged once per content block, and a forked agent's log
            # starts with its parent's lines, so an ID counts once in the whole tree.
            old = messages.get(ident, parts)
            messages[ident] = tuple(map(max, old, parts))
            requests += 1
    return requests, compactions


def spend(agent, projects):
    """The two output lines for AGENT."""
    found = sorted(projects.glob(f"*/*/subagents/agent-{agent}.meta.json"))
    if len(found) != 1:
        raise Unknown(f"{len(found)} logs for agent {agent} under {projects}")
    folder = found[0].parent

    metas, children = {}, {}
    for path in folder.glob("agent-*.meta.json"):
        ident = path.name[len("agent-"):-len(".meta.json")]
        meta = metas[ident] = load(path.read_text(encoding="utf-8"), path.name)
        depth, parent = meta.get("spawnDepth"), meta.get("parentAgentId")
        # An agent that cannot be placed may be one of ours.
        if type(depth) is not int or (depth > 1 and not isinstance(parent, str)):
            raise Unknown(f"{path.name} does not say which agent started it")
        children.setdefault(parent, []).append(ident)
    for path in folder.glob("agent-*.jsonl"):
        if path.name[len("agent-"):-len(".jsonl")] not in metas:
            raise Unknown(f"{path.name} has no .meta.json")

    messages, seen, todo = {}, set(), [agent]
    compactions = unfinished = 0
    while todo:
        ident = todo.pop()
        if ident in seen:
            continue
        seen.add(ident)
        todo += children.get(ident, [])
        finished = metas[ident].get("finished") is True
        unfinished += not finished
        log = folder / f"agent-{ident}.jsonl"
        # An agent stopped before its first request has no log.
        requests, compacted = read_log(log, messages) if finished or log.exists() else (0, 0)
        if finished and not requests:
            raise Unknown(f"no assistant messages in {log.name}")
        compactions += compacted

    if not messages:
        raise Unknown(f"no requests logged for agent {agent}")
    totals = dict(zip(WEIGHTS, map(sum, zip(*messages.values()))))
    weighted = sum(n * WEIGHTS[part] for part, n in totals.items())
    missing = []
    if unfinished:
        missing.append(f"{unfinished} not marked finished")
    if compactions:
        missing.append(f"{compactions} compaction{'s' * (compactions > 1)} not counted")
    least = "+" if missing else ""
    return (f"spent {weighted / 1e6:.2f}M{least} weighted "
            f"({sum(totals.values()) / 1e6:.2f}M{least} raw), "
            f"{len(seen)} agent{'s' * (len(seen) > 1)}"
            + (f"; at least: {', '.join(missing)}" if missing else "")
            + "\nparts: " + ", ".join(f"{part} {n:,}" for part, n in totals.items()))


def main(argv):
    if argv in (["-h"], ["--help"]):
        print(__doc__.strip())
        return 0
    # The ID goes into a glob, so it may hold no wildcard or slash.
    if len(argv) != 1 or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]*", argv[0]):
        print("usage: loop-spend.py AGENT_ID", file=sys.stderr)
        return 2
    config = os.environ.get("CLAUDE_CONFIG_DIR") or Path.home() / ".claude"
    try:
        print(spend(argv[0], Path(config) / "projects"))
    except (Unknown, OSError, UnicodeDecodeError) as exc:
        print("? " + " ".join(str(exc).split()))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
