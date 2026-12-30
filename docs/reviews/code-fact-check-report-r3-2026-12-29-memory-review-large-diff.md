Commit: 70bc3ec8

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-large-diff (branch fix/memory-review-large-diff)
**Scope:** main...HEAD: comments and messages in `devcontainer-config/cc-isolated.sh`, test names and comments in `test/cc-memory.bats`, the plan, pre-mortem and research docs of 2026-12-29, and the commit messages of main..HEAD. Rubric and earlier reports not read.
**Checked:** 2026-12-29 (runs 2026-12-30 01:26 to 01:34 UTC)
**Total claims checked:** 36
**Summary:** 26 verified, 8 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

**Bottom line: nothing found here should block the merge.** All 22 tests pass on the branch. The 9 imprecise or stale texts come from this branch, and each is a wording fix.

**Provenance for every `executed` claim.** `S` is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/fc3-r3`, and every command ran with cwd `S`. `head`, `old`, `be` and `v1` there are `git archive` copies of HEAD, main, be9e3941 and 1fe6d8e3. Tools: git 2.39.5, bash 5.2.15.

| Log | Command | Exit | Time (UTC) |
|---|---|---|---|
| `S/head.log` | `bats head/test/cc-memory.bats` | 0 | from 01:26:20 |
| `S/old.log` | the same test file on main's launcher | 1 | from 01:26:20 |
| `S/be.log` | be9e3941's tests on be9e3941 | 1 | from 01:26:20 |
| `S/mut.log`, `S/m/<name>/log` | `python3 mut.py`: 35 changed launchers and a control, whole test file each | per row | 01:27:45 to 01:29:01 |
| `S/p1.log` | `bash p1.sh S`: odd tree shapes, partial failures | 0 | about 01:29 |
| `S/p2.log` | `bash p2.sh S`: before/after table, exact bytes, `ident` | 0 | about 01:29 |
| (tool output only; script is `S/race.py`) | `python3 race.py S <launcher> N` | 0 | 01:29 to 01:31 |
| `S/big.log` | `bash big.sh S`: 900 MB and 1,100 MB files | not recorded (piped to `tee`) | about 01:31 |
| `S/p3.log`, `S/p3b.log` | `python3 p3.py S`, `p3b.py S`: Ctrl-C on a pty, real `main` with stubbed container steps | not recorded (piped to `tee`) | 01:31 to 01:33 |
| `S/p4.log` | `bash p4.sh S`: full disk, closed pipe, `--probe-only` | not recorded (piped to `tee`) | about 01:31 |
| `S/p5.log`, `S/p6.log` | `bash p5.sh S`, `p6.sh S`: head, attributes, late writes | not recorded (piped to `tee`) | about 01:33 |
| `S/v1t.log` | 1fe6d8e3's tests on main's launcher | not recorded | about 01:33 |

The `stage` rows of `p3.log` are void: my trigger did not fire. `p3b.log` replaces them. The race output was not saved to a file, so I quote it in claim 27.

---

## Claim 1: "Every session's changes are shown to the human and kept (committed) or discarded (the whole tree moved aside, nothing deleted)"

**Location:** `devcontainer-config/cc-isolated.sh:834`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "shown" and "tree moved aside" wording against the current flow; does not establish that the "nothing deleted" part is wrong (it holds).
**Legibility-target:** for-author

A tree with a special file is now discarded before any diff is printed: `[ -z "$odd" ] || { echo "memory: the tree holds a symlink, special file, .git or unlistable folder (...)"; memory_discard "$r"; return; }` (`cc-isolated.sh:905`, message shortened). That line comes before the first diff at `:909`. On main the diff was printed first. The contents are now moved, not the tree itself.
Precise version: "are shown to the human (a tree the review cannot vouch for is only named) and kept or discarded (the contents moved aside)". Introduced by 70bc3ec8. Not blocking.

**Evidence:** `devcontainer-config/cc-isolated.sh:834`, `:888-894`, `:899-933`

---

## Claim 2: "anything but regular files and folders that can be listed makes 'keep' impossible; the tree is discarded"

**Location:** `devcontainer-config/cc-isolated.sh:37` (diff hunk; file line about 854)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers symlinks, FIFOs, an embedded .git, an unlistable subfolder and an unlistable tree, all with the answer keep; does not cover an entry planted after the check.
**Legibility-target:** for-orchestrator-synthesis

The check is `find "$r/tree" -mindepth 1 \( -name .git -o \( ! -type f ! -type d \) \) -print -quit 2>/dev/null)" || odd=${odd:-$r/tree}` (`cc-isolated.sh:904`). With links, a FIFO and a nested repository together, and with a tree of mode 000, the answer `k` led to "cannot vouch" and a discard. Mutants without the fallback fail test 19; one without the FIFO check fails test 15.

