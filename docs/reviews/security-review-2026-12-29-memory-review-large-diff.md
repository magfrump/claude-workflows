Commit: 70bc3ec8

# Security Review — fix/memory-review-large-diff (last pass)

**Scope:** `git diff main...HEAD`, full branch
**Date:** 2026-12-29
**Based on:** fact-check r1 and r2 of this pass, as pasted in the shared context

**Merge view:** Finding 1 should be fixed before the merge; the orchestrator's planned edit fixes it. Nothing else needs to block. Findings 2 to 4 have small fixes on lines that are already being edited, and I recommend taking them in the same commit.

**The two planned edits are sound, but they leave one hang open.**
- `head -c "$max" && cat`: with `head` stubbed to fail, HEAD prints "memory: kept." and commits. With the edit, the review returns 1.
- `git -C "$r"`: this ends the hang on a FIFO in the launcher's current folder. It does not end the hang inside `memory_discard` (Finding 2), because `checkout-index` moves itself into the work tree, which is the mounted folder.
- All 22 tests in `test/cc-memory.bats` pass with both edits. They also pass with my two additions from Findings 2 and 4.
- `-C` would break a relative `CC_MEMORY_ROOT`. From reading, `memory_prepare` should then fail and refuse the launch. I did not run that case.

## Trust Boundary Map

```
B1: [session writes /claude-memory]             → [memory_review: find, git add, shown diff, answer] → [HEAD, loaded by next session]
B2: [live container process, during the review] → [memory_discard: chmod, mv out, refill, mv in]     → [host files; mounted folder] (moved)
B3: [checkout files in the launcher's cwd]      → [git attribute lookup in mgit]                     → [review finishes; exit scan starts]
B4: [memory_review status]                      → [`||` handlers in main]                            → [claude starts / git_exit_scan runs] (new)
```

```
S1: memory tree contents and names       — runtime-mutable — UNTRUSTED for all sinks (written by the session)
S2: memory tree while the host works     — runtime-mutable — UNTRUSTED for path resolution, open() and refill
S3: .gitattributes in the launcher's cwd — runtime-mutable — UNTRUSTED for availability and for what git shows
S4: ROOT/git, ROOT/discarded             — host-only       — trusted for write targets (outside the mount)
S5: CC_MEMORY_ANSWER, CC_MEMORY_ROOT     — operator env    — trusted
```

The session writes the memory tree. It can also leave a process running in the container that keeps changing the tree while the host reviews it. The branch moves B2: the mounted folder now stays in place while the host empties and refills it. The design assumes that git never reads or writes through that folder during the refill. The write half holds. The read half does not (Finding 2).

## Findings

#### 1. A failed `head` is ignored, so "keep" can commit a change that was not shown

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:911`
**Boundary:** B1, B4
**Move:** 3 (error path)
**Confidence:** High for the mechanism, Low for how often it happens
**Origin:** this branch. **Blocks merge:** yes; the planned edit fixes it.
**Legibility-target:** for-author

Evidence: `mgit "$r" "${d[@]}" | cat -v | { head -c "$max"; cat >/dev/null; } || return 1`. The group returns `cat`'s status, so a `head` that fails to write is lost, and the review goes on to ask about a change nobody saw. On main, `head` was the last command in the pipe, so its failure ended the launcher. I stubbed `head` to exit 1 and answered keep: HEAD printed "memory: kept.", and the edited copy printed `RET 1`.

**Recommendation:** Make the planned change to `&&`. Add a test row with a failing `head`.

#### 2. A live process can hang the discard with a FIFO named `.gitattributes`, so the exit scan does not start

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:891`
**Boundary:** B2, B4
**Move:** 4 (check to use), 11 (bypass)
**Confidence:** High
**Origin:** this hang site is new on this branch. The same process also hangs main, so the exposure is not new. **Blocks merge:** no, but fix it now.
**Legibility-target:** for-author

Evidence: `mgit "$r" checkout-index -a --prefix="$dest.new/"`. The prefix redirects the writes, but git still runs inside `$r/tree` and reads `.gitattributes` there. My probe ran a loop of `mkfifo "$R/tree/.gitattributes"`. The review printed "cannot vouch for", moved the tree aside, then hung until `timeout` ended it. The mounted folder was left without the kept memory.

This needs no exact timing: the loop puts the FIFO back after the first move. With no one at the terminal, `git_exit_scan` never runs. From the code, Ctrl-C at the terminal should end the wait and let the scan run. The research doc admits a FIFO planted after the check only for `git add`, not for the discard.

**Recommendation:** Give git the host-only folder as its work tree: `mgit "$r" --work-tree="$dest.new" checkout-index -a`. A later `--work-tree` overrides the one in `mgit`, and the line gets no longer. With this, the same probe finished with status 0 and refilled the folder, and all 22 tests passed.

