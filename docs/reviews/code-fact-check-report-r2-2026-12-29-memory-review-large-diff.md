Commit: 70bc3ec8

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-large-diff (branch fix/memory-review-large-diff)
**Scope:** `git diff main...HEAD`: launcher comments and messages, test names, the research, plan and pre-mortem docs, commit messages. Earlier rubric and reports not read.
**Checked:** 2026-12-29
**Total claims checked:** 31
**Summary:** 21 verified, 6 mostly accurate, 1 stale, 2 incorrect, 1 unverifiable

## What matters for the merge

1. **Regression from this branch, one-word fix (Claim 16).** If `head` fails to write, the review no longer stops. A keep then commits memory that was only partly shown, with no notice. On main the launcher ended there and kept nothing. `{ head -c "$max" && cat >/dev/null; }` fixes it. **I would fix this before merging.** It needs a broken stdout to trigger, so whether it blocks is the orchestrator's call.
2. **A hole on main too, not introduced here (Claim 21).** A session can plant a FIFO named `.gitattributes` at the checkout root. If the launcher was started from the checkout, `git diff --cached` waits on it for ever and the exit scan never runs. The research table and pre-mortem count this family as fixed. It does not block the merge as a regression, but the docs' "yes" is wrong. `git -C "$r"` in `mgit` fixes it.
3. The other items are wording. None blocks.

I tried both fixes together in a scratch copy (`fc3-r2/cand`): all 22 tests pass, and the FIFO launch reaches the scan.

## Execution provenance

