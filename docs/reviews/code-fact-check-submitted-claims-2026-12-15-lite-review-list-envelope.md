Commit: e5b2be82

# Code Fact-Check Report (Stage 2.5 submitted claims)

**Repository:** claude-workflows (branch fix/lite-review-list-envelope)
**Scope:** submitted claims 21-23 only
**Checked:** 2026-12-15
**Total claims checked:** 3
**Summary:** 2 verified, 0 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Saved by the orchestrator from the agent's returned report (condensed).

## Submitted Claims

## Claim 21: a list reaches the verdict check only with exactly one dict type=result; every other list and every JSON scalar exits 1 with "call verdict unread" before any FINDINGS line

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:268-283`, `:314-319`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every top-level JSON shape json.loads returns (lists with 0/1/2+ results, empty, scalars, nested; int, str, null, bool, float), in-process and through a PATH-stub subprocess; stdout empty on every exit. Not the result element's own fields (the existing is_error/subtype check) nor non-JSON output (unchanged run_claude path).
**Legibility-target:** for-orchestrator-synthesis

## Claim 22: an object envelope goes through the same is_error/subtype check as before; result_of returns a dict unchanged, no type requirement

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:272-273`, `:314-317`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Head `:317` and base `1be1ed7c:289` are byte-identical; dicts with no type and with type=assistant reach the check. raw-envelope.json is now written from `raw`, the same object for a dict.
**Legibility-target:** for-orchestrator-synthesis

## Claim 23: the host's real list stays a handful of elements, so neither the scan nor the raw file grows with the diff

**Submitted by:** performance-reviewer
**Location:** `scripts/lite-review.py:268-283`, `:349-350`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The scan is O(L). Whether the host list holds few elements or echoes the prompt is unrecorded; needs one captured host envelope under the real flags. File size also grows with output length.
**Legibility-target:** for-orchestrator-synthesis
