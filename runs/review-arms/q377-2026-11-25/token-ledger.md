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

## Skill pass

| # | Stage | Agent | Model | tokens | tool_uses | duration | outcome |
|---|---|---|---|---|---|---|---|