#### 3. A FIFO named `.gitattributes` in the checkout hangs the review when the launcher starts from there

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:851-863` (`mgit`), reached from `:907-911`
**Boundary:** B3, B4
**Move:** 1, 2
**Confidence:** High
**Origin:** main already has it. **Blocks merge:** no; the planned edit fixes it.
**Legibility-target:** for-author

`git diff --cached` does not move into the work tree, so it reads attributes from the launcher's current folder. That folder is often the checkout, which the session can write. No live process is needed: one FIFO left in the checkout plus any memory change holds the review, and so the exit scan. The probe hung on main and on HEAD, and finished with `-C "$r"`. The edit also stops an ordinary `.gitattributes` in the checkout from affecting how the memory diff is made.

**Recommendation:** Make the planned change. Add a test that runs the review from a folder holding such a FIFO.

#### 4. The move back in can stop at an `mv` question

**Severity:** Low
**Location:** `devcontainer-config/cc-isolated.sh:891`
**Boundary:** B2
**Move:** 3, 4
**Confidence:** High
**Origin:** this branch. **Blocks merge:** no.
**Legibility-target:** for-author

If a live process puts back a read-only file with a kept name, and stdin is a terminal, `mv` asks `replace '…/tree/a.md', overriding mode 0444 (r--r--r--)?`. The owner has just answered the review and may not expect a second question, and the exit scan waits for the reply. My probe gave no answer: the planted file stayed, `rmdir` failed, and the discard correctly reported that it did not finish. It is Low because the question is visible, a reply ends it, and `mv` asks only when stdin is a terminal.

**Recommendation:** Use `mv -f -t "$r/tree"` in the second move. With it, the kept file replaced the planted one with no question.

#### 5. A live process can add or change memory after the review or the discard

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:889-892`, `:926`
**Boundary:** B1, B2
**Move:** 4
**Confidence:** High
**Origin:** main already has it (rubric A11). **Blocks merge:** no.
**Legibility-target:** for-orchestrator-synthesis

The acknowledgement still holds. In the Finding 2 probe with the fix applied, the discard reported success while a planted `.gitattributes` was back in the folder. "Keep" also runs `git add` again after the diff was shown, with no second check for special files, so it can commit something nobody saw. The branch does not make this worse: on main the container kept the whole discarded folder.

**Recommendation:** Keep the filed follow-up to pause the container during the review. It is the one fix that covers this whole class. Another check after the move would lose the same race.

#### 6. Other open rows on "can unreviewed memory be loaded, or the scan held up"

**Severity:** Medium (A9, A10); Low (C5)
**Location:** `devcontainer-config/cc-isolated.sh:906-912`
**Boundary:** B1
**Move:** 2, 8
**Confidence:** Medium (read, not run again)
**Origin:** A9 and C5 are on main. A10: main could not finish a change past the limit, so a keep that includes unshown bytes is newly reachable here, by design of the brief. **Blocks merge:** no.
**Legibility-target:** for-orchestrator-synthesis

- **A9** (`ident` in a `.gitattributes` hides text): still true. `-C "$r"` does not change it, because the file is in the memory tree.
- **A10** (keep accepts bytes that were not shown): the exact amount is printed before the question and the default is discard. The acknowledgement holds.
- **C5** (a very large file holds up the review): git still reads the whole file in `git add`, so a huge sparse file can delay the exit scan for a long time.

**Recommendation:** Keep the filed follow-ups. For A9, use the host-only `info/attributes` line that the research doc already proposes.

## Untested bypass candidates

- **A process whose current folder, or open handle, is in a subfolder that the discard moves out of the mount.** It could try `..` to reach `discarded/` and the host store. Current Linux kernels are meant to refuse that lookup across a bind mount. I had no container to test it in. Add it to the host check that is already owed.
- **A swap between `find` and `chmod` (line 889).** `chmod` follows a link swapped in at that moment. From the code, it can only add the owner's own permissions to a file the owner has, as rubric A13 says. I did not run the race.
- **A FIFO planted between the special-file check and `git add`, or before `git commit`.** The window is narrow, and the research doc lists it for `git add`. Not run. Pausing the container covers it.
- **A store on a file system where the move is a copy, not a rename.** The tree and `discarded/` share a parent, so this needs an unusual mount. Not run.

## Endorsement Claims

- **Claim:** With a live process replanting links at `tree/a.md` and `tree/sub` that point to an outside folder, the discard wrote nothing to that folder in 10 of 10 tries.
  **Location:** `devcontainer-config/cc-isolated.sh:888-894`
  **Evidence:** executed
  **Verified:** 10 runs on HEAD; each returned non-zero with the outside folder empty.
  **Not verified:** the same race through a real container bind mount.
  **route: code-fact-check**