**Evidence:** `devcontainer-config/cc-isolated.sh:904-905`, `S/p1.log` (A, D), `S/mut.log`

---

## Claim 3: "Move ROOT/tree's contents aside and refill it from HEAD ... the folder stays, and git writes beside it: a link swapped in there could lead git outside"

**Location:** `devcontainer-config/cc-isolated.sh:886`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every entry kind, an empty HEAD tree, content on refill and git's write location; does not establish that empty folders return (git does not store them), that git reads nothing from the mounted folder, or that text inside `$Id$` returns as typed.
**Legibility-target:** for-orchestrator-synthesis

The refill is `mgit "$r" checkout-index -a --prefix="$dest.new/" && find "$dest.new" -mindepth 1 -maxdepth 1 -exec mv -t "$r/tree" -- {} +` (`:891`).

- **Moved:** dot files, a name with a newline, links (one dangling), a FIFO, a nested repository, and folders of mode 555.
- **Refilled:** checksums of all kept files matched afterwards ("SAME"), and the exec bit survived.
- **Empty HEAD:** leaves an empty tree and no error.

Two residues, neither blocking:
- `checkout-index` still **reads** `tree/.gitattributes`. A FIFO planted there after the move hung it (rc 124). The research doc covers this in general terms ("plant a FIFO after the check").
- If a kept `.gitattributes` has `ident`, `$Id: OWNERTEXT $` comes back as `$Id: <blob hash> $`. This follows from the `ident` gap that main already has.

**Evidence:** `devcontainer-config/cc-isolated.sh:886-894`, `S/p1.log` (A to C), `S/p5.log`, `S/mut.log` (`git_in_mount`, `nodot`, `d_nomv2` all fail)

---

## Claim 4: "moving a folder needs write access to it"

**Location:** `devcontainer-config/cc-isolated.sh:889`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tree and its top-level folders; does not cover folders the launcher's user does not own.
**Legibility-target:** for-orchestrator-synthesis

The step is `find "$r/tree" -maxdepth 1 -type d ! -perm -u=rwx -exec chmod u+rwx {} \;` (`:889`). Removing it, or limiting it to the tree itself, makes tests 5 and 19 fail. Deeper folders need no change because only top-level entries are moved.

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `S/mut.log` (`nochmod`, `chmod_toponly`)

---

## Claim 5: "memory: the discard did not finish; anything it moved is in $dest"

**Location:** `devcontainer-config/cc-isolated.sh:892`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a first move that stops halfway, a failed second move, and failed `read-tree` and `checkout-index`; does not establish that `$dest` exists when `mkdir` itself failed.
**Legibility-target:** for-orchestrator-synthesis

The chain ends in `|| { echo "memory: the discard did not finish; anything it moved is in $dest" >&2; return 1; }` (`:892`).

- **First move halfway:** the moved file was in `$dest` and the rest stayed in `tree`.
- **Second move failed:** the owner's files were in `$dest`. The refill stayed in `$dest.new`, which the message does not name; it is only a copy of HEAD.
- **Next launch:** a discard restored the kept file in both cases.

