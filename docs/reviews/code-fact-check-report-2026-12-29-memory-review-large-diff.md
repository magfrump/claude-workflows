**Commit:** 70bc3ec8
**Replication:** k=3 (three identical runs; most severe verdict wins)

# Code Fact-Check Report (merged, pass 3, the last)

**Scope:** `git diff main...HEAD` at 70bc3ec8, and the branch's commit messages
**Checked:** 2026-12-29
**Merged summary:** 2 incorrect, 2 stale, 9 mostly accurate, 1 unverifiable; every other claim verified in each run that checked it. The evidence for each claim is in the three reports: `code-fact-check-report-r1-2026-12-29-memory-review-large-diff.md`, `-r2-` and `-r3-`. All but the unverifiable one were then fixed in ec7bf2f0.

## Claims Requiring Attention

### Run r1 (32 claims)

None blocks the merge.

#### Incorrect
- None.

#### Stale
- **Claim 1** (`devcontainer-config/cc-isolated.sh:834-836`): changes in a tree with a symlink, special file, `.git` or unlistable folder are now discarded without being shown. Introduced by this branch.

#### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-29-memory-review-large-diff.md:10`): ten tests fail on the old launcher; the list names eight.
- **Claim 17** (`docs/working/research-2026-12-29-memory-review-large-diff.md:63-76`): add a row for a very large file that holds up the review. The path is on main too.
- **Claim 25** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:14`): growth is now 2 lines, and the tests are about 200 lines.
- **Claim 26** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): no test fails `mkdir`, the second `mv` or `rmdir` in the discard.
- **Claim 27** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`): the `chmod` can still reach an outside file through a swapped link, adding only the owner's permissions, and no test pins that it is not recursive.

#### Unverifiable
- **Claim 24b** (`docs/working/research-2026-12-29-memory-review-large-diff.md:143`): needs the host check with a real container.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one.

### Run r2 (31 claims)

