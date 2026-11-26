## Escalations

| # | Escalation | Location | Raised by | Addressee |
|---|---|---|---|---|
| E1 | `run_answer` turns errexit back on, so on the "the board stopped (exit N) before moving main" path `( nope … ); return 1` exits the whole process: under `answer-file` the remaining lines never run, no footer or `answer-file` run-log line is written, and an earlier exit 3 becomes 1. A real behaviour defect, not a doc fix | `scripts/lib/board-answer.sh:176-182` | r1 (Claims 38b, 21), r2 (Claim 41b), r3 (Claim 34b) | security-reviewer and the correctness critics (r2); orchestrator (r1, r3) |
| E2 | An entry whose last column has no blank and no colon (a typo such as `run-the-paste[2]`) is read as an unanswered entry and skipped with nothing printed and nothing counted; with another good line the run exits 0. A fail-loud (H2) gap | `scripts/lib/board-answer-file.sh:38-42` | r2 (Claim 32b) | orchestrator |
| E3 | Sibling critics own code-quality and refactor judgements; `install.sh` packaging was not checked (not in the diff) | — | r1, r2 (Out of scope) | orchestrator |
