Commit: 956dae67

# Security Review: fix/spend-figures-one-meaning

**Scope:** `git diff main...HEAD`; `scripts/loop-spend.py` read whole
**Date:** 2026-12-29
**Based on:** fc-summary3.md. I read the diffs of earlier review reports only through a pattern scan for leaked text, not as reviews.

### Trust Boundary Map

```
B1: [task ID from the 10. line]        → [main(): fullmatch]              → [lookup key and log file name]
B2: [session logs of every project]    → [find_tree / read_metas / load]  → [counts, or `? REASON`]
B3: [stdout, `? REASON`]               → [agent copies it, step 7]        → [committed cycle record]
B4: [real logs seen by the author]     → [counts only]                    → [tests, research doc] 
```

```
S1: AGENT_ID argument   request-time     UNTRUSTED for paths; checked at the entry
S2: log rows, .meta.json, file names (now of all projects)
                        runtime-mutable  UNTRUSTED for output and paths; trusted for availability
S3: CLAUDE_CONFIG_DIR   deploy-time      trusted
```

The diff widens B2. The script now parses every session's `.meta.json`, where it used to parse one folder's. From the folders that are not tied to the build it keeps only agent IDs, starter IDs and folder paths. A hostile author is out of scope (constraints S1).

### Findings

#### 1. A nested agent's record that appears mid-run ends in a traceback, not `? REASON`

**Severity:** Informational
**Location:** `scripts/loop-spend.py:251` (`find_tree`), with the handlers at `scripts/loop-spend.py:323-331` (`main`)
**Boundary:** B2
**Move:** 4 (check-to-use gap), 3 (error path)
**Confidence:** High on the mechanism (reproduced); Low on how often it happens
**Legibility-target:** the agent running step 7

Evidence, verbatim: `while more := set().union(*(logged[ident] for ident in tree)) - set(folders):`

`logged` is filled once, at line 236. `read_metas(folders)` at line 253 lists the folders again. If a record of an agent below this one lands between the two, `tree` holds an ID that `logged` lacks. The next pass of the loop then raises `KeyError`, which `main` does not catch. I reproduced it by adding `agent-new.meta.json` just before `read_metas` ran: `race uncaught KeyError 'new'`.

It needs an agent below the build to start while the script runs, so mostly a build that is dropped or taken over while still running.

It fails safe:
- No figure is printed and the exit code is not 0. Step 7 already turns that into `?` ("still prints `?` or exits with anything but 0").
- A traceback shows the script's own path, source lines and an agent ID. It shows no message text.

Two small costs remain. The docstring's "Exit 1, one line `? REASON`" does not hold here, and step 7's retry is worded only for "when it prints `?`".

**Recommendation:** optional. Use `logged.get(ident, ())` at line 251: `tree` already has the agent, and its folder is already in `folders`. Or raise `Unknown`. It does not need to hold the merge.

No other findings.

### Endorsement Claims

- **Claim:** `[unverified — submitted as claim]` An ID argument with a slash, wildcard, newline, shell character, leading `-` or nothing in it exits 2, and only the usage line is printed.
  **Location:** `scripts/loop-spend.py:317`
  **Evidence:** executed
  **Verified:** ten arguments: `../x`, `*`, `ro?t`, `root\n`, the empty string, `-x`, `a/b`, `root;id`, `[r]oot`, `_x`. Each gave exit 2 and did not echo the argument.
  **Not verified:** how the agent quotes TASKID in its shell command. The step 7 search yields it as `\w+`.
  **route: code-fact-check**

- **Claim:** `[unverified — submitted as claim]` For ten malformed-log layouts, the script's output held neither the planted message text nor the project folder's name.
  **Location:** `scripts/loop-spend.py:323-331`
  **Evidence:** executed
  **Verified:** a bad line, bad UTF-8, a bad record in a second folder, a log that is a directory, a missing log, an unreadable log, deep nesting, an odd file name, a non-UTF-8 file name, and folders that disagree on the starter. Each gave exit 1 and one `? REASON` line.
  **Not verified:** text inside a file name or an unknown usage key. By design these are quoted, up to 60 characters (line 229) and 40 characters (line 93), as on main.
  **route: code-fact-check**

- **Claim:** A pattern scan of the diff's added lines found no session UUID, long agent ID, email address, key prefix, home path or real project folder.
  **Location:** whole diff
  **Evidence:** executed
  **Verified:** the only hits were the made-up `projects/-work/session-N` paths in `test/scripts/loop-spend.bats`. The research doc gives counts for real logs.
  **Not verified:** prose paraphrased from a transcript, which a pattern scan would miss.

### Primitive sweep

Primitive: file open or path built from input

| Call site in `scripts/loop-spend.py` | Source | Guard | Disposition |
|---|---|---|---|
| `:127` `read_log` | S1, S2 | S1 checked at `:317`; the ID must also have a record in the folder | cleared |
| `:168` `read_compactions` | S2 | fixed name, exact listing check at `:166` | cleared |
| `:212` `read_metas` | S2 | paths from a listing | cleared |
| `:236` `find_tree` glob | S3 | constant pattern; the ID is no longer in it | cleared |
| `:242` `find_tree` read | S2 | paths from a listing; `parentAgentId` is used as a lookup key, not as a path | cleared |

The script has no exec, network or write call. The step 7 search is a fixed command with no value put into it.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A record that appears mid-run gives a traceback, not `?` | Informational | B2 | `scripts/loop-spend.py:251` | High (mechanism) |

### Overall Assessment

I found nothing that blocks landing. The script is read-only, and its wider reading does not widen what it prints. The one finding fails safe and has a one-line fix. Beyond that: no findings within the code paths read; endorsement claims pending execution verification.

### Goal-Alignment Note

- **Success criterion:** "a critique structured per the security-reviewer skill, each finding with severity, location, verbatim evidence, confidence and a Legibility-target tag."
- **Answered:** the ID argument, what the errors print, private text in the tests and docs, and the wider reading of logs.
- **Out of scope:** hostile authors (S1), whether the counts are right, performance, and the items already decided in the override log.
- **Escalate:** nothing.

My probe and a copy of the old script are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/sec3/`. No process is left running, and the worktree is clean.
