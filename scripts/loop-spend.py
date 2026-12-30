#!/usr/bin/env python3
"""loop-spend: add up the tokens one agent, and every agent below it, really used.

Step 7 of skills/dev-cycle/SKILL.md runs this for each ended run of a build. A task
notification's own figure is the size of the agent's last context and leaves out
the agents it started. Read-only; prints counts, never message text.

Usage: loop-spend.py AGENT_ID        (the task ID the Agent call returned)

Reads Claude Code's own logs, $CLAUDE_CONFIG_DIR (default ~/.claude), below it
projects/PROJECT/SESSION/subagents/: agent-ID.jsonl (one JSON object a line) and
agent-ID.meta.json, whose parentAgentId names the agent that started a nested one.
A context compaction's own request is logged apart, in model-calls/calls.jsonl.record.
A headless `claude -p` that an agent runs is a session of its own and is not counted.
An agent that several sessions logged (a copy, or one that went on in another) gets one
total from all their folders, each request and compaction counted once. A folder is found
by an agent's file name or readable .meta.json; one that neither ties to the agent, or that
cannot be listed, passes unseen.

Exit 0, two lines:
  spent 7.70M weighted (24.00M raw), 17 agents
  parts: input N, cache write 5m N, cache write 1h N, cache read N, output N
A `+` after each total means "at least": the line then ends with what is missing,
an agent not marked finished, or a compaction whose usage is not logged (an aborted
one, or one by a Claude Code older than that file).
Raw is the plain sum. Weighted counts each part at its list-price ratio to fresh
input (WEIGHTS), the scale of docs/working/research-2026-11-11-cycle-token-cost.md
but with one-hour cache writes at 2. It compares loops on one model; it is no bill.

Exit 1, one line `? REASON`: the logs are missing or not in the shape above. The
format is Claude Code's own and may change, so an unknown file, top-level usage count,
row type that carries usage, or parent agent ends here and not in a low number; so do
folders that disagree on who started an agent, or on whether it finished when no times
show which log is newest.
A new count inside a known field or row type may pass unseen (one in `cache_creation`, or
a new kind of `iterations` step, does not). Exit 2: bad arguments.
"""

import json
import os
import re
import sys
from pathlib import Path

WEIGHTS = {"input": 1, "cache write 5m": 1.25, "cache write 1h": 2,
           "cache read": 0.1, "output": 5}
# What a usage object is known to hold. output_tokens_details splits output_tokens and
# adds nothing; a new field with a number in it might.
KNOWN = {"input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens",
         "output_tokens", "output_tokens_details", "cache_creation", "iterations",
         "server_tool_use", "service_tier", "speed", "inference_geo", "fallback_credit"}
# Row types that hold no request's usage of their own (an `attachment` row can repeat a
# nested agent's totals from its notification; that agent's log is read itself).
KNOWN_ROWS = {"user", "system", "attachment", "data-flow-records", "api-request",
              "api-request-shape", "api-request-blob"}
KNOWN_WRITES = {"ephemeral_5m_input_tokens", "ephemeral_1h_input_tokens"}
AGENT_FILE = re.compile(r"agent-(.+?)(\.meta\.json|\.jsonl)")


class Unknown(Exception):
    """The logs cannot be read as a full count."""


def count(obj, key):
    n = obj.get(key)
    if type(n) is not int or n < 0:  # bool is an int subclass, so no isinstance
        raise Unknown(f"no usable {key} in a usage record")
    return n


def holds(value, test):
    """Whether TEST passes for VALUE or anything nested in it."""
    if test(value):
        return True
    inner = value.values() if isinstance(value, dict) else value
    return isinstance(value, (dict, list)) and any(holds(v, test) for v in inner)


def is_count(value):
    return type(value) in (int, float) and value != 0


def has_usage(value):
    return isinstance(value, dict) and "usage" in value


