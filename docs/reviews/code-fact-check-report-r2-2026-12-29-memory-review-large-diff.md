Commit: 7794c8f7

# Code Fact-Check Report

**Repository:** /workspace (worktree wt-2026-12-29-memory-review-large-diff, branch fix/memory-review-large-diff)
**Scope:** git diff main...HEAD (merge base 959e6d5b): comments, messages and test names in the launcher and `test/cc-memory.bats`, the three docs/working documents, commit messages of main..HEAD. The first pass's fact-check report was not read; the rubric was opened only for its rows A9 to A11 and C1 to C7.
**Checked:** 2026-12-29 (runs at 2026-12-30T00:38Z to 00:43Z)
**Total claims checked:** 38
**Summary:** 27 verified, 10 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches a logged entry in `docs/reviews/hallucination-patterns.md`, and there is no fabrication to add.

**Path shorthand:** `L` = `devcontainer-config/cc-isolated.sh`. `R-doc`, `P-doc` and `M-doc` = `docs/working/research-`, `plan-` and `pre-mortem-2026-12-29-memory-review-large-diff.md`. "Old" is `git archive main` (its launcher is identical to 959e6d5b's), "new" is `git archive HEAD`.

**Provenance of executed claims.** cwd is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/fc2-r2` unless stated. Outputs are under its `logs/`.

| Run | Command | Exit | UTC start | Output |
|---|---|---|---|---|
| E1 | `timeout 300 bats test/cc-memory.bats` in `new/` | 0 | 00:38:33 | `logs/new.txt` |
| E2 | the same in `oldmix/` (old launcher, HEAD's tests) | 1 (expected) | 00:38:33 | `logs/old.txt` |
| E3 | the same in `old6/` (old launcher, be9e3941's tests) | 1 (expected) | 00:38:33 | `logs/old6.txt` |
| E4 | `python3 mutate.py` (14 one-line mutants, each against the full bats file) | not recorded; all 14 rows printed | about 00:39 | `logs/mutate.txt`, `logs/mut-*.txt` |
| E5 | `bash probe1.sh` (old/new table, boundary, discard kinds, partial failure, ident) | 0 | about 00:39 | `logs/probe1.txt` |
| E6 | `python3 probe2.py` (real `main` with container steps stubbed: pty Ctrl-C, refusal and advice) | 0 | 00:40:23 | `logs/probe2.txt` |
| E7 | `bash probe3.sh` (900 MB and 1,100 MB files) | 0 | 00:40:23 | `logs/probe3.txt` |
| E8 | `bash probe4.sh` (attributes, `head`, user-namespace mount) | 0 | 00:41:52 | `logs/probe4.txt` |
| E9 | `bash probe5.sh` (stdout/stderr broken once the session has ended) | 0 | 00:42:04 | `logs/probe5.txt` |

Two of my own probes failed and count for nothing:
- E6's "outputs that cannot be written" section died before the review. E9 replaces it.
- E8's first section had a broken `sed`. E9 replaces it.

---

## Claim 1: "Move ROOT/tree's contents aside and refill it from HEAD; a running container has the folder itself mounted."

**Location:** `devcontainer-config/cc-isolated.sh:885`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the folder keeps its inode, that every entry kind tried is moved, and that HEAD is restored; does not establish what a real container sees (Claim 26).
**Legibility-target:** for-orchestrator-synthesis

`find "$r/tree" -mindepth 1 -maxdepth 1 -exec mv -t "$dest" -- {} +` (`L:889`), then `read-tree HEAD` and `checkout-index -a -f` (`L:889-890`).

One discard (E5, section D) moved all of these and left `left in tree: []`:
- a dot file, a dot folder, a name starting with `-`, a name with a space and a newline
- a FIFO, a live and a dangling symlink, an embedded `.git`
- a mode-000 file, a mode-000 folder, nested mode-555 folders, and a mode-555 root

The live symlink's target, `/etc/passwd`, kept mode 644. An empty tree also works: the deleted `a.md` came back. Test 5 checks the inode and passes (E1).

**Evidence:** `devcontainer-config/cc-isolated.sh:886-892`, `test/cc-memory.bats:56-64`, `logs/probe1.txt`, `logs/new.txt`

---

## Claim 2: "moving a folder needs write access to it"

**Location:** `devcontainer-config/cc-isolated.sh:888`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers folders the launching user owns; does not establish the result for entries owned by another uid, where `chmod` fails silently and `mv` may too.
**Legibility-target:** for-author

Replacing `chmod -R u+rwX "$r/tree" 2>/dev/null || :` (`L:888`) with `:` makes tests 5 and 18 fail (E4, mutant `chmod`).

**Evidence:** `devcontainer-config/cc-isolated.sh:888`, `logs/mutate.txt`

---

## Claim 3: "memory: the discard did not finish; what it moved is in $dest"

**Location:** `devcontainer-config/cc-isolated.sh:890`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a failed `mkdir`, one failed `mv` out of several, and a failed `checkout-index`; does not establish a failure inside a cross-device move.
**Legibility-target:** for-author

- **One entry's move fails:** the others are still moved, HEAD is not restored, and the message is right. E5, section E: `status 1; tree: b.md ; dest: a.md base.md c.md`. A later discard then restored the kept state (`tree: base.md`).
- **`mkdir -p "$dest"` fails:** nothing moves, and the message names a path that does not exist. `mkdir`'s own error is printed just before it.

Precise version: "anything it moved is in $dest".

**Evidence:** `devcontainer-config/cc-isolated.sh:889-890`, `logs/probe1.txt`

---

## Claim 4: "Non-zero: not finished."

**Location:** `devcontainer-config/cc-isolated.sh:895`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the failures of `--stat`, either full diff, `read-tree`, commit plus discard, add plus discard, and discard; does not establish the converse, since zero also covers "could not stage, discarded" and "commit failed, discarded".
**Legibility-target:** for-orchestrator-synthesis

Test 20 drives eight failure rows through the real `main`. Each prints "the review did not finish" (E1). The recovery branches end in the discard's own status: `memory_discard "$r"; return; }` (`L:903`) and `read-tree HEAD; memory_discard "$r"` (`L:930`).

**Evidence:** `devcontainer-config/cc-isolated.sh:897-934`, `test/cc-memory.bats:251-261`, `logs/new.txt`

---

## Claim 5: "main calls it with `||`, which turns errexit off in here, so a failed step must return."

**Location:** `devcontainer-config/cc-isolated.sh:896`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the errexit mechanism and all four `|| return 1` in `memory_review`; does not establish that `L:914`'s bare `return`, or the read-tree and move links in `memory_discard`, are pinned by a test.
**Legibility-target:** for-orchestrator-synthesis

Both calls use `||` (`L:1166`, `L:1172`). Mutation results (E4):

| Mutant | Test that fails |
|---|---|
| `--stat`: `\|\| return 1` to `\|\| true` (`L:906`) | 20, row `--stat` |
| `total=` (`L:907`) | 20, row `count` |
| shown diff (`L:908`) | 20, row `shown` |
| `read-tree` (`L:911`) | 20, row `read-tree` |
| `return 1` in `memory_discard` (`L:890`) | 6 |
| `\|\| odd=…` to `\|\| true` (`L:902`) | 18 |
| `return` to `return 0` after a failed add (`L:903`) | 20, row `add discard` |
| `return` to `return 0` in the odd-tree branch (`L:914`) | **none** |
| `read-tree` failure ignored in the discard (`L:889`) | **none** |
| `find … mv` failure ignored in the discard (`L:889`) | **none** |
| final `\|\| :` in `main` removed (`L:1172`) | **none** |
| `\|\|` in `main` removed (`L:1172`) | 20 |
| `cat >/dev/null` drain removed (`L:908`) | 16, 19 |

**Evidence:** `devcontainer-config/cc-isolated.sh:886-934`, `logs/mutate.txt`

---

## Claim 6: "cat: an unread pipe ends in 141"

**Location:** `devcontainer-config/cc-isolated.sh:908`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changes well past the limit; does not establish that every cut ends in 141 (Claim 17 covers just past the limit).
**Legibility-target:** for-author

Without the drain, tests 16 and 19 fail (E4). The old launcher ended in 141 in all six 40,000-line cases (E5, section A).

**Evidence:** `devcontainer-config/cc-isolated.sh:908`, `logs/mutate.txt`, `logs/probe1.txt`

---

## Claim 7: "this change is too long to show in full: the last $((total - max)) of its $total bytes are not shown above."

**Location:** `devcontainer-config/cc-isolated.sh:910`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 200,000 bytes (no notice), 200,001 bytes ("the last 1 of its 200001") and 749,023 bytes ("the last 549023"); bytes are counted after `cat -v`, and it does not establish the count when the tree's attributes change between the two diffs (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

At exactly 200,000 bytes old and new output are byte-identical. At 200,001 only the new launcher prints the notice (E5, section B). Test 17 passes (E1).

**Evidence:** `devcontainer-config/cc-isolated.sh:907-910`, `test/cc-memory.bats:177-189`, `logs/probe1.txt`

---

## Claim 8: "the tree holds a symlink, special file, .git or unlistable folder (…), which review cannot vouch for."

**Location:** `devcontainer-config/cc-isolated.sh:913`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four shapes and the discard that follows; does not establish the cause whenever `find` fails without printing a path.
**Legibility-target:** for-author

`|| odd=${odd:-$r/tree}` (`L:902`) treats **any** non-zero `find` as an unlistable folder and names only `tree`. In a pty, Ctrl-C while `find` ran after a session gave this message and a discard for an ordinary three-line memory, with no question asked (E6; `find` was slowed with a 3 s sleep to hit the moment). The kept copy survives. The missing folder name is rubric row C1.

**Evidence:** `devcontainer-config/cc-isolated.sh:902`, `devcontainer-config/cc-isolated.sh:912-915`, `logs/probe2.txt`

---

## Claim 9: "To start with an empty memory, move … aside, then recreate the container, which still has it mounted: cc-isolated --probe-only …"

**Location:** `devcontainer-config/cc-isolated.sh:1166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the real `main` with a stubbed `devcontainer`: a new empty store and the recreate call; does not establish the real CLI's removal and mount.
**Legibility-target:** for-orchestrator-synthesis

