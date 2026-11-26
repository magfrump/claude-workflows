# Q-377 measurement: token ledger (skill pass against one reviewer; 2026-11-25)

Tokens = `subagent_tokens` from each Agent task notification, the field the A8 runs report
(`runs/review-arms/a8-2026-11-20/token-ledger.md`). One row per dispatched agent, appended
when its notification arrived (`docs/working/review-canon.md` §3). Change under review:
`ad2dcd30..e69bb568` (`feat/board-answer-file` before its first review). Stop line for the
skill pass: 1.6M.

## One reviewer

| # | Agent | Model | tokens | tool_uses | duration | outcome |
|---|---|---|---|---|---|---|
| 0 | original reviewer, 2026-11-24 (on record, not re-run; from the loop's transcript, last API call) | opus 5.5 | 113,709 | 14 | 227 s | see `one-reviewer/original-report-2026-11-24.md` |
| 1 | fresh reviewer, 2026-11-25 (the original brief, paths changed) | fable 5.2 | 148,954 | 15 | 405 s | 1 major, 4 minor, 5 nits, 8 test gaps; 7 probes run (`one-reviewer/report-2026-11-25.md`) |

## Skill pass

| # | Stage | Agent | Model | tokens | tool_uses | duration | outcome |
|---|---|---|---|---|---|---|---|
| 1 | Stage 1 fact-check | r3 | opus 5.5 | 174,617 | 26 | 610 s | 25V/11MA/2S/5I/0U (43 claims; ran the 6 answer-file tests, full board.bats 51/51, 5 probes) |
| 2 | Stage 1 fact-check | r2 | opus 5.5 | 193,839 | 27 | 651 s | 36V/8MA/2S/8I/1U (55 claims; ran the 6 answer-file tests, 3 refusal tests, 6 probes) |
| 3 | Stage 1 fact-check | r1 | opus 5.5 | 182,616 | 33 | 705 s | 38V/11MA/2S/5I/0U (56 claims, 41 executed; ran the 6 answer-file tests, full board.bats 51/51, 8 probes) |
| — | Stage 1 subtotal | 3 replicates | | 551,072 | 86 | | |
| 4 | Stage 2 critic | api-consistency | opus 5.5 | 125,534 | 14 | 170 s | 0 Breaking / 1 Inconsistent (run_answer exit order, the fact-check E1 defect) / 3 Minor / 2 Informational |
| 5 | Stage 2 critic | architecture | opus 5.5 | 133,800 | 15 | 184 s | 0 Structural / 2 Coupling (TMP reassigned under the EXIT trap; listing grammar printed in one place and parsed in another) / 1 Minor / 2 Informational |
| 6 | Stage 2 critic | performance | opus 5.5 | 118,255 | 15 | 193 s | 0 Critical/High/Medium / 1 Low (a temp dir per answered line, removed only at exit) / 2 Informational; timings run |
| 7 | Stage 2 critic | security | opus 5.5 | 155,180 | 22 | 315 s | 0 Critical/High/Medium / 1 Low (the fact-check E1 defect plus the temp-dir leak, executed) / 1 Informational; 4 probes; one bypass candidate partly traced |
| — | Stage 2 subtotal | 4 critics | | 532,769 | 66 | | |
| — | **Core total** (Stage 1 + Stage 2) | 7 agents | | **1,083,841** | | | |
| 8 | Stage 2.5 submitted claims | fact-check k=1 | opus 5.5 | 183,277 | 34 | 611 s | 14 claims (15 rows, one split): 10V / 3MA / 2I; 5 executed (a forged entry line through `core.worktree` written as an answer; a per-answer cost the performance critic missed) |
| — | **Skill pass, all agents** | 8 agents | | **1,267,118** | 186 | | estimate 0.9M to 1.3M; stop line 1.6M not reached |

## Review of the write-up (outside the measured sides)

| # | Agent | Model | tokens | tool_uses | duration | outcome |
|---|---|---|---|---|---|---|
| 1 | fact-check of `results.md` at 0c250706, one run | opus 5.5 | 287,792 | 76 | 829 s | 55 claims: 37V / 13MA / 3I / 2U; re-ran the three grading probes on main |

## All agents

| | agents | tokens |
|---|---|---|
| One reviewer, fresh | 1 | 148,954 |
| Skill pass | 8 | 1,267,118 |
| Fact-check of the write-up | 1 | 287,792 |
| **Dispatched by this session** | **10** | **1,703,864** (estimate 1.2M to 1.65M) |
