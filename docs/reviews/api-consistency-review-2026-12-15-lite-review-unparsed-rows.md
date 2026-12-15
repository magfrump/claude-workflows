# API Consistency Review: fix/lite-review-unparsed-rows (final confirming pass at 03d8598e)

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows (ac28c9f9, 98e34605, ae6c24ab, 03d8598e). Files reviewed: `scripts/lite-review.py`, `test/lite-review-fix-drift-prompt.bats`, `test/lite-review-grammar.bats`, `workflows/review-fix-loop.md`, `CLAUDE.md`, `docs/failure-patterns.md`, `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`. `docs/reviews/` excluded.
**Date:** 2026-12-14
**Based on:** the orchestrator's final-pass fact-check summary (k=3 at 03d8598e), the previous api-consistency report, and rubric rows C1-C9 in docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md.

## Baseline Conventions

- **Stdout.** Result lines carry the mode, `lite-review [{mode}]:` (FINDINGS: NONE, `N finding(s):`). Status and error lines carry a bare `lite-review:` (empty diff, diff too large, call failed, not JSON, PARSE FAILURE).
- **Exit codes.** 0 means clean or findings. 2 means PARSE FAILURE. 1 (`sys.exit(str)`) means the call or the input failed. Q-022 rules out a new stop condition.
- **findings.json.** Keys are snake_case, every key is always present, and a count and its list are paired as `n_<list>` + `<list>` (`n_findings`/`findings`; `scripts/cross-model-review.py:550-551` follows the same pattern).
- **Parser API.** `parse_findings(text) -> (rows, parse_ok)`, the same in both scripts. The grammar suite loads the module by path.
- **Constants.** Module-level regexes are named `*_RE`.
- **Headless flags.** `test/skills/generate-reports.bash:228` already passes `--strict-mcp-config`. Each flag gets its reason in a comment or the "Backend notes" header.
- **Consumers.** No script reads lite-review's stdout or findings.json. The readers are LLM agents following workflows/review-fix-loop.md and workflows/pr-prep.md, and the two bats suites.

## Status of the previous pass's API findings (C4-C9)

| Row | Verdict at 03d8598e | Evidence |
|---|---|---|
| C4 (bare prefix on the not-parsed line) | Holds | `scripts/lite-review.py:329` `print(f"lite-review [{args.mode}]: {len(dropped)} numbered row(s) not parsed")`; the header (33), review-fix-loop.md:157 and five test assertions all use the moded form; there are no stale bare-prefix copies outside docs/reviews/ |
| C5 (`n_unparsed` pairing) | Holds | `scripts/lite-review.py:297-298` `"n_unparsed_rows": len(dropped),` / `"unparsed_rows": dropped,`; the bats assertion reads `r["n_unparsed_rows"]`; `rg 'n_unparsed\b'` finds no hits outside docs/reviews/ |
| C6 (missed-shape list) | Holds in the header (lines 38-39 now name `"- "` and table rows). The research doc does not carry the same list (finding F1) |
| C7 (model numbering kept) | Won't-Fix, and the header now says "with the model's own numbers" (34-35). Not re-filed |
| C8 (NUMBERED_RE tied by comment only) | Holds: the pin is at test/lite-review-grammar.bats:217. The fact-check already marks its "any widening fails it" comment Mostly Accurate (it is a textual `startswith`), so it is not re-filed here |
| C9 (decision-log row 37, roadmap :160) | Deferred, unchanged. Not re-filed |