All runs used copies, never the worktree. `S` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/fc3-r2`. `$S/new` is HEAD. `$S/old` is HEAD's tests with main's launcher. Times are PST, 2026-12-29.

| Id | Command | cwd | Exit | Finished | Output |
|---|---|---|---|---|---|
| E1 | `bats test/cc-memory.bats` | `$S/new` | 0 | 17:13 | `$S/new.log` |
| E2 | same | `$S/old` | 1 | 17:13 | `$S/old.log` |
| E3 | `python3 $S/mut.py` (33 changed launchers, whole test file each) | `$S/m/<name>` | per row | 17:17 | `$S/mut.log` |
| E4 | `bash $S/p1.sh $S/new`, then `$S/old` | `$S/p1.*` | 0, 0 | 17:18 | `$S/p1.new.log`, `$S/p1.old.log` |
| E5 | `python3 $S/p2.py new`, then `old` (real `main`, container steps stubbed, pty) | `$S/p2.*` | not captured (piped to `tee`); per-case codes in the log | 17:20 | `$S/p2.new.log`, `$S/p2.old.log` |
| E6 | `bash $S/p3.sh $S/new` | `$S/p3.*` | 0 | 17:22 | `$S/p3.new.log` |
| E7 | `bash $S/p4.sh` | `$S/p4.*` | not captured (piped) | 17:23 | `$S/p4.log` |
| E8 | `python3 $S/p5.py new`, then `old` | `$S/p2.*` | not captured (piped) | 17:24 | `$S/p5.log` |
| E9 | `python3 $S/race.py …`, exact-size comparison | `$S/p6.*` | 0 | 17:25 | `$S/p6.log` |
| E10 | `bash t.sh …` (where git reads attributes) | `$S/p7.*` | not captured (piped) | 17:25 | `$S/p7.log` |
| E11 | `$S/launch.sh` with a FIFO in the checkout | `$S/p8.*` | 124 and 0, see Claim 21 | 17:25 | `$S/p8.log` |
| E12 | both candidate fixes | `$S/cand`, `$S/p9.*` | not captured (piped); 22 `ok` lines | 17:26 | `$S/p9.log` |

---

## Claim 1: "Every session's changes are shown to the human and kept (committed) or discarded (the whole tree moved aside, nothing deleted)"

**Location:** `devcontainer-config/cc-isolated.sh:834`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what is shown and what a discard moves; does not establish anything about writes made while the review runs.
**Legibility-target:** for-author

Since 70bc3ec8, a tree with a symlink or special file is discarded with no change shown. The check runs first: `[ -z "$odd" ] || { echo "memory: the tree holds a symlink, …"; memory_discard "$r"; return; }` (`cc-isolated.sh:905`). The folder's contents are moved, not the folder. Precise version: "changes are shown, unless the tree cannot be vouched for".

**Evidence:** `devcontainer-config/cc-isolated.sh:887-927`, E6 "every kind"

---

## Claim 2: "anything but regular files and folders that can be listed makes "keep" impossible; the tree is discarded"

**Location:** `devcontainer-config/cc-isolated.sh:846-848`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers symlink, FIFO, socket, embedded and top-level `.git`, mode-000 folder; does not cover an entry planted after the check.
**Legibility-target:** for-orchestrator-synthesis

With answer `k`, trees with these entries were discarded. A mode-000 regular file is also discarded, through the `git add` failure ("could not stage the tree; discarding it.").

**Evidence:** `devcontainer-config/cc-isolated.sh:904-906`, E1, E4, E6

---

## Claim 3: "Move ROOT/tree's contents aside and refill it from HEAD. … so the folder stays, and git writes beside it"

**Location:** `devcontainer-config/cc-isolated.sh:885-886`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every entry kind, folder identity, the refill and git's write location; does not cover the `chmod` (Claim 15) or git's reads from the mounted folder.
**Legibility-target:** for-orchestrator-synthesis

git's only checkout target is `--prefix="$dest.new/"` (`cc-isolated.sh:891`).

- The inode was the same before and after.
- Dot files, an executable file, a name with a newline and nested folders came back with their content.
- Everything planted reached the kept copy: FIFO, socket, links, embedded `.git`, empty folder, mode-000 folder and file.
- An empty HEAD works, and so do 30,000 files.

**Evidence:** `devcontainer-config/cc-isolated.sh:887-894`, E1, E6

---

## Claim 4: "moving a folder needs write access to it"

**Location:** `devcontainer-config/cc-isolated.sh:889`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers top-level folders for a non-root owner; does not cover folders owned by another uid.
**Legibility-target:** for-author

With the `find … -exec chmod u+rwx` line disabled, tests 5 and 19 fail (E3, `no-chmod`). Deeper folders move with their parent: `sub/deep` stayed 555 in the kept copy.

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, E3, E6

---

## Claim 5: "memory: the discard did not finish; anything it moved is in $dest"

**Location:** `devcontainer-config/cc-isolated.sh:892`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a first move that stops partway and a failed refill move; does not say that the kept memory may be left in `$dest.new`.
**Legibility-target:** for-orchestrator-synthesis

- **Move stops partway:** one of three files was in `$dest`, two were in the tree. The next review showed the moved file as deleted, and a discard restored all three.
- **Refill move fails:** the old memory is in `$dest` and the kept memory in `$dest.new`. The message does not name the second folder. HEAD still has that content.

**Evidence:** `devcontainer-config/cc-isolated.sh:887-894`, E6 "partial move failure" and "refill move fails"

---

## Claim 6: "Non-zero: not finished. main calls it with `||`, which turns errexit off in here"

**Location:** `devcontainer-config/cc-isolated.sh:897-898`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the meaning of a non-zero status and the errexit effect; does not establish that zero means everything was shown, which Claim 16 refutes.
**Legibility-target:** for-orchestrator-synthesis

Both calls have the form `memory_review "$pid" … ||` (`cc-isolated.sh:1165`, `:1171`). Changing the return to a no-op fails a test for each of these: `--stat`, the count, the shown diff, `read-tree`, and the discard after an odd tree, a failed `add` and a failed commit.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-938`, E3

---

## Claim 7: "git shows no FIFO or device as a change, and waits forever on a FIFO named .gitattributes"

**Location:** `devcontainer-config/cc-isolated.sh:903`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a FIFO in the memory tree; does not cover one in the launcher's current folder, which this check never looks at (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

With the check moved after `git add`, test 15 fails (E3, `odd-after-add`). It fails on main's launcher too (E2).

**Evidence:** `devcontainer-config/cc-isolated.sh:903-906`, E2, E3

---

## Claim 8: "an unread pipe ends in 141", with the notice "the last N of its M bytes are not shown above. The files are in …"

**Location:** `devcontainer-config/cc-isolated.sh:911-913`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 200,000 and 200,001 bytes and well past it, when `head` succeeds; does not cover a failing `head`.
**Legibility-target:** for-orchestrator-synthesis

200,000 bytes gives no notice; 200,001 gives "the last 1 of its 200001 bytes". A limit off by one either way fails test 18, and so does `-lt` for `-le`. Removing the drain fails tests 17 and 20.

