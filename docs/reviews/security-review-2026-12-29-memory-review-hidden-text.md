Commit: c0ea35f5

# Security Review — fix/memory-review-hidden-text (pass 3)

**Scope:** `git diff main...HEAD`, mainly `devcontainer-config/cc-isolated.sh:829-934` and its calls in `main` (1056, 1166-1175)
**Date:** 2026-12-29
**Based on:** fcsum3.md (fact-check foundation, two of three replicates)

**Result:**
- Critical: none. High: none. Low: none.
- Medium: 2. Both are on main too, and both need a process still running in the container.
- Informational: 1.
- Pass 2's changes opened no new way to hide text, stop the scan or run code in what I probed.
- Finding 1 is not in the project's documents that I searched. Finding 2 is known and was accepted earlier.

### Trust Boundary Map
```
B1: [files, names, attributes in tree/]            → [shape check, size check, git add, info/attributes] → [tree object shown and kept]
B2: [live container process, during the review]    → [find, git add, chmod, mv: all by path]             → [host files; host-only store]
B3: [last kept state in the store]                 → [read-tree, checkout-index, mv]                     → [tree/, loaded by the next session]
B4: [caller's environment]                         → [mgit: env -u, compgen, timeout]                    → [host git]
```
```
S1: tree/ contents          — runtime-mutable — UNTRUSTED for all sinks
S2: tree/ path components   — runtime-mutable — UNTRUSTED for path resolution on the host; they can change between check and use
S3: git/ (config, info)     — host-only       — trusted for exec and display; no session can write it
S4: caller's environment    — launch-time     — trusted for exec (the owner's own shell); GIT_ names are removed
```
The review treats `tree/` as fixed between the shape check and the end of `git add`. A process left in the container breaks that. After `write-tree`, the review works on an object that cannot change.

### Findings

#### 1. A folder swapped for a link during `git add` pulls a host file into the store, and a later discard hands it to the container

**Severity:** Medium
**Location:** `devcontainer-config/cc-isolated.sh:904-908` (hand-over: `:890-891`)
**Boundary:** B2, then B3
**Move:** 4 (check to use)
**Confidence:** High for the mechanism (executed); Medium for a real attack
**Legibility-target:** for-author
**On main too:** Yes for the read and the keep (executed). My script did not show the hand-over on main: there `tree/zz/config` was missing after the discard, and I did not look into why.

`git add` lists the tree first and opens the files afterwards, by path:
`odd=$(mgit "$r" add -f -A -- . 2>&1) && [ -z "$odd" ] && tree=$(mgit "$r" write-tree)` (`:908`).

The attack:
1. A session leaves a process running, a file `zz/config`, and a slow `.gitattributes` pattern that holds `git add` for some seconds.
2. During that time the process replaces `zz` with a link to a host folder that has a file `config`. A relative link needs no user name.
3. Git reads the host file as `zz/config`. It prints no warning, so the "anything printed is a refusal" rule does not fire.
4. If the owner answers `k`, the host file is in the store. The next discard writes it into `tree/`, where the container can read it.

**Confirmed:** `sec3/swap.sh`, with a pattern of about 4 s and the swap after 1 s. On the branch, 3 of 3 runs printed `+HOSTSECRET` and `memory: kept.`, and `tree/zz/config` held `HOSTSECRET` after a later discard.

**What limits it:** the owner has to keep it, and the diff shows the text. If over 200,000 bytes of diff come before it, only its name shows in `--stat`, plus the line that says the text was cut (read, not run).

**Relation to what is accepted:** the accepted note covers a process that writes *text* after the answer. The earlier pre-mortem covers host-side *writes* through a swapped link. I found no document that covers this read. The branch does improve it: the attacker can now stretch the window to 30 s at most, and on main without limit.