#### Incorrect
- **Claim 16** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:20`): a failing `head` is ignored, and a keep commits what was not shown. Use `head … && cat …` at `cc-isolated.sh:911`. Introduced by this branch; fix before merge recommended.
- **Claim 21** (`docs/working/research-2026-12-29-memory-review-large-diff.md:63-76`, pre-mortem line 18): a FIFO at the checkout's `.gitattributes` still stops the exit scan when the launcher starts from the checkout. On main too; not blocking. Add `-C "$r"` to `mgit`, or list it as open.

#### Stale
- **Claim 17** (`docs/working/research-2026-12-29-memory-review-large-diff.md:10`): 10 tests fail on main's launcher, not the 8 listed; add the "kept memory comes back whole" and FIFO tests.

#### Mostly Accurate
- **Claim 1** (`devcontainer-config/cc-isolated.sh:834`): a tree with special files is discarded without being shown.
- **Claim 12** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`): growth is now 2 lines; tests added about 200.
- **Claim 13** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): `mkdir`, the second move and `rmdir` have no failing-step test.
- **Claim 15** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`): the `chmod` race is narrowed, not closed.
- **Claim 23** (`docs/working/research-2026-12-29-memory-review-large-diff.md:113`): the attributes file that matters is the one in the launcher's current folder.
- **Claim 31** (commit 1fe1614a): the install probe does not reach the review; already corrected later.

#### Unverifiable
- **Claim 27** (`docs/working/research-2026-12-29-memory-review-large-diff.md:143`): needs the owed host check in a real container.

No entry belongs in the hallucination log: neither Incorrect claim invents a symbol or option, and no logged pattern matched.

### Run r3 (36 claims)

None blocks the merge. All of these texts were added or made stale by this branch.

#### Incorrect
- None. No entry is due in the hallucination log, and no claim matched a logged pattern.

#### Stale
- **Claim 1** (`devcontainer-config/cc-isolated.sh:834`): "Every session's changes are shown" is no longer true for a tree the review cannot vouch for; the contents are moved, not the tree.

#### Mostly Accurate
- **Claim 7** (`devcontainer-config/cc-isolated.sh:903`): holds for new FIFOs only, and the wait needs a file beside the FIFO.
- **Claim 12** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:13`): growth is now 2 lines, and the tests are about 200 lines.
- **Claim 14** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): `mkdir`, the second `mv` alone, `rmdir` and the final `|| :` have no test.
- **Claim 15** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`): the test does not pin the non-recursive `chmod`.
- **Claim 18** (`docs/working/research-2026-12-29-memory-review-large-diff.md:10`): ten tests fail on main, not eight.
- **Claim 23** (`docs/working/research-2026-12-29-memory-review-large-diff.md:72`): add Ctrl-C during `find` (130 and no scan on main; fixed here).
- **Claim 26** (`docs/working/research-2026-12-29-memory-review-large-diff.md:113`): true only when launched from inside the memory folder.
- **Claim 36** (commit 1fe1614a): the install probe does not reach the review; already corrected later.

#### Unverifiable
- **Claim 29** (`docs/working/research-2026-12-29-memory-review-large-diff.md:143`): needs the host check the doc already lists.

Gaps that main already has and the docs already file: `ident` (claim 30) and writes after the review (claim 31).

## Escalations

Claims where the runs differ, taken at the most severe verdict:

| Claim | r1 | r2 | r3 | Merged |
|---|---|---|---|---|
| "Each such step returns before the question" (pre-mortem) | Verified | Incorrect (a failing `head` is ignored) | Verified | Incorrect |
| The table of paths that hold up the exit scan is complete, and the FIFO row is fixed (research doc) | Mostly accurate (very large file missing) | Incorrect (FIFO in the launcher's current folder) | Mostly accurate (Ctrl-C during `find` missing) | Incorrect |
| "Every session's changes are shown to the human" (launcher comment) | Stale | Mostly accurate | Stale | Stale |
| Which tests fail on main's launcher (research doc) | Mostly accurate | Stale | Mostly accurate | Stale |
| "git shows no FIFO as a change, and waits forever on one named .gitattributes" (launcher comment) | Verified | Verified | Mostly accurate | Mostly accurate |

## Verdict stability

r2 found both Incorrect claims by trying something the other two did not: a `head` that fails, and a launch from a folder that holds a FIFO. No run contradicted another's evidence. All other claims have the same verdict in each run that checked them, or differ only in how the text was split into claims.

---

## Submitted Claims

## Claim 37: "with a live process replanting links at tree/a.md and tree/sub that point to an outside folder, a discard writes nothing to that folder"

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:888-895`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file content, names, modes and timestamps in the outside folder while a host process swaps `tree/a.md` and `tree/sub` between real entries and links; does not establish that the discard succeeds under such a process (it mostly fails and says so), nor that the `chmod` at `:890` can never change the mode of an outside folder that lacks u+rwx, nor behavior through a real container mount.
**Legibility-target:** for-orchestrator-synthesis

git writes to a folder beside the tree, and only renames touch the mounted one:

```bash
# cc-isolated.sh:892 (excerpt ends :892; enclosing memory_discard() continues to :895 — read)
mgit "$r" --work-tree="$dest.new" checkout-index -a && find "$dest.new" -mindepth 1 -maxdepth 1 -exec mv -f -t "$r/tree" -- {} + &&
```

Each try compared names, modes, sizes, mtimes, ctimes, inodes and contents outside before and after.

| Version, probe | Tries | Outside folder changed |
|---|---|---|
| head, links, fast swapper | 100 | 0 (all 100 discards failed) |
| head, links, slowed swapper | 160 | 0 (139 failed in the move back, 18 succeeded) |
| head, links plus a FIFO | 220 | 0 |
| head, links plus a mode-000 folder, outside folder mode 500 | 200 | 0 |
| p2 control | 40 | 14 |

- When a link sits where a folder must go, the move back stops: `mv: cannot overwrite non-directory … with directory`. The discard then returns 1.
- The main control also wrote outside (5 of 10). That run used host paths. It does not show that a container could do this on main, where the refilled folder is not the mounted one.

