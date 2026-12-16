Commit: e5b2be82

# Security Review (final confirming pass): fix/lite-review-list-envelope

Saved by the orchestrator from the critic's returned report (condensed; findings and evidence verbatim). Threat model S1, H1, H2 from main's docs/constraints.md.

#### 1. A list envelope writes host metadata from the init element into raw-envelope.json (carried from pass 1, accepted)
**Severity:** Informational · **Location:** `scripts/lite-review.py:348-350` · **Confidence:** Medium · **Legibility-target:** for-author
**Evidence:** `json.dump(raw, fh, indent=2)`
Neither loop call passes `--out` (`workflows/pr-prep.md:230`, `workflows/review-fix-loop.md:128`), so the file is written only by hand-run experiments. Recommendation: keep the accepted note and trigger.

#### 2. The verdict ignores non-result list elements
**Severity:** Informational · **Location:** `scripts/lite-review.py:276-278` · **Confidence:** Medium · **Legibility-target:** for-author
**Evidence:** `results = [e for e in env if isinstance(e, dict) and e.get("type") == "result"]`
A list with a `system`/`api_error` element plus a success result is judged by the result element. No fail-open path seen; the first captured host list should also be checked for a failure carried only in a non-result element.

Bypass candidates executed (all exit 1 or pre-existing path): nested list, case variant, wrapper dict, typeless dict in a list, unhashable type, `[]`, `null`, `3`, two results.

Endorsement claims routed to code-fact-check: (a) a list reaches the verdict only with exactly one dict type=result, else exit 1 before any FINDINGS line; (b) an object envelope goes through the same is_error/subtype check as before. Not routed: the headless argv and access flags are unchanged; lite-review.py is outside the live-verify enforcement set.

Escalate: H2's "cost-saving pre-step falls through to the full step" vs lite-review's exit-1 path is a workflow-text question for the dev cycle (workflows/ is out of this brief), not a defect in this diff.

## Goal-Alignment Note
- Success criterion (restated verbatim): A security review structured per the security-reviewer skill, returned whole as your final message (not written to a file), with `Commit: e5b2be82` at the top.
- Answered: yes
- Out of scope: real host list shape; pre-existing crash paths; workflows/.
- Escalate: the H2 workflow-text residue above.