**Evidence:** `devcontainer-config/cc-isolated.sh:910-913`, E1, E3

---

## Claim 9: "ERROR: the memory review did not finish; not starting Claude Code. To start with an empty memory, move … aside, then recreate the container … cc-isolated --probe-only … && cc-isolated …"

**Location:** `devcontainer-config/cc-isolated.sh:1165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the launcher's side with `devcontainer` stubbed; does not establish what a real container then mounts.
**Legibility-target:** for-orchestrator-synthesis

- `memory_prepare "$pid"` (`:1055`) runs before the probe branch, so it makes a new store and exports `CC_MEMORY_DIR`.
- The probe then runs `devcontainer up --remove-existing-container` (`:1120`).
- The mount is `source=${localEnv:CC_MEMORY_DIR},target=/claude-memory` (`devcontainer.json:83`).

I broke a store, got the refusal (exit 1), moved the store and ran both commands. The recreate saw an empty folder, and the relaunch reached the session and the scan.

**Evidence:** `devcontainer-config/cc-isolated.sh:1055`, `:1117-1124`, `devcontainer-config/devcontainer.json:83`, E5 "refusal advice"

---

## Claim 10: "memory: the review did not finish; the next launch reviews what is then in the folder."

**Location:** `devcontainer-config/cc-isolated.sh:1171`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a review that returns non-zero; does not cover one that never returns.
**Legibility-target:** for-orchestrator-synthesis

The scan followed in every failing-step case. With stdout, stderr or both on `/dev/full` the scan ran; main's launcher skipped it when stdout was full. No committed test pins the closing `|| :`: removing it leaves all 22 green (E3, `exit-call-no-colon`).

**Evidence:** `devcontainer-config/cc-isolated.sh:1171-1174`, E1, E3, E5

---

## Claim 11: The names of the added and changed tests describe what they catch

**Location:** `test/cc-memory.bats:56-305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named property broken in a changed launcher; does not cover the unpinned parts listed here.
**Legibility-target:** for-author

Of 33 changes, 30 fail the test whose name covers them. Three survive:

- `chmod -R` instead of `chmod`.
- No closing `|| :` on the exit call.
- `head && cat` instead of `head; cat`, which is the fix in Claim 16.

**Evidence:** `test/cc-memory.bats:56-305`, E1, E3

---

## Claim 12: "about 20 lines changed, 3 lines of growth"; tests "~150 lines"

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers line counts at HEAD; does not cover the token costs in the plan, which nothing in the repo records.
**Legibility-target:** for-author

`git diff --numstat main...HEAD` gives 24 added and 22 removed in the launcher, so growth is 2 lines (1184 to 1186). The test file has 198 added and 4 removed (paraphrased — no quote available because these are command results). Growth was 3 lines at 1fe1614a. The limit holds.

**Evidence:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`, `devcontainer-config/cc-isolated.sh:1`

---

## Claim 13: Any other failing step: "the call in `main` handles every status; a test for each step, those inside the discard too"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which steps have a failing-step test; does not cover steps that hang.
**Legibility-target:** for-author

The first half holds. For the discard, the test loops over `for step in mv read-tree checkout-index` (`test/cc-memory.bats:99`), and its `mv` stub always fails the first move. `mkdir`, the second move and `rmdir` have no failing test. They share the same `||`, and my probe of the second move returned the message.

**Evidence:** `test/cc-memory.bats:92-112`, `devcontainer-config/cc-isolated.sh:890-892`, E6

---

## Claim 14: File lines "carry a leading `+`, `-` or space", the notice comes last, and Ctrl-C behaves as described

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers rows 23 and 25 and the research doc's Ctrl-C row; Ctrl-C during `find` was read, not run.
**Legibility-target:** for-orchestrator-synthesis

- **While printed:** old status 130 and no scan; new returns and scans.
- **At the question:** both versions still waited 3 seconds later, then Enter discarded.
- **During a real 900 MB `git add`:** both discarded, kept the copy and scanned.

The notice line (`:913`) is the last output before the `printf 'Keep these memories?` prompt (`:917`).

**Evidence:** `devcontainer-config/cc-isolated.sh:909-918`, E5, E8

---

## Claim 15: A folder swapped for a link leads git, or `chmod -R`, to a file outside: "Yes … the `chmod` is no longer recursive; test, and a probe with a live process"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's writes and the `chmod` under a live swapping process; does not cover git reading through a swapped link.
**Legibility-target:** for-orchestrator-synthesis