def usage_parts(usage):
    """One request's tokens, in WEIGHTS order."""
    if not isinstance(usage, dict):
        raise Unknown("a request with no usage record")
    new = [k for k in usage if k not in KNOWN and holds(usage[k], is_count)]
    if new:
        raise Unknown(f"unknown count {min(new)[:40]!r} in a usage record")
    # The model calls one request was made of. Only a single plain one has been seen; the
    # top-level counts may not cover any other kind.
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
    """Add the log's requests to MESSAGES, by message ID.

    Return (requests, {compaction marks}, time of the newest row or None). A mark is its
    row's ID, the same in a copy; read_compactions() adds the usage.
    """
    requests, marks, newest = 0, set(), None
    with open(path, encoding="utf-8") as lines:
        for number, line in enumerate(lines):
            row = load(line, f"a line of {path.name}")
            uuid, when = row.get("uuid"), row.get("timestamp")
            if isinstance(when, str):  # always UTC in one format, so text order is time order
                newest = max(newest or when, when)
            if row.get("type") == "system" and row.get("subtype") == "compact_boundary":
                marks.add(uuid if isinstance(uuid, str) else (path, number))
            if row.get("type") != "assistant":
                if row.get("type") not in KNOWN_ROWS and holds(row, has_usage):
                    raise Unknown("an unknown kind of row that carries usage")
                continue
            message = row.get("message")
            ident = message.get("id") if isinstance(message, dict) else None
            if not isinstance(ident, str) or not ident:
                raise Unknown("an assistant message with no ID")
            parts = usage_parts(message.get("usage"))
            # One message is logged once per content block, and a log copied from another
            # repeats its messages, so an ID counts once in the whole tree.
            old = messages.get(ident, parts)
            messages[ident] = tuple(map(max, old, parts))
            requests += 1
    return requests, marks, newest


def read_compactions(folders, agents, messages):
    """Add the compaction requests of AGENTS, logged in FOLDERS, to MESSAGES.

    Return ({agent: requests added}, {agent: requests with no usage logged}). A request is
    a row with what was sent, whose `runs` name the agent (none for the main session's
    own; "model-calls" is the summary prompt), and later a row with what came back, linked
    through parentUuid.
    """
    counted, unlogged = {}, {}
    owner = {}  # row uuid: the agent of the call it belongs to, or None
    for folder in folders:
        calls = folder / "model-calls"
        if not calls.exists():  # nothing compacted, or an older Claude Code
            continue
        if [p.name for p in calls.iterdir()] != ["calls.jsonl.record"]:
            raise Unknown("an unknown file in model-calls")
        with open(calls / "calls.jsonl.record", encoding="utf-8") as lines:
            for line in lines:
                read_call(load(line, "a line of calls.jsonl.record"),
                          agents, messages, owner, counted, unlogged)
    return counted, unlogged


def read_call(row, agents, messages, owner, counted, unlogged):
    """Take in one row of a compaction record (see read_compactions)."""
    uuid, parent, call = row.get("uuid"), row.get("parentUuid"), row.get("attachment")
    if not isinstance(uuid, str):
        raise Unknown("a row with no ID in calls.jsonl.record")
    if uuid in owner:  # a copy of a row already read
        return
    if not isinstance(call, dict):
        owner[uuid] = owner.get(parent)
        return
    if "sent" in call:
        try:
            names = {run.get("agentId") for run in call["sent"]["from"]["runs"]}
            names -= {None, "model-calls"}
        except (KeyError, TypeError, AttributeError):
            names = None
        if names is None or len(names) > 1:
            raise Unknown("a compaction that does not say whose it is")
        agent = owner[uuid] = names.pop() if names else None
        unlogged[agent] = unlogged.get(agent, 0) + 1
        return
    came = call.get("came")
    if not isinstance(came, dict) or parent not in owner:
        raise Unknown("an unknown kind of row in calls.jsonl.record")
    agent = owner[uuid] = owner[parent]
    if agent in agents and came.get("usage") is not None:
        messages[f"compaction {uuid}"] = usage_parts(came["usage"])
        counted[agent] = counted.get(agent, 0) + 1
        unlogged[agent] -= 1


def read_metas(folders):
    """Who is logged in FOLDERS: ({agent: {folder: marked finished}}, {agent: [started]})."""
    metas, starter, children = {}, {}, {}
    for folder in folders:
        for path in folder.glob("agent-*.meta.json"):
            ident = path.name[len("agent-"):-len(".meta.json")]
            meta = load(path.read_text(encoding="utf-8"), path.name)
            depth, parent = meta.get("spawnDepth"), meta.get("parentAgentId")
            if type(depth) is not int or not isinstance(parent, str if depth > 1 else (str, type(None))):
                raise Unknown(f"{path.name} does not say which agent started it")
            if starter.setdefault(ident, parent) != parent:
                raise Unknown(f"two folders disagree on which agent started agent-{ident}")
            metas.setdefault(ident, {})[folder] = meta.get("finished") is True
    for ident, parent in starter.items():
        children.setdefault(parent, []).append(ident)
    # An agent that cannot be placed may be one of ours.
    lost = children.keys() - metas.keys() - {None}
    if lost:
        raise Unknown(f"agent-{children[min(lost)][0]} was started by an agent with no .meta.json")
    for folder in folders:
        for path in folder.iterdir():
            ident = AGENT_FILE.fullmatch(path.name)
            if not (ident and folder in metas.get(ident[1], ())) and path.name != "model-calls":
                raise Unknown(f"{path.name[:60]} is not a file of a known agent")
    return metas, children


