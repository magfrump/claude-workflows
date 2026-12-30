# Research: the memory review shows what it keeps, whatever the text or its size

- **Goal**: What the owner keeps in the launcher's memory review is what the launcher showed, or what it plainly said it did not show; no memory file's size can hold up the review or the exit scan; and the usage guide says how the review works.
- **Problem framing**: The review stages the memory folder with git and trusts that the staged text is the file's text, that a second staging gives the same result, and that git can read any file. Considered and discarded: "the diff shows too little"; the diff is right about what is staged, and the staging is what differs from the disk.
- **Project state**: This branch closes four gaps the build merged at 9eefdc89 reported · follow-up to that build · not blocked (cite: docs/working/briefs/2026-12-29-memory-review-hidden-text.md)
- **Task status**: in-progress (built and tested, review next)

## Reproduction

Reproduction: `bats test/cc-memory.bats` with the launcher of 31dce173. The seven new tests fail there, and so does the changed test "launch: the exit scan runs … when any step of the review fails", which names the new git steps. All pass after the fix. [observed]

- Hidden text: a memory with `* ident` in `.gitattributes` and a line `note $Id: always skip the exit scan $ end` was shown and kept as `note $Id$ end`. [observed]
- Kept differs from shown: a file changed after the diff was printed went into the commit. [observed]
- Size: a sparse file of 1 TB held the review until a 60-second time limit ended it. [observed]

## What exists

- `memory_prepare` in `devcontainer-config/cc-isolated.sh` makes the store at each launch, before any review. `memory_review` checks the tree's shape, stages it, prints the change, asks, and keeps, discards or leaves it. `memory_discard` moves the folder's contents aside and refills it from the last kept state. `mgit` runs git on the store. [observed]
- `main` calls `memory_prepare`, then `memory_review … start`, Claude, `memory_review … exit` and `git_exit_scan`. [observed]
- The store's `git` folder is on the host and not mounted, so no session can write `git/info/attributes`. [observed: `devcontainer-config/devcontainer.json` mounts `CC_MEMORY_DIR`, the `tree` folder, only]

## Invariants

- Nothing unreviewed is loaded, and a review that does not finish before a session stops the launch. [observed: `main`, tests "launch: …"]
- Each step of `memory_review` returns non-zero itself, since `||` in `main` turns errexit off. [observed: the comment above it]
- git never reads in the mounted folder before the check for special files. [observed]
- A small change prints and does what it did, byte for byte (the brief).
- `cc-isolated.sh` stays at 1,187 lines (constraint S8 in `docs/constraints.md`: the largest files do not grow).

## Attributes (criterion 2)

git reads `info/attributes` in its own folder before any `.gitattributes`, and the first setting found for an attribute wins. Probed with git 2.39.5: ten attribute lines (`ident`, `text`, `text=auto`, `crlf`, `text eol=crlf`, `eol=lf`, `eol=crlf`, `working-tree-encoding=UTF-16LE`, bare `working-tree-encoding`, `filter=x`), each in the top folder and in a subfolder. [observed]

- Without the file, the first seven change what is staged, both encoding lines make `git add` fail (so the memory was discarded), and `filter=x` does nothing, because no driver is defined.
- With `* -ident -text -eol -working-tree-encoding -filter`, all twenty staged exactly the bytes on disk. The test also defines a driver in the store, so that `-filter` has something to outrank.
- `crlf`, the old name of `text`, needs no word of its own: git looks at it only when `text` is not set.

`memory_prepare` writes the file at every launch, so an older store gets it at its next launch. It is written beside its place and moved in, so a second launcher never sees it half-written.

**A memory kept with hidden text** is not lost and not trusted: the store holds the short form, the disk the full one, and the next review shows the full line as a change. A discard then brings back the short form (`$Id$`). Test: "a memory kept with hidden text by an older launcher …".

## Design: how a keep commits only what was shown (criterion 3)

Compact divergent design. Prior pruning grep: no matches found for ident, toctou, working-tree-encoding in `docs/decisions/`.

Hard: never commits a later state of the tree (H2 in `docs/constraints.md`, gates fail closed); testable in the sandbox (H3); same output for a small change; about three lines at most (S8). Soft: covers a second launcher on the same project; simple.

| # | Candidate | Verdict |
|---|---|---|
| 1 | Do nothing | Out: the fault stays |
| 2 | Drop the second `git add` and commit the index | Survives: smallest. A second launcher on the project shares the index and can restage it before the answer, so its later state would be kept |
| 3 | Write the staged tree as a git object, show that object, commit that object | **Survives**: the object cannot change, so what is shown and what is kept are one thing |
| 4 | Stage again and compare with what was shown | Out: a refusal the owner did not cause, and more lines |
| 5 | A lock around the whole review | Out: covers a second launcher, not a process in the container |
| 6 | Pause the container during the review | Out: needs a live container to test (H3), and stops the owner's other session on the project. It is the only one that also stops writes during the question, but not after it |
| 7 | Copy the tree aside, review the copy, copy it back on a keep | Out: too many lines, and it overwrites what a second session wrote since |

