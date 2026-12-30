Commit: 956dae67

Two of the four claims cannot be written down as submitted: S1 needs one exception, and half of S2 is refuted. S3 and S4 hold within the scopes below. Every failure I found also happens on main, so none is a regression from this branch.

All runs were on made-up folders unless noted. Cwd was WT, Python 3.11.2, times 2026-12-30 UTC, each harness exit 0. SUB3 = /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/sub3
- 01:51:03Z `timeout 110 python3 SUB3/probe.py scripts/loop-spend.py SUB3/old.py` > SUB3/probe.out (old.py is main's script)
- 01:51:22Z `timeout 100 python3 SUB3/real.py scripts/loop-spend.py SUB3/old.py 50` > SUB3/real.out (real logs, counts only)
- 01:51:48Z `timeout 60 python3 SUB3/strict.py scripts/loop-spend.py SUB3/old.py` > SUB3/strict.out

**S1. Bad ID argument exits 2 with only the usage line: Mostly accurate** (Confidence High; executed; Behavioral / Error-handling)
- Location: scripts/loop-spend.py:312-319. `if len(argv) != 1 or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]*", argv[0]):`
- 35 of the 37 bad arguments tried gave exit 2, empty stdout and exactly `usage: loop-spend.py AGENT_ID` on stderr. They cover empty, slash, wildcards, newline (trailing too), shell characters, `-`, `--`, `-x` and `--version`.
- Exception: `-h` and `--help` begin with "-" but print the docstring and exit 0 (:313 `if argv in (["-h"], ["--help"]):`).
- Precise version: "... a leading '-' other than exactly `-h` or `--help` ...; the usage line goes to stderr."
- Scope: covers a single argument, plus 0 or 2 arguments (exit 2). Does not establish that a well-formed but wrong ID is caught here (that is `? 0 logs`, exit 1).
- Evidence: scripts/loop-spend.py:312-319; SUB3/probe.out, "== S1".

**S2a. No message text or project folder name in the output for malformed logs: Verified** (Confidence Medium; executed; Error-handling)
- Location: scripts/loop-spend.py:323-331. `print(f"? {Path(exc.filename or '').name}: {exc.strerror}")` keeps only the last path part.
- About 50 malformed logs, .meta.json files and compaction records, with marker strings in the text and the project name: neither marker appeared on stdout or stderr, even in the tracebacks of S2b.
- Scope: covers malformed content, a log that is a directory or unreadable, and deep nesting. Does not establish that nothing from a log is printed: an unknown usage key is echoed up to 40 characters (:93), and so are file names.
- Known leak outside that scope: an unreadable .meta.json with a non-UTF-8 file name, under a strict UTF-8 stdout, gives a traceback on stderr that contains the project folder name.
- Evidence: scripts/loop-spend.py:87-93, 110-117, 312-332; SUB3/probe.out, "== S2"; SUB3/strict.out.

**S2b. Always one `? REASON` line with exit 1: Incorrect** (Confidence High; executed; Error-handling)
- Location: scripts/loop-spend.py:323-331. The handlers catch `Unknown`, `OSError` and `(ValueError, RecursionError, OverflowError)`, not `TypeError`.
- Counterexample 1: a log row `{"type":["x"]}` (or an object as type) fails at :136 `row.get("type") not in KNOWN_ROWS`. Counterexample 2: a compaction row whose `parentUuid` is a list fails at :183 `owner.get(parent)` or :197 `parent not in owner`. Each gives empty stdout, a `TypeError: unhashable type` traceback on stderr, and exit 1.
- Some odd rows are not refused at all: a row with no `type`, or a list as `timestamp`, gave exit 0 and a plain total.
- What does hold: every named case (bad line, bad UTF-8, log is a directory or unreadable, deep nesting) and all other bad records tried gave one `?` line and exit 1. Step 7's text also covers "exits with anything but 0", so the figure would still be logged as `?`, but with no reason from the script.
- Scope: covers the shapes in SUB3/probe.py. Does not establish that Claude Code ever writes such rows.
- Evidence: scripts/loop-spend.py:120-149, 175-203, 312-332; SUB3/probe.out, "BAD" lines.

**S3. Same arguments, output shape and exit codes as main: Verified, for the interface only** (Confidence High; executed; Behavioral / Architectural)
- Location: scripts/loop-spend.py:305-332; main's :242-269. The argument check and the exit codes are the same in both, and so is the result line, apart from `len(tree)` for `len(seen)` (paraphrased — no quote available because it compares two versions of a span).
- Bad arguments gave identical results except the `-h` text. Real logs: 61 of 61 sampled one-folder agents gave byte-identical output. Both skill texts call `loop-spend.py TASKID` and handle a total, `+`, `?` and a non-zero exit, so either can use either script (skill text read, not run end to end).
- Scope: covers call form, line shape and what each exit code means. Does not establish the same RESULT for the same logs, so do not shorten this to "output unchanged". Differences seen:
  - agent in two folders: main `? 2 logs`, exit 1; new a total, exit 0
  - stray log with no .meta.json in a second folder: main a total, exit 0; new `?`, exit 1
  - child only in a second folder: both exit 0, new total higher
  - some `?` reasons are worded differently. New skill text with the old script still gets `?` for agents in several folders (16 of 2,201 on disk).
- Evidence: SUB3/probe.out, "== S3" and the "old same" column; SUB3/real.out; skills/dev-cycle/SKILL.md, "Spend."

**S4. A one-folder build has each log file read once: Verified** (Confidence High; executed; Performance)
- Location: scripts/loop-spend.py:263-272, called once per agent from :286. `for folder, finished in copies.items():` ... `added, marked, ends[folder] = read_log(log, messages)` (excerpt ends :269; enclosing read_agent() continues to :279 — read).
- A Python audit hook counted file opens on a 4-agent, 3-level tree with one unrelated agent beside it: each of the 4 .jsonl logs opened once, the unrelated agent's log never. The compaction record was also opened once.
- Scope: covers opens of agent-*.jsonl in one run of the script. Does not establish total I/O: each .meta.json in the folder is opened twice, and every other session's .meta.json under projects/ once (find_tree's glob, :236). Step 7 may also run the script a second time after a `?`.
- With a copy in two folders, each folder's log was opened once as well.
- Evidence: scripts/loop-spend.py:233-290; SUB3/probe.out, "== S4".

**Goal-Alignment Note**
- Success criterion: "a verdict per claim per the code-fact-check skill, each with a scope statement and evidence."
- Answered: all four; S2 is split because its halves earn different verdicts.
- Out of scope: whether the totals are correct, and the skill text's logging rules. No repo file was changed and no probe is still running. The hallucination log needs no entry, since S2b is an overclaim and not an invented symbol.
- Escalate: your decision whether to record S2b as a narrower claim or to have `TypeError` caught in main(). I did not test that fix.
