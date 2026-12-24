# The cross-project board

`scripts/board.sh` shows which of your projects is waiting on you, and takes a one-line answer back to the right repo. It reads a list of repos and prints the open `you:` questions each one holds, as that repo's default branch has them. It calls no LLM and no network tool.

**Host only.** Run it in your own terminal on the host, never inside a `cc-isolated` session. It reaches the host as `~/.claude/scripts/board.sh` at the next release, through `install.sh`'s existing `scripts` payload (the reviewed diff and y/N you already approve), together with the `questions.sh`, `harness-feedback.py`, `lib/dev-cycle-read.sh`, `lib/board-collect.sh` (reading each repo), `lib/board-answer.sh` (writing an answer), `lib/board-answer-file.sh` (reading an answers file) and `lib/board-html.py` (the page) it needs beside it; with any of them missing it refuses to run (exit 2) (`harness-feedback.py` runs under `python3 -I`, on file contents read out of git). Nothing from a registered repo runs: every git call made in a repo is hardened (the lib's `git_harden`), only git objects are read and written (the one exception: an answer written in place, below, replaces one file and its index entry in the checkout that has `main` out), and output is scrubbed of control characters.

## The registry

`~/.config/claude-board/repos`, a text file you edit by hand:

```
# one absolute repo path per line; lines starting # and blank lines are skipped
/home/me/code/claude-workflows
/home/me/code/other-project
```

It sits outside every repo, so no project can add itself. A project is active while its line is there; comment the line out to retire it. `BOARD_REGISTRY` overrides the path (the tests use it); a relative one is taken from the directory you run the board in.

## Running it and reading the output

```
~/.claude/scripts/board.sh; echo "board exit $?"
```

One block per project:

```
== /home/me/code/other-project
   main 2026-11-12 · 3 open watches
   feedback: 3 not copied (F-020 to F-022): cd /home/me/code/claude-workflows && ~/.claude/scripts/harness-feedback.py ingest /home/me/code/other-project/docs/harness-feedback.md
   weekly: /home/me/code/other-project/docs/working/weekly/2026-11-20.md (2026-11-20)
   Q-012  you: judgment     pick-a-name
```

- The second line is the date of main's last commit and the number of open watches (`deferred`/`trigger` entries in `watching.md`), given as a count. The `feedback` and `weekly` lines are described below.
- Then each open owner entry as `ID  route  slug`, most costly route first, or `nothing open for you`. An entry already marked ANSWERED on main but not yet archived is left out. An entry whose answer cannot be read (for example, its questions file or an owner's answers file cannot be read, or two answers for it disagree) is not left out: it lists, with `UNREADABLE Q-NNN (check_answer: REASON)` on the line under it (on the page, with the card's other alarms), the project's other entries still list, and the project counts as unreadable (exit 1); `board.sh answer` refuses that entry for the same reason (its text drops the listing's `skip `, and the board breaks up any `==` in the listing's copy, which `answer-file` would take for a possible header and stop reading the answers below it: see "Answering several at once").
- What is read is main's commit (`docs/working/questions.md`, `questions-archive.md`, `watching.md`), not whatever branch or edits the checkout has: that is what the dev cycle reads.
- A project that cannot be read says so in its block, never as an empty list. Every such line starts `UNREADABLE` or `no questions doc on main` (a `feedback` or `weekly` line that failed starts with its own name, below); the common ones: `no questions doc on main`, `UNREADABLE (questions.sh check: …)` with the first refusal, `UNREADABLE: no branch named main or master`, `UNREADABLE Q-NNN (check_answer: …)` under an entry (above), `UNREADABLE: the board stopped reading this repo (exit N)` (or `the board's read of this repo ended with no reason recorded (exit N)`), or `UNREADABLE: the board could not read its own record of this project (…)` (a fault in the board itself; the page is refused for the same record). A bad registry line prints `REGISTRY LINE N: …`.
- `UNREADABLE: the checkout's path, as git gives it, holds a line break (core.worktree in the repo's git config?), so the feedback and weekly lines are not shown`: both lines name files by that path, and the text after the break would have printed as a line of its own. The project counts as unreadable (exit 1) and its questions still list. Any other line that would hold a line break (through a file name, say) is left out the same way, as `UNREADABLE: a line of this project held a line break and is not shown …` (`the feedback line` or `the weekly line` when it was one of those).
- `REGISTRY LINE N: not a git repository (git: fatal: detected dubious ownership …)` means the repo is owned by another user on the host. The board hides your global git config, so your `safe.directory` setting does not apply. That is deliberate: a repo another user owns is refused, for listing and answering alike. Run the board as that user, or take ownership of the repo.

