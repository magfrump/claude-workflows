Commit: 1fe1614a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-memory-review-large-diff (branch fix/memory-review-large-diff)
**Scope:** `git diff main...HEAD`: launcher comments and messages, test names and comments, the research, plan and pre-mortem docs, and the three commit messages
**Checked:** 2026-12-29
**Total claims checked:** 28 (25 numbered; 3, 13 and 18 are split)
**Summary:** 14 verified, 8 mostly accurate, 0 stale, 4 incorrect, 2 unverifiable
**Replication:** k=1 (loop pass, decision 031)

**No Incorrect verdict refutes the fix's main behavior.** All four are doc statements. The two that matter most to the merge:
- The docs say tests cover a failure of the *shown* diff. They do not (claims 7, 13b).
- The ERROR line's advice may not give an empty memory while the container is still running (claim 3b).

**Execution provenance (shared by every `executed` claim).** `$S` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/fc-p1`. All scripts ran with cwd `$S`. `$S/old` is `git archive main` plus the new test file; `$S/new` is `git archive HEAD`. No probe process was left running, and the worktree is clean.

| Log | Command | Exit | UTC time |
|---|---|---|---|
| L0: `$S/bats-{old,new,mutA,mutB,mutC}.txt` | `bash setup.sh`, which runs `bats test/cc-memory.bats` in each tree | old 1, new 0, mutA 0, mutB 0, mutC 1 | 2026-12-30T00:23:01Z |
| L1: `$S/probe-out.txt` | `bash probe.sh` | 0 | 2026-12-30T00:23:07Z |
| L2: `$S/probe2-out.txt` | `bash probe2.sh` | 0 | 2026-12-30T00:23:49Z |
| L3: `$S/probe3-out.txt` | `bash probe3.sh` | 0 | 2026-12-30T00:24:19Z |
| L4: `$S/probe4-out.txt` | `bash probe4.sh` | 0 | 2026-12-30T00:24:44Z |

---

## Claim 1: "main calls it with `||`, which turns errexit off in here: a step that fails must return non-zero."

**Location:** `devcontainer-config/cc-isolated.sh:894-896`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both callers and each git, find and discard step of `memory_review`; does not establish that `main`'s own handler line survives an unwritable stderr (claim 14), or that tests pin each return (claim 7).
**Legibility-target:** for-orchestrator-synthesis

Both callers use `||`: `memory_review "$pid" start || { echo "ERROR: ...` and `memory_review "$pid" exit || echo "memory: ...`.

These steps return non-zero directly:
- the `--stat` diff, the count, the shown diff and the main `read-tree`, each with `|| return 1`
- every `memory_discard`, whose status is the function's own (`memory_discard "$r"; return`, or the last command of the `case`)

These failures are not returned, and each is safe:
- `find`: `|| odd=${odd:-$r/tree}` leads to a discard.
- `diff --cached --quiet`: an error falls through to the `--stat` diff. L2: `quiet new: status=0 scan=RAN`.
- `read-tree` after a failed `add` or commit: `memory_discard` runs it again, `mgit "$r" read-tree HEAD && mgit "$r" checkout-index -a -f || return 1`.

With each step broken after a session (L2), `failstat`, `readtree`, `discard`, `commit` and `adddisc` all give `status=0 scan=RAN` on the new launcher and `scan=no` on the old. When only the shown diff fails, L4 gives `new: review returned 1`.

**Evidence:** `devcontainer-config/cc-isolated.sh:886-934`, `$S/probe2-out.txt`, `$S/probe4-out.txt`

---

## Claim 2: "cat: an unread pipe ends in 141", with the notice "the last N of its TOTAL bytes are not shown above"

**Location:** `devcontainer-config/cc-isolated.sh:908-910`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at 199,999, 200,000, 200,001 and 749,023 bytes; does not establish that bytes equal characters on screen, or that the `--stat` list is limited.
**Legibility-target:** for-author

The condition is `[ "$total" -le "$max" ] || echo "memory: this change is too long ..."`. Results from L1:
- 199,999 and 200,000 bytes: no notice, and output identical to the old launcher.
- 200,001 bytes: `the last 1 of its 200001 bytes are not shown above.`
- 40,000 lines: `the last 549023 of its 749023 bytes`.

**Evidence:** `devcontainer-config/cc-isolated.sh:907-910`, `$S/probe-out.txt`

---

## Claim 3a: "the memory review did not finish, so nothing was started."

**Location:** `devcontainer-config/cc-isolated.sh` (`main`, the `memory_review "$pid" start` line)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the Claude session starts; does not establish that no container is running. One is.
**Legibility-target:** for-author

No session starts: L2 gives `new status 1` with the ERROR line. But `main` has already run `devcontainer up "${dc[@]}"`, the probes and `finish_probe` before the review, and nothing stops the container on this path. The precise wording is "so Claude was not started".

**Evidence:** `devcontainer-config/cc-isolated.sh` (`main`, from `devcontainer up` to the review; read whole), `$S/probe2-out.txt`

---

## Claim 3b: "To launch with an empty memory, move $(memory_root "$pid") aside."

**Location:** `devcontainer-config/cc-isolated.sh` (same line)
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the host half (`memory_prepare` builds a new empty store and the review then passes); does not establish what the already-running container sees at `/claude-memory`.
**Legibility-target:** for-orchestrator-synthesis

**The host half holds.** After `mv` of the named folder, `memory_prepare` and `memory_review p1 start` give `review 0` and an empty tree (L1).

**The container half probably fails in the usual case.**
- The mount is `"source=${localEnv:CC_MEMORY_DIR},target=/claude-memory,type=bind"` (`devcontainer-config/devcontainer.json:83`).
- The refusal leaves that container running (3a), and the launcher itself says "`devcontainer up` never rebuilds an existing container".
- On Linux a bind mount follows the directory, not its path. After the move, a running container would still show the moved-aside, unreviewed memory while the host reviews the new empty folder.

If so, the advice leads to a session on unreviewed memory. It would need "and stop or recreate the container".

The start-mode discard (`mv -- "$r/tree" "$dest"` after `devcontainer up`) has the same shape. That code is on main already, so it is not from this branch.

**Blocker:** no container runtime here, and `unshare -rm` is refused ("Operation not permitted"). To verify, on the host: move the folder while the container is up, relaunch, and list `/claude-memory`.

**Evidence:** `devcontainer-config/devcontainer.json:83`, `devcontainer-config/cc-isolated.sh:867-883`, `$S/probe-out.txt`

---

## Claim 4: "about 14 lines changed, 3 lines of growth" and "~125 lines" of tests

**Location:** `docs/working/plan-2026-12-29-memory-review-large-diff.md:13-14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers line counts only; does not establish the context-cost estimates in the same doc.
**Legibility-target:** for-automated-gate

`git diff --numstat main...HEAD` gives `14 11 devcontainer-config/cc-isolated.sh` (1184 to 1187 lines) and `126 1 test/cc-memory.bats`. The same figure in the fix commit ("The file grows by 3 lines") is right. S8 does say "no growth of the 500-plus-line files (`cc-isolated.sh`, `install.sh`)".

**Evidence:** `docs/constraints.md:29`, `devcontainer-config/cc-isolated.sh:1-1187`

---

## Claim 5: "the call in `main` handles every status; one test row per step"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the statuses `memory_review` returns; does not establish a separate test for every step.
**Legibility-target:** for-author

Every returned status is handled (claim 1). The test rows are `':--stat' ':--no-textconv' ':read-tree' 'd:discard' 'k:commit discard' ':add discard'`:
- The count and the shown diff share one row, and only the count is reached (claim 7).
- The unreadable folder has a test of the function, not a `main` row.

**Evidence:** `test/cc-memory.bats:163-228`, `$S/probe2-out.txt`

---

## Claim 6: "Ctrl-C during the review after a session | Yes: the review returns, and the scan runs"

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Ctrl-C while the change prints and at the keep/discard prompt; does not establish Ctrl-C during `git add` or commit.
**Legibility-target:** for-author

While printing (SIGINT to the process group, L2):
- Old: `status 130 scan False`.
- New: `status 0 scan True`, with "the review did not finish".

At the prompt on a terminal (L3), Ctrl-C alone does not make the review return: `new scan after Ctrl-C alone: False`. The prompt keeps waiting under `trap ':' INT`. After Enter it discards and the scan runs. The old launcher does the same, so this is not a regression.

**Evidence:** `devcontainer-config/cc-isolated.sh:917-919`, `$S/probe2-out.txt`, `$S/probe3-out.txt`

---

## Claim 7: "`|| return 1` on each diff and on `read-tree`, with a `main` test for each."

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:29`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which returns the test file pins; does not dispute that the returns exist and work (claim 1).
**Legibility-target:** for-orchestrator-synthesis

The returns exist. The tests do not cover each one. Breaking `--no-textconv` fails the count first (`total=$(...) || return 1`), so the shown diff's own return is never reached.

Mutations (L0):
- mutA, shown diff changed to `|| true`: **all 19 tests pass**.
- mutB, count changed to `|| true`: **all 19 tests pass**.
- mutC, `read-tree` changed to `|| true`: test 18 fails, as it should.

mutA is the very failure narrative 2 describes. With only the shown diff failing and the answer keep, L4 prints `mutA: memory: kept.` with no diff above it. The real code returns 1 there.

Fix: add a test that fails only the second full diff, or correct the sentence.

**Evidence:** `test/cc-memory.bats:218-236`, `$S/bats-mutA.txt`, `$S/bats-mutB.txt`, `$S/bats-mutC.txt`, `$S/probe4-out.txt`

---

## Claim 8: the other family rows (step fails before the question; launch refused; imitation lines; a keep stages the tree again; harmful line past the shown part)

**Location:** `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:15-16`, `:18-19`, `:21-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the order of steps, the refusal and the restaging; does not establish that every line of shown text has a diff prefix (git header and `\ No newline` lines do not), or that an owner reads the notice.
**Legibility-target:** for-author

- All four `return 1` lines come before the question (`cc-isolated.sh:906-911` against `:916-919`).
- The refusal ran: `new status 1`, no session (L2).
- The notice prints after the diff and before the prompt.
- Keep runs `mgit "$r" add -f -A -- . && mgit "$r" commit`, so it does stage again.
- The prompt says `default discard`.

**Evidence:** `devcontainer-config/cc-isolated.sh:902-934`, `$S/probe2-out.txt`

---

## Claim 9: the six named tests "fail there and pass after the fix"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:10`; also commit be9e3941, "Six cases that fail on the current launcher"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pass and fail on the main and HEAD launchers; does not establish what each test pins (claim 7).
**Legibility-target:** for-automated-gate

Old: `not ok` 14 to 19, 13 ok. New: 19 of 19 ok. The launcher at 959e6d5b is identical to main's (`git diff --quiet` exit 0).

**Evidence:** `$S/bats-old.txt`, `$S/bats-new.txt`

---

## Claim 10: the before/after table and "749,023 bytes as shown"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:12-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 12 rows on both launchers; does not establish sizes just past the limit (claim 24).
**Legibility-target:** for-orchestrator-synthesis

All 24 runs match (L1). At 40,000 lines the old launcher gives `status=141` with no `memory:` line in all six cases, and the new one gives `status=0`, the notice and the stated result. The size reads `749023`.

**Evidence:** `$S/probe-out.txt`

---

## Claim 11: "called the review only through bats' `run`, which turns errexit off, and only with short changes. That is why no test caught this."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:33`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test file on main; does not dispute "only with short changes", which is true and is enough to explain the miss.
**Legibility-target:** for-author

Two calls on main contradict "only through `run`, which turns errexit off":
- The discard test calls it directly: `CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null`.
- The FIFO test uses a fresh shell with errexit on: `run timeout 20 bash -c 'source "$1"; memory_review p1 start'`.

Low impact. The fix is to say "mostly", or to give only the short-change reason.

**Evidence:** `test/cc-memory.bats:47-49`, `test/cc-memory.bats:102-106` (both unchanged from main)

---

## Claim 12: "A change under the limit prints what it printed before."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:38`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers six 8,000-line cases and the 199,999 and 200,000 byte cases; does not cover trees with an odd file, whose message text did change ("symlink, special file, .git or unlistable folder").
**Legibility-target:** for-author

`cmp` of old and new output is equal in all eight cases, with the timestamped discard path normalised (L1). The bracketed source "[observed: the boundary test ...]" is loose: that test checks only that `xEND` is shown and "not shown" is absent. The byte comparison is mine.

**Evidence:** `$S/probe-out.txt`, `test/cc-memory.bats:149-161`

---

## Claim 13a: a failed `git diff`, before and after; "The new reader ... does not hide git's status: `pipefail` is still on"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:44-46`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a git failure in each of the three diffs, before and after a session; does not establish which test pins it (13b).
**Legibility-target:** for-orchestrator-synthesis

- **Before:** `old status 128` with no launcher message, and after a session `failstat old: status=128 scan=no` (L2).
- **After:** before a session, `new status 1` with the ERROR line. After one, "memory: the review did not finish; the next launch reviews again." and then "exit scan ran".
- The shown diff failing alone returns 1 (L4), so `head` plus `cat` does not hide it.

**Evidence:** `$S/probe2-out.txt`, `$S/probe4-out.txt`, `devcontainer-config/cc-isolated.sh:906-908`

---

## Claim 13b: "Tests: 'main: the exit scan runs ...' and 'main: a review that fails before the session ...'" as proof about the new reader

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:46`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the two cited tests reach the `head`/`cat` pipe with a failing git; does not dispute the behavior itself (13a).
**Legibility-target:** for-orchestrator-synthesis

Both tests break `--no-textconv`, so the review returns at the count line and never reaches the new reader. mutA, which hides exactly this status, passes both tests. Same root as claim 7: one added test fixes both.

**Evidence:** `test/cc-memory.bats:218-236`, `$S/bats-mutA.txt`

---

## Claim 14: "Paths that could end the launcher before the scan" (is the table complete?), with "no step in it can end the launcher"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:59-71`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers completeness of the list for the code between the session and `git_exit_scan`; does not cover a failed fork or an exhausted host.
**Legibility-target:** for-orchestrator-synthesis

The sentence about steps inside the function is right. Every row I ran is true (claims 1, 6, 10, 15). Two paths are missing from the table:

- **In the new code: the handler line itself.** `memory_review "$pid" exit || echo "memory: ..." >&2` ends in an `echo` that errexit does cover. If the review fails and stderr cannot be written, the launcher ends before the scan. L3: `new after-session err unwritable, broken='--stat': status=1 scan=no`, and the same with stdout and stderr both unwritable and nothing else broken. This needs, for example, output redirected to a full disk. The old launcher also ended there.
- **In the old code: stdout alone unwritable.** Old `scan=no`, new `scan=RAN`. The branch fixes this without listing it.

The session in the container does not directly control either condition. A trailing `|| true` on that line would close the first. Whether that is worth it is the author's call.

**Evidence:** `devcontainer-config/cc-isolated.sh` (`main`, the `memory_review "$pid" exit` line), `$S/probe3-out.txt`

---

## Claim 15: the unlistable folder: `find` exits 1, the assignment ended the launcher, git only warns, the tree is now moved aside

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:69`; also `docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:20` and the fix commit's third bullet
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sub-folder modes 000, 300, 100, 400 and 600 as non-root; does not cover the memory folder itself (claim 21).
**Legibility-target:** for-author

- **Modes 000, 300, 100:** `find=1`, git prints `warning: could not open directory 'sub/': Permission denied` and exits 0. Old `status=1` with no message; new `status=0`, "cannot vouch", tree under `discarded/`, even with the answer keep.
- **Modes 400 and 600:** `find=0` but `git add` fails, and both launchers discard.

The message names the whole tree (`(tree)`), not the folder at fault.

**Evidence:** `devcontainer-config/cc-isolated.sh:902`, `$S/probe-out.txt`

---

## Claim 16: "Every pipe in `cc-isolated.sh` was read", and the reader table

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:77-87`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every single-`|` line in the file; does not cover pipes in the files it sources, apart from `scan_vis`.
**Legibility-target:** for-author

Every safe/unsafe verdict given is right, and I found no other reader that can stop early. The list has gaps:
- **`sha256sum` is missing as a reader.** It reads a pipe in `printf '%s' "$1" | sha256sum | cut -c1-12` and in four other places (`:204`, `:394`, `:404`, `:651`, `:659`). It is safe: it reads to the end.
- **`cut` "after ... `readlink`" is wrong.** That line is `printf '%s' "$(readlink "$f")" | sha256sum | cut -d' ' -f1` (`:204`), so `cut` follows `sha256sum`.
- The `tr` readers for the container's config hash and fingerprint (`:610`, `:652`, `:714`) are not in the "Where" column. They are safe.

`scan_vis` is a `tr`, as stated: `LC_ALL=C tr -c '[:print:]\n' '?'`.

**Evidence:** `devcontainer-config/cc-isolated.sh:109`, `:162-167`, `:204-206`, `:283`, `:319`, `:394`, `:404`, `:498`, `:538`, `:610`, `:651-659`, `:714`, `:750-755`, `:906-908`, `devcontainer-config/cc-exit-scan.sh:1130-1132`

---

## Claim 17: "`head` may read past its limit on a pipe; GNU's does not"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers GNU coreutils 9.1 here; does not establish what other `head` versions do, or the "nothing promises it" part.
**Legibility-target:** for-author

`seq 1 100000 | { head -c 200000; wc -c; }` leaves 388,895 of 588,895 bytes, exactly the remainder (L1).

**Evidence:** `$S/probe-out.txt`

---

## Claim 18a: "`awk` versions differ on very long lines"; a very large shell variable "can end the shell"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:102-104`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond noting that both claims concern other tools and hosts; does not affect the decision, which rests on other reasons.
**Legibility-target:** for-author

Only one `awk` (mawk) is here, and the web is out of bounds. To verify, compare several awk versions and exhaust memory in a bounded shell (paraphrased — no quote available because the claims are about external tools, not repo code).

**Evidence:** `docs/working/research-2026-12-29-memory-review-large-diff.md:102-104`

---

## Claim 18b: "a second `git diff` over the same index, which cannot change between the two runs because the index is staged once"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:108`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers one launcher on a project; does not hold for two launchers on the same project at once.
**Legibility-target:** for-author

Within one review the index is written only at `mgit "$r" add -f -A -- .` and again at `read-tree HEAD`, after both diffs. A session writing files cannot reach it, since the index is in the host-only `git` folder. A second launcher on the same project shares `$r/git` and could restage or reset the index between the two diffs. I found no lock across the review. "Cannot" should be "does not, unless a second launcher reviews the same project".

**Evidence:** `devcontainer-config/cc-isolated.sh:849-863`, `:903-911`

---

## Claim 19: the failure-pattern references (FP-009, FP-129, FP-175, FP-182)

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:117-125`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each entry exists and describes the stated class; does not establish that no other entry applies.
**Legibility-target:** for-automated-gate

Examples: `FP-009 ... sigpipe-exit-141-no-output-jq-sort-head` (`docs/failure-patterns.md:152`) and `FP-175 ... echo-pipe-grep-q-sigpipe-141-under-pipefail` (`:318`).

**Evidence:** `docs/failure-patterns.md:152`, `:272`, `:318`, `:325`

---

## Claim 20: "The sibling calls in `main` ... already handle a status with `||`."

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:129`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three calls named; does not say every call in `main` does this.
**Legibility-target:** for-author

All three are there: `git_exit_scan "$ws" "$git_before" "$lws" || scan=$?`, `fo_launch "$ws" "$pid" || true`, and `memory_prepare "$pid" || { echo "ERROR: ...`.

**Evidence:** `devcontainer-config/cc-isolated.sh` (`main`, read whole)

---

## Claim 21: memory folder itself unreadable: "the next launch refuses and names the folder to move, but the owner has to change its permissions first"

**Location:** `docs/working/research-2026-12-29-memory-review-large-diff.md:133`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `tree` at mode 000 on this Linux filesystem as its owner; does not cover a tree owned by another uid, or the running-container problem in claim 3b.
**Legibility-target:** for-author

The first parts hold: the discard fails (`mv: cannot move ... Permission denied`) and the review returns non-zero in both modes. The last part does not. The ERROR line names `$(memory_root "$pid")`, the parent of `tree`, and that folder moves without any permission change: `mv of the named folder, no chmod: 0`, after which `memory_prepare` and the review succeed (L1). The "needs a decision about changing permissions" note rests on this.

**Evidence:** `devcontainer-config/cc-isolated.sh:886-892`, `$S/probe-out.txt`

---

## Claim 22: "bats' `run` turns errexit off ... These run it as a launch does"

**Location:** `test/cc-memory.bats:115-117`; also the `launch` comment at `:171-174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shell options and the stubs of the two helpers; does not establish that the stubs match real container behavior.
**Legibility-target:** for-author

`review()` runs `bash -c 'source "$1"; memory_review p1 "$2"; echo "went on"'`, and the launcher has `set -euo pipefail` at `:83`. The old launcher fails these tests, so errexit is on in them. In `launch`, `broken` is set at the start or after the stubbed session, as the comment says.

**Evidence:** `test/cc-memory.bats:118-122`, `test/cc-memory.bats:171-206`, `devcontainer-config/cc-isolated.sh:83`, `$S/bats-old.txt`

---

## Claim 23: "about 800 KB"

**Location:** `test/cc-memory.bats:120`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the size of the generated file; does not affect what the test shows.
**Legibility-target:** for-author

The file is 708,894 bytes and the shown diff 749,023 (L1). "About 700 KB" is closer.

**Evidence:** `$S/probe-out.txt`

---

## Claim 24: "Past that size the pipe ended in 141, and errexit ended the launcher with no message"

**Location:** commit 1fe1614a, body; same claim at `docs/working/research-2026-12-29-memory-review-large-diff.md:65`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old launcher from about 200 KB to 400 KB, six runs a size; does not establish an exact threshold.
**Legibility-target:** for-author

Well past the limit it is always 141. Just past it, the result varies from run to run (L2):
- file of 201,889 bytes: `0 141 0 141 0 141`
- file of 222,090 bytes: `0 0 0 141 141 141`
- file of 262,494 bytes and up: always 141

When it ended in 0, the old launcher cut the text and asked with no notice. That is a second old fault, which the branch also fixes. Precise version: "well past that size; just past it, sometimes, and otherwise the cut was silent".

**Evidence:** `$S/probe2-out.txt`

---

## Claim 25: "Live-verified: no ... the next release's install probe runs the launcher"

**Location:** commit 1fe1614a, trailer
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `--probe-only` runs; does not establish whether the commit gate accepts the trailer.
**Legibility-target:** for-orchestrator-synthesis

The probe runs the launcher, but not the changed code. `main` leaves at `if [ "$action" = "probe" ]; then ... finish_probe "$ws" "${dc[@]}"; exit 0`, before either `memory_review` call. A passing install probe therefore says nothing about this fix; an ordinary launch and exit with a changed memory would. `install.sh` also does not run the probe itself: it prints `cc-isolated --probe-only <repo>` as a next step.

**Evidence:** `devcontainer-config/cc-isolated.sh` (`main`, the `action = probe` block; read), `devcontainer-config/install.sh:624-634`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:29`): not every diff's return has a test. Removing the shown diff's `|| return 1` passes all 19 tests. Add a test that fails only the second full diff.
- **Claim 13b** (`docs/working/research-2026-12-29-memory-review-large-diff.md:46`): the cited tests stop at the count and never reach the new reader. The same added test fixes it.
- **Claim 21** (`docs/working/research-2026-12-29-memory-review-large-diff.md:133`): no permission change is needed to move the folder the ERROR line names.
- **Claim 11** (`docs/working/research-2026-12-29-memory-review-large-diff.md:33`): two old calls were not errexit-off `run` calls. Short changes alone explain the miss.

