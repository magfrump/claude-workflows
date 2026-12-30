# Research: the launcher's memory review ends on a long change

- **Goal**: However much Claude's saved memory changed, the launcher finishes its memory review, says when it showed only part of the change, and after a session reaches the exit scan.
- **Problem framing**: A step of the review that fails, or a reader that stops early, ends the whole launcher because errexit and `pipefail` are on. Considered and discarded: "the 200,000-byte limit is too low"; a higher limit only moves the size at which it breaks.
- **Project state**: This branch fixes `memory_review` and its two calls in `main` · follow-up to the build of 2026-12-29 that found it · not blocked (cite: docs/working/briefs/2026-12-29-memory-review-large-diff.md)
- **Task status**: complete (built, tested and reviewed in three passes)

## Reproduction

Reproduction: `bats test/cc-memory.bats` with the launcher of 959e6d5b. The tests "a long change", "a change is cut only past 200000 bytes", "a folder the review cannot list", the three "launch:" tests, the three new "discard:" tests, the two FIFO tests and "an edit that keeps the size and the time" fail there and pass after the fix.

A scratch script (not committed) called `memory_review` from a `bash -c` that sources the launcher, so errexit and `pipefail` were on as in a launch. A session's memory file had 8,000 lines (short of the limit) or 40,000 lines (749,023 bytes as shown). [observed]

| Lines | Mode | Answer | Before | After |
|---|---|---|---|---|
| 8,000 | start | keep | 0, kept | the same |
| 8,000 | start | discard | 0, discarded | the same |
| 8,000 | start | no terminal | 0, discarded | the same |
| 8,000 | exit | keep | 0, kept | the same |
| 8,000 | exit | discard | 0, discarded | the same |
| 8,000 | exit | no terminal | 0, left for the next launch | the same |
| 40,000 | start | keep | 141, no message | 0, says it was cut, kept |
| 40,000 | start | discard | 141, no message | 0, says it was cut, discarded |
| 40,000 | start | no terminal | 141, no message | 0, says it was cut, discarded |
| 40,000 | exit | keep | 141, no message | 0, says it was cut, kept |
| 40,000 | exit | discard | 141, no message | 0, says it was cut, discarded |
| 40,000 | exit | no terminal | 141, no message | 0, says it was cut, left for the next launch |

Just past the limit the old result varied: a file of about 200 to 220 KB ended in 141 on some runs and in 0 on others, and on those the text was cut with no notice (measured by the first review pass). The commit message of 1fe1614a says "past that size", which is too simple.

## What exists

- `memory_review PID MODE` in `devcontainer-config/cc-isolated.sh` stages the memory tree into a host-only git store, shows the change, puts the index back, and keeps, discards or leaves the change. `memory_discard` moves the folder's contents aside and restores the last kept state. `mgit` runs git on the store.
- `main` calls the review before the session (`start`) and after it (`exit`). `git_exit_scan` comes after the second call. [observed]
- `test/cc-memory.bats` called the review only with short changes, which is why no test caught this. Most calls also went through bats' `run`, which turns errexit off. [observed]

## Invariants

- Nothing unreviewed is loaded: a review that does not finish before a session must stop the launch. [observed: the comment above `memory_root`]
- A change under the limit prints what it printed before. [observed: old and new output compared byte for byte, at 8,000 lines and at exactly 200,000 bytes]
- The shown text goes through `cat -v` and the git options that defeat attributes and drivers. [observed]
- `pipefail` and errexit stay on for the script and `main` (the brief).

## A failed `git diff` (criterion 4)

- **Before**: `pipefail` gave git's status to the pipe and errexit ended the launcher there. The owner saw git's own error, if it printed one. After a session, the exit scan did not run.
- **After**: the review returns non-zero before it asks for an answer. Before a session, the launcher prints an ERROR line and starts nothing. After a session, it prints that the review did not finish, leaves the change in the store, and runs the exit scan. The next launch reviews the change again. (If a discard failed halfway, the next launch reviews what is then in the folder: kept memory can show as deleted, and a discard brings it back.)
- The new reader (`head`, then `cat` to nowhere) does not hide git's status: `pipefail` is still on. Tests: "launch: the exit scan runs, and the launcher says so, when any step of the review fails", where the row `shown` fails only the diff that is shown, and "launch: a review that fails before the session refuses the launch and says what to do (exit 1)".