**Evidence:** `devcontainer-config/cc-isolated.sh:888-894`, `S/p1.log` (E, F)

---

## Claim 6: "Non-zero: not finished. main calls it with `||`, which turns errexit off in here, so a failed step must return."

**Location:** `devcontainer-config/cc-isolated.sh:897`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four `|| return 1`, the discard's status on all four routes, and both callers; does not cover echo failures, which are ignored on purpose.
**Legibility-target:** for-orchestrator-synthesis

The four are `| cat -v || return 1` (`:909`), `| wc -c) || return 1` (`:910`), `cat >/dev/null; } || return 1` (`:911`) and `read-tree HEAD || return 1` (`:914`). Each one changed to `|| true` fails test 21. Hiding the discard's status on any route also fails a test.
Two steps have no return of their own, and both are harmless. A failing `diff --cached --quiet` (`:907`) counts as "changed" and leads to the next diffs. The `read-tree` in the add and commit failure branches is repeated inside `memory_discard`.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-933`, `:1165`, `:1171`, `S/mut.log` (`stat_ret`, `count_ret`, `shown_ret`, `readtree_ret`, `vouch_ret0`, `stage_ret0`, `commit_ret0`, `d_answer_ret0`)

---

## Claim 7: "git shows no FIFO or device as a change, and waits forever on a FIFO named .gitattributes"

**Location:** `devcontainer-config/cc-isolated.sh:903`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers untracked and tracked-then-replaced FIFOs under `git add`; does not cover device nodes, which I could not create.
**Legibility-target:** for-author

- **First half:** true for a new FIFO. When a FIFO replaces a kept file, `git add` fails: "error: m: can only add regular files, symbolic links or git-directories".
- **Second half:** true only when another file beside the FIFO has to be staged. Alone, `git add` returned 0; with a file beside it, it timed out (124). The test's own comment has this qualifier.

Precise version: "git skips a new FIFO or device, and waits forever on a FIFO named .gitattributes beside a file it stages". Introduced here. Not blocking.

**Evidence:** `devcontainer-config/cc-isolated.sh:903-906`, `S/p1.log` (G)

---

## Claim 8: "cat: an unread pipe ends in 141"

**Location:** `devcontainer-config/cc-isolated.sh:911`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changes well past the limit; does not claim 141 on every run just past it (claim 20).
**Legibility-target:** for-orchestrator-synthesis

The reader is `{ head -c "$max"; cat >/dev/null; }` (`:911`). With the `cat` removed, tests 17 and 20 fail.

**Evidence:** `devcontainer-config/cc-isolated.sh:911`, `S/mut.log` (`nodrain`)

---

## Claim 9: "this change is too long to show in full: the last N of its M bytes are not shown above. The files are in $r/tree"

**Location:** `devcontainer-config/cc-isolated.sh:913`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 200,000, 200,001 and 749,023 bytes; the counts are of text after `cat -v`, not of file bytes.
**Legibility-target:** for-orchestrator-synthesis

The condition is `[ "$total" -le "$max" ] || echo ...` (`:913`). At 200,000 bytes there is no notice and the output equals main's. One byte more gives "the last 1 of its 200001 bytes". A limit off by one either way, or `-lt`, fails test 18.

**Evidence:** `devcontainer-config/cc-isolated.sh:900`, `:910-913`, `S/p2.log`, `S/mut.log`

---

## Claim 10: "To start with an empty memory, move ... aside, then recreate the container, which still has it mounted: cc-isolated --probe-only ... && cc-isolated ..."

**Location:** `devcontainer-config/cc-isolated.sh:1165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the launcher's side (a new empty store, the recreate call, the exported mount path) with `devcontainer` stubbed; does not establish what a real container mounts.
**Legibility-target:** for-orchestrator-synthesis

