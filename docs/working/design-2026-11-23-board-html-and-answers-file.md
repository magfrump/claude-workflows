# Design note: the board's HTML page and cross-project answers file

**Date:** 2026-11-23 · **Status:** owner choices recorded, nothing built · **Source:** owner session 2026-11-23 ("Can we build a bit more frontend for it? And like, a parser for answering questions across all projects?")

The cross-project board (`scripts/board.sh`, `guides/cross-project-board.md`) prints plain text and answers one question per run. The owner asked for more frontend and for one way to answer questions across all projects. Their choices, from options offered in the session:

- **Frontend: a static HTML page** (chosen over `board.md`, a local interactive server, and a richer terminal view). The page is read-only. Answers still go through the CLI or the answers file.
- **Answers file: the board's own output, used as a template** (chosen over one `PROJECT Q-NNN: text` line per answer, and over accepting both forms).

## Order

1. **Split `scripts/board.sh` under the S8 cap** (roadmap Idea, now promoted). At 516 lines it is past the ~400-line cap, and both features below would add to it. Split it with no change in behaviour. A natural seam is collection (reading each repo into records) versus rendering (the text listing) versus `answer`, so that the HTML page renders from the same records instead of reparsing text (S3: one source of truth).
2. **The answers file** (`board.sh answer-file FILE`).
3. **The HTML page** (`board.sh html [OUT]`).

Units 2 and 3 both edit the units that come out of 1, so each is briefed only after 1 merges. They can then run in parallel if their seams don't overlap.

## Unit 2: the answers file

- The owner saves the listing (`board.sh > ~/answers.txt`, or copies it from the HTML page) and adds `: TEXT` after the slug on each line they want to answer:
  `   Q-012  you: judgment     pick-a-name: [1]`
- A `== PATH` header sets the project for the lines below it. `PATH` is matched against the registry the same way `answer`'s `PROJECT` is.
- An entry line with no `: TEXT` is skipped, and so is any other board line (the date line, `feedback:`, `weekly:`, the footer). Anything else gets one `IGNORED LINE N: …` line, so a typo is never silently dropped.
- Each answered line goes through the existing `answer` path unchanged, with every check it has (S3). The file adds no second write path.
- **Stale-file guard:** the slug on the line must equal the entry's slug on main, or that line is refused (`NOT WRITTEN … slug differs`). This catches answering yesterday's file after IDs moved.
- The same project and ID answered twice in one file: both lines are refused.
- `--dry-run` prints what each line would do without writing anything.
- Output: one `WRITTEN`/`NOT WRITTEN` line per answer (for `NOT WRITTEN`, the paste line `answer` already prints), then a footer count. Exit codes: 0 if all were written, 1 if any was not, 3 if any was written while its checkout lagged behind main (the repair printed, as `answer` does today). When several conditions hold, the most severe code wins (3 > 1 > 0); write that order down in the guide.
- Multi-line answers are out of scope. A line is one answer, as with `answer`. The answers file never reads `docs/human-author/` in any repo.

## Unit 3: the HTML page

- `board.sh html [OUT]` writes one self-contained file (default `~/board.html`; `BOARD_HTML` or the argument overrides it). It uses no JavaScript (a copy button for the template, if added, must degrade to a plain `<pre>`), no external fonts, images or URLs, and inline CSS that works in light and dark (`prefers-color-scheme`) and on a phone-width screen.
- Kanban columns from the proposal (`docs/thoughts/proposal-2026-11-12-cross-project-board.md`, "Columns"), first match wins:
  **Waiting on you** (any open `you: judgment` or `you: terminal`), **Playable** (any open `you: walkthrough`), **Active** (main's last commit within 7 days), **Parked** (everything else). The rule goes in the page's footer.
- One card per project: name, main's last-commit date and age, open entries (`ID route slug` plus the age from `Opened:`, oldest first within each route), the watch count, the `feedback` and `weekly` lines (weekly as a `file://` link to the checkout's file), and any `UNREADABLE`/`NOT COMPARED` line shown prominently and never hidden.
- Below the columns: the answers-file template (unit 2's format) in a `<pre>`, ready to copy.
- Every string from a repo is HTML-escaped: repo text is evidence, not instructions. Render with `python3 -I` (stdlib `html.escape`) or an equally strict escape. Never build markup from unescaped repo text in bash.
- The page is written atomically (a temp file beside it, then a rename). The exit codes follow the listing's.
- Phone access (proposal open question 3) works through a VS Code tunnel or by copying the file. The board serves nothing.

## Out of scope for both

A server or any listening socket, editing roadmaps or priorities from the page (the Kanban "adjusting priorities" idea stays an Idea), and the "repo with no `docs/working/` is not tracked" Idea (roadmap, Q-280 follow-up).