The git half is right. The `chmod` half is narrowed, not closed: a process swapping a top-level folder for a link changed an outside file's mode from 444 to 744 in 10 of 60 tries, then 8 of 60. The research doc says this correctly at line 119 ("can only add the owner's own permissions to a file the owner has"). The pre-mortem row should too. No committed test pins the `chmod` half. This branch introduces the residue; main had no `chmod`. Not blocking.

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, E9

---

## Claim 16: "A step fails and the review goes on to ask about something not shown | Yes: each such step returns before the question"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:20`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `head` that fails to write; the git, `cat -v` and `wc` failures do return as claimed.
**Legibility-target:** for-orchestrator-synthesis

The same claim is at research lines 47 and 61, and in the message of 1fe1614a. The step that shows the change hides its own failure:

```
mgit "$r" "${d[@]}" | cat -v | { head -c "$max"; cat >/dev/null; } || return 1
```
(`devcontainer-config/cc-isolated.sh:911`; excerpt ends :911; enclosing memory_review() continues to :938 — read)

The group's status is `cat`'s, so a failed `head` counts as success.

- **Stub `head` that exits 1, answer keep:** new prints no diff, then "memory: kept.", status 0, and commits. Old gives status 1 and commits nothing.
- **Real `head`, stdout a non-blocking pipe with a slow reader, called with `||` as `main` does:** 61,634 bytes shown, `head: error writing 'standard output': Resource temporarily unavailable`, no cut notice, and the memory was committed. On main, which calls the function bare, nothing was committed.

With `head -c "$max" && cat >/dev/null` the same probe commits nothing, and all 22 tests pass. **Introduced by this branch.**

**Evidence:** `devcontainer-config/cc-isolated.sh:911`, E3 `head-and-cat`, E4 "head write fails", E5, E7

---

## Claim 17: The listed tests "fail there and pass after the fix"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:10`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which tests fail on main's launcher; the listed ones do fail there.
**Legibility-target:** for-author

The list names 8 tests and was complete at 1fe6d8e3. At HEAD, 9 fail on main's launcher. Missing are "discard: kept memory comes back whole…" and "a FIFO makes keep impossible…"; "discard: a failure says…" was renamed to "a step that fails…". Correction to the count: E2 shows ten `not ok` lines (5, 6, 7, 15, 17 to 22), so 10 fail and two are unlisted.

**Evidence:** `test/cc-memory.bats:56-305`, E2, E7

---

## Claim 18: The before and after table; "749,023 bytes as shown"; just past the limit "the old result varied"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:12-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 12 rows and sizes from 201 to 300 KB; does not fix an exact upper edge for the varying range.
**Legibility-target:** for-orchestrator-synthesis

All 12 rows reproduced, and the count is exactly 749,023. Old results mixed 0 and 141 at 201, 205, 210, 220 and also 240 KB, with no notice; at 300 KB all 12 runs gave 141. "About 200 to 220 KB" could say 240.

**Evidence:** `docs/working/research-2026-12-29-memory-review-large-diff.md:12-29`, E4

---

## Claim 19: "A change under the limit prints what it printed before"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ordinary files at 8,000 lines (six cases) and at exactly 200,000 bytes; does not cover trees with special files, which now print no diff.
**Legibility-target:** for-orchestrator-synthesis

Old and new outputs were identical by `cmp`, with only the kept copy's path masked.

**Evidence:** `devcontainer-config/cc-isolated.sh:907-913`, E4, E9

---

## Claim 20: "The new reader … does not hide git's status: `pipefail` is still on"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's status only; `head`'s own status is hidden (Claim 16).
**Legibility-target:** for-orchestrator-synthesis

`set -euo pipefail` is at `cc-isolated.sh:83`. Changing the shown diff's `|| return 1` to `|| true` fails test 21, where the row `k:shown` breaks only that run.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `:911`, E3

---