- `memory_prepare` runs before the probe branch and does `mkdir -p "$r/tree"` and `CC_MEMORY_DIR="$r/tree"; export CC_MEMORY_DIR` (`:881-882`).
- The probe branch runs `devcontainer up --remove-existing-container "${dc[@]}"` (in `main`, excerpt ends inside `main` — read).
- The mount is `"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer-config/devcontainer.json:83`).

After I moved the store away, the stub logged `DC up --remove-existing-container mem=.../mem/p1/tree`, exit 0, and the new tree was empty.

**Evidence:** `devcontainer-config/cc-isolated.sh:870-883`, `:1165`, `devcontainer-config/devcontainer.json:83`, `S/p4.log`

---

## Claim 11: "memory: the review did not finish; the next launch reviews what is then in the folder."

**Location:** `devcontainer-config/cc-isolated.sh:1171`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the message appears, the scan follows and the next review sees the folder; the trailing `|| :` works but no test pins it (claim 14).
**Legibility-target:** for-orchestrator-synthesis

The call is `memory_review "$pid" exit || echo "..." >&2 || :` (`:1171`). Between it and the scan are only `trap scan_interrupted INT` and `local scan=0`. With stdout and stderr both on a full disk and the review failing, the scan ran on the branch and did not on main.

**Evidence:** `devcontainer-config/cc-isolated.sh:1168-1174`, `S/p4.log`, `S/p1.log` (E, F)

---

## Claim 12: "~150 lines" of tests; "about 20 lines changed, 3 lines of growth"

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `git diff --numstat` per commit; does not judge the S8 limit.
**Legibility-target:** for-author

The launcher grew by 3 lines at 1fe1614a (+14 -11). At HEAD it is +24 -22, so 2 lines of growth (1184 to 1186). The tests are now +198 -4, not about 150 (paraphrased — no quote available because these are `git diff --numstat` counts). The brief's limit of about three lines is met. Not blocking.

**Evidence:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`

---

## Claim 13: The plan's test specification table

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each row has a test that passes and that fails when its behavior is broken; exceptions are in claims 14 and 15.
**Legibility-target:** for-orchestrator-synthesis

All 22 tests pass. Rows map to tests 17, 18, 19, 20, 21, 5 to 7, 15 and 22 (paraphrased — no quote available because the mapping spans the whole test file). Of 35 mutants, 33 were caught.

**Evidence:** `test/cc-memory.bats:56-305`, `S/head.log`, `S/mut.log`

---

## Claim 14: "the call in `main` handles every status; a test for each step, those inside the discard too"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which steps a test breaks; does not suggest an untested step is faulty.
**Legibility-target:** for-author

"Handles every status" holds. "A test for each step" is slightly too broad. The discard test loops over `for step in mv read-tree checkout-index` (`test/cc-memory.bats`, test 7), so `mkdir`, the second `mv` failing alone, and `rmdir` have no test. I ran the second `mv` case by hand and it behaves as described. Removing the final `|| :` in `main` fails no test; the research doc honestly credits that row to probes. Not blocking.

**Evidence:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`, `S/mut.log` (`main_exit_no_colon`: 0 failures), `S/p1.log` (F)

---

## Claim 15: "git writes beside the folder and the result is moved in, and the `chmod` is no longer recursive; test, and a probe with a live process"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test pins; the behavior itself is right.
**Legibility-target:** for-author

The test pins only the git half: refilling in place fails test 6. Putting `chmod -R u+rwX "$r/tree"` back fails no test. Precise version: "test for git's writes; the `chmod` is not pinned". Not blocking.

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `S/mut.log` (`git_in_mount`: test 6; `chmodR`: 0 failures)

---

## Claim 16: The other rows of the family table (long change, text past the limit, FIFO, failed review before a session, unlistable folder, emptied folder, advice line, `ident`, late writes)

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated status; does not establish that the list of families is complete.
**Legibility-target:** for-orchestrator-synthesis

Tests 15, 17 to 20 and 22 cover the rows marked with a test. The "Unchanged" and "Not covered" rows were reproduced (claims 30 and 31). The order in the "Text that imitates" row holds: the notice at `:913` follows the diff at `:911` and precedes `printf 'Keep these memories? ...` (`:917`).