## The feedback and weekly lines

**Feedback.** For a project whose main has `docs/harness-feedback.md` (see `guides/harness-feedback.md`), the board compares its entries with the stored copies on claude-workflows' main, `docs/working/feedback/*.md`, matching by the `Project:` line inside each file, not the file name. claude-workflows is the one registered repo whose main holds both `guides/harness-feedback.md` and `scripts/harness-feedback.py`; its own block has no feedback line. The comparison is `harness-feedback.py pending`, `ingest`'s own entry signature (ID, slug and meta line), so what it says `ingest` would do is what `ingest` does. The line reads:

- `feedback: N entries, all copied`.
- `feedback: K not copied (F-a to F-b), C changed (F-x to F-y): cd CW && ~/.claude/scripts/harness-feedback.py ingest P/docs/harness-feedback.md`: entries missing from the stored copy, or whose text changed (an edited bullet) with the same signature, and the command that copies them. The command names the installed script, run from your claude-workflows checkout; it reads the project checkout's file, so run it with that checkout on main: the board judged main's file, and a branch's file (another `Project:` line, say) can make `ingest` store a second copy. Commit the copy: the count drops once that commit reaches claude-workflows' main.
- With **no command**, because `ingest` would refuse or store a duplicate: `F-NNN differs from the stored copy …` (an old entry's ID, slug or meta line changed, or the stored copy has more entries); `its stored copy is X, not docs/working/feedback/NAME.md, so ingest refuses until it is renamed` (the stored file has another name); `stored under Project OTHER (X); renamed?` (the project's entries are stored under another `Project:` name); or `X holds Project OTHER` (its name's file belongs to another project). Settle the rename first: `ingest` refuses these states, and for the two renamed ones (another file name, another Project) prints the `scripts/harness-feedback.py rename` command that moves the stored copy to `docs/working/feedback/NAME.md` and rekeys its seeds (`guides/harness-feedback.md`, "A renamed project"); commit, and the next `ingest` seeds only new entries.
- `feedback UNREADABLE: …`: the project's file is not a regular file on main, or fails `check` (the first problem is shown), or `pending` stopped (`harness-feedback.py pending stopped (exit N): …`).
- `feedback NOT COMPARED: …`: a stored copy fails `check` or is not a regular file, two stored copies hold one `Project:` name, two registered repos hold the harness (a worktree or subdirectory line of one repo counts once), or a repo's main holds one of those two files while the other is there but not a regular file (a symlink, say), so the board cannot tell whether it is the harness (a symlinked `guides/` or `scripts/` directory is read as absent). It shows on every project with a file.
- No line: the project has no file, or no registered repo holds the harness; the latter adds one footer line, `feedback not compared: no registered repo holds the harness …`, and leaves the exit code alone.

**Weekly.** For a repo whose main has `docs/working/weekly/` (the dev cycle writes one digest a week), `weekly: PATH (DATE)` names the latest `YYYY-MM-DD.md` there dated on or before today (your local date, as the digest takes it). An edition dated after today (a mistyped year, say) is never shown in place of the real one: the line adds `; skipped future-dated PATH`, or `; skipped N future-dated, the newest PATH`, so you can rename or remove it. A name that is not a real date (`2026-13-40`) is not an edition. The path is the checkout's file, which matches main's while main is checked out; otherwise the edition reaches the checkout when it next takes main. `weekly: none yet` means the directory holds no edition dated on or before today (the skip note follows it when a future-dated one is there). `weekly UNREADABLE: …` means `docs/working/weekly` (or a directory above it) is not a directory on main, or the latest edition is not a regular file; an older edition is never shown in its place. No directory, no line.

Every `UNREADABLE` or `NOT COMPARED` line counts the project as unreadable (exit 1); its questions still list. A project whose questions doc cannot be read stops before these lines.

A footer counts projects, open entries and unreadable ones (an entry whose answer cannot be read counts as open, and its project as unreadable). Each run appends one line to `~/.local/state/claude-board/runs.log`.

## The page: `board.sh html`

```
~/.claude/scripts/board.sh html [OUT]; echo "board exit $?"
```

It prints the listing as usual and also writes one HTML page to `OUT`, else `BOARD_HTML`, else `~/board.html` (a relative `OUT` is taken from the directory you run it in). The page is rendered from the same per-repo read as the listing (`lib/board-html.py` from `lib/board-collect.sh`'s records), so it shows nothing that read did not collect; it adds each entry's `Opened:` date and age, which the listing leaves out. Open it in a browser or VS Code; for a phone, open it through a VS Code tunnel or copy the file. The board serves nothing.

- **Columns.** Each project is one card in the first column it matches: **Waiting on you** (any open `you: judgment` or `you: terminal` entry, or a read that stopped, since its entries are then unknown; an entry whose answer cannot be read counts by its route like any other), **Playable** (any open `you: walkthrough` entry), **Active** (main's last commit 7 days ago or later), **Parked** (everything else). The rule, without the unreadable-entry clause, is repeated in the page's footer, and a column with no project says `none`.
- **A card** holds the project's name and path, main's last-commit date and age, the open watch count, the `feedback` and `weekly` lines (the weekly edition as a `file://` link to the checkout's file), and each open entry as ID, route and slug with its age from `Opened:`, oldest first within each route. Every `UNREADABLE` or `NOT COMPARED` line, and any `REGISTRY LINE` or footer note, shows as a highlighted line, never hidden.
- **The answers file.** Below the columns, a `<pre>` block holds each project's `== PATH` line and entry lines exactly as the listing prints them, ready to copy into the answers file (`board.sh answer-file`).
- **Safe to open.** The page holds no JavaScript, no external fonts, images or links (only the `file://` weekly links), and inline CSS for light, dark and phone-width screens. Every string from a repo is HTML-escaped (Python's `html.escape`), after dropping the control and bidi characters the listing's scrub drops.
- **Written atomically.** The page goes to a temp file beside `OUT`, then is renamed over it, so the page is mode 0600 (private to you) and a symlink at `OUT` is replaced, not written through. If rendering or writing fails, the board says `the page was not written to OUT: …` and exits 1, and an old page stays as it was, with no partial file.
- **Only a page is replaced.** Something already at `OUT` is replaced only when it is a page the board wrote: a regular file that starts with the lines every page starts with (a `generator` line among them). Anything else is left as it is, and the run refuses before it reads any repo (exit 2): `board: refusing to run: OUT exists and is not a page board.sh html wrote, so it is left as it is (move it away, or give another path)`, or `… exists and cannot be read (…)`. So `board.sh html answers.txt`, typed for `answer-file answers.txt`, does not turn your answers into a page. A symlink at `OUT` is the one exception: the link is replaced, never the file it names (a symlink to a directory is refused as a directory is). A page from before pages carried the `generator` line (the same first lines without it) counts as the board's and is replaced.
- **Exit codes** are the listing's, plus: `1` when the page was not written; `2` (before any repo is read) when `OUT` is a directory, its directory does not exist, or something is there that is not a page of the board's; and `2` for arguments other than `html [OUT]`: `html` takes no flag, so an `OUT` that starts with `-` (`--help`, `--dry-run`) is refused with `html takes no flag: …` (`./-x.html` names such a file). An unreadable project still gets its card, and exits 1 as the listing does.

## Exit code

- `0`: every listed project was read.
- `1`: a bad registry line, an unreadable project (a `feedback` or `weekly` line marked `UNREADABLE` or `NOT COMPARED` included), an empty registry, or the run log could not be written. The other projects still print.
- `2`: the run refused before reading any repo: no registry or one that cannot be read, `questions.sh`, `harness-feedback.py` or a lib (`lib/board-answer-file.sh` and `lib/board-html.py` included) missing beside the script, no temp directory (`mktemp -d` under `TMPDIR`, else `/tmp`, failed; a relative `TMPDIR` is taken from the directory you run the board in), no `perl` (the scrub needs it) or `python3` (`questions.sh check` needs it), arguments other than the `answer` and `answer-file` forms below or `html [OUT]` (or an answers file that is not a readable file), `html`'s `OUT` a directory, in a missing directory, starting with `-` or holding something that is not a page of the board's, or a today's date that is not a real `YYYY-MM-DD` date (only a test's `BOARD_TODAY` can set one; the board needs GNU `date`, as the digest does).
- `3` (`answer` and `answer-file` only): the answer is on main, but the checkout that has `main` out could not be brought level with it; the repair is printed (see "In place" below). A run that stops unexpectedly after the branch moved exits 0 instead, with no repair printed (see the paragraph after the "When it prints instead" list).

## Answering

```
~/.claude/scripts/board.sh answer PROJECT Q-NNN 'TEXT'
```

`PROJECT` is a registry line, or its last part when exactly one line ends in it (`claude-workflows`). Quote `TEXT` so it reaches the board as one argument.

**What it writes, and where.** One commit on that repo's default branch (the branch `origin/HEAD` names, else `main` or `master`), made from git objects alone: no checkout, and no working tree or index of the repo's own unless `main` is checked out (see "In place"). The commit changes two lines of `docs/working/questions.md`: the entry's `**Needs:**` line gets `**Status:** ANSWERED`, and directly under it goes `Q-NNN: TEXT (owner, board YYYY-MM-DD)`. Its subject is `docs(questions): answer Q-NNN from the board`, its author and committer are you (your `GIT_AUTHOR_NAME` and the like, else `user.name` and `user.email` in your global git config), and the branch moves by compare-and-swap, so a commit that lands on main meanwhile is never overwritten. Before the branch moves, the board checks that the new commit changes exactly those two lines and that the dev cycle's own reader (`check_answer`) reads the entry as answered.

The confirmation names the entry's slug, so a mistyped project or ID shows, and says how the cycle reads the answer: `keep`, `drop` or `done` for a leading `[1]`, `[2]` or `[3]`, or `unrecognized` for anything else, which an entry that waits on an option (a merge entry, say) does not act on.

**When the cycle sees it.** The repo's dev cycle reads answers from main's commit, so it picks this one up at its next iteration, lists the commit among the `answers` it saw, and archives the entry. Nothing needs to be told.

**In place, when `main` is checked out.** Most repos keep `main` checked out in their one checkout. Then the board writes there too, but only if that checkout's `docs/working/questions.md` is unmodified: its bytes must equal both main's committed copy and the checkout's index entry (read from git objects and raw bytes, never with `git status`, so no filter in the repo runs). The branch moves first; then the board replaces that one index entry (`git update-index --cacheinfo`, run against an empty work tree so that git reads no file there, not even to re-check other entries, and no filter runs) and then that one file (a temp file beside it, renamed over it). Nothing else in the checkout changes: other edits, staged or not, stay as they were, and `git status` there shows nothing new. If the index entry or file cannot be replaced after the branch moved, the board says main has the answer, exits 3, and prints the repair: `git -C CHECKOUT checkout HEAD -- docs/working/questions.md` (if that file holds no edit of yours). It never says "not written" then.

**When it prints instead.** If the board cannot write safely, it moves no branch, prints `NOT WRITTEN to PROJECT: REASON` and the line to paste into that repo's session (a multi-line answer prints as typed), and exits 1. Exit 0 (or 3) always means main has the answer, even if the run log could not be written after. If the board's own output cannot be written (a closed pipe), trust the `WRITTEN` line or the repo's log over the exit code. It prints instead when:

- `main` is checked out and that checkout's `questions.md` is modified or has a staged change or an index flag, the checkout is mid-merge, cherry-pick, revert, rebase or bisect, it is not at main's commit, or `docs/`, `docs/working/`, the file or its `.git` is a symlink;
- the answer is more than one line, empty, or holds a control character or invalid UTF-8: a multi-line answer needs a session's judgment to record;
- the entry is absent, already ANSWERED, duplicated, inside a code fence, in the archive, a watch in `watching.md`, or not on a `you:` route; or `questions.md` is unreadable, holds a carriage return or is not a plain file;
- the entry is already answered with an option in an owner's answers file (a line there the cycle reads as prose does not stop it, and the board records the option, unless that line is a bare `Q-NNN:` whose next line holds a different option, or a range line there holds one and it cannot be told whether the entry existed when that line was last changed: then the check on the new commit refuses and main does not move), or its answer cannot be read (the reason the listing shows under it, without `skip ` and with any `==` in a file name as check_answer prints it);
- a worktree is rebasing `main` or bisecting from it, or the repo is bare with `HEAD` on `main` (HEAD's reflog would be written too);
- the repo keeps its refs in a reftable, defines hooks in git config (`hook.*`), or its default branch's name holds a slash: shapes the board's checks do not cover;
- `.git` holds a symlink at the ref, its reflog, `packed-refs`, `refs/`, `logs/`, `objects/` or an object directory, or (with `main` checked out) at that checkout's git directory, its `index` or `logs/HEAD`, through which a write could land outside the repo;
- `main` moved while the board wrote (the compare-and-swap lost);
- git knows no identity for you, the project is not one registry line, or the repo cannot be read (another user's repo included);
- the project's directory cannot be entered, or the board cannot make its temp directory;
- the board stops on an error it does not model before the branch moves (a command of its own failing). It prints `NOT WRITTEN to PROJECT: the board stopped (exit N) before moving PROJECT's main` and the line to paste, as for any other reason; any message from the failing command is on stderr, written before them (a terminal may show the two streams in either order).

If the board stops after the branch moved, it says `board: PROJECT's main has the answer, but the board stopped after writing it` on stderr and exits 0, never "not written"; a checkout with `main` out may then be behind it, and the repair is the `git checkout HEAD --` line above. Such a run appends no `answer` line to the run log.

Every other answer the board writes or refuses with `NOT WRITTEN` appends `answer Q-NNN written` (`written in place`, or `written, checkout behind`) or `answer Q-NNN printed` to the run log (not on a dry run, not for a run refused with exit 2, and not for an `answer-file` line refused as answered twice). The design is `docs/working/research-2026-11-12-host-board-answer-route.md`; the units' records are `docs/working/research-2026-11-12-host-board-answer-commit.md` (the commit) and `docs/working/research-2026-11-12-host-board-answer-in-place.md` (in place).

## Answering several at once: `answer-file`

```
# save the listing, then edit it
~/.claude/scripts/board.sh > ~/answers.txt
~/.claude/scripts/board.sh answer-file ~/answers.txt --dry-run
~/.claude/scripts/board.sh answer-file ~/answers.txt; echo "board exit $?"
```

Add `: TEXT` after the slug on each entry you want to answer, and leave the rest of the file as the board printed it:

```
== /home/me/code/other-project
   main 2026-11-12 · 3 open watches
   Q-012  you: judgment     pick-a-name: [1]
   Q-013  you: terminal     run-the-paste
```

- A `== PATH` header sets the project for the lines below it, matched against the registry as `answer`'s `PROJECT` is (the line, or its last part).
- A line that starts `==` but is not `== PATH` (the blank lost, as in `==/home/me/code/other-project`) prints `IGNORED LINE N: not a == PATH header …` and ends the project above it. So does any other line the board cannot read, unless it starts `Q-` (`IGNORED LINE N: not a line the board prints, so the lines below it answer nothing until the next header: …`): it may be what is left of a header (`= /home/me/code/other-project`, one `=` lost). A line the board prints is read the same way when it holds `==` (a header run onto its end, the line break lost). The answers below such a line go to no project, never to the one above: each prints `IGNORED LINE N: an answer below the bad header on line M: …` (or `below line M, which the board could not read and may have been a header`), until the next good header. A mangled entry line (it starts `Q-`) is ignored alone, and the lines below it still answer.
- An entry line is `Q-NNN`, two or more blanks, the route, two or more blanks, the slug, then `: TEXT`. One line is one answer; a colon with nothing after it is refused as an empty answer, not skipped.
- Skipped, with nothing printed: blank lines, an entry left as the board printed it (the line ends at its slug), and every other line the board prints to its listing (the `main` line, `feedback`, `weekly`, `nothing open for you`, `UNREADABLE …`, `REGISTRY LINE …`, `html`'s `board: wrote the page …` and the footer). A listing saved with `2>&1` may also hold an error line of the board's (`board: the page was not written …`), which is not one of these.
- Any other line prints `IGNORED LINE N: …` and counts toward exit 1, so a line the board cannot read is not passed over: a missing colon (`run-the-paste[2]`), an answer typed over the slug (`[2]`, `done`), text typed onto the slug (`run-the-paste2`), single blanks between the columns, a missing route, an answer above any header. An entry counts as left unanswered only when its last column is a slug and nothing else (lower-case letters, digits and hyphens, the rule `questions.sh check` holds a heading to) and, while its ID is open on the project's main, only when its route and slug are the ones main has (`IGNORED LINE N: not the line the board prints for Q-NNN (route …, slug …), and no : TEXT after the slug`). What still passes unread: a slug-shaped line for an ID main no longer lists (a listing saved before that entry was answered and archived), and such lines under a header that names no registered project or one whose main cannot be read (an answer there prints `NOT WRITTEN` with the reason). The footer's counts show an answer that did not register: one fewer than you typed.
- Each answer goes through `answer` itself, with every check above, and prints its `WRITTEN` or `NOT WRITTEN` lines (a `NOT WRITTEN` with the line to paste). The one exception is an answer given twice (below), which is refused before it reaches `answer`.
- **Stale file:** the slug on the line must be the entry's slug on main, or the line is refused (`NOT WRITTEN … slug differs`). That catches a file saved before the IDs moved.
- **Twice:** the same project (by its registry line) and ID answered on two lines refuses both; the other lines still run.
- `--dry-run` runs every check that comes before the first write and prints `WOULD WRITE to …` for each line that passes them: no commit, no git object and no run-log line. The checks made on the new commit, and the compare-and-swap that moves the branch, run only on a real run, so a `WOULD WRITE` line can still end `NOT WRITTEN` then (main moving in between, say).

A footer counts the lines: `W written, N not written, I ignored lines; exit X` (`1 ignored line` for one; `--dry-run, nothing written: W would be written, N would not, …` on a dry run). The run log gets one `answer-file` line beside each answer's own; as for `answer`, a run log that cannot be written is reported but leaves the exit code alone.

**Exit code**, the most severe that holds: `3` > `1` > `0`.

- `3`: at least one answer is on main while its checkout could not be brought level (the repair printed, as for `answer`), whatever else happened.
- `1`: otherwise, at least one line was not written or ignored, or the file holds no answered line. A line on which the board stops unexpectedly before moving main is not written, and prints `NOT WRITTEN` with the line to paste like any refused line (one that stops after moving it counts as written, with `main has the answer, but the board stopped after writing it`), and the lines after it still run.
- `0`: every answered line was written (on a dry run: would be).
- `2`: the run refused before reading any repo, as for the listing.