Commands: `bash run37.sh` (runs `p37.sh`, then `p37b.sh`), 01:54:18Z, exit 0; `SLOW=0.02|0.06 bash p37.sh head link|perm|fifo 80`, 01:56:19Z, exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:886-895`, `logs/p37.log`, `logs/p37-slow.log`

---

## Claim 38a: "a memory file edited to the same size with its modification time restored is still shown for review" (edit made in a later second than the file's last change)

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:907-908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers same-size, same-mtime edits made 2 s after a keep, a discard or an unanswered review, and edits made at once when the file's mtime is recent; does not establish the same-second case with an old mtime (38b).
**Legibility-target:** for-orchestrator-synthesis

The review stages and compares: `mgit "$r" add -f -A -- .` (`:907`), then `if mgit "$r" diff --cached --quiet HEAD --; then return 0; fi` (`:908`). The edit was shown in 5 of 5 tries in each of these cases:
- all six cases with a 2 s gap;
- all three cases with no gap and a recent mtime.

Command: `bash p38.sh head`, 01:51:00Z, exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:900-934`, `logs/p38.log`

---

## Claim 38b: the same claim, read without a condition

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:907-908`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a process that edits a kept file in the same clock second as that file's last change, with the file's mtime set to an old date; does not establish that a session with no process running across the keep can do it (I see no way to), nor behavior with other git builds.
**Legibility-target:** for-author

Sequence:
1. The file's mtime is set to 2026-01-01.
2. The file is kept.
3. It is rewritten at once to the same size, and the old mtime is restored.

Results:
- After a keep, head showed the edit in only 1 of 5 tries (main: 0 of 5).
- After a keep and then an exit review with nothing to show, head and main each showed it in 1 of 5.
- It stays hidden. A review 2.5 s later still said nothing: `not shown; 2.5 s later: still not shown; tree evil, HEAD good`. The next session would load that text unreviewed.
- After a discard it was shown in 5 of 5.

Likely mechanism (paraphrased — no quote available because it is git's own code, not in this repo): the index left by the keep's commit still matches the file on size, mtime and whole-second ctime, so `git add` does not read the file again.

**Introduced by this branch:** no, main behaves the same. **Blocks the merge:** no. It needs a process still running in the container during the keep, which is close to the filed item "Memory can change after it was shown". The difference is that the next launch does not offer this write for review either. That is worth a line in the research doc's "For the dev cycle" list.

Commands: `bash p38.sh head` and `bash p38.sh main`, 01:51:00Z, exit 0; `bash p38b.sh`, 01:58:09Z, exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:907-908`, `devcontainer-config/cc-isolated.sh:927`, `logs/p38.log`, `logs/p38b.log`

---

## Claim 39: "a memory file the host cannot read (mode 000) leads to a discard, even when the answer is keep"

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:907`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a new file, a kept file made unreadable, a changed kept file and a nested new file, in both modes, with answer `k`, as a non-root user; does not establish the result when the launcher runs as root, which can read mode 000.
**Legibility-target:** for-orchestrator-synthesis

The failed `add` goes straight to the discard, before any answer is read:

```bash
# cc-isolated.sh:907 (excerpt ends :907; enclosing memory_review() continues to :934 — read)
mgit "$r" add -f -A -- . 2>/dev/null || { echo "memory: could not stage the tree; discarding it." >&2; mgit "$r" read-tree HEAD; memory_discard "$r"; return; }
```

All 8 cases gave status 0, no new commit, the tree back at its kept state, and the unreadable file in the kept copy.

Command: `bash p39.sh head`, 01:54:47Z, exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:907`, `logs/p39.log`

---

## Claim 40: "in main, a non-zero memory_review before the session leads to exit 1, and after the session it leads on to git_exit_scan"

