Commit: 32f8b8e9

# Code Fact-Check Report

**Commit:** 32f8b8e9
**Replication:** k=1 (loop pass, decision 031)
**Repository:** branch research/fix-drift-replay
**Scope:** `git diff 76d4b930..32f8b8e9` (the research doc, `scripts/cross-model-review.py`, `skills/code-review/SKILL.md`), the three branch commit messages, and the committed `runs/fix-drift-replay-2026-12-15/` JSON as evidence
**Checked:** 2026-12-15
**Total claims checked:** 24
**Summary:** 14 verified, 6 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

The orchestrator's record of the single fact-check agent's report (opus). The agent returned its report as its final message; per-claim evidence and commands are condensed here to the verdict, the location and the point.

| Claim | Location | Verdict | Mode | Point |
|---|---|---|---|---|
| 1 | research doc :10 | Verified | executed | Costs sum to $3.4283; per model $1.3526 / $0.1244 / $1.9512; `costBasis: list` |
| 2 | :10 | Unverifiable | static | The $0.02 probe has no committed envelope |
| 3 | :16-18, per-run table | Verified | executed | All 30 per-run rows and the totals recompute from the envelopes; no cache reads |
| 4 | :20-22, owner question | Verified | executed | Ratios 10.87x, 1.443x, 3.25-4.07x time, $0.06 a call, $2.08 |
| 5 | :20, :96 | Verified | executed | Finding counts 10 / 32 / 42; Haiku 4.5 run 9 has 5; Low unverified claims are 22/30 and 20/34 of the extras |
| 6 | :35, :38-39 | Verified | executed | All 30 `is_error: false`, `subtype: success`, `modelUsage` names only the asked model, three fields removed |
| 7 | Gotchas | Verified | executed | Thinking shares 99.1 / 94.9 / 88.2%; mean 146 / 45 / 36 s a run |
| 8 | :27, :47, key table | Verified | static | The 25 rows are exactly the 2026-12-02 doc's "yes" rows; earlier-run placement matches |
| 9 | per-row cells | Verified | static | Every "-" cell and the found cells for A40, R2, A18, every-pass A14, and R4 partial hold under the doc's rule |
| 10 | :84, :17, commit f1adf7e6 | Mostly accurate | static | By the doc's own partial rule, R1 (one of several leaks) and A43 (one of two sentences) are partial like R3; recall totals unchanged |
| 11 | R3 cell | Mostly accurate | static | Sonnet also named `not (prose\|text)`, so two of R3's sub-cases |
| 12 | near-misses | Mostly accurate | static | The "first 14 lines" near-miss also applies to Sonnet 5.5 run 3 |
| 13 | :96 | **Incorrect** | static | Stray edit token "161,572SIDE" ends the paragraph |
| 14 | :4, :28, :153 | Verified | static | `lite-review.py` flags, pin at :70, prompt, no `--strict-mcp-config` |
| 15 | Tests | Verified | executed | The 11 suites give `1..149`, all ok |
| 16 | Tests | Verified | executed | hermeticity-lint passes, 140 files |
| 17 | Prior failures | Verified | executed | Grep counts and FP-205 = R4, FP-206 = R6 hold |
| 18 | :21, :23, :27 | Mostly accurate | static | The "one more sample" caveat is the 2026-12-02 research's (:176), not row 92's |
| 19 | owner question | Mostly accurate | static | S7 gates cost cuts; a move to Sonnet 5.5 is a cost increase it does not address |
| 20 | :37-38, Gotchas | Unverifiable | static | `claude --version`, the skill table's cache date and the tokenizer claim need a live run |
| 21 | `scripts/cross-model-review.py:69` | Verified | static | Docstring usage line; nothing parses it |
| 22 | commit 501b37f7 | Unverifiable | static | Whether `anthropic/claude-opus-5.5` is a live OpenRouter slug needs network access |
| 23 | `skills/code-review/SKILL.md:971` | Mostly accurate | static | Results 7-9 were committed 2026-07-29 local time; "to 2026-07-30" holds only in UTC |
| 24 | `skills/code-review/SKILL.md:428` | Verified | static | The 2026-08-15 sweep records only Agent-tool aliases |

## Escalations

None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report, returned in full as your final message, with header `**Commit:** 32f8b8e9` and `**Replication:** k=1 (loop pass, decision 031)`.
- Answered: yes
- Out of scope: none
- Escalate: nothing
