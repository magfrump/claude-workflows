# Fact-check brief (the same for every fact-check agent of this pass)

Check the factual claims the branch makes about its own code: comments and header blocks in the three scripts, the guide section, the research record, the two commit messages (`git log main..HEAD`), and test names and comments in `test/scripts/board.bats` that state a behaviour.

**Verify each claim against the code that actually exercises it** (callers, the place a value is consumed, the code that prints what a parser claims to match, the config or option state that gates it), not only the file the claim sits in. Where a claim is about runtime behaviour, run it: `timeout 600 bats -f answer-file test/scripts/board.bats` works in the clone, and small probes in your scratch dir are welcome. Say for each verdict whether it was executed or static.

## Claims that particularly need checking

These carry the most weight in this diff. The list is a floor, not the scope: check the other claims too.

1. `scripts/lib/board-answer.sh`, comment above `run_answer`: the function returns 0, 1 or 3; it is "never under if or ||, which would switch errexit off inside answer's subshell"; "the caller runs it under set +e (local - gives the options back on return, so a 1 never trips its errexit)". Check every return path of `run_answer` under the option state each caller really has (`board.sh`'s single-answer block and `answer_file`'s loop), including the paths that print "the board stopped".
2. `scripts/lib/board-answer.sh`, `project_line`: "sets P to it and M to the number of lines that match", and the `return 0` comment ("the loop's status is its last test's, which a caller under set -e must not see"). Check it against the loop it replaced in `answer` (same matching, same result).
3. `scripts/lib/board-answer.sh`, `log_run`: "none on a dry run"; and in `answer`, "every check passed; the first write is next" above the `DRY` stop. Check what runs before that stop and whether any of it writes to a registered repo, its checkout, its git objects or the run log.
4. `scripts/board.sh`: "DRY and WANT_SLUG are set here, never inherited, so a single answer is never a dry run." Check against the environment, `scrub_reexec`, and the order of the assignments and the dispatch.
5. `scripts/board.sh` usage block and argument checks: the three accepted forms, and what each refused form prints and exits with (the guide says exit 2, "or an answers file that is not a readable file").
6. `scripts/lib/board-answer-file.sh` header: "This file only parses: every answered line goes through lib/board-answer.sh's run_answer, with all of answer's checks, so the board keeps one write path (S3)"; "Skipped: blank lines, an entry line with no `: TEXT`, and every other line the listing prints. Anything else prints `IGNORED LINE N: ...`". Check `board_line` against every line the listing can really print (`render_text` and the footer in `scripts/board.sh`, and what `scripts/lib/board-collect.sh` feeds it), in both directions: a listing line that is not skipped, and a non-listing line that is.
7. `entry_line`'s comment: "sets E_ID, E_SLUG and E_TEXT and returns 0 for an answer; returns 1 for an entry with no `: TEXT` (skipped); returns 2 for a line that is neither." Check each return path, including slugs or text that hold `:`, tabs, and single blanks.
8. `answer_file`: "The same project (by its registry line, when exactly one matches) and ID"; "Not under if or ||, which would switch errexit off inside answer"; "The most severe code wins: 3 (written, a checkout behind) > 1 > 0"; the footer's counts.
9. `guides/cross-project-board.md`, the new section "Answering several at once: `answer-file`" and the two changed exit-code bullets: every bullet (what is skipped, what prints IGNORED, "a `NOT WRITTEN` with the line to paste", the stale-file rule, "Twice: ... refuses both; the other lines still run", what `--dry-run` writes and does not, the footer wording, and the exit codes 3, 1, 0 and 2).
10. Commit 54b7b020's message: "WANT_SLUG (the stale-file guard, compared with the entry's slug on main in the same read as the write)", "DRY (stop after every check, before the first object is written)", "Duplicates are refused by project (its registry line) and ID; any other line prints IGNORED LINE N", "Exit 3 > 1 > 0", and its Notes line.
11. `docs/working/research-2026-11-24-board-answer-file.md`: the line counts it gives for the three scripts at base, "`local -` restores the caller's options, so the file's loop can call it under `set +e` and read a 1", "It runs after the route checks, so an absent or watch entry keeps its own, clearer refusal", "A slug holding `:` would mis-split, and then the stale guard refuses it (fail closed)", "The answers file is read by its real path, resolved before `cd /`; an unreadable path is exit 2", and its Verification line.
12. The new and changed tests in `test/scripts/board.bats`: does each test's name and comment say what the test asserts, and does each assertion hold for the reason the name gives.

## What the report must carry

- A `Commit: e69bb568` line at the top.
- Every claim tagged with a `**Legibility-target:**` field: `for-author` for Incorrect, Stale and Mostly Accurate; `for-orchestrator-synthesis` for Verified and Unverifiable; `for-automated-gate` only for a parseable directive meant for a downstream gate.
- At the end of the report and of your final message, a Goal-Alignment Note in exactly this form, one short bullet per line:

```markdown
## Goal-Alignment Note
- Success criterion (restated verbatim): [paste the Success criterion line from the goal preamble exactly as given — do not paraphrase]
- Answered: [yes / partial / no — one phrase on what was / wasn't addressed]
- Out of scope: [what was set aside and why, or "none"]
- Escalate: [what the orchestrator should action separately, or "nothing"]
- Questions I would have asked: [1-3 short questions, only if scope was unclear; otherwise omit this bullet]
- Decisions I made: [1-3 short lines naming silent judgment calls between equally plausible interpretations; otherwise omit this bullet]
```
