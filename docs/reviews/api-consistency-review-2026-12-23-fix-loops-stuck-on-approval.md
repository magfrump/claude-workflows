# API Consistency Review: fix/loops-stuck-on-approval (confirming pass)

**Commit:** c6514336

**Scope:** `git diff refs/heads/main...HEAD` at c6514336, full branch
**Date:** 2026-12-23
**Based on:** the merged fact-check points in critic-brief3.txt, the rubric of passes 1 and 2, and pass 2's API review. I ran the guard on 17 calls and the replay script on a one-call fixture, inside my scratch directory (`/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/api3/probe.py`). I changed nothing in the checkout. Its `git status` lists the four fact-check reports under `docs/reviews/` as modified; I did not touch them.

**Answer to the escalation (should the refusal and the guide row also warn about a scratch file's name and a scratch folder below `.claude`?):**
- **Folder below `.claude`: already covered.** Both texts say not to put the file below a folder named `.claude`. What is missing is only where to go instead when the agent's own scratch directory is there.
- **File name: not covered, and the gap is real.** It is unlikely to matter, though, because the texts send prose and read-only scripts to that file, and those rarely carry a policy file's name.
- **Verdict:** Informational (finding 1). Fix the guide row if it is being edited anyway. Do not reopen the enforcement file for this alone.

### Baseline Conventions

- **Decision output.** The guard answers through one `emit(decision, reason)` JSON envelope, or stays silent for "no opinion".
- **Deny texts.** Each says what matched, states the rule, then gives a route per situation. A script is offered only for reads.
- **Ask texts.** They address a human reviewer. In a marked session they end with the fetch list.
- **Scratch files in agent-facing docs.** Neighbouring rows of `guides/sandbox-tool-map.md` name `$TMPDIR` or the session scratchpad.
- **Stored run scripts.** They are `.txt` files with a header saying how to run them, and mostly take positional arguments. The repo's own Python tools under `scripts/` use `argparse`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `SUBAGENT_BASH` | module constant | `WRITE_PRIMITIVE`, `SOFT_FRAG`, `HARD_FRAG` | `hooks/guard-trusted-writes.py` | Consistent |
| `subagent_bash` | optional parameter | `what`, `review`, `limit=200` | `hooks/guard-trusted-writes.py` | Consistent: snake_case, last, defaulted |
| `agent_id` | hook input field read | `session_id`, `tool_name`, `tool_input` | `hooks/guard-trusted-writes.py`, `main()` | Consistent: Claude Code's own name |
| `run-live.sh NEW_CHECKOUT BASE_COMMIT OUT_FILE` | stored script | the earlier `run-live.sh` | `runs/guard-taint-check-2026-12-15/run-live.sh.txt` | Consistent: same arguments (per pass 2's audit) |
| `replay.py GUARD SUBAGENTS_DIR` | stored script | `replay.py OLD NEW MODE` | `runs/auto-approve-narrowing-2026-12-22/replay.py.txt:20` | Consistent: hook path first |
| `--no-agent-id`, `--until`, `--list` | flags | `--range`, `--log`, `--branch`, `--analyze-only` | `scripts/override-log-prefilter.py:190-192`, `scripts/cross-model-review.py:406` | Consistent: lowercase, hyphenated, `argparse` |

### Findings

#### 1. The place advice covers folders, but not the file's own name or a scratch directory that is itself below `.claude`

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:292-293`; `guides/sandbox-tool-map.md:44`
**Move:** 4, error consistency
**Confidence:** High on the behaviour (executed); Low on how often it matters
**Legibility-target:** for-author

Evidence (`SUBAGENT_BASH`, excerpt truncated inside the string):
```
    "in `git commit -F <file>`. Keep that file in your scratch directory, not below a folder "
    "named .claude, skills, memories, commands or agents: there a Write can ask too. If the "
```
Guide row (truncated): `put prose that names the file in a scratch file with the Write tool (not below a folder named `.claude`, `skills`, `memories`, `commands` or `agents`) and pass it by path`

Guard answers for a subagent's `Write` in a marked session:

| Target | Answer |
|---|---|
| `/tmp/s/msg`, `/tmp/s/brief.md`, `/tmp/s/claude-md-draft.md`, `/tmp/s/CLAUDE.md.txt` | no opinion |
| `/tmp/s/CLAUDE.md`, `/tmp/s/AGENTS.md`, `/tmp/s/agents.md`, `/tmp/s/x.mdc` | ask |
| `~/.claude/jobs/j/tmp/msg.txt` | ask |

- **Name.** An agent that copies a policy file's name for its scratch file follows the text exactly and still reaches the unseen prompt. An ordinary name, even one containing "claude-md", is safe.
- **Folder.** For an agent whose scratch directory is below `~/.claude/jobs`, "in your scratch directory" and "not below `.claude`" conflict. The second half steers it correctly but names no other place. The neighbouring guide rows do (`$TMPDIR`).
- **Sibling text.** The guard's hard refusal (`:707-713`) gives the same Write route with no place advice at all. The new text is already the more careful of the two, and the hard rules are meant to stay unchanged here.

**Recommendation:** In the guide row, extend the parenthesis to: "under `$TMPDIR` or the scratchpad, with an ordinary name: not `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md` or `*.mdc`, and not below a folder named …". Leave the hook text as it is. If it is next edited for another reason, add "and don't give it one of those names". Changing it now would need a new live run and trailer for a small gain.

### What Looks Good

- **Pass 2's API findings are resolved.** The refusal and the guide row name the folders to avoid. The row has the real-change route. (route: code-fact-check)
- **`replay.py` arguments.** An unknown flag and an unparsable `--until` now exit 2 with a message. `--until TIME` with a space is accepted, and the summary line prints the cutoff. The one remaining traceback, a time without a zone, is the fact-check's point; I do not refile it. (route: code-fact-check)
- **Envelope and signature.** The refusal uses the existing `emit` envelope. `subagent_bash` defaults to off, so the file-tool caller of `soft_gate` is unaffected. (route: code-fact-check)
- **Named routes work.** `git commit -F <file>` by path gets no opinion for a subagent in a marked session, even when the file is named `CLAUDE.md` in a `/tmp` folder or lies below `~/.claude/jobs`. Only creating such a file asks. (route: code-fact-check)
- **Ask and deny differ for a stated reason.** The ask lists fetches for a person. The refusal leaves them out for a model, and a comment says why.
- **Documents agree on the rule.** The README line, both operator guides, the tool-map row, the guard's header and the marker's message all describe the same split. None contradicts another on who is asked and who is refused.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Place advice omits the scratch file's name, and an alternative when scratch is below `.claude` | Informational | `hooks/guard-trusted-writes.py:292-293`; `guides/sandbox-tool-map.md:44` | High (behaviour) / Low (frequency) |

### Overall Assessment

The change is consistent with the guard's existing contract, and I found nothing Breaking, Inconsistent or Minor. The one contract change, ask to deny for a subagent's Bash command, is intended and is documented where operators and agents look. The single finding is a wording refinement that can be made in the guide alone, and it does not need to hold the merge.

## Goal-Alignment Note

- **Success criterion:** "an API consistency review in the skill's format, returned as your final message."
- **Answered:** I compared the refusal with the guard's other deny and ask texts and with the hooks' output conventions. I also checked the scripts' command lines and the documents that describe the rule. The escalation is answered at the top and in finding 1.
- **Out of scope:** exploitability (including the no-space redirect gap, which went to security-reviewer), performance, and the fact-check's other points. I did not run `run-live.sh.txt`, as instructed.
- **Escalate:** nothing.