**Evidence:** `devcontainer-config/cc-isolated.sh:899-933`, `S/head.log`, `S/p2.log`, `S/p5.log`

---

## Claim 17: The Ctrl-C row: printing leads to the scan; at the question the launcher waits for Enter; during staging or `find` the change is discarded and kept aside, and the scan runs

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one Ctrl-C on a pty in each of the four phases after a session; does not cover Ctrl-C during the discard or the commit.
**Legibility-target:** for-orchestrator-synthesis

On the branch, all four phases ended with exit 0 and the scan. The question phase was still waiting 2 seconds after Ctrl-C. The staging and `find` phases left a kept copy.

**Evidence:** `devcontainer-config/cc-isolated.sh:904-917`, `:1167-1174`, `S/p3.log`, `S/p3b.log`

---

## Claim 18: "The tests 'a long change', ..., the three 'launch:' tests and the two 'discard:' tests ... fail there and pass after the fix"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the current test file on main's launcher (same launcher as 959e6d5b, the merge base).
**Legibility-target:** for-author

All eight named tests fail on main. Two more fail and are not listed: "discard: kept memory comes back whole, and git does not write in the mounted folder" and "a FIFO makes keep impossible and does not hang the review". Ten fail in all. Not blocking.

**Evidence:** `docs/working/research-2026-12-29-memory-review-large-diff.md:10`, `S/old.log`, `S/head.log`

---

## Claim 19: The before/after table (12 rows) and "40,000 lines (749,023 bytes as shown)"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 12 combinations on both launchers.
**Legibility-target:** for-orchestrator-synthesis

All 12 rows reproduced. The six 40,000-line rows gave 141 on main and 0 on the branch, with "the last 549023 of its 749023 bytes".

**Evidence:** `docs/working/research-2026-12-29-memory-review-large-diff.md:14-27`, `S/p2.log`

---

## Claim 20: "Just past the limit the old result varied: ... 141 on some runs and in 0 on others"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 11,500 lines (a little over 200 KB as shown), 8 runs; does not establish the upper end of the range.
**Legibility-target:** for-orchestrator-synthesis

Main gave 141 seven times and 0 once. The doc's own correction of 1fe1614a's "past that size" is right.

**Evidence:** `docs/working/research-2026-12-29-memory-review-large-diff.md:29`, `S/p2.log` ("old just past limit")

---

## Claim 21: "A change under the limit prints what it printed before" (8,000 lines and exactly 200,000 bytes)

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers plain files, with only the discard folder's time stamp masked; a tree with a special file now prints no diff, which the doc says elsewhere.
**Legibility-target:** for-orchestrator-synthesis

`cmp` found the same bytes in all six 8,000-line cases and at exactly 200,000 bytes.

**Evidence:** `devcontainer-config/cc-isolated.sh:908-913`, `S/p2.log`

---

## Claim 22: "A failed `git diff`", before and after

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:46`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an injected failure of each diff and a real one (a 1,100 MB file).
**Legibility-target:** for-orchestrator-synthesis

The real failure ended main's function with 128. On the branch it returned 1 after git's own "fatal: unable to generate diff for M", with no question asked. Test rows `shown` and `count` fail one full diff each. The halfway note ("kept memory can show as deleted, and a discard brings it back") was reproduced.

**Evidence:** `devcontainer-config/cc-isolated.sh:909-914`, `S/big.log`, `S/p1.log` (E, F), `S/head.log`

---

## Claim 23: "Paths that could end the launcher, or hold it up, before the scan, all in the old code"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:63`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the truth of the listed rows and a search for missing ones; does not prove no other path exists.
**Legibility-target:** for-author

