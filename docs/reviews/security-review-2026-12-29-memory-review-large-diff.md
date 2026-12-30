Commit: 7794c8f7

# Security Review — fix/memory-review-large-diff (pass 2, whole branch)

**Scope:** `git diff main...HEAD`, focused on `devcontainer-config/cc-isolated.sh`: `mgit`, `memory_prepare`, `memory_discard`, `memory_review`, and their two calls in `main`
**Date:** 2026-12-29
**Based on:** fact-check replicates r1 and r2 of this pass (shared-p2c.txt); first-pass rubric read for its open rows only

**Short answers**
- **In-place discard:** it holds for a tree at rest, whatever names, modes, links or odd files are in it. It does not hold against a process still writing. The refill can then write outside the memory folder on the host, and `chmod -R` can loosen a host file's mode. **The branch introduces both.** Finding 1 should block the merge.
- **Moving "cannot vouch for" before `git add`:** sound, and I recommend it. It closes the hang for a tree at rest. A live writer can still plant the FIFO after the check (3 of 15 tries), so a time limit on git is the full fix.

## Trust Boundary Map

```
B1: [session's files in /claude-memory]           → [find shape check, git add, diff | cat -v, owner's answer] → [HEAD, loaded by the next session]
B2: [names and links in the live mounted folder]  → [host-side chmod / mv / checkout-index in memory_discard]  → [host filesystem, launcher's uid]  (new)
B3: [session's files, anything that stalls git]   → [memory_review exit]                                       → [git_exit_scan runs]
B4: [host-only store git/, HEAD, index]           → [checkout-index]                                           → [mounted folder]  (moved: it used to fill a new folder the running container had not mounted)
```

```
S1: file content, names, modes in tree/ — runtime-mutable — UNTRUSTED (all sinks), including while the launcher runs
S2: symlinks in tree/                   — runtime-mutable — UNTRUSTED for host path resolution (the host resolves them, not the container)
S3: HEAD content and names              — runtime-mutable — owner-approved as memory text; UNTRUSTED as a host file to write (approval never meant that; A10's unseen tail can be in it)
S4: PID, date, $$ in dest               — launcher-made   — trusted for paths
S5: CC_MEMORY_ANSWER, CC_MEMORY_ROOT    — host environment — trusted
```

The container is up during both reviews: `devcontainer up` runs before the start review, and nothing stops it before the exit review. Main moved the mounted folder away and refilled a folder the container could not reach. That left discarded memory loaded (R1), but it also kept host-side writes out of the session's reach. The branch fixes R1 and gives up that isolation, and no doc says so.

## Findings

#### 1. The refill follows a symlink swapped in by a running process and writes outside the memory folder

**Severity:** High
**Location:** `devcontainer-config/cc-isolated.sh:889-890` (`mgit "$r" checkout-index -a -f`)
**Boundary:** B2, B4
**Move:** 4 (time of check to time of use)
**Confidence:** High for the mechanism (executed). Medium for exploitation: not run in a real container.
**Origin:** introduced by this branch
**Legibility-target:** for-author

`checkout-index` now writes into a folder the session can change at the same time. A process left in the container waits for a kept subfolder `d` to reappear, renames it, and puts a symlink to a host path in its place. Git has already checked `d`, so it writes the remaining files through the link.

| Launcher | Writer already running, then `memory_discard` | Result |
|---|---|---|
| Branch | 1 discard | 273 of 301 kept files written to the outside folder; an existing `note.md` there overwritten |
| Main | 20 discards | outside folder untouched |

Preconditions:
- a kept memory subfolder with a useful file name
- a process still running in the container
- one discard

Content and names are limited to what is in HEAD. The owner approved those as memory, not as files elsewhere on the host, and HEAD can include bytes the review did not show (A10). The writer chooses the target folder.

**Recommendation:** Refill in a host-only folder, then rename the entries in; a rename does not follow a link at its target. Tested form:
```
mkdir -p "$dest" "$dest.new" && find "$r/tree" -mindepth 1 -maxdepth 1 -exec mv -t "$dest" -- {} + && mgit "$r" read-tree HEAD &&
  mgit "$r" checkout-index -a -f --prefix="$dest.new/" && find "$dest.new" -mindepth 1 -maxdepth 1 -exec mv -t "$r/tree" -- {} + && rmdir "$dest.new" || …
```
The same attack left the outside folder untouched in 20 of 20 discards. With no writer, the tree matched HEAD, including a nested folder and an executable bit, and the folder's inode was unchanged.