## Does the exit scan always follow the review? (criterion 5)

After the fix, `main` reads:

```
  memory_review "$pid" exit || echo "memory: the review did not finish; the next launch reviews what is then in the folder." >&2 || :
  trap scan_interrupted INT
  local scan=0
  git_exit_scan "$ws" "$git_before" "$lws" || scan=$?
```

`||` turns errexit off inside the function, so no failing step in it can end the launcher; a signal still can. For the same reason each step whose failure matters now returns non-zero itself; otherwise a failed diff would lead to a question about a change nobody saw.

Paths that could end the launcher, or hold it up, before the scan, all in the old code:

| Path | Fixed here | Shown by |
|---|---|---|
| A change past the limit (141) | yes | tests on the function and on `main` |
| The `--stat` diff or the full diff fails | yes | test, broken `--stat` and `--no-textconv` |
| `read-tree` fails | yes | test, broken `read-tree` |
| `memory_discard` fails after a discard answer, a failed commit or a failed `add` | yes | test, three rows |
| `find` cannot list a folder a session made unreadable (it exits 1 and the assignment ended the launcher). Git only warns about such a folder, so the review would not have shown it | yes: treated like a symlink, so the change is discarded and moved aside | test, "a folder the review cannot list" |
| Ctrl-C while the change is printed after a session: the pipe ends in 130 | yes | a scratch probe with SIGINT to the process group: before, status 130 and no scan; after, the scan ran. At the question, Ctrl-C alone does nothing, before and after: the launcher waits for Enter. While git stages the tree, Ctrl-C leads to a discard, before and after; the scan follows and the kept copy stays. While `find` checks the tree, it ended the old launcher (130); now it leads to a discard too |
| Output cannot be written (stdout or stderr on a full disk) | yes: errexit is off inside the review, and the message in `main` ends in `\|\| :` | probes of the review passes |
| `head` cannot write what it shows (a full pipe on a non-blocking terminal, for one). The old launcher ended there; the first two versions of this fix lost the failure and could go on to keep text nobody saw | yes: `head … && cat`, so the review does not finish | test, the row `head` |
| A FIFO named `.gitattributes` beside another file: `git add` waits on it for ever, so the review never ends. Found by the second review pass | yes: the check for special files now comes before `git add`, and the tree is discarded. A process that plants the FIFO between that check and `git add` can still do it; during the refill of a discard it no longer can, since git then works in another folder | tests, "a FIFO makes keep impossible" and "discard: kept memory comes back whole" |
| The same FIFO in the folder the launcher was started from, often the checkout, which a session can write: `git diff --cached` reads attributes from the current folder. Found by the third review pass; no live process is needed | yes: `mgit` now runs git from the store's own `git` folder, which no session can write | test, "a FIFO named .gitattributes outside the memory folder" |
| A very large file: git reads it to stage it and again for each diff; in the third pass's probes 900 MB took 33 seconds and 1,000 MiB took 72, on a busy machine, and a sparse file of any size costs a session nothing | no: a slow review, not an endless one, and Ctrl-C while git stages it leads to a discard and the scan. In "For the dev cycle" |
| Standard output is a pipe whose reader has gone (`cc-isolated \| tee log`, and `tee` has ended): the first `echo` ends the launcher | no: it is the launcher's own output that is broken, not a step of the review | the second pass's probe |
| The launcher itself is killed (terminal closed, SIGTERM, SIGKILL) | no, and not specific to the review | read from the code |

A failed review before a session still stops the launch, as before. It now says so and names the way to go on.

## Pipes whose reader can stop early (criterion 6)