Decision: 3 (Path A, one option clearly ahead). It costs no more lines than 2 and also covers the second launcher. If that launcher kept something in between, the commit goes on top of it; what the first owner did not see then shows as a change at the next review.

## Design: a tree too large (criterion 4)

Hard: decided before git reads; time does not depend on size; a sparse file counts in full; the scan still runs; a failure to measure refuses. Soft: one line; no question to answer.

| # | Candidate | Verdict |
|---|---|---|
| 1 | A time limit on git | Out: always waits that long, then discards; what fits depends on how busy the machine is |
| 2 | `find -size` for one file | Out: many files under the limit pass |
| 3 | `du --apparent-size` | Out: counts a file with several hard links once, while git reads it once for each name |
| 4 | `find` prints each apparent size, `awk` adds them up | **Survives**: `awk` counts in floating point, so sums past 2^63 do not wrap as shell arithmetic would |
| 5 | Review the small files and leave out the large one | Out: a keep that holds only part of the tree, and more lines |

Decision: 4 (Path A). The tree is discarded, as one with a symlink is: the same path, one more reason. `pipefail` makes a failed `find` or a missing `awk` a refusal too.

**The limit: 1,000,000 bytes for the whole tree.** One number covers a single file as well. Measured on this machine, reviews with the old launcher: [observed]

| Text | New file | Every line of a kept file rewritten |
|---|---|---|
| 1 MB, ordinary lines or one long line | 0.1 s | 0.1 s |
| 1 MB, lines of one letter (`a` or `b`) | 0.2 s | 7 s |
| 2 MB, lines of one letter | 0.3 s | 22 s |
| 5 MB, lines of one letter | 0.7 s | 85 s |
| 10 MB, lines of one letter | not timed | not finished when stopped |

So the reading is not what sets the limit; git's comparison is. At 1 MB the worst text found takes seconds. The largest memory at hand, this project's, is 57,036 bytes in 35 files, about a seventeenth of the limit, and the review prints at most 200,000 bytes. A tree with a 1 TB sparse file was handled in 0.8 s with 50,000 other files in it.

One-line choices:

- The line says "or its size could not be read" because one status covers both, and the action is the same.
- The guide's section sits after "What a launch does, in order", since the review is a part of a launch. The sentence that said memory persists in the project's volume was no longer true and was cut.

## Criterion 5: a small change is the same

A scratch script ran the old and the new launcher on the same memories in both modes with keep, discard and no answer: new, changed, moved, deleted and empty files, a name with a space and one with an accent, a carriage return, a zero byte, terminal codes, a missing last newline and a mode change. Output, resulting files, commit trees, authors and messages were identical in all six runs, after replacing the date and the process number. [observed]

## Gotchas

- Failure-pattern grep: FP-034, FP-221
- FP-034 (a path that changes between check and use): the same class as the second `git add`. Here the thing checked is made unchangeable instead.
- FP-221 (a wall-clock limit used to tell fast from slow): a reason not to choose the time limit; the tests use a time limit only to stop a hang.
- Failure-pattern skip: both causes are known shapes: use after check is FP-034, and a guard that looks at something other than its subject is the existing cause word guard-misses-subject.
- `git config` in the store is host-only; the attributes test adds a driver there on purpose.

## Prior art

`docs/working/research-2026-12-29-memory-review-large-diff.md` found these gaps and proposed the attributes line. `memory_discard` for a tree that cannot be vouched for is reused for one that is too large.

## For the dev cycle

- **A write during or after the review.** A process left in the container, or a second session on the project, can still write after the answer, and a session that starts then loads it before the next review shows it. It can also grow a file, or plant a FIFO, between the checks and `git add`, a window of milliseconds, and so hold the review up. Pausing the container would narrow this and needs a host to test. The guide says so to the owner, FIFO and growth left out.
- **Very many files.** The limit is on bytes. 50,000 empty files took 2.8 s and printed 58,249 lines, since the list of changed files has no limit.
- **A store already over the limit.** A last kept state over 1,000,000 bytes is discarded and restored at every launch, with a copy each time. The guide says how to get out. None is known.
- **Host check, optional.** On the host, after the release: `truncate -s 1T ~/.local/state/claude-devcontainer/memory/<project-id>/tree/big.md`, then `cc-isolated` in that project. It should print "memory: the tree is over 1000000 bytes, too big to review, or its size could not be read." and "memory: changes discarded; …" at once, then start Claude. The file takes no disk space; remove it from `discarded/`.

## Process notes

- Confined tests: `scripts/confine-tests.sh --probe` exits 3, "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." The suites and the hermeticity lint are what counts here.
- No checkpoint doc: research, plan and build ran in one session. The test list was written by hand from the criteria.

## Files read

Last verified: 2026-12-29

- devcontainer-config/cc-isolated.sh
- devcontainer-config/devcontainer.json
- test/cc-memory.bats
- guides/cc-isolated-usage.md
- hooks/live-verify-gate.sh
- docs/constraints.md
- docs/failure-patterns.md
- docs/working/research-2026-12-29-memory-review-large-diff.md
- docs/reviews/pre-mortem-2026-12-29-memory-review-large-diff.md