#### 2. `chmod -R` on the live folder can change the mode of a host file outside it

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:888`
**Boundary:** B2
**Move:** 4
**Confidence:** High for the mechanism (executed); Medium for exploitation
**Origin:** introduced by this branch
**Legibility-target:** for-author

`chmod -R` reads a file's mode, then changes it by name. If the name becomes a symlink in between, the host target gets the decoy's mode. With a 0777 decoy, a mode-600 file outside the tree became 777. That took 25 runs of the bare command, and 2 of 20 single real discards hit it. The session gets no read access from this directly. The effect is a private host file opened to other local users, or an SSH key that ssh then refuses.

**Recommendation:** Only the folder and its top-level subfolders need the permission, so drop `-R`:
`find "$r/tree" -maxdepth 1 -type d ! -perm -u=rwx -exec chmod u+rwx {} + 2>/dev/null || :`
This narrows the race but does not close it. A similar non-recursive form, still without the `! -perm` test, was run up to 1,500 times against a swapping writer. It took the outside file from 600 to 700 (owner bits only), and I did not see the 777 case. Closing it fully needs a chmod that does not follow links, or the container paused.

#### 3. A FIFO named `.gitattributes` beside a regular file hangs the review and holds up the exit scan

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:902` (the `git add`), before the check at `:912`
**Boundary:** B3
**Move:** 3, 8, 11
**Confidence:** High (executed)
**Origin:** main already has it; same result on both launchers
**Legibility-target:** for-author

`git add` opens `s/.gitattributes` when it stages `s/a`, and blocks before anything is printed. A FIFO at the root, or alone in a subfolder, did not hang. This also makes the comment at `:846-848` wrong.

- **At exit:** Ctrl-C ends git, the tree is discarded, and the launcher goes on to the scan.
- **At start:** Ctrl-C ends the launcher and the FIFO stays, so every later launch hangs silently.

**Is the planned order sound? Yes.**
- `find` does not open what it lists, and a same-filesystem `mv` does not either. By the time `read-tree` and `checkout-index` run, the FIFO has been moved out.
- I ran the reordered launcher on nine shapes: FIFO at the root, in a subfolder with a file, alone in a subfolder, as `.gitignore`, and under a plain name; tree mode 000; file mode 000; odd names; and a symlink to a FIFO. All ended with status 0 and the tree discarded.
- The skipped early `read-tree` is not needed, because `memory_discard` runs it.
- It also means a tree with both a special file and an undiffable file (C5) is discarded, where today the launch is refused.
- Cost: the owner no longer sees the diff of a tree that could not be kept anyway. The kept copy still has it. Print the "changed since" header first if you want the context.

**What the order does not close:** a process that plants the FIFO after `find`. With a live writer, 6 of 15 reviews hung before the reorder and 3 of 15 after. The second `git add`, on keep, has the same exposure after the question.

**Recommendation:** Make the move and add a test with a FIFO beside a regular file. Then, here or as a follow-up, run git in `mgit` under `timeout --foreground`. A timed-out `add` already leads to the discard. The same limit would cover a huge sparse file, which I did not run.

#### 4. A running process can put unreviewed memory back after a discard or a keep

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:889-891`, `:925`
**Boundary:** B1
**Move:** 4
**Confidence:** High (executed for the discard, read for the keep)
**Origin:** main already has it (A11). The in-place discard adds a visible form.
**Legibility-target:** for-orchestrator-synthesis

With a writer running, the review printed "changes discarded" and `late.md` was still in the folder the next session loads. On main the running container kept the whole discarded folder, so the branch is no worse here. A check after the discard would not help, because the writer can act later. The acknowledgement of A11 still holds, but its note "On main, not touched here" is no longer accurate for the discard.

**Recommendation:** File one follow-up: pause the container for the whole review. That would close findings 1 and 2, the live-writer part of 3, and the window during the review here. A process resumed afterwards can still write.

#### 5. `ident` in a kept `.gitattributes` hides later text from the review entirely

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:856-867` (`mgit`), used at `:903`
**Boundary:** B1
**Move:** 2, 11
**Confidence:** High (executed)
**Origin:** main already has it (A9)
**Legibility-target:** for-orchestrator-synthesis

Once `* ident` and a `$Id$` line are kept, changing that line to `$Id: <instruction> $` produced **no output and no question**: the review returned at the "nothing changed" test. That is stronger than "hides text", since the owner gets no sign at all.

**Recommendation:** The acknowledgement can stand, because the owner must first keep a visible attribute line. The fix is about one line in `memory_prepare`: write `* -ident -text -eol -working-tree-encoding -filter` to the store's host-only `git/info/attributes`. I tested it, and the hidden line then showed in the diff.

#### 6. Two docs describe the discard as safer than it is

