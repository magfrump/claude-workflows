# Research: the memory review shows what it keeps, whatever the text or its size

- **Goal**: What the owner keeps in the launcher's memory review is what the launcher showed, or what it plainly said it did not show; no memory file's size can hold up the review or the exit scan; and the usage guide says how the review works.
- **Problem framing**: The review stages the memory folder with git and trusts that the staged text is the file's text, that a second staging gives the same result, and that git can read any file. Considered and discarded: "the diff shows too little"; the diff is right about what is staged, and the staging is what differs from the disk.
- **Project state**: This branch closes four gaps the build merged at 9eefdc89 reported · follow-up to that build · not blocked (cite: docs/working/briefs/2026-12-29-memory-review-hidden-text.md)
- **Task status**: complete (built, tested, three review passes)

## Reproduction

Reproduction: `bats test/cc-memory.bats` with the launcher of 31dce173. The new tests fail there, and so do two changed ones: "launch: the exit scan runs … when any step of the review fails", which names the new git steps, and "discard: kept memory comes back whole …", which copies the new index file. All pass after the fix. [observed]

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
- Two launchers on one project may review at the same time.
- `cc-isolated.sh` stays at 1,187 lines (constraint S8 in `docs/constraints.md`: the largest files do not grow).

## Attributes (criterion 2)

git reads `info/attributes` in its own folder before any `.gitattributes`, and the first setting found for an attribute wins. Probed with git 2.39.5: ten attribute lines (`ident`, `text`, `text=auto`, `crlf`, `text eol=crlf`, `eol=lf`, `eol=crlf`, `working-tree-encoding=UTF-16LE`, bare `working-tree-encoding`, `filter=x`), each in the top folder and in a subfolder. [observed]

- Without the file, the first seven change what is staged, both encoding lines make `git add` fail as probed (an encoding set for `*.md` only, or another one, stores different text instead), and `filter=x` does nothing, because no driver is defined.
- With `* -ident -text -eol -working-tree-encoding -filter`, all twenty staged exactly the bytes on disk. The test also defines a driver in the store, so that `-filter` has something to outrank.
- `crlf`, the old name of `text`, needs no word of its own: git looks at it only when `text` is not set.

`memory_prepare` writes the file at every launch, so an older store gets it at its next launch. It is written beside its place and moved in, so a second launcher never sees it half-written.

**A memory kept with hidden text** is not lost and not trusted: the store holds the short form, the disk the full one, and the next review shows the full line as a change. A discard then brings back the short form (`$Id$`). Test: "a memory kept with hidden text by an older launcher …".

## Design: how a keep commits only what was shown (criterion 3)

Compact divergent design. Prior pruning grep: no pruned option about memory for ident, toctou or working-tree-encoding in `docs/decisions/`.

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

Decision: 3 (Path A, one option clearly ahead). It costs no more lines than 2 and also covers a second launcher that restages, or that keeps something in between: the commit goes on top of it, and what the first owner did not see then shows as a change at the next review.

The first review pass found two more holes at this step, both on main already:

- **A shared index.** A second launcher that reset the index between the first one's `git add` and `git write-tree` made the first review see no change and say nothing. Two reviews at once also met git's lock: in 30 rounds, about half of the 60 reviews kept nothing. Each launcher now has its own index file, `git/index.<process number>`; one older than an hour is removed at the next launch, and a review makes its own again.
- **A path too long for git.** A file 25 folders deep with 200-letter names is not staged; git only warns, and the warning was thrown away. Anything `git add` prints is now a refusal, so the tree is discarded. None of the caller's `GIT_` variables reaches git, since trace output would count as a warning (the second pass found that a list of names had left some out).

## Design: a tree too large (criterion 4)

Hard: decided before git reads; time does not depend on size; a sparse file counts in full; the scan still runs; a failure to measure refuses. Soft: one line; no question to answer.

| # | Candidate | Verdict |
|---|---|---|
| 1 | A time limit on git alone | Out as the only guard: every large tree would wait that long. Added later beside 4, see below |
| 2 | `find -size` for one file | Out: many files under the limit pass |
| 3 | `du --apparent-size` | Out: counts a file with several hard links once, while git reads it once for each name |
| 4 | `find` prints each apparent size, `awk` adds them up | **Survives**: `awk` counts in floating point, so sums past 2^63 do not wrap as shell arithmetic would |
| 5 | Review the small files and leave out the large one | Out: a keep that holds only part of the tree, and more lines |

Decision: 4 (Path A). The tree is discarded, as one with a symlink is: the same path, one more reason. `pipefail` makes a failed `find` or a missing `awk` a refusal too.

**The limit: 500,000 bytes and 5,000 files and folders for the whole tree.** What sets it is git's comparison, not the reading. Times for one review in which every line of a kept file is rewritten, measured on a shared machine that was partly busy (up to twice as fast when quiet): [observed; the second row and the file counts by the performance review of the first pass]

| Text | 500,000 bytes | 1,000,000 bytes | 5,000,000 bytes |
|---|---|---|---|
| ordinary lines, or one long line | under 0.1 s | 0.1 s | 0.3 s |
| blank and one-letter lines, the slowest found | 7 s | 30 s | not timed |
| lines of one letter | not timed | 7 s | 85 s |

Many files are slow in another way: 100,000 kept empty files replaced by others took 236 s, 5,000 took 1.3 s. The largest memory at hand, this project's, is 57,036 bytes in 35 files, so the limit is nearly nine times that. The change itself is printed up to 200,000 bytes. The first version of this branch had 1,000,000 bytes and no limit on files.