The listed rows are true. One path is missing: on main, Ctrl-C while `find` checks the tree ended the launcher in 130 with no scan. The branch fixes it through `|| odd=${odd:-$r/tree}` (`cc-isolated.sh:904`), and the pre-mortem mentions `find`, but the table's Ctrl-C row names only printing, the question and staging. Add it to that row.
In the new code I found no path that ends the launcher between session and scan beyond the two the table marks "no" (a closed stdout pipe: 141 and no scan on both versions; the launcher killed). A process that plants a FIFO after the check can still hold it up, as the table says. Not blocking.

**Evidence:** `docs/working/research-2026-12-29-memory-review-large-diff.md:63-76`, `S/p3.log` (`old find rc 130 scan False`, `head find rc 0 scan True`), `S/p4.log`

---

## Claim 24: "Every pipe in `cc-isolated.sh` was read" and the pipe table

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:82`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `|` pipe, `<(...)` and early-stopping reader in this file; does not cover the files it sources.
**Legibility-target:** for-orchestrator-synthesis

I listed all lines with `|` and matched each to a row: 109, 162, 163, 167, 204, 206, 283, 319, 394, 404, 498, 538, 610, 651, 652, 659, 714, 750, 755, 909 to 911, 1091 and 1101 (paraphrased — no quote available because the claim covers the whole file). The grep row is `diff "${olds[$i]}" "${news[$i]}" | grep '^[<>]' || true` (`:319`), which reads to the end. `grep -qvE` reads `"$m"`, a file (`:264`). `scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`cc-exit-scan.sh:1131`). No pipe is missing from the table.

**Evidence:** `devcontainer-config/cc-isolated.sh:109-1101`, `devcontainer-config/cc-exit-scan.sh:1130-1132`

---

## Claim 25: "`head` may read past its limit on a pipe; GNU's does not"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed GNU `head -c 200000` on one pipe; does not cover other versions of `head`.
**Legibility-target:** for-orchestrator-synthesis

Of 588,895 bytes, 388,895 were left for the next reader, exactly 200,000 fewer.

**Evidence:** `S/p5.log` ("head pipe")

---

## Claim 26: "(A `.gitattributes` written in that moment could change the headers of the diff's hunks, so the count could be off by a few bytes.)"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:113`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `.gitattributes` in the tree that is not staged, from three working directories.
**Legibility-target:** for-author

It happens only when the launcher is started from inside the memory folder. From any other directory, `git diff --cached` ignored the unstaged file: the header stayed `@@ -23,7 +23,7 @@`. From inside the tree it became `@@ -23,7 +23,7 @@ # Heading`. The doc overstates a harmless risk. Not blocking.

**Evidence:** `devcontainer-config/cc-isolated.sh:900`, `:910-911`, `S/p6.log`

---

## Claim 27: "With the refill moved in, 20 of 20 tries left the outside folder alone; before, the first try wrote to it"; "On main neither was possible"; the remaining chmod race "can only add the owner's own permissions"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers git's writes against my own live swapper; the `chmod` race was not won live, only its effect on a link was shown.
**Legibility-target:** for-orchestrator-synthesis

