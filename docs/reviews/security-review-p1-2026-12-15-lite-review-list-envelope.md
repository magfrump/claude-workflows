Commit: 8d8a2b70

# Security Review (loop pass 1): fix/lite-review-list-envelope

Saved by the orchestrator from the critic's returned report (condensed; findings and evidence kept verbatim).

**Scope:** 1be1ed7c..8d8a2b70 · **Threat model:** S1, H1 (docs/constraints.md on main)

## Findings

#### 1. List envelopes write the system-init element, with host metadata, into raw-envelope.json, and those files are committed
**Severity:** Informational
**Location:** `scripts/lite-review.py:345-346`
**Evidence:**
```
        with open(os.path.join(args.out, "raw-envelope.json"), "w") as fh:
            json.dump(raw, fh, indent=2)
```
**Confidence:** Medium
**Legibility-target:** for-author

Stream-json init messages carry cwd, tool and MCP server names, slash commands, plugin names, model and apiKeySource; none is a credential. 31 raw-envelope.json files are tracked. Recommendation: accept and note it, or write `raw` minus the system elements once a real host list is captured.

## Bypass candidates tested (all fail closed or unchanged)
Nested `[[{result}]]`, `{"type":"Result"}`, wrapper dict `{"messages":[...]}` (fails on subtype), duplicate keys (pre-existing json.loads behaviour), `"result": null` (pre-existing loud crash), 2000-char type (truncated at 500).

## Endorsement claims (route: code-fact-check)
- A list envelope is accepted only when exactly one element is a dict with `type == "result"`, and its verdict goes through the same is_error/subtype check (`scripts/lite-review.py:265-280, 310-314`; executed).
- The corrected owner paste: `--strict-mcp-config` only in the "with" arm, prompt on stdin, no `!`, temp dir removed (executed under bash and zsh against a stub).

## Overall
Sound and contained; nothing blocks the self-merge. `scripts/lite-review.py` is not an enforcement file (`hooks/live-verify-gate.sh:116`).

## Goal-Alignment Note
- Success criterion (restated verbatim): A security review structured per the security-reviewer skill, returned whole as your final message (not written to a file).
- Answered: yes
- Out of scope: the real host list shape; pre-existing crash paths (`result` not a string, `usage` not a dict).
- Escalate: nothing