- **Claim:** A memory file edited to the same size with its modification time restored is still shown for review.
  **Location:** `devcontainer-config/cc-isolated.sh:906-911`
  **Evidence:** executed
  **Verified:** the diff showed `-kept` / `+evil`, and the discard brought back `kept`.
  **Not verified:** the same edit through a container mount that reports file times differently.
  **route: code-fact-check**
- **Claim:** A memory file the host cannot read leads to a discard, even when the answer is keep.
  **Location:** `devcontainer-config/cc-isolated.sh:906`
  **Evidence:** executed
  **Verified:** a file with mode 000 and answer `k` gave "could not stage the tree; discarding it", and the tree went back to the kept files.
  **Not verified:** a file that becomes unreadable between the shown diff and the second `git add` at `:926`.
  **route: code-fact-check**
- **Claim:** In `main`, a non-zero `memory_review` before the session leads to `exit 1`, and after the session it leads on to `git_exit_scan`.
  **Location:** `devcontainer-config/cc-isolated.sh:1165-1174`
  **Evidence:** read-static
  **Verified:** I read both `||` handlers and the lines after them. The branch's launch tests cover both, and they passed in my patched copies.
  **Not verified:** a review step that hangs and so returns no status (Findings 2 and 3).
  **route: code-fact-check**

### Primitive sweep

Primitive: host commands that open, move or change paths in the mounted tree

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-isolated.sh:889` find, chmod | S2 | `-type d`, not recursive | listed as untested; adds owner permissions only |
| `cc-isolated.sh:890` mv out | S1, S2 | rename; does not follow links | cleared; run with links |
| `cc-isolated.sh:890` read-tree | S4 | touches the index only | cleared |
| `cc-isolated.sh:891` checkout-index | S2 | writes go to S4; attributes are read from S2 | Finding 2 |
| `cc-isolated.sh:891` mv in | S2 | rename; refuses a folder over a link | Finding 4; no write outside |
| `cc-isolated.sh:905-906` find, first git add | S1, S2 | special-file check first | Finding 6; race listed as untested |
| `cc-isolated.sh:907-911` diffs | S1, S3 | `--text`, `--no-textconv`, `cat -v` | Findings 1, 3, 6 |
| `cc-isolated.sh:926` second add, commit | S2 | none after the answer | Finding 5 |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence | Origin | Blocks |
|---|---|---|---|---|---|---|---|
| 1 | Failed `head` ignored; keep commits unshown text | Medium | B1, B4 | `cc-isolated.sh:911` | High / Low likelihood | branch | yes |
| 2 | Discard hangs on a replanted FIFO | Medium | B2, B4 | `cc-isolated.sh:891` | High | new site; exposure on main | no, fix now |
| 3 | FIFO in the checkout hangs the review | Medium | B3, B4 | `cc-isolated.sh:851-863` | High | main | no, fix planned |
| 4 | `mv` can ask a second question | Low | B2 | `cc-isolated.sh:891` | High | branch | no |
| 5 | Live process changes memory after review | Medium | B1, B2 | `cc-isolated.sh:889-892`, `:926` | High | main | no |
| 6 | Open rows A9, A10, C5 | Medium / Low | B1 | `cc-isolated.sh:906-912` | Medium | A9, C5 main; A10 by design | no |

### Overall Assessment

The refill beside the mounted folder does its main job: in my tries a live process could not make the host write outside the store, and a discard that was interfered with failed with a message and refused the launch. The weak point is that git still *reads* from the mounted folder during the refill, which lets a live process hold up the exit scan. A change of work tree on the same line fixes that. The most important step is to make the two planned edits plus `--work-tree="$dest.new"` and `mv -f`, then run the tests. What then remains comes mostly from one cause, a container that keeps running during the review, and it has a filed follow-up. Beyond the findings above, there are no findings within the code paths read; endorsement claims are pending execution verification.

Probe files are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/sec-p3`: the probe script is `p.sh`, and the launcher copy with all four edits is `fix2/cc-isolated.sh`. Two small `h.*` folders are left there because a command that included their removal was blocked. No probe process is still running, and I changed nothing in the worktree.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the security-reviewer skill, with "Commit: <HEAD short sha>" as the first line."
- **Answered:** whether unreviewed memory can be loaded (Findings 1, 5, 6); whether the exit scan can be skipped or held up (Findings 2, 3, 4, 6); whether the discard holds against what a session leaves, a live process included (writes outside: held in 10 of 10 tries; hang: Finding 2); whether the two planned edits are sound (yes, but not enough for Finding 2). The `Commit:` line comes before the title because the brief asks for it.
- **Out of scope:** the accuracy of the docs, performance, and the inside of `git_exit_scan`.
- **Escalate:** the owed host check in a real container should also try `..` from a folder that the discard moved out of the mount.