### Stale
- None.

### Mostly Accurate
- **Claim 3a** (`devcontainer-config/cc-isolated.sh`, `main`): the container was started; only Claude was not.
- **Claim 5** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:17`): two diffs share one row, and the folder case is not a `main` row.
- **Claim 6** (`docs/working/pre-mortem-2026-12-29-memory-review-large-diff.md:23`): Ctrl-C at the prompt does not return; the prompt waits for Enter.
- **Claim 14** (`docs/working/research-2026-12-29-memory-review-large-diff.md:59-71`): missing path: the review fails and stderr is unwritable, so the handler's `echo` ends the launcher before the scan.
- **Claim 16** (`docs/working/research-2026-12-29-memory-review-large-diff.md:77-87`): add `sha256sum`, correct the `readlink` entry, name the config-hash `tr` readers.
- **Claim 18b** (`docs/working/research-2026-12-29-memory-review-large-diff.md:108`): a second launcher on the same project could change the index.
- **Claim 23** (`test/cc-memory.bats:120`): about 700 KB, not 800.
- **Claim 24** (commit 1fe1614a): just past the limit, 141 was intermittent and the cut was otherwise silent.
- **Claim 25** (commit 1fe1614a): the install probe exits before the changed code.

### Unverifiable
- **Claim 3b** (`devcontainer-config/cc-isolated.sh`, `main`): needs a host check with the container running. By reading, a relaunch would probably still see the old, unreviewed memory.
- **Claim 18a** (`docs/working/research-2026-12-29-memory-review-large-diff.md:102-104`): needs several awk versions and a memory-limit test.

No Incorrect verdict is a fabricated symbol or option, so nothing qualifies for `docs/reviews/hallucination-patterns.md`. No claim matched a logged pattern.

## Goal-Alignment Note

**Success criterion:** a report in the code-fact-check format covering the branch's checkable claims, with evidence for each verdict.

**Answered:** all nine points you listed.

| Your point | Claims |
|---|---|
| 1. `\|\|` and non-zero returns | 1 |
| 2. Paths before the scan | 14, 15, 6 |
| 3. Byte counts | 2, 12 |
| 4. Pipe table | 16 |
| 5. Before/after table and six tests | 9, 10 |
| 6. A failed diff | 13a, 13b |
| 7. Unlistable folder | 15 |
| 8. ERROR line's advice | 3a, 3b |
| 9. Design table, family table, line counts | 17, 18a, 18b, 5 to 8, 4 |

**Out of scope:** code quality, the context-cost estimates, the rollback steps, the Goal and Process notes text, and whether the commit gate accepts the trailer. I did not run the full test suite or the health check.

**Escalate:**
1. Claim 3b: the ERROR line may send the owner into a session on unreviewed memory. It needs a host check, or wording that also says to stop or recreate the container. The start-mode discard on main has the same shape and may deserve its own follow-up.
2. Claims 7 and 13b: one missing test for a failure of the shown diff alone.
3. Claim 14: whether to guard the handler's `echo` against an unwritable stderr.