**Small and still slow.** The second review pass found a 49-byte `.gitattributes`, `**/a/` nine times and then `b q`, that keeps `git add` busy for about half an hour beside a file 60 folders deep: git tries each way to match the pattern, and the store's own attributes file does not stop it from reading the tree's. No limit on size sees this. [observed: six times took 1.5 s, seven 15 s, eight more than 60 s; the half hour is worked out from that, and ten or eleven times would be hours]

| # | Candidate | Verdict |
|---|---|---|
| 1 | Refuse a tree that holds a `.gitattributes` | Out: a store that kept one would be refused for ever, and memory kept with hidden text has to be shown (criterion 2) |
| 2 | Make git ignore the tree's attributes | Out: found no switch for it in git 2.39, and storing each file by hand takes more lines |
| 3 | End every git step after 30 seconds | Out: a diff waits for the terminal, so a paused screen would end an honest review of a long change, and an ended restore would block the launch [observed by the performance review] |
| 4 | End `git add` after 30 seconds | **Survives**: a few words in `mgit`. It is the only step seen to match the tree's patterns, except the restore of a kept tree, which has passed `git add` within the limit before, unless an older launcher kept it. Comparing two tree objects does not match them, while the old launcher's `git diff --cached` did and could hang there |

The largest honest tree under the limits took `git add` about 1 s, so 30 s leaves room for a slow host. An ended `git add` is a discard, with nothing lost. The same pass had folders counted in (a million empty ones took 28 s at every review, in silence) and found that the discard ran `chmod` once for each locked folder (20,000 took 32 s). Without the count, 5,000 small files in 85,000 folders took 40 s.

One-line choices:

- The change is still compared twice, once to count and once to show. One comparison would do, if `wc` counted what `head` left, but the earlier build turned that down: nothing promises that `head` reads no further than it shows, and then a cut would go unreported.
- The line says "or its size could not be read" because one status covers both, and the action is the same.
- The guide's section sits after "What a launch does, in order", since the review is a part of a launch. The sentence that said memory persists in the project's volume was no longer true and was cut.

## Criterion 5: a small change is the same

A scratch script ran the old and the new launcher on the same memories in both modes with keep, discard and no answer: new, changed, moved, deleted and empty files, a name with a space and one with an accent, a carriage return, a zero byte, terminal codes, a missing last newline and a mode change. Output, resulting files, commit trees, authors and messages were identical in all six runs, after replacing the date and the process number. [observed] One difference shows only where the caller exports `GIT_AUTHOR_NAME` or the like, as this container does: the old launcher put that name on the store's commits, the new one always puts `cc-isolated`, the name `mgit` sets. The compared runs had those variables unset. Nothing reads the author.

## Gotchas

- Failure-pattern grep: FP-034, FP-221
- FP-034 (a path that changes between check and use): the same class as the second `git add`. Here the thing checked is made unchangeable instead.
- FP-221 (a wall-clock limit used to tell fast from slow): the size check, not the time limit, decides for ordinary memory. The test of the time limit uses an input that takes about half an hour, so a busy machine cannot change its result.
- Failure-pattern skip: both causes are known shapes: use after check is FP-034, and a guard that looks at something other than its subject is the existing cause word guard-misses-subject.
- A keep made with `commit-tree` never starts git's own cleanup of the store, as `git commit` could. A keep adds about four small objects, so this matters after a thousand or more.
- A refused tree costs time in proportion to its entries, once: 300,000 files took about 11 s.
- `git config` in the store is host-only; the attributes test adds a driver there on purpose.

## Prior art

`docs/working/research-2026-12-29-memory-review-large-diff.md` found these gaps and proposed the attributes line. `memory_discard` for a tree that cannot be vouched for is reused for one that is too large.

## For the dev cycle

- **`guides/devcontainer-setup.md` still says that memory lives in the project's named volume** ("Credentials and memory persist in that project's own named volume"). It is a folder on the host. The file is outside this brief's paths; dropping "and memory" fixes it.
- **A write during or after the review.** A process left in the container, or a second session on the project, can still write after the answer, and a session that starts then loads it before the next review shows it. The guide says so. It can also grow a file, or plant a FIFO, between the checks and `git add`, a window of milliseconds, and so hold the review up for the 30 seconds `git add` gets. Pausing the container would narrow this and needs a host to test.
- **A store already over the limit.** A last kept state over 500,000 bytes or 5,000 files and folders is discarded and restored at every launch, with a copy each time. The guide says how to get out. None is known.
- **Empty folders.** git does not record them, so the name of one is never shown. The guide says so.
- **A host file read through a swapped folder.** Older than this branch, and found by the third review pass. A process left in the container can swap a folder in the memory for a link while `git add` runs. git then reads a host file of the same name through the link. The diff shows its text, and if the owner keeps it, the next discard writes it into the memory folder, where the container can read it. A slow `.gitattributes` gives it up to 30 seconds to do so; before, there was no end to that. The same cause lets the discard's `chmod` add the owner's own permissions to a host folder or file. The fix for the whole class is to copy the tree to a folder only the host sees, and check and stage the copy. That needs a few more lines than this file may grow by, so it is a build of its own.
- **`devcontainer-config/devcontainer.json` has a comment with the same old claim** about memory in the project's volume.
- **Host check, optional.** On the host, after the release: `truncate -s 1T ~/.local/state/claude-devcontainer/memory/<project-id>/tree/big.md`, then `cc-isolated` in that project. It should print "memory: the tree is over 500000 bytes or 5000 files and folders, too big to review, or its size could not be read." and "memory: changes discarded; …" at once, then start Claude. The file takes no disk space; remove it from `discarded/`.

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
