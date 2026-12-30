Commit: 1fe1614a

# API Consistency Review: fix/memory-review-large-diff (launcher surface)

**Scope:** `git diff main...HEAD`: `devcontainer-config/cc-isolated.sh`, `test/cc-memory.bats`, read against the launcher header, `guides/cc-isolated-usage.md`, `cc-push.sh`, `cc-first-open.sh` and the sibling bats files
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-memory-review-large-diff.md` (cited as FC)

**Verdict:** nothing Breaking. Two Inconsistent findings, both in the text of the new failure messages. Finding 1 is the one I would fix before merging. Exit statuses match the header and the guide.

### Baseline Conventions

- **Exit status** (header lines 35-49; guide "Exit status"): 0 is success, 1 is "an error, including a launch refused…", 2 is bad usage, 3 and 4 belong to the exit scan. After a clean scan, claude's own status passes through.
- **`ERROR:`** goes to stderr and is followed by exit or return 1. It says what was refused, then gives the way out. Longer ones put the help on lines indented two spaces (lines 1087-1091, 1098-1102, 1151-1154).
- **`NOTE:`** goes to stdout and does not block. **`WARNING:`** goes to stderr and the run continues.
- **`memory:`** is the lower-case prefix for the review's own status lines. Normal outcomes go to stdout (lines 891, 921, 928). Failures that are handled go to stderr (lines 903, 930).
- **When Claude is held back**, the launcher says "not starting Claude Code" (lines 737, 762, 770).
- **When a container must be recreated**, it prints `rebuild_hint`. Its comment (lines 591-594) says why: "a plain launch recreates only when the baked config hash differs".
- **Function contracts:** `memory_*` helpers return 0 when done and 1 on failure. `main` handles a non-zero status with `||`.
- **Tests:** titles are sentences, often with a `subject:` prefix. Titles for whole-launcher refusals use `launch:` and often name the exit code.

### Name-Pattern Audit

There is no new flag, environment variable, exit code or launcher function. The new names are message texts, locals and test helpers.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `ERROR: the memory review did not finish, so nothing was started…` | message | "not starting Claude Code." (three places) | `devcontainer-config/cc-isolated.sh:737,762,770` | Inconsistent (finding 1) |
| `memory: the review did not finish; the next launch reviews again.` | message | `memory: could not stage the tree; discarding it.`, `memory: commit failed; discarding instead.` | `devcontainer-config/cc-isolated.sh:903,930` | Prefix and stream consistent; content in finding 2 |
| `memory: this change is too long to show in full…` | message | `memory: no terminal; leaving the changes…` | `devcontainer-config/cc-isolated.sh:921` | Consistent (stdout, next to the diff it describes) |
| `…or unlistable folder (…)` | message | same line on main | `devcontainer-config/cc-isolated.sh:913` | Wording consistent; the value is vague (finding 3) |
| `main: …` (3 tests) | test title | `launch: …` | `test/cc-isolated-functions.bats:1166,1194,1978,1992` | Minor (finding 4) |
| `a long change: …`, `a change is cut only past…`, `a folder the review cannot list…` | test title | `keep: …`, `a FIFO makes keep impossible…` | `test/cc-memory.bats:37,102` | Consistent |
| `LAUNCHER` | test variable | `CC_PUSH`, `CONFIG_SRC`, `SRC` | `test/cc-push.bats:15`, `test/cc-verify.bats:9` | Consistent |
| `launch`, `review`, `long_change`, `went_on` | test helper | `launch`, `commits`, `not_pushed` | `test/cc-*.bats` | Consistent |

### Findings

#### 1. The start-mode ERROR breaks two launcher conventions, and its remedy probably does not work

**Severity:** Inconsistent
**Location:** `devcontainer-config/cc-isolated.sh:1166`
**Move:** 4 (error consistency), 3 (consumer contract)
**Confidence:** High on the wording and the missing hint; Medium on the remedy failing (FC 3b, not run in a live container)
**Legibility-target:** for-author

Precedent: "not starting Claude Code" used in `devcontainer-config/cc-isolated.sh:737,762,770`

Evidence: `"ERROR: the memory review did not finish, so nothing was started. To launch with an empty memory, move $(memory_root "$pid") aside."`

- **"nothing was started" is wrong here.** `devcontainer up` has already run, and the container stays up (FC 3a).
- **The remedy skips the recreate step.** The store is bind-mounted into that running container, and a relaunch reuses the container. After the move, the next session would probably still see the old, unreviewed memory. The review would pass on the new, empty store.
- **The neighbouring error already handles this.** The `init-firewall.sh` ERROR (lines 1151-1155) calls `rebuild_hint "$ws" "${dc[@]}"`. By reading, that hint's first command fits here too: `--probe-only` runs `memory_prepare` (which makes the new store), always recreates the container, and exits before any memory review.

**Recommendation:** Say "not starting Claude Code", then tell the owner to move the folder aside **and recreate the container**. For example: `ERROR: the memory review did not finish — not starting Claude Code. To launch with an empty memory, move <path> aside, then run:` followed by `rebuild_hint "$ws" "${dc[@]}"` before `exit 1`. This can stay on the same line, so the file does not grow. Only the hint's first command is safe here. Its by-hand form mounts `CC_MEMORY_DIR`, which no longer exists after the move, so either say so or print only the `--probe-only … && cc-isolated …` line.

#### 2. If a discard fails halfway, the message hides where the memory went, and the next review shows the opposite change

**Severity:** Inconsistent
**Location:** `devcontainer-config/cc-isolated.sh:886-892` (`memory_discard`), `:1172`
**Move:** 4, 9 (retry safety)
**Confidence:** High on the behavior (executed); it needs a rare failure
**Legibility-target:** for-author

The convention is that a discard always says where the old tree is: `memory: changes discarded; the old tree is kept at $dest`. That line prints only after every step succeeds. If `mv` works and then `mkdir`, `read-tree` or `checkout-index` fails, the function returns 1 without naming `$dest`. The new handler then says "the next launch reviews again".

I ran this with `checkout-index` failing after a `d` answer, with one memory already kept:
- The live tree was left empty, and both files were in `discarded/`.
- The next review showed the previously **kept** memory as deleted (`a.md | 1 -`), not the session's change.
- With no terminal, that launch discarded and restored the kept memory. By reading, a `k` answer there would commit the deletion.

The gap in `memory_discard` is older than this branch. On main, errexit ended the launcher at this point; the branch now continues with a reassuring message. The new `discard` test rows stub the whole function to fail before the `mv`, so they do not cover this.

**Recommendation:** In `memory_discard`, change the second `|| return 1` to `|| { echo "memory: could not rebuild the tree; the old one is at $dest" >&2; return 1; }`. This adds no line.

#### 3. The "unlistable folder" message usually does not name the folder

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:902,913`
**Move:** 4
**Confidence:** High (executed)
**Legibility-target:** for-author

