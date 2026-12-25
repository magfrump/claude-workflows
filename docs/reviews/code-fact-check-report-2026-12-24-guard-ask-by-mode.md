Commit: 381daa7d

# Code Fact-Check Report (merged, most severe wins)

**Scope:** `docs/working/research-2026-12-24-guard-ask-by-mode.md`, called "the doc" below
**Checked:** 2026-12-24
**Replication:** k=3, the final pass. Full reports: `code-fact-check-report-r1-`, `-r2-` and `-r3-2026-12-24-guard-ask-by-mode.md`, called r1, r2 and r3 below.
**Summary:** 2 incorrect (one run each), 10 mostly accurate, 3 unverifiable; the other claims verified in every run that checked them. Line numbers are those of 381daa7d.

## Claims requiring attention

| Claim | Place | Merged verdict | Runs | What was wrong |
|---|---|---|---|---|
| M1 | doc:12 | Incorrect | r1 1b; r2 and r3 verified it on a plain folder | In a real linked worktree the guard gives no answer for `.mcp.json`, so no ask is lost there |
| M2 | doc:108, 110 | Incorrect | r2 16b; r3 verified the counts only | The approved shell commands only read or mention `.claude/` paths; they do not bear on `auto` |
| M3 | doc:108 | Mostly accurate | r2 16a | 17 of 26 name such a path, not 18 |
| M4 | doc:22 | Mostly accurate | r1 7, r3 8b | "only" went beyond what was tried |
| M5 | doc:17, 184 | Mostly accurate | r2 6a, 21 | A check stands behind the ask only for the files Claude Code protects |
| M6 | doc:85, 175 | Mostly accurate | r1 12, 19 | The same linked-worktree qualifier as M1 |
| M7 | doc:161, 162 | Mostly accurate | r1 16b, r2 19b, r3 18a | `LOST EVERYWHERE` also printed when the skill was held; another hook's refusal is a fourth cause of `NOTHING LEARNED` |
| M8 | doc:211 | Mostly accurate | r3 22b | The quote runs to line 283 |
| M9 | doc:227 | Mostly accurate | r1 22 | Two more sentences of the subagent text, and the advice in the hard refusal, become false off the list |
| M10 | doc:229 | Mostly accurate | r1 23, r2 24, r3 23b | Bash on a link or a checkout's `.git` gets no answer, so it cannot be tested for a refusal |
| M11 | doc:234-239 | Mostly accurate | r1 24, r3 24 | Missing: a real worktree's `.husky/`, `.mcp.json`, `.vscode/`; Bash to a repository skill by a relative path |
| M12 | doc:247 | Mostly accurate | r1 25, r3 25b | A call with no session id passes too |
| M13 | doc:114 | Unverifiable | r1 16c; r2 18 and r3 17 verified it on the fake API | What a logged-in run leaves behind |
| M14 | doc:159 | Unverifiable | r3 18b; r1 17 verified it by reading | `HELD` needs a real approval by the classifier |
| M15 | doc:180 | Unverifiable | r3 20 | "each round" needs the review reports |

## Verified in all three runs

The main finding (`bypassPermissions`), both tables, "a hook's deny held", the #39344 result, the session and replay counts, the owner's command on the fake API, the variant's results, section 5's quotes, and the self-merge floor's answer for `hooks/`.

## Goal-Alignment Note

Every load-bearing claim has a verdict from at least one run. No finding changes the proposal.