**Recommendation:** Do not hold this branch for it.
- Now: add the read to the pre-mortem and to the research doc's "For the dev cycle". No launcher lines.
- Follow-up: after the size check, copy the tree to a host-only folder, then run the shape check, the size check and `git add --work-tree=<copy>` there. Nothing has to be copied back, which was the objection to option 7 in the research doc. It should shrink the window from seconds to the moment of the copy, and it also covers a growing file or a planted FIFO during `git add`. It costs a few lines, and I have not tested it.
- A second shape check after `write-tree` costs no line, but it misses a link that was swapped back.

#### 2. `chmod` in the discard follows a link swapped in for a locked folder

**Severity:** Medium by the skill's floor rule; the effect is small
**Location:** `devcontainer-config/cc-isolated.sh:889`
**Boundary:** B2
**Move:** 4
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis
**On main too:** Yes, and accepted there (`docs/reviews/pre-mortem-2026-12-29-memory-review-large-diff.md:19`: "what is left can only add the owner's own permissions to a file the owner has")

`-type d ! -perm -u=rwx -exec chmod u+rwx {} +` checks a folder and later changes whatever has that name. A host file of mode 400 became 700. No content is read or changed.

Pass 2 replaced `\;` with `+`, which lengthens the gap in principle. Rounds in which the host file's mode changed:

| Attacker | main | branch |
|---|---|---|
| swaps 20 of 300 locked folders all the time | 6 of 10 | 7 of 10 |
| swaps all the time, 20 locked folders | 8 of 10 | 7 of 10 |
| swaps once, 300 folders, first run | 0 of 10 | 4 of 10 |
| swaps once, 300 folders, second run | 0 of 10 | 0 of 10 |

An attacker who keeps swapping does as well on main, so the batching gives them nothing they lacked.

**Recommendation:** No change; keep the earlier acceptance. **Do not switch to `chmod -R`.** `chmod -R u+rwX "$r/tree"` gave 0 of 20 in my probe, but the project rejected `chmod -R` before. `test/cc-memory.bats:89` pins that and fails with it, while the other 37 tests pass.

#### 3. A slow pattern just under the limit is paid again at each later review and discard

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:857`, `:891`
**Boundary:** B1, B3
**Move:** 8
**Confidence:** High (executed at 4 s; larger values are worked out)
**Legibility-target:** for-author
**On main too:** Yes, without any limit

If the owner keeps a `.gitattributes` that costs just under 30 s, each later review costs that again, and so does each `checkout-index`, which has no limit. With a 4 s pattern, the keep took 4.1 s and a later discard 7.9 s. So the worst case is about 60 s, not a hang: the restored tree has passed `git add` before. The diff steps do not pay it, because they no longer read the tree's attributes.

**Recommendation:** none.

### Guardrail bypasses tried on the branch

| Guard | Tried | Outcome |
|---|---|---|
| `-iname .git` | `.git ` (trailing space), `.git.`, `git~1` | discarded, text not kept |
| same | `.g<U+200C>it`, a name with a newline, a name with a direction mark, a folder shaped like a bare repository | text shown in full |
| git steps | broken `.gitmodules`; one with `ignore = all` | shown and kept; no step fails |
| diff display | `* diff=python` in a kept tree | no effect: the hunk header is git's default, `zzz` |
| size check | 600,000 empty files | discarded, 4.6 s in all |
| same | 40,000 folders, each inside the last | discarded, 4.0 s |
| 30 s limit | 45,000 patterns with 4,900 files, under both limits | ended and discarded at 31.6 s; the next discard took 0.25 s |

The size check does count every entry before it refuses (the fact-check's open question). At these rates it takes millions of files to cost a minute, and the discard then clears them, so it is paid once.

## Untested bypass candidates
- **A disk that ignores case, or macOS name rules:** not available here. The repo's own test covers `.GIT` with `core.ignorecase`.
- **Files in `tree/` owned by another user id:** the discard would fail and say so. The container's `node` user has sudo only for `init-firewall.sh`.
- **A bash without `compgen`:** the caller's `GIT_` variables would then pass through, after an error line. Every bash I would expect on a host has it.
- **Tens of millions of files:** not made; the time is worked out from the 600,000 run.

### Endorsement Claims

- **Claim:** The diff steps do not use a diff driver or a slow pattern from the tree's `.gitattributes`.
  **Location:** `devcontainer-config/cc-isolated.sh:909-913`
  **Evidence:** executed
  **Verified:** git 2.39.5; the `diff=python` header and the step times above.
  **Not verified:** other git versions on the host.
  **route: code-fact-check**
- **Claim:** A `.gitattributes` with 45,000 patterns beside 4,900 files does not hold the review past the 30 s limit.
  **Location:** `devcontainer-config/cc-isolated.sh:857`, `:908`
  **Evidence:** executed
  **Verified:** 31.6 s in `start` mode, then a discard.
  **Not verified:** a `git add` stuck in a disk wait that ignores the end signal; `timeout` has no `-k`.
  **route: code-fact-check**

The shape check and the `chmod` line are not endorsed: findings 1 and 2 get past them.

### Primitive sweep

Primitive: host commands that resolve a path inside `tree/`

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:889` `chmod u+rwx "$r/tree"` | S2 | mount root, which the container cannot replace | cleared |
| `:889` `find … -exec chmod {} +` | S2 | `-type d`, checked earlier | finding 2 |
| `:890` `mv -t "$dest" -- {} +` | S2 | renames the link itself; `--` | cleared (read) |
| `:891` `checkout-index`, `mv -f -t "$r/tree"` | S1, S2 | git writes beside the mount; `mv` refuses a folder over a link | cleared (read, and earlier probes on main) |
| `:904`, `:906` `find` | S2 | does not follow links | cleared |
| `:908` `git add` | S1, S2 | shape check, 30 s | finding 1 |