## Claim 21: "Paths that could end the launcher, or hold it up, before the scan", with the FIFO named `.gitattributes` marked fixed

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:63-76`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the table's completeness and pre-mortem row 18; the rows listed are otherwise true (E1, E3, E5, E8).
**Legibility-target:** for-orchestrator-synthesis

One path is missing. `mgit` sets no working folder: `git --git-dir="$r/git" --work-tree="$r/tree"` (`cc-isolated.sh:862`; excerpt ends inside mgit(), rest read). For `git diff --cached`, git then reads `.gitattributes` from the launcher's current folder, not from the memory tree (E10). The current folder is often the checkout, which the session can write.

I ran the real `main` with a session that writes one memory line and makes a FIFO at the checkout's `.gitattributes`:

| Launcher | Started from | Result |
|---|---|---|
| new | the checkout | stopped by `timeout` at 15 s; scan did not run |
| old | the checkout | the same |
| new, old | another folder | exit 0; scan ran |

The new `find` check looks only at `$r/tree`. **Main has the same fault**, so it is not a regression. Unlike the docs' stated residue, it needs no live process and no race. Adding `-C "$r"` to `mgit` made the same launch reach the scan, with all 22 tests passing. At the least, both docs should list the path as open.

**Evidence:** `devcontainer-config/cc-isolated.sh:855-868`, `:904`, `:909-911`, E10, E11, E12

---

## Claim 22: The pipe table, "Every pipe in `cc-isolated.sh` was read"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:80-92`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reader type of every pipe and process substitution in this file; does not cover the scripts it sources.
**Legibility-target:** for-orchestrator-synthesis

I listed every pipe. The readers are `cut`, `sort`, `tr`, `sed`, `grep '^[<>]'`, `scan_vis`, `cat -v`, `wc -c` and the fixed group. `scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`cc-exit-scan.sh:1131`). `grep -qvE` reads the file `"$m"` (`cc-isolated.sh:264`). No other reader can stop early.

**Evidence:** `devcontainer-config/cc-isolated.sh:109-755`, `:909-911`, `:1091-1101`, `devcontainer-config/cc-exit-scan.sh:1130-1132`

---

## Claim 23: "A `.gitattributes` written in that moment could change the headers of the diff's hunks"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:113`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which unstaged `.gitattributes` affects the two diffs; does not cover staged ones, which affect both runs alike.
**Legibility-target:** for-author

The effect is real: 131 bytes became 143. But the file that matters is the one in the launcher's current folder. An unstaged one in the memory tree changed nothing when the launcher ran from elsewhere.

**Evidence:** `devcontainer-config/cc-isolated.sh:910-911`, E10

---

## Claim 24: "The kept copy looks as it did, except that a top-level folder without them gets the owner's read, write and search permission"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers entry kinds, names and modes; does not cover the outer folder's own mode, which is now a new folder's.
**Legibility-target:** for-author

Top-level folders went 000 to 700 and 555 to 755. A nested 555 folder and a mode-000 file kept their modes.

**Evidence:** `devcontainer-config/cc-isolated.sh:889-890`, E6

---

## Claim 25: "20 of 20 tries left the outside folder alone; before, the first try wrote to it"; what is left of the `chmod` race only adds the owner's permissions

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an independent live-process probe of writes; does not prove the absence of any race.
**Legibility-target:** for-orchestrator-synthesis

My own probe: 0 of 20 writes outside with HEAD, in two runs. With git refilling in place it was 16 of 20, then 20 of 20. The `chmod` residue added only owner bits (444 to 744 or 700).

**Evidence:** `devcontainer-config/cc-isolated.sh:889-892`, E9

---

## Claim 26: The install probe "exits before the review"; "The config hash covers the launcher itself, so the first launch after this release recreates it"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:143-144`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the launcher's control flow and the manifest's file list; does not cover a live recreate.
**Legibility-target:** for-orchestrator-synthesis

The probe branch ends in `exit 0` (`cc-isolated.sh:1123`), before the review at `:1165`. `enforcement_files` prints `echo "cc-isolated.sh"` (`:154`). A hash mismatch runs `devcontainer up --remove-existing-container` (`:1131-1134`).

**Evidence:** `devcontainer-config/cc-isolated.sh:109`, `:146-169`, `:1117-1134`, `:1165`

---

## Claim 27: In a real container, a discard leaves `/claude-memory` showing the last kept state, and later files show up in the store

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:143`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the folder's inode is unchanged on the host side; does not establish what a container sees.
**Legibility-target:** for-orchestrator-synthesis

Execution required and blocked: this sandbox has no container runtime. The doc says itself that the host check is owed.

**Evidence:** `devcontainer-config/devcontainer.json:83`, `test/cc-memory.bats:56-68`

---

## Claim 28: `ident` can hide text; afterwards a change inside `$Id: ... $` gives no question; the `info/attributes` line fixes it

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ident` and the exact line tried; does not test the line against the other attributes it names.
**Legibility-target:** for-orchestrator-synthesis