Output of my probe: "v1 tries 5 wrote outside 5", "head tries 20 wrote outside 0", "old tries 5 wrote outside 0". `chmod u+rwx` on a link to an outside folder of mode 500 made that folder 700, so the remaining race can still touch an outside file or folder, but only by adding owner permissions, as stated. Main refilled a new folder: `mkdir "$r/tree" && mgit "$r" read-tree HEAD && mgit "$r" checkout-index -a -f` (main's `memory_discard`, from the diff).

**Evidence:** `devcontainer-config/cc-isolated.sh:889-892`, `S/race.py`, `S/p5.log`

---

## Claim 28: "The kept copy looks as it did, except that a top-level folder without them gets the owner's read, write and search permission"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names, kinds and top-level modes; does not cover the mode of the mounted folder itself, which is also restored and is not part of the copy.
**Legibility-target:** for-orchestrator-synthesis

The copy held every entry, links and an empty folder included. A top-level folder of mode 555 was 755 in the copy.

**Evidence:** `devcontainer-config/cc-isolated.sh:889-890`, `S/p1.log` (A)

---

## Claim 29: "A running container keeps a folder that is moved away" / the host check's expected result

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:143`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the folder keeps its inode on the branch and not on main; does not establish what a container sees.
**Legibility-target:** for-orchestrator-synthesis

A bind-mount probe was blocked: "unshare: unshare failed: Operation not permitted", and there is no container runtime here. Test 5 pins the inode, and main fails it, which fits the claim. The doc already says the host check is owed. Not blocking.

**Evidence:** `test/cc-memory.bats:56-67`, `S/p5.log`, `S/old.log`

---

## Claim 30: "A `.gitattributes` file with `ident` can hide text from the review ... After that, a change inside `$Id: ... $` gives no question at all", and the tried `info/attributes` line

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ident` with and without the proposed line; does not test the line's other attributes. Main has the same gap.
**Legibility-target:** for-orchestrator-synthesis

The review showed `+a $Id$ b` for a file holding `$Id: HIDDEN evil $`. A second change inside the markers gave no output at all. With the proposed line in `git/info/attributes`, both changes were shown in full.

**Evidence:** `devcontainer-config/cc-isolated.sh:857-866`, `S/p2.log` ("ident", "ident fixed by info/attributes")

---

## Claim 31: "Memory can change after it was shown. A keep stages the tree again"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:146`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a file written after the diff and before the keep; the suggested fixes were not tried. Main has the same gap.
**Legibility-target:** for-orchestrator-synthesis

The keep runs `mgit "$r" add -f -A -- . && mgit "$r" commit -q ...` (`:926`). A file written after the diff was never shown and was committed.

**Evidence:** `devcontainer-config/cc-isolated.sh:914-928`, `S/p5.log` ("write after review, keep")

---

## Claim 32: "git cannot diff a single file over about 1 GB. The review then does not finish ... It did not finish before either."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:147`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 900 MB and 1,100 MB in exit mode; does not pin the exact limit, and the refusal before a session was shown with other failures.
**Legibility-target:** for-orchestrator-synthesis

The branch kept a 900 MB file and returned non-zero at 1,100 MB. Main ended in 141 and 128.

**Evidence:** `devcontainer-config/cc-isolated.sh:909-911`, `S/big.log`

---

## Claim 33: "The config hash covers the launcher itself, so the first launch after this release recreates it"; "The install probe ... exits before the review"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:144`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the launcher's logic, the hash half by reading and the probe half by running; assumes the release is installed and blessed, which `install.sh` does.
**Legibility-target:** for-orchestrator-synthesis

- `enforcement_files` has `echo "cc-isolated.sh"`, and `blessed_hash` hashes the manifest: `sha256sum < "$m" | cut -c1-16` (`:109`).
- `main` recreates on a mismatch: `if ! container_config_matches "${dc[@]}"; then` ... `devcontainer up --remove-existing-container "${dc[@]}"` (excerpt ends inside `main` — read).
- The `--probe-only` branch ends in `exit 0` before the review, and the run printed no review.

**Evidence:** `devcontainer-config/cc-isolated.sh:104-110`, `:144-169`, `:608-612`, `devcontainer-config/install.sh:622`, `S/p4.log`

---

## Claim 34: Test comments: "bats' `run` turns errexit off", "about 700 KB", "git add waits on the second, when a file beside it is staged", and the `launch` helper's description of `count` and `shown`

**Location:** `test/cc-memory.bats:211` (diff numbering)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four comments; the test names are covered by claims 13 to 15.
**Legibility-target:** for-orchestrator-synthesis

The 749,023 shown bytes include one `+` per line, so the file is about 709 KB. The FIFO comment matches the probe in claim 7. The mutants `count_ret` and `shown_ret` are each caught by test 21, so the two rows do separate the two runs.

**Evidence:** `test/cc-memory.bats:190-305`, `S/p1.log` (G), `S/mut.log`

---

## Claim 35: Commit messages: "Six cases that fail on the current launcher" (be9e3941), "grows by 3 lines" (1fe1614a), "184 code lines" (1fe6d8e3), "248 code lines" (70bc3ec8), "Two tests could not fail on what they name, because of `A && B` lines" (70bc3ec8)

**Location:** commit messages be9e3941, 1fe1614a, 1fe6d8e3, 70bc3ec8
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the counts and one of the "two tests"; the second, the discard test, was judged by reading its joined lines only.
**Legibility-target:** for-orchestrator-synthesis

Six tests fail at be9e3941. The size counts match: 14-11=3, 19+16+148+1=184, 24+22+198+4=248. With a notice that always prints, no test of 1fe6d8e3 failed, because of `[[ "$output" == *"xEND"* ]] && [[ "$output" != *"not shown"* ]]` (`test/cc-memory.bats` at 1fe6d8e3).

**Evidence:** `S/be.log`; the always-notice run printed no "not ok" line (tool output only)

---

## Claim 36: "the next release's install probe runs the launcher" (Live-verified trailer)

**Location:** commit message 1fe1614a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--probe-only` reaches; the later trailers are right.
**Legibility-target:** for-orchestrator-synthesis

The probe runs the launcher but exits before the changed review, so it verifies nothing about this fix. 1fe6d8e3 corrects it ("the install probe exits before the review"), and so does the research doc. Same for this commit's "Past that size the pipe ended in 141" (claim 20). No action needed.

**Evidence:** `devcontainer-config/cc-isolated.sh:1165`, `S/p4.log`

---

## Claims Requiring Attention

None blocks the merge. All of these texts were added or made stale by this branch.

### Incorrect
- None. No entry is due in the hallucination log, and no claim matched a logged pattern.

### Stale
- **Claim 1** (`devcontainer-config/cc-isolated.sh:834`): "Every session's changes are shown" is no longer true for a tree the review cannot vouch for; the contents are moved, not the tree.

### Mostly Accurate
- **Claim 7** (`devcontainer-config/cc-isolated.sh:903`): holds for new FIFOs only, and the wait needs a file beside the FIFO.
- **Claim 12** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:13`): growth is now 2 lines, and the tests are about 200 lines.
- **Claim 14** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): `mkdir`, the second `mv` alone, `rmdir` and the final `|| :` have no test.
- **Claim 15** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`): the test does not pin the non-recursive `chmod`.
- **Claim 18** (`docs/working/research-2026-12-29-memory-review-large-diff.md:10`): ten tests fail on main, not eight.
- **Claim 23** (`docs/working/research-2026-12-29-memory-review-large-diff.md:72`): add Ctrl-C during `find` (130 and no scan on main; fixed here).
- **Claim 26** (`docs/working/research-2026-12-29-memory-review-large-diff.md:113`): true only when launched from inside the memory folder.
- **Claim 36** (commit 1fe1614a): the install probe does not reach the review; already corrected later.

### Unverifiable
- **Claim 29** (`docs/working/research-2026-12-29-memory-review-large-diff.md:143`): needs the host check the doc already lists.

Gaps that main already has and the docs already file: `ident` (claim 30) and writes after the review (claim 31).

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report in the code-fact-check format covering the branch's checkable claims, with evidence for each verdict."
- **Answered:** all ten points of the brief. Point 1: claims 3, 6. Point 2: 3 to 5, 28. Point 3: 10. Point 4: 23. Point 5: 9, 21. Point 6: 24. Point 7: 6, 13 to 15, 18. Point 8: 30, 32, 33. Point 9: 12, 14 to 17. Point 10: 3, 7, 27, 31.
- **Out of scope:** the rubric and earlier reports (so I did not check whether its open rows still hold), code quality, and the sourced files. The worktree was not changed, and no probe process was left running.
- **Escalate:** nothing blocking. The host check for the mounted folder is still owed after the release.
