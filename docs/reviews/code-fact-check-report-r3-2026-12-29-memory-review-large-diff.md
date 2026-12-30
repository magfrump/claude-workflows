Commit: 7794c8f7

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-large-diff (branch fix/memory-review-large-diff)
**Scope:** `git diff main...HEAD`: comments, messages, test names, the research, plan and pre-mortem docs, and the commit messages of main..HEAD. First-pass rubric and reports excluded and not read.
**Checked:** 2026-12-29 (run timestamps are UTC, 2026-12-30T00:47 to 00:50)
**Total claims checked:** 33
**Summary:** 23 verified, 8 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

**Runs cited below.** All ran with cwd `S` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/fc2-r3`. Each output file ends in its exit code and timestamp unless noted.

| Key | Command | Exit, time | Captured output |
|---|---|---|---|
| E1 | `bash setup_mut.sh`: 15 copies, each running `bats test/cc-memory.bats` (HEAD; main's launcher under HEAD's tests; main's launcher under be9e3941's tests; 12 one-line mutants) | per copy; HEAD exit 0 at 00:47:45Z, main's launcher exit 1 at 00:48:29Z | `S/mut.out`, `S/m/*.log` |
| E2 | `bash probe1.sh`: the functions, old and new | 0, 00:47:43Z | `S/probe1.out` |
| E3 | `python3 probe2.py`: the real `main` with container steps stubbed; Ctrl-C, `--probe-only` | 0, 00:47:58Z | `S/probe2.out` |
| E4 | `bash probe3.sh`: files of 1000M and 1100M | 0, 00:50:07Z | `S/probe3.out` |
| E5 | `python3 probe4.py`: full disk, closed pipe, and Ctrl-C while staging, all after the session | 0, 00:50:54Z | `S/probe4.out` |

- E3's "FULL" and "CLOSED PIPE" rows are not evidence: the stubbed launch died before the session. E5 replaces them.
- E5's Ctrl-C-while-staging case uses a stub: a 3-second sleep in front of `git add`, returning the interrupt status.
- No container was run in any probe.
- `docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern.

---

## Claim 1: "Move ROOT/tree's contents aside and refill it from HEAD; a running container has the folder itself mounted." / "moving a folder needs write access to it"

**Location:** `devcontainer-config/cc-isolated.sh:885-888`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the folder's identity (same inode), every entry kind listed below, and an empty tree; does not establish what a live container sees, or trees holding files owned by another uid.
**Legibility-target:** for-orchestrator-synthesis

The body moves the entries, not the folder: `find "$r/tree" -mindepth 1 -maxdepth 1 -exec mv -t "$dest" -- {} +` (`devcontainer-config/cc-isolated.sh:889`; excerpt ends inside the line; `memory_discard` continues to :892 — read).

E2 section A held:
- a dot file, `-dash`, and a name with a newline
- mode 555, 000 and nested folders; mode 444 and 000 files
- live and dangling symlinks, a FIFO, a socket, and an embedded `.git`
- the tree itself at mode 555

Result: `same inode: yes; left: []`, with every entry in the kept copy. That run entered the discard through the failed-`add` branch. The suite's symlink, `.git` and FIFO tests enter through the `odd` branch and pass.

An emptied tree with a file in HEAD is refilled (section B). A process holding the folder sees `[M.md]` after the old discard and `[]` after the new one (section K). The mount is `source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind` (`devcontainer-config/devcontainer.json:83`).

Removing the `chmod` makes tests 5 and 18 fail (E1 `m_chmod`).

**Evidence:** `devcontainer-config/cc-isolated.sh:885-892`, `devcontainer-config/devcontainer.json:83`, `S/probe1.out`, `S/m/m_chmod.log`

---

## Claim 2: "memory: the discard did not finish; what it moved is in $dest"

**Location:** `devcontainer-config/cc-isolated.sh:890`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failures of `mkdir`, `mv` (stubbed to move one entry, then fail) and `checkout-index`; does not establish how a real `mv` failure splits a large tree.
**Legibility-target:** for-author

- **`mv` fails halfway:** the message is right. The moved file is in `$dest`, the rest stays in the tree, and the function returns 1 (E2 section C: `tree: a.md b.md  moved: M.md`).
- **`mkdir -p "$dest"` fails:** the same message names a folder that was never created, and nothing was moved (section D). Precise version: "anything it moved is in $dest".

**Evidence:** `devcontainer-config/cc-isolated.sh:889-890`, `S/probe1.out`

---

## Claim 3: "Non-zero: not finished. main calls it with `||`, which turns errexit off in here, so a failed step must return."

**Location:** `devcontainer-config/cc-isolated.sh:894-896`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each step whose failure would leave a change unshown or undiscarded; does not establish that zero always means a review took place (a missing store folder returns 0), or that failures of the plain `echo` lines are reported.
**Legibility-target:** for-orchestrator-synthesis

Both callers use `||` (`devcontainer-config/cc-isolated.sh:1166`, `:1172`). The two diffs and the count end in `|| return 1` (`:906-908`), as does `read-tree` (`:911`). The discard branches return the discard's status: `memory_discard "$r"; return; }` (`:903`).

The `read-tree` calls in the failed-`add` and failed-commit branches are unchecked. Each is followed by `memory_discard`, which runs `mgit "$r" read-tree HEAD &&` itself (`:889`).

`[ -d "$r/git" ] && [ -d "$r/tree" ] || return 0` (excerpt; `memory_review` read whole) is the zero return without a review. `memory_prepare` creates both folders earlier in `main`.

**Evidence:** `devcontainer-config/cc-isolated.sh:886-934`, `:1166`, `:1172`, `S/mut.out`

---

## Claim 4: "this change is too long to show in full: the last N of its T bytes are not shown above."

**Location:** `devcontainer-config/cc-isolated.sh:910`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 200,000, 200,001 and 749,008 bytes; counts are of text after `cat -v`, not raw file bytes, and the `--stat` list is not counted.
**Legibility-target:** for-orchestrator-synthesis

At exactly 200,000 bytes, old and new output are identical and no notice appears. One byte more gives "the last 1 of its 200001 bytes are not shown above" (E2 section H). At 40,000 lines it reports 549,008 of 749,008 (section I).

**Evidence:** `devcontainer-config/cc-isolated.sh:907-910`, `S/probe1.out`

---

## Claim 5: The refusal: "not starting Claude Code. To start with an empty memory, move … aside, then recreate the container, which still has it mounted: cc-isolated --probe-only WS"

**Location:** `devcontainer-config/cc-isolated.sh:1166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command's path through `main` with a stubbed devcontainer; does not establish that a real `devcontainer up` applies the new mount.
**Legibility-target:** for-orchestrator-synthesis

- `memory_prepare "$pid" || {` (`devcontainer-config/cc-isolated.sh:1056`, excerpt; `main` read) runs before the action split, so `--probe-only` makes a new store and exports its path.
- The probe branch then runs `devcontainer up --remove-existing-container "${dc[@]}"` (`:1121`) and exits 0.
- E3: after moving the store aside, `--probe-only` called `up --remove-existing-container` with the new `tree` path, which was empty.

**Evidence:** `devcontainer-config/cc-isolated.sh:870-883`, `:1056`, `:1118-1125`, `:1166`, `S/probe2.out`

---

## Claim 6: "memory: the review did not finish; the next launch reviews again."

**Location:** `devcontainer-config/cc-isolated.sh:1172`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the next launch does after a failed diff and after a discard that failed partway; does not cover a store broken for good, where the next launch refuses.
**Legibility-target:** for-author

After a failed diff the change stays in place and is reviewed again. After a discard that moved files and then failed, the next launch does not see the same change:

- **Nothing was ever kept:** the next launch is silent and reviews nothing (E2 section E: `tree []; next:`, no output).
- **HEAD has kept memory:** the review shows that memory as deleted (section C: `-old`). A "keep" there would commit the deletion.

Precise version: the next launch reviews whatever is then in the folder.

**Evidence:** `devcontainer-config/cc-isolated.sh:1172`, `:889-890`, `S/probe1.out`

---

## Claim 7: Plan: "about 20 lines changed, 3 lines of growth", tests "~150 lines", "over 500 lines already"

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers line counts against main; does not judge them against S8.
**Legibility-target:** for-orchestrator-synthesis

Paraphrased — no quote available because these are `git diff --numstat` and `wc -l` results. The launcher is +19/-16 and goes from 1184 to 1187 lines. The test file is +148/-1.

**Evidence:** `devcontainer-config/cc-isolated.sh:1-1187`, `test/cc-memory.bats:1-258`

---

## Claim 8: "Review went past its estimate: about 450k in the first pass's four agents."

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:18`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond the claim's existence; does not establish the token figure.
**Legibility-target:** for-author

Paraphrased — no quote available because no usage record is in the code or docs checked. The orchestrator's token log would settle it.

**Evidence:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:18`

---

## Claim 9: "`git revert` the fix commit on `main`"

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:38`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number of commits to revert; does not test a revert, and would be moot if the branch lands as one merge commit reverted with `-m`.
**Legibility-target:** for-author

The branch now has two fix commits on the launcher, 1fe1614a and 1fe6d8e3. Paraphrased — no quote available because this comes from `git log main..HEAD -- devcontainer-config/cc-isolated.sh`. Say "both fix commits, newest first" or "the merge commit".

The rest of the line holds: the diff changes no store path, and `discarded/STAMP.PID` keeps its form.

**Evidence:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:38`

---

## Claim 10a: The family table, every row except Ctrl-C

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:15-22`, `:24-27`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's stated coverage; "a test for each step" holds at the level of whole steps, not every line inside `memory_discard` (see Claim 11).
**Legibility-target:** for-orchestrator-synthesis

- **Long change, failing steps, refusal, unlistable folder:** the matching tests pass at HEAD and fail on main's launcher (E1).
- **Imitated lines:** the notice (`devcontainer-config/cc-isolated.sh:910`) is printed after the diff and before the question. When `odd` is set, the "cannot vouch" line follows it and no question is asked.
- **Memory changing during the review:** keep runs `mgit "$r" add -f -A -- . && mgit "$r" commit` (excerpt of the `k|K|keep` branch; function read), so it stages the tree again.
- **`ident`:** confirmed on main's git options too, which are unchanged (Claim 24).

**Evidence:** `devcontainer-config/cc-isolated.sh:897-934`, `test/cc-memory.bats:117-258`, `S/mut.out`, `S/probe1.out`

---

## Claim 10b: "Ctrl-C during the review after a session | Yes: while the change is printed, the review returns and the scan runs; at the question the launcher waits for Enter"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers Ctrl-C while printing, at the question, and while staging (stubbed delay); does not cover Ctrl-C during a commit or a discard.
**Legibility-target:** for-author

Both named moments behave as stated (E3: status 0 and scan ran; at the question, still waiting 2 s later).

The row's heading covers the whole review, and a third moment is missing. Ctrl-C while `git add` runs takes the "could not stage the tree; discarding it" branch (`devcontainer-config/cc-isolated.sh:903`), so the change is moved aside, not left for the next launch. The scan still runs, and main's launcher does the same (E5 `stage`).

**Evidence:** `devcontainer-config/cc-isolated.sh:903`, `S/probe2.out`, `S/probe4.out`

---

## Claim 11: "`|| return 1` on each diff and on `read-tree`, with a `launch:` test row for each; the rows `count` and `shown` each fail one of the two full diffs alone."

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:32`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four `|| return 1` in `memory_review`; does not establish that every other status line on the branch is pinned (three are not, listed below).
**Legibility-target:** for-orchestrator-synthesis

Changing each of the four to `|| true` makes test 20 fail (E1 `m_stat`, `m_total`, `m_show`, `m_readtree`). Also pinned:
- the discard's own `return 1` (test 6)
- the failed-`add` return (test 20)
- the `odd` fallback (test 18)
- the drain `cat` (tests 16 and 19)

Mutants that survive with all 21 tests passing:
- `read-tree HEAD` inside `memory_discard` made ignorable (`devcontainer-config/cc-isolated.sh:889`)
- the bare `return` after the "cannot vouch" discard changed to `return 0`
- the final `|| :` in `main` removed (`:1172`)

The docs do not claim tests for these three. The research table marks the stderr case "read from the code".

**Evidence:** `S/mut.out`, `S/m/m_dreadtree.log`, `S/m/m_oddret.log`, `S/m/m_mainexit.log`, `test/cc-memory.bats:240-250`

---

## Claim 12: The reproduction: the named eight tests "fail there and pass after the fix"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's launcher (959e6d5b is the merge base) under HEAD's test file; does not cover other bash, git or bats versions.
**Legibility-target:** for-automated-gate

With main's launcher, tests 5, 6 and 16 to 21 fail and 13 pass. At HEAD, 21 of 21 pass.

**Evidence:** `S/m/old.log`, `S/m/base.log`

---

## Claim 13: The before/after table and "749,023 bytes as shown"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:12-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all twelve rows; does not repeat the author's own script.
**Legibility-target:** for-orchestrator-synthesis

All rows reproduce (E2 sections H and I). My file `M.md` gave 749,008 bytes. `MEMORY.md` is 5 characters longer and is named three times in the diff header, which gives 749,023.

**Evidence:** `S/probe1.out`

---

## Claim 14: "a file of about 200 to 220 KB ended in 141 on some runs and in 0 on others"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 15 runs per size on this machine; the split depends on timing and pipe size.
**Legibility-target:** for-orchestrator-synthesis

Runs ending in 141 on main's launcher: 9 of 15 at 201,000 bytes, 6 at 205,000, 5 at 210,000, 9 at 220,000, and 15 of 15 at 260,000 and 300,000. The old code has no notice (paraphrased — no quote available because this is an absence of code).

**Evidence:** `S/probe1.out`

---

## Claim 15: "A change under the limit prints what it printed before … at 8,000 lines and at exactly 200,000 bytes"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ordinary text changes in both modes with three answers; does not cover trees with odd entries, whose "cannot vouch" line was reworded.
**Legibility-target:** for-orchestrator-synthesis

`cmp` found old and new output identical in all six 8,000-line cases (after masking paths and time stamps) and at exactly 200,000 bytes.

**Evidence:** `S/probe1.out`

---

## Claim 16: "A failed `git diff`", before and after

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:46-48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a stubbed failure of each diff and one real git failure (1100M file); does not cover a failure of `diff --cached --quiet`, which by reading falls through to the diffs.
**Legibility-target:** for-orchestrator-synthesis

The real failure gives status 128 before and return 1 after, before any question (E4). Tests 20 and 21 cover `main` on both sides, including that the memory file stays.

**Evidence:** `devcontainer-config/cc-isolated.sh:905-911`, `:1166-1175`, `S/probe3.out`, `S/mut.out`

---

## Claim 17a: The rows of the table of paths that could end the launcher before the scan

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:65-74`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed row as written; does not establish that the list is complete (Claim 17b).
**Legibility-target:** for-orchestrator-synthesis

- **141, `--stat`, full diff, `read-tree`, discard:** tests 19 and 20 fail on main's launcher and pass at HEAD.
- **Unlistable folder:** `git add` prints a warning and exits 0, and the folder is absent from the diff. The old launcher ends in status 1 (E2 section G).
- **Ctrl-C while printing:** old status 130 with no scan; new status 0 with the scan (E3). At the question both wait for Enter.
- **Full disk:** with stdout, or both streams, on `/dev/full` after the session, the old launcher ends in 1 with no scan and the new one scans (E5 `out`, `both`). This also exercises the stderr half that the doc lists as "read from the code".

**Evidence:** `S/mut.out`, `S/probe1.out`, `S/probe2.out`, `S/probe4.out`

---

## Claim 17b: "`||` turns errexit off inside the function, so no step in it can end the launcher." / "Paths that could end the launcher before the scan"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:61-63`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers errexit (true) and one path outside it, a stdout whose reader has gone; does not establish how likely that is in real use.
**Legibility-target:** for-author

The errexit mechanism is right. One path remains and is not listed. If stdout is a pipe whose reader has ended, for example `cc-isolated | tee log` with `tee` gone, the first `echo` in the review gets SIGPIPE and kills the launcher. The scan does not run, in old and new alike (E5 `pipe`: status -13, scan False).

The nearest rows do not name it. "Output cannot be written" is marked fixed and speaks of a full disk. "The launcher itself is killed" lists a closed terminal, SIGTERM and SIGKILL. Precise version: "no failed step can end it through errexit", with SIGPIPE added to the killed row.

I found no other path by reading from `:1169` to `:1175`.

**Evidence:** `devcontainer-config/cc-isolated.sh:905`, `:1168-1175`, `S/probe4.out`

---

## Claim 18: The pipe table: "Every pipe in `cc-isolated.sh` was read"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:80-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every pipe and process substitution in the launcher; does not cover pipes inside the scripts it sources.
**Legibility-target:** for-orchestrator-synthesis

I listed every `|` outside comments; each falls in a row of the table:
- **`cut`:** lines 109, 204, 283, 394, 404, 651, 659
- **`sort`:** 162, 163, 167, 206
- **`tr` and `sed`:** 498, 538, 610, 652, 714
- **`grep '^[<>]'`:** 319
- **`scan_vis`:** 750, 755, 1092, 1102
- **the review:** 906-908

`scan_vis` is `LC_ALL=C tr -c '[:print:]\n' '?'` (`devcontainer-config/cc-exit-scan.sh:1131`). `grep -qvE … "$m"` reads a file. Only the old `head -c` stopped early.

**Evidence:** `devcontainer-config/cc-isolated.sh:109-1102`, `devcontainer-config/cc-exit-scan.sh:1130-1132`

---

## Claim 19: GNU `head` does not read past its limit; the second diff runs "over the same index", which only a second launcher could change

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:103`, `:111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed GNU `head` and the index's location; does not cover a person editing the store by hand.
**Legibility-target:** for-orchestrator-synthesis

`{ head -c 200000 >/dev/null; wc -c; }` left exactly the expected 2,488,895 bytes. Both diffs use `d=(diff --cached HEAD …)` (`devcontainer-config/cc-isolated.sh:898`, excerpt; function read), and the index is in `$r/git`, outside the mount.

**Evidence:** `devcontainer-config/cc-isolated.sh:853-866`, `:898-908`, `S/probe1.out`

---

## Claim 20: "The kept copy looks as it did, except that the owner's write permission is added."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:116`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names, kinds and modes of kept entries; does not compare ownership or time stamps.
**Legibility-target:** for-author

The code adds more than write: `chmod -R u+rwX "$r/tree"` (`devcontainer-config/cc-isolated.sh:888`). A mode 000 folder is kept as `drwx------` and a mode 000 file as `-rw-------` (E2 section A). Precise version: the owner's read and write permission, and search permission on folders.

The other statements in the bullet hold: the fault is on main (section K), and long changes used to stop the launch.

**Evidence:** `devcontainer-config/cc-isolated.sh:888`, `S/probe1.out`

---

## Claim 21: Background: earlier tests used short changes and mostly `run`; FP-009, 129, 175, 182; sibling calls in `main` use `||`

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:35`, `:121-133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the entries exist and match in kind, and the call forms; does not cover the "no matches found" pruning grep at line 94.
**Legibility-target:** for-orchestrator-synthesis

On main, 12 of the 13 calls go through `run` (paraphrased — no quote available because this is a count). The four entries are at `docs/failure-patterns.md:152`, `:272`, `:318`, `:325`. The sibling forms are `git_exit_scan … || scan=$?` (`devcontainer-config/cc-isolated.sh:1175`), `fo_launch "$ws" "$pid" || true` and `memory_prepare "$pid" || {`.

**Evidence:** `docs/failure-patterns.md:152`, `docs/failure-patterns.md:272`, `docs/failure-patterns.md:318`, `docs/failure-patterns.md:325`, `devcontainer-config/cc-isolated.sh:1056`, `:1074`, `:1175`

---

## Claim 22: "The install probe does not reach this code: it exits before the review."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:139`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--probe-only` path; does not establish the container-side result, which the doc itself says is owed on the host.
**Legibility-target:** for-orchestrator-synthesis

The probe branch ends in `exit 0` (`devcontainer-config/cc-isolated.sh:1124`), 42 lines before the first review call (`:1166`). E3's `--probe-only` run printed no review output.

**Evidence:** `devcontainer-config/cc-isolated.sh:1118-1125`, `:1166`, `S/probe2.out`

---

## Claim 23: "The config hash covers the launcher itself, so the first launch after this release recreates it."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:140`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hash changing with the launcher and the rebuild branch; assumes the new config is installed and blessed, and does not run a rebuild.
**Legibility-target:** for-orchestrator-synthesis

`enforcement_files` has `echo "cc-isolated.sh"`. With only that file swapped, the hash changes from `37a97675d0121911` to `525bfc9aea890e4c` (E2 section M). `main` then runs `if ! container_config_matches "${dc[@]}"; then` (excerpt; block read), followed by `devcontainer up --remove-existing-container`.

**Evidence:** `devcontainer-config/cc-isolated.sh:105-110`, `:608-612`, `:1132-1135`, `S/probe1.out`

---

## Claim 24: "A `.gitattributes` file with `ident` can hide text from the review. … The owner first has to keep a visible `.gitattributes` line."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `ident` in the same change and in a later one; does not test other converting attributes or the suggested fix.
**Legibility-target:** for-author

The mechanism is right, and the `.gitattributes` line is visible. "First" suggests an earlier, separate keep, and none is needed. With `* ident` and `$Id: HIDDEN-SAMECHANGE $` in one change, the review shows `+* ident` and `+x $Id$`, and one keep leaves the hidden text on disk for the next session.

Once the line is kept, a later change inside `$Id: … $` produces no review at all (E2 section F). Both facts make the gap somewhat larger than the bullet says.

**Evidence:** `devcontainer-config/cc-isolated.sh:903-908`, `S/probe1.out`

---

## Claim 25: "git cannot diff a single file over about 1 GB. … the launch refuses and says what to do. It did not finish before either."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:143` (also `docs/working/plan-2026-12-29-memory-review-large-diff.md:34`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers zero-filled files of 1000M and 1100M in exit mode; the refusal before a session is inferred from the same non-zero return plus test 21.
**Legibility-target:** for-orchestrator-synthesis

At 1000M the new review finishes. At 1100M git says `fatal: unable to generate diff for M.md`; the new review returns 1 and the old launcher ends in 128 (E4).

**Evidence:** `S/probe3.out`, `devcontainer-config/cc-isolated.sh:907`, `:1166`

---

## Claim 26: Memory can change after it was shown; the usage guide does not describe the review; `--stat` has no limit and cannot end the launcher

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:142`, `:144-145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the code paths and a search of the guide; does not run a concurrent writer or a tree with very many files.
**Legibility-target:** for-orchestrator-synthesis

Keep stages again with `mgit "$r" add -f -A -- .` (excerpt of the keep branch; function read). The `--stat` pipe ends in `| cat -v || return 1` (`devcontainer-config/cc-isolated.sh:906`), with no `head`. The guide's only mention of memory is "Credentials and memory persist in" (`guides/cc-isolated-usage.md:221`).

**Evidence:** `devcontainer-config/cc-isolated.sh:906`, `:925-931`, `guides/cc-isolated-usage.md:221`

---

## Claim 27: Test-file comments: `run` turns errexit off; "about 700 KB"; the BROKEN words of `launch`

**Location:** `test/cc-memory.bats:131-137`, `:188-191`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comments against the helpers; does not establish that the stubs match the real devcontainer CLI.
**Legibility-target:** for-orchestrator-synthesis

The launcher has `set -euo pipefail` (`devcontainer-config/cc-isolated.sh:83`), and sourcing it in the test's own shell gives status 141 on main's launcher. 40,000 lines make 708,894 bytes (paraphrased — no quote available because this is arithmetic on the `seq` output). The `count` and `shown` words each trip a different mutant's step, as the comment says.

**Evidence:** `test/cc-memory.bats:131-229`, `devcontainer-config/cc-isolated.sh:83`, `S/mut.out`

---

## Claim 28: The names of the eight new tests

**Location:** `test/cc-memory.bats:117-258`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions; "so a running container loses the memory too" is shown by the unchanged inode only, not in a container.
**Legibility-target:** for-orchestrator-synthesis

All pass at HEAD and all fail on main's launcher. The seven failing-step rows named in the research doc plus the `--stat` row are all present in `for row in ':--stat' … ':add discard'` (`test/cc-memory.bats:242`, excerpt; test read to :250).

**Evidence:** `test/cc-memory.bats:117-258`, `S/m/base.log`, `S/m/old.log`

---

## Claim 29: Commit be9e3941: "Six cases that fail on the current launcher"

**Location:** commit be9e3941
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that commit's tests on main's launcher; three were later renamed from "main:" to "launch:".
**Legibility-target:** for-orchestrator-synthesis

Tests 14 to 19 fail and the other 13 pass.

**Evidence:** `S/m/oldsix.log`

---

## Claim 30: Commit 1fe1614a, `Live-verified: no — … the next release's install probe runs the launcher`

**Location:** commit 1fe1614a
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the probe reaches; does not judge the trailer's validity for the gate.
**Legibility-target:** for-author

The probe does run the launcher, but it exits at `devcontainer-config/cc-isolated.sh:1124`, before the changed code. It would not verify this change. Commit 1fe6d8e3 states this correctly: "the install probe exits before the review".

The rest of 1fe1614a holds. The file grew by 3 lines (+14/-11), and each step that matters has its own return. "Past that size" is corrected in the research doc at line 29.

**Evidence:** `devcontainer-config/cc-isolated.sh:1118-1125`

---

## Claim 31: Commit 1fe6d8e3: the discard change, "the mount fault is on main too", "Size: 184 code lines against main"

**Location:** commit 1fe6d8e3
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour, the count and the commit's own statement that no container was run; does not check its rubric row numbers.
**Legibility-target:** for-orchestrator-synthesis

On main, `mv -- "$r/tree" "$dest"` (main's `devcontainer-config/cc-isolated.sh:889`) moves the folder itself, and a process holding it still sees the memory (E2 section K). 19+16+148+1 = 184. Tests fail each full diff alone (Claim 11).

**Evidence:** `S/probe1.out`, `S/mut.out`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 9** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:38`): "the fix commit" is now two commits. Name both, or the merge commit.

### Mostly Accurate
- **Claim 2** (`devcontainer-config/cc-isolated.sh:890`): if `mkdir` fails, the message names a folder that does not exist. "Anything it moved is in" would hold.
- **Claim 6** (`devcontainer-config/cc-isolated.sh:1172`): after a discard that failed partway, the next launch reviews what is left. That can be nothing, or the kept memory shown as deleted.
- **Claim 10b** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`): Ctrl-C while git stages the tree discards the change; it is not left for the next launch.
- **Claim 17b** (`docs/working/research-2026-12-29-memory-review-large-diff.md:61-63`): a stdout pipe whose reader has gone still kills the launcher before the scan, as on main. Add it to the table.
- **Claim 20** (`docs/working/research-2026-12-29-memory-review-large-diff.md:116`): the kept copy gains read and folder-search permission too, not only write.
- **Claim 24** (`docs/working/research-2026-12-29-memory-review-large-diff.md:141`): no earlier keep is needed; `ident` hides text in the same change that adds it.
- **Claim 30** (commit 1fe1614a): the install probe runs the launcher but not the changed code. Commit 1fe6d8e3 already says so.

### Unverifiable
- **Claim 8** (`docs/working/plan-2026-12-29-memory-review-large-diff.md:18`): needs the orchestrator's token log.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a report in the code-fact-check format covering the branch's checkable claims, with evidence for each verdict."
- **Answered:** All nine points of the brief.
  1. Both comments hold (Claims 1, 3).
  2. The discard moves every entry kind tried. A half-failed move leaves the rest in the tree (Claims 1, 2, 20).
  3. The refusal's advice works through `main` with a stubbed CLI (Claim 5).
  4. The path table's rows are true, but one path is missing (Claims 17a, 17b).
  5. The byte counts are right (Claims 4, 15).
  6. The pipe table is right (Claim 18).
  7. Eight tests fail on main's launcher, and all four `|| return 1` in `memory_review` are pinned (Claims 11, 12).
  8. The dev-cycle claims hold, with one wording fix for `ident` (Claims 22 to 26).
  9. The plan's counts and the family table hold, except the Ctrl-C row (Claims 7, 10a, 10b).
- **Out of scope:** The first pass's rubric and reports, including whether its acknowledged rows A9 to A11 and C1 to C7 still hold; code quality; the exit scan itself.
- **Escalate:** Nothing here is Incorrect. Still open:
  - The container-side check of the discard is owed on the host.
  - Three status lines have no test that pins them (Claim 11).
  - I changed nothing in the worktree. No entry is due in the hallucination log.