def find_tree(agent, projects):
    """AGENT and all below it, as {agent: {folder: marked finished}}, and their folders."""
    logged = {}  # agent: the folders with a file of it, or of an agent it started
    for path in projects.glob("*/*/subagents/agent-*"):
        ident, parent = AGENT_FILE.fullmatch(path.name), None
        if not ident:
            continue
        if ident[2] == ".meta.json":
            try:
                parent = json.loads(path.read_text(encoding="utf-8")).get("parentAgentId")
            except (OSError, ValueError, AttributeError, RecursionError):
                pass  # another session may be writing it; read_metas() refuses it in our folders
        for name in {ident[1], parent if isinstance(parent, str) else ident[1]}:
            logged.setdefault(name, set()).add(path.parent)
    if agent not in logged:
        raise Unknown(f"0 logs for agent {agent}")
    folders, tree = [], {agent}
    # A folder can show more agents of the tree, and those more folders.
    while more := set().union(*(logged.get(ident, ()) for ident in tree)) - set(folders):
        folders = sorted(more.union(folders))
        metas, children = read_metas(folders)
        tree, todo = set(), [agent]
        while todo:
            ident = todo.pop()
            if ident not in tree:
                tree.add(ident)
                todo += children.get(ident, [])
    return {ident: metas[ident] for ident in tree}, folders


def read_agent(ident, copies, messages):
    """Add one agent's requests from all its COPIES; return (finished, {compaction marks})."""
    marks, ends = set(), {}
    for folder, finished in copies.items():
        log, ends[folder] = folder / f"agent-{ident}.jsonl", None
        if finished or log.exists():  # one stopped before its first request has no log
            added, marked, ends[folder] = read_log(log, messages)
            if finished and not added:
                raise Unknown(f"no assistant messages in {log.name}")
            marks |= marked
    # When only some are marked finished, the newest log says; a copy ends where its source does.
    if len(set(copies.values())) > 1:
        if None in ends.values():
            raise Unknown(f"no times to show which log of agent-{ident} is newest")
        newest = max(ends.values())
        copies = {folder: done for folder, done in copies.items() if ends[folder] == newest}
    return any(copies.values()), marks


def spend(agent, projects):
    """The two output lines for AGENT."""
    tree, folders = find_tree(agent, projects)
    messages, compactions, unfinished = {}, {}, 0
    for ident, copies in tree.items():
        finished, compactions[ident] = read_agent(ident, copies, messages)
        unfinished += not finished
    if not messages:
        raise Unknown(f"no requests logged for agent {agent}")
    counted, unlogged = read_compactions(folders, tree, messages)
    # An agent's log marks each compaction it went through, and a request may lack its mark
    # (the summary was made and not used), so each side can show one the other misses; one
    # of each in the same agent cancels out and is not seen, and so does a request
    # answered twice beside one never answered.
    uncounted = sum(max(0, unlogged.get(ident, 0), len(marks) - counted.get(ident, 0))
                    for ident, marks in compactions.items())
    totals = dict(zip(WEIGHTS, map(sum, zip(*messages.values()))))
    weighted = sum(n * WEIGHTS[part] for part, n in totals.items())
    missing = []
    if unfinished:
        missing.append(f"{unfinished} not marked finished")
    if uncounted:
        missing.append(f"{uncounted} compaction{'s' * (uncounted > 1)} not counted")
    least = "+" if missing else ""
    return (f"spent {weighted / 1e6:.2f}M{least} weighted "
            f"({sum(totals.values()) / 1e6:.2f}M{least} raw), "
            f"{len(tree)} agent{'s' * (len(tree) > 1)}"
            + (f"; at least: {', '.join(missing)}" if missing else "")
            + "\nparts: " + ", ".join(f"{part} {n:,}" for part, n in totals.items()))


def main(argv):
    if argv in (["-h"], ["--help"]):
        print(__doc__.strip())
        return 0
    # The ID is part of a file name, so it may hold no slash.
    if len(argv) != 1 or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]*", argv[0]):
        print("usage: loop-spend.py AGENT_ID", file=sys.stderr)
        return 2
    config = os.environ.get("CLAUDE_CONFIG_DIR") or Path.home() / ".claude"
    try:
        print(spend(argv[0], Path(config) / "projects"))
    except Unknown as exc:
        print("? " + " ".join(str(exc).split()))
        return 1
    except OSError as exc:  # its own text would put the full path in the cycle's record
        print(f"? {Path(exc.filename or '').name}: {exc.strerror}")
        return 1
    except (ValueError, TypeError, RecursionError, OverflowError) as exc:
        print(f"? a log that cannot be read: {type(exc).__name__}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
