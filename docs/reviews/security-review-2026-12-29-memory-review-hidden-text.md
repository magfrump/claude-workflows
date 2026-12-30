# Security Review — fix/memory-review-hidden-text, pass 2, with the drafted fix

**Scope:** `git diff main...HEAD` at febb5ae9, plus the drafted `mgit` change (`it2/new.sh`)
**Date:** 2026-12-29
**Based on:** fcsum2.md (fact-check foundation, pass 2) and the pass 1 rubric

Commit: febb5ae9

**Result:** Critical: none. High: none. Medium: 2. Low: 1. Informational: 2.
- The drafted fix does what it claims. I found nothing wrong in `timeout --foreground` or `compgen`.
- It bounds git only. One hold-up remains outside git: `memory_discard` starts one `chmod` process for each locked folder.

## Trust Boundary Map

```
B1: [session in container: names, bytes, modes in ROOT/tree] → [find / awk shape and size checks]           → [host git, host time]
B2: [session's .gitattributes, .gitignore, .gitmodules]      → [info/attributes, add -f, timeout (draft)]   → [staged tree object]
B3: [staged tree object]                                     → [git diff | cat -v | head, count of the rest] → [owner's answer, commit-tree]
B4: [ROOT/tree entries, live-mounted]                        → [memory_discard: chmod, mv, checkout-index]   → [ROOT/discarded, refilled tree]
B5: [launcher's caller environment]                          → [env -u ... $(compgen ...) (new in draft)]    → [git process]
```

| Source | Mutability | Trust |
|---|---|---|
| S1: names, modes and count of entries in `tree/` | request-time | UNTRUSTED for all sinks, host time included |
| S2: file bytes, including git's dotfiles | request-time | UNTRUSTED for all sinks |
| S3: `ROOT/git` (config, attributes, objects) | host-only, not mounted | trusted for exec and display |
| S4: caller environment | set by the owner at launch | trusted for exec; `GIT_*` can still change output by accident |

Everything the session controls enters through S1 and S2. The branch assumes that bounding bytes, files and (in the draft) git's time bounds the whole review. The count and mode of folders are outside that bound.

## Findings