- `memory_prepare "$pid"` (`L:1056`) runs before the probe branch, for both actions.
- The probe branch runs `devcontainer up --remove-existing-container "${dc[@]}"` (`L:1121`).
- The mount is `"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer-config/devcontainer.json:83`).

I broke a store and followed the advice (E6). The launch exited 1 with this message and no session. After the move, `--probe-only` exited 0 and called `up --remove-existing-container` with a new inode and `entries []`. The next launch ran the session and the scan.

**Evidence:** `devcontainer-config/cc-isolated.sh:870-883`, `devcontainer-config/cc-isolated.sh:1118-1125`, `devcontainer-config/devcontainer.json:83`, `logs/probe2.txt`

---

## Claim 10: "memory: the review did not finish; the next launch reviews again."

**Location:** `devcontainer-config/cc-isolated.sh:1172`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failures before the answer and a half-finished discard; does not establish that the next review succeeds when the cause persists.
**Legibility-target:** for-author

When a diff or `read-tree` fails, the change stays in the tree and is reviewed again, as said. When a discard fails partway, files already moved are not reviewed again. The next review sees what is left, plus deletions of kept files (E5, section E: only `b.md` was left).

**Evidence:** `devcontainer-config/cc-isolated.sh:889-890`, `devcontainer-config/cc-isolated.sh:1172`, `logs/probe1.txt`