Every pipe in `cc-isolated.sh` was read. [observed]

| Reader | Where | Safe? |
|---|---|---|
| `head -c 200000` | `memory_review` | No. Fixed: `cat` reads the rest |
| `sha256sum`, then `cut` | the digest, id and fingerprint helpers and the workspace probe | Yes: both read to the end, and the text is short |
| `sort`, `tr`, `sed`, `wc -c`, `cat -v`, `scan_vis` (a `tr`) | manifest, host-tools line, profile list, the container's config hash and fingerprint, review, error blocks | Yes: each reads to the end |
| `grep '^[<>]'` | after `diff`, in the bless output | Yes: without `-q` or `-m` it reads to the end, and `\|\| true` covers no match |
| `grep -qvE` | the host-tools manifest check | Yes: it reads a file, not a pipe |
| `find … -print -quit` | `memory_review` | Yes: it is the writer into a substitution and ends itself |
| `diff <(…) <(…)`, `mapfile < <(…)` | manifest check, host-tool list | Yes: they read to the end, and a process substitution's status is not used |

## Design: how to show at most 200,000 bytes and still finish

Compact divergent design, folded in here. Prior pruning grep: no matches found for memory, sigpipe, `head -c`, launcher in the pruned lists.

Constraints: the pipe never ends early (hard); a failed diff stays visible (hard); the notice is right whenever something was left out (hard); `pipefail` and errexit stay on (hard); at most about three lines of growth (hard, S8); any size works (hard); same bytes as today under the limit (hard); simple to read (soft).

| # | Candidate | Verdict |
|---|---|---|
| 1 | Do nothing | Out: the bug stays |
| 2 | `\|\| true` after the pipe | Out: hides a failed diff |
| 3 | Accept status 141 only | Out: no notice without a second count, and a git killed by the same signal looks the same |
| 4 | `head`, then `wc -c` on what is left | Out: `head` may read past its limit on a pipe; GNU's does not, but nothing promises it, and then a short cut goes unreported |
| 5 | Count the whole text first, then show with `head` and drain with `cat` | **Survives** |
| 6 | Hold the text in a shell variable and slice it | Out: a very large change is held in memory and can end the shell |
| 7 | Write it to a temp file, then `head` the file | Survives: needs cleanup and about three more lines, and leaves memory text on disk if interrupted |
| 8 | One `awk` that prints up to the limit and counts | Survives: one git run, but a dense line, and `awk` versions differ on very long lines |
| 9 | No limit | Out: changes what a long review prints and floods the terminal |
| 10 | Open the change in a pager | Out: changes what the review asks and needs a terminal |

Decision: 5 (Path A). It beats 7 on cleanup and size and 8 on readability. Its one cost is a second `git diff` over the same index, which is staged once per review. Only a second launcher on the same project at the same moment could change it between the two runs. The notice gives the amount left out and the folder, and says to use an editor: `cat` on the file would send its terminal codes to the screen, which `cat -v` in the review disarms.

One-line choices:

- How to guarantee the scan: `||` at the call plus explicit returns. Moving the scan before the review would push its warning off the screen; `set +e` in `main` is out of scope.
- A discard empties the mounted folder and no longer moves it. The security review of the first pass found that a running container keeps a folder that is moved away, so a session started after a discard still read the discarded memory. That fault is on main, but this fix sends more changes to the discard (long ones used to stop the launch), so it is fixed here. The kept copy looks as it did, except that a top-level folder without them gets the owner's read, write and search permission. The first step gives those back, because a session can take them away and so make the discard fail.
- The refill is written beside the mounted folder and then moved in, and that folder is git's work tree for the step, so git neither writes nor reads in the mounted one. The move back uses `mv -f`: without it, `mv` would stop to ask about a read-only file a process had put there. The second review pass showed why: git writing in the mounted folder itself, as the first version of this fix did, could be led out of it by a process in the container that swaps a folder for a link, and `chmod -R` could change a file outside. On main neither was possible, because main refilled a folder the container did not have. With the refill moved in, 20 of 20 tries left the outside folder alone; before, the first try wrote to it. What is left of the `chmod` race can only add the owner's own permissions to a file the owner has.
- Each review starts from a fresh index. With the last one, `git add` skipped a kept file edited in the same second to the same size and with its old time put back, so that edit was never shown (on main too; found by the last fact-check). Setting the index back after the question is then no longer needed.
- A tree with a symlink or special file is discarded before git stages it, so its diff is no longer printed. It could not be kept anyway, and the kept copy has it.
- The unlistable folder joins the existing "cannot vouch for" case, since git would leave it out of what is shown.