**Submitted by:** security-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:1166-1175`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the real `main` with container steps stubbed and `memory_review` returning 1, 2, 128, 130, 141 or 255; does not establish behavior with a real container, or when the launcher itself is killed or its standard output is a closed pipe.
**Legibility-target:** for-orchestrator-synthesis

- Before the session: `memory_review "$pid" start || { printf 'ERROR: …' >&2; exit 1; }` (`:1166`, message shortened). All six statuses gave exit 1 and no session.
- After it: `memory_review "$pid" exit || echo "memory: the review did not finish; …" >&2 || :` (`:1172`, message shortened). All 18 combinations with a scan result of 0, 1 or 2 ran the session, printed the message and ran the scan.
- In the logged rows for a scan result of 0 and 1, the launcher's exit status was 0 and 3, as `main`'s `case "$scan"` sets it.
- With stderr on `/dev/full` from the session on, the scan still ran and the exit was 0.
- Control: main's launcher exited with the review's own status and never reached the scan.

Commands: `bash p40.sh head` and `bash p40.sh main`, 02:01:12Z, exit 0. The suite's three "launch:" tests also pass.

**Evidence:** `devcontainer-config/cc-isolated.sh:1166`, `devcontainer-config/cc-isolated.sh:1172-1181`, `logs/p40.log`, `logs/bats.log`

---

## Claim 41: "the two full diffs run one after the other, so the branch does not raise peak memory over main"

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:911-912`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one 300 MB text file with 99-byte lines, new or fully rewritten; does not establish time (which rises), files past about 1 GB, or many-file changes.
**Legibility-target:** for-orchestrator-synthesis

The first diff ends inside a command substitution, `total=$(mgit "$r" "${d[@]}" | cat -v | wc -c) || return 1` (`:911`), before `:912` starts the second.

| Case | main, largest process | head, largest process | main, summed PSS | head, summed PSS |
|---|---|---|---|---|
| new file | 648 MiB | 648 MiB | 647 MiB | 647 to 648 MiB |
| rewritten file | 1292 MiB | 1292 MiB | 1289 to 1291 MiB | 1288 to 1292 MiB |

- No head run ever had two git processes alive at one sample.
- Time does rise. For the rewritten file, head took 43 to 51 s. main took 21 s before dying with 141, or 26 s with errexit off. These times come from a busy machine.

Commands: `python3 p41.py main|head new|modified d|k on|off`, from 01:57:30Z. head ended 0 each time. main ended 141 with errexit on, which is the bug this branch fixes.

**Evidence:** `devcontainer-config/cc-isolated.sh:910-912`, `logs/p41.log`

---

## Claim 42: "an unchanged memory returns before the --stat and both full diffs, and costs the same as on main"

**Submitted by:** performance-reviewer
**Location:** `devcontainer-config/cc-isolated.sh:905-908`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an empty store and a 200-file store in both modes; "the same" means the same git calls and no measurable time difference on a busy machine; does not establish cost for very large stores.
**Legibility-target:** for-orchestrator-synthesis

The return is `if mgit "$r" diff --cached --quiet HEAD --; then return 0; fi` (`:908`). The `--stat` call is at `:910`.

- A logging `git` shim recorded the same two calls for main and head in all eight runs: `add -f -A -- .` and `diff --cached --quiet HEAD --`. Nothing was printed.
- Interleaved timing with the order swapped each round, 60 samples of 5 reviews each: median 38.9 ms on main, 37.3 ms on head.
- An earlier run that always timed main first had head slower in every pair. The swapped-order run did not reproduce that.

