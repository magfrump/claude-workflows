Commit: 70bc3ec8

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-large-diff (branch fix/memory-review-large-diff)
**Scope:** `git diff main...HEAD`: launcher comments and messages, test names, the research, plan and pre-mortem docs, commit messages of main..HEAD. Reports and rubric of earlier passes were not read.
**Checked:** 2026-12-29 (the sandbox clock read 2026-12-30 01:12 to 01:23 UTC)
**Total claims checked:** 32 (31 numbered, claim 24 split in two)
**Summary:** 25 verified, 5 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

**Merge view:** nothing here should block the merge. No claim about the fix itself is wrong. The six claims that need attention are one comment and five doc sentences that say slightly too much or are out of date. One (24b) needs the host check that the branch already files.

**Provenance for every `executed` claim.** Everything ran in `S` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/fc3-r1`, on `git archive` copies: `S/t-main`, `S/t-HEAD`, `S/t-1fe6d8e3`, `S/t-be9e3941`; `S/old` is HEAD's tests with main's launcher. main is 959e6d5b. Tools: GNU find 4.9.0, coreutils mv 9.1, git 2.39.5, uid 1000.

| Run | Command (cwd) | Exit | Start (UTC) | Output |
|---|---|---|---|---|
| R1 | `bats test/cc-memory.bats` (`S/old`, `S/t-HEAD`, `S/t-be9e3941`) | 1, 0, 1 | 01:12:53 | `S/old.log`, `S/new.log`, `S/be9.log` |
| R2 | `python3 mut.py`: 25 changed launchers, each against the test file (`S`) | 0 | 01:14:41 | `S/mut.log`, `S/mut/*/out.log` |
| R3 | `bash probe.sh <launcher>`: shapes, failed moves, ident (`S`) | 0 | 01:16:54 | `S/probe-new.log`, `S/probe-old.log` |
| R4 | `python3 probe2.py`: Ctrl-C, full disk, closed reader, FIFO, sizes (`S`) | 0 | 01:17:57 | `S/probe2.log` |
| R5 | `bash big.sh <old> <new>`: 900 and 1,100 MB files (`S`) | 0 | 01:19:30 | `S/big.log` |
| R6 | `bash probe3.sh`: result table, refusal advice, swap race (`S`) | 0 | 01:21:48 | `S/probe3.log` |
| R7 | `bash cr.sh`: chmod race (`S/c`) | 0 | 01:22:27 | `S/chmodrace.log` |

The last section of `probe3.log` (chmod race, mode 500) is void: the probe's own reset may have caused it. R7 replaces it. No probe is still running, and the worktree is clean.

---

## Claim 1: "Every session's changes are shown to the human and kept (committed) or discarded (the whole tree moved aside, nothing deleted) before the next session loads them."

**Location:** `devcontainer-config/cc-isolated.sh:834-836`
**Type:** Staleness / Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what is printed for a tree with a symlink, special file, `.git` or unlistable folder; does not dispute that such a tree is discarded and kept aside.
**Legibility-target:** for-author

For those trees the review now returns before any diff: `[ -z "$odd" ] || { echo "memory: the tree holds a symlink, special file, .git or unlistable folder (…)…"; memory_discard "$r"; return; }` (`cc-isolated.sh:905`, message shortened; excerpt ends :905; enclosing memory_review() continues to its end — read). R3 shows only that line and the discard line. On main the diff was printed first. "The whole tree moved aside" is now "its contents moved aside". Precise version: "shown to the human, or discarded unshown if the tree cannot be vouched for".
**This branch introduces it. Does not block.**

**Evidence:** `devcontainer-config/cc-isolated.sh:834-836`, `devcontainer-config/cc-isolated.sh:905`, `S/probe-new.log`

---

## Claim 2: "anything but regular files and folders that can be listed makes "keep" impossible; the tree is discarded."

**Location:** `devcontainer-config/cc-isolated.sh:846-849`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers symlink, dangling link, FIFO, embedded and top-level `.git`, and mode-000 folders (including the tree itself) at rest; does not cover something planted after the check.
**Legibility-target:** for-orchestrator-synthesis

The check is `find … \( -name .git -o \( ! -type f ! -type d \) \) -print -quit 2>/dev/null)" || odd=${odd:-$r/tree}` (`cc-isolated.sh:904`; excerpt ends :904; memory_review() continues — read). With answer `k`, every shape was discarded with status 0 (R3). Removing the `|| odd=` fallback fails test 19 (R2).

**Evidence:** `devcontainer-config/cc-isolated.sh:904-905`, `S/probe-new.log`, `S/mut.log`

---

## Claim 3: "Move ROOT/tree's contents aside and refill it from HEAD. … so the folder stays, and git writes beside it: a link swapped in there could lead git outside."

**Location:** `devcontainer-config/cc-isolated.sh:885-886`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where git writes and that kept content returns; does not cover the `chmod` step (claim 19), nor empty folders and exact file modes, which git does not store.
**Legibility-target:** for-orchestrator-synthesis

git's only worktree write is `mgit "$r" checkout-index -a --prefix="$dest.new/"` (`cc-isolated.sh:891`; excerpt ends inside memory_discard(), rest read). `mv` then moves the result in.
- The moved set included dot files, `-dash`, a name with a space and newline, 555 and 000 folders, links, a FIFO, an embedded and a top-level `.git`, and an empty folder. All moved. The refill matched the kept tree exactly, nested files and the executable bit included.
- An empty tree with an empty HEAD gives status 0.
- Mutants: refilling in place fails test 6; moving the whole folder fails test 5.

**Evidence:** `devcontainer-config/cc-isolated.sh:887-894`, `S/probe-new.log`, `S/mut.log`

---

## Claim 4: "moving a folder needs write access to it"

**Location:** `devcontainer-config/cc-isolated.sh:889`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers non-root on Linux for the tree and its top-level folders; does not say nested folders need it (they do not, and they are left alone).
**Legibility-target:** for-author

Replacing `-exec chmod u+rwx {} \;` with a no-op fails tests 5 and 19 (R2). A nested mode-000 folder moved unchanged (R3).

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `S/mut.log`, `S/probe-new.log`

---

## Claim 5: "memory: the discard did not finish; anything it moved is in $dest"

**Location:** `devcontainer-config/cc-isolated.sh:892`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the moved-aside session files; does not tell the reader that a refill which was not moved in stays in `$dest.new`.
**Legibility-target:** for-author

- First `mv` fails: the files stay in `tree`, `$dest` and `$dest.new` are empty, status 1.
- Second `mv` fails: the session's files are in `$dest`, the kept files are in `$dest.new`, `tree` is empty, status 1. The next review shows the kept memory as deleted, and a discard brings it back (R3). The research doc (line 47) says this too.

Leftover `.new` folders are never removed. They hold only copies of HEAD.

**Evidence:** `devcontainer-config/cc-isolated.sh:890-892`, `S/probe-new.log`

---

## Claim 6: "Non-zero: not finished. main calls it with `||`, which turns errexit off in here, so a failed step must return."

**Location:** `devcontainer-config/cc-isolated.sh:897-898`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every step now in the function; does not mean that zero always means "reviewed" (a missing store and exit mode without a terminal also return 0).
**Legibility-target:** for-orchestrator-synthesis

Each return was changed to carry on, one at a time (R2):

| Changed step | Test that fails |
|---|---|
| `--stat` | 21 |
| byte count | 21 |
| shown diff | 21 |
| `read-tree` | 21 |
| `memory_discard`'s `return 1` | 7 |
| bare `return` after "cannot vouch" | 7 |
| bare `return` after a failed `add` | 21 |

Two `mgit "$r" read-tree HEAD; memory_discard "$r"` sequences ignore the first status (`cc-isolated.sh:906` and the commit-failure branch). `memory_discard` runs `read-tree` again and checks it.

**Evidence:** `devcontainer-config/cc-isolated.sh:899-914`, `S/mut.log`

---

## Claim 7: "git shows no FIFO or device as a change, and waits forever on a FIFO named .gitattributes."

**Location:** `devcontainer-config/cc-isolated.sh:903`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a FIFO at rest, with a file beside it to stage; devices were not created (needs root), and "forever" was observed as a 10 s and a 20 s timeout.
**Legibility-target:** for-orchestrator-synthesis

Main's launcher ended in 124 under `timeout`; HEAD ended in 0 (R4, and test 15 in R1). In the old run with `pipe.md`, the diff listed only `sub/a.md`. Putting the check after `git add` fails test 15 (R2). A live process can still plant one after the check, as the docs say.

**Evidence:** `devcontainer-config/cc-isolated.sh:903-906`, `S/old.log`, `S/probe2.log`, `S/mut.log`

---

## Claim 8: "cat: an unread pipe ends in 141" and "the last $((total - max)) of its $total bytes are not shown above"

**Location:** `devcontainer-config/cc-isolated.sh:911-913`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the notice for an index that does not change between the two diffs; `$total` counts the text after `cat -v`, not file bytes.
**Legibility-target:** for-orchestrator-synthesis

At 200,000 bytes there is no notice (8 of 8 runs). At 200,001 there is one (8 of 8), and test 18 pins "the last 1 of its 200001 bytes". Limits of 199,999 and 200,001 both fail that test. Without the `cat`, tests 17 and 20 fail (R2, R4).

**Evidence:** `devcontainer-config/cc-isolated.sh:910-913`, `S/probe2.log`, `S/mut.log`

---

## Claim 9: "To start with an empty memory, move … aside, then recreate the container, which still has it mounted: cc-isolated --probe-only … && cc-isolated …"

**Location:** `devcontainer-config/cc-isolated.sh:1165`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the real `main` with a stubbed `devcontainer`: new store, exported mount source, recreate flag, exit 0, then a session; does not establish that docker mounts the new folder, or that the live probe passes.
**Legibility-target:** for-orchestrator-synthesis

The order in `main` is `memory_prepare "$pid" ||…`, then for a probe `devcontainer up --remove-existing-container "${dc[@]}"`. The mount is `"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer.json:83`). After the store was moved aside, `--probe-only` made a new `git` and an empty `tree`, passed the recreate flag and ended in 0. The following launch reached the session and the scan (R6).

**Evidence:** `devcontainer-config/cc-isolated.sh:1165`, `devcontainer-config/devcontainer.json:83`, `S/probe3.log`

---

## Claim 10: "memory: the review did not finish; the next launch reviews what is then in the folder."

**Location:** `devcontainer-config/cc-isolated.sh:1171`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failing steps, Ctrl-C while printing, and a full disk; does not cover a closed output pipe or a killed launcher.
**Legibility-target:** for-orchestrator-synthesis

The scan ran in each case (R1 test 21, R4). Removing the whole `||` part fails test 21. Removing only the last `|| :` fails no test. The research doc credits probes for that, not a test, and R4 confirms it: with stdout and stderr on `/dev/full`, main's launcher ended in 1 with no scan, and HEAD ran the scan for all three answers.

**Evidence:** `devcontainer-config/cc-isolated.sh:1171-1174`, `S/probe2.log`, `S/mut.log`

---

## Claim 11: the names of the tests that the branch adds or changes

**Location:** `test/cc-memory.bats:56-310`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Each new or changed test (5, 6, 7, 15, 17 to 22) fails under at least one launcher that breaks what it names; does not establish that a real container sees the emptied folder, which test 5's name also says.
**Legibility-target:** for-orchestrator-synthesis

| Test | Broken by |
|---|---|
| 5 | moving the whole folder; skipping dot files; no `chmod` |
| 6 | refill in place; dot files skipped in either move; no `rmdir` |
| 7 | `return 1` or the message removed; `read-tree` removed |
| 15 | check moved after `git add` |
| 17 | no drain |
| 18 | limit off by one either way; no notice |
| 19 | no fallback for `find`; no `chmod` |
| 20 | no drain; no notice |
| 21 | any ignored step; no `\|\|` in `main` |
| 22 | `exit 1` removed at the start call |

Two of the 25 changes survive: a recursive `chmod` (claim 27) and the last `|| :` (claim 10). All 22 tests pass on HEAD.

**Evidence:** `test/cc-memory.bats:56-310`, `S/mut.log`, `S/new.log`

---

## Claim 12: "The tests "a long change", … the three "launch:" tests and the two "discard:" tests on the mounted folder and on a failed discard fail there and pass after the fix."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:10`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** All eight tests named do fail on main's launcher and pass on HEAD; the list leaves out two more that also fail.
**Legibility-target:** for-author

Ten tests fail on main's launcher: 5, 6, 7, 15, 17 to 22 (R1). Not listed: "discard: kept memory comes back whole, and git does not write in the mounted folder" and "a FIFO makes keep impossible and does not hang the review". Precise version: name all ten.
**This branch introduces it. Does not block.**

**Evidence:** `S/old.log`, `S/new.log`

---

## Claim 13: the before/after table, and "40,000 lines (749,023 bytes as shown)"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:12-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 12 rows on both launchers, one run each; "no message" means no launcher message, since the diff text itself was printed.
**Legibility-target:** for-orchestrator-synthesis

All 24 runs matched the table (R6). The new notice says "the last 549023 of its 749023 bytes" (R3).

**Evidence:** `S/probe3.log`, `S/probe-new.log`

---

## Claim 14: "Just past the limit the old result varied: a file of about 200 to 220 KB ended in 141 on some runs and in 0 on others, and on those the text was cut with no notice"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated range; does not mean the variation stops at 220 KB, since it depends on timing.
**Legibility-target:** for-author

With 8 runs per size, main's launcher ended in 141 on 2 runs at 201,000 bytes, 3 at 210,000, 3 at 220,053 and 5 at 260,453. The rest ended in 0 with no notice. At 200,001 all 8 ended in 0, cut without notice (R4).

**Evidence:** `S/probe2.log`

---

## Claim 15: "A change under the limit prints what it printed before. … compared byte for byte, at 8,000 lines and at exactly 200,000 bytes"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ordinary files in exit mode; does not cover trees with a symlink or special file, whose output changed on purpose (line 120 of the same doc says so).
**Legibility-target:** for-orchestrator-synthesis

Old and new output were identical at both sizes (R3 with `cmp`; R4, "200000-byte output same: True").

**Evidence:** `S/new-out.8000`, `S/old-out.8000`, `S/lim-old`, `S/lim-new`

---

## Claim 16: a failed `git diff`, before and after; "does not hide git's status: `pipefail` is still on"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:44-48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a diff that fails by stub (tests 21 and 22) and one that really fails (1,100 MB file).
**Legibility-target:** for-orchestrator-synthesis

The real failure printed `fatal: unable to generate diff for big`. Main's launcher ended in 128 and HEAD's review returned 1, with no question asked (R5). `set -euo pipefail` stands at `cc-isolated.sh:83`. The row `shown` fails only the second diff, through the harness's `counted` marker file.

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `test/cc-memory.bats:276-310`, `S/big.log`, `S/mut.log`

---

## Claim 17: "Paths that could end the launcher, or hold it up, before the scan, all in the old code"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:61-76`
**Type:** Error-handling / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Every row is right, and no failing step in the new code ends the launcher before the scan; the table is not complete for "hold it up".
**Legibility-target:** for-author

- Rows confirmed by running: long change, failed diffs, `read-tree`, the three discard rows, unlistable folder, Ctrl-C at all three moments, full disk, FIFO, closed reader (status -13 on both launchers).
- The killed-launcher row was read, not run.
- Missing: a very large file. A 1,100 MB sparse file held HEAD's review for 14 s, and 900 MB for 33 s, since it is diffed twice (R5). A session can make a sparse file of any size at almost no disk cost. At that rate 1 TB would take hours in `git add` alone (extrapolated, not run). Ctrl-C during staging gets out of it: the tree is discarded and the scan runs (R4).

**Main already has this path; only the omission in the table is the branch's. Does not block.**

**Evidence:** `devcontainer-config/cc-isolated.sh:1167-1174`, `S/probe2.log`, `S/big.log`

---

## Claim 18: the pipe table; "Every pipe in `cc-isolated.sh` was read."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:80-92`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every pipe and process substitution in this file; does not cover the scripts it sources or calls.
**Legibility-target:** for-orchestrator-synthesis

A search for pipes found readers `cut`, `sha256sum`, `sort`, `tr`, `sed`, `grep '^[<>]'`, `cat -v`, `wc -c`, `scan_vis`, and the `head`/`cat` group; all are in the table (paraphrased — no quote available because the claim covers about 25 separate lines). `scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`cc-exit-scan.sh:1131`). `grep -qvE … "$m"` reads a file (`cc-isolated.sh:264`). `grep '^[<>]' || true` is at `:319`.

**Evidence:** `devcontainer-config/cc-isolated.sh:109`, `:162-167`, `:204-206`, `:264`, `:283`, `:319`, `:368`, `:394`, `:404`, `:498`, `:538`, `:610`, `:651-659`, `:714`, `:750-755`, `:909-911`, `:1091`, `:1101`, `devcontainer-config/cc-exit-scan.sh:1130-1132`

---

## Claim 19: "The kept copy looks as it did, except that a top-level folder without them gets the owner's read, write and search permission." and "What is left of the `chmod` race can only add the owner's own permissions to a file the owner has."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:118-119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers type, mode, size and link target of the kept copy, and the effect of the race on a file outside; the mounted folder itself can also get these permissions.
**Legibility-target:** for-orchestrator-synthesis

The copy differed only in one top-level folder, 000 to 700 (R3). The race is real: a process that swaps a non-writable folder for a link got an outside file changed from 0400 to 0700 in 11 of 40 tries, using the launcher's own `find … -exec chmod` line (R7). That matches the sentence: contents are untouched and only `u+rwx` is added.
**Main has no `chmod`, so the branch introduces this small remainder; the doc admits it. Does not block.**

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `S/probe-new.log`, `S/chmodrace.log`

---

## Claim 20: "With the refill moved in, 20 of 20 tries left the outside folder alone; before, the first try wrote to it."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the before/after difference with my own swapping process on the host; the author's exact "first try" count cannot be checked, and no container was involved.
**Legibility-target:** for-orchestrator-synthesis

With 300 files in the swapped folder, 1fe6d8e3 wrote outside in 4 of 20 tries and HEAD in 0 of 20 (R6). When the link is already there, HEAD's `mv` refuses ("cannot overwrite non-directory") and the discard reports that it did not finish.

**Evidence:** `devcontainer-config/cc-isolated.sh:890-892`, `S/probe3.log`, `S/race.log`

---

## Claim 21: the `ident` gap and "A likely fix, tried by the second pass: … `* -ident -text -eol -working-tree-encoding -filter`"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ident` hiding text in new and changed files, and the line showing it; does not establish the line's effect on `text`, `eol`, encoding or filters.
**Legibility-target:** for-orchestrator-synthesis

The diff showed `+hello $Id$` while the file kept `$Id: SECRET INSTRUCTION $` after "kept". A later change inside `$Id: … $` gave no question. With the line in `git/info/attributes`, the full text was shown (R3). **Main already has it.**

**Evidence:** `S/probe-new.log`

---

## Claim 22: "The config hash covers the launcher itself, so the first launch after this release recreates it."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:144`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hash input and the recreate branch, once the new config is blessed; a live rebuild was not run.
**Legibility-target:** for-orchestrator-synthesis

`enforcement_files()` has `echo "cc-isolated.sh"`. `container_config_matches` compares `[ "$have" = "$CC_CONFIG_HASH" ]` (`cc-isolated.sh:611`). On a mismatch `main` runs `devcontainer up --remove-existing-container "${dc[@]}"`.

**Evidence:** `devcontainer-config/cc-isolated.sh:145-169`, `devcontainer-config/cc-isolated.sh:608-612`

---

## Claim 23: "git cannot diff a single file over about 1 GB. The review then does not finish: the launch refuses and says what to do. It did not finish before either."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sparse files of 900 MB (finishes) and 1,100 MB (does not) with git 2.39.5; the exact threshold was not measured.
**Legibility-target:** for-orchestrator-synthesis

At 1,100 MB HEAD returned 1 and main 128. At 900 MB HEAD returned 0 with the notice and main 141 (R5). The refusal itself is test 22.

**Evidence:** `S/big.log`, `S/new.log`

---

## Claim 24a: "The install probe does not reach this code: it exits before the review."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:143`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--probe-only` path of `main`; it does run `memory_prepare`.
**Legibility-target:** for-orchestrator-synthesis

The probe branch ends in `finish_probe "$ws" "${dc[@]}"` and `exit 0`, above the first `memory_review` call. The stubbed run printed no review (R6). The trailer of 1fe1614a ("the next release's install probe runs the launcher") is literally true but gives no evidence for this function; 1fe6d8e3 corrects it.

**Evidence:** `devcontainer-config/cc-isolated.sh:1165`, `S/probe3.log`

---

## Claim 24b: "On the host, after the release: … list `/claude-memory` in the container. It should show the last kept state, and a file made in `/claude-memory` afterwards should show up in the store's `tree` folder"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:143`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The folder keeps its inode (test 5), which is what a bind mount follows; the view from inside a container is not established.
**Legibility-target:** for-orchestrator-synthesis

Blocker: this sandbox has no container runtime. The branch says so in the doc and its trailers. **Does not block; keep the host check filed.**

**Evidence:** `test/cc-memory.bats:56-67`, `docs/working/research-2026-12-29-memory-review-large-diff.md:143`

---

## Claim 25: "about 20 lines changed, 3 lines of growth"

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:14`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers line counts at HEAD; the brief's cap of about three lines holds.
**Legibility-target:** for-author

The launcher is 1,184 lines on main, 1,187 at 1fe1614a and 1fe6d8e3, and 1,186 at HEAD: 24 added, 22 removed, growth of 2. The plan's "~150 lines" for the tests is now 198 added.
**This branch introduces it. Does not block.** Command: `wc -l` and `git diff --numstat main...HEAD`, run in the worktree and `S`, exit 0, 01:12 and 01:22 UTC. Those counts went to the console only, so rerun the command to check them.

**Evidence:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`, `S/t-main/devcontainer-config/cc-isolated.sh`, `S/t-HEAD/devcontainer-config/cc-isolated.sh`

---

## Claim 26: "the call in `main` handles every status; a test for each step, those inside the discard too"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The handling is complete; the test coverage is "most steps", not "each".
**Legibility-target:** for-author

Test 7 loops over `for step in mv read-tree checkout-index`, and its stub fails the first `mv`. No test fails `mkdir`, the second `mv` (refill moved in) or `rmdir`. All share one `|| { …; return 1; }`. My probe of the second `mv` returned 1 with the right message (R3).
**This branch introduces it. Does not block.**

**Evidence:** `test/cc-memory.bats:86-106`, `devcontainer-config/cc-isolated.sh:890-892`, `S/probe-new.log`

---

## Claim 27: "Host-side writes in a folder a running container can change: … Yes … git writes beside the folder and the result is moved in, and the `chmod` is no longer recursive; test, and a probe with a live process"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True for git's writes; for `chmod` the gap is narrowed, not closed, and no test covers it.
**Legibility-target:** for-author

A swapped link still leads the `chmod` to an outside file (11 of 40 tries, claim 19), and a launcher with `chmod -R` passes all 22 tests (R2). The research doc states the remainder; this row says a plain "Yes". Precise version: "Yes for git (test and probe); for `chmod` only the owner's own permissions can still be added to an outside file; no test".
**This branch introduces both the remainder and the wording. Does not block.**

**Evidence:** `devcontainer-config/cc-isolated.sh:889`, `S/chmodrace.log`, `S/mut.log`

---

## Claim 28: the Ctrl-C row

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Ctrl-C after a session while printing, staging, checking and at the question; does not cover it before a session, where no trap is set yet.
**Legibility-target:** for-orchestrator-synthesis

- Printing: main ended in 130 with no scan; HEAD said the review did not finish and ran the scan.
- Staging, and `find` (HEAD only): discarded without a question, kept aside, scan ran.
- Question, on a pty: nothing happened until Enter; then discard and scan (R4, R6).

**Evidence:** `devcontainer-config/cc-isolated.sh:1167-1174`, `S/probe2.log`, `S/probe3.log`

---

## Claim 29: commit messages: "Six cases that fail on the current launcher", "The file grows by 3 lines", "Size: 184 code lines", "Size: 248 code lines", "Two tests could not fail on what they name"

**Location:** commits be9e3941, 1fe1614a, 1fe6d8e3, 70bc3ec8
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and that `A && B` lines were split; which two tests were meant is not named, and I did not re-run the old versions of them.
**Legibility-target:** for-orchestrator-synthesis

be9e3941 has exactly six failing tests, 14 to 19 (R1). The launcher grew from 1,184 to 1,187 lines at 1fe1614a. Lines added plus removed against main: 167 + 17 = 184, and 222 + 26 = 248. The diff from 1fe6d8e3 splits the joined conditions in tests 5, 15, 17, 18, 19 and 22.

**Evidence:** `S/be9.log`, `test/cc-memory.bats:56-67`

---

## Claim 30: references to FP-009, FP-129, FP-175, FP-182, S8, and "The usage guide … does not describe the memory review"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:125-133`, `:148`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the entries exist and describe the stated mechanisms; their linked commits were not opened.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:152`, `:272`, `:318` and `:325` match. S8 reads "no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)" (`docs/constraints.md:29`). The guide's only line on memory is `:221`, on credentials and memory persisting.

**Evidence:** `docs/failure-patterns.md:152`, `docs/failure-patterns.md:318`, `docs/constraints.md:29`, `guides/cc-isolated-usage.md:221`

---

## Claim 31: "`head` may read past its limit on a pipe; GNU's does not"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers coreutils 9.1 on one pipe; other `head` programs were not tried.
**Legibility-target:** for-author

Of 1,288,895 bytes, `head -c 200000` left exactly 1,088,895 for the next reader (R6).

**Evidence:** `S/probe3.log`

---

## Claims Requiring Attention

None blocks the merge.

### Incorrect
- None.

### Stale
- **Claim 1** (`devcontainer-config/cc-isolated.sh:834-836`): changes in a tree with a symlink, special file, `.git` or unlistable folder are now discarded without being shown. Introduced by this branch.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-29-memory-review-large-diff.md:10`): ten tests fail on the old launcher; the list names eight.
- **Claim 17** (`docs/working/research-2026-12-29-memory-review-large-diff.md:63-76`): add a row for a very large file that holds up the review. The path is on main too.
- **Claim 25** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:14`): growth is now 2 lines, and the tests are about 200 lines.
- **Claim 26** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): no test fails `mkdir`, the second `mv` or `rmdir` in the discard.
- **Claim 27** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:19`): the `chmod` can still reach an outside file through a swapped link, adding only the owner's permissions, and no test pins that it is not recursive.

### Unverifiable
- **Claim 24b** (`docs/working/research-2026-12-29-memory-review-large-diff.md:143`): needs the host check with a real container.

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report in the code-fact-check format covering the branch's checkable claims, with evidence for each verdict."
- **Answered:** all ten points of the brief.

| Brief point | Claims |
|---|---|
| 1 | 3, 6 |
| 2 | 3, 4, 5, 19 |
| 3 | 9 |
| 4 | 10, 17 |
| 5 | 8, 15 |
| 6 | 18 |
| 7 | 6, 11, 12 |
| 8 | 21 to 24 |
| 9 | 25 to 28 |
| 10 | 7, 19, 20, 27 |

- **Out of scope:** the reports and rubric of earlier passes, including whether the rubric's open rows still hold; code quality; whether the design is right. Some pre-mortem rows (imitated launcher lines, memory changing during the review) were read and not given a verdict of their own.
- **Escalate:** nothing blocking. Still owed: the host check in claim 24b.