#### 1. Locked folders hold up the discard, and so the exit scan, for as long as the session likes

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:889` (line 888 in `it2/new.sh`; already on main at 890)
**Boundary:** B4
**Move:** 8 (a million of these), 11
**Confidence:** High
**Legibility-target:** for-author

Evidence: `find "$r/tree" -maxdepth 1 -type d ! -perm -u=rwx -exec chmod u+rwx {} \; 2>/dev/null || :`

- **Mechanism:** `\;` starts one `chmod` process for each top-level folder that is not `u=rwx`. A session makes these with `mkdir -m 0`. The first shape check sees an unlistable folder and goes straight to `memory_discard`, so neither the file limit nor the new 30-second limit applies.
- **Confirmed (executed, drafted launcher, `exit` mode):** 5,000 such folders took 5.9 s and 20,000 took 31.9 s, with the machine at load about 23. Growth is about linear. A million would be about 25 minutes (extrapolated, not run). The exit scan waits all that time.

**Recommendation:** batch the call. The root folder needs its own `chmod` first, because with `+` it would otherwise be changed only after `find` tried to list it. Same line count:
```bash
chmod u+rwx "$r/tree" && find "$r/tree" -mindepth 1 -maxdepth 1 -type d ! -perm -u=rwx -exec chmod u+rwx {} + 2>/dev/null || :   # moving a folder needs write access to it
```
With this, 20,000 folders took 1.8 s. `test/cc-memory.bats` passes with this and the finding 2 change applied together. A test with a few thousand mode-000 folders and a count of `chmod` calls would pin it without a wall-clock limit.

#### 2. Folders are not counted, so empty ones slow every review without a word

**Severity:** Medium (by the skill's floor rule; the practical effect is small)
**Location:** `devcontainer-config/cc-isolated.sh:906`
**Boundary:** B1
**Move:** 8
**Confidence:** High on the mechanism, Low on real impact
**Legibility-target:** for-author

Evidence: `find "$r/tree" -type f -printf '%s\n' | awk ...`

- **Mechanism:** the count sees files only. git records no empty folder, so the review reports no change and leaves them in place. The cost returns at every launch and every exit, and the owner is never told why.
- **Confirmed (executed, draft):** 200,000 empty folders took 8.4 s and 1,000,000 took 27.9 s. Both ended with status 0 and printed nothing.
- **What the draft changes:** it caps the `git add` part at 30 s. The two `find` walks have no cap.

**Recommendation:** count every entry on the same line, and let the message say "files and folders":
```bash
find "$r/tree" -mindepth 1 \( -type d -printf '0\n' -o -printf '%s\n' \) | awk ...
```
- The tree is then discarded once, with a reason. This also narrows the known "empty folder name" gap, but does not close it.
- **Cost:** the discard moves top-level entries one by one. 200,000 of them took 16.2 s, once, against 8.4 s at every review.
- Acknowledging this instead is reasonable, if the guide says so.

#### 3. On a case-insensitive disk, a folder named `.GIT` is kept out of the review in silence

**Severity:** Low. It does not meet the floor rule's reachable-environment bar: the default store is under `~/.local/state`, on a case-sensitive Linux disk. It needs `CC_MEMORY_ROOT` or `XDG_STATE_HOME` on a disk such as `/mnt/c`.
**Location:** `devcontainer-config/cc-isolated.sh:904`
**Boundary:** B1
**Move:** 11
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: `-name .git -o \( ! -type f ! -type d \)`

- **Mechanism:** `git init` sets `core.ignorecase=true` on such a disk. git then skips any folder that matches `.git` in any case, and prints nothing. The shape check matches lower case only.
- **Confirmed (executed), by setting `core.ignorecase=true` in the store:** `.GIT/note.md` stayed in the tree, the review showed only `b.md`, and it said "memory: kept." I did not run it on a real case-insensitive disk.
- With the default setting, git refuses `.GIT` and the tree is discarded (executed).

**Recommendation:** `-iname .git` in place of `-name .git`. No added line.

#### 4. The 30-second limit is for each git call, not for the review

**Severity:** Informational
**Location:** `it2/new.sh:856-861`
**Boundary:** B2
**Move:** 8
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

- **Bound:** a review that ends in a keep makes about nine git calls, so the bound on paper is a few minutes. I found no input that makes more than one call slow.
- **Slowest inputs I could build:** the slowest of ten 500,000-byte text pairs took 3.1 s for one diff at load about 24. 999 files replaced by 999 others took 1.1 s for the whole review.
- **If a diff did pass 30 s:** the review returns non-zero. At launch, Claude is then not started and the way forward is printed. That fails closed and suits H2.

**Recommendation:** none in code. Documents should say "each git step ends after 30 seconds", not "the review".

#### 5. Something planted by a live process between the checks and their use

**Severity:** Informational (inside the accepted residual: a process still running in the container)
**Location:** `devcontainer-config/cc-isolated.sh:889`, `:904-908`
**Boundary:** B1, B4
**Move:** 4
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

- **Embedded repository planted just before `git add`:** git prints a warning, so the tree is now refused. A `core.fsmonitor` command in its config did not run (executed).
- **Symlink planted there:** it is shown as `new file mode 120000` with its target (executed). If the owner keeps it, later launches would refuse the tree until it is removed (read, not run).
- **FIFO planted there:** the draft should now end that wait after 30 s, where before it was endless (read, not run).
- **Folder swapped for a symlink before `chmod`:** `chmod` would follow it and add owner `rwx` to a host file the owner already owns (read, not run). No content is read or changed.

**Recommendation:** none. The research doc's note on the FIFO window can say that the time limit now bounds it.

## Judgment of the drafted fix

| Question | Result |
|---|---|
| Does it end the slow `git add`? | Yes. The known case ended at 30.1 s in a real terminal with the discard line, and the next step ran (executed) |
| Is anything left behind? | No git process and no lock file (executed) |
| Is `--foreground` right? | Yes. The keep prompt works on a terminal. Ctrl-C during a slow `git add` ends git at once, the tree is discarded, and the next step runs (executed with `trap ':' INT`, as in `main`) |
| Can a timed-out call pass as success? | Not found. `diff --quiet` ending in 124 counts as "changed". Every other call is checked, with `pipefail` on (read) |
| Does `compgen -P -u -e GIT_` build the right words? | Yes. It printed `-uGIT_DIFF_OPTS -uGIT_TRACE2_PERF -uGIT_TRACE_SETUP -uGIT_NAMESPACE -uGIT_LITERAL_PATHSPECS ...`. A keep with those five set printed normally and was kept (executed) |
| Can a session reach the `compgen` words? | No. They are variable names from the owner's shell, not values |
| `timeout` missing on the host? | `env` fails, `read-tree` fails, the review returns non-zero: closed and loud (read) |
| Does `most` clash with the one in `memory_review`? | No. It is a separate `local` (read) |
| Existing tests | `test/cc-memory.bats`: 34 of 34 pass on the draft (executed) |

## Untested bypass candidates

- **A host git newer than 2.39.5:** later versions have more attribute sources. Only 2.39.5 is here.
- **A real case-insensitive disk:** simulated through the setting only.
- **Files owned by another user in the container:** `mv` of such a folder could fail and leave the discard unfinished. That needs root in the container, which I did not check.
- **A kept state whose refill takes over 30 s:** the discard would fail after moving the tree, leaving it empty. The fact-check measured refill at about a third of the `git add` time, so I would expect it only when the machine is far busier than at the keep.

**Bypasses tested and refused, or shown in full (executed):** `.GIT` and `git~1` folders, a bare repository with an `fsmonitor` command, `.gitmodules` with `update = !cmd`, a broken `.gitmodules`, `.gitignore` with `*`, an unreadable file, control codes in a name, names like `:(exclude)a.md` and `-f`, 20,000 nested folders, 200,000 hard links. No planted command ran.

## Endorsement Claims

- **Claim:** With the draft, exported `GIT_TRACE_SETUP`, `GIT_TRACE2_PERF`, `GIT_DIFF_OPTS`, `GIT_NAMESPACE` and `GIT_LITERAL_PATHSPECS` do not turn an ordinary keep into a discard.
  **Location:** `it2/new.sh:858`
  **Evidence:** executed
  **Verified:** one new file, answer `k`, all five exported; output normal and "memory: kept."
  **Not verified:** each variable on its own, and other `GIT_*` names.
  **route: code-fact-check**
- **Claim:** On a terminal, Ctrl-C during a slow `git add` leads to a discard and the step after the review still runs.
  **Location:** `it2/new.sh:861`, `:907`
  **Evidence:** executed
  **Verified:** a pty run of `memory_review p1 exit` with `trap ':' INT`; 3.1 s in total.
  **Not verified:** the same inside the real `main`, with its real exit scan.
  **route: code-fact-check**
- **Claim:** A bare repository or a `.gitmodules` file in the tree did not lead git to run the command it names.
  **Location:** `devcontainer-config/cc-isolated.sh:907-913`
  **Evidence:** executed
  **Verified:** marker file absent after full reviews with a keep.
  **Not verified:** a git newer than 2.39.5.

### Primitive sweep

Primitive: a process on the host that reads or changes session-written paths

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:889` `find -exec chmod \;` | S1 | none on count | Finding 1; symlink race in Finding 5 |
| `:890` `find -exec mv -t` | S1 | `--`, batched, same disk | cleared; linear in top-level entries, once |
| `:891` `checkout-index` | S3 (kept state) | written beside the mount; 30 s in draft | cleared; see untested candidates |
| `:891` `mv -f -t` into the tree | S1 (live) | `rename` replaces a link, does not follow it | cleared (read) |
| `:904` `find -print -quit` | S1 | `printf %q` on the name | Finding 3 |
| `:906` `find \| awk` | S1 | bytes and files | Finding 2 |
| `:908` `git add` | S1, S2 | attributes file, output check, 30 s in draft | cleared with the draft; Finding 4 |
| `:909-913` diffs | staged object | `--text`, no drivers, `cat -v`, counted | cleared |
| `:927` `commit-tree`, `update-ref` | staged object | the object shown | cleared |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | One `chmod` process for each locked folder holds up the discard | Medium | B4 | `cc-isolated.sh:889` | High |
| 2 | Folders are not counted; silent slowdown at every review | Medium | B1 | `cc-isolated.sh:906` | High / Low impact |
| 3 | `.GIT` hidden on a case-insensitive disk | Low | B1 | `cc-isolated.sh:904` | Medium |
| 4 | The limit is for each git call | Informational | B2 | `it2/new.sh:856-861` | High |
| 5 | Live-process races, mostly narrowed by the branch and the draft | Informational | B1, B4 | `cc-isolated.sh:889`, `:904-908` | Medium |