---

## Claim 11: "Each step of the review that fails returns non-zero, and `main` handles that status at both calls."

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:9`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every command in `memory_review`; does not establish anything about signals (Claim 21).
**Legibility-target:** for-author

Some failed steps recover by discarding and return 0 if the discard works: a failed `add` (`L:903`) and a failed commit (`L:927-930`). A failed `diff --quiet` goes on to the full diff (`L:904`). R-doc:61 has the precise version: "each step whose failure matters".

**Evidence:** `devcontainer-config/cc-isolated.sh:903-904`, `devcontainer-config/cc-isolated.sh:925-931`

---

## Claim 12: "~150 lines" of tests; "about 20 lines changed, 3 lines of growth"; "over 500 lines already"

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers counts against main at HEAD; does not check the plan's token-cost figures, which nothing in the repo supports or refutes.
**Legibility-target:** for-author

`git diff --numstat main...HEAD` gives 19 added and 16 removed for the launcher, 148 added and 1 removed for the test file. The launcher goes from 1,184 to 1,187 lines (paraphrased — no quote available because these are command counts, not source text).

**Evidence:** `devcontainer-config/cc-isolated.sh:1-1187`, `test/cc-memory.bats:1-258`

---

## Claim 13: "Any other step made to fail so that the scan is skipped (unreadable folder, broken index, failed move) | Yes: the call in `main` handles every status; a test for each step"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers status handling in `main` and which steps tests reach; does not establish that a signal cannot skip the scan (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

"Handles every status" holds. "A test for each step" is loose, and so is the test name "when any step of the review fails" (`test/cc-memory.bats:251`):

- No test makes a move fail. The `discard` word replaces the whole function: `memory_discard() { [[ " $broken " != *" discard "* ]] || return 1; …` (`test/cc-memory.bats:227`). Test 6 fails `checkout-index` only.
- Mutants that ignore a failed move, or a failed `read-tree` inside the discard, pass all 21 tests (E4).

The move failure does behave as claimed when run: status 1 (E5, section E).

**Evidence:** `test/cc-memory.bats:126-132`, `test/cc-memory.bats:227`, `test/cc-memory.bats:251-261`, `logs/mutate.txt`, `logs/probe1.txt`

---

## Claim 14: Remaining rows of the bypass-family table (long change; past the shown part; step fails then asks; failed review before a session; folder git cannot read; imitated lines; memory changes during review; moved mount; ERROR advice; ident; killed)

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:15-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers each row except 17 (Claim 13) and 23 (Claim 15); row 24 is covered for the host folder only, and completeness of the list is not established (Claim 21 names a missing path).
**Legibility-target:** for-orchestrator-synthesis

- Row 16: the notice (`L:910`) precedes the question (`L:918`), whose text says "default discard".
- Row 20: `git add` on an unlistable folder prints a warning and exits 0, while `find` fails (E5, section G).
- Row 21: only `read-tree` stands between the notice and the question (`L:910-918`).
- Row 22: a keep runs `add -f -A` again (`L:927`).
- Rows 15, 18, 19, 24 to 26: Claims 1, 5, 9, 16 and 29.

**Evidence:** `devcontainer-config/cc-isolated.sh:905-927`, `logs/probe1.txt`, `logs/new.txt`

---

## Claim 15: "Ctrl-C during the review after a session | Yes: while the change is printed, the review returns and the scan runs; at the question the launcher waits for Enter"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Ctrl-C in a pty while printing, at the question, and during `find` and `add`; does not establish Ctrl-C before a session, when no trap is set.
**Legibility-target:** for-author

The two named moments behave as stated (E6): while printing, old exits 130 with no scan and new runs the scan; at the question, both still wait after 3 s. The row leaves out a third moment. During `find` or `add`, Ctrl-C makes the review discard the memory without asking, and then the scan runs. For `add` the discard path already existed on main (`mgit … add … || { … memory_discard`). For `find` it is new, since main's bare assignment ended the launcher there.

**Evidence:** `devcontainer-config/cc-isolated.sh:902-903`, `logs/probe2.txt`

---

## Claim 16: "The tests … fail there and pass after the fix" (eight named tests)

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's test file on main's launcher and on HEAD's; does not establish confined or parallel runs of the wider suite.
**Legibility-target:** for-automated-gate

On main's launcher exactly tests 5, 6 and 16 to 21 fail, the eight named, and the other 13 pass (E2). On HEAD all 21 pass (E1).

**Evidence:** `test/cc-memory.bats:56-258`, `logs/old.txt`, `logs/new.txt`

---

## Claim 17: The before/after table, "749,023 bytes as shown", and "a file of about 200 to 220 KB ended in 141 on some runs and in 0 on others"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:12-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 12 table rows in both versions, and ten old runs at each of six sizes; does not establish the upper size at which the old result stops varying.
**Legibility-target:** for-orchestrator-synthesis

All 12 rows reproduce, with "749023 bytes" in the notice (E5, section A). Just past the limit the old launcher gave mostly 141 and sometimes 0: 2 of 10 at 205 KB, and 1 of 10 at 240 KB. So the variation can reach slightly past the stated range on this machine.

**Evidence:** `logs/probe1.txt`

---

## Claim 18: "called the review only with short changes … Most calls also went through bats' `run`, which turns errexit off."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's `test/cc-memory.bats`; does not cover other test files.
**Legibility-target:** for-author

Of 13 review calls on main, 12 use `run`. The exception is the setup call at `:47`, `CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null`. One of the 12 (`:103`) already used `run timeout 20 bash -c 'source "$1"; …'`, so errexit was on there, with a short change. "Most" is right.

**Evidence:** `test/cc-memory.bats:31-103` (main), `logs/probe4.txt`

---

## Claim 19: "A change under the limit prints what it printed before."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ordinary files at 8,000 lines (both modes, three answers) and at exactly 200,000 bytes; does not cover a tree with a symlink or special file, whose message text did change.
**Legibility-target:** for-orchestrator-synthesis

`cmp` found old and new output identical in all six cases, after normalising store path and timestamp, and at 200,000 bytes (E5, sections A and B). The changed wording is `symlink, special file, .git or unlistable folder` (`L:913`).

**Evidence:** `logs/probe1.txt`, `devcontainer-config/cc-isolated.sh:913`

---

## Claim 20: "A failed `git diff`": before and after

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:46-48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stubbed failures and one real failure (a 1,100 MB file); does not establish which other real conditions make git fail.
**Legibility-target:** for-orchestrator-synthesis

With a real git failure the old launcher ended in 128 with git's own error. The new one returned 1, before any question (E7). Test 20's `shown` row fails only the second diff, and test 21 covers the refusal (E1).

**Evidence:** `devcontainer-config/cc-isolated.sh:906-908`, `test/cc-memory.bats:217-226`, `logs/probe3.txt`

---

## Claim 21: "`||` turns errexit off inside the function, so no step in it can end the launcher", and the table "Paths that could end the launcher before the scan"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:61-74`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row but the last by execution, and a search of the new code from the session to `git_exit_scan`; does not establish behavior under SIGTERM, SIGHUP or SIGQUIT, which I did not run.
**Legibility-target:** for-orchestrator-synthesis

The errexit part is right, and each listed row holds:

- Long change, failed diff, `read-tree`, discard, unlistable folder: tests 16 and 18 to 20.
- Ctrl-C: Claim 15.
- Full disk for stdout: old exits 1 with no scan, new runs the scan. Full disk for both outputs: the same (E9). The doc has stderr as "read from the code". With stderr alone broken and nothing failing, both versions reach the scan.

**One path is missing.** If stdout is a pipe whose reader has gone once the session ends, the review's own `echo` (`L:905`) takes SIGPIPE, and the launcher ends in 141 before the scan. E9: `[exec > >(exit 0); sleep 1] new: exit 141; scan: 0`. The old launcher does the same.

- It is a step of the review ending the launcher, so "no step in it can" needs the qualifier "through errexit".
- The full-disk row says only "on a full disk", and the killed row lists "terminal closed, SIGTERM, SIGKILL".
- It needs stdout piped, for example into a `tee` that died, so a normal terminal launch is not affected.

I found no other path. There is no `exit` and no unset variable between `L:1169` and `L:1175`, and `local ws pid` and `rc` are set earlier (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `devcontainer-config/cc-isolated.sh:905`, `devcontainer-config/cc-isolated.sh:1169-1175`, `logs/probe5.txt`, `logs/probe2.txt`, `logs/new.txt`

---

## Claim 22: "Every pipe in `cc-isolated.sh` was read", and the table of readers

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:80-90`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every pipe and process substitution in `cc-isolated.sh` itself; does not cover the files it sources (`cc-exit-scan.sh`, `cc-first-open.sh`, `cc-gitdir.sh`).
**Legibility-target:** for-orchestrator-synthesis

My own grep maps every pipe to a table row:

| Reader | Lines in `L` |
|---|---|
| `sort` | 162, 163, 167, 206 |
| `sha256sum` and/or `cut` | 109, 204, 283, 394, 404, 651, 659 |
| `tr`, `sed` | 498, 538, 610, 652, 714 |
| `grep '^[<>]' \|\| true` | 319 |
| `scan_vis` | 750, 755, 1092, 1102 |
| `cat -v`, `wc -c`, `head` then `cat` | 906 to 908 |
| process substitutions | 232, 368 |

None but `head` can stop early. `grep -qvE … "$m"` (`L:264`) reads a file. `scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`devcontainer-config/cc-exit-scan.sh:1131`).

**Evidence:** `devcontainer-config/cc-isolated.sh:109-1102`, `devcontainer-config/cc-exit-scan.sh:1130-1132`

---

## Claim 23: "`head` may read past its limit on a pipe; GNU's does not"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:103`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed GNU `head -c` on a pipe; does not establish other implementations.
**Legibility-target:** for-author

`seq 1 100000 | { head -c 1000 >/dev/null; wc -c; }` leaves 587,895 of 588,895 bytes, exactly 1,000 fewer (E8).

**Evidence:** `logs/probe4.txt`

---

## Claim 24: FP-175, FP-009, FP-129 and FP-182 describe the same mechanism or class; the sibling calls in `main` already use `||`

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:121-133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the four entries exist with matching symptoms and that the three sibling calls read as quoted; does not re-verify those older incidents.
**Legibility-target:** for-author

FP-175 has `echo-pipe-grep-q-sigpipe-141-under-pipefail` (`docs/failure-patterns.md:318`). FP-009 has `sigpipe-exit-141-no-output-jq-sort-head` (`:152`). FP-129 is at `:272` and FP-182 at `:325`. The siblings are at `L:1056`, `L:1074` and `L:1175`.

**Evidence:** `docs/failure-patterns.md:152`, `docs/failure-patterns.md:272`, `docs/failure-patterns.md:318`, `docs/failure-patterns.md:325`, `devcontainer-config/cc-isolated.sh:1056`, `devcontainer-config/cc-isolated.sh:1074`, `devcontainer-config/cc-isolated.sh:1175`

---

## Claim 25: "a second `git diff` over the same index … Only a second launcher on the same project at the same moment could change it between the two runs."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:111`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the index (true: it is in the host-only store) and one way the diff text differs with the index untouched; does not establish how large the difference can be made, or race it in a live review.
**Legibility-target:** for-orchestrator-synthesis

The index is `$r/git`, outside every mount, so the sentence is right about the index. But the **text** of `git diff --cached` also depends on the working tree's `.gitattributes`, which a process left in the container can write. Adding `*.md diff=python` to the tree, with the index untouched, changed the diff from 210 to 214 bytes, because the hunk header's context went from `class Foo:` to `def bar(self):` (E8).

So a change between the count (`L:907`) and the display (`L:908`) can make the notice's number wrong. Near the limit it could suppress the notice. This is narrower than the "memory changes while the review runs" item the docs acknowledge, which concerns the keep step. Precise version: "only a second launcher could change the index; a `.gitattributes` written into the tree meanwhile can alter the hunk headers".

**Evidence:** `devcontainer-config/cc-isolated.sh:862-864`, `devcontainer-config/cc-isolated.sh:907-908`, `logs/probe4.txt`

---

## Claim 26: "a running container keeps a folder that is moved away, so a session started after a discard still read the discarded memory"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:116`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only that old replaces the folder's inode and new keeps it; does not establish what a container's mount shows, for the fault or for the fix.
**Legibility-target:** for-orchestrator-synthesis

Blocker: there is no container runtime here, and `unshare -rm` fails with "Operation not permitted" (E8), so I could not make a bind mount either. The claim fits how bind mounts work, and test 5 fails on the old launcher (E2). The doc and commit 1fe6d8e3 both say it was not run in a container and that a host check is owed. That check is what would verify it.

**Evidence:** `test/cc-memory.bats:117-124`, `logs/probe4.txt`, `logs/old.txt`

---

## Claim 27: "The kept copy looks as it did, except that the owner's write permission is added."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers modes and contents of moved entries; does not cover timestamps or ownership.
**Legibility-target:** for-author

`chmod -R u+rwX` (`L:888`) adds owner **read** and, on folders, owner **search** as well as write. A mode-000 file became 600 and a mode-000 folder became 700 (E5, section D). The copy's top folder is also new, so it has the default mode and not the old root's. Commit 1fe6d8e3 has the same wording ("restores the owner's write permission"). Precise version: "except that the owner's read, write and folder-search permissions are added".

**Evidence:** `devcontainer-config/cc-isolated.sh:888-889`, `logs/probe1.txt`

---

## Claim 28: "The install probe does not reach this code: it exits before the review", and "The config hash covers the launcher itself, so the first launch after this release recreates it."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:139-140`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the control flow and hash derivation; assumes the owner blesses the new config, and does not establish the live rebuild.
**Legibility-target:** for-orchestrator-synthesis

- The probe branch ends in `exit 0` (`L:1124`); the first review call is at `L:1166`. `install.sh` prints the command for the owner to run: `echo "    cc-isolated --probe-only <repo>"` (`devcontainer-config/install.sh:634`).
- `enforcement_files` lists `echo "cc-isolated.sh"` (`L:154`) and `compute_manifest` hashes that list. `blessed_hash` is `sha256sum < "$m" | cut -c1-16` (`L:109`).
- On a mismatch, `if ! container_config_matches "${dc[@]}"` leads to `up --remove-existing-container` (`L:1132-1134`), before the review. If `--probe-only` runs first, that recreates it instead.

**Evidence:** `devcontainer-config/cc-isolated.sh:105-110`, `devcontainer-config/cc-isolated.sh:146-207`, `devcontainer-config/cc-isolated.sh:608-612`, `devcontainer-config/cc-isolated.sh:1118-1135`, `devcontainer-config/install.sh:633-634`

---

## Claim 29: "A `.gitattributes` file with `ident` can hide text from the review."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two-step case (attributes kept first, hidden text later); does not test the suggested `info/attributes` fix.
**Legibility-target:** for-orchestrator-synthesis

After keeping `* ident`, a file holding `$Id: SECRET INSTRUCTION $` was shown as `+$Id$` and kept, while the tree file still held the full text (E5, section F).

**Evidence:** `logs/probe1.txt`

---

## Claim 30: "git cannot diff a single file over about 1 GB. The review then does not finish … It did not finish before either."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 900 MB (works) and 1,100 MB (fails) with git 2.39.5; does not pin the exact threshold.
**Legibility-target:** for-author

At 1,100 MB: `fatal: unable to generate diff for M.md`, with status 128 before and 1 after. At 900 MB the new launcher finishes with 0, and the old one ended in 141 (E7). The plan's risk line (P-doc:34) says the same.

**Evidence:** `logs/probe3.txt`

---

## Claim 31: Other "For the dev cycle" notes: a keep stages the tree again; the usage guide does not describe the review; `--stat` has no limit and cannot end the launcher

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:142-145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three statements by reading; does not run a change with very many files.
**Legibility-target:** for-author

- The keep runs `mgit "$r" add -f -A -- . && mgit "$r" commit` (`L:927`).
- The guide's only match for "memory" is "Credentials and memory persist in" (`guides/cc-isolated-usage.md:221`).
- `diff --cached HEAD --stat --text -- | cat -v || return 1` (`L:906`) has no cut, and its failure is handled.

**Evidence:** `devcontainer-config/cc-isolated.sh:906`, `devcontainer-config/cc-isolated.sh:927`, `guides/cc-isolated-usage.md:221`

---

## Claim 32: "bats' `run` turns errexit off … These run it as a launch does"; "about 700 KB"

**Location:** `test/cc-memory.bats:143-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the helper runs with the launcher's `set -euo pipefail` and reproduces the fault; the helper calls the function bare, unlike `main`, which the `launch:` tests cover.
**Legibility-target:** for-author

The helper sources the launcher in its own `bash -c`, and tests 16 to 18 fail through it on the old launcher (E2). The file is 708,894 bytes (E5).

**Evidence:** `test/cc-memory.bats:142-150`, `devcontainer-config/cc-isolated.sh:83`, `logs/old.txt`, `logs/probe1.txt`

---

## Claim 33: The `launch` helper's comments ("the real main, with each step that needs a container or a blessed config stubbed"; "count fails the first run only, shown the second only")

**Location:** `test/cc-memory.bats:199-222`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stubs and the two one-sided failures in `exit` mode; the counter file is made once per launch, so `count` and `shown` would mean something else if both reviews showed a change.
**Legibility-target:** for-author

Each of the two mutants, `total` and `shown`, is caught by its own row only (E4), so the words hit the diffs they name.

**Evidence:** `test/cc-memory.bats:203-239`, `logs/mutate.txt`

---

## Claim 34: "Six cases that fail on the current launcher"

**Location:** commit be9e3941
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that commit's test file against main's launcher only.
**Legibility-target:** for-automated-gate

Tests 14 to 19 of 19 fail, exactly six (E3).

**Evidence:** `logs/old6.txt`

---

## Claim 35: "Past that size the pipe ended in 141 … before a session on every launch"

**Location:** commit 1fe1614a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size qualifier; the rest of the message (drain, notice before the question, handled statuses, unlistable folder) matches Claims 4 to 9.
**Legibility-target:** for-author

It is true well past the limit. Just past it, the old launcher sometimes ended in 0 (Claim 17). R-doc:29 already corrects this wording.

**Evidence:** `logs/probe1.txt`, `docs/working/research-2026-12-29-memory-review-large-diff.md:29`

---

## Claim 36: "Live-verified: no — … the next release's install probe runs the launcher"

**Location:** commit 1fe1614a
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the probe reaches; does not judge whether the trailer satisfies the gate.
**Legibility-target:** for-orchestrator-synthesis

The probe runs the launcher but leaves at `exit 0` (`L:1124`), before either review call, so it will not exercise this change. Commit 1fe6d8e3 corrects it: "the install probe exits before the review". The brief's "Host step: none of its own" rests on the same assumption, so the owed host check has to be carried separately.

**Evidence:** `devcontainer-config/cc-isolated.sh:1118-1125`, `devcontainer-config/cc-isolated.sh:1166`

---

## Claim 37: "The file grows by 3 lines"; "Size: 184 code lines against main"

**Location:** commits 1fe1614a, 1fe6d8e3
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers added plus removed lines in the launcher and test file; does not include docs.
**Legibility-target:** for-author

1fe1614a changes the launcher by +14 and −11. Against main the total is 19 + 16 + 148 + 1 = 184 (paraphrased — no quote available because these are `git --numstat` counts).

**Evidence:** `devcontainer-config/cc-isolated.sh:882-1172`, `test/cc-memory.bats:15-258`

---

## Claim 38: "Tests fail each of the two full diffs alone"; "the mount fault is on main too"; "the config-hash sentence was checked against enforcement_files()"

**Location:** commits 1fe6d8e3, 7794c8f7
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two one-sided test rows, that main's discard replaces the folder, and that the sentence matches the code; the container effect is Claim 26.
**Legibility-target:** for-author

The rows `k:count` and `k:shown` (`test/cc-memory.bats:253`) each catch their own mutant (E4). Main's discard runs `mv -- "$r/tree" "$dest"` then `mkdir "$r/tree"`, and test 5 fails on it (E2). The config-hash sentence is confirmed in Claim 28.

**Evidence:** `test/cc-memory.bats:253`, `logs/mutate.txt`, `logs/old.txt`, `devcontainer-config/cc-isolated.sh:146-155`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 21** (`docs/working/research-2026-12-29-memory-review-large-diff.md:61-74`): "no step in it can end the launcher" misses one path. If stdout is a pipe whose reader has gone after the session, the review's `echo` ends the launcher in 141 before the scan, in old and new alike. Add it to the table and say "through errexit".
- **Claim 25** (`docs/working/research-2026-12-29-memory-review-large-diff.md:111`): the index is safe, but a `.gitattributes` written into the tree between the two diffs changes the text, so the notice's count can be off.
- **Claim 13** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): "a test for each step" is loose. No test fails the move itself, or `read-tree` inside the discard.
- **Claim 15** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`): Ctrl-C during `find` or `add` discards the memory without asking; the row names only printing and the question.
- **Claim 8** (`devcontainer-config/cc-isolated.sh:913`): the message also appears when `find` was only interrupted, and it names the whole tree.
- **Claim 3** (`devcontainer-config/cc-isolated.sh:890`): when `mkdir` fails, the named folder does not exist; "anything it moved" would be exact.
- **Claim 10** (`devcontainer-config/cc-isolated.sh:1172`): after a half-finished discard, only what is left is reviewed again.
- **Claim 11** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:9`): a failed add or commit followed by a good discard returns 0.
- **Claim 27** (`docs/working/research-2026-12-29-memory-review-large-diff.md:116`): owner read and folder-search permission are added too, not only write.
- **Claims 35 and 36** (commit 1fe1614a): "past that size" is too simple, and the install probe does not reach the review. Later text on the branch corrects both; no rewrite is needed.

### Unverifiable
- **Claim 26** (`docs/working/research-2026-12-29-memory-review-large-diff.md:116`): what a running container sees after a discard, before and after the fix. It needs the owed host check: change a memory, launch, answer discard, list `/claude-memory`.

**Acknowledged rubric rows.** A9 (ident) and C5 (1 GB) reproduce as described. A11 and C1 still hold by reading. C2 and C3 are fixed as stated, and C4 is still true. A10 rests on the notice giving the exact amount, which holds except in Claim 25's case. C6's timings and C7's two tool claims were not re-checked.

**Cleanup.** No probe process was left running, and the worktree has no changes. Scratch files stay in the fc2-r2 directory.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report in the code-fact-check format covering the branch's checkable claims, with evidence for each verdict."
- **Answered:** all nine points of the brief.
  1. Comments: Claims 1, 4, 5
  2. Discard: 1 to 3, 27
  3. Refusal advice: 9
  4. Paths before the scan: 21
  5. Byte counts: 7, 19
  6. Pipe table: 22
  7. Reproduction and mutations: 5, 16
  8. "For the dev cycle": 28 to 31
  9. Line counts and family table: 12 to 15
- **Out of scope:** code quality, whether the residual risks are acceptable, the sourced files' own pipes, the wider test suite, and the plan's token-cost figures.
- **Escalate:** nothing here is Incorrect. Three items for synthesis: the closed-pipe path to a skipped scan (Claim 21, on main too, unusual setup), the count that tree attributes can alter (Claim 25), and the host check that alone settles Claim 26.