**Severity:** Informational
**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md` (row "The memory folder changes while the review runs … Unchanged"); `docs/working/research-2026-12-29-memory-review-large-diff.md`, "For the dev cycle" ("None is a fault this branch added")
**Boundary:** B2
**Move:** 1
**Confidence:** High
**Origin:** introduced by this branch
**Legibility-target:** for-author

The first row covers the keep but not the discard, which now works inside the live folder.

**Recommendation:** Add a bypass family, "host-side writes into a folder the session can change", with the outcome of findings 1 and 2.

## Untested bypass candidates

- **Real container and bind mount:** every race ran as a same-uid process holding the folder. Links resolving on the host side follows from how the kernel works, but I did not see it in Docker.
- **Files owned by another uid** (made by root in the container): `chmod` and the move of such a folder would probably fail, so the launch would be refused. Not run; it needs a second uid.
- **A sparse file of many GB:** `git add` would read all of it. By reading, this delays the exit scan on main and branch alike.
- **A stale `index.lock` after SIGKILL:** by reading, `add` and then the discard's `read-tree` fail, and the launch is refused. Not run.
- **A symlink swapped in during `git add`:** not run; the same on main.

## Endorsement Claims

- **Claim:** With no concurrent writer, the in-place discard moves every top-level entry aside and exits 0 for names `-rf`, `-t`, `--` and one with a newline, a symlink, a FIFO, a mode-000 file and a mode-000 tree.
  **Location:** `devcontainer-config/cc-isolated.sh:886-892`
  **Evidence:** executed
  **Verified:** `memory_review p1 start` on each shape; status 0 and an empty tree afterwards.
  **Not verified:** entries owned by another uid.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** A tree at mode 000 makes main's review exit 1 without repair, while the branch discards it and exits 0.
  **Location:** `devcontainer-config/cc-isolated.sh:888`, `:902`
  **Evidence:** executed
  **Verified:** the same probe on both launchers.
  **Not verified:** the same state through the whole `main` function.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The start call in `main` exits 1 before the `devcontainer exec … claude` line when `memory_review` returns non-zero.
  **Location:** `devcontainer-config/cc-isolated.sh`, `main`, the `memory_review "$pid" start ||` line
  **Evidence:** read-static
  **Verified:** read the call and the lines after it.
  **Not verified:** the test for it. r1 says that test passes even when Claude starts, so it is not evidence until fixed.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** `cc-isolated.sh` is listed in `enforcement_files`, so its content feeds the hash that `container_config_matches` compares with the running container's.
  **Location:** `devcontainer-config/cc-isolated.sh:146-153`, `:608-612`
  **Evidence:** read-static
  **Verified:** read the list, `blessed_hash`, the comparison and the rebuild branch in `main`. This supports the research doc's point that the first launch after release recreates containers with an already detached folder.
  **Not verified:** a real launch after a re-bless.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**

The shape check and the exit-scan guarantee are left out here because they have open or untested bypasses.

### Primitive sweep

Primitive: host-side change or open by path inside the mounted folder

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:888` `chmod -R` | S1, S2 | none | Finding 2 |
| `:889` `find … -exec mv -t "$dest"` | S1, S2 | full path before each name; `--`; target outside the mount | cleared: a rename does not follow the entry |
| `:889`, `:909`, and the two failure branches: `read-tree HEAD` | S3 | writes the host-only index | cleared |
| `:890` `checkout-index -a -f` | S2, S3 | git's own link check, which the race beats | Finding 1 |
| `:901` `find` shape check | S1 | opens folders only | cleared for hangs; its result can go stale (findings 3, 4) |
| `:902` `git add` | S1, S2 | none before it | Finding 3 |
| `:905-907` the three diffs | S1 | `--text`, `cat -v`; the full diffs also `--no-textconv`, `--no-ext-diff` | Findings 3 and 5 |
| `:925` `git add` on keep | S1, S2 | no second shape check | Findings 3 and 4 |

No `eval`, `sh -c` or network call was added to the launcher.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence | Origin |
|---|---|---|---|---|---|---|
| 1 | Refill writes through a swapped symlink to the host | High | B2, B4 | `cc-isolated.sh:889-890` | High / Medium | Branch |
| 2 | `chmod -R` race changes a host file's mode | Medium | B2 | `cc-isolated.sh:888` | High / Medium | Branch |
| 3 | FIFO `.gitattributes` hangs the review | Medium | B3 | `cc-isolated.sh:902` | High | Main |
| 4 | Live process restores unreviewed memory | Medium | B1 | `cc-isolated.sh:889-891`, `:925` | High | Main (A11) |
| 5 | `ident` change passes with no question | Medium | B1 | `cc-isolated.sh:856-867` | High | Main (A9) |
| 6 | Docs miss the new exposure | Informational | B2 | pre-mortem, research | High | Branch |

### Overall Assessment

The long-change fix and the error handling are sound in the paths I read, and the in-place discard correctly fixes R1. It should not merge as it stands: emptying and refilling the live folder lets a leftover process direct host-side writes and mode changes outside the mount, which main did not allow. Both are fixable in place in about two lines, plus the planned reorder. The most important one is finding 1: refill outside the mount, then rename in. The underlying cause is that the launcher works on a folder a running container can change, and pausing the container during the review is the lasting fix. This is not an all-clear: endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the security-reviewer skill, with "Commit: <HEAD short sha>" as the first line."
- **Answered:**
  - Unreviewed memory can still be loaded through findings 4 and 5, both already on main.
  - The exit scan can be held up through finding 3, already on main.
  - The in-place discard holds for a tree at rest and fails against a live writer (findings 1 and 2, new).
  - The planned reorder is sound, with the live-writer limit stated.
- **Out of scope:** hostile loops, branches or commits (S1); performance; test quality beyond the one test named above. The Commit line comes before the title because the brief asks for it, although the skill puts the title first.
- **Escalate:** findings 1 and 2 before merge. The owed host check should also include a process left running in the container during a discard.

Probes and the tested variants (`fixed.sh`, `reorder.sh`) are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/sec-p2`. No probe process is running, and I did not change the worktree.
