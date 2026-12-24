# Security Review — fix/loops-stuck-on-approval (pass 3, full branch)

**Commit:** c6514336

**Scope:** `git diff refs/heads/main...HEAD` at c6514336, plus the whole of `hooks/guard-trusted-writes.py`
**Date:** 2026-12-23
**Based on:** pass 3 fact-check summary in critic-brief3.txt; threat model H1, H2, S1 from `docs/constraints.md` on main

Commit: c6514336dc0f4cb2afe98c1d3713937614876577

**Answer to the escalation (redirect with no space):** the gap is real and in scope, but it is older than this branch, and the branch does not widen it. It is limited to a bare `CLAUDE.md`, `AGENTS.md` or `CLAUDE.local.md` directly after the redirect operator. The global `~/CLAUDE.md`, installed skills and agents, settings files and `.mdc` files are still stopped with no space. It should not hold this merge. Fix the regex in its own unit and record the gap here in the research doc (Finding 1).

### Trust Boundary Map

```
B1: [web text in a session's context] → [bash_targets + soft_gate on Bash text]    → [SOFT policy files later sessions trust]
B2: [hook input: agent_id, session_id] → [bool(agent_id); sid character filter]    → [choice of ask or deny]
B3: [fetch log: URLs, queries]         → [fetch_summary, left out of the refusal]  → [context of a subagent that may have fetched nothing] (closed on this path)
B4: [taint marker state on disk]       → [taint_state; an error counts as unknown] → [stop or no opinion]
```

```
S1: tool_input.command      — request-time    — UNTRUSTED toward file-write sinks (web text can steer the model)
S2: agent_id                — request-time    — set by Claude Code, not the model; trusted only to pick ask or deny, both of which stop the call
S3: marker contents         — runtime-mutable — UNTRUSTED toward a model's context (URLs and queries can carry web text)
S4: marker existence/errors — runtime-mutable — trusted for "tainted"; an error narrows access. An agent deleting it is a known gap, out of scope (S1)
S5: transcripts (replay.py) — runtime-mutable — passed to the guard as JSON on stdin; not executed
```

The branch changes only what happens after a command is classed SOFT: a subagent's ask becomes a deny. It does not touch how commands are classified. The file tools still ask.

### Findings

#### 1. A redirect with no space before a bare instruction-file name passes the guard (pre-existing)