Commands: `bash p42.sh`, 02:02:18Z, exit 0; `python3 p42b.py`, 02:03:30Z, exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:905-910`, `logs/p42.log`, `logs/p42b.log`

---

## Claim 43: "When head cannot write, the review returns non-zero and a keep commits nothing"

**Submitted by:** last fix commit (ec7bf2f0)
**Location:** `devcontainer-config/cc-isolated.sh:912`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a real write failure of `head` (a full non-blocking pipe) for a change under and over the limit, in both modes, with answer `k`; does not establish that text `head` did write was seen by a person.
**Legibility-target:** for-orchestrator-synthesis

```bash
# cc-isolated.sh:912 (excerpt ends :912; enclosing memory_review() continues to :934 — read)
mgit "$r" "${d[@]}" | cat -v | { head -c "$max" && cat >/dev/null; } || return 1   # cat: an unread pipe ends in 141
```

- head, 4 of 4: `head: error writing 'standard output': Resource temporarily unavailable`, review status 1, still one commit, and the file left in the tree.
- Controls p3 and p2, 4 of 4 each: after the same `head` error the keep was committed (2 commits), although only about 61 KB had reached the reader.

Command: `python3 p43.py`, 01:58:16Z, exit 0. The suite's row `k:head` covers it with a stub.

**Evidence:** `devcontainer-config/cc-isolated.sh:912`, `test/cc-memory.bats` (row `k:head`), `logs/p43.log`

---

## Claim 44: "During a discard's refill git neither reads nor writes in the mounted folder, so a FIFO named .gitattributes put there by a live process during the refill does not hang it"

**Submitted by:** last fix commit (ec7bf2f0)
**Location:** `devcontainer-config/cc-isolated.sh:891-892`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refill's two git steps, `read-tree HEAD` and `checkout-index -a`; does not establish the window between the shape check at `:905` and `git add` at `:907`, where a planted FIFO can still hang the review (the research doc says so).
**Legibility-target:** for-orchestrator-synthesis

`checkout-index` runs with `--work-tree="$dest.new"` (`:892`) and git's current folder is the store's (`git -C "$r/git"`, `:863`).

- Both git steps succeeded with the mounted folder set to mode 000 and FIFOs named `.gitattributes` in it and in a subfolder, so neither needs to look inside it.
- A run with the folder readable also succeeded, with no inotify events. That is weak evidence alone: the p3 control hung with no events too.
- With a live process planting the FIFO, head hung in 0 of 220 tries. p3 hung in 3 of 4.

Commands: `bash p44.sh head` and `bash p44.sh p3`, 01:58:23Z, exit 0; the FIFO rows of `p37.sh` under claim 37.

**Evidence:** `devcontainer-config/cc-isolated.sh:856-867`, `devcontainer-config/cc-isolated.sh:888-895`, `logs/p44.log`, `logs/p37.log`, `logs/p37-slow.log`

---

## Claim 45: "git runs from ROOT/git, so a FIFO named .gitattributes in the launcher's current folder, or in a kept copy under ROOT/discarded, does not hang the review; and a new store is still created correctly by memory_prepare, including its first empty commit"

**Submitted by:** last fix commit (ec7bf2f0)
**Location:** `devcontainer-config/cc-isolated.sh:863`, `devcontainer-config/cc-isolated.sh:871-884`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three FIFO placements with answers `k` and `d`, and a first creation where every step works; does not establish recovery when the first `git init` fails (it got worse, below), nor a relative `CC_MEMORY_ROOT`, which the commit message says no longer works.
**Legibility-target:** for-author

- **FIFO:** with the FIFO in the launcher's folder, in a kept copy, and with the launcher started inside that copy, head finished all 6 runs with status 0. main timed out (124) in all 6.
- **New store:** head's store has one commit, "memory store created", with no files, and `git fsck` passes. Layout, modes and `config` match those of a store made by main.

**Regression to know about.** `memory_prepare` now makes the git folder before `git init`:

```bash
# cc-isolated.sh:877-879 (excerpt ends :879; enclosing memory_prepare() continues to :884 — read)
if [ ! -d "$r/git" ]; then
  mkdir -p "$r/tree" "$r/git" || return 1
  mgit "$r" init -q --template= >/dev/null || return 1
```

If that first `init` fails before writing anything, the empty folder stays and later launches skip `init`. In my probe the next review failed with `fatal: not a git repository` and returned 1, which makes `main` refuse the launch. On main the same failure left no folder and the next launch recovered.

**Introduced by this branch:** yes, in ec7bf2f0. **Blocks the merge:** no. It needs a failed first `init`, it refuses and loads nothing, and the printed advice to move the store aside clears it.

Command: `bash p45.sh`, 01:58:41Z, exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:856-884`, `logs/p45.log`

---

## Claim 46: "A refill that fails leaves no ".new" folder, and no memory is lost: the session's files are in the kept copy and the kept memory is still in the store's HEAD"

**Submitted by:** last fix commit (ec7bf2f0)
**Location:** `devcontainer-config/cc-isolated.sh:891-893`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a failure of any step after the session's files were moved aside, when the launcher lives to handle it; does not establish an interrupted refill (a `.new` folder stays, nothing is lost), a failure of the first move (the files can then still be in the tree), or a file a live process writes during the refill (the move back can overwrite it).
**Legibility-target:** for-orchestrator-synthesis