For the other shapes, the parentheses hold the offending path. For an unlistable folder, the fallback `odd=${odd:-$r/tree}` prints the root. With `tree/s` at mode 000 the output was `…or unlistable folder (tree), which review cannot vouch for.` The owner is pointed at the whole tree. The diff section above it was also empty, so nothing else names the folder.

**Recommendation:** Acceptable under the three-line limit, because the tree is kept aside and can be inspected. If it is touched, word the fallback as "a folder under tree that cannot be listed".

#### 4. Whole-launcher tests use `main:` where the sibling file uses `launch:`

**Severity:** Minor
**Location:** `test/cc-memory.bats:208,218,230`
**Move:** 2
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `launch: … refuses the launch (exit 1)` used in `test/cc-isolated-functions.bats:1978` (prefix also at 1166, 1194, 1992)

`bats -f 'launch:'` finds the existing launch-refusal tests but misses these three. The helper they call is itself named `launch`. The third title also leaves out the exit code that it asserts.

**Recommendation:** Rename the prefix to `launch:` and add "(exit 1)" to the third title. The research doc quotes the `main:` titles, so update it in the same commit.

#### 5. The `memory_review` comment states the rule for editors, not the return contract

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:894-896`
**Move:** 8 (contract clarity)
**Confidence:** High
**Legibility-target:** for-author

The comment says "a step that fails must return non-zero". It does not say what a caller may conclude. In fact 0 covers no change, kept, discarded, and left for the next launch. A handled failure (staging or commit failed, then discarded) is also 0. Non-zero means the review did not finish. The two bare `return`s (lines 903, 914) pass on `memory_discard`'s status. They are the only bare `return`s in the `cc-*.sh` files, and they are correct.

**Recommendation:** Optional. Extend the existing sentence: "0: settled or left for the next launch; non-zero: not finished".

#### 6. The usage guide does not mention the memory review

**Severity:** Informational
**Location:** `guides/cc-isolated-usage.md:92-112,221-223`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

This is older than the branch. "What a launch does, in order" has no review step. "First session per project" says "Credentials and memory persist in that project's **own** named volume", but auto memory now lives in a host folder. The branch makes the gap matter more, because a launch can now be refused with a message about a store the guide never describes. `CC_MEMORY_ANSWER` is not in the guide either.

**Recommendation:** File a follow-up for the guide; it need not block this fix.

### What Looks Good

- **Exit 1 before the session** fits "an error, including a launch refused…" in the header and "a refused launch included" in the guide. Neither needs an edit.
- **After the session**, a failed review does not change the status. Codes 3 and 4 keep their meaning, claude's status still passes through, and the failure is reported on stderr. A script sees only claude's status, which matches the documented contract.
- **Both handlers use the `||` form** of the neighbouring `memory_prepare`, `fo_launch` and `git_exit_scan` calls.
- **Streams are right:** the failure lines go to stderr, and the truncation notice goes to stdout with the diff.
- **The prompt, its default, `CC_MEMORY_ANSWER` and the meaning of the two modes are unchanged.**

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Start ERROR: "nothing was started" is wrong, and the remedy omits recreating the container | Inconsistent | `cc-isolated.sh:1166` | High / Medium on the remedy |
| 2 | A half-failed discard does not say where the memory went, and the next review shows the opposite change | Inconsistent | `cc-isolated.sh:886-892,1172` | High |
| 3 | "Unlistable folder" prints `tree`, not the folder | Minor | `cc-isolated.sh:902,913` | High |
| 4 | Test prefix `main:` where siblings use `launch:` | Minor | `test/cc-memory.bats:208,218,230` | Medium |
| 5 | Return contract not stated for callers | Informational | `cc-isolated.sh:894-896` | High |
| 6 | Guide omits the memory review (older gap) | Informational | `guides/cc-isolated-usage.md:92-112,221` | High |

### Overall Assessment

The change follows the launcher's conventions for exit statuses, streams, prefixes and `||` handling, and breaks no existing caller. The problems are in what the new failure paths tell the owner. Finding 1 could lead them into a session on memory they never reviewed. Finding 2 can leave them unaware of where the session's memory went. Both can be fixed by editing existing lines, within the size limit.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the api-consistency-reviewer skill, with "Commit: <HEAD short sha>" on top."
- **Answered:** exit statuses against the header and guide (consistent); ERROR/NOTE/"memory:" conventions (findings 1-3); return contracts (findings 2, 5); test naming (finding 4).
- **Out of scope:** the missing test for the shown diff alone (FC 7, 13b), the unwritable-stderr path (FC 14), and errors in the working docs. The fact-check covers these.
- **Escalate:** finding 1's container half needs a host check with a live container (FC 3b). Adding the recreate step to the message is sound whatever that check shows. Finding 6 needs a follow-up entry.

Probe: one script, run under `timeout` and finished; the test store was removed. It remains at `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/api-p1/p.sh`. I changed nothing in the worktree.
