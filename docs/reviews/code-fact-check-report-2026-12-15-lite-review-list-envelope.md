# Code Fact-Check Report

**Repository:** claude-workflows (branch fix/lite-review-list-envelope)
**Scope:** branch diff 1be1ed7c..8d8a2b70 (scripts/lite-review.py, test/lite-review-fix-drift-prompt.bats, docs/working/research-2026-12-15-lite-review-list-envelope.md, commit message)
**Commit:** 8d8a2b70
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-15
**Total claims checked:** 17
**Summary:** 15 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Saved by the orchestrator from the fact-check agent's returned report (agents return reports, they do not write them). Execution logs were in the agent's scratch dir, not the repo. No real `claude` was invoked.

## Claim 1: reproduction fails on the unfixed script with the owner's AttributeError at line 289

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:7-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new case failing on the 1be1ed7c script and the quoted AttributeError at line 289. Does not establish the host list's element contents.
**Legibility-target:** for-orchestrator-synthesis

The 1be1ed7c script under the HEAD test failed at `[ "$status" -eq 0 ]`; by hand it raised `AttributeError: 'list' object has no attribute 'get'` at line 289; HEAD prints FINDINGS: NONE, exit 0.

## Claim 2: same line and error as the owner's Q-472 host run

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Line number and exception text against `docs/human-author/answers-12-15-26.txt:13-15`.
**Legibility-target:** for-orchestrator-synthesis

## Claim 3: every case goes through the strict PATH stub and its $STUB_ENVELOPE hook

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Stub argv checks (`test/lite-review-fix-drift-prompt.bats:22-31`) match `run_claude()` (`scripts/lite-review.py:242-252`); hook at `:33`.
**Legibility-target:** for-orchestrator-synthesis

## Claim 4: no recorded list envelope in the repo; the result fields match the object example

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:23,26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Every `*.json` with `"type": "result"` and every `*envelope*.json` starts with `{`. Does not cover jsonl/txt logs.
**Legibility-target:** for-orchestrator-synthesis

## Claim 5: installed CLI help still documents `"json" (single result)`

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:27`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** String present in this sandbox's binary (grep, binary not run). Not the host's version.
**Legibility-target:** for-orchestrator-synthesis

## Claim 6: generate-reports.bash uses stream-json --verbose; Q-472's paste greps mcp_servers

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `test/skills/generate-reports.bash:231`, `docs/human-author/answers-12-15-26.txt:3`.
**Legibility-target:** for-orchestrator-synthesis

## Claim 7: past CLI versions printed `json --verbose` as an array; a `verbose: true` setting would explain the host list

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:28`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Needs the host's CLI version and settings, or a captured host envelope. The doc already labels it unverified.
**Legibility-target:** for-orchestrator-synthesis

## Claim 8: order-independent; exactly one result reads, anything else fails closed; a dict reads as before

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:29,34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every branch of `result_of()`: dict, list with 0/1/2+ results, non-dict elements, scalars incl. null; `[result, 5]` returns the result. Not main()'s handling of a wrong-typed `result`/`usage`.
**Legibility-target:** for-orchestrator-synthesis

## Claim 9: FP-090 and FP-203 summaries; failure-patterns.md on the self-merge floor

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:40-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `docs/failure-patterns.md:232,345`; `scripts/build-loop.sh:2475`.
**Legibility-target:** for-orchestrator-synthesis

## Claim 10: 31 of 31 pass, 5 new cases; lint passes; confine probe exits 3

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:50-52`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Counts and results in this sandbox at HEAD (10 → 15 `@test`). Not a confined run.
**Legibility-target:** for-orchestrator-synthesis

## Claim 11: corrected Q-472 paste (prompt on stdin, "$@", 7 vs 6 argv, temp dir removed)

**Location:** `docs/working/research-2026-12-15-lite-review-list-envelope.md:56-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Argv, stdin, grep output, temp-dir removal under bash and zsh with a stub. Not the real CLI's output, nor `rmdir` if the real CLI writes into the cwd.
**Legibility-target:** for-orchestrator-synthesis

## Claim 12a: docstring: the one type=result element is judged; mismatches exit non-zero; raw-envelope.json keeps the envelope as printed

**Location:** `scripts/lite-review.py:69-74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every read in main() comes from `result_of()`'s value; `raw` is dumped.
**Legibility-target:** for-orchestrator-synthesis

## Claim 12b: docstring: on the host it came back as "a list of the run's messages"

**Location:** `scripts/lite-review.py:67-69`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The host output was a list, per the traceback; its contents are modelled, not observed.
**Legibility-target:** for-author

Suggested wording: "came back as a JSON list (modelled as the run's messages)".

## Claim 13: result_of docstring

**Location:** `scripts/lite-review.py:266-268`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** All branches; `sys.exit(<str>)` exits 1.
**Legibility-target:** for-orchestrator-synthesis

## Claim 14: stub_list_reply comment

**Location:** `test/lite-review-fix-drift-prompt.bats:196-201`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The helper's construction.
**Legibility-target:** for-orchestrator-synthesis

## Claim 15: "The raw envelope is kept as the call printed it, list and all."

**Location:** `test/lite-review-fix-drift-prompt.bats:226`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The decoded list is dumped (re-serialized with indent=2), not byte identity.
**Legibility-target:** for-orchestrator-synthesis

## Claim 16: commit body behaviour statements and H2 reference

**Location:** commit 8d8a2b70
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Behaviour and `docs/constraints.md` H2; "keeps what the call printed" not as byte identity.
**Legibility-target:** for-orchestrator-synthesis

## Claim 17: commit notes: shape modelled, no live call, order does not matter

**Location:** commit 8d8a2b70
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Order-independence executed; no recorded host envelope (Claim 4).
**Legibility-target:** for-orchestrator-synthesis

## Claims Requiring Attention

### Mostly Accurate
- Claim 12b (`scripts/lite-review.py:67-69`): host list contents stated as observed; they are modelled.

### Unverifiable
- Claim 7: CLI-history recall, already tagged unverified in the doc.

## Escalations

None.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report in the skill's format, returned as your final message (not written to a file), with a Commit: line and **Replication:** k=1 (loop pass, decision 031) in the header.
- Answered: yes
- Out of scope: code quality and test design; the real CLI's shape on the host; rmdir with a real CLI writing into the cwd.
- Escalate: nothing