The handler removes only the refill: `rmdir "$dest.new" || { rm -rf -- "$dest.new"; echo "memory: the discard did not finish; …" >&2; return 1; }` (`:893`, message shortened).

I made these fail, in both modes: `read-tree`; `checkout-index` before and after it wrote; the move back (a planted folder at `a.md` and at `sub`, and a read-only tree); and `rmdir`. All 14 runs gave:
- status 1 and no `.new` folder;
- all of the session's files in the kept copy, and all kept files in HEAD;
- a full refill of the tree at the next launch.

**Residue:** a SIGKILL during the refill, or Ctrl-C before the session (no trap is set yet), leaves one `.new` folder. The next launch after the SIGKILL was unaffected. After the session, `main`'s `trap ':' INT` lets the discard clean up, and none was left.

Commands: `bash p46.sh` and `bash p46int.sh`, 02:01:25Z, exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:888-895`, `logs/p46.log`

---

## Claim 47: "a later --work-tree in ARGS wins", and "git diff --cached reads .gitattributes below its current folder"

**Submitted by:** last fix commit (ec7bf2f0)
**Location:** `devcontainer-config/cc-isolated.sh:853-855`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--work-tree` given before the git subcommand, as `:892` does, and a current folder outside the work tree, as `mgit` always has; does not establish the second sentence for a current folder inside the work tree, or for other git versions.
**Legibility-target:** for-orchestrator-synthesis

- **Later `--work-tree`:** `mgit "$R" --work-tree=other checkout-index -a` wrote `./a.md ./sub/b.md` into `other`. `rev-parse --show-toplevel` also named `other`.
- **Attributes:** I put `*.md binary` in one place at a time and ran `git diff --cached` without `--text`.
  - In the current folder: both files shown as binary.
  - In `sub/` below it: only `sub/b.md` shown as binary.
  - Only in the work tree, unstaged, with the current folder elsewhere: no effect.
  - In ROOT/git: it did affect `mgit`. That confirms `mgit` reads from there, a folder outside every mount per the comment above `memory_root`.

Command: `bash p47.sh`, 02:00:53Z, exit 0.

**Evidence:** `devcontainer-config/cc-isolated.sh:853-867`, `devcontainer-config/cc-isolated.sh:892`, `logs/p47.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 38b** (`devcontainer-config/cc-isolated.sh:907-908`): a same-size edit with an old mtime restored, made in the same second as the file's last change, right after a keep, is usually not shown, then or later. main has it too. Not blocking; file it beside "Memory can change after it was shown".

### Stale
- None.

### Mostly Accurate
- None.

### Unverifiable
- None.

### Verified, with a residue worth recording
- **Claim 45** (`devcontainer-config/cc-isolated.sh:877-879`): a first `git init` that fails is no longer retried, and later launches refuse. New in ec7bf2f0, not blocking.
- **Claim 46** (`devcontainer-config/cc-isolated.sh:893`): Ctrl-C before the session or a kill during the refill leaves a `.new` folder. Harmless.

### Seen in passing, not a submitted claim
- `docs/working/research-2026-12-29-memory-review-large-diff.md:76` cites a test "in the launcher's own folder". No test has that name. The one meant is `test/cc-memory.bats:173`, "a FIFO named .gitattributes outside the memory folder does not hang the review". Introduced by this branch, not blocking.

No fabricated symbol or option was found, so there is nothing to add to the hallucination log.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a verdict with evidence for each of the submitted claims."
- **Answered:** all 11 submitted claims (37 to 47), each by running it, with controls on older versions for 37, 38 and 40 to 45.
- **Out of scope:** harvesting further claims from comments or docs, code quality, the rubric's acknowledged rows, and behavior in a real container (the host check the commit says is owed).
- **Escalate:** nothing blocks the merge. Two items for the author to record or fix: 38b (on main too) and the `git init` retry under 45 (new in ec7bf2f0).