## Gotchas

- Failure-pattern grep: FP-009, FP-129, FP-175, FP-182 (see Prior failures)
- Failure-pattern skip: FP-175 already covers an early-stopping reader under `pipefail`; the brief asks for no new entry.
- `||` around a function call turns errexit off all the way down, so a step added to `memory_review` later needs its own `|| return 1`. The comment above the function says so.

## Prior failures

- FP-175: a pipe into `grep -q` ends in 141 under `pipefail`. The same mechanism, with `head`.
- FP-009: `jq | sort | head` exits 141 with no output. The same mechanism.
- FP-129, FP-182: a non-zero status under `pipefail` or errexit ends a script early. The same class as the `find` path above.

## Prior art

The sibling calls in `main` (`git_exit_scan … || scan=$?`, `fo_launch … || true`, `memory_prepare … || { echo ERROR …; }`) already handle a status with `||`.

## For the dev cycle

Most of these come from the review passes (`docs/reviews/security-review-2026-12-29-memory-review-large-diff.md` and its siblings). None is a fault this branch added.

- **A host check is owed.** The mounted-folder fault above follows from how bind mounts work and was shown with a process that held the folder, not in a container. On the host, after the release: change a memory, launch, answer discard, and list `/claude-memory` in the container. It should show the last kept state, and a file made in `/claude-memory` afterwards should show up in the store's `tree` folder on the host. Then leave a shell in a subfolder of `/claude-memory` during a discard and try `ls ..` from it: it should not list the store's `discarded` folder. The install probe does not reach this code: it exits before the review.
- **A container that is running now may already have a discarded folder mounted.** The config hash covers the launcher itself, so the first launch after this release recreates it.
- **A `.gitattributes` file with `ident` can hide text from the review.** git replaces the text inside `$Id: ... $` when it stages the file. The owner has to keep a visible `.gitattributes` line; the hidden text can come in the same change. After that, a change inside `$Id: ... $` gives no question at all. A likely fix, tried by the second pass: one line in `memory_prepare` that writes `* -ident -text -eol -working-tree-encoding -filter` to the store's host-only `git/info/attributes`.
- **Memory can change after it was shown.** A keep stages the tree again, and the container is running, so a process left in it can write after the review. The same process can put a file back after a discard, or plant a FIFO after the check for one. A likely fix: pause the container during the review, or commit what was shown and give git a time limit.
- **git cannot diff a single file over about 1 GB.** The review then does not finish: the launch refuses and says what to do. It did not finish before either. A sparse file far larger than that also holds up the exit scan while `git add` reads it. A likely fix for both: a size limit checked before git runs, which discards the tree.
- The usage guide (`guides/cc-isolated-usage.md`) does not describe the memory review.
- The list of changed files (`--stat`) has no limit, so a change with very many files still prints a line for each. It cannot end the launcher.

## Process notes

- The test specification was written by hand from the brief's criteria, not by the `test-strategy` skill.
- No checkpoint doc: research, plan and build ran in one session.

## Files read

Last verified: 2026-12-29

- devcontainer-config/cc-isolated.sh
- devcontainer-config/cc-exit-scan.sh
- test/cc-memory.bats
- test/cc-isolated-functions.bats
- hooks/live-verify-gate.sh
- docs/constraints.md
- docs/failure-patterns.md
- docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md