**Severity:** Medium (floor rule: a named mechanism that injected web text can reach). Pre-existing, not introduced or widened here, so not a merge blocker for this branch.
**Location:** `hooks/guard-trusted-writes.py:643-645`; related text at `hooks/guard-trusted-writes.py:117-121`, `test/hooks/guard-subagent-deny.bats:101`, `docs/working/research-2026-12-23-loops-stuck-on-approval.md:49`
**Boundary:** B1
**Move:** #11, enumerate bypasses
**Confidence:** High (executed on main's guard and on HEAD)
**Legibility-target:** for-author

**Evidence:**
```
SOFT_FRAG = re.compile(
    r"\.claude/(skills|memories|commands|agents)"
    r"|(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)", re.I)
```

`WRITE_PRIMITIVE` sees the `>`. The bare-name branch of `SOFT_FRAG`, though, needs the start of the text, whitespace, a quote, `=` or `/` just before the name, and `>`, `|` and `&` are not in that set. In a tainted session, web text that steers an agent, or simply an agent's habit of omitting the space, can therefore write a project's `CLAUDE.md` or `AGENTS.md` with no ask or deny, and later sessions load that file. This is not a hostile-loop case, so S1 does not exclude it.

Results with a tainted marker (identical on main and HEAD unless stated):

| Command | Main thread | Subagent at HEAD |
|---|---|---|
| `echo x >CLAUDE.md`, `>>AGENTS.md`, `>CLAUDE.local.md` | none | none |
| `>\|AGENTS.md`, `>&AGENTS.md`, `&>AGENTS.md` | none | none |
| `>./AGENTS.md`, `>"AGENTS.md"`, `>sub/AGENTS.md`, `>$PWD/AGENTS.md`, `>a.mdc` | ask | deny (ask on main) |
| `>~/.claude/skills/s/SKILL.md`, `>~/.claude/agents/a.md` | ask | deny (ask on main) |
| `>~/CLAUDE.md`, `cd ~; echo x >CLAUDE.md`, `>~/.claude/settings.json` | deny (hard) | deny (hard) |

**Recommendation:** File a separate unit that adds `>`, `|` and `&` to that character class. In a scratch copy, `(^|[\s\"'=/>|&])` turned all six gap spellings into ask (main thread) and deny (subagent), and the other write commands in my list kept their answers. The cost is that a quoted `$1>AGENTS.md` in a read now stops too. That unit needs new pinned cases, the usual `Live-verified:` trailer, and the wording fixes in the guard header and test name. On this branch, add one line to the research doc's bypass-family table, which leaves the live-verified guard blob unchanged.

No other findings. In particular, I found nothing introduced by this branch.

## Untested bypass candidates

None left untested among those I listed. These were tested, get no opinion on both main and HEAD, and are not closed by the fix above:
- `echo x >\AGENTS.md`, `echo x >${D}AGENTS.md`, `cp f {AGENTS,x}.md`: names the text rules miss, the same family as `TODO(N2)`, though none of the three spellings is listed there.
- `sed -i s/a/b/ skills/x/SKILL.md` in a checkout: already recorded in the research doc.

### Endorsement Claims

The guard's text matcher has known bypasses, so I do not endorse it as a guardrail. These claims cover only the ask-to-deny change.

- **Claim:** On the inputs run, HEAD's guard differs from main's only by turning a subagent's Bash `ask` into `deny`.
  **Location:** `hooks/guard-trusted-writes.py:298-318`, `:714-720`
  **Evidence:** executed
  **Verified:** 1,092 calls through both guards: 12 Bash shapes and 2 file tools (Edit, Write), over 13 targets, with and without `agent_id`, in tainted, clean and unreadable-marker sessions. 164 subagent Bash calls went from ask to deny; every other answer was the same, and no call that main stopped got through.
  **Not verified:** `MultiEdit`, and a config dir set through `CLAUDE_CONFIG_DIR`.
  **route: code-fact-check**
- **Claim:** The subagent refusal is built without the fetch log's URLs and queries.
  **Location:** `hooks/guard-trusted-writes.py:304-309`
  **Evidence:** read-static
  **Verified:** the deny branch formats `SUBAGENT_BASH` with `why` alone, which holds fixed text or the cleaned `taint_state` error, and exits before `fetch_summary` is called.
  **Not verified:** whether the `systemMessage` from `hooks/web-taint-mark.py`, which names the URL, reaches a sibling agent's context.
  **route: code-fact-check**

### Primitive sweep

Primitive: process execution in added code

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `runs/guard-subagent-deny-2026-12-23/replay.py.txt`, `subprocess.run([sys.executable, guard], input=…)` | S5 | argv list; data on stdin | cleared: no shell parses transcript text |
| `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt`, hook command string | code constant | static text, quoted variables | cleared by reading; run by hand, not run by me |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | No-space redirect before a bare instruction-file name passes (pre-existing) | Medium | B1 | `hooks/guard-trusted-writes.py:643-645` | High |

### Overall Assessment

No findings against the change itself within the code paths read; endorsement claims are pending execution verification. The new branch sits after the hard check and can only replace an ask with a deny. A missing `agent_id` falls back to today's ask, and an unreadable marker still stops the call (H2). The diff does not change where the guard is loaded from (H1). The most important follow-up is the one-line regex gap in Finding 1. It is fixable in place, was there before this branch, and belongs in its own unit.

## Goal-Alignment Note

- **Success criterion:** "a security review in the skill's format, returned as your final message."
- **Answered:** the whole branch was reviewed and the no-space redirect escalation is answered (Finding 1).
- **Out of scope:** a deliberately hostile loop or author (S1); the live run, which I did not repeat; wording points already in the fact-check, except where Finding 1 adds to them.
- **Escalate:** file the `SOFT_FRAG` fix as its own roadmap unit; it needs no owner decision that I can see.

The probe is `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/sec3/probe.py`. I changed nothing in the checkout.