### Overall Assessment

The design holds: the owner is shown the object that is kept, and I found no way on the default setup to get file text kept without it being shown or announced. I found no code execution on the host. The drafted fix is sound and should go in. The most important remaining item is finding 1: a one-line change, without which "no memory file can hold the exit scan up" is not true for folders. All three fixes fit in existing lines. Beyond these findings, there are none within the code paths read and run; the endorsement claims are scoped by their "Not verified" lines.

## Goal-Alignment Note

- **Success criterion restated:** a report in the skill's format, each finding with severity, location, mechanism, confirmation and a fix that adds no lines if possible, and a plain statement where a severity has nothing.
- **Answered:** (1) text kept unseen: only finding 3, off the default setup, plus the known empty-folder names. (2) hold-ups: findings 1 and 2. (3) code or files on the host: nothing beyond the owner-bit `chmod` race in finding 5. The draft is judged above.
- **Out of scope:** hostile branches or loops (S1), and writes after the answer (accepted).
- **Escalate:** nothing.
- **Decisions I made:** I rated finding 2 Medium only because of the floor rule, and finding 3 Low because the default store cannot reach it. Timings come from a busy shared machine (load 7 to 24), so read them as upper figures. All probes have ended. The worktree is unchanged. Scripts are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/sec2`; `fixed.sh` there is the draft with the fixes for findings 1 and 2.