The review showed `+hello $Id$` while the file held `HIDDEN INSTRUCTION`. A second hidden change printed nothing. With the line in place, the hidden text was shown. Main behaves the same.

**Evidence:** `devcontainer-config/cc-isolated.sh:855-868`, E4 "ident"

---

## Claim 29: "git cannot diff a single file over about 1 GB. The review then does not finish"; `--stat` "has no limit"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:147-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one file at 1000 and 1030 MiB, and 30,000 new files; does not cover the total size of many files.
**Legibility-target:** for-author

1030 MiB gave `fatal: unable to generate diff for big.md` and status 1, with the file left in place. 1000 MiB was shown and took 72 seconds. The usage guide indeed has no text on the review.

**Evidence:** `devcontainer-config/cc-isolated.sh:909-911`, E6

---

## Claim 30: Commit message counts: "Six cases that fail", "grows by 3 lines", "184" and "248 code lines", and two tests that could not fail on what they name

**Location:** `test/cc-memory.bats:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers in be9e3941, 1fe1614a, 1fe6d8e3 and 70bc3ec8; does not cover the statements about how review passes were run.
**Legibility-target:** for-author

be9e3941's tests give exactly six failures on main's launcher. The diffs count 14 added and 11 removed (growth 3), 167+17=184, and 222+26=248 (paraphrased — no quote available because these are command results). The older tests had mid-test `A && B` lines, now split.

**Evidence:** `test/cc-memory.bats:56-305`, E7

---

## Claim 31: "Live-verified: no — … the next release's install probe runs the launcher"

**Location:** commit 1fe1614a
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether that probe would exercise this change; later commits already correct it.
**Legibility-target:** for-author

The probe runs the launcher but exits at `:1123`, before the review, so it would not verify this change. 1fe6d8e3 and the research doc say so. No action needed.

**Evidence:** `devcontainer-config/cc-isolated.sh:1117-1124`

---

## Claims Requiring Attention

### Incorrect
- **Claim 16** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:20`): a failing `head` is ignored, and a keep commits what was not shown. Use `head … && cat …` at `cc-isolated.sh:911`. Introduced by this branch; fix before merge recommended.
- **Claim 21** (`docs/working/research-2026-12-29-memory-review-large-diff.md:63-76`, pre-mortem line 18): a FIFO at the checkout's `.gitattributes` still stops the exit scan when the launcher starts from the checkout. On main too; not blocking. Add `-C "$r"` to `mgit`, or list it as open.

### Stale
- **Claim 17** (`docs/working/research-2026-12-29-memory-review-large-diff.md:10`): 10 tests fail on main's launcher, not the 8 listed; add the "kept memory comes back whole" and FIFO tests.

### Mostly Accurate
- **Claim 1** (`devcontainer-config/cc-isolated.sh:834`): a tree with special files is discarded without being shown.
- **Claim 12** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`): growth is now 2 lines; tests added about 200.
- **Claim 13** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): `mkdir`, the second move and `rmdir` have no failing-step test.
- **Claim 15** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`): the `chmod` race is narrowed, not closed.
- **Claim 23** (`docs/working/research-2026-12-29-memory-review-large-diff.md:113`): the attributes file that matters is the one in the launcher's current folder.
- **Claim 31** (commit 1fe1614a): the install probe does not reach the review; already corrected later.

### Unverifiable
- **Claim 27** (`docs/working/research-2026-12-29-memory-review-large-diff.md:143`): needs the owed host check in a real container.

No entry belongs in the hallucination log: neither Incorrect claim invents a symbol or option, and no logged pattern matched.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report in the code-fact-check format covering the branch's checkable claims, with evidence for each verdict."
- **Answered:** all ten points of the brief. The worktree is unchanged and no probe is running.
- **Out of scope:** the earlier rubric and reports, so I did not check whether the rubric's acknowledged rows still hold.
- **Escalate:** whether Claim 16 blocks the merge (I recommend fixing it first), and whether Claim 21 is fixed here or filed. Both are small edits to existing launcher lines and add no line.
