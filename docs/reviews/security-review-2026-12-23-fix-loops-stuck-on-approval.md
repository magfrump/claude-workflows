# Security Review — fix/loops-stuck-on-approval (confirming pass)

**Commit:** e5a0d1c2

**Scope:** full branch, `git diff refs/heads/main...HEAD` at e5a0d1c2a
**Date:** 2026-12-23
**Based on:** the merged fact-check summary in critic-brief2.txt; the threat model in main's docs/constraints.md (H1, H2, S1), as quoted in my brief

**Result: no findings.** I read the whole guard and ran it beside main's version.

### Trust Boundary Map

```
B1: [web text → agent → Bash command text] → [bash_targets() + soft_gate()]        → [SOFT policy files]
B2: [Claude Code hook input: agent_id]     → [bool(data.get("agent_id"))] (new)    → [ask or deny]
B3: [marker state / fetch log]             → [taint_state(), fetch_summary()]      → [reason text: a person (ask) or a model (deny)] (deny reader is new)
B4: [refusal text]                         → [subagent follows it]                 → [next Bash / Write / Edit call] (new)
```

```
S1: tool_input.command     — request-time    — UNTRUSTED (all sinks); regex-matched only, never executed or echoed
S2: agent_id               — request-time    — set by Claude Code, outside tool_input; trusted to choose between two stopping
                                                answers; never formatted or used in a path
S3: session_id             — request-time    — UNTRUSTED for paths; reduced to [A-Za-z0-9_-] before use
S4: marker and fetch log   — runtime-mutable — UNTRUSTED for model-read text; existence trusted for the taint decision
S5: CC_WEB_TAINT_DIR, HOME — deploy-time     — trusted for paths; reaches the deny text only through a cleaned OS error
S6: transcripts (replay)   — filesystem      — UNTRUSTED for exec; passed to the guard as JSON on stdin
```

Web text can reach the guard through a command an agent was induced to write. The new input, `agent_id`, only selects ask or deny after the command is already classed SOFT and the session is tainted or unreadable. If the field is missing or falsy, the guard falls back to the earlier ask, not to a pass.

### Findings

No findings.

I did not refile the fact-check's point that the Write route can itself lead to an unseen prompt. It is a hang (availability), not a way past the guard: that Write is still stopped until answered.

### Bypass candidates (move 11)

All were run against main's guard and HEAD's, in a tainted session with `agent_id` set.

| Candidate | main | HEAD | Disposition |
|---|---|---|---|
| Target in a variable, `bash -c`, line continuation, case variant, literal `{why}` / `{0}` in the command | ask | deny | stopped |
| `agent_id` as a number, list, object, space or lone surrogate | not run | deny | stopped, no exception |
| `agent_id` absent, `""`, null, 0, `[]`, false | not run (absent: ask) | ask | stopped, falls back to asking |
| Marker unreadable: name too long, taint dir is a file, or taint dir name holding `{why}{0}` | not run | deny | stopped, fails closed (H2) |
| Hard targets (settings, global CLAUDE.md) | deny | deny | same reason text |
| `ln -sf`, `curl -o`, `python3 script.py`, quote-split `ski""lls`, checkout `skills/s/SKILL.md` | no opinion | no opinion | open before this branch (`TODO(A8)`, `TODO(N2)`, the research doc's `SOFT_FRAG` note); not widened |

The last row is why I do not endorse the guard as a complete barrier. The claims below cover only what this branch changes.

## Untested bypass candidates

- A Claude Code version or agent type that omits `agent_id` for a subagent. Not tested because it needs a live client. By the code it gives an ask.
- A real model reading the refusal and then writing the policy file through a script. Not tested because it needs a model. The text forbids it twice ("must not change such a file, directly or through a script"; "a script that only reads it"). The route existed before this branch.

### Endorsement Claims

- **Claim:** For the 8 SOFT write commands probed, main's guard gave `ask` with an `agent_id`, and HEAD gives `deny` with one and `ask` without.
  **Location:** `hooks/guard-trusted-writes.py:299-314, 710-716`
  **Evidence:** executed
  **Verified:** both guard versions run on the same JSON.
  **Not verified:** the prompt or deny as Claude Code handles it; I read results/live.txt but did not rerun it.
  **route: code-fact-check**
- **Claim:** Across 16 probe commands, main-thread output (exit code, decision, reason) is identical on main and HEAD. The same holds for the two hard-tier commands with an `agent_id`.
  **Location:** `hooks/guard-trusted-writes.py:686-717`
  **Evidence:** executed
  **Verified:** full tuple comparison returned equal.
  **Not verified:** Edit, Write and MultiEdit output, which I read but did not run. Their `soft_gate` call at line 765 leaves `subagent_bash` at its default, False.
  **route: code-fact-check**
- **Claim:** With a readable marker, the subagent refusal contains neither the logged fetch URL nor the marker's path.
  **Location:** `hooks/guard-trusted-writes.py:300-305`
  **Evidence:** executed
  **Verified:** a marker holding a hostile-looking URL was used; neither string was in the reason.
  **Not verified:** the full text on the unreadable-marker path. There the cleaned OS error can name the taint path, but it carries no fetched text, because the log is not opened.
  **route: code-fact-check**

Minor, read-static: the diff does not touch `docs/constraints.md` or `hooks/wiring.json`, so the threat model and the deny rules are as on main. The guard's new branch reads no git config, hooks or attributes (H1).

### Primitive sweep

Primitive: path construction / file open

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/guard-trusted-writes.py:269` `os.stat(TAINT_DIR / sid)` | S3, S5 | character filter at line 682 | cleared: no `/` or `.` survives |
| `hooks/guard-trusted-writes.py:223` `open(marker)` | S3, S5 | same filter | cleared: ask path only, unchanged |
| `replay.py.txt` `path.open()` | S6 | glob under an operator-given folder | cleared: operator-run, prints counts |

Primitive: process execution

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `replay.py.txt` `subprocess.run([sys.executable, guard], input=…)` | S6 | argv list, data on stdin | cleared: no shell |
| `run-live.sh.txt` hook command string | S3 | static body, `"$s"` quoted | cleared: probe only, in a temp dir (read, not run) |
| `run-live.sh.txt` `git -C "$NEW" show "$BASE:…"` | operator argument (deploy-time) | quoted | cleared: operator-run |

Python's `str.format` on `SUBAGENT_BASH` was also checked. The template is constant and the error text is passed as a value, so braces in it are not re-parsed (executed).

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings | — | — | — | — |

### Overall Assessment

No findings within the code paths read; endorsement claims are scoped as stated and pending execution verification by code-fact-check. The change narrows: a subagent's SOFT Bash command moves from ask to deny, and unknown or missing caller information falls back to the earlier ask. It also closes the path by which fetched URLs could have reached an agent that fetched nothing. The known gaps in the guard's text matching predate the branch and are not widened. No security change is needed before merging.

## Goal-Alignment Note

- **Success criterion:** "a security review in the skill's format, returned as your final message."
- **Answered:** yes. Full branch reviewed, whole guard read, both guard versions probed offline.
- **Out of scope:** a deliberately hostile loop (constraints S1); the older `TODO(A8)` and `TODO(N2)` gaps; documentation accuracy, which the fact-check covers. I did not run the bats suite or the live run.
- **Escalate:** nothing.

Probe script: /tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/sec2/probe.py. I changed nothing in the checkout.
