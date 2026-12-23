Commit: 8d8a2b70

# Performance Review (loop pass 1): fix/lite-review-list-envelope

Saved by the orchestrator from the critic's returned report (condensed).

All paths in the diff are cold (one call per invocation; the model call dominates).

#### 1. raw-envelope.json stores the whole message list, so its size can roughly double in list form
**Severity:** Informational · **Location:** `scripts/lite-review.py:345-346` · **Confidence:** Medium · **Legibility-target:** for-author
**Evidence:** `json.dump(raw, fh, indent=2)`
Recommendation: none to merge.

#### 2. Error-path diagnostics build the full string before cutting it
**Severity:** Informational · **Location:** `scripts/lite-review.py:274-280` · **Confidence:** High · **Legibility-target:** for-orchestrator-synthesis
**Evidence:** `f"{str(types)[:500]}")`
Recommendation: none (bounded, failure path only).

Endorsements: `result_of` is O(n) over a small list [read]; `main` calls `run_claude` exactly once [read]; host list holds single-digit elements [unverified — submitted as claim].

## Goal-Alignment Note
- Success criterion (restated verbatim): A performance review structured per the performance-reviewer skill, returned whole as your final message (not written to a file).
- Answered: yes
- Out of scope: docstring "keeps the envelope as printed" is re-serialized, not byte-identical (routed to the author).
- Escalate: nothing