I also confirmed that `parse_findings` keeps its public `(rows, parse_ok)` return (lines 145-148, a wrapper over `_parse`), that the exit codes are unchanged (lines 315-332), and that both lite-review suites pass: 26/26, exit 0, output in /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/final-api-consistency/bats.txt.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `unparsed_rows(text, kept=None)` | function | `parse_findings(text)`, `stage1_candidates`, `jaccard` | `scripts/lite-review.py:145`, `scripts/cross-model-review.py` | Consistent: lower_snake, `text` first, and the optional trailing arg keeps the one-arg call working |
| `_parse(text)` | private function | none (no other `def _` in scripts/*.py) | none, searched `scripts/*.py` | Private by Python convention; not consumer-facing |
| `NUMBERED_RE` | module constant | `FINDING_RE`, `FINDINGS_NONE_RE`, `FINDINGS_HEADER_RE` | `scripts/lite-review.py:132`, `scripts/cross-model-review.py` | Consistent `*_RE` |
| `n_unparsed_rows` / `unparsed_rows` | record fields | `n_findings` / `findings` | `scripts/lite-review.py:295-296` | Consistent `n_<list>` pairing (C5 fixed) |
| `lite-review [mode]: N numbered row(s) not parsed` | stdout result line | `lite-review [mode]: N finding(s):` | `scripts/lite-review.py:322` | Consistent: moded result prefix, same `(s)` plural style (C4 fixed) |
| `lite-review [mode]: 0 finding(s):` | stdout (new value) | the same line with N≥1 | `scripts/lite-review.py:322` | Consistent shape; documented in the research doc :35 and implied by the header |
| `--strict-mcp-config` | CLI flag passed | the same flag in generate-reports | `test/skills/generate-reports.bash:228` | Consistent |
| `STUB_ENVELOPE`, `stub_reply` | test env var / helper | `STUB_PROMPT` | `test/lite-review-fix-drift-prompt.bats:14` | Consistent `STUB_*` |

## Findings

#### F1. The research doc's "still missed" list lags the header's (no bullets or table rows)

**Severity:** Minor
**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence (docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33):
```
Still missed, as on main: a row above the first mention of FINDINGS (for example above a `FINDINGS: NONE` line) and a row numbered `1)` or `**1.**`; none of the 30 replay replies has either shape.
```
Evidence (scripts/lite-review.py:38-39):
```
not a finding, and a row above the first mention, or numbered or marked
another way ("1)", "**1.**", "- ", a table row), is still missed. The exit
```
C6 was fixed in the header only. The research doc is the record the "For the dev cycle" follow-up unit will start from, and it still lists two missed shapes where the contract now lists four. Bulleted and table rows are the ones that still print `FINDINGS: NONE` over a well-formed finding. This sits on the same line the fact-check already marks Stale (the "re-runs _parse" wording), so one edit fixes both.

**Recommendation:** When the stale "re-runs `_parse`" clause on line 33 is fixed, add `- ` bullets and table rows to the "still missed" list there.

#### F2. `unparsed_rows` docstring has broken line wrapping left from an edit

**Severity:** Informational
**Location:** `scripts/lite-review.py:206-211`
**Move:** 3 (the public function's documented contract, shown by `help()`)
**Confidence:** High
**Legibility-target:** for-author

Evidence (scripts/lite-review.py:206-211):
```
    mention on counts then. The kept rows are the line indices _parse reports
    (main() passes them from its one parse; without them _parse runs again),
    not every line FINDING_RE accepts, so a
    valid row that sat
    outside the block parse_findings read (under `**FINDINGS:**`, above a
    later `FINDINGS:`) counts too. A pipe-less numbered line counts: the count
```
The content is correct and matches the code (lines 220-223). The wrap is cosmetic, but this docstring is the only place that states the `kept=None` fallback contract, so it is worth reflowing.

**Recommendation:** Reflow lines 208-210 into one paragraph. No content change is needed.

## What Looks Good

- C4 and C5 are fixed consistently in every place they appear: code, header, workflow doc, research doc and tests. A consumer can derive `n_unparsed_rows` from `unparsed_rows` by the existing `n_<list>` rule.
- The change to the public API is purely additive. `parse_findings` returns exactly what it did before (the fact-check found them identical over 200k fuzzed inputs). `unparsed_rows`' new `kept` parameter is optional, the new findings.json keys are always present (0 and `[]` when empty), and the exit codes are untouched, as Q-022 requires.
- The new output line sits inside the result block, after the findings, with the same moded prefix and plural style. `FINDINGS: NONE` is now printed only when the reply is actually clean.
- The flag change follows the house pattern: a comment at the call site (lines 237-238), a Backend notes entry (57-58), CLAUDE.md's "does not pass it yet" removed, and the strict stub extended to 11 argv with a refusal test, matching generate-reports' existing use of the flag.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Research doc's "still missed" list lags the header (no bullets or table rows) | Minor | `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33` | High |
| F2 | `unparsed_rows` docstring broken line wrapping | Informational | `scripts/lite-review.py:206-211` | High |

## Overall Assessment

The branch is consistent with lite-review's API conventions. All four previous API findings marked Fixed (C4, C5, C6, C8) hold at 03d8598e. The two Won't-Fix/Deferred rows (C7, C9) are unchanged and correctly not re-filed. The public surface (`parse_findings`' return, exit codes, the existing findings.json keys) is backward-compatible, and the additions follow existing naming patterns. The two remaining items are documentation-only: one research-doc line that the fact-check's Stale fix already touches, and a docstring reflow. Neither affects consumers or blocks merge.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A review structured per your skill, returned in full as your final message."
- **Answered:** Yes. A full api-consistency review of `main...HEAD` at 03d8598e: baseline, name audit, check of the C4-C9 fixes, two new findings, and the summary.
- **Out of scope:** docs/reviews/ artifacts. Things the fact-check already filed (research doc line 57's 101→103, the NUMBERED_RE pin comment's "any widening" wording, the "commonest shape" tie, the unverifiable live effect of `--strict-mcp-config`). C9 (decision-log row 37, roadmap :160). Also roadmap.md:48 (the agent item this branch completes), which is the dev cycle's to retire after merge, not an API-consistency matter.
- **Escalate:** Nothing.
- **Decisions I made:** I treated the research doc as part of the consumer contract (it seeds the follow-up accept-spec unit), so F1 is a Minor finding rather than out of scope. I ran the two lite-review bats suites (26/26) to confirm the renamed key and the moded prefix are what the tests assert. No processes were left running, and no repo files were written.
