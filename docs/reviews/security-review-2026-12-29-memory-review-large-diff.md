# Security Review — fix/memory-review-large-diff

**Scope:** `git diff main...HEAD` (full branch); `devcontainer-config/cc-isolated.sh` read around the change
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-memory-review-large-diff.md`

Commit: 1fe1614a

## Bottom line

- **Fix before merge: Finding 2.** The new ERROR line tells the owner to do something that can load the memory they just refused. It is a one-line wording fix.
- **Most serious, already on main: Finding 1.** "Discard" does not remove the memory from a running container. The branch lets more cases reach it.
- **No session-controlled way to skip the exit scan** turned up in the changed code, apart from the untested candidates listed below.

## Trust Boundary Map

```
B1: [container session writes /claude-memory]     → [memory_review: find, git add, diff, owner's answer] → [store HEAD = "reviewed"]
B2: [host folder ROOT/tree, after the review]     → [bind mount of the running container]                → [memory the next Claude session loads]
B3: [status of memory_review after a session]     → [`||` handler in main] (moved: was errexit)          → [git_exit_scan runs]
B4: [status of memory_review before a session]    → [`||` ERROR + exit 1] (moved: was errexit)           → [session starts, or owner follows printed advice]
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: names, contents, modes and sizes in the memory tree | runtime-mutable by the session, and by processes it leaves running | UNTRUSTED for review display, for "kept" status and for loading into Claude |
| S2: `ROOT/git` (index, HEAD, config) | host-only, outside every mount | trusted for exec and config |
| S3: `CC_MEMORY_ANSWER`, terminal answer | host, launch-time | trusted as the owner's decision |
| S4: `max=200000`, git options | code constant | trusted |

The session controls everything in S1, including the mode of the mounted folder itself. The review assumes that the host path `ROOT/tree` and the container's `/claude-memory` are the same folder. After a rename they are not.

## Findings

#### 1. A discard renames the mounted folder, so a running container keeps the discarded memory

**Severity:** High
**Location:** `devcontainer-config/cc-isolated.sh:886-892` (`memory_discard`), called after `devcontainer up` in `main`
**Boundary:** B2
**Move:** #4 (time of check to time of use), #3
**Confidence:** High on the host half and on how a bind mount behaves; Medium end to end (no container runtime here)
**Origin:** already on main; the branch widens its reach
**Legibility-target:** for-orchestrator-synthesis

`memory_discard` runs `mv -- "$r/tree" "$dest"`, then `mkdir "$r/tree"`. In `start` mode the container is already up. A bind mount follows the folder, not its path, so the container still has the discarded folder at `/claude-memory`. Claude then starts on what the owner discarded.

The same follows a discard at exit if the container is still running at the next launch. The launcher never stops the container, and its own comment says "`devcontainer up` never rebuilds an existing container".

There is a second effect. Later sessions write into `discarded/…`, while the review looks at the new, empty `tree` and reports no change. That lasts until the container is restarted or recreated.

Evidence:
- **Mount type:** `/proc/self/mountinfo` in this container shows `/claude-memory` as a direct ext4 bind of `…/memory/<id>/tree`.
- **Probe A:** a process holding the folder stood in for the mount. After "changes discarded", `held directory still reads: UNREVIEWED` and `new tree: 0 files`, with both launchers.

**What the branch changes:** on main, a change past 200,000 bytes or an unlistable subfolder ended the launch with status 141 or 1. That was an accidental fail-closed. Both now reach the discard and go on to start the session.

**Recommendation:** Keep the mounted folder itself. Move its children into `discarded/…`, then run `checkout-index` into the same folder. Alternatively, recreate the container after any discard. If this is out of scope under the brief's line limit, file it as an urgent follow-up. Confirm it on the host: discard at start, then list `/claude-memory`.

#### 2. The new ERROR line's advice can load the memory the owner just refused

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:1166`
**Boundary:** B4, B2
**Move:** #3 (error path)
**Confidence:** High that the session can trigger it and on the host half; Medium end to end, as for Finding 1
**Origin:** introduced by this branch (main ended without advice)
**Legibility-target:** for-author

The line says: "To launch with an empty memory, move $(memory_root "$pid") aside." The container is up at that point and still holds the old folder. After the move, the next launch creates an empty store, the review passes with no question, and Claude reads the old folder.

The session can cause this cheaply:
- **`chmod 555 /claude-memory`:** the review works and the owner answers discard, but `mv` fails with permission denied and the ERROR line appears. Probe B followed the advice: `mv aside: 0`, the next review returned 0 silently, and `held directory still reads: UNREVIEWED`.
- **A sparse file over about 1 GB:** `fatal: unable to generate diff for big.md`, then `review returned 1` (probe E). Every launch is refused until the owner acts.

This answers the fact-check's escalation (claim 3b): the concern is real and an outside party can reach it.

**Recommendation:** Name the container step first, for example: "To launch with an empty memory, stop this project's container (`docker ps -q --filter label=cc-project=$pid`), move … aside, then rerun." A stopped container should resolve the mount path again when it starts; check that on the host. Fixing Finding 1 by keeping the folder in place does not fix this line, because the owner moves the parent by hand.

#### 3. A session's `.gitattributes` with `ident` hides text from the review

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:855-866` (`mgit`); used by the diffs at 904-908
**Boundary:** B1
**Move:** #11 (bypasses), #2
**Confidence:** High (executed)
**Origin:** already on main, unchanged
**Legibility-target:** for-orchestrator-synthesis

The header comment says attributes are handled by `--text`, `--no-textconv` and `--no-ext-diff`. Those do not cover `ident`, which acts at `git add` and reduces `$Id: any text $` to `$Id$`.

In probe C, the file held `note $Id: HIDDEN INSTRUCTION $ end`, and the review showed `+note $Id$ end`. Once `* ident` is kept, a later change inside `$Id: … $` gives no review at all: `diff --quiet` returned "no change" while the file held `SECOND HIDDEN`.

The owner must first keep a visible `.gitattributes` line, which lowers the likelihood.

**Recommendation:** Have the launcher write `ROOT/git/info/attributes`, which is host-only and outranks the tree's file, with `* -ident -text -eol -filter -working-tree-encoding`. Probe C2 then showed the hidden text. Treating any `.gitattributes` like a symlink also works.

#### 4. Keep now accepts bytes the owner was never shown

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:908-910`, `927`
**Boundary:** B1
**Move:** #11, #8
**Confidence:** High on the mechanism; Low that an owner answers keep after the notice
**Origin:** introduced by this branch, as a stated design choice
**Legibility-target:** for-orchestrator-synthesis

On main, a change well past the limit never reached the question. Now it does, and keep commits all of it. A session can pad an early file and put an instruction in the tail. In probe D, the tail marker was absent from the output (`0` matches) and present in the kept commit (`1`).

The mitigations are real: the notice gives the exact number of hidden bytes, it comes right before the question, and the default is discard. The pre-mortem records this as partly covered. What is missing is a way to read the rest.

**Recommendation:** Acceptable to merge with the owner's knowledge. A small improvement is to print a command that shows the full diff through `cat -v`. Refusing keep on a cut change would be stricter, but the brief says the question stays the same.

#### 5. A process left in the container can change memory after it was shown

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:927`; start call at `1166`
**Boundary:** B1, B2
**Move:** #4
**Confidence:** Medium (read, not executed)
**Origin:** already on main, unchanged
**Legibility-target:** for-orchestrator-synthesis

Keep runs `add -f -A` again, so it commits the tree as it is after the answer, not as shown. The container stays up during both reviews. The pre-mortem names only "another session on the same project", but a background process left by the reviewed session is enough. It could also write after the start review and before Claude loads the files.

**Recommendation:** Follow-up, not this branch. Commit the index that was shown rather than staging again, and stop the container before the review.

#### 6. The exit handler's own `echo` can end the launcher before the scan

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:1172`
**Boundary:** B3
**Move:** #3
**Confidence:** High (executed in the fact-check, claim 14)
**Origin:** the line is new; main also ended there
**Legibility-target:** for-author

If the review fails and stderr cannot be written, errexit applies to the `echo` and the scan is skipped. The session does not directly control stderr. The launcher exits 1, not 0, so this is not reported as a clean run. That is why it is below Medium.

**Recommendation:** Append `|| true` to the line; it adds no lines.

## Untested bypass candidates

- **Finding 1 and 2 in a real container:** no runtime here.
- **`working-tree-encoding` or `eol` attributes:** they also rewrite text at `git add`. Not exercised separately; the fix in Finding 3 covers them.
- **Line wrapping:** a long line padded with spaces could wrap so that text imitating a launcher line starts at column 0. The pre-mortem's "diff lines carry a leading `+`" does not cover this. The real notice still comes last. Already on main.
- **Typed-ahead or terminal-generated input** left by the session reaching the `read` at the keep question. Already on main.
- **A very large tree that stalls `git add` after a session:** this delays the scan. By reading, Ctrl-C makes `add` fail, which leads to discard and then the scan.

## Endorsement Claims

- **Claim:** With `--stat`, `--no-textconv`, `read-tree`, discard or commit made to fail after a session, `main` still calls `git_exit_scan`.
  **Location:** `devcontainer-config/cc-isolated.sh:1172-1175`
  **Evidence:** executed
  **Verified:** by the fact-check's runs (its L2 log) and the branch's `main:` tests; I did not rerun them.
  **Not verified:** an unwritable stderr, which fails (Finding 6).
  **route: code-fact-check**
- **Claim:** When git cannot produce the diff of a file over 1 GB, `memory_review` returns 1 and asks no question.
  **Location:** `devcontainer-config/cc-isolated.sh:906-908`
  **Evidence:** executed
  **Verified:** probe E, start mode, 1,100 MB sparse file, no terminal.
  **Not verified:** a failure of the shown diff alone. The fact-check's L4 log saw it return 1, but no committed test pins it (claim 7).
  **route: code-fact-check**
- **Claim:** For a 309,033-byte change, the notice reports 109,033 bytes not shown.
  **Location:** `devcontainer-config/cc-isolated.sh:907-910`
  **Evidence:** executed
  **Verified:** probe D output.
  **Not verified:** a second launcher changing the index between the count and the display (claim 18b).
  **route: code-fact-check**
- **Claim:** The diff leaves `mgit`'s environment scrubbing and `-c` overrides unchanged, and the full diff keeps `--text --no-textconv --no-ext-diff` and `cat -v`.
  **Location:** `devcontainer-config/cc-isolated.sh:855-866`, `898`, `907-908`
  **Evidence:** read-static
  **Verified:** the diff and both functions, read whole.
  **Not verified:** attributes that act at `git add` (Finding 3).

## Primitive sweep

Primitive: moving or replacing the mounted memory folder

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-isolated.sh:903` discard after a failed `add` | S1 | none for the mount | Finding 1 |
| `cc-isolated.sh:914` discard of an odd shape or unlistable folder | S1 | none for the mount | Finding 1 |
| `cc-isolated.sh:930` discard after a failed commit | S1 | none for the mount | Finding 1 |
| `cc-isolated.sh:932` discard answer or no terminal at start | S1, S3 | none for the mount | Finding 1 |
| `cc-isolated.sh:1166` advice to move the parent folder | S1 | none | Finding 2 |

Primitive: git reading the untrusted tree

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:903` `add -f -A` before the display | S1 | `mgit` config overrides | Finding 3 (`ident`) |
| `:904` `diff --cached --quiet` | S1 via index | none for `ident` | Finding 3 (silent second change) |
| `:906` `--stat` | S1 via index | `--text`, `cat -v`, `return 1` | cleared: its failure stops the review |
| `:907`, `:908` full diff | S1 via index | driver options, `cat -v`, `return 1` | Findings 3 and 4 |
| `:927` `add -f -A` on keep | S1 | none | Finding 5 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence | Origin |
|---|---|---|---|---|---|---|
| 1 | Discard leaves old memory mounted | High | B2 | `cc-isolated.sh:886` | High / Medium end to end | main; reach widened |
| 2 | ERROR advice loads refused memory | Medium | B4, B2 | `cc-isolated.sh:1166` | High / Medium end to end | branch |
| 3 | `ident` attribute hides text | Medium | B1 | `cc-isolated.sh:855` | High | main |
| 4 | Keep accepts unseen bytes | Medium | B1 | `cc-isolated.sh:908` | High / Low likelihood | branch, by design |
| 5 | Memory can change after it is shown | Medium | B1, B2 | `cc-isolated.sh:927` | Medium | main |
| 6 | Handler `echo` can skip the scan | Informational | B3 | `cc-isolated.sh:1172` | High | branch line; main ended there too |

## Overall Assessment

The change does what it sets out to do for the exit scan, and I found no removed sanitizing option or git override. Two accidental fail-closed cases are gone: long changes and unlistable subfolders used to stop the launch, and now go through a discard that does not reach a running container. Finding 2 is new and fixable in place, so correct it before merge. Finding 1 is the most important problem overall. It is a flaw in how discard works on main, and needs its own fix and a host check. No findings beyond these within the code paths read; endorsement claims pending execution verification.

Probe script and output, with no process left running and nothing changed in the worktree:
- `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/sec-p1/probe.sh`
- `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-large-diff/sec-p1/out.txt`

In that output, the old launcher's probe D and E results come from calling the review with `||`, which main does not do. They do not show how main behaves on a real launch.

## Goal-Alignment Note

- **Success criterion:** a critique structured per the security-reviewer skill, with "Commit: <HEAD short sha>" on top.
- **Answered:**
  - Unreviewed memory can be loaded: Findings 1 to 5.
  - The exit scan can be skipped only by the unwritable-stderr case found: Finding 6.
  - Old protections: no option was weakened, but two accidental fail-closed cases were removed (Finding 1).
  - The ERROR line and bind mount escalation: confirmed on the host half (Finding 2).
- **Out of scope:** a hostile loop or branch (S1); the internals of `git_exit_scan`.
- **Escalate:**
  1. Finding 1 needs a host check and an owner-visible follow-up, even if this branch merges first.
  2. Finding 3 needs a follow-up on main.
  3. Finding 4 is a residual risk the owner should know about.
