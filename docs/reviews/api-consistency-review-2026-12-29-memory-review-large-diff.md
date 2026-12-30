Commit: 7794c8f7

# API Consistency Review: fix/memory-review-large-diff (launcher surface, pass 2)

**Scope:** `git diff main...HEAD`: `devcontainer-config/cc-isolated.sh`, `test/cc-memory.bats`. Read against the rest of the launcher, `cc-first-open.sh`, `install.sh`, `scripts/board.sh`, and the sibling bats files.
**Date:** 2026-12-29
**Based on:** this pass's fact-check results, r1 to r3 (in `shared-p2c.txt`)

**Verdict:** nothing Breaking. There is one Inconsistent finding: the truncation notice does not say where to read the rest. Three are Minor and one is Informational. All can be fixed by editing existing lines.

### Baseline Conventions

- **Exit status** (launcher header, lines 35-49): 0 is success, 1 is an error "including a launch refused", and 2 is bad usage. 3 and 4 belong to the exit scan. Otherwise claude's own status passes through.
- **`ERROR:`** goes to stderr, then exit or return 1. Longer ones put the help on indented lines, with the command on its own line (lines 357-358, 364-367, 1014-1015, 1151-1154).
- **`memory:`** is the prefix for the review's own lines. Outcomes go to stdout. Handled failures go to stderr.
- **Claude held back:** the text is "not starting Claude Code" (lines 737, 762, 770).
- **Cut or omitted content:** the message gives the amount. When it withholds file content, it also says where to read it (`cc-first-open.sh:363`, `install.sh:1016-1017`).
- **Functions:** 0 means done and non-zero means failed. `main` handles the status with `||`.
- **Tests:** titles are sentences with a `subject:` prefix. Whole-launcher tests use `launch:`, and refusals add "(exit 1)".

### Name-Pattern Audit

The branch adds no flag, environment variable, exit code or launcher function. The new names are messages, locals and test helpers.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `ERROR: the memory review did not finish; not starting Claude Code. …` | message | "not starting Claude Code" (three places) | `cc-isolated.sh:737,762,770` | Wording consistent; layout and content in findings 2 and 4 |
| `memory: the review did not finish; …`, `memory: the discard did not finish; …` | message | `memory: commit failed; discarding instead.` | `cc-isolated.sh:903,930` | Consistent (prefix, stderr) |
| `memory: this change is too long to show in full: …` | message | `... N more lines: read the file itself` | `cc-first-open.sh:363` | Prefix and stream consistent; content in finding 1 |
| `unlistable folder` | message term | "an unreadable or unlistable path above" | `cc-isolated.sh:1101` | Consistent; the header list was not updated (finding 3) |
| `total`, `max`, `d` | locals | `odd`, `ans`, `dc` | `cc-isolated.sh:898,1069` | Consistent |
| `LAUNCHER` | test variable | `CC_PUSH`, `CONFIG_SRC` | `test/cc-*.bats` | Consistent |
| `review`, `long_change`, `went_on`, `launch` | test helper | `commits`, `launch`, `no_net`, `session_stub` | `test/cc-*.bats` | Consistent. `launch` runs `fo_launch` in `cc-first-open.bats:49` and `main` here, but the files do not share helpers |
| `launch: …` (3 tests) | test title | `launch: … refuses the launch (exit 1)` | `test/cc-isolated-functions.bats:1978,1992` | Consistent |

### Findings

#### 1. The truncation notice does not say where to read the rest

**Severity:** Inconsistent
**Location:** `devcontainer-config/cc-isolated.sh:910`
**Move:** 4 (error and message consistency)
**Confidence:** High
**Origin:** introduced by this branch (main cut the text without a notice)
**Legibility-target:** for-author

Evidence, `cc-isolated.sh:910`: `echo "memory: this change is too long to show in full: the last $((total - max)) of its $total bytes are not shown above."`

The two closest messages that withhold file content name the source:
- `cc-first-open.sh:363`: `" more lines: read the file itself"`
- `install.sh:1016-1017`: `(content not shown: $lines lines, over the $ADD_MAX_LINES-line limit for a new entry;" \ "it is $src at commit …`

Here the owner is asked keep or discard on the next line. They are told that bytes are missing but not where the files are. The path appears nowhere in that output. I ran a 749,023-byte change: the notice came last and named no location. This also bears on acknowledged row A10 (keep accepts bytes that were not shown), because that row relies on this notice.

**Recommendation:** Extend the same line, for example `… are not shown above; the files are in $r/tree.` This adds no line. The test pattern `*"bytes are not shown"*"next launch"*` still matches. The launch test's `"not shown above"` also matches if those words stay.

#### 2. After a failed discard, the refusal's advice makes the path printed just above it wrong

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:890` and `:1166`
**Move:** 4, 3 (consumer contract)
**Confidence:** High on the paths; it needs a rare failure
**Origin:** introduced by this branch (both messages are new)
**Legibility-target:** for-author

When a discard fails before a session, two lines print in a row:
- `memory: the discard did not finish; what it moved is in $dest`, where `$dest` is `<store>/discarded/<stamp>`.
- `ERROR: … move $(memory_root "$pid") aside`, which is `<store>` itself.

Following the second line moves the folder that the first line names, so the recorded path stops working. The memory is not lost, but the owner has to work out that it moved with the store. I ran the failing discard and saw the first line with that path. The second line's path follows from reading `memory_root`.

**Recommendation:** In the ERROR, say that the store holds the discarded copies too, for example `move <store> (it also holds the discarded copies) aside`. This adds no line.

#### 3. The header list of shapes that cannot be kept leaves out the unlistable folder

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:838-848`, against `:902` and `:913`
**Move:** 3 (documentation drift)
**Confidence:** High
**Origin:** introduced by this branch
**Legibility-target:** for-author