Primitive: process start with outside values

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:859` unquoted `$(compgen …)` | S4 | variable names only, no values | cleared |
| `:862` `timeout … git … "$@"` | S3, constants | separate arguments; hooks, fsmonitor and pager off | cleared |
| `:906` `awk -v` | code constants | — | cleared |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | A swapped folder makes `git add` read a host file; a later discard hands it to the container | Medium (main too) | B2, B3 | `cc-isolated.sh:904-908` | High mechanism, Medium attack |
| 2 | `chmod` follows a swapped link and adds owner permissions | Medium by floor rule (main too, accepted) | B2 | `cc-isolated.sh:889` | High |
| 3 | A slow pattern under the limit is paid again | Informational | B1, B3 | `cc-isolated.sh:857, 891` | High |

### Overall Assessment
The branch is better than main on every point I probed, and I found nothing that should block it. For a tree that does not change during the review, I found no way to keep text that was neither shown nor announced as cut, and no way to hold up the exit scan beyond the known limits. Both Medium findings share one cause: host commands work by path in a folder a live process can still change. That is a design limit already on main, best fixed once by reviewing a host-only copy. The most important thing to do now is to write down finding 1, because the documents name the write and not the read. No blocking findings within the code paths read; the endorsement claims are pending execution verification by the fact-check.

### Goal-Alignment Note
- **Success criterion restated:** a report in the skill's format, each finding with severity, location, mechanism, confirmation, main's state and a fix that adds no launcher lines if possible, and a plain statement where a severity has nothing.
- **Answered:** (1) unshown text: none found for a still tree. (2) Holding up the review or scan: only bounded delays. (3) Running code: none found. Reaching host files: findings 1 and 2.
- **Out of scope:** hostile branch, loop or commit (S1); writes after the answer.
- **Escalate:** whether finding 1 becomes a follow-up build (review a host-only copy) or an accepted note.
- **Decisions I made:** I rated finding 1 Medium, not High, because it needs a live process and the owner's `k`. I rated finding 2 Medium only because of the floor rule. I stopped one repeat series of the one-time swap early, so those counts are small. No process of mine is still running, and the worktree is unchanged. My scripts are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-memory-review-hidden-text/sec3`.
