## Review: `board.sh answer-file` (diff ad2dcd30..HEAD, scripts/ test/ guides/)

I found one major bug. Everything else is minor or a nit. The 6 existing answer-file bats tests pass. I wrote a probe bats file in scratch only and edited nothing tracked. The probe is at /tmp/claude-1000/-workspace/0b9212fc-7262-4090-b79a-b80ab1d55080/scratchpad/2026-11-24-board-answer-file/review1/t/p.bats

### MAJOR: an unexpected stop in one answer kills the whole answer-file run and can turn exit 3 into exit 1
**Where:** `scripts/lib/board-answer.sh:176-181` (`run_answer`).

**The cause:** `run_answer` runs `set -e` again after the subshell. On the `rc > 1`, not-moved branch it then runs `( nope "the board stopped (exit $rc) ..." ); return 1`. `nope` exits 1, and with errexit on, the subshell's status 1 exits the whole script at that point, so `return 1` is never reached. `local -` only restores options on a normal return, and the comment at :170-172 ("so a 1 never trips its errexit") is wrong for this line.
- **Single `answer` path:** no visible regression, because the script exits 1 either way.
- **`answer_file`:** the loop stops at the first such line. Later lines are never tried, no footer prints, and there is no `answer-file` run-log line. The exit is 1 even when an earlier line already returned 3, which breaks the 3 > 1 > 0 precedence and the guide's "3 ... whatever else happened".

**Reproduction 1 (lost answer):** a copy of the board whose `check_answer` returns 7 for Q-002 (the same injection the existing "read that stops part way" test uses), with a file of `== alpha` / Q-002 answered / Q-001 answered.
- Observed: exit 1, only `NOT WRITTEN to alpha: the board stopped (exit 7)...`. Q-001 was never written, `git log main` is unchanged, and there is no footer.

**Reproduction 2 (wrong exit code):** `onmain alpha` with the mv shim, Q-001 first (returns 3), then Q-002 (returns 7).
- Observed: the WRITTEN...behind block, then NOT WRITTEN, then exit 1. There is no footer and the expected exit is 3.

**Fix:** `( nope "..." ) || :; return 1`, or don't `set -e` again inside `run_answer`.

**Test gap:** no test covers either `run_answer` branch: the "stopped before moving" branch (rc > 1) or the "main has the answer but stopped" branch (`return 0`). That holds for single and file mode, and before this change too. Add a file-mode test with the stop on a line before a good one, and one after a 3.

### Minor
1. **A duplicate refusal has no paste line** (`scripts/lib/board-answer-file.sh:70-72`). It prints its own `NOT WRITTEN ...answered more than once...` without the "Paste this ..." line. The spec ("for NOT WRITTEN, the paste line") and the guide ("a NOT WRITTEN with the line to paste") both say it should have one. It is also not logged as `answer Q-NNN printed`, though that part is arguably fine.
2. **The board.sh header comment is stale** (`scripts/board.sh:27`). It still says "3 (answer only)". The usage lines at :18-19 mention answer-file, but the Exit: paragraph does not.
3. **A failed run-log write doesn't change answer-file's exit** (`scripts/lib/board-answer-file.sh:88`). It only prints a message, while the listing sets exit 1 for the same failure. That matches single `answer`, but the guide doesn't say which rule answer-file follows, so either document it or align it.
4. **The board_line skip patterns are wider than the board's output** (`scripts/lib/board-answer-file.sh:24-25`). `^(feedback|weekly)[ :]` and `UNREADABLE*` drop any owner-typed line that starts with those words, silently. That is low risk because only entry lines carry answers. Answered entry lines start with `Q-` and never match these patterns.
5. **An empty answer is not "skipped"** (`scripts/lib/board-answer-file.sh:42`). An entry ending in `slug:` with nothing after it reaches `answer` and is refused with "the answer is empty", so it counts as not written (exit 1). That fails closed, which is good, but the guide's "an entry with no `: TEXT` is skipped" could say that an empty TEXT is refused.

### Nits
- On `--dry-run`, a refused line still prints "Paste this into that repo's session instead:". The owner is about to fix the file and run again, so "paste" is misleading there.
- `board.sh answer-file --dry-run FILE` (flag first) takes `--dry-run` as the file name and dies "not a readable file". That is loud, so fine, but the usage message would be clearer.

### Checked and correct
- **Stale-slug guard:** `oslug` is taken from `open_rows` before `slug` is overwritten. The listing prints the same `open_rows` third field, and the guard runs after the not-open and not-`you:` checks and before any write.
- **Duplicate key:** registry line plus ID. By-name and by-path spellings of one project collide, as tested.
- **`--dry-run`:** nothing before the `DRY` exit at board-answer.sh:237 writes to a repo. That covers `wt_scan`, `read_main`, `check_answer` and `gitdir_link`; `mkdir` goes only under TMP. `log_run` returns early under `DRY`, and the summary's `log_run` is skipped too.
- **Per-answer TMP:** `$base/f<line>` is unique per line. Every TMP path `answer` uses (`a`, `r`, `wts`, `index`, `moved`, `empty`, `msg`) lands under it, and the globals `answer` sets (`W`, `R`, `MAIN*`) stay in its subshell.
- **Env leaks:** `DRY`, `WANT_SLUG` and `AFILE` are reset at board.sh:73, after `scrub_reexec`, so an inherited `DRY=1` or `WANT_SLUG` cannot affect single `answer`. No test pins this; it would be a cheap regression test.
- **Exit-code line:** board-answer-file.sh:81 implements 3 > 1 > 0 correctly as long as the loop finishes (see the MAJOR bug).
- **Single `answer` regressions:** the moved-and-stopped branch maps to 0 and rc 0, 1 and 3 pass through as before. The `( nope )` change is the only behavioural difference, and it gives the same exit 1 in single mode.
- **Parsing:** the route column pads to 16 characters plus two blanks, so a single-blank route (`you: judgment`) splits correctly. The tab-and-space strip `$'\t'` inside the pattern works; I probed it. A missing colon, single blanks between columns, or text before any header all produce IGNORED.
- **S8 size limit:** board.sh is 174 lines, board-answer.sh 275 and board-answer-file.sh 94, all under ~400.

### Other test gaps
- A dry run in the in-place case (`onmain`) is not tested to leave W's index entry and file untouched. The code is right by inspection.
- No test that an inherited `DRY` or `WANT_SLUG` is ignored by single `answer`.