The section comment is the function's contract: "Hostile shapes a session can leave in the tree, and why each is handled here". Its last item says that "anything but plain directories and regular files makes "keep" impossible". The branch adds a case that this sentence does not cover: a plain directory that `find` cannot list. The message at `:913` names it, and the header does not.

**Recommendation:** Add "or a folder that cannot be listed" to that item, within its existing lines.

#### 4. The refusal is one 288-character source line where its neighbours use an indented block

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:1166`
**Move:** 4
**Confidence:** Medium
**Origin:** introduced by this branch
**Legibility-target:** for-author

Multi-step refusals in this file put the command on its own indented line, so it can be copied (`:357-358`, `:1014-1015`, `:1151-1154` with `rebuild_hint`). This one puts two steps and a command at the end of a sentence. It is the longest line in the file; main's longest is 231 characters.

It also stops at `--probe-only`. `rebuild_hint` (`:597`) prints `cc-isolated --probe-only <ws> && cc-isolated <ws>`, because `--probe-only` exits without starting a session. An owner who follows the new text ends with a recreated container and no session, and is not told to launch again.

Not calling `rebuild_hint` itself is right. Its by-hand form mounts `CC_MEMORY_DIR`, which is gone after the move.

**Recommendation:** Print the command as an indented second line, using `printf` with `\n` so the file does not grow. Use the `&&` pair. The current test matches `ERROR…`, the store path and `--probe-only` in that order, so it still passes.

#### 5. `teardown` lacks the guard its sibling has

**Severity:** Informational
**Location:** `test/cc-memory.bats:20`
**Move:** 2 (conventions; not a naming finding)
**Confidence:** Medium
**Origin:** introduced by this branch
**Legibility-target:** for-author

The sibling uses `chmod -R u+rwx "$TEST_TMPDIR" 2>/dev/null || true` (`test/cc-isolated-functions.bats:74`). Here the `chmod` is bare, so if it failed, teardown could stop before `rm` and leave the directory behind. I saw no case where it fails today.

**Recommendation:** Optional. Add `2>/dev/null || true`.

### Status of the first pass's API rows

- **A1** (refusal wording and recreate step): fixed. Findings 2 and 4 are what remains.
- **A3** (failed discard names the folder): fixed. The fact-check covers the case where `mkdir` fails.
- **C1** (the message names the whole tree): still true, and the acknowledgement is reasonable.
- **C2** (`launch:` titles) and **C3** (return contract in the comment): fixed.
- **C4** (the usage guide does not describe the review): still true. The gap is on main.

### What Looks Good

These are consistency judgments, from reading unless marked otherwise.

- **Exit codes:** the refusal before a session exits 1, which fits the header's "an error, including a launch refused". After a session, a failed review leaves claude's status and codes 3 and 4 unchanged. The header needs no edit.
- **Return values:** every path in `memory_review` now returns 0 for settled or deferred, and non-zero for not finished. Main's `memory_discard "$r"; return 0` hid a failed discard on two paths. Those now pass the status on.
- **Streams and prefixes:** new failure lines go to stderr. The notice goes to stdout with the diff it describes.
- **`|| :` after a message to stderr** has a precedent with the same purpose in `scripts/board.sh:64` and `scripts/lib/board-answer.sh:42`.
- **Unchanged surface:** the prompt, its default, `CC_MEMORY_ANSWER`, both modes, and the success text "memory: changes discarded; the old tree is kept at …".
- **Test helpers:** passing values as `"$1"` to a static `bash -c` body, and the `timeout` wrapper, match `cc-push.bats:530` and the repo's rules. The inline root `skip` matches `cc-push.bats:421`.

### Summary Table

| # | Finding | Severity | Origin | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Truncation notice does not say where to read the rest | Inconsistent | Branch | `cc-isolated.sh:910` | High |
| 2 | Refusal's advice moves the folder that the discard line just named | Minor | Branch | `cc-isolated.sh:890,1166` | High |
| 3 | Header list leaves out the unlistable folder | Minor | Branch | `cc-isolated.sh:838-848` | High |
| 4 | Refusal is one long line and stops before the relaunch | Minor | Branch | `cc-isolated.sh:1166` | Medium |
| 5 | `teardown`'s `chmod` is unguarded | Informational | Branch | `test/cc-memory.bats:20` | Medium |

### Overall Assessment

The branch follows the launcher's conventions for exit codes, return values, streams, prefixes and test titles, and breaks no existing caller. What remains is what the new messages tell the owner. Finding 1 is the one I would fix before merging, because the owner decides on keep or discard right after that line. Findings 2 and 4 concern the same ERROR line and can be fixed in one edit. None of them needs a design change.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the api-consistency-reviewer skill, with "Commit: <HEAD short sha>" as the first line."
- **Answered:** messages (findings 1, 2, 4), return values and exit codes (consistent), function conventions (finding 3), test helpers (finding 5), and the first pass's API rows.
- **Out of scope:** the fact-check's items, including the two tests whose joined conditions do not fail, the missing folder when `mkdir` fails, and the FIFO named `.gitattributes`. I did not check behaviour in a live container.
- **Escalate:** nothing blocks on the owner. Finding 1 should be weighed together with row A10.

Probe: one script, run under `timeout` and finished; its test store was removed. The script is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/api-p2/p.sh`. The worktree is unchanged.
