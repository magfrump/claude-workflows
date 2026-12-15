Commit: 03d8598e

# Code Fact-Check Report

**Repository:** claude-workflows, branch `fix/lite-review-unparsed-rows`
**Scope:** `git diff main...HEAD` at 03d8598e (final confirming pass of the review-fix loop)
**Checked:** 2026-12-15
**Commit:** 03d8598e
**Replication:** k=3
**Total claims checked:** 6 (merged clusters below; the replicates checked 41, 33 and 39 claims)
**Summary:** 0 incorrect, 2 stale, 2 mostly accurate, 1 unverifiable cluster carried here; every other cluster was Verified by all reporting replicates

This is the most-severe-wins merge of `code-fact-check-report-r1-lite-review-unparsed-rows-final.md`, `-r2-` and `-r3-` (all `Commit: 03d8598e`). It carries every cluster that any replicate rated below Verified, plus one Verified cluster with a scope caveat; the Verified-only clusters (replay counts 84 + 14 = 98, the two NONE-over-rows replies, the header's Output paragraph, `_parse` and `unparsed_rows` docstrings, `parse_findings` return identical to main on 200k fuzzed inputs, the stub and test comments, FP-211, decision-log rows 37/49/54, the live-verify-gate sets, the commit messages) are in the three replicate reports with their evidence. Merge is collation only.

## Claim 1: "Kept rows are the line indices `_parse` reports (`parse_findings` now wraps it; `unparsed_rows` runs it again on the same text)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main()'s path at 03d8598e; does not concern direct callers of `unparsed_rows(text)` without `kept`.
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** none
**Legibility-target:** for-author

Since 03d8598e `main()` runs `findings, parse_ok, kept = _parse(text)` and `dropped = unparsed_rows(text, kept)` (`scripts/lite-review.py:286-287`); `unparsed_rows` re-runs `_parse` only `if kept is None:`.

**Evidence:** `scripts/lite-review.py:198-223`, `scripts/lite-review.py:284-287`

## Claim 2: "`scripts/run-tests.sh` on [six suites]: 101 of 101 pass."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:57`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at HEAD (bats on the six suites: 103 of 103).
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1+r2+r3: "true when written at ac28c9f9; 98e34605 and 03d8598e each added one test"
**Legibility-target:** for-author

**Evidence:** replicate logs (`fcfinal-r1/suite-out.txt`, `fcfinal-r2/bats-six.txt`, `fcfinal-r3/tests.log`, all `1..103`, 0 not ok)

## Claim 3: "If the accept spec ever widens its row prefix (say to `1)`), this pin fails"

**Location:** `test/lite-review-grammar.bats:217-220`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what a textual `startswith` pin catches: a rewritten prefix (`[.)]`) fails it; an appended quantifier (`\d+\.?`) or a top-level alternation passes it.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "the title's 'every parsed row is counted as numbered' is loose: parsed rows are excluded by line index; the pin protects that NUMBERED_RE matches every FINDING_RE match"
**Legibility-target:** for-author

**Evidence:** `test/lite-review-grammar.bats:217-230`, replicate pin probes

## Claim 4: "Two locations in the path field ...: the commonest dropped shape in the 2026-12-15 fix-drift replay, under any joiner."

**Location:** `test/lite-review-fix-drift-prompt.bats:103-104`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a shape tally of the 14 dropped rows; one row (Haiku 5.5 run 9 row 4, one file with several line refs) decides 5 against 4.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2: "a 4-4 tie with row labels unless run 9 row 4 counts as two locations"
**Legibility-target:** for-author

**Evidence:** replicate replay re-parse outputs

## Claim 5: "`--strict-mcp-config` with no `--mcp-config` ... this flag loads none" (header note, code comment, CLAUDE.md:10, review-fix-loop.md:152)

**Location:** `scripts/lite-review.py:57-58`, `scripts/lite-review.py:237-239`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the flag is passed with no `--mcp-config`; does not establish the runtime effect, managed-policy or plugin MCP servers, or that subscription auth still succeeds with it.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r3: "'loads none' is broader than the recorded observation, which covers the claude.ai connector only"
**Legibility-target:** for-orchestrator-synthesis

The repo's one observation is `docs/working/checkpoint-skill-fixtures-batch4.md:16`. Verifying needs one host `claude -p --output-format stream-json --verbose --strict-mcp-config --tools ""` call, reading `mcp_servers` in `system/init`. Blocked here: no live `claude`.

**Evidence:** `scripts/lite-review.py:226-249`, `docs/working/checkpoint-skill-fixtures-batch4.md:16`

## Claim 6: "never prints 'FINDINGS: NONE' over them" (header) and the workflow's matching sentence

**Location:** `scripts/lite-review.py:35-36`, `workflows/review-fix-loop.md:157-161`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's NONE status line; a dropped row whose own text contains "FINDINGS: NONE" is echoed as written, so a grep for that string can still match.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "an echoed row can itself contain the text FINDINGS: NONE"; r1+r3: "a row split by U+2028 or another splitlines separator counts per segment"
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/lite-review.py:318-332`, replicate end-to-end probes

## Escalations

- `scripts/lite-review.py:57-58` (r1, r2, r3) → orchestrator: the `--strict-mcp-config` effect needs one host run; filed in the research doc's "For the dev cycle".

## Verdict stability

Clusters carried here: 6. All reporting replicates agreed on 5; Claim 4 disagreed (r1=Mostly accurate, r2=Mostly accurate, r3=Verified). Agreement on the carried clusters: 5/6. The Verified-only clusters in the replicate reports agreed wherever two or more replicates checked the same claim (no disagreement found in collation).
