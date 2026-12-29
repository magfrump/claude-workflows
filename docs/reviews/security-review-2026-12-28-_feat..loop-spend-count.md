Commit: 428b7668

# Security Review — feat/loop-spend-count

**Scope:** `git diff main...HEAD` (branch diff, one commit)
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-2026-12-28-_feat..loop-spend-count.md`; threat model H1 and S1 from main's `docs/constraints.md` (the branch does not change that file)

### Trust Boundary Map

```
B1 (new): [task ID on the command line]           → [regex, exit 2]            → [glob and file paths under projects/]
B2 (new): [Claude Code session logs, with outside
           text (web pages, tool results)]        → [json.loads, shape checks] → [totals]
B3 (new): [totals or `? REASON`]                  → [the dev-cycle session]    → [cycle record, owner's go question]
```

```
S1: AGENT_ID argument       — request-time    — UNTRUSTED for path/glob sinks (copied from a record line)
S2: agent-*.jsonl rows      — runtime-mutable — UNTRUSTED for exec/print sinks (hold outside parties' text);
                                                 same-uid writable, so figures are trusted only against honest slips
S3: agent-*.meta.json       — runtime-mutable — as S2; the agent IDs taken from file names feed path construction
S4: config dir variable, HOME — deploy-time   — trusted for paths
S5: WEIGHTS, KNOWN          — code-constant   — trusted (all sinks)
```

Session logs hold private transcripts and outside text, and the script reduces them to counts. Its output goes into the cycle record and into the figure the owner reads before approving the next loop. As read, it starts no process, opens no connection and opens files for reading only. The dev cycle runs it from the root-owned `/opt/claude-workflows`, as H1 asks.

### Findings

#### 1. Some unread or unknown log shapes give a low total with exit 0

**Severity:** Low
**Location:** `scripts/loop-spend.py:94-97`, `scripts/loop-spend.py:126`
**Boundary:** B2, B3
**Move:** #5 (invert the access control model), #11 (enumerate bypasses)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```python
            if row.get("type") == "system" and row.get("subtype") == "compact_boundary":
                compactions += 1
            if row.get("type") != "assistant":
                continue
```
```python
        children.setdefault(parent, []).append(ident)
```

The shape check is a default-allow filter. A row of an unknown type is skipped, even if it carries usage, and an agent whose parent has no meta file is filed under a name the walk never reaches. The fact-check (Claim 12) ran these cases, and found four real loops whose compaction call is logged elsewhere and whose totals read 1.4% to 2.0% low with no `+`. The figure informs a spending approval, so this breaks the owner's rule "never a low number". It is Low because it is a budget figure, not an access decision, and the measured error is small.

**Recommendation:** Print `?` for a non-assistant row that carries usage and for a `parentAgentId` with no meta in the folder. For compaction calls, read `model-calls/calls.jsonl.record`, or treat its compaction entries as a reason for `+`.

#### 2. Two parse failures escape the handler, so no `?` line is printed

**Severity:** Informational
**Location:** `scripts/loop-spend.py:79-82`, `scripts/loop-spend.py:176-178`
**Boundary:** B2
**Move:** #3 (error path)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```python
    try:
        obj = json.loads(text)
    except ValueError:
        obj = None
```
```python
    except (Unknown, OSError, UnicodeDecodeError) as exc:
        print("? " + " ".join(str(exc).split()))
        return 1
```

A log line nested 2,000 levels deep raises `RecursionError`, and a 401-digit token count raises `OverflowError`. Both were run: exit 1, empty stdout, a traceback on stderr whose final line held no log text. No number is printed, so this fails closed. It does break the documented "Exit 1, one line `? REASON`", and step 7 only says what to do when the script "is missing or prints `?`". I did not search real logs for such lines.

**Recommendation:** Catch `RecursionError` beside `ValueError` in `load`, and `OverflowError` in `main`.

#### 3. An OSError reason can put an absolute path and session ID in the record

**Severity:** Informational
**Location:** `scripts/loop-spend.py:176-177`, `skills/dev-cycle/SKILL.md:891`
**Boundary:** B3
**Move:** #6 and #7 (what is serialized on the way out)
**Confidence:** High on the output, Medium that it is ever copied whole
**Legibility-target:** for-author

**Evidence:**
```python
        print("? " + " ".join(str(exc).split()))
```
```
are not known: write `STEM spent: ? (REASON; last context N tokens), TOOLS tools, MINUTES min, SIZE`, N the
```

When a finished agent's log is missing, the run printed `? [Errno 2] No such file or directory: '<config dir>/projects/<project>/<session>/subagents/agent-a.jsonl'`. Step 7 tells the session to write REASON into the record. That is a home path, a project folder name and a session ID, not a secret and not message text.

**Recommendation:** For an `OSError`, print `exc.strerror` and the file's base name.

#### 4. A same-uid agent could falsify or block the count

**Severity:** Informational
**Location:** `scripts/loop-spend.py:113`
**Boundary:** B2
**Move:** #1 (trust boundaries)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```python
    found = sorted(projects.glob(f"*/*/subagents/agent-{agent}.meta.json"))
```

A loop that edits its own logs can falsify the count, and one that plants a FIFO in place of a log makes the script hang (run under `timeout`). That needs a deliberately hostile loop: out of scope (constraints S1). H1 is not breached, since the logs are input and the logic comes from the image.

**Recommendation:** None.

### Endorsement Claims

- **Claim:** An AGENT_ID holding a slash, `..`, a glob character, a quote, a trailing newline, a non-ASCII letter or a leading dash is refused with exit 2 before any path is built, `--help` aside.
  **Location:** `scripts/loop-spend.py:170-172`
  **Evidence:** executed
  **Verified:** `a\n`, `a/../a`, `../a`, `[a]`, `**`, `é`, `-a`, `a?` and `a'; id` each exit 2; `--help` exits 0 with the help text.
  **Not verified:** how a session quotes TASKID when it types the step 7 command; the regex runs after the shell has parsed it.
  **route: code-fact-check**
- **Claim:** Planted message text did not appear in stdout on the success path, nor for invalid UTF-8, a non-JSON meta file or a missing log.
  **Location:** `scripts/loop-spend.py:176-177`
  **Evidence:** executed
  **Verified:** a marker word in the message content and in the meta file was absent from stdout in those four runs.
  **Not verified:** a usage key ending in `_tokens` is printed by name (`scripts/loop-spend.py:61`, through `repr`, which escapes newlines); I did not trace whether anything but Claude Code can name such a key.
  **route: code-fact-check**
- **Claim:** A `json.py` planted in the working directory is not imported.
  **Location:** `scripts/loop-spend.py:29`
  **Evidence:** executed
  **Verified:** run by absolute path from a folder with a planted `json.py`; normal output.
  **Not verified:** a run with `PYTHONPATH` set.
- **Claim:** A search for the `spent:` and `Spent today` text found no script or hook that parses it.
  **Location:** `skills/dev-cycle/SKILL.md:886-897`
  **Evidence:** read-static
  **Verified:** `grep` for `spent:`, `Spent today` and `loop-spend` over `scripts/` and `hooks/` matched the new script alone.
  **Not verified:** a reader that takes the whole `7.` line by its number; the search for one was not exhaustive.

The log shape check is left out of this list because it has known bypasses (finding 1).

### Primitive sweep

Primitive: file open, and path or glob construction. No exec, network, `eval` or unsafe deserialization call was seen in the script.

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/loop-spend.py:113` `projects.glob(...)` | S1, S4 | regex at line 170 | cleared: bypasses run, exit 2 |
| `scripts/loop-spend.py:119` `folder.glob("agent-*.meta.json")` | S4 | fixed pattern | cleared |
| `scripts/loop-spend.py:121` `path.read_text` | S3 | result of the glob | cleared: read only |
| `scripts/loop-spend.py:127` `folder.glob("agent-*.jsonl")` | S4 | fixed pattern | cleared: names only |
| `scripts/loop-spend.py:141` log path, opened at `:91` | S3 | ID from a file name in the same folder, so no slash | cleared: read only; finding 3 for its error text |
| `scripts/loop-spend.py:80` `json.loads` | S2, S3 | `ValueError` handler | finding 2 |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Low total with exit 0 for some log shapes | Low | B2, B3 | `scripts/loop-spend.py:94-97`, `:126` | High |
| 2 | Two parse failures print no `?` line | Informational | B2 | `scripts/loop-spend.py:79-82`, `:176-178` | High |
| 3 | Path and session ID in an OSError reason | Informational | B3 | `scripts/loop-spend.py:176-177` | High / Medium |
| 4 | Same-uid log tampering, out of scope (constraints S1) | Informational | B2 | `scripts/loop-spend.py:113` | High |

### Overall Assessment

The change adds a small read-only script that turns private logs into counts, and step 7 runs it from the root-owned copy. There is no Critical, High or Medium finding and no architectural problem. The most important fix is finding 1: the shape check should refuse what it does not know, as its docstring says. Findings 1 to 3 can be fixed in place. No findings above Low within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to the output path below, structured per the security-reviewer skill.
- Answered: yes, report saved
- Out of scope: a deliberately hostile same-uid loop (constraints S1); accuracy of the price weights
- Escalate: nothing new; finding 1 rests on the fact-check's existing escalation